import '../../domain/entities/vermicompost_inspection_form_data_entity.dart';
import 'vermicompost_inspection_model.dart';

class VermicompostInspectionStatusOptionModel
    extends VermicompostInspectionStatusOption {
  const VermicompostInspectionStatusOptionModel({
    required super.key,
    required super.value,
    required super.badgeColor,
    required super.description,
  });

  factory VermicompostInspectionStatusOptionModel.fromJson(
    Map<String, dynamic> json,
  ) {
    return VermicompostInspectionStatusOptionModel(
      key: json['key']?.toString() ?? json['value']?.toString() ?? '',
      value: json['value']?.toString() ?? json['label']?.toString() ?? '',
      badgeColor: json['badge_color']?.toString() ??
          json['badge']?.toString() ??
          'secondary',
      description: json['description']?.toString() ?? '',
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

class VermicompostInspectionFormDataModel
    extends VermicompostInspectionFormDataEntity {
  const VermicompostInspectionFormDataModel({
    required super.vermicompostUnits,
    required super.statuses,
    super.selectedUnit,
    super.officer,
    required super.defaultInspectionDate,
    super.districts,
    super.blocks,
    super.panchayats,
  });

  factory VermicompostInspectionFormDataModel.fromJson(
    Map<String, dynamic> json,
  ) {
    List<VermicompostInspectionUnitModel> vermicompostUnits = [];
    if (json['vermicompost_units'] is List) {
      vermicompostUnits = (json['vermicompost_units'] as List)
          .where((e) => e is Map)
          .map((e) => VermicompostInspectionUnitModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ))
          .toList();
    }

    List<VermicompostInspectionStatusOptionModel> statuses = [];
    if (json['statuses'] is List) {
      statuses = (json['statuses'] as List)
          .where((e) => e is Map)
          .map((e) => VermicompostInspectionStatusOptionModel.fromJson(
                Map<String, dynamic>.from(e as Map),
              ))
          .toList();
    } else {
      statuses = const [
        VermicompostInspectionStatusOptionModel(
          key: 'cleaned',
          value: 'Cleaned / Maintained',
          badgeColor: 'success',
          description: 'Vermicompost unit beds and moisture condition optimal.',
        ),
        VermicompostInspectionStatusOptionModel(
          key: 'needs_attention',
          value: 'Needs Attention',
          badgeColor: 'warning',
          description:
              'Vermicompost beds require moisture adjustment or turning.',
        ),
        VermicompostInspectionStatusOptionModel(
          key: 'not_cleaned',
          value: 'Not Cleaned',
          badgeColor: 'danger',
          description: 'Vermicompost beds unmaintained.',
        ),
      ];
    }

    VermicompostInspectionUnitModel? selectedUnit;
    if (json['selected_unit'] is Map) {
      selectedUnit = VermicompostInspectionUnitModel.fromJson(
        Map<String, dynamic>.from(json['selected_unit'] as Map),
      );
    }

    VermicompostInspectionOfficerModel? officer;
    if (json['officer'] is Map) {
      officer = VermicompostInspectionOfficerModel.fromJson(
        Map<String, dynamic>.from(json['officer'] as Map),
      );
    }

    List<Map<String, dynamic>> districts = [];
    if (json['districts'] is List) {
      districts = (json['districts'] as List)
          .where((e) => e is Map)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    List<Map<String, dynamic>> blocks = [];
    if (json['blocks'] is List) {
      blocks = (json['blocks'] as List)
          .where((e) => e is Map)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    List<Map<String, dynamic>> panchayats = [];
    if (json['panchayats'] is List) {
      panchayats = (json['panchayats'] as List)
          .where((e) => e is Map)
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList();
    }

    return VermicompostInspectionFormDataModel(
      vermicompostUnits: vermicompostUnits,
      statuses: statuses,
      selectedUnit: selectedUnit,
      officer: officer,
      defaultInspectionDate: json['default_inspection_date']?.toString() ??
          DateTime.now().toIso8601String().split('T').first,
      districts: districts,
      blocks: blocks,
      panchayats: panchayats,
    );
  }
}
