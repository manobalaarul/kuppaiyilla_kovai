import '../../domain/entities/compost_operation_entity.dart';

class ProcessingUnitOptionModel extends ProcessingUnitOption {
  const ProcessingUnitOptionModel({
    required super.id,
    required super.unitCode,
    required super.unitName,
  });

  factory ProcessingUnitOptionModel.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    final unitCode = (json['mcc_unit_id'] ??
            json['pwmu_unit_id'] ??
            json['shed_unit_id'] ??
            json['vermicompost_unit_id'] ??
            json['other_unit_id'] ??
            json['unit_id'] ??
            json['code'] ??
            '')
        .toString();
    final unitName = (json['mcc_name'] ??
            json['pwmu_name'] ??
            json['shed_name'] ??
            json['vermicompost_name'] ??
            json['other_unit_name'] ??
            json['name'] ??
            '')
        .toString();

    return ProcessingUnitOptionModel(
      id: id,
      unitCode: unitCode,
      unitName: unitName,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'code': unitCode,
    'name': unitName,
  };
}

class CompostOperationLocationModel extends CompostOperationLocation {
  const CompostOperationLocationModel({
    required super.code,
    super.translations = const {},
  });

  factory CompostOperationLocationModel.fromJson(
    Map<String, dynamic> json,
    String fallbackCode,
  ) {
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
            fallbackCode)
        .toString();

    return CompostOperationLocationModel(
      code: code,
      translations: transMap,
    );
  }

  Map<String, dynamic> toJson() => {
    'code': code,
    'translations': translations.map((k, v) => MapEntry(k, {'name': v})),
  };
}

class CompostOperationUnitModel extends CompostOperationUnit {
  const CompostOperationUnitModel({
    required super.id,
    required super.compostUnitId,
    required super.compostName,
    super.status,
  });

