import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../../core/services/app_module_service.dart';
import '../../../../core/widgets/tamil_nadu_gov_emblem.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/segregation_shed_inspection_entity.dart';
import '../../domain/usecases/segregation_shed_usecases.dart';
import 'add_segregation_shed_inspection_screen.dart';
import 'segregation_shed_list_screen.dart';

class SegregationShedInspectionsListScreen extends StatefulWidget {
  final bool isEmbedded;

  const SegregationShedInspectionsListScreen({
    super.key,
    this.isEmbedded = false,
  });

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const SegregationShedInspectionsListScreen(),
      ),
    );
  }

  @override
  State<SegregationShedInspectionsListScreen> createState() =>
      _SegregationShedInspectionsListScreenState();
}

class _SegregationShedInspectionsListScreenState
    extends State<SegregationShedInspectionsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  List<SegregationShedInspectionEntity> _items = [];
  String _searchQuery = '';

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
    _fetchInspections();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _fetchInspections() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });
    final useCase = di.sl<GetSegregationShedInspectionsUseCase>();
    final res = await useCase(
      page: 1,
      districtCode: _selectedDistrictCode,
      blockCode: _selectedBlockCode,
      panchayatCode: _selectedPanchayatCode,
      inspectionStatus: _selectedStatus,
      fromDate: _fromDate != null
          ? DateFormat('yyyy-MM-dd').format(_fromDate!)
          : null,
      toDate: _toDate != null ? DateFormat('yyyy-MM-dd').format(_toDate!) : null,
    );
    if (!mounted) return;
    if (res is Success<List<SegregationShedInspectionEntity>>) {
      setState(() {
        _items = res.data;
        _isLoading = false;
      });
    } else if (res is FailureResult<List<SegregationShedInspectionEntity>>) {
      setState(() {
        _errorMessage = res.failure.message;
        _isLoading = false;
      });
    }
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
      _searchQuery = '';
    });
    _fetchInspections();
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
    _fetchInspections();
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
                          icon: const Icon(
                            Icons.close,
                            color: Colors.white,
                            size: 20,
                          ),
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
                      errorBuilder: (_, __, ___) => const Padding(
                        padding: EdgeInsets.all(32.0),
                        child: Icon(
                          Icons.broken_image,
                          color: Colors.white54,
                          size: 48,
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

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'cleaned':
        return const Color(0xFF16A34A);
      case 'needs_attention':
        return const Color(0xFFD97706);
      case 'not_cleaned':
        return const Color(0xFFDC2626);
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

  String _getStatusLabel(SegregationShedInspectionEntity item) {
    if (item.inspectionStatusLabel != null &&
        item.inspectionStatusLabel!.isNotEmpty) {
      return item.inspectionStatusLabel!;
    }
    switch (item.inspectionStatus.toLowerCase()) {
      case 'cleaned':
        return 'Cleaned';
      case 'needs_attention':
        return 'Needs Attention';
      case 'not_cleaned':
        return 'Not Cleaned';
      default:
        return item.inspectionStatus;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final authState = context.watch<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;
    final canInspect = AppModuleService.canInspect('scsh_units', user);

    final filtered = _searchQuery.isEmpty
        ? _items
        : _items.where((i) {
            final q = _searchQuery.toLowerCase();
            return i.displayShedName.toLowerCase().contains(q) ||
                i.inspectionStatus.toLowerCase().contains(q) ||
                (i.inspectionStatusLabel ?? '').toLowerCase().contains(q) ||
                (i.panchayatName ?? '').toLowerCase().contains(q) ||
                (i.blockName ?? '').toLowerCase().contains(q) ||
                (i.districtName ?? '').toLowerCase().contains(q) ||
                (i.remarks ?? '').toLowerCase().contains(q) ||
                (i.inspectorName ?? '').toLowerCase().contains(q);
          }).toList();

    final totalCount = _items.length;
    final cleanedCount = _items
        .where((e) => e.inspectionStatus.toLowerCase() == 'cleaned')
        .length;
    final attentionCount = _items
        .where((e) => e.inspectionStatus.toLowerCase() == 'needs_attention')
        .length;
    final notCleanedCount = _items
        .where((e) => e.inspectionStatus.toLowerCase() == 'not_cleaned')
        .length;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF8FAFC),
      appBar: widget.isEmbedded
          ? null
          : AppBar(
              elevation: 0,
              backgroundColor: AppColors.primary,
              leading: IconButton(
                tooltip: isTamil ? 'பின்னே' : 'Back',
                icon: const Icon(
                  Icons.arrow_back_rounded,
                  color: Colors.white,
                ),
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
                              ? 'பிரித்தல் கொட்டகை ஆய்வுகள்'
                              : 'Segregation Shed Inspections',
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          isTamil
                              ? 'கழிவு பிரித்தல் கொட்டகை கள ஆய்வுகள்'
                              : 'Segregation Shed Facility Inspections',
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
                //   tooltip: isTamil
                //       ? 'செயல்பாடுகள் பட்டியல்'
                //       : 'Shed Operations',
                //   icon: const Icon(
                //     Icons.warehouse_rounded,
                //     color: Colors.white,
                //   ),
                //   onPressed: () {
                //     Navigator.pushReplacement(
                //       context,
                //       MaterialPageRoute(
                //         builder: (_) => const SegregationShedListScreen(),
                //       ),
                //     );
                //   },
                // ),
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
                  icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                  onPressed: _fetchInspections,
                ),
              ],
            ),
      floatingActionButton: canInspect
          ? FloatingActionButton.extended(
              onPressed: () async {
                final result = await AddSegregationShedInspectionScreen.show(
                  context,
                );
                if (result == true && mounted) {
                  _fetchInspections();
                }
              },
              backgroundColor: AppColors.primary,
              icon: const Icon(Icons.add_task_rounded, color: Colors.white),
              label: Text(
                isTamil ? 'புதிய ஆய்வு' : 'Add Inspection',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
              ),
            )
          : null,
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: _fetchInspections,
        child: Column(
          children: [
            // Search, Filter & Summary Bar
            Container(
              color: isDark ? AppColors.darkSurface : Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Column(
                children: [
                  TextField(
                    controller: _searchController,
                    onChanged: (q) => setState(() => _searchQuery = q.trim()),
                    decoration: InputDecoration(
                      hintText: isTamil
                          ? 'தேடுக: கொட்டகை, அதிகாரி, நிலை...'
                          : 'Search shed unit, officer, status...',
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.white38 : Colors.grey[400],
                      ),
                      prefixIcon: Icon(
                        Icons.search,
                        size: 20,
                        color: AppColors.primary,
                      ),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.clear, size: 18),
                              onPressed: () {
                                _searchController.clear();
                                setState(() => _searchQuery = '');
                              },
                            )
                          : null,
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFF1F5F9),
                      contentPadding: const EdgeInsets.symmetric(vertical: 10),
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
                          count: totalCount,
                          color: AppColors.primary,
                          isDark: isDark,
                          isSelected: _selectedStatus == null,
                          onTap: () {
                            setState(() => _selectedStatus = null);
                            _fetchInspections();
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                          label: isTamil ? 'சுத்தமானது' : 'Cleaned',
                          count: cleanedCount,
                          color: const Color(0xFF16A34A),
                          isDark: isDark,
                          isSelected: _selectedStatus == 'cleaned',
                          onTap: () {
                            setState(() => _selectedStatus = 'cleaned');
                            _fetchInspections();
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                          label: isTamil
                              ? 'கவனம் தேவை'
                              : 'Needs Attention',
                          count: attentionCount,
                          color: const Color(0xFFD97706),
                          isDark: isDark,
                          isSelected: _selectedStatus == 'needs_attention',
                          onTap: () {
                            setState(() => _selectedStatus = 'needs_attention');
                            _fetchInspections();
                          },
                        ),
                        const SizedBox(width: 8),
                        _buildMetricChip(
                          label: isTamil
                              ? 'சுத்தம் இல்லை'
                              : 'Not Cleaned',
                          count: notCleanedCount,
                          color: const Color(0xFFDC2626),
                          isDark: isDark,
                          isSelected: _selectedStatus == 'not_cleaned',
                          onTap: () {
                            setState(() => _selectedStatus = 'not_cleaned');
                            _fetchInspections();
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            if (_isFilterExpanded) _buildFilterPanel(isTamil, isDark),

            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? ListView(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.error_outline,
                                    color: AppColors.error,
                                    size: 40,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _errorMessage!,
                                    textAlign: TextAlign.center,
                                  ),
                                  const SizedBox(height: 12),
                                  ElevatedButton(
                                    onPressed: _fetchInspections,
                                    child: const Text('Retry'),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                      : filtered.isEmpty
                          ? ListView(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(48),
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.fact_check_outlined,
                                        size: 48,
                                        color: isDark
                                            ? Colors.white24
                                            : Colors.grey[400],
                                      ),
                                      const SizedBox(height: 12),
                                      Text(
                                        isTamil
                                            ? 'ஆய்வுப் பதிவுகள் எதுவும் இல்லை'
                                            : 'No segregation shed inspections found',
                                        style: TextStyle(
                                          color: isDark
                                              ? Colors.white60
                                              : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            )
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                88,
                              ),
                              itemCount: filtered.length,
                              itemBuilder: (context, index) {
                                return _buildInspectionCard(
                                  context,
                                  filtered[index],
                                  index + 1,
                                  isTamil,
                                  isDark,
                                  canInspect,
                                );
                              },
                            ),
            ),
          ],
        ),
      ),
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
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: isSelected
              ? color
              : (isDark ? const Color(0xFF1E293B) : color.withValues(alpha: 0.08)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: isSelected ? color : color.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isSelected ? Colors.white : color,
              ),
            ),
            const SizedBox(width: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
              decoration: BoxDecoration(
                color: isSelected
                    ? Colors.white.withValues(alpha: 0.25)
                    : color.withValues(alpha: 0.15),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                count.toString(),
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected ? Colors.white : color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterPanel(bool isTamil, bool isDark) {
    final lang = isTamil ? 'ta' : 'en';
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    final districts = config?.districts ?? [];
    final blocks = (config?.blocks ?? [])
        .where(
          (b) =>
              _selectedDistrictCode == null ||
              b.districtCode == _selectedDistrictCode,
        )
        .toList();
    final panchayats = (config?.panchayats ?? [])
        .where(
          (p) =>
              _selectedBlockCode == null || p.blockCode == _selectedBlockCode,
        )
        .toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        border: Border(
          bottom: BorderSide(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedDistrictCode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'District',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All')),
                    ...districts.map(
                      (d) => DropdownMenuItem(
                        value: d.districtCode,
                        child: Text(
                          d.getName(lang),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _selectedDistrictCode = val;
                      _selectedBlockCode = null;
                      _selectedPanchayatCode = null;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedBlockCode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Block',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All')),
                    ...blocks.map(
                      (b) => DropdownMenuItem(
                        value: b.blockCode,
                        child: Text(
                          b.getName(lang),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _selectedBlockCode = val;
                      _selectedPanchayatCode = null;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedPanchayatCode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Panchayat',
                    isDense: true,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem(value: null, child: Text('All')),
                    ...panchayats.map(
                      (p) => DropdownMenuItem(
                        value: p.panchayatCode,
                        child: Text(
                          p.getName(lang),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) =>
                      setState(() => _selectedPanchayatCode = val),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ActionChip(
                  label: const Text('Today', style: TextStyle(fontSize: 11)),
                  onPressed: () => _setPresetDate('today'),
                ),
                const SizedBox(width: 6),
                ActionChip(
                  label: const Text(
                    'Yesterday',
                    style: TextStyle(fontSize: 11),
                  ),
                  onPressed: () => _setPresetDate('yesterday'),
                ),
                const SizedBox(width: 6),
                ActionChip(
                  label: const Text('7 Days', style: TextStyle(fontSize: 11)),
                  onPressed: () => _setPresetDate('7days'),
                ),
                const SizedBox(width: 6),
                ActionChip(
                  label: const Text(
                    'This Month',
                    style: TextStyle(fontSize: 11),
                  ),
                  onPressed: () => _setPresetDate('month'),
                ),
                const SizedBox(width: 8),
                TextButton(
                  onPressed: _resetFilters,
                  child: const Text('Reset', style: TextStyle(fontSize: 12)),
                ),
                ElevatedButton(
                  onPressed: _fetchInspections,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 6,
                    ),
                    minimumSize: Size.zero,
                  ),
                  child: const Text('Apply', style: TextStyle(fontSize: 12)),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInspectionCard(
    BuildContext context,
    SegregationShedInspectionEntity item,
    int sNo,
    bool isTamil,
    bool isDark,
    bool canInspect,
  ) {
    final statusColor = _getStatusColor(item.inspectionStatus);
    final statusIcon = _getStatusIcon(item.inspectionStatus);
    final statusLabel = _getStatusLabel(item);

    final locationText = [
      if (item.panchayatName != null && item.panchayatName!.isNotEmpty)
        item.panchayatName!,
      if (item.blockName != null && item.blockName!.isNotEmpty) item.blockName!,
      if (item.districtName != null && item.districtName!.isNotEmpty)
        item.districtName!,
    ].join(', ');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.18 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: isDark
                  ? const Color(0xFF1E293B)
                  : AppColors.primary.withValues(alpha: 0.05),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(13),
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 24,
                  height: 24,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: AppColors.primary,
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
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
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
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF0E526E).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: const Icon(
                        Icons.warehouse_rounded,
                        color: Color(0xFF0E526E),
                        size: 20,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            item.displayShedName,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: isDark ? Colors.white : Colors.black87,
                            ),
                          ),
                          if (locationText.isNotEmpty) ...[
                            const SizedBox(height: 3),
                            Text(
                              locationText,
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.white60
                                    : Colors.grey[600],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    if (item.photoUrl != null && item.photoUrl!.isNotEmpty)
                      GestureDetector(
                        onTap: () => _showImageDialog(
                          context,
                          item.photoUrl!,
                          item.displayShedName,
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

                Row(
                  children: [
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
                              item.inspectorName != null &&
                                      item.inspectorName!.isNotEmpty
                                  ? '${item.inspectorName} (${item.inspectorRole ?? 'Inspector'})'
                                  : (isTamil ? 'ஆய்வு அதிகாரி' : 'Inspector'),
                              style: TextStyle(
                                fontSize: 11,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.grey[800],
                                fontWeight: FontWeight.w500,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (canInspect)
                      InkWell(
                        onTap: () async {
                          final res =
                              await AddSegregationShedInspectionScreen.show(
                                context,
                                inspection: item,
                              );
                          if (res == true && mounted) {
                            _fetchInspections();
                          }
                        },
                        borderRadius: BorderRadius.circular(6),
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                  ],
                ),

                if (item.remarks != null && item.remarks!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      item.remarks!,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : Colors.grey[700],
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
