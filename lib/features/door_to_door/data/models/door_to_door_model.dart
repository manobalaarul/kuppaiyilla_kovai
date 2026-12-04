import '../../domain/entities/door_to_door_entity.dart';

class DoorToDoorLocationItemModel extends DoorToDoorLocationItem {
  const DoorToDoorLocationItemModel({
    super.id,
    required super.code,
    super.translations = const {},
    super.isActive = true,
  });

  factory DoorToDoorLocationItemModel.fromJson(Map<String, dynamic> json) {
    final transMap = <String, String>{};
    if (json['translations'] is Map) {
      final t = json['translations'] as Map;
      t.forEach((k, v) {
        if (v is Map && v['name'] != null) {
          transMap[k.toString()] = v['name'].toString();
        } else if (v is String) {
          transMap[k.toString()] = v;
        }
      });
    }

    final code = (json['district_code'] ??
            json['block_code'] ??
            json['panchayat_code'] ??
            json['habitation_code'] ??
            json['street_code'] ??
            json['code'] ??
            '')
        .toString();

    return DoorToDoorLocationItemModel(
      id: json['id'],
      code: code,
      translations: transMap,
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'] == '1' ||
          json['is_active'] == 'true',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'code': code,
      'translations': translations.map((k, v) => MapEntry(k, {'name': v})),
      'is_active': isActive,
    };
  }
}

class DoorToDoorHabitationModel extends DoorToDoorHabitation {
  const DoorToDoorHabitationModel({
    super.id,
    required super.habitationCode,
    required super.panchayatCode,
    required super.blockCode,
    required super.districtCode,
    super.translations = const {},
  });

