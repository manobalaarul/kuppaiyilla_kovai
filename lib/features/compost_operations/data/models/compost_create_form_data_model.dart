import '../../domain/entities/compost_create_form_data.dart';
import 'compost_operation_model.dart';

class WasteProcessingRuleModel extends WasteProcessingRule {
  const WasteProcessingRuleModel({
    required super.id,
    required super.ruleName,
    required super.wasteTypes,
    required super.processingUnits,
    super.isActive,
    super.displayOrder,
    super.description,
    super.applicableModule,
  });

  factory WasteProcessingRuleModel.fromJson(Map<String, dynamic> json) {
    return WasteProcessingRuleModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      ruleName: (json['rule_name'] ?? '').toString(),
      wasteTypes: (json['waste_types'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      processingUnits: (json['processing_units'] as List? ?? [])
          .map((e) => e.toString())
          .toList(),
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'].toString() == '1',
      displayOrder: json['display_order'] is int
          ? json['display_order']
          : int.tryParse(json['display_order']?.toString() ?? '0') ?? 0,
      description: (json['description'] ?? '').toString(),
      applicableModule: (json['applicable_module'] ?? 'compost').toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'rule_name': ruleName,
        'waste_types': wasteTypes,
        'processing_units': processingUnits,
        'is_active': isActive,
        'display_order': displayOrder,
        'description': description,
        'applicable_module': applicableModule,
      };
}

class OperationalStatusModel extends OperationalStatus {
  const OperationalStatusModel({
    required super.id,
    required super.statusCode,
    required super.statusName,
    super.isActive,
  });

  factory OperationalStatusModel.fromJson(Map<String, dynamic> json) {
    return OperationalStatusModel(
      id: json['id'] is int
          ? json['id']
          : int.tryParse(json['id'].toString()) ?? 0,
      statusCode: (json['status_code'] ?? '').toString(),
      statusName: (json['status_name'] ?? '').toString(),
      isActive: json['is_active'] == true ||
          json['is_active'] == 1 ||
          json['is_active'].toString() == '1',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'status_code': statusCode,
        'status_name': statusName,
        'is_active': isActive,
      };
}

class CompostCreateFormDataModel extends CompostCreateFormData {
  const CompostCreateFormDataModel({
    super.operationalStatuses = const [],
    super.wasteProcessingRules = const [],
    super.mccUnits = const [],
    super.pwmuUnits = const [],
    super.segregationUnits = const [],
    super.vermicompostUnits = const [],
    super.otherUnits = const [],
  });

  factory CompostCreateFormDataModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final rawStatuses = data['operational_statuses'] as List? ?? [];
    final statuses = rawStatuses
        .whereType<Map<String, dynamic>>()
        .map((e) => OperationalStatusModel.fromJson(e))
        .toList();

    final rawRules = data['waste_processing_rules'] as List? ?? [];
    final rules = rawRules
        .whereType<Map<String, dynamic>>()
        .map((e) => WasteProcessingRuleModel.fromJson(e))
        .toList();

    final dropdowns = data['dropdowns'] is Map<String, dynamic>
        ? data['dropdowns'] as Map<String, dynamic>
        : <String, dynamic>{};

    List<ProcessingUnitOptionModel> parseUnits(dynamic raw) {
      if (raw is! List) return [];
      return raw
          .whereType<Map<String, dynamic>>()
          .map((e) => ProcessingUnitOptionModel.fromJson(e))
          .toList();
    }

    final mccUnits = parseUnits(dropdowns['mcc_units']);
    final pwmuUnits = parseUnits(dropdowns['pwmu_units']);
    final segregationUnits = parseUnits(dropdowns['segregation_shed_units'] ??
        dropdowns['segregation_units']);
    final vermicompostUnits = parseUnits(dropdowns['vermicompost_units']);
    final otherUnits = parseUnits(dropdowns['other_units']);

    return CompostCreateFormDataModel(
      operationalStatuses: statuses,
      wasteProcessingRules: rules.isNotEmpty ? rules : defaultRules,
      mccUnits: mccUnits,
      pwmuUnits: pwmuUnits,
      segregationUnits: segregationUnits,
      vermicompostUnits: vermicompostUnits,
      otherUnits: otherUnits,
    );
  }

  static const List<WasteProcessingRuleModel> defaultRules = [
    WasteProcessingRuleModel(
      id: 1,
      ruleName: 'Wet Waste Allocation',
      wasteTypes: ['wet_waste_received'],
      processingUnits: ['mcc', 'vermicompost'],
      isActive: true,
      displayOrder: 1,
      description:
          'Wet waste must be allocated to MCC Unit or Vermicompost Unit.',
      applicableModule: 'compost',
    ),
    WasteProcessingRuleModel(
      id: 2,
      ruleName: 'Dry & Plastic Waste Allocation',
      wasteTypes: ['dry_waste_received', 'plastic_waste_received'],
      processingUnits: ['segregation', 'plastic'],
      isActive: true,
      displayOrder: 2,
      description:
          'Dry and plastic waste must be allocated to Segregation Shed or Plastic Unit (PWMU).',
      applicableModule: 'compost',
    ),
    WasteProcessingRuleModel(
      id: 3,
      ruleName: 'Sanitary & Electronic Waste Allocation',
      wasteTypes: ['sanitary_waste_received', 'electronic_waste_received'],
      processingUnits: ['other'],
      isActive: true,
      displayOrder: 3,
      description:
          'Sanitary and electronic waste must be allocated to Other Unit.',
      applicableModule: 'compost',
    ),
  ];
}
