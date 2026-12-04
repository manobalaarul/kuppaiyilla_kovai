import 'package:equatable/equatable.dart';

import 'pwmu_operation_model.dart';

class PwmuWorkerModel extends Equatable {
  final int id;
  final String? mccUnitId;
  final String workerName;
  final String? phoneNumber;

  const PwmuWorkerModel({
    required this.id,
    this.mccUnitId,
    required this.workerName,
    this.phoneNumber,
  });

  factory PwmuWorkerModel.fromJson(Map<String, dynamic> json) {
    return PwmuWorkerModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      mccUnitId: json['mcc_unit_id']?.toString(),
      workerName: json['worker_name']?.toString() ?? '',
      phoneNumber: json['phone_number']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mcc_unit_id': mccUnitId,
        'worker_name': workerName,
        'phone_number': phoneNumber,
      };

  @override
  List<Object?> get props => [id, mccUnitId, workerName, phoneNumber];
}

class PwmuCompostUnitModel extends Equatable {
  final int id;
  final String compostUnitId;
  final String compostName;
  final String? districtCode;
  final String? blockCode;
  final String? panchayatCode;

  const PwmuCompostUnitModel({
    required this.id,
    required this.compostUnitId,
    required this.compostName,
    this.districtCode,
    this.blockCode,
    this.panchayatCode,
  });

  factory PwmuCompostUnitModel.fromJson(Map<String, dynamic> json) {
    return PwmuCompostUnitModel(
      id: json['id'] is int
          ? json['id'] as int
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      compostUnitId: json['compost_unit_id']?.toString() ?? '',
      compostName: json['compost_name']?.toString() ?? '',
      districtCode: json['district_code']?.toString(),
      blockCode: json['block_code']?.toString(),
      panchayatCode: json['panchayat_code']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'compost_unit_id': compostUnitId,
        'compost_name': compostName,
        'district_code': districtCode,
        'block_code': blockCode,
        'panchayat_code': panchayatCode,
      };

  @override
  List<Object?> get props => [
        id,
        compostUnitId,
        compostName,
        districtCode,
        blockCode,
        panchayatCode,
      ];
}

class PwmuDropdownsModel extends Equatable {
  final List<PwmuLocationModel> districts;
  final List<PwmuUnitModel> pwmuUnits;
  final List<PwmuWorkerModel> workers;
  final List<PwmuCompostUnitModel> compostUnits;
  final List<String> materialTypes;
  final List<String> statuses;

  const PwmuDropdownsModel({
    this.districts = const [],
    this.pwmuUnits = const [],
    this.workers = const [],
    this.compostUnits = const [],
    this.materialTypes = const ['Plastic', 'Recycled', 'Other'],
    this.statuses = const ['N', 'Y', 'C'],
  });

  factory PwmuDropdownsModel.fromJson(Map<String, dynamic> json) {
    final rawDistricts = json['districts'] as List? ?? [];
    final rawPwmuUnits = json['pwmu_units'] as List? ?? [];
    final rawWorkers = json['workers'] as List? ?? [];
    final rawCompostUnits = json['compost_units'] as List? ?? [];
    final rawMaterialTypes = json['material_types'] as List? ?? [];
    final rawStatuses = json['statuses'] as List? ?? [];

    return PwmuDropdownsModel(
      districts: rawDistricts
          .map((e) => PwmuLocationModel.fromJson(
              e as Map<String, dynamic>, 'district_code'))
          .toList(),
      pwmuUnits: rawPwmuUnits
          .map((e) => PwmuUnitModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      workers: rawWorkers
          .map((e) => PwmuWorkerModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      compostUnits: rawCompostUnits
          .map((e) => PwmuCompostUnitModel.fromJson(e as Map<String, dynamic>))
          .toList(),
      materialTypes: rawMaterialTypes.map((e) => e.toString()).toList(),
      statuses: rawStatuses.map((e) => e.toString()).toList(),
    );
  }

  Map<String, dynamic> toJson() => {
        'districts': districts.map((e) => e.toJson('district_code')).toList(),
        'pwmu_units': pwmuUnits.map((e) => e.toJson()).toList(),
        'workers': workers.map((e) => e.toJson()).toList(),
        'compost_units': compostUnits.map((e) => e.toJson()).toList(),
        'material_types': materialTypes,
        'statuses': statuses,
      };

  @override
  List<Object?> get props => [
        districts,
        pwmuUnits,
        workers,
        compostUnits,
        materialTypes,
        statuses,
      ];
}

class PwmuSummaryModel extends Equatable {
  final double totalReceivedWeight;
  final double totalShedWeight;
  final double totalBalanceWeight;

  const PwmuSummaryModel({
    this.totalReceivedWeight = 0.0,
    this.totalShedWeight = 0.0,
    this.totalBalanceWeight = 0.0,
  });

  factory PwmuSummaryModel.fromJson(Map<String, dynamic> json) {
    return PwmuSummaryModel(
      totalReceivedWeight:
          (json['total_received_weight'] as num?)?.toDouble() ?? 0.0,
      totalShedWeight: (json['total_shed_weight'] as num?)?.toDouble() ?? 0.0,
      totalBalanceWeight:
          (json['total_balance_weight'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'total_received_weight': totalReceivedWeight,
        'total_shed_weight': totalShedWeight,
        'total_balance_weight': totalBalanceWeight,
      };

  @override
  List<Object?> get props => [
        totalReceivedWeight,
        totalShedWeight,
        totalBalanceWeight,
      ];
}

class PwmuEditDataModel extends Equatable {
  final PwmuOperationModel operation;
  final PwmuDropdownsModel dropdowns;

  const PwmuEditDataModel({
    required this.operation,
    required this.dropdowns,
  });

  factory PwmuEditDataModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final opMap = data['operation'] as Map<String, dynamic>? ?? {};
    final dropMap = data['dropdowns'] as Map<String, dynamic>? ?? {};

    return PwmuEditDataModel(
      operation: PwmuOperationModel.fromJson(opMap),
      dropdowns: PwmuDropdownsModel.fromJson(dropMap),
    );
  }

  @override
  List<Object?> get props => [operation, dropdowns];
}
