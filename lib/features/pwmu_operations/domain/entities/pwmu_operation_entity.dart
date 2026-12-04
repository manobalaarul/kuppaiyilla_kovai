import 'package:equatable/equatable.dart';

class PwmuLocationInfo extends Equatable {
  final String code;
  final Map<String, String> translations;

  const PwmuLocationInfo({
    required this.code,
    this.translations = const {},
  });

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? code;
  }

  @override
  List<Object?> get props => [code, translations];
}

class PwmuUnitInfo extends Equatable {
  final dynamic id;
  final String pwmuUnitId;
  final String pwmuName;
  final String? districtCode;
  final String? districtName;
  final String? blockCode;
  final String? blockName;
  final String? panchayatCode;
  final String? panchayatName;
  final String status;
  final String plasticOpeningStock;
  final String plasticCurrentStock;
  final String recycledOpeningStock;
  final String recycledCurrentStock;
  final String otherOpeningStock;
  final String otherCurrentStock;

  const PwmuUnitInfo({
    required this.id,
    required this.pwmuUnitId,
    required this.pwmuName,
    this.districtCode,
    this.districtName,
    this.blockCode,
    this.blockName,
    this.panchayatCode,
    this.panchayatName,
    this.status = 'ACTIVE',
    this.plasticOpeningStock = '0.00',
    this.plasticCurrentStock = '0.00',
    this.recycledOpeningStock = '0.00',
    this.recycledCurrentStock = '0.00',
    this.otherOpeningStock = '0.00',
    this.otherCurrentStock = '0.00',
  });

  String get displayName {
    if (pwmuUnitId.isNotEmpty && pwmuName.isNotEmpty) {
      if (pwmuName.toLowerCase().contains(pwmuUnitId.toLowerCase())) {
        return '$pwmuName ($pwmuUnitId)';
      }
      return '$pwmuUnitId $pwmuName ($pwmuUnitId)';
    }
    return pwmuName.isNotEmpty ? pwmuName : pwmuUnitId;
  }

  String get facilityBadgeText {
    final bName = blockName?.isNotEmpty == true ? blockName! : (blockCode ?? '');
    final pName = panchayatName?.isNotEmpty == true ? panchayatName! : (panchayatCode ?? '');
    final loc = [pName, bName].where((s) => s.isNotEmpty).join(', ');
    final base = pwmuName.toLowerCase().contains(pwmuUnitId.toLowerCase())
        ? pwmuName
        : '$pwmuUnitId $pwmuName';
    return loc.isNotEmpty ? '$base ($loc)' : base;
  }

  @override
  List<Object?> get props => [
        id,
        pwmuUnitId,
        pwmuName,
        districtCode,
        districtName,
        blockCode,
        blockName,
        panchayatCode,
        panchayatName,
        status,
        plasticOpeningStock,
        plasticCurrentStock,
        recycledOpeningStock,
        recycledCurrentStock,
        otherOpeningStock,
        otherCurrentStock,
      ];
}

class PwmuOperationEntity extends Equatable {
  final int id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String pwmuUnitId;
  final dynamic compostUnitId;
  final String? compostUnitName;
  final dynamic workerId;
  final String operationDate;
  final String? machineDate;
  final String totalWeight;
  final String shedWeight;
  final String balanceWeight;
  final String materialType;
  final String status;
  final String? remarks;
  final List<String> photos;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final PwmuLocationInfo? district;
  final PwmuLocationInfo? block;
  final PwmuLocationInfo? panchayat;
  final PwmuUnitInfo? pwmuUnit;
  final bool canDelete;
  final String? deleteLockReason;
  final String? workerName;
  final String plasticWeight;
  final String recycledWeight;
  final String otherWeight;
  final dynamic operationalStatusId;

  const PwmuOperationEntity({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.pwmuUnitId,
    this.compostUnitId,
    this.compostUnitName,
    this.workerId,
    required this.operationDate,
    this.machineDate,
    required this.totalWeight,
    required this.shedWeight,
    required this.balanceWeight,
    required this.materialType,
    required this.status,
    this.remarks,
    this.photos = const [],
    this.createdAt,
    this.updatedAt,
    this.district,
    this.block,
    this.panchayat,
    this.pwmuUnit,
    this.canDelete = true,
    this.deleteLockReason,
    this.workerName,
    this.plasticWeight = '0.00',
    this.recycledWeight = '0.00',
    this.otherWeight = '0.00',
    this.operationalStatusId,
  });

  bool get isConfirmed {
    final s = status.toUpperCase().trim();
    return s == 'C' || s == 'CONFIRMED';
  }

  bool get isNew {
    final s = status.toUpperCase().trim();
    return s == 'N' || s == 'NEW' || s == 'OPEN';
  }

  double get totalWeightAsDouble => double.tryParse(totalWeight) ?? 0.0;
  double get shedWeightAsDouble => double.tryParse(shedWeight) ?? 0.0;
  double get balanceWeightAsDouble => double.tryParse(balanceWeight) ?? 0.0;

  @override
  List<Object?> get props => [
        id,
        districtCode,
        blockCode,
        panchayatCode,
        pwmuUnitId,
        compostUnitId,
        compostUnitName,
        workerId,
        operationDate,
        machineDate,
        totalWeight,
        shedWeight,
        balanceWeight,
        materialType,
        status,
        remarks,
        photos,
        createdAt,
        updatedAt,
        district,
        block,
        panchayat,
        pwmuUnit,
        canDelete,
        deleteLockReason,
        workerName,
        plasticWeight,
        recycledWeight,
        otherWeight,
        operationalStatusId,
      ];
}

