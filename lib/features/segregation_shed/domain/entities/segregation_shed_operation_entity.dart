import 'package:equatable/equatable.dart';

class ShedLocationInfo extends Equatable {
  final String code;
  final Map<String, String> translations;

  const ShedLocationInfo({
    required this.code,
    this.translations = const {},
  });

  String getName([String lang = 'en']) {
    return translations[lang] ?? translations['en'] ?? code;
  }

  @override
  List<Object?> get props => [code, translations];
}

class SegregationShedSummary extends Equatable {
  final double totalReceivedWeight;
  final double totalMovedWeight;
  final double totalBalanceWeight;

  const SegregationShedSummary({
    this.totalReceivedWeight = 0.0,
    this.totalMovedWeight = 0.0,
    this.totalBalanceWeight = 0.0,
  });

  factory SegregationShedSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const SegregationShedSummary();
    double parse(dynamic v) => double.tryParse(v?.toString() ?? '0') ?? 0.0;
    return SegregationShedSummary(
      totalReceivedWeight: parse(json['total_received_weight']),
      totalMovedWeight: parse(json['total_moved_weight']),
      totalBalanceWeight: parse(json['total_balance_weight']),
    );
  }

  @override
  List<Object?> get props => [
        totalReceivedWeight,
        totalMovedWeight,
        totalBalanceWeight,
      ];
}

class SegregationShedListResult extends Equatable {
  final List<SegregationShedOperationEntity> items;
  final SegregationShedSummary summary;
  final int total;
  final int currentPage;
  final int lastPage;

  const SegregationShedListResult({
    required this.items,
    this.summary = const SegregationShedSummary(),
    this.total = 0,
    this.currentPage = 1,
    this.lastPage = 1,
  });

  @override
  List<Object?> get props => [
        items,
        summary,
        total,
        currentPage,
        lastPage,
      ];
}

class SegregationShedFilter extends Equatable {
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final dynamic shedUnitId;
  final String? status;
  final String? dateRange;
  final String? fromDate;
  final String? toDate;
  final String? quickPreset;

  const SegregationShedFilter({
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.shedUnitId,
    this.status,
    this.dateRange,
    this.fromDate,
    this.toDate,
    this.quickPreset,
  });

  bool get hasActiveFilters =>
      (districtCode != null && districtCode!.isNotEmpty) ||
      (blockCode != null && blockCode!.isNotEmpty) ||
      (panchayatCode != null && panchayatCode!.isNotEmpty) ||
      shedUnitId != null ||
      (status != null && status != 'ALL') ||
      (fromDate != null && fromDate!.isNotEmpty) ||
      (toDate != null && toDate!.isNotEmpty);

  Map<String, String> toQueryParams() {
    final params = <String, String>{};
    if (districtCode != null && districtCode!.isNotEmpty) {
      params['district_code'] = districtCode!;
    }
    if (blockCode != null && blockCode!.isNotEmpty) {
      params['block_code'] = blockCode!;
    }
    if (panchayatCode != null && panchayatCode!.isNotEmpty) {
      params['panchayat_code'] = panchayatCode!;
    }
    if (shedUnitId != null && shedUnitId.toString().isNotEmpty) {
      params['shed_unit_id'] = shedUnitId.toString();
    }
    if (status != null && status != 'ALL' && status!.isNotEmpty) {
      params['status'] = status!;
    }
    if (dateRange != null && dateRange!.isNotEmpty) {
      params['date_range'] = dateRange!;
    }
    if (fromDate != null && fromDate!.isNotEmpty) {
      params['from_date'] = fromDate!;
    }
    if (toDate != null && toDate!.isNotEmpty) {
      params['to_date'] = toDate!;
    }
    return params;
  }

  SegregationShedFilter copyWith({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic shedUnitId,
    String? status,
    String? dateRange,
    String? fromDate,
    String? toDate,
    String? quickPreset,
    bool clearDistrict = false,
    bool clearBlock = false,
    bool clearPanchayat = false,
    bool clearShedUnit = false,
    bool clearStatus = false,
    bool clearDates = false,
  }) {
    return SegregationShedFilter(
      districtCode: clearDistrict ? null : (districtCode ?? this.districtCode),
      blockCode: clearBlock ? null : (blockCode ?? this.blockCode),
      panchayatCode:
          clearPanchayat ? null : (panchayatCode ?? this.panchayatCode),
      shedUnitId: clearShedUnit ? null : (shedUnitId ?? this.shedUnitId),
      status: clearStatus ? null : (status ?? this.status),
      dateRange: clearDates ? null : (dateRange ?? this.dateRange),
      fromDate: clearDates ? null : (fromDate ?? this.fromDate),
      toDate: clearDates ? null : (toDate ?? this.toDate),
      quickPreset: clearDates ? null : (quickPreset ?? this.quickPreset),
    );
  }

