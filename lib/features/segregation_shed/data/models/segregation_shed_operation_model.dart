import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/segregation_shed_operation_entity.dart';

class ShedLocationModel extends ShedLocationInfo {
  const ShedLocationModel({
    required super.code,
    super.translations,
  });

  factory ShedLocationModel.fromJson(Map<String, dynamic> json, String codeKey) {
    final code = json[codeKey]?.toString() ?? '';
    final transMap = <String, String>{};

    if (json['translations'] is Map) {
      final t = json['translations'] as Map<String, dynamic>;
      if (t['en'] is Map && t['en']['name'] != null) {
        transMap['en'] = t['en']['name'].toString();
      }
      if (t['ta'] is Map && t['ta']['name'] != null) {
        transMap['ta'] = t['ta']['name'].toString();
      }
    } else if (json['name'] != null) {
      transMap['en'] = json['name'].toString();
      transMap['ta'] = json['name'].toString();
    }

    return ShedLocationModel(code: code, translations: transMap);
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

class SegregationShedOperationModel extends SegregationShedOperationEntity {
  const SegregationShedOperationModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    super.districtName = '',
    super.blockName = '',
    super.panchayatName = '',
    super.scshUnitId,
    required super.shedUnitId,
    required super.shedName,
    super.compostUnitId,
    super.compostUnitName,
    super.compostOperationId,
    super.workerId,
    super.workerName,
    required super.operationDate,
    required super.totalWeight,
    super.balanceWeight = 0.0,
    super.wetWasteWeight = 0.0,
    super.dryWasteWeight = 0.0,
    super.plasticWasteWeight = 0.0,
    super.sanitaryWasteWeight = 0.0,
    super.electronicWasteWeight = 0.0,
    super.activeMode,
    super.plasticBottlesWeight = 0.0,
    super.plasticCoversWeight = 0.0,
    super.milkCoverWeight = 0.0,
    super.cardBoardWeight = 0.0,
    super.othersWeight = 0.0,
    super.mccUnitId,
    super.mccWeight = 0.0,
    super.mccUnitName,
    super.vermicompostUnitId,
    super.vermicompostWeight = 0.0,
    super.vermicompostUnitName,
    super.pwmuId,
    super.pwmuWeight = 0.0,
    super.pwmuUnitName,
    super.otherUnitId,
    super.otherWeight = 0.0,
    super.otherUnitName,
    super.pitNumber,
    super.pitWeightEntry,
    super.status = 'open',
    super.operationalStatusId = 1,
    super.operationalStatusName = 'Open',
    super.mccReceivedStatus,
    super.vermicompostReceivedStatus,
    super.canEdit = true,
    super.editLockReason,
    super.canDelete = true,
    super.deleteLockReason,
    super.remarks,
    super.photos = const [],
    super.teamMembers = const [],
    super.createdAt,
    super.updatedAt,
    super.district,
    super.block,
    super.panchayat,
  });

