import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../mcc_operations/presentation/pages/add_mcc_operation_sheet.dart';
import '../../../vermicompost_operations/presentation/pages/add_vermicompost_operation_sheet.dart';
import '../../domain/entities/pit_entity.dart';
import '../bloc/pit_master_bloc.dart';
import 'pit_detail_screen.dart';

class PitMasterListScreen extends StatefulWidget {
  final int? initialMccUnitId;
  final int? initialVermicompostUnitId;
  final bool isVermicompost;

  const PitMasterListScreen({
    super.key,
    this.initialMccUnitId,
    this.initialVermicompostUnitId,
    this.isVermicompost = false,
  });

  static Future<void> show(
    BuildContext context, {
    int? mccUnitId,
    int? vermicompostUnitId,
    bool isVermicompost = false,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PitMasterListScreen(
          initialMccUnitId: mccUnitId,
          initialVermicompostUnitId: vermicompostUnitId,
          isVermicompost: isVermicompost || vermicompostUnitId != null,
        ),
      ),
    );
  }

  @override
  State<PitMasterListScreen> createState() => _PitMasterListScreenState();
}

class _PitMasterListScreenState extends State<PitMasterListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<PitMasterBloc>().add(
          LoadPitsRequested(
            mccUnitId: widget.initialMccUnitId,
            vermicompostUnitId: widget.initialVermicompostUnitId,
            isVermicompost: widget.isVermicompost,
            refresh: true,
          ),
        );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Color _getStatusColor(PitCycleStatusEntity cycle) {
    if (cycle.isHarvestReady) return const Color(0xFF0284C7); // Sky blue
    if (cycle.canFill) return const Color(0xFF16A34A); // Green
    if (cycle.isUntouchable) return const Color(0xFFEA580C); // Orange
    if (cycle.fillCount > 0) return const Color(0xFFD97706); // Amber
    return const Color(0xFF64748B); // Slate
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil =
        context.watch<LanguageBloc>().state.strings.isTamil;

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : const Color(0xFFF8FAFC),
      appBar: AppBar(
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isVermicompost
                  ? (isTamil
                      ? 'மண்புழு உரக் குழி மேலாண்மை (Vermicompost Pit)'
                      : 'Vermicompost Pit (Pit Master)')
                  : (isTamil
                      ? 'குழி மேலாண்மை (Pit Master)'
                      : 'Pit Master & Cycles'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              widget.isVermicompost
                  ? (isTamil
                      ? '45 மண்புழு உர குழிகள் • 45 நாள் சுழற்சி கண்காணிப்பு'
                      : '45 Vermicompost Pits • 45-Day Cycle Tracking')
                  : (isTamil
                      ? '14 உரம் தயாரிப்பு குழிகள் • சுழற்சி & நிரப்பு கண்காணிப்பு'
                      : '14 Composting Pits • Aerobic Cycle Tracking'),
              style: const TextStyle(
                fontSize: 11,
                color: Colors.white70,
              ),
            ),
          ],
        ),
        backgroundColor: widget.isVermicompost
            ? const Color(0xFF047857)
            : AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () {
              context.read<PitMasterBloc>().add(
                    LoadPitsRequested(
                      mccUnitId: widget.initialMccUnitId,
                      vermicompostUnitId: widget.initialVermicompostUnitId,
                      isVermicompost: widget.isVermicompost,
                      refresh: true,
                    ),
                  );
            },
          ),
        ],
      ),
      body: BlocBuilder<PitMasterBloc, PitMasterState>(
        builder: (context, state) {
          return RefreshIndicator(
            onRefresh: () async {
              context.read<PitMasterBloc>().add(
                    LoadPitsRequested(
                      mccUnitId: widget.initialMccUnitId,
                      vermicompostUnitId: widget.initialVermicompostUnitId,
                      isVermicompost: widget.isVermicompost,
                      refresh: true,
                    ),
                  );
              await Future.delayed(const Duration(milliseconds: 600));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 85),
              children: [
                // 1. KPI Stats Summary Banner
                _buildKpiSummary(state, isDark, isTamil),
                const SizedBox(height: 12),

                // 2. Batch Segmented Selector: All | Batch 1 (1-7) | Batch 2 (8-14)
                _buildBatchSelector(context, state, isDark, isTamil),
                const SizedBox(height: 10),

                // 3. Status Filter Chips
                _buildStatusFilters(context, state, isDark, isTamil),
                const SizedBox(height: 10),

                // 4. Search Bar
                _buildSearchBar(context, state, isDark, isTamil),
                const SizedBox(height: 12),

                // 5. Pits List
                if (state.isLoading)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(child: CircularProgressIndicator()),
                  )
                else if (state.filteredPits.isEmpty)
                  _buildEmptyState(isDark, isTamil)
                else
                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: state.filteredPits.length,
                    itemBuilder: (context, index) {
                      final pit = state.filteredPits[index];
                      return _buildPitCard(context, pit, isDark, isTamil);
                    },
                  ),
              ],
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          isTamil ? 'புதிய சுழற்சி / குழி நிரப்பு' : 'Process MCC Stock',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () {
          AddMccOperationSheet.show(
            context,
            initialMccId: widget.initialMccUnitId,
          );
        },
      ),
    );
  }

  Widget _buildKpiSummary(PitMasterState state, bool isDark, bool isTamil) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildKpiItem(
            label: isTamil ? 'மொத்த குழிகள்' : 'Total Pits',
            value: '${state.totalPits}',
            color: const Color(0xFF0F766E),
          ),
          _buildKpiDivider(isDark),
          _buildKpiItem(
            label: isTamil ? 'நிரப்ப தயார்' : 'Ready to Fill',
            value: '${state.readyToFillCount}',
            color: const Color(0xFF16A34A),
            isHighlighted: true,
          ),
          _buildKpiDivider(isDark),
          _buildKpiItem(
            label: isTamil ? 'சிதைவு நிலை' : 'Composting',
            value: '${state.untouchableCount}',
            color: const Color(0xFFEA580C),
          ),
          _buildKpiDivider(isDark),
          _buildKpiItem(
            label: isTamil ? 'அறுவடைக்கு' : 'Harvest Ready',
            value: '${state.harvestReadyCount}',
            color: const Color(0xFF0284C7),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiItem({
    required String label,
    required String value,
    required Color color,
    bool isHighlighted = false,
  }) {
    return Column(
      children: [
        Container(
          padding: isHighlighted
              ? const EdgeInsets.symmetric(horizontal: 8, vertical: 2)
              : EdgeInsets.zero,
          decoration: isHighlighted
              ? BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                )
              : null,
          child: Text(
            value,
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.w500,
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildKpiDivider(bool isDark) {
    return Container(
      width: 1,
      height: 28,
      color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
    );
  }

  Widget _buildBatchSelector(
    BuildContext context,
    PitMasterState state,
    bool isDark,
    bool isTamil,
  ) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          _buildBatchTab(
            title: isTamil ? 'அனைத்து குழிகள்' : 'All Pits (14)',
            isSelected: state.selectedBatch == null,
            onTap: () => context
                .read<PitMasterBloc>()
                .add(const SelectBatchFilterEvent(null)),
            isDark: isDark,
          ),
          _buildBatchTab(
            title: isTamil ? 'தொகுதி 1 (1-7)' : 'Batch 1 (1-7)',
            isSelected: state.selectedBatch == 1,
            onTap: () => context
                .read<PitMasterBloc>()
                .add(const SelectBatchFilterEvent(1)),
            isDark: isDark,
          ),
          _buildBatchTab(
            title: isTamil ? 'தொகுதி 2 (8-14)' : 'Batch 2 (8-14)',
            isSelected: state.selectedBatch == 2,
            onTap: () => context
                .read<PitMasterBloc>()
                .add(const SelectBatchFilterEvent(2)),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildBatchTab({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Expanded(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 8),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColors.primary : Colors.white)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(10),
            boxShadow: isSelected
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 4,
                      offset: const Offset(0, 1),
                    ),
                  ]
                : null,
          ),
          child: Center(
            child: Text(
              title,
              style: TextStyle(
                fontSize: 12,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? (isDark ? Colors.white : AppColors.primary)
                    : Colors.grey[600],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusFilters(
    BuildContext context,
    PitMasterState state,
    bool isDark,
    bool isTamil,
  ) {
    final filters = [
      {'key': 'ALL', 'label': isTamil ? 'அனைத்தும்' : 'All'},
      {'key': 'CAN_FILL', 'label': isTamil ? 'நிரப்ப தயார்' : 'Ready to Fill'},
      {'key': 'FILLING', 'label': isTamil ? 'நிரப்புவதில்' : 'In Cycle (1-3)'},
      {
        'key': 'UNTOUCHABLE',
        'label': isTamil ? 'தீண்டத்தகாதது' : 'Untouchable'
      },
      {
        'key': 'HARVEST_READY',
        'label': isTamil ? 'அறுவடை தயார்' : 'Harvest Ready'
      },
    ];

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: filters.map((f) {
          final isSelected = state.selectedStatusFilter == f['key'];
          return Padding(
            padding: const EdgeInsets.only(right: 6),
            child: FilterChip(
              label: Text(
                f['label']!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : const Color(0xFF334155)),
                ),
              ),
              selected: isSelected,
              selectedColor: const Color(0xFF0F766E),
              backgroundColor:
                  isDark ? AppColors.darkSurface : const Color(0xFFE2E8F0),
              checkmarkColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 2),
              onSelected: (_) {
                context
                    .read<PitMasterBloc>()
                    .add(SelectStatusFilterEvent(f['key']!));
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildSearchBar(
    BuildContext context,
    PitMasterState state,
    bool isDark,
    bool isTamil,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: TextField(
        controller: _searchController,
        style: const TextStyle(fontSize: 13),
        decoration: InputDecoration(
          hintText: isTamil
              ? 'குழி எண் அல்லது நிலை தேடுக...'
              : 'Search Pit #, batch or status...',
          hintStyle: TextStyle(fontSize: 12, color: Colors.grey[400]),
          prefixIcon:
              const Icon(Icons.search_rounded, size: 20, color: Colors.grey),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
                  icon: const Icon(Icons.clear_rounded, size: 18),
                  onPressed: () {
                    _searchController.clear();
                    context
                        .read<PitMasterBloc>()
                        .add(const SearchPitsEvent(''));
                  },
                )
              : null,
          border: InputBorder.none,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
        ),
        onChanged: (val) {
          context.read<PitMasterBloc>().add(SearchPitsEvent(val));
        },
      ),
    );
  }

  Widget _buildPitCard(
    BuildContext context,
    PitEntity pit,
    bool isDark,
    bool isTamil,
  ) {
    final cycle = pit.cycleStatus;
    final statusColor = _getStatusColor(cycle);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: cycle.canFill
              ? const Color(0xFF16A34A).withValues(alpha: 0.5)
              : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
          width: cycle.canFill ? 1.5 : 1.0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => PitDetailScreen.show(context, pit),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top Row: Pit Avatar, Batch, Status badge
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.14),
                      shape: BoxShape.circle,
                      border: Border.all(color: statusColor, width: 1.8),
                    ),
                    child: Center(
                      child: Text(
                        'P${pit.pitNumber}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              isTamil
                                  ? 'குழி ${pit.pitNumber}'
                                  : 'Pit #${pit.pitNumber}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF0F766E)
                                    .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(6),
                              ),
                              child: Text(
                                'Batch ${cycle.batch}',
                                style: const TextStyle(
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F766E),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(
                          pit.mccUnit?.name.isNotEmpty == true
                              ? pit.mccUnit!.name
                              : 'MCC Unit #${pit.mccUnitId}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  // Status Badge
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                      border:
                          Border.all(color: statusColor.withValues(alpha: 0.3)),
                    ),
                    child: Text(
                      cycle.statusLabel,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Middle: Fill Progress (Fills 1 of 3) & Accumulated Weight
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                decoration: BoxDecoration(
                  color: isDark
                      ? Colors.white.withValues(alpha: 0.04)
                      : const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  children: [
                    // Visual 3-Dot Fills
                    Row(
                      children: List.generate(cycle.maxFills, (i) {
                        final fillNum = i + 1;
                        final isFilled = fillNum <= cycle.fillCount;
                        return Container(
                          width: 14,
                          height: 14,
                          margin: const EdgeInsets.only(right: 4),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: isFilled
                                ? const Color(0xFF16A34A)
                                : Colors.grey[300],
                            border: Border.all(
                              color: isFilled
                                  ? const Color(0xFF16A34A)
                                  : Colors.grey[400]!,
                              width: 1.5,
                            ),
                          ),
                          child: isFilled
                              ? const Center(
                                  child: Icon(
                                    Icons.check,
                                    size: 9,
                                    color: Colors.white,
                                  ),
                                )
                              : null,
                        );
                      }),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${cycle.fillCount}/${cycle.maxFills} Fills',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${cycle.totalWeight.toStringAsFixed(1)} kg',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),

              // Advisory Reason Message
              if (cycle.reason != null && cycle.reason!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      cycle.canFill
                          ? Icons.info_outline_rounded
                          : Icons.lock_clock_rounded,
                      size: 14,
                      color: cycle.canFill
                          ? const Color(0xFF16A34A)
                          : Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        cycle.reason!,
                        style: TextStyle(
                          fontSize: 11,
                          color: cycle.canFill
                              ? const Color(0xFF166534)
                              : Colors.grey[600],
                          fontStyle: FontStyle.italic,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 10),

              // Bottom Actions: View Analysis & "+ Fill Pit (Process Stock)"
              Row(
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.analytics_outlined, size: 16),
                    label: Text(
                      isTamil ? 'விவரங்கள்' : 'Details',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 6,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    onPressed: () => PitDetailScreen.show(context, pit),
                  ),
                  const Spacer(),
                  if (cycle.canFill)
                    ElevatedButton.icon(
                      icon: const Icon(Icons.add_circle_outline, size: 16),
                      label: Text(
                        isTamil
                            ? 'குழி நிரப்பு (Process Stock)'
                            : 'Fill Pit (Stock)',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF16A34A),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 7,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () {
                        if (widget.isVermicompost) {
                          AddVermicompostOperationSheet.show(
                            context,
                            initialPitNumber: pit.pitNumber,
                            initialVermicompostUnitId: pit.mccUnitId,
                          );
                        } else {
                          AddMccOperationSheet.show(
                            context,
                            initialPitNumber: pit.pitNumber,
                            initialMccId: pit.mccUnitId,
                          );
                        }
                      },
                    )
                  else
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0F766E),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 7,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: () => PitDetailScreen.show(context, pit),
                      child: Text(
                        isTamil ? 'சுழற்சி விவரம்' : 'View Cycle',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isDark, bool isTamil) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.grid_view_rounded,
            size: 54,
            color: Colors.grey.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 12),
          Text(
            isTamil
                ? 'பொருத்தமான குழிகள் எதுவும் கிடைக்கவில்லை'
                : 'No pits match the selected filter',
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            isTamil
                ? 'வேறு தொகுதி அல்லது வடிகட்டியைத் தேர்ந்தெடுக்கவும்'
                : 'Try selecting another batch or clearing filters',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white54 : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }
}
