import 'package:equatable/equatable.dart';

class PitMccUnitEntity extends Equatable {
  final int id;
  final String name;
  final String unitId;
  final String districtCode;
  final String districtName;
  final String blockCode;
  final String blockName;
  final String panchayatCode;
  final String panchayatName;

  const PitMccUnitEntity({
    required this.id,
    required this.name,
    required this.unitId,
    required this.districtCode,
    required this.districtName,
    required this.blockCode,
    required this.blockName,
    required this.panchayatCode,
    required this.panchayatName,
  });

  factory PitMccUnitEntity.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const PitMccUnitEntity(
        id: 0,
        name: '',
        unitId: '',
        districtCode: '',
        districtName: '',
        blockCode: '',
        blockName: '',
        panchayatCode: '',
        panchayatName: '',
      );
    }
    return PitMccUnitEntity(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      unitId: json['unit_id']?.toString() ?? '',
      districtCode: json['district_code']?.toString() ?? '',
      districtName: json['district_name']?.toString() ?? '',
      blockCode: json['block_code']?.toString() ?? '',
      blockName: json['block_name']?.toString() ?? '',
      panchayatCode: json['panchayat_code']?.toString() ?? '',
      panchayatName: json['panchayat_name']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'unit_id': unitId,
        'district_code': districtCode,
        'district_name': districtName,
        'block_code': blockCode,
        'block_name': blockName,
        'panchayat_code': panchayatCode,
        'panchayat_name': panchayatName,
      };

  @override
  List<Object?> get props => [
        id,
        name,
        unitId,
        districtCode,
        districtName,
        blockCode,
        blockName,
        panchayatCode,
        panchayatName,
      ];
}

class PitFillInfoEntity extends Equatable {
  final int operationId;
  final String date;
  final double weight;
  final int fillNumber;

  const PitFillInfoEntity({
    required this.operationId,
    required this.date,
    required this.weight,
    required this.fillNumber,
  });

  factory PitFillInfoEntity.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const PitFillInfoEntity(
        operationId: 0,
        date: '',
        weight: 0.0,
        fillNumber: 0,
      );
    }
    return PitFillInfoEntity(
      operationId: int.tryParse(json['operation_id']?.toString() ?? '0') ?? 0,
      date: json['date']?.toString() ?? '',
      weight: double.tryParse(json['weight']?.toString() ?? '0') ?? 0.0,
      fillNumber: int.tryParse(json['fill_number']?.toString() ?? '0') ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'operation_id': operationId,
        'date': date,
        'weight': weight,
        'fill_number': fillNumber,
      };

  @override
  List<Object?> get props => [operationId, date, weight, fillNumber];
}

class PitCycleStatusEntity extends Equatable {
  final int pitNumber;
  final int batch;
  final bool canFill;
  final bool isActiveTurn;
  final int fillCount;
  final int maxFills;
  final int totalCycleDays;
  final String? cycleStartDate;
  final String? lastFillDate;
  final String? nextAllowedDate;
  final bool isUntouchable;
  final String? untouchableUntil;
  final String? targetHarvestDate;
  final bool isHarvestReady;
  final bool isAlreadyHarvested;
  final double totalWeight;
  final double remainingWeight;
  final double wasteTakenKg;
  final String? wasteTakenDate;
  final int cycleDay;
  final String? reason;
  final String statusLabel;
  final String statusBadgeClass;
  final List<PitFillInfoEntity> fills;

  const PitCycleStatusEntity({
    required this.pitNumber,
    this.batch = 1,
    this.canFill = false,
    this.isActiveTurn = false,
    this.fillCount = 0,
    this.maxFills = 3,
    this.totalCycleDays = 42,
    this.cycleStartDate,
    this.lastFillDate,
    this.nextAllowedDate,
    this.isUntouchable = false,
    this.untouchableUntil,
    this.targetHarvestDate,
    this.isHarvestReady = false,
    this.isAlreadyHarvested = false,
    this.totalWeight = 0.0,
    this.remainingWeight = 0.0,
    this.wasteTakenKg = 0.0,
    this.wasteTakenDate,
    this.cycleDay = 1,
    this.reason,
    this.statusLabel = 'Empty',
    this.statusBadgeClass = 'badge bg-secondary',
    this.fills = const [],
  });

