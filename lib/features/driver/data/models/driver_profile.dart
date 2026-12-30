enum ShiftStatus { offline, online, onBreak }

class DriverProfile {
  const DriverProfile({
    required this.name,
    required this.phone,
    required this.shift,
    required this.isSuspended,
    required this.suspensionReason,
    required this.activeOrders,
    required this.maxActiveOrders,
    required this.cashInHand,
    required this.cashLimit,
  });

  final String name;
  final String? phone;
  final ShiftStatus shift;
  final bool isSuspended;
  final String? suspensionReason;
  final int activeOrders;
  final int maxActiveOrders;
  final double cashInHand;
  final double cashLimit;

  factory DriverProfile.fromJson(Map<dynamic, dynamic> json) => DriverProfile(
        name: json['name'] as String? ?? '',
        phone: json['phone'] as String?,
        shift: switch (json['shift']) {
          'Online' => ShiftStatus.online,
          'OnBreak' => ShiftStatus.onBreak,
          _ => ShiftStatus.offline,
        },
        isSuspended: json['isSuspended'] as bool? ?? false,
        suspensionReason: json['suspensionReason'] as String?,
        activeOrders: json['activeOrders'] as int? ?? 0,
        maxActiveOrders: json['maxActiveOrders'] as int? ?? 0,
        cashInHand: (json['cashInHand'] as num? ?? 0).toDouble(),
        cashLimit: (json['cashLimit'] as num? ?? 0).toDouble(),
      );
}
