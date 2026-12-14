import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/widgets/inspection_status_selector.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/dumpsite_inspection_entity.dart';
import '../bloc/dumpsite_bloc.dart';
import '../bloc/dumpsite_event.dart';
import '../bloc/dumpsite_state.dart';
import 'add_dumpsite_inspection_sheet.dart';

class DumpsiteInspectionsListScreen extends StatefulWidget {
  const DumpsiteInspectionsListScreen({super.key});

  @override
  State<DumpsiteInspectionsListScreen> createState() =>
      _DumpsiteInspectionsListScreenState();
}

class _DumpsiteInspectionsListScreenState
    extends State<DumpsiteInspectionsListScreen> {
  @override
  void initState() {
    super.initState();
    context
        .read<DumpsiteBloc>()
        .add(const LoadDumpsiteInspectionsRequested(refresh: true));
  }

  Color _statusColor(String status) {
    final cfg = ConfigBloc.findInspectionStatus(status);
    return badgeColorFromConfig(cfg?.badgeColor, status);
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          tooltip: isTamil ? 'பின்னே' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTamil
              ? 'குப்பை கொட்டும் இட ஆய்வுகள்'
              : 'Dump Site Inspections',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () {
              context
                  .read<DumpsiteBloc>()
                  .add(const LoadDumpsiteInspectionsRequested(refresh: true));
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0284C7),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_task_rounded),
        label: Text(
          isTamil ? 'புதிய ஆய்வு' : 'Add Inspection',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () => AddDumpsiteInspectionSheet.show(context),
      ),
      body: BlocBuilder<DumpsiteBloc, DumpsiteState>(
        builder: (context, state) {
          if (state.isLoadingInspections && state.inspections.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }

          if (state.inspections.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.fact_check_outlined,
                    size: 56,
                    color: Colors.grey.shade400,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    isTamil
                        ? 'ஆய்வு பதிவுகள் எதுவும் இல்லை'
                        : 'No dumpsite inspections recorded yet',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async {
              context
                  .read<DumpsiteBloc>()
                  .add(const LoadDumpsiteInspectionsRequested(refresh: true));
            },
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(14, 14, 14, 90),
              itemCount: state.inspections.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final item = state.inspections[index];
                return _buildInspectionCard(item, isDark, isTamil);
              },
            ),
          );
        },
      ),
    );
  }

  Widget _buildInspectionCard(
    DumpsiteInspectionEntity item,
    bool isDark,
    bool isTamil,
  ) {
    final badgeColor = _statusColor(item.inspectionStatus);
    final siteTitle = item.dumpsiteDisplayName ??
        ((item.dumpsiteCode != null && item.dumpsiteCode!.isNotEmpty)
            ? '${item.dumpsiteCode} - ${item.dumpsiteName ?? ''}'
            : (item.dumpsiteName ?? 'Dumpsite #${item.dumpsiteId}'));
    final c = item.cleaningDetails;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  siteTitle,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: badgeColor.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  item.statusLabel ?? item.inspectionStatus.toUpperCase(),
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                tooltip: 'Edit',
                onPressed: () =>
                    AddDumpsiteInspectionSheet.show(context, item: item),
              ),
            ],
          ),
          if (item.panchayatName != null || item.blockName != null) ...[
            const SizedBox(height: 4),
            Text(
              [
                if (item.habitationName != null &&
                    item.habitationName!.isNotEmpty)
                  item.habitationName!,
                if (item.panchayatName != null &&
                    item.panchayatName!.isNotEmpty)
                  item.panchayatName!,
                if (item.blockName != null && item.blockName!.isNotEmpty)
                  item.blockName!,
              ].join(' • '),
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.grey.shade600,
              ),
            ),
          ],
          const SizedBox(height: 8),
          Row(
            children: [
              Icon(Icons.calendar_today_outlined,
                  size: 14, color: Colors.grey.shade600),
              const SizedBox(width: 4),
              Text(
                item.inspectionDateDisplay ?? item.inspectionDate ?? '-',
                style: const TextStyle(fontSize: 12),
              ),
              const SizedBox(width: 14),
              if (item.officerName != null && item.officerName!.isNotEmpty) ...[
                Icon(Icons.person_outline,
                    size: 14, color: Colors.grey.shade600),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    item.officerName!,
                    style: const TextStyle(fontSize: 12),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ],
          ),
          if (c != null) ...[
            const SizedBox(height: 10),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF0F9FF),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.blue.shade100,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTamil ? 'தூய்மை பணி விவரம்' : 'Cleaning Details',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0284C7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    [
                      if (c.cleaningDate != null) 'Date: ${c.cleaningDate}',
                      if (c.cleanedBy != null) 'By: ${c.cleanedBy}',
                      if (c.volumeTons != null)
                        'Vol: ${c.volumeTons!.toStringAsFixed(2)} Tons',
                      if (c.totalWeightKg != null) 'Wt: ${c.totalWeightKg} kg',
                    ].join(' | '),
                    style: const TextStyle(fontSize: 11),
                  ),
                ],
              ),
            ),
          ],
          if (item.remarks != null && item.remarks!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.remarks!,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.grey.shade700,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          if (item.photoUrl != null && item.photoUrl!.isNotEmpty) ...[
            const SizedBox(height: 10),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: Image.network(
                item.photoUrl!,
                height: 110,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
