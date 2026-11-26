import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/utils/colombia_time.dart';

void main() {
  test('today in Colombia is UTC minus five hours', () {
    // 03:00 UTC del martes = 22:00 del lunes en Colombia.
    expect(
      colombiaToday(DateTime.utc(2026, 11, 24, 3)),
      DateTime.utc(2026, 11, 23),
    );
    expect(
      colombiaToday(DateTime.utc(2026, 11, 24, 5)),
      DateTime.utc(2026, 11, 24),
    );
  });

  test('wall time keeps the Colombian hour for display', () {
    final wall = colombiaWallTime(DateTime.utc(2026, 11, 26, 16, 13));
    expect(wall.hour, 11);
    expect(wall.minute, 13);
  });

  test('mondayOf returns the ISO week start', () {
    expect(mondayOf(DateTime.utc(2026, 11, 23)), DateTime.utc(2026, 11, 23));
    expect(mondayOf(DateTime.utc(2026, 11, 28)), DateTime.utc(2026, 11, 23));
    expect(mondayOf(DateTime.utc(2026, 11, 29)), DateTime.utc(2026, 11, 23));
    expect(mondayOf(DateTime.utc(2026, 12, 2)), DateTime.utc(2026, 11, 30));
  });
}
