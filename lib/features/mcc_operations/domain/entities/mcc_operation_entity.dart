import 'package:equatable/equatable.dart';

class MccOperationsSummary extends Equatable {
  final double totalIncomingStock;
  final double totalProcessedWeight;
  final double totalAvailableStock;

  const MccOperationsSummary({
    this.totalIncomingStock = 0.0,
    this.totalProcessedWeight = 0.0,
    this.totalAvailableStock = 0.0,
  });

  factory MccOperationsSummary.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const MccOperationsSummary();
    double parse(dynamic val) =>
        double.tryParse(val?.toString() ?? '0') ?? 0.0;
    return MccOperationsSummary(
      totalIncomingStock: parse(json['total_incoming_stock']),
      totalProcessedWeight: parse(json['total_processed_weight']),
      totalAvailableStock: parse(json['total_available_stock']),
    );
  }

  @override
  List<Object?> get props => [
        totalIncomingStock,
        totalProcessedWeight,
        totalAvailableStock,
      ];
}

class MccOperationFilter extends Equatable {
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final dynamic mccId;
  final int? pitNumber;
  final String? receiptStatus;
  final String? fromDate;
  final String? toDate;
  final String? tableType; // 'processed' or 'incoming'
  final String? quickPreset;

  const MccOperationFilter({
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.mccId,
    this.pitNumber,
    this.receiptStatus,
    this.fromDate,
    this.toDate,
    this.tableType,
    this.quickPreset,
  });

  bool get hasActiveFilters =>
      (districtCode != null && districtCode!.isNotEmpty) ||
      (blockCode != null && blockCode!.isNotEmpty) ||
      (panchayatCode != null && panchayatCode!.isNotEmpty) ||
      mccId != null ||
      pitNumber != null ||
      (receiptStatus != null && receiptStatus != 'ALL') ||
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
    if (mccId != null && mccId.toString().isNotEmpty) {
      params['mcc_id'] = mccId.toString();
    }
    if (pitNumber != null) {
      params['pit_number'] = pitNumber.toString();
    }
    if (receiptStatus != null && receiptStatus != 'ALL') {
      params['receipt_status'] = receiptStatus!;
    }
    if (fromDate != null && fromDate!.isNotEmpty) {
      params['from_date'] = fromDate!;
    }
    if (toDate != null && toDate!.isNotEmpty) {
      params['to_date'] = toDate!;
    }
    if (tableType != null && tableType!.isNotEmpty) {
      params['table_type'] = tableType!;
    }
    return params;
  }

  MccOperationFilter copyWith({
    String? districtCode,
    String? blockCode,
    String? panchayatCode,
    dynamic mccId,
    int? pitNumber,
    String? receiptStatus,
    String? fromDate,
    String? toDate,
    String? tableType,
    String? quickPreset,
    bool clearDistrict = false,
    bool clearBlock = false,
    bool clearPanchayat = false,
    bool clearMccId = false,
    bool clearPitNumber = false,
    bool clearReceiptStatus = false,
    bool clearDates = false,
  }) {
    return MccOperationFilter(
      districtCode: clearDistrict ? null : (districtCode ?? this.districtCode),
      blockCode: clearBlock ? null : (blockCode ?? this.blockCode),
      panchayatCode:
          clearPanchayat ? null : (panchayatCode ?? this.panchayatCode),
      mccId: clearMccId ? null : (mccId ?? this.mccId),
      pitNumber: clearPitNumber ? null : (pitNumber ?? this.pitNumber),
      receiptStatus:
          clearReceiptStatus ? null : (receiptStatus ?? this.receiptStatus),
      fromDate: clearDates ? null : (fromDate ?? this.fromDate),
      toDate: clearDates ? null : (toDate ?? this.toDate),
      tableType: tableType ?? this.tableType,
      quickPreset: clearDates ? null : (quickPreset ?? this.quickPreset),
    );
  }

  @override
  List<Object?> get props => [
        districtCode,
        blockCode,
        panchayatCode,
        mccId,
        pitNumber,
        receiptStatus,
        fromDate,
        toDate,
        tableType,
        quickPreset,
      ];
}

