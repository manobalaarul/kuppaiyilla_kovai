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
import '../../data/models/hotspot_inspection_model.dart';
import '../../domain/usecases/hotspot_cleaning_usecases.dart';

class AddHotspotInspectionScreen extends StatefulWidget {
  final HotspotInspectionItemModel? initialInspection;
  final dynamic hotspotId;

  const AddHotspotInspectionScreen({
    super.key,
    this.initialInspection,
    this.hotspotId,
  });

  static Future<bool?> show(
    BuildContext context, {
    HotspotInspectionItemModel? initialInspection,
    dynamic hotspotId,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddHotspotInspectionScreen(
          initialInspection: initialInspection,
          hotspotId: hotspotId,
        ),
      ),
    );
  }

  @override
  State<AddHotspotInspectionScreen> createState() =>
      _AddHotspotInspectionScreenState();
}

class _AddHotspotInspectionScreenState
    extends State<AddHotspotInspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  bool get isEdit => widget.initialInspection != null;

  ConfigHotspot? _selectedHotspot;
  dynamic _hotspotId;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  bool _locationInitialized = false;
  String _inspectionStatus = 'cleaned';
  late DateTime _inspectionDate;
  File? _inspectionPhoto;
  late TextEditingController _remarksController;
  late TextEditingController _dateController;

  bool _isSubmitting = false;

  static const List<Map<String, String>> _statusOptions = [
    {'key': 'cleaned', 'en': 'Cleaned', 'ta': 'சுத்தம் செய்யப்பட்டது'},
    {
      'key': 'needs_attention',
      'en': 'Needs Attention',
      'ta': 'கவனம் தேவைப்படுகிறது'
    },
    {
      'key': 'not_cleaned',
      'en': 'Not Cleaned',
      'ta': 'சுத்தம் செய்யப்படவில்லை'
    },
  ];

  @override
  void initState() {
    super.initState();
    final item = widget.initialInspection;
    if (item != null) {
      _hotspotId = item.hotspotId;
      _inspectionStatus = item.inspectionStatus.isNotEmpty
          ? item.inspectionStatus
          : 'cleaned';
      _inspectionDate = DateTime.tryParse(item.inspectionDate) ?? DateTime.now();
      _remarksController = TextEditingController(text: item.remarks ?? '');
    } else {
      _hotspotId = widget.hotspotId;
      _inspectionStatus = 'cleaned';
      _inspectionDate = DateTime.now();
      _remarksController = TextEditingController();
    }
    _dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(_inspectionDate),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final configBloc = context.read<ConfigBloc>();
      if (configBloc.state is! ConfigLoaded) {
        configBloc.add(LoadConfigRequested());
      } else {
        setState(() {
          _initializeLocationDefaults((configBloc.state as ConfigLoaded).config);
        });
      }
    });
  }

  void _initializeLocationDefaults(AppConfigModel config) {
    if (_locationInitialized) return;
    _locationInitialized = true;

    if (_hotspotId != null && config.hotspots.isNotEmpty) {
      _selectedHotspot = config.hotspots
          .where((h) => h.id?.toString() == _hotspotId.toString())
          .firstOrNull;
      if (_selectedHotspot != null) {
        _selectedDistrictCode = _selectedHotspot!.districtCode;
        _selectedBlockCode = _selectedHotspot!.blockCode;
        _selectedPanchayatCode = _selectedHotspot!.panchayatCode;
        return;
      }
    }

    if (config.districts.isNotEmpty) {
      _selectedDistrictCode ??= config.districts.first.districtCode;
    }
    if (_selectedBlockCode == null && _selectedDistrictCode != null) {
      final blocks = config.blocks
          .where((b) => b.districtCode == _selectedDistrictCode)
          .toList();
      if (blocks.isNotEmpty) {
        _selectedBlockCode = blocks.first.blockCode;
      }
    }
    if (_selectedPanchayatCode == null && _selectedBlockCode != null) {
      final panchayats = config.panchayats
          .where((p) => p.blockCode == _selectedBlockCode)
          .toList();
      if (panchayats.isNotEmpty) {
        _selectedPanchayatCode = panchayats.first.panchayatCode;
      }
    }

    final matching = _filteredHotspots(config);
    if (matching.isNotEmpty) {
      _selectedHotspot = matching.first;
      _hotspotId = _selectedHotspot?.id;
    } else if (!isEdit && config.hotspots.isNotEmpty) {
      _selectedHotspot = config.hotspots.first;
      _hotspotId = _selectedHotspot?.id;
      _selectedDistrictCode =
          _selectedHotspot?.districtCode ?? _selectedDistrictCode;
      _selectedBlockCode = _selectedHotspot?.blockCode ?? _selectedBlockCode;
      _selectedPanchayatCode =
          _selectedHotspot?.panchayatCode ?? _selectedPanchayatCode;
    }
  }

  List<ConfigHotspot> _filteredHotspots(AppConfigModel? config) {
    if (config == null) return [];
    return config.hotspots.where((h) {
      if (_selectedDistrictCode != null &&
          _selectedDistrictCode!.isNotEmpty &&
          h.districtCode != null &&
          h.districtCode!.isNotEmpty &&
          h.districtCode != _selectedDistrictCode) {
        return false;
      }
      if (_selectedBlockCode != null &&
          _selectedBlockCode!.isNotEmpty &&
          h.blockCode != null &&
          h.blockCode!.isNotEmpty &&
          h.blockCode != _selectedBlockCode) {
        return false;
      }
      if (_selectedPanchayatCode != null &&
          _selectedPanchayatCode!.isNotEmpty &&
          h.panchayatCode != null &&
          h.panchayatCode!.isNotEmpty &&
          h.panchayatCode != _selectedPanchayatCode) {
        return false;
      }
      return true;
    }).toList();
  }

  InputDecoration _dropdownDecoration(bool isDark, {String? hintText}) {
    return InputDecoration(
      hintText: hintText,
      filled: true,
      fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  @override
  void dispose() {
    _remarksController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Hotspot Inspection Photo',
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
      initialDate: _inspectionDate.isBefore(today) ? today : _inspectionDate,
      firstDate: today,
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _inspectionDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;

    final targetHotspotId = _hotspotId ?? _selectedHotspot?.id;
    if (targetHotspotId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a Hotspot'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!isEdit && _inspectionPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload an inspection photo'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final dateStr = DateFormat('yyyy-MM-dd').format(_inspectionDate);
    final remarks = _remarksController.text.trim();

    try {
      Result<Map<String, dynamic>> result;
      if (isEdit) {
        final useCase = di.sl<UpdateHotspotInspectionUseCase>();
        result = await useCase(
          id: widget.initialInspection!.id,
          hotspotId: targetHotspotId,
          inspectionStatus: _inspectionStatus,
          inspectionDate: dateStr,
          photo: _inspectionPhoto,
          remarks: remarks.isNotEmpty ? remarks : null,
        );
      } else {
        final useCase = di.sl<CreateHotspotInspectionUseCase>();
        result = await useCase(
          hotspotId: targetHotspotId,
          inspectionStatus: _inspectionStatus,
          inspectionDate: dateStr,
          photo: _inspectionPhoto,
          remarks: remarks.isNotEmpty ? remarks : null,
        );
      }

      if (!mounted) return;
      setState(() => _isSubmitting = false);

      if (result is Success<Map<String, dynamic>>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              isEdit
                  ? 'Inspection updated successfully'
                  : 'Inspection recorded successfully',
            ),
            backgroundColor: AppColors.completed,
          ),
        );
        Navigator.pop(context, true);
      } else if (result is FailureResult<Map<String, dynamic>>) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.failure.message),
            backgroundColor: AppColors.error,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => _isSubmitting = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('An error occurred: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    if (config != null && !_locationInitialized) {
      _initializeLocationDefaults(config);
    }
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
    final hotspots = _filteredHotspots(config);

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        leading: IconButton(
          tooltip: isTamil ? 'பின்னே' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isEdit
              ? (isTamil ? 'ஆய்வு திருத்துக' : 'Edit Hotspot Inspection')
              : (isTamil ? 'புதிய ஹாட்ஸ்பாட் ஆய்வு' : 'New Hotspot Inspection'),
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header Card
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Icon(
                            Icons.fact_check_rounded,
                            color: AppColors.primary,
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTamil ? 'ஆய்வு விவரங்கள்' : 'Inspection Details',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 16,
                                ),
                              ),
                              Text(
                                isTamil
                                    ? 'ஹாட்ஸ்பாட் தூய்மை நிலை மற்றும் புகைப்படத்தை உள்ளிடவும்'
                                    : 'Record hotspot cleanliness status and geo-photos',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: isDark ? Colors.white60 : Colors.grey[600],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 24),

                    // 1. Hotspot Selection
                    Text(
                      isTamil ? 'ஹாட்ஸ்பாட் இடம் *' : 'Hotspot Location *',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    if (isEdit && widget.initialInspection?.hotspot != null) ...[
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF8FAFC),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '${widget.initialInspection!.hotspot!.hotspotCode} - ${widget.initialInspection!.hotspot!.streetName}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.initialInspection!.hotspot!.panchayatName}, ${widget.initialInspection!.hotspot!.blockName}',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark ? Colors.white70 : Colors.grey[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ] else ...[
                      // District *
                      Text(
                        isTamil ? 'மாவட்டம் *' : 'District Name *',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        value: districts.any(
                              (d) => d.districtCode == _selectedDistrictCode,
                            )
                            ? _selectedDistrictCode
                            : null,
                        isExpanded: true,
                        dropdownColor:
                            isDark ? AppColors.darkSurface : Colors.white,
                        decoration: _dropdownDecoration(
                          isDark,
                          hintText: isTamil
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
                            final nextPanchayats = (config?.panchayats ?? [])
                                .where((p) => p.blockCode == _selectedBlockCode)
                                .toList();
                            _selectedPanchayatCode = nextPanchayats.isNotEmpty
                                ? nextPanchayats.first.panchayatCode
                                : null;
                            final matching = _filteredHotspots(config);
                            _selectedHotspot = matching.isNotEmpty
                                ? matching.first
                                : null;
                            _hotspotId = _selectedHotspot?.id;
                          });
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? (isTamil ? 'தேவையான புலம்' : 'Please select District')
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Block *
                      Text(
                        isTamil ? 'வட்டாரம் *' : 'Block Name *',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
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
                        dropdownColor:
                            isDark ? AppColors.darkSurface : Colors.white,
                        decoration: _dropdownDecoration(
                          isDark,
                          hintText:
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
                            final nextPanchayats = (config?.panchayats ?? [])
                                .where((p) => p.blockCode == val)
                                .toList();
                            _selectedPanchayatCode = nextPanchayats.isNotEmpty
                                ? nextPanchayats.first.panchayatCode
                                : null;
                            final matching = _filteredHotspots(config);
                            _selectedHotspot = matching.isNotEmpty
                                ? matching.first
                                : null;
                            _hotspotId = _selectedHotspot?.id;
                          });
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? (isTamil ? 'தேவையான புலம்' : 'Please select Block')
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Panchayat *
                      Text(
                        isTamil ? 'ஊராட்சி *' : 'Panchayat Name *',
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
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
                        dropdownColor:
                            isDark ? AppColors.darkSurface : Colors.white,
                        decoration: _dropdownDecoration(
                          isDark,
                          hintText: isTamil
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
                            final matching = _filteredHotspots(config);
                            _selectedHotspot = matching.isNotEmpty
                                ? matching.first
                                : null;
                            _hotspotId = _selectedHotspot?.id;
                          });
                        },
                        validator: (val) => val == null || val.isEmpty
                            ? (isTamil
                                  ? 'தேவையான புலம்'
                                  : 'Please select Panchayat')
                            : null,
                      ),
                      const SizedBox(height: 12),

                      // Hotspot *
                      if (hotspots.isEmpty)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: Colors.amber.shade300),
                          ),
                          child: Text(
                            isTamil
                                ? 'தேர்ந்தெடுக்கப்பட்ட இடத்தில் ஹாட்ஸ்பாட்கள் எதுவும் இல்லை.'
                                : 'No Hotspots available for the selected location.',
                            style: const TextStyle(fontSize: 13),
                          ),
                        )
                      else
                        DropdownButtonFormField<ConfigHotspot>(
                          value: hotspots.any(
                                (h) =>
                                    h.id?.toString() ==
                                    _selectedHotspot?.id?.toString(),
                              )
                              ? hotspots.firstWhere(
                                  (h) =>
                                      h.id?.toString() ==
                                      _selectedHotspot?.id?.toString(),
                                )
                              : null,
                          isExpanded: true,
                          dropdownColor:
                              isDark ? AppColors.darkSurface : Colors.white,
                          decoration: _dropdownDecoration(
                            isDark,
                            hintText: isTamil
                                ? 'ஹாட்ஸ்பாட் தேர்ந்தெடுக்கவும்'
                                : 'Select Hotspot',
                          ),
                          items: hotspots.map((h) {
                            return DropdownMenuItem<ConfigHotspot>(
                              value: h,
                              child: Text(
                                '${h.hotspotCode} - ${h.streetName ?? h.panchayatCode ?? ''}',
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontSize: 13),
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedHotspot = val;
                              _hotspotId = val?.id;
                            });
                          },
                          validator: (val) {
                            if (val == null && _hotspotId == null) {
                              return isTamil ? 'தேவையான புலம்' : 'Required field';
                            }
                            return null;
                          },
                        ),
                    ],

                    const SizedBox(height: 16),

                    // 2. Inspection Date
                    Text(
                      isTamil ? 'ஆய்வு தேதி *' : 'Inspection Date *',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _dateController,
                      readOnly: true,
                      decoration: InputDecoration(
                        suffixIcon: const Icon(Icons.calendar_today, size: 18),
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 3. Inspection Status
                    Text(
                      isTamil ? 'ஆய்வு நிலை *' : 'Inspection Status *',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Builder(
                      builder: (context) {
                        final configState = context.watch<ConfigBloc>().state;
                        final configStatuses = configState is ConfigLoaded
                            ? configState.config.inspectionStatuses
                            : const <ConfigStatusItem>[];
                        final options = configStatuses.isNotEmpty
                            ? configStatuses.map((st) {
                                String label = st.value;
                                if (isTamil) {
                                  if (st.key == 'cleaned') {
                                    label = 'சுத்தம் செய்யப்பட்டது';
                                  } else if (st.key == 'needs_attention') {
                                    label = 'கவனம் தேவைப்படுகிறது';
                                  } else if (st.key == 'not_cleaned') {
                                    label = 'சுத்தம் செய்யப்படவில்லை';
                                  }
                                }
                                return InspectionStatusOption(
                                  value: st.key,
                                  label: label,
                                  description: st.description ?? '',
                                  color: badgeColorFromConfig(
                                      st.badgeColor, st.key),
                                  icon: iconForStatusKey(st.key, st.badgeColor),
                                );
                              }).toList()
                            : _statusOptions
                                .map(
                                  (opt) => InspectionStatusOption(
                                    value: opt['key'] ?? '',
                                    label: isTamil
                                        ? (opt['ta'] ?? '')
                                        : (opt['en'] ?? ''),
                                    description: '',
                                    color: badgeColorFromConfig(
                                        null, opt['key'] ?? ''),
                                    icon: iconForStatusKey(
                                        opt['key'] ?? '', null),
                                  ),
                                )
                                .toList();
                        return InspectionStatusSelector(
                          options: options,
                          selectedValue: _inspectionStatus,
                          isDark: isDark,
                          onChanged: (val) =>
                              setState(() => _inspectionStatus = val),
                        );
                      },
                    ),

                    const SizedBox(height: 16),

                    // 4. Inspection Photo
                    Text(
                      isTamil
                          ? 'ஆய்வு புகைப்படம் ${isEdit ? "(விருப்பமானது)" : "*"}'
                          : 'Inspection Photo ${isEdit ? "(Optional)" : "*"}',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 8),
                    if (_inspectionPhoto != null) ...[
                      Stack(
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.file(
                              _inspectionPhoto!,
                              height: 150,
                              width: double.infinity,
                              fit: BoxFit.cover,
                            ),
                          ),
                          Positioned(
                            top: 8,
                            right: 8,
                            child: CircleAvatar(
                              radius: 16,
                              backgroundColor: Colors.black54,
                              child: IconButton(
                                icon: const Icon(Icons.close,
                                    size: 16, color: Colors.white),
                                onPressed: () =>
                                    setState(() => _inspectionPhoto = null),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                    ] else if (isEdit &&
                        widget.initialInspection?.photoUrl != null &&
                        widget.initialInspection!.photoUrl!.isNotEmpty) ...[
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          widget.initialInspection!.photoUrl!,
                          height: 150,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => const Icon(
                            Icons.broken_image,
                            size: 40,
                            color: Colors.grey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    OutlinedButton.icon(
                      onPressed: _capturePhoto,
                      icon: const Icon(Icons.add_a_photo_outlined),
                      label: Text(
                        _inspectionPhoto != null ||
                                (isEdit &&
                                    widget.initialInspection?.photoUrl != null)
                            ? (isTamil ? 'புகைப்படம் மாற்றுக' : 'Change Photo')
                            : (isTamil ? 'புகைப்படம் எடுக்க' : 'Capture Photo'),
                      ),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: BorderSide(color: AppColors.primary),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

                    // 5. Remarks
                    Text(
                      isTamil ? 'குறிப்புகள்' : 'Remarks',
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 13,
                      ),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _remarksController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        hintText: isTamil
                            ? 'ஆய்வு குறித்த கூடுதல் விவரங்கள்...'
                            : 'Enter inspection observations or clean status remarks...',
                        filled: true,
                        fillColor: isDark
                            ? const Color(0xFF1E293B)
                            : const Color(0xFFF8FAFC),
                        contentPadding: const EdgeInsets.all(12),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                          borderSide: BorderSide(
                            color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Submit Button
              SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: _isSubmitting
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(
                          isEdit
                              ? (isTamil ? 'புதுப்பிக்கவும்' : 'Update Inspection')
                              : (isTamil ? 'சமர்ப்பிக்கவும்' : 'Submit Inspection'),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
