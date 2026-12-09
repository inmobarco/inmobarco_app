import 'package:flutter_test/flutter_test.dart';
import 'package:inmobarco_app/core/utils/formatters.dart';

void main() {
  test('formatBytes uses KB, MB and GB with a decimal comma', () {
    expect(formatBytes(0), '0 KB');
    expect(formatBytes(1), '1 KB');
    expect(formatBytes(870400), '850 KB');
    expect(formatBytes(1024 * 1024), '1,0 MB');
    expect(formatBytes((45.3 * 1024 * 1024).round()), '45,3 MB');
    expect(formatBytes(150 * 1024 * 1024), '150 MB');
    expect(formatBytes((1.26 * 1024 * 1024 * 1024).round()), '1,3 GB');
  });
}
