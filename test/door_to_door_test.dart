import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mcc_monitoring/core/network/result.dart';
import 'package:mcc_monitoring/features/config/data/models/config_model.dart';
import 'package:mcc_monitoring/features/door_to_door/data/datasources/door_to_door_datasource.dart';
import 'package:mcc_monitoring/features/door_to_door/data/models/door_to_door_inspection_model.dart';
import 'package:mcc_monitoring/features/door_to_door/data/models/door_to_door_model.dart';
import 'package:mcc_monitoring/features/door_to_door/data/repositories/door_to_door_repository_impl.dart';
import 'package:mcc_monitoring/features/door_to_door/domain/entities/door_to_door_inspection_entity.dart';
import 'package:mcc_monitoring/features/door_to_door/domain/usecases/door_to_door_usecases.dart';
import 'package:mcc_monitoring/features/door_to_door/presentation/bloc/door_to_door_bloc.dart';

void main() {
  group('DoorToDoor Model & Parsing Tests', () {
    final sampleApiResponse = {
      "success": true,
      "data": {
        "items": [
          {
            "id": 2,
            "district_code": "TN04",
            "block_code": "BLK0412",
            "panchayat_code": "PNC041207",
            "habitation_code": "HA-0010",
            "street_code": "ST-0010",
            "vehicle_number": "TN01AB1234",
            "driver": "1",
            "collection_date": "2026-10-07T00:00:00.000000Z",
            "weight": "300.00",
            "team_members": ["1"],
            "created_at": "2026-10-07T07:32:09.000000Z",
            "updated_at": "2026-10-07T07:32:09.000000Z",
            "deleted_at": null,
            "storage_location_mapping": "Y",
            "shed_unit_id": null,
            "compost_unit_id": 2,
            "district": {
              "district_code": "TN04",
              "translations": {
                "en": {"name": "Coimbatore"},
                "ta": {"name": "Coimbatore"},
              },
              "is_active": true,
              "created_at": "2026-09-14T23:47:12.000000Z",
            },
            "block": {
              "block_code": "BLK0412",
              "district_code": "TN04",
              "translations": {
                "en": {"name": "Thondamuthur"},
                "ta": {"name": "Thondamuthur"},
              },
              "is_active": true,
              "created_at": "2026-09-14T23:47:20.000000Z",
            },
            "panchayat": {
              "panchayat_code": "PNC041207",
              "block_code": "BLK0412",
              "district_code": "TN04",
              "translations": {
                "en": {"name": "Perur Chettipalayam"},
                "ta": {"name": "Perur Chettipalayam"},
              },
              "is_active": true,
              "created_at": "2026-09-14T23:47:40.000000Z",
            },
            "habitation": {
              "id": 64,
              "habitation_code": "HA-0010",
              "panchayat_code": "PNC041207",
              "block_code": "BLK0412",
              "district_code": "TN04",
              "population": null,
              "households": null,
              "is_active": true,
              "translations": {
                "en": {"name": "perurchettipalayam"},
                "ta": {"name": "perurchettipalayam"},
              },
              "created_at": "2026-10-07T07:19:57.686223Z",
              "updated_at": "2026-10-07 07:19:57.686223",
            },
            "street": {
              "street_code": "ST-0010",
              "habitation_code": "HA-0010",
              "panchayat_code": "PNC041207",
              "block_code": "BLK0412",
              "district_code": "TN04",
              "translations": {
                "en": {"name": "Vinayakar Kovil Street"},
                "ta": {"name": "Vinayakar Kovil Street"},
              },
              "is_active": true,
              "created_at": "2026-10-07T07:27:24.000000Z",
            },
          },
          {
            "id": 3,
            "district_code": "DST001",
            "block_code": "BLK001",
            "panchayat_code": "PCH001",
            "habitation_code": "HAB001",
            "street_code": "STR001",
            "vehicle_number": "TN01AB1234",
            "driver": "1",
            "collection_date": "2026-10-03T00:00:00.000000Z",
            "weight": "120.50",
            "team_members": ["101", "102"],
            "created_at": "2026-10-07T07:43:23.000000Z",
            "updated_at": "2026-10-07T07:43:23.000000Z",
            "deleted_at": null,
            "storage_location_mapping": "Y",
            "shed_unit_id": null,
            "compost_unit_id": 1,
            "district": null,
            "block": null,
            "panchayat": null,
            "habitation": null,
            "street": null,
          },
        ],
        "pagination": {
          "total": 3,
          "per_page": 15,
          "current_page": 1,
          "last_page": 1,
        },
      },
      "message": "Door-to-door collections fetched successfully.",
    };

    test('parses full API response into DoorToDoorModel list', () {
      final data = sampleApiResponse['data'] as Map<String, dynamic>;
      final rawItems = data['items'] as List;

      final items = rawItems
          .map((e) => DoorToDoorModel.fromJson(e as Map<String, dynamic>))
          .toList();

      expect(items.length, 2);

      // Verify item 1
      final item1 = items[0];
      expect(item1.id, 2);
      expect(item1.districtCode, 'TN04');
      expect(item1.blockCode, 'BLK0412');
      expect(item1.panchayatCode, 'PNC041207');
      expect(item1.habitationCode, 'HA-0010');
      expect(item1.streetCode, 'ST-0010');
      expect(item1.vehicleNumber, 'TN01AB1234');
      expect(item1.driver, '1');
      expect(item1.weight, '300.00');
      expect(item1.weightAsDouble, 300.0);
      expect(item1.teamMembers, ['1']);
      expect(item1.compostUnitId, 2);
      expect(item1.storageLocationMapping, 'Y');

      // Verify translations
      expect(item1.getDistrictName('en'), 'Coimbatore');
      expect(item1.getBlockName('en'), 'Thondamuthur');
      expect(item1.getPanchayatName('en'), 'Perur Chettipalayam');
      expect(item1.getHabitationName('en'), 'perurchettipalayam');
      expect(item1.getStreetName('en'), 'Vinayakar Kovil Street');

      // Verify item 2 (with null location objects)
      final item2 = items[1];
      expect(item2.id, 3);
      expect(item2.districtCode, 'DST001');
      expect(item2.vehicleNumber, 'TN01AB1234');
      expect(item2.teamMembers, ['101', '102']);
      expect(item2.weight, '120.50');
      expect(item2.weightAsDouble, 120.5);
      expect(item2.compostUnitId, 1);

      // Verify fallbacks for null nested objects
      expect(item2.getDistrictName('en'), 'DST001');
      expect(item2.getBlockName('en'), 'BLK001');
      expect(item2.getPanchayatName('en'), 'PCH001');
      expect(item2.getHabitationName('en'), 'HAB001');
      expect(item2.getStreetName('en'), 'STR001');
    });

    test('serializes DoorToDoorModel to JSON correctly', () {
      const model = DoorToDoorModel(
        id: 10,
        districtCode: 'DST001',
        blockCode: 'BLK001',
        panchayatCode: 'PCH001',
        habitationCode: 'HAB001',
        streetCode: 'STR001',
        vehicleNumber: 'TN01AB1234',
        driver: '1',
        collectionDate: '2026-10-03',
        weight: '120.50',
        teamMembers: ['101', '102'],
        compostUnitId: 1,
        storageLocationMapping: 'Y',
      );

      final json = model.toJson();
      expect(json['id'], 10);
      expect(json['district_code'], 'DST001');
      expect(json['vehicle_number'], 'TN01AB1234');
      expect(json['driver'], '1');
      expect(json['team_members'], ['101', '102']);
      expect(json['weight'], '120.50');
      expect(json['compost_unit_id'], 1);
    });

    test('parses DoorToDoorHabitationModel correctly with translations', () {
      final sampleHabitationJson = {
        "habitation_code": "HAB04061003",
        "panchayat_code": "PNC040610",
        "block_code": "BLK0406",
        "district_code": "TN04",
        "translations": {
          "en": {"name": "Dhaliyur"},
          "ta": {"name": "தலியூர்"},
        },
      };

      final habitation = DoorToDoorHabitationModel.fromJson(
        sampleHabitationJson,
      );
      expect(habitation.habitationCode, "HAB04061003");
      expect(habitation.panchayatCode, "PNC040610");
      expect(habitation.blockCode, "BLK0406");
      expect(habitation.districtCode, "TN04");
      expect(habitation.getName('en'), "Dhaliyur");
      expect(habitation.getName('ta'), "தலியூர்");
    });

    test('parses DoorToDoorStreetModel correctly with translations', () {
      final sampleStreetJson = {
        "street_code": "ST-0010",
        "habitation_code": "HA-0010",
        "panchayat_code": "PNC041207",
        "block_code": "BLK0412",
        "district_code": "TN04",
        "translations": {
          "en": {"name": "Vinayakar Kovil Street"},
          "ta": {"name": "விநாயகர் கோவில் தெரு"},
        },
        "is_active": true,
      };

      final street = DoorToDoorStreetModel.fromJson(sampleStreetJson);
      expect(street.streetCode, "ST-0010");
      expect(street.habitationCode, "HA-0010");
      expect(street.panchayatCode, "PNC041207");
      expect(street.blockCode, "BLK0412");
      expect(street.districtCode, "TN04");
      expect(street.getName('en'), "Vinayakar Kovil Street");
      expect(street.getName('ta'), "விநாயகர் கோவில் தெரு");
    });

    test('parses DoorToDoorVehicleModel correctly with assigned driver and team', () {
      final sampleVehicleJson = {
        "id": 7,
        "vehicle_number": "TN01AB1234",
        "workers": [
          {
            "id": 25,
            "name": "kamal worker 2",
            "mobile": "9087776726"
          }
        ],
        "drivers": [
          {
            "id": 3,
            "name": "kamal",
            "mobile": "8878966626"
          }
        ]
      };

      final vehicle = DoorToDoorVehicleModel.fromJson(sampleVehicleJson);
      expect(vehicle.id, 7);
      expect(vehicle.vehicleNumber, "TN01AB1234");
      expect(vehicle.driverId, 3);
      expect(vehicle.driverName, "kamal (8878966626)");
      expect(vehicle.teamMemberIds, ["25"]);
      expect(vehicle.teamMemberNames, ["kamal worker 2 (9087776726)"]);
    });

    test('parses DoorToDoorCompostUnitOperationModel and nested CompostUnitModel correctly', () {
      final sampleOperationJson = {
        "id": 2,
        "district_code": "TN04",
        "block_code": "BLK0412",
        "panchayat_code": "PNC041207",
        "compost_unit_id": 2,
        "operation_date": "2026-10-07T00:00:00.000000Z",
        "team_members": ["1"],
        "remarks": null,
        "door_to_door_collection_id": 2,
        "total_weight_kg": "300.00",
        "compost_unit": {
          "id": 2,
          "district_code": "TN04",
          "block_code": "BLK0412",
          "panchayat_code": "PNC041207",
          "compost_unit_id": "COM-0010",
          "compost_name": "COMPOST PIT  PERURCHETTIPALAYAM",
          "start_year": 2026,
          "status": "ACTIVE"
        }
      };

      final op = DoorToDoorCompostUnitOperationModel.fromJson(sampleOperationJson);
      expect(op.id, 2);
      expect(op.districtCode, "TN04");
      expect(op.blockCode, "BLK0412");
      expect(op.panchayatCode, "PNC041207");
      expect(op.compostUnitId, 2);
      expect(op.totalWeightKg, "300.00");
      expect(op.compostUnit, isNotNull);
      expect(op.compostUnit!.id, 2);
      expect(op.compostUnit!.compostUnitCode, "COM-0010");
      expect(op.compostUnit!.compostName, "COMPOST PIT  PERURCHETTIPALAYAM");
      expect(op.compostUnit!.displayName, "COM-0010 - COMPOST PIT  PERURCHETTIPALAYAM");
    });

    test('verifies DoorToDoorModel status and editability rules', () {
      final closedJson = {
        "id": 72,
        "vehicle_number": "TN01AB1234",
        "collection_date": "2026-11-07",
        "weight": "250.00",
        "status": "close",
        "operational_status_id": 2,
      };
      final closedItem = DoorToDoorModel.fromJson(closedJson);
      expect(closedItem.status, "close");
      expect(closedItem.isClosed, isTrue);
      expect(closedItem.canEdit, isFalse);

      final openJson = {
        "id": 73,
        "vehicle_number": "TN01AB1234",
        "collection_date": "2026-11-08",
        "weight": "150.00",
        "status": "open",
        "operational_status_id": 1,
      };
      final openItem = DoorToDoorModel.fromJson(openJson);
      expect(openItem.status, "open");
      expect(openItem.isClosed, isFalse);
      expect(openItem.canEdit, isTrue);
    });

    test('parses DoorToDoorInspectionModel from prompt JSON correctly', () {
      final inspectionJson = {
        "id": 7,
        "collection_id": 72,
        "user_id": 3,
        "inspection_status": "waste_collected",
        "inspection_date": "2026-11-09T00:00:00.000000Z",
        "photo_path": "door-to-door-inspections/img7.png",
        "remarks": "Sample Test",
        "photo_url": "https://kuppaiyillakovai.com/storage/door-to-door-inspections/img7.png",
        "collection": {
          "id": 72,
          "vehicle_number": "TN01AB1234",
          "driver": "kamal",
          "collection_date": "2026-11-07T00:00:00.000000Z",
          "weight": "250.00",
          "status": "close",
        },
        "user": {
          "id": 3,
          "name": "BALAKRISHNAN",
          "username": "krish_0008"
        }
      };

      final inspection = DoorToDoorInspectionModel.fromJson(inspectionJson);
      expect(inspection.id, 7);
      expect(inspection.collectionId, 72);
      expect(inspection.inspectionStatus, "waste_collected");
      expect(inspection.formattedStatus, "Waste Collected");
      expect(inspection.remarks, "Sample Test");
      expect(inspection.collection, isNotNull);
      expect(inspection.collection!.vehicleNumber, "TN01AB1234");
      expect(inspection.collection!.status, "close");
      expect(inspection.collection!.isClosed, isTrue);
      expect(inspection.user, isNotNull);
      expect(inspection.user!.name, "BALAKRISHNAN");
    });

    test('parses DoorToDoorInspectionFormDataModel correctly', () {
      final formDataJson = {
        "id": 72,
        "vehicle_number": "TN01AB1234",
        "collection_date": "2026-11-07",
        "collection_date_formatted": "07-11-2026",
        "weight": 250,
        "weight_formatted": "250.00 kg",
        "driver_names": "kamal",
        "district_name": "Coimbatore",
        "block_name": "Anaimalai",
        "panchayat_name": "Angalakurichi",
        "street_name": "Tets street",
        "status": "close",
        "display_name": "TN01AB1234 - Tets street (07-11-2026)"
      };

      final formData = DoorToDoorInspectionFormDataModel.fromJson(formDataJson);
      expect(formData.id, 72);
      expect(formData.vehicleNumber, "TN01AB1234");
      expect(formData.collectionDateFormatted, "07-11-2026");
      expect(formData.weightFormatted, "250.00 kg");
      expect(formData.driverNames, "kamal");
      expect(formData.streetName, "Tets street");
      expect(formData.displayName, "TN01AB1234 - Tets street (07-11-2026)");
    });
  });

  group('DoorToDoor DataSource and Bloc Tests', () {
    test('DoorToDoorBloc loads items and calculates total weight', () async {
      final mockData = [
        const DoorToDoorModel(
          id: 1,
          districtCode: 'TN04',
          blockCode: 'BLK0412',
          panchayatCode: 'PNC041207',
          vehicleNumber: 'TN01AB1234',
          collectionDate: '2026-10-07',
          weight: '300.00',
        ),
        const DoorToDoorModel(
          id: 2,
          districtCode: 'DST001',
          blockCode: 'BLK001',
          panchayatCode: 'PCH001',
          vehicleNumber: 'TN02CD5678',
          collectionDate: '2026-10-06',
          weight: '120.50',
        ),
      ];

      final fakeRepo = _FakeDoorToDoorRepo(mockData);
      final getUseCase = GetDoorToDoorCollectionsUseCase(fakeRepo);
      final createUseCase = CreateDoorToDoorCollectionUseCase(fakeRepo);
      final bloc = DoorToDoorBloc(
        getDoorToDoorCollectionsUseCase: getUseCase,
        createDoorToDoorCollectionUseCase: createUseCase,
      );

      expect(bloc.state.allItems, isEmpty);
      expect(bloc.state.totalWeight, 0.0);

      bloc.add(const LoadDoorToDoorListRequested());
      await Future.delayed(const Duration(milliseconds: 50));

      expect(bloc.state.allItems.length, 2);
      expect(bloc.state.filteredItems.length, 2);
      expect(bloc.state.totalWeight, 420.5);

      // Test Search
      bloc.add(const SearchDoorToDoorEvent('TN02CD'));
      await Future.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.filteredItems.length, 1);
      expect(bloc.state.filteredItems.first.vehicleNumber, 'TN02CD5678');

      // Test Clear search
      bloc.add(const SearchDoorToDoorEvent(''));
      await Future.delayed(const Duration(milliseconds: 20));

      expect(bloc.state.filteredItems.length, 2);

      await bloc.close();
    });

    test('ConfigDoorToDoorInspectionStatus parses correctly and AppConfigModel loads them', () {
      final configJson = {
        "success": true,
        "data": {
          "name": "PB Twins Digitech",
          "version": "1.0.0",
          "env": "production",
          "master_districts": [],
          "master_blocks": [],
          "master_panchayats": [],
          "operation_status": [
            {"key": "open", "value": "Open"},
            {"key": "close", "value": "Close"}
          ],
          "door_to_door_inspection_status": [
            {
              "id": 1,
              "operation_type": "door_to_door",
              "status_code": "waste_collected",
              "status_name": "Waste Collected"
            },
            {
              "id": 2,
              "operation_type": "door_to_door",
              "status_code": "waste _collected _improperly",
              "status_name": "Waste Collected Improperly"
            },
            {
              "id": 3,
              "operation_type": "door_to_door",
              "status_code": "need_to_collect_waste",
              "status_name": "Need to Collect Waste"
            }
          ]
        }
      };

      final config = AppConfigModel.fromJson(configJson);
      expect(config.operationStatus.length, 2);
      expect(config.operationStatus.first.key, 'open');
      expect(config.doorToDoorInspectionStatus.length, 3);
      expect(config.doorToDoorInspectionStatus[0].statusCode, 'waste_collected');
      expect(config.doorToDoorInspectionStatus[0].statusName, 'Waste Collected');
      expect(config.doorToDoorInspectionStatus[0].key, 'waste_collected');
      expect(config.doorToDoorInspectionStatus[0].value, 'Waste Collected');
      expect(config.doorToDoorInspectionStatus[1].statusCode, 'waste _collected _improperly');
      expect(config.doorToDoorInspectionStatus[2].statusCode, 'need_to_collect_waste');
    });
  });
}

