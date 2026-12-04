import '../../domain/entities/pwmu_inspection_form_data_entity.dart';
import 'pwmu_inspection_model.dart';

class PwmuInspectionStatusOptionModel extends PwmuInspectionStatusOption {
  const PwmuInspectionStatusOptionModel({
    required super.value,
    required super.label,
    required super.badge,
  });

  factory PwmuInspectionStatusOptionModel.fromJson(Map<String, dynamic> json) {
    return PwmuInspectionStatusOptionModel(
      value: json['value']?.toString() ?? '',
      label: json['label']?.toString() ?? '',
      badge: json['badge']?.toString() ?? 'secondary',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'value': value,
      'label': label,
      'badge': badge,
    };
  }
}

class PwmuInspectionFormDataModel extends PwmuInspectionFormDataEntity {
  const PwmuInspectionFormDataModel({
    required super.pwmuUnits,
    required super.statuses,
    super.officer,
    required super.defaultInspectionDate,
    super.districts,
    super.blocks,
    super.panchayats,
  });

  factory PwmuInspectionFormDataModel.fromJson(Map<String, dynamic> json) {
    List<PwmuInspectionUnitModel> pwmuUnits = [];
    if (json['pwmu_units'] is List) {
      pwmuUnits = (json['pwmu_units'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => PwmuInspectionUnitModel.fromJson(e))
          .toList();
    }

    List<PwmuInspectionStatusOptionModel> statuses = [];
    if (json['statuses'] is List) {
      statuses = (json['statuses'] as List)
          .whereType<Map<String, dynamic>>()
          .map((e) => PwmuInspectionStatusOptionModel.fromJson(e))
          .toList();
    } else {
      // Fallback statuses
      statuses = const [
        PwmuInspectionStatusOptionModel(
          value: 'cleaned',
          label: 'Cleaned / Maintained',
          badge: 'success',
        ),
        PwmuInspectionStatusOptionModel(
          value: 'needs_attention',
          label: 'Needs Attention',
          badge: 'warning',
        ),
        PwmuInspectionStatusOptionModel(
          value: 'not_cleaned',
          label: 'Not Cleaned',
          badge: 'danger',
        ),
      ];
    }

    InspectionOfficerModel? officer;
    if (json['officer'] is Map<String, dynamic>) {
      officer = InspectionOfficerModel.fromJson(
        json['officer'] as Map<String, dynamic>,
      );
    }

    List<Map<String, dynamic>> districts = [];
    if (json['districts'] is List) {
      districts = (json['districts'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }

    List<Map<String, dynamic>> blocks = [];
    if (json['blocks'] is List) {
      blocks = (json['blocks'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }

    List<Map<String, dynamic>> panchayats = [];
    if (json['panchayats'] is List) {
      panchayats = (json['panchayats'] as List)
          .whereType<Map<String, dynamic>>()
          .toList();
    }

    return PwmuInspectionFormDataModel(
      pwmuUnits: pwmuUnits,
      statuses: statuses,
      officer: officer,
      defaultInspectionDate: json['default_inspection_date']?.toString() ??
          DateTime.now().toIso8601String().split('T').first,
      districts: districts,
      blocks: blocks,
      panchayats: panchayats,
    );
  }
}
