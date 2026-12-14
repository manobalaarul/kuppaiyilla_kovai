import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/compost_unit_inspection_entity.dart';
import '../../domain/usecases/compost_operations_usecases.dart';
import 'add_compost_unit_inspection_screen.dart';

class CompostUnitInspectionsListScreen extends StatefulWidget {
  const CompostUnitInspectionsListScreen({super.key});

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const CompostUnitInspectionsListScreen(),
      ),
    );
  }

  @override
  State<CompostUnitInspectionsListScreen> createState() =>
      _CompostUnitInspectionsListScreenState();
}

class _CompostUnitInspectionsListScreenState
    extends State<CompostUnitInspectionsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  List<CompostUnitInspectionEntity> _allInspections = [];
  List<CompostUnitInspectionEntity> _filteredInspections = [];

  // Filter state
  bool _isFilterExpanded = true;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  String? _selectedInspectionStatus;
  DateTime? _fromDate;
  DateTime? _toDate;

  static const List<CompostInspectionStatusOption> _fallbackStatusOptions = [
    CompostInspectionStatusOption(
      code: 'waste_categrozied_processed',
      nameEn: 'Waste Categorized & Processed',
      nameTa: 'கழிவு தரம் பிரிக்கப்பட்டு செயலாக்கப்பட்டது',
    ),
    CompostInspectionStatusOption(
      code: 'waste_not_categorized',
      nameEn: 'Waste Not Categorized',
      nameTa: 'கழிவு தரம் பிரிக்கப்படவில்லை',
    ),
    CompostInspectionStatusOption(
      code: 'compost_processing_in_progress',
      nameEn: 'Compost Processing In Progress',
      nameTa: 'உரச் செயலாக்கம் நடைபெறுகிறது',
    ),
  ];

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

  Future<void> _fetchInspections({bool refresh = false}) async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final useCase = di.sl<GetCompostUnitInspectionsUseCase>();
    final fromDateStr = _fromDate != null
        ? DateFormat('yyyy-MM-dd').format(_fromDate!)
        : null;
    final toDateStr = _toDate != null
        ? DateFormat('yyyy-MM-dd').format(_toDate!)
        : null;

    final result = await useCase(
      districtCode: _selectedDistrictCode,
      blockCode: _selectedBlockCode,
      panchayatCode: _selectedPanchayatCode,
      inspectionStatus: _selectedInspectionStatus,
      fromDate: fromDateStr,
      toDate: toDateStr,
    );

    if (!mounted) return;

    if (result is Success<List<CompostUnitInspectionEntity>>) {
      setState(() {
        _isLoading = false;
        _allInspections = result.data;
        _applyLocalFilter();
      });
    } else if (result is FailureResult<List<CompostUnitInspectionEntity>>) {
      setState(() {
        _isLoading = false;
        _errorMessage = result.failure.message;
      });
    }
  }

  void _applyLocalFilter() {
    final query = _searchController.text.trim().toLowerCase();
    setState(() {
      _filteredInspections = _allInspections.where((item) {
        if (query.isNotEmpty) {
          final compostMatch = item.operation?.compostUnit?.compostName
                  .toLowerCase()
                  .contains(query) ??
              false;
          final pMatch = item.operation?.district?.translations.values
                  .any((v) => v.toLowerCase().contains(query)) ??
              false;
          final statusMatch =
              item.inspectionStatus.toLowerCase().contains(query);
          final officerMatch =
              item.user?.name.toLowerCase().contains(query) ?? false;
          final remarksMatch =
              item.remarks?.toLowerCase().contains(query) ?? false;

          if (!compostMatch &&
              !pMatch &&
              !statusMatch &&
              !officerMatch &&
              !remarksMatch) {
            return false;
          }
        }
        return true;
      }).toList();
    });
  }

  void _resetFilters() {
    setState(() {
      _selectedDistrictCode = null;
      _selectedBlockCode = null;
      _selectedPanchayatCode = null;
      _selectedInspectionStatus = null;
      _fromDate = null;
      _toDate = null;
      _searchController.clear();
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
      } else if (preset == 'all') {
        _fromDate = null;
        _toDate = null;
      }
    });
  }

  Color _getStatusColor(String status) {
    final s = status.toLowerCase();
    if (s.contains('processed') || s.contains('categorized') || s.contains('completed')) {
      return const Color(0xFF10B981); // Emerald
    } else if (s.contains('progress') || s.contains('pending')) {
      return const Color(0xFFD97706); // Amber
    } else if (s.contains('closed') || s.contains('not') || s.contains('improper')) {
      return const Color(0xFFDC2626); // Red
    }
    return const Color(0xFF0F766E); // Spruce Teal
  }

  void _openPhotoPreview(BuildContext context, String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(12),
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: InteractiveViewer(
                child: Image.network(
                  imageUrl,
                  fit: BoxFit.contain,
                  loadingBuilder: (_, child, progress) {
                    if (progress == null) return child;
                    return Container(
                      height: 260,
                      color: Colors.black45,
                      alignment: Alignment.center,
                      child: const CircularProgressIndicator(color: Colors.white),
                    );
                  },
                  errorBuilder: (_, __, ___) => Container(
                    height: 200,
                    color: Colors.black87,
                    alignment: Alignment.center,
                    child: const Icon(Icons.broken_image,
                        size: 48, color: Colors.white70),
                  ),
                ),
              ),
            ),
            IconButton(
              icon: const CircleAvatar(
                backgroundColor: Colors.black54,
                child: Icon(Icons.close, color: Colors.white, size: 20),
              ),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = isTamil ? 'ta' : 'en';

    // Status options from config: filter out Cleaned, Needs Attention, Not Cleaned, and allow only first three
    bool isForbiddenStatus(String s) {
      final l = s.toLowerCase();
      return l.contains('cleaned') || l.contains('attention') || l == 'clean';
    }

    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    List<CompostInspectionStatusOption> statusOptions = [];

    if (config != null && config.compostUnitInspectionStatus.isNotEmpty) {
      statusOptions = config.compostUnitInspectionStatus
          .where((c) => !isForbiddenStatus(c.key) && !isForbiddenStatus(c.value))
          .map((c) => CompostInspectionStatusOption(
                code: c.key,
                nameEn: c.value,
                nameTa: c.value,
              ))
          .take(3)
          .toList();
    } else if (config != null && config.compostInspectionStatus.isNotEmpty) {
      statusOptions = config.compostInspectionStatus
          .where((c) => !isForbiddenStatus(c.key) && !isForbiddenStatus(c.value))
          .map((c) => CompostInspectionStatusOption(
                code: c.key,
                nameEn: c.value,
                nameTa: c.value,
              ))
          .take(3)
          .toList();
    }

    if (statusOptions.isEmpty) {
      statusOptions = _fallbackStatusOptions;
    } else if (statusOptions.length < 3) {
      for (final opt in _fallbackStatusOptions) {
        if (!statusOptions.any((s) => s.code == opt.code)) {
          statusOptions.add(opt);
          if (statusOptions.length == 3) break;
        }
      }
    }

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : const Color(0xFFF1F5F9),
      appBar: AppBar(
        leading: IconButton(
          tooltip: isTamil ? 'பின்னே' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTamil ? 'உர அலகு ஆய்வுகள்' : 'Compost Unit Inspections',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: const Color(0xFF0F766E), // Deep Spruce Teal
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            tooltip: isTamil ? 'வடிகட்டி' : 'Filter',
            icon: Icon(
              _isFilterExpanded
                  ? Icons.filter_list_off_rounded
                  : Icons.filter_list_rounded,
            ),
            onPressed: () =>
                setState(() => _isFilterExpanded = !_isFilterExpanded),
          ),
          IconButton(
            tooltip: isTamil ? 'புதிய ஆய்வு' : 'Create Inspection',
            icon: const Icon(Icons.add_circle_outline_rounded),
            onPressed: () async {
              final added =
                  await AddCompostUnitInspectionScreen.show(context);
              if (added == true) {
                _fetchInspections(refresh: true);
              }
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF0F766E),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_rounded),
        label: Text(
          isTamil ? 'புதிய ஆய்வு' : 'Add Inspection',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () async {
          final added = await AddCompostUnitInspectionScreen.show(context);
          if (added == true) {
            _fetchInspections(refresh: true);
          }
        },
      ),
      body: RefreshIndicator(
        onRefresh: () => _fetchInspections(refresh: true),
        color: const Color(0xFF0F766E),
        child: CustomScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          slivers: [
            // KPI Bar
            SliverToBoxAdapter(
              child: _buildKpiBar(isTamil, isDark),
            ),

            // Filter Card (collapsible)
            if (_isFilterExpanded)
              SliverToBoxAdapter(
                child: _buildFilterCard(
                  context,
                  isTamil,
                  isDark,
                  lang,
                  config,
                  statusOptions,
                ),
              ),

            // Search Bar
            SliverToBoxAdapter(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: TextField(
                  controller: _searchController,
                  onChanged: (_) => _applyLocalFilter(),
                  decoration: InputDecoration(
                    hintText: isTamil
                        ? 'உர மையம், ஊராட்சி அல்லது அலுவலர் மூலம் தேடுக...'
                        : 'Search by compost unit, panchayat, officer...',
                    hintStyle:
                        const TextStyle(fontSize: 12, color: Colors.grey),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              _applyLocalFilter();
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark ? AppColors.darkSurface : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color:
                            isDark ? Colors.white12 : const Color(0xFFCBD5E1),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide(
                        color:
                            isDark ? Colors.white12 : const Color(0xFFCBD5E1),
                      ),
                    ),
                  ),
                ),
              ),
            ),

            // Content: Loading, Error, Empty, or List
            if (_isLoading)
              const SliverFillRemaining(
                child: Center(
                  child: CircularProgressIndicator(
                    color: Color(0xFF0F766E),
                  ),
                ),
              )
            else if (_errorMessage != null)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: AppColors.error),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => _fetchInspections(refresh: true),
                          icon: const Icon(Icons.refresh),
                          label: Text(isTamil ? 'மீண்டும் முயல்க' : 'Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F766E),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else if (_filteredInspections.isEmpty)
              SliverFillRemaining(
                child: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.fact_check_outlined,
                          size: 56,
                          color: isDark ? Colors.white38 : Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isTamil
                              ? 'ஆய்வுகள் எதுவும் கிடைக்கவில்லை'
                              : 'No Compost Unit Inspections Found',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          isTamil
                              ? 'வடிகட்டிகளை மாற்றவும் அல்லது புதிய ஆய்வை பதிவு செய்யவும்'
                              : 'Adjust filters or tap "Add Inspection" to create one',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white54 : Colors.grey[600],
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 80),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (ctx, idx) {
                      final item = _filteredInspections[idx];
                      return _buildInspectionCard(
                        context,
                        item,
                        isTamil,
                        isDark,
                        lang,
                      );
                    },
                    childCount: _filteredInspections.length,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildKpiBar(bool isTamil, bool isDark) {
    final total = _allInspections.length;
    final filtered = _filteredInspections.length;

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 12, 16, 4),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.03),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          _buildKpiItem(
            label: isTamil ? 'மொத்த ஆய்வுகள்' : 'Total Inspections',
            value: '$total',
            color: const Color(0xFF0F766E),
            isDark: isDark,
          ),
          Container(
            height: 28,
            width: 1,
            color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
          ),
          _buildKpiItem(
            label: isTamil ? 'வடிகட்டப்பட்டது' : 'Filtered Records',
            value: '$filtered',
            color: const Color(0xFF2563EB),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildKpiItem({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? Colors.white60 : Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildFilterCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    String lang,
    AppConfigModel? config,
    List<CompostInspectionStatusOption> statusOptions,
  ) {
    final districts = config?.districts ?? [];
    final blocks = (config?.blocks ?? []).where((b) {
      if (_selectedDistrictCode == null) return true;
      return b.districtCode == _selectedDistrictCode;
    }).toList();
    final panchayats = (config?.panchayats ?? []).where((p) {
      if (_selectedBlockCode == null) return true;
      return p.blockCode == _selectedBlockCode;
    }).toList();

    return Container(
      margin: const EdgeInsets.fromLTRB(16, 6, 16, 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil ? 'வடிகட்டிகள் (Filters)' : 'Filter Operations',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F766E),
                ),
              ),
              TextButton(
                onPressed: _resetFilters,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  isTamil ? 'அனைத்தும் மீட்டமை' : 'Reset All',
                  style: const TextStyle(fontSize: 11, color: Colors.redAccent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // District & Block Row
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedDistrictCode,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isTamil ? 'மாவட்டம்' : 'District',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(
                        isTamil ? 'அனைத்து மாவட்டங்கள்' : 'All Districts',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    ...districts.map((d) {
                      return DropdownMenuItem(
                        value: d.districtCode,
                        child: Text(
                          d.getName(lang),
                          style: const TextStyle(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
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
                  decoration: InputDecoration(
                    labelText: isTamil ? 'வட்டாரம்' : 'Block',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(
                        isTamil ? 'அனைத்து வட்டாரங்கள்' : 'All Blocks',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    ...blocks.map((b) {
                      return DropdownMenuItem(
                        value: b.blockCode,
                        child: Text(
                          b.getName(lang),
                          style: const TextStyle(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _selectedBlockCode = val;
                      _selectedPanchayatCode = null;
                    });
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Panchayat & Status Row
          Row(
            children: [
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedPanchayatCode,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isTamil ? 'ஊராட்சி' : 'Panchayat',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(
                        isTamil ? 'அனைத்து ஊராட்சிகள்' : 'All Panchayats',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    ...panchayats.map((p) {
                      return DropdownMenuItem(
                        value: p.panchayatCode,
                        child: Text(
                          p.getName(lang),
                          style: const TextStyle(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                  ],
                  onChanged: (val) {
                    setState(() => _selectedPanchayatCode = val);
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedInspectionStatus,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isTamil ? 'ஆய்வு நிலை' : 'Status',
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  items: [
                    DropdownMenuItem(
                      value: null,
                      child: Text(
                        isTamil ? 'அனைத்து நிலைகளும்' : 'All Statuses',
                        style: const TextStyle(fontSize: 11),
                      ),
                    ),
                    ...statusOptions.map((s) {
                      return DropdownMenuItem(
                        value: s.code,
                        child: Text(
                          s.getName(isTamil),
                          style: const TextStyle(fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                  ],
                  onChanged: (val) {
                    setState(() => _selectedInspectionStatus = val);
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Date presets row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _buildPresetChip(isTamil ? 'அனைத்தும்' : 'All Dates', 'all'),
                const SizedBox(width: 6),
                _buildPresetChip(isTamil ? 'இன்று' : 'Today', 'today'),
                const SizedBox(width: 6),
                _buildPresetChip(isTamil ? 'நேற்று' : 'Yesterday', 'yesterday'),
                const SizedBox(width: 6),
                _buildPresetChip(isTamil ? 'கடந்த 7 நாட்கள்' : 'Last 7 Days', '7days'),
                const SizedBox(width: 6),
                _buildPresetChip(isTamil ? 'இந்த மாதம்' : 'This Month', 'month'),
              ],
            ),
          ),
          const SizedBox(height: 10),

          // Apply button
          ElevatedButton.icon(
            onPressed: () => _fetchInspections(),
            icon: const Icon(Icons.filter_alt_rounded, size: 16),
            label: Text(
              isTamil ? 'வடிகட்டிகளைப் பயன்படுத்துக' : 'Apply Filters',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 8),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresetChip(String label, String preset) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 10)),
      padding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
      onPressed: () => _setPresetDate(preset),
    );
  }

  Widget _buildInspectionCard(
    BuildContext context,
    CompostUnitInspectionEntity item,
    bool isTamil,
    bool isDark,
    String lang,
  ) {
    final compostName = item.operation?.compostUnit?.compostName ??
        (item.operationId != null ? 'Compost Operation #${item.operationId}' : 'Compost Unit');
    final unitCode = item.operation?.compostUnit?.compostUnitId;
    final panchayat = item.operation?.getPanchayatName(lang) ?? '';
    final block = item.operation?.getBlockName(lang) ?? '';
    final district = item.operation?.getDistrictName(lang) ?? '';
    final statusColor = _getStatusColor(item.inspectionStatus);
    final totalWeight = item.operation?.totalWeightKg;
    final officerName = item.user?.name ?? 'Inspection Officer';

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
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
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header: Compost Unit Name & Status Chip
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.08),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Icon(Icons.compost_rounded, size: 18, color: statusColor),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              compostName,
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                            if (unitCode != null && unitCode.isNotEmpty)
                              Text(
                                unitCode,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: isDark ? Colors.white60 : Colors.grey[600],
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),

                // Status Pill
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: statusColor,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.formattedStatus,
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

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location row
                if (panchayat.isNotEmpty || block.isNotEmpty) ...[
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 14,
                        color: Colors.grey,
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          '$panchayat, $block, $district',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white70 : Colors.grey[700],
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                ],

                // Grid of inspection date, officer, and operation weight (Wrap to prevent overflow on narrow screens)
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  runSpacing: 6,
                  spacing: 10,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    // Date
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.calendar_today_outlined,
                          size: 13,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 4),
                        Text(
                          item.formattedInspectionDate,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: isDark ? Colors.white70 : Colors.grey[800],
                          ),
                        ),
                      ],
                    ),

                    // Officer
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(
                          Icons.person_outline,
                          size: 14,
                          color: Color(0xFF0F766E),
                        ),
                        const SizedBox(width: 4),
                        Text(
                          officerName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F766E),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),

                    // Operation Weight
                    if (totalWeight != null && totalWeight.isNotEmpty)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F766E).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          '$totalWeight kg',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F766E),
                          ),
                        ),
                      ),
                  ],
                ),

                // Remarks
                if (item.remarks != null && item.remarks!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.notes_rounded,
                          size: 14,
                          color: Colors.grey,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.remarks!,
                            style: TextStyle(
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                              color: isDark ? Colors.white70 : Colors.grey[700],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // Photo preview
                if (item.photoUrl != null && item.photoUrl!.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  InkWell(
                    onTap: () => _openPhotoPreview(context, item.photoUrl!),
                    borderRadius: BorderRadius.circular(8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Stack(
                        alignment: Alignment.bottomRight,
                        children: [
                          Image.network(
                            item.photoUrl!,
                            height: 120,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            loadingBuilder: (_, child, progress) {
                              if (progress == null) return child;
                              return Container(
                                height: 120,
                                color: Colors.grey[200],
                                alignment: Alignment.center,
                                child: const CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              );
                            },
                            errorBuilder: (_, __, ___) => Container(
                              height: 60,
                              color: Colors.grey[200],
                              alignment: Alignment.center,
                              child: const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.all(4),
                            margin: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: Colors.black54,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: const Icon(
                              Icons.fullscreen_rounded,
                              size: 16,
                              color: Colors.white,
                            ),
                          ),
                        ],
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
