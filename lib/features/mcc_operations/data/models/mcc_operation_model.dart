import '../../domain/entities/mcc_operation_entity.dart';

class MccOperationModel extends MccOperationEntity {
  const MccOperationModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    required super.totalWeight,
    required super.shedWeight,
    required super.balanceWeight,
    super.mccId,
    super.shedUnitId,
    required super.machineDate,
    super.photos = const [],
    super.remarks,
    super.compostUnitId,
    super.createdAt,
    super.updatedAt,
    super.districtTranslations = const {},
    super.blockTranslations = const {},
    super.panchayatTranslations = const {},
    super.pitNumber,
    super.pitWeightEntry,
    super.pitPhotos = const [],
    super.canEdit = true,
    super.lockReason,
    super.mccUnitId,
    super.mccName,
    super.sourceCompostUnitName,
    super.receiptStatus,
    super.transferDate,
    super.weightReceived,
    super.tableType = 'processed',
  });

  static Map<String, String> _parseTranslations(dynamic json) {
    if (json == null || json is! Map) return {};
    final tMap = <String, String>{};
    final translationsObj = json['translations'];
    if (translationsObj is Map) {
      translationsObj.forEach((k, v) {
        if (v is Map && v['name'] != null) {
          tMap[k.toString()] = v['name'].toString();
        } else if (v is String) {
          tMap[k.toString()] = v;
        }
      });
    }
    return tMap;
  }

  static List<String> _parsePhotos(dynamic raw) {
    final list = <String>[];
    if (raw is List) {
      for (final p in raw) {
        if (p is Map && p['url'] != null) {
          list.add(p['url'].toString());
        } else if (p is String && p.isNotEmpty) {
          list.add(p);
        }
      }
    } else if (raw is String && raw.isNotEmpty) {
      list.add(raw);
    }
    return list;
  }

  factory MccOperationModel.fromJson(
    Map<String, dynamic> json, {
    String defaultTableType = 'processed',
  }) {
    final idVal = int.tryParse(json['id']?.toString() ?? '0') ?? 0;
    final totalW =
        double.tryParse(json['total_weight']?.toString() ?? '0') ?? 0.0;
    final shedW =
        double.tryParse(json['shed_weight']?.toString() ?? '0') ?? 0.0;
    final balW =
        double.tryParse(json['balance_weight']?.toString() ?? '0') ?? 0.0;

    final photosList = _parsePhotos(json['photos']);
    final pitPhotosList = _parsePhotos(json['pit_photos']);

    final pitNum = int.tryParse(json['pit_number']?.toString() ?? '');
    final pitWeight =
        double.tryParse(json['pit_weight_entry']?.toString() ?? '');

    final canEditVal = json['can_edit'] is bool
        ? json['can_edit'] as bool
        : (json['can_edit']?.toString().toLowerCase() != 'false');

    final lockReasonVal = json['lock_reason']?.toString();

    // MCC details
    final mccObj = json['mcc'] is Map ? json['mcc'] as Map : null;
    final mccUnitIdVal = mccObj?['mcc_unit_id']?.toString() ??
        json['mcc_unit_id']?.toString();
    final mccNameVal =
        mccObj?['mcc_name']?.toString() ?? json['mcc_name']?.toString();

    // Source Compost Unit details (if incoming transfer)
    final compostObj = json['compost_unit'] is Map
        ? json['compost_unit'] as Map
        : (json['source_compost_unit'] is Map
            ? json['source_compost_unit'] as Map
            : null);
    final sourceCompostName = compostObj?['compost_name']?.toString() ??
        compostObj?['name']?.toString() ??
        json['source_compost_unit_name']?.toString();

    final receiptStatusVal = (json['receipt_status'] ??
            json['mcc_received_status'] ??
            json['status'])
        ?.toString();

    final transferDateVal = (json['transfer_date'] ??
            json['operation_date'] ??
            json['machine_date'])
        ?.toString();

    final weightRecVal = double.tryParse(
      (json['weight_received'] ??
              json['mcc_weight'] ??
              json['weight'] ??
              json['total_weight'])
          ?.toString() ??
          '0',
    );

    final tblType = (json['table_type'] ?? defaultTableType).toString();

    return MccOperationModel(
      id: idVal,
      districtCode: (json['district_code'] ?? '').toString(),
      blockCode: (json['block_code'] ?? '').toString(),
      panchayatCode: (json['panchayat_code'] ?? '').toString(),
      totalWeight: totalW,
      shedWeight: shedW,
      balanceWeight: balW,
      mccId: json['mcc_id'] ?? mccObj?['id'],
      shedUnitId: json['shed_unit_id'],
      machineDate: (json['machine_date'] ?? transferDateVal ?? '').toString(),
      photos: photosList,
      remarks: json['remarks']?.toString(),
      compostUnitId: json['compost_unit_id'] ?? compostObj?['id'],
      createdAt: json['created_at']?.toString(),
      updatedAt: json['updated_at']?.toString(),
      districtTranslations: _parseTranslations(json['district']),
      blockTranslations: _parseTranslations(json['block']),
      panchayatTranslations: _parseTranslations(json['panchayat']),
      pitNumber: pitNum,
      pitWeightEntry: pitWeight,
      pitPhotos: pitPhotosList,
      canEdit: canEditVal,
      lockReason: lockReasonVal,
      mccUnitId: mccUnitIdVal,
      mccName: mccNameVal,
      sourceCompostUnitName: sourceCompostName,
      receiptStatus: receiptStatusVal,
      transferDate: transferDateVal,
      weightReceived: weightRecVal,
      tableType: tblType,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'district_code': districtCode,
        'block_code': blockCode,
        'panchayat_code': panchayatCode,
        'total_weight': totalWeight,
        'shed_weight': shedWeight,
        'balance_weight': balanceWeight,
        'mcc_id': mccId,
        'shed_unit_id': shedUnitId,
        'machine_date': machineDate,
        'photos': photos,
        'remarks': remarks,
        'compost_unit_id': compostUnitId,
        'created_at': createdAt,
        'updated_at': updatedAt,
        'pit_number': pitNumber,
        'pit_weight_entry': pitWeightEntry,
        'pit_photos': pitPhotos,
        'can_edit': canEdit,
        'lock_reason': lockReason,
        'mcc_unit_id': mccUnitId,
        'mcc_name': mccName,
        'source_compost_unit_name': sourceCompostUnitName,
        'receipt_status': receiptStatus,
        'transfer_date': transferDate,
        'weight_received': weightReceived,
        'table_type': tableType,
      };
}

