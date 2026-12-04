import 'package:equatable/equatable.dart';

class VermicompostOperationEntity extends Equatable {
  final int id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String operationDate;
  final dynamic workerId;
  final List<String> photos;
  final String? remarks;
  final double totalWeight;
  final dynamic compostUnitId;
  final dynamic vermicompostUnitId;
  final double shedWeight;
  final double balanceWeight;
  final int? pitNumber;
  final double pitWeightEntry;
  final List<String> pitPhotos;
  final String? machineDate;
  final bool canEdit;
  final String? lockReason;
  final String districtName;
  final String blockName;
  final String panchayatName;
  final String? vermicompostUnitName;
  final String? compostUnitName;

  const VermicompostOperationEntity({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.operationDate,
    this.workerId,
    this.photos = const [],
    this.remarks,
    required this.totalWeight,
    this.compostUnitId,
    this.vermicompostUnitId,
    required this.shedWeight,
    required this.balanceWeight,
    this.pitNumber,
    required this.pitWeightEntry,
    this.pitPhotos = const [],
    this.machineDate,
    this.canEdit = true,
    this.lockReason,
    required this.districtName,
    required this.blockName,
    required this.panchayatName,
    this.vermicompostUnitName,
    this.compostUnitName,
  });

  @override
  List<Object?> get props => [
        id,
        districtCode,
        blockCode,
        panchayatCode,
        operationDate,
        totalWeight,
        shedWeight,
        balanceWeight,
        pitNumber,
        pitWeightEntry,
        canEdit,
      ];
}

class VermicompostIncomingTransferEntity extends Equatable {
  final int id;
  final String districtCode;
  final String blockCode;
  final String panchayatCode;
  final String districtName;
  final String blockName;
  final String panchayatName;
  final String sourceCompostUnit;
  final String vermicompostUnit;
  final String transferDate;
  final double weightReceived;
  final String receiptStatus; // 'pending' | 'confirmed'
  final bool canConfirm;
  final dynamic compostOperationId;
  final dynamic vermicompostUnitId;

  const VermicompostIncomingTransferEntity({
    required this.id,
    required this.districtCode,
    required this.blockCode,
    required this.panchayatCode,
    required this.districtName,
    required this.blockName,
    required this.panchayatName,
    required this.sourceCompostUnit,
    required this.vermicompostUnit,
    required this.transferDate,
    required this.weightReceived,
    required this.receiptStatus,
    this.canConfirm = true,
    this.compostOperationId,
    this.vermicompostUnitId,
  });

  bool get isConfirmed => receiptStatus.toLowerCase() == 'confirmed';
  bool get isPending =>
      receiptStatus.toLowerCase() == 'pending' ||
      receiptStatus.toLowerCase().contains('pending');

  @override
  List<Object?> get props => [
        id,
        districtCode,
        transferDate,
        weightReceived,
        receiptStatus,
      ];
}

class VermicompostSummaryEntity extends Equatable {
  final double totalIncomingStock;
  final double totalSheddedWeight;
  final double availableStockBalance;

  const VermicompostSummaryEntity({
    this.totalIncomingStock = 0.0,
    this.totalSheddedWeight = 0.0,
    this.availableStockBalance = 0.0,
  });

  @override
  List<Object?> get props => [
        totalIncomingStock,
        totalSheddedWeight,
        availableStockBalance,
      ];
}

class VermicompostPitEntity extends Equatable {
  final int unitId;
  final int pitNumber;
  final dynamic batch;
  final bool canFill;
  final bool isActiveTurn;
  final int fillCount;
  final int maxFills;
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
  final int cycleDay;
  final int totalCycleDays;
  final String? reason;
  final String statusLabel;
  final String statusBadgeClass;
  final List<dynamic> fills;

  const VermicompostPitEntity({
    required this.unitId,
    required this.pitNumber,
    this.batch,
    this.canFill = true,
    this.isActiveTurn = false,
    this.fillCount = 0,
    this.maxFills = 3,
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
    this.cycleDay = 1,
    this.totalCycleDays = 45,
    this.reason,
    required this.statusLabel,
    this.statusBadgeClass = 'badge bg-secondary',
    this.fills = const [],
  });

  @override
  List<Object?> get props => [
        unitId,
        pitNumber,
        batch,
        canFill,
        fillCount,
        maxFills,
        totalWeight,
        cycleDay,
        statusLabel,
      ];
}

class VermicompostCreateFormData extends Equatable {
  final dynamic selectedUnitId;
  final String? vermicompostName;
  final int noOfPits;
  final double availableStock;
  final VermicompostSummaryEntity stockSummary;
  final List<VermicompostPitEntity> pits;

  const VermicompostCreateFormData({
    this.selectedUnitId,
    this.vermicompostName,
    this.noOfPits = 45,
    this.availableStock = 0.0,
    this.stockSummary = const VermicompostSummaryEntity(),
    this.pits = const [],
  });

  @override
  List<Object?> get props => [
        selectedUnitId,
        vermicompostName,
        noOfPits,
        availableStock,
        stockSummary,
        pits,
      ];
}

class VermicompostOperationFilter extends Equatable {
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;
  final dynamic vermicompostUnitId;
  final String? receiptStatus;
  final int? pitNumber;
  final String? fromDate;
  final String? toDate;

  const VermicompostOperationFilter({
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
    this.vermicompostUnitId,
    this.receiptStatus,
    this.pitNumber,
    this.fromDate,
    this.toDate,
  });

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
    if (vermicompostUnitId != null &&
        vermicompostUnitId.toString().isNotEmpty) {
      params['vermicompost_unit_id'] = vermicompostUnitId.toString();
    }
    if (receiptStatus != null &&
        receiptStatus!.isNotEmpty &&
        receiptStatus != 'ALL') {
      params['receipt_status'] = receiptStatus!;
    }
    if (pitNumber != null) {
      params['pit_number'] = pitNumber.toString();
    }
    if (fromDate != null && fromDate!.isNotEmpty) {
      params['from_date'] = fromDate!;
    }
    if (toDate != null && toDate!.isNotEmpty) {
      params['to_date'] = toDate!;
    }
    return params;
  }

  @override
  List<Object?> get props => [
        districtCode,
        blockCode,
        panchayatCode,
        vermicompostUnitId,
        receiptStatus,
        pitNumber,
        fromDate,
        toDate,
      ];
}
