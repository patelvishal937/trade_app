# Trade

A paper-trading app for ten NSE stocks, written in Flutter. It has live prices, watchlists, buy/sell tickets, holdings with live P&L, and order history. Everything runs on the device: prices come from a built-in mock feed, and cash, holdings, orders and watchlists are stored in a local SQLite database.

## Run it

```bash
flutter pub get
flutter run
```

You don't need any keys, servers or code generation. Generated database code is committed.

- **Tested with:** Flutter 3.38.5 and Dart 3.10.4 with Xcode 27, on the iOS Simulator (iPhone 17 Pro, iOS 26), an Android emulator, and macOS (Apple silicon).
- **Platforms:** iOS 15+, Android and macOS 12+. Web isn't supported, because the database uses native SQLite.
- **Starting state:** a fresh install starts with ₹10,00,000 cash and a starter watchlist ("My watchlist": RELIANCE, TCS, INFY, HDFCBANK, ICICIBANK).

### iOS and macOS on Xcode 27

A few project settings are already made so `flutter run` works on current Xcode:

- The deployment targets are iOS 15.0 and macOS 12.0, the lowest Xcode 27 accepts.
- Simulator builds and macOS builds exclude `x86_64`. Xcode 27's `lipo` rejects the two-architecture check Flutter runs, and Apple-silicon machines only need `arm64`. Because of this, use `flutter run -d <simulator>`. `flutter build ios --simulator` still asks for both architectures and fails on Xcode 27 until Flutter fixes the check. On an Intel Mac, remove the `EXCLUDED_ARCHS` lines from `ios/Podfile`, `macos/Podfile` and the two Runner projects.
- The macOS app has the `network.client` entitlement in debug and profile, which `flutter drive` needs to connect to the app.

## Features

| Area | What you can do |
|---|---|
| **Markets** | See all 10 stocks with live price, change and % change. A price flashes green or red when it ticks. The feed chip shows the rate and opens Settings. Tap a row to trade it. |
| **Watchlists** | Create, rename and delete lists (names are unique and case-insensitive, up to 30 characters). Add stocks from a picker, drag to reorder, and swipe to remove with Undo. Everything is saved. Tap a stock to trade it. |
| **Buy / Sell ticket** | See the live LTP and an estimated value that follows the price. Errors show inline: bad quantity, not enough cash, not enough shares. The order fills at the LTP at the moment you tap. A double tap places one order. Then you see a confirmation screen. |
| **Holdings** | Each row shows quantity, average cost, LTP, current value and unrealised P&L, all live. The summary card is the exact sum of the rows. Sort by P&L (default, highest first), symbol, or value. There's an empty state that links to Markets. |
| **Orders** | Shows the cash balance and every filled order, newest first, with realised P&L on sells. |
| **Settings** | Theme (System, Light or Dark, saved). Market feed: on/off, a slider from 0.5 to 20 ticks/sec per stock, and presets Normal (2), Busy (5) and Stress (10, which is 100 updates/sec in total). |

## The prices are simulated

Prices are **not real market data**. `MockMarketDataSource` runs a seeded random walk:

- Each stock starts from a fixed "previous close" in `StockCatalog`. These are ballpark figures, not real closes.
- Each tick moves the price by up to ±0.3%, rounded to the ₹0.05 tick size.
- A price stays within ±20% of its previous close.

Prices restart from the previous close on each launch.

The screens never talk to the mock directly. They read prices through the `MarketDataSource` interface and one `QuoteStore`. To use real prices (for example a broker WebSocket such as Kite Connect or Upstox), write one class that implements `MarketDataSource` and provide it through `marketDataSourceProvider`. It would need to handle connect/subscribe, parsing, reconnect, market hours, and fetching the real previous close. Nothing else changes. A broker's API secret must stay on a server, so a real feed also needs a small backend to issue the access token. See [ARCHITECTURE.md](ARCHITECTURE.md#swapping-in-a-real-feed).

## Key decisions

