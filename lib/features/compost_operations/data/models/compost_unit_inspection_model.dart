import '../../domain/entities/compost_unit_inspection_entity.dart';
import 'compost_operation_model.dart';

class CompostUnitInspectionModel extends CompostUnitInspectionEntity {
  const CompostUnitInspectionModel({
    required super.id,
    required super.operationId,
    super.userId,
    required super.inspectionStatus,
    required super.inspectionDate,
    super.photoPath,
    super.photoUrl,
    super.remarks,
    super.createdAt,
    super.updatedAt,
    super.operation,
    super.user,
  });

  factory CompostUnitInspectionModel.fromJson(Map<String, dynamic> json) {
    DateTime? parseDate(dynamic value) {
      if (value == null) return null;
      return DateTime.tryParse(value.toString());
    }

    String? photoUrl = json['photo_url']?.toString();
    final photoPath = json['photo_path']?.toString();
    if ((photoUrl == null || photoUrl.isEmpty) && photoPath != null && photoPath.isNotEmpty) {
      if (photoPath.startsWith('http')) {
        photoUrl = photoPath;
      } else {
        photoUrl = 'https://kuppaiyillakovai.com/storage/$photoPath';
      }
    }

    CompostOperationModel? operation;
    if (json['operation'] is Map<String, dynamic>) {
      try {
        operation = CompostOperationModel.fromJson(
          json['operation'] as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    InspectionOfficerUser? user;
    if (json['user'] is Map<String, dynamic>) {
      try {
        user = InspectionOfficerUser.fromJson(
          json['user'] as Map<String, dynamic>,
        );
      } catch (_) {}
    }

    return CompostUnitInspectionModel(
      id: json['id'],
      operationId: json['operation_id'] ?? json['compost_operation_id'],
      userId: json['user_id'],
      inspectionStatus: (json['inspection_status'] ?? '').toString(),
      inspectionDate: (json['inspection_date'] ?? '').toString(),
      photoPath: photoPath,
      photoUrl: photoUrl,
      remarks: json['remarks']?.toString(),
      createdAt: parseDate(json['created_at']),
      updatedAt: parseDate(json['updated_at']),
      operation: operation,
      user: user,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'operation_id': operationId,
    'user_id': userId,
    'inspection_status': inspectionStatus,
    'inspection_date': inspectionDate,
    'photo_path': photoPath,
    'photo_url': photoUrl,
    'remarks': remarks,
    'created_at': createdAt?.toIso8601String(),
    'updated_at': updatedAt?.toIso8601String(),
    if (user != null) 'user': user!.toJson(),
  };
}
