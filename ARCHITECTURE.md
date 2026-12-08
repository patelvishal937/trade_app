# Architecture

This document explains how the app is put together, and why. The aim is a structure that stays easy to change as features are added, without layers or patterns that this app doesn't need.

## Contents

1. [Shape of the code](#shape-of-the-code)
2. [The six rules](#the-six-rules)
3. [Layers in a feature](#layers-in-a-feature)
4. [State management: Riverpod](#state-management-riverpod)
5. [The live price pipeline](#the-live-price-pipeline)
6. [Placing an order](#placing-an-order)
7. [Holdings and P&L](#holdings-and-pl)
8. [Watchlists](#watchlists)
9. [Persistence](#persistence)
10. [Money](#money)
11. [Errors](#errors)
12. [Navigation](#navigation)
13. [Theme](#theme)
14. [Testing](#testing)
15. [Swapping in a real feed](#swapping-in-a-real-feed)
16. [Trade-offs and known limits](#trade-offs-and-known-limits)

## Shape of the code

```
lib/
├── main.dart                 opens the database, reads the saved theme, runs the app
├── app/                      composition: MaterialApp, router, bottom-navigation shell
├── core/                     shared and feature-agnostic
│   ├── money/                Money (integer paise), formatting
│   ├── error/                Result<T>, sealed Failure
│   ├── database/             drift tables, AppDatabase, provider, guarded()
│   ├── settings/             theme mode + feed controls screen
│   ├── theme/                colours, text styles, sizes, ThemeData
│   ├── routing/              route paths, openTicket()
│   └── widgets/              PriceFlash, ChangeText, EmptyState, AsyncValueView
├── market/                   the price source every feature reads
│   ├── domain/               Stock, Tick, Quote, MarketDataSource (interface)
│   ├── data/                 StockCatalog, MockMarketDataSource
│   ├── application/          QuoteStore, quoteProvider, feed config
│   └── presentation/         QuoteRow (used by Markets and Watchlists)
└── features/
    ├── markets/              presentation only: it shows market data
    ├── watchlist/            domain · data · application · presentation
    ├── trading/              domain · data · application · presentation
    └── portfolio/            domain · data · application · presentation
```

```mermaid
flowchart LR
  subgraph Presentation
    M[Markets] --- W[Watchlists] --- T[Ticket] --- H[Holdings] --- O[Orders]
  end
  subgraph Application[Application · Riverpod providers]
    QS[QuoteStore]
    WC[WatchlistsController]
    TC[TicketController]
    PS[portfolioSnapshotProvider]
  end
  subgraph Domain[Domain · pure Dart]
    PO[PlaceOrder]
    BPS[BuildPortfolioSnapshot]
    CW[Create/RenameWatchlist]
    IF[Repository interfaces]
  end
  subgraph Data
    MOCK[MockMarketDataSource]
    DRIFT[(SQLite via drift)]
  end
  Presentation --> Application --> Domain
  Data -. implements .-> IF
  MOCK --> QS
  DRIFT --> Application
```

`market/` sits beside `features/` rather than inside it, because it isn't a screen. It's the single price source that three features read.

## The six rules

1. **The UI talks only to providers.** Widgets never construct a repository or touch the database.
2. **A use case exists only when there are rules or more than one repository is involved.** There are four:
   - `PlaceOrder` (validation, price snapshot, wallet, holdings, ledger)
   - `BuildPortfolioSnapshot` (valuation and totals)
   - `CreateWatchlist` and `RenameWatchlist` (name rules against existing lists)

   Everything else (watch a list, remove a symbol, reorder) calls the repository directly through a provider. Wrapping those in one-line use cases would add files without adding meaning.
3. **Domain is pure Dart.** It has no Flutter or drift imports, so it's unit-tested without widgets or a database.
4. **There is one price source.** Every price on every screen comes from `QuoteStore`.
5. **Features meet only through domain.** For example, trading reads holdings through portfolio's `HoldingsRepository` interface. The one exception is provider wiring: `trading_providers.dart` imports `holdingsRepositoryProvider` to build `PlaceOrder`.
6. **Layers exist only where they're needed.** Markets has no domain or data folder because it only displays the market. Settings has no use case because it only stores a value.

## Layers in a feature

| Layer | Contains | Depends on |
|---|---|---|
| `domain/` | Entities, value objects, repository interfaces, use cases | Nothing but `core/money` and `core/error` |
| `data/` | drift implementations of the interfaces | domain, `core/database` |
| `application/` | Riverpod providers and notifiers: wiring, screen state, optimistic updates | domain, data (to construct implementations) |
| `presentation/` | Screens and widgets | application |

The dependency rule is `presentation → application → domain ← data`.

## State management: Riverpod

The app uses Riverpod 3 with **no code generation**.

- **Why not Bloc or Cubit:** the hard part of this app is a stream of 100 price updates a second that must rebuild only the rows that changed. Riverpod's `Provider.family` together with `select` handles that directly: each row subscribes to one symbol. A Bloc design would need a bloc per symbol, or a `BlocSelector` on every row, plus a DI container. Riverpod is also the dependency-injection container: tests swap the database and the feed with `overrides`, without get_it.
- **Why not code generation:** the providers here are few and simple, and leaving out build_runner keeps `flutter pub get && flutter run` the whole setup. Drift's generated code is committed for the same reason.

### Provider map

| Provider | Type | Purpose |
|---|---|---|
| `databaseProvider` | `Provider<AppDatabase>` | Overridden in `main()` and tests; throws if not. |
| `marketDataSourceProvider` | `Provider<MarketDataSource>` | The feed (mock today). |
| `quoteStoreProvider` | `NotifierProvider<QuoteStore, Map<String, Quote>>` | All latest quotes. |
| `quoteProvider(symbol)` | `Provider.family<Quote, String>` | One symbol's quote, via `select`. |
| `priceReaderProvider` | `Provider<PriceReader>` | Reads the LTP once without subscribing, for order placement. |
| `feedConfigProvider` | `NotifierProvider` | Rate and on/off, for Settings. |
| `watchlistsProvider` | `StreamNotifierProvider` | All watchlists, with optimistic reorder and remove. |
| `selectedWatchlistIdProvider` | `NotifierProvider<…, int?>` | The selected chip. |
| `balanceProvider`, `ordersProvider`, `holdingsProvider` | `StreamProvider` | Database-backed streams. |
| `placeOrderProvider` | `Provider<PlaceOrder>` | The use case, wired. |
| `ticketControllerProvider((symbol, side))` | `NotifierProvider.autoDispose.family` | Ticket side, submitting flag, error. Disposed when the ticket closes. |
| `portfolioSnapshotProvider` | `Provider<AsyncValue<PortfolioSnapshot>>` | Holdings valued at live prices, sorted. |
| `holdingSymbolsProvider` | `Provider<AsyncValue<SymbolOrder>>` | Row order only; changes when rows swap places. |
| `holdingLineProvider(symbol)` | `Provider.family` | One row's numbers. |
| `portfolioSummaryProvider` | `Provider<PortfolioSummary>` | Totals only. |
| `themeModeProvider` | `NotifierProvider<…, ThemeMode>` | Saved in `app_settings`. |

## The live price pipeline

```mermaid
sequenceDiagram
  participant Feed as MockMarketDataSource
  participant Store as QuoteStore
  participant Q as quoteProvider("TCS")
  participant Row as TCS price widget
  Feed->>Store: Tick(TCS, ₹4,141.00)
  Store->>Store: state = {...state, TCS: quote.next(tick)}
  Store-->>Q: select(quotes["TCS"]) changed?
  Q-->>Row: rebuild (only TCS)
  Note over Q,Row: INFY's select sees an equal Quote, so INFY is not rebuilt
```

- **The feed:** one `Timer.periodic` emits one tick at a time for a randomly chosen symbol, so each stock averages the configured rate. The interval is `1s / (rate × symbols)`, so 10/s per stock means 100 ticks/s. Steps are up to ±0.3%, on the ₹0.05 tick size, held within ±20% of the previous close.
- **`QuoteStore`** replaces its state with a new unmodifiable map on each tick. It owns its own subscription, so prices keep moving while a tab is off screen: Riverpod 3 pauses providers that have no active listeners, and those would otherwise go stale.
- **Isolation:** `quoteProvider(symbol)` uses `select`, and `Quote` has full `==`, so a tick on one symbol notifies only that symbol's listeners. `test/market/quote_store_test.dart` asserts that ticking RELIANCE causes zero TCS notifications.
- **Inside a row, only the price block watches the quote.** The symbol and company name are static. `PriceFlash` runs one 400 ms `AnimationController`, restarted when the quote's timestamp changes. Its child is built once and reused on every frame, and the tint sits in a `RepaintBoundary`.
- **Readability:** monospaced digits (Roboto Mono) keep a ticking price from shifting sideways. Direction always shows as ▲/▼ plus a sign as well as colour. The flash is skipped when the OS asks for reduced motion.

## Placing an order

```mermaid
sequenceDiagram
  participant UI as TicketScreen
  participant C as TicketController
  participant P as PlaceOrder
  participant L as DriftTradeLedger
  UI->>C: submit("10")
  C->>C: if submitting, return (double-tap guard)
  C->>P: call(symbol, side, "10")
  P->>P: parseQuantity → read LTP once → balance / held check
  P->>L: execute(request, price)
  L->>L: transaction { re-check · move cash · upsert/release holding · insert order }
  L-->>UI: ExecutedOrder → confirmation screen
```

- **Price snapshot:** `PlaceOrder` reads the LTP exactly once. That price is the fill price, and value = quantity × that price. A test asserts the read count.
- **Validation runs three times, each for a reason:**
  - live in the ticket (inline hint as you type);
  - in `PlaceOrder` (the authoritative check, before touching storage);
  - inside the ledger transaction (so two racing orders can't both spend the same cash).
- **Atomicity:** cash, holding and order change in one drift transaction. If anything fails, nothing is written, and the user sees "Your order couldn't be saved. Nothing was charged."
- **Sells:**
  - A partial sell releases `invested × qty / held` (half-up).
  - A full sell releases all remaining invested money and deletes the row.
  - Realised P&L = sale value − released cost, stored on the order.

## Holdings and P&L

`BuildPortfolioSnapshot` takes the holdings, a price lookup and a sort. It returns sorted `HoldingLine`s plus a `PortfolioSummary`.

- **Summary:** the totals are computed by summing the lines, so the card can never disagree with the list.
- **Missing price:** a holding with no live price is valued at average cost (zero P&L), not dropped.
- **Sorting:** P&L descending (default), symbol ascending, or value descending. Ties fall back to symbol, so the order doesn't jitter.
- **Rebuild cost:** the snapshot is recomputed on every tick, which is cheap for ten holdings. The screen then narrows it:
  - the list watches `holdingSymbolsProvider` and rebuilds only when rows reorder;
  - each row watches `holdingLineProvider(symbol)`;
  - the card watches `portfolioSummaryProvider`.

## Watchlists

- **Display:** watchlists appear as chips; the selected one is shown.
- **Names:** `WatchlistName.validate` trims and collapses spaces, requires 1–30 characters, and rejects duplicates case-insensitively. A rename may change only the case of its own name.
- **Optimistic updates:** reorder and remove change `WatchlistsController`'s state immediately, then write to the database. A dropped row doesn't jump back while the write runs, and a dismissed row leaves the tree in the same frame, which `Dismissible` requires. On a failed write, the controller reloads from the database.
- **Undo:** re-adds the symbol, then restores the previous order.
- **Unknown symbols:** symbols not in the catalog are rejected on add and ignored when reading.

## Persistence

The app uses SQLite through drift (`AppDatabase`, schema version 1).

| Table | Columns | Notes |
|---|---|---|
| `watchlists` | id, name (1–30), name_key (unique), created_at | `name_key` is the lowercased name, for case-insensitive uniqueness. |
| `watchlist_items` | watchlist_id → watchlists (cascade), symbol, position | Primary key (watchlist_id, symbol). |
| `wallet` | id = 1, balance_paise ≥ 0 | Single row, seeded with ₹10,00,000. |
| `holdings` | symbol (pk), quantity > 0, invested_paise ≥ 0 | No average-price column; see [Money](#money). |
| `orders` | id, symbol, side, quantity, price_paise, value_paise, realised_pnl_paise?, created_at | Append-only history. |
| `app_settings` | key (pk), value | Theme mode. |

- **Constraints:** check constraints back up the app's own rules, so a bug can't write a negative balance.
- **Integrity:** foreign keys are turned on in `beforeOpen`.
- **First launch:** `onCreate` seeds the wallet and a starter watchlist.
- **UI updates:** screens read through drift `watch()` streams, so every screen updates after a write without manual refreshes.

## Money

- **`Money`** wraps an `int` of paise, with no `double` anywhere in money paths.
- **Parsing:** `Money.rupees('12.5')` parses with a regex, never through `double`.
- **Rounding:** division and proportion round half-up.
- **Percentages:** stored as integer basis points (`42` = 0.42%).
- **Formatting:** `MoneyFormat` uses Indian digit grouping (`₹12,34,567.85`) and a true minus sign, with cached `NumberFormat` instances because formatting runs on every tick.
- **Invested, not average:** holdings store total invested money. An average price would need rounding on every buy and drift over time; invested money is exact, and the average is derived for display.

## Errors

- **Expected outcomes are values.** Not enough money, invalid input and storage failure come back as `Result<T>` (`Ok` / `Err`). `Failure` is sealed:
  - `ValidationFailure`
  - `InsufficientFundsFailure`
  - `InsufficientHoldingFailure`
  - `StorageFailure`

  The compiler checks every `switch` over a failure. Messages are written to be shown as-is.
- **Repository writes go through `guarded()`**, which turns a database exception into a `StorageFailure`.
- **Exceptions are for programming errors**, for example reading `databaseProvider` without an override.
- **Stream errors:** `AsyncValueView` renders loading, error (with retry) and data the same way on every stream-backed screen.

## Navigation

The app uses go_router 17 with a `StatefulShellRoute.indexedStack`:

- **Tabs:** four tabs (`/markets`, `/watchlists`, `/holdings`, `/orders`), each keeping its own stack and scroll position.
- **Full-screen routes:** `/trade/:symbol?side=sell`, `/order-confirmation` and `/settings` are pushed full screen above the tabs.
- **Guards:**
  - an unknown symbol in `/trade/…` redirects to Markets;
  - the confirmation needs its `ExecutedOrder` in `extra`, and redirects to Orders without one (for example when the URL is restored after a restart).
- **Decoupling:** features navigate through `Routes` and `openTicket()`, so they don't import each other's screens.

## Theme

"Terminal dark" plus a matching light theme, both Material 3.

- **Market colours:** gain, loss, neutral, the flash tints (18% on dark, 12% on light), raised surface and divider live in a `ThemeExtension` (`TradingColors`), read as `context.tradingColors`. No widget hard-codes green or red.
- **Type and sizes:** numbers use bundled Roboto Mono (Apache 2.0, in `assets/fonts`). Rows are a comfortable 64 px with the company name under the symbol. Sizes and durations come from `AppDimens`.
- **Mode:** System, Light or Dark, saved in `app_settings`. `main()` reads it before the first frame so the app never flashes the wrong theme.

## Testing

| Level | What | How |
|---|---|---|
| Unit | `Money`, formatting, `OrderValidator`, `PlaceOrder`, `BuildPortfolioSnapshot`, `WatchlistName`, mock feed, `QuoteStore` isolation | Plain Dart; hand-written fakes for the repository interfaces. |
| Repository | Trade ledger (buy, average cost, partial and full sell, rollback, history), watchlist repository | drift on `NativeDatabase.memory()`. |
| Widget | Markets tick update and navigation; ticket inline errors, live balance warning, live value, double-tap guard and confirmation; starter watchlist, swipe-remove with Undo, duplicate name dialog; Holdings under a tick burst and its empty state | The real `TradeApp` with an in-memory database and `FakeMarketDataSource` (`test/support/test_app.dart`). |
| Performance | Frame build and raster times on Markets, Watchlists and Holdings at 100 ticks/s | `integration_test/stress_perf_test.dart` with `flutter drive --profile`; results in the README. |

A note for widget tests with drift: the in-memory database runs synchronously on the test isolate, so fake-async `pump`s are enough and `runAsync` isn't needed. Closing the database, however, waits on timers, so `TestApp.dispose` pumps the clock while the close completes.

## Swapping in a real feed

1. **Implement the feed:** write `BrokerMarketDataSource implements MarketDataSource`. It should:
   - connect to the broker WebSocket and subscribe to the instrument tokens;
   - parse packets into `Tick`s;
   - reconnect with backoff, and expose connection state for the feed chip;
   - emit nothing outside market hours.
2. **Real previous close:** load it from the broker's quote API at startup, instead of `StockCatalog.previousClose`.
3. **Wire it in:** override `marketDataSourceProvider`, for example by build flavour. Keep the mock for tests and offline demos.
4. **Handle bursts:** real feeds arrive in bursts, so have `QuoteStore` merge ticks per frame instead of setting state on each one.
5. **Token backend:** the broker API secret can't ship in the app, so a small backend exchanges it for the daily access token.

Screens, ticket, holdings and tests don't change.

Trading real money is a larger step. `TradeLedger` would become a broker order client, orders would gain states (pending, partially filled, rejected), and holdings and cash would come from the broker instead of SQLite.

## Trade-offs and known limits

- **Consolidated files:** trading's three interfaces live in one file (`trading_repositories.dart`), and their drift implementations in another (`drift_trading_repositories.dart`). The two watchlist use cases share `watchlist_use_cases.dart`. Each is small, so one file per class would be noise.
- **Not saved:** the feed rate and the holdings sort are not saved. The brief asks for saved watchlists, wallet, orders and holdings. Saving these two settings would be a two-line change through `SettingsRepository`.
- **Frame timing:** measured in a profile build on macOS under the Stress preset (100 ticks/s): no missed frames on Markets, Watchlists or Holdings, with a worst frame of 3.6 ms build and 5.9 ms raster (see the README for the table and command). It hasn't yet been measured on a low-end physical phone.
- **Eager portfolio snapshot:** once, after several hot reloads, Riverpod reported "markNeedsBuild called during build" from `PortfolioSummaryCard`, because the derived snapshot provider was first built while a row was building. `portfolioSnapshotProvider` is now a `Notifier` that listens to the quote store and pushes a new snapshot, so it is never computed lazily mid-build. A widget test drives the Holdings screen through a tick burst to guard it.
- **Versions:** go_router is 17.5 and drift 2.31, the newest that resolve on Flutter 3.38's pinned `meta`.
