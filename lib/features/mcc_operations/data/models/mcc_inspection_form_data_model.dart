import '../../domain/entities/mcc_inspection_form_data_entity.dart';
import 'mcc_inspection_model.dart';

class MccInspectionStatusOptionModel extends MccInspectionStatusOption {
  const MccInspectionStatusOptionModel({
    required super.key,
    required super.value,
    required super.badgeColor,
    super.description,
  });

  factory MccInspectionStatusOptionModel.fromJson(Map<String, dynamic> json) {
    return MccInspectionStatusOptionModel(
      key: json['key']?.toString() ?? '',
      value: json['value']?.toString() ?? '',
      badgeColor: json['badge_color']?.toString() ?? 'success',
      description: json['description']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'key': key,
      'value': value,
      'badge_color': badgeColor,
      'description': description,
    };
  }
}

class MccInspectionFormDataModel extends MccInspectionFormDataEntity {
  const MccInspectionFormDataModel({
    super.districts = const [],
    super.blocks = const [],
    super.panchayats = const [],
    super.mccUnits = const [],
    super.selectedUnit,
    super.officer,
    super.statuses = const [],
    super.defaultInspectionDate = '',
    super.inspection,
  });

  factory MccInspectionFormDataModel.fromJson(Map<String, dynamic> json) {
    final rawDistricts = json['districts'] as List? ?? [];
    final rawBlocks = json['blocks'] as List? ?? [];
    final rawPanchayats = json['panchayats'] as List? ?? [];
    final rawMccUnits = json['mcc_units'] as List? ?? [];
    final rawStatuses = json['statuses'] as List? ?? [];

    MccInspectionUnitModel? selectedUnit;
    if (json['selected_unit'] is Map<String, dynamic>) {
      selectedUnit = MccInspectionUnitModel.fromJson(
        json['selected_unit'] as Map<String, dynamic>,
      );
    }

    MccInspectionOfficerModel? officer;
    if (json['officer'] is Map<String, dynamic>) {
      officer = MccInspectionOfficerModel.fromJson(
        json['officer'] as Map<String, dynamic>,
      );
    }

    MccInspectionModel? inspection;
    if (json['inspection'] is Map<String, dynamic>) {
      inspection = MccInspectionModel.fromJson(
        json['inspection'] as Map<String, dynamic>,
      );
    }

    return MccInspectionFormDataModel(
      districts: rawDistricts
          .whereType<Map<String, dynamic>>()
          .toList(),
      blocks: rawBlocks
          .whereType<Map<String, dynamic>>()
          .toList(),
      panchayats: rawPanchayats
          .whereType<Map<String, dynamic>>()
          .toList(),
      mccUnits: rawMccUnits
          .whereType<Map<String, dynamic>>()
          .map((u) => MccInspectionUnitModel.fromJson(u))
          .toList(),
      selectedUnit: selectedUnit,
      officer: officer,
      statuses: rawStatuses
          .whereType<Map<String, dynamic>>()
          .map((s) => MccInspectionStatusOptionModel.fromJson(s))
          .toList(),
      defaultInspectionDate: json['default_inspection_date']?.toString() ?? '',
      inspection: inspection,
    );
  }
}
