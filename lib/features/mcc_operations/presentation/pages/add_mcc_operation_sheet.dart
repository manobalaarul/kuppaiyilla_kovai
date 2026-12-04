import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../compost_operations/domain/entities/compost_operation_entity.dart';
import '../../../compost_operations/domain/repositories/compost_operations_repository.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../../pit_master/domain/entities/pit_entity.dart';
import '../../../pit_master/domain/repositories/pit_master_repository.dart';
import '../bloc/mcc_operations_bloc.dart';

class AddMccOperationSheet extends StatefulWidget {
  final int? initialPitNumber;
  final dynamic initialMccId;

  const AddMccOperationSheet({
    super.key,
    this.initialPitNumber,
    this.initialMccId,
  });

  static Future<void> show(
    BuildContext context, {
    int? initialPitNumber,
    dynamic initialMccId,
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<MccOperationsBloc>(),
        child: AddMccOperationSheet(
          initialPitNumber: initialPitNumber,
          initialMccId: initialMccId,
        ),
      ),
    );
  }

  @override
  State<AddMccOperationSheet> createState() => _AddMccOperationSheetState();
}

class _AddMccOperationSheetState extends State<AddMccOperationSheet> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;

  dynamic _selectedMccId;
  dynamic _selectedShedUnitId;

  late DateTime _selectedDate;
  final TextEditingController _totalWeightController = TextEditingController();
  final TextEditingController _shedWeightController = TextEditingController();
  final TextEditingController _pitWeightController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();

  final List<File> _attachedPhotos = [];
  final List<File> _attachedPitPhotos = [];

  // Dynamic Units loaded for selected district
  bool _isLoadingUnits = false;
  List<ProcessingUnitOption> _districtMccUnits = [];
  List<ProcessingUnitOption> _districtShedUnits = [];

  // Pit Master data for Composting Cycle filling
  bool _isLoadingPits = false;
  List<PitEntity> _mccPits = [];
  int? _selectedPitNumber;

  // Live stock pool stats for selected MCC
  double _confirmedIncomingStock = 100.0;
  double _alreadySheddedStock = 50.0;
  double _availableStockPool = 50.0;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();

    final configState = context.read<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    if (config != null) {
      if (config.districts.isNotEmpty) {
        _selectedDistrictCode = config.districts.first.districtCode;
        _loadDistrictUnits(_selectedDistrictCode!);
      }
      if (config.blocks.isNotEmpty && _selectedDistrictCode != null) {
        final blocks = config.blocks
            .where((b) => b.districtCode == _selectedDistrictCode)
            .toList();
        if (blocks.isNotEmpty) {
          _selectedBlockCode = blocks.first.blockCode;
          final panchayats = config.panchayats
              .where((p) => p.blockCode == _selectedBlockCode)
              .toList();
          if (panchayats.isNotEmpty) {
            _selectedPanchayatCode = panchayats.first.panchayatCode;
          }
        }
      }
    }

    if (widget.initialMccId != null) {
      _selectedMccId = widget.initialMccId;
    }
    if (widget.initialPitNumber != null) {
      _selectedPitNumber = widget.initialPitNumber;
    }

    // Pre-fill default live weights from available stock pool
    _totalWeightController.text = '50';
    _shedWeightController.text = '40';
    _pitWeightController.text = '35';

    _loadStockPoolAndPits();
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
      final results = await Future.wait([
        repo.getMccUnits(districtCode),
        repo.getSegregationUnits(districtCode),
      ]);

      if (mounted) {
        setState(() {
          final mccRes = results[0];
          if (mccRes is Success<List<ProcessingUnitOption>>) {
            _districtMccUnits = mccRes.data;
            if (_selectedMccId == null && _districtMccUnits.isNotEmpty) {
              _selectedMccId = _districtMccUnits.first.id;
            }
          }
          final shedRes = results[1];
          if (shedRes is Success<List<ProcessingUnitOption>>) {
            _districtShedUnits = shedRes.data;
            if (_selectedShedUnitId == null && _districtShedUnits.isNotEmpty) {
              _selectedShedUnitId = _districtShedUnits.first.id;
            }
          }
          _isLoadingUnits = false;
        });

        _loadStockPoolAndPits();
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingUnits = false);
    }
  }

  Future<void> _loadStockPoolAndPits() async {
    final mccIdInt = int.tryParse(_selectedMccId?.toString() ?? '');

    // 1. Fetch live stock pool summary from MccOperationsBloc if available
    final mccState = context.read<MccOperationsBloc>().state;
    if (mccState.summary.totalIncomingStock > 0 ||
        mccState.summary.totalAvailableStock > 0) {
      _confirmedIncomingStock = mccState.summary.totalIncomingStock;
      _alreadySheddedStock = mccState.summary.totalProcessedWeight;
      _availableStockPool = mccState.summary.totalAvailableStock;
    }

    // 2. Fetch Pits from PitMasterRepository
    setState(() => _isLoadingPits = true);
    try {
      final pitRepo = di.sl<PitMasterRepository>();
      final res = await pitRepo.getPits(mccUnitId: mccIdInt);
      if (mounted && res is Success<List<PitEntity>>) {
        setState(() {
          _mccPits = res.data;
          _isLoadingPits = false;
          if (_selectedPitNumber == null && _mccPits.isNotEmpty) {
            // Prefer the pit that can_fill
            final readyPit = _mccPits.firstWhere(
              (p) => p.cycleStatus.canFill,
              orElse: () => _mccPits.first,
            );
            _selectedPitNumber = readyPit.pitNumber;
          }
        });
      } else {
        if (mounted) setState(() => _isLoadingPits = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingPits = false);
    }
  }

  double get _totalWeight =>
      double.tryParse(_totalWeightController.text.trim()) ?? 0.0;
  double get _shedWeight =>
      double.tryParse(_shedWeightController.text.trim()) ?? 0.0;
  double get _pitWeight =>
      double.tryParse(_pitWeightController.text.trim()) ?? 0.0;
  double get _balanceWeight {
    final bal = _totalWeight - _shedWeight;
    return bal < 0 ? 0.0 : bal;
  }
  double get _remainingStockAfterCycle {
    final rem = _availableStockPool - _totalWeight;
    return rem < 0 ? 0.0 : rem;
  }

  PitEntity? get _selectedPit {
    if (_selectedPitNumber == null) return null;
    try {
      return _mccPits.firstWhere((p) => p.pitNumber == _selectedPitNumber);
    } catch (_) {
      return null;
    }
  }

  Future<void> _pickPhoto({
    ImageSource? source,
    required bool isPitPhoto,
  }) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: isPitPhoto ? 'MCC Pit Photo' : 'MCC Waste Photo',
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
    setState(() {
      _totalWeightController.text = '50';
      _shedWeightController.text = '40';
      _pitWeightController.text = '35';
      _remarksController.clear();
      _attachedPhotos.clear();
      _attachedPitPhotos.clear();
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

    if (_selectedMccId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an MCC Unit'),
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

    context.read<MccOperationsBloc>().add(
          CreateMccOperationRequested(
            districtCode: _selectedDistrictCode!,
            blockCode: _selectedBlockCode!,
            panchayatCode: _selectedPanchayatCode!,
            mccId: _selectedMccId,
            shedUnitId: _selectedShedUnitId ?? _selectedMccId,
            compostUnitId: _selectedMccId,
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
    final isTamil =
        context.watch<LanguageBloc>().state.strings.isTamil;
    final lang = isTamil ? 'ta' : 'en';
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    return BlocListener<MccOperationsBloc, MccOperationsState>(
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
        height: MediaQuery.of(context).size.height * 0.94,
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        child: Column(
          children: [
            // Handle bar
            const SizedBox(height: 12),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 10),

            // Top Title Bar
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.factory_rounded,
                      color: Color(0xFF0F766E),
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
                              ? 'MCC அலகு செயல்பாடு & குழி சுழற்சி'
                              : 'Add MCC Unit Operation',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color:
                                isDark ? Colors.white : AppColors.textPrimary,
                          ),
                        ),
                        Text(
                          isTamil
                              ? 'இருப்பு செயலாக்கம் & குழி நிரப்புதல்'
                              : 'Process MCC Stock & Pit Cycle Filling',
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
            const Divider(height: 16),

            // Form Body
            Expanded(
              child: Form(
                key: _formKey,
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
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

                    // SECTION 2: MCC Unit Details & Operation Date
                    _buildSectionHeader(
                      icon: Icons.business_rounded,
                      title: isTamil
                          ? 'MCC அலகு & செயல்பாட்டு தேதி'
                          : 'MCC Unit Details & Operation Date',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildMccUnitDetailsCard(isDark, isTamil),
                    const SizedBox(height: 16),

                    // SECTION 3: Weight Processing (kg)
                    _buildSectionHeader(
                      icon: Icons.scale_rounded,
                      title: isTamil
                          ? 'எடை செயலாக்கம் (Weight Processing)'
                          : 'Weight Processing (kg)',
                      trailingBadge:
                          'Available: ${_availableStockPool.toStringAsFixed(2)} kg',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildWeightProcessingCard(isDark, isTamil),
                    const SizedBox(height: 16),

                    // SECTION 4: Pit Selection & Composting Cycle Filling
                    _buildSectionHeader(
                      icon: Icons.grid_view_rounded,
                      title: isTamil
                          ? 'குழி தேர்வு & உர சுழற்சி நிரப்புதல்'
                          : 'Pit Selection & Composting Cycle Filling',
                      trailingBadge: '14 Total Pits (2 Batches)',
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

                    // ACTION BUTTONS (Reset & Save Operation)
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
        Icon(icon, size: 17, color: const Color(0xFF0F766E)),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        if (trailingBadge != null) ...[
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              trailingBadge,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLocationCard(AppConfigModel? config, String lang, bool isDark) {
    final districts = config?.districts ?? [];
    final blocks = (config?.blocks ?? [])
        .where((b) => b.districtCode == _selectedDistrictCode)
        .toList();
    final panchayats = (config?.panchayats ?? [])
        .where((p) => p.blockCode == _selectedBlockCode)
        .toList();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          DropdownButtonFormField<String>(
            value: _selectedDistrictCode,
            decoration: _inputDecoration(
              label: 'District Name *',
              hint: '-- Select District --',
              isDark: isDark,
            ),
            items: districts.map((d) {
              return DropdownMenuItem(
                value: d.districtCode,
                child: Text(
                  '${d.districtCode} - ${d.getName(lang)}',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null && val != _selectedDistrictCode) {
                setState(() {
                  _selectedDistrictCode = val;
                  _selectedBlockCode = null;
                  _selectedPanchayatCode = null;
                  _selectedMccId = null;
                  _selectedShedUnitId = null;
                });
                _loadDistrictUnits(val);
              }
            },
            validator: (v) => v == null ? 'Please select a District' : null,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _selectedBlockCode,
            decoration: _inputDecoration(
              label: 'Block Name *',
              hint: '-- Select Block --',
              isDark: isDark,
            ),
            items: blocks.map((b) {
              return DropdownMenuItem(
                value: b.blockCode,
                child: Text(
                  '${b.blockCode} - ${b.getName(lang)}',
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
            validator: (v) => v == null ? 'Please select a Block' : null,
          ),
          const SizedBox(height: 10),
          DropdownButtonFormField<String>(
            value: _selectedPanchayatCode,
            decoration: _inputDecoration(
              label: 'Panchayat Name *',
              hint: '-- Select Panchayat --',
              isDark: isDark,
            ),
            items: panchayats.map((p) {
              return DropdownMenuItem(
                value: p.panchayatCode,
                child: Text(
                  '${p.panchayatCode} - ${p.getName(lang)}',
                  overflow: TextOverflow.ellipsis,
                ),
              );
            }).toList(),
            onChanged: (val) => setState(() => _selectedPanchayatCode = val),
            validator: (v) => v == null ? 'Please select a Panchayat' : null,
          ),
        ],
      ),
    );
  }

  Widget _buildMccUnitDetailsCard(bool isDark, bool isTamil) {
    String mccDisplayName = 'Selected MCC';
    try {
      final unit =
          _districtMccUnits.firstWhere((u) => u.id == _selectedMccId);
      mccDisplayName = unit.displayName;
    } catch (_) {}

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isLoadingUnits)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text('Loading MCC units for district...'),
                ],
              ),
            ),

          // MCC Unit Dropdown
          DropdownButtonFormField<dynamic>(
            value: _selectedMccId,
            decoration: _inputDecoration(
              label: isTamil ? 'MCC அலகு *' : 'MCC Unit *',
              hint: '-- Select MCC Unit --',
              isDark: isDark,
            ),
            items: _districtMccUnits.map((u) {
              return DropdownMenuItem(
                value: u.id,
                child: Text(u.displayName, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (val) {
              setState(() => _selectedMccId = val);
              _loadStockPoolAndPits();
            },
            validator: (v) => v == null ? 'Please select an MCC Unit' : null,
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
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
                borderRadius: BorderRadius.circular(10),
                color: isDark ? const Color(0xFF1F2937) : Colors.white,
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month_rounded,
                      size: 18, color: Color(0xFF0F766E)),
                  const SizedBox(width: 8),
                  Text(
                    '${isTamil ? "செயல்பாட்டு தேதி" : "Machine / Operation Date"}: ${DateFormat("dd-MM-yyyy").format(_selectedDate)}',
                    style: const TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const Spacer(),
                  const Icon(Icons.arrow_drop_down, size: 20),
                ],
              ),
            ),
          ),
          const SizedBox(height: 10),

          // Live Stock Pool Banner (Matching Web Screenshot)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF86EFAC)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.sensors_rounded,
                  size: 16,
                  color: Color(0xFF16A34A),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '$mccDisplayName: Confirmed Incoming: ${_confirmedIncomingStock.toStringAsFixed(2)} kg | Already Shedded: ${_alreadySheddedStock.toStringAsFixed(2)} kg | Available Stock: ${_availableStockPool.toStringAsFixed(2)} kg',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF166534),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightProcessingCard(bool isDark, bool isTamil) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 4 Metric Summary Boxes (Matching Web Screenshot)
          Row(
            children: [
              Expanded(
                child: _buildMetricBox(
                  title: isTamil ? 'உறுதிப்படுத்தப்பட்ட கழிவு' : 'Confirmed Incoming',
                  value: '${_confirmedIncomingStock.toStringAsFixed(2)} kg',
                  color: const Color(0xFF0284C7),
                  isDark: isDark,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricBox(
                  title: isTamil ? 'செயலாக்கப்பட்ட கழிவு' : 'Already Shedded',
                  value: '${_alreadySheddedStock.toStringAsFixed(2)} kg',
                  color: const Color(0xFFD97706),
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: _buildMetricBox(
                  title: isTamil ? 'தற்போதைய இருப்பு' : 'Current Available Stock',
                  value: '${_availableStockPool.toStringAsFixed(2)} kg',
                  color: const Color(0xFF16A34A),
                  isDark: isDark,
                  isBold: true,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildMetricBox(
                  title: isTamil ? 'சுழற்சிக்கு பின் மீதம்' : 'Remaining After Cycle',
                  value: '${_remainingStockAfterCycle.toStringAsFixed(2)} kg',
                  color: const Color(0xFF64748B),
                  isDark: isDark,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Total Weight for Cycle
          TextFormField(
            controller: _totalWeightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _inputDecoration(
              label: isTamil
                  ? 'சுழற்சிக்கான மொத்த எடை (kg) *'
                  : 'Total Weight for Cycle * (taken from MCC Stock Pool)',
              hint: '50.00',
              suffix: 'kg',
              isDark: isDark,
            ),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter total weight';
              final val = double.tryParse(v.trim());
              if (val == null) return 'Invalid number';
              if (val > _availableStockPool) {
                return 'Cannot exceed available stock (${_availableStockPool.toStringAsFixed(2)} kg)';
              }
              return null;
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              'Whole stock available or quantity taken for this cycle (<= Available Stock)',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Shed Weight
          TextFormField(
            controller: _shedWeightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _inputDecoration(
              label: isTamil
                  ? 'கொட்டகை அரவை எடை (kg) *'
                  : 'Shed Weight * (shredded / segregated to Pit)',
              hint: '40.00',
              suffix: 'kg',
              isDark: isDark,
            ),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter shed weight';
              final val = double.tryParse(v.trim());
              if (val == null) return 'Invalid number';
              if (val > _totalWeight) {
                return 'Cannot exceed total weight taken ($_totalWeight kg)';
              }
              return null;
            },
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4, left: 4),
            child: Text(
              'Cannot exceed total weight taken or available stock.',
              style: TextStyle(
                fontSize: 10,
                color: Colors.grey[500],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Balance Weight (auto-calculated)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E).withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: const Color(0xFF0F766E).withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    const Icon(Icons.calculate_outlined,
                        size: 18, color: Color(0xFF0F766E)),
                    const SizedBox(width: 8),
                    Text(
                      isTamil
                          ? 'மீதமுள்ள எடை (தானாக கணக்கிடப்பட்டது):'
                          : 'Balance Weight (auto-calculated):',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                  ],
                ),
                Text(
                  '${_balanceWeight.toStringAsFixed(2)} kg',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F766E),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricBox({
    required String title,
    required String value,
    required Color color,
    required bool isDark,
    bool isBold = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 10,
              color: isDark ? Colors.white70 : Colors.grey[600],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPitSelectionCard(bool isDark, bool isTamil) {
    final pit = _selectedPit;
    final cycle = pit?.cycleStatus;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isLoadingPits)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text('Loading live pit cycles...'),
                ],
              ),
            ),

          // Pit Number Dropdown
          DropdownButtonFormField<int>(
            value: _selectedPitNumber,
            decoration: _inputDecoration(
              label: isTamil ? 'குழி எண் *' : 'Pit Number *',
              hint: '-- Select Pit --',
              isDark: isDark,
            ),
            items: _mccPits.map((p) {
              final statusText = p.cycleStatus.canFill
                  ? '[Available - Ready for Fill ${p.cycleStatus.fillCount + 1} of ${p.cycleStatus.maxFills}]'
                  : '[${p.cycleStatus.statusLabel}]';
              return DropdownMenuItem(
                value: p.pitNumber,
                child: Text(
                  'Pit ${p.pitNumber} $statusText',
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: p.cycleStatus.canFill
                        ? FontWeight.bold
                        : FontWeight.normal,
                    color: p.cycleStatus.canFill
                        ? const Color(0xFF16A34A)
                        : null,
                  ),
                ),
              );
            }).toList(),
            onChanged: (val) {
              setState(() => _selectedPitNumber = val);
            },
            validator: (v) => v == null ? 'Please select a Pit' : null,
          ),
          const SizedBox(height: 10),

          // Selected Pit Live Info Card (Matching Web Screenshot)
          if (pit != null && cycle != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: cycle.canFill
                      ? const Color(0xFF16A34A).withValues(alpha: 0.4)
                      : const Color(0xFFCBD5E1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pit ${pit.pitNumber} [Batch ${cycle.batch}]',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 3),
                        decoration: BoxDecoration(
                          color: cycle.canFill
                              ? const Color(0xFF16A34A).withValues(alpha: 0.15)
                              : Colors.grey.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          cycle.statusLabel,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: cycle.canFill
                                ? const Color(0xFF16A34A)
                                : Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Current Fill: ${cycle.fillCount} of ${cycle.maxFills} fills | Cycle Accumulated Weight: ${cycle.totalWeight.toStringAsFixed(2)} kg',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white70 : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Next Allowed Date: ${cycle.nextAllowedDate ?? '-'}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white54 : const Color(0xFF64748B),
                    ),
                  ),
                  if (cycle.reason != null && !cycle.canFill) ...[
                    const SizedBox(height: 6),
                    Text(
                      cycle.reason!,
                      style: const TextStyle(
                        fontSize: 11,
                        color: Color(0xFFB45309),
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Pit Weight Entry (kg)
          TextFormField(
            controller: _pitWeightController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: _inputDecoration(
              label: isTamil
                  ? 'குழியில் நிரப்பப்படும் எடை (kg) *'
                  : 'Pit Weight Entry (kg) * (> 0 and <= shed weight)',
              hint: '35.00',
              suffix: 'kg',
              isDark: isDark,
            ),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return 'Enter pit weight entry';
              final val = double.tryParse(v.trim());
              if (val == null) return 'Invalid number';
              if (val <= 0) return 'Must be greater than 0';
              if (val > _shedWeight) {
                return 'Cannot exceed shed weight ($_shedWeight kg)';
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Pit Photos
          Row(
            children: [
              Text(
                isTamil ? 'குழி புகைப்படங்கள்' : 'Pit Photos:',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.camera_alt_outlined, size: 16),
                label: Text(isTamil ? 'புகைப்படம் எடு' : 'Add Photo'),
                onPressed: () => _pickPhoto(
                  isPitPhoto: true,
                ),
              ),
            ],
          ),
          if (_attachedPitPhotos.isNotEmpty) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 65,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _attachedPitPhotos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _attachedPitPhotos[idx],
                          width: 65,
                          height: 65,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _attachedPitPhotos.removeAt(idx));
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(2),
                            child: const Icon(
                              Icons.close,
                              size: 14,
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
  }

  Widget _buildPhotosAndRemarksCard(bool isDark, bool isTamil) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Operation Photos
          Row(
            children: [
              Text(
                isTamil ? 'செயல்பாட்டு புகைப்படங்கள்' : 'Operation Photos:',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              TextButton.icon(
                icon: const Icon(Icons.camera_alt_outlined, size: 16),
                label: Text(isTamil ? 'புகைப்படம் எடு' : 'Add Photo'),
                onPressed: () => _pickPhoto(
                  isPitPhoto: false,
                ),
              ),
            ],
          ),
          if (_attachedPhotos.isNotEmpty) ...[
            const SizedBox(height: 6),
            SizedBox(
              height: 65,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _attachedPhotos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _attachedPhotos[idx],
                          width: 65,
                          height: 65,
                          fit: BoxFit.cover,
                        ),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () {
                            setState(() => _attachedPhotos.removeAt(idx));
                          },
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            padding: const EdgeInsets.all(2),
                            child: const Icon(
                              Icons.close,
                              size: 14,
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
              hint: 'e.g. Morning shredding batch',
              isDark: isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isDark, bool isTamil) {
    return BlocBuilder<MccOperationsBloc, MccOperationsState>(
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
                  backgroundColor: const Color(0xFF0F766E),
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
        borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
      ),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
    );
  }
}
