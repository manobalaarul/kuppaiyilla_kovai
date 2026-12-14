import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../../core/widgets/inspection_status_selector.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../data/models/hotspot_inspection_model.dart';
import '../../domain/usecases/hotspot_cleaning_usecases.dart';
import 'add_hotspot_inspection_screen.dart';

class HotspotInspectionsListScreen extends StatefulWidget {
  final bool isEmbedded;
  const HotspotInspectionsListScreen({super.key, this.isEmbedded = false});

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const HotspotInspectionsListScreen(),
      ),
    );
  }

  @override
  State<HotspotInspectionsListScreen> createState() =>
      _HotspotInspectionsListScreenState();
}

class _HotspotInspectionsListScreenState
    extends State<HotspotInspectionsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  List<HotspotInspectionItemModel> _allInspections = [];
  List<HotspotInspectionItemModel> _filteredInspections = [];
  HotspotInspectionSummaryModel _summary =
      const HotspotInspectionSummaryModel();

  // Filters
  bool _isFilterExpanded = false;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  dynamic _selectedHotspotId;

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

    try {
      final useCase = di.sl<GetHotspotInspectionsUseCase>();
      final result = await useCase(
        districtCode: _selectedDistrictCode,
        blockCode: _selectedBlockCode,
        panchayatCode: _selectedPanchayatCode,
        hotspotId: _selectedHotspotId,
      );

      if (!mounted) return;

      if (result is Success<Map<String, dynamic>>) {
        final body = result.data;
        final data = body['data'] is Map<String, dynamic>
            ? body['data'] as Map<String, dynamic>
            : body;

        List rawItems = [];
        if (data['items'] is List) {
          rawItems = data['items'] as List;
        } else if (body['items'] is List) {
          rawItems = body['items'] as List;
        }

        final items = rawItems
            .map((e) => HotspotInspectionItemModel.fromJson(
                e as Map<String, dynamic>))
            .toList();

        final summary = data['summary'] is Map<String, dynamic>
            ? HotspotInspectionSummaryModel.fromJson(
                data['summary'] as Map<String, dynamic>)
            : HotspotInspectionSummaryModel(
                total: items.length,
                cleaned: items
                    .where((i) =>
                        i.inspectionStatus.toLowerCase() == 'cleaned')
                    .length,
                needsAttention: items
                    .where((i) =>
                        i.inspectionStatus.toLowerCase() ==
                        'needs_attention')
                    .length,
                notCleaned: items
                    .where((i) =>
                        i.inspectionStatus.toLowerCase() == 'not_cleaned')
                    .length,
              );

        setState(() {
          _isLoading = false;
          _allInspections = items;
          _summary = summary;
          _applySearch();
        });
      } else if (result is FailureResult<Map<String, dynamic>>) {
        setState(() {
          _isLoading = false;
          _errorMessage = result.failure.message;
        });
      }
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _errorMessage = e.toString();
      });
    }
  }

  void _applySearch() {
    final query = _searchController.text.trim().toLowerCase();
    if (query.isEmpty) {
      _filteredInspections = List.from(_allInspections);
    } else {
      _filteredInspections = _allInspections.where((item) {
        final hsCode = item.hotspot?.hotspotCode.toLowerCase() ?? '';
        final street = item.hotspot?.streetName.toLowerCase() ?? '';
        final hab = item.hotspot?.habitationName.toLowerCase() ?? '';
        final officer = item.officer?.name.toLowerCase() ?? '';
        final status = item.inspectionStatus.toLowerCase();
        final remarks = item.remarks?.toLowerCase() ?? '';
        final disp = item.hotspot?.displayName.toLowerCase() ?? '';

        return hsCode.contains(query) ||
            street.contains(query) ||
            hab.contains(query) ||
            officer.contains(query) ||
            status.contains(query) ||
            remarks.contains(query) ||
            disp.contains(query);
      }).toList();
    }
  }

  void _resetFilters() {
    setState(() {
      _selectedDistrictCode = null;
      _selectedBlockCode = null;
      _selectedPanchayatCode = null;
      _selectedHotspotId = null;
      _searchController.clear();
    });
    _fetchInspections();
  }

  void _openPhotoPreview(String url, String title) {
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
                        Flexible(
                          child: Text(
                            title,
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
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
                  InteractiveViewer(
                    child: Image.network(
                      url,
                      fit: BoxFit.contain,
                      errorBuilder: (_, __, ___) => Container(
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
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    final districts = config?.districts ?? [];
    final blocks = _selectedDistrictCode != null
        ? (config?.blocks
                .where((b) => b.districtCode == _selectedDistrictCode)
                .toList() ??
            [])
        : (config?.blocks ?? []);
    final panchayats = _selectedBlockCode != null
        ? (config?.panchayats
                .where((p) => p.blockCode == _selectedBlockCode)
                .toList() ??
            [])
        : (config?.panchayats ?? []);
    final hotspots = config?.hotspots ?? [];

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : AppColors.background,
      appBar: widget.isEmbedded
          ? null
          : AppBar(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
              elevation: 0,
              leading: IconButton(
                tooltip: isTamil ? 'பின்னே' : 'Back',
                icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
                onPressed: () => Navigator.pop(context),
              ),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTamil
                        ? 'ஹாட்ஸ்பாட் ஆய்வுகள்'
                        : 'Hotspot Inspections',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                    ),
                  ),
                  Text(
                    isTamil
                        ? 'குப்பைக் குவிப்பு கள ஆய்வுகள் & புகைப்படங்கள்'
                        : 'Vulnerable garbage hotspot monitoring',
                    style:
                        const TextStyle(fontSize: 11, color: Colors.white70),
                  ),
                ],
              ),
              actions: [
                IconButton(
                  tooltip: 'Filter',
                  icon: Icon(
                    _isFilterExpanded
                        ? Icons.filter_alt
                        : Icons.filter_alt_outlined,
                    color: Colors.white,
                  ),
                  onPressed: () => setState(
                      () => _isFilterExpanded = !_isFilterExpanded),
                ),
                IconButton(
                  tooltip: 'Refresh',
                  icon: const Icon(Icons.refresh, color: Colors.white),
                  onPressed: () => _fetchInspections(refresh: true),
                ),
              ],
            ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_task),
        label: Text(isTamil ? 'புதிய ஆய்வு' : 'New Inspection'),
        onPressed: () async {
          final res = await AddHotspotInspectionScreen.show(context);
          if (res == true) {
            _fetchInspections(refresh: true);
          }
        },
      ),
      body: RefreshIndicator(
        color: AppColors.primary,
        onRefresh: () => _fetchInspections(refresh: true),
        child: Column(
          children: [
            // 1. KPI Summary Cards
            _buildSummaryRow(isTamil, isDark),

            // 2. Expandable Filter Section
            if (_isFilterExpanded)
              _buildFilterSection(
                districts: districts,
                blocks: blocks,
                panchayats: panchayats,
                hotspots: hotspots,
                isTamil: isTamil,
                isDark: isDark,
              ),

            // 3. Search Bar
            Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: 16, vertical: 8),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() => _applySearch()),
                decoration: InputDecoration(
                  hintText: isTamil
                      ? 'ஹாட்ஸ்பாட் குறியீடு, தெரு அல்லது அதிகாரி தேடுக...'
                      : 'Search by hotspot code, street, officer, remarks...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _applySearch());
                          },
                        )
                      : null,
                  filled: true,
                  fillColor:
                      isDark ? AppColors.darkSurface : Colors.white,
                  contentPadding: const EdgeInsets.symmetric(
                      vertical: 0, horizontal: 16),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                ),
              ),
            ),

            // 4. Inspection Items List
            Expanded(
              child: _isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : _errorMessage != null
                      ? _buildErrorView(isTamil)
                      : _filteredInspections.isEmpty
                          ? _buildEmptyView(isTamil, isDark)
                          : ListView.builder(
                              padding: const EdgeInsets.fromLTRB(
                                  16, 4, 16, 80),
                              itemCount: _filteredInspections.length,
                              itemBuilder: (context, index) {
                                final item = _filteredInspections[index];
                                return _buildInspectionCard(
                                    item, isTamil, isDark);
                              },
                            ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSummaryRow(bool isTamil, bool isDark) {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 6),
      child: Row(
        children: [
          _buildStatCard(
            title: isTamil ? 'மொத்தம்' : 'Total',
            count: _summary.total,
            color: const Color(0xFF2563EB),
            isDark: isDark,
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            title: isTamil ? 'சுத்தம்' : 'Cleaned',
            count: _summary.cleaned,
            color: const Color(0xFF15803D),
            isDark: isDark,
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            title: isTamil ? 'கவனம் தேவை' : 'Attention',
            count: _summary.needsAttention,
            color: const Color(0xFFD97706),
            isDark: isDark,
          ),
          const SizedBox(width: 8),
          _buildStatCard(
            title: isTamil ? 'தூய்மையற்றது' : 'Not Clean',
            count: _summary.notCleaned,
            color: const Color(0xFFDC2626),
            isDark: isDark,
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard({
    required String title,
    required int count,
    required Color color,
    required bool isDark,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
        decoration: BoxDecoration(
          color: isDark
              ? color.withValues(alpha: 0.15)
              : color.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Text(
              '$count',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              title,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.black87,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterSection({
    required List<MasterDistrict> districts,
    required List<MasterBlock> blocks,
    required List<MasterPanchayat> panchayats,
    required List<ConfigHotspot> hotspots,
    required bool isTamil,
    required bool isDark,
  }) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color:
              isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil ? 'வடிகட்டிகள்' : 'Filter Inspections',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, fontSize: 13),
              ),
              TextButton(
                onPressed: _resetFilters,
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: Text(
                  isTamil ? 'மீட்டமை' : 'Reset All',
                  style:
                      TextStyle(fontSize: 12, color: AppColors.primary),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // District Dropdown
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedDistrictCode,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isTamil ? 'மாவட்டம்' : 'District',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(
                          isTamil ? 'அனைத்தும்' : 'All Districts',
                          style: const TextStyle(fontSize: 12)),
                    ),
                    ...districts.map(
                      (d) => DropdownMenuItem<String>(
                        value: d.districtCode,
                        child: Text(d.getName(isTamil ? 'ta' : 'en'),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _selectedDistrictCode = val;
                      _selectedBlockCode = null;
                      _selectedPanchayatCode = null;
                    });
                    _fetchInspections();
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Block Dropdown
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedBlockCode,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isTamil ? 'வட்டாரம்' : 'Block',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(
                          isTamil ? 'அனைத்தும்' : 'All Blocks',
                          style: const TextStyle(fontSize: 12)),
                    ),
                    ...blocks.map(
                      (b) => DropdownMenuItem<String>(
                        value: b.blockCode,
                        child: Text(b.getName(isTamil ? 'ta' : 'en'),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() {
                      _selectedBlockCode = val;
                      _selectedPanchayatCode = null;
                    });
                    _fetchInspections();
                  },
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              // Panchayat Dropdown
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedPanchayatCode,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isTamil ? 'ஊராட்சி' : 'Panchayat',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: [
                    DropdownMenuItem<String>(
                      value: null,
                      child: Text(
                          isTamil ? 'அனைத்தும்' : 'All Panchayats',
                          style: const TextStyle(fontSize: 12)),
                    ),
                    ...panchayats.map(
                      (p) => DropdownMenuItem<String>(
                        value: p.panchayatCode,
                        child: Text(p.getName(isTamil ? 'ta' : 'en'),
                            style: const TextStyle(fontSize: 12)),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _selectedPanchayatCode = val);
                    _fetchInspections();
                  },
                ),
              ),
              const SizedBox(width: 8),
              // Hotspot Dropdown
              Expanded(
                child: DropdownButtonFormField<dynamic>(
                  value: _selectedHotspotId,
                  isExpanded: true,
                  decoration: InputDecoration(
                    labelText: isTamil ? 'ஹாட்ஸ்பாட்' : 'Hotspot',
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10, vertical: 8),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8)),
                  ),
                  items: [
                    DropdownMenuItem<dynamic>(
                      value: null,
                      child: Text(
                          isTamil ? 'அனைத்தும்' : 'All Hotspots',
                          style: const TextStyle(fontSize: 12)),
                    ),
                    ...hotspots.map(
                      (h) => DropdownMenuItem<dynamic>(
                        value: h.id,
                        child: Text(
                          '${h.hotspotCode} - ${h.streetName}',
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  ],
                  onChanged: (val) {
                    setState(() => _selectedHotspotId = val);
                    _fetchInspections();
                  },
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInspectionCard(
    HotspotInspectionItemModel item,
    bool isTamil,
    bool isDark,
  ) {
    Color badgeColor = const Color(0xFF15803D);
    Color badgeBg = const Color(0xFFDCFCE7);
    String statusLabel = item.inspectionStatus;

    if (item.statusInfo != null) {
      statusLabel = item.statusInfo!.label.isNotEmpty
          ? item.statusInfo!.label
          : item.inspectionStatus;
      if (item.statusInfo!.color.isNotEmpty) {
        final c = item.statusInfo!.color.replaceFirst('#', '');
        badgeColor = Color(int.tryParse('0xFF$c') ?? 0xFF15803D);
      }
      if (item.statusInfo!.bg.isNotEmpty) {
        final b = item.statusInfo!.bg.replaceFirst('#', '');
        badgeBg = Color(int.tryParse('0xFF$b') ?? 0xFFDCFCE7);
      }
    } else {
      final cfg = ConfigBloc.findInspectionStatus(item.inspectionStatus);
      badgeColor = badgeColorFromConfig(cfg?.badgeColor, item.inspectionStatus);
      badgeBg = badgeColor.withValues(alpha: 0.14);
      if (!isTamil && cfg != null && cfg.value.isNotEmpty) {
        statusLabel = cfg.value;
      } else {
        switch (item.inspectionStatus.toLowerCase()) {
          case 'cleaned':
            statusLabel = isTamil ? 'தூய்மையானது' : 'Cleaned';
            break;
          case 'needs_attention':
            statusLabel = isTamil ? 'கவனம் தேவை' : 'Needs Attention';
            break;
          case 'not_cleaned':
            statusLabel = isTamil ? 'தூய்மையற்றது' : 'Not Cleaned';
            break;
          default:
            statusLabel = cfg?.value ?? item.inspectionStatus;
        }
      }
    }

    final hs = item.hotspot;
    final hsTitle = hs?.displayName.isNotEmpty == true
        ? hs!.displayName
        : (hs?.hotspotCode.isNotEmpty == true
            ? '${hs!.hotspotCode} - ${hs.streetName}'
            : 'Hotspot #${item.hotspotId ?? item.id}');

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark
              ? AppColors.darkCardBorder
              : const Color(0xFFE2E8F0),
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
          // Header: Code / Name & Status Badge
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        hsTitle,
                        style: const TextStyle(
                          fontSize: 14.5,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (hs?.panchayatName.isNotEmpty == true) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            Icon(
                              Icons.location_on_outlined,
                              size: 13,
                              color: isDark
                                  ? Colors.white54
                                  : Colors.grey[600],
                            ),
                            const SizedBox(width: 3),
                            Expanded(
                              child: Text(
                                '${hs!.panchayatName}, ${hs.blockName}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isDark
                                      ? Colors.white54
                                      : Colors.grey[600],
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: badgeBg,
                    borderRadius: BorderRadius.circular(20),
                    border:
                        Border.all(color: badgeColor.withValues(alpha: 0.5)),
                  ),
                  child: Text(
                    statusLabel,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: badgeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          // Details Body
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Inspection Photo Thumbnail
                if (item.photoUrl != null &&
                    item.photoUrl!.isNotEmpty) ...[
                  GestureDetector(
                    onTap: () =>
                        _openPhotoPreview(item.photoUrl!, hsTitle),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        width: 72,
                        height: 72,
                        color: Colors.grey[200],
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            Image.network(
                              item.photoUrl!,
                              width: 72,
                              height: 72,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => const Icon(
                                Icons.broken_image,
                                color: Colors.grey,
                              ),
                            ),
                            Container(
                              color: Colors.black26,
                              child: const Icon(
                                Icons.zoom_in,
                                color: Colors.white,
                                size: 20,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],

                // Information Column
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Date
                      Row(
                        children: [
                          Icon(
                            Icons.calendar_today,
                            size: 13,
                            color: isDark
                                ? Colors.white54
                                : Colors.grey[600],
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.inspectionDateDisplay.isNotEmpty
                                ? item.inspectionDateDisplay
                                : item.inspectionDate,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Officer
                      if (item.officer != null &&
                          item.officer!.name.isNotEmpty) ...[
                        Row(
                          children: [
                            Icon(
                              Icons.badge_outlined,
                              size: 13,
                              color: isDark
                                  ? Colors.white54
                                  : Colors.grey[600],
                            ),
                            const SizedBox(width: 5),
                            Expanded(
                              child: Text(
                                '${isTamil ? 'ஆய்வு அதிகாரி' : 'Officer'}: ${item.officer!.name}',
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.black87,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                      ],

                      // Remarks
                      if (item.remarks != null &&
                          item.remarks!.isNotEmpty) ...[
                        Container(
                          margin: const EdgeInsets.only(top: 4),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.05)
                                : const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white12
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Text(
                            item.remarks!,
                            style: TextStyle(
                              fontSize: 11,
                              fontStyle: FontStyle.italic,
                              color: isDark
                                  ? Colors.white70
                                  : Colors.grey[700],
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                // Edit Button
                IconButton(
                  icon: const Icon(Icons.edit_outlined, size: 20),
                  color: AppColors.primary,
                  onPressed: () async {
                    final res = await AddHotspotInspectionScreen.show(
                      context,
                      initialInspection: item,
                    );
                    if (res == true) {
                      _fetchInspections(refresh: true);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyView(bool isTamil, bool isDark) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.cleaning_services_outlined,
              size: 54,
              color: isDark ? Colors.white30 : Colors.grey[400],
            ),
            const SizedBox(height: 12),
            Text(
              isTamil
                  ? 'ஹாட்ஸ்பாட் ஆய்வுகள் எதுவும் இல்லை'
                  : 'No Hotspot Inspections Found',
              style:
                  const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(
              isTamil
                  ? 'புதிய ஆய்வு பதிவு செய்ய கீழே உள்ள பொத்தானை அழுத்தவும்'
                  : 'Tap the button below to record a new hotspot inspection',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErrorView(bool isTamil) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: AppColors.error),
            const SizedBox(height: 12),
            Text(
              _errorMessage ??
                  (isTamil
                      ? 'பிழை ஏற்பட்டது'
                      : 'Failed to load inspections'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            ElevatedButton(
              onPressed: () => _fetchInspections(refresh: true),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
              ),
              child: Text(isTamil ? 'மீண்டும் முயற்சிக்கவும்' : 'Retry'),
            ),
          ],
        ),
      ),
    );
  }
}
