import 'dart:io';

import '../../../../core/network/api_endpoints.dart';
import '../../../../core/network/api_service.dart';
import '../../../../core/network/failure.dart';
import '../../../../core/network/result.dart';
import '../../../config/data/models/config_model.dart';
import '../../domain/entities/dumpsite_inspection_entity.dart';
import '../models/dumpsite_cleaning_model.dart';
import '../models/dumpsite_inspection_model.dart';
import '../models/dumpsite_model.dart';

abstract class DumpsiteDataSource {
  Future<Result<List<DumpsiteCleaningModel>>> getDumpsiteCleanings({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
  });

  Future<Result<({DumpsiteCleaningModel cleaning, List<ConfigUser> users})>>
      getDumpsiteCleaningEditData(dynamic id);

  Future<Result<List<DumpsiteModel>>> getDumpsites({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
  });

  Future<Result<Map<String, dynamic>>> createDumpsiteCleaning({
    required dynamic dumpsiteId,
    required double lengthM,
    required double breadthM,
    required double heightM,
    double? area,
    double? volume,
    required String isCleaned,
    required String status,
    required String latitude,
    required String longitude,
    required int dumpsiteAgeMonths,
    required String totalWeightKg,
    required dynamic cleanedBy,
    String? remarks,
    List<File> beforePhotos = const [],
    List<File> duringPhotos = const [],
    List<File> afterPhotos = const [],
  });

  Future<Result<Map<String, dynamic>>> updateDumpsiteCleaning({
    required dynamic id,
    required dynamic dumpsiteId,
    required double lengthM,
    required double breadthM,
    required double heightM,
    double? area,
    double? volume,
    required String isCleaned,
    required String status,
    required String latitude,
    required String longitude,
    required int dumpsiteAgeMonths,
    required String totalWeightKg,
    required dynamic cleanedBy,
    String? remarks,
    List<File> beforePhotos = const [],
    List<File> duringPhotos = const [],
    List<File> afterPhotos = const [],
  });

  Future<Result<List<DumpsiteInspectionModel>>> getDumpsiteInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
  });

  Future<Result<DumpsiteInspectionFormMetadata>> getDumpsiteInspectionCreateMeta({
    dynamic dumpsiteId,
  });

  Future<Result<DumpsiteInspectionFormMetadata>> getDumpsiteInspectionEditMeta(
    dynamic id,
  );

  Future<Result<Map<String, dynamic>>> createDumpsiteInspection({
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  });

  Future<Result<Map<String, dynamic>>> updateDumpsiteInspection({
    required dynamic id,
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  });
}

class DumpsiteDataSourceImpl implements DumpsiteDataSource {
  final ApiService apiService;

  DumpsiteDataSourceImpl({required this.apiService});

