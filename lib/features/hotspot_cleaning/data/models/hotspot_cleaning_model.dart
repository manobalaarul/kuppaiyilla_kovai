import '../../domain/entities/hotspot_cleaning_entity.dart';

class HotspotCleaningModel extends HotspotCleaningEntity {
  const HotspotCleaningModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    required super.hotspotId,
    required super.hotspotCode,
    required super.hotspotCleaned,
    required super.cleaningDate,
    required super.cleanedBy,
    required super.status,
    super.totalWeightKg,
    super.hotsportCollectionId,
    super.teamMembersList = const [],
    super.remarks,
    super.teamMembers = 1,
    super.beforePhotos = const [],
    super.duringPhotos = const [],
    super.afterPhotos = const [],
    super.createdAt,
    super.locationName,
    super.panchayatName,
    super.driverName,
    super.driverUsername,
    super.operationTargetType,
    super.compostUnitId,
    super.shedUnitId,
    super.dumpsiteId,
  });

  factory HotspotCleaningModel.fromJson(Map<String, dynamic> json) {
    List<String> parsePhotos(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      if (raw is String && raw.isNotEmpty) {
        return [raw];
      }
      return [];
    }

    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    final rawCleaned = json['hotspot_cleaned'];
    final String cleanedStr = rawCleaned == true || rawCleaned == 'YES' || rawCleaned == 'yes'
        ? 'YES'
        : (rawCleaned == false || rawCleaned == 'NO' || rawCleaned == 'no' ? 'NO' : (rawCleaned?.toString() ?? 'YES'));

    final rawTeam = json['team_members'];
    int teamCount = 1;
    List<String> membersList = [];

    if (rawTeam is List) {
      membersList = rawTeam.map((e) => e.toString()).toList();
      teamCount = membersList.length;
    } else if (rawTeam is String) {
      if (rawTeam.contains(',')) {
        membersList = rawTeam.split(',').map((e) => e.trim()).toList();
        teamCount = membersList.length;
      } else {
        final parsedInt = int.tryParse(rawTeam);
        if (parsedInt != null) {
          teamCount = parsedInt;
        } else {
          membersList = [rawTeam];
          teamCount = 1;
        }
      }
    } else if (rawTeam is int) {
      teamCount = rawTeam;
    }

    final weight = json['total_weight_kg']?.toString() ?? json['total_weight']?.toString();
    final collectionId = json['hotsport_collection_id'] ?? json['hotspot_collection_id'];

    String? driverName;
    String? driverUsername;
    if (json['cleaned_by_user'] is Map) {
      driverName = json['cleaned_by_user']['name']?.toString();
      driverUsername = json['cleaned_by_user']['username']?.toString();
    } else if (json['cleaned_by'] is Map) {
      driverName = json['cleaned_by']['name']?.toString();
      driverUsername = json['cleaned_by']['username']?.toString();
    } else if (json['user'] is Map) {
      driverName = json['user']['name']?.toString();
      driverUsername = json['user']['username']?.toString();
    }
    driverName ??= json['driver_name']?.toString() ?? json['cleaned_by_name']?.toString() ?? json['user_name']?.toString();
    driverUsername ??= json['driver_username']?.toString() ?? json['username']?.toString();

    String? locationName = json['location']?.toString() ??
        json['hotspot_location']?.toString() ??
        json['street_name']?.toString() ??
        json['habitation_name']?.toString() ??
        json['address']?.toString();
    String? panchayatName = json['panchayat_name']?.toString() ?? json['panchayat']?.toString();

    return HotspotCleaningModel(
      id: json['id'] ?? '',
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      hotspotId: json['hotspot_id'],
      hotspotCode: (json['hotspot_code'] ?? '').toString(),
      hotspotCleaned: cleanedStr,
      cleaningDate: (json['cleaning_date'] ?? '').toString(),
      cleanedBy: json['cleaned_by'],
      status: (json['status'] ?? 'in_progress').toString(),
      totalWeightKg: weight,
      hotsportCollectionId: collectionId,
      teamMembersList: membersList,
      remarks: json['remarks']?.toString(),
      teamMembers: teamCount,
      beforePhotos: parsePhotos(json['before_photos'] ?? json['before_photos_files']),
      duringPhotos: parsePhotos(json['during_photos'] ?? json['during_photos_files']),
      afterPhotos: parsePhotos(json['after_photos'] ?? json['after_photos_files']),
      createdAt: parseDate(json['created_at']),
      locationName: locationName,
      panchayatName: panchayatName,
      driverName: driverName,
      driverUsername: driverUsername,
      operationTargetType: json['operation_target_type']?.toString(),
      compostUnitId: json['compost_unit_id'] ??
          (json['compost_unit'] is Map ? json['compost_unit']['id'] : null),
      shedUnitId: json['segregation_shed_unit_id'] ??
          json['shed_unit_id'] ??
          (json['segregation_shed_unit'] is Map
              ? json['segregation_shed_unit']['id']
              : null),
      dumpsiteId: json['dumpsite_id'] ??
          (json['dumpsite'] is Map ? json['dumpsite']['id'] : null),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'hotspot_id': hotspotId,
      'hotspot_code': hotspotCode,
      'hotspot_cleaned': hotspotCleaned,
      'cleaning_date': cleaningDate,
      'cleaned_by': cleanedBy,
      'status': status,
      if (totalWeightKg != null) 'total_weight_kg': totalWeightKg,
      if (hotsportCollectionId != null) 'hotsport_collection_id': hotsportCollectionId,
      if (operationTargetType != null)
        'operation_target_type': operationTargetType,
      if (compostUnitId != null) 'compost_unit_id': compostUnitId,
      if (shedUnitId != null) 'segregation_shed_unit_id': shedUnitId,
      if (dumpsiteId != null) 'dumpsite_id': dumpsiteId,
      'team_members': teamMembersList.isNotEmpty ? teamMembersList : teamMembers,
      'remarks': remarks,
      'before_photos': beforePhotos,
      'during_photos': duringPhotos,
      'after_photos': afterPhotos,
      'created_at': createdAt?.toIso8601String(),
    };
  }
}