  @override
  List<Object?> get props => [
        districtCode,
        blockCode,
        panchayatCode,
        shedUnitId,
        status,
        dateRange,
        fromDate,
        toDate,
        quickPreset,
      ];
}

class WasteProcessingRule extends Equatable {
  final int id;
  final String ruleName;
  final List<String> wasteTypes;
  final List<String> processingUnits;
  final String description;
  final bool isActive;
  final int displayOrder;
  final String applicableModule;

  const WasteProcessingRule({
    required this.id,
    required this.ruleName,
    this.wasteTypes = const [],
    this.processingUnits = const [],
    this.description = '',
    this.isActive = true,
    this.displayOrder = 1,
    this.applicableModule = 'segregation',
  });

  factory WasteProcessingRule.fromJson(Map<String, dynamic> json) {
    List<String> parseList(dynamic val) {
      if (val is List) return val.map((e) => e.toString()).toList();
      return [];
    }

    return WasteProcessingRule(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      ruleName: json['rule_name']?.toString() ?? '',
      wasteTypes: parseList(json['waste_types']),
      processingUnits: parseList(json['processing_units']),
      description: json['description']?.toString() ?? '',
      isActive: json['is_active'] == true || json['is_active']?.toString() == '1',
      displayOrder:
          int.tryParse(json['display_order']?.toString() ?? '1') ?? 1,
      applicableModule: json['applicable_module']?.toString() ?? 'segregation',
    );
  }

  @override
  List<Object?> get props => [
        id,
        ruleName,
        wasteTypes,
        processingUnits,
        description,
        isActive,
        displayOrder,
        applicableModule,
      ];
}

class OperationalStatusOption extends Equatable {
  final int id;
  final String statusCode;
  final String statusName;

  const OperationalStatusOption({
    required this.id,
    required this.statusCode,
    required this.statusName,
  });

  factory OperationalStatusOption.fromJson(Map<String, dynamic> json) {
    return OperationalStatusOption(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      statusCode: json['status_code']?.toString() ?? 'open',
      statusName: json['status_name']?.toString() ?? 'Open',
    );
  }

  @override
  List<Object?> get props => [id, statusCode, statusName];
}

class ShedDropdownUnitOption extends Equatable {
  final dynamic id;
  final String name;
  final String code;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final String? extra;

  const ShedDropdownUnitOption({
    required this.id,
    required this.name,
    required this.code,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.extra,
  });

  factory ShedDropdownUnitOption.fromJson(
    Map<String, dynamic> json, {
    required String idKey,
    required String nameKey,
    required String codeKey,
    String? extraKey,
  }) {
    return ShedDropdownUnitOption(
      id: json[idKey] ?? json['id'],
      name: json[nameKey]?.toString() ?? json['name']?.toString() ?? '',
      code: json[codeKey]?.toString() ?? json['code']?.toString() ?? '',
      districtCode: json['district_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
      extra: extraKey != null ? json[extraKey]?.toString() : null,
    );
  }

  @override
  List<Object?> get props => [
        id,
        name,
        code,
        districtCode,
        blockCode,
        panchayatCode,
        extra,
      ];
}

class SegregationShedFormData extends Equatable {
  final List<WasteProcessingRule> wasteProcessingRules;
  final List<OperationalStatusOption> operationalStatuses;
  final List<ShedDropdownUnitOption> districts;
  final List<ShedDropdownUnitOption> workers;
  final List<ShedDropdownUnitOption> compostUnits;
  final List<ShedDropdownUnitOption> shedUnits;
  final List<ShedDropdownUnitOption> mccUnits;
  final List<ShedDropdownUnitOption> vermicompostUnits;
  final List<ShedDropdownUnitOption> pwmuUnits;
  final List<ShedDropdownUnitOption> otherUnits;

  const SegregationShedFormData({
    this.wasteProcessingRules = const [],
    this.operationalStatuses = const [],
    this.districts = const [],
    this.workers = const [],
    this.compostUnits = const [],
    this.shedUnits = const [],
    this.mccUnits = const [],
    this.vermicompostUnits = const [],
    this.pwmuUnits = const [],
    this.otherUnits = const [],
  });

