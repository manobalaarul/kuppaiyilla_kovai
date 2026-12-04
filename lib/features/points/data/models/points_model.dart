import '../../domain/entities/points_entity.dart';

class PointLogModel extends PointLogEntity {
  const PointLogModel({
    required super.id,
    super.userId,
    super.logDate,
    super.logTime,
    super.entryNumber = 1,
    super.entryLabel = '',
    super.pointsAwarded = 0,
    super.activityType,
    super.photoUrl,
    super.latitude,
    super.longitude,
    super.remarks,
    super.isVerified = true,
  });

  factory PointLogModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v, [int fallback = 0]) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? fallback);

    return PointLogModel(
      id: json['id'],
      userId: json['user_id'],
      logDate: json['log_date']?.toString(),
      logTime: json['log_time']?.toString(),
      entryNumber: parseInt(json['entry_number'], 1),
      entryLabel: (json['entry_label'] ?? '').toString(),
      pointsAwarded: parseInt(json['points_awarded']),
      activityType: json['activity_type']?.toString(),
      photoUrl: (json['photo_url'] ?? json['photo_path'])?.toString(),
      latitude: json['latitude']?.toString(),
      longitude: json['longitude']?.toString(),
      remarks: json['remarks']?.toString(),
      isVerified: json['is_verified'] != false,
    );
  }
}

class PointsTodayModel extends PointsTodayStatus {
  const PointsTodayModel({
    super.logDate = '',
    super.canEarnBonusPoints = true,
    super.entriesToday = 0,
    super.maxEntriesAllowed = 3,
    super.remainingEntriesToday = 0,
    super.canAddPointsNow = false,
    super.pointsPerEntry = 5,
    super.pointsEarnedToday = 0,
    super.maxDailyPoints = 15,
    super.minGapHours = 2,
    super.nextAvailableAt,
    super.nextAvailableTime,
    super.remainingMinutes = 0,
    super.statusMessage,
    super.entries = const [],
    super.monthlyBonusPoints = 0,
    super.totalBonusPoints = 0,
    super.bonusPoints = 0,
    super.bonusPointsMonth,
  });

  factory PointsTodayModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v, [int fallback = 0]) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? fallback);

    final userPoints = json['user_points'] is Map<String, dynamic>
        ? json['user_points'] as Map<String, dynamic>
        : <String, dynamic>{};

    final rawEntries = (json['entries'] as List?) ?? const [];

    return PointsTodayModel(
      logDate: (json['log_date'] ?? '').toString(),
      canEarnBonusPoints: json['can_earn_bonus_points'] != false,
      entriesToday: parseInt(json['entries_today']),
      maxEntriesAllowed: parseInt(json['max_entries_allowed'], 3),
      remainingEntriesToday: parseInt(json['remaining_entries_today']),
      canAddPointsNow: json['can_add_points_now'] == true,
      pointsPerEntry: parseInt(json['points_per_entry'], 5),
      pointsEarnedToday: parseInt(json['points_earned_today']),
      maxDailyPoints: parseInt(json['max_daily_points'], 15),
      minGapHours: parseInt(json['min_gap_hours'], 2),
      nextAvailableAt: json['next_available_at']?.toString(),
      nextAvailableTime: json['next_available_time']?.toString(),
      remainingMinutes: parseInt(json['remaining_minutes']),
      statusMessage: json['status_message']?.toString(),
      entries: rawEntries
          .whereType<Map<String, dynamic>>()
          .map(PointLogModel.fromJson)
          .toList(),
      monthlyBonusPoints: parseInt(userPoints['monthly_bonus_points']),
      totalBonusPoints: parseInt(userPoints['total_bonus_points']),
      bonusPoints: parseInt(userPoints['bonus_points']),
      bonusPointsMonth: userPoints['bonus_points_month']?.toString(),
    );
  }
}

class PointsSummaryModel extends PointsSummaryData {
  const PointsSummaryModel({
    super.pointsPerEntry = 5,
    super.pointsToday = 0,
    super.monthlyBonusPoints = 0,
    super.totalBonusPoints = 0,
    super.maxDailyEntries = 3,
    super.entriesToday = 0,
    super.remainingEntriesToday = 0,
    super.canAddPointsNow = false,
    super.nextAvailableAt,
    super.remainingMinutes = 0,
    super.totalEntriesThisMonth = 0,
    super.activeDaysThisMonth = 0,
    super.totalLifetimeEntries = 0,
    super.currentMonthLabel,
  });

  factory PointsSummaryModel.fromJson(Map<String, dynamic> json) {
    int parseInt(dynamic v, [int fallback = 0]) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? fallback);

    final pts = json['points'] is Map<String, dynamic>
        ? json['points'] as Map<String, dynamic>
        : <String, dynamic>{};
    final entries = json['entries'] is Map<String, dynamic>
        ? json['entries'] as Map<String, dynamic>
        : <String, dynamic>{};
    final period = json['current_period'] is Map<String, dynamic>
        ? json['current_period'] as Map<String, dynamic>
        : <String, dynamic>{};

    return PointsSummaryModel(
      pointsPerEntry: parseInt(pts['points_per_entry'], 5),
      pointsToday: parseInt(pts['points_today']),
      monthlyBonusPoints: parseInt(pts['monthly_bonus_points']),
      totalBonusPoints: parseInt(pts['total_bonus_points']),
      maxDailyEntries: parseInt(entries['max_daily_entries'], 3),
      entriesToday: parseInt(entries['entries_today']),
      remainingEntriesToday: parseInt(entries['remaining_entries_today']),
      canAddPointsNow: entries['can_add_points_now'] == true,
      nextAvailableAt: entries['next_available_at']?.toString(),
      remainingMinutes: parseInt(entries['remaining_minutes']),
      totalEntriesThisMonth: parseInt(entries['total_entries_this_month']),
      activeDaysThisMonth: parseInt(entries['active_days_this_month']),
      totalLifetimeEntries: parseInt(entries['total_lifetime_entries']),
      currentMonthLabel: period['month']?.toString(),
    );
  }
}

class PointsHistoryModel extends PointsHistoryData {
  const PointsHistoryModel({
    super.entries = const [],
    super.totalEntriesInFilter = 0,
    super.totalPointsInFilter = 0,
    super.monthlyBonusPoints = 0,
    super.totalLifetimePoints = 0,
  });

  factory PointsHistoryModel.fromJson(Map<String, dynamic> root) {
    int parseInt(dynamic v, [int fallback = 0]) =>
        v is int ? v : (int.tryParse(v?.toString() ?? '') ?? fallback);

    final rawList = (root['data'] as List?) ?? const [];
    final summary = root['summary'] is Map<String, dynamic>
        ? root['summary'] as Map<String, dynamic>
        : <String, dynamic>{};

    return PointsHistoryModel(
      entries: rawList
          .whereType<Map<String, dynamic>>()
          .map(PointLogModel.fromJson)
          .toList(),
      totalEntriesInFilter: parseInt(summary['total_entries_in_filter']),
      totalPointsInFilter: parseInt(summary['total_points_in_filter']),
      monthlyBonusPoints: parseInt(summary['monthly_bonus_points']),
      totalLifetimePoints: parseInt(summary['total_lifetime_points']),
    );
  }
}
