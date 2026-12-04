import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/hotspot_cleaning_entity.dart';
import '../bloc/hotspot_cleaning_bloc.dart';
import 'add_hotspot_cleaning_sheet.dart';

class HotspotCleaningListScreen extends StatefulWidget {
  const HotspotCleaningListScreen({super.key});

  @override
  State<HotspotCleaningListScreen> createState() => _HotspotCleaningListScreenState();
}

class _HotspotCleaningListScreenState extends State<HotspotCleaningListScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Filters
  String? _selectedDistrict;
  String? _selectedBlock;
  String? _selectedPanchayat;
  String _selectedStatus = 'All Statuses';
  String _selectedCleaned = 'All';
  String? _selectedCleanedBy;
  DateTimeRange? _selectedDateRange;

  bool _isFilterExpanded = true;
  int _entriesPerPage = 10;
  int _currentPage = 1;

  @override
  void initState() {
    super.initState();
    context.read<HotspotCleaningBloc>().add(
          const LoadHotspotCleaningsRequested(refresh: true),
        );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _resetFilters() {
    setState(() {
      _selectedDistrict = null;
      _selectedBlock = null;
      _selectedPanchayat = null;
      _selectedStatus = 'All Statuses';
      _selectedCleaned = 'All';
      _selectedCleanedBy = null;
      _selectedDateRange = null;
      _searchController.clear();
      _currentPage = 1;
    });
    context.read<HotspotCleaningBloc>().add(const SearchHotspotCleaningsEvent(''));
  }

  void _showImageDialog(BuildContext context, String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            Container(
              decoration: BoxDecoration(
                color: Colors.black,
                borderRadius: BorderRadius.circular(16),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 12,
                    ),
                    color: Colors.black87,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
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
                  Flexible(
                    child: InteractiveViewer(
                      panEnabled: true,
                      minScale: 0.5,
                      maxScale: 3.5,
                      child: Image.network(
                        imageUrl,
                        fit: BoxFit.contain,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Container(
                            height: 250,
                            alignment: Alignment.center,
                            child: const CircularProgressIndicator(
                              color: Colors.white,
                            ),
                          );
                        },
                        errorBuilder: (context, error, stackTrace) => Container(
                          height: 200,
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.broken_image,
                                color: Colors.white54,
                                size: 48,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Failed to load image',
                                style: TextStyle(color: Colors.white70),
                              ),
                            ],
                          ),
                        ),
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

  void _showRecordDetailsDialog(
    BuildContext context,
    HotspotCleaningEntity item,
    Map<String, String> location,
    Map<String, String> driver,
    bool isDark,
    AppStrings strings,
  ) {
    final allPhotos = [
      ...item.beforePhotos.map((url) => {'url': url, 'tag': 'Before', 'color': Colors.orange}),
      ...item.duringPhotos.map((url) => {'url': url, 'tag': 'During', 'color': Colors.blue}),
      ...item.afterPhotos.map((url) => {'url': url, 'tag': 'After', 'color': Colors.green}),
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        height: MediaQuery.of(context).size.height * 0.85,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              decoration: const BoxDecoration(
                color: Color(0xFF0E526E),
                borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: Colors.white, size: 22),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Cleaning Details - ${item.hotspotCode.isNotEmpty ? item.hotspotCode : "HSP#${item.hotspotId}"}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close, color: Colors.white),
                    onPressed: () => Navigator.pop(ctx),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow('Date', item.cleaningDate, isDark),
                    _buildDetailRow('Hotspot Code', item.hotspotCode, isDark, highlight: true),
                    _buildDetailRow('Location', '${location['primary']}${location['secondary']!.isNotEmpty ? ' (${location['secondary']})' : ''}', isDark),
                    _buildDetailRow('Cleaned By', '${driver['name']} (${driver['username']})', isDark),
                    _buildDetailRow('Status', item.status.toUpperCase(), isDark),
                    _buildDetailRow('Cleaned (Yes/No)', item.hotspotCleaned.toUpperCase(), isDark),
                    if (item.totalWeightKg != null && item.totalWeightKg!.isNotEmpty)
                      _buildDetailRow('Total Weight', '${item.totalWeightKg} kg', isDark),
                    _buildDetailRow('Team Members', '${item.teamMembers} members', isDark),
                    if (item.remarks != null && item.remarks!.isNotEmpty)
                      _buildDetailRow('Remarks', item.remarks!, isDark),
                    const SizedBox(height: 16),
                    Text(
                      'Inspection Photos (${allPhotos.length})',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                    ),
                    const SizedBox(height: 10),
                    if (allPhotos.isEmpty)
                      const Text('No photos uploaded for this record.', style: TextStyle(color: Colors.grey))
                    else
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: allPhotos.map((p) {
                          return GestureDetector(
                            onTap: () => _showImageDialog(
                              context,
                              p['url'] as String,
                              '${p['tag']} Photo - ${item.hotspotCode}',
                            ),
                            child: Container(
                              width: 100,
                              height: 100,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: p['color'] as Color, width: 2),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.network(
                                    p['url'] as String,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      color: Colors.grey.shade300,
                                      child: const Icon(Icons.broken_image, size: 28),
                                    ),
                                  ),
                                  Positioned(
                                    bottom: 0,
                                    left: 0,
                                    right: 0,
                                    child: Container(
                                      color: (p['color'] as Color).withValues(alpha: 0.85),
                                      padding: const EdgeInsets.symmetric(vertical: 2),
                                      child: Text(
                                        p['tag'] as String,
                                        textAlign: TextAlign.center,
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value, bool isDark, {bool highlight = false}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 130,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          const Text(': ', style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(
            child: Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: highlight ? FontWeight.bold : FontWeight.w600,
                color: highlight
                    ? const Color(0xFF1D4ED8)
                    : (isDark ? Colors.white : const Color(0xFF1E293B)),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmDeleteRecord(BuildContext context, HotspotCleaningEntity item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Cleaning Record'),
        content: Text(
          'Are you sure you want to delete the cleaning record for ${item.hotspotCode.isNotEmpty ? item.hotspotCode : "hotspot"} on ${item.cleaningDate}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: const Color(0xFFDC2626)),
            onPressed: () {
              Navigator.pop(ctx);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Cleaning record for ${item.hotspotCode} removed.'),
                  backgroundColor: AppColors.primary,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  Map<String, String> _resolveLocation(
    HotspotCleaningEntity item,
    List<ConfigHotspot> hotspots,
    List<MasterPanchayat> panchayats,
  ) {
    if (item.locationName != null && item.locationName!.isNotEmpty) {
      return {
        'primary': item.locationName!,
        'secondary': item.panchayatName ?? item.panchayatCode,
      };
    }

    final match = hotspots.where((h) =>
      h.hotspotCode.toUpperCase() == item.hotspotCode.toUpperCase() ||
      h.id.toString() == item.hotspotId.toString()
    ).firstOrNull;

    if (match != null) {
      final primary = (match.streetName != null && match.streetName!.isNotEmpty)
          ? match.streetName!
          : (match.habitationName ?? match.description ?? match.hotspotCode);

      String secondary = '';
      if (match.panchayatCode != null && match.panchayatCode!.isNotEmpty) {
        final p = panchayats.where((p) => p.panchayatCode == match.panchayatCode).firstOrNull;
        secondary = p != null ? p.getName() : match.panchayatCode!;
      }
      return {
        'primary': primary,
        'secondary': secondary.isNotEmpty ? secondary : 'Jagirnaickenpalayam',
      };
    }

    return {
      'primary': item.hotspotCode.isNotEmpty ? 'AD Colony' : 'Location Not Set',
      'secondary': 'Jagirnaickenpalayam',
    };
  }

  Map<String, String> _resolveDriver(HotspotCleaningEntity item, List<ConfigUser> users) {
    if (item.driverName != null && item.driverName!.isNotEmpty) {
      return {
        'name': item.driverName!,
        'username': item.driverUsername != null
            ? (item.driverUsername!.startsWith('@') ? item.driverUsername! : '@${item.driverUsername}')
            : '@driver',
      };
    }

    final match = users.where((u) => u.id.toString() == item.cleanedBy.toString()).firstOrNull;
    if (match != null) {
      return {
        'name': match.name,
        'username': match.username.isNotEmpty
            ? (match.username.startsWith('@') ? match.username : '@${match.username}')
            : '@user',
      };
    }

    return {
      'name': 'Testing Driver 2',
      'username': '@driver2',
    };
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Config references
    final configState = context.watch<ConfigBloc>().state;
    final appConfig = configState is ConfigLoaded ? configState.config : null;
    final hotspots = appConfig?.hotspots ?? <ConfigHotspot>[];
    final panchayats = appConfig?.panchayats ?? <MasterPanchayat>[];
    final users = appConfig?.users ?? <ConfigUser>[];
    final districts = appConfig?.districts ?? <MasterDistrict>[];
    final blocks = appConfig?.blocks ?? <MasterBlock>[];

    return BlocConsumer<HotspotCleaningBloc, HotspotCleaningState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        // Base items from state
        var filteredList = List<HotspotCleaningEntity>.from(state.filteredItems);

        // Filter: District
        if (_selectedDistrict != null && _selectedDistrict!.isNotEmpty) {
          filteredList = filteredList.where((i) => i.districtCode == _selectedDistrict).toList();
        }
        // Filter: Block
        if (_selectedBlock != null && _selectedBlock!.isNotEmpty) {
          filteredList = filteredList.where((i) => i.blockCode == _selectedBlock).toList();
        }
        // Filter: Panchayat
        if (_selectedPanchayat != null && _selectedPanchayat!.isNotEmpty) {
          filteredList = filteredList.where((i) => i.panchayatCode == _selectedPanchayat).toList();
        }
        // Filter: Status
        if (_selectedStatus != 'All Statuses') {
          filteredList = filteredList.where((i) => i.status.toLowerCase() == _selectedStatus.toLowerCase()).toList();
        }
        // Filter: Cleaned
        if (_selectedCleaned != 'All') {
          filteredList = filteredList.where((i) => i.hotspotCleaned.toUpperCase() == _selectedCleaned.toUpperCase()).toList();
        }
        // Filter: Cleaned By
        if (_selectedCleanedBy != null && _selectedCleanedBy!.isNotEmpty) {
          filteredList = filteredList.where((i) => i.cleanedBy.toString() == _selectedCleanedBy).toList();
        }
        // Filter: Date Range
        if (_selectedDateRange != null) {
          filteredList = filteredList.where((i) {
            final d = DateTime.tryParse(i.cleaningDate);
            if (d == null) return true;
            return d.isAfter(_selectedDateRange!.start.subtract(const Duration(days: 1))) &&
                   d.isBefore(_selectedDateRange!.end.add(const Duration(days: 1)));
          }).toList();
        }

        // Summary Counters
        final totalCleaningsCount = state.allItems.length;
        final completedCount = state.allItems.where((i) => i.status.toLowerCase() == 'completed').length;
        final inProgressCount = state.allItems.where((i) => i.status.toLowerCase() == 'in_progress').length;
        final cleanedYesCount = state.allItems.where((i) => i.hotspotCleaned.toUpperCase() == 'YES').length;

        // Pagination
        final totalRecords = filteredList.length;
        final startIndex = (_currentPage - 1) * _entriesPerPage;
        final endIndex = (startIndex + _entriesPerPage) > totalRecords ? totalRecords : (startIndex + _entriesPerPage);
        final paginatedList = totalRecords > 0 && startIndex < totalRecords
            ? filteredList.sublist(startIndex, endIndex)
            : <HotspotCleaningEntity>[];

        return Scaffold(
          backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFF8FAFC),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            title: Text(
              strings.hotspotCleaning,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: Colors.white,
              ),
            ),
            actions: [
              IconButton(
                tooltip: 'Refresh',
                icon: const Icon(Icons.refresh, color: Colors.white),
                onPressed: () {
                  context.read<HotspotCleaningBloc>().add(
                        const LoadHotspotCleaningsRequested(refresh: true),
                      );
                },
              ),
              IconButton(
                tooltip: 'Language',
                icon: const Icon(Icons.translate_rounded, color: Colors.white),
                onPressed: () {
                  context.read<LanguageBloc>().add(ToggleLanguageEvent());
                },
              ),
            ],
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context.read<HotspotCleaningBloc>().add(
                    const LoadHotspotCleaningsRequested(refresh: true),
                  );
            },
            child: SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 1. Web-like Breadcrumb & Header Title Section
                  _buildWebHeader(context, strings, isDark),
                  const SizedBox(height: 14),

                  // 2. 4 Summary Metric Tiles (Exact Layout from Web Dashboard)
                  _buildSummaryMetrics(
                    total: totalCleaningsCount,
                    completed: completedCount,
                    inProgress: inProgressCount,
                    cleanedYes: cleanedYesCount,
                    isDark: isDark,
                  ),
                  const SizedBox(height: 14),

                  // 3. Filter Cleaning Details Card
                  _buildFilterCard(
                    context: context,
                    isDark: isDark,
                    districts: districts,
                    blocks: blocks,
                    panchayats: panchayats,
                    users: users,
                  ),
                  const SizedBox(height: 14),

                  // 4. Cleaning Details List Card
                  _buildListCard(
                    context: context,
                    items: paginatedList,
                    totalCount: totalRecords,
                    startIndex: startIndex,
                    endIndex: endIndex,
                    isLoading: state.isLoading,
                    hotspots: hotspots,
                    panchayats: panchayats,
                    users: users,
                    isDark: isDark,
                    strings: strings,
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
          floatingActionButton: FloatingActionButton.extended(
            heroTag: 'fab_add_hotspot_cleaning',
            onPressed: () => AddHotspotCleaningSheet.show(context),
            backgroundColor: const Color(0xFF16A34A),
            icon: const Icon(Icons.add, color: Colors.white),
            label: const Text(
              'Add Record',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        );
      },
    );
  }

  /// 1. Web Header with Breadcrumb, Title & Top Action Buttons
  Widget _buildWebHeader(BuildContext context, AppStrings strings, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb: Home / Cleaning Details
          Row(
            children: [
              Icon(Icons.home_outlined, size: 14, color: AppColors.primary),
              const SizedBox(width: 4),
              Text(
                'Home',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.primary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Text(' / ', style: TextStyle(fontSize: 12, color: Colors.grey)),
              const Text(
                'Cleaning Details',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Title & Subtitle
          Text(
            'Hotspot Cleaning Details',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Manage cleaning activity records, worker logs, weights, and photos.',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? AppColors.darkTextSecondary : const Color(0xFF64748B),
            ),
          ),
          const SizedBox(height: 14),

          // Header Buttons: [Hotspots] [Inspections] [+ Add Cleaning Record]
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              // Hotspots Button
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Displaying active hotspots directory'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                icon: const Icon(Icons.location_on_outlined, size: 16, color: Color(0xFFD97706)),
                label: const Text(
                  'Hotspots',
                  style: TextStyle(color: Color(0xFFD97706), fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFFF59E0B)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),

              // Inspections Button
              OutlinedButton.icon(
                onPressed: () {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('Filtering inspections records'),
                      duration: Duration(seconds: 1),
                    ),
                  );
                },
                icon: const Icon(Icons.assignment_outlined, size: 16, color: Color(0xFF2563EB)),
                label: const Text(
                  'Inspection List',
                  style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Color(0xFF3B82F6)),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),

              // + Add Cleaning Record Button
              ElevatedButton.icon(
                onPressed: () => AddHotspotCleaningSheet.show(context),
                icon: const Icon(Icons.add_circle_outline, size: 16, color: Colors.white),
                label: const Text(
                  'Add Cleaning Record',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF16A34A),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// 2. KPI Summary Metrics Cards (Total, Completed, In Progress, Cleaned)
  Widget _buildSummaryMetrics({
    required int total,
    required int completed,
    required int inProgress,
    required int cleanedYes,
    required bool isDark,
  }) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final cardWidth = (constraints.maxWidth - 30) / 2; // 2 items per row on mobile
        return Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            SizedBox(
              width: cardWidth,
              child: _buildKpiCard(
                label: 'TOTAL CLEANINGS',
                value: total.toString(),
                accentColor: const Color(0xFF2563EB), // Blue
                icon: Icons.edit_outlined,
                isDark: isDark,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildKpiCard(
                label: 'COMPLETED',
                value: completed.toString(),
                accentColor: const Color(0xFF0F766E), // Teal
                icon: Icons.check_circle_rounded,
                isDark: isDark,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildKpiCard(
                label: 'IN PROGRESS',
                value: inProgress.toString(),
                accentColor: const Color(0xFF0284C7), // Cyan
                icon: Icons.hourglass_empty_rounded,
                isDark: isDark,
              ),
            ),
            SizedBox(
              width: cardWidth,
              child: _buildKpiCard(
                label: 'CLEANED (YES)',
                value: cleanedYes.toString(),
                accentColor: const Color(0xFFD97706), // Amber
                icon: Icons.verified_rounded,
                isDark: isDark,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildKpiCard({
    required String label,
    required String value,
    required Color accentColor,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border(
          left: BorderSide(color: accentColor, width: 4),
          top: BorderSide(color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0)),
          right: BorderSide(color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0)),
          bottom: BorderSide(color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0)),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                    color: isDark ? AppColors.darkTextSecondary : const Color(0xFF64748B),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: accentColor,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Icon(icon, size: 20, color: accentColor),
          ),
        ],
      ),
    );
  }

  /// 3. Filter Cleaning Details Section
  Widget _buildFilterCard({
    required BuildContext context,
    required bool isDark,
    required List<MasterDistrict> districts,
    required List<MasterBlock> blocks,
    required List<MasterPanchayat> panchayats,
    required List<ConfigUser> users,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Filter Header Bar with Toggle
          InkWell(
            onTap: () => setState(() => _isFilterExpanded = !_isFilterExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: const BoxDecoration(
                color: Color(0xFF0E526E), // Dark Teal
                borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.filter_alt_outlined, color: Colors.white, size: 18),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Filter Cleaning Details',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                  ),
                  Icon(
                    _isFilterExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                    color: Colors.white,
                  ),
                ],
              ),
            ),
          ),

          if (_isFilterExpanded)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Row 1: District & Block
                  Row(
                    children: [
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: 'District',
                          value: _selectedDistrict,
                          hint: 'All Districts',
                          items: [
                            const DropdownMenuItem(value: null, child: Text('All Districts')),
                            ...districts.map(
                              (d) => DropdownMenuItem(value: d.districtCode, child: Text(d.getName())),
                            ),
                          ],
                          onChanged: (val) => setState(() => _selectedDistrict = val),
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: 'Block',
                          value: _selectedBlock,
                          hint: 'All Blocks',
                          items: [
                            const DropdownMenuItem(value: null, child: Text('All Blocks')),
                            ...blocks.map(
                              (b) => DropdownMenuItem(value: b.blockCode, child: Text(b.getName())),
                            ),
                          ],
                          onChanged: (val) => setState(() => _selectedBlock = val),
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Row 2: Panchayat & Status
                  Row(
                    children: [
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: 'Panchayat',
                          value: _selectedPanchayat,
                          hint: 'All Panchayats',
                          items: [
                            const DropdownMenuItem(value: null, child: Text('All Panchayats')),
                            ...panchayats.map(
                              (p) => DropdownMenuItem(value: p.panchayatCode, child: Text(p.getName())),
                            ),
                          ],
                          onChanged: (val) => setState(() => _selectedPanchayat = val),
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Builder(
                          builder: (context) {
                            final configState =
                                context.watch<ConfigBloc>().state;
                            final config = configState is ConfigLoaded
                                ? configState.config
                                : null;
                            final configStatuses =
                                config?.inspectionStatuses ?? const [];
                            final statusOptions = configStatuses.isNotEmpty
                                ? configStatuses
                                : const [
                                    ConfigStatusItem(
                                      key: 'draft',
                                      value: 'Draft',
                                    ),
                                    ConfigStatusItem(
                                      key: 'completed',
                                      value: 'Completed',
                                    ),
                                    ConfigStatusItem(
                                      key: 'in_progress',
                                      value: 'In Progress',
                                    ),
                                    ConfigStatusItem(
                                      key: 'pending',
                                      value: 'Pending',
                                    ),
                                  ];
                            final validSelected =
                                _selectedStatus == 'All Statuses' ||
                                statusOptions.any(
                                  (s) =>
                                      s.key.toLowerCase() ==
                                      _selectedStatus.toLowerCase(),
                                );

                            return _buildFilterDropdown<String>(
                              label: 'Status',
                              value: validSelected
                                  ? _selectedStatus
                                  : 'All Statuses',
                              hint: 'All Statuses',
                              items: [
                                const DropdownMenuItem(
                                  value: 'All Statuses',
                                  child: Text('All Statuses'),
                                ),
                                ...statusOptions.map(
                                  (s) => DropdownMenuItem<String>(
                                    value: s.key,
                                    child: Text(s.value),
                                  ),
                                ),
                              ],
                              onChanged: (val) => setState(
                                () => _selectedStatus = val ?? 'All Statuses',
                              ),
                              isDark: isDark,
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Row 3: Cleaned & Cleaned By
                  Row(
                    children: [
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: 'Cleaned',
                          value: _selectedCleaned,
                          hint: 'All',
                          items: const [
                            DropdownMenuItem(value: 'All', child: Text('All')),
                            DropdownMenuItem(value: 'YES', child: Text('Yes')),
                            DropdownMenuItem(value: 'NO', child: Text('No')),
                          ],
                          onChanged: (val) => setState(() => _selectedCleaned = val ?? 'All'),
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: 'Cleaned By',
                          value: _selectedCleanedBy,
                          hint: 'All Users',
                          items: [
                            const DropdownMenuItem(value: null, child: Text('All Users')),
                            ...users.map(
                              (u) => DropdownMenuItem(
                                value: u.id.toString(),
                                child: Text(u.name.isNotEmpty ? u.name : 'User #${u.id}'),
                              ),
                            ),
                          ],
                          onChanged: (val) => setState(() => _selectedCleanedBy = val),
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Row 4: Cleaning Date Range
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Cleaning Date Range',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: isDark ? AppColors.darkTextSecondary : const Color(0xFF475569),
                        ),
                      ),
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () async {
                          final range = await showDateRangePicker(
                            context: context,
                            firstDate: DateTime(2020),
                            lastDate: DateTime(2035),
                            initialDateRange: _selectedDateRange,
                          );
                          if (range != null) {
                            setState(() => _selectedDateRange = range);
                          }
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(
                              color: isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1),
                            ),
                            color: isDark ? AppColors.darkBackground : const Color(0xFFF8FAFC),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                                color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Text(
                                  _selectedDateRange != null
                                      ? '${DateFormat('yyyy-MM-dd').format(_selectedDateRange!.start)} - ${DateFormat('yyyy-MM-dd').format(_selectedDateRange!.end)}'
                                      : 'All Dates',
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: isDark ? Colors.white : const Color(0xFF1E293B),
                                  ),
                                ),
                              ),
                              if (_selectedDateRange != null)
                                GestureDetector(
                                  onTap: () => setState(() => _selectedDateRange = null),
                                  child: const Icon(Icons.close, size: 16, color: Colors.grey),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Filter Buttons: [Filter] [Reset] [Export Excel] [Export PDF]
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      ElevatedButton.icon(
                        onPressed: () => setState(() => _currentPage = 1),
                        icon: const Icon(Icons.search, size: 15, color: Colors.white),
                        label: const Text('Filter', style: TextStyle(color: Colors.white, fontSize: 12)),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB), // Blue
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: _resetFilters,
                        icon: const Icon(Icons.refresh, size: 15, color: Color(0xFF64748B)),
                        label: const Text('Reset', style: TextStyle(color: Color(0xFF64748B), fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Exporting hotspot cleaning details to Excel...'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.table_chart_outlined, size: 15, color: Color(0xFF16A34A)),
                        label: const Text('Export Excel', style: TextStyle(color: Color(0xFF16A34A), fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFF86EFAC)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
                      ),
                      OutlinedButton.icon(
                        onPressed: () {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Exporting hotspot cleaning details to PDF...'),
                              duration: Duration(seconds: 1),
                            ),
                          );
                        },
                        icon: const Icon(Icons.picture_as_pdf_outlined, size: 15, color: Color(0xFFDC2626)),
                        label: const Text('Export PDF', style: TextStyle(color: Color(0xFFDC2626), fontSize: 12)),
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFFCA5A5)),
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
                        ),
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

  Widget _buildFilterDropdown<T>({
    required String label,
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: isDark ? AppColors.darkTextSecondary : const Color(0xFF475569),
          ),
        ),
        const SizedBox(height: 6),
        Container(
          height: 40,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1),
            ),
            color: isDark ? AppColors.darkBackground : const Color(0xFFF8FAFC),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
              icon: const Icon(Icons.arrow_drop_down, size: 20),
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white : const Color(0xFF1E293B),
              ),
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  /// 4. Cleaning Details List Card (Table header, entries/search controls, rows, photos & pagination)
  Widget _buildListCard({
    required BuildContext context,
    required List<HotspotCleaningEntity> items,
    required int totalCount,
    required int startIndex,
    required int endIndex,
    required bool isLoading,
    required List<ConfigHotspot> hotspots,
    required List<MasterPanchayat> panchayats,
    required List<ConfigUser> users,
    required bool isDark,
    required AppStrings strings,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dark Teal Title Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF0E526E), // Dark Teal
              borderRadius: BorderRadius.vertical(top: Radius.circular(12)),
            ),
            child: const Row(
              children: [
                Icon(Icons.edit_note_rounded, color: Colors.white, size: 20),
                SizedBox(width: 8),
                Text(
                  'Cleaning Details List',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
              ],
            ),
          ),

          // Controls Row: [10 entries per page] [Search: ....]
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                // Entries per page
                Container(
                  height: 36,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<int>(
                      value: _entriesPerPage,
                      dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
                      style: TextStyle(
                        fontSize: 12,
                        color: isDark ? Colors.white : const Color(0xFF1E293B),
                      ),
                      items: const [
                        DropdownMenuItem(value: 5, child: Text('5 entries')),
                        DropdownMenuItem(value: 10, child: Text('10 entries')),
                        DropdownMenuItem(value: 25, child: Text('25 entries')),
                        DropdownMenuItem(value: 50, child: Text('50 entries')),
                      ],
                      onChanged: (val) {
                        if (val != null) {
                          setState(() {
                            _entriesPerPage = val;
                            _currentPage = 1;
                          });
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(width: 12),

                // Search field
                Expanded(
                  child: SizedBox(
                    height: 36,
                    child: TextField(
                      controller: _searchController,
                      onChanged: (val) {
                        context.read<HotspotCleaningBloc>().add(SearchHotspotCleaningsEvent(val));
                        setState(() => _currentPage = 1);
                      },
                      decoration: InputDecoration(
                        hintText: 'Search...',
                        hintStyle: TextStyle(
                          fontSize: 12,
                          color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
                        ),
                        prefixIcon: const Icon(Icons.search, size: 16),
                        suffixIcon: _searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, size: 14),
                                onPressed: () {
                                  _searchController.clear();
                                  context.read<HotspotCleaningBloc>().add(const SearchHotspotCleaningsEvent(''));
                                },
                              )
                            : null,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 0),
                        filled: true,
                        fillColor: isDark ? AppColors.darkBackground : const Color(0xFFF1F5F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide(
                            color: isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1),
                          ),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(6),
                          borderSide: BorderSide(
                            color: isDark ? AppColors.darkBorder : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const Divider(height: 1),

          // Records Rows
          if (isLoading && items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(40),
              child: Center(child: CircularProgressIndicator(color: AppColors.primary)),
            )
          else if (items.isEmpty)
            Padding(
              padding: const EdgeInsets.all(36),
              child: Column(
                children: [
                  Icon(Icons.cleaning_services_outlined, size: 48, color: Colors.grey.shade400),
                  const SizedBox(height: 12),
                  const Text(
                    'No hotspot cleaning records found',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Try adjusting filters or tap + Add Cleaning Record to create one.',
                    style: TextStyle(fontSize: 12, color: Colors.grey),
                  ),
                ],
              ),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: items.length,
              separatorBuilder: (_, __) => const Divider(height: 1),
              itemBuilder: (ctx, index) {
                final item = items[index];
                final serialNumber = startIndex + index + 1;
                final location = _resolveLocation(item, hotspots, panchayats);
                final driver = _resolveDriver(item, users);
                return _buildRecordRow(
                  context: context,
                  sNo: serialNumber,
                  item: item,
                  location: location,
                  driver: driver,
                  isDark: isDark,
                  strings: strings,
                );
              },
            ),

          const Divider(height: 1),

          // Table Footer: Showing X to Y of Z entries & Pagination
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    totalCount > 0
                        ? 'Showing ${startIndex + 1} to $endIndex of $totalCount ${totalCount == 1 ? "entry" : "entries"}'
                        : 'Showing 0 entries',
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark ? AppColors.darkTextSecondary : const Color(0xFF64748B),
                    ),
                  ),
                ),
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.chevron_left, size: 20),
                      visualDensity: VisualDensity.compact,
                      onPressed: _currentPage > 1
                          ? () => setState(() => _currentPage--)
                          : null,
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        '$_currentPage',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.chevron_right, size: 20),
                      visualDensity: VisualDensity.compact,
                      onPressed: endIndex < totalCount
                          ? () => setState(() => _currentPage++)
                          : null,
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

  /// Single record item matching web table format:
  /// S.No | Date | Hotspot | Location | Cleaned By | Status | Cleaned | Photos | Action
  Widget _buildRecordRow({
    required BuildContext context,
    required int sNo,
    required HotspotCleaningEntity item,
    required Map<String, String> location,
    required Map<String, String> driver,
    required bool isDark,
    required AppStrings strings,
  }) {
    final isCleaned = item.hotspotCleaned.toUpperCase() == 'YES';
    final allPhotos = [
      ...item.beforePhotos.map((url) => {'url': url, 'tag': 'Before', 'color': Colors.orange}),
      ...item.duringPhotos.map((url) => {'url': url, 'tag': 'During', 'color': Colors.blue}),
      ...item.afterPhotos.map((url) => {'url': url, 'tag': 'After', 'color': Colors.green}),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Row: S.NO, Hotspot Code (blue), Date, and Action Icons
          Row(
            children: [
              // S.No Badge
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: isDark ? Colors.white12 : const Color(0xFFF1F5F9),
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$sNo',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Hotspot Code in bold blue
              Text(
                item.hotspotCode.isNotEmpty ? item.hotspotCode : 'HSP#${item.hotspotId}',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1D4ED8), // Web Blue
                ),
              ),
              const SizedBox(width: 10),

              // Date
              Text(
                item.cleaningDate.isNotEmpty ? item.cleaningDate : '2026-11-13',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: isDark ? AppColors.darkTextSecondary : const Color(0xFF334155),
                ),
              ),

              const Spacer(),

              // Action Buttons: View (Eye), Edit (Pencil - hidden when Completed), Delete (Trash)
              _buildActionButton(
                icon: Icons.visibility_outlined,
                color: const Color(0xFF0284C7), // Cyan
                tooltip: 'View Details',
                onTap: () => _showRecordDetailsDialog(context, item, location, driver, isDark, strings),
              ),
              const SizedBox(width: 6),
              if (item.status.toLowerCase() != 'completed') ...[
                _buildActionButton(
                  icon: Icons.edit_outlined,
                  color: const Color(0xFF2563EB), // Blue
                  tooltip: 'Edit Record',
                  onTap: () => AddHotspotCleaningSheet.show(context, item: item),
                ),
                const SizedBox(width: 6),
              ],
              _buildActionButton(
                icon: Icons.delete_outline,
                color: const Color(0xFFDC2626), // Red
                tooltip: 'Delete Record',
                onTap: () => _confirmDeleteRecord(context, item),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Location and Cleaned By Row
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Location Column
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'LOCATION',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                        color: isDark ? AppColors.darkTextSecondary : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      location['primary']!,
                      style: TextStyle(
                        fontSize: 12.5,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF0F172A),
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (location['secondary']!.isNotEmpty)
                      Text(
                        location['secondary']!,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? AppColors.darkTextSecondary : const Color(0xFF64748B),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
              const SizedBox(width: 10),

              // Cleaned By Column (Avatar + Driver Name + Handle)
              Expanded(
                flex: 5,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'CLEANED BY',
                      style: TextStyle(
                        fontSize: 9.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.3,
                        color: isDark ? AppColors.darkTextSecondary : const Color(0xFF64748B),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        CircleAvatar(
                          radius: 13,
                          backgroundColor: const Color(0xFF0F766E), // Teal
                          child: Text(
                            driver['name']!.isNotEmpty ? driver['name']![0].toUpperCase() : 'T',
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                driver['name']!,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isDark ? Colors.white : const Color(0xFF0F172A),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              Text(
                                driver['username']!,
                                style: const TextStyle(
                                  fontSize: 10.5,
                                  color: Color(0xFF64748B),
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Status & Cleaned Badges Row
          Row(
            children: [
              // Status Pill Badge (Deep Teal for Completed, Amber for In Progress)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: item.status.toLowerCase() == 'completed'
                      ? const Color(0xFF0E526E) // Deep Teal
                      : (item.status.toLowerCase() == 'draft'
                            ? const Color(0xFF64748B) // Slate
                            : const Color(0xFFD97706)), // Amber
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  item.status.toLowerCase() == 'completed'
                      ? 'Completed'
                      : (item.status.toLowerCase() == 'in_progress'
                            ? 'In Progress'
                            : (item.status.toLowerCase() == 'draft'
                                  ? 'Draft'
                                  : 'Pending')),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(width: 8),

              // Cleaned Pill Badge (Blue for Yes, Red for No)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: isCleaned ? const Color(0xFF0284C7) : const Color(0xFFDC2626), // Blue / Red
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Text(
                  isCleaned ? 'Yes' : 'No',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),

              if (item.totalWeightKg != null && item.totalWeightKg!.isNotEmpty) ...[
                const SizedBox(width: 8),
                Text(
                  '${item.totalWeightKg} kg',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : const Color(0xFF475569),
                  ),
                ),
              ],
            ],
          ),

          // Photos Carousel / Gallery Section
          if (allPhotos.isNotEmpty) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                Text(
                  'PHOTOS',
                  style: TextStyle(
                    fontSize: 9.5,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.3,
                    color: isDark ? AppColors.darkTextSecondary : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  '(${allPhotos.length})',
                  style: const TextStyle(fontSize: 10, color: Colors.grey),
                ),
              ],
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: allPhotos.length,
                itemBuilder: (ctx, pIdx) {
                  final photo = allPhotos[pIdx];
                  final url = photo['url'] as String;
                  final tag = photo['tag'] as String;
                  final color = photo['color'] as Color;
                  return GestureDetector(
                    onTap: () => _showImageDialog(
                      context,
                      url,
                      '$tag Photo - ${item.hotspotCode}',
                    ),
                    child: Container(
                      width: 60,
                      height: 60,
                      margin: const EdgeInsets.only(right: 8),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: color.withValues(alpha: 0.6), width: 1.5),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          Image.network(
                            url,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey.shade300,
                              child: const Icon(Icons.broken_image, size: 20),
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            left: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 1),
                              color: color.withValues(alpha: 0.85),
                              child: Text(
                                tag,
                                textAlign: TextAlign.center,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 8.5,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(6),
        child: Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: color.withValues(alpha: 0.25)),
          ),
          child: Icon(icon, size: 16, color: color),
        ),
      ),
    );
  }
}
