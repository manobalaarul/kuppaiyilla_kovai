import 'package:equatable/equatable.dart';

class ProcessingUnitOption extends Equatable {
  final dynamic id;
  final String unitCode;
  final String unitName;

  const ProcessingUnitOption({
    required this.id,
    required this.unitCode,
    required this.unitName,
  });

  String get displayName {
    if (unitCode.isNotEmpty && unitName.isNotEmpty && unitCode != unitName) {
      return '$unitCode - $unitName';
    }
    return unitName.isNotEmpty ? unitName : unitCode;
  }

  @override
  List<Object?> get props => [id, unitCode, unitName];
}

class CompostOperationLocation extends Equatable {
  final String code;
  final Map<String, String> translations;

  const CompostOperationLocation({
    required this.code,
    this.translations = const {},
  });

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? code;
  }

  @override
  List<Object?> get props => [code, translations];
}

class CompostOperationUnit extends Equatable {
  final dynamic id;
  final String compostUnitId;
  final String compostName;
  final String status;

  const CompostOperationUnit({
    required this.id,
    required this.compostUnitId,
    required this.compostName,
    this.status = 'ACTIVE',
  });

  String get displayName {
    if (compostUnitId.isNotEmpty && compostName.isNotEmpty) {
      return '$compostUnitId - $compostName';
    }
    return compostName.isNotEmpty ? compostName : compostUnitId;
  }

  @override
  List<Object?> get props => [id, compostUnitId, compostName, status];
}

class CompostOperationEntity extends Equatable {
  final int id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final dynamic compostUnitId;
  final String operationDate;
  final String totalWeightKg;
  final String balanceWeight;
  final String wetWasteReceived;
  final String dryWasteReceived;
  final String plasticWasteReceived;
  final String sanitaryWasteReceived;
  final String electronicWasteReceived;
  final dynamic mccUnitId;
  final dynamic segregationUnitId;
  final dynamic vermicompostUnitId;
  final dynamic plasticUnitId;
  final dynamic otherUnitId;
  final String? mccWeight;
  final String? segregationWeight;
  final String? vermicompostWeight;
  final String? plasticWeight;
  final String? otherWeight;
  final List<String> photos;
  final String? remarks;
  final String status;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final dynamic doorToDoorCollectionId;
  final String? doorToDoorVehicleNumber;
  final CompostOperationLocation? district;
  final CompostOperationLocation? block;
  final CompostOperationLocation? panchayat;
  final CompostOperationUnit? compostUnit;
  final bool isClosed;
  final bool isLocked;
  final bool? canEditFromApi;
  final String? lockReason;
  final String? operationalStatusCode;
  final String? operationalStatusName;

  const CompostOperationEntity({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.compostUnitId,
    required this.operationDate,
    required this.totalWeightKg,
    this.balanceWeight = '0.00',
    this.wetWasteReceived = '0.00',
    this.dryWasteReceived = '0.00',
    this.plasticWasteReceived = '0.00',
    this.sanitaryWasteReceived = '0.00',
    this.electronicWasteReceived = '0.00',
    this.mccUnitId,
    this.segregationUnitId,
    this.vermicompostUnitId,
    this.plasticUnitId,
    this.otherUnitId,
    this.mccWeight,
    this.segregationWeight,
    this.vermicompostWeight,
    this.plasticWeight,
    this.otherWeight,
    this.photos = const [],
    this.remarks,
    this.status = 'N',
    this.createdAt,
    this.updatedAt,
    this.doorToDoorCollectionId,
    this.doorToDoorVehicleNumber,
    this.district,
    this.block,
    this.panchayat,
    this.compostUnit,
    this.isClosed = false,
    this.isLocked = false,
    this.canEditFromApi,
    this.lockReason,
    this.operationalStatusCode,
    this.operationalStatusName,
  });

  /// True if the operational status is closed or verified/confirmed.
  bool get isOperationalStatusClosed {
    final s = status.trim().toLowerCase();
    if (s == 'close' || s == 'closed' || s == 'c') return true;
    if (isClosed) return true;
    final opCode = operationalStatusCode?.trim().toLowerCase();
    if (opCode == 'close' || opCode == 'closed') return true;
    return false;
  }

  bool get isConfirmed => status.toUpperCase() == 'C' || isOperationalStatusClosed;

  /// In Compost unit operation when operational status is close don't allow editing.
  bool get canEdit {
    if (isOperationalStatusClosed) return false;
    if (isLocked) return false;
    if (canEditFromApi == false) return false;
    if (status.toUpperCase() == 'C') return false;
    return true;
  }

  String getDistrictName([String lang = 'en']) {
    return district?.getName(lang) ?? districtCode;
  }

  String getBlockName([String lang = 'en']) {
    return block?.getName(lang) ?? blockCode;
  }

  String getPanchayatName([String lang = 'en']) {
    return panchayat?.getName(lang) ?? panchayatCode;
  }

  String get compostUnitName {
    return compostUnit?.displayName ?? 'Compost Pit #$compostUnitId';
  }

  double get totalWeightAsDouble => double.tryParse(totalWeightKg) ?? 0.0;
  double get balanceWeightAsDouble => double.tryParse(balanceWeight) ?? 0.0;

  @override
  List<Object?> get props => [
    id,
    districtCode,
    blockCode,
    panchayatCode,
    compostUnitId,
    operationDate,
    totalWeightKg,
    balanceWeight,
    wetWasteReceived,
    dryWasteReceived,
    plasticWasteReceived,
    sanitaryWasteReceived,
    electronicWasteReceived,
    mccUnitId,
    segregationUnitId,
    vermicompostUnitId,
    plasticUnitId,
    otherUnitId,
    mccWeight,
    segregationWeight,
    vermicompostWeight,
    plasticWeight,
    otherWeight,
    photos,
    remarks,
    status,
    createdAt,
    updatedAt,
    doorToDoorCollectionId,
    doorToDoorVehicleNumber,
    district,
    block,
    panchayat,
    compostUnit,
    isClosed,
    isLocked,
    canEditFromApi,
    lockReason,
    operationalStatusCode,
    operationalStatusName,
  ];
}

