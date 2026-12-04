import 'package:equatable/equatable.dart';

class FinancialMetric extends Equatable {
  final num amount;
  final String currency;
  final String label;

  const FinancialMetric({
    required this.amount,
    required this.currency,
    required this.label,
  });

  factory FinancialMetric.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const FinancialMetric(amount: 0, currency: '₹', label: '');
    }
    String curr = (json['currency'] ?? '₹').toString();
    if (curr == '?' || curr.isEmpty) curr = '₹';
    return FinancialMetric(
      amount: json['amount'] as num? ?? 0,
      currency: curr,
      label: (json['label'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [amount, currency, label];
}

class MetricValue extends Equatable {
  final num amount;
  final String unit;
  final String label;

  const MetricValue({
    required this.amount,
    required this.unit,
    required this.label,
  });

  factory MetricValue.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const MetricValue(amount: 0, unit: '%', label: '');
    }
    return MetricValue(
      amount: json['amount'] as num? ?? 0,
      unit: (json['unit'] ?? '%').toString(),
      label: (json['label'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [amount, unit, label];
}

class MccStatMetric extends Equatable {
  final num value;
  final String unit;
  final String label;

  const MccStatMetric({
    required this.value,
    this.unit = '',
    required this.label,
  });

  factory MccStatMetric.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return const MccStatMetric(value: 0, unit: '', label: '');
    }
    return MccStatMetric(
      value: json['value'] as num? ?? 0,
      unit: (json['unit'] ?? '').toString(),
      label: (json['label'] ?? '').toString(),
    );
  }

  @override
  List<Object?> get props => [value, unit, label];
}

class DashboardSummaryModel extends Equatable {
  final String date;
  final String department;
  final String officerName;
  final String officerRole;

  // Financial
  final FinancialMetric netBalance;
  final FinancialMetric totalIncome;
  final FinancialMetric totalExpense;
  final MetricValue savingsRate;

  // Boundaries
  final String activeAccessLevel;
  final String activeAccessLevelDesc;
  final String districtBoundaryCode;
  final String districtBoundaryDesc;
  final String blockBoundaryCode;
  final String blockBoundaryDesc;
  final String panchayatBoundaryName;
  final String panchayatBoundaryDesc;

  // MCC Stats
  final MccStatMetric totalMccUnits;
  final MccStatMetric activeOperatingMccs;
  final MccStatMetric wetWasteProcessed;
  final MccStatMetric compostProduced;

  const DashboardSummaryModel({
    required this.date,
    required this.department,
    required this.officerName,
    required this.officerRole,
    required this.netBalance,
    required this.totalIncome,
    required this.totalExpense,
    required this.savingsRate,
    required this.activeAccessLevel,
    required this.activeAccessLevelDesc,
    required this.districtBoundaryCode,
    required this.districtBoundaryDesc,
    required this.blockBoundaryCode,
    required this.blockBoundaryDesc,
    required this.panchayatBoundaryName,
    required this.panchayatBoundaryDesc,
    required this.totalMccUnits,
    required this.activeOperatingMccs,
    required this.wetWasteProcessed,
    required this.compostProduced,
  });

  factory DashboardSummaryModel.fromJson(Map<String, dynamic> json) {
    final data = json['data'] is Map<String, dynamic>
        ? json['data'] as Map<String, dynamic>
        : json;

    final officer = data['officer'] as Map<String, dynamic>? ?? {};
    final financial = data['financial'] as Map<String, dynamic>? ?? {};
    final boundaries = data['boundaries'] as Map<String, dynamic>? ?? {};
    final mccStats = data['mcc_stats'] as Map<String, dynamic>? ?? {};

    final activeLevel =
        boundaries['active_access_level'] as Map<String, dynamic>? ?? {};
    final district =
        boundaries['district_boundary'] as Map<String, dynamic>? ?? {};
    final block = boundaries['block_boundary'] as Map<String, dynamic>? ?? {};
    final panchayat =
        boundaries['panchayat_boundary'] as Map<String, dynamic>? ?? {};

    return DashboardSummaryModel(
      date: (data['date'] ?? '').toString(),
      department: (data['department'] ?? 'Rural Development & PR Department')
          .toString(),
      officerName: (officer['name'] ?? '').toString(),
      officerRole: (officer['role'] ?? '').toString(),
      netBalance: FinancialMetric.fromJson(
        financial['net_balance'] as Map<String, dynamic>?,
      ),
      totalIncome: FinancialMetric.fromJson(
        financial['total_income'] as Map<String, dynamic>?,
      ),
      totalExpense: FinancialMetric.fromJson(
        financial['total_expense'] as Map<String, dynamic>?,
      ),
      savingsRate: MetricValue.fromJson(
        financial['savings_rate'] as Map<String, dynamic>?,
      ),
      activeAccessLevel: (activeLevel['level'] ?? '').toString(),
      activeAccessLevelDesc: (activeLevel['description'] ?? '').toString(),
      districtBoundaryCode: (district['code'] ?? '').toString(),
      districtBoundaryDesc: (district['description'] ?? '').toString(),
      blockBoundaryCode: (block['code'] ?? '').toString(),
      blockBoundaryDesc: (block['description'] ?? '').toString(),
      panchayatBoundaryName: (panchayat['name'] ?? '').toString(),
      panchayatBoundaryDesc: (panchayat['description'] ?? '').toString(),
      totalMccUnits: MccStatMetric.fromJson(
        mccStats['total_mcc_units'] as Map<String, dynamic>?,
      ),
      activeOperatingMccs: MccStatMetric.fromJson(
        mccStats['active_operating_mccs'] as Map<String, dynamic>?,
      ),
      wetWasteProcessed: MccStatMetric.fromJson(
        mccStats['wet_waste_processed'] as Map<String, dynamic>?,
      ),
      compostProduced: MccStatMetric.fromJson(
        mccStats['compost_produced'] as Map<String, dynamic>?,
      ),
    );
  }

  @override
  List<Object?> get props => [
    date,
    department,
    officerName,
    officerRole,
    netBalance,
    totalIncome,
    totalExpense,
    savingsRate,
    activeAccessLevel,
    districtBoundaryCode,
    blockBoundaryCode,
    totalMccUnits,
    activeOperatingMccs,
    wetWasteProcessed,
    compostProduced,
  ];
}
