const String testTodayOverride = String.fromEnvironment('TEST_TODAY');

DateTime get membershipToday {
  final DateTime date;
  if (testTodayOverride.isEmpty) {
    date = DateTime.now();
  } else {
    date = DateTime.parse(testTodayOverride);
  }
  return DateTime(date.year, date.month, date.day);
}

bool isMembershipExpired(Object? expiryValue, {DateTime? today}) {
  if (expiryValue == null) return false;

  final expiry = DateTime.tryParse(expiryValue.toString())?.toLocal();
  if (expiry == null) return false;

  final expiryDay = DateTime(expiry.year, expiry.month, expiry.day);
  final referenceDay = today ?? membershipToday;
  final normalizedToday = DateTime(
    referenceDay.year,
    referenceDay.month,
    referenceDay.day,
  );
  return expiryDay.isBefore(normalizedToday);
}
