import 'package:equatable/equatable.dart';

class AreaProgressEntity extends Equatable {
  final String id;
  final String areaName;
  final String wardNo;
  final double collectedKg;
  final double targetKg;
  final DateTime lastUpdated;

  const AreaProgressEntity({
    required this.id,
    required this.areaName,
    required this.wardNo,
    required this.collectedKg,
    required this.targetKg,
    required this.lastUpdated,
  });

  bool get isComplete => collectedKg >= targetKg;

  double get percent =>
      targetKg == 0 ? 0.0 : (collectedKg / targetKg).clamp(0.0, 1.0);

  AreaProgressEntity copyWith({
    String? id,
    String? areaName,
    String? wardNo,
    double? collectedKg,
    double? targetKg,
    DateTime? lastUpdated,
  }) {
    return AreaProgressEntity(
      id: id ?? this.id,
      areaName: areaName ?? this.areaName,
      wardNo: wardNo ?? this.wardNo,
      collectedKg: collectedKg ?? this.collectedKg,
      targetKg: targetKg ?? this.targetKg,
      lastUpdated: lastUpdated ?? this.lastUpdated,
    );
  }

  @override
  List<Object?> get props => [
    id,
    areaName,
    wardNo,
    collectedKg,
    targetKg,
    lastUpdated,
  ];
}
