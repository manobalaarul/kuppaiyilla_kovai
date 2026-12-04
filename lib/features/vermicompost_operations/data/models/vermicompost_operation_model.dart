import 'dart:convert';
import '../../domain/entities/vermicompost_operation_entity.dart';

class VermicompostOperationModel extends VermicompostOperationEntity {
  const VermicompostOperationModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    required super.operationDate,
    super.workerId,
    super.photos,
    super.remarks,
    required super.totalWeight,
    super.compostUnitId,
    super.vermicompostUnitId,
    required super.shedWeight,
    required super.balanceWeight,
    super.pitNumber,
    required super.pitWeightEntry,
    super.pitPhotos,
    super.machineDate,
    super.canEdit,
    super.lockReason,
    required super.districtName,
    required super.blockName,
    required super.panchayatName,
    super.vermicompostUnitName,
    super.compostUnitName,
  });

  factory VermicompostOperationModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    int parseInt(dynamic val) {
      if (val == null) return 0;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString()) ?? 0;
    }

    String extractName(dynamic obj, String fallbackKey) {
      if (obj == null) return '';
      if (obj is Map<String, dynamic>) {
        if (obj['translations'] is Map) {
          final trans = obj['translations'] as Map;
          if (trans['en'] is Map && trans['en']['name'] != null) {
            return trans['en']['name'].toString();
          }
          if (trans['ta'] is Map && trans['ta']['name'] != null) {
            return trans['ta']['name'].toString();
          }
        }
        if (obj[fallbackKey] != null) return obj[fallbackKey].toString();
        if (obj['name'] != null) return obj['name'].toString();
      }
      return obj.toString();
    }

    List<String> parsePhotos(dynamic raw) {
      if (raw == null) return [];
      if (raw is List) {
        return raw.map((e) => e.toString()).toList();
      }
      if (raw is String) {
        if (raw.startsWith('[') && raw.endsWith(']')) {
          try {
            final decoded = jsonDecode(raw);
            if (decoded is List) {
              return decoded.map((e) => e.toString()).toList();
            }
          } catch (_) {}
        }
        return [raw];
      }
      return [];
    }

    final districtName = json['district_name']?.toString() ??
        extractName(json['district'], 'district_name');
    final blockName = json['block_name']?.toString() ??
        extractName(json['block'], 'block_name');
    final panchayatName = json['panchayat_name']?.toString() ??
        extractName(json['panchayat'], 'panchayat_name');

    String? vermicompostUnitName;
    if (json['vermicompost_unit'] != null && json['vermicompost_unit'] is Map) {
      vermicompostUnitName = json['vermicompost_unit']['vermicompost_name'] ??
          json['vermicompost_unit']['name'];
    }

    String? compostUnitName;
    if (json['compost_unit'] != null && json['compost_unit'] is Map) {
      compostUnitName = json['compost_unit']['compost_name'] ??
          json['compost_unit']['name'];
    }

    return VermicompostOperationModel(
      id: parseInt(json['id']),
      districtCode: json['district_code']?.toString() ?? '',
      blockCode: json['block_code']?.toString() ?? '',
      panchayatCode: json['panchayat_code']?.toString() ?? '',
      operationDate: json['operation_date']?.toString() ?? '',
      workerId: json['worker_id'],
      photos: parsePhotos(json['photos']),
      remarks: json['remarks']?.toString(),
      totalWeight: parseDouble(json['total_weight']),
      compostUnitId: json['compost_unit_id'],
      vermicompostUnitId: json['vermicompost_unit_id'],
      shedWeight: parseDouble(json['shed_weight']),
      balanceWeight: parseDouble(json['balance_weight']),
      pitNumber: json['pit_number'] != null ? parseInt(json['pit_number']) : null,
      pitWeightEntry: parseDouble(json['pit_weight_entry']),
      pitPhotos: parsePhotos(json['pit_photos']),
      machineDate: json['machine_date']?.toString(),
      canEdit: json['can_edit'] == true || json['can_edit'] == 1,
      lockReason: json['lock_reason']?.toString(),
      districtName: districtName.isNotEmpty ? districtName : 'Coimbatore',
      blockName: blockName.isNotEmpty ? blockName : 'Anaimalai',
      panchayatName:
          panchayatName.isNotEmpty ? panchayatName : 'Angalakurichi',
      vermicompostUnitName: vermicompostUnitName,
      compostUnitName: compostUnitName,
    );
  }
}

