/// The API stores UTC but may omit the zone suffix.
DateTime parseServerTime(String value) {
  final hasZone = RegExp(r'(Z|[+-]\d\d:?\d\d)$').hasMatch(value);
  return DateTime.parse(hasZone ? value : '${value}Z');
}

String money(num value) => '${value.toStringAsFixed(2)} ج.م';

String km(num value) => '${value.toStringAsFixed(1)} كم';
