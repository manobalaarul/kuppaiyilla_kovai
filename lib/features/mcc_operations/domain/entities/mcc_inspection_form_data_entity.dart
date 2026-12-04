import 'package:equatable/equatable.dart';

import 'mcc_inspection_entity.dart';

class MccInspectionStatusOption extends Equatable {
  final String key;
  final String value;
  final String badgeColor;
  final String? description;

  const MccInspectionStatusOption({
    required this.key,
    required this.value,
    required this.badgeColor,
    this.description,
  });

  @override
  List<Object?> get props => [key, value, badgeColor, description];
}

class MccInspectionFormDataEntity extends Equatable {
  final List<Map<String, dynamic>> districts;
  final List<Map<String, dynamic>> blocks;
  final List<Map<String, dynamic>> panchayats;
  final List<MccInspectionUnitEntity> mccUnits;
  final MccInspectionUnitEntity? selectedUnit;
  final MccInspectionOfficerEntity? officer;
  final List<MccInspectionStatusOption> statuses;
  final String defaultInspectionDate;
  final MccInspectionEntity? inspection;

  const MccInspectionFormDataEntity({
    this.districts = const [],
    this.blocks = const [],
    this.panchayats = const [],
    this.mccUnits = const [],
    this.selectedUnit,
    this.officer,
    this.statuses = const [],
    this.defaultInspectionDate = '',
    this.inspection,
  });

  @override
  List<Object?> get props => [
        districts,
        blocks,
        panchayats,
        mccUnits,
        selectedUnit,
        officer,
        statuses,
        defaultInspectionDate,
        inspection,
      ];
}
