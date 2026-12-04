import '../../../../core/utils/image_url_helper.dart';
import '../../domain/entities/segregation_shed_inspection_entity.dart';

class SegregationShedInspectionModel extends SegregationShedInspectionEntity {
  const SegregationShedInspectionModel({
    required super.id,
    super.segregationShedUnitId,
    super.operationId,
    super.shedName,
    super.shedUnitCode,
    required super.inspectionStatus,
    super.inspectionStatusLabel,
    required super.inspectionDate,
    super.inspectionDateFormatted,
    super.photoUrl,
    super.remarks,
    super.districtCode,
    super.districtName,
    super.blockCode,
    super.blockName,
    super.panchayatCode,
    super.panchayatName,
    super.inspectorName,
    super.inspectorRole,
    super.createdAt,
  });

  factory SegregationShedInspectionModel.fromJson(Map<String, dynamic> json) {
    final shedObj = json['segregation_shed_unit'] is Map
        ? json['segregation_shed_unit'] as Map
        : (json['shed_unit'] is Map ? json['shed_unit'] as Map : null);
    final opObj = json['operation'] is Map ? json['operation'] as Map : null;
    final distObj = json['district'] is Map ? json['district'] as Map : null;
    final blkObj = json['block'] is Map ? json['block'] as Map : null;
    final pncObj = json['panchayat'] is Map ? json['panchayat'] as Map : null;
    final officerObj = json['officer'] is Map
        ? json['officer'] as Map
        : (json['inspector'] is Map ? json['inspector'] as Map : null);

    final rawPhoto = json['photo_url'] ?? json['photo'] ?? json['image_url'];
    final resolvedPhoto = rawPhoto != null && rawPhoto.toString().isNotEmpty
        ? ImageUrlHelper.normalize(rawPhoto.toString())
        : null;

    return SegregationShedInspectionModel(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      segregationShedUnitId: json['segregation_shed_unit_id'] ??
          json['shed_unit_id'] ??
          shedObj?['id'],
      operationId: json['operation_id'] ?? opObj?['id'],
      shedName: shedObj?['shed_name']?.toString() ??
          shedObj?['name']?.toString() ??
          json['shed_name']?.toString(),
      shedUnitCode: shedObj?['shed_unit_id']?.toString() ??
          shedObj?['code']?.toString() ??
          json['shed_unit_code']?.toString(),
      inspectionStatus:
          (json['inspection_status'] ?? json['status'] ?? 'cleaned').toString(),
      inspectionStatusLabel: json['inspection_status_label']?.toString(),
      inspectionDate:
          (json['inspection_date'] ?? json['created_at'] ?? '').toString(),
      inspectionDateFormatted: json['inspection_date_formatted']?.toString(),
      photoUrl: resolvedPhoto,
      remarks: json['remarks']?.toString(),
      districtCode: (json['district_code'] ??
              shedObj?['district_code'] ??
              distObj?['district_code'])
          ?.toString(),
      districtName: (json['district_name'] ??
              shedObj?['district_name'] ??
              distObj?['district_name'])
          ?.toString(),
      blockCode: (json['block_code'] ??
              shedObj?['block_code'] ??
              blkObj?['block_code'])
          ?.toString(),
      blockName: (json['block_name'] ??
              shedObj?['block_name'] ??
              blkObj?['block_name'])
          ?.toString(),
      panchayatCode: (json['panchayat_code'] ??
              shedObj?['panchayat_code'] ??
              pncObj?['panchayat_code'])
          ?.toString(),
      panchayatName: (json['panchayat_name'] ??
              shedObj?['panchayat_name'] ??
              pncObj?['panchayat_name'])
          ?.toString(),
      inspectorName: (json['inspector_name'] ??
              json['inspection_officer'] ??
              officerObj?['name'])
          ?.toString(),
      inspectorRole: officerObj?['role']?.toString(),
      createdAt: json['created_at'] != null
          ? DateTime.tryParse(json['created_at'].toString())
          : null,
    );
  }
}