class _FakeDoorToDoorRepo implements DoorToDoorRepositoryImpl {
  final List<DoorToDoorModel> items;

  _FakeDoorToDoorRepo(this.items);

  @override
  DoorToDoorDataSource get dataSource => throw UnimplementedError();

  @override
  Future<Result<List<DoorToDoorModel>>> getDoorToDoorCollections({
    int page = 1,
  }) async {
    return Success(items);
  }

  @override
  Future<Result<Map<String, dynamic>>> createDoorToDoorCollection({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String habitationCode,
    required String streetCode,
    required String vehicleNumber,
    required dynamic driver,
    required List<String> teamMembers,
    required String collectionDate,
    required dynamic weight,
    String? operationalStatus,
    dynamic compostUnitId,
    dynamic shedUnitId,
    String? storageLocationMapping,
    List<dynamic> photosFiles = const [],
  }) async {
    return const Success({'message': 'Created successfully'});
  }

  @override
  Future<Result<List<DoorToDoorHabitationModel>>> getHabitations(
    dynamic panchayatId,
  ) async {
    return const Success([]);
  }

  @override
  Future<Result<List<DoorToDoorStreetModel>>> getStreets(
    String habitationCode,
  ) async {
    return const Success([]);
  }

  @override
  Future<Result<List<DoorToDoorVehicleModel>>> getVehicles({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String streetCode,
  }) async {
    return const Success([]);
  }

