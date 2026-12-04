import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../compost_operations/domain/entities/compost_operation_entity.dart';
import '../../../compost_operations/domain/repositories/compost_operations_repository.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/vermicompost_operation_entity.dart';
import '../bloc/vermicompost_operations_bloc.dart';
import '../bloc/vermicompost_operations_event.dart';
import '../bloc/vermicompost_operations_state.dart';
import 'add_vermicompost_operation_sheet.dart';
import 'vermicompost_inspections_list_screen.dart';

class VermicompostOperationsListScreen extends StatefulWidget {
  final bool isEmbedded;

  const VermicompostOperationsListScreen({super.key, this.isEmbedded = false});

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<VermicompostOperationsBloc>(),
          child: const VermicompostOperationsListScreen(),
        ),
      ),
    );
  }

  @override
  State<VermicompostOperationsListScreen> createState() =>
      _VermicompostOperationsListScreenState();
}

class _VermicompostOperationsListScreenState
    extends State<VermicompostOperationsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isFilterExpanded = false;

  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  dynamic _selectedVermicompostUnitId;
  String _selectedReceiptStatus = 'ALL';
  int? _selectedPitNumber;
  DateTime? _fromDate;
  DateTime? _toDate;
  String _selectedQuickPreset = 'ALL';

  List<ProcessingUnitOption> _vermicompostUnits = [];
  bool _isLoadingUnits = false;

  Future<void> _loadDistrictUnits(String districtCode) async {
    setState(() => _isLoadingUnits = true);
    try {
      final repo = di.sl<CompostOperationsRepository>();
      final res = await repo.getVermicompostUnits(districtCode);
      if (mounted) {
        setState(() {
          if (res is Success<List<ProcessingUnitOption>>) {
            _vermicompostUnits = res.data;
          }
          _isLoadingUnits = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingUnits = false);
    }
  }

  @override
  void initState() {
    super.initState();
    context.read<VermicompostOperationsBloc>().add(
          const LoadVermicompostOperationsRequested(),
        );

    final configState = context.read<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    final dCode = config?.districts.firstOrNull?.districtCode ?? 'TN04';
    _loadDistrictUnits(dCode);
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
      });
    }
  }

  void _applyFilter() {
    final filter = VermicompostOperationFilter(
      districtCode: _selectedDistrictCode,
      blockCode: _selectedBlockCode,
      panchayatCode: _selectedPanchayatCode,
      vermicompostUnitId: _selectedVermicompostUnitId,
      receiptStatus:
          _selectedReceiptStatus != 'ALL' ? _selectedReceiptStatus : null,
      pitNumber: _selectedPitNumber,
      fromDate: _fromDate != null
          ? DateFormat('yyyy-MM-dd').format(_fromDate!)
          : null,
      toDate:
          _toDate != null ? DateFormat('yyyy-MM-dd').format(_toDate!) : null,
    );

    context.read<VermicompostOperationsBloc>().add(
          LoadVermicompostOperationsRequested(refresh: true, filter: filter),
        );
  }

  void _resetFilter() {
    setState(() {
      _selectedDistrictCode = null;
      _selectedBlockCode = null;
      _selectedPanchayatCode = null;
      _selectedVermicompostUnitId = null;
      _selectedReceiptStatus = 'ALL';
      _selectedPitNumber = null;
      _fromDate = null;
      _toDate = null;
      _selectedQuickPreset = 'ALL';
      _searchController.clear();
    });

    context.read<VermicompostOperationsBloc>().add(
          const LoadVermicompostOperationsRequested(refresh: true),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final lang = isTamil ? 'ta' : 'en';
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    return BlocConsumer<VermicompostOperationsBloc,
        VermicompostOperationsState>(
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
        final content = RefreshIndicator(
          onRefresh: () async {
            context.read<VermicompostOperationsBloc>().add(
                  const LoadVermicompostOperationsRequested(refresh: true),
                );
          },
          child: CustomScrollView(
            slivers: [
              // 3 KPI Cards
              SliverToBoxAdapter(
                child: _buildKpiRow(state.summary, isDark, isTamil),
              ),

              // Filter Panel
              SliverToBoxAdapter(
                child: _buildFilterCard(config, isDark, isTamil, lang),
              ),

              // Two Tabs (1. Incoming Compost Transfers, 2. Vermicompost Processing & Pit Cycles)
              SliverToBoxAdapter(
                child: _buildTabBar(state.activeTab, isDark, isTamil),
              ),

              // Action Bar with "Process Vermicompost Stock" Button
              SliverToBoxAdapter(
                child: _buildActionBar(state, isDark, isTamil),
              ),

              // Content based on Active Tab
              if (state.isLoading)
                const SliverFillRemaining(
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (state.activeTab == 0)
                _buildTransfersList(state.transfers, isDark, isTamil)
              else
                _buildOperationsList(state.operations, isDark, isTamil),
            ],
          ),
        );

        if (widget.isEmbedded) return content;

        return Scaffold(
          backgroundColor:
              isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
          appBar: AppBar(
            backgroundColor: const Color(0xFF15803D),
            title: Text(
              isTamil
                  ? 'மண்புழு உர அலகு செயல்பாடுகள்'
                  : 'Vermicompost Unit Operations',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            iconTheme: const IconThemeData(color: Colors.white),
            actions: [
              IconButton(
                icon: const Icon(Icons.fact_check_rounded, color: Colors.white),
                tooltip: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'Inspection List',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const VermicompostInspectionsListScreen(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.refresh, color: Colors.white),
                tooltip: 'Refresh',
                onPressed: () {
                  context.read<VermicompostOperationsBloc>().add(
                        const LoadVermicompostOperationsRequested(refresh: true),
                      );
                },
              ),
            ],
          ),
          body: content,
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () => AddVermicompostOperationSheet.show(context),
            backgroundColor: const Color(0xFF15803D),
            foregroundColor: Colors.white,
            icon: const Icon(Icons.add_task_rounded),
            label: Text(
              isTamil
                  ? 'புதிய சுழற்சி (New Cycle)'
                  : 'Process Vermicompost Stock',
            ),
          ),
        );
      },
    );
  }

  /// 3 KPI Cards matching web screenshot
  Widget _buildKpiRow(
    VermicompostSummaryEntity summary,
    bool isDark,
    bool isTamil,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
      child: Row(
        children: [
          // 1. Compost Incoming Stock
          Expanded(
            child: _buildKpiCard(
              title: isTamil ? 'உர வரத்து இருப்பு' : 'Compost Incoming Stock',
              value: '${summary.totalIncomingStock.toStringAsFixed(2)} kg',
              subtitle: 'Confirmed raw wet waste received from Compost Units',
              icon: Icons.inventory_2_outlined,
              color: const Color(0xFF15803D),
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 8),

          // 2. Total Shedded Weight
          Expanded(
            child: _buildKpiCard(
              title: isTamil ? 'மொத்த அரவை எடை' : 'Total Shedded Weight',
              value: '${summary.totalSheddedWeight.toStringAsFixed(2)} kg',
              subtitle: 'Shedded waste processed into vermicompost pits',
              icon: Icons.settings_backup_restore_rounded,
              color: const Color(0xFFD97706),
              isDark: isDark,
            ),
          ),
          const SizedBox(width: 8),

          // 3. Available Stock Balance
          Expanded(
            child: _buildKpiCard(
              title: isTamil ? 'இருப்பு சமநிலை' : 'Available Stock Balance',
              value: '${summary.availableStockBalance.toStringAsFixed(2)} kg',
              subtitle: 'Ready to be shedded in new vermicompost cycles',
              icon: Icons.check_circle_outline_rounded,
              color: const Color(0xFF0284C7),
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildKpiCard({
    required String title,
    required String value,
    required String subtitle,
    required IconData icon,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
            blurRadius: 4,
            offset: const Offset(0, 1),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: isDark ? Colors.white70 : const Color(0xFF4B5563),
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Container(
                padding: const EdgeInsets.all(4),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, size: 14, color: color),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF111827),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: TextStyle(
              fontSize: 8.5,
              color: isDark ? Colors.white54 : const Color(0xFF6B7280),
              height: 1.15,
            ),
            maxLines: 2,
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

    return Container(
      margin: const EdgeInsets.fromLTRB(14, 8, 14, 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        children: [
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
                    color: Color(0xFF15803D),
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
                  Row(
                    children: [
                      // District
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedDistrictCode,
                          isDense: true,
                          decoration: InputDecoration(
                            labelText: isTamil ? 'மாவட்டம்' : 'District',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('All Districts',
                                  style: TextStyle(fontSize: 11)),
                            ),
                            ...districts.map(
                              (d) => DropdownMenuItem(
                                value: d.districtCode,
                                child: Text(d.getName(lang),
                                    style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedDistrictCode = val;
                              _selectedBlockCode = null;
                              _selectedPanchayatCode = null;
                              _selectedVermicompostUnitId = null;
                            });
                            if (val != null) {
                              _loadDistrictUnits(val);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Block
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedBlockCode,
                          isDense: true,
                          decoration: InputDecoration(
                            labelText: isTamil ? 'வட்டாரம்' : 'Block',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('All Blocks',
                                  style: TextStyle(fontSize: 11)),
                            ),
                            ...blocks.map(
                              (b) => DropdownMenuItem(
                                value: b.blockCode,
                                child: Text(b.getName(lang),
                                    style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                          ],
                          onChanged: (val) {
                            setState(() {
                              _selectedBlockCode = val;
                              _selectedPanchayatCode = null;
                              _selectedVermicompostUnitId = null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Row 2: Panchayat & Vermicompost Unit
                  Row(
                    children: [
                      // Panchayat
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedPanchayatCode,
                          isDense: true,
                          decoration: InputDecoration(
                            labelText: isTamil ? 'ஊராட்சி' : 'Panchayat',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<String>(
                              value: null,
                              child: Text('All Panchayats',
                                  style: TextStyle(fontSize: 11)),
                            ),
                            ...panchayats.map(
                              (p) => DropdownMenuItem(
                                value: p.panchayatCode,
                                child: Text(p.getName(lang),
                                    style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                          ],
                          onChanged: (val) => setState(() {
                            _selectedPanchayatCode = val;
                            _selectedVermicompostUnitId = null;
                          }),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Vermicompost Unit
                      Expanded(
                        child: DropdownButtonFormField<dynamic>(
                          value: _selectedVermicompostUnitId,
                          isDense: true,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'மண்புழு உர அலகு'
                                : 'Vermicompost Unit',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<dynamic>(
                              value: null,
                              child: Text('All Vermicompost Units',
                                  style: TextStyle(fontSize: 11)),
                            ),
                            ..._vermicompostUnits.map(
                              (u) => DropdownMenuItem<dynamic>(
                                value: u.id,
                                child: Text(
                                  u.displayName,
                                  style: const TextStyle(fontSize: 11),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ),
                          ],
                          onChanged: (val) => setState(
                              () => _selectedVermicompostUnitId = val),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  // Row 3: Pit Number & Receipt Status
                  Row(
                    children: [
                      // Pit Number
                      Expanded(
                        child: DropdownButtonFormField<int>(
                          value: _selectedPitNumber,
                          isDense: true,
                          decoration: InputDecoration(
                            labelText: isTamil ? 'குழி எண்' : 'Pit Number',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: [
                            const DropdownMenuItem<int>(
                              value: null,
                              child: Text('All Pits (1-45)',
                                  style: TextStyle(fontSize: 11)),
                            ),
                            ...List.generate(45, (i) => i + 1).map(
                              (p) => DropdownMenuItem<int>(
                                value: p,
                                child: Text('Pit $p',
                                    style: const TextStyle(fontSize: 11)),
                              ),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _selectedPitNumber = val),
                        ),
                      ),
                      const SizedBox(width: 8),

                      // Receipt Status
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedReceiptStatus,
                          isDense: true,
                          decoration: InputDecoration(
                            labelText: 'Receipt Status',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'ALL',
                              child: Text('All Statuses',
                                  style: TextStyle(fontSize: 11)),
                            ),
                            DropdownMenuItem(
                              value: 'pending',
                              child: Text('Pending Confirmation',
                                  style: TextStyle(fontSize: 11)),
                            ),
                            DropdownMenuItem(
                              value: 'confirmed',
                              child: Text('Confirmed',
                                  style: TextStyle(fontSize: 11)),
                            ),
                          ],
                          onChanged: (val) => setState(
                              () => _selectedReceiptStatus = val ?? 'ALL'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Dates & Quick Preset
                  Row(
                    children: [
                      // From Date
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(isFrom: true),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 12),
                                const SizedBox(width: 6),
                                Text(
                                  _fromDate != null
                                      ? DateFormat('dd-MM-yyyy')
                                          .format(_fromDate!)
                                      : 'dd-mm-yyyy',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // To Date
                      Expanded(
                        child: InkWell(
                          onTap: () => _pickDate(isFrom: false),
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 9,
                            ),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.grey.shade400),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.calendar_today, size: 12),
                                const SizedBox(width: 6),
                                Text(
                                  _toDate != null
                                      ? DateFormat('dd-MM-yyyy')
                                          .format(_toDate!)
                                      : 'dd-mm-yyyy',
                                  style: const TextStyle(fontSize: 11),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),

                      // Quick Preset
                      Expanded(
                        child: DropdownButtonFormField<String>(
                          value: _selectedQuickPreset,
                          isDense: true,
                          decoration: InputDecoration(
                            labelText: 'Preset',
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 8,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'ALL',
                              child: Text('All Dates',
                                  style: TextStyle(fontSize: 10)),
                            ),
                            DropdownMenuItem(
                              value: 'TODAY',
                              child: Text('Today',
                                  style: TextStyle(fontSize: 10)),
                            ),
                            DropdownMenuItem(
                              value: 'THIS_WEEK',
                              child: Text('This Week',
                                  style: TextStyle(fontSize: 10)),
                            ),
                            DropdownMenuItem(
                              value: 'THIS_MONTH',
                              child: Text('This Month',
                                  style: TextStyle(fontSize: 10)),
                            ),
                          ],
                          onChanged: _onQuickPresetChanged,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: _resetFilter,
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 8,
                          ),
                        ),
                        child: Text(isTamil ? 'மீட்டமை' : 'Reset'),
                      ),
                      const SizedBox(width: 8),
                      ElevatedButton.icon(
                        icon: const Icon(Icons.search, size: 14),
                        label: Text(isTamil ? 'வடிகட்டு' : 'Apply Filters'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                        ),
                        onPressed: _applyFilter,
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

  Widget _buildTabBar(int activeTab, bool isDark, bool isTamil) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1F2937) : Colors.grey.shade200,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              onTap: () {
                context.read<VermicompostOperationsBloc>().add(
                      const VermicompostTabChanged(0),
                    );
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: activeTab == 0
                      ? const Color(0xFF0284C7)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    isTamil
                        ? '1. உர வரத்து ரசீதுகள்'
                        : '1. Incoming Compost Transfers',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: activeTab == 0
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              onTap: () {
                context.read<VermicompostOperationsBloc>().add(
                      const VermicompostTabChanged(1),
                    );
              },
              borderRadius: BorderRadius.circular(10),
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: activeTab == 1
                      ? const Color(0xFF15803D)
                      : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(
                  child: Text(
                    isTamil
                        ? '2. மண்புழு உர சுழற்சிகள்'
                        : '2. Vermicompost Processing & Pits',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: activeTab == 1
                          ? Colors.white
                          : (isDark ? Colors.white70 : Colors.black87),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionBar(
    VermicompostOperationsState state,
    bool isDark,
    bool isTamil,
  ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 4, 14, 8),
      child: Row(
        children: [
          Expanded(
            child: Text(
              state.activeTab == 0
                  ? (isTamil
                      ? 'உர அலகிலிருந்து பெறப்பட்ட ஈரக்கழிவு ரசீதுகள்'
                      : 'Review wet waste received from Compost Units')
                  : (isTamil
                      ? 'பதிவு செய்யப்பட்ட 45 நாள் குழி சுழற்சி பதிவுகள்'
                      : 'Recorded 45-day pit composting cycle operations'),
              style: TextStyle(
                fontSize: 11,
                color: isDark ? Colors.white60 : const Color(0xFF6B7280),
              ),
            ),
          ),
          ElevatedButton.icon(
            icon: const Icon(Icons.add, size: 14),
            label: Text(
              isTamil ? 'புதிய சுழற்சி' : 'Process Stock (New Cycle)',
              style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF15803D),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8),
              ),
            ),
            onPressed: () => AddVermicompostOperationSheet.show(context),
          ),
        ],
      ),
    );
  }

  Widget _buildTransfersList(
    List<VermicompostIncomingTransferEntity> transfers,
    bool isDark,
    bool isTamil,
  ) {
    if (transfers.isEmpty) {
      return const SliverFillRemaining(
        child: Center(child: Text('No incoming transfers found')),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, idx) {
            final t = transfers[idx];
            final isConfirmed = t.isConfirmed;

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111827) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '#${idx + 1} • ${t.panchayatName}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '(${t.blockName})',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : Colors.grey[600],
                        ),
                      ),
                      const Spacer(),
                      // Status Badge
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: isConfirmed
                              ? const Color(0xFF0284C7).withValues(alpha: 0.15)
                              : const Color(0xFFD97706).withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          isConfirmed ? 'Confirmed' : 'Pending Confirmation',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: isConfirmed
                                ? const Color(0xFF0284C7)
                                : const Color(0xFFD97706),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0284C7).withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          t.sourceCompostUnit,
                          style: const TextStyle(
                            fontSize: 10,
                            color: Color(0xFF0284C7),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const Icon(Icons.arrow_right_alt,
                          size: 16, color: Colors.grey),
                      Text(
                        t.vermicompostUnit,
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${t.weightReceived.toStringAsFixed(2)} kg',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  Row(
                    children: [
                      Icon(Icons.calendar_today,
                          size: 11,
                          color: isDark ? Colors.white54 : Colors.grey),
                      const SizedBox(width: 4),
                      Text(
                        t.transferDate,
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white54 : Colors.grey[600],
                        ),
                      ),
                      const Spacer(),

                      // Action Buttons
                      if (!isConfirmed) ...[
                        ElevatedButton.icon(
                          icon: const Icon(Icons.check, size: 12),
                          label: const Text('YES',
                              style: TextStyle(fontSize: 10)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF15803D),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                          ),
                          onPressed: () {
                            context.read<VermicompostOperationsBloc>().add(
                                  ConfirmTransferRequested(
                                    transferId: t.id,
                                    isConfirmed: true,
                                    sourceType: 'shed',
                                  ),
                                );
                          },
                        ),
                        const SizedBox(width: 6),
                        OutlinedButton.icon(
                          icon: const Icon(Icons.close, size: 12),
                          label:
                              const Text('NO', style: TextStyle(fontSize: 10)),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.red,
                            side: const BorderSide(color: Colors.red),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                          ),
                          onPressed: () {
                            context.read<VermicompostOperationsBloc>().add(
                                  ConfirmTransferRequested(
                                    transferId: t.id,
                                    isConfirmed: false,
                                    sourceType: 'shed',
                                  ),
                                );
                          },
                        ),
                      ] else ...[
                        ElevatedButton.icon(
                          icon: const Icon(Icons.sync_alt_rounded, size: 12),
                          label: const Text('Process Vermicompost Stock',
                              style: TextStyle(fontSize: 10)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF0284C7),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                          ),
                          onPressed: () {
                            AddVermicompostOperationSheet.show(
                              context,
                              initialVermicompostUnitId: t.vermicompostUnitId,
                            );
                          },
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            );
          },
          childCount: transfers.length,
        ),
      ),
    );
  }

  Widget _buildOperationsList(
    List<VermicompostOperationEntity> operations,
    bool isDark,
    bool isTamil,
  ) {
    if (operations.isEmpty) {
      return const SliverFillRemaining(
        child: Center(
          child: Text('No vermicompost processing operations found'),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, idx) {
            final op = operations[idx];

            return Container(
              margin: const EdgeInsets.only(bottom: 8),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF111827) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFE5E7EB),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        '#${idx + 1} • ${_formatDate(op.operationDate)}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${op.panchayatName} (${op.blockName})',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : Colors.grey[600],
                        ),
                      ),
                      const Spacer(),
                      if (op.pitNumber != null)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF15803D)
                                .withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            'Pit ${op.pitNumber}',
                            style: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF15803D),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Text(
                        op.vermicompostUnitName ?? 'Vermicompost Unit',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Total: ${op.totalWeight.toStringAsFixed(2)} kg',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  Row(
                    children: [
                      Text(
                        'Shed: ${op.shedWeight.toStringAsFixed(2)} kg | Bal: ${op.balanceWeight.toStringAsFixed(2)} kg',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      const Spacer(),
                      Text(
                        'Pit Entry: ${op.pitWeightEntry.toStringAsFixed(2)} kg',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF15803D),
                        ),
                      ),
                    ],
                  ),
                  if (op.remarks != null && op.remarks!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(
                      'Remarks: ${op.remarks}',
                      style: TextStyle(
                        fontSize: 10,
                        fontStyle: FontStyle.italic,
                        color: isDark ? Colors.white60 : Colors.grey[600],
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
          childCount: operations.length,
        ),
      ),
    );
  }
}
