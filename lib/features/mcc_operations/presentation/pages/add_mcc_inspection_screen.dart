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
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/mcc_inspection_entity.dart';
import '../../domain/entities/mcc_inspection_form_data_entity.dart';
import '../../domain/usecases/mcc_inspections_usecases.dart';

class AddMccInspectionScreen extends StatefulWidget {
  final MccInspectionEntity? inspection;

  const AddMccInspectionScreen({super.key, this.inspection});

  static Future<bool?> show(
    BuildContext context, {
    MccInspectionEntity? inspection,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddMccInspectionScreen(inspection: inspection),
      ),
    );
  }

  @override
  State<AddMccInspectionScreen> createState() => _AddMccInspectionScreenState();
}

class _AddMccInspectionScreenState extends State<AddMccInspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isLoadingForm = false;
  String? _formError;
  bool _isSubmitting = false;

  // Form options from API
  List<MccInspectionUnitEntity> _mccUnits = [];
  List<MccInspectionStatusOption> _statuses = [];
  MccInspectionOfficerEntity? _officer;

  // Selected values
  int? _selectedUnitId;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  late DateTime _selectedDate;
  late TextEditingController _dateController;
  final TextEditingController _remarksController = TextEditingController();
  String _selectedStatus = 'cleaned';
  File? _inspectionPhoto;

  bool get isEditMode => widget.inspection != null;

  MccInspectionUnitEntity? get _selectedUnit {
    if (_selectedUnitId == null) return null;
    return _mccUnits
        .where((u) => u.id == _selectedUnitId)
        .firstOrNull;
  }

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(_selectedDate),
    );

    if (widget.inspection != null) {
      final item = widget.inspection!;
      _selectedUnitId = item.mccUnitId;
      _selectedStatus = item.inspectionStatus;
      if (item.remarks != null) {
        _remarksController.text = item.remarks!;
      }
      final parsedDate = DateTime.tryParse(item.inspectionDate);
      if (parsedDate != null) {
        _selectedDate = parsedDate;
        _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
      }
    }

    _loadFormData();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final configBloc = context.read<ConfigBloc>();
      if (configBloc.state is! ConfigLoaded) {
        configBloc.add(LoadConfigRequested());
      }
    });
  }

  @override
  void dispose() {
    _dateController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadFormData() async {
    setState(() {
      _isLoadingForm = true;
      _formError = null;
    });

    final Result<MccInspectionFormDataEntity> result;
    if (isEditMode) {
      final editUseCase = di.sl<GetMccInspectionEditDataUseCase>();
      result = await editUseCase(widget.inspection!.id);
    } else {
      final formUseCase = di.sl<GetMccInspectionFormDataUseCase>();
      result = await formUseCase();
    }

    if (!mounted) return;

    if (result is Success<MccInspectionFormDataEntity>) {
      final data = result.data;
      setState(() {
        _isLoadingForm = false;

        final map = <int, MccInspectionUnitEntity>{};
        for (final u in data.mccUnits) {
          map[u.id] = u;
        }

        if (widget.inspection?.mccUnit != null) {
          map[widget.inspection!.mccUnit!.id] = widget.inspection!.mccUnit!;
        } else if (data.selectedUnit != null) {
          map[data.selectedUnit!.id] = data.selectedUnit!;
        }

        _mccUnits = map.values.toList();

        _statuses = data.statuses.isNotEmpty
            ? data.statuses
            : const [
                MccInspectionStatusOption(
                  key: 'cleaned',
                  value: 'Cleaned / Maintained',
                  badgeColor: 'success',
                  description:
                      'MCC pits and sorting area verified in optimal condition.',
                ),
                MccInspectionStatusOption(
                  key: 'needs_attention',
                  value: 'Needs Attention',
                  badgeColor: 'warning',
                  description:
                      'MCC pit maintenance or cycle rotation needs attention.',
                ),
                MccInspectionStatusOption(
                  key: 'not_cleaned',
                  value: 'Not Cleaned',
                  badgeColor: 'danger',
                  description: 'MCC unhygienic or pits overflowed.',
                ),
              ];
        _officer = data.officer;

        if (!isEditMode && data.defaultInspectionDate.isNotEmpty) {
          final defDate = DateTime.tryParse(data.defaultInspectionDate);
          if (defDate != null) {
            _selectedDate = defDate;
            _dateController.text =
                DateFormat('yyyy-MM-dd').format(_selectedDate);
          }
        }

        if (_selectedUnitId == null ||
            !_mccUnits.any((u) => u.id == _selectedUnitId)) {
          if (data.selectedUnit != null &&
              _mccUnits.any((u) => u.id == data.selectedUnit!.id)) {
            _selectedUnitId = data.selectedUnit!.id;
          } else if (_mccUnits.isNotEmpty) {
            _selectedUnitId = _mccUnits.first.id;
          }
        }
        final sel = _selectedUnit;
        if (sel != null) {
          _selectedDistrictCode ??= sel.districtCode;
          _selectedBlockCode ??= sel.blockCode;
          _selectedPanchayatCode ??= sel.panchayatCode;
        }
      });
    } else if (result is FailureResult<MccInspectionFormDataEntity>) {
      setState(() {
        _isLoadingForm = false;
        _formError = result.failureOrNull?.message ??
            (result as FailureResult).failure.message;
      });
    }
  }

  Future<void> _pickImage([ImageSource? _]) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'MCC Inspection Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        _inspectionPhoto = photo;
      });
    }
  }

  Future<void> _selectDate() async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(today) ? today : _selectedDate,
      firstDate: today,
      lastDate: DateTime(2035),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _handleSubmit() async {
    final strings = context.read<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;

    if (!_formKey.currentState!.validate()) return;
    if (_selectedUnitId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTamil
                ? 'தயவுசெய்து MCC அலகைத் தேர்ந்தெடுக்கவும்'
                : 'Please select an MCC Unit',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final formattedDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final remarks = _remarksController.text.trim();

    final Result<Map<String, dynamic>> res;
    if (isEditMode) {
      final updateUseCase = di.sl<UpdateMccInspectionUseCase>();
      res = await updateUseCase(
        id: widget.inspection!.id,
        mccUnitId: _selectedUnitId!,
        inspectionDate: formattedDate,
        inspectionStatus: _selectedStatus,
        remarks: remarks.isNotEmpty ? remarks : null,
        photo: _inspectionPhoto,
      );
    } else {
      final createUseCase = di.sl<CreateMccInspectionUseCase>();
      res = await createUseCase(
        mccUnitId: _selectedUnitId!,
        inspectionDate: formattedDate,
        inspectionStatus: _selectedStatus,
        remarks: remarks.isNotEmpty ? remarks : null,
        photo: _inspectionPhoto,
      );
    }

    if (!mounted) return;

    setState(() {
      _isSubmitting = false;
    });

    if (res is Success<Map<String, dynamic>>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTamil
                ? (isEditMode
                    ? 'MCC ஆய்வு வெற்றிகரமாக புதுப்பிக்கப்பட்டது'
                    : 'MCC ஆய்வு வெற்றிகரமாக பதிவு செய்யப்பட்டது')
                : (isEditMode
                    ? 'MCC inspection updated successfully'
                    : 'MCC inspection submitted successfully'),
          ),
          backgroundColor: const Color(0xFF15803D),
        ),
      );
      Navigator.pop(context, true);
    } else if (res is FailureResult<Map<String, dynamic>>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(res.failure.message),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'cleaned':
        return const Color(0xFF15803D);
      case 'needs_attention':
        return const Color(0xFFD97706);
      case 'not_cleaned':
        return const Color(0xFFDC2626);
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final title = isEditMode
        ? (isTamil ? 'MCC ஆய்வு திருத்துதல்' : 'Edit MCC Unit Inspection')
        : (isTamil ? 'புதிய MCC ஆய்வு' : 'Add MCC Unit Inspection');

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : const Color(0xFFF1F5F9),
      appBar: AppBar(
        title: Text(
          title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: Colors.white,
            fontSize: 16,
          ),
        ),
        backgroundColor: const Color(0xFF15803D), // Forest green
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: _isLoadingForm
          ? const Center(
              child: CircularProgressIndicator(color: Color(0xFF15803D)),
            )
          : _formError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.error_outline, size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(
                          _formError!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadFormData,
                          icon: const Icon(Icons.refresh),
                          label: Text(isTamil ? 'மீண்டும் முயற்சிக்கவும்' : 'Retry'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF15803D),
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              : Form(
                  key: _formKey,
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      _buildHeaderBanner(isTamil, isDark),
                      const SizedBox(height: 16),
                      _buildFacilityHierarchySection(isTamil, isDark),
                      const SizedBox(height: 16),
                      _buildUnitAndOfficerSection(isTamil, isDark),
                      const SizedBox(height: 16),
                      _buildInspectionDetailsSection(isTamil, isDark),
                      const SizedBox(height: 16),
                      _buildPhotoAndObservationsSection(isTamil, isDark),
                      const SizedBox(height: 24),
                      _buildSubmitButton(isTamil),
                      const SizedBox(height: 32),
                    ],
                  ),
                ),
    );
  }

  Widget _buildHeaderBanner(bool isTamil, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: const Color(0xFF15803D).withValues(alpha: 0.25),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF15803D).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: const Icon(
              Icons.fact_check_rounded,
              color: Color(0xFF15803D),
              size: 26,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTamil
                      ? 'நுண் உரம் செயலாக்க மையம் (MCC) கள ஆய்வு'
                      : 'Micro Composting Centre (MCC) Facility Inspection',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF15803D),
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  isTamil
                      ? 'கழிவறை தொட்டிகள், மக்கும் குழி சுழற்சி மற்றும் கள தூய்மை நிலை'
                      : 'Pits condition, compost cycle rotation, and hygiene verification',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark ? Colors.white60 : Colors.grey[600],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<MccInspectionUnitEntity> get _filteredMccUnits {
    return _mccUnits.where((u) {
      if (_selectedDistrictCode != null &&
          _selectedDistrictCode!.isNotEmpty &&
          u.districtCode != null &&
          u.districtCode!.isNotEmpty &&
          u.districtCode != _selectedDistrictCode) {
        return false;
      }
      if (_selectedBlockCode != null &&
          _selectedBlockCode!.isNotEmpty &&
          u.blockCode != null &&
          u.blockCode!.isNotEmpty &&
          u.blockCode != _selectedBlockCode) {
        return false;
      }
      if (_selectedPanchayatCode != null &&
          _selectedPanchayatCode!.isNotEmpty &&
          u.panchayatCode != null &&
          u.panchayatCode!.isNotEmpty &&
          u.panchayatCode != _selectedPanchayatCode) {
        return false;
      }
      return true;
    }).toList();
  }

  Widget _buildFacilityHierarchySection(bool isTamil, bool isDark) {
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    final lang = isTamil ? 'ta' : 'en';
    final districts = config?.districts ?? [];
    final blocks = (config?.blocks ?? [])
        .where(
          (b) =>
              _selectedDistrictCode == null ||
              _selectedDistrictCode!.isEmpty ||
              b.districtCode == _selectedDistrictCode,
        )
        .toList();
    final panchayats = (config?.panchayats ?? [])
        .where(
          (p) =>
              _selectedBlockCode == null ||
              _selectedBlockCode!.isEmpty ||
              p.blockCode == _selectedBlockCode,
        )
        .toList();

    InputDecoration dropdownDeco() => InputDecoration(
          filled: true,
          fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 12,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(8),
            borderSide: BorderSide(
              color: isDark ? Colors.white24 : Colors.grey[300]!,
            ),
          ),
        );

    return _buildSectionCard(
      title: isTamil ? 'அலகு அமைவிட வரிசை' : 'Location Hierarchy',
      subtitle: isTamil
          ? 'மாவட்டம், வட்டாரம் மற்றும் ஊராட்சியைத் தேர்ந்தெடுக்கவும்'
          : 'Select District, Block, and Panchayat to filter MCC Units',
      icon: Icons.location_on_outlined,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isTamil ? 'மாவட்டம் *' : 'District Name *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: districts.any((d) => d.districtCode == _selectedDistrictCode)
                ? _selectedDistrictCode
                : null,
            isExpanded: true,
            decoration: dropdownDeco(),
            hint: Text(isTamil ? '-- மாவட்டம் --' : '-- Choose District --'),
            items: districts
                .map(
                  (d) => DropdownMenuItem<String>(
                    value: d.districtCode,
                    child: Text(
                      d.getName(lang),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) {
              setState(() {
                _selectedDistrictCode = val;
                final nextBlocks = (config?.blocks ?? [])
                    .where((b) => b.districtCode == val)
                    .toList();
                _selectedBlockCode = nextBlocks.isNotEmpty
                    ? nextBlocks.first.blockCode
                    : null;
                final nextPanchayats = (config?.panchayats ?? [])
                    .where((p) => p.blockCode == _selectedBlockCode)
                    .toList();
                _selectedPanchayatCode = nextPanchayats.isNotEmpty
                    ? nextPanchayats.first.panchayatCode
                    : null;
                final nextUnits = _filteredMccUnits;
                _selectedUnitId = nextUnits.isNotEmpty
                    ? nextUnits.first.id
                    : null;
              });
            },
          ),
          const SizedBox(height: 10),
          Text(
            isTamil ? 'வட்டாரம் *' : 'Block Name *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: blocks.any((b) => b.blockCode == _selectedBlockCode)
                ? _selectedBlockCode
                : null,
            isExpanded: true,
            decoration: dropdownDeco(),
            hint: Text(isTamil ? '-- வட்டாரம் --' : '-- Choose Block --'),
            items: blocks
                .map(
                  (b) => DropdownMenuItem<String>(
                    value: b.blockCode,
                    child: Text(
                      b.getName(lang),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) {
              setState(() {
                _selectedBlockCode = val;
                final nextPanchayats = (config?.panchayats ?? [])
                    .where((p) => p.blockCode == val)
                    .toList();
                _selectedPanchayatCode = nextPanchayats.isNotEmpty
                    ? nextPanchayats.first.panchayatCode
                    : null;
                final nextUnits = _filteredMccUnits;
                _selectedUnitId = nextUnits.isNotEmpty
                    ? nextUnits.first.id
                    : null;
              });
            },
          ),
          const SizedBox(height: 10),
          Text(
            isTamil ? 'ஊராட்சி *' : 'Panchayat Name *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<String>(
            value: panchayats.any(
                  (p) => p.panchayatCode == _selectedPanchayatCode,
                )
                ? _selectedPanchayatCode
                : null,
            isExpanded: true,
            decoration: dropdownDeco(),
            hint: Text(isTamil ? '-- ஊராட்சி --' : '-- Choose Panchayat --'),
            items: panchayats
                .map(
                  (p) => DropdownMenuItem<String>(
                    value: p.panchayatCode,
                    child: Text(
                      p.getName(lang),
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 13),
                    ),
                  ),
                )
                .toList(),
            onChanged: (val) {
              setState(() {
                _selectedPanchayatCode = val;
                final nextUnits = _filteredMccUnits;
                _selectedUnitId = nextUnits.isNotEmpty
                    ? nextUnits.first.id
                    : null;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget _buildUnitAndOfficerSection(bool isTamil, bool isDark) {
    return _buildSectionCard(
      title: isTamil ? 'அலகு மற்றும் அதிகாரி விவரங்கள்' : 'Unit & Officer Details',
      icon: Icons.apartment_rounded,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isTamil ? 'MCC அலகு *' : 'MCC Unit *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          DropdownButtonFormField<int>(
            value: _filteredMccUnits.any((u) => u.id == _selectedUnitId)
                ? _selectedUnitId
                : null,
            isExpanded: true,
            decoration: InputDecoration(
              filled: true,
              fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: isDark ? Colors.white24 : Colors.grey[300]!,
                ),
              ),
            ),
            hint: Text(
              _filteredMccUnits.isEmpty
                  ? (isTamil
                        ? 'தேர்ந்தெடுக்கப்பட்ட இடத்தில் அலகுகள் இல்லை'
                        : 'No MCC units in selected location')
                  : (isTamil
                        ? '-- MCC அலகைத் தேர்ந்தெடுக்கவும் --'
                        : '-- Select MCC Unit --'),
              style: const TextStyle(fontSize: 13),
            ),
            items: _filteredMccUnits.map((u) {
              return DropdownMenuItem<int>(
                value: u.id,
                child: Text(
                  u.displayName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontSize: 13),
                ),
              );
            }).toList(),
            onChanged: (val) {
              setState(() {
                _selectedUnitId = val;
              });
            },
            validator: (v) => v == null
                ? (isTamil
                    ? 'தயவுசெய்து MCC அலகைத் தேர்ந்தெடுக்கவும்'
                    : 'Please select an MCC Unit')
                : null,
          ),
          const SizedBox(height: 12),
          if (_officer != null) ...[
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.white12 : Colors.grey[300]!,
                ),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 18,
                    backgroundColor: const Color(0xFF15803D).withValues(alpha: 0.15),
                    child: const Icon(
                      Icons.person,
                      size: 20,
                      color: Color(0xFF15803D),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _officer!.name,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          '${_officer!.role ?? 'Inspector'} • ${_officer!.mobile ?? _officer!.username ?? ''}',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildInspectionDetailsSection(bool isTamil, bool isDark) {
    final statusOption = _statuses
        .where((s) => s.key == _selectedStatus)
        .firstOrNull;

    return _buildSectionCard(
      title: isTamil ? 'ஆய்வு விவரங்கள்' : 'Inspection Details',
      icon: Icons.checklist_rounded,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isTamil ? 'ஆய்வு தேதி *' : 'Inspection Date *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          InkWell(
            onTap: _selectDate,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark ? Colors.white24 : Colors.grey[300]!,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    DateFormat('dd-MM-yyyy').format(_selectedDate),
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  const Icon(
                    Icons.calendar_month_rounded,
                    size: 18,
                    color: Color(0xFF15803D),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isTamil ? 'ஆய்வு நிலை *' : 'Inspection Status *',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          Column(
            children: _statuses.map((s) {
              final isSelected = _selectedStatus == s.key;
              final col = _getStatusColor(s.key);
              return Container(
                margin: const EdgeInsets.only(bottom: 8),
                decoration: BoxDecoration(
                  color: isSelected
                      ? col.withValues(alpha: 0.1)
                      : (isDark ? const Color(0xFF1E293B) : Colors.white),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: isSelected
                        ? col
                        : (isDark ? Colors.white12 : Colors.grey[300]!),
                    width: isSelected ? 1.5 : 1,
                  ),
                ),
                child: RadioListTile<String>(
                  value: s.key,
                  groupValue: _selectedStatus,
                  activeColor: col,
                  contentPadding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 0),
                  onChanged: (val) {
                    if (val != null) {
                      setState(() => _selectedStatus = val);
                    }
                  },
                  title: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: col,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          s.value,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: isSelected
                                ? FontWeight.bold
                                : FontWeight.normal,
                            color: isDark ? Colors.white : Colors.black87,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          if (statusOption?.description != null) ...[
            const SizedBox(height: 4),
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: _getStatusColor(_selectedStatus).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: _getStatusColor(_selectedStatus).withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 16,
                    color: _getStatusColor(_selectedStatus),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      statusOption!.description!,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : Colors.black87,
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
  }

  Widget _buildPhotoAndObservationsSection(bool isTamil, bool isDark) {
    return _buildSectionCard(
      title: isTamil ? 'புகைப்படம் மற்றும் குறிப்புகள்' : 'Photo & Observations',
      icon: Icons.camera_alt_outlined,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isTamil ? 'ஆய்வு புகைப்படம்' : 'Inspection Photo',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          if (_inspectionPhoto != null) ...[
            Stack(
              alignment: Alignment.topRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.file(
                    _inspectionPhoto!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.black54,
                    child: IconButton(
                      icon: const Icon(Icons.close, size: 16, color: Colors.white),
                      onPressed: () {
                        setState(() => _inspectionPhoto = null);
                      },
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ] else if (widget.inspection?.photoUrl != null &&
              widget.inspection!.photoUrl!.isNotEmpty) ...[
            Stack(
              alignment: Alignment.topRight,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: Image.network(
                    widget.inspection!.photoUrl!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                    errorBuilder: (_, __, ___) => Container(
                      height: 120,
                      color: Colors.grey[300],
                      child: const Center(
                        child: Icon(Icons.broken_image, size: 36),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
          ],
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: _pickImage,
              icon: const Icon(Icons.camera_alt, size: 16),
              label: Text(
                _inspectionPhoto == null
                    ? (isTamil ? 'புகைப்படம் எடுக்க' : 'Capture Photo')
                    : (isTamil ? 'புகைப்படம் மாற்றுக' : 'Change Photo'),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: const Color(0xFF15803D),
                side: const BorderSide(color: Color(0xFF15803D)),
                padding: const EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ),
          const SizedBox(height: 14),
          Text(
            isTamil ? 'குறிப்புகள் (Remarks)' : 'Remarks & Observations',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
          const SizedBox(height: 6),
          TextFormField(
            controller: _remarksController,
            maxLines: 3,
            decoration: InputDecoration(
              filled: true,
              fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
              hintText: isTamil
                  ? 'கள ஆய்வு பற்றிய குறிப்புகளை உள்ளிடவும்...'
                  : 'Enter inspection remarks, pits condition notes...',
              hintStyle: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white38 : Colors.grey[500],
              ),
              contentPadding: const EdgeInsets.all(12),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: isDark ? Colors.white24 : Colors.grey[300]!,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubmitButton(bool isTamil) {
    return SizedBox(
      height: 48,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _handleSubmit,
        style: ElevatedButton.styleFrom(
          backgroundColor: const Color(0xFF15803D),
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 2,
        ),
        child: _isSubmitting
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
            : Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    isEditMode ? Icons.check_circle_outline : Icons.save_rounded,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    isTamil
                        ? (isEditMode ? 'ஆய்வை புதுப்பிக்கவும்' : 'ஆய்வை சேமிக்கவும்')
                        : (isEditMode
                            ? 'Update MCC Inspection'
                            : 'Save MCC Inspection'),
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    String? subtitle,
    required IconData icon,
    required bool isDark,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(
                  color: const Color(0xFF15803D).withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: const Color(0xFF15803D), size: 18),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        style: TextStyle(
                          fontSize: 10,
                          color: isDark ? Colors.white54 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          child,
        ],
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: isDark ? Colors.white54 : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey[300]!,
            ),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12.5,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ),
      ],
    );
  }
}
