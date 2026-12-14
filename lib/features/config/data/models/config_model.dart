import 'package:equatable/equatable.dart';

class MasterDistrict extends Equatable {
  final String districtCode;
  final Map<String, String> translations;
  final bool isActive;

  const MasterDistrict({
    required this.districtCode,
    required this.translations,
    required this.isActive,
  });

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? districtCode;
  }

  factory MasterDistrict.fromJson(Map<String, dynamic> json) {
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

    return MasterDistrict(
      districtCode: (json['district_code'] ?? '').toString(),
      translations: transMap,
      isActive: json['is_active'] == true || json['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'district_code': districtCode,
      'translations': translations.map((k, v) => MapEntry(k, {'name': v})),
      'is_active': isActive,
    };
  }

  @override
  List<Object?> get props => [districtCode, translations, isActive];
}

class MasterBlock extends Equatable {
  final String blockCode;
  final String districtCode;
  final Map<String, String> translations;
  final bool isActive;

  const MasterBlock({
    required this.blockCode,
    required this.districtCode,
    required this.translations,
    required this.isActive,
  });

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? blockCode;
  }

  factory MasterBlock.fromJson(Map<String, dynamic> json) {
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

    return MasterBlock(
      blockCode: (json['block_code'] ?? '').toString(),
      districtCode: (json['district_code'] ?? '').toString(),
      translations: transMap,
      isActive: json['is_active'] == true || json['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'block_code': blockCode,
      'district_code': districtCode,
      'translations': translations.map((k, v) => MapEntry(k, {'name': v})),
      'is_active': isActive,
    };
  }

  @override
  List<Object?> get props => [blockCode, districtCode, translations, isActive];
}

class MasterPanchayat extends Equatable {
  final dynamic id;
  final String panchayatCode;
  final String blockCode;
  final String districtCode;
  final Map<String, String> translations;
  final bool isActive;

  const MasterPanchayat({
    this.id,
    required this.panchayatCode,
    required this.blockCode,
    required this.districtCode,
    required this.translations,
    required this.isActive,
  });

  String get effectiveId => id != null ? id.toString() : panchayatCode;

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? panchayatCode;
  }

  factory MasterPanchayat.fromJson(Map<String, dynamic> json) {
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

    return MasterPanchayat(
      id: json['id'],
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      districtCode: (json['district_code'] ?? '').toString(),
      translations: transMap,
      isActive: json['is_active'] == true || json['is_active'] == 1,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'panchayat_code': panchayatCode,
      'block_code': blockCode,
      'district_code': districtCode,
      'translations': translations.map((k, v) => MapEntry(k, {'name': v})),
      'is_active': isActive,
    };
  }

  @override
  List<Object?> get props => [
    id,
    panchayatCode,
    blockCode,
    districtCode,
    translations,
    isActive,
  ];
}

class ConfigVehicle extends Equatable {
  final String vehicleNumber;
  final String vehicleType;

  const ConfigVehicle({required this.vehicleNumber, required this.vehicleType});

  factory ConfigVehicle.fromJson(Map<String, dynamic> json) {
    return ConfigVehicle(
      vehicleNumber: (json['vehicle_number'] ?? '').toString(),
      vehicleType: (json['vehicle_type'] ?? 'General').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'vehicle_number': vehicleNumber,
    'vehicle_type': vehicleType,
  };

  @override
  List<Object?> get props => [vehicleNumber, vehicleType];
}

class ConfigQualityStatus extends Equatable {
  final dynamic id;
  final String statusCode;
  final Map<String, String> translations;
  final bool isActive;

  const ConfigQualityStatus({
    required this.id,
    required this.statusCode,
    required this.translations,
    this.isActive = true,
  });

  String getName([String lang = 'en']) {
    return translations[lang] ??
        translations['en'] ??
        statusCode.replaceAll('_', ' ');
  }