  factory SegregationShedOperationModel.fromJson(Map<String, dynamic> json) {
    double parseD(dynamic v) => double.tryParse(v?.toString() ?? '0') ?? 0.0;
    int parseI(dynamic v) => int.tryParse(v?.toString() ?? '0') ?? 0;

    // Photos
    final List<String> photosList = [];
    final rawPhotos = json['photos'];
    if (rawPhotos is List) {
      for (final p in rawPhotos) {
        if (p is Map && p['url'] != null) {
          photosList.add(p['url'].toString());
        } else if (p is String && p.isNotEmpty) {
          photosList.add(p);
        }
      }
    } else if (rawPhotos is String && rawPhotos.isNotEmpty) {
      photosList.addAll(ImageUrlHelper.parsePhotoList(rawPhotos));
    }

    // Locations
    ShedLocationModel? dist;
    if (json['district'] is Map<String, dynamic>) {
      dist = ShedLocationModel.fromJson(
        json['district'] as Map<String, dynamic>,
        'district_code',
      );
    }
    ShedLocationModel? blk;
    if (json['block'] is Map<String, dynamic>) {
      blk = ShedLocationModel.fromJson(
        json['block'] as Map<String, dynamic>,
        'block_code',
      );
    }
    ShedLocationModel? pnc;
    if (json['panchayat'] is Map<String, dynamic>) {
      pnc = ShedLocationModel.fromJson(
        json['panchayat'] as Map<String, dynamic>,
        'panchayat_code',
      );
    }

    // Shed details
    final shedObj = json['shed_unit'] is Map ? json['shed_unit'] as Map : null;
    final shedNameVal = shedObj?['shed_name']?.toString() ??
        json['shed_name']?.toString() ??
        'Segregation Shed';
    final shedIdVal = json['shed_unit_id']?.toString() ??
        shedObj?['shed_unit_id']?.toString() ??
        json['scsh_unit_id']?.toString() ??
        '';

    // Compost Unit
    final compostObj = json['compost_unit'] is Map ? json['compost_unit'] as Map : null;
    final compostNameVal = compostObj?['compost_name']?.toString() ??
        compostObj?['name']?.toString() ??
        json['compost_unit_name']?.toString();

    // Worker
    final workerObj = json['worker'] is Map ? json['worker'] as Map : null;
    final workerNameVal = workerObj?['worker_name']?.toString() ??
        workerObj?['name']?.toString() ??
        json['worker_name']?.toString();

    // Operational Status
    final opStatusObj =
        json['operational_status'] is Map ? json['operational_status'] as Map : null;
    final opStatusNameVal = opStatusObj?['status_name']?.toString() ??
        (json['status']?.toString().toUpperCase() == 'CLOSE' ? 'Close' : 'Open');
    final opStatusIdVal = parseI(json['operational_status_id'] ?? opStatusObj?['id'] ?? 1);

    // Units
    final mccObj = json['mcc_unit'] is Map ? json['mcc_unit'] as Map : null;
    final mccNameVal = mccObj?['mcc_name']?.toString() ?? json['mcc_name']?.toString();

    final vermiObj =
        json['vermicompost_unit'] is Map ? json['vermicompost_unit'] as Map : null;
    final vermiNameVal =
        vermiObj?['vermicompost_name']?.toString() ?? json['vermicompost_name']?.toString();

    final pwmuObj = json['pwmu_unit'] is Map ? json['pwmu_unit'] as Map : null;
    final pwmuNameVal = pwmuObj?['pwmu_name']?.toString() ?? json['pwmu_name']?.toString();

    final otherObj = json['other_unit'] is Map ? json['other_unit'] as Map : null;
    final otherNameVal =
        otherObj?['other_unit_name']?.toString() ?? json['other_unit_name']?.toString();

    return SegregationShedOperationModel(
      id: parseI(json['id']),
      districtCode: json['district_code']?.toString() ?? '',
      blockCode: json['block_code']?.toString() ?? '',
      panchayatCode: json['panchayat_code']?.toString() ?? '',
      districtName: json['district_name']?.toString() ?? dist?.getName('en') ?? '',
      blockName: json['block_name']?.toString() ?? blk?.getName('en') ?? '',
      panchayatName: json['panchayat_name']?.toString() ?? pnc?.getName('en') ?? '',
      scshUnitId: json['scsh_unit_id'] ?? shedIdVal,
      shedUnitId: shedIdVal,
      shedName: shedNameVal,
      compostUnitId: json['compost_unit_id'],
      compostUnitName: compostNameVal,
      compostOperationId: json['compost_operation_id'],
      workerId: json['worker_id'],
      workerName: workerNameVal,
      operationDate: json['operation_date']?.toString() ??
          json['created_at']?.toString() ??
          '',
      totalWeight: parseD(json['total_weight'] ?? json['total_weight_kg']),
      balanceWeight: parseD(json['balance_weight']),
      wetWasteWeight: parseD(json['wet_waste_weight'] ?? json['wet_waste_split']),
      dryWasteWeight: parseD(json['dry_waste_weight'] ?? json['dry_waste_split']),
      plasticWasteWeight: parseD(json['plastic_waste_weight'] ?? json['plastic_waste_split']),
      sanitaryWasteWeight: parseD(json['sanitary_waste_weight']),
      electronicWasteWeight: parseD(json['electronic_waste_weight']),
      activeMode: json['active_mode']?.toString(),
      plasticBottlesWeight: parseD(json['plastic_bottles_weight']),
      plasticCoversWeight: parseD(json['plastic_covers_weight']),
      milkCoverWeight: parseD(json['milk_cover_weight']),
      cardBoardWeight: parseD(json['card_board_weight']),
      othersWeight: parseD(json['others_weight']),
      mccUnitId: json['mcc_unit_id'] ?? json['mcc_id'],
      mccWeight: parseD(json['mcc_weight']),
      mccUnitName: mccNameVal,
      vermicompostUnitId: json['vermicompost_unit_id'],
      vermicompostWeight: parseD(json['vermicompost_weight']),
      vermicompostUnitName: vermiNameVal,
      pwmuId: json['pwmu_id'] ?? json['plastic_unit_id'],
      pwmuWeight: parseD(json['pwmu_weight'] ?? json['plastic_weight']),
      pwmuUnitName: pwmuNameVal,
      otherUnitId: json['other_unit_id'],
      otherWeight: parseD(json['other_weight']),
      otherUnitName: otherNameVal,
      pitNumber: json['pit_number'] != null ? parseI(json['pit_number']) : null,
      pitWeightEntry: json['pit_weight_entry'] != null
          ? parseD(json['pit_weight_entry'])
          : null,
      status: json['status']?.toString() ?? 'open',
      operationalStatusId: opStatusIdVal,
      operationalStatusName: opStatusNameVal,
      mccReceivedStatus: json['mcc_received_status']?.toString(),
      vermicompostReceivedStatus: json['vermicompost_received_status']?.toString(),
      canEdit: json['can_edit'] != false && json['can_edit']?.toString() != '0',
      editLockReason: json['edit_lock_reason']?.toString(),
      canDelete: json['can_delete'] == true || json['can_delete']?.toString() == '1',
      deleteLockReason: json['delete_lock_reason']?.toString(),
      remarks: json['remarks']?.toString(),
      photos: photosList,
      teamMembers: json['team_members'] is List
          ? (json['team_members'] as List)
          : const [],
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
      updatedAt: json['updated_at'] != null
          ? DateTime.tryParse(json['updated_at'].toString())
          : null,
      district: dist,
      block: blk,
      panchayat: pnc,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'district_code': districtCode,
      'block_code': blockCode,
      'panchayat_code': panchayatCode,
      'district_name': districtName,
      'block_name': blockName,
      'panchayat_name': panchayatName,
      'shed_unit_id': shedUnitId,
      'shed_name': shedName,
      'compost_unit_id': compostUnitId,
      'compost_unit_name': compostUnitName,
      'compost_operation_id': compostOperationId,
      'worker_id': workerId,
      'worker_name': workerName,
      'operation_date': operationDate,
      'total_weight': totalWeight,
      'balance_weight': balanceWeight,
      'wet_waste_weight': wetWasteWeight,
      'dry_waste_weight': dryWasteWeight,
      'plastic_waste_weight': plasticWasteWeight,
      'sanitary_waste_weight': sanitaryWasteWeight,
      'electronic_waste_weight': electronicWasteWeight,
      'mcc_unit_id': mccUnitId,
      'mcc_weight': mccWeight,
      'vermicompost_unit_id': vermicompostUnitId,
      'vermicompost_weight': vermicompostWeight,
      'pwmu_id': pwmuId,
      'pwmu_weight': pwmuWeight,
      'other_unit_id': otherUnitId,
      'other_weight': otherWeight,
      'pit_number': pitNumber,
      'pit_weight_entry': pitWeightEntry,
      'status': status,
      'operational_status_id': operationalStatusId,
      'remarks': remarks,
      'photos': photos,
      'can_edit': canEdit,
      'edit_lock_reason': editLockReason,
      'can_delete': canDelete,
      'delete_lock_reason': deleteLockReason,
      'created_at': createdAt?.toIso8601String(),
      'updated_at': updatedAt?.toIso8601String(),
    };
  }
}