class VermicompostIncomingTransferModel
    extends VermicompostIncomingTransferEntity {
  const VermicompostIncomingTransferModel({
    required super.id,
    required super.districtCode,
    required super.blockCode,
    required super.panchayatCode,
    required super.districtName,
    required super.blockName,
    required super.panchayatName,
    required super.sourceCompostUnit,
    required super.vermicompostUnit,
    required super.transferDate,
    required super.weightReceived,
    required super.receiptStatus,
    super.canConfirm,
    super.compostOperationId,
    super.vermicompostUnitId,
  });

  factory VermicompostIncomingTransferModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    int parseInt(dynamic val) {
      if (val == null) return 0;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString()) ?? 0;
    }

    return VermicompostIncomingTransferModel(
      id: parseInt(json['id']),
      districtCode: json['district_code']?.toString() ?? '',
      blockCode: json['block_code']?.toString() ?? '',
      panchayatCode: json['panchayat_code']?.toString() ?? '',
      districtName: json['district_name']?.toString() ??
          json['district']?['translations']?['en']?['name']?.toString() ??
          'Coimbatore',
      blockName: json['block_name']?.toString() ??
          json['block']?['translations']?['en']?['name']?.toString() ??
          'Thondamuthur',
      panchayatName: json['panchayat_name']?.toString() ??
          json['panchayat']?['translations']?['en']?['name']?.toString() ??
          'Jagirnaickenpalyam',
      sourceCompostUnit: json['source_compost_unit']?.toString() ??
          json['compost_unit_name']?.toString() ??
          'JNP Compost',
      vermicompostUnit: json['vermicompost_unit']?.toString() ??
          json['vermicompost_unit_name']?.toString() ??
          'JNPVERMI 01',
      transferDate: json['transfer_date']?.toString() ??
          json['operation_date']?.toString() ??
          '2026-11-13',
      weightReceived: parseDouble(
        json['weight_received'] ?? json['total_weight'] ?? json['weight'],
      ),
      receiptStatus: json['receipt_status']?.toString() ??
          json['status']?.toString() ??
          'pending',
      canConfirm: json['can_confirm'] != false,
      compostOperationId: json['compost_operation_id'],
      vermicompostUnitId: json['vermicompost_unit_id'],
    );
  }
}

class VermicompostSummaryModel extends VermicompostSummaryEntity {
  const VermicompostSummaryModel({
    super.totalIncomingStock,
    super.totalSheddedWeight,
    super.availableStockBalance,
  });

  factory VermicompostSummaryModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const VermicompostSummaryModel();

    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    return VermicompostSummaryModel(
      totalIncomingStock: parseDouble(
        json['total_incoming_stock'] ??
            json['incoming_stock'] ??
            json['compost_incoming_stock'] ??
            json['total_incoming'],
      ),
      totalSheddedWeight: parseDouble(
        json['total_shedded_weight'] ??
            json['total_processed_or_shed_weight'] ??
            json['shedded_weight'] ??
            json['total_processed_weight'],
      ),
      availableStockBalance: parseDouble(
        json['available_stock_balance'] ??
            json['available_stock'] ??
            json['available_stock_pool'] ??
            json['balance_stock'],
      ),
    );
  }
}

