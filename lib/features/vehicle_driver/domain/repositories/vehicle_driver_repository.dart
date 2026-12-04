import '../../../../core/network/result.dart';
import '../entities/vehicle_driver_entity.dart';

abstract class VehicleDriverRepository {
  Future<Result<VehicleDriverEntity>> registerVehicleDriver(
    VehicleDriverEntity entity,
  );
  Future<Result<List<VehicleDriverEntity>>> getRegisteredVehicles();
}