  factory DoorToDoorHabitationModel.fromJson(Map<String, dynamic> json) {
    final transMap = <String, String>{};
    if (json['translations'] is Map) {
      final t = json['translations'] as Map;
      t.forEach((k, v) {
        if (v is Map && v['name'] != null) {
          transMap[k.toString()] = v['name'].toString();
        } else if (v is String) {
          transMap[k.toString()] = v;
        }
      });
    } else if (json['name'] != null) {
      transMap['en'] = json['name'].toString();
      transMap['ta'] = json['name'].toString();
    }

    return DoorToDoorHabitationModel(
      id: json['id'],
      habitationCode: (json['habitation_code'] ?? json['code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      districtCode: (json['district_code'] ?? '').toString(),
      translations: transMap,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'habitation_code': habitationCode,
    'panchayat_code': panchayatCode,
    'block_code': blockCode,
    'district_code': districtCode,
    'translations': translations.map((k, v) => MapEntry(k, {'name': v})),
  };
}

class DoorToDoorStreetModel extends DoorToDoorStreet {
  const DoorToDoorStreetModel({
    super.id,
    required super.streetCode,
    super.habitationCode,
    super.panchayatCode,
    super.blockCode,
    super.districtCode,
    super.translations = const {},
    super.isActive = true,
    super.commercialCount,
    super.residentialHouseCount,
  });

  factory DoorToDoorStreetModel.fromJson(Map<String, dynamic> json) {
    final transMap = <String, String>{};
    if (json['translations'] is Map) {
      final t = json['translations'] as Map;
      t.forEach((k, v) {
        if (v is Map && v['name'] != null) {
          transMap[k.toString()] = v['name'].toString();
        } else if (v is String) {
          transMap[k.toString()] = v;
        }
      });
    } else if (json['street_name'] != null) {
      transMap['en'] = json['street_name'].toString();
      transMap['ta'] = json['street_name'].toString();
    } else if (json['name'] != null) {
      transMap['en'] = json['name'].toString();
      transMap['ta'] = json['name'].toString();
    }

    return DoorToDoorStreetModel(
      id: json['id'],
      streetCode: (json['street_code'] ?? json['code'] ?? '').toString(),
      habitationCode: json['habitation_code']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      districtCode: json['district_code']?.toString(),
      translations: transMap,
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'] == '1' ||
          json['is_active'] == 'true',
      commercialCount: int.tryParse(json['commercial_count']?.toString() ?? ''),
      residentialHouseCount: int.tryParse(
        json['residential_house_count']?.toString() ?? '',
      ),
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'street_code': streetCode,
    if (habitationCode != null) 'habitation_code': habitationCode,
    if (panchayatCode != null) 'panchayat_code': panchayatCode,
    if (blockCode != null) 'block_code': blockCode,
    if (districtCode != null) 'district_code': districtCode,
    'translations': translations.map((k, v) => MapEntry(k, {'name': v})),
    'is_active': isActive,
    if (commercialCount != null) 'commercial_count': commercialCount,
    if (residentialHouseCount != null)
      'residential_house_count': residentialHouseCount,
  };
}

class DoorToDoorModel extends DoorToDoorEntity {
  const DoorToDoorModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    super.habitationCode,
    super.streetCode,
    required super.vehicleNumber,
    super.driver,
    required super.collectionDate,
    required super.weight,
    super.teamMembers = const [],
    super.createdAt,
    super.updatedAt,
    super.deletedAt,
    super.storageLocationMapping,
    super.shedUnitId,
    super.compostUnitId,
    super.photos = const [],
    super.district,
    super.block,
    super.panchayat,
    super.habitation,
    super.street,
    super.status,
    super.operationalStatusId,
    super.photoUrl,
    super.photoPath,
    super.commercialCount,
    super.residentialHouseCount,
  });

  factory DoorToDoorModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    List<String> parseTeamMembers(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      return [raw.toString()];
    }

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

    DoorToDoorLocationItemModel? parseLocationItem(dynamic raw, String fallbackCode) {
      if (raw == null) return null;
      if (raw is Map<String, dynamic>) {
        return DoorToDoorLocationItemModel.fromJson(raw);
      }
      if (raw is String && raw.isNotEmpty) {
        return DoorToDoorLocationItemModel(
          code: fallbackCode.isNotEmpty ? fallbackCode : raw,
          translations: {'en': raw, 'ta': raw},
        );
      }
      return null;
    }

    final districtCode = (json['district_code'] ?? '').toString();
    final blockCode = (json['block_code'] ?? '').toString();
    final panchayatCode = (json['panchayat_code'] ?? '').toString();
    final habitationCode = (json['habitation_code'] ??
            (json['habitation'] is String ? json['habitation'] : null))
        ?.toString();
    final streetCode = (json['street_code'] ??
            (json['street'] is String ? json['street'] : null))
        ?.toString();

    return DoorToDoorModel(
      id: json['id'] ?? '',
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      habitationCode: habitationCode,
      streetCode: streetCode,
      vehicleNumber: (json['vehicle_number'] ?? '').toString(),
      driver: json['driver'] ?? json['driver_id'],
      collectionDate: (json['collection_date'] ?? '').toString(),
      weight: (json['weight'] ?? json['weight_kg'] ?? '0.00').toString(),
      teamMembers: parseTeamMembers(json['team_members'] ?? json['worker_ids']),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      deletedAt: parseDate(json['deleted_at']),
      storageLocationMapping: json['storage_location_mapping']?.toString(),
      shedUnitId:
          json['segregation_shed_unit_id'] ??
          json['shed_unit_id'] ??
          (json['segregation_shed_unit'] is Map
              ? json['segregation_shed_unit']['id']
              : null) ??
          (json['shed_unit'] is Map ? json['shed_unit']['id'] : null),
      compostUnitId: json['compost_unit_id'],
      photos: parsePhotos(json['photos'] ?? json['photos_files']),
      district: parseLocationItem(json['district'], districtCode),
      block: parseLocationItem(json['block'], blockCode),
      panchayat: parseLocationItem(json['panchayat'], panchayatCode),
      habitation: parseLocationItem(json['habitation'], habitationCode ?? ''),
      street: parseLocationItem(json['street'], streetCode ?? ''),
      status: json['status']?.toString(),
      operationalStatusId: json['operational_status_id'],
      photoUrl: json['photo_url']?.toString(),
      photoPath: json['photo_path']?.toString(),
      commercialCount: int.tryParse(json['commercial_count']?.toString() ?? ''),
      residentialHouseCount: int.tryParse(
        json['residential_house_count']?.toString() ?? '',
      ),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      if (habitationCode != null) 'habitation_code': habitationCode,
      if (streetCode != null) 'street_code': streetCode,
      'vehicle_number': vehicleNumber,
      'driver': driver,
      'collection_date': collectionDate,
      'weight': weight,
      'team_members': teamMembers,
      if (createdAt != null) 'created_at': createdAt?.toIso8601String(),
      if (updatedAt != null) 'updated_at': updatedAt?.toIso8601String(),
      if (deletedAt != null) 'deleted_at': deletedAt?.toIso8601String(),
      if (storageLocationMapping != null)
        'storage_location_mapping': storageLocationMapping,
      if (shedUnitId != null) 'shed_unit_id': shedUnitId,
      if (compostUnitId != null) 'compost_unit_id': compostUnitId,
      if (photos.isNotEmpty) 'photos': photos,
      if (status != null) 'status': status,
      if (operationalStatusId != null) 'operational_status_id': operationalStatusId,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (photoPath != null) 'photo_path': photoPath,
      if (commercialCount != null) 'commercial_count': commercialCount,
      if (residentialHouseCount != null)
        'residential_house_count': residentialHouseCount,
      if (district != null)
        'district': (district as DoorToDoorLocationItemModel).toJson(),
      if (block != null) 'block': (block as DoorToDoorLocationItemModel).toJson(),
      if (panchayat != null)
        'panchayat': (panchayat as DoorToDoorLocationItemModel).toJson(),
      if (habitation != null)
        'habitation': (habitation as DoorToDoorLocationItemModel).toJson(),
      if (street != null)
        'street': (street as DoorToDoorLocationItemModel).toJson(),
    };
  }
}

class DoorToDoorCompostUnitModel extends DoorToDoorCompostUnit {
  const DoorToDoorCompostUnitModel({
    required super.id,
    required super.compostUnitCode,
    required super.compostName,
    super.districtCode,
    super.blockCode,
    super.panchayatCode,
    super.status,
  });

