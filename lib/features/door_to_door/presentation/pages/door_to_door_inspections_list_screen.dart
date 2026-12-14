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
import '../../domain/entities/door_to_door_inspection_entity.dart';
import '../../domain/usecases/door_to_door_usecases.dart';
import 'add_door_to_door_inspection_screen.dart';

class DoorToDoorInspectionsListScreen extends StatefulWidget {
  const DoorToDoorInspectionsListScreen({super.key});

  @override
  State<DoorToDoorInspectionsListScreen> createState() =>
      _DoorToDoorInspectionsListScreenState();
}

class _DoorToDoorInspectionsListScreenState
    extends State<DoorToDoorInspectionsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  bool _isLoading = false;
  String? _errorMessage;
  List<DoorToDoorInspectionEntity> _allInspections = [];
  List<DoorToDoorInspectionEntity> _filteredInspections = [];

  // Filter state
  bool _isFilterExpanded = true;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  String? _selectedInspectionStatus;
  DateTime? _fromDate;
  DateTime? _toDate;

  static const List<ConfigDoorToDoorInspectionStatus> _fallbackStatusOptions = [
    ConfigDoorToDoorInspectionStatus(
      id: 1,
      operationType: 'door_to_door',
      statusCode: 'waste_collected',
      statusName: 'Waste Collected',
    ),
    ConfigDoorToDoorInspectionStatus(
      id: 2,
      operationType: 'door_to_door',
      statusCode: 'waste _collected _improperly',
      statusName: 'Waste Collected Improperly',
    ),
    ConfigDoorToDoorInspectionStatus(
      id: 3,
      operationType: 'door_to_door',
      statusCode: 'need_to_collect_waste',
      statusName: 'Need to Collect Waste',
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

    final useCase = di.sl<GetDoorToDoorInspectionsUseCase>();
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

    if (result is Success<List<DoorToDoorInspectionEntity>>) {
      setState(() {
        _isLoading = false;
        _allInspections = result.data;
        _applyLocalFilter();
      });
    } else if (result is FailureResult<List<DoorToDoorInspectionEntity>>) {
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
          final vehicleMatch =
              item.collection?.vehicleNumber.toLowerCase().contains(query) ??
              false;
          final driverMatch =
              item.collection?.driver?.toString().toLowerCase().contains(
                query,
              ) ??
              false;
          final officerMatch =
              item.user?.name.toLowerCase().contains(query) ?? false;
          final remarksMatch =
              item.remarks?.toLowerCase().contains(query) ?? false;
          final statusMatch = item.inspectionStatus.toLowerCase().contains(
            query,
          );

          if (!vehicleMatch &&
              !driverMatch &&
              !officerMatch &&
              !remarksMatch &&
              !statusMatch) {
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
    _fetchInspections(refresh: true);
  }

  Future<void> _selectDateRange(bool isFrom) async {
    final initial = isFrom
        ? (_fromDate ?? DateTime.now())
        : (_toDate ?? DateTime.now());
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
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

  @override
  Widget build(BuildContext context) {
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF4F6F9),
      appBar: AppBar(
        leading: IconButton(
          tooltip: isTamil ? 'பின்னே' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTamil ? 'கதவு தோறும் ஆய்வுகள்' : 'Door to Door Inspections',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        // actions: [
        //   Padding(
        //     padding: const EdgeInsets.only(right: 12),
        //     child: OutlinedButton.icon(
        //       onPressed: () => Navigator.pop(context),
        //       icon: const Icon(Icons.arrow_back, size: 16, color: Colors.white),
        //       label: Text(
        //         isTamil ? 'சேகரிப்பு பட்டியல்' : 'Collection List',
        //         style: const TextStyle(color: Colors.white, fontSize: 12),
        //       ),
        //       style: OutlinedButton.styleFrom(
        //         side: const BorderSide(color: Colors.white70),
        //         shape: RoundedRectangleBorder(
        //           borderRadius: BorderRadius.circular(8),
        //         ),
        //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        //       ),
        //     ),
        //   ),
        // ],
      ),
      body: RefreshIndicator(
        onRefresh: () => _fetchInspections(refresh: true),
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildFilterCard(config, isTamil, isDark),
              const SizedBox(height: 16),
              _buildSearchAndCountBar(isTamil, isDark),
              const SizedBox(height: 12),
              if (_isLoading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else if (_errorMessage != null)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.error_outline,
                          size: 48,
                          color: AppColors.error,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          _errorMessage!,
                          style: const TextStyle(fontSize: 14),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 12),
                        ElevatedButton.icon(
                          onPressed: () => _fetchInspections(refresh: true),
                          icon: const Icon(Icons.refresh),
                          label: Text(isTamil ? 'மீண்டும் முயல்க' : 'Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else if (_filteredInspections.isEmpty)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 60),
                    child: Column(
                      children: [
                        Icon(
                          Icons.fact_check_outlined,
                          size: 56,
                          color: isDark ? Colors.white30 : Colors.grey[400],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isTamil
                              ? 'ஆய்வுகள் எதுவும் கிடைக்கவில்லை'
                              : 'No inspections found',
                          style: TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: _filteredInspections.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (ctx, idx) {
                    final item = _filteredInspections[idx];
                    return _buildInspectionCard(item, idx + 1, isTamil, isDark);
                  },
                ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final created = await AddDoorToDoorInspectionScreen.show(context);
          if (created == true && mounted) {
            _fetchInspections(refresh: true);
          }
        },
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_task_rounded),
        label: Text(isTamil ? 'புதிய ஆய்வு' : 'Add Inspection'),
      ),
    );
  }

  Widget _buildFilterCard(AppConfigModel? config, bool isTamil, bool isDark) {
    final districts = config?.districts ?? [];
    final blocks =
        config?.blocks
            .where(
              (b) =>
                  _selectedDistrictCode == null ||
                  b.districtCode == _selectedDistrictCode,
            )
            .toList() ??
        [];
    final panchayats =
        config?.panchayats
            .where(
              (p) =>
                  _selectedBlockCode == null ||
                  p.blockCode == _selectedBlockCode,
            )
            .toList() ??
        [];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: () => setState(() => _isFilterExpanded = !_isFilterExpanded),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(14)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.06),
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(14),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.filter_list_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      isTamil
                          ? 'வடிகட்டி (Filter Door to Door Inspections)'
                          : 'Filter Door to Door Inspections',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  ),
                  Icon(
                    _isFilterExpanded
                        ? Icons.keyboard_arrow_up
                        : Icons.keyboard_arrow_down,
                    color: isDark ? Colors.white60 : Colors.grey[600],
                  ),
                ],
              ),
            ),
          ),
          if (_isFilterExpanded)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownFilter<String>(
                          label: isTamil ? 'மாவட்டம்' : 'District',
                          value: _selectedDistrictCode,
                          hint: isTamil
                              ? 'அனைத்து மாவட்டங்கள்'
                              : 'All Districts',
                          items: districts.map((d) {
                            return DropdownMenuItem(
                              value: d.districtCode,
                              child: Text(d.getName(isTamil ? 'ta' : 'en')),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedDistrictCode = val;
                              _selectedBlockCode = null;
                              _selectedPanchayatCode = null;
                            });
                          },
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildDropdownFilter<String>(
                          label: isTamil ? 'வட்டாரம்' : 'Block',
                          value: _selectedBlockCode,
                          hint: isTamil ? 'அனைத்து வட்டாரங்கள்' : 'All Blocks',
                          items: blocks.map((b) {
                            return DropdownMenuItem(
                              value: b.blockCode,
                              child: Text(b.getName(isTamil ? 'ta' : 'en')),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedBlockCode = val;
                              _selectedPanchayatCode = null;
                            });
                          },
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildDropdownFilter<String>(
                          label: isTamil ? 'ஊராட்சி' : 'Panchayat',
                          value: _selectedPanchayatCode,
                          hint: isTamil
                              ? 'அனைத்து ஊராட்சிகள்'
                              : 'All Panchayats',
                          items: panchayats.map((p) {
                            return DropdownMenuItem(
                              value: p.panchayatCode,
                              child: Text(p.getName(isTamil ? 'ta' : 'en')),
                            );
                          }).toList(),
                          onChanged: (val) =>
                              setState(() => _selectedPanchayatCode = val),
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildDropdownFilter<String>(
                          label: isTamil ? 'ஆய்வு நிலை' : 'Inspection Status',
                          value: _selectedInspectionStatus,
                          hint: isTamil ? 'அனைத்து நிலைகள்' : 'All Statuses',
                          items:
                              ((config != null &&
                                          config
                                              .doorToDoorInspectionStatus
                                              .isNotEmpty)
                                      ? config.doorToDoorInspectionStatus
                                      : _fallbackStatusOptions)
                                  .map((opt) {
                                    final label = _getStatusLabel(opt, isTamil);
                                    return DropdownMenuItem(
                                      value: opt.statusCode,
                                      child: Text(
                                        label,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  })
                                  .toList(),
                          onChanged: (val) =>
                              setState(() => _selectedInspectionStatus = val),
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDateRange(true),
                          child: InputDecorator(
                            decoration: _filterInputDecoration(isDark).copyWith(
                              labelText: isTamil ? 'முதல் தேதி' : 'From Date',
                              suffixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                              ),
                            ),
                            child: Text(
                              _fromDate != null
                                  ? DateFormat('dd-MM-yyyy').format(_fromDate!)
                                  : 'dd-mm-yyyy',
                              style: TextStyle(
                                fontSize: 13,
                                color: _fromDate != null
                                    ? (isDark ? Colors.white : Colors.black87)
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: InkWell(
                          onTap: () => _selectDateRange(false),
                          child: InputDecorator(
                            decoration: _filterInputDecoration(isDark).copyWith(
                              labelText: isTamil ? 'முடிவு தேதி' : 'To Date',
                              suffixIcon: const Icon(
                                Icons.calendar_today_outlined,
                                size: 16,
                              ),
                            ),
                            child: Text(
                              _toDate != null
                                  ? DateFormat('dd-MM-yyyy').format(_toDate!)
                                  : 'dd-mm-yyyy',
                              style: TextStyle(
                                fontSize: 13,
                                color: _toDate != null
                                    ? (isDark ? Colors.white : Colors.black87)
                                    : Colors.grey,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton.icon(
                        onPressed: _resetFilters,
                        icon: const Icon(Icons.refresh, size: 16),
                        label: Text(isTamil ? 'மீட்டமை' : 'Reset'),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton.icon(
                        onPressed: () => _fetchInspections(),
                        icon: const Icon(Icons.search, size: 16),
                        label: Text(isTamil ? 'வடிகட்டு' : 'Filter'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 18,
                            vertical: 10,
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
      ),
    );
  }

  Widget _buildDropdownFilter<T>({
    required String label,
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
    required bool isDark,
  }) {
    return DropdownButtonFormField<T>(
      value: value,
      isExpanded: true,
      dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
      decoration: _filterInputDecoration(isDark).copyWith(labelText: label),
      hint: Text(
        hint,
        style: const TextStyle(fontSize: 12, color: Colors.grey),
      ),
      items: [
        DropdownMenuItem<T>(
          value: null,
          child: Text(hint, style: const TextStyle(fontSize: 12)),
        ),
        ...items,
      ],
      onChanged: onChanged,
    );
  }

  InputDecoration _filterInputDecoration(bool isDark) {
    return InputDecoration(
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
        ),
      ),
    );
  }

  Widget _buildSearchAndCountBar(bool isTamil, bool isDark) {
    return Row(
      children: [
        Expanded(
          child: TextField(
            controller: _searchController,
            onChanged: (_) => _applyLocalFilter(),
            decoration: InputDecoration(
              hintText: isTamil
                  ? 'வாகன எண், ஓட்டுநர், அதிகாரி தேடு...'
                  : 'Search vehicle, driver, officer...',
              prefixIcon: const Icon(Icons.search, size: 18),
              suffixIcon: _searchController.text.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.clear, size: 16),
                      onPressed: () {
                        _searchController.clear();
                        _applyLocalFilter();
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              isDense: true,
              filled: true,
              fillColor: isDark ? AppColors.darkSurface : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFD1D5DB),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFD1D5DB),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkSurface : Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isDark
                  ? AppColors.darkCardBorder
                  : const Color(0xFFD1D5DB),
            ),
          ),
          child: Text(
            '${_filteredInspections.length} ${isTamil ? 'பதிவுகள்' : 'Entries'}',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.grey[700],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInspectionCard(
    DoorToDoorInspectionEntity item,
    int sNo,
    bool isTamil,
    bool isDark,
  ) {
    final vehicleNo = item.collection?.vehicleNumber ?? '-';
    final streetName = item.collection?.street?.getName(isTamil ? 'ta' : 'en');
    final panchayatName = item.collection?.panchayat?.getName(
      isTamil ? 'ta' : 'en',
    );
    final collectionDateStr = item.collection != null
        ? _formatDate(item.collection!.collectionDate)
        : '-';
    final inspectionDateStr = _formatDate(item.inspectionDate);

    final officerName = item.user?.name ?? '-';
    final collectionPhotos = item.collection?.photos ?? [];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: S.No + Inspection Date + Status Badge
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.06),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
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
                        '#$sNo',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: isDark ? Colors.white60 : Colors.grey[600],
                    ),
                    const SizedBox(width: 4),
                    Text(
                      inspectionDateStr,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildStatusBadge(item.inspectionStatus, isTamil),
                    const SizedBox(width: 6),
                    InkWell(
                      onTap: () async {
                        final updated = await AddDoorToDoorInspectionScreen.show(
                          context,
                          collectionId: item.collectionId,
                          inspection: item,
                        );
                        if (updated == true && mounted) {
                          _fetchInspections(refresh: true);
                        }
                      },
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.all(4),
                        child: Icon(
                          Icons.edit_outlined,
                          size: 18,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Collection details
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.grey.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        vehicleNo,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: isDark
                              ? Colors.white
                              : const Color(0xFF1F2937),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        [
                          if (streetName != null && streetName.isNotEmpty)
                            streetName,
                          if (panchayatName != null && panchayatName.isNotEmpty)
                            panchayatName,
                        ].join(', '),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[800],
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Driver & Collection Date
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${isTamil ? 'ஓட்டுநர்' : 'Driver'}: ${item.collection?.driver ?? '-'}',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : Colors.grey[600],
                        ),
                      ),
                    ),
                    Expanded(
                      child: Text(
                        '${isTamil ? 'சேகரிப்பு தேதி' : 'Coll Date'}: $collectionDateStr',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : Colors.grey[600],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Officer Name
                Row(
                  children: [
                    Icon(
                      Icons.shield_outlined,
                      size: 14,
                      color: isDark ? Colors.white60 : Colors.grey[600],
                    ),
                    const SizedBox(width: 6),
                    Text(
                      '${isTamil ? 'ஆய்வு அதிகாரி' : 'Officer'}: $officerName',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white70 : Colors.grey[800],
                      ),
                    ),
                  ],
                ),

                // Photos row (Collection Photo vs Inspection Photo)
                if (collectionPhotos.isNotEmpty || item.photoUrl != null) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      if (collectionPhotos.isNotEmpty) ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTamil ? 'சேகரிப்பு' : 'Collection',
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark
                                    ? Colors.white54
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () =>
                                  _showFullImageDialog(collectionPhotos.first),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  collectionPhotos.first,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 50,
                                    height: 50,
                                    color: Colors.grey[300],
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 14),
                      ],
                      if (item.photoUrl != null &&
                          item.photoUrl!.isNotEmpty) ...[
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTamil ? 'ஆய்வு படம்' : 'Inspection',
                              style: TextStyle(
                                fontSize: 10,
                                color: isDark
                                    ? Colors.white54
                                    : Colors.grey[600],
                              ),
                            ),
                            const SizedBox(height: 4),
                            GestureDetector(
                              onTap: () => _showFullImageDialog(item.photoUrl!),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(6),
                                child: Image.network(
                                  item.photoUrl!,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    width: 50,
                                    height: 50,
                                    color: Colors.grey[300],
                                    child: const Icon(
                                      Icons.broken_image,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ],

                // Remarks
                if (item.remarks != null && item.remarks!.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: isDark
                          ? AppColors.darkBackground
                          : const Color(0xFFF9FAFB),
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    child: Text(
                      '${isTamil ? 'குறிப்புகள்' : 'Remarks'}: ${item.remarks}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white60 : Colors.grey[700],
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

  String _getStatusLabel(ConfigDoorToDoorInspectionStatus opt, bool isTamil) {
    if (!isTamil) return opt.statusName;
    final normalized = opt.statusCode.toLowerCase().replaceAll(' ', '');
    if (normalized == 'waste_collected') {
      return 'கழிவு சேகரிக்கப்பட்டது (${opt.statusName})';
    } else if (normalized.contains('improperly')) {
      return 'முறையற்ற கழிவு சேகரிப்பு (${opt.statusName})';
    } else if (normalized.contains('need_to_collect')) {
      return 'கழிவு சேகரிக்கப்பட வேண்டும் (${opt.statusName})';
    }
    return opt.statusName;
  }

  Widget _buildStatusBadge(String status, bool isTamil) {
    Color bg = AppColors.primary.withValues(alpha: 0.12);
    Color fg = AppColors.primary;
    String label = status.replaceAll('_', ' ');

    final lower = status.toLowerCase().replaceAll(' ', '');
    if (lower == 'waste_collected' || lower == 'cleaned') {
      bg = const Color(0xFF10B981).withValues(alpha: 0.15);
      fg = const Color(0xFF059669);
      label = isTamil ? 'கழிவு சேகரிக்கப்பட்டது' : 'Waste Collected';
    } else if (lower.contains('improperly')) {
      bg = const Color(0xFFF59E0B).withValues(alpha: 0.15);
      fg = const Color(0xFFD97706);
      label = isTamil
          ? 'முறையற்ற கழிவு சேகரிப்பு'
          : 'Waste Collected Improperly';
    } else if (lower.contains('need_to_collect') ||
        lower == 'needs_attention') {
      bg = const Color(0xFFEF4444).withValues(alpha: 0.15);
      fg = const Color(0xFFDC2626);
      label = isTamil ? 'கழிவு சேகரிக்கப்பட வேண்டும்' : 'Need to Collect Waste';
    } else if (lower == 'not_cleaned') {
      bg = const Color(0xFFEF4444).withValues(alpha: 0.15);
      fg = const Color(0xFFDC2626);
      label = isTamil ? 'சுத்தம் செய்யப்படவில்லை' : 'Not Cleaned';
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: fg),
      ),
    );
  }

  String _formatDate(dynamic date) {
    if (date == null) return '-';
    try {
      final d = DateTime.parse(date.toString());
      return DateFormat('dd-MM-yyyy').format(d);
    } catch (_) {
      return date.toString();
    }
  }

  void _showFullImageDialog(String imageUrl) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.network(imageUrl, fit: BoxFit.contain),
            ),
            IconButton(
              icon: const Icon(Icons.close, color: Colors.white, size: 28),
              onPressed: () => Navigator.pop(ctx),
            ),
          ],
        ),
      ),
    );
  }
}
