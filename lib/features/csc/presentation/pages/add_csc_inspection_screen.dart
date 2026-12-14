import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../../core/widgets/inspection_status_selector.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/csc_entity.dart';
import '../bloc/csc_bloc.dart';

class AddCscInspectionScreen extends StatefulWidget {
  final CscEntity? initialCsc;
  final List<CscEntity> allCscs;

  const AddCscInspectionScreen({
    super.key,
    this.initialCsc,
    this.allCscs = const [],
  });

  static Future<bool?> show(
    BuildContext context, {
    CscEntity? csc,
    List<CscEntity> allCscs = const [],
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<CscBloc>()),
            BlocProvider.value(value: context.read<AuthBloc>()),
            BlocProvider.value(value: context.read<ConfigBloc>()),
          ],
          child: AddCscInspectionScreen(
            initialCsc: csc,
            allCscs: allCscs,
          ),
        ),
      ),
    );
  }

  @override
  State<AddCscInspectionScreen> createState() => _AddCscInspectionScreenState();
}

class _AddCscInspectionScreenState extends State<AddCscInspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late CscEntity? _selectedCsc;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  late TextEditingController _officerController;
  late DateTime _inspectionDate;
  String? _inspectionStatus;
  File? _inspectionPhoto;
  final TextEditingController _remarksController = TextEditingController();

  static const List<ConfigStatusItem> _fallbackInspectionStatuses = [
    ConfigStatusItem(key: 'cleaned', value: 'Cleaned'),
    ConfigStatusItem(key: 'needs_attention', value: 'Needs Attention'),
    ConfigStatusItem(key: 'not_cleaned', value: 'Not Cleaned'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedCsc = widget.initialCsc ??
        (widget.allCscs.isNotEmpty ? widget.allCscs.first : null);
    _selectedDistrictCode = _selectedCsc?.districtCode;
    _selectedBlockCode = _selectedCsc?.blockCode;

    _inspectionDate = DateTime.now();

    final authState = context.read<AuthBloc>().state;
    String officerName = '';
    if (authState is Authenticated) {
      officerName = authState.user.fullName.isNotEmpty
          ? authState.user.fullName
          : authState.user.username;
      _selectedDistrictCode ??= authState.user.districtCode;
      _selectedBlockCode ??= authState.user.blockCode;
      _selectedPanchayatCode ??= authState.user.panchayatCode;
    }
    _officerController = TextEditingController(text: officerName);
    _inspectionStatus = _fallbackInspectionStatuses.first.key;

    if (widget.allCscs.isEmpty) {
      final cscBloc = context.read<CscBloc>();
      if (cscBloc.state.allItems.isEmpty && !cscBloc.state.isLoading) {
        cscBloc.add(const LoadCscListRequested(refresh: true));
      }
    }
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
    _officerController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _capturePhoto() async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'CSC Inspection Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        _inspectionPhoto = photo;
      });
    }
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
                  Image.network(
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
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _submitInspection() {
    if (_selectedCsc == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a Community Sanitary Complex'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_inspectionStatus == null || _inspectionStatus!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select inspection status'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final dateStr = DateFormat('yyyy-MM-dd').format(_inspectionDate);
    final officer = _officerController.text.trim();

    context.read<CscBloc>().add(
          CreateCscInspectionRequested(
            cscId: _selectedCsc!.cscId ?? _selectedCsc!.id,
            masterCscId: _selectedCsc!.masterCscId,
            inspectionStatus: _inspectionStatus!,
            inspectionDate: dateStr,
            inspectionOfficer: officer,
            inspectionPhoto: _inspectionPhoto,
            remarks: _remarksController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    final inspectionStatuses =
        (config != null && config.inspectionStatuses.isNotEmpty)
            ? config.inspectionStatuses
            : _fallbackInspectionStatuses;

    if (_inspectionStatus == null ||
        !inspectionStatuses.any((s) => s.key == _inspectionStatus)) {
      _inspectionStatus = inspectionStatuses.first.key;
    }

    return BlocConsumer<CscBloc, CscState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
            ),
          );
          Navigator.pop(context, true);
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
        final List<CscEntity> cscOptions;
        if (widget.allCscs.isNotEmpty) {
          cscOptions = widget.allCscs;
        } else if (state.allItems.isNotEmpty) {
          cscOptions = state.allItems;
        } else if (config != null && config.cscUnits.isNotEmpty) {
          cscOptions = config.cscUnits
              .map(
                (u) => CscEntity(
                  id: u.id,
                  masterCscId: u.id,
                  cscCode: u.cscCode,
                  cscName: u.cscName,
                  districtCode: u.districtCode,
                  blockCode: u.blockCode,
                  isActive: true,
                  latitude: u.latitude,
                  longitude: u.longitude,
                ),
              )
              .toList();
        } else {
          cscOptions = const [];
        }

        final filteredCscOptions = cscOptions.where((item) {
          if (_selectedDistrictCode != null &&
              _selectedDistrictCode!.isNotEmpty &&
              item.districtCode != null &&
              item.districtCode!.isNotEmpty &&
              item.districtCode != _selectedDistrictCode) {
            return false;
          }
          if (_selectedBlockCode != null &&
              _selectedBlockCode!.isNotEmpty &&
              item.blockCode != null &&
              item.blockCode!.isNotEmpty &&
              item.blockCode != _selectedBlockCode) {
            return false;
          }
          return true;
        }).toList();

        CscEntity? dropdownCsc;
        if (_selectedCsc != null && filteredCscOptions.isNotEmpty) {
          final match = filteredCscOptions.where(
            (item) =>
                item == _selectedCsc ||
                (item.id != null && item.id == _selectedCsc!.id) ||
                (item.cscCode.isNotEmpty &&
                    item.cscCode == _selectedCsc!.cscCode),
          );
          if (match.isNotEmpty) {
            dropdownCsc = match.first;
          }
        }
        final csc = dropdownCsc ?? _selectedCsc;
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

        return Scaffold(
          backgroundColor: isDark
              ? AppColors.darkBackground
              : const Color(0xFFF4F6F9),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              tooltip: isTamil ? 'பின்னே' : 'Back',
              icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
              onPressed: () => Navigator.pop(context),
            ),
            title: Text(
              isTamil ? 'CSC ஆய்வு சேர்க்க' : 'Add CSC Inspection',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                label: Text(
                  isTamil ? 'பின்னே' : 'Back',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isTamil
                      ? 'துப்புரவு நிலை மற்றும் ஆய்வு புகைப்படத்தை சமர்ப்பிக்கவும்.'
                      : 'Submit cleaning status and an inspection photo.',
                    style: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white60 : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Inspection Details Card
                  Container(
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.darkSurface : Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : const Color(0xFFE5E7EB),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.04),
                          blurRadius: 8,
                          offset: const Offset(0, 2),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Card Header
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? AppColors.darkSurface
                                : AppColors.primary.withValues(alpha: 0.08),
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(13),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.assignment_outlined,
                                size: 18,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                isTamil ? 'ஆய்வு விவரங்கள்' : 'Inspection Details',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Location Dependencies: District -> Block
                              _buildLabel(
                                isTamil ? 'மாவட்டம் *' : 'District Name *',
                                isDark,
                              ),
                              DropdownButtonFormField<String>(
                                value: districts.any(
                                      (d) =>
                                          d.districtCode ==
                                          _selectedDistrictCode,
                                    )
                                    ? _selectedDistrictCode
                                    : null,
                                isExpanded: true,
                                hint: Text(
                                  isTamil
                                      ? '-- மாவட்டம் --'
                                      : '-- Choose District --',
                                ),
                                dropdownColor: isDark
                                    ? AppColors.darkSurface
                                    : Colors.white,
                                decoration: _inputDecoration(isDark),
                                items: districts
                                    .map(
                                      (d) => DropdownMenuItem<String>(
                                        value: d.districtCode,
                                        child: Text(
                                          d.getName(lang),
                                          overflow: TextOverflow.ellipsis,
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
                                    final nextCscs = cscOptions.where((item) {
                                      if (_selectedDistrictCode != null &&
                                          item.districtCode != null &&
                                          item.districtCode !=
                                              _selectedDistrictCode) {
                                        return false;
                                      }
                                      if (_selectedBlockCode != null &&
                                          item.blockCode != null &&
                                          item.blockCode != _selectedBlockCode) {
                                        return false;
                                      }
                                      return true;
                                    }).toList();
                                    _selectedCsc = nextCscs.isNotEmpty
                                        ? nextCscs.first
                                        : null;
                                  });
                                },
                              ),
                              const SizedBox(height: 12),

                              _buildLabel(
                                isTamil ? 'வட்டாரம் *' : 'Block Name *',
                                isDark,
                              ),
                              DropdownButtonFormField<String>(
                                value: blocks.any(
                                      (b) => b.blockCode == _selectedBlockCode,
                                    )
                                    ? _selectedBlockCode
                                    : null,
                                isExpanded: true,
                                hint: Text(
                                  isTamil
                                      ? '-- வட்டாரம் --'
                                      : '-- Choose Block --',
                                ),
                                dropdownColor: isDark
                                    ? AppColors.darkSurface
                                    : Colors.white,
                                decoration: _inputDecoration(isDark),
                                items: blocks
                                    .map(
                                      (b) => DropdownMenuItem<String>(
                                        value: b.blockCode,
                                        child: Text(
                                          b.getName(lang),
                                          overflow: TextOverflow.ellipsis,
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
                                    final nextCscs = cscOptions.where((item) {
                                      if (_selectedDistrictCode != null &&
                                          item.districtCode != null &&
                                          item.districtCode !=
                                              _selectedDistrictCode) {
                                        return false;
                                      }
                                      if (_selectedBlockCode != null &&
                                          item.blockCode != null &&
                                          item.blockCode != _selectedBlockCode) {
                                        return false;
                                      }
                                      return true;
                                    }).toList();
                                    _selectedCsc = nextCscs.isNotEmpty
                                        ? nextCscs.first
                                        : null;
                                  });
                                },
                              ),
                              const SizedBox(height: 12),

                              _buildLabel(
                                isTamil ? 'ஊராட்சி *' : 'Panchayat Name *',
                                isDark,
                              ),
                              DropdownButtonFormField<String>(
                                value: panchayats.any(
                                      (p) =>
                                          p.panchayatCode ==
                                          _selectedPanchayatCode,
                                    )
                                    ? _selectedPanchayatCode
                                    : null,
                                isExpanded: true,
                                hint: Text(
                                  isTamil
                                      ? '-- ஊராட்சி --'
                                      : '-- Choose Panchayat --',
                                ),
                                dropdownColor: isDark
                                    ? AppColors.darkSurface
                                    : Colors.white,
                                decoration: _inputDecoration(isDark),
                                items: panchayats
                                    .map(
                                      (p) => DropdownMenuItem<String>(
                                        value: p.panchayatCode,
                                        child: Text(
                                          p.getName(lang),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                    )
                                    .toList(),
                                onChanged: (val) {
                                  setState(() {
                                    _selectedPanchayatCode = val;
                                  });
                                },
                              ),
                              const SizedBox(height: 12),

                              // 1. CSC Selector
                              _buildLabel(
                                isTamil
                                    ? 'சமூக சுகாதார வளாகம் *'
                                    : 'CSC Facility Location *',
                                isDark,
                              ),
                              if (filteredCscOptions.isNotEmpty) ...[
                                DropdownButtonFormField<CscEntity>(
                                  value: dropdownCsc,
                                  isExpanded: true,
                                  hint: Text(
                                    isTamil
                                        ? '-- CSC வளாகத்தைத் தேர்ந்தெடுக்கவும் --'
                                        : '-- Select CSC Facility --',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.grey[600],
                                    ),
                                  ),
                                  dropdownColor: isDark
                                      ? AppColors.darkSurface
                                      : Colors.white,
                                  decoration: _inputDecoration(isDark),
                                  items: filteredCscOptions.map((item) {
                                    return DropdownMenuItem<CscEntity>(
                                      value: item,
                                      child: Text(
                                        item.cscCode.isNotEmpty
                                            ? '${item.cscCode} - ${item.cscName}'
                                            : item.cscName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    if (val != null) {
                                      setState(() => _selectedCsc = val);
                                    }
                                  },
                                ),
                              ] else if (cscOptions.isNotEmpty) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: Colors.amber.shade300,
                                    ),
                                  ),
                                  child: Text(
                                    isTamil
                                        ? 'தேர்ந்தெடுக்கப்பட்ட இடத்தில் CSC வளாகங்கள் இல்லை.'
                                        : 'No CSC facilities available in selected location.',
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                ),
                              ] else if (state.isLoading) ...[
                                Container(
                                  height: 48,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkSurface
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkCardBorder
                                          : const Color(0xFFD1D5DB),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      SizedBox(
                                        width: 16,
                                        height: 16,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                      const SizedBox(width: 10),
                                      Text(
                                        isTamil
                                            ? 'CSC வளாகங்கள் ஏற்றப்படுகின்றன...'
                                            : 'Loading CSC facilities...',
                                        style: TextStyle(
                                          fontSize: 13,
                                          color: isDark
                                              ? Colors.white60
                                              : Colors.grey[600],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ] else if (_selectedCsc != null) ...[
                                Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 12,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1E293B)
                                        : const Color(0xFFF1F5F9),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkCardBorder
                                          : const Color(0xFFD1D5DB),
                                    ),
                                  ),
                                  child: Text(
                                    '${_selectedCsc!.cscCode} - ${_selectedCsc!.cscName}',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ] else ...[
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 14,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? AppColors.darkSurface
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: isDark
                                          ? AppColors.darkCardBorder
                                          : const Color(0xFFD1D5DB),
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      Icon(
                                        Icons.info_outline,
                                        size: 18,
                                        color: isDark
                                            ? Colors.white60
                                            : Colors.grey[600],
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Text(
                                          isTamil
                                              ? 'CSC வளாகங்கள் எதுவும் கிடைக்கவில்லை'
                                              : 'No CSC facilities available',
                                          style: TextStyle(
                                            fontSize: 13,
                                            color: isDark
                                                ? Colors.white60
                                                : Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                      IconButton(
                                        icon: const Icon(
                                          Icons.refresh,
                                          size: 18,
                                        ),
                                        tooltip: 'Retry',
                                        onPressed: () => context
                                            .read<CscBloc>()
                                            .add(
                                              const LoadCscListRequested(
                                                refresh: true,
                                              ),
                                            ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                              const SizedBox(height: 16),

                              // 2. Recorded Cleaning Details Box
                              if (csc != null) ...[
                                Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    color: isDark
                                        ? const Color(0xFF1E293B)
                                        : const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(10),
                                    border: Border.all(
                                      color: isDark
                                          ? const Color(0xFF334155)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                  ),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isTamil
                                            ? 'பதிவுசெய்யப்பட்ட துப்புரவு விவரங்கள்'
                                            : 'Recorded Cleaning Details',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 14,
                                          color: isDark
                                              ? Colors.white
                                              : const Color(0xFF1E293B),
                                        ),
                                      ),
                                      const Divider(height: 18),
                                      Row(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  isTamil
                                                      ? 'துப்புரவு பணியாளர்:'
                                                      : 'Cleaning Worker:',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: isDark
                                                        ? Colors.white60
                                                        : Colors.grey[600],
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  csc.inchargeName?.isNotEmpty == true
                                                      ? csc.inchargeName!
                                                      : (csc.workerId != null
                                                          ? 'Worker #${csc.workerId}'
                                                          : 'N/A'),
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  isTamil
                                                      ? 'துப்புரவு தேதி:'
                                                      : 'Cleaning Date:',
                                                  style: TextStyle(
                                                    fontSize: 12,
                                                    color: isDark
                                                        ? Colors.white60
                                                        : Colors.grey[600],
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  csc.inspectionDate != null
                                                      ? DateFormat('dd-MM-yyyy')
                                                          .format(
                                                              csc.inspectionDate!)
                                                      : 'N/A',
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.bold,
                                                    fontSize: 13,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),

                                      // Photos Row
                                      SingleChildScrollView(
                                        scrollDirection: Axis.horizontal,
                                        child: Row(
                                          children: [
                                            if (csc.photoBefore?.isNotEmpty ==
                                                true)
                                              _buildPhotoThumbnail(
                                                title: isTamil
                                                    ? 'முன் புகைப்படம்'
                                                    : 'Before cleaning photo',
                                                url: csc.photoBefore!,
                                                isDark: isDark,
                                              ),
                                            if (csc.photoAfter?.isNotEmpty ==
                                                true) ...[
                                              const SizedBox(width: 12),
                                              _buildPhotoThumbnail(
                                                title: isTamil
                                                    ? 'பின் புகைப்படம்'
                                                    : 'After cleaning photo',
                                                url: csc.photoAfter!,
                                                isDark: isDark,
                                              ),
                                            ],
                                            if (csc.photoComplete?.isNotEmpty ==
                                                true) ...[
                                              const SizedBox(width: 12),
                                              _buildPhotoThumbnail(
                                                title: isTamil
                                                    ? 'முடிந்த புகைப்படம்'
                                                    : 'Complete cleaning photo',
                                                url: csc.photoComplete!,
                                                isDark: isDark,
                                              ),
                                            ],
                                            if ((csc.photoBefore?.isEmpty ?? true) &&
                                                (csc.photoAfter?.isEmpty ?? true) &&
                                                (csc.photoComplete?.isEmpty ?? true))
                                              Text(
                                                isTamil
                                                    ? 'புகைப்படங்கள் இல்லை'
                                                    : 'No cleaning photos recorded',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: isDark
                                                      ? Colors.white38
                                                      : Colors.grey[500],
                                                  fontStyle: FontStyle.italic,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 18),
                              ],

                              // 3. Inspection Status Selector
                              _buildLabel(
                                isTamil ? 'ஆய்வு நிலை *' : 'Inspection Status *',
                                isDark,
                              ),
                              const SizedBox(height: 6),
                              InspectionStatusSelector(
                                options: inspectionStatuses.map((st) {
                                  String label = st.value;
                                  if (isTamil) {
                                    if (st.key == 'cleaned') {
                                      label = 'சுத்தம் செய்யப்பட்டது (Cleaned)';
                                    } else if (st.key == 'needs_attention') {
                                      label = 'கவனம் தேவை (Needs Attention)';
                                    } else if (st.key == 'not_cleaned') {
                                      label = 'சுத்தம் செய்யப்படவில்லை (Not Cleaned)';
                                    }
                                  }
                                  return InspectionStatusOption(
                                    value: st.key,
                                    label: label,
                                    description: st.description ?? '',
                                    color: badgeColorFromConfig(st.badgeColor, st.key),
                                    icon: iconForStatusKey(st.key, st.badgeColor),
                                  );
                                }).toList(),
                                selectedValue: _inspectionStatus,
                                isDark: isDark,
                                onChanged: (val) =>
                                    setState(() => _inspectionStatus = val),
                              ),
                              const SizedBox(height: 14),

                              // 4. Inspection Date & Officer
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Inspection Date
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel(
                                          isTamil
                                              ? 'ஆய்வு தேதி *'
                                              : 'Inspection Date *',
                                          isDark,
                                        ),
                                        InkWell(
                                          onTap: null,
                                          child: Container(
                                            height: 48,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? AppColors.darkSurface
                                                  : Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: isDark
                                                    ? AppColors.darkCardBorder
                                                    : const Color(0xFFD1D5DB),
                                              ),
                                            ),
                                            child: Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    DateFormat('dd-MM-yyyy')
                                                        .format(_inspectionDate),
                                                    style: const TextStyle(
                                                      fontSize: 13,
                                                    ),
                                                  ),
                                                ),
                                                const Icon(
                                                  Icons.calendar_today_outlined,
                                                  size: 16,
                                                  color: Colors.grey,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(width: 12),

                                  // Inspection Officer
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        _buildLabel(
                                          isTamil
                                              ? 'ஆய்வு அதிகாரி'
                                              : 'Inspection Officer',
                                          isDark,
                                        ),
                                        TextFormField(
                                          controller: _officerController,
                                          decoration: _inputDecoration(
                                            isDark,
                                            hint: 'Officer Name',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // 5. Inspection Photo
                              _buildLabel(
                                isTamil
                                    ? 'ஆய்வு புகைப்படம் *'
                                    : 'Inspection Photo *',
                                isDark,
                              ),
                              Text(
                                isTamil
                                    ? 'JPG அல்லது PNG புகைப்படம் தேர்வு செய்க'
                                    : 'JPG or PNG format. Clear view of complex.',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 8),

                              if (_inspectionPhoto != null) ...[
                                Stack(
                                  alignment: Alignment.topRight,
                                  children: [
                                    ClipRRect(
                                      borderRadius: BorderRadius.circular(10),
                                      child: Image.file(
                                        _inspectionPhoto!,
                                        height: 160,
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
                                          padding: EdgeInsets.zero,
                                          icon: const Icon(
                                            Icons.close,
                                            size: 18,
                                            color: Colors.white,
                                          ),
                                          onPressed: () => setState(() {
                                            _inspectionPhoto = null;
                                          }),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 10),
                              ],

                              OutlinedButton.icon(
                                onPressed: _capturePhoto,
                                icon: const Icon(
                                  Icons.camera_alt_outlined,
                                  size: 18,
                                ),
                                label: Text(
                                  _inspectionPhoto == null
                                      ? (isTamil
                                          ? 'புகைப்படம் எடு / தேர்வு செய்'
                                          : 'Choose Photo / Capture')
                                      : (isTamil
                                          ? 'புகைப்படத்தை மாற்று'
                                          : 'Change Photo'),
                                ),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.primary,
                                  side: BorderSide(
                                    color: AppColors.primary,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Actions: Cancel & Save Inspection
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor:
                              isDark ? Colors.white70 : Colors.grey[700],
                          side: BorderSide(
                            color: isDark ? Colors.white30 : Colors.grey[400]!,
                          ),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 20,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child: Text(isTamil ? 'ரத்துசெய்' : 'Cancel'),
                      ),
                      const SizedBox(width: 14),
                      ElevatedButton.icon(
                        onPressed: state.isSubmitting ? null : _submitInspection,
                        icon: state.isSubmitting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.check_circle, size: 18),
                        label: Text(
                          state.isSubmitting
                              ? (isTamil ? 'சேமிக்கிறது...' : 'Saving...')
                              : (isTamil
                                  ? 'ஆய்வை சேமி'
                                  : 'Save Inspection'),
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D), // Green
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 22,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildLabel(String text, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : const Color(0xFF374151),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(bool isDark, {String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13,
        color: isDark ? Colors.white38 : Colors.grey[400],
      ),
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : Colors.white,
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
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _buildPhotoThumbnail({
    required String title,
    required String url,
    required bool isDark,
  }) {
    return InkWell(
      onTap: () => _openPhotoPreview(url, title),
      borderRadius: BorderRadius.circular(8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.network(
              url,
              width: 80,
              height: 80,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 80,
                height: 80,
                color: Colors.grey[300],
                alignment: Alignment.center,
                child: const Icon(
                  Icons.broken_image,
                  size: 24,
                  color: Colors.grey,
                ),
              ),
            ),
          ),
          const SizedBox(height: 4),
          SizedBox(
            width: 80,
            child: Text(
              title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w500,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
