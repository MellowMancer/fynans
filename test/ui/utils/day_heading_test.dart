import 'package:flutter_test/flutter_test.dart';
import 'package:fynans/ui/utils/formatters.dart';

void main() {
  final today = DateTime(2026, 12, 13, 9);

  test('a day heading says Today, Yesterday, or the weekday and date', () {
    expect(Fmt.dayHeading(DateTime(2026, 12, 13, 23), today), 'Today');
    expect(Fmt.dayHeading(DateTime(2026, 12, 12, 1), today), 'Yesterday');
    expect(Fmt.dayHeading(DateTime(2026, 12, 11), today), 'Fri, 11 Dec');
    expect(Fmt.dayHeading(DateTime(2025, 12, 11), today), 'Thu, 11 Dec 2025');
  });
}
