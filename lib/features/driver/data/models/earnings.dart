class Earnings {
  const Earnings({
    required this.deliveries,
    required this.earnings,
    required this.cashCollected,
    required this.distanceKm,
  });

  final int deliveries;
  final double earnings;
  final double cashCollected;
  final double distanceKm;

  factory Earnings.fromJson(Map<dynamic, dynamic> json) => Earnings(
        deliveries: json['deliveries'] as int? ?? 0,
        earnings: (json['earnings'] as num? ?? 0).toDouble(),
        cashCollected: (json['cashCollected'] as num? ?? 0).toDouble(),
        distanceKm: (json['distanceKm'] as num? ?? 0).toDouble(),
      );
}
