import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../../core/widgets/inspection_status_selector.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/segregation_shed_inspection_entity.dart';
import '../../domain/entities/segregation_shed_operation_entity.dart';
import '../../domain/usecases/segregation_shed_usecases.dart';
import '../bloc/segregation_shed_bloc.dart';

class AddSegregationShedInspectionScreen extends StatefulWidget {
  final SegregationShedInspectionEntity? inspection;
  final SegregationShedOperationEntity? operation;

  const AddSegregationShedInspectionScreen({
    super.key,
    this.inspection,
    this.operation,
  });

  static Future<bool?> show(
    BuildContext context, {
    SegregationShedInspectionEntity? inspection,
    SegregationShedOperationEntity? operation,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddSegregationShedInspectionScreen(
          inspection: inspection,
          operation: operation,
        ),
      ),
    );
  }

  @override
  State<AddSegregationShedInspectionScreen> createState() =>
      _AddSegregationShedInspectionScreenState();
}

class _AddSegregationShedInspectionScreenState
    extends State<AddSegregationShedInspectionScreen> {
  final _formKey = GlobalKey<FormState>();

  bool _isSubmitting = false;

  dynamic _selectedShedUnitId;
  dynamic _selectedOperationId;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  String _selectedStatus = 'cleaned';
  late DateTime _selectedDate;
  late TextEditingController _dateController;
  final TextEditingController _remarksController = TextEditingController();
  File? _inspectionPhoto;

  bool get isEditMode => widget.inspection != null;

  @override
  void initState() {
    super.initState();
    final insp = widget.inspection;
    final op = widget.operation;

    _selectedShedUnitId =
        insp?.segregationShedUnitId ?? op?.scshUnitId ?? op?.shedUnitId;
    _selectedOperationId = insp?.operationId ?? op?.id;
    _selectedDistrictCode = insp?.districtCode ?? op?.districtCode;
    _selectedBlockCode = insp?.blockCode ?? op?.blockCode;
    _selectedPanchayatCode = insp?.panchayatCode ?? op?.panchayatCode;
    _selectedStatus = insp?.inspectionStatus ?? 'cleaned';

    _selectedDate = DateTime.now();
    if (insp != null) {
      final parsedDate = DateTime.tryParse(insp.inspectionDate);
      if (parsedDate != null) {
        _selectedDate = parsedDate;
      }
    }
    _dateController = TextEditingController(
      text: DateFormat('yyyy-MM-dd').format(_selectedDate),
    );
    if (insp?.remarks != null) {
      _remarksController.text = insp!.remarks!;
    }

    final shedBloc = context.read<SegregationShedBloc>();
    if (shedBloc.state.allItems.isEmpty) {
      shedBloc.add(const LoadSegregationShedOperationsRequested(refresh: true));
    }
    if (shedBloc.state.formData == null) {
      shedBloc.add(const LoadSegregationShedFormDataRequested());
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final configBloc = context.read<ConfigBloc>();
      if (configBloc.state is! ConfigLoaded) {
        configBloc.add(LoadConfigRequested());
      } else {
        _ensureDefaultUnit((configBloc.state as ConfigLoaded).config);
      }
    });
  }

  void _ensureDefaultUnit(AppConfigModel config) {
    if (_selectedDistrictCode == null && config.districts.isNotEmpty) {
      _selectedDistrictCode = config.districts.first.districtCode;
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
    if (!isEditMode &&
        _selectedShedUnitId == null &&
        config.scshUnits.isNotEmpty) {
      final matching = config.scshUnits.where((u) {
        if (_selectedDistrictCode != null &&
            u.districtCode.isNotEmpty &&
            u.districtCode != _selectedDistrictCode) {
          return false;
        }
        if (_selectedBlockCode != null &&
            u.blockCode.isNotEmpty &&
            u.blockCode != _selectedBlockCode) {
          return false;
        }
        if (_selectedPanchayatCode != null &&
            u.panchayatCode.isNotEmpty &&
            u.panchayatCode != _selectedPanchayatCode) {
          return false;
        }
        return true;
      }).toList();
      setState(() {
        if (matching.isNotEmpty) {
          _selectedShedUnitId = matching.first.id;
        } else {
          final firstUnit = config.scshUnits.first;
          _selectedShedUnitId = firstUnit.id;
          if (firstUnit.districtCode.isNotEmpty) {
            _selectedDistrictCode = firstUnit.districtCode;
          }
          if (firstUnit.blockCode.isNotEmpty) {
            _selectedBlockCode = firstUnit.blockCode;
          }
          if (firstUnit.panchayatCode.isNotEmpty) {
            _selectedPanchayatCode = firstUnit.panchayatCode;
          }
        }
      });
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Segregation Shed Inspection Photo',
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
    final isTamil = context.read<LanguageBloc>().state.strings.isTamil;
    if (!_formKey.currentState!.validate()) return;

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

    final useCase = di.sl<SubmitSegregationShedInspectionUseCase>();
    final result = await useCase(
      inspectionId: widget.inspection?.id,
      segregationShedUnitId: _selectedShedUnitId,
      operationId: _selectedOperationId,
      inspectionStatus: _selectedStatus,
      inspectionDate: dateStr,
      photo: _inspectionPhoto,
      remarks: remarks.isNotEmpty ? remarks : null,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result is Success<Map<String, dynamic>>) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            result.data['message']?.toString() ??
                (isEditMode
                    ? (isTamil
                          ? 'ஆய்வுப் பதிவு வெற்றிகரமாக புதுப்பிக்கப்பட்டது'
                          : 'Inspection updated successfully')
                    : (isTamil
                          ? 'ஆய்வுப் பதிவு வெற்றிகரமாகச் சேர்க்கப்பட்டது'
                          : 'Inspection recorded successfully')),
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

  @override
  Widget build(BuildContext context) {
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    final shedState = context.watch<SegregationShedBloc>().state;
    final authState = context.watch<AuthBloc>().state;

    final shedUnits = (config?.scshUnits ?? []).where((u) {
      if (_selectedDistrictCode != null &&
          _selectedDistrictCode!.isNotEmpty &&
          u.districtCode.isNotEmpty &&
          u.districtCode != _selectedDistrictCode) {
        return false;
      }
      if (_selectedBlockCode != null &&
          _selectedBlockCode!.isNotEmpty &&
          u.blockCode.isNotEmpty &&
          u.blockCode != _selectedBlockCode) {
        return false;
      }
      if (_selectedPanchayatCode != null &&
          _selectedPanchayatCode!.isNotEmpty &&
          u.panchayatCode.isNotEmpty &&
          u.panchayatCode != _selectedPanchayatCode) {
        return false;
      }
      return true;
    }).toList();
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

    ConfigShedUnit? selectedUnit;
    if (_selectedShedUnitId != null && shedUnits.isNotEmpty) {
      selectedUnit = shedUnits.cast<ConfigShedUnit?>().firstWhere(
            (u) => u?.id.toString() == _selectedShedUnitId.toString(),
            orElse: () => null,
          );
    }

    final allOperations = shedState.allItems;
    final operations = _selectedShedUnitId == null
        ? allOperations
        : allOperations
              .where(
                (o) =>
                    o.scshUnitId?.toString() ==
                        _selectedShedUnitId.toString() ||
                    o.shedUnitId?.toString() ==
                        _selectedShedUnitId.toString() ||
                    o.id.toString() == _selectedOperationId?.toString(),
              )
              .toList();

    final blockCode =
        selectedUnit?.blockCode ??
        _selectedBlockCode ??
        widget.operation?.blockCode ??
        widget.inspection?.blockCode;
    final panchayatCode =
        selectedUnit?.panchayatCode ??
        _selectedPanchayatCode ??
        widget.operation?.panchayatCode ??
        widget.inspection?.panchayatCode;

    String resolvedBlock = widget.inspection?.blockName ?? '';
    if (resolvedBlock.isEmpty || resolvedBlock == blockCode) {
      final b = config?.blocks
          .where((b) => b.blockCode == blockCode)
          .firstOrNull;
      resolvedBlock = b?.getName(lang) ?? blockCode ?? '';
    }

    String resolvedPanchayat = widget.inspection?.panchayatName ?? '';
    if (resolvedPanchayat.isEmpty || resolvedPanchayat == panchayatCode) {
      final p = config?.panchayats
          .where((p) => p.panchayatCode == panchayatCode)
          .firstOrNull;
      resolvedPanchayat = p?.getName(lang) ?? panchayatCode ?? '';
    }

    String officerName = widget.inspection?.inspectorName ?? '';
    String officerSub = widget.inspection?.inspectorRole ?? 'Inspector';
    if (authState is Authenticated) {
      if (officerName.isEmpty) {
        officerName = authState.user.fullName.isNotEmpty
            ? authState.user.fullName
            : authState.user.username;
      }
      final contact = authState.user.phone.isNotEmpty
          ? authState.user.phone
          : authState.user.email;
      final roleLabel = authState.user.role.isNotEmpty
          ? authState.user.role
          : officerSub;
      if (contact.isNotEmpty) {
        officerSub = '$roleLabel • $contact';
      } else {
        officerSub = roleLabel;
      }
    }

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF1F5F9),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: AppColors.primary,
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
                        ? 'ஆய்வைத் திருத்து'
                        : 'Edit Segregation Shed Inspection')
                  : (isTamil
                        ? 'பிரித்தல் கொட்டகை புதிய ஆய்வு'
                        : 'Add Segregation Shed Inspection'),
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              isTamil
                  ? 'பிரித்தல் கொட்டகை அலகு ஆய்வுப் படிவம்'
                  : 'Segregation Shed Facility Inspection Form',
              style: const TextStyle(fontSize: 10, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: BlocListener<ConfigBloc, ConfigState>(
        listener: (context, state) {
          if (state is ConfigLoaded) {
            _ensureDefaultUnit(state.config);
          }
        },
        child: Form(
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
                    : 'Select District, Block, and Panchayat to filter Shed Units',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (selectedUnit != null) ...[
                      Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE8F5E9),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(color: const Color(0xFF81C784)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 14,
                              color: Color(0xFF2E7D32),
                            ),
                            const SizedBox(width: 6),
                            Flexible(
                              child: Text(
                                '${selectedUnit.shedUnitId} ${selectedUnit.shedName} ($resolvedPanchayat, $resolvedBlock)',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: Color(0xFF2E7D32),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                    Text(
                      isTamil ? 'மாவட்டம் (District) *' : 'District Name *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white70 : Colors.black87,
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
                      decoration: _inputDecoration(isDark),
                      hint: Text(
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
                          final nextUnits = (config?.scshUnits ?? []).where((u) {
                            if (_selectedDistrictCode != null &&
                                u.districtCode != _selectedDistrictCode) {
                              return false;
                            }
                            if (_selectedBlockCode != null &&
                                u.blockCode != _selectedBlockCode) {
                              return false;
                            }
                            if (_selectedPanchayatCode != null &&
                                u.panchayatCode != _selectedPanchayatCode) {
                              return false;
                            }
                            return true;
                          }).toList();
                          _selectedShedUnitId = nextUnits.isNotEmpty
                              ? nextUnits.first.id
                              : null;
                          _selectedOperationId = null;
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
                          final nextPanchayats = (config?.panchayats ?? [])
                              .where((p) => p.blockCode == val)
                              .toList();
                          _selectedPanchayatCode = nextPanchayats.isNotEmpty
                              ? nextPanchayats.first.panchayatCode
                              : null;
                          final nextUnits = (config?.scshUnits ?? []).where((u) {
                            if (_selectedDistrictCode != null &&
                                u.districtCode != _selectedDistrictCode) {
                              return false;
                            }
                            if (_selectedBlockCode != null &&
                                u.blockCode != _selectedBlockCode) {
                              return false;
                            }
                            if (_selectedPanchayatCode != null &&
                                u.panchayatCode != _selectedPanchayatCode) {
                              return false;
                            }
                            return true;
                          }).toList();
                          _selectedShedUnitId = nextUnits.isNotEmpty
                              ? nextUnits.first.id
                              : null;
                          _selectedOperationId = null;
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
                            (p) => p.panchayatCode == _selectedPanchayatCode,
                          )
                          ? _selectedPanchayatCode
                          : null,
                      isExpanded: true,
                      decoration: _inputDecoration(isDark),
                      hint: Text(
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
                          final nextUnits = (config?.scshUnits ?? []).where((u) {
                            if (_selectedDistrictCode != null &&
                                u.districtCode != _selectedDistrictCode) {
                              return false;
                            }
                            if (_selectedBlockCode != null &&
                                u.blockCode != _selectedBlockCode) {
                              return false;
                            }
                            if (_selectedPanchayatCode != null &&
                                u.panchayatCode != _selectedPanchayatCode) {
                              return false;
                            }
                            return true;
                          }).toList();
                          _selectedShedUnitId = nextUnits.isNotEmpty
                              ? nextUnits.first.id
                              : null;
                          _selectedOperationId = null;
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
                    // Segregation Shed Unit Selector
                    Text(
                      isTamil
                          ? 'பிரித்தல் கொட்டகை அலகு'
                          : 'Segregation Shed Unit',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<dynamic>(
                      value: selectedUnit?.id,
                      isExpanded: true,
                      decoration: _inputDecoration(isDark),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('-- Select Segregation Shed Unit --'),
                        ),
                        ...shedUnits.map(
                          (unit) => DropdownMenuItem<dynamic>(
                            value: unit.id,
                            child: Text(
                              unit.displayName,
                              style: const TextStyle(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedShedUnitId = val;
                          if (val != null && _selectedOperationId != null) {
                            final stillMatches = allOperations.any(
                              (o) =>
                                  o.id.toString() ==
                                      _selectedOperationId.toString() &&
                                  (o.scshUnitId?.toString() == val.toString() ||
                                      o.shedUnitId?.toString() ==
                                          val.toString()),
                            );
                            if (!stillMatches) {
                              _selectedOperationId = null;
                            }
                          }
                        });
                      },
                    ),

                    const SizedBox(height: 16),

                    // Shed Operation (Optional)
                    Text(
                      isTamil
                          ? 'செயல்பாடு (விருப்பமானது)'
                          : 'Shed Operation (Optional)',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 6),
                    DropdownButtonFormField<dynamic>(
                      value: operations.any(
                            (o) =>
                                o.id.toString() ==
                                _selectedOperationId?.toString(),
                          )
                          ? operations
                                .firstWhere(
                                  (o) =>
                                      o.id.toString() ==
                                      _selectedOperationId?.toString(),
                                )
                                .id
                          : null,
                      isExpanded: true,
                      decoration: _inputDecoration(isDark),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('-- Select Operation --'),
                        ),
                        ...operations.map(
                          (o) => DropdownMenuItem<dynamic>(
                            value: o.id,
                            child: Text(
                              '#${o.id} - ${o.displayName} (${o.operationDate})',
                              style: const TextStyle(fontSize: 13),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        setState(() {
                          _selectedOperationId = val;
                          if (val != null && _selectedShedUnitId == null) {
                            final op = allOperations.firstWhere(
                              (o) => o.id.toString() == val.toString(),
                            );
                            _selectedShedUnitId =
                                op.scshUnitId ?? op.shedUnitId;
                          }
                        });
                      },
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

                    // Inspection Status (Cleaned / Needs Attention / Not Cleaned)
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
                        final configState = context.watch<ConfigBloc>().state;
                        final configStatuses = configState is ConfigLoaded
                            ? configState.config.inspectionStatuses
                            : const <ConfigStatusItem>[];
                        final options = configStatuses.isNotEmpty
                            ? configStatuses
                                .map(InspectionStatusOption.fromConfigItem)
                                .toList()
                            : [
                                InspectionStatusOption(
                                  value: 'cleaned',
                                  label: isTamil
                                      ? 'பராமரிக்கப்பட்டது / தூய்மை'
                                      : 'Cleaned',
                                  description: isTamil
                                      ? 'கொட்டகை தூய்மையாகவும் உகந்த நிலையிலும் உள்ளது'
                                      : 'Shed premises and bins in optimal condition',
                                  color: const Color(0xFF16A34A),
                                  icon: Icons.check_circle_outline,
                                ),
                                InspectionStatusOption(
                                  value: 'needs_attention',
                                  label: isTamil
                                      ? 'கவனம் தேவை'
                                      : 'Needs Attention',
                                  description: isTamil
                                      ? 'சிறிய பராமரிப்பு அல்லது சுத்தம் தேவை'
                                      : 'Minor cleaning or segregation required',
                                  color: const Color(0xFFD97706),
                                  icon: Icons.warning_amber_rounded,
                                ),
                                InspectionStatusOption(
                                  value: 'not_cleaned',
                                  label: isTamil
                                      ? 'சுத்தம் இல்லை'
                                      : 'Not Cleaned',
                                  description: isTamil
                                      ? 'இயங்கவில்லை அல்லது அசுத்தமாக உள்ளது'
                                      : 'Not operational or severely unmaintained',
                                  color: const Color(0xFFDC2626),
                                  icon: Icons.highlight_off_rounded,
                                ),
                              ];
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

              // 3. Officer Info Card
              if (officerName.isNotEmpty) ...[
                _buildSectionCard(
                  isDark: isDark,
                  icon: Icons.badge_outlined,
                  title: isTamil
                      ? 'ஆய்வு அதிகாரி விவரம்'
                      : 'Inspection Officer',
                  child: Row(
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.primary.withValues(
                          alpha: 0.15,
                        ),
                        radius: 22,
                        child: Icon(
                          Icons.person,
                          color: AppColors.primary,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              officerName,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white : Colors.black87,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              officerSub,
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
                              child: Icon(
                                Icons.close,
                                size: 16,
                                color: Colors.white,
                              ),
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
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          widget.inspection!.photoUrl!,
                          width: double.infinity,
                          height: 180,
                          fit: BoxFit.cover,
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],

                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _pickImage,
                        icon: const Icon(Icons.camera_alt, size: 18),
                        label: Text(
                          _inspectionPhoto == null
                              ? (isTamil ? 'புகைப்படம் எடுக்க' : 'Capture Photo')
                              : (isTamil
                                    ? 'புகைப்படம் மாற்றுக'
                                    : 'Change Photo'),
                        ),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 16),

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
                      maxLength: 1000,
                      decoration: _inputDecoration(isDark).copyWith(
                        hintText: isTamil
                            ? 'தூய்மை நிலை, சேமிப்பு அல்லது தேவையான நடவடிக்கைகள்...'
                            : 'Shed cleanliness, storage notes, or required follow-ups...',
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
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: Text(
                        isTamil ? 'ரத்து செய்' : 'Cancel',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: ElevatedButton.icon(
                      onPressed: _isSubmitting ? null : _handleSubmit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        padding: const EdgeInsets.symmetric(vertical: 14),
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
                          : const Icon(
                              Icons.check_circle_rounded,
                              color: Colors.white,
                            ),
                      label: Text(
                        _isSubmitting
                            ? (isTamil ? 'சேமிக்கிறது...' : 'Saving...')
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
                      fontWeight: isSelected
                          ? FontWeight.bold
                          : FontWeight.w600,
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
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Icon(icon, color: AppColors.primary, size: 18),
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
      fillColor: isDark ? const Color(0xFF1E293B) : Colors.white,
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
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