  factory ConfigQualityStatus.fromJson(Map<String, dynamic> json) {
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

    return ConfigQualityStatus(
      id: json['id'],
      statusCode: (json['status_code'] ?? '').toString(),
      translations: transMap,
      isActive: json['is_active'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'status_code': statusCode,
    'translations': translations.map((k, v) => MapEntry(k, {'name': v})),
    'is_active': isActive,
  };

  @override
  List<Object?> get props => [id, statusCode, translations, isActive];
}

class ConfigProcessingUnit extends Equatable {
  final dynamic id;
  final String unitCode;
  final String unitName;
  final String? unitType;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String wasteType;
  final String? capacityPerDay;
  final int? operationalHours;
  final String status;
  final bool hasMccUnits;
  final bool hasCompostUnits;
  final bool hasShedUnits;
  final bool hasPwmuUnits;

  const ConfigProcessingUnit({
    required this.id,
    required this.unitCode,
    required this.unitName,
    this.unitType,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.wasteType,
    this.capacityPerDay,
    this.operationalHours,
    required this.status,
    this.hasMccUnits = false,
    this.hasCompostUnits = false,
    this.hasShedUnits = false,
    this.hasPwmuUnits = false,
  });

  String get displayName =>
      unitCode.isNotEmpty ? '$unitCode - $unitName' : unitName;

  factory ConfigProcessingUnit.fromJson(Map<String, dynamic> json) {
    return ConfigProcessingUnit(
      id: json['id'],
      unitCode: (json['unit_code'] ?? '').toString(),
      unitName: (json['unit_name'] ?? json['name'] ?? '').toString(),
      unitType: json['unit_type']?.toString(),
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      wasteType: (json['waste_type'] ?? 'both').toString().toLowerCase(),
      capacityPerDay: json['capacity_per_day']?.toString(),
      operationalHours: json['operational_hours'] is int
          ? json['operational_hours']
          : int.tryParse(json['operational_hours']?.toString() ?? ''),
      status: (json['status'] ?? 'ACTIVE').toString(),
      hasMccUnits: json['has_mcc_units'] == true || json['has_mcc_units'] == 1,
      hasCompostUnits:
          json['has_compost_units'] == true || json['has_compost_units'] == 1,
      hasShedUnits:
          json['has_shed_units'] == true || json['has_shed_units'] == 1,
      hasPwmuUnits:
          json['has_pwmu_units'] == true || json['has_pwmu_units'] == 1,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'unit_code': unitCode,
    'unit_name': unitName,
    'unit_type': unitType,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'waste_type': wasteType,
    'capacity_per_day': capacityPerDay,
    'operational_hours': operationalHours,
    'status': status,
    'has_mcc_units': hasMccUnits,
    'has_compost_units': hasCompostUnits,
    'has_shed_units': hasShedUnits,
    'has_pwmu_units': hasPwmuUnits,
  };

  @override
  List<Object?> get props => [
    id,
    unitCode,
    unitName,
    unitType,
    districtCode,
    blockCode,
    panchayatCode,
    wasteType,
    status,
    hasMccUnits,
    hasCompostUnits,
    hasShedUnits,
    hasPwmuUnits,
  ];
}

class ConfigMccUnit extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String mccUnitId;
  final String mccName;
  final String status;
  final String? unitCode;

  const ConfigMccUnit({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.mccUnitId,
    required this.mccName,
    required this.status,
    this.unitCode,
  });

  String get displayName =>
      mccUnitId.isNotEmpty ? '$mccUnitId - $mccName' : mccName;

  factory ConfigMccUnit.fromJson(Map<String, dynamic> json) {
    return ConfigMccUnit(
      id: json['id'],
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      mccUnitId: (json['mcc_unit_id'] ?? json['code'] ?? '').toString(),
      mccName: (json['mcc_name'] ?? json['name'] ?? '').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      unitCode: json['unit_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'mcc_unit_id': mccUnitId,
    'mcc_name': mccName,
    'status': status,
    'unit_code': unitCode,
  };

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    mccUnitId,
    mccName,
  ];
}

class ConfigCompostUnit extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String compostUnitId;
  final String compostName;
  final String status;
  final String? unitCode;

  const ConfigCompostUnit({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.compostUnitId,
    required this.compostName,
    required this.status,
    this.unitCode,
  });

  String get displayName =>
      compostUnitId.isNotEmpty ? '$compostUnitId - $compostName' : compostName;

  factory ConfigCompostUnit.fromJson(Map<String, dynamic> json) {
    return ConfigCompostUnit(
      id: json['id'],
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      compostUnitId: (json['compost_unit_id'] ?? json['code'] ?? '').toString(),
      compostName: (json['compost_name'] ?? json['name'] ?? '').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      unitCode: json['unit_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'compost_unit_id': compostUnitId,
    'compost_name': compostName,
    'status': status,
    'unit_code': unitCode,
  };

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    compostUnitId,
    compostName,
  ];
}

class ConfigShedUnit extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String shedUnitId;
  final String shedName;
  final String status;
  final String? unitCode;

  const ConfigShedUnit({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.shedUnitId,
    required this.shedName,
    required this.status,
    this.unitCode,
  });

  String get displayName =>
      shedUnitId.isNotEmpty ? '$shedUnitId - $shedName' : shedName;

  factory ConfigShedUnit.fromJson(Map<String, dynamic> json) {
    return ConfigShedUnit(
      id: json['id'],
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      shedUnitId: (json['shed_unit_id'] ?? json['code'] ?? '').toString(),
      shedName: (json['shed_name'] ?? json['name'] ?? '').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      unitCode: json['unit_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'shed_unit_id': shedUnitId,
    'shed_name': shedName,
    'status': status,
    'unit_code': unitCode,
  };

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    shedUnitId,
    shedName,
  ];
}

class ConfigPwmuUnit extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String pwmuUnitId;
  final String pwmuName;
  final String status;
  final String? unitCode;

  const ConfigPwmuUnit({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.pwmuUnitId,
    required this.pwmuName,
    required this.status,
    this.unitCode,
  });

  String get displayName =>
      pwmuUnitId.isNotEmpty ? '$pwmuUnitId - $pwmuName' : pwmuName;

  factory ConfigPwmuUnit.fromJson(Map<String, dynamic> json) {
    return ConfigPwmuUnit(
      id: json['id'],
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      pwmuUnitId: (json['pwmu_unit_id'] ?? json['code'] ?? '').toString(),
      pwmuName: (json['pwmu_name'] ?? json['name'] ?? '').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
      unitCode: json['unit_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'pwmu_unit_id': pwmuUnitId,
    'pwmu_name': pwmuName,
    'status': status,
    'unit_code': unitCode,
  };

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    pwmuUnitId,
    pwmuName,
  ];
}

class ConfigCscUnit extends Equatable {
  final dynamic id;
  final String cscCode;
  final String cscName;
  final String districtCode;
  final String? blockCode;
  final String? latitude;
  final String? longitude;

  const ConfigCscUnit({
    required this.id,
    required this.cscCode,
    required this.cscName,
    required this.districtCode,
    this.blockCode,
    this.latitude,
    this.longitude,
  });

  String get displayName =>
      cscCode.isNotEmpty ? '$cscCode - $cscName' : cscName;

  factory ConfigCscUnit.fromJson(Map<String, dynamic> json) {
    return ConfigCscUnit(
      id: json['id'],
      cscCode: (json['csc_code'] ?? '').toString(),
      cscName: (json['csc_name'] ?? json['name'] ?? '').toString(),
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: json['block_code']?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'csc_code': cscCode,
    'csc_name': cscName,
    'district_code': districtCode,
    'block_code': blockCode,
    'latitude': latitude,
    'longitude': longitude,
  };

  @override
  List<Object?> get props => [
    id,
    cscCode,
    cscName,
    districtCode,
    blockCode,
    latitude,
    longitude,
  ];
}

class ConfigWorker extends Equatable {
  final dynamic id;
  final String? mccUnitId;
  final String workerName;
  final String? phoneNumber;
  final String? address;
  final String? aadhaarNumber;

  const ConfigWorker({
    required this.id,
    this.mccUnitId,
    required this.workerName,
    this.phoneNumber,
    this.address,
    this.aadhaarNumber,
  });

  String get displayName => phoneNumber != null && phoneNumber!.isNotEmpty
      ? '$workerName ($phoneNumber)'
      : workerName;

  factory ConfigWorker.fromJson(Map<String, dynamic> json) {
    return ConfigWorker(
      id: json['id'],
      mccUnitId: json['mcc_unit_id']?.toString(),
      workerName: (json['worker_name'] ?? json['name'] ?? '').toString(),
      phoneNumber: json['phone_number']?.toString(),
      address: json['address']?.toString(),
      aadhaarNumber: json['aadhaar_number']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'mcc_unit_id': mccUnitId,
    'worker_name': workerName,
    'phone_number': phoneNumber,
    'address': address,
    'aadhaar_number': aadhaarNumber,
  };

  @override
  List<Object?> get props => [
    id,
    mccUnitId,
    workerName,
    phoneNumber,
    address,
    aadhaarNumber,
  ];
}

class ConfigUser extends Equatable {
  final dynamic id;
  final String name;
  final String email;
  final String username;
  final String mobile;
  final String status;
  final String? createdAt;
  final String? updatedAt;

  const ConfigUser({
    required this.id,
    required this.name,
    this.email = '',
    this.username = '',
    this.mobile = '',
    this.status = 'active',
    this.createdAt,
    this.updatedAt,
  });

  String get displayName => username.isNotEmpty
      ? '$name ($username)'
      : (mobile.isNotEmpty ? '$name ($mobile)' : name);

  factory ConfigUser.fromJson(Map<String, dynamic> json) {
    return ConfigUser(
      id: json['id'],
      name: (json['name'] ?? json['full_name'] ?? json['username'] ?? '')
          .toString(),
      email: (json['email'] ?? '').toString(),
      username: (json['username'] ?? '').toString(),
      mobile: (json['mobile'] ?? json['phone'] ?? '').toString(),
      status: (json['status'] ?? 'active').toString(),
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'email': email,
    'username': username,
    'mobile': mobile,
    'status': status,
    'created_at': createdAt,
    'updated_at': updatedAt,
  };

  @override
  List<Object?> get props => [
    id,
    name,
    email,
    username,
    mobile,
    status,
    createdAt,
    updatedAt,
  ];
}

class ConfigHotspot extends Equatable {
  final dynamic id;
  final String hotspotCode;
  final String? panchayatCode;
  final String? blockCode;
  final String? districtCode;
  final String? habitationCode;
  final String? habitationName;
  final String? streetName;
  final String? latitude;
  final String? longitude;
  final String? description;
  final String? hotspotType;
  final bool isActive;

  const ConfigHotspot({
    required this.id,
    required this.hotspotCode,
    this.panchayatCode,
    this.blockCode,
    this.districtCode,
    this.habitationCode,
    this.habitationName,
    this.streetName,
    this.latitude,
    this.longitude,
    this.description,
    this.hotspotType,
    this.isActive = true,
  });

  String get displayName {
    final parts = [hotspotCode];
    if (streetName != null && streetName!.isNotEmpty) {
      parts.add(streetName!);
    } else if (habitationName != null && habitationName!.isNotEmpty) {
      parts.add(habitationName!);
    }
    return parts.join(' - ');
  }

  factory ConfigHotspot.fromJson(Map<String, dynamic> json) {
    return ConfigHotspot(
      id: json['id'],
      hotspotCode: (json['hotspot_code'] ?? '').toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      districtCode: json['district_code']?.toString(),
      habitationCode: json['habitation_code']?.toString(),
      habitationName: json['habitation_name']?.toString(),
      streetName: json['street_name']?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      description: json['description']?.toString(),
      hotspotType: json['hotspot_type']?.toString(),
      isActive: json['is_active'] != false,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'hotspot_code': hotspotCode,
    'panchayat_code': panchayatCode,
    'block_code': blockCode,
    'district_code': districtCode,
    'habitation_code': habitationCode,
    'habitation_name': habitationName,
    'street_name': streetName,
    'latitude': latitude,
    'longitude': longitude,
    'description': description,
    'hotspot_type': hotspotType,
    'is_active': isActive,
  };

  @override
  List<Object?> get props => [
    id,
    hotspotCode,
    panchayatCode,
    blockCode,
    districtCode,
    habitationCode,
    habitationName,
    streetName,
    latitude,
    longitude,
    description,
    hotspotType,
    isActive,
  ];
}

class ConfigDoorToDoor extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String collectionDate;
  final String weight;
  final String vehicleNumber;
  final String? habitation;
  final String? street;
  final dynamic driverId;
  final List<dynamic> workerIds;
  final dynamic compostUnitId;

  const ConfigDoorToDoor({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.collectionDate,
    required this.weight,
    required this.vehicleNumber,
    this.habitation,
    this.street,
    this.driverId,
    this.workerIds = const [],
    this.compostUnitId,
  });

  factory ConfigDoorToDoor.fromJson(Map<String, dynamic> json) {
    List<dynamic> parseWorkerIds(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) return raw;
      return [raw];
    }

    String? parseLocName(dynamic raw, dynamic code) {
      if (raw == null) return code?.toString();
      if (raw is Map) {
        if (raw['translations'] is Map) {
          final t = raw['translations'] as Map;
          if (t['en'] is Map && t['en']['name'] != null) {
            return t['en']['name'].toString();
          } else if (t['en'] is String) {
            return t['en'] as String;
          }
        }
        return raw['name']?.toString() ?? code?.toString();
      }
      return raw.toString();
    }

    return ConfigDoorToDoor(
      id: json['id'],
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      collectionDate: (json['collection_date'] ?? '').toString(),
      weight: (json['weight'] ?? json['weight_kg'] ?? '0.00').toString(),
      vehicleNumber: (json['vehicle_number'] ?? '').toString(),
      habitation: parseLocName(json['habitation'], json['habitation_code']),
      street: parseLocName(json['street'], json['street_code']),
      driverId: json['driver_id'] ?? json['driver'],
      workerIds: parseWorkerIds(json['worker_ids'] ?? json['team_members']),
      compostUnitId: json['compost_unit_id'],
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'collection_date': collectionDate,
    'weight': weight,
    'vehicle_number': vehicleNumber,
    if (habitation != null) 'habitation': habitation,
    if (street != null) 'street': street,
    if (driverId != null) 'driver_id': driverId,
    if (workerIds.isNotEmpty) 'worker_ids': workerIds,
    if (compostUnitId != null) 'compost_unit_id': compostUnitId,
  };

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    collectionDate,
    weight,
    vehicleNumber,
    habitation,
    street,
    driverId,
    workerIds,
    compostUnitId,
  ];
}

class ConfigStatusItem extends Equatable {
  final String key;
  final String value;
  final String? badgeColor;
  final String? description;

  const ConfigStatusItem({
    required this.key,
    required this.value,
    this.badgeColor,
    this.description,
  });

  factory ConfigStatusItem.fromJson(Map<String, dynamic> json) {
    return ConfigStatusItem(
      key: (json['key'] ?? json['status_code'] ?? '').toString(),
      value: (json['value'] ?? json['status_name'] ?? '').toString(),
      badgeColor: json['badge_color']?.toString(),
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'key': key,
    'value': value,
    if (badgeColor != null) 'badge_color': badgeColor,
    if (description != null) 'description': description,
  };

  @override
  List<Object?> get props => [key, value, badgeColor, description];
}

class ConfigDoorToDoorInspectionStatus extends Equatable {
  final int id;
  final String operationType;
  final String statusCode;
  final String statusName;

  const ConfigDoorToDoorInspectionStatus({
    required this.id,
    required this.operationType,
    required this.statusCode,
    required this.statusName,
  });

  String get key => statusCode;
  String get value => statusName;

  factory ConfigDoorToDoorInspectionStatus.fromJson(Map<String, dynamic> json) {
    return ConfigDoorToDoorInspectionStatus(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      operationType: (json['operation_type'] ?? '').toString(),
      statusCode: (json['status_code'] ?? '').toString(),
      statusName: (json['status_name'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'operation_type': operationType,
    'status_code': statusCode,
    'status_name': statusName,
  };

  @override
  List<Object?> get props => [id, operationType, statusCode, statusName];
}

class AppConfigModel extends Equatable {
  final String name;
  final String version;
  final String env;
  final List<MasterDistrict> districts;
  final List<MasterBlock> blocks;
  final List<MasterPanchayat> panchayats;
  final List<ConfigVehicle> vehicles;
  final List<ConfigQualityStatus> qualityStatuses;
  final List<ConfigProcessingUnit> processingUnits;
  final List<ConfigMccUnit> mccUnits;
  final List<ConfigCompostUnit> compostUnits;
  final List<ConfigShedUnit> scshUnits;
  final List<ConfigPwmuUnit> pwmuUnits;
  final List<ConfigCscUnit> cscUnits;
  final List<ConfigWorker> workers;
  final List<ConfigHotspot> hotspots;
  final List<ConfigUser> users;
  final List<ConfigDoorToDoor> doorToDoor;
  final List<ConfigStatusItem> statuses;
  final List<ConfigStatusItem> inspectionStatuses;
  final List<ConfigStatusItem> operationStatuses;
  final List<ConfigDoorToDoorInspectionStatus> doorToDoorInspectionStatuses;
  final List<ConfigStatusItem> compostInspectionStatuses;
  final List<ConfigStatusItem> compostUnitInspectionStatuses;
  final List<String> rawCompostInspectionStatuses;

  List<ConfigStatusItem> get operationStatus => operationStatuses;
  List<ConfigDoorToDoorInspectionStatus> get doorToDoorInspectionStatus =>
      doorToDoorInspectionStatuses;
  List<ConfigStatusItem> get compostInspectionStatus =>
      compostInspectionStatuses;
  List<ConfigStatusItem> get compostUnitInspectionStatus =>
      compostUnitInspectionStatuses;

  List<MasterDistrict> get masterDistricts => districts;
  List<MasterBlock> get masterBlocks => blocks;
  List<MasterPanchayat> get masterPanchayats => panchayats;

  const AppConfigModel({
    required this.name,
    required this.version,
    required this.env,
    required this.districts,
    required this.blocks,
    required this.panchayats,
    this.vehicles = const [],
    this.qualityStatuses = const [],
    this.processingUnits = const [],
    this.mccUnits = const [],
    this.compostUnits = const [],
    this.scshUnits = const [],
    this.pwmuUnits = const [],
    this.cscUnits = const [],
    this.workers = const [],
    this.hotspots = const [],
    this.users = const [],
    this.doorToDoor = const [],
    this.statuses = const [],
    this.inspectionStatuses = const [],
    this.operationStatuses = const [],
    this.doorToDoorInspectionStatuses = const [],
    this.compostInspectionStatuses = const [],
    this.compostUnitInspectionStatuses = const [],
    this.rawCompostInspectionStatuses = const [],
  });

  factory AppConfigModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final districtsList = (data['master_districts'] as List? ?? [])
        .map((e) => MasterDistrict.fromJson(e as Map<String, dynamic>))
        .toList();

    final blocksList = (data['master_blocks'] as List? ?? [])
        .map((e) => MasterBlock.fromJson(e as Map<String, dynamic>))
        .toList();

    final panchayatsList = (data['master_panchayats'] as List? ?? [])
        .map((e) => MasterPanchayat.fromJson(e as Map<String, dynamic>))
        .toList();

    final vehiclesList = (data['vehicles'] as List? ?? [])
        .map((e) => ConfigVehicle.fromJson(e as Map<String, dynamic>))
        .toList();

    final qualityList = (data['quality_statuses'] as List? ?? [])
        .map((e) => ConfigQualityStatus.fromJson(e as Map<String, dynamic>))
        .toList();

    final procList = (data['processing_units'] as List? ?? [])
        .map((e) => ConfigProcessingUnit.fromJson(e as Map<String, dynamic>))
        .toList();

    final mccList = (data['mcc_units'] as List? ?? [])
        .map((e) => ConfigMccUnit.fromJson(e as Map<String, dynamic>))
        .toList();

    final compostList = (data['compost_units'] as List? ?? [])
        .map((e) => ConfigCompostUnit.fromJson(e as Map<String, dynamic>))
        .toList();

    final shedList =
        (data['scsh_units'] as List? ?? data['shed_units'] as List? ?? [])
            .map((e) => ConfigShedUnit.fromJson(e as Map<String, dynamic>))
            .toList();

    final pwmuList = (data['pwmu_units'] as List? ?? [])
        .map((e) => ConfigPwmuUnit.fromJson(e as Map<String, dynamic>))
        .toList();

    final cscList = (data['csc_units'] as List? ?? [])
        .map((e) => ConfigCscUnit.fromJson(e as Map<String, dynamic>))
        .toList();

    final workersList = (data['workers'] as List? ?? [])
        .map((e) => ConfigWorker.fromJson(e as Map<String, dynamic>))
        .toList();

    final hotspotsList = (data['hotspots'] as List? ?? [])
        .map((e) => ConfigHotspot.fromJson(e as Map<String, dynamic>))
        .toList();

    final usersList = (data['users'] as List? ?? [])
        .map((e) => ConfigUser.fromJson(e as Map<String, dynamic>))
        .toList();

    final doorToDoorList = (data['door_to_door'] as List? ?? [])
        .map((e) => ConfigDoorToDoor.fromJson(e as Map<String, dynamic>))
        .toList();

    final inspectionStatusesList = (data['inspection_status'] as List? ??
            data['inspection_statuses'] as List? ??
            [])
        .map((e) => ConfigStatusItem.fromJson(e as Map<String, dynamic>))
        .toList();
    final statusesList =
        (data['status'] as List? ?? data['statuses'] as List? ?? [])
            .map((e) => ConfigStatusItem.fromJson(e as Map<String, dynamic>))
            .toList();
    final operationStatusesList = (data['operation_status'] as List? ??
            data['operation_statuses'] as List? ??
            [])
        .map((e) => ConfigStatusItem.fromJson(e as Map<String, dynamic>))
        .toList();

    final d2dInspectionStatusesList = (data['door_to_door_inspection_status']
                as List? ??
            [])
        .map(
          (e) => ConfigDoorToDoorInspectionStatus.fromJson(
            e as Map<String, dynamic>,
          ),
        )
        .toList();

    final compostInspectionList = (data['compost_inspection_status']
                as List? ??
            [])
        .map((e) => ConfigStatusItem.fromJson(e as Map<String, dynamic>))
        .toList();

    final compostUnitInspectionList = (data['compost_unit_inspection_status']
                as List? ??
            [])
        .map((e) => ConfigStatusItem.fromJson(e as Map<String, dynamic>))
        .toList();

    final rawCompostList = (data['compost_inspection_statuses'] as List? ?? [])
        .map((e) => e.toString())
        .toList();

    return AppConfigModel(
      name: (data['name'] ?? 'PB Twins Digitech').toString(),
      version: (data['version'] ?? '1.0.0').toString(),
      env: (data['env'] ?? 'production').toString(),
      districts: districtsList,
      blocks: blocksList,
      panchayats: panchayatsList,
      vehicles: vehiclesList,
      qualityStatuses: qualityList,
      processingUnits: procList,
      mccUnits: mccList,
      compostUnits: compostList,
      scshUnits: shedList,
      pwmuUnits: pwmuList,
      cscUnits: cscList,
      workers: workersList,
      hotspots: hotspotsList,
      users: usersList,
      doorToDoor: doorToDoorList,
      statuses: statusesList,
      inspectionStatuses: inspectionStatusesList,
      operationStatuses: operationStatusesList,
      doorToDoorInspectionStatuses: d2dInspectionStatusesList,
      compostInspectionStatuses: compostInspectionList,
      compostUnitInspectionStatuses: compostUnitInspectionList,
      rawCompostInspectionStatuses: rawCompostList,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'version': version,
      'env': env,
      'master_districts': districts.map((e) => e.toJson()).toList(),
      'master_blocks': blocks.map((e) => e.toJson()).toList(),
      'master_panchayats': panchayats.map((e) => e.toJson()).toList(),
      'vehicles': vehicles.map((e) => e.toJson()).toList(),
      'quality_statuses': qualityStatuses.map((e) => e.toJson()).toList(),
      'processing_units': processingUnits.map((e) => e.toJson()).toList(),
      'mcc_units': mccUnits.map((e) => e.toJson()).toList(),
      'compost_units': compostUnits.map((e) => e.toJson()).toList(),
      'scsh_units': scshUnits.map((e) => e.toJson()).toList(),
      'pwmu_units': pwmuUnits.map((e) => e.toJson()).toList(),
      'csc_units': cscUnits.map((e) => e.toJson()).toList(),
      'workers': workers.map((e) => e.toJson()).toList(),
      'hotspots': hotspots.map((e) => e.toJson()).toList(),
      'users': users.map((e) => e.toJson()).toList(),
      'door_to_door': doorToDoor.map((e) => e.toJson()).toList(),
      'status': statuses.map((e) => e.toJson()).toList(),
      'inspection_status': inspectionStatuses.map((e) => e.toJson()).toList(),
      'operation_status': operationStatuses.map((e) => e.toJson()).toList(),
      'door_to_door_inspection_status':
          doorToDoorInspectionStatuses.map((e) => e.toJson()).toList(),
      'compost_inspection_status':
          compostInspectionStatuses.map((e) => e.toJson()).toList(),
      'compost_unit_inspection_status':
          compostUnitInspectionStatuses.map((e) => e.toJson()).toList(),
      'compost_inspection_statuses': rawCompostInspectionStatuses,
    };
  }

  @override
  List<Object?> get props => [
    name,
    version,
    env,
    districts,
    blocks,
    panchayats,
    vehicles,
    qualityStatuses,
    processingUnits,
    mccUnits,
    compostUnits,
    scshUnits,
    pwmuUnits,
    cscUnits,
    workers,
    hotspots,
    users,
    doorToDoor,
    statuses,
    inspectionStatuses,
    operationStatuses,
    doorToDoorInspectionStatuses,
    compostInspectionStatuses,
    compostUnitInspectionStatuses,
    rawCompostInspectionStatuses,
  ];
}