  factory PitCycleStatusEntity.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const PitCycleStatusEntity(pitNumber: 0);
    }

    final rawFills = json['fills'] is List ? json['fills'] as List : [];
    final parsedFills = rawFills
        .whereType<Map<String, dynamic>>()
        .map((e) => PitFillInfoEntity.fromJson(e))
        .toList();

    return PitCycleStatusEntity(
      pitNumber: int.tryParse(json['pit_number']?.toString() ?? '0') ?? 0,
      batch: int.tryParse(json['batch']?.toString() ?? '1') ?? 1,
      canFill: json['can_fill'] == true || json['can_fill']?.toString() == '1',
      isActiveTurn: json['is_active_turn'] == true ||
          json['is_active_turn']?.toString() == '1',
      fillCount: int.tryParse(json['fill_count']?.toString() ?? '0') ?? 0,
      maxFills: int.tryParse(json['max_fills']?.toString() ?? '3') ?? 3,
      totalCycleDays:
          int.tryParse(json['total_cycle_days']?.toString() ?? '42') ?? 42,
      cycleStartDate: json['cycle_start_date']?.toString(),
      lastFillDate: json['last_fill_date']?.toString(),
      nextAllowedDate: json['next_allowed_date']?.toString(),
      isUntouchable: json['is_untouchable'] == true ||
          json['is_untouchable']?.toString() == '1',
      untouchableUntil: json['untouchable_until']?.toString(),
      targetHarvestDate: json['target_harvest_date']?.toString(),
      isHarvestReady: json['is_harvest_ready'] == true ||
          json['is_harvest_ready']?.toString() == '1',
      isAlreadyHarvested: json['is_already_harvested'] == true ||
          json['is_already_harvested']?.toString() == '1',
      totalWeight:
          double.tryParse(json['total_weight']?.toString() ?? '0') ?? 0.0,
      remainingWeight:
          double.tryParse(json['remaining_weight']?.toString() ?? '0') ?? 0.0,
      wasteTakenKg:
          double.tryParse(json['waste_taken_kg']?.toString() ?? '0') ?? 0.0,
      wasteTakenDate: json['waste_taken_date']?.toString(),
      cycleDay: int.tryParse(json['cycle_day']?.toString() ?? '1') ?? 1,
      reason: json['reason']?.toString(),
      statusLabel: json['status_label']?.toString() ?? 'Pending',
      statusBadgeClass:
          json['status_badge_class']?.toString() ?? 'badge bg-secondary',
      fills: parsedFills,
    );
  }

  Map<String, dynamic> toJson() => {
        'pit_number': pitNumber,
        'batch': batch,
        'can_fill': canFill,
        'is_active_turn': isActiveTurn,
        'fill_count': fillCount,
        'max_fills': maxFills,
        'total_cycle_days': totalCycleDays,
        'cycle_start_date': cycleStartDate,
        'last_fill_date': lastFillDate,
        'next_allowed_date': nextAllowedDate,
        'is_untouchable': isUntouchable,
        'untouchable_until': untouchableUntil,
        'target_harvest_date': targetHarvestDate,
        'is_harvest_ready': isHarvestReady,
        'is_already_harvested': isAlreadyHarvested,
        'total_weight': totalWeight,
        'remaining_weight': remainingWeight,
        'waste_taken_kg': wasteTakenKg,
        'waste_taken_date': wasteTakenDate,
        'cycle_day': cycleDay,
        'reason': reason,
        'status_label': statusLabel,
        'status_badge_class': statusBadgeClass,
        'fills': fills.map((f) => f.toJson()).toList(),
      };

  @override
  List<Object?> get props => [
        pitNumber,
        batch,
        canFill,
        isActiveTurn,
        fillCount,
        maxFills,
        totalCycleDays,
        cycleStartDate,
        lastFillDate,
        nextAllowedDate,
        isUntouchable,
        untouchableUntil,
        targetHarvestDate,
        isHarvestReady,
        isAlreadyHarvested,
        totalWeight,
        remainingWeight,
        wasteTakenKg,
        wasteTakenDate,
        cycleDay,
        reason,
        statusLabel,
        statusBadgeClass,
        fills,
      ];
}

