import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../domain/entities/area_progress_entity.dart';
import '../bloc/dashboard_bloc.dart';
import '../widgets/clean_process_widgets.dart';

class AreasPage extends StatelessWidget {
  const AreasPage({super.key, required this.areas});

  final List<AreaProgressEntity> areas;

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final state = context.watch<DashboardBloc>().state;
    final activeFilter = state.activeFilter;

    final completed = areas.where((area) => area.isComplete).length;
    final pending = areas.length - completed;
    final displayList =
        state.filteredAreas.isNotEmpty || state.searchQuery.isNotEmpty
        ? state.filteredAreas
        : areas;

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
      children: [
        // Summary Cards
        Row(
          children: [
            Expanded(
              child: SummaryCard(
                label: strings.completed,
                value: '$completed',
                icon: Icons.check_circle_outline,
                color: AppColors.completed,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: SummaryCard(
                label: strings.pending,
                value: '$pending',
                icon: Icons.pending_actions_outlined,
                color: AppColors.pending,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),

        // Search Bar
        Builder(
          builder: (context) {
            final isDark = Theme.of(context).brightness == Brightness.dark;
            return TextField(
              onChanged: (query) {
                context.read<DashboardBloc>().add(
                  FilterAreasEvent(
                    filterType: activeFilter,
                    searchQuery: query,
                  ),
                );
              },
              decoration: InputDecoration(
                hintText: strings.searchArea,
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppColors.textSecondary,
                ),
                filled: true,
                fillColor: isDark ? AppColors.darkSurface : Colors.white,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : const Color(0xFFE5E7EB),
                  ),
                ),
              ),
            );
          },
        ),
        const SizedBox(height: 14),

        // Filter Chips
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            AreaFilterChip(
              label: strings.allWards,
              selected: activeFilter == 'all',
              onSelected: () {
                context.read<DashboardBloc>().add(
                  FilterAreasEvent(
                    filterType: 'all',
                    searchQuery: state.searchQuery,
                  ),
                );
              },
            ),
            AreaFilterChip(
              label: strings.completed,
              selected: activeFilter == 'completed',
              onSelected: () {
                context.read<DashboardBloc>().add(
                  FilterAreasEvent(
                    filterType: 'completed',
                    searchQuery: state.searchQuery,
                  ),
                );
              },
            ),
            AreaFilterChip(
              label: strings.inProgress,
              selected: activeFilter == 'in_progress',
              onSelected: () {
                context.read<DashboardBloc>().add(
                  FilterAreasEvent(
                    filterType: 'in_progress',
                    searchQuery: state.searchQuery,
                  ),
                );
              },
            ),
            AreaFilterChip(
              label: strings.lowKg,
              selected: activeFilter == 'low_kg',
              onSelected: () {
                context.read<DashboardBloc>().add(
                  FilterAreasEvent(
                    filterType: 'low_kg',
                    searchQuery: state.searchQuery,
                  ),
                );
              },
            ),
          ],
        ),
        const SizedBox(height: 18),

        // Section Title
        Text(
          strings.wardProgress,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1F2937),
          ),
        ),
        const SizedBox(height: 10),

        if (displayList.isEmpty)
          Container(
            padding: const EdgeInsets.all(32),
            alignment: Alignment.center,
            child: Text(
              'No areas found matching criteria',
              style: TextStyle(color: Colors.grey[500], fontSize: 14),
            ),
          )
        else
          ...displayList.map((area) => AreaDetailCard(area: area)),
      ],
    );
  }
}
