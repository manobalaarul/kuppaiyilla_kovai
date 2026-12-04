import '../../domain/entities/area_progress_entity.dart';

class AreaProgressModel extends AreaProgressEntity {
  const AreaProgressModel({
    required super.id,
    required super.areaName,
    required super.wardNo,
    required super.collectedKg,
    required super.targetKg,
    required super.lastUpdated,
  });

  factory AreaProgressModel.fromJson(Map<String, dynamic> json) {
    return AreaProgressModel(
      id: json['id'] as String? ?? '',
      areaName: json['area_name'] as String? ?? '',
      wardNo: json['ward_no'] as String? ?? '',
      collectedKg: (json['collected_kg'] as num?)?.toDouble() ?? 0.0,
      targetKg: (json['target_kg'] as num?)?.toDouble() ?? 0.0,
      lastUpdated: json['last_updated'] != null
          ? DateTime.parse(json['last_updated'] as String)
          : DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'area_name': areaName,
      'ward_no': wardNo,
      'collected_kg': collectedKg,
      'target_kg': targetKg,
      'last_updated': lastUpdated.toIso8601String(),
    };
  }

  factory AreaProgressModel.fromEntity(AreaProgressEntity entity) {
    return AreaProgressModel(
      id: entity.id,
      areaName: entity.areaName,
      wardNo: entity.wardNo,
      collectedKg: entity.collectedKg,
      targetKg: entity.targetKg,
      lastUpdated: entity.lastUpdated,
    );
  }
}