class PitFillOperationEntity extends Equatable {
  final int id;
  final String machineDate;
  final String machineDateDisplay;
  final double pitWeightEntry;
  final double shedWeight;
  final double totalWeight;
  final String? createdBy;
  final String? remarks;
  final List<String> pitPhotos;

  const PitFillOperationEntity({
    required this.id,
    required this.machineDate,
    this.machineDateDisplay = '',
    this.pitWeightEntry = 0.0,
    this.shedWeight = 0.0,
    this.totalWeight = 0.0,
    this.createdBy,
    this.remarks,
    this.pitPhotos = const [],
  });

  factory PitFillOperationEntity.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const PitFillOperationEntity(id: 0, machineDate: '');
    }

    final rawPhotos = json['pit_photos'];
    List<String> photos = [];
    if (rawPhotos is List) {
      photos = rawPhotos.map((e) => e.toString()).toList();
    } else if (rawPhotos is String && rawPhotos.isNotEmpty) {
      photos = [rawPhotos];
    }

    return PitFillOperationEntity(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      machineDate: json['machine_date']?.toString() ?? '',
      machineDateDisplay: json['machine_date_display']?.toString() ??
          json['machine_date']?.toString() ??
          '',
      pitWeightEntry:
          double.tryParse(json['pit_weight_entry']?.toString() ?? '0') ?? 0.0,
      shedWeight:
          double.tryParse(json['shed_weight']?.toString() ?? '0') ?? 0.0,
      totalWeight:
          double.tryParse(json['total_weight']?.toString() ?? '0') ?? 0.0,
      createdBy: json['created_by']?.toString(),
      remarks: json['remarks']?.toString(),
      pitPhotos: photos,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'machine_date': machineDate,
        'machine_date_display': machineDateDisplay,
        'pit_weight_entry': pitWeightEntry,
        'shed_weight': shedWeight,
        'total_weight': totalWeight,
        'created_by': createdBy,
        'remarks': remarks,
        'pit_photos': pitPhotos,
      };

  @override
  List<Object?> get props => [
        id,
        machineDate,
        machineDateDisplay,
        pitWeightEntry,
        shedWeight,
        totalWeight,
        createdBy,
        remarks,
        pitPhotos,
      ];
}

class PitEntity extends Equatable {
  final int id;
  final int mccUnitId;
  final int? vermicompostUnitId;
  final bool isVermicompost;
  final int pitNumber;
  final String status;
  final bool isActive;
  final PitMccUnitEntity? mccUnit;
  final String? createdAt;
  final String? updatedAt;
  final PitCycleStatusEntity cycleStatus;

  // Detailed fields
  final dynamic compostStock;
  final List<dynamic> harvestHistory;
  final List<PitFillOperationEntity> fillOperations;

  const PitEntity({
    required this.id,
    required this.mccUnitId,
    this.vermicompostUnitId,
    this.isVermicompost = false,
    required this.pitNumber,
    required this.status,
    this.isActive = true,
    this.mccUnit,
    this.createdAt,
    this.updatedAt,
    required this.cycleStatus,
    this.compostStock,
    this.harvestHistory = const [],
    this.fillOperations = const [],
  });

