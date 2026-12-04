import '../../domain/entities/dumpsite_inspection_entity.dart';

class DumpsiteInspectionCleaningSummaryModel
    extends DumpsiteInspectionCleaningSummary {
  const DumpsiteInspectionCleaningSummaryModel({
    super.id,
    super.cleaningDate,
    super.cleanedBy,
    super.dimensions,
    super.totalAreaVolume,
    super.volumeTons,
    super.totalWeightKg,
    super.status,
    super.beforePhotos = const [],
    super.duringPhotos = const [],
    super.afterPhotos = const [],
  });

  factory DumpsiteInspectionCleaningSummaryModel.fromJson(
    Map<String, dynamic> json,
  ) {
    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    List<String> parsePhotos(dynamic raw) {
      if (raw is List) {
        return raw.map((e) {
          if (e is Map && e['url'] != null) return e['url'].toString();
          return e.toString();
        }).where((s) => s.isNotEmpty).toList();
      }
      return [];
    }

    String? cleanedByText;
    final rawCleanedBy = json['cleaned_by'];
    if (rawCleanedBy is Map) {
      cleanedByText = rawCleanedBy['name']?.toString();
    } else if (rawCleanedBy != null) {
      cleanedByText = json['cleaned_by_name']?.toString() ?? rawCleanedBy.toString();
    } else {
      cleanedByText = json['cleaned_by_name']?.toString();
    }

    String? dimStr = json['dimensions']?.toString();
    if ((dimStr == null || dimStr.isEmpty) &&
        json['length_m'] != null &&
        json['breadth_m'] != null &&
        json['height_m'] != null) {
      dimStr = '${json['length_m']}m × ${json['breadth_m']}m × ${json['height_m']}m';
    }

    return DumpsiteInspectionCleaningSummaryModel(
      id: json['id'],
      cleaningDate:
          (json['cleaning_date_display'] ?? json['cleaning_date'])?.toString(),
      cleanedBy: cleanedByText,
      dimensions: dimStr,
      totalAreaVolume: parseDouble(json['total_area_volume']),
      volumeTons: parseDouble(json['volume_tons']),
      totalWeightKg: json['total_weight_kg']?.toString(),
      status: json['status']?.toString(),
      beforePhotos: parsePhotos(json['before_photos']),
      duringPhotos: parsePhotos(json['during_photos']),
      afterPhotos: parsePhotos(json['after_photos']),
    );
  }
}

class DumpsiteInspectionModel extends DumpsiteInspectionEntity {
  const DumpsiteInspectionModel({
    required super.id,
    required super.dumpsiteId,
    super.dumpsiteCleaningId,
    super.inspectionDate,
    super.inspectionDateDisplay,
    super.inspectionStatus = 'cleaned',
    super.statusLabel,
    super.statusColorHex,
    super.photoUrl,
    super.latitude,
    super.longitude,
    super.remarks,
    super.officerName,
    super.officerRole,
    super.dumpsiteCode,
    super.dumpsiteName,
    super.dumpsiteDisplayName,
    super.streetName,
    super.landmark,
    super.habitationName,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.cleaningDetails,
    super.createdAt,
  });

  factory DumpsiteInspectionModel.fromJson(Map<String, dynamic> json) {
    final statusInfo = json['status_info'] is Map<String, dynamic>
        ? json['status_info'] as Map<String, dynamic>
        : null;
    final officer = json['officer'] is Map<String, dynamic>
        ? json['officer'] as Map<String, dynamic>
        : null;
    final dumpsite = json['dumpsite'] is Map<String, dynamic>
        ? json['dumpsite'] as Map<String, dynamic>
        : null;
    final cleaningRaw = json['cleaning_details'] ?? json['cleaning'];

    return DumpsiteInspectionModel(
      id: json['id'],
      dumpsiteId: json['dumpsite_id'] ?? dumpsite?['id'],
      dumpsiteCleaningId: json['dumpsite_cleaning_id'],
      inspectionDate: json['inspection_date']?.toString(),
      inspectionDateDisplay: json['inspection_date_display']?.toString(),
      inspectionStatus:
          (json['inspection_status'] ?? statusInfo?['bucket'] ?? 'cleaned')
              .toString(),
      statusLabel: statusInfo?['label']?.toString(),
      statusColorHex: statusInfo?['color']?.toString(),
      photoUrl: (json['photo_url'] ?? json['photo_path'])?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      remarks: json['remarks']?.toString(),
      officerName: officer?['name']?.toString(),
      officerRole: officer?['role_name']?.toString(),
      dumpsiteCode:
          (dumpsite?['dumpsite_code'] ?? json['dumpsite_code'])?.toString(),
      dumpsiteName:
          (dumpsite?['dumpsite_name'] ?? json['dumpsite_name'])?.toString(),
      dumpsiteDisplayName: dumpsite?['display_name']?.toString(),
      streetName: dumpsite?['street_name']?.toString(),
      landmark: dumpsite?['landmark']?.toString(),
      habitationName: dumpsite?['habitation_name']?.toString(),
      districtCode: dumpsite?['district_code']?.toString(),
      districtName: dumpsite?['district_name']?.toString(),
      blockCode: dumpsite?['block_code']?.toString(),
      blockName: dumpsite?['block_name']?.toString(),
      panchayatCode: dumpsite?['panchayat_code']?.toString(),
      panchayatName: dumpsite?['panchayat_name']?.toString(),
      cleaningDetails: cleaningRaw is Map<String, dynamic>
          ? DumpsiteInspectionCleaningSummaryModel.fromJson(cleaningRaw)
          : null,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
