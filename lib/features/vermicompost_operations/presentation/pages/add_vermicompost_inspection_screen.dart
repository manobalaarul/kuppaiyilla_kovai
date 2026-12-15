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
import '../../../../core/widgets/inspection_status_selector.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/vermicompost_inspection_entity.dart';
import '../../domain/entities/vermicompost_inspection_form_data_entity.dart';
import '../../domain/usecases/vermicompost_inspections_usecases.dart';

class AddVermicompostInspectionScreen extends StatefulWidget {
  final VermicompostInspectionEntity? inspection;

  const AddVermicompostInspectionScreen({super.key, this.inspection});

  static Future<bool?> show(
    BuildContext context, {
    VermicompostInspectionEntity? inspection,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            AddVermicompostInspectionScreen(inspection: inspection),
      ),
    );
  }

  @override
  State<AddVermicompostInspectionScreen> createState() =>
      _AddVermicompostInspectionScreenState();
}

class _AddVermicompostInspectionScreenState
    extends State<AddVermicompostInspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isLoadingForm = false;
  String? _formError;
  bool _isSubmitting = false;

  // Form options from API
  List<VermicompostInspectionUnitEntity> _vermicompostUnits = [];
  List<VermicompostInspectionStatusOption> _statuses = [];
  VermicompostInspectionOfficerEntity? _officer;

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

  VermicompostInspectionUnitEntity? get _selectedUnit {
    if (_selectedUnitId == null) return null;
    return _vermicompostUnits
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
      _selectedUnitId = item.vermicompostUnitId;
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

    final Result<VermicompostInspectionFormDataEntity> result;
    if (isEditMode) {
      final editUseCase = di.sl<GetVermicompostInspectionEditDataUseCase>();
      result = await editUseCase(widget.inspection!.id);
    } else {
      final formUseCase = di.sl<GetVermicompostInspectionFormDataUseCase>();
      result = await formUseCase();
    }

    if (!mounted) return;

    if (result is Success<VermicompostInspectionFormDataEntity>) {
      final data = result.data;
      setState(() {
        _isLoadingForm = false;

        // Populate units uniquely
        final map = <int, VermicompostInspectionUnitEntity>{};
        for (final u in data.vermicompostUnits) {
          map[u.id] = u;
        }

        // Add passed inspection unit if missing
        if (widget.inspection?.vermicompostUnit != null) {
          map[widget.inspection!.vermicompostUnit!.id] =
              widget.inspection!.vermicompostUnit!;
        } else if (data.selectedUnit != null) {
          map[data.selectedUnit!.id] = data.selectedUnit!;
        }

        _vermicompostUnits = map.values.toList();

        _statuses = data.statuses.isNotEmpty
            ? data.statuses
            : const [
                VermicompostInspectionStatusOption(
                  key: 'cleaned',
                  value: 'Cleaned / Maintained',
                  badgeColor: 'success',
                  description:
                      'Vermicompost unit beds and moisture condition optimal.',
                ),
                VermicompostInspectionStatusOption(
                  key: 'needs_attention',
                  value: 'Needs Attention',
                  badgeColor: 'warning',
                  description:
                      'Vermicompost beds require moisture adjustment or turning.',
                ),
                VermicompostInspectionStatusOption(
                  key: 'not_cleaned',
                  value: 'Not Cleaned',
                  badgeColor: 'danger',
                  description: 'Vermicompost beds unmaintained.',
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

        // Match selected unit ID
        if (_selectedUnitId == null ||
            !_vermicompostUnits.any((u) => u.id == _selectedUnitId)) {
          if (data.selectedUnit != null &&
              _vermicompostUnits.any((u) => u.id == data.selectedUnit!.id)) {
            _selectedUnitId = data.selectedUnit!.id;
          } else if (_vermicompostUnits.isNotEmpty) {
            _selectedUnitId = _vermicompostUnits.first.id;
          }
        }
        final sel = _selectedUnit;
        if (sel != null) {
          _selectedDistrictCode ??= sel.districtCode;
          _selectedBlockCode ??= sel.blockCode;
          _selectedPanchayatCode ??= sel.panchayatCode;
        }
      });
    } else if (result is FailureResult<VermicompostInspectionFormDataEntity>) {
      setState(() {
        _isLoadingForm = false;
        _formError = result.failureOrNull?.message ??
            (result as FailureResult).failure.message;
      });
    }
  }

  Future<void> _pickImage() async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Vermicompost Inspection Photo',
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
                ? 'தயவுசெய்து மண்புழு உர அலகைத் தேர்ந்தெடுக்கவும்'
                : 'Please select a Vermicompost Unit',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (!isEditMode && _inspectionPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTamil
                ? 'தயவுசெய்து ஆய்வு புகைப்படத்தை பதிவேற்றவும்'
                : 'Please capture or upload an inspection photo',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      _isSubmitting = true;
    });

    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final remarks = _remarksController.text.trim();

    if (isEditMode) {
      final updateUseCase = di.sl<UpdateVermicompostInspectionUseCase>();
      final result = await updateUseCase(
        id: widget.inspection!.id,
        vermicompostUnitId: _selectedUnitId!,
        inspectionStatus: _selectedStatus,
        inspectionDate: dateStr,
        remarks: remarks.isNotEmpty ? remarks : null,
        photo: _inspectionPhoto,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (result is Success<Map<String, dynamic>>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.data['message']?.toString() ??
                  (isTamil
                      ? 'மண்புழு ஆய்வு வெற்றிகரமாக புதுப்பிக்கப்பட்டது'
                      : 'Vermicompost inspection updated successfully'),
            ),
            backgroundColor: const Color(0xFF16A34A),
          ),
        );
        Navigator.pop(context, true);
      } else if (result is FailureResult<Map<String, dynamic>>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.failure.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    } else {
      final createUseCase = di.sl<CreateVermicompostInspectionUseCase>();
      final result = await createUseCase(
        vermicompostUnitId: _selectedUnitId!,
        inspectionStatus: _selectedStatus,
        inspectionDate: dateStr,
        remarks: remarks.isNotEmpty ? remarks : null,
        photo: _inspectionPhoto,
      );

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (result is Success<Map<String, dynamic>>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              result.data['message']?.toString() ??
                  (isTamil
                      ? 'மண்புழு ஆய்வு வெற்றிகரமாகப் பதிவு செய்யப்பட்டது'
                      : 'Vermicompost inspection recorded successfully'),
            ),
            backgroundColor: const Color(0xFF16A34A),
          ),
        );
        Navigator.pop(context, true);
      } else if (result is FailureResult<Map<String, dynamic>>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.failure.message),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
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
    final filteredUnits = _vermicompostUnits.where((u) {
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

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : const Color(0xFFF1F5F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: const Color(0xFF15803D), // Forest Green
        leading: IconButton(
          tooltip: isTamil ? 'பின்னே' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              isEditMode
                  ? (isTamil
                      ? 'மண்புழு ஆய்வைத் திருத்து'
                      : 'Edit Vermicompost Inspection')
                  : (isTamil
                      ? 'புதிய மண்புழு ஆய்வு'
                      : 'Add Vermicompost Inspection'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              isTamil
                  ? 'மண்புழு உர மையம் & படுக்கைகள் ஆய்வு'
                  : 'Vermicompost Facility & Bed Moisture Inspection Form',
              style: const TextStyle(fontSize: 10, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: _isLoadingForm
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(color: Color(0xFF15803D)),
                  const SizedBox(height: 16),
                  Text(
                    isTamil
                        ? 'படிவத் தரவு ஏற்றப்படுகிறது...'
                        : 'Loading inspection form data...',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white70 : Colors.grey[700],
                    ),
                  ),
                ],
              ),
            )
          : _formError != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        const Icon(Icons.error_outline,
                            size: 48, color: Colors.red),
                        const SizedBox(height: 12),
                        Text(
                          _formError!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 14),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: _loadFormData,
                          icon: const Icon(Icons.refresh),
                          label: Text(isTamil ? 'மீண்டும் முயற்சி' : 'Retry'),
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
                      // 1. Location Hierarchy (Cascading District -> Block -> Panchayat)
                      _buildSectionCard(
                        isDark: isDark,
                        icon: Icons.location_on_outlined,
                        title: isTamil
                            ? 'இருப்பிட விவரம் (Location Hierarchy)'
                            : 'Location Hierarchy',
                        subtitle: isTamil
                            ? 'மாவட்டம், வட்டாரம் மற்றும் ஊராட்சியைத் தேர்ந்தெடுக்கவும்'
                            : 'Select District, Block, and Panchayat to filter Vermicompost Units',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTamil
                                  ? 'மாவட்டம் (District) *'
                                  : 'District Name *',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: districts.any(
                                    (d) =>
                                        d.districtCode == _selectedDistrictCode,
                                  )
                                  ? _selectedDistrictCode
                                  : null,
                              isExpanded: true,
                              decoration: _inputDecoration(isDark),
                              hint: Text(
                                isTamil
                                    ? '-- மாவட்டம் --'
                                    : '-- Choose District --',
                              ),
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
                                  final nextPanchayats =
                                      (config?.panchayats ?? [])
                                          .where(
                                            (p) =>
                                                p.blockCode ==
                                                _selectedBlockCode,
                                          )
                                          .toList();
                                  _selectedPanchayatCode =
                                      nextPanchayats.isNotEmpty
                                      ? nextPanchayats.first.panchayatCode
                                      : null;
                                  final nextUnits = _vermicompostUnits.where((
                                    u,
                                  ) {
                                    if (_selectedDistrictCode != null &&
                                        u.districtCode != null &&
                                        u.districtCode !=
                                            _selectedDistrictCode) {
                                      return false;
                                    }
                                    if (_selectedBlockCode != null &&
                                        u.blockCode != null &&
                                        u.blockCode != _selectedBlockCode) {
                                      return false;
                                    }
                                    if (_selectedPanchayatCode != null &&
                                        u.panchayatCode != null &&
                                        u.panchayatCode !=
                                            _selectedPanchayatCode) {
                                      return false;
                                    }
                                    return true;
                                  }).toList();
                                  _selectedUnitId = nextUnits.isNotEmpty
                                      ? nextUnits.first.id
                                      : null;
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isTamil ? 'வட்டாரம் (Block) *' : 'Block Name *',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: blocks.any(
                                    (b) => b.blockCode == _selectedBlockCode,
                                  )
                                  ? _selectedBlockCode
                                  : null,
                              isExpanded: true,
                              decoration: _inputDecoration(isDark),
                              hint: Text(
                                isTamil ? '-- வட்டாரம் --' : '-- Choose Block --',
                              ),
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
                                  final nextPanchayats =
                                      (config?.panchayats ?? [])
                                          .where((p) => p.blockCode == val)
                                          .toList();
                                  _selectedPanchayatCode =
                                      nextPanchayats.isNotEmpty
                                      ? nextPanchayats.first.panchayatCode
                                      : null;
                                  final nextUnits = _vermicompostUnits.where((
                                    u,
                                  ) {
                                    if (_selectedDistrictCode != null &&
                                        u.districtCode != null &&
                                        u.districtCode !=
                                            _selectedDistrictCode) {
                                      return false;
                                    }
                                    if (_selectedBlockCode != null &&
                                        u.blockCode != null &&
                                        u.blockCode != _selectedBlockCode) {
                                      return false;
                                    }
                                    if (_selectedPanchayatCode != null &&
                                        u.panchayatCode != null &&
                                        u.panchayatCode !=
                                            _selectedPanchayatCode) {
                                      return false;
                                    }
                                    return true;
                                  }).toList();
                                  _selectedUnitId = nextUnits.isNotEmpty
                                      ? nextUnits.first.id
                                      : null;
                                });
                              },
                            ),
                            const SizedBox(height: 12),
                            Text(
                              isTamil
                                  ? 'கிராம ஊராட்சி (Panchayat) *'
                                  : 'Panchayat Name *',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white70 : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<String>(
                              value: panchayats.any(
                                    (p) =>
                                        p.panchayatCode ==
                                        _selectedPanchayatCode,
                                  )
                                  ? _selectedPanchayatCode
                                  : null,
                              isExpanded: true,
                              decoration: _inputDecoration(isDark),
                              hint: Text(
                                isTamil
                                    ? '-- ஊராட்சி --'
                                    : '-- Choose Panchayat --',
                              ),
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
                                  final nextUnits = _vermicompostUnits.where((
                                    u,
                                  ) {
                                    if (_selectedDistrictCode != null &&
                                        u.districtCode != null &&
                                        u.districtCode !=
                                            _selectedDistrictCode) {
                                      return false;
                                    }
                                    if (_selectedBlockCode != null &&
                                        u.blockCode != null &&
                                        u.blockCode != _selectedBlockCode) {
                                      return false;
                                    }
                                    if (_selectedPanchayatCode != null &&
                                        u.panchayatCode != null &&
                                        u.panchayatCode !=
                                            _selectedPanchayatCode) {
                                      return false;
                                    }
                                    return true;
                                  }).toList();
                                  _selectedUnitId = nextUnits.isNotEmpty
                                      ? nextUnits.first.id
                                      : null;
                                });
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 2. Unit & Inspection Details
                      _buildSectionCard(
                        isDark: isDark,
                        icon: Icons.fact_check_rounded,
                        title: isTamil
                            ? 'ஆய்வு விவரங்கள்'
                            : 'Unit & Inspection Details',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Vermicompost Unit Selector
                            Text(
                              isTamil
                                  ? 'மண்புழு உர அலகு *'
                                  : 'Vermicompost Unit *',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            DropdownButtonFormField<int>(
                              value: filteredUnits
                                      .any((u) => u.id == _selectedUnitId)
                                  ? _selectedUnitId
                                  : null,
                              isExpanded: true,
                              decoration: _inputDecoration(isDark),
                              hint: Text(
                                filteredUnits.isEmpty
                                    ? (isTamil
                                          ? 'தேர்ந்தெடுக்கப்பட்ட இடத்தில் அலகுகள் இல்லை'
                                          : 'No Vermicompost units in selected location')
                                    : (isTamil
                                          ? '-- அலகைத் தேர்ந்தெடுக்கவும் --'
                                          : '-- Select Vermicompost Unit --'),
                                style: const TextStyle(fontSize: 13),
                              ),
                              items: filteredUnits.map((u) {
                                return DropdownMenuItem<int>(
                                  value: u.id,
                                  child: Text(
                                    u.displayName.isNotEmpty
                                        ? u.displayName
                                        : '${u.vermicompostUnitId} - ${u.vermicompostName}',
                                    style: const TextStyle(fontSize: 13),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                );
                              }).toList(),
                              onChanged: (val) {
                                setState(() {
                                  _selectedUnitId = val;
                                });
                              },
                              validator: (val) => val == null
                                  ? (isTamil
                                      ? 'மண்புழு உர அலகைத் தேர்ந்தெடுக்கவும்'
                                      : 'Please select a Vermicompost Unit')
                                  : null,
                            ),

                            const SizedBox(height: 16),

                            // Inspection Date
                            Text(
                              isTamil ? 'ஆய்வு தேதி *' : 'Inspection Date *',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _dateController,
                              readOnly: true,
                              decoration: _inputDecoration(isDark).copyWith(
                                suffixIcon: const Icon(
                                  Icons.calendar_today_rounded,
                                  size: 18,
                                ),
                              ),
                              validator: (v) => v == null || v.isEmpty
                                  ? (isTamil
                                      ? 'தேதியை உள்ளிடவும்'
                                      : 'Please select date')
                                  : null,
                            ),

                            const SizedBox(height: 16),

                            // Inspection Status
                            Text(
                              isTamil ? 'ஆய்வு நிலை *' : 'Inspection Status *',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),

                            Builder(
                              builder: (context) {
                                final configState =
                                    context.watch<ConfigBloc>().state;
                                final configStatuses =
                                    configState is ConfigLoaded
                                        ? configState.config.inspectionStatuses
                                        : const <ConfigStatusItem>[];
                                final options = configStatuses.isNotEmpty
                                    ? configStatuses
                                        .map(InspectionStatusOption.fromConfigItem)
                                        .toList()
                                    : _statuses
                                        .map(
                                          (s) => InspectionStatusOption(
                                            value: s.key,
                                            label: s.value,
                                            description: s.description ?? '',
                                            color: badgeColorFromConfig(
                                                s.badgeColor, s.key),
                                            icon: iconForStatusKey(
                                                s.key, s.badgeColor),
                                          ),
                                        )
                                        .toList();
                                return InspectionStatusSelector(
                                  options: options,
                                  selectedValue: _selectedStatus,
                                  isDark: isDark,
                                  onChanged: (val) =>
                                      setState(() => _selectedStatus = val),
                                );
                              },
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 16),

                      // 3. Officer Info Card (if available)
                      if (_officer != null) ...[
                        _buildSectionCard(
                          isDark: isDark,
                          icon: Icons.badge_outlined,
                          title: isTamil
                              ? 'ஆய்வு அதிகாரி விவரம்'
                              : 'Inspection Officer',
                          child: Row(
                            children: [
                              const CircleAvatar(
                                backgroundColor: Color(0xFFDCFCE7),
                                radius: 22,
                                child: Icon(
                                  Icons.person,
                                  color: Color(0xFF15803D),
                                  size: 24,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _officer!.name,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: isDark
                                            ? Colors.white
                                            : Colors.black87,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${_officer!.role ?? 'Inspector'} • ${_officer!.mobile ?? _officer!.email ?? ''}',
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark
                                            ? Colors.white60
                                            : Colors.grey[600],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                      ],

                      // 4. Photo & Remarks Card
                      _buildSectionCard(
                        isDark: isDark,
                        icon: Icons.camera_alt_outlined,
                        title: isTamil
                            ? 'புகைப்படம் மற்றும் குறிப்புகள்'
                            : 'Photos & Operational Remarks',
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTamil
                                  ? 'ஆய்வு புகைப்படம் ${isEditMode ? "" : "*"}'
                                  : 'Inspection Photo ${isEditMode ? "(Optional)" : "*"}',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 8),

                            // Photo preview or picker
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
                                  IconButton(
                                    icon: const CircleAvatar(
                                      backgroundColor: Colors.black54,
                                      radius: 14,
                                      child: Icon(Icons.close,
                                          size: 16, color: Colors.white),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        _inspectionPhoto = null;
                                      });
                                    },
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
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 8),
                            ],

                            // Watermarked Camera Button
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton.icon(
                                onPressed: _pickImage,
                                icon: const Icon(Icons.camera_alt, size: 18),
                                label: Text(
                                  isTamil
                                      ? 'புகைப்படம் எடுக்கவும்'
                                      : 'Take Watermarked Photo',
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                      vertical: 12),
                                  shape: RoundedRectangleBorder(
                                    borderRadius:
                                        BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 16),

                            // Remarks
                            Text(
                              isTamil
                                  ? 'ஆய்வுக் குறிப்புகள் (Remarks)'
                                  : 'Inspection Remarks / Notes',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 6),
                            TextFormField(
                              controller: _remarksController,
                              maxLines: 3,
                              decoration: _inputDecoration(isDark).copyWith(
                                hintText: isTamil
                                    ? 'படுக்கை ஈரப்பதம், மண்புழு வளர்ச்சி அல்லது தேவையான நடவடிக்கைகள்...'
                                    : 'Bed moisture, vermi growth notes, or follow-up details...',
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Submit & Cancel Buttons
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: _isSubmitting
                                  ? null
                                  : () => Navigator.pop(context),
                              style: OutlinedButton.styleFrom(
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              child: Text(
                                isTamil ? 'ரத்து செய்' : 'Cancel',
                                style: const TextStyle(
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            flex: 2,
                            child: ElevatedButton.icon(
                              onPressed: _isSubmitting ? null : _handleSubmit,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF15803D),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 14),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              icon: _isSubmitting
                                  ? const SizedBox(
                                      width: 18,
                                      height: 18,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                  : const Icon(Icons.check_circle_rounded,
                                      color: Colors.white),
                              label: Text(
                                _isSubmitting
                                    ? (isTamil
                                        ? 'சேமிக்கிறது...'
                                        : 'Saving...')
                                    : isEditMode
                                        ? (isTamil
                                            ? 'புதுப்பிக்கவும்'
                                            : 'Update Inspection')
                                        : (isTamil
                                            ? 'ஆய்வை சேமிக்கவும்'
                                            : 'Save Inspection'),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
    );
  }

  Widget _buildStatusOptionCard({
    required String value,
    required String label,
    required String description,
    required Color color,
    required IconData icon,
    required bool isDark,
  }) {
    final isSelected = _selectedStatus == value;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedStatus = value;
        });
      },
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: isSelected
              ? color.withValues(alpha: isDark ? 0.25 : 0.12)
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? color
                : (isDark ? Colors.white12 : Colors.grey.shade300),
            width: isSelected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.radio_button_checked : Icons.radio_button_off,
              color: isSelected ? color : Colors.grey,
              size: 20,
            ),
            const SizedBox(width: 10),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.15),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 16),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w600,
                      color: isDark ? Colors.white : Colors.black87,
                    ),
                  ),
                  Text(
                    description,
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
    );
  }

  Widget _buildSectionCard({
    required bool isDark,
    required IconData icon,
    required String title,
    String? subtitle,
    required Widget child,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.15 : 0.03),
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
            color: isDark ? Colors.white60 : Colors.grey[600],
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? Colors.white10 : Colors.grey.shade300,
            ),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : Colors.black87,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(bool isDark) {
    return InputDecoration(
      filled: true,
      fillColor: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? Colors.white12 : Colors.grey.shade300,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? Colors.white12 : Colors.grey.shade300,
        ),
      ),
      focusedBorder: const OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: Color(0xFF15803D), width: 1.5),
      ),
    );
  }
}
