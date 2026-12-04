import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/compost_operation_entity.dart';
import '../../domain/usecases/compost_operations_usecases.dart';

class CompostInspectionStatusOption {
  final String code;
  final String nameEn;
  final String nameTa;

  const CompostInspectionStatusOption({
    required this.code,
    required this.nameEn,
    required this.nameTa,
  });

  String getName(bool isTamil) => isTamil ? nameTa : nameEn;
}

class AddCompostUnitInspectionScreen extends StatefulWidget {
  final dynamic operationId;
  final CompostOperationEntity? operation;

  const AddCompostUnitInspectionScreen({
    super.key,
    this.operationId,
    this.operation,
  });

  static Future<bool?> show(
    BuildContext context, {
    dynamic operationId,
    CompostOperationEntity? operation,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddCompostUnitInspectionScreen(
          operationId: operationId,
          operation: operation,
        ),
      ),
    );
  }

  @override
  State<AddCompostUnitInspectionScreen> createState() =>
      _AddCompostUnitInspectionScreenState();
}

class _AddCompostUnitInspectionScreenState
    extends State<AddCompostUnitInspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isLoadingOperations = false;
  String? _operationsLoadError;
  List<CompostOperationEntity> _availableOperations = [];
  CompostOperationEntity? _selectedOperation;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;

  late DateTime _inspectionDate;
  late TextEditingController _dateController;
  final TextEditingController _remarksController = TextEditingController();

  String _inspectionStatus = 'waste_categrozied_processed';
  File? _inspectionPhoto;
  bool _isSubmitting = false;

  static const List<CompostInspectionStatusOption> _fallbackStatusOptions = [
    CompostInspectionStatusOption(
      code: 'waste_categrozied_processed',
      nameEn: 'Waste Categorized & Processed',
      nameTa: 'கழிவு தரம் பிரிக்கப்பட்டு செயலாக்கப்பட்டது',
    ),
    CompostInspectionStatusOption(
      code: 'waste_not_categorized',
      nameEn: 'Waste Not Categorized',
      nameTa: 'கழிவு தரம் பிரிக்கப்படவில்லை',
    ),
    CompostInspectionStatusOption(
      code: 'compost_processing_in_progress',
      nameEn: 'Compost Processing In Progress',
      nameTa: 'உரச் செயலாக்கம் நடைபெறுகிறது',
    ),
  ];

  @override
  void initState() {
    super.initState();
    _inspectionDate = DateTime.now();
    _dateController = TextEditingController(
      text: DateFormat('dd-MM-yyyy').format(_inspectionDate),
    );

    if (widget.operation != null) {
      _selectedOperation = widget.operation;
      _availableOperations = [widget.operation!];
      _selectedDistrictCode = widget.operation!.districtCode;
      _selectedBlockCode = widget.operation!.blockCode;
      _selectedPanchayatCode = widget.operation!.panchayatCode;
    } else {
      _fetchAvailableOperations();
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
    _dateController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _fetchAvailableOperations() async {
    setState(() {
      _isLoadingOperations = true;
      _operationsLoadError = null;
    });

    final useCase = di.sl<GetCompostOperationsUseCase>();
    final result = await useCase();

    if (!mounted) return;

    if (result is Success<List<CompostOperationEntity>>) {
      setState(() {
        _isLoadingOperations = false;
        _availableOperations = result.data;
        if (widget.operationId != null) {
          _selectedOperation = _availableOperations.firstWhere(
            (op) => op.id.toString() == widget.operationId.toString(),
            orElse: () => _availableOperations.first,
          );
        } else if (_availableOperations.isNotEmpty) {
          _selectedOperation = _availableOperations.first;
        }
        if (_selectedOperation != null) {
          _selectedDistrictCode ??= _selectedOperation!.districtCode;
          _selectedBlockCode ??= _selectedOperation!.blockCode;
          _selectedPanchayatCode ??= _selectedOperation!.panchayatCode;
        }
      });
    } else if (result is FailureResult<List<CompostOperationEntity>>) {
      setState(() {
        _isLoadingOperations = false;
        _operationsLoadError = result.failure.message;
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
      lastDate: DateTime.now().add(const Duration(days: 30)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: ColorScheme.light(
              primary: AppColors.primary,
              onPrimary: Colors.white,
              onSurface: Colors.black87,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        _inspectionDate = picked;
        _dateController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _pickPhoto([ImageSource? _]) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Compost Inspection Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        _inspectionPhoto = photo;
      });
    }
  }

  Future<void> _submitInspection() async {
    if (_selectedOperation == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a compost operation record'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (!_formKey.currentState!.validate()) return;

    if (_inspectionPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please upload an inspection photo'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final useCase = di.sl<SubmitCompostUnitInspectionUseCase>();
    final dateStr = DateFormat('yyyy-MM-dd').format(_inspectionDate);

    final result = await useCase(
      operationId: _selectedOperation!.id,
      inspectionStatus: _inspectionStatus,
      inspectionDate: dateStr,
      photo: _inspectionPhoto,
      remarks: _remarksController.text.trim(),
      returnTo: 'inspection_list',
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result is Success<Map<String, dynamic>>) {
      final msg = result.data['message']?.toString() ??
          'Compost unit inspection submitted successfully!';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.completed),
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
  }

  @override
  Widget build(BuildContext context) {
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = isTamil ? 'ta' : 'en';

    // Get current user details for Inspection Officer field
    final authState = context.watch<AuthBloc>().state;
    String officerName = 'Officer';
    if (authState is Authenticated) {
      officerName = authState.user.fullName.isNotEmpty
          ? authState.user.fullName
          : authState.user.username;
    }

    // Config inspection statuses: filter out Cleaned, Needs Attention, Not Cleaned, and allow only first three
    bool isForbiddenStatus(String s) {
      final l = s.toLowerCase();
      return l.contains('cleaned') || l.contains('attention') || l == 'clean';
    }

    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    List<CompostInspectionStatusOption> statusOptions = [];

    if (config != null && config.compostUnitInspectionStatus.isNotEmpty) {
      statusOptions = config.compostUnitInspectionStatus
          .where((c) => !isForbiddenStatus(c.key) && !isForbiddenStatus(c.value))
          .map((c) => CompostInspectionStatusOption(
                code: c.key,
                nameEn: c.value,
                nameTa: c.value,
              ))
          .take(3)
          .toList();
    } else if (config != null && config.compostInspectionStatus.isNotEmpty) {
      statusOptions = config.compostInspectionStatus
          .where((c) => !isForbiddenStatus(c.key) && !isForbiddenStatus(c.value))
          .map((c) => CompostInspectionStatusOption(
                code: c.key,
                nameEn: c.value,
                nameTa: c.value,
              ))
          .take(3)
          .toList();
    }

    if (statusOptions.isEmpty) {
      statusOptions = _fallbackStatusOptions;
    } else if (statusOptions.length < 3) {
      for (final opt in _fallbackStatusOptions) {
        if (!statusOptions.any((s) => s.code == opt.code)) {
          statusOptions.add(opt);
          if (statusOptions.length == 3) break;
        }
      }
    }

    if (!statusOptions.any((s) => s.code == _inspectionStatus)) {
      if (statusOptions.isNotEmpty) {
        _inspectionStatus = statusOptions.first.code;
      }
    }

    return Scaffold(
      backgroundColor:
          isDark ? AppColors.darkBackground : const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: Text(
          isTamil
              ? 'உர அலகு ஆய்வு (Compost Inspection)'
              : 'Add Compost Unit Inspection',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoadingOperations
          ? const Center(child: CircularProgressIndicator())
          : _operationsLoadError != null && _availableOperations.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline,
                          size: 48, color: AppColors.error),
                      const SizedBox(height: 12),
                      Text(
                        _operationsLoadError!,
                        style: const TextStyle(fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _fetchAvailableOperations,
                        icon: const Icon(Icons.refresh),
                        label: Text(isTamil ? 'மீண்டும் முயல்க' : 'Retry'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        // Card 1: Header & Operation Selection
                        _buildInspectionDetailsCard(
                          context,
                          isTamil,
                          isDark,
                          lang,
                          statusOptions,
                          officerName,
                        ),
                        const SizedBox(height: 20),

                        // Action Buttons: Cancel and Save Inspection
                        _buildActionButtons(isTamil),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildInspectionDetailsCard(
    BuildContext context,
    bool isTamil,
    bool isDark,
    String lang,
    List<CompostInspectionStatusOption> statusOptions,
    String officerName,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Blue Section Header matching Image 2
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: const BoxDecoration(
              color: Color(0xFF0E526E), // Deep Government Teal/Blue
              borderRadius: BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.assignment_turned_in_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  isTamil ? 'ஆய்வு விவரங்கள்' : 'Inspection Details',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(16),
            child: Builder(
              builder: (context) {
                final configState = context.watch<ConfigBloc>().state;
                final config =
                    configState is ConfigLoaded ? configState.config : null;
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

                final filteredOperations = _availableOperations.where((op) {
                  if (_selectedDistrictCode != null &&
                      _selectedDistrictCode!.isNotEmpty &&
                      op.districtCode.isNotEmpty &&
                      op.districtCode != _selectedDistrictCode) {
                    return false;
                  }
                  if (_selectedBlockCode != null &&
                      _selectedBlockCode!.isNotEmpty &&
                      op.blockCode.isNotEmpty &&
                      op.blockCode != _selectedBlockCode) {
                    return false;
                  }
                  if (_selectedPanchayatCode != null &&
                      _selectedPanchayatCode!.isNotEmpty &&
                      op.panchayatCode.isNotEmpty &&
                      op.panchayatCode != _selectedPanchayatCode) {
                    return false;
                  }
                  return true;
                }).toList();

                InputDecoration locDeco(String hint) => InputDecoration(
                      hintText: hint,
                      filled: true,
                      fillColor:
                          isDark ? const Color(0xFF2D3748) : Colors.white,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 10,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: isDark
                              ? Colors.white24
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: isDark
                              ? Colors.white24
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                    );

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Location Dependencies: District -> Block -> Panchayat
                    _buildFieldLabel(
                      isTamil ? 'மாவட்டம் *' : 'District Name *',
                      isDark,
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: districts.any(
                            (d) => d.districtCode == _selectedDistrictCode,
                          )
                          ? _selectedDistrictCode
                          : null,
                      isExpanded: true,
                      decoration: locDeco(
                        isTamil ? '-- மாவட்டம் --' : '-- Choose District --',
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
                          final nextOps = _availableOperations.where((op) {
                            if (_selectedDistrictCode != null &&
                                op.districtCode != _selectedDistrictCode) {
                              return false;
                            }
                            if (_selectedBlockCode != null &&
                                op.blockCode != _selectedBlockCode) {
                              return false;
                            }
                            if (_selectedPanchayatCode != null &&
                                op.panchayatCode != _selectedPanchayatCode) {
                              return false;
                            }
                            return true;
                          }).toList();
                          _selectedOperation = nextOps.isNotEmpty
                              ? nextOps.first
                              : null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    _buildFieldLabel(
                      isTamil ? 'வட்டாரம் *' : 'Block Name *',
                      isDark,
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: blocks.any(
                            (b) => b.blockCode == _selectedBlockCode,
                          )
                          ? _selectedBlockCode
                          : null,
                      isExpanded: true,
                      decoration: locDeco(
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
                          final nextOps = _availableOperations.where((op) {
                            if (_selectedDistrictCode != null &&
                                op.districtCode != _selectedDistrictCode) {
                              return false;
                            }
                            if (_selectedBlockCode != null &&
                                op.blockCode != _selectedBlockCode) {
                              return false;
                            }
                            if (_selectedPanchayatCode != null &&
                                op.panchayatCode != _selectedPanchayatCode) {
                              return false;
                            }
                            return true;
                          }).toList();
                          _selectedOperation = nextOps.isNotEmpty
                              ? nextOps.first
                              : null;
                        });
                      },
                    ),
                    const SizedBox(height: 12),

                    _buildFieldLabel(
                      isTamil ? 'ஊராட்சி *' : 'Panchayat Name *',
                      isDark,
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<String>(
                      value: panchayats.any(
                            (p) => p.panchayatCode == _selectedPanchayatCode,
                          )
                          ? _selectedPanchayatCode
                          : null,
                      isExpanded: true,
                      decoration: locDeco(
                        isTamil ? '-- ஊராட்சி --' : '-- Choose Panchayat --',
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
                          final nextOps = _availableOperations.where((op) {
                            if (_selectedDistrictCode != null &&
                                op.districtCode != _selectedDistrictCode) {
                              return false;
                            }
                            if (_selectedBlockCode != null &&
                                op.blockCode != _selectedBlockCode) {
                              return false;
                            }
                            if (_selectedPanchayatCode != null &&
                                op.panchayatCode != _selectedPanchayatCode) {
                              return false;
                            }
                            return true;
                          }).toList();
                          _selectedOperation = nextOps.isNotEmpty
                              ? nextOps.first
                              : null;
                        });
                      },
                    ),
                    const SizedBox(height: 16),

                    // 1. Compost Operation Record Dropdown
                    _buildFieldLabel(
                      isTamil ? 'உர அலகு செயல்பாட்டு பதிவு *' : 'Compost Operation Record *',
                      isDark,
                    ),
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: isDark ? const Color(0xFF2D3748) : Colors.white,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                        ),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<CompostOperationEntity>(
                          isExpanded: true,
                          value: filteredOperations.contains(_selectedOperation)
                              ? _selectedOperation
                              : null,
                          icon: const Icon(Icons.arrow_drop_down),
                          hint: Text(
                            filteredOperations.isEmpty
                                ? (isTamil
                                      ? 'தேர்ந்தெடுக்கப்பட்ட இடத்தில் பதிவுகள் இல்லை'
                                      : 'No operations in selected location')
                                : (isTamil
                                      ? 'பதிவைத் தேர்ந்தெடுக்கவும்'
                                      : 'Select operation record'),
                            style: const TextStyle(fontSize: 13),
                          ),
                          items: filteredOperations.map((op) {
                            final compostName = op.compostUnit?.compostName ??
                                'Compost #${op.compostUnitId}';
                            final panchayat = op.getPanchayatName(lang);
                            final date = op.operationDate.isNotEmpty
                                ? op.operationDate.split('T').first
                                : '';
                            return DropdownMenuItem<CompostOperationEntity>(
                              value: op,
                              child: Text(
                                '$compostName - $panchayat ($date)',
                                style: const TextStyle(fontSize: 13),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (op) {
                            if (op != null) {
                              setState(() => _selectedOperation = op);
                            }
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),

                // 2. Recorded Operation Details Card (Matching Image 2)
                if (_selectedOperation != null)
                  _buildRecordedOperationSummary(
                    _selectedOperation!,
                    isTamil,
                    isDark,
                    lang,
                  ),
                const SizedBox(height: 16),

                // 3. Inspection Status Dropdown
                _buildFieldLabel(
                  isTamil ? 'ஆய்வு நிலை (Inspection Status) *' : 'Inspection Status *',
                  isDark,
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    color: isDark ? const Color(0xFF2D3748) : Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      isExpanded: true,
                      value: _inspectionStatus,
                      items: statusOptions.map((opt) {
                        return DropdownMenuItem<String>(
                          value: opt.code,
                          child: Text(
                            opt.getName(isTamil),
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                      onChanged: (val) {
                        if (val != null) {
                          setState(() => _inspectionStatus = val);
                        }
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // 4. Inspection Date & Inspection Officer Row
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Inspection Date Picker
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel(
                            isTamil ? 'ஆய்வு தேதி *' : 'Inspection Date *',
                            isDark,
                          ),
                          const SizedBox(height: 6),
                          InkWell(
                            onTap: _selectDate,
                            borderRadius: BorderRadius.circular(8),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF2D3748)
                                    : Colors.white,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isDark
                                      ? Colors.white24
                                      : const Color(0xFFCBD5E1),
                                ),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                    MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    _dateController.text,
                                    style: const TextStyle(fontSize: 13),
                                  ),
                                  const Icon(
                                    Icons.calendar_today_rounded,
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
                    const SizedBox(width: 14),

                    // Inspection Officer (Read-only)
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildFieldLabel(
                            isTamil ? 'ஆய்வு அலுவலர்' : 'Inspection Officer',
                            isDark,
                          ),
                          const SizedBox(height: 6),
                          Container(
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
                                    ? Colors.white12
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.badge_outlined,
                                  size: 16,
                                  color: AppColors.primary,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    officerName,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w600,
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
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // 5. Inspection Photo *
                _buildFieldLabel(
                  isTamil ? 'ஆய்வு புகைப்படம் *' : 'Inspection Photo *',
                  isDark,
                ),
                const SizedBox(height: 6),
                _buildPhotoPicker(context, isTamil, isDark),
                const SizedBox(height: 16),

                // 6. Remarks (Optional)
                _buildFieldLabel(
                  isTamil ? 'குறிப்புகள் (விரும்பினால்)' : 'Remarks (Optional)',
                  isDark,
                ),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _remarksController,
                  maxLines: 3,
                  style: const TextStyle(fontSize: 13),
                  decoration: InputDecoration(
                    hintText: isTamil
                        ? 'குறிப்புகள் அல்லது கண்காணிப்புகளை உள்ளிடவும்'
                        : 'Enter any notes or observations',
                    hintStyle: const TextStyle(fontSize: 12, color: Colors.grey),
                    filled: true,
                    fillColor: isDark ? const Color(0xFF2D3748) : Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                      borderSide: BorderSide(
                        color: AppColors.primary,
                        width: 1.5,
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
      ),
    );
  }

  Widget _buildFieldLabel(String label, bool isDark) {
    return Text(
      label,
      style: TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: isDark ? Colors.white70 : const Color(0xFF334155),
      ),
    );
  }

  /// Recorded Operation Details Card matching Image 2
  Widget _buildRecordedOperationSummary(
    CompostOperationEntity op,
    bool isTamil,
    bool isDark,
    String lang,
  ) {
    final compostName =
        op.compostUnit?.compostName ?? 'Compost #${op.compostUnitId}';
    final vehicle = (op.doorToDoorVehicleNumber != null &&
            op.doorToDoorVehicleNumber!.isNotEmpty)
        ? op.doorToDoorVehicleNumber!
        : 'N/A';
    final opDate = op.operationDate.isNotEmpty
        ? op.operationDate.split('T').first
        : 'N/A';
    final panchayat = op.getPanchayatName(lang);
    final totalWeight = '${op.totalWeightKg} kg';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.info_outline,
                size: 16,
                color: Color(0xFF0E526E),
              ),
              const SizedBox(width: 6),
              Text(
                isTamil
                    ? 'பதிவு செய்யப்பட்ட செயல்பாட்டு விவரங்கள்'
                    : 'Recorded Operation Details',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0E526E),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Two-column grid matching Image 2
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Column 1
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryRow(
                      isTamil ? 'உர அலகு:' : 'Compost Unit:',
                      compostName,
                      isDark,
                    ),
                    const SizedBox(height: 6),
                    _buildSummaryRow(
                      isTamil ? 'ஊராட்சி:' : 'Panchayat:',
                      panchayat,
                      isDark,
                    ),
                    const SizedBox(height: 6),
                    _buildSummaryRow(
                      isTamil ? 'மொத்த எடை:' : 'Total Weight:',
                      totalWeight,
                      isDark,
                      isHighlight: true,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),

              // Column 2
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSummaryRow(
                      isTamil ? 'வாகனம்:' : 'Vehicle:',
                      vehicle,
                      isDark,
                    ),
                    const SizedBox(height: 6),
                    _buildSummaryRow(
                      isTamil ? 'தேதி:' : 'Operation Date:',
                      opDate,
                      isDark,
                    ),
                    const SizedBox(height: 6),
                    _buildSummaryRow(
                      isTamil ? 'கழிவு செயலாக்கம்:' : 'Waste Processed:',
                      totalWeight,
                      isDark,
                      isHighlight: true,
                    ),
                  ],
                ),
              ),
            ],
          ),

          // Photos preview (if any)
          if (op.photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 48,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: op.photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 6),
                itemBuilder: (ctx, pIdx) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: Image.network(
                      op.photos[pIdx],
                      width: 48,
                      height: 48,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 48,
                        height: 48,
                        color: Colors.grey[300],
                        child: const Icon(Icons.broken_image, size: 16),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSummaryRow(
    String label,
    String value,
    bool isDark, {
    bool isHighlight = false,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? Colors.white60 : const Color(0xFF64748B),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: isHighlight
                ? AppColors.primary
                : (isDark ? Colors.white : const Color(0xFF1E293B)),
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    );
  }

  Widget _buildPhotoPicker(BuildContext context, bool isTamil, bool isDark) {
    if (_inspectionPhoto != null) {
      return Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D3748) : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: const Color(0xFF10B981), width: 1.5),
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(6),
              child: Image.file(
                _inspectionPhoto!,
                width: 64,
                height: 64,
                fit: BoxFit.cover,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.check_circle,
                        color: Color(0xFF10B981),
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isTamil ? 'புகைப்படம் இணைக்கப்பட்டது' : 'Photo Selected',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF10B981),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _inspectionPhoto!.path.split(Platform.pathSeparator).last,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white60 : Colors.grey[600],
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline, color: Colors.redAccent),
              onPressed: () => setState(() => _inspectionPhoto = null),
            ),
          ],
        ),
      );
    }

    return InkWell(
      onTap: _pickPhoto,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF2D3748) : const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? Colors.white24 : const Color(0xFFCBD5E1),
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 32,
              color: isDark ? Colors.white60 : const Color(0xFF64748B),
            ),
            const SizedBox(height: 6),
            Text(
              isTamil ? 'புகைப்படம் எடுக்க / தேர்ந்தெடுக்கவும்' : 'Take Photo / Choose File',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : const Color(0xFF334155),
              ),
            ),
            Text(
              isTamil ? '(கேமரா அல்லது கேலரி)' : '(Camera or Gallery)',
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white54 : Colors.grey[500],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButtons(bool isTamil) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        // Cancel Button
        OutlinedButton(
          onPressed: _isSubmitting ? null : () => Navigator.pop(context),
          style: OutlinedButton.styleFrom(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            side: const BorderSide(color: Color(0xFFCBD5E1)),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
          child: Text(
            isTamil ? 'ரத்துசெய்' : 'Cancel',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Color(0xFF64748B),
            ),
          ),
        ),
        const SizedBox(width: 12),

        // Save Inspection Button (Green background matching Image 2)
        ElevatedButton.icon(
          onPressed: _isSubmitting ? null : _submitInspection,
          icon: _isSubmitting
              ? const SizedBox(
                  width: 16,
                  height: 16,
                  child: CircularProgressIndicator(
                    strokeWidth: 2,
                    color: Colors.white,
                  ),
                )
              : const Icon(Icons.check_rounded, size: 18),
          label: Text(
            isTamil ? 'ஆய்வை சேமிக்கவும்' : 'Save Inspection',
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF16A34A), // Emerald Green
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }
}
