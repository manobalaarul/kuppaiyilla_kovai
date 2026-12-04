import '../../domain/entities/dumpsite_cleaning_entity.dart';

class DumpsiteCleaningModel extends DumpsiteCleaningEntity {
  const DumpsiteCleaningModel({
    required super.id,
    required super.dumpsiteId,
    super.dumpsiteName,
    super.dumpsiteCode,
    super.districtCode,
    super.blockCode,
    super.panchayatCode,
    super.habitationCode,
    super.lengthM,
    super.breadthM,
    super.heightM,
    super.dimensions,
    super.totalAreaVolume,
    super.volumeTons,
    super.isCleaned = 'YES',
    super.status = 'completed',
    super.latitude,
    super.longitude,
    super.dumpsiteAgeMonths,
    super.totalWeightKg,
    super.cleanedBy,
    super.cleanedByName,
    super.cleaningDate,
    super.remarks,
    super.beforePhotos = const [],
    super.duringPhotos = const [],
    super.afterPhotos = const [],
    super.createdAt,
  });

  factory DumpsiteCleaningModel.fromJson(Map<String, dynamic> json) {
    List<String> parsePhotos(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) {
        return raw.map((e) {
          if (e is Map && e['url'] != null) return e['url'].toString();
          return e.toString();
        }).toList();
      }
      if (raw is String && raw.isNotEmpty) {
        if (raw.contains(',')) {
          return raw.split(',').map((e) => e.trim()).toList();
        }
        return [raw];
      }
      return [];
    }

    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    int? parseInt(dynamic v) {
      if (v == null) return null;
      if (v is int) return v;
      return int.tryParse(v.toString());
    }

    DateTime? parseDate(dynamic v) {
      if (v == null) return null;
      return DateTime.tryParse(v.toString());
    }

    final rawCleaned = json['is_cleaned'] ?? json['dumpsite_cleaned'];
    final String cleanedStr = (rawCleaned == true ||
            rawCleaned == 'YES' ||
            rawCleaned == 'yes' ||
            rawCleaned == 1 ||
            rawCleaned == '1')
        ? 'YES'
        : 'NO';

    String? dName;
    String? dCode;
    String? dDistrict;
    String? dBlock;
    String? dPanchayat;
    String? dHabitation;
    if (json['dumpsite'] is Map) {
      final d = json['dumpsite'] as Map;
      dName = d['name']?.toString() ?? d['dumpsite_name']?.toString();
      dCode = d['code']?.toString() ?? d['dumpsite_code']?.toString();
      dDistrict = d['district_code']?.toString();
      dBlock = d['block_code']?.toString();
      dPanchayat = d['panchayat_code']?.toString();
      dHabitation = d['habitation_code']?.toString();
    } else {
      dName = json['dumpsite_name']?.toString();
      dCode = json['dumpsite_code']?.toString();
    }

    String? officerName;
    if (json['officer'] is Map) {
      officerName = json['officer']['name']?.toString();
    } else if (json['cleaned_by_user'] is Map) {
      officerName = json['cleaned_by_user']['name']?.toString();
    } else {
      officerName = json['cleaned_by_name']?.toString();
    }

    return DumpsiteCleaningModel(
      id: json['id'],
      dumpsiteId: json['dumpsite_id'] ?? (json['dumpsite'] is Map ? json['dumpsite']['id'] : null),
      dumpsiteName: dName,
      dumpsiteCode: dCode,
      districtCode: json['district_code']?.toString() ?? dDistrict,
      blockCode: json['block_code']?.toString() ?? dBlock,
      panchayatCode: json['panchayat_code']?.toString() ?? dPanchayat,
      habitationCode: json['habitation_code']?.toString() ?? dHabitation,
      lengthM: parseDouble(json['length_m']),
      breadthM: parseDouble(json['breadth_m']),
      heightM: parseDouble(json['height_m']),
      dimensions: json['dimensions']?.toString(),
      totalAreaVolume: parseDouble(json['total_area_volume']),
      volumeTons: parseDouble(json['volume_tons']),
      isCleaned: cleanedStr,
      status: (json['status'] ?? 'completed').toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      dumpsiteAgeMonths: parseInt(json['dumpsite_age_months']),
      totalWeightKg: json['total_weight_kg']?.toString(),
      cleanedBy: json['cleaned_by'],
      cleanedByName: officerName,
      cleaningDate: (json['cleaning_date_display'] ?? json['cleaning_date'])?.toString(),
      remarks: json['remarks']?.toString(),
      beforePhotos: parsePhotos(json['before_photos'] ?? json['before_photos_files']),
      duringPhotos: parsePhotos(json['during_photos'] ?? json['during_photos_files']),
      afterPhotos: parsePhotos(json['after_photos'] ?? json['after_photos_files']),
      createdAt: parseDate(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'dumpsite_id': dumpsiteId,
      'dumpsite_name': dumpsiteName,
      'dumpsite_code': dumpsiteCode,
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'habitation_code': habitationCode,
      'length_m': lengthM,
      'breadth_m': breadthM,
      'height_m': heightM,
      'is_cleaned': isCleaned,
      'status': status,
      'latitude': latitude,
      'longitude': longitude,
      'dumpsite_age_months': dumpsiteAgeMonths,
      'total_weight_kg': totalWeightKg,
      'cleaned_by': cleanedBy,
      'cleaning_date': cleaningDate,
      'remarks': remarks,
      'before_photos': beforePhotos,
      'during_photos': duringPhotos,
      'after_photos': afterPhotos,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
