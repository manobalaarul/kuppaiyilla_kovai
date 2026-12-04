import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/pwmu_operation_entity.dart';

class PwmuLocationModel extends PwmuLocationInfo {
  const PwmuLocationModel({
    required super.code,
    super.translations,
  });

  factory PwmuLocationModel.fromJson(
    Map<String, dynamic> json,
    String codeKey,
  ) {
    final code = json[codeKey]?.toString() ??
        json['code']?.toString() ??
        json['id']?.toString() ??
        '';
    final transMap = <String, String>{};

    if (json['translations'] is Map) {
      final t = json['translations'] as Map;
      if (t['en'] is Map && (t['en'] as Map)['name'] != null) {
        transMap['en'] = (t['en'] as Map)['name'].toString();
      }
      if (t['ta'] is Map && (t['ta'] as Map)['name'] != null) {
        transMap['ta'] = (t['ta'] as Map)['name'].toString();
      }
    }

    final directName = json['name']?.toString() ??
        json['block_name']?.toString() ??
        json['district_name']?.toString() ??
        json['panchayat_name']?.toString();
    if (directName != null && directName.isNotEmpty) {
      transMap['en'] ??= directName;
      transMap['ta'] ??= directName;
    }

    return PwmuLocationModel(code: code, translations: transMap);
  }

  Map<String, dynamic> toJson(String codeKey) {
    return {
      codeKey: code,
      'translations': {
        'en': {'name': translations['en'] ?? code},
        'ta': {'name': translations['ta'] ?? code},
      },
    };
  }
}

class PwmuUnitModel extends PwmuUnitInfo {
  const PwmuUnitModel({
    required super.id,
    required super.pwmuUnitId,
    required super.pwmuName,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.status,
    super.plasticOpeningStock,
    super.plasticCurrentStock,
    super.recycledOpeningStock,
    super.recycledCurrentStock,
    super.otherOpeningStock,
    super.otherCurrentStock,
  });

  factory PwmuUnitModel.fromJson(Map<String, dynamic> json) {
    return PwmuUnitModel(
      id: json['id'] ?? json['pwmu_unit_id'] ?? 0,
      pwmuUnitId: json['pwmu_unit_id']?.toString() ?? '',
      pwmuName: json['pwmu_name']?.toString() ??
          json['name']?.toString() ??
          json['display_name']?.toString() ??
          '',
      districtCode: json['district_code']?.toString(),
      districtName: json['district_name']?.toString(),
      blockCode: json['block_code']?.toString(),
      blockName: json['block_name']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName: json['panchayat_name']?.toString(),
      status: json['status']?.toString() ?? 'ACTIVE',
      plasticOpeningStock: json['plastic_opening_stock']?.toString() ?? '0.00',
      plasticCurrentStock: json['plastic_current_stock']?.toString() ?? '0.00',
      recycledOpeningStock:
          json['recycled_opening_stock']?.toString() ?? '0.00',
      recycledCurrentStock:
          json['recycled_current_stock']?.toString() ?? '0.00',
      otherOpeningStock: json['other_opening_stock']?.toString() ?? '0.00',
      otherCurrentStock: json['other_current_stock']?.toString() ?? '0.00',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'pwmu_unit_id': pwmuUnitId,
      'pwmu_name': pwmuName,
      'district_code': districtCode,
      'district_name': districtName,
      'block_code': blockCode,
      'block_name': blockName,
      'panchayat_code': panchayatCode,
      'panchayat_name': panchayatName,
      'status': status,
      'plastic_opening_stock': plasticOpeningStock,
      'plastic_current_stock': plasticCurrentStock,
      'recycled_opening_stock': recycledOpeningStock,
      'recycled_current_stock': recycledCurrentStock,
      'other_opening_stock': otherOpeningStock,
      'other_current_stock': otherCurrentStock,
    };
  }
}

