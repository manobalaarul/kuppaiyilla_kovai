import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/mcc_operation_entity.dart';
import '../bloc/mcc_operations_bloc.dart';
import 'add_mcc_operation_sheet.dart';
import 'mcc_inspections_list_screen.dart';
import '../../../pit_master/presentation/pages/pit_master_list_screen.dart';

class MccOperationsListScreen extends StatefulWidget {
  final bool isEmbedded;

  const MccOperationsListScreen({super.key, this.isEmbedded = false});

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<MccOperationsBloc>(),
          child: const MccOperationsListScreen(),
        ),
      ),
    );
  }

  @override
  State<MccOperationsListScreen> createState() =>
      _MccOperationsListScreenState();
}

class _MccOperationsListScreenState extends State<MccOperationsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  // Filter Panel Visibility
  bool _isFilterExpanded = true;

  // Filter Form State
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  dynamic _selectedMccId;
  String _selectedReceiptStatus = 'ALL';
  int? _selectedPitNumber;
  DateTime? _fromDate;
  DateTime? _toDate;
  String _selectedQuickPreset = 'ALL';

  @override
  void initState() {
    super.initState();
    context.read<MccOperationsBloc>().add(const LoadMccOperationsRequested());
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd-MM-yyyy').format(dt);
    } catch (_) {
      return raw.split('T').first;
    }
  }

  void _onQuickPresetChanged(String? val) {
    if (val == null) return;
    setState(() {
      _selectedQuickPreset = val;
      final now = DateTime.now();
      switch (val) {
        case 'TODAY':
          _fromDate = DateTime(now.year, now.month, now.day);
          _toDate = DateTime(now.year, now.month, now.day);
          break;
        case 'YESTERDAY':
          final y = now.subtract(const Duration(days: 1));
          _fromDate = DateTime(y.year, y.month, y.day);
          _toDate = DateTime(y.year, y.month, y.day);
          break;
        case 'THIS_WEEK':
          _fromDate = now.subtract(Duration(days: now.weekday - 1));
          _toDate = DateTime(now.year, now.month, now.day);
          break;
        case 'THIS_MONTH':
          _fromDate = DateTime(now.year, now.month, 1);
          _toDate = DateTime(now.year, now.month, now.day);
          break;
        case 'ALL':
        default:
          _fromDate = null;
          _toDate = null;
          break;
      }
    });
  }

  Future<void> _pickDate({required bool isFrom}) async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: (isFrom ? _fromDate : _toDate) ?? now,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        if (isFrom) {
          _fromDate = picked;
        } else {
          _toDate = picked;
        }
        _selectedQuickPreset = 'CUSTOM';
      });
    }
  }

  void _applyFilters() {
    final filter = MccOperationFilter(
      districtCode: _selectedDistrictCode,
      blockCode: _selectedBlockCode,
      panchayatCode: _selectedPanchayatCode,
      mccId: _selectedMccId,
      receiptStatus: _selectedReceiptStatus != 'ALL'
          ? _selectedReceiptStatus
          : null,
      pitNumber: _selectedPitNumber,
      fromDate: _fromDate != null
          ? DateFormat('yyyy-MM-dd').format(_fromDate!)
          : null,
      toDate: _toDate != null
          ? DateFormat('yyyy-MM-dd').format(_toDate!)
          : null,
      tableType: context.read<MccOperationsBloc>().state.activeTab == 0
          ? 'incoming'
          : 'processed',
      quickPreset: _selectedQuickPreset,
    );

    context.read<MccOperationsBloc>().add(
      ApplyMccOperationsFilterEvent(filter),
    );
  }

  void _resetFilters() {
    setState(() {
      _selectedDistrictCode = null;
      _selectedBlockCode = null;
      _selectedPanchayatCode = null;
      _selectedMccId = null;
      _selectedReceiptStatus = 'ALL';
      _selectedPitNumber = null;
      _fromDate = null;
      _toDate = null;
      _selectedQuickPreset = 'ALL';
      _searchController.clear();
    });

    context.read<MccOperationsBloc>().add(
      const ResetMccOperationsFilterEvent(),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;
    final lang = isTamil ? 'ta' : 'en';

    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    return BlocConsumer<MccOperationsBloc, MccOperationsState>(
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
            // 1. Collapsible Filter Operations Card
            _buildFilterCard(config, isDark, isTamil, lang),

            // 2. Summary KPI Bar
            _buildSummaryKPIBar(state.summary, isDark, isTamil),

            // 3. Tab Switcher (1. Incoming Compost Transfers vs 2. Waste Processing & Pit Cycles)
            _buildTabsBar(state.activeTab, isDark, isTamil),

            // 4. Search Bar
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 6, 16, 6),
              child: TextField(
                controller: _searchController,
                onChanged: (val) {
                  context.read<MccOperationsBloc>().add(
                    FilterMccOperationsEvent(query: val),
                  );
                },
                decoration: InputDecoration(
                  hintText: isTamil
                      ? 'ஊராட்சி, வட்டம், அலகு, குழி எண் மூலம் தேடவும்...'
                      : 'Search by Panchayat, Block, Unit, Pit, Remarks...',
                  prefixIcon: const Icon(Icons.search, size: 20),
                  suffixIcon: _searchController.text.isNotEmpty
                      ? IconButton(
                          icon: const Icon(Icons.clear, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            context.read<MccOperationsBloc>().add(
                              const FilterMccOperationsEvent(query: ''),
                            );
                          },
                        )
                      : null,
                  filled: true,
                  fillColor: isDark
                      ? AppColors.darkSurface
                      : const Color(0xFFF3F4F6),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(vertical: 8),
                ),
              ),
            ),

            // 5. Active Tab Content
            Expanded(
              child: RefreshIndicator(
                onRefresh: () async {
                  context.read<MccOperationsBloc>().add(
                    const LoadMccOperationsRequested(refresh: true),
                  );
                },
                child: state.isLoading && state.allItems.isEmpty
                    ? const Center(child: CircularProgressIndicator())
                    : state.activeTab == 0
                    ? _buildIncomingTransfersTab(state, lang, isDark, isTamil)
                    : _buildPitCyclesTab(state, lang, isDark, isTamil),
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
                  isTamil ? 'MCC அலகு செயல்பாடுகள்' : 'MCC Unit Operations',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                    color: Colors.white,
                  ),
                ),
                Text(
                  isTamil
                      ? 'நுண் உரம் செயலாக்கம் & குழி சுழற்சிகள்'
                      : 'Micro Compost Centre Processing & Pit Cycles',
                  style: const TextStyle(fontSize: 11, color: Colors.white70),
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.fact_check_rounded, color: Colors.white),
                tooltip: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
                onPressed: () {
                  MccInspectionsListScreen.show(context);
                },
              ),
              IconButton(
                icon: const Icon(Icons.grid_view_rounded, color: Colors.white),
                tooltip: isTamil ? 'குழி மேலாண்மை (Pit Master)' : 'Pit Master',
                onPressed: () {
                  PitMasterListScreen.show(context, mccUnitId: _selectedMccId);
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                tooltip: 'Refresh',
                onPressed: () {
                  context.read<MccOperationsBloc>().add(
                    const LoadMccOperationsRequested(refresh: true),
                  );
                },
              ),
            ],
          ),
          body: content,
          floatingActionButton: state.activeTab == 1
              ? FloatingActionButton.extended(
                  onPressed: () => AddMccOperationSheet.show(context),
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  icon: const Icon(Icons.add),
                  label: Text(
                    isTamil ? 'புதிய சுழற்சி (New Cycle)' : 'Process Stock',
                  ),
                )
              : null,
        );
      },
    );
  }

  /// Builds Filter Operations collapsible card matching web screenshot.
  Widget _buildFilterCard(
    AppConfigModel? config,
    bool isDark,
    bool isTamil,
    String lang,
  ) {
    final districts = config?.districts ?? [];

    final blocks = _selectedDistrictCode == null
        ? (config?.blocks ?? [])
        : (config?.blocks
                  .where((b) => b.districtCode == _selectedDistrictCode)
                  .toList() ??
              []);

    final panchayats = _selectedBlockCode == null
        ? (config?.panchayats ?? [])
        : (config?.panchayats
                  .where((p) => p.blockCode == _selectedBlockCode)
                  .toList() ??
              []);

    final mccUnits = config?.mccUnits.where((m) {
      if (_selectedPanchayatCode != null &&
          m.panchayatCode.isNotEmpty &&
          m.panchayatCode != _selectedPanchayatCode) {
        return false;
      }
      if (_selectedBlockCode != null &&
          m.blockCode.isNotEmpty &&
          m.blockCode != _selectedBlockCode) {
        return false;
      }
      if (_selectedDistrictCode != null &&
          m.districtCode.isNotEmpty &&
          m.districtCode != _selectedDistrictCode) {
        return false;
      }
      return true;
    }).toList() ?? (config?.mccUnits ?? []);

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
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
        children: [
          // Header row with toggle
          InkWell(
            onTap: () => setState(() => _isFilterExpanded = !_isFilterExpanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  Icon(
                    Icons.filter_alt_outlined,
                    size: 18,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isTamil ? 'செயல்பாடுகளை வடிகட்டு' : 'Filter Operations',
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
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
              padding: const EdgeInsets.all(12),
              child: Column(
                children: [
                  // Row 1: District, Block, Panchayat
                  Row(
                    children: [
                      // District Dropdown
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: isTamil ? 'மாவட்டம்' : 'District',
                          value: _selectedDistrictCode,
                          hint: 'All Districts',
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text(
                                'All Districts',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            ...districts.map(
                              (d) => DropdownMenuItem<String>(
                                value: d.districtCode,
                                child: Text(
                                  d.getName(lang),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedDistrictCode = val;
                              _selectedBlockCode = null;
                              _selectedPanchayatCode = null;
                              _selectedMccId = null;
                            });
                          },
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Block Dropdown
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: isTamil ? 'வட்டம்' : 'Block',
                          value: _selectedBlockCode,
                          hint: 'All Blocks',
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text(
                                'All Blocks',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            ...blocks.map(
                              (b) => DropdownMenuItem<String>(
                                value: b.blockCode,
                                child: Text(
                                  b.getName(lang),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedBlockCode = val;
                              _selectedPanchayatCode = null;
                              _selectedMccId = null;
                            });
                          },
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Row 2: Panchayat, MCC Unit
                  Row(
                    children: [
                      // Panchayat Dropdown
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: isTamil ? 'ஊராட்சி' : 'Panchayat',
                          value: _selectedPanchayatCode,
                          hint: 'All Panchayats',
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text(
                                'All Panchayats',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            ...panchayats.map(
                              (p) => DropdownMenuItem<String>(
                                value: p.panchayatCode,
                                child: Text(
                                  p.getName(lang),
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedPanchayatCode = val;
                              _selectedMccId = null;
                            });
                          },
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // MCC Unit Dropdown
                      Expanded(
                        child: _buildFilterDropdown<dynamic>(
                          label: isTamil ? 'MCC அலகு' : 'MCC Unit',
                          value: _selectedMccId,
                          hint: 'All MCC Units',
                          items: [
                            const DropdownMenuItem<dynamic>(
                              value: null,
                              child: Text(
                                'All MCC Units',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            ...mccUnits.map(
                              (m) => DropdownMenuItem<dynamic>(
                                value: m.id,
                                child: Text(
                                  m.displayName,
                                  style: const TextStyle(fontSize: 11),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedMccId = val),
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Row 3: Pit Number & Quick Preset
                  Row(
                    children: [
                      // Pit Number Dropdown (1-14)
                      Expanded(
                        child: _buildFilterDropdown<int>(
                          label: isTamil ? 'குழி எண்' : 'Pit Number',
                          value: _selectedPitNumber,
                          hint: 'All Pits (1-14)',
                          items: [
                            const DropdownMenuItem<int>(
                              value: null,
                              child: Text(
                                'All Pits (1-14)',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            ...List.generate(14, (i) => i + 1).map(
                              (p) => DropdownMenuItem<int>(
                                value: p,
                                child: Text(
                                  'Pit $p',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedPitNumber = val),
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Quick Preset Dropdown
                      Expanded(
                        child: _buildFilterDropdown<String>(
                          label: isTamil ? 'விரைவு தேர்வு' : 'Quick Preset',
                          value: _selectedQuickPreset,
                          hint: 'All Dates',
                          items: const [
                            DropdownMenuItem(
                              value: 'ALL',
                              child: Text(
                                'All Dates',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'TODAY',
                              child: Text(
                                'Today',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'YESTERDAY',
                              child: Text(
                                'Yesterday',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'THIS_WEEK',
                              child: Text(
                                'This Week',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                            DropdownMenuItem(
                              value: 'THIS_MONTH',
                              child: Text(
                                'This Month',
                                style: TextStyle(fontSize: 11),
                              ),
                            ),
                          ],
                          onChanged: _onQuickPresetChanged,
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Row 4: Dates
                  Row(
                    children: [
                      // From Date
                      Expanded(
                        child: _buildDateButton(
                          label: isTamil ? 'தொடக்க தேதி' : 'From Date',
                          date: _fromDate,
                          onTap: () => _pickDate(isFrom: true),
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 8),

                      // To Date
                      Expanded(
                        child: _buildDateButton(
                          label: isTamil ? 'முடிவு தேதி' : 'To Date',
                          date: _toDate,
                          onTap: () => _pickDate(isFrom: false),
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Action Buttons: Apply Filters & Reset
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _resetFilters,
                        icon: const Icon(Icons.refresh, size: 14),
                        label: Text(
                          isTamil ? 'மீட்டமைக்க' : 'Reset',
                          style: const TextStyle(fontSize: 11),
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: isDark
                              ? Colors.white70
                              : Colors.grey[700],
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: _applyFilters,
                        icon: const Icon(Icons.search, size: 14),
                        label: Text(
                          isTamil ? 'வடிகட்டுக' : 'Apply Filters',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(
                            0xFF0284C7,
                          ), // Blue matching web
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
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
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : const Color(0xFF4B5563),
          ),
        ),
        const SizedBox(height: 4),
        Container(
          height: 36,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : const Color(0xFFF9FAFB),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isDark
                  ? AppColors.darkCardBorder
                  : const Color(0xFFD1D5DB),
            ),
          ),
          child: DropdownButtonHideUnderline(
            child: DropdownButton<T>(
              value: value,
              isExpanded: true,
              dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
              items: items,
              onChanged: onChanged,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildDateButton({
    required String label,
    required DateTime? date,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : const Color(0xFF4B5563),
          ),
        ),
        const SizedBox(height: 4),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(6),
          child: Container(
            height: 36,
            padding: const EdgeInsets.symmetric(horizontal: 8),
            decoration: BoxDecoration(
              color: isDark
                  ? AppColors.darkBackground
                  : const Color(0xFFF9FAFB),
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isDark
                    ? AppColors.darkCardBorder
                    : const Color(0xFFD1D5DB),
              ),
            ),
            child: Row(
              children: [
                Icon(
                  Icons.calendar_today_outlined,
                  size: 12,
                  color: Colors.grey[600],
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    date != null
                        ? DateFormat('dd-MM-yyyy').format(date)
                        : 'dd-mm-yyyy',
                    style: TextStyle(
                      fontSize: 11,
                      color: date != null
                          ? (isDark ? Colors.white : Colors.black87)
                          : Colors.grey,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  /// Builds Stock Summary KPI bar from the response JSON summary.
  Widget _buildSummaryKPIBar(
    MccOperationsSummary summary,
    bool isDark,
    bool isTamil,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: _buildKPISlot(
              label: isTamil ? 'உள்வரும் இருப்பு' : 'Incoming Stock',
              value: '${summary.totalIncomingStock.toStringAsFixed(1)} kg',
              icon: Icons.move_to_inbox_outlined,
              color: const Color(0xFF0284C7),
            ),
          ),
          Container(height: 28, width: 1, color: Colors.grey[300]),
          Expanded(
            child: _buildKPISlot(
              label: isTamil ? 'செயலாக்கப்பட்ட எடை' : 'Processed Weight',
              value: '${summary.totalProcessedWeight.toStringAsFixed(1)} kg',
              icon: Icons.recycling_outlined,
              color: const Color(0xFF10B981),
            ),
          ),
          Container(height: 28, width: 1, color: Colors.grey[300]),
          Expanded(
            child: _buildKPISlot(
              label: isTamil ? 'கிடைக்கும் இருப்பு' : 'Available Stock',
              value: '${summary.totalAvailableStock.toStringAsFixed(1)} kg',
              icon: Icons.inventory_2_outlined,
              color: const Color(0xFFD97706),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKPISlot({
    required String label,
    required String value,
    required IconData icon,
    required Color color,
  }) {
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(fontSize: 10, color: Colors.grey),
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  /// Builds the 2 Main Tabs matching the web portal screenshot.
  Widget _buildTabsBar(int activeTab, bool isDark, bool isTamil) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFE2E8F0),
        borderRadius: BorderRadius.circular(10),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          // Tab 1: Incoming Compost Transfers
          Expanded(
            child: InkWell(
              onTap: () {
                context.read<MccOperationsBloc>().add(
                  const SwitchMccOperationsTabEvent(0),
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: activeTab == 0
                      ? (isDark ? AppColors.darkSurface : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: activeTab == 0
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.swap_horiz_rounded,
                      size: 15,
                      color: activeTab == 0 ? AppColors.primary : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isTamil
                            ? '1. உர பரிமாற்றங்கள்'
                            : '1. Incoming Transfers',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: activeTab == 0
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: activeTab == 0
                              ? AppColors.primary
                              : (isDark ? Colors.white60 : Colors.grey[700]),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),

          // Tab 2: MCC Waste Processing & Pit Cycles
          Expanded(
            child: InkWell(
              onTap: () {
                context.read<MccOperationsBloc>().add(
                  const SwitchMccOperationsTabEvent(1),
                );
              },
              borderRadius: BorderRadius.circular(8),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 8),
                decoration: BoxDecoration(
                  color: activeTab == 1
                      ? (isDark ? AppColors.darkSurface : Colors.white)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: activeTab == 1
                      ? [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.05),
                            blurRadius: 4,
                            offset: const Offset(0, 1),
                          ),
                        ]
                      : null,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.settings_backup_restore_rounded,
                      size: 15,
                      color: activeTab == 1 ? AppColors.primary : Colors.grey,
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Text(
                        isTamil ? '2. குழி சுழற்சிகள்' : '2. Waste Processing',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: activeTab == 1
                              ? FontWeight.bold
                              : FontWeight.w500,
                          color: activeTab == 1
                              ? AppColors.primary
                              : (isDark ? Colors.white60 : Colors.grey[700]),
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  /// Builds Content for Tab 1: Incoming Compost Transfers (Stock Receipts)
  Widget _buildIncomingTransfersTab(
    MccOperationsState state,
    String lang,
    bool isDark,
    bool isTamil,
  ) {
    final items = state.filteredItems;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 80),
      children: [
        // Info Banner matching web screenshot
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: const Color(0xFF0284C7).withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: const Color(0xFF0284C7).withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: Color(0xFF0284C7),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isTamil
                      ? 'உர அலகுகளில் இருந்து அனுப்பப்பட்ட ஈரக் கழிவுகளை சரிபார்க்கவும். ரசீதை உறுதிசெய்து MCC இருப்பில் சேர்க்க YES என்பதைத் தொடவும்.'
                      : 'Review wet waste sent from Compost Units. Click YES to confirm receipt and pool it into MCC available stock.',
                  style: const TextStyle(
                    fontSize: 11.5,
                    color: Color(0xFF0369A1),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (items.isEmpty)
          _buildEmptyState(
            isDark: isDark,
            isTamil: isTamil,
            title: isTamil
                ? 'உள்வரும் பரிமாற்றங்கள் எதுவும் இல்லை'
                : 'No Incoming Compost Transfers Found',
            subtitle: isTamil
                ? 'உர அலகிலிருந்து MCC அலகுக்கு கழிவுகள் ஒதுக்கப்படும் போது இங்கு தோன்றும்'
                : 'Transfers allocated from Compost Units to this MCC will appear here',
          )
        else
          ...items.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final item = entry.value;
            return _buildIncomingTransferCard(
              item: item,
              index: idx,
              lang: lang,
              isDark: isDark,
              isTamil: isTamil,
            );
          }),
      ],
    );
  }

  Widget _buildIncomingTransferCard({
    required MccOperationEntity item,
    required int index,
    required String lang,
    required bool isDark,
    required bool isTamil,
  }) {
    final isPending = item.receiptStatus?.toLowerCase() != 'confirmed';
    final weight = item.weightReceived ?? item.totalWeight;

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Top Bar: S.No, Date & Status Badge
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 7,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '#$index',
                    style: const TextStyle(
                      fontSize: 10.5,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatDate(item.transferDate ?? item.machineDate),
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? Colors.white60 : Colors.grey[600],
                  ),
                ),
                const Spacer(),

                // Receipt Status Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: isPending
                        ? const Color(0xFFFEF3C7)
                        : const Color(0xFFD1FAE5),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isPending
                          ? const Color(0xFFFDE68A)
                          : const Color(0xFFA7F3D0),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isPending
                            ? Icons.timelapse_rounded
                            : Icons.check_circle_rounded,
                        size: 11,
                        color: isPending
                            ? const Color(0xFFD97706)
                            : const Color(0xFF047857),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isPending
                            ? (isTamil
                                  ? 'உறுதிப்படுத்தல் நிலுவையில் உள்ளது'
                                  : 'Pending Confirmation')
                            : (isTamil ? 'உறுதி செய்யப்பட்டது' : 'Confirmed'),
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isPending
                              ? const Color(0xFFD97706)
                              : const Color(0xFF047857),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Source Compost Unit -> Target MCC Unit Row
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Source Compost Unit',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF0284C7,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.sourceCompostUnitName ?? 'Compost Pit Source',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0284C7),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 6, vertical: 10),
                  child: Icon(
                    Icons.arrow_forward_rounded,
                    size: 14,
                    color: Colors.grey,
                  ),
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Target MCC Unit',
                        style: TextStyle(fontSize: 10, color: Colors.grey),
                      ),
                      const SizedBox(height: 2),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(
                            0xFF0F766E,
                          ).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          item.displayMccName,
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F766E),
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Location hierarchy
            Row(
              children: [
                Icon(
                  Icons.location_on_outlined,
                  size: 13,
                  color: AppColors.primary,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    '${item.getPanchayatName(lang)}, ${item.getBlockName(lang)}, ${item.getDistrictName(lang)}',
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
            const SizedBox(height: 10),
            const Divider(height: 1),
            const SizedBox(height: 8),

            // Bottom Action Row: Weight & Received? YES / NO
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTamil ? 'பெறப்பட்ட எடை' : 'Weight Received',
                      style: const TextStyle(fontSize: 10, color: Colors.grey),
                    ),
                    Text(
                      '${weight.toStringAsFixed(2)} kg',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),

                if (isPending) ...[
                  Row(
                    children: [
                      const Text(
                        'Received?',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // YES Button
                      ElevatedButton.icon(
                        onPressed: () {
                          context.read<MccOperationsBloc>().add(
                            ConfirmTransferReceiptEvent(
                              operationId: item.id,
                              isReceived: true,
                              sourceType: item.shedUnitId != null ? 'shed' : 'compost',
                            ),
                          );
                        },
                        icon: const Icon(Icons.check, size: 13),
                        label: const Text(
                          'YES',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF10B981),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                      const SizedBox(width: 6),
                      // NO Button
                      OutlinedButton.icon(
                        onPressed: () {
                          context.read<MccOperationsBloc>().add(
                            ConfirmTransferReceiptEvent(
                              operationId: item.id,
                              isReceived: false,
                              sourceType: item.shedUnitId != null ? 'shed' : 'compost',
                            ),
                          );
                        },
                        icon: const Icon(Icons.close, size: 13),
                        label: const Text('NO', style: TextStyle(fontSize: 11)),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.error,
                          side: const BorderSide(color: AppColors.error),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 6,
                          ),
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                      ),
                    ],
                  ),
                ] else ...[
                  // If Confirmed, Process MCC Stock button
                  ElevatedButton.icon(
                    onPressed: () => AddMccOperationSheet.show(context),
                    icon: const Icon(Icons.settings_outlined, size: 13),
                    label: Text(
                      isTamil ? 'செயலாக்கம் செய்க' : 'Process MCC Stock',
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0284C7),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      minimumSize: Size.zero,
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  /// Builds Content for Tab 2: MCC Waste Processing & Pit Cycles
  Widget _buildPitCyclesTab(
    MccOperationsState state,
    String lang,
    bool isDark,
    bool isTamil,
  ) {
    final items = state.filteredItems;

    return ListView(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 80),
      children: [
        // Top action bar with "+ Process MCC Stock (New Cycle)" button
        Container(
          margin: const EdgeInsets.only(bottom: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil
                    ? 'செயலாக்கப்பட்ட சுழற்சிகள் (${items.length})'
                    : 'Processed Cycles (${items.length})',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : Colors.grey[700],
                ),
              ),
              ElevatedButton.icon(
                onPressed: () => AddMccOperationSheet.show(context),
                icon: const Icon(Icons.add_circle_outline, size: 15),
                label: Text(
                  isTamil
                      ? 'புதிய சுழற்சி துவங்கு'
                      : 'Process MCC Stock (New Cycle)',
                  style: const TextStyle(
                    fontSize: 11.5,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(
                    0xFF047857,
                  ), // Green matching web button
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
        ),

        if (items.isEmpty)
          _buildEmptyState(
            isDark: isDark,
            isTamil: isTamil,
            title: isTamil
                ? 'MCC செயல்பாடுகள் எதுவும் இல்லை'
                : 'No MCC Processed Pit Cycles Found',
            subtitle: isTamil
                ? 'புதிய செயல்பாட்டைப் பதிவு செய்ய மேலே உள்ள பொத்தானைத் தொடவும்'
                : 'Tap Process MCC Stock to record a new processing cycle',
          )
        else
          ...items.asMap().entries.map((entry) {
            final idx = entry.key + 1;
            final item = entry.value;
            return _buildPitCycleCard(
              item: item,
              index: idx,
              lang: lang,
              isDark: isDark,
              isTamil: isTamil,
            );
          }),
      ],
    );
  }

  Widget _buildPitCycleCard({
    required MccOperationEntity item,
    required int index,
    required String lang,
    required bool isDark,
    required bool isTamil,
  }) {
    final hasLock = !item.canEdit || item.lockReason != null;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(11),
              ),
            ),
            child: Row(
              children: [
                // Pit Number Badge
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F766E),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    item.pitNumber != null
                        ? 'Pit #${item.pitNumber}'
                        : 'Entry #$index',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.displayMccName,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  _formatDate(item.machineDate),
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : Colors.grey[600],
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
                Row(
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 13,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        '${item.getPanchayatName(lang)}, ${item.getBlockName(lang)}, ${item.getDistrictName(lang)}',
                        style: TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white70 : Colors.grey[700],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Weights grid
                Row(
                  children: [
                    Expanded(
                      child: _buildWeightTile(
                        label: isTamil ? 'குழி எடை' : 'Pit Weight',
                        value:
                            '${(item.pitWeightEntry ?? item.totalWeight).toStringAsFixed(1)} kg',
                        bgColor: const Color(0xFF0F766E).withValues(alpha: 0.1),
                        textColor: const Color(0xFF0F766E),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _buildWeightTile(
                        label: isTamil ? 'கொட்டகை' : 'Shed Weight',
                        value: '${item.shedWeight.toStringAsFixed(1)} kg',
                        bgColor: const Color(0xFF10B981).withValues(alpha: 0.1),
                        textColor: const Color(0xFF047857),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: _buildWeightTile(
                        label: isTamil ? 'மீதம்' : 'Balance',
                        value: '${item.balanceWeight.toStringAsFixed(1)} kg',
                        bgColor: const Color(0xFFD97706).withValues(alpha: 0.1),
                        textColor: const Color(0xFFB45309),
                      ),
                    ),
                  ],
                ),

                // Photos & Pit Photos Preview (if any)
                if (item.photos.isNotEmpty || item.pitPhotos.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 48,
                    child: ListView(
                      scrollDirection: Axis.horizontal,
                      children: [
                        ...item.photos.map((url) => _buildPhotoThumb(url)),
                        ...item.pitPhotos.map((url) => _buildPhotoThumb(url)),
                      ],
                    ),
                  ),
                ],

                // Lock Reason Banner (if locked)
                if (hasLock && item.lockReason != null) ...[
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF3C7),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: const Color(0xFFFDE68A)),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.lock_outline,
                          size: 13,
                          color: Color(0xFFB45309),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            item.lockReason!,
                            style: const TextStyle(
                              fontSize: 10.5,
                              color: Color(0xFF92400E),
                            ),
                          ),
                        ),
                      ],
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
                    // View Button
                    IconButton(
                      icon: Icon(
                        Icons.visibility_outlined,
                        size: 18,
                        color: AppColors.primary,
                      ),
                      tooltip: 'View Details',
                      onPressed: () => _showDetailsDialog(item, lang, isDark),
                    ),

                    // Edit Button (only if canEdit is true)
                    if (item.canEdit) ...[
                      const SizedBox(width: 4),
                      IconButton(
                        icon: const Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: Color(0xFFD97706),
                        ),
                        tooltip: 'Edit Operation',
                        onPressed: () => AddMccOperationSheet.show(context),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumb(String url) {
    return Container(
      margin: const EdgeInsets.only(right: 6),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(6),
        child: Image.network(
          url,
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
                child: CircularProgressIndicator(strokeWidth: 2),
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
      ),
    );
  }

  Widget _buildWeightTile({
    required String label,
    required String value,
    required Color bgColor,
    required Color textColor,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 10,
              fontWeight: FontWeight.w500,
              color: textColor.withValues(alpha: 0.8),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState({
    required bool isDark,
    required bool isTamil,
    required String title,
    required String subtitle,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.factory_outlined,
              size: 52,
              color: isDark ? Colors.white24 : Colors.grey[400],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : const Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 6),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white38 : Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _showDetailsDialog(MccOperationEntity item, String lang, bool isDark) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
        title: Text(
          item.pitNumber != null
              ? 'Pit #${item.pitNumber} Operations'
              : 'MCC Operation #${item.id}',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'MCC Unit: ${item.displayMccName}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 4),
              Text(
                'Location: ${item.getPanchayatName(lang)}, ${item.getBlockName(lang)}, ${item.getDistrictName(lang)}',
              ),
              const SizedBox(height: 4),
              Text('Date: ${_formatDate(item.machineDate)}'),
              const SizedBox(height: 8),
              Text(
                'Pit Entry: ${(item.pitWeightEntry ?? item.totalWeight).toStringAsFixed(2)} kg',
              ),
              Text('Shed Weight: ${item.shedWeight.toStringAsFixed(2)} kg'),
              Text(
                'Balance Weight: ${item.balanceWeight.toStringAsFixed(2)} kg',
              ),
              if (item.lockReason != null) ...[
                const SizedBox(height: 8),
                Text(
                  'Lock Reason: ${item.lockReason}',
                  style: const TextStyle(color: Color(0xFFD97706)),
                ),
              ],
              if (item.remarks != null && item.remarks!.isNotEmpty) ...[
                const SizedBox(height: 8),
                Text('Remarks: ${item.remarks}'),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
