import 'package:equatable/equatable.dart';

class DoorToDoorLocationItem extends Equatable {
  final dynamic id;
  final String code;
  final Map<String, String> translations;
  final bool isActive;

  const DoorToDoorLocationItem({
    this.id,
    required this.code,
    this.translations = const {},
    this.isActive = true,
  });

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? code;
  }

  @override
  List<Object?> get props => [id, code, translations, isActive];
}

class DoorToDoorHabitation extends Equatable {
  final dynamic id;
  final String habitationCode;
  final String panchayatCode;
  final String blockCode;
  final String districtCode;
  final Map<String, String> translations;

  const DoorToDoorHabitation({
    this.id,
    required this.habitationCode,
    required this.panchayatCode,
    required this.blockCode,
    required this.districtCode,
    this.translations = const {},
  });

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? habitationCode;
  }

  @override
  List<Object?> get props => [
    id,
    habitationCode,
    panchayatCode,
    blockCode,
    districtCode,
    translations,
  ];
}

class DoorToDoorStreet extends Equatable {
  final dynamic id;
  final String streetCode;
  final String? habitationCode;
  final String? panchayatCode;
  final String? blockCode;
  final String? districtCode;
  final Map<String, String> translations;
  final bool isActive;
  final int? commercialCount;
  final int? residentialHouseCount;

  const DoorToDoorStreet({
    this.id,
    required this.streetCode,
    this.habitationCode,
    this.panchayatCode,
    this.blockCode,
    this.districtCode,
    this.translations = const {},
    this.isActive = true,
    this.commercialCount,
    this.residentialHouseCount,
  });

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? streetCode;
  }

  @override
  List<Object?> get props => [
    id,
    streetCode,
    habitationCode,
    panchayatCode,
    blockCode,
    districtCode,
    translations,
    isActive,
    commercialCount,
    residentialHouseCount,
  ];
}

class DoorToDoorEntity extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String? habitationCode;
  final String? streetCode;
  final String vehicleNumber;
  final dynamic driver;
  final String collectionDate;
  final String weight;
  final List<String> teamMembers;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final DateTime? deletedAt;
  final String? storageLocationMapping;
  final dynamic shedUnitId;
  final dynamic compostUnitId;
  final List<String> photos;
  final DoorToDoorLocationItem? district;
  final DoorToDoorLocationItem? block;
  final DoorToDoorLocationItem? panchayat;
  final DoorToDoorLocationItem? habitation;
  final DoorToDoorLocationItem? street;
  final String? status;
  final dynamic operationalStatusId;
  final String? photoUrl;
  final String? photoPath;
  final int? commercialCount;
  final int? residentialHouseCount;

  const DoorToDoorEntity({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    this.habitationCode,
    this.streetCode,
    required this.vehicleNumber,
    this.driver,
    required this.collectionDate,
    required this.weight,
    this.teamMembers = const [],
    this.createdAt,
    this.updatedAt,
    this.deletedAt,
    this.storageLocationMapping,
    this.shedUnitId,
    this.compostUnitId,
    this.photos = const [],
    this.district,
    this.block,
    this.panchayat,
    this.habitation,
    this.street,
    this.status,
    this.operationalStatusId,
    this.photoUrl,
    this.photoPath,
    this.commercialCount,
    this.residentialHouseCount,
  });

  bool get isClosed =>
      status?.toLowerCase() == 'close' || status?.toLowerCase() == 'closed';
  bool get canEdit => !isClosed;

  String getDistrictName([String lang = 'en']) {
    if (district != null) {
      final name = district!.getName(lang);
      if (name.isNotEmpty) return name;
    }
    return districtCode;
  }

  String getBlockName([String lang = 'en']) {
    if (block != null) {
      final name = block!.getName(lang);
      if (name.isNotEmpty) return name;
    }
    return blockCode;
  }

  String getPanchayatName([String lang = 'en']) {
    if (panchayat != null) {
      final name = panchayat!.getName(lang);
      if (name.isNotEmpty) return name;
    }
    return panchayatCode;
  }

  String? getHabitationName([String lang = 'en']) {
    if (habitation != null) {
      final name = habitation!.getName(lang);
      if (name.isNotEmpty) return name;
    }
    return habitationCode;
  }

  String? getStreetName([String lang = 'en']) {
    if (street != null) {
      final name = street!.getName(lang);
      if (name.isNotEmpty) return name;
    }
    return streetCode;
  }

  double get weightAsDouble => double.tryParse(weight) ?? 0.0;

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    habitationCode,
    streetCode,
    vehicleNumber,
    driver,
    collectionDate,
    weight,
    teamMembers,
    createdAt,
    updatedAt,
    deletedAt,
    storageLocationMapping,
    shedUnitId,
    compostUnitId,
    photos,
    district,
    block,
    panchayat,
    habitation,
    street,
    status,
    operationalStatusId,
    photoUrl,
    photoPath,
    commercialCount,
    residentialHouseCount,
  ];
}