- **Money is integer paise**, never `double`. `Money` handles arithmetic. Percentages are integer basis points with half-up rounding. ₹0.10 + ₹0.20 is always exactly ₹0.30.
- **Holdings store total invested money, not average price.** Average cost is calculated when needed, so repeated buys never pile up rounding error. Partial sells release invested money in proportion, and selling the whole position releases it exactly.
- **Orders are atomic.** One drift transaction moves the cash, changes the holding and records the order, and re-checks balance and shares inside the transaction. Either all three happen or none do.
- **One price source.** Every screen reads `quoteProvider(symbol)`, which comes from a single `QuoteStore`. A tick on one stock rebuilds only that stock's price widgets. A test checks this.
- **Riverpod 3 without code generation**, go_router 17 with a `StatefulShellRoute` (each tab keeps its own stack), and drift for SQLite.

The reasoning behind each choice is in [ARCHITECTURE.md](ARCHITECTURE.md).

## Project layout

```
lib/
  app/          app widget, router, bottom-navigation shell
  core/         money, errors, theme, database, settings, shared widgets, routes
  market/       price feed, quote store, shared quote row
  features/
    markets/    the Markets tab
    watchlist/  domain · data · application · presentation
    trading/    domain · data · application · presentation (ticket, confirmation, orders)
    portfolio/  domain · data · application · presentation (holdings)
test/           unit, repository and widget tests, mirroring lib/
```

## Tests

```bash
flutter test
```

- **Unit tests:** `Money` and its formatting, the mock feed, quote isolation per stock, order validation, `PlaceOrder`, `BuildPortfolioSnapshot`, and watchlist name rules.
- **Repository tests** on an in-memory SQLite database: buys, average cost, partial and full sells, rollback when funds are short or a sell is too large, order history, and watchlist create, rename, reorder and delete.
- **Widget tests** that run the real app with an in-memory database and a scripted feed: Markets updates on a tick; inline ticket errors and the live balance warning; the estimated value follows the price; a double tap places one order; swipe-remove and Undo; duplicate watchlist names; Holdings under a burst of ticks, and its empty state.

There are 76 tests in total, and all pass.

### Performance under the Stress preset

`integration_test/stress_perf_test.dart` runs the app in profile mode with the feed at 10 ticks/sec per stock (100 updates/sec in total). It holds five positions and records 10 seconds each on Markets, Watchlists and Holdings:

```bash
flutter drive --profile -d macos --driver=test_driver/perf_driver.dart --target=integration_test/stress_perf_test.dart
```

The summaries are written to `build/*_stress.timeline_summary.json`. Results on an Apple-silicon Mac (profile build, macOS):

| Screen | Frames | Build avg / p90 / p99 (ms) | Raster avg / p90 / p99 (ms) | Missed 16 ms budget |
|---|---|---|---|---|
| Markets | 120 | 1.64 / 2.64 / 3.23 | 1.23 / 1.85 / 3.29 | 0 |
| Watchlists | 152 | 1.32 / 2.25 / 3.09 | 1.21 / 1.60 / 3.07 | 0 |
| Holdings | 150 | 0.31 / 0.58 / 0.82 | 0.25 / 0.30 / 0.60 | 0 |

The worst frame on any screen was 3.6 ms to build and 5.9 ms to raster, well under the 16 ms budget. Only the changed price cells rebuild on each tick, because each row watches its own `quoteProvider(symbol)`. A desktop GPU is faster than a phone, so expect higher times on a low-end Android device. The same test runs there with `-d <device>`.

Static analysis:

```bash
dart analyze lib test
```

(`flutter analyze` crashed on this machine's SDK. `dart analyze` runs the same lints.)

## Changing the database schema

The drift code generated from `lib/core/database/tables.dart` is committed. After you change the tables, regenerate it:

```bash
dart run build_runner build --delete-conflicting-outputs --force-jit
```

`--force-jit` is required with this toolchain, because build_runner's default AOT mode fails with "dart compile does not support build hooks". If the schema changes after release, bump `schemaVersion` and add a migration in `app_database.dart`.

## Not in scope

These are deliberately not built:

- Limit or stop orders
- Charts
- Real-money trading
- Login
- Real market data

`OrderRequest` and the `TradeLedger` / `MarketDataSource` interfaces are where those would plug in.