  @override
  Future<Result<List<DoorToDoorCompostUnitOperationModel>>> getCompostUnitOperations() async {
    return const Success([]);
  }

  @override
  Future<Result<Map<String, dynamic>>> updateDoorToDoorCollection({
    required dynamic id,
    required String collectionDate,
    required dynamic weight,
    dynamic compostUnitId,
    required String status,
    List<File> photosFiles = const [],
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
    String? streetCode,
    String? vehicleNumber,
    dynamic driver,
    List<String>? teamMembers,
  }) async {
    return const Success({'message': 'Updated successfully'});
  }

  @override
  Future<Result<List<DoorToDoorInspectionEntity>>> getDoorToDoorInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic collectionId,
  }) async {
    return const Success([]);
  }

  @override
  Future<Result<DoorToDoorInspectionFormData>> getDoorToDoorInspectionEditData(
    dynamic id,
  ) async {
    return const Success(DoorToDoorInspectionFormData(
      id: 72,
      vehicleNumber: 'TN01AB1234',
      collectionDate: '2026-11-07',
      collectionDateFormatted: '07-11-2026',
      weight: 250,
      weightFormatted: '250.00 kg',
    ));
  }

  @override
  Future<Result<Map<String, dynamic>>> submitDoorToDoorInspection({
    required dynamic collectionId,
    dynamic inspectionId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  }) async {
    return const Success({'message': 'Inspection saved successfully'});
  }
}
