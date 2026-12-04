import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../compost_operations/domain/entities/compost_operation_entity.dart';
import '../../../compost_operations/domain/repositories/compost_operations_repository.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../domain/entities/vermicompost_operation_entity.dart';
import '../bloc/vermicompost_operations_bloc.dart';
import '../bloc/vermicompost_operations_event.dart';
import '../bloc/vermicompost_operations_state.dart';

class AddVermicompostOperationSheet extends StatefulWidget {
  final dynamic initialVermicompostUnitId;
  final int? initialPitNumber;

  const AddVermicompostOperationSheet({
    super.key,
    this.initialVermicompostUnitId,
    this.initialPitNumber,
  });

  static Future<void> show(
    BuildContext context, {
    dynamic initialVermicompostUnitId,
    int? initialPitNumber,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<VermicompostOperationsBloc>(),
        child: AddVermicompostOperationSheet(
          initialVermicompostUnitId: initialVermicompostUnitId,
          initialPitNumber: initialPitNumber,
        ),
      ),
    );
  }

  @override
  State<AddVermicompostOperationSheet> createState() =>
      _AddVermicompostOperationSheetState();
}

class _AddVermicompostOperationSheetState
    extends State<AddVermicompostOperationSheet> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  dynamic _selectedVermicompostUnitId;

  late DateTime _selectedDate;
  final TextEditingController _totalWeightController = TextEditingController();
  final TextEditingController _shedWeightController = TextEditingController();
  final TextEditingController _pitWeightController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  final List<File> _attachedPhotos = [];
  final List<File> _attachedPitPhotos = [];

  bool _isLoadingUnits = false;
  List<ProcessingUnitOption> _districtVermiUnits = [];

  int? _selectedPitNumber;
  VermicompostPitEntity? _selectedPit;

  double get _totalWeight =>
      double.tryParse(_totalWeightController.text) ?? 0.0;
  double get _shedWeight => double.tryParse(_shedWeightController.text) ?? 0.0;
  double get _pitWeight => double.tryParse(_pitWeightController.text) ?? 0.0;
  double get _balanceWeight =>
      (_totalWeight - _shedWeight) < 0 ? 0.0 : (_totalWeight - _shedWeight);

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _selectedVermicompostUnitId = widget.initialVermicompostUnitId;
    _selectedPitNumber = widget.initialPitNumber;

    final configState = context.read<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    if (config != null && config.districts.isNotEmpty) {
      _selectedDistrictCode = config.districts.first.districtCode;
      _loadDistrictUnits(_selectedDistrictCode!);
    }

    if (_selectedVermicompostUnitId != null) {
      _loadFormData();
    }
  }

  @override
  void dispose() {
    _totalWeightController.dispose();
    _shedWeightController.dispose();
    _pitWeightController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadDistrictUnits(String districtCode) async {
    setState(() => _isLoadingUnits = true);
    try {
      final repo = di.sl<CompostOperationsRepository>();
      final res = await repo.getVermicompostUnits(districtCode);
      if (mounted) {
        setState(() {
          if (res is Success<List<ProcessingUnitOption>>) {
            _districtVermiUnits = res.data;
          }
          _isLoadingUnits = false;
          if (_districtVermiUnits.isNotEmpty &&
              _selectedVermicompostUnitId == null) {
            _selectedVermicompostUnitId = _districtVermiUnits.first.id;
            _loadFormData();
          }
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingUnits = false);
    }
  }

  void _loadFormData() {
    if (_selectedVermicompostUnitId != null) {
      context.read<VermicompostOperationsBloc>().add(
            LoadVermicompostFormDataRequested(_selectedVermicompostUnitId),
          );
    }
  }

  Future<void> _pickPhotos(bool isPitPhoto) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: isPitPhoto
          ? 'Vermicompost Pit Photo'
          : 'Vermicompost Operation Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        if (isPitPhoto) {
          _attachedPitPhotos.add(photo);
        } else {
          _attachedPhotos.add(photo);
        }
      });
    }
  }

  void _resetForm() {
    _totalWeightController.clear();
    _shedWeightController.clear();
    _pitWeightController.clear();
    _remarksController.clear();
    setState(() {
      _attachedPhotos.clear();
      _attachedPitPhotos.clear();
      _selectedPitNumber = null;
      _selectedPit = null;
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDistrictCode == null ||
        _selectedBlockCode == null ||
        _selectedPanchayatCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select District, Block, and Panchayat'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedVermicompostUnitId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a Vermicompost Unit'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_pitWeight > _shedWeight) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Pit Weight Entry must be <= Shed Weight'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    context.read<VermicompostOperationsBloc>().add(
          CreateVermicompostOperationRequested(
            districtCode: _selectedDistrictCode!,
            blockCode: _selectedBlockCode!,
            panchayatCode: _selectedPanchayatCode!,
            vermicompostUnitId: _selectedVermicompostUnitId,
            machineDate: dateStr,
            totalWeight: _totalWeight,
            shedWeight: _shedWeight,
            balanceWeight: _balanceWeight,
            pitNumber: _selectedPitNumber,
            pitWeightEntry: _pitWeight,
            remarks: _remarksController.text.trim().isEmpty
                ? null
                : _remarksController.text.trim(),
            photos: _attachedPhotos,
            pitPhotos: _attachedPitPhotos,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final lang = isTamil ? 'ta' : 'en';
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    return BlocListener<VermicompostOperationsBloc,
        VermicompostOperationsState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
            ),
          );
          Navigator.pop(context);
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      child: Container(
        height: MediaQuery.of(context).size.height * 0.92,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : const Color(0xFFF9FAFB),
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            // Handle Bar
            Container(
              margin: const EdgeInsets.only(top: 10, bottom: 6),
              width: 44,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.4),
                borderRadius: BorderRadius.circular(2),
              ),
            ),

            // Header Row
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF15803D).withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.compost_rounded,
                      color: Color(0xFF15803D),
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTamil
                              ? 'மண்புழு உர அலகு செயல்பாடு & குழி சுழற்சி'
                              : 'Add Vermicompost Operation',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color:
                                isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          isTamil
                              ? 'இருப்பு செயலாக்கம் & 45 நாள் குழி சுழற்சி நிரப்புதல்'
                              : 'Process Vermicompost Stock & 45-Day Cycle Filling',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark
                                ? Colors.white60
                                : AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),

            // Form Body
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                  children: [
                    // SECTION 1: Location Hierarchy
                    _buildSectionHeader(
                      icon: Icons.location_on_outlined,
                      title: isTamil ? 'இட விவரங்கள்' : 'Location Hierarchy',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildLocationCard(config, lang, isDark),
                    const SizedBox(height: 16),

                    // SECTION 2: Vermicompost Unit Details & Operation Date
                    _buildSectionHeader(
                      icon: Icons.business_rounded,
                      title: isTamil
                          ? 'மண்புழு உர அலகு & செயல்பாட்டு தேதி'
                          : 'Vermicompost Unit Details & Operation Date',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildUnitDetailsCard(isDark, isTamil),
                    const SizedBox(height: 16),

                    // SECTION 3: Weight Processing (kg)
                    _buildSectionHeader(
                      icon: Icons.scale_rounded,
                      title: isTamil
                          ? 'எடை செயலாக்கம் (Weight Processing)'
                          : 'Weight Processing (kg)',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildWeightProcessingCard(isDark, isTamil),
                    const SizedBox(height: 16),

                    // SECTION 4: Pit Selection & 45-Day Cycle Filling
                    _buildSectionHeader(
                      icon: Icons.grid_view_rounded,
                      title: isTamil
                          ? 'குழி தேர்வு & 45 நாள் உர சுழற்சி நிரப்புதல்'
                          : 'Pit Selection & 45-Day Cycle Filling',
                      trailingBadge: '45 Total Pits',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildPitSelectionCard(isDark, isTamil),
                    const SizedBox(height: 16),

                    // SECTION 5: Photos & Remarks
                    _buildSectionHeader(
                      icon: Icons.photo_camera_outlined,
                      title: isTamil
                          ? 'புகைப்படங்கள் & குறிப்புகள்'
                          : 'Photos & Remarks',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildPhotosAndRemarksCard(isDark, isTamil),
                    const SizedBox(height: 24),

                    // ACTION BUTTONS
                    _buildActionButtons(isDark, isTamil),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    String? trailingBadge,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: const Color(0xFF15803D)),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF1F2937),
          ),
        ),
        if (trailingBadge != null) ...[
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF15803D).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              trailingBadge,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF15803D),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLocationCard(
    AppConfigModel? config,
    String lang,
    bool isDark,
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
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              // District
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedDistrictCode,
                  isDense: true,
                  decoration: _inputDecoration(
                    label: 'District *',
                    hint: 'District',
                    isDark: isDark,
                  ),
                  items: districts.map((d) {
                    return DropdownMenuItem(
                      value: d.districtCode,
                      child: Text(
                        d.getName(lang),
                        style: const TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
                  onChanged: (val) {
                    setState(() {
                      _selectedDistrictCode = val;
                      _selectedBlockCode = null;
                      _selectedPanchayatCode = null;
                      _selectedVermicompostUnitId = null;
                    });
                    if (val != null) _loadDistrictUnits(val);
                  },
                ),
              ),
              const SizedBox(width: 8),

              // Block
              Expanded(
                child: DropdownButtonFormField<String>(
                  value: _selectedBlockCode,
                  isDense: true,
                  decoration: _inputDecoration(
                    label: 'Block *',
                    hint: 'Block',
                    isDark: isDark,
                  ),
                  items: blocks.map((b) {
                    return DropdownMenuItem(
                      value: b.blockCode,
                      child: Text(
                        b.getName(lang),
                        style: const TextStyle(fontSize: 12),
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  }).toList(),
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
          const SizedBox(height: 10),

          // Panchayat
          DropdownButtonFormField<String>(
            value: _selectedPanchayatCode,
            isDense: true,
            decoration: _inputDecoration(
              label: 'Panchayat *',
              hint: 'Select Panchayat',
              isDark: isDark,
            ),
            items: panchayats.map((p) {
              return DropdownMenuItem(
                value: p.panchayatCode,
                child: Text(
                  p.getName(lang),
                  style: const TextStyle(fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedPanchayatCode = val),
          ),
        ],
      ),
    );
  }

  Widget _buildUnitDetailsCard(bool isDark, bool isTamil) {
    return BlocBuilder<VermicompostOperationsBloc, VermicompostOperationsState>(
      builder: (context, state) {
        final formData = state.formData;
        final available = formData?.availableStock ?? 0.0;
        final incoming = formData?.stockSummary.totalIncomingStock ?? 0.0;
        final processed = formData?.stockSummary.totalSheddedWeight ?? 0.0;

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF111827) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_isLoadingUnits)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 4),
                  child: LinearProgressIndicator(minHeight: 2),
                ),

              // Unit Dropdown
              DropdownButtonFormField<dynamic>(
                value: _selectedVermicompostUnitId,
                decoration: _inputDecoration(
                  label: isTamil ? 'மண்புழு உர அலகு *' : 'Vermicompost Unit *',
                  hint: '-- Select Vermicompost Unit --',
                  isDark: isDark,
                ),
                items: _districtVermiUnits.map((u) {
                  return DropdownMenuItem(
                    value: u.id,
                    child: Text(u.displayName, overflow: TextOverflow.ellipsis),
                  );
                }).toList(),
                onChanged: (val) {
                  setState(() => _selectedVermicompostUnitId = val);
                  _loadFormData();
                },
                validator: (v) =>
                    v == null ? 'Please select a Vermicompost Unit' : null,
              ),
              const SizedBox(height: 10),

              // Machine / Operation Date
              InkWell(
                onTap: () async {
                  final picked = await showDatePicker(
                    context: context,
                    initialDate: _selectedDate,
                    firstDate: DateTime(2020),
                    lastDate: DateTime.now().add(const Duration(days: 30)),
                  );
                  if (picked != null) {
                    setState(() => _selectedDate = picked);
                  }
                },
                borderRadius: BorderRadius.circular(10),
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(
                    border: Border.all(
                      color: Colors.grey.withValues(alpha: 0.3),
                    ),
                    borderRadius: BorderRadius.circular(10),
                    color: isDark ? const Color(0xFF1F2937) : Colors.white,
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        size: 18,
                        color: Color(0xFF15803D),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${isTamil ? "செயல்பாட்டு தேதி" : "Machine / Operation Date"}: ${DateFormat("dd-MM-yyyy").format(_selectedDate)}',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 10),

              // Live Stock Pool Banner
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFF0FDF4),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFBBF7D0)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.sync_rounded,
                      size: 16,
                      color: Color(0xFF15803D),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Total Confirmed Incoming: ${incoming.toStringAsFixed(2)} kg | Total Shedded: ${processed.toStringAsFixed(2)} kg | Available Stock Pool: ${available.toStringAsFixed(2)} kg',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Color(0xFF166534),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              // Zero Stock Warning Banner
              if (available <= 0) ...[
                const SizedBox(height: 8),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFECACA)),
                  ),
                  child: const Row(
                    children: [
                      Icon(
                        Icons.warning_amber_rounded,
                        size: 16,
                        color: Color(0xFFDC2626),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Available stock in Vermicompost Stock Pool is 0.00 kg. You cannot enter weights or record operations until incoming stock is received.',
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            color: Color(0xFFB91C1C),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildWeightProcessingCard(bool isDark, bool isTamil) {
    return BlocBuilder<VermicompostOperationsBloc, VermicompostOperationsState>(
      builder: (context, state) {
        final formData = state.formData;
        final available = formData?.availableStock ?? 0.0;
        final incoming = formData?.stockSummary.totalIncomingStock ?? 0.0;
        final processed = formData?.stockSummary.totalSheddedWeight ?? 0.0;
        final remainingStock = (available - _totalWeight) < 0
            ? 0.0
            : (available - _totalWeight);

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF111827) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 4 Stat Cards
              Row(
                children: [
                  Expanded(
                    child: _buildSmallStatBox(
                      title: 'Confirmed Incoming',
                      val: '${incoming.toStringAsFixed(2)} kg',
                      color: const Color(0xFF15803D),
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildSmallStatBox(
                      title: 'Already Shedded',
                      val: '${processed.toStringAsFixed(2)} kg',
                      color: const Color(0xFFD97706),
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildSmallStatBox(
                      title: 'Current Available',
                      val: '${available.toStringAsFixed(2)} kg',
                      color: const Color(0xFF0284C7),
                      isDark: isDark,
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: _buildSmallStatBox(
                      title: 'Remaining Stock',
                      val: '${remainingStock.toStringAsFixed(2)} kg',
                      color: const Color(0xFF6B7280),
                      isDark: isDark,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),

              // Inputs Row 1: Total Weight for Cycle & Shed Weight
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _totalWeightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDecoration(
                        label: isTamil
                            ? 'சுழற்சிக்கான எடை *'
                            : 'Total Weight for Cycle *',
                        hint: '0.00',
                        suffix: 'kg',
                        isDark: isDark,
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Enter weight';
                        }
                        final parsed = double.tryParse(val);
                        if (parsed == null || parsed <= 0) {
                          return 'Invalid weight';
                        }
                        if (available > 0 && parsed > available) {
                          return 'Exceeds available stock';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextFormField(
                      controller: _shedWeightController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDecoration(
                        label: isTamil
                            ? 'அரவை எடை (Shed Weight) *'
                            : 'Shed Weight *',
                        hint: '0.00',
                        suffix: 'kg',
                        isDark: isDark,
                      ),
                      onChanged: (_) => setState(() {}),
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Enter shed weight';
                        }
                        final parsed = double.tryParse(val);
                        if (parsed == null || parsed < 0) {
                          return 'Invalid weight';
                        }
                        if (parsed > _totalWeight) {
                          return 'Cannot exceed total weight';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),

              // Balance Weight Card (Auto-calculated)
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF1F2937) : const Color(0xFFF3F4F6),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : const Color(0xFFE5E7EB),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.balance_rounded,
                      size: 18,
                      color: Color(0xFF15803D),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isTamil
                          ? 'மீதமுள்ள எடை (Balance Weight)'
                          : 'Balance Weight (auto-calculated):',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${_balanceWeight.toStringAsFixed(2)} kg',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildSmallStatBox({
    required String title,
    required String val,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.15 : 0.08),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Column(
        children: [
          Text(
            title,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 9,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : const Color(0xFF4B5563),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 3),
          Text(
            val,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPitSelectionCard(bool isDark, bool isTamil) {
    return BlocBuilder<VermicompostOperationsBloc, VermicompostOperationsState>(
      builder: (context, state) {
        final pits = state.formData?.pits ?? [];

        // Build pit items (1 to 45 pits)
        final List<DropdownMenuItem<int>> pitDropdownItems = [];
        if (pits.isNotEmpty) {
          for (final pit in pits) {
            pitDropdownItems.add(
              DropdownMenuItem<int>(
                value: pit.pitNumber,
                child: Text(
                  'Pit ${pit.pitNumber} [${pit.statusLabel}]',
                  style: TextStyle(
                    fontSize: 12,
                    color: pit.canFill ? null : Colors.grey,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            );
          }
        } else {
          for (int i = 1; i <= 45; i++) {
            pitDropdownItems.add(
              DropdownMenuItem<int>(
                value: i,
                child: Text(
                  'Pit $i [Available - Ready for Fill 1 of 3]',
                  style: const TextStyle(fontSize: 12),
                ),
              ),
            );
          }
        }

        return Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF111827) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color:
                  isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Pit Dropdown
              DropdownButtonFormField<int>(
                value: _selectedPitNumber,
                decoration: _inputDecoration(
                  label: isTamil ? 'குழி எண் *' : 'Pit Number *',
                  hint: '-- Select Pit (1 to 45) --',
                  isDark: isDark,
                ),
                items: pitDropdownItems,
                onChanged: (val) {
                  setState(() {
                    _selectedPitNumber = val;
                    if (pits.isNotEmpty) {
                      _selectedPit = pits.firstWhere(
                        (p) => p.pitNumber == val,
                        orElse: () => pits.first,
                      );
                    }
                  });
                },
                validator: (v) => v == null ? 'Please select a Pit' : null,
              ),
              const SizedBox(height: 10),

              // Sequential Fill / Turn warning if canFill is false
              if (_selectedPit != null && !_selectedPit!.canFill)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFFBEB),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFFDE68A)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.info_outline,
                        size: 16,
                        color: Color(0xFFD97706),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          _selectedPit!.reason ??
                              'Pits must be filled sequentially within cycle.',
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF92400E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Selected Pit Detail Card
              if (_selectedPit != null)
                Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1F2937)
                        : const Color(0xFFF9FAFB),
                    borderRadius: BorderRadius.circular(8),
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
                            'Pit ${_selectedPit!.pitNumber} (45-Day Cycle)',
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const Spacer(),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF15803D).withValues(alpha: 0.15),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _selectedPit!.statusLabel,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Current Fill: ${_selectedPit!.fillCount} of ${_selectedPit!.maxFills} fills | Cycle Accumulated: ${_selectedPit!.totalWeight.toStringAsFixed(2)} kg',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                      ),
                      if (_selectedPit!.targetHarvestDate != null)
                        Text(
                          'Target Harvest Date: ${_selectedPit!.targetHarvestDate}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.grey[700],
                          ),
                        ),
                    ],
                  ),
                ),

              // Pit Weight Entry
              TextFormField(
                controller: _pitWeightController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: _inputDecoration(
                  label: isTamil
                      ? 'குழி எடை பதிவு * (> 0 மற்றும் <= அரவை எடை)'
                      : 'Pit Weight Entry (kg) * (> 0 and <= shed weight)',
                  hint: '0.00',
                  suffix: 'kg',
                  isDark: isDark,
                ),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return 'Enter pit weight';
                  }
                  final parsed = double.tryParse(val);
                  if (parsed == null || parsed <= 0) {
                    return 'Must be greater than 0';
                  }
                  if (parsed > _shedWeight) {
                    return 'Must be <= shed weight';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 10),

              // Pit Photos
              Row(
                children: [
                  ElevatedButton.icon(
                    icon: const Icon(Icons.add_a_photo_outlined, size: 16),
                    label: Text(
                      isTamil ? 'குழி புகைப்படங்கள்' : 'Pit Photos',
                      style: const TextStyle(fontSize: 12),
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF15803D),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    onPressed: () => _pickPhotos(true),
                  ),
                  const SizedBox(width: 8),
                  Text(
                    '${_attachedPitPhotos.length} files chosen',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white60 : Colors.grey[600],
                    ),
                  ),
                ],
              ),
              if (_attachedPitPhotos.isNotEmpty) ...[
                const SizedBox(height: 8),
                SizedBox(
                  height: 60,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: _attachedPitPhotos.length,
                    itemBuilder: (context, idx) {
                      return Stack(
                        children: [
                          Container(
                            margin: const EdgeInsets.only(right: 8),
                            width: 60,
                            height: 60,
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(8),
                              image: DecorationImage(
                                image: FileImage(_attachedPitPhotos[idx]),
                                fit: BoxFit.cover,
                              ),
                            ),
                          ),
                          Positioned(
                            top: 0,
                            right: 8,
                            child: InkWell(
                              onTap: () {
                                setState(() {
                                  _attachedPitPhotos.removeAt(idx);
                                });
                              },
                              child: Container(
                                decoration: const BoxDecoration(
                                  color: Colors.red,
                                  shape: BoxShape.circle,
                                ),
                                padding: const EdgeInsets.all(2),
                                child: const Icon(
                                  Icons.close,
                                  size: 12,
                                  color: Colors.white,
                                ),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildPhotosAndRemarksCard(bool isDark, bool isTamil) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF111827) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              ElevatedButton.icon(
                icon: const Icon(Icons.add_photo_alternate_outlined, size: 16),
                label: Text(
                  isTamil ? 'செயல்பாட்டு படங்கள்' : 'Operation Photos',
                  style: const TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF15803D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                onPressed: () => _pickPhotos(false),
              ),
              const SizedBox(width: 8),
              Text(
                '${_attachedPhotos.length} files chosen',
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white60 : Colors.grey[600],
                ),
              ),
            ],
          ),
          if (_attachedPhotos.isNotEmpty) ...[
            const SizedBox(height: 8),
            SizedBox(
              height: 60,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                itemCount: _attachedPhotos.length,
                itemBuilder: (context, idx) {
                  return Stack(
                    children: [
                      Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 60,
                        height: 60,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          image: DecorationImage(
                            image: FileImage(_attachedPhotos[idx]),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      Positioned(
                        top: 0,
                        right: 8,
                        child: InkWell(
                          onTap: () {
                            setState(() {
                              _attachedPhotos.removeAt(idx);
                            });
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(2),
                            child: const Icon(
                              Icons.close,
                              size: 12,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ],
          const SizedBox(height: 12),

          // Remarks
          TextFormField(
            controller: _remarksController,
            maxLines: 2,
            decoration: _inputDecoration(
              label: isTamil ? 'குறிப்புகள் (Remarks)' : 'Remarks',
              hint: 'Additional notes...',
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isDark, bool isTamil) {
    return BlocBuilder<VermicompostOperationsBloc, VermicompostOperationsState>(
      builder: (context, state) {
        return Row(
          children: [
            Expanded(
              flex: 1,
              child: OutlinedButton(
                onPressed: state.isSubmitting ? null : _resetForm,
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: Text(isTamil ? 'ரத்து' : 'Reset'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: ElevatedButton.icon(
                icon: state.isSubmitting
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(Icons.check_circle_outline, size: 20),
                label: Text(
                  isTamil ? 'சேமி (Save Operation)' : 'Save Operation',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF15803D),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                ),
                onPressed: state.isSubmitting ? null : _submit,
              ),
            ),
          ],
        );
      },
    );
  }

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    required bool isDark,
    String? suffix,
  }) {
    return InputDecoration(
      labelText: label,
      hintText: hint,
      suffixText: suffix,
      filled: true,
      fillColor: isDark ? const Color(0xFF1F2937) : Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF15803D), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
