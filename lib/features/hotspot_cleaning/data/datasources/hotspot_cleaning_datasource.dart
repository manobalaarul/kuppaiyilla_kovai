import 'dart:async';
import 'dart:io';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../../../core/storage/offline_sync_service.dart';
import '../models/hotspot_cleaning_model.dart';

abstract class HotspotCleaningDataSource {
  Future<Result<List<HotspotCleaningModel>>> getHotspotCleanings({
    int page = 1,
  });

  Future<Result<Map<String, dynamic>>> createHotspotCleaning({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic hotspotId,
    required String hotspotCode,
    required String hotspotCleaned,
    required String cleaningDate,
    required dynamic cleanedBy,
    required String status,
    String? totalWeightKg,
    dynamic hotsportCollectionId,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    List<String> teamMembers = const [],
    String? remarks,
    List<File> beforePhotosFiles = const [],
    List<File> duringPhotosFiles = const [],
    List<File> afterPhotosFiles = const [],
  });

  Future<Result<Map<String, dynamic>>> updateHotspotCleaning({
    required dynamic id,
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic hotspotId,
    required String hotspotCode,
    required String hotspotCleaned,
    required String cleaningDate,
    required dynamic cleanedBy,
    required String status,
    String? totalWeightKg,
    dynamic hotsportCollectionId,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    List<String> teamMembers = const [],
    String? remarks,
    List<File> beforePhotosFiles = const [],
    List<File> duringPhotosFiles = const [],
    List<File> afterPhotosFiles = const [],
  });

  Future<Result<Map<String, dynamic>>> getHotspotInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic hotspotId,
  });

  Future<Result<Map<String, dynamic>>> getHotspotInspectionFormData();

  Future<Result<Map<String, dynamic>>> createHotspotInspection({
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  });

  Future<Result<Map<String, dynamic>>> updateHotspotInspection({
    required dynamic id,
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  });
}

class HotspotCleaningDataSourceImpl implements HotspotCleaningDataSource {
  final ApiService apiService;
  final OfflineSyncService? offlineSyncService;

  HotspotCleaningDataSourceImpl({
    required this.apiService,
    this.offlineSyncService,
  });

