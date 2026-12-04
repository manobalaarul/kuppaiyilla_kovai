import 'package:flutter/material.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';

class StatsGrid extends StatelessWidget {
  final int totalAreas;
  final int completedCount;
  final int pendingCount;
  final double totalKg;
  final AppStrings strings;

  const StatsGrid({
    super.key,
    required this.totalAreas,
    required this.completedCount,
    required this.pendingCount,
    required this.totalKg,
    required this.strings,
  });

  @override
  Widget build(BuildContext context) {
    final stats = [
      _StatData(
        strings.totalAreas,
        '$totalAreas',
        Icons.map_outlined,
        AppColors.info,
      ),
      _StatData(
        strings.completed,
        '$completedCount',
        Icons.check_circle_outline,
        AppColors.completed,
      ),
      _StatData(
        strings.pending,
        '$pendingCount',
        Icons.hourglass_bottom_rounded,
        AppColors.pending,
      ),
      _StatData(
        strings.totalKg,
        totalKg.toStringAsFixed(0),
        Icons.scale_outlined,
        AppColors.teal,
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.3,
      children: stats.map((s) => _buildStatCard(s)).toList(),
    );
  }

  Widget _buildStatCard(_StatData s) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: s.color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(s.icon, color: s.color, size: 20),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  s.value,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1F2937),
                  ),
                ),
                Text(
                  s.label,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _StatData {
  final String label;
  final String value;
  final IconData icon;
  final Color color;

  _StatData(this.label, this.value, this.icon, this.color);
}
