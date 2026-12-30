import 'package:dartz/dartz.dart';

import '../../../../core/errors/app_failure.dart';
import '../../../../core/services/location_service.dart';
import 'driver_repository.dart';

typedef Position = ({double latitude, double longitude});

/// Reads the GPS and sends the fix to the server.
class LocationReporter {
  LocationReporter(this._location, this._repository);

  final LocationService _location;
  final DriverRepository _repository;

  Result<Position> report() async {
    try {
      final position = await _location.current();
      final sent = await _repository.updateLocation(
        position.latitude,
        position.longitude,
      );
      return sent.fold<Either<AppFailure, Position>>(
        Left.new,
        (_) => Right(position),
      );
    } catch (error) {
      return Left(AppFailure.from(error));
    }
  }
}