  factory DoorToDoorCompostUnitModel.fromJson(Map<String, dynamic> json) {
    return DoorToDoorCompostUnitModel(
      id: json['id'],
      compostUnitCode: (json['compost_unit_id'] ?? json['code'] ?? '').toString(),
      compostName: (json['compost_name'] ?? json['name'] ?? '').toString(),
      districtCode: json['district_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'compost_unit_id': compostUnitCode,
    'compost_name': compostName,
    if (districtCode != null) 'district_code': districtCode,
    if (blockCode != null) 'block_code': blockCode,
    if (panchayatCode != null) 'panchayat_code': panchayatCode,
    if (status != null) 'status': status,
  };
}

class DoorToDoorCompostUnitOperationModel extends DoorToDoorCompostUnitOperation {
  const DoorToDoorCompostUnitOperationModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    required super.compostUnitId,
    super.operationDate,
    super.totalWeightKg,
    super.compostUnit,
  });

  factory DoorToDoorCompostUnitOperationModel.fromJson(Map<String, dynamic> json) {
    DoorToDoorCompostUnitModel? unit;
    if (json['compost_unit'] is Map<String, dynamic>) {
      unit = DoorToDoorCompostUnitModel.fromJson(
        json['compost_unit'] as Map<String, dynamic>,
      );
    } else if (json['compost_unit_id'] != null) {
      unit = DoorToDoorCompostUnitModel(
        id: json['compost_unit_id'],
        compostUnitCode: json['compost_unit_id'].toString(),
        compostName: 'Compost Unit #${json['compost_unit_id']}',
        districtCode: json['district_code']?.toString(),
        blockCode: json['block_code']?.toString(),
        panchayatCode: json['panchayat_code']?.toString(),
      );
    }

    return DoorToDoorCompostUnitOperationModel(
      id: json['id'],
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      compostUnitId: json['compost_unit_id'],
      operationDate: json['operation_date']?.toString(),
      totalWeightKg: json['total_weight_kg']?.toString(),
      compostUnit: unit,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'compost_unit_id': compostUnitId,
    if (operationDate != null) 'operation_date': operationDate,
    if (totalWeightKg != null) 'total_weight_kg': totalWeightKg,
    if (compostUnit != null)
      'compost_unit': (compostUnit is DoorToDoorCompostUnitModel
          ? (compostUnit as DoorToDoorCompostUnitModel).toJson()
          : {
              'id': compostUnit!.id,
              'compost_unit_id': compostUnit!.compostUnitCode,
              'compost_name': compostUnit!.compostName,
              'district_code': compostUnit!.districtCode,
              'block_code': compostUnit!.blockCode,
              'panchayat_code': compostUnit!.panchayatCode,
            }),
  };
}

class DoorToDoorSegregationShedUnitModel extends DoorToDoorSegregationShedUnit {
  const DoorToDoorSegregationShedUnitModel({
    required super.id,
    required super.shedUnitCode,
    required super.shedName,
    super.districtCode,
    super.blockCode,
    super.panchayatCode,
    super.status,
  });

  factory DoorToDoorSegregationShedUnitModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return DoorToDoorSegregationShedUnitModel(
      id: json['id'],
      shedUnitCode:
          (json['shed_unit_id'] ??
                  json['segregation_shed_unit_id'] ??
                  json['scsh_unit_id'] ??
                  json['code'] ??
                  '')
              .toString(),
      shedName: (json['shed_name'] ?? json['name'] ?? '').toString(),
      districtCode: json['district_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      status: json['status']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'shed_unit_id': shedUnitCode,
    'shed_name': shedName,
    if (districtCode != null) 'district_code': districtCode,
    if (blockCode != null) 'block_code': blockCode,
    if (panchayatCode != null) 'panchayat_code': panchayatCode,
    if (status != null) 'status': status,
  };
}

class DoorToDoorSegregationShedOperationModel
    extends DoorToDoorSegregationShedOperation {
  const DoorToDoorSegregationShedOperationModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    required super.shedUnitId,
    super.operationDate,
    super.totalWeightKg,
    super.shedUnit,
  });

  factory DoorToDoorSegregationShedOperationModel.fromJson(
    Map<String, dynamic> json,
  ) {
    final rawUnit = json['shed_unit'] ?? json['segregation_shed_unit'];
    final resolvedUnitId =
        json['segregation_shed_unit_id'] ??
        json['scsh_unit_id'] ??
        json['shed_unit_id'] ??
        (rawUnit is Map ? rawUnit['id'] : null);

    DoorToDoorSegregationShedUnitModel? unit;
    if (rawUnit is Map<String, dynamic>) {
      unit = DoorToDoorSegregationShedUnitModel.fromJson({
        ...rawUnit,
        if (rawUnit['district_code'] == null && json['district_code'] != null)
          'district_code': json['district_code'],
        if (rawUnit['block_code'] == null && json['block_code'] != null)
          'block_code': json['block_code'],
        if (rawUnit['panchayat_code'] == null && json['panchayat_code'] != null)
          'panchayat_code': json['panchayat_code'],
      });
    } else if (resolvedUnitId != null &&
        resolvedUnitId.toString().isNotEmpty) {
      unit = DoorToDoorSegregationShedUnitModel(
        id: resolvedUnitId,
        shedUnitCode: (json['shed_unit_id'] ?? resolvedUnitId).toString(),
        shedName:
            (json['shed_name'] ?? 'Segregation Shed #$resolvedUnitId')
                .toString(),
        districtCode: json['district_code']?.toString(),
        blockCode: json['block_code']?.toString(),
        panchayatCode: json['panchayat_code']?.toString(),
      );
    }

    return DoorToDoorSegregationShedOperationModel(
      id: json['id'],
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      shedUnitId: resolvedUnitId,
      operationDate: json['operation_date']?.toString(),
      totalWeightKg:
          (json['total_weight'] ?? json['total_weight_kg'])?.toString(),
      shedUnit: unit,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'segregation_shed_unit_id': shedUnitId,
    if (operationDate != null) 'operation_date': operationDate,
    if (totalWeightKg != null) 'total_weight_kg': totalWeightKg,
    if (shedUnit != null)
      'shed_unit': (shedUnit is DoorToDoorSegregationShedUnitModel
          ? (shedUnit as DoorToDoorSegregationShedUnitModel).toJson()
          : {
              'id': shedUnit!.id,
              'shed_unit_id': shedUnit!.shedUnitCode,
              'shed_name': shedUnit!.shedName,
              'district_code': shedUnit!.districtCode,
              'block_code': shedUnit!.blockCode,
              'panchayat_code': shedUnit!.panchayatCode,
            }),
  };
}

class DoorToDoorVehicleModel extends DoorToDoorVehicle {
  const DoorToDoorVehicleModel({
    super.id,
    required super.vehicleNumber,
    super.vehicleType,
    super.driverId,
    super.driverName,
    super.teamMemberIds = const [],
    super.teamMemberNames = const [],
  });

