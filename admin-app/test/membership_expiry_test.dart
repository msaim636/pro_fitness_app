import 'package:flutter_test/flutter_test.dart';
import 'package:pro_fitness_admin_app/core/membership_expiry.dart';

void main() {
  group('isMembershipExpired', () {
    final today = DateTime(2026, 12, 13);

    test('expires the day after the membership expiry date', () {
      expect(isMembershipExpired('2026-12-12T23:59:00', today: today), isTrue);
      expect(isMembershipExpired('2026-12-13T00:00:00', today: today), isFalse);
      expect(isMembershipExpired('2026-12-14T00:00:00', today: today), isFalse);
    });

    test('does not expire members without a valid expiry date', () {
      expect(isMembershipExpired(null, today: today), isFalse);
      expect(isMembershipExpired('not-a-date', today: today), isFalse);
    });
  });
}