  factory PitEntity.fromJson(Map<String, dynamic> json) {
    final pitJson = json['pit'] is Map<String, dynamic>
        ? json['pit'] as Map<String, dynamic>
        : json;

    final idVal = int.tryParse(pitJson['id']?.toString() ?? '0') ?? 0;
    final vermiUnitIdVal = int.tryParse(pitJson['vermicompost_unit_id']?.toString() ?? '');
    final isVermi = vermiUnitIdVal != null || pitJson.containsKey('vermicompost_unit');
    final mccUnitIdVal = int.tryParse(pitJson['mcc_unit_id']?.toString() ?? '') ?? (vermiUnitIdVal ?? 0);
    final pitNumVal =
        int.tryParse(pitJson['pit_number']?.toString() ?? '0') ?? 0;
    final statusVal = pitJson['status']?.toString() ?? 'empty';
    final isActiveVal = pitJson['is_active'] == true ||
        pitJson['is_active']?.toString() == '1' ||
        pitJson['is_active'] == null;

    final mccUnitObj = pitJson['mcc_unit'] is Map<String, dynamic>
        ? PitMccUnitEntity.fromJson(pitJson['mcc_unit'])
        : (pitJson['vermicompost_unit'] is Map<String, dynamic>
            ? PitMccUnitEntity.fromJson(pitJson['vermicompost_unit'])
            : null);

    final cycleStatusObj = json['cycle_status'] is Map<String, dynamic>
        ? PitCycleStatusEntity.fromJson(
            json['cycle_status'] as Map<String, dynamic>)
        : (pitJson['cycle_status'] is Map<String, dynamic>
            ? PitCycleStatusEntity.fromJson(
                pitJson['cycle_status'] as Map<String, dynamic>)
            : PitCycleStatusEntity(pitNumber: pitNumVal));

    final rawOps = json['fill_operations'] is List
        ? json['fill_operations'] as List
        : (pitJson['fill_operations'] is List
            ? pitJson['fill_operations'] as List
            : []);
    final fillOps = rawOps
        .whereType<Map<String, dynamic>>()
        .map((e) => PitFillOperationEntity.fromJson(e))
        .toList();

    return PitEntity(
      id: idVal,
      mccUnitId: mccUnitIdVal,
      vermicompostUnitId: vermiUnitIdVal,
      isVermicompost: isVermi,
      pitNumber: pitNumVal,
      status: statusVal,
      isActive: isActiveVal,
      mccUnit: mccUnitObj,
      createdAt: pitJson['created_at']?.toString(),
      updatedAt: pitJson['updated_at']?.toString(),
      cycleStatus: cycleStatusObj,
      compostStock: json['compost_stock'] ?? json['vermicompost_stock'],
      harvestHistory: json['harvest_history'] is List
          ? json['harvest_history'] as List
          : const [],
      fillOperations: fillOps,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mcc_unit_id': mccUnitId,
        'pit_number': pitNumber,
        'status': status,
        'is_active': isActive,
        if (mccUnit != null) 'mcc_unit': mccUnit!.toJson(),
        'created_at': createdAt,
        'updated_at': updatedAt,
        'cycle_status': cycleStatus.toJson(),
        'compost_stock': compostStock,
        'harvest_history': harvestHistory,
        'fill_operations': fillOperations.map((o) => o.toJson()).toList(),
      };

  PitEntity copyWith({
    int? id,
    int? mccUnitId,
    int? pitNumber,
    String? status,
    bool? isActive,
    PitMccUnitEntity? mccUnit,
    String? createdAt,
    String? updatedAt,
    PitCycleStatusEntity? cycleStatus,
    dynamic compostStock,
    List<dynamic>? harvestHistory,
    List<PitFillOperationEntity>? fillOperations,
  }) {
    return PitEntity(
      id: id ?? this.id,
      mccUnitId: mccUnitId ?? this.mccUnitId,
      pitNumber: pitNumber ?? this.pitNumber,
      status: status ?? this.status,
      isActive: isActive ?? this.isActive,
      mccUnit: mccUnit ?? this.mccUnit,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      cycleStatus: cycleStatus ?? this.cycleStatus,
      compostStock: compostStock ?? this.compostStock,
      harvestHistory: harvestHistory ?? this.harvestHistory,
      fillOperations: fillOperations ?? this.fillOperations,
    );
  }

  @override
  List<Object?> get props => [
        id,
        mccUnitId,
        vermicompostUnitId,
        isVermicompost,
        pitNumber,
        status,
        isActive,
        mccUnit,
        createdAt,
        updatedAt,
        cycleStatus,
        compostStock,
        harvestHistory,
        fillOperations,
      ];
}
