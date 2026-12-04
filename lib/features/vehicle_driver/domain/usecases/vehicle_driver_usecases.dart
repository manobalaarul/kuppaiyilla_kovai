import '../../../../core/network/result.dart';
import '../entities/vehicle_driver_entity.dart';
import '../repositories/vehicle_driver_repository.dart';

class RegisterVehicleDriverUseCase {
  final VehicleDriverRepository repository;
  RegisterVehicleDriverUseCase(this.repository);

  Future<Result<VehicleDriverEntity>> call(VehicleDriverEntity entity) {
    return repository.registerVehicleDriver(entity);
  }
}

class GetRegisteredVehiclesUseCase {
  final VehicleDriverRepository repository;
  GetRegisteredVehiclesUseCase(this.repository);

  Future<Result<List<VehicleDriverEntity>>> call() {
    return repository.getRegisteredVehicles();
  }
}
