import '../../domain/entities/waste_receipt_entity.dart';

class WasteReceiptModel extends WasteReceiptEntity {
  const WasteReceiptModel({
    required super.id,
    required super.wasteType,
    super.districtCode,
    required super.districtName,
    super.blockCode,
    required super.blockName,
    super.panchayatCode,
    required super.panchayatName,
    required super.unitId,
    super.processingUnitId,
    super.processingUnitName,
    required super.quantityKg,
    required super.qualityStatus,
    required super.vehicleNumber,
    required super.remarks,
    super.mccUnitId,
    super.compostUnitId,
    super.shedUnitId,
    super.pwmuUnitId,
    required super.createdAt,
  });

  factory WasteReceiptModel.fromJson(Map<String, dynamic> json) {
    final rawQty = json['total_quantity_kg'] ?? json['quantity_kg'];
    final double qty = rawQty is num
        ? rawQty.toDouble()
        : double.tryParse(rawQty?.toString() ?? '0') ?? 0.0;

    final rawCreatedAt = json['receipt_date_time'] ?? json['created_at'];
    DateTime createdAt = DateTime.now();
    if (rawCreatedAt != null) {
      createdAt = DateTime.tryParse(rawCreatedAt.toString()) ?? DateTime.now();
    }

    final rawWasteType = (json['waste_type'] ?? 'wet').toString().toLowerCase();

    return WasteReceiptModel(
      id: (json['id'] ?? '').toString(),
      wasteType: rawWasteType == 'dry' ? WasteType.dry : WasteType.wet,
      districtCode: json['district_code']?.toString(),
      districtName:
          json['district_name']?.toString() ??
          json['district_code']?.toString() ??
          '',
      blockCode: json['block_code']?.toString(),
      blockName:
          json['block_name']?.toString() ??
          json['block_code']?.toString() ??
          '',
      panchayatCode: json['panchayat_code']?.toString(),
      panchayatName:
          json['panchayat_name']?.toString() ??
          json['panchayat_code']?.toString() ??
          '',
      unitId: (json['unit_id'] ?? json['processing_unit_id'] ?? '').toString(),
      processingUnitId: json['processing_unit_id'],
      processingUnitName: json['processing_unit_name']?.toString(),
      quantityKg: qty,
      qualityStatus: (json['quality_status'] ?? 'properly_segregated')
          .toString(),
      vehicleNumber: (json['vehicle_number'] ?? '').toString(),
      remarks: (json['remarks'] ?? '').toString(),
      mccUnitId: json['mcc_unit_id']?.toString(),
      compostUnitId: json['compost_unit_id']?.toString(),
      shedUnitId: (json['scsh_unit_id'] ?? json['shed_unit_id'])?.toString(),
      pwmuUnitId: json['pwmu_unit_id']?.toString(),
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'waste_type': wasteType == WasteType.dry ? 'dry' : 'wet',
      'district_code': districtCode,
      'district_name': districtName,
      'block_code': blockCode,
      'block_name': blockName,
      'panchayat_code': panchayatCode,
      'panchayat_name': panchayatName,
      'unit_id': unitId,
      'processing_unit_id': processingUnitId,
      'processing_unit_name': processingUnitName,
      'quantity_kg': quantityKg,
      'total_quantity_kg': quantityKg,
      'quality_status': qualityStatus,
      'vehicle_number': vehicleNumber,
      'remarks': remarks,
      'mcc_unit_id': mccUnitId,
      'compost_unit_id': compostUnitId,
      'shed_unit_id': shedUnitId,
      'pwmu_unit_id': pwmuUnitId,
      'created_at': createdAt.toIso8601String(),
    };
  }

  Map<String, dynamic> toApiPayload() {
    final payload = <String, dynamic>{
      'waste_type': wasteType == WasteType.dry ? 'dry' : 'wet',
      'district_code': districtCode ?? '',
      'block_code': blockCode ?? '',
      'panchayat_code': panchayatCode ?? '',
      'processing_unit_id': processingUnitId is int
          ? processingUnitId
          : int.tryParse(processingUnitId.toString()) ?? processingUnitId,
      'total_quantity_kg': quantityKg,
      'quality_status': qualityStatus,
      'vehicle_number': vehicleNumber,
    };

    if (remarks.isNotEmpty) {
      payload['remarks'] = remarks;
    }

    if (mccUnitId != null && mccUnitId!.trim().isNotEmpty) {
      final parsed = int.tryParse(mccUnitId!);
      payload['mcc_unit_id'] = parsed ?? mccUnitId;
    }
    if (compostUnitId != null && compostUnitId!.trim().isNotEmpty) {
      final parsed = int.tryParse(compostUnitId!);
      payload['compost_unit_id'] = parsed ?? compostUnitId;
    }
    if (shedUnitId != null && shedUnitId!.trim().isNotEmpty) {
      final parsed = int.tryParse(shedUnitId!);
      payload['shed_unit_id'] = parsed ?? shedUnitId;
    }
    if (pwmuUnitId != null && pwmuUnitId!.trim().isNotEmpty) {
      final parsed = int.tryParse(pwmuUnitId!);
      payload['pwmu_unit_id'] = parsed ?? pwmuUnitId;
    }

    return payload;
  }

  factory WasteReceiptModel.fromEntity(WasteReceiptEntity entity) {
    return WasteReceiptModel(
      id: entity.id,
      wasteType: entity.wasteType,
      districtCode: entity.districtCode,
      districtName: entity.districtName,
      blockCode: entity.blockCode,
      blockName: entity.blockName,
      panchayatCode: entity.panchayatCode,
      panchayatName: entity.panchayatName,
      unitId: entity.unitId,
      processingUnitId: entity.processingUnitId,
      processingUnitName: entity.processingUnitName,
      quantityKg: entity.quantityKg,
      qualityStatus: entity.qualityStatus,
      vehicleNumber: entity.vehicleNumber,
      remarks: entity.remarks,
      mccUnitId: entity.mccUnitId,
      compostUnitId: entity.compostUnitId,
      shedUnitId: entity.shedUnitId,
      pwmuUnitId: entity.pwmuUnitId,
      createdAt: entity.createdAt,
    );
  }
}
