import 'package:dartz/dartz.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/network/api_client.dart';
import '../models/assignment.dart';
import '../models/driver_profile.dart';
import '../models/earnings.dart';

typedef Result<T> = Future<Either<AppFailure, T>>;

/// The nine `api/delivery/me` endpoints.
class DriverRepository {
  DriverRepository(this._api);

  final ApiClient _api;
  static const _root = 'api/delivery/me';

  Result<DriverProfile> profile() => _api.send(
        'GET',
        _root,
        parse: (d) => DriverProfile.fromJson(d as Map),
      );

  Result<DriverProfile> setShift(ShiftStatus status) => _api.send(
        'PUT',
        '$_root/shift',
        body: {'status': status.index},
        parse: (d) => DriverProfile.fromJson(d as Map),
      );

  Result<Unit> updateLocation(double latitude, double longitude) => _api.send(
        'POST',
        '$_root/location',
        body: {'latitude': latitude, 'longitude': longitude},
        parse: (_) => unit,
      );

  Result<List<Assignment>> assignments() => _api.send(
        'GET',
        '$_root/assignments',
        parse: (d) => [
          for (final item in d as List) Assignment.fromJson(item as Map),
        ],
      );

  Result<Assignment> act(String id, DriverAction action, {String? note}) =>
      _change('$id/actions/${action.route}', {'note': note});

  Result<Assignment> complete(String id, String code, double cash) =>
      _change('$id/complete', {'code': code, 'cashCollected': cash});

  Result<Assignment> fail(String id, FailureReason reason, String? note) =>
      _change('$id/fail', {'reason': reason.index, 'note': note});

  Result<Earnings> earnings(DateTime from, DateTime to) => _api.send(
        'GET',
        '$_root/earnings',
        query: {
          'from': from.toUtc().toIso8601String(),
          'to': to.toUtc().toIso8601String(),
        },
        parse: (d) => Earnings.fromJson(d as Map),
      );

  Result<Assignment> _change(String path, Object body) => _api.send(
        'POST',
        '$_root/assignments/$path',
        body: body,
        parse: (d) => Assignment.fromJson(d as Map),
      );
}
