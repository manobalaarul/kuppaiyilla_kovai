import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../domain/entities/vehicle_driver_entity.dart';
import '../../domain/repositories/vehicle_driver_repository.dart';
import '../datasources/vehicle_driver_datasource.dart';
import '../models/vehicle_driver_model.dart';

class VehicleDriverRepositoryImpl implements VehicleDriverRepository {
  final VehicleDriverDataSource dataSource;

  VehicleDriverRepositoryImpl({required this.dataSource});

  @override
  Future<Result<VehicleDriverEntity>> registerVehicleDriver(
    VehicleDriverEntity entity,
  ) async {
    try {
      final model = VehicleDriverModel.fromEntity(entity);
      final registered = await dataSource.registerVehicleDriver(model);
      return Success(registered);
    } on Failure catch (f) {
      return FailureResult(f);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<VehicleDriverEntity>>> getRegisteredVehicles() async {
    try {
      final list = await dataSource.getRegisteredVehicles();
      return Success(list);
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
