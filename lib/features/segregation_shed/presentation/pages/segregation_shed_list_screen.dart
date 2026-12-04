import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/segregation_shed_operation_entity.dart';
import '../bloc/segregation_shed_bloc.dart';
import '../widgets/waste_allocation_master_sheet.dart';
import 'edit_segregation_shed_screen.dart';

class SegregationShedListScreen extends StatefulWidget {
  final bool isEmbedded;

  const SegregationShedListScreen({super.key, this.isEmbedded = false});

  @override
  State<SegregationShedListScreen> createState() =>
      _SegregationShedListScreenState();
}

class _SegregationShedListScreenState extends State<SegregationShedListScreen> {
  final TextEditingController _searchController = TextEditingController();
  bool _isFilterExpanded = false;

  String? _filterDistrictCode;
  String? _filterBlockCode;
  String? _filterPanchayatCode;
  dynamic _filterShedUnitId;
  String? _filterStatus = 'ALL';
  String? _filterQuickPreset = 'ALL';
  DateTime? _filterFromDate;
  DateTime? _filterToDate;

  @override
  void initState() {
    super.initState();
    context
        .read<SegregationShedBloc>()
        .add(const LoadSegregationShedOperationsRequested(refresh: true));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _applyFilter() {
    final filter = SegregationShedFilter(
      districtCode: _filterDistrictCode,
      blockCode: _filterBlockCode,
      panchayatCode: _filterPanchayatCode,
      shedUnitId: _filterShedUnitId,
      status: _filterStatus == 'ALL' ? null : _filterStatus,
      fromDate: _filterFromDate != null
          ? DateFormat('yyyy-MM-dd').format(_filterFromDate!)
          : null,
      toDate: _filterToDate != null
          ? DateFormat('yyyy-MM-dd').format(_filterToDate!)
          : null,
      quickPreset: _filterQuickPreset == 'ALL' ? null : _filterQuickPreset,
    );

    context
        .read<SegregationShedBloc>()
        .add(ApplySegregationShedFilterEvent(filter));
  }

  void _resetFilter() {
    setState(() {
      _filterDistrictCode = null;
      _filterBlockCode = null;
      _filterPanchayatCode = null;
      _filterShedUnitId = null;
      _filterStatus = 'ALL';
      _filterQuickPreset = 'ALL';
      _filterFromDate = null;
      _filterToDate = null;
      _searchController.clear();
    });
    context
        .read<SegregationShedBloc>()
        .add(const ResetSegregationShedFilterEvent());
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
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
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

  void _confirmDelete(
    BuildContext context,
    SegregationShedOperationEntity item,
  ) {
    if (!item.canDelete) {
      showDialog(
        context: context,
        builder: (ctx) => AlertDialog(
          title: const Text('Cannot Delete Operation'),
          content: Text(
            item.deleteLockReason ??
                'Waste received from Compost Unit cannot be deleted from Segregation Shed.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('OK'),
            ),
          ],
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete Segregation Shed Operation'),
        content: Text(
          'Are you sure you want to delete operation #${item.id} for ${item.displayName}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context
                  .read<SegregationShedBloc>()
                  .add(DeleteSegregationShedOperationRequested(item.id));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = isTamil ? 'ta' : 'en';

    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    return BlocConsumer<SegregationShedBloc, SegregationShedState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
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
        final items = state.filteredItems;
        final summary = state.summary;

        return Scaffold(
          backgroundColor: isDark
              ? AppColors.darkBackground
              : const Color(0xFFF4F6F9),
          appBar: widget.isEmbedded
              ? null
              : AppBar(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTamil
                            ? 'பிரித்தல் கொட்டகை செயல்பாடுகள்'
                            : 'Segregation Shed Operations',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        isTamil
                            ? 'கழிவு பிரித்தல் & இரண்டாம் நிலை பரிமாற்றம்'
                            : 'Waste Segregation & Secondary Transfer',
                        style: const TextStyle(
                          fontSize: 10,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: 'Waste Allocation Rules',
                      icon: const Icon(Icons.rule_folder_rounded, color: Colors.white),
                      onPressed: () {
                        WasteAllocationMasterSheet.show(
                          context,
                          initialModule: 'segregation',
                        );
                      },
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: () {
                        context.read<SegregationShedBloc>().add(
                              const LoadSegregationShedOperationsRequested(
                                refresh: true,
                              ),
                            );
                      },
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: const Color(0xFF16A34A),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_rounded),
            label: Text(
              isTamil ? 'புதிய பதிவு' : 'Record Shed Operation',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            onPressed: () {
              EditSegregationShedScreen.show(context);
            },
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context.read<SegregationShedBloc>().add(
                    const LoadSegregationShedOperationsRequested(
                      refresh: true,
                    ),
                  );
            },
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
              children: [
                // Top 3 KPI Summary Cards (Matching Web Screenshot)
                _buildSummaryCards(summary, isDark, isTamil),
                const SizedBox(height: 12),

                // Collapsible Filter Operations Card
                _buildFilterCard(config, isDark, isTamil, lang),
                const SizedBox(height: 12),

                // Section Title & Search Bar
                _buildHeaderAndSearch(items.length, isDark, isTamil),
                const SizedBox(height: 12),

                // List Items
                if (state.isLoading && items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (items.isEmpty)
                  _buildEmptyState(isDark, isTamil)
                else
                  ...items.asMap().entries.map((entry) {
                    final index = entry.key;
                    final item = entry.value;
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _buildShedCard(
                        context: context,
                        sNo: index + 1,
                        item: item,
                        isDark: isDark,
                        lang: lang,
                        isTamil: isTamil,
                      ),
                    );
                  }),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSummaryCards(
    SegregationShedSummary summary,
    bool isDark,
    bool isTamil,
  ) {
    return LayoutBuilder(
      builder: (context, constraints) {
        return Row(
          children: [
            // Received
            Expanded(
              child: _buildMetricTile(
                title: '${summary.totalReceivedWeight.toStringAsFixed(2)} kg',
                subtitle: isTamil ? 'பெறப்பட்டது' : 'Received',
                badgeText: 'Received',
                badgeColor: const Color(0xFF16A34A),
                icon: Icons.inventory_2_outlined,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 8),

            // Transferred
            Expanded(
              child: _buildMetricTile(
                title: '${summary.totalMovedWeight.toStringAsFixed(2)} kg',
                subtitle: isTamil ? 'பரிமாற்றப்பட்டது' : 'Transferred',
                badgeText: 'Transferred',
                badgeColor: const Color(0xFFD97706),
                icon: Icons.local_shipping_outlined,
                isDark: isDark,
              ),
            ),
            const SizedBox(width: 8),

            // Shed Balance
            Expanded(
              child: _buildMetricTile(
                title: '${summary.totalBalanceWeight.toStringAsFixed(2)} kg',
                subtitle: isTamil ? 'கொட்டகை இருப்பு' : 'Shed Balance',
                badgeText: 'Balance',
                badgeColor: const Color(0xFF0284C7),
                icon: Icons.account_balance_wallet_outlined,
                isDark: isDark,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildMetricTile({
    required String title,
    required String subtitle,
    required String badgeText,
    required Color badgeColor,
    required IconData icon,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(icon, size: 16, color: badgeColor),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            title,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF0F172A),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildFilterCard(
    AppConfigModel? config,
    bool isDark,
    bool isTamil,
    String lang,
  ) {
    final districts = config?.districts ?? [];
    final blocks = (config?.blocks ?? [])
        .where((b) => b.districtCode == _filterDistrictCode)
        .toList();
    final panchayats = (config?.panchayats ?? [])
        .where((p) => p.blockCode == _filterBlockCode)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          // Filter Header Toggle
          InkWell(
            onTap: () => setState(() => _isFilterExpanded = !_isFilterExpanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  const Icon(
                    Icons.filter_alt_outlined,
                    size: 18,
                    color: Color(0xFF0F766E),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isTamil ? 'வடிகட்டி விருப்பங்கள்' : 'Filter Operations',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF0F172A),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    _isFilterExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: Colors.grey,
                  ),
                ],
              ),
            ),
          ),

          if (_isFilterExpanded) ...[
            const Divider(height: 1),
            Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  // District
                  DropdownButtonFormField<String>(
                    value: _filterDistrictCode,
                    decoration: _filterInputDecoration('District', isDark),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All Districts'),
                      ),
                      ...districts.map((d) {
                        return DropdownMenuItem(
                          value: d.districtCode,
                          child: Text('${d.districtCode} - ${d.getName(lang)}'),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _filterDistrictCode = val;
                        _filterBlockCode = null;
                        _filterPanchayatCode = null;
                      });
                    },
                  ),
                  const SizedBox(height: 8),

                  // Block
                  DropdownButtonFormField<String>(
                    value: _filterBlockCode,
                    decoration: _filterInputDecoration('Block', isDark),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All Blocks'),
                      ),
                      ...blocks.map((b) {
                        return DropdownMenuItem(
                          value: b.blockCode,
                          child: Text('${b.blockCode} - ${b.getName(lang)}'),
                        );
                      }),
                    ],
                    onChanged: (val) {
                      setState(() {
                        _filterBlockCode = val;
                        _filterPanchayatCode = null;
                      });
                    },
                  ),
                  const SizedBox(height: 8),

                  // Panchayat
                  DropdownButtonFormField<String>(
                    value: _filterPanchayatCode,
                    decoration: _filterInputDecoration('Panchayat', isDark),
                    items: [
                      const DropdownMenuItem(
                        value: null,
                        child: Text('All Panchayats'),
                      ),
                      ...panchayats.map((p) {
                        return DropdownMenuItem(
                          value: p.panchayatCode,
                          child: Text('${p.panchayatCode} - ${p.getName(lang)}'),
                        );
                      }),
                    ],
                    onChanged: (val) =>
                        setState(() => _filterPanchayatCode = val),
                  ),
                  const SizedBox(height: 8),

                  // Status
                  DropdownButtonFormField<String>(
                    value: _filterStatus,
                    decoration: _filterInputDecoration('Status', isDark),
                    items: const [
                      DropdownMenuItem(value: 'ALL', child: Text('All Statuses')),
                      DropdownMenuItem(value: 'open', child: Text('Open')),
                      DropdownMenuItem(value: 'closed', child: Text('Closed')),
                    ],
                    onChanged: (val) => setState(() => _filterStatus = val),
                  ),
                  const SizedBox(height: 12),

                  // Filter Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton(
                          onPressed: _resetFilter,
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(isTamil ? 'மீட்டமைக்க' : 'Reset'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ElevatedButton(
                          onPressed: _applyFilter,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0F766E),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 10),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(isTamil ? 'வடிகட்டு' : 'Apply Filters'),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildHeaderAndSearch(int count, bool isDark, bool isTamil) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTamil
                      ? 'கொட்டகை செயல்பாடுகள் பட்டியல்'
                      : 'Segregation Shed Operations List',
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${isTamil ? "பதிவுகள்" : "Total Entries"}: $count',
                  style: const TextStyle(fontSize: 11, color: Colors.grey),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        TextField(
          controller: _searchController,
          onChanged: (q) {
            context
                .read<SegregationShedBloc>()
                .add(SearchSegregationShedOperationsEvent(q));
          },
          decoration: InputDecoration(
            hintText: isTamil
                ? 'தேடுக: கொட்டகை, ஊர், வட்டம்...'
                : 'Search shed unit, village, compost...',
            prefixIcon: const Icon(Icons.search, size: 18),
            suffixIcon: _searchController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 16),
                    onPressed: () {
                      _searchController.clear();
                      context.read<SegregationShedBloc>().add(
                            const SearchSegregationShedOperationsEvent(''),
                          );
                    },
                  )
                : null,
            contentPadding:
                const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            isDense: true,
            filled: true,
            fillColor: isDark ? AppColors.darkSurface : Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
              borderSide: BorderSide(
                color: isDark
                    ? AppColors.darkCardBorder
                    : const Color(0xFFE2E8F0),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState(bool isDark, bool isTamil) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 40),
      child: Center(
        child: Column(
          children: [
            Icon(
              Icons.warehouse_outlined,
              size: 56,
              color: isDark ? Colors.white24 : Colors.grey[400],
            ),
            const SizedBox(height: 12),
            Text(
              isTamil
                  ? 'கொட்டகை பதிவுகள் இல்லை'
                  : 'No segregation shed operations found',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildShedCard({
    required BuildContext context,
    required int sNo,
    required SegregationShedOperationEntity item,
    required bool isDark,
    required String lang,
    required bool isTamil,
  }) {
    final distName = item.district?.getName(lang) ?? item.districtCode;
    final blkName = item.block?.getName(lang) ?? item.blockCode;
    final pncName = item.panchayat?.getName(lang) ?? item.panchayatCode;
    final compostName = item.compostUnitName ?? 'N/A';

    final isOpen = item.status.toLowerCase() == 'open';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E).withValues(alpha: 0.08),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              children: [
                // S.No
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F766E),
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    '#$sNo',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 10,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Display Name
                Expanded(
                  child: Text(
                    item.displayName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Status Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: isOpen
                        ? const Color(0xFF16A34A).withValues(alpha: 0.15)
                        : Colors.grey.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    item.status.toUpperCase(),
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: isOpen ? const Color(0xFF16A34A) : Colors.grey[700],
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
                // Location
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 14,
                      color: Color(0xFF0F766E),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '$distName • $blkName • $pncName',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                // Operation Date & Source Compost Unit
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 12,
                      color: Colors.grey,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      item.operationDate.isNotEmpty
                          ? item.operationDate.split('T').first
                          : 'N/A',
                      style: const TextStyle(fontSize: 11, color: Colors.grey),
                    ),
                    const SizedBox(width: 14),
                    const Icon(
                      Icons.eco_outlined,
                      size: 13,
                      color: Color(0xFF16A34A),
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        'Compost: $compostName',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const Divider(height: 16),

                // Waste Received & Dispatched Details
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Waste Received
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'WASTE RECEIVED',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${item.totalWeight} kg',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF16A34A),
                            ),
                          ),
                          Text(
                            'Wet: ${item.wetWasteWeight} | Dry: ${item.dryWasteWeight} | Pl: ${item.plasticWasteWeight}',
                            style: TextStyle(
                              fontSize: 10,
                              color: isDark ? Colors.white60 : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Waste Dispatched
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'WASTE DISPATCHED',
                            style: TextStyle(
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                              color: Colors.grey,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'MCC: ${item.mccWeight} | PWMU: ${item.pwmuWeight}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Balance: ${item.balanceWeight} kg',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0284C7),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Photos & Actions
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Photos preview
                    if (item.photos.isNotEmpty)
                      InkWell(
                        onTap: () => _showImageDialog(
                          context,
                          item.photos.first,
                          'Segregation Shed Photo',
                        ),
                        child: SafeNetworkImage(
                          imageUrl: item.photos.first,
                          width: 38,
                          height: 38,
                          fit: BoxFit.cover,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      )
                    else
                      const Text(
                        'No photos',
                        style: TextStyle(
                          fontSize: 10,
                          color: Colors.grey,
                          fontStyle: FontStyle.italic,
                        ),
                      ),

                    // Actions: View, Edit, Delete
                    Row(
                      children: [
                        IconButton(
                          tooltip: 'View Details',
                          icon: const Icon(
                            Icons.visibility_outlined,
                            size: 18,
                            color: Color(0xFF0284C7),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            EditSegregationShedScreen.show(
                              context,
                              operation: item,
                              isReadOnly: true,
                            );
                          },
                        ),
                        IconButton(
                          tooltip: 'Edit Operation',
                          icon: const Icon(
                            Icons.edit_outlined,
                            size: 18,
                            color: Color(0xFFF59E0B),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            EditSegregationShedScreen.show(
                              context,
                              operation: item,
                              isReadOnly: false,
                            );
                          },
                        ),
                        IconButton(
                          tooltip: item.canDelete
                              ? 'Delete Operation'
                              : (item.deleteLockReason ?? 'Cannot delete'),
                          icon: Icon(
                            item.canDelete
                                ? Icons.delete_outline
                                : Icons.lock_outline,
                            size: 18,
                            color: item.canDelete
                                ? AppColors.error
                                : Colors.grey,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 32,
                            minHeight: 32,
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

  InputDecoration _filterInputDecoration(String label, bool isDark) {
    return InputDecoration(
      labelText: label,
      labelStyle: const TextStyle(fontSize: 11),
      contentPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      isDense: true,
      filled: true,
      fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
    );
  }
}