  factory SegregationShedFormData.fromJson(Map<String, dynamic> json) {
    final rules = (json['waste_processing_rules'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map((e) => WasteProcessingRule.fromJson(e))
        .toList();

    final opStatuses = (json['operational_statuses'] as List? ?? [])
        .whereType<Map<String, dynamic>>()
        .map((e) => OperationalStatusOption.fromJson(e))
        .toList();

    final dd = json['dropdowns'] as Map<String, dynamic>? ?? {};

    List<ShedDropdownUnitOption> parseDropdown(
      String key,
      String idKey,
      String nameKey,
      String codeKey, [
      String? extraKey,
    ]) {
      final list = dd[key] as List? ?? [];
      return list.whereType<Map<String, dynamic>>().map((e) {
        return ShedDropdownUnitOption.fromJson(
          e,
          idKey: idKey,
          nameKey: nameKey,
          codeKey: codeKey,
          extraKey: extraKey,
        );
      }).toList();
    }

    return SegregationShedFormData(
      wasteProcessingRules: rules,
      operationalStatuses: opStatuses,
      districts: parseDropdown('districts', 'district_code', 'district_name', 'district_code'),
      workers: parseDropdown('workers', 'id', 'worker_name', 'phone_number', 'mcc_unit_id'),
      compostUnits: parseDropdown('compost_units', 'id', 'compost_name', 'compost_unit_id'),
      shedUnits: parseDropdown('shed_units', 'id', 'shed_name', 'shed_unit_id'),
      mccUnits: parseDropdown('mcc_units', 'id', 'mcc_name', 'mcc_unit_id'),
      vermicompostUnits: parseDropdown('vermicompost_units', 'id', 'vermicompost_name', 'vermicompost_unit_id', 'no_of_pits'),
      pwmuUnits: parseDropdown('pwmu_units', 'id', 'pwmu_name', 'pwmu_unit_id'),
      otherUnits: parseDropdown('other_units', 'id', 'other_unit_name', 'other_unit_id'),
    );
  }

  @override
  List<Object?> get props => [
        wasteProcessingRules,
        operationalStatuses,
        districts,
        workers,
        compostUnits,
        shedUnits,
        mccUnits,
        vermicompostUnits,
        pwmuUnits,
        otherUnits,
      ];
}

class SegregationShedOperationEntity extends Equatable {
  final int id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String districtName;
  final String blockName;
  final String panchayatName;
  final dynamic scshUnitId;
  final String shedUnitId;
  final String shedName;
  final dynamic compostUnitId;
  final String? compostUnitName;
  final dynamic compostOperationId;
  final dynamic workerId;
  final String? workerName;
  final String operationDate;
  final double totalWeight;
  final double balanceWeight;
  final double wetWasteWeight;
  final double dryWasteWeight;
  final double plasticWasteWeight;
  final double sanitaryWasteWeight;
  final double electronicWasteWeight;
  final String? activeMode;
  final double plasticBottlesWeight;
  final double plasticCoversWeight;
  final double milkCoverWeight;
  final double cardBoardWeight;
  final double othersWeight;
  final dynamic mccUnitId;
  final double mccWeight;
  final String? mccUnitName;
  final dynamic vermicompostUnitId;
  final double vermicompostWeight;
  final String? vermicompostUnitName;
  final dynamic pwmuId;
  final double pwmuWeight;
  final String? pwmuUnitName;
  final dynamic otherUnitId;
  final double otherWeight;
  final String? otherUnitName;
  final int? pitNumber;
  final double? pitWeightEntry;
  final String status; // 'open', 'close', 'C', 'N'
  final int operationalStatusId;
  final String operationalStatusName;
  final String? mccReceivedStatus;
  final String? vermicompostReceivedStatus;
  final bool canEdit;
  final String? editLockReason;
  final bool canDelete;
  final String? deleteLockReason;
  final String? remarks;
  final List<String> photos;
  final List<dynamic> teamMembers;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final ShedLocationInfo? district;
  final ShedLocationInfo? block;
  final ShedLocationInfo? panchayat;

  // Legacy field getters
  String get totalWeightKg => totalWeight.toStringAsFixed(2);
  String get wetWasteSplit => wetWasteWeight.toStringAsFixed(2);
  String get dryWasteSplit => dryWasteWeight.toStringAsFixed(2);
  String get plasticWasteSplit => plasticWasteWeight.toStringAsFixed(2);
  String get plasticWeight => pwmuWeight.toStringAsFixed(2);
  dynamic get plasticUnitId => pwmuId;
  String? get plasticUnitName => pwmuUnitName;
  dynamic get mccId => mccUnitId;

  const SegregationShedOperationEntity({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    this.districtName = '',
    this.blockName = '',
    this.panchayatName = '',
    this.scshUnitId,
    required this.shedUnitId,
    required this.shedName,
    this.compostUnitId,
    this.compostUnitName,
    this.compostOperationId,
    this.workerId,
    this.workerName,
    required this.operationDate,
    required this.totalWeight,
    this.balanceWeight = 0.0,
    this.wetWasteWeight = 0.0,
    this.dryWasteWeight = 0.0,
    this.plasticWasteWeight = 0.0,
    this.sanitaryWasteWeight = 0.0,
    this.electronicWasteWeight = 0.0,
    this.activeMode,
    this.plasticBottlesWeight = 0.0,
    this.plasticCoversWeight = 0.0,
    this.milkCoverWeight = 0.0,
    this.cardBoardWeight = 0.0,
    this.othersWeight = 0.0,
    this.mccUnitId,
    this.mccWeight = 0.0,
    this.mccUnitName,
    this.vermicompostUnitId,
    this.vermicompostWeight = 0.0,
    this.vermicompostUnitName,
    this.pwmuId,
    this.pwmuWeight = 0.0,
    this.pwmuUnitName,
    this.otherUnitId,
    this.otherWeight = 0.0,
    this.otherUnitName,
    this.pitNumber,
    this.pitWeightEntry,
    this.status = 'open',
    this.operationalStatusId = 1,
    this.operationalStatusName = 'Open',
    this.mccReceivedStatus,
    this.vermicompostReceivedStatus,
    this.canEdit = true,
    this.editLockReason,
    this.canDelete = true,
    this.deleteLockReason,
    this.remarks,
    this.photos = const [],
    this.teamMembers = const [],
    this.createdAt,
    this.updatedAt,
    this.district,
    this.block,
    this.panchayat,
  });

  bool get isOpen => status.toLowerCase() == 'open';
  bool get isClosed => status.toLowerCase() == 'close' || status.toUpperCase() == 'C';
  bool get isConfirmed => isClosed;
  bool get isNew => isOpen;

  double get totalWeightAsDouble => totalWeight;
  double get wetWasteSplitAsDouble => wetWasteWeight;
  double get dryWasteSplitAsDouble => dryWasteWeight;
  double get plasticWasteSplitAsDouble => plasticWasteWeight;
  double get plasticWeightAsDouble => pwmuWeight;
  double get balanceWeightAsDouble => balanceWeight;

  double get totalDispatchedWeight =>
      mccWeight + vermicompostWeight + pwmuWeight + otherWeight;

  dynamic get resolvedScshUnitId => scshUnitId ?? shedUnitId;

  String get displayName {
    if (shedUnitId.isNotEmpty && shedName.isNotEmpty) {
      return '$shedUnitId - $shedName';
    }
    return shedName.isNotEmpty ? shedName : shedUnitId;
  }

  @override
  List<Object?> get props => [
        id,
        districtCode,
        blockCode,
        panchayatCode,
        districtName,
        blockName,
        panchayatName,
        scshUnitId,
        shedUnitId,
        shedName,
        compostUnitId,
        compostUnitName,
        compostOperationId,
        workerId,
        workerName,
        operationDate,
        totalWeight,
        balanceWeight,
        wetWasteWeight,
        dryWasteWeight,
        plasticWasteWeight,
        sanitaryWasteWeight,
        electronicWasteWeight,
        mccUnitId,
        mccWeight,
        mccUnitName,
        vermicompostUnitId,
        vermicompostWeight,
        vermicompostUnitName,
        pwmuId,
        pwmuWeight,
        pwmuUnitName,
        otherUnitId,
        otherWeight,
        otherUnitName,
        pitNumber,
        pitWeightEntry,
        status,
        operationalStatusId,
        operationalStatusName,
        mccReceivedStatus,
        vermicompostReceivedStatus,
        canEdit,
        editLockReason,
        canDelete,
        deleteLockReason,
        remarks,
        photos,
        teamMembers,
        createdAt,
        updatedAt,
        district,
        block,
        panchayat,
      ];
}