class PwmuOperationModel extends PwmuOperationEntity {
  const PwmuOperationModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    required super.pwmuUnitId,
    super.compostUnitId,
    super.compostUnitName,
    super.workerId,
    required super.operationDate,
    super.machineDate,
    required super.totalWeight,
    required super.shedWeight,
    required super.balanceWeight,
    required super.materialType,
    required super.status,
    super.remarks,
    super.photos,
    super.createdAt,
    super.updatedAt,
    super.district,
    super.block,
    super.panchayat,
    super.pwmuUnit,
    super.canDelete,
    super.deleteLockReason,
    super.workerName,
    super.plasticWeight,
    super.recycledWeight,
    super.otherWeight,
    super.operationalStatusId,
  });

  factory PwmuOperationModel.fromJson(Map<String, dynamic> json) {
    List<String> photosList = ImageUrlHelper.parsePhotoList(json['photos']);
    if (photosList.isEmpty) {
      if (json['photo_url'] != null) {
        final u = ImageUrlHelper.normalize(json['photo_url'].toString());
        if (u.isNotEmpty) photosList.add(u);
      } else if (json['photo_path'] != null) {
        final u = ImageUrlHelper.normalize(json['photo_path'].toString());
        if (u.isNotEmpty) photosList.add(u);
      }
    }

    PwmuLocationModel? dist;
    if (json['district'] is Map) {
      dist = PwmuLocationModel.fromJson(
        Map<String, dynamic>.from(json['district'] as Map),
        'district_code',
      );
    }

    PwmuLocationModel? blk;
    if (json['block'] is Map) {
      blk = PwmuLocationModel.fromJson(
        Map<String, dynamic>.from(json['block'] as Map),
        'block_code',
      );
    }

    PwmuLocationModel? pnc;
    if (json['panchayat'] is Map) {
      pnc = PwmuLocationModel.fromJson(
        Map<String, dynamic>.from(json['panchayat'] as Map),
        'panchayat_code',
      );
    }

    PwmuUnitModel? unit;
    if (json['pwmu_unit'] is Map) {
      unit = PwmuUnitModel.fromJson(
        Map<String, dynamic>.from(json['pwmu_unit'] as Map),
      );
    } else if (json['pwmu'] is Map) {
      unit = PwmuUnitModel.fromJson(
        Map<String, dynamic>.from(json['pwmu'] as Map),
      );
    } else if (json['pwmu_unit_id'] != null) {
      unit = PwmuUnitModel(
        id: json['pwmu_unit_id'],
        pwmuUnitId: json['pwmu_unit_id'].toString(),
        pwmuName: json['pwmu_name']?.toString() ??
            json['pwmu_unit_id'].toString(),
        districtCode: json['district_code']?.toString(),
        districtName: json['district_name']?.toString(),
        blockCode: json['block_code']?.toString(),
        blockName: json['block_name']?.toString(),
        panchayatCode: json['panchayat_code']?.toString(),
        panchayatName: json['panchayat_name']?.toString(),
      );
    }

    return PwmuOperationModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      districtCode: json['district_code']?.toString() ?? '',
      blockCode: json['block_code']?.toString() ?? '',
      panchayatCode: json['panchayat_code']?.toString() ?? '',
      pwmuUnitId: json['pwmu_unit_id']?.toString() ?? '',
      compostUnitId: json['compost_unit_id'],
      compostUnitName: json['compost_unit_name']?.toString() ??
          (json['compost_unit'] is Map
              ? json['compost_unit']['compost_name']?.toString() ??
                  json['compost_unit']['name']?.toString()
              : null),
      workerId: json['worker_id'],
      operationDate: json['operation_date']?.toString() ?? '',
      machineDate: json['machine_date']?.toString(),
      totalWeight: json['total_weight']?.toString() ?? '0.00',
      shedWeight: json['shed_weight']?.toString() ?? '0.00',
      balanceWeight: json['balance_weight']?.toString() ?? '0.00',
      materialType: json['material_type']?.toString() ?? 'Plastic',
      status: json['status']?.toString() ?? 'N',
      remarks: json['remarks']?.toString(),
      photos: photosList,
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      district: dist,
      block: blk,
      panchayat: pnc,
      pwmuUnit: unit,
      canDelete:
          json['can_delete'] == null ? true : json['can_delete'] == true,
      deleteLockReason: json['delete_lock_reason']?.toString(),
      workerName: json['worker_name']?.toString() ??
          (json['worker'] is Map
              ? json['worker']['worker_name']?.toString() ??
                  json['worker']['name']?.toString()
              : null),
      plasticWeight: json['plastic_weight']?.toString() ?? '0.00',
      recycledWeight: json['recycled_weight']?.toString() ?? '0.00',
      otherWeight: json['other_weight']?.toString() ?? '0.00',
      operationalStatusId: json['operational_status_id'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'pwmu_unit_id': pwmuUnitId,
      'compost_unit_id': compostUnitId,
      'compost_unit_name': compostUnitName,
      'worker_id': workerId,
      'worker_name': workerName,
      'operation_date': operationDate,
      'machine_date': machineDate,
      'total_weight': totalWeight,
      'shed_weight': shedWeight,
      'balance_weight': balanceWeight,
      'material_type': materialType,
      'status': status,
      'remarks': remarks,
      'photos': photos,
      'can_delete': canDelete,
      'delete_lock_reason': deleteLockReason,
      'plastic_weight': plasticWeight,
      'recycled_weight': recycledWeight,
      'other_weight': otherWeight,
      'operational_status_id': operationalStatusId,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
      if (district is PwmuLocationModel)
        'district': (district as PwmuLocationModel).toJson('district_code'),
      if (block is PwmuLocationModel)
        'block': (block as PwmuLocationModel).toJson('block_code'),
      if (panchayat is PwmuLocationModel)
        'panchayat': (panchayat as PwmuLocationModel).toJson('panchayat_code'),
      if (pwmuUnit is PwmuUnitModel)
        'pwmu_unit': (pwmuUnit as PwmuUnitModel).toJson(),
    };
  }
}
