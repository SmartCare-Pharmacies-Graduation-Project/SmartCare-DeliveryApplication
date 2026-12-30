import '../../../../core/utils/formatters.dart';

enum AssignmentStatus {
  offered('عرض جديد'),
  accepted('في الطريق للصيدلية'),
  arrivedAtStore('عند الصيدلية'),
  pickedUp('في الطريق للعميل'),
  arrivedAtCustomer('عند العميل'),
  delivered('تم التسليم'),
  closed('مغلق');

  const AssignmentStatus(this.label);
  final String label;

  bool get isActive => index <= arrivedAtCustomer.index;

  static AssignmentStatus parse(String? value) => values.firstWhere(
        (s) => s.name.toLowerCase() == value?.toLowerCase(),
        orElse: () => closed,
      );
}

/// Values match the backend `DriverAction` route segment.
enum DriverAction {
  accept('Accept'),
  reject('Reject'),
  arrivedAtStore('ArrivedAtStore'),
  pickedUp('PickedUp'),
  arrivedAtCustomer('ArrivedAtCustomer'),
  release('Release');

  const DriverAction(this.route);
  final String route;

  bool get needsFreshLocation =>
      this == arrivedAtStore || this == arrivedAtCustomer;
}

/// Index is the backend `DeliveryFailureReason` value.
enum FailureReason {
  customerUnreachable('العميل مش بيرد'),
  customerRefused('العميل رفض الاستلام'),
  wrongAddress('العنوان غلط'),
  damagedPackage('العبوة تالفة'),
  other('سبب آخر');

  const FailureReason(this.label);
  final String label;
}

class Place {
  const Place({this.name, this.address, this.latitude, this.longitude});

  final String? name;
  final String? address;
  final double? latitude;
  final double? longitude;

  bool get hasPosition => latitude != null && longitude != null;
}

class Assignment {
  const Assignment({
    required this.id,
    required this.orderId,
    required this.status,
    required this.distanceKm,
    required this.earning,
    required this.cashToCollect,
    required this.offerExpiresAt,
    required this.store,
    required this.customer,
    required this.customerPhone,
    required this.addressNotes,
    required this.items,
  });

  final String id;
  final String orderId;
  final AssignmentStatus status;
  final double distanceKm;
  final double earning;
  final double cashToCollect;
  final DateTime offerExpiresAt;
  final Place store;

  /// Empty until the offer is accepted.
  final Place customer;
  final String? customerPhone;
  final String? addressNotes;
  final List<({String name, int quantity})> items;

  String get shortOrderId => orderId.split('-').first.toUpperCase();

  factory Assignment.fromJson(Map<dynamic, dynamic> json) {
    double? number(String key) => (json[key] as num?)?.toDouble();
    return Assignment(
      id: json['id'] as String,
      orderId: json['orderId'] as String,
      status: AssignmentStatus.parse(json['status'] as String?),
      distanceKm: number('distanceKm') ?? 0,
      earning: number('earning') ?? 0,
      cashToCollect: number('cashToCollect') ?? 0,
      offerExpiresAt: parseServerTime(json['offerExpiresAt'] as String),
      store: Place(
        name: json['storeName'] as String?,
        address: json['storeAddress'] as String?,
        latitude: number('storeLatitude'),
        longitude: number('storeLongitude'),
      ),
      customer: Place(
        name: json['customerName'] as String?,
        address: json['address'] as String?,
        latitude: number('latitude'),
        longitude: number('longitude'),
      ),
      customerPhone: json['customerPhone'] as String?,
      addressNotes: json['addressNotes'] as String?,
      items: [
        for (final item in json['items'] as List? ?? const [])
          (name: item['name'] as String, quantity: item['quantity'] as int),
      ],
    );
  }
}