class DoorToDoorCompostUnit extends Equatable {
  final dynamic id;
  final String compostUnitCode;
  final String compostName;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? status;

  const DoorToDoorCompostUnit({
    required this.id,
    required this.compostUnitCode,
    required this.compostName,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.status,
  });

  String get displayName {
    if (compostUnitCode.isNotEmpty && compostName.isNotEmpty) {
      return '$compostUnitCode - $compostName';
    }
    return compostName.isNotEmpty ? compostName : compostUnitCode;
  }

  @override
  List<Object?> get props => [
    id,
    compostUnitCode,
    compostName,
    districtCode,
    blockCode,
    panchayatCode,
    status,
  ];
}

class DoorToDoorCompostUnitOperation extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic compostUnitId;
  final String? operationDate;
  final String? totalWeightKg;
  final DoorToDoorCompostUnit? compostUnit;

  const DoorToDoorCompostUnitOperation({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.compostUnitId,
    this.operationDate,
    this.totalWeightKg,
    this.compostUnit,
  });

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    compostUnitId,
    operationDate,
    totalWeightKg,
    compostUnit,
  ];
}

class DoorToDoorSegregationShedUnit extends Equatable {
  final dynamic id;
  final String shedUnitCode;
  final String shedName;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? status;

  const DoorToDoorSegregationShedUnit({
    required this.id,
    required this.shedUnitCode,
    required this.shedName,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.status,
  });

  String get displayName {
    if (shedUnitCode.isNotEmpty && shedName.isNotEmpty) {
      return '$shedUnitCode - $shedName';
    }
    return shedName.isNotEmpty ? shedName : shedUnitCode;
  }

  @override
  List<Object?> get props => [
    id,
    shedUnitCode,
    shedName,
    districtCode,
    blockCode,
    panchayatCode,
    status,
  ];
}

class DoorToDoorSegregationShedOperation extends Equatable {
  final dynamic id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic shedUnitId;
  final String? operationDate;
  final String? totalWeightKg;
  final DoorToDoorSegregationShedUnit? shedUnit;

  const DoorToDoorSegregationShedOperation({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.shedUnitId,
    this.operationDate,
    this.totalWeightKg,
    this.shedUnit,
  });

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    shedUnitId,
    operationDate,
    totalWeightKg,
    shedUnit,
  ];
}

class DoorToDoorVehicle extends Equatable {
  final dynamic id;
  final String vehicleNumber;
  final String? vehicleType;
  final dynamic driverId;
  final String? driverName;
  final List<String> teamMemberIds;
  final List<String> teamMemberNames;

  const DoorToDoorVehicle({
    this.id,
    required this.vehicleNumber,
    this.vehicleType,
    this.driverId,
    this.driverName,
    this.teamMemberIds = const [],
    this.teamMemberNames = const [],
  });

  @override
  List<Object?> get props => [
    id,
    vehicleNumber,
    vehicleType,
    driverId,
    driverName,
    teamMemberIds,
    teamMemberNames,
  ];
}


