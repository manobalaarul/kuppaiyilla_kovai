import '../../domain/entities/door_to_door_inspection_entity.dart';
import 'door_to_door_model.dart';

class DoorToDoorInspectionModel extends DoorToDoorInspectionEntity {
  const DoorToDoorInspectionModel({
    required super.id,
    required super.collectionId,
    super.userId,
    required super.inspectionStatus,
    required super.inspectionDate,
    super.photoPath,
    super.photoUrl,
    super.remarks,
    super.createdAt,
    super.updatedAt,
    super.districtCode,
    super.blockCode,
    super.panchayatCode,
    super.habitationCode,
    super.streetCode,
    super.collection,
    super.user,
  });

  factory DoorToDoorInspectionModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic val) {
      if (val == null) return null;
      try {
        return DateTime.parse(val.toString());
      } catch (_) {
        return null;
      }
    }

    return DoorToDoorInspectionModel(
      id: json['id'],
      collectionId: json['collection_id'],
      userId: json['user_id'],
      inspectionStatus: (json['inspection_status'] ?? '').toString(),
      inspectionDate: (json['inspection_date'] ?? '').toString(),
      photoPath: json['photo_path']?.toString(),
      photoUrl: json['photo_url']?.toString(),
      remarks: json['remarks']?.toString(),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      districtCode: json['district_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      habitationCode: json['habitation_code']?.toString(),
      streetCode: json['street_code']?.toString(),
      collection: json['collection'] is Map<String, dynamic>
          ? DoorToDoorModel.fromJson(json['collection'] as Map<String, dynamic>)
          : null,
      user: json['user'] is Map<String, dynamic>
          ? InspectionOfficerUser.fromJson(json['user'] as Map<String, dynamic>)
          : null,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'collection_id': collectionId,
    if (userId != null) 'user_id': userId,
    'inspection_status': inspectionStatus,
    'inspection_date': inspectionDate,
    if (photoPath != null) 'photo_path': photoPath,
    if (photoUrl != null) 'photo_url': photoUrl,
    if (remarks != null) 'remarks': remarks,
    if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
    if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
    if (collection != null)
      'collection': (collection as DoorToDoorModel).toJson(),
    if (user != null) 'user': user!.toJson(),
  };
}

class DoorToDoorInspectionFormDataModel extends DoorToDoorInspectionFormData {
  const DoorToDoorInspectionFormDataModel({
    required super.id,
    required super.vehicleNumber,
    required super.collectionDate,
    required super.collectionDateFormatted,
    required super.weight,
    required super.weightFormatted,
    super.driverNames,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.habitationCode,
    super.habitationName,
    super.streetCode,
    super.streetName,
    super.photoUrl,
    super.photoUrls,
    super.hasPhotos,
    super.status,
    super.operationalStatusId,
    super.operationalStatusName,
    super.displayName,
  });

  factory DoorToDoorInspectionFormDataModel.fromJson(
      Map<String, dynamic> json) {
    final rawPhotos = json['photo_urls'] as List? ??
        json['photos'] as List? ??
        (json['photo_url'] != null ? [json['photo_url']] : []);
    final urls = rawPhotos.map((e) => e.toString()).toList();

    return DoorToDoorInspectionFormDataModel(
      id: json['id'],
      vehicleNumber: (json['vehicle_number'] ?? '').toString(),
      collectionDate: (json['collection_date'] ?? '').toString(),
      collectionDateFormatted: (json['collection_date_formatted'] ??
              json['collection_date'] ??
              '')
          .toString(),
      weight: json['weight'],
      weightFormatted: (json['weight_formatted'] ??
              '${json['weight'] ?? 0} kg')
          .toString(),
      driverNames: (json['driver_names'] ?? json['driver'] ?? '').toString(),
      districtCode: json['district_code']?.toString(),
      districtName: json['district_name']?.toString(),
      blockCode: json['block_code']?.toString(),
      blockName: json['block_name']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName: json['panchayat_name']?.toString(),
      habitationCode: json['habitation_code']?.toString(),
      habitationName: json['habitation_name']?.toString(),
      streetCode: json['street_code']?.toString(),
      streetName: json['street_name']?.toString(),
      photoUrl: json['photo_url']?.toString(),
      photoUrls: urls,
      hasPhotos: json['has_photos'] == true || urls.isNotEmpty,
      status: json['status']?.toString(),
      operationalStatusId: json['operational_status_id'],
      operationalStatusName: json['operational_status_name']?.toString(),
      displayName: json['display_name']?.toString(),
    );
  }
}