class VermicompostPitModel extends VermicompostPitEntity {
  const VermicompostPitModel({
    required super.unitId,
    required super.pitNumber,
    super.batch,
    super.canFill,
    super.isActiveTurn,
    super.fillCount,
    super.maxFills,
    super.cycleStartDate,
    super.lastFillDate,
    super.nextAllowedDate,
    super.isUntouchable,
    super.untouchableUntil,
    super.targetHarvestDate,
    super.isHarvestReady,
    super.isAlreadyHarvested,
    super.totalWeight,
    super.remainingWeight,
    super.cycleDay,
    super.totalCycleDays,
    super.reason,
    required super.statusLabel,
    super.statusBadgeClass,
    super.fills,
  });

  factory VermicompostPitModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    int parseInt(dynamic val) {
      if (val == null) return 0;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString()) ?? 0;
    }

    return VermicompostPitModel(
      unitId: parseInt(json['unit_id']),
      pitNumber: parseInt(json['pit_number']),
      batch: json['batch'],
      canFill: json['can_fill'] == true || json['can_fill'] == 1,
      isActiveTurn:
          json['is_active_turn'] == true || json['is_active_turn'] == 1,
      fillCount: parseInt(json['fill_count']),
      maxFills: parseInt(json['max_fills'] ?? 3),
      cycleStartDate: json['cycle_start_date']?.toString(),
      lastFillDate: json['last_fill_date']?.toString(),
      nextAllowedDate: json['next_allowed_date']?.toString(),
      isUntouchable:
          json['is_untouchable'] == true || json['is_untouchable'] == 1,
      untouchableUntil: json['untouchable_until']?.toString(),
      targetHarvestDate: json['target_harvest_date']?.toString(),
      isHarvestReady:
          json['is_harvest_ready'] == true || json['is_harvest_ready'] == 1,
      isAlreadyHarvested: json['is_already_harvested'] == true ||
          json['is_already_harvested'] == 1,
      totalWeight: parseDouble(json['total_weight']),
      remainingWeight: parseDouble(json['remaining_weight']),
      cycleDay: parseInt(json['cycle_day'] ?? 1),
      totalCycleDays: parseInt(json['total_cycle_days'] ?? 45),
      reason: json['reason']?.toString(),
      statusLabel: json['status_label']?.toString() ?? 'Ready for Fill',
      statusBadgeClass:
          json['status_badge_class']?.toString() ?? 'badge bg-secondary',
      fills: json['fills'] is List ? json['fills'] as List : const [],
    );
  }
}

class VermicompostCreateFormDataModel extends VermicompostCreateFormData {
  const VermicompostCreateFormDataModel({
    super.selectedUnitId,
    super.vermicompostName,
    super.noOfPits,
    super.availableStock,
    super.stockSummary,
    super.pits,
  });

  factory VermicompostCreateFormDataModel.fromJson(Map<String, dynamic> json) {
    double parseDouble(dynamic val) {
      if (val == null) return 0.0;
      if (val is num) return val.toDouble();
      return double.tryParse(val.toString()) ?? 0.0;
    }

    int parseInt(dynamic val) {
      if (val == null) return 0;
      if (val is num) return val.toInt();
      return int.tryParse(val.toString()) ?? 0;
    }

    dynamic unitId;
    String? name;
    int pitsCount = 45;

    if (json['selected_unit'] is Map) {
      final u = json['selected_unit'] as Map;
      unitId = u['id'];
      name = u['vermicompost_name']?.toString() ?? u['name']?.toString();
      pitsCount = parseInt(u['no_of_pits'] ?? 45);
    }

    final available = parseDouble(json['available_stock']);

    final summary = VermicompostSummaryModel.fromJson(
      json['stock_summary'] is Map<String, dynamic>
          ? json['stock_summary'] as Map<String, dynamic>
          : null,
    );

    List<VermicompostPitModel> pitList = [];
    if (json['pits'] is List) {
      pitList = (json['pits'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => VermicompostPitModel.fromJson(e))
          .toList();
    }

    return VermicompostCreateFormDataModel(
      selectedUnitId: unitId,
      vermicompostName: name,
      noOfPits: pitsCount > 0 ? pitsCount : 45,
      availableStock: available,
      stockSummary: summary,
      pits: pitList,
    );
  }
}
