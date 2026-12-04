import 'package:equatable/equatable.dart';
import 'vermicompost_inspection_entity.dart';

class VermicompostInspectionStatusOption extends Equatable {
  final String key;
  final String value;
  final String badgeColor;
  final String description;

  const VermicompostInspectionStatusOption({
    required this.key,
    required this.value,
    required this.badgeColor,
    required this.description,
  });

  @override
  List<Object?> get props => [key, value, badgeColor, description];
}

class VermicompostInspectionFormDataEntity extends Equatable {
  final List<VermicompostInspectionUnitEntity> vermicompostUnits;
  final List<VermicompostInspectionStatusOption> statuses;
  final VermicompostInspectionUnitEntity? selectedUnit;
  final VermicompostInspectionOfficerEntity? officer;
  final String defaultInspectionDate;
  final List<Map<String, dynamic>> districts;
  final List<Map<String, dynamic>> blocks;
  final List<Map<String, dynamic>> panchayats;

  const VermicompostInspectionFormDataEntity({
    required this.vermicompostUnits,
    required this.statuses,
    this.selectedUnit,
    this.officer,
    required this.defaultInspectionDate,
    this.districts = const [],
    this.blocks = const [],
    this.panchayats = const [],
  });

  @override
  List<Object?> get props => [
        vermicompostUnits,
        statuses,
        selectedUnit,
        officer,
        defaultInspectionDate,
        districts,
        blocks,
        panchayats,
      ];
}