class MccOperationsResultData extends Equatable {
  final List<MccOperationEntity> items;
  final MccOperationsSummary summary;
  final String tableType;
  final int total;
  final int currentPage;
  final int lastPage;

  const MccOperationsResultData({
    required this.items,
    this.summary = const MccOperationsSummary(),
    this.tableType = 'processed',
    this.total = 0,
    this.currentPage = 1,
    this.lastPage = 1,
  });

  @override
  List<Object?> get props => [
        items,
        summary,
        tableType,
        total,
        currentPage,
        lastPage,
      ];
}

class MccOperationEntity extends Equatable {
  final int id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final double totalWeight;
  final double shedWeight;
  final double balanceWeight;
  final dynamic mccId;
  final dynamic shedUnitId;
  final String machineDate;
  final List<String> photos;
  final String? remarks;
  final dynamic compostUnitId;
  final String? createdAt;
  final String? updatedAt;
  final Map<String, String> districtTranslations;
  final Map<String, String> blockTranslations;
  final Map<String, String> panchayatTranslations;

  // Additional fields from API
  final int? pitNumber;
  final double? pitWeightEntry;
  final List<String> pitPhotos;
  final bool canEdit;
  final String? lockReason;
  final String? mccUnitId;
  final String? mccName;
  final String? sourceCompostUnitName;
  final String? receiptStatus; // 'pending' or 'confirmed'
  final String? transferDate;
  final double? weightReceived;
  final String tableType; // 'processed' or 'incoming'

  const MccOperationEntity({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.totalWeight,
    required this.shedWeight,
    required this.balanceWeight,
    this.mccId,
    this.shedUnitId,
    required this.machineDate,
    this.photos = const [],
    this.remarks,
    this.compostUnitId,
    this.createdAt,
    this.updatedAt,
    this.districtTranslations = const {},
    this.blockTranslations = const {},
    this.panchayatTranslations = const {},
    this.pitNumber,
    this.pitWeightEntry,
    this.pitPhotos = const [],
    this.canEdit = true,
    this.lockReason,
    this.mccUnitId,
    this.mccName,
    this.sourceCompostUnitName,
    this.receiptStatus,
    this.transferDate,
    this.weightReceived,
    this.tableType = 'processed',
  });

  String getDistrictName([String lang = 'en']) =>
      districtTranslations[lang] ??
      districtTranslations['en'] ??
      (districtCode.isNotEmpty ? districtCode : '-');

  String getBlockName([String lang = 'en']) =>
      blockTranslations[lang] ??
      blockTranslations['en'] ??
      (blockCode.isNotEmpty ? blockCode : '-');

  String getPanchayatName([String lang = 'en']) =>
      panchayatTranslations[lang] ??
      panchayatTranslations['en'] ??
      (panchayatCode.isNotEmpty ? panchayatCode : '-');

  String get displayMccName {
    if (mccName != null && mccName!.isNotEmpty) {
      if (mccUnitId != null && mccUnitId!.isNotEmpty && mccUnitId != mccName) {
        return '$mccUnitId - $mccName';
      }
      return mccName!;
    }
    if (mccUnitId != null && mccUnitId!.isNotEmpty) {
      return mccUnitId!;
    }
    return mccId != null ? 'MCC #$mccId' : 'MCC Unit';
  }

  @override
  List<Object?> get props => [
        id,
        districtCode,
        blockCode,
        panchayatCode,
        totalWeight,
        shedWeight,
        balanceWeight,
        mccId,
        shedUnitId,
        machineDate,
        photos,
        remarks,
        compostUnitId,
        createdAt,
        updatedAt,
        pitNumber,
        pitWeightEntry,
        pitPhotos,
        canEdit,
        lockReason,
        mccUnitId,
        mccName,
        sourceCompostUnitName,
        receiptStatus,
        transferDate,
        weightReceived,
        tableType,
      ];
}

