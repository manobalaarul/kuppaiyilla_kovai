import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../../core/widgets/tamil_nadu_gov_emblem.dart';
import '../../domain/entities/mcc_inspection_entity.dart';
import '../bloc/mcc_inspections_bloc.dart';
import 'add_mcc_inspection_screen.dart';
import 'mcc_operations_list_screen.dart';

class MccInspectionsListScreen extends StatefulWidget {
  final bool isEmbedded;

  const MccInspectionsListScreen({super.key, this.isEmbedded = false});

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const MccInspectionsListScreen()),
    );
  }

  @override
  State<MccInspectionsListScreen> createState() =>
      _MccInspectionsListScreenState();
}

class _MccInspectionsListScreenState extends State<MccInspectionsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Filter state
  bool _isFilterExpanded = false;
  String? _selectedStatus;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  DateTime? _fromDate;
  DateTime? _toDate;

  @override
  void initState() {
    super.initState();
    context.read<MccInspectionsBloc>().add(
      const LoadMccInspectionsRequested(refresh: true),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilters() {
    final fromDateStr = _fromDate != null
        ? DateFormat('yyyy-MM-dd').format(_fromDate!)
        : null;
    final toDateStr = _toDate != null
        ? DateFormat('yyyy-MM-dd').format(_toDate!)
        : null;

    context.read<MccInspectionsBloc>().add(
      FilterMccInspectionsEvent(
        status: _selectedStatus,
        districtCode: _selectedDistrictCode,
        blockCode: _selectedBlockCode,
        panchayatCode: _selectedPanchayatCode,
        fromDate: fromDateStr,
        toDate: toDateStr,
      ),
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedStatus = null;
      _selectedDistrictCode = null;
      _selectedBlockCode = null;
      _selectedPanchayatCode = null;
      _fromDate = null;
      _toDate = null;
      _searchController.clear();
    });
    context.read<MccInspectionsBloc>().add(
      const LoadMccInspectionsRequested(refresh: true),
    );
  }

  void _setPresetDate(String preset) {
    final now = DateTime.now();
    setState(() {
      if (preset == 'today') {
        _fromDate = DateTime(now.year, now.month, now.day);
        _toDate = DateTime(now.year, now.month, now.day);
      } else if (preset == 'yesterday') {
        final y = now.subtract(const Duration(days: 1));
        _fromDate = DateTime(y.year, y.month, y.day);
        _toDate = DateTime(y.year, y.month, y.day);
      } else if (preset == 'this_week') {
        _fromDate = now.subtract(Duration(days: now.weekday - 1));
        _toDate = DateTime(now.year, now.month, now.day);
      } else if (preset == 'this_month') {
        _fromDate = DateTime(now.year, now.month, 1);
        _toDate = DateTime(now.year, now.month, now.day);
      }
    });
    _applyFilters();
  }

  void _showImageDialog(BuildContext context, String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    color: Colors.black87,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  SafeNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    fallback: Container(
                      height: 200,
                      color: Colors.grey[800],
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.white54,
                        size: 40,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, MccInspectionEntity item) {
    final isTamil = context.read<LanguageBloc>().state.strings.isTamil;
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isTamil ? 'ஆய்வை நீக்கு' : 'Delete Inspection'),
        content: Text(
          isTamil
              ? '${item.mccUnit?.displayName ?? 'MCC'} அலகின் ஆய்வை நிச்சயமாக நீக்க விரும்புகிறீர்களா?'
              : 'Are you sure you want to delete this inspection for ${item.mccUnit?.displayName ?? 'MCC'}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isTamil ? 'ரத்து' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context.read<MccInspectionsBloc>().add(
                DeleteMccInspectionEvent(item.id),
              );
            },
            child: Text(isTamil ? 'நீக்கு' : 'Delete'),
          ),
        ],
      ),
    );
  }

  Color _getStatusBadgeColor(String status) {
    switch (status.toLowerCase()) {
      case 'cleaned':
        return const Color(0xFF15803D);
      case 'needs_attention':
        return const Color(0xFFD97706);
      case 'not_cleaned':
        return const Color(0xFFDC2626);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF8FAFC),
      appBar: widget.isEmbedded
          ? null
          : AppBar(
              backgroundColor: const Color(0xFF15803D), // Forest green
              elevation: 0,
              iconTheme: const IconThemeData(color: Colors.white),
              leading: IconButton(
                tooltip: isTamil ? 'பின்னே' : 'Back',
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: Row(
                children: [
                  const TamilNaduGovEmblem(size: 26),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTamil ? 'MCC கள ஆய்வுகள்' : 'MCC Unit Inspections',
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          isTamil
                              ? 'தூய்மை நிலை & குழி கண்காணிப்பு'
                              : 'Hygiene & Composting Verification',
                          style: const TextStyle(
                            fontSize: 10,
                            color: Colors.white70,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              actions: [
                // IconButton(
                //   icon: const Icon(Icons.compost_rounded, color: Colors.white),
                //   tooltip: isTamil ? 'செயல்பாடுகள்' : 'Operations',
                //   onPressed: () {
                //     Navigator.pushReplacement(
                //       context,
                //       MaterialPageRoute(
                //         builder: (_) => const MccOperationsListScreen(),
                //       ),
                //     );
                //   },
                // ),
                IconButton(
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  tooltip: isTamil ? 'புதுப்பி' : 'Refresh',
                  onPressed: () {
                    context.read<MccInspectionsBloc>().add(
                      const LoadMccInspectionsRequested(refresh: true),
                    );
                  },
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final res = await AddMccInspectionScreen.show(context);
          if (res == true && context.mounted) {
            context.read<MccInspectionsBloc>().add(
              const LoadMccInspectionsRequested(refresh: true),
            );
          }
        },
        backgroundColor: const Color(0xFF15803D),
        icon: const Icon(Icons.add, color: Colors.white),
        label: Text(
          isTamil ? 'புதிய ஆய்வு' : 'Add Inspection',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ),
      body: BlocConsumer<MccInspectionsBloc, MccInspectionsState>(
        listener: (context, state) {
          if (state.errorMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.errorMessage!),
                backgroundColor: Colors.red,
              ),
            );
          } else if (state.successMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.successMessage!),
                backgroundColor: const Color(0xFF15803D),
              ),
            );
          }
        },
        builder: (context, state) {
          final items = state.filteredInspections;
          final summary = state.summary;

          return RefreshIndicator(
            color: const Color(0xFF15803D),
            onRefresh: () async {
              context.read<MccInspectionsBloc>().add(
                const LoadMccInspectionsRequested(refresh: true),
              );
            },
            child: Column(
              children: [
                // Top Search & Summary
                Container(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  child: Column(
                    children: [
                      // Search Bar & Filter Toggle
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchController,
                              onChanged: (q) {
                                context.read<MccInspectionsBloc>().add(
                                  SearchMccInspectionsEvent(q),
                                );
                              },
                              decoration: InputDecoration(
                                hintText: isTamil
                                    ? 'தேடுக: அலகு, கிராமம், அதிகாரி...'
                                    : 'Search: Unit, village, officer...',
                                hintStyle: TextStyle(
                                  fontSize: 12.5,
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.grey[400],
                                ),
                                prefixIcon: const Icon(
                                  Icons.search,
                                  size: 20,
                                  color: Color(0xFF15803D),
                                ),
                                suffixIcon: _searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, size: 16),
                                        onPressed: () {
                                          _searchController.clear();
                                          context
                                              .read<MccInspectionsBloc>()
                                              .add(
                                                const SearchMccInspectionsEvent(
                                                  '',
                                                ),
                                              );
                                        },
                                      )
                                    : null,
                                filled: true,
                                fillColor: isDark
                                    ? const Color(0xFF1E293B)
                                    : const Color(0xFFF1F5F9),
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 8,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(10),
                                  borderSide: BorderSide.none,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          InkWell(
                            onTap: () {
                              setState(() {
                                _isFilterExpanded = !_isFilterExpanded;
                              });
                            },
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: _isFilterExpanded
                                    ? const Color(0xFF15803D)
                                    : (isDark
                                          ? const Color(0xFF1E293B)
                                          : const Color(0xFFF1F5F9)),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Icon(
                                Icons.filter_list_rounded,
                                size: 20,
                                color: _isFilterExpanded
                                    ? Colors.white
                                    : (isDark
                                          ? Colors.white70
                                          : const Color(0xFF15803D)),
                              ),
                            ),
                          ),
                        ],
                      ),

                      // Collapsible Date/Preset Filter
                      if (_isFilterExpanded) ...[
                        const SizedBox(height: 10),
                        SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: [
                              _buildPresetChip(
                                'today',
                                isTamil ? 'இன்று' : 'Today',
                              ),
                              _buildPresetChip(
                                'yesterday',
                                isTamil ? 'நேற்று' : 'Yesterday',
                              ),
                              _buildPresetChip(
                                'this_week',
                                isTamil ? 'இந்த வாரம்' : 'This Week',
                              ),
                              _buildPresetChip(
                                'this_month',
                                isTamil ? 'இந்த மாதம்' : 'This Month',
                              ),
                              const SizedBox(width: 4),
                              TextButton.icon(
                                onPressed: _resetFilters,
                                icon: const Icon(Icons.refresh, size: 14),
                                label: Text(
                                  isTamil ? 'மீட்டமை' : 'Reset',
                                  style: const TextStyle(fontSize: 11),
                                ),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],

                      const SizedBox(height: 10),

                      // Status Counter Chips (clickable filter)
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildStatusFilterChip(
                              label: isTamil ? 'அனைத்தும்' : 'All',
                              statusKey: 'all',
                              count: summary.total,
                              color: const Color(0xFF64748B),
                              isSelected:
                                  state.activeStatusFilter == 'all' ||
                                  state.activeStatusFilter == null,
                              isDark: isDark,
                            ),
                            const SizedBox(width: 8),
                            _buildStatusFilterChip(
                              label: isTamil ? 'சுத்தம்' : 'Cleaned',
                              statusKey: 'cleaned',
                              count: summary.cleaned,
                              color: const Color(0xFF15803D),
                              isSelected: state.activeStatusFilter == 'cleaned',
                              isDark: isDark,
                            ),
                            const SizedBox(width: 8),
                            _buildStatusFilterChip(
                              label: isTamil ? 'கவனம் தேவை' : 'Attention',
                              statusKey: 'needs_attention',
                              count: summary.needsAttention,
                              color: const Color(0xFFD97706),
                              isSelected:
                                  state.activeStatusFilter == 'needs_attention',
                              isDark: isDark,
                            ),
                            const SizedBox(width: 8),
                            _buildStatusFilterChip(
                              label: isTamil ? 'சுத்தமில்லை' : 'Not Cleaned',
                              statusKey: 'not_cleaned',
                              count: summary.notCleaned,
                              color: const Color(0xFFDC2626),
                              isSelected:
                                  state.activeStatusFilter == 'not_cleaned',
                              isDark: isDark,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // Main Content List
                Expanded(
                  child: state.isLoading && items.isEmpty
                      ? const Center(
                          child: CircularProgressIndicator(
                            color: Color(0xFF15803D),
                          ),
                        )
                      : items.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.fact_check_outlined,
                                size: 54,
                                color: isDark
                                    ? Colors.white24
                                    : Colors.grey[400],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isTamil
                                    ? 'MCC ஆய்வுகள் எதுவும் இல்லை'
                                    : 'No MCC inspections found',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[700],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                isTamil
                                    ? 'புதிய ஆய்வை பதிவு செய்ய + பட்டனை அழுத்தவும்'
                                    : 'Tap + button to record a new inspection',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark
                                      ? Colors.white38
                                      : Colors.grey[500],
                                ),
                              ),
                            ],
                          ),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                          itemCount: items.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final item = items[index];
                            return _buildInspectionCard(
                              context: context,
                              sNo: index + 1,
                              item: item,
                              isDark: isDark,
                              isTamil: isTamil,
                            );
                          },
                        ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _buildPresetChip(String key, String label) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: ActionChip(
        label: Text(label, style: const TextStyle(fontSize: 11)),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        onPressed: () => _setPresetDate(key),
        backgroundColor: const Color(0xFF15803D).withValues(alpha: 0.1),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
      ),
    );
  }

  Widget _buildStatusFilterChip({
    required String label,
    required String statusKey,
    required int count,
    required Color color,
    required bool isSelected,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () {
        context.read<MccInspectionsBloc>().add(
          FilterMccInspectionsEvent(status: statusKey),
        );
      },
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: isDark ? 0.35 : 0.15)
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : Colors.transparent,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                color: isSelected
                    ? color
                    : (isDark ? Colors.white70 : Colors.black87),
              ),
            ),
            const SizedBox(width: 5),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$count',
                style: const TextStyle(
                  fontSize: 10,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInspectionCard({
    required BuildContext context,
    required int sNo,
    required MccInspectionEntity item,
    required bool isDark,
    required bool isTamil,
  }) {
    final statusColor = _getStatusBadgeColor(item.inspectionStatus);
    final unit = item.mccUnit;
    final officer = item.officer;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header: S.No, Unit Name, Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(12),
              ),
              border: Border(
                bottom: BorderSide(
                  color: isDark ? Colors.white10 : const Color(0xFFE2E8F0),
                ),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: const Color(0xFF15803D),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '$sNo',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    unit?.displayName ?? 'MCC-${item.mccUnitId}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: statusColor.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: statusColor.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 7,
                        height: 7,
                        decoration: BoxDecoration(
                          color: statusColor,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 5),
                      Text(
                        item.getLocalizedStatusLabel(isTamil),
                        style: TextStyle(
                          fontSize: 10.5,
                          fontWeight: FontWeight.bold,
                          color: statusColor,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location Details
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Color(0xFF15803D),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${unit?.districtName ?? unit?.districtCode ?? ''} • ${unit?.blockName ?? unit?.blockCode ?? ''} • ${unit?.panchayatName ?? unit?.panchayatCode ?? ''}',
                        style: TextStyle(
                          fontSize: 11.5,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Date & Officer Row
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.inspectionDateFormatted ?? item.inspectionDate,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (officer != null) ...[
                      Expanded(
                        child: Row(
                          children: [
                            const Icon(
                              Icons.person_outline,
                              size: 14,
                              color: Colors.grey,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                officer.name,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: Colors.grey,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),

                // Remarks if available
                if (item.remarks != null && item.remarks!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF0F172A)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      item.remarks!,
                      style: TextStyle(
                        fontSize: 11,
                        fontStyle: FontStyle.italic,
                        color: isDark ? Colors.white70 : Colors.black87,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 10),

                // Bottom: Photo Thumbnail and Action Buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Photo thumbnail
                    item.photoUrl != null && item.photoUrl!.isNotEmpty
                        ? InkWell(
                            onTap: () => _showImageDialog(
                              context,
                              item.photoUrl!,
                              unit?.displayName ?? 'MCC Inspection Photo',
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: SafeNetworkImage(
                                imageUrl: item.photoUrl!,
                                width: 42,
                                height: 42,
                                fit: BoxFit.cover,
                              ),
                            ),
                          )
                        : Text(
                            isTamil ? 'புகைப்படம் இல்லை' : 'No photo',
                            style: TextStyle(
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                              color: isDark ? Colors.white38 : Colors.grey[500],
                            ),
                          ),

                    // Actions
                    Row(
                      children: [
                        // View Button
                        IconButton(
                          tooltip: 'View Details',
                          icon: const Icon(
                            Icons.visibility_outlined,
                            size: 19,
                            color: Color(0xFF0284C7),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () => _showInspectionDetails(
                            context,
                            item,
                            isTamil,
                            isDark,
                          ),
                        ),

                        // Edit Button
                        IconButton(
                          tooltip: 'Edit Inspection',
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 19,
                            color: Color(0xFFF59E0B),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () async {
                            final res = await AddMccInspectionScreen.show(
                              context,
                              inspection: item,
                            );
                            if (res == true && context.mounted) {
                              context.read<MccInspectionsBloc>().add(
                                const LoadMccInspectionsRequested(
                                  refresh: true,
                                ),
                              );
                            }
                          },
                        ),

                        // Delete Button
                        IconButton(
                          tooltip: 'Delete Inspection',
                          icon: const Icon(
                            Icons.delete_outline,
                            size: 19,
                            color: Colors.red,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () => _confirmDelete(context, item),
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _showInspectionDetails(
    BuildContext context,
    MccInspectionEntity item,
    bool isTamil,
    bool isDark,
  ) {
    final unit = item.mccUnit;
    final officer = item.officer;
    final statusColor = _getStatusBadgeColor(item.inspectionStatus);

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1E293B) : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    unit?.displayName ?? 'MCC Unit Inspection',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(ctx),
                ),
              ],
            ),
            const Divider(),
            const SizedBox(height: 8),
            _buildDetailRow(
              isTamil ? 'ஆய்வு நிலை:' : 'Inspection Status:',
              item.getLocalizedStatusLabel(isTamil),
              valueColor: statusColor,
            ),
            _buildDetailRow(
              isTamil ? 'ஆய்வு தேதி:' : 'Inspection Date:',
              item.inspectionDateFormatted ?? item.inspectionDate,
            ),
            _buildDetailRow(
              isTamil ? 'மாவட்டம்:' : 'District:',
              unit?.districtName ?? unit?.districtCode ?? '-',
            ),
            _buildDetailRow(
              isTamil ? 'வட்டாரம்:' : 'Block:',
              unit?.blockName ?? unit?.blockCode ?? '-',
            ),
            _buildDetailRow(
              isTamil ? 'ஊராட்சி:' : 'Panchayat:',
              unit?.panchayatName ?? unit?.panchayatCode ?? '-',
            ),
            if (officer != null) ...[
              _buildDetailRow(
                isTamil ? 'ஆய்வு அதிகாரி:' : 'Inspecting Officer:',
                '${officer.name} (${officer.role ?? 'Inspector'})',
              ),
              if (officer.mobile != null)
                _buildDetailRow(
                  isTamil ? 'அலைபேசி:' : 'Mobile:',
                  officer.mobile!,
                ),
            ],
            if (item.remarks != null && item.remarks!.isNotEmpty)
              _buildDetailRow(
                isTamil ? 'குறிப்புகள்:' : 'Remarks:',
                item.remarks!,
              ),
            if (item.photoUrl != null && item.photoUrl!.isNotEmpty) ...[
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: SafeNetworkImage(
                  imageUrl: item.photoUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, {Color? valueColor}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 140,
            child: Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: valueColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
