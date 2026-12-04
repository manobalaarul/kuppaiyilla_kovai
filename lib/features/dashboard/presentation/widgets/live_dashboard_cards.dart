import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../compost_operations/presentation/pages/compost_operations_list_screen.dart';
import '../../../mcc_operations/presentation/pages/mcc_operations_list_screen.dart';
import '../../data/models/dashboard_summary_model.dart';

class JurisdictionCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const JurisdictionCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      summary.department,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.primaryLight
                            : AppColors.primary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      '${summary.officerName} (${summary.officerRole})',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: (isDark ? AppColors.primaryLight : AppColors.primary)
                      .withValues(alpha: isDark ? 0.2 : 0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  summary.activeAccessLevel,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          if (summary.date.isNotEmpty) ...[
            const SizedBox(height: 6),
            Row(
              children: [
                const Icon(
                  Icons.calendar_today_outlined,
                  size: 13,
                  color: AppColors.textMuted,
                ),
                const SizedBox(width: 4),
                Text(
                  summary.date,
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFF3F4F6),
          ),
          const SizedBox(height: 12),
          // Boundary chips
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildBoundaryChip(
                context,
                Icons.location_city_outlined,
                'District',
                summary.districtBoundaryCode,
              ),
              _buildBoundaryChip(
                context,
                Icons.domain_outlined,
                'Block',
                summary.blockBoundaryCode,
              ),
              _buildBoundaryChip(
                context,
                Icons.holiday_village_outlined,
                'Panchayat',
                summary.panchayatBoundaryName,
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBoundaryChip(
    BuildContext context,
    IconData icon,
    String label,
    String value,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF151C18) : const Color(0xFFF9FAFB),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            size: 14,
            color: isDark ? Colors.white60 : AppColors.textSecondary,
          ),
          const SizedBox(width: 4),
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }
}

class MccStatsCardGrid extends StatelessWidget {
  final DashboardSummaryModel summary;

  const MccStatsCardGrid({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final stats = [
      _MccStatItem(
        title: summary.totalMccUnits.label.isNotEmpty
            ? summary.totalMccUnits.label
            : 'Total MCC Units',
        value: '${summary.totalMccUnits.value}',
        icon: Icons.factory_outlined,
        color: AppColors.primary,
        onTap: () => MccOperationsListScreen.show(context),
      ),
      _MccStatItem(
        title: summary.activeOperatingMccs.label.isNotEmpty
            ? summary.activeOperatingMccs.label
            : 'Active Operating MCCs',
        value: '${summary.activeOperatingMccs.value}',
        icon: Icons.check_circle_outline,
        color: AppColors.completed,
        onTap: () => MccOperationsListScreen.show(context),
      ),
      _MccStatItem(
        title: summary.wetWasteProcessed.label.isNotEmpty
            ? summary.wetWasteProcessed.label
            : 'Wet Waste Processed',
        value:
            '${summary.wetWasteProcessed.value} ${summary.wetWasteProcessed.unit}',
        icon: Icons.compost_outlined,
        color: AppColors.teal,
        onTap: () => CompostUnitOperationsListScreen.show(context),
      ),
      _MccStatItem(
        title: summary.compostProduced.label.isNotEmpty
            ? summary.compostProduced.label
            : 'Compost Produced',
        value:
            '${summary.compostProduced.value} ${summary.compostProduced.unit}',
        icon: Icons.grass_outlined,
        color: Colors.amber[800]!,
        onTap: () => CompostUnitOperationsListScreen.show(context),
      ),
    ];

    return GridView.count(
      crossAxisCount: 2,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 12,
      crossAxisSpacing: 12,
      childAspectRatio: 2.1,
      children: stats.map((s) => _buildCard(context, s)).toList(),
    );
  }

  Widget _buildCard(BuildContext context, _MccStatItem item) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
            ),
            boxShadow: isDark
                ? null
                : [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.03),
                      blurRadius: 8,
                      offset: const Offset(0, 2),
                    ),
                  ],
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: item.color.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(item.icon, color: item.color, size: 20),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      item.value,
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.title,
                      style: TextStyle(
                        fontSize: 10,
                        color:
                            isDark ? Colors.white60 : AppColors.textSecondary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MccStatItem {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final VoidCallback? onTap;

  const _MccStatItem({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.onTap,
  });
}

class FinancialSummaryCard extends StatelessWidget {
  final DashboardSummaryModel summary;

  const FinancialSummaryCard({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.account_balance_wallet_outlined,
                    size: 20,
                    color: isDark ? AppColors.primaryLight : AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Financial Overview',
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.completed.withValues(
                    alpha: isDark ? 0.2 : 0.1,
                  ),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  '${summary.savingsRate.amount}${summary.savingsRate.unit} Saved',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: AppColors.completed,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: _buildFinancialColumn(
                  context,
                  'Net Balance',
                  '${summary.netBalance.currency}${summary.netBalance.amount}',
                  summary.netBalance.label,
                  isDark ? AppColors.primaryLight : AppColors.primary,
                ),
              ),
              Container(
                height: 36,
                width: 1,
                color: isDark ? AppColors.darkCardBorder : Colors.grey[200],
              ),
              Expanded(
                child: _buildFinancialColumn(
                  context,
                  'Income',
                  '${summary.totalIncome.currency}${summary.totalIncome.amount}',
                  summary.totalIncome.label,
                  AppColors.completed,
                ),
              ),
              Container(
                height: 36,
                width: 1,
                color: isDark ? AppColors.darkCardBorder : Colors.grey[200],
              ),
              Expanded(
                child: _buildFinancialColumn(
                  context,
                  'Expense',
                  '${summary.totalExpense.currency}${summary.totalExpense.amount}',
                  summary.totalExpense.label,
                  AppColors.error,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildFinancialColumn(
    BuildContext context,
    String title,
    String amount,
    String subtitle,
    Color color,
  ) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.white70 : AppColors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          amount,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        if (subtitle.isNotEmpty) ...[
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 9,
              color: isDark ? Colors.white38 : AppColors.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ],
    );
  }
}
