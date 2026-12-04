import '../../domain/entities/dumpsite_entity.dart';

class DumpsiteModel extends DumpsiteEntity {
  const DumpsiteModel({
    required super.id,
    required super.name,
    required super.code,
    super.districtCode,
    super.blockCode,
    super.panchayatCode,
    super.habitationCode,
    super.habitationName,
    super.streetName,
    super.landmark,
    super.isActive = true,
    super.latitude,
    super.longitude,
    super.status,
  });

  factory DumpsiteModel.fromJson(Map<String, dynamic> json) {
    double? parseDouble(dynamic v) {
      if (v == null) return null;
      if (v is num) return v.toDouble();
      return double.tryParse(v.toString());
    }

    final rawActive = json['is_active'];
    final active = rawActive == null
        ? true
        : (rawActive == true || rawActive == 1 || rawActive == '1');

    return DumpsiteModel(
      id: json['id'],
      name: (json['name'] ?? json['dumpsite_name'] ?? 'Dumpsite #${json['id']}').toString(),
      code: (json['code'] ?? json['dumpsite_code'] ?? '').toString(),
      districtCode: json['district_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      habitationCode: json['habitation_code']?.toString(),
      habitationName: json['habitation_name']?.toString(),
      streetName: json['street_name']?.toString(),
      landmark: json['landmark']?.toString(),
      isActive: active,
      latitude: parseDouble(json['latitude']),
      longitude: parseDouble(json['longitude']),
      status: json['status']?.toString() ?? (active ? 'ACTIVE' : 'INACTIVE'),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'code': code,
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'habitation_code': habitationCode,
      'habitation_name': habitationName,
      'street_name': streetName,
      'landmark': landmark,
      'is_active': isActive,
      'latitude': latitude,
      'longitude': longitude,
      'status': status,
    };
  }
}
