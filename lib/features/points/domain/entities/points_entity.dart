import 'package:equatable/equatable.dart';

class PointLogEntity extends Equatable {
  final dynamic id;
  final dynamic userId;
  final String? logDate;
  final String? logTime;
  final int entryNumber;
  final String entryLabel;
  final int pointsAwarded;
  final String? activityType;
  final String? photoUrl;
  final String? latitude;
  final String? longitude;
  final String? remarks;
  final bool isVerified;

  const PointLogEntity({
    required this.id,
    this.userId,
    this.logDate,
    this.logTime,
    this.entryNumber = 1,
    this.entryLabel = '',
    this.pointsAwarded = 0,
    this.activityType,
    this.photoUrl,
    this.latitude,
    this.longitude,
    this.remarks,
    this.isVerified = true,
  });

  @override
  List<Object?> get props => [
        id,
        userId,
        logDate,
        logTime,
        entryNumber,
        entryLabel,
        pointsAwarded,
        activityType,
        photoUrl,
        latitude,
        longitude,
        remarks,
        isVerified,
      ];
}

class PointsTodayStatus extends Equatable {
  final String logDate;
  final bool canEarnBonusPoints;
  final int entriesToday;
  final int maxEntriesAllowed;
  final int remainingEntriesToday;
  final bool canAddPointsNow;
  final int pointsPerEntry;
  final int pointsEarnedToday;
  final int maxDailyPoints;
  final int minGapHours;
  final String? nextAvailableAt;
  final String? nextAvailableTime;
  final int remainingMinutes;
  final String? statusMessage;
  final List<PointLogEntity> entries;
  final int monthlyBonusPoints;
  final int totalBonusPoints;
  final int bonusPoints;
  final String? bonusPointsMonth;

  const PointsTodayStatus({
    this.logDate = '',
    this.canEarnBonusPoints = true,
    this.entriesToday = 0,
    this.maxEntriesAllowed = 3,
    this.remainingEntriesToday = 0,
    this.canAddPointsNow = false,
    this.pointsPerEntry = 5,
    this.pointsEarnedToday = 0,
    this.maxDailyPoints = 15,
    this.minGapHours = 2,
    this.nextAvailableAt,
    this.nextAvailableTime,
    this.remainingMinutes = 0,
    this.statusMessage,
    this.entries = const [],
    this.monthlyBonusPoints = 0,
    this.totalBonusPoints = 0,
    this.bonusPoints = 0,
    this.bonusPointsMonth,
  });

  @override
  List<Object?> get props => [
        logDate,
        canEarnBonusPoints,
        entriesToday,
        maxEntriesAllowed,
        remainingEntriesToday,
        canAddPointsNow,
        pointsPerEntry,
        pointsEarnedToday,
        maxDailyPoints,
        minGapHours,
        nextAvailableAt,
        nextAvailableTime,
        remainingMinutes,
        statusMessage,
        entries,
        monthlyBonusPoints,
        totalBonusPoints,
        bonusPoints,
        bonusPointsMonth,
      ];
}

class PointsSummaryData extends Equatable {
  final int pointsPerEntry;
  final int pointsToday;
  final int monthlyBonusPoints;
  final int totalBonusPoints;
  final int maxDailyEntries;
  final int entriesToday;
  final int remainingEntriesToday;
  final bool canAddPointsNow;
  final String? nextAvailableAt;
  final int remainingMinutes;
  final int totalEntriesThisMonth;
  final int activeDaysThisMonth;
  final int totalLifetimeEntries;
  final String? currentMonthLabel;

  const PointsSummaryData({
    this.pointsPerEntry = 5,
    this.pointsToday = 0,
    this.monthlyBonusPoints = 0,
    this.totalBonusPoints = 0,
    this.maxDailyEntries = 3,
    this.entriesToday = 0,
    this.remainingEntriesToday = 0,
    this.canAddPointsNow = false,
    this.nextAvailableAt,
    this.remainingMinutes = 0,
    this.totalEntriesThisMonth = 0,
    this.activeDaysThisMonth = 0,
    this.totalLifetimeEntries = 0,
    this.currentMonthLabel,
  });

  @override
  List<Object?> get props => [
        pointsPerEntry,
        pointsToday,
        monthlyBonusPoints,
        totalBonusPoints,
        maxDailyEntries,
        entriesToday,
        remainingEntriesToday,
        canAddPointsNow,
        nextAvailableAt,
        remainingMinutes,
        totalEntriesThisMonth,
        activeDaysThisMonth,
        totalLifetimeEntries,
        currentMonthLabel,
      ];
}

class PointsHistoryData extends Equatable {
  final List<PointLogEntity> entries;
  final int totalEntriesInFilter;
  final int totalPointsInFilter;
  final int monthlyBonusPoints;
  final int totalLifetimePoints;

  const PointsHistoryData({
    this.entries = const [],
    this.totalEntriesInFilter = 0,
    this.totalPointsInFilter = 0,
    this.monthlyBonusPoints = 0,
    this.totalLifetimePoints = 0,
  });

  @override
  List<Object?> get props => [
        entries,
        totalEntriesInFilter,
        totalPointsInFilter,
        monthlyBonusPoints,
        totalLifetimePoints,
      ];
}
