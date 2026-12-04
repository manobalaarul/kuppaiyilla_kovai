import 'package:equatable/equatable.dart';

import 'compost_operation_entity.dart';

class WasteProcessingRule extends Equatable {
  final int id;
  final String ruleName;
  final List<String> wasteTypes;
  final List<String> processingUnits;
  final bool isActive;
  final int displayOrder;
  final String description;
  final String applicableModule;

  const WasteProcessingRule({
    required this.id,
    required this.ruleName,
    required this.wasteTypes,
    required this.processingUnits,
    this.isActive = true,
    this.displayOrder = 0,
    this.description = '',
    this.applicableModule = 'compost',
  });

  @override
  List<Object?> get props => [
        id,
        ruleName,
        wasteTypes,
        processingUnits,
        isActive,
        displayOrder,
        description,
        applicableModule,
      ];
}

class OperationalStatus extends Equatable {
  final int id;
  final String statusCode;
  final String statusName;
  final bool isActive;

  const OperationalStatus({
    required this.id,
    required this.statusCode,
    required this.statusName,
    this.isActive = true,
  });

  @override
  List<Object?> get props => [id, statusCode, statusName, isActive];
}

class CompostCreateFormData extends Equatable {
  final List<OperationalStatus> operationalStatuses;
  final List<WasteProcessingRule> wasteProcessingRules;
  final List<ProcessingUnitOption> mccUnits;
  final List<ProcessingUnitOption> pwmuUnits;
  final List<ProcessingUnitOption> segregationUnits;
  final List<ProcessingUnitOption> vermicompostUnits;
  final List<ProcessingUnitOption> otherUnits;

  const CompostCreateFormData({
    this.operationalStatuses = const [],
    this.wasteProcessingRules = const [],
    this.mccUnits = const [],
    this.pwmuUnits = const [],
    this.segregationUnits = const [],
    this.vermicompostUnits = const [],
    this.otherUnits = const [],
  });

  @override
  List<Object?> get props => [
        operationalStatuses,
        wasteProcessingRules,
        mccUnits,
        pwmuUnits,
        segregationUnits,
        vermicompostUnits,
        otherUnits,
      ];
}
