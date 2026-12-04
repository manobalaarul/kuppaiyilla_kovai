import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../../../core/storage/offline_sync_service.dart';
import '../models/door_to_door_inspection_model.dart';
import '../models/door_to_door_model.dart';

abstract class DoorToDoorDataSource {
  Future<Result<List<DoorToDoorModel>>> getDoorToDoorCollections({int page = 1});

  Future<Result<List<DoorToDoorHabitationModel>>> getHabitations(dynamic panchayatId);

  Future<Result<List<DoorToDoorStreetModel>>> getStreets(String habitationCode);

  Future<Result<List<DoorToDoorVehicleModel>>> getVehicles({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String streetCode,
  });

  Future<Result<List<DoorToDoorCompostUnitOperationModel>>> getCompostUnitOperations();

  Future<Result<List<DoorToDoorSegregationShedOperationModel>>>
  getSegregationShedUnitOperations({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  });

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
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    String? storageLocationMapping,
    int? commercialCount,
    int? residentialHouseCount,
    List<File> photosFiles = const [],
  });

  Future<Result<Map<String, dynamic>>> updateDoorToDoorCollection({
    required dynamic id,
    required String collectionDate,
    required dynamic weight,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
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
    int? commercialCount,
    int? residentialHouseCount,
  });

  Future<Result<List<DoorToDoorInspectionModel>>> getDoorToDoorInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic collectionId,
  });

  Future<Result<DoorToDoorInspectionFormDataModel>> getDoorToDoorInspectionEditData(
    dynamic id,
  );

  Future<Result<Map<String, dynamic>>> submitDoorToDoorInspection({
    dynamic collectionId,
    dynamic inspectionId,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
    String? streetCode,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  });
}

class DoorToDoorDataSourceImpl implements DoorToDoorDataSource {
  final ApiService apiService;
  final SharedPreferences? sharedPreferences;
  final OfflineSyncService? offlineSyncService;

  static const String _cacheKey = 'mcc_door_to_door_cache';
  static const String _segregationShedOpsCacheKey =
      'mcc_door_to_door_segregation_shed_ops_cache';

  DoorToDoorDataSourceImpl({
    required this.apiService,
    this.sharedPreferences,
    this.offlineSyncService,
  });

  @override
  Future<Result<List<DoorToDoorModel>>> getDoorToDoorCollections({int page = 1}) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.doorToDoor,
        queryParams: {'page': page.toString()},
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        List rawList = [];

