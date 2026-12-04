import 'package:equatable/equatable.dart';
import 'pwmu_inspection_entity.dart';

class PwmuInspectionStatusOption extends Equatable {
  final String value;
  final String label;
  final String badge;

  const PwmuInspectionStatusOption({
    required this.value,
    required this.label,
    required this.badge,
  });

  @override
  List<Object?> get props => [value, label, badge];
}

class PwmuInspectionFormDataEntity extends Equatable {
  final List<PwmuInspectionUnitEntity> pwmuUnits;
  final List<PwmuInspectionStatusOption> statuses;
  final InspectionOfficerEntity? officer;
  final String defaultInspectionDate;
  final List<Map<String, dynamic>> districts;
  final List<Map<String, dynamic>> blocks;
  final List<Map<String, dynamic>> panchayats;

  const PwmuInspectionFormDataEntity({
    required this.pwmuUnits,
    required this.statuses,
    this.officer,
    required this.defaultInspectionDate,
    this.districts = const [],
    this.blocks = const [],
    this.panchayats = const [],
  });

  @override
  List<Object?> get props => [
        pwmuUnits,
        statuses,
        officer,
        defaultInspectionDate,
        districts,
        blocks,
        panchayats,
      ];
}