  factory CompostOperationUnitModel.fromJson(Map<String, dynamic> json) {
    return CompostOperationUnitModel(
      id: json['id'],
      compostUnitId: (json['compost_unit_id'] ?? json['code'] ?? '').toString(),
      compostName: (json['compost_name'] ?? json['name'] ?? '').toString(),
      status: (json['status'] ?? 'ACTIVE').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'compost_unit_id': compostUnitId,
    'compost_name': compostName,
    'status': status,
  };
}

class CompostOperationModel extends CompostOperationEntity {
  const CompostOperationModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    required super.compostUnitId,
    required super.operationDate,
    required super.totalWeightKg,
    super.balanceWeight,
    super.wetWasteReceived,
    super.dryWasteReceived,
    super.plasticWasteReceived,
    super.sanitaryWasteReceived,
    super.electronicWasteReceived,
    super.mccUnitId,
    super.segregationUnitId,
    super.vermicompostUnitId,
    super.plasticUnitId,
    super.otherUnitId,
    super.mccWeight,
    super.segregationWeight,
    super.vermicompostWeight,
    super.plasticWeight,
    super.otherWeight,
    super.photos,
    super.remarks,
    super.status,
    super.createdAt,
    super.updatedAt,
    super.doorToDoorCollectionId,
    super.doorToDoorVehicleNumber,
    super.district,
    super.block,
    super.panchayat,
    super.compostUnit,
    super.isClosed,
    super.isLocked,
    super.canEditFromApi,
    super.lockReason,
    super.operationalStatusCode,
    super.operationalStatusName,
  });

  factory CompostOperationModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    bool parseBool(dynamic val) {
      if (val == null) return false;
      if (val is bool) return val;
      if (val is num) return val == 1;
      final s = val.toString().trim().toLowerCase();
      return s == 'true' || s == '1' || s == 'yes';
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

    CompostOperationLocationModel? parseLocation(
      dynamic raw,
      String fallbackCode,
    ) {
      if (raw == null) return null;
      if (raw is Map<String, dynamic>) {
        return CompostOperationLocationModel.fromJson(raw, fallbackCode);
      }
      return null;
    }

    CompostOperationUnitModel? parseCompostUnit(dynamic raw) {
      if (raw == null) return null;
      if (raw is Map<String, dynamic>) {
        return CompostOperationUnitModel.fromJson(raw);
      }
      return null;
    }

    final districtCode = (json['district_code'] ?? '').toString();
    final blockCode = (json['block_code'] ?? '').toString();
    final panchayatCode = (json['panchayat_code'] ?? '').toString();

    String? vehicleNumber;
    if (json['door_to_door_collection'] is Map<String, dynamic>) {
      vehicleNumber =
          json['door_to_door_collection']['vehicle_number']?.toString();
    }

    String? opStatusCode;
    String? opStatusName;
    if (json['operational_status'] is Map<String, dynamic>) {
      opStatusCode = json['operational_status']['status_code']?.toString();
      opStatusName = json['operational_status']['status_name']?.toString();
    }

    final rawStatus = (json['status'] ?? 'N').toString().trim();
    final rawStatusLower = rawStatus.toLowerCase();
    final opCodeLower = opStatusCode?.trim().toLowerCase();

    final isClosed = parseBool(json['is_closed']) ||
        rawStatusLower == 'close' ||
        rawStatusLower == 'closed' ||
        rawStatus.toUpperCase() == 'C' ||
        opCodeLower == 'close' ||
        opCodeLower == 'closed' ||
        json['operational_status_id'] == 2;

    final isLocked = parseBool(json['is_locked']);
    final canEditVal =
        json['can_edit'] != null ? parseBool(json['can_edit']) : null;

    return CompostOperationModel(
      id: json['id'] is int
          ? json['id'] as int
          : (int.tryParse(json['id'].toString()) ?? 0),
      districtCode: districtCode,
      blockCode: blockCode,
      panchayatCode: panchayatCode,
      compostUnitId: json['compost_unit_id'],
      operationDate: (json['operation_date'] ?? '').toString(),
      totalWeightKg: (json['total_weight_kg'] ?? '0.00').toString(),
      balanceWeight: (json['balance_weight'] ?? '0.00').toString(),
      wetWasteReceived: (json['wet_waste_received'] ?? '0.00').toString(),
      dryWasteReceived: (json['dry_waste_received'] ?? '0.00').toString(),
      plasticWasteReceived:
          (json['plastic_waste_received'] ?? '0.00').toString(),
      sanitaryWasteReceived:
          (json['sanitary_waste_received'] ?? '0.00').toString(),
      electronicWasteReceived:
          (json['electronic_waste_received'] ?? '0.00').toString(),
      mccUnitId: json['mcc_unit_id'],
      segregationUnitId: json['segregation_unit_id'],
      vermicompostUnitId: json['vermicompost_unit_id'],
      plasticUnitId: json['plastic_unit_id'],
      otherUnitId: json['other_unit_id'],
      mccWeight: json['mcc_weight']?.toString(),
      segregationWeight: json['segregation_weight']?.toString(),
      vermicompostWeight: json['vermicompost_weight']?.toString(),
      plasticWeight: json['plastic_weight']?.toString(),
      otherWeight: json['other_weight']?.toString(),
      photos: parsePhotos(json['photos']),
      remarks: json['remarks']?.toString(),
      status: rawStatus,
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      doorToDoorCollectionId: json['door_to_door_collection_id'],
      doorToDoorVehicleNumber: vehicleNumber,
      district: parseLocation(json['district'], districtCode),
      block: parseLocation(json['block'], blockCode),
      panchayat: parseLocation(json['panchayat'], panchayatCode),
      compostUnit: parseCompostUnit(json['compost_unit']),
      isClosed: isClosed,
      isLocked: isLocked,
      canEditFromApi: canEditVal,
      lockReason: json['lock_reason']?.toString(),
      operationalStatusCode: opStatusCode,
      operationalStatusName: opStatusName,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'district_code': districtCode,
    'block_code': blockCode,
    'panchayat_code': panchayatCode,
    'compost_unit_id': compostUnitId,
    'operation_date': operationDate,
    'total_weight_kg': totalWeightKg,
    'balance_weight': balanceWeight,
    'wet_waste_received': wetWasteReceived,
    'dry_waste_received': dryWasteReceived,
    'plastic_waste_received': plasticWasteReceived,
    'sanitary_waste_received': sanitaryWasteReceived,
    'electronic_waste_received': electronicWasteReceived,
    if (mccUnitId != null) 'mcc_unit_id': mccUnitId,
    if (segregationUnitId != null) 'segregation_unit_id': segregationUnitId,
    if (vermicompostUnitId != null) 'vermicompost_unit_id': vermicompostUnitId,
    if (plasticUnitId != null) 'plastic_unit_id': plasticUnitId,
    if (otherUnitId != null) 'other_unit_id': otherUnitId,
    if (mccWeight != null) 'mcc_weight': mccWeight,
    if (segregationWeight != null) 'segregation_weight': segregationWeight,
    if (vermicompostWeight != null) 'vermicompost_weight': vermicompostWeight,
    if (plasticWeight != null) 'plastic_weight': plasticWeight,
    if (otherWeight != null) 'other_weight': otherWeight,
    'photos': photos,
    'remarks': remarks,
    'status': status,
    if (doorToDoorCollectionId != null)
      'door_to_door_collection_id': doorToDoorCollectionId,
  };
}