        if (data is Map<String, dynamic> && data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data is List) {
          rawList = data;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map((e) => DoorToDoorModel.fromJson(e as Map<String, dynamic>))
            .toList();

        // Update local cache if available
        if (sharedPreferences != null && page == 1) {
          final jsonList = items.map((e) => e.toJson()).toList();
          await sharedPreferences!.setString(_cacheKey, jsonEncode(jsonList));
        }

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        // Fallback to cache on network failure
        final cached = _getCachedCollections();
        if (cached.isNotEmpty) {
          return Success(cached);
        }
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load door to door collections'),
      );
    } catch (e) {
      final cached = _getCachedCollections();
      if (cached.isNotEmpty) {
        return Success(cached);
      }
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DoorToDoorHabitationModel>>> getHabitations(dynamic panchayatId) async {
    try {
      final res = await apiService.get(ApiEndpoints.habitations(panchayatId));
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        if (body['data'] is List) {
          rawList = body['data'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final habitations = rawList
            .map((e) => DoorToDoorHabitationModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return Success(habitations);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load habitations'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DoorToDoorStreetModel>>> getStreets(String habitationCode) async {
    try {
      final res = await apiService.get(ApiEndpoints.streets(habitationCode));
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        if (body['data'] is List) {
          rawList = body['data'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final streets = rawList
            .map((e) => DoorToDoorStreetModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return Success(streets);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load streets'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DoorToDoorVehicleModel>>> getVehicles({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required String streetCode,
  }) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.doorToDoorVehicles,
        queryParams: {
          'district_code': districtCode,
          'block_code': blockCode,
          'panchayat_code': panchayatCode,
          'street_code': streetCode,
        },
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        if (body['data'] is List) {
          rawList = body['data'] as List;
        } else if (body['data'] is Map<String, dynamic> &&
            body['data']['items'] is List) {
          rawList = body['data']['items'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        } else if (body['vehicles'] is List) {
          rawList = body['vehicles'] as List;
        }

        final vehicles = rawList
            .map((e) => DoorToDoorVehicleModel.fromJson(
                  e is Map<String, dynamic>
                      ? e
                      : {'vehicle_number': e.toString()},
                ))
            .where((v) => v.vehicleNumber.isNotEmpty)
            .toList();

        return Success(vehicles);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load vehicles'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  static const String _compostOpsCacheKey = 'mcc_compost_unit_operations_cache';

  @override
  Future<Result<List<DoorToDoorCompostUnitOperationModel>>> getCompostUnitOperations() async {
    try {
      final res = await apiService.get(ApiEndpoints.compostUnitOperations);
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        if (body['data'] is Map<String, dynamic> &&
            (body['data'] as Map<String, dynamic>)['items'] is List) {
          rawList = (body['data'] as Map<String, dynamic>)['items'] as List;
        } else if (body['data'] is List) {
          rawList = body['data'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map((e) => DoorToDoorCompostUnitOperationModel.fromJson(e as Map<String, dynamic>))
            .toList();

        if (sharedPreferences != null && items.isNotEmpty) {
          final jsonList = items.map((e) => e.toJson()).toList();
          await sharedPreferences!.setString(_compostOpsCacheKey, jsonEncode(jsonList));
        }

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _getCachedCompostOperations();
        if (cached.isNotEmpty) {
          return Success(cached);
        }
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load compost unit operations'));
    } catch (e) {
      final cached = _getCachedCompostOperations();
      if (cached.isNotEmpty) {
        return Success(cached);
      }
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DoorToDoorSegregationShedOperationModel>>>
  getSegregationShedUnitOperations({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
  }) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.segregationShedUnitOperations,
        queryParams: {
          'district_code': districtCode ?? '',
          'block_code': blockCode ?? '',
          'panchayat_code': panchayatCode ?? '',
          'shed_unit_id': '',
          'status': '',
          'date_range': '',
        },
      );
      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        if (body['data'] is Map<String, dynamic> &&
            (body['data'] as Map<String, dynamic>)['items'] is List) {
          rawList = (body['data'] as Map<String, dynamic>)['items'] as List;
        } else if (body['data'] is List) {
          rawList = body['data'] as List;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(DoorToDoorSegregationShedOperationModel.fromJson)
            .toList();

        if (sharedPreferences != null && items.isNotEmpty) {
          final jsonList = items.map((e) => e.toJson()).toList();
          await sharedPreferences!.setString(
            _segregationShedOpsCacheKey,
            jsonEncode(jsonList),
          );
        }

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        final cached = _getCachedSegregationShedOperations();
        if (cached.isNotEmpty) {
          return Success(cached);
        }
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load segregation shed unit operations'),
      );
    } catch (e) {
      final cached = _getCachedSegregationShedOperations();
      if (cached.isNotEmpty) {
        return Success(cached);
      }
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  List<DoorToDoorSegregationShedOperationModel>
  _getCachedSegregationShedOperations() {
    if (sharedPreferences == null) return [];
    final jsonStr = sharedPreferences!.getString(_segregationShedOpsCacheKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final list = jsonDecode(jsonStr) as List;
      return list
          .whereType<Map<String, dynamic>>()
          .map(DoorToDoorSegregationShedOperationModel.fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  List<DoorToDoorCompostUnitOperationModel> _getCachedCompostOperations() {
    if (sharedPreferences == null) return [];
    final jsonStr = sharedPreferences!.getString(_compostOpsCacheKey);
    if (jsonStr == null || jsonStr.isEmpty) return [];
    try {
      final list = jsonDecode(jsonStr) as List;
      return list
          .map((e) => DoorToDoorCompostUnitOperationModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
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
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    String? storageLocationMapping,
    int? commercialCount,
    int? residentialHouseCount,
    List<File> photosFiles = const [],
  }) async {
    final weightVal =
        weight is num ? weight : (double.tryParse(weight.toString()) ?? 0.0);

    // Form-data payload matching Postman {{BASE_URL}}/door-to-door/create
    final fields = <String, String>{
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'habitation_code': habitationCode,
      'street_code': streetCode,
      'vehicle_number': vehicleNumber,
      if (driver != null && driver.toString().isNotEmpty)
        'driver': driver.toString(),
      'collection_date': collectionDate,
      'weight': weightVal.toString(),
      if (operationalStatus != null && operationalStatus.isNotEmpty)
        'operational_status': operationalStatus,
      if (operationTargetType != null && operationTargetType.isNotEmpty)
        'operation_target_type': operationTargetType,
      if (compostUnitId != null && compostUnitId.toString().isNotEmpty)
        'compost_unit_id': compostUnitId.toString(),
      if (shedUnitId != null && shedUnitId.toString().isNotEmpty)
        'segregation_shed_unit_id': shedUnitId.toString(),
      if (dumpsiteId != null && dumpsiteId.toString().isNotEmpty)
        'dumpsite_id': dumpsiteId.toString(),
      if (storageLocationMapping != null && storageLocationMapping.isNotEmpty)
        'storage_location_mapping': storageLocationMapping,
      if (commercialCount != null)
        'commercial_count': commercialCount.toString(),
      if (residentialHouseCount != null)
        'residential_house_count': residentialHouseCount.toString(),
    };

    final stringEntries = <MapEntry<String, String>>[];
    for (int i = 0; i < teamMembers.length; i++) {
      stringEntries.add(MapEntry('team_members[]', teamMembers[i]));
      fields['team_members[$i]'] = teamMembers[i];
    }
    if (teamMembers.isNotEmpty) {
      fields['team_members[]'] = teamMembers.first;
    }

    final fileEntries = <MapEntry<String, File>>[];
    for (final file in photosFiles) {
      if (file.existsSync()) {
        fileEntries.add(MapEntry('photos[]', file));
      }
    }

    final offlinePayload = <String, dynamic>{
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'habitation_code': habitationCode,
      'street_code': streetCode,
      'vehicle_number': vehicleNumber,
      if (driver != null && driver.toString().isNotEmpty)
        'driver': driver.toString(),
      'team_members': teamMembers,
      'collection_date': collectionDate,
      'weight': weightVal,
      if (operationalStatus != null && operationalStatus.isNotEmpty)
        'operational_status': operationalStatus,
      if (operationTargetType != null && operationTargetType.isNotEmpty)
        'operation_target_type': operationTargetType,
      if (compostUnitId != null) 'compost_unit_id': compostUnitId,
      if (shedUnitId != null) 'segregation_shed_unit_id': shedUnitId,
      if (dumpsiteId != null) 'dumpsite_id': dumpsiteId,
      if (storageLocationMapping != null)
        'storage_location_mapping': storageLocationMapping,
      if (commercialCount != null) 'commercial_count': commercialCount,
      if (residentialHouseCount != null)
        'residential_house_count': residentialHouseCount,
    };

    // Send as form-data (multipart/form-data as in Postman)
    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.doorToDoorCreate,
        fields: fields,
        fileEntries: fileEntries,
        stringEntries: stringEntries,
      );

      if (res is Success<Map<String, dynamic>>) {
        if (res.data['success'] == false ||
            res.data['status'] == false ||
            res.data['status'] == 'error' ||
            res.data['status'] == 'failed') {
          final msg = res.data['message']?.toString() ??
              res.data['error']?.toString() ??
              'Validation error';
          return FailureResult(ValidationFailure(msg));
        }
        return res;
      }

      if (res is FailureResult<Map<String, dynamic>>) {
        // If multipart fails and there are no photos, attempt standard JSON POST
        if (fileEntries.isEmpty) {
          final jsonRes = await apiService.post(
            ApiEndpoints.doorToDoorCreate,
            data: offlinePayload,
          );
          if (jsonRes is Success<Map<String, dynamic>>) {
            return jsonRes;
          }
        }

        return res;
      }
      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateDoorToDoorCollection({
    required dynamic id,
    required String collectionDate,
    required dynamic weight,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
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
    int? commercialCount,
    int? residentialHouseCount,
  }) async {
    final weightVal =
        weight is num ? weight : (double.tryParse(weight.toString()) ?? 0.0);

    final fields = <String, String>{
      'collection_date': collectionDate,
      'weight': weightVal.toString(),
      'status': status,
      if (operationTargetType != null && operationTargetType.isNotEmpty)
        'operation_target_type': operationTargetType,
      if (compostUnitId != null && compostUnitId.toString().isNotEmpty)
        'compost_unit_id': compostUnitId.toString(),
      if (shedUnitId != null && shedUnitId.toString().isNotEmpty)
        'segregation_shed_unit_id': shedUnitId.toString(),
      if (dumpsiteId != null && dumpsiteId.toString().isNotEmpty)
        'dumpsite_id': dumpsiteId.toString(),
      if (districtCode != null && districtCode.isNotEmpty)
        'district_code': districtCode,
      if (blockCode != null && blockCode.isNotEmpty)
        'block_code': blockCode,
      if (panchayatCode != null && panchayatCode.isNotEmpty)
        'panchayat_code': panchayatCode,
      if (habitationCode != null && habitationCode.isNotEmpty)
        'habitation_code': habitationCode,
      if (streetCode != null && streetCode.isNotEmpty)
        'street_code': streetCode,
      if (vehicleNumber != null && vehicleNumber.isNotEmpty)
        'vehicle_number': vehicleNumber,
      if (driver != null && driver.toString().isNotEmpty)
        'driver': driver.toString(),
      if (commercialCount != null)
        'commercial_count': commercialCount.toString(),
      if (residentialHouseCount != null)
        'residential_house_count': residentialHouseCount.toString(),
    };

    final stringEntries = <MapEntry<String, String>>[];
    if (teamMembers != null) {
      for (int i = 0; i < teamMembers.length; i++) {
        stringEntries.add(MapEntry('team_members[]', teamMembers[i]));
        fields['team_members[$i]'] = teamMembers[i];
      }
    }

    final fileEntries = <MapEntry<String, File>>[];
    for (final file in photosFiles) {
      if (file.existsSync()) {
        fileEntries.add(MapEntry('photos[]', file));
      }
    }

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.doorToDoorUpdate(id),
        fields: fields,
        fileEntries: fileEntries,
        stringEntries: stringEntries,
      );

      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DoorToDoorInspectionModel>>> getDoorToDoorInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? inspectionStatus,
    String? fromDate,
    String? toDate,
    dynamic collectionId,
  }) async {
    try {
      final queryParams = <String, String>{
        'page': page.toString(),
        if (districtCode != null && districtCode.isNotEmpty)
          'district_code': districtCode,
        if (blockCode != null && blockCode.isNotEmpty)
          'block_code': blockCode,
        if (panchayatCode != null && panchayatCode.isNotEmpty)
          'panchayat_code': panchayatCode,
        if (inspectionStatus != null && inspectionStatus.isNotEmpty)
          'inspection_status': inspectionStatus,
        if (fromDate != null && fromDate.isNotEmpty) 'from_date': fromDate,
        if (toDate != null && toDate.isNotEmpty) 'to_date': toDate,
        if (collectionId != null && collectionId.toString().isNotEmpty)
          'collection_id': collectionId.toString(),
      };

      final res = await apiService.get(
        ApiEndpoints.doorToDoorInspections,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        final data = body['data'];
        List rawList = [];

        if (data is Map<String, dynamic> && data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data is List) {
          rawList = data;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map((e) =>
                DoorToDoorInspectionModel.fromJson(e as Map<String, dynamic>))
            .toList();

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load door to door inspections'),
      );
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DoorToDoorInspectionFormDataModel>> getDoorToDoorInspectionEditData(
    dynamic id,
  ) async {
    try {
      final res = await apiService.get(
        ApiEndpoints.doorToDoorInspectionEdit(id),
      );

      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          return Success(DoorToDoorInspectionFormDataModel.fromJson(data));
        }
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load inspection form data'),
      );
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> submitDoorToDoorInspection({
    dynamic collectionId,
    dynamic inspectionId,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
    String? streetCode,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
    String returnTo = 'inspection_list',
  }) async {
    final isEdit = inspectionId != null;
    final fields = <String, String>{
      if (collectionId != null && collectionId.toString().isNotEmpty)
        'collection_id': collectionId.toString(),
      if (districtCode != null && districtCode.isNotEmpty)
        'district_code': districtCode,
      if (blockCode != null && blockCode.isNotEmpty) 'block_code': blockCode,
      if (panchayatCode != null && panchayatCode.isNotEmpty)
        'panchayat_code': panchayatCode,
      if (habitationCode != null && habitationCode.isNotEmpty)
        'habitation_code': habitationCode,
      if (streetCode != null && streetCode.isNotEmpty) 'street_code': streetCode,
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      'return_to': returnTo,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
      if (isEdit) '_method': 'PUT',
    };

    final files = <String, File?>{
      if (photo != null && photo.existsSync()) 'photo': photo,
    };

    try {
      final endpoint = isEdit
          ? ApiEndpoints.doorToDoorInspectionUpdate(inspectionId)
          : ApiEndpoints.doorToDoorInspections;
      final res = await apiService.postMultipart(
        endpoint,
        fields: fields,
        files: files,
      );

      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  List<DoorToDoorModel> _getCachedCollections() {
    if (sharedPreferences == null) return [];
    final cached = sharedPreferences!.getString(_cacheKey);
    if (cached != null) {
      try {
        final List list = jsonDecode(cached);
        return list
            .map((e) => DoorToDoorModel.fromJson(e as Map<String, dynamic>))
            .toList();
      } catch (_) {}
    }
    return [];
  }
}

