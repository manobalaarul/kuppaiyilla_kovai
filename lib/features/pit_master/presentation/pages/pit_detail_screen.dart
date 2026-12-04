import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../mcc_operations/presentation/pages/add_mcc_operation_sheet.dart';
import '../../domain/entities/pit_entity.dart';
import '../bloc/pit_master_bloc.dart';

class PitDetailScreen extends StatefulWidget {
  final PitEntity initialPit;
  final bool isVermicompost;

  const PitDetailScreen({
    super.key,
    required this.initialPit,
    this.isVermicompost = false,
  });

  static Future<void> show(
    BuildContext context,
    PitEntity pit, {
    bool isVermicompost = false,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PitDetailScreen(
          initialPit: pit,
          isVermicompost: isVermicompost || pit.isVermicompost,
        ),
      ),
    );
  }

  @override
  State<PitDetailScreen> createState() => _PitDetailScreenState();
}

class _PitDetailScreenState extends State<PitDetailScreen> {
  @override
  void initState() {
    super.initState();
    context.read<PitMasterBloc>().add(
          LoadPitDetailRequested(
            widget.initialPit.id,
            isVermicompost:
                widget.isVermicompost || widget.initialPit.isVermicompost,
          ),
        );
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
        title: Text(
          isTamil
              ? 'குழி ${widget.initialPit.pitNumber} விவரங்கள்'
              : 'Pit ${widget.initialPit.pitNumber} Analysis & Details',
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        backgroundColor: AppColors.primary,
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () {
              context
                  .read<PitMasterBloc>()
                  .add(LoadPitDetailRequested(widget.initialPit.id));
            },
          ),
        ],
      ),
      body: BlocBuilder<PitMasterBloc, PitMasterState>(
        builder: (context, state) {
          final pit = state.selectedPitDetail ?? widget.initialPit;
          final cycle = pit.cycleStatus;

          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<PitMasterBloc>()
                  .add(LoadPitDetailRequested(widget.initialPit.id));
              await Future.delayed(const Duration(milliseconds: 600));
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
              children: [
                // 1. Hero Summary Card
                _buildHeroCard(pit, cycle, isDark, isTamil),
                const SizedBox(height: 16),

                // 2. Sequential & Fill Status Warning / Advisory
                if (cycle.reason != null && cycle.reason!.isNotEmpty)
                  _buildAdvisoryCard(cycle.reason!, cycle.canFill, isDark),

                // 3. 42-Day Composting Cycle Timeline
                _buildCycleTimelineCard(cycle, isDark, isTamil),
                const SizedBox(height: 16),

                // 4. Fill Iterations Progress (3 Fills)
                _buildFillsTrackerCard(cycle, isDark, isTamil),
                const SizedBox(height: 16),

                // 5. Fill Operations Log (from API)
                _buildFillOperationsSection(pit, isDark, isTamil),
                const SizedBox(height: 16),

                // 6. Harvest & Compost Output Status
                _buildHarvestStatusCard(pit, cycle, isDark, isTamil),
              ],
            ),
          );
        },
      ),
      bottomSheet: _buildBottomActionBar(context, isDark, isTamil),
    );
  }

  Widget _buildHeroCard(
    PitEntity pit,
    PitCycleStatusEntity cycle,
    bool isDark,
    bool isTamil,
  ) {
    final statusColor = _getStatusColor(cycle);

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 54,
                height: 54,
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: statusColor, width: 2),
                ),
                child: Center(
                  child: Text(
                    'P${pit.pitNumber}',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Text(
                          isTamil
                              ? 'குழி எண்: ${pit.pitNumber}'
                              : 'Pit #${pit.pitNumber}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF0F766E).withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            'Batch ${cycle.batch}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F766E),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pit.mccUnit?.name.isNotEmpty == true
                          ? pit.mccUnit!.name
                          : 'MCC Unit #${pit.mccUnitId}',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.white70 : const Color(0xFF475569),
                        fontWeight: FontWeight.w500,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (pit.mccUnit?.panchayatName.isNotEmpty == true)
                      Text(
                        '${pit.mccUnit!.panchayatName}, ${pit.mccUnit!.blockName}',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white54 : const Color(0xFF64748B),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          const Divider(height: 1),
          const SizedBox(height: 14),
          // Status Pill & Live Metrics
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      cycle.canFill
                          ? Icons.check_circle_rounded
                          : (cycle.isUntouchable
                              ? Icons.lock_clock_rounded
                              : Icons.hourglass_top_rounded),
                      size: 14,
                      color: statusColor,
                    ),
                    const SizedBox(width: 6),
                    Text(
                      cycle.statusLabel,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '${cycle.totalWeight.toStringAsFixed(1)} kg',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: statusColor,
                    ),
                  ),
                  Text(
                    isTamil ? 'மொத்த எடை' : 'Cycle Weight',
                    style: TextStyle(
                      fontSize: 10,
                      color: isDark ? Colors.white54 : const Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildAdvisoryCard(String reason, bool canFill, bool isDark) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: canFill
            ? const Color(0xFFF0FDF4)
            : const Color(0xFFFFFBEB),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: canFill
              ? const Color(0xFF86EFAC)
              : const Color(0xFFFDE68A),
        ),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            canFill ? Icons.info_outline_rounded : Icons.lock_rounded,
            color: canFill
                ? const Color(0xFF16A34A)
                : const Color(0xFFD97706),
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              reason,
              style: TextStyle(
                fontSize: 12,
                color: canFill
                    ? const Color(0xFF166534)
                    : const Color(0xFF92400E),
                height: 1.35,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCycleTimelineCard(
    PitCycleStatusEntity cycle,
    bool isDark,
    bool isTamil,
  ) {
    final progress =
        (cycle.cycleDay / (cycle.totalCycleDays > 0 ? cycle.totalCycleDays : 42))
            .clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.calendar_month_rounded,
                size: 20,
                color: Color(0xFF0F766E),
              ),
              const SizedBox(width: 8),
              Text(
                isTamil
                  ? '42 நாள் உரம் சிதைவு சுழற்சி'
                  : '42-Day Aerobic Composting Cycle',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Progress Bar
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil
                    ? 'சுழற்சி நாள்: ${cycle.cycleDay} / ${cycle.totalCycleDays}'
                    : 'Cycle Day: ${cycle.cycleDay} of ${cycle.totalCycleDays}',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
              Text(
                '${(progress * 100).toInt()}% Done',
                style: const TextStyle(
                  color: Color(0xFF0F766E),
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor:
                  isDark ? Colors.white10 : const Color(0xFFE2E8F0),
              valueColor: const AlwaysStoppedAnimation<Color>(Color(0xFF0F766E)),
            ),
          ),
          const SizedBox(height: 16),

          // Timeline Key Dates
          _buildTimelineDateRow(
            icon: Icons.play_circle_outline_rounded,
            label: isTamil ? 'சுழற்சி துவக்கம்' : 'Cycle Start Date',
            date: cycle.cycleStartDate ?? '-',
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _buildTimelineDateRow(
            icon: Icons.history_rounded,
            label: isTamil ? 'கடைசி நிரப்பு நாள்' : 'Last Fill Date',
            date: cycle.lastFillDate ?? '-',
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _buildTimelineDateRow(
            icon: Icons.event_available_rounded,
            label: isTamil ? 'அடுத்த அனுமதிக்கப்பட்ட நாள்' : 'Next Allowed Date',
            date: cycle.nextAllowedDate ?? '-',
            highlight: cycle.canFill,
            isDark: isDark,
          ),
          const SizedBox(height: 8),
          _buildTimelineDateRow(
            icon: Icons.lock_clock_rounded,
            label: isTamil ? 'தீண்டத்தகாத காலம் வரை' : 'Untouchable Until',
            date: cycle.untouchableUntil ?? '-',
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildTimelineDateRow({
    required IconData icon,
    required String label,
    required String date,
    bool highlight = false,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(
          icon,
          size: 16,
          color: highlight ? const Color(0xFF16A34A) : Colors.grey[500],
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white70 : const Color(0xFF64748B),
          ),
        ),
        const Spacer(),
        Text(
          date,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: highlight
                ? const Color(0xFF16A34A)
                : (isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
        ),
      ],
    );
  }

  Widget _buildFillsTrackerCard(
    PitCycleStatusEntity cycle,
    bool isDark,
    bool isTamil,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil
                    ? 'நிரப்பு சுற்றுகள் (${cycle.fillCount} / ${cycle.maxFills})'
                    : 'Fill Progress (${cycle.fillCount} of ${cycle.maxFills} Fills)',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  'Max ${cycle.maxFills} Fills',
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F766E),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 3 Fill Iterations Indicator
          Row(
            children: List.generate(cycle.maxFills, (index) {
              final fillNum = index + 1;
              final isDone = fillNum <= cycle.fillCount;
              final isNext = fillNum == cycle.fillCount + 1 && cycle.canFill;

              PitFillInfoEntity? fillInfo;
              try {
                fillInfo = cycle.fills.firstWhere((f) => f.fillNumber == fillNum);
              } catch (_) {}

              return Expanded(
                child: Container(
                  margin: EdgeInsets.only(right: index < cycle.maxFills - 1 ? 8 : 0),
                  padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
                  decoration: BoxDecoration(
                    color: isDone
                        ? const Color(0xFF16A34A).withValues(alpha: 0.12)
                        : (isNext
                            ? const Color(0xFF0F766E).withValues(alpha: 0.12)
                            : (isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : const Color(0xFFF1F5F9))),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isDone
                          ? const Color(0xFF16A34A)
                          : (isNext
                              ? const Color(0xFF0F766E)
                              : Colors.transparent),
                      width: isNext ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    children: [
                      Icon(
                        isDone
                            ? Icons.check_circle_rounded
                            : (isNext
                                ? Icons.add_circle_outline_rounded
                                : Icons.radio_button_unchecked_rounded),
                        size: 20,
                        color: isDone
                            ? const Color(0xFF16A34A)
                            : (isNext ? const Color(0xFF0F766E) : Colors.grey),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Fill $fillNum',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: isDone
                              ? const Color(0xFF16A34A)
                              : (isNext
                                  ? const Color(0xFF0F766E)
                                  : (isDark ? Colors.white70 : Colors.black87)),
                        ),
                      ),
                      if (fillInfo != null) ...[
                        const SizedBox(height: 2),
                        Text(
                          '${fillInfo.weight.toStringAsFixed(1)} kg',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          fillInfo.date,
                          style: TextStyle(
                            fontSize: 9,
                            color: isDark ? Colors.white54 : Colors.grey[600],
                          ),
                        ),
                      ] else ...[
                        const SizedBox(height: 2),
                        Text(
                          isNext ? 'Ready' : 'Pending',
                          style: TextStyle(
                            fontSize: 10,
                            color: isNext
                                ? const Color(0xFF0F766E)
                                : Colors.grey[500],
                            fontWeight: isNext
                                ? FontWeight.bold
                                : FontWeight.normal,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildFillOperationsSection(
    PitEntity pit,
    bool isDark,
    bool isTamil,
  ) {
    final operations = pit.fillOperations;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.assignment_turned_in_rounded,
                size: 20,
                color: Color(0xFF0F766E),
              ),
              const SizedBox(width: 8),
              Text(
                isTamil
                    ? 'நிரப்பு செயல்பாட்டுப் பதிவுகள் (${operations.length})'
                    : 'Fill Operations History (${operations.length})',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          if (operations.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Center(
                child: Text(
                  isTamil
                      ? 'நிரப்பு பதிவுகள் எதுவும் இல்லை'
                      : 'No fill operations recorded yet for this pit.',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white54 : const Color(0xFF64748B),
                  ),
                ),
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: operations.length,
              separatorBuilder: (_, __) => const Divider(height: 18),
              itemBuilder: (context, index) {
                final op = operations[index];
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          op.machineDateDisplay.isNotEmpty
                              ? op.machineDateDisplay
                              : op.machineDate,
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF16A34A).withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            '+${op.pitWeightEntry.toStringAsFixed(1)} kg',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        Text(
                          'Shed Wt: ${op.shedWeight.toStringAsFixed(1)} kg | Total: ${op.totalWeight.toStringAsFixed(1)} kg',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white54 : const Color(0xFF64748B),
                          ),
                        ),
                        if (op.createdBy != null && op.createdBy!.isNotEmpty) ...[
                          const Spacer(),
                          Text(
                            'By: ${op.createdBy}',
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w500,
                              color: isDark ? Colors.white70 : Colors.black54,
                            ),
                          ),
                        ],
                      ],
                    ),
                    if (op.remarks != null && op.remarks!.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Remarks: ${op.remarks}',
                        style: TextStyle(
                          fontSize: 11,
                          fontStyle: FontStyle.italic,
                          color: isDark ? Colors.white54 : Colors.grey[700],
                        ),
                      ),
                    ],
                  ],
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildHarvestStatusCard(
    PitEntity pit,
    PitCycleStatusEntity cycle,
    bool isDark,
    bool isTamil,
  ) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.compost_rounded,
                size: 20,
                color: Color(0xFF0F766E),
              ),
              const SizedBox(width: 8),
              Text(
                isTamil
                    ? 'உரம் அறுவடை & உற்பத்தி நிலை'
                    : 'Compost Harvest & Stock Status',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil ? 'அறுவடைக்கு தயாரா' : 'Ready for Harvest:',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: cycle.isHarvestReady
                      ? const Color(0xFF0284C7).withValues(alpha: 0.15)
                      : Colors.grey.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  cycle.isHarvestReady
                      ? (isTamil ? 'ஆம் - தயார்' : 'Yes - Harvest Ready')
                      : (isTamil ? 'சுழற்சியில் உள்ளது' : 'In Cycle (Not Ready)'),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: cycle.isHarvestReady
                        ? const Color(0xFF0284C7)
                        : Colors.grey[600],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil ? 'எடுக்கப்பட்ட கழிவு' : 'Waste Taken (kg):',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : const Color(0xFF64748B),
                ),
              ),
              Text(
                '${cycle.wasteTakenKg.toStringAsFixed(1)} kg',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomActionBar(
    BuildContext context,
    bool isDark,
    bool isTamil,
  ) {
    final state = context.watch<PitMasterBloc>().state;
    final pit = state.selectedPitDetail ?? widget.initialPit;
    final canFill = pit.cycleStatus.canFill;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                icon: const Icon(Icons.add_circle_outline_rounded, size: 20),
                label: Text(
                  isTamil
                      ? (canFill ? 'குழி நிரப்பு (Process Stock)' : 'குழி நிரப்பு')
                      : (canFill
                          ? 'Fill Pit #${pit.pitNumber} (Process Stock)'
                          : 'Fill Pit #${pit.pitNumber}'),
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: canFill
                      ? const Color(0xFF16A34A)
                      : const Color(0xFF0F766E),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: () {
                  AddMccOperationSheet.show(
                    context,
                    initialPitNumber: pit.pitNumber,
                    initialMccId: pit.mccUnitId,
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