  @override
  Future<Result<List<HotspotCleaningModel>>> getHotspotCleanings({
    int page = 1,
  }) async {
    try {
      var res = await apiService.get(
        ApiEndpoints.hotspotCleaning,
        queryParams: {'page': page.toString()},
      );

      // Fallback to legacy endpoint if 404 on cleaning-details
      if (res is FailureResult<Map<String, dynamic>> &&
          res.failure.message.contains('404')) {
        res = await apiService.get(
          ApiEndpoints.hotspotCleaningLegacy,
          queryParams: {'page': page.toString()},
        );
      }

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
            .map(
              (e) => HotspotCleaningModel.fromJson(e as Map<String, dynamic>),
            )
            .toList();

        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load hotspot cleanings'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  Map<String, String> _buildFieldsMap({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic hotspotId,
    required String hotspotCode,
    required String hotspotCleaned,
    required String cleaningDate,
    required dynamic cleanedBy,
    required String status,
    String? totalWeightKg,
    dynamic hotsportCollectionId,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    List<String> teamMembers = const [],
    String? remarks,
  }) {
    final fields = <String, String>{
      'hotspot_id': hotspotId.toString(),
      'hotspot_code': hotspotCode,
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      if (totalWeightKg != null && totalWeightKg.isNotEmpty)
        'total_weight_kg': totalWeightKg,
      'hotspot_cleaned': hotspotCleaned,
      'status': status,
      'cleaning_date': cleaningDate,
      'cleaned_by': cleanedBy.toString(),
      if (hotsportCollectionId != null &&
          hotsportCollectionId.toString().isNotEmpty) ...{
        'hotspot_collection_id': hotsportCollectionId.toString(),
        'hotsport_collection_id': hotsportCollectionId.toString(),
      },
      if (operationTargetType != null && operationTargetType.isNotEmpty)
        'operation_target_type': operationTargetType,
      if (compostUnitId != null && compostUnitId.toString().isNotEmpty)
        'compost_unit_id': compostUnitId.toString(),
      if (shedUnitId != null && shedUnitId.toString().isNotEmpty)
        'segregation_shed_unit_id': shedUnitId.toString(),
      if (dumpsiteId != null && dumpsiteId.toString().isNotEmpty)
        'dumpsite_id': dumpsiteId.toString(),
      if (teamMembers.isNotEmpty) ...{
        'team_members': teamMembers.join(', '),
        'team_members[]': teamMembers.first,
      },
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    return fields;
  }

  List<MapEntry<String, File>> _buildFileEntries({
    List<File> beforePhotosFiles = const [],
    List<File> duringPhotosFiles = const [],
    List<File> afterPhotosFiles = const [],
    bool useLegacyKeys = false,
  }) {
    final fileEntries = <MapEntry<String, File>>[];

    for (final file in beforePhotosFiles) {
      if (file.existsSync()) {
        if (useLegacyKeys) {
          fileEntries.add(MapEntry('before_photos[]', file));
        } else {
          fileEntries.add(MapEntry('before_photos_files[]', file));
        }
      }
    }

    for (final file in duringPhotosFiles) {
      if (file.existsSync()) {
        if (useLegacyKeys) {
          fileEntries.add(MapEntry('during_photos[]', file));
        } else {
          fileEntries.add(MapEntry('during_photos_files[]', file));
        }
      }
    }

    for (final file in afterPhotosFiles) {
      if (file.existsSync()) {
        if (useLegacyKeys) {
          fileEntries.add(MapEntry('after_photos[]', file));
        } else {
          fileEntries.add(MapEntry('after_photos_files[]', file));
        }
      }
    }

    return fileEntries;
  }

  @override
  Future<Result<Map<String, dynamic>>> createHotspotCleaning({
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic hotspotId,
    required String hotspotCode,
    required String hotspotCleaned,
    required String cleaningDate,
    required dynamic cleanedBy,
    required String status,
    String? totalWeightKg,
    dynamic hotsportCollectionId,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    List<String> teamMembers = const [],
    String? remarks,
    List<File> beforePhotosFiles = const [],
    List<File> duringPhotosFiles = const [],
    List<File> afterPhotosFiles = const [],
  }) async {
    final fields = _buildFieldsMap(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      hotspotId: hotspotId,
      hotspotCode: hotspotCode,
      hotspotCleaned: hotspotCleaned,
      cleaningDate: cleaningDate,
      cleanedBy: cleanedBy,
      status: status,
      totalWeightKg: totalWeightKg,
      hotsportCollectionId: hotsportCollectionId,
      operationTargetType: operationTargetType,
      compostUnitId: compostUnitId,
      shedUnitId: shedUnitId,
      dumpsiteId: dumpsiteId,
      teamMembers: teamMembers,
      remarks: remarks,
    );

    var fileEntries = _buildFileEntries(
      beforePhotosFiles: beforePhotosFiles,
      duringPhotosFiles: duringPhotosFiles,
      afterPhotosFiles: afterPhotosFiles,
      useLegacyKeys: false,
    );

    try {
      var res = await apiService.postMultipart(
        ApiEndpoints.hotspotCleaningCreate,
        fields: fields,
        fileEntries: fileEntries,
      );

      // If 404 on /cleaning-details/create, fallback to legacy /hotspot-cleaning/create
      if (res is FailureResult<Map<String, dynamic>> &&
          res.failure.message.contains('404')) {
        fileEntries = _buildFileEntries(
          beforePhotosFiles: beforePhotosFiles,
          duringPhotosFiles: duringPhotosFiles,
          afterPhotosFiles: afterPhotosFiles,
          useLegacyKeys: true,
        );
        res = await apiService.postMultipart(
          ApiEndpoints.hotspotCleaningLegacy,
          fields: fields,
          fileEntries: fileEntries,
        );
      }

      if (res is Success<Map<String, dynamic>>) {
        if (res.data['success'] == false ||
            res.data['status'] == false ||
            res.data['status'] == 'error' ||
            res.data['status'] == 'failed') {
          final msg =
              res.data['message']?.toString() ??
              res.data['error']?.toString() ??
              'Validation error';
          return FailureResult(ValidationFailure(msg));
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
  Future<Result<Map<String, dynamic>>> updateHotspotCleaning({
    required dynamic id,
    required String districtCode,
    required String blockCode,
    required String panchayatCode,
    required dynamic hotspotId,
    required String hotspotCode,
    required String hotspotCleaned,
    required String cleaningDate,
    required dynamic cleanedBy,
    required String status,
    String? totalWeightKg,
    dynamic hotsportCollectionId,
    String? operationTargetType,
    dynamic compostUnitId,
    dynamic shedUnitId,
    dynamic dumpsiteId,
    List<String> teamMembers = const [],
    String? remarks,
    List<File> beforePhotosFiles = const [],
    List<File> duringPhotosFiles = const [],
    List<File> afterPhotosFiles = const [],
  }) async {
    final fields = _buildFieldsMap(
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      hotspotId: hotspotId,
      hotspotCode: hotspotCode,
      hotspotCleaned: hotspotCleaned,
      cleaningDate: cleaningDate,
      cleanedBy: cleanedBy,
      status: status,
      totalWeightKg: totalWeightKg,
      hotsportCollectionId: hotsportCollectionId,
      operationTargetType: operationTargetType,
      compostUnitId: compostUnitId,
      shedUnitId: shedUnitId,
      dumpsiteId: dumpsiteId,
      teamMembers: teamMembers,
      remarks: remarks,
    );

    final fileEntries = _buildFileEntries(
      beforePhotosFiles: beforePhotosFiles,
      duringPhotosFiles: duringPhotosFiles,
      afterPhotosFiles: afterPhotosFiles,
    );

    try {
      final url = ApiEndpoints.hotspotCleaningUpdate(id);
      final Result<Map<String, dynamic>> res;
      if (fileEntries.isNotEmpty) {
        fields['_method'] = 'PUT';
        res = await apiService.postMultipart(
          url,
          fields: fields,
          fileEntries: fileEntries,
        );
      } else {
        res = await apiService.put(
          url,
          data: fields,
        );
      }

      if (res is Success<Map<String, dynamic>>) {
        if (res.data['success'] == false ||
            res.data['status'] == false ||
            res.data['status'] == 'error' ||
            res.data['status'] == 'failed') {
          final msg =
              res.data['message']?.toString() ??
              res.data['error']?.toString() ??
              'Validation error';
          return FailureResult(ValidationFailure(msg));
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
  Future<Result<Map<String, dynamic>>> getHotspotInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic hotspotId,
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
        if (hotspotId != null && hotspotId.toString().isNotEmpty)
          'hotspot_id': hotspotId.toString(),
      };

      final res = await apiService.get(
        ApiEndpoints.hotspotInspections,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        return res;
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load hotspot inspections'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> getHotspotInspectionFormData() async {
    try {
      final res = await apiService.get(ApiEndpoints.hotspotInspectionCreate);
      if (res is Success<Map<String, dynamic>>) {
        return res;
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
        ServerFailure('Failed to load hotspot inspection form data'),
      );
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createHotspotInspection({
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) async {
    final fields = <String, String>{
      'hotspot_id': hotspotId.toString(),
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final files = <String, File?>{
      if (photo != null) 'photo': photo,
    };

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.hotspotInspectionCreate,
        fields: fields,
        files: files,
      );

      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateHotspotInspection({
    required dynamic id,
    required dynamic hotspotId,
    required String inspectionStatus,
    required String inspectionDate,
    File? photo,
    String? remarks,
  }) async {
    final fields = <String, String>{
      '_method': 'PUT',
      'hotspot_id': hotspotId.toString(),
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final files = <String, File?>{
      if (photo != null) 'photo': photo,
    };

    try {
      final url = ApiEndpoints.hotspotInspectionUpdate(id);
      if (files.isNotEmpty) {
        return await apiService.postMultipart(url, fields: fields, files: files);
      } else {
        return await apiService.put(url, data: fields);
      }
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
