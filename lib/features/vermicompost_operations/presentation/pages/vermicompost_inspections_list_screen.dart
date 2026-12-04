import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/widgets/tamil_nadu_gov_emblem.dart';
import '../../domain/entities/vermicompost_inspection_entity.dart';
import '../bloc/vermicompost_inspections_bloc.dart';
import 'add_vermicompost_inspection_screen.dart';
import 'vermicompost_operations_list_screen.dart';

class VermicompostInspectionsListScreen extends StatefulWidget {
  final bool isEmbedded;

  const VermicompostInspectionsListScreen({super.key, this.isEmbedded = false});

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const VermicompostInspectionsListScreen(),
      ),
    );
  }

  @override
  State<VermicompostInspectionsListScreen> createState() =>
      _VermicompostInspectionsListScreenState();
}

class _VermicompostInspectionsListScreenState
    extends State<VermicompostInspectionsListScreen> {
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
    context.read<VermicompostInspectionsBloc>().add(
          const LoadVermicompostInspectionsRequested(refresh: true),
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
    final toDateStr =
        _toDate != null ? DateFormat('yyyy-MM-dd').format(_toDate!) : null;

    context.read<VermicompostInspectionsBloc>().add(
          FilterVermicompostInspectionsEvent(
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
    context.read<VermicompostInspectionsBloc>().add(
          const LoadVermicompostInspectionsRequested(refresh: true),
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
      } else if (preset == '7days') {
        _fromDate = now.subtract(const Duration(days: 7));
        _toDate = now;
      } else if (preset == 'month') {
        _fromDate = DateTime(now.year, now.month, 1);
        _toDate = now;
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
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close,
                              color: Colors.white, size: 20),
                          onPressed: () => Navigator.pop(ctx),
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    color: Colors.black,
                    constraints: BoxConstraints(
                      maxHeight: MediaQuery.of(context).size.height * 0.6,
                      maxWidth: MediaQuery.of(context).size.width * 0.9,
                    ),
                    child: Image.network(
                      imageUrl,
                      fit: BoxFit.contain,
                      loadingBuilder: (context, child, progress) {
                        if (progress == null) return child;
                        return const Center(
                          child: Padding(
                            padding: EdgeInsets.all(32.0),
                            child: CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          ),
                        );
                      },
                      errorBuilder: (context, error, stackTrace) =>
                          const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Icon(Icons.broken_image,
                            color: Colors.white54, size: 48),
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

  void _confirmDelete(
    BuildContext context,
    VermicompostInspectionEntity item,
  ) {
    final strings = context.read<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(
          isTamil ? 'ஆய்வுப் பதிவை நீக்கவா?' : 'Delete Inspection?',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        content: Text(
          isTamil
              ? 'இந்த மண்புழு ஆய்வு பதிவை நிரந்தரமாக நீக்க விரும்புகிறீர்களா?'
              : 'Are you sure you want to permanently delete this vermicompost inspection record?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(isTamil ? 'ரத்து' : 'Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () {
              Navigator.pop(ctx);
              context
                  .read<VermicompostInspectionsBloc>()
                  .add(DeleteVermicompostInspectionEvent(item.id));
            },
            child: Text(
              isTamil ? 'நீக்கு' : 'Delete',
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'cleaned':
        return const Color(0xFF16A34A); // Green
      case 'needs_attention':
        return const Color(0xFFD97706); // Amber
      case 'not_cleaned':
        return const Color(0xFFDC2626); // Red
      default:
        return const Color(0xFF64748B);
    }
  }

  IconData _getStatusIcon(String status) {
    switch (status.toLowerCase()) {
      case 'cleaned':
        return Icons.check_circle_outline;
      case 'needs_attention':
        return Icons.warning_amber_rounded;
      case 'not_cleaned':
        return Icons.highlight_off_rounded;
      default:
        return Icons.help_outline;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<VermicompostInspectionsBloc,
        VermicompostInspectionsState>(
      listener: (context, state) {
        if (state is VermicompostInspectionOperationSuccess) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: const Color(0xFF16A34A),
            ),
          );
        } else if (state is VermicompostInspectionOperationFailure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.message),
              backgroundColor: Colors.red,
            ),
          );
        }
      },
      builder: (context, state) {
        final List<VermicompostInspectionEntity> items =
            state is VermicompostInspectionsLoaded
                ? state.filteredInspections
                : [];
        final summary = state is VermicompostInspectionsLoaded
            ? state.summary
            : const VermicompostInspectionSummaryEntity();
        final isLoading = state is VermicompostInspectionsLoading ||
            (state is VermicompostInspectionsLoaded && state.isLoading);

        return Scaffold(
          backgroundColor:
              isDark ? AppColors.darkBackground : const Color(0xFFF8FAFC),
          appBar: widget.isEmbedded
              ? null
              : AppBar(
                  elevation: 0,
                  backgroundColor: AppColors.primary,
                  leading: IconButton(
                    tooltip: isTamil ? 'பின்னே' : 'Back',
                    icon: const Icon(Icons.arrow_back_rounded,
                        color: Colors.white),
                    onPressed: () => Navigator.pop(context),
                  ),
                  title: Row(
                    children: [
                      const TamilNaduGovEmblem(size: 30),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              isTamil
                                  ? 'மண்புழு உர ஆய்வுகள்'
                                  : 'Vermicompost Unit Inspections',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                color: Colors.white,
                              ),
                            ),
                            Text(
                              isTamil
                                  ? 'மண்புழு உர படுக்கைகள் & ஈரப்பத ஆய்வுகள்'
                                  : 'Facility Beds & Moisture Inspection Reports',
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
                    // Switch to Vermicompost Operations
                    IconButton(
                      tooltip: isTamil
                          ? 'செயல்பாடுகள் பட்டியல்'
                          : 'Vermicompost Operations',
                      icon: const Icon(Icons.compost_rounded,
                          color: Colors.white),
                      onPressed: () {
                        Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                const VermicompostOperationsListScreen(),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: isTamil ? 'வடிகட்டி' : 'Filter',
                      icon: Icon(
                        _isFilterExpanded
                            ? Icons.filter_alt
                            : Icons.filter_alt_outlined,
                        color: _isFilterExpanded
                            ? Colors.amberAccent
                            : Colors.white,
                      ),
                      onPressed: () {
                        setState(() {
                          _isFilterExpanded = !_isFilterExpanded;
                        });
                      },
                    ),
                    IconButton(
                      tooltip: isTamil ? 'புதுப்பி' : 'Refresh',
                      icon: const Icon(Icons.refresh_rounded,
                          color: Colors.white),
                      onPressed: () {
                        context.read<VermicompostInspectionsBloc>().add(
                              const LoadVermicompostInspectionsRequested(
                                  refresh: true),
                            );
                      },
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final result =
                  await AddVermicompostInspectionScreen.show(context);
              if (result == true && context.mounted) {
                context.read<VermicompostInspectionsBloc>().add(
                      const LoadVermicompostInspectionsRequested(
                          refresh: true),
                    );
              }
            },
            backgroundColor: const Color(0xFF15803D), // Forest Green
            icon: const Icon(Icons.add_task_rounded, color: Colors.white),
            label: Text(
              isTamil ? 'புதிய ஆய்வு' : 'Add Inspection',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context.read<VermicompostInspectionsBloc>().add(
                    const LoadVermicompostInspectionsRequested(refresh: true),
                  );
            },
            child: Column(
              children: [
                // Search, Filter & Summary Bar
                Container(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        onChanged: (q) {
                          context
                              .read<VermicompostInspectionsBloc>()
                              .add(SearchVermicompostInspectionsEvent(q));
                        },
                        decoration: InputDecoration(
                          hintText: isTamil
                              ? 'தேடுக: மண்புழு அலகு, கிராமம், அதிகாரி...'
                              : 'Search unit, village, officer, status...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.white38 : Colors.grey[400],
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            size: 20,
                            color: const Color(0xFF15803D),
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<VermicompostInspectionsBloc>()
                                        .add(
                                          const SearchVermicompostInspectionsEvent(
                                              ''),
                                        );
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF1F5F9),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Metric Summary Chips
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildMetricChip(
                              label: isTamil ? 'மொத்தம்' : 'Total',
                              count: summary.total > 0
                                  ? summary.total
                                  : items.length,
                              color: const Color(0xFF15803D),
                              isDark: isDark,
                              isSelected: _selectedStatus == null,
                              onTap: () {
                                setState(() => _selectedStatus = null);
                                _applyFilters();
                              },
                            ),
                            const SizedBox(width: 8),
                            _buildMetricChip(
                              label: isTamil ? 'பராமரிக்கப்பட்டது' : 'Cleaned',
                              count: summary.cleaned,
                              color: const Color(0xFF16A34A),
                              isDark: isDark,
                              isSelected: _selectedStatus == 'cleaned',
                              onTap: () {
                                setState(() => _selectedStatus = 'cleaned');
                                _applyFilters();
                              },
                            ),
                            const SizedBox(width: 8),
                            _buildMetricChip(
                              label: isTamil ? 'கவனம் தேவை' : 'Needs Attention',
                              count: summary.needsAttention,
                              color: const Color(0xFFD97706),
                              isDark: isDark,
                              isSelected: _selectedStatus == 'needs_attention',
                              onTap: () {
                                setState(() =>
                                    _selectedStatus = 'needs_attention');
                                _applyFilters();
                              },
                            ),
                            const SizedBox(width: 8),
                            _buildMetricChip(
                              label: isTamil ? 'சுத்தம் இல்லை' : 'Not Cleaned',
                              count: summary.notCleaned,
                              color: const Color(0xFFDC2626),
                              isDark: isDark,
                              isSelected: _selectedStatus == 'not_cleaned',
                              onTap: () {
                                setState(() => _selectedStatus = 'not_cleaned');
                                _applyFilters();
                              },
                            ),
                          ],
                        ),
                      ),

                      // Collapsible Filter Card
                      if (_isFilterExpanded) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF0F172A)
                                : const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white12
                                  : Colors.grey.shade300,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    isTamil ? 'வடிகட்டிகள்' : 'Filter Options',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  TextButton(
                                    onPressed: _resetFilters,
                                    style: TextButton.styleFrom(
                                      padding: EdgeInsets.zero,
                                      minimumSize: const Size(50, 24),
                                    ),
                                    child: Text(
                                      isTamil ? 'மீட்டமை' : 'Reset All',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),

                              // Quick Date presets
                              SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: Row(
                                  children: [
                                    _buildDatePresetChip(
                                        isTamil ? 'இன்று' : 'Today', 'today'),
                                    const SizedBox(width: 6),
                                    _buildDatePresetChip(
                                        isTamil ? 'நேற்று' : 'Yesterday',
                                        'yesterday'),
                                    const SizedBox(width: 6),
                                    _buildDatePresetChip(
                                        isTamil ? '7 நாட்கள்' : '7 Days',
                                        '7days'),
                                    const SizedBox(width: 6),
                                    _buildDatePresetChip(
                                        isTamil ? 'இந்த மாதம்' : 'This Month',
                                        'month'),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Main Content List
                Expanded(
                  child: isLoading && items.isEmpty
                      ? Center(
                          child: CircularProgressIndicator(
                            color: const Color(0xFF15803D),
                          ),
                        )
                      : items.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.fact_check_outlined,
                                    size: 56,
                                    color: isDark
                                        ? Colors.white24
                                        : Colors.grey[400],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    isTamil
                                        ? 'ஆய்வுப் பதிவுகள் இல்லை'
                                        : 'No Vermicompost inspection records found',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.grey[600],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isTamil
                                        ? 'புதிய ஆய்வை பதிவு செய்ய கீழே உள்ள பொத்தானை அழுத்தவும்'
                                        : 'Tap "Add Inspection" below to record a new inspection',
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
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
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
          ),
        );
      },
    );
  }

  Widget _buildDatePresetChip(String label, String preset) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 11)),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      onPressed: () => _setPresetDate(preset),
    );
  }

  Widget _buildMetricChip({
    required String label,
    required int count,
    required Color color,
    required bool isDark,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: isDark ? 0.35 : 0.2)
              : color.withValues(alpha: isDark ? 0.15 : 0.08),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isSelected ? color : color.withValues(alpha: 0.3),
            width: isSelected ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                color: isDark ? Colors.white : color,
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
                count.toString(),
                style: const TextStyle(
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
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
    required VermicompostInspectionEntity item,
    required bool isDark,
    required bool isTamil,
  }) {
    final statusColor = _getStatusColor(item.inspectionStatus);
    final statusIcon = _getStatusIcon(item.inspectionStatus);
    final statusLabel = item.isCleaned
        ? (isTamil ? 'பராமரிக்கப்பட்டது' : 'Cleaned / Maintained')
        : item.isNeedsAttention
            ? (isTamil ? 'கவனம் தேவை' : 'Needs Attention')
            : (isTamil ? 'சுத்தம் இல்லை' : 'Not Cleaned');

    final unit = item.vermicompostUnit;
    final officer = item.officer;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark
              ? Colors.white10
              : Colors.grey.withValues(alpha: 0.18),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card Header
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: isDark ? 0.15 : 0.08),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(12),
                topRight: Radius.circular(12),
              ),
              border: Border(
                bottom: BorderSide(
                  color: statusColor.withValues(alpha: 0.2),
                ),
              ),
            ),
            child: Row(
              children: [
                // Serial Number badge
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    color: Color(0xFF15803D),
                    shape: BoxShape.circle,
                  ),
                  child: Text(
                    sNo.toString(),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Inspection Date
                Icon(
                  Icons.calendar_today_rounded,
                  size: 13,
                  color: isDark ? Colors.white70 : Colors.grey[700],
                ),
                const SizedBox(width: 4),
                Text(
                  item.inspectionDateFormatted ?? item.inspectionDate,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : Colors.black87,
                  ),
                ),

                const Spacer(),

                // Status Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(statusIcon, color: Colors.white, size: 11),
                      const SizedBox(width: 4),
                      Text(
                        statusLabel,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Card Body
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Unit Info
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF15803D).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.compost_rounded,
                        color: Color(0xFF15803D),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            unit?.displayName ??
                                unit?.vermicompostName ??
                                'Vermicompost Unit #${item.vermicompostUnitId}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            [
                              if (unit?.panchayatName != null)
                                unit!.panchayatName,
                              if (unit?.blockName != null) unit!.blockName,
                              if (unit?.districtName != null)
                                unit!.districtName,
                            ].join(', '),
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.white60 : Colors.grey[600],
                            ),
                          ),
                          if (unit?.noOfPits != null && unit!.noOfPits! > 0) ...[
                            const SizedBox(height: 2),
                            Text(
                              isTamil
                                  ? 'குழிகள்: ${unit.noOfPits} • தொடங்கிய ஆண்டு: ${unit.startYear ?? '-'}'
                                  : 'Pits: ${unit.noOfPits} • Start Year: ${unit.startYear ?? '-'}',
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark
                                    ? Colors.white54
                                    : Colors.grey[500],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    // Photo thumbnail if available
                    if (item.photoUrl != null && item.photoUrl!.isNotEmpty)
                      GestureDetector(
                        onTap: () => _showImageDialog(
                          context,
                          item.photoUrl!,
                          unit?.displayName ?? 'Vermicompost Inspection Photo',
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1E293B)
                                  : Colors.grey.shade200,
                            ),
                            child: Image.network(
                              item.photoUrl!,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.broken_image,
                                size: 20,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),

                const SizedBox(height: 10),
                const Divider(height: 1),
                const SizedBox(height: 10),

                // Officer & Actions
                Row(
                  children: [
                    // Officer
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.badge_outlined,
                            size: 14,
                            color: isDark ? Colors.white54 : Colors.grey[600],
                          ),
                          const SizedBox(width: 5),
                          Expanded(
                            child: Text(
                              officer != null
                                  ? '${officer.name} (${officer.role ?? 'Inspector'})'
                                  : (isTamil ? 'ஆய்வு அதிகாரி' : 'Inspector'),
                              style: TextStyle(
                                fontSize: 11,
                                color:
                                    isDark ? Colors.white70 : Colors.grey[800],
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Actions: Edit & Delete
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        InkWell(
                          onTap: () async {
                            final res =
                                await AddVermicompostInspectionScreen.show(
                              context,
                              inspection: item,
                            );
                            if (res == true && context.mounted) {
                              context
                                  .read<VermicompostInspectionsBloc>()
                                  .add(
                                    const LoadVermicompostInspectionsRequested(
                                        refresh: true),
                                  );
                            }
                          },
                          borderRadius: BorderRadius.circular(6),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.edit_outlined,
                              size: 18,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        InkWell(
                          onTap: () => _confirmDelete(context, item),
                          borderRadius: BorderRadius.circular(6),
                          child: const Padding(
                            padding: EdgeInsets.all(6),
                            child: Icon(
                              Icons.delete_outline,
                              size: 18,
                              color: Colors.red,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),

                // Remarks
                if (item.remarks != null && item.remarks!.trim().isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isDark ? Colors.white10 : Colors.grey.shade200,
                      ),
                    ),
                    child: Text(
                      '📝 ${item.remarks}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
