import 'package:flutter_test/flutter_test.dart';
import 'package:mass_marsh_app/utils/embargo.dart';

void main() {
  test('an embargo runs one year from today, matching the server limit on month ends', () {
    expect(oneYearEmbargo(DateTime(2026, 12, 13)), '2027-12-13');
    expect(oneYearEmbargo(DateTime(2028, 2, 29)), '2029-02-28');
    expect(oneYearEmbargo(DateTime(2026, 1, 31)), '2027-01-31');
  });
}