  @override
  Future<Result<List<DumpsiteCleaningModel>>> getDumpsiteCleanings({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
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
        if (dumpsiteId != null && dumpsiteId.toString().isNotEmpty)
          'dumpsite_id': dumpsiteId.toString(),
        if (status != null && status.isNotEmpty) 'status': status,
      };

      final res = await apiService.get(
        ApiEndpoints.dumpsiteCleanings,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        final data = body['data'];
        if (data is Map<String, dynamic> && data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data is List) {
          rawList = data;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map((e) => DumpsiteCleaningModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load dumpsite cleanings'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<({DumpsiteCleaningModel cleaning, List<ConfigUser> users})>>
      getDumpsiteCleaningEditData(dynamic id) async {
    try {
      final res = await apiService.get(ApiEndpoints.dumpsiteCleaningEdit(id));
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          final cleaningMap = data['cleaning'] is Map<String, dynamic>
              ? data['cleaning'] as Map<String, dynamic>
              : data;
          final cleaning = DumpsiteCleaningModel.fromJson(cleaningMap);
          final usersList = (data['users'] as List? ?? [])
              .whereType<Map<String, dynamic>>()
              .map(ConfigUser.fromJson)
              .toList();
          return Success((cleaning: cleaning, users: usersList));
        }
        return const FailureResult(ServerFailure('Invalid edit response format'));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load edit details'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DumpsiteModel>>> getDumpsites({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    String? habitationCode,
  }) async {
    try {
      final queryParams = <String, String>{
        'per_page': '100',
        if (districtCode != null && districtCode.isNotEmpty)
          'district_code': districtCode,
        if (blockCode != null && blockCode.isNotEmpty)
          'block_code': blockCode,
        if (panchayatCode != null && panchayatCode.isNotEmpty)
          'panchayat_code': panchayatCode,
        if (habitationCode != null && habitationCode.isNotEmpty)
          'habitation_code': habitationCode,
      };

      final res = await apiService.get(
        ApiEndpoints.dumpsites,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        final data = body['data'];
        if (data is Map<String, dynamic> && data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data is List) {
          rawList = data;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .map((e) => DumpsiteModel.fromJson(e as Map<String, dynamic>))
            .toList();
        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(ServerFailure('Failed to load dumpsites'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  List<MapEntry<String, File>> _buildFileEntries({
    List<File> beforePhotos = const [],
    List<File> duringPhotos = const [],
    List<File> afterPhotos = const [],
  }) {
    final fileEntries = <MapEntry<String, File>>[];

    for (final file in beforePhotos) {
      if (file.existsSync()) {
        fileEntries.add(MapEntry('before_photos[]', file));
      }
    }
    for (final file in duringPhotos) {
      if (file.existsSync()) {
        fileEntries.add(MapEntry('during_photos[]', file));
      }
    }
    for (final file in afterPhotos) {
      if (file.existsSync()) {
        fileEntries.add(MapEntry('after_photos[]', file));
      }
    }

    return fileEntries;
  }

  @override
  Future<Result<Map<String, dynamic>>> createDumpsiteCleaning({
    required dynamic dumpsiteId,
    required double lengthM,
    required double breadthM,
    required double heightM,
    double? area,
    double? volume,
    required String isCleaned,
    required String status,
    required String latitude,
    required String longitude,
    required int dumpsiteAgeMonths,
    required String totalWeightKg,
    required dynamic cleanedBy,
    String? remarks,
    List<File> beforePhotos = const [],
    List<File> duringPhotos = const [],
    List<File> afterPhotos = const [],
  }) async {
    final calculatedArea = area ?? (lengthM * breadthM * heightM);
    final calculatedVolume = volume ?? (calculatedArea * 0.8);

    final fields = <String, String>{
      'dumpsite_id': dumpsiteId.toString(),
      'length_m': lengthM.toString(),
      'breadth_m': breadthM.toString(),
      'height_m': heightM.toString(),
      'total_area_volume': calculatedArea.toStringAsFixed(2),
      'volume_tons': calculatedVolume.toStringAsFixed(2),
      'is_cleaned': isCleaned,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'dumpsite_age_months': dumpsiteAgeMonths.toString(),
      'total_weight_kg': totalWeightKg,
      'cleaned_by': cleanedBy.toString(),
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final fileEntries = _buildFileEntries(
      beforePhotos: beforePhotos,
      duringPhotos: duringPhotos,
      afterPhotos: afterPhotos,
    );

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.dumpsiteCleaningsCreate,
        fields: fields,
        fileEntries: fileEntries,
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
      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateDumpsiteCleaning({
    required dynamic id,
    required dynamic dumpsiteId,
    required double lengthM,
    required double breadthM,
    required double heightM,
    double? area,
    double? volume,
    required String isCleaned,
    required String status,
    required String latitude,
    required String longitude,
    required int dumpsiteAgeMonths,
    required String totalWeightKg,
    required dynamic cleanedBy,
    String? remarks,
    List<File> beforePhotos = const [],
    List<File> duringPhotos = const [],
    List<File> afterPhotos = const [],
  }) async {
    final calculatedArea = area ?? (lengthM * breadthM * heightM);
    final calculatedVolume = volume ?? (calculatedArea * 0.8);

    final fields = <String, String>{
      'dumpsite_id': dumpsiteId.toString(),
      'length_m': lengthM.toString(),
      'breadth_m': breadthM.toString(),
      'height_m': heightM.toString(),
      'total_area_volume': calculatedArea.toStringAsFixed(2),
      'volume_tons': calculatedVolume.toStringAsFixed(2),
      'is_cleaned': isCleaned,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'dumpsite_age_months': dumpsiteAgeMonths.toString(),
      'total_weight_kg': totalWeightKg,
      'cleaned_by': cleanedBy.toString(),
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final fileEntries = _buildFileEntries(
      beforePhotos: beforePhotos,
      duringPhotos: duringPhotos,
      afterPhotos: afterPhotos,
    );

    try {
      final url = ApiEndpoints.dumpsiteCleaningUpdate(id);
      final Result<Map<String, dynamic>> res;
      if (fileEntries.isNotEmpty) {
        fields['_method'] = 'PUT';
        res = await apiService.postMultipart(
          url,
          fields: fields,
          fileEntries: fileEntries,
        );
      } else {
        res = await apiService.put(url, data: fields);
      }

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
      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<List<DumpsiteInspectionModel>>> getDumpsiteInspections({
    int page = 1,
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic dumpsiteId,
    String? status,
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
        if (dumpsiteId != null && dumpsiteId.toString().isNotEmpty)
          'dumpsite_id': dumpsiteId.toString(),
        if (status != null && status.isNotEmpty) 'inspection_status': status,
      };

      final res = await apiService.get(
        ApiEndpoints.dumpsiteInspections,
        queryParams: queryParams,
      );

      if (res is Success<Map<String, dynamic>>) {
        final body = res.data;
        List rawList = [];
        final data = body['data'];
        if (data is Map<String, dynamic> && data['items'] is List) {
          rawList = data['items'] as List;
        } else if (data is List) {
          rawList = data;
        } else if (body['items'] is List) {
          rawList = body['items'] as List;
        }

        final items = rawList
            .whereType<Map<String, dynamic>>()
            .map(DumpsiteInspectionModel.fromJson)
            .toList();
        return Success(items);
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
          ServerFailure('Failed to load dumpsite inspections'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  DumpsiteInspectionFormMetadata _parseInspectionMetadata(
      Map<String, dynamic> data) {
    final inspectionRaw = data['inspection'];
    final selectedRaw = data['selected_dumpsite'] ??
        data['preselected_dumpsite'] ??
        (inspectionRaw is Map<String, dynamic> ? inspectionRaw['dumpsite'] : null);
    final cleaningRaw = data['cleaning'] ??
        (inspectionRaw is Map<String, dynamic>
            ? inspectionRaw['cleaning_details']
            : null);

    final dumpsitesList = (data['dumpsites'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map(DumpsiteModel.fromJson)
        .toList();

    return DumpsiteInspectionFormMetadata(
      todayDate: data['today_date']?.toString(),
      inspection: inspectionRaw is Map<String, dynamic>
          ? DumpsiteInspectionModel.fromJson(inspectionRaw)
          : null,
      selectedDumpsite: selectedRaw is Map<String, dynamic>
          ? DumpsiteModel.fromJson(selectedRaw)
          : null,
      selectedBlockName: selectedRaw is Map<String, dynamic>
          ? selectedRaw['block_name']?.toString()
          : null,
      selectedPanchayatName: selectedRaw is Map<String, dynamic>
          ? selectedRaw['panchayat_name']?.toString()
          : null,
      selectedDistrictName: selectedRaw is Map<String, dynamic>
          ? selectedRaw['district_name']?.toString()
          : null,
      hasCleaning: data['has_cleaning'] == true || cleaningRaw is Map,
      cleaning: cleaningRaw is Map<String, dynamic>
          ? DumpsiteInspectionCleaningSummaryModel.fromJson(cleaningRaw)
          : null,
      dumpsites: dumpsitesList,
    );
  }

  @override
  Future<Result<DumpsiteInspectionFormMetadata>> getDumpsiteInspectionCreateMeta({
    dynamic dumpsiteId,
  }) async {
    try {
      final queryParams = <String, String>{
        if (dumpsiteId != null && dumpsiteId.toString().isNotEmpty)
          'dumpsite_id': dumpsiteId.toString(),
      };
      final res = await apiService.get(
        ApiEndpoints.dumpsiteInspectionCreate,
        queryParams: queryParams.isEmpty ? null : queryParams,
      );
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          return Success(_parseInspectionMetadata(data));
        }
        return const FailureResult(
            ServerFailure('Invalid inspection create metadata'));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
          ServerFailure('Failed to load inspection metadata'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<DumpsiteInspectionFormMetadata>> getDumpsiteInspectionEditMeta(
    dynamic id,
  ) async {
    try {
      final res =
          await apiService.get(ApiEndpoints.dumpsiteInspectionEdit(id));
      if (res is Success<Map<String, dynamic>>) {
        final data = res.data['data'];
        if (data is Map<String, dynamic>) {
          return Success(_parseInspectionMetadata(data));
        }
        return const FailureResult(
            ServerFailure('Invalid inspection edit metadata'));
      } else if (res is FailureResult<Map<String, dynamic>>) {
        return FailureResult(res.failure);
      }
      return const FailureResult(
          ServerFailure('Failed to load inspection edit metadata'));
    } catch (e) {
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> createDumpsiteInspection({
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  }) async {
    final fields = <String, String>{
      'dumpsite_id': dumpsiteId.toString(),
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      'latitude': latitude,
      'longitude': longitude,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final fileEntries = <MapEntry<String, File>>[];
    if (photo != null && photo.existsSync()) {
      fileEntries.add(MapEntry('photo', photo));
    }

    try {
      final res = await apiService.postMultipart(
        ApiEndpoints.dumpsiteInspectionCreate,
        fields: fields,
        fileEntries: fileEntries,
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
      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }

  @override
  Future<Result<Map<String, dynamic>>> updateDumpsiteInspection({
    required dynamic id,
    required dynamic dumpsiteId,
    required String inspectionStatus,
    required String inspectionDate,
    required String latitude,
    required String longitude,
    String? remarks,
    File? photo,
  }) async {
    final fields = <String, String>{
      'dumpsite_id': dumpsiteId.toString(),
      'inspection_status': inspectionStatus,
      'inspection_date': inspectionDate,
      'latitude': latitude,
      'longitude': longitude,
      if (remarks != null && remarks.isNotEmpty) 'remarks': remarks,
    };

    final fileEntries = <MapEntry<String, File>>[];
    if (photo != null && photo.existsSync()) {
      fileEntries.add(MapEntry('photo', photo));
    }

    try {
      final url = ApiEndpoints.dumpsiteInspectionUpdate(id);
      final Result<Map<String, dynamic>> res;
      if (fileEntries.isNotEmpty) {
        fields['_method'] = 'PUT';
        res = await apiService.postMultipart(
          url,
          fields: fields,
          fileEntries: fileEntries,
        );
      } else {
        res = await apiService.put(url, data: fields);
      }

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
      return res;
    } catch (e) {
      if (e is Failure) return FailureResult(e);
      return FailureResult(ServerFailure(e.toString()));
    }
  }
}
