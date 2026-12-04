import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../domain/entities/compost_operation_entity.dart';
import '../bloc/compost_operations_bloc.dart';
import 'add_compost_unit_inspection_screen.dart';
import 'compost_unit_inspections_list_screen.dart';
import 'edit_compost_operation_screen.dart';

class CompostUnitOperationsListScreen extends StatefulWidget {
  final bool isEmbedded;

  const CompostUnitOperationsListScreen({super.key, this.isEmbedded = false});

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<CompostOperationsBloc>(),
          child: const CompostUnitOperationsListScreen(),
        ),
      ),
    );
  }

  @override
  State<CompostUnitOperationsListScreen> createState() =>
      _CompostUnitOperationsListScreenState();
}

class _CompostUnitOperationsListScreenState
    extends State<CompostUnitOperationsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context.read<CompostOperationsBloc>().add(
      const LoadCompostOperationsRequested(),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged(String val) {
    context.read<CompostOperationsBloc>().add(
      FilterCompostOperationsEvent(
        query: val,
        statusFilter: context.read<CompostOperationsBloc>().state.statusFilter,
      ),
    );
  }

  void _onStatusFilterSelected(String status) {
    context.read<CompostOperationsBloc>().add(
      FilterCompostOperationsEvent(
        query: _searchController.text,
        statusFilter: status,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = isTamil ? 'ta' : 'en';

    return BlocConsumer<CompostOperationsBloc, CompostOperationsState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        } else if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
            ),
          );
        }
      },
      builder: (context, state) {
        final content = Column(
          children: [
            // Header stats
            _buildStatsHeader(context, state, isTamil, isDark),

            // Search & Status Filter
            _buildSearchAndFilters(context, state, isTamil, isDark),

            // List of operations
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<CompostOperationsBloc>().add(
                    const LoadCompostOperationsRequested(refresh: true),
                  );
                },
                child: state.isLoading && state.allItems.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : state.filteredItems.isEmpty
                    ? _buildEmptyState(isTamil, isDark)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                        itemCount: state.filteredItems.length,
                        separatorBuilder: (_, __) => const SizedBox(height: 12),
                        itemBuilder: (ctx, idx) {
                          final item = state.filteredItems[idx];
                          return _buildOperationCard(
                            context,
                            item: item,
                            index: idx + 1,
                            lang: lang,
                            isTamil: isTamil,
                            isDark: isDark,
                          );
                        },
                      ),
              ),
            ),
          ],
        );

        if (widget.isEmbedded) {
          return content;
        }

        return Scaffold(
          backgroundColor: isDark
              ? AppColors.darkBackground
              : const Color(0xFFF4F6F9),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTamil ? 'உர அலகு செயல்பாடுகள்' : 'Compost Unit Operations',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                Text(
                  isTamil
                      ? 'உர மேலாண்மை மற்றும் செயலாக்கம்'
                      : 'Compost Pit Operations & Waste Processing',
                  style: const TextStyle(fontSize: 12, color: Colors.white70),
                ),
              ],
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const CompostUnitInspectionsListScreen(),
                    ),
                  );
                },
                icon: const Icon(
                  Icons.assignment_turned_in_outlined,
                  size: 16,
                  color: Colors.white,
                ),
                label: Text(
                  isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: TextButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.18),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
          body: content,
        );
      },
    );
  }

  Widget _buildStatsHeader(
    BuildContext context,
    CompostOperationsState state,
    bool isTamil,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(
        color: AppColors.primary,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.08),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildStatItem(
              label: isTamil ? 'மொத்த பதிவுகள்' : 'Total Entries',
              value: '${state.allItems.length}',
              icon: Icons.assignment_outlined,
            ),
          ),
          Container(height: 32, width: 1, color: Colors.white24),
          Expanded(
            child: _buildStatItem(
              label: isTamil ? 'மொத்த எடை' : 'Total Weight',
              value: '${state.totalWeight.toStringAsFixed(1)} kg',
              icon: Icons.scale_outlined,
            ),
          ),
          Container(height: 32, width: 1, color: Colors.white24),
          Expanded(
            child: _buildStatItem(
              label: isTamil ? 'உறுதி செய்யப்பட்டது' : 'Confirmed (C)',
              value: '${state.confirmedCount}',
              icon: Icons.check_circle_outline,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 14, color: Colors.white70),
            const SizedBox(width: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.white70),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildSearchAndFilters(
    BuildContext context,
    CompostOperationsState state,
    bool isTamil,
    bool isDark,
  ) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      color: isDark ? AppColors.darkSurface : Colors.white,
      child: Column(
        children: [
          TextField(
            controller: _searchController,
            onChanged: _onSearchChanged,
            decoration: InputDecoration(
              hintText: isTamil
                  ? 'ஊராட்சி, வட்டம், உர அலகு கொண்டு தேடுக...'
                  : 'Search by Panchayat, Block, Unit, Date...',
              hintStyle: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white38 : Colors.grey[400],
              ),
              prefixIcon: Icon(
                Icons.search_rounded,
                size: 20,
                color: AppColors.primary,
              ),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 18),
                      onPressed: () {
                        _searchController.clear();
                        _onSearchChanged('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 10,
              ),
              filled: true,
              fillColor: isDark
                  ? AppColors.darkBackground
                  : const Color(0xFFF9FAFB),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFE5E7EB),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFE5E7EB),
                ),
              ),
            ),
          ),
          const SizedBox(height: 10),
          Builder(
            builder: (context) {
              final hasOpen = state.allItems.any(
                (e) =>
                    !e.isOperationalStatusClosed &&
                    (e.status.trim().toLowerCase() == 'open' ||
                        e.operationalStatusCode?.trim().toLowerCase() ==
                            'open'),
              );
              final hasClosed = state.allItems.any(
                (e) => e.isOperationalStatusClosed,
              );
              final otherStatuses = <String>{};
              for (final e in state.allItems) {
                final st = e.status.trim();
                final lower = st.toLowerCase();
                if (st.isNotEmpty &&
                    !e.isOperationalStatusClosed &&
                    lower != 'open' &&
                    lower != 'close' &&
                    lower != 'closed' &&
                    st.toUpperCase() != 'C' &&
                    st.toUpperCase() != 'Y' &&
                    st.toUpperCase() != 'N') {
                  otherStatuses.add(st);
                }
              }

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildFilterChip(
                      label: isTamil ? 'அனைத்தும்' : 'All',
                      isSelected: state.statusFilter == 'ALL',
                      onTap: () => _onStatusFilterSelected('ALL'),
                      isDark: isDark,
                    ),
                    if (hasOpen) ...[
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: isTamil ? 'திறந்தது (Open)' : 'Open',
                        isSelected: state.statusFilter.toLowerCase() == 'open',
                        color: const Color(0xFF10B981),
                        onTap: () => _onStatusFilterSelected('open'),
                        isDark: isDark,
                      ),
                    ],
                    if (hasClosed) ...[
                      const SizedBox(width: 8),
                      _buildFilterChip(
                        label: isTamil ? 'மூடப்பட்டது (Close)' : 'Closed',
                        isSelected: state.statusFilter.toLowerCase() == 'close',
                        color: const Color(0xFFDC2626),
                        onTap: () => _onStatusFilterSelected('close'),
                        isDark: isDark,
                      ),
                    ],
                    ...otherStatuses.map(
                      (st) => Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: _buildFilterChip(
                          label: st,
                          isSelected:
                              state.statusFilter.toLowerCase() ==
                              st.toLowerCase(),
                          color: AppColors.primary,
                          onTap: () => _onStatusFilterSelected(st),
                          isDark: isDark,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip({
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
    Color? color,
  }) {
    final chipColor = color ?? AppColors.primary;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? chipColor
              : (isDark ? Colors.white10 : const Color(0xFFF3F4F6)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected
                ? chipColor
                : (isDark ? Colors.white24 : Colors.grey[300]!),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            color: isSelected
                ? Colors.white
                : (isDark ? Colors.white70 : const Color(0xFF4B5563)),
          ),
        ),
      ),
    );
  }

  Widget _buildOperationCard(
    BuildContext context, {
    required CompostOperationEntity item,
    required int index,
    required String lang,
    required bool isTamil,
    required bool isDark,
  }) {
    final isConfirmed = item.isConfirmed;

    return InkWell(
      onTap: () {
        // Tapping opens the form (read-only if confirmed, closed, or locked)
        EditCompostOperationScreen.show(
          context,
          operation: item,
          isReadOnly: isConfirmed || !item.canEdit || item.isOperationalStatusClosed,
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
              blurRadius: 8,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar: S.No, Compost Unit Name, Status Badge
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: isDark
                    ? AppColors.darkSurface
                    : AppColors.primary.withValues(alpha: 0.06),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(13),
                ),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: AppColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '#$index',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      item.compostUnitName,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: AppColors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Status Badge (Operational Status: Open / Close / C / Y / N)
                  _buildStatusBadge(item, isTamil),
                ],
              ),
            ),

            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Location hierarchy
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 15,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '${item.getPanchayatName(lang)}, ${item.getBlockName(lang)}, ${item.getDistrictName(lang)}',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF374151),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Weights & Date Row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.operationDate.isNotEmpty
                                ? item.operationDate.split('T').first
                                : 'N/A',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.white60 : Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primary.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${item.totalWeightKg} kg',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                    ],
                  ),

                  // Photos thumbnail previews (if any)
                  if (item.photos.isNotEmpty) ...[
                    const SizedBox(height: 10),
                    SizedBox(
                      height: 48,
                      child: ListView.separated(
                        scrollDirection: Axis.horizontal,
                        itemCount: item.photos.length,
                        separatorBuilder: (_, __) => const SizedBox(width: 6),
                        itemBuilder: (ctx, pIdx) {
                          return ClipRRect(
                            borderRadius: BorderRadius.circular(6),
                            child: Image.network(
                              item.photos[pIdx],
                              width: 48,
                              height: 48,
                              fit: BoxFit.cover,
                              loadingBuilder: (_, child, progress) {
                                if (progress == null) return child;
                                return Container(
                                  width: 48,
                                  height: 48,
                                  color: Colors.grey[200],
                                  alignment: Alignment.center,
                                  child: const SizedBox(
                                    width: 14,
                                    height: 14,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  ),
                                );
                              },
                              errorBuilder: (_, __, ___) => Container(
                                width: 48,
                                height: 48,
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image, size: 16),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],

                  const SizedBox(height: 10),
                  const Divider(height: 1),
                  const SizedBox(height: 6),

                  // Actions row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Add Inspection Button
                      IconButton(
                        icon: const Icon(
                          Icons.fact_check_outlined,
                          size: 18,
                          color: Color(0xFF0F766E), // Spruce Teal
                        ),
                        tooltip: isTamil ? 'ஆய்வு சேர்க்க' : 'Add Inspection',
                        onPressed: () {
                          AddCompostUnitInspectionScreen.show(
                            context,
                            operationId: item.id,
                            operation: item,
                          );
                        },
                      ),
                      const SizedBox(width: 4),

                      // View Button (Eye)
                      IconButton(
                        icon: Icon(
                          Icons.visibility_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                        tooltip: 'View Details',
                        onPressed: () {
                          EditCompostOperationScreen.show(
                            context,
                            operation: item,
                            isReadOnly: true,
                          );
                        },
                      ),

                      // Edit Button (Pencil): ONLY SHOWN WHEN OPERATIONAL STATUS IS NOT CLOSE & CAN EDIT
                      if (item.canEdit && !item.isOperationalStatusClosed) ...[
                        const SizedBox(width: 4),
                        IconButton(
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: Color(0xFFD97706), // Amber
                          ),
                          tooltip: 'Edit Operation',
                          onPressed: () {
                            EditCompostOperationScreen.show(
                              context,
                              operation: item,
                              isReadOnly: false,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatusBadge(CompostOperationEntity item, bool isTamil) {
    final s = item.status.trim().toLowerCase();
    final isClose = item.isOperationalStatusClosed;
    final isOpen =
        s == 'open' || (item.operationalStatusCode?.trim().toLowerCase() == 'open');

    String label;
    Color color;

    if (isClose) {
      label = isTamil ? 'மூடப்பட்டது (Close)' : 'Closed';
      color = const Color(0xFFDC2626); // Red
    } else if (isOpen) {
      label = isTamil ? 'திறந்தது (Open)' : 'Open';
      color = const Color(0xFF10B981); // Green
    } else {
      label = (item.operationalStatusName?.trim().isNotEmpty ?? false)
          ? item.operationalStatusName!.trim()
          : (item.status.trim().isNotEmpty ? item.status.trim() : 'Open');
      color = const Color(0xFF4B5563);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: const TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isTamil, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.recycling_outlined,
              size: 56,
              color: isDark ? Colors.white24 : Colors.grey[300],
            ),
            const SizedBox(height: 12),
            Text(
              isTamil
                  ? 'உர அலகு செயல்பாடுகள் எதுவும் இல்லை'
                  : 'No compost unit operations found',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white60 : Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () {
                context.read<CompostOperationsBloc>().add(
                  const LoadCompostOperationsRequested(refresh: true),
                );
              },
              icon: const Icon(Icons.refresh, size: 16),
              label: Text(isTamil ? 'புதுப்பிக்க' : 'Refresh'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
