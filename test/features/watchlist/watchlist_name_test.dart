import 'package:flutter_test/flutter_test.dart';
import 'package:trade_app/features/watchlist/domain/watchlist_name.dart';

void main() {
  String? error(String raw, [List<String> existing = const []]) =>
      WatchlistName.validate(raw, existingNames: existing).failureOrNull?.message;

  test('trims and collapses spaces', () {
    expect(WatchlistName.validate('  Long   term  ', existingNames: const []).valueOrNull, 'Long term');
  });

  test('rejects a blank name', () {
    expect(error(''), 'Enter a name');
    expect(error('    '), 'Enter a name');
  });

  test('allows 30 characters, rejects 31', () {
    expect(error('a' * 30), isNull);
    expect(error('a' * 31), 'Keep the name to 30 characters or fewer');
  });

  test('rejects a duplicate regardless of case', () {
    expect(error('banks', ['Banks']), 'You already have a watchlist called "banks"');
    expect(error('IT', ['Banks']), isNull);
  });
}
