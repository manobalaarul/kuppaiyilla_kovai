import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../models/vehicle_driver_model.dart';

abstract class VehicleDriverDataSource {
  Future<VehicleDriverModel> registerVehicleDriver(VehicleDriverModel model);
  Future<List<VehicleDriverModel>> getRegisteredVehicles();
}

class VehicleDriverDataSourceImpl implements VehicleDriverDataSource {
  final ApiService apiService;
  final SharedPreferences sharedPreferences;

  static const String _storageKey = 'registered_vehicles_list';

  VehicleDriverDataSourceImpl({
    required this.apiService,
    required this.sharedPreferences,
  });

  @override
  Future<VehicleDriverModel> registerVehicleDriver(
    VehicleDriverModel model,
  ) async {
    await Future.delayed(const Duration(milliseconds: 500));

    if (model.vehicleNumber.trim().isEmpty || model.driverName.trim().isEmpty) {
      throw const ValidationFailure(
        'Vehicle number and driver name are required',
      );
    }

    final newModel = VehicleDriverModel(
      id: 'VEH-${DateTime.now().millisecondsSinceEpoch}',
      vehicleType: model.vehicleType,
      vehicleNumber: model.vehicleNumber.toUpperCase(),
      capacityKg: model.capacityKg,
      driverName: model.driverName,
      phoneNumber: model.phoneNumber,
      registeredAt: DateTime.now(),
    );

    final currentList = await getRegisteredVehicles();
    final updatedList = [newModel, ...currentList];

    final jsonList = updatedList.map((e) => e.toJson()).toList();
    await sharedPreferences.setString(_storageKey, jsonEncode(jsonList));

    return newModel;
  }

  @override
  Future<List<VehicleDriverModel>> getRegisteredVehicles() async {
    final cached = sharedPreferences.getString(_storageKey);
    if (cached != null) {
      try {
        final List list = jsonDecode(cached);
        return list
            .map((e) => VehicleDriverModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {
        return _defaultVehicles();
      }
    }
    return _defaultVehicles();
  }

  List<VehicleDriverModel> _defaultVehicles() {
    return [
      VehicleDriverModel(
        id: 'VEH-01',
        vehicleType: 'Compactor',
        vehicleNumber: 'TN-38-BZ-4521',
        capacityKg: 5500,
        driverName: 'K. Murugan',
        phoneNumber: '+91 98421 12345',
        registeredAt: DateTime.now().subtract(const Duration(days: 2)),
      ),
      VehicleDriverModel(
        id: 'VEH-02',
        vehicleType: 'Mini Truck',
        vehicleNumber: 'TN-38-CA-8890',
        capacityKg: 1200,
        driverName: 'R. Senthil',
        phoneNumber: '+91 97510 65432',
        registeredAt: DateTime.now().subtract(const Duration(days: 5)),
      ),
    ];
  }
}