  factory DoorToDoorVehicleModel.fromJson(Map<String, dynamic> json) {
    dynamic driverId;
    String? driverName;

    if (json['drivers'] is List && (json['drivers'] as List).isNotEmpty) {
      final firstDriver = (json['drivers'] as List).first;
      if (firstDriver is Map<String, dynamic>) {
        driverId = firstDriver['id'] ?? firstDriver['driver_id'];
        final name = firstDriver['name'] ?? firstDriver['driver_name'];
        final mobile = firstDriver['mobile'] ?? firstDriver['phone'];
        driverName = mobile != null && mobile.toString().isNotEmpty
            ? '$name ($mobile)'
            : name?.toString();
      } else if (firstDriver != null) {
        driverId = firstDriver;
        driverName = firstDriver.toString();
      }
    } else if (json['driver'] is Map<String, dynamic>) {
      final d = json['driver'] as Map<String, dynamic>;
      driverId = d['id'] ?? d['driver_id'] ?? d['user_id'];
      final name = d['name'] ?? d['driver_name'] ?? d['user_name'];
      final mobile = d['mobile'] ?? d['phone'];
      driverName = mobile != null && mobile.toString().isNotEmpty
          ? '$name ($mobile)'
          : name?.toString();
    } else if (json['driver_details'] is Map<String, dynamic>) {
      final d = json['driver_details'] as Map<String, dynamic>;
      driverId = d['id'] ?? d['driver_id'];
      final name = d['name'] ?? d['driver_name'];
      final mobile = d['mobile'] ?? d['phone'];
      driverName = mobile != null && mobile.toString().isNotEmpty
          ? '$name ($mobile)'
          : name?.toString();
    } else {
      driverId = json['driver_id'] ?? json['driver'];
      driverName = (json['driver_name'] ?? json['driver'])?.toString();
    }

    final teamMemberIds = <String>[];
    final teamMemberNames = <String>[];
    final rawTeam = json['workers'] ??
        json['team_members'] ??
        json['team'] ??
        json['worker_ids'] ??
        json['assigned_team'] ??
        json['members'];

    if (rawTeam is List) {
      for (final m in rawTeam) {
        if (m is Map<String, dynamic>) {
          final id = (m['id'] ?? m['worker_id'] ?? m['user_id'])?.toString();
          final name =
              (m['name'] ?? m['worker_name'] ?? m['user_name'] ?? id)?.toString();
          final mobile = (m['mobile'] ?? m['phone'])?.toString();
          final displayName = mobile != null && mobile.isNotEmpty
              ? '$name ($mobile)'
              : (name ?? id ?? '');
          if (id != null && id.isNotEmpty) teamMemberIds.add(id);
          if (displayName.isNotEmpty) teamMemberNames.add(displayName);
        } else if (m != null) {
          final str = m.toString();
          if (str.isNotEmpty) {
            teamMemberIds.add(str);
            teamMemberNames.add(str);
          }
        }
      }
    }

    final vNum = (json['vehicle_number'] ??
            json['vehicle_no'] ??
            json['number'] ??
            json['registration_number'] ??
            json['code'] ??
            '')
        .toString();

    return DoorToDoorVehicleModel(
      id: json['id'] ?? json['vehicle_id'],
      vehicleNumber: vNum,
      vehicleType: (json['vehicle_type'] ?? json['type'])?.toString(),
      driverId: driverId,
      driverName: driverName,
      teamMemberIds: teamMemberIds,
      teamMemberNames: teamMemberNames,
    );
  }

  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'vehicle_number': vehicleNumber,
    if (vehicleType != null) 'vehicle_type': vehicleType,
    if (driverId != null) 'driver_id': driverId,
    if (driverName != null) 'driver_name': driverName,
    if (teamMemberIds.isNotEmpty) 'team_members': teamMemberIds,
  };
}


