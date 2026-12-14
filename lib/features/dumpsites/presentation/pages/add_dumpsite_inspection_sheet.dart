import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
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
import '../../domain/entities/dumpsite_cleaning_entity.dart';
import '../../domain/entities/dumpsite_entity.dart';
import '../../domain/entities/dumpsite_inspection_entity.dart';
import '../../domain/repositories/dumpsite_repository.dart';
import '../bloc/dumpsite_bloc.dart';
import '../bloc/dumpsite_event.dart';
import '../bloc/dumpsite_state.dart';

class AddDumpsiteInspectionSheet extends StatefulWidget {
  final DumpsiteInspectionEntity? item;

  const AddDumpsiteInspectionSheet({super.key, this.item});

  static Future<void> show(
    BuildContext context, {
    DumpsiteInspectionEntity? item,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<DumpsiteBloc>(),
          child: AddDumpsiteInspectionSheet(item: item),
        ),
      ),
    );
  }

  @override
  State<AddDumpsiteInspectionSheet> createState() =>
      _AddDumpsiteInspectionSheetState();
}

class _AddDumpsiteInspectionSheetState
    extends State<AddDumpsiteInspectionSheet> {
  final _formKey = GlobalKey<FormState>();

  bool get isEdit => widget.item != null;

  List<DumpsiteEntity> _dumpsites = [];
  dynamic _selectedDumpsiteId;
  DumpsiteEntity? _selectedDumpsiteDetails;
  String? _selectedBlockName;
  String? _selectedPanchayatName;
  String? _selectedDistrictName;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  bool _hasCleaning = false;
  DumpsiteInspectionCleaningSummary? _cleaningDetails;

  String _inspectionStatus = 'cleaned';
  String _inspectionDate = DateFormat('yyyy-MM-dd').format(DateTime.now());
  String? _officerDisplay;
  String? _existingPhotoUrl;
  File? _photo;

  late TextEditingController _latController;
  late TextEditingController _lngController;
  late TextEditingController _remarksController;

  bool _isLoadingMeta = false;
  bool _isLoadingDumpsiteDetail = false;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _selectedDumpsiteId = item?.dumpsiteId;
    _inspectionStatus = item?.inspectionStatus ?? 'cleaned';
    if (item?.inspectionDate != null && item!.inspectionDate!.isNotEmpty) {
      _inspectionDate = item.inspectionDate!;
    }
    _existingPhotoUrl = item?.photoUrl;
    _cleaningDetails = item?.cleaningDetails;
    _hasCleaning = item?.cleaningDetails != null;

    _latController = TextEditingController(text: item?.latitude ?? '');
    _lngController = TextEditingController(text: item?.longitude ?? '');
    _remarksController = TextEditingController(text: item?.remarks ?? '');

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final configBloc = context.read<ConfigBloc>();
      if (configBloc.state is! ConfigLoaded) {
        configBloc.add(LoadConfigRequested());
      }
      _loadMetadata();
      if (item == null ||
          (item.latitude == null || item.latitude!.trim().isEmpty) ||
          (item.longitude == null || item.longitude!.trim().isEmpty)) {
        _determineCurrentPosition();
      }
    });
  }

  @override
  void dispose() {
    _latController.dispose();
    _lngController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _loadMetadata() async {
    if (!mounted) return;
    setState(() => _isLoadingMeta = true);

    final repo = di.sl<DumpsiteRepository>();
    final res = isEdit
        ? await repo.getDumpsiteInspectionEditMeta(widget.item!.id)
        : await repo.getDumpsiteInspectionCreateMeta();

    if (!mounted) return;
    if (res is Success<DumpsiteInspectionFormMetadata>) {
      final meta = res.data;
      setState(() {
        _isLoadingMeta = false;
        _dumpsites = meta.dumpsites;
        if (meta.todayDate != null && meta.todayDate!.isNotEmpty && !isEdit) {
          _inspectionDate = meta.todayDate!;
        }
        if (meta.inspection != null) {
          final ins = meta.inspection!;
          _selectedDumpsiteId = ins.dumpsiteId ?? _selectedDumpsiteId;
          _inspectionStatus = ins.inspectionStatus;
          if (ins.inspectionDate != null && ins.inspectionDate!.isNotEmpty) {
            _inspectionDate = ins.inspectionDate!;
          }
          _existingPhotoUrl = ins.photoUrl ?? _existingPhotoUrl;
          if (ins.latitude != null && ins.latitude!.isNotEmpty) {
            _latController.text = ins.latitude!;
          }
          if (ins.longitude != null && ins.longitude!.isNotEmpty) {
            _lngController.text = ins.longitude!;
          }
          if (ins.remarks != null) {
            _remarksController.text = ins.remarks!;
          }
          if (ins.officerName != null && ins.officerName!.isNotEmpty) {
            _officerDisplay = ins.officerRole != null &&
                    ins.officerRole!.isNotEmpty
                ? '${ins.officerName} (${ins.officerRole})'
                : ins.officerName;
          }
        }
        _selectedDumpsiteDetails = meta.selectedDumpsite ??
            meta.dumpsites
                .where((d) => d.id.toString() == _selectedDumpsiteId?.toString())
                .firstOrNull;
        _selectedBlockName = meta.selectedBlockName;
        _selectedPanchayatName = meta.selectedPanchayatName;
        _selectedDistrictName = meta.selectedDistrictName;
        if (_selectedDumpsiteDetails != null) {
          _selectedDistrictCode ??= _selectedDumpsiteDetails!.districtCode;
          _selectedBlockCode ??= _selectedDumpsiteDetails!.blockCode;
          _selectedPanchayatCode ??= _selectedDumpsiteDetails!.panchayatCode;
        }
        _hasCleaning = meta.hasCleaning;
        _cleaningDetails = meta.cleaning ?? _cleaningDetails;
      });
      await _enrichCleaningDetails(
        _selectedDumpsiteId,
        _cleaningDetails?.id ?? widget.item?.dumpsiteCleaningId,
      );
    } else {
      setState(() => _isLoadingMeta = false);
    }
  }

  Future<void> _enrichCleaningDetails(
    dynamic dumpsiteId,
    dynamic cleaningId,
  ) async {
    if (dumpsiteId == null && cleaningId == null) return;
    final repo = di.sl<DumpsiteRepository>();

    dynamic targetCleaningId = cleaningId;
    if (targetCleaningId == null && dumpsiteId != null) {
      final listRes = await repo.getDumpsiteCleanings(dumpsiteId: dumpsiteId);
      if (listRes is Success<List<DumpsiteCleaningEntity>> &&
          listRes.data.isNotEmpty) {
        targetCleaningId = listRes.data.first.id;
      }
    }

    if (targetCleaningId == null || !mounted) return;

    final editRes = await repo.getDumpsiteCleaningEditData(targetCleaningId);
    if (!mounted) return;
    if (editRes
        is Success<({DumpsiteCleaningEntity cleaning, List<ConfigUser> users})>) {
      final c = editRes.data.cleaning;
      final dimStr = (c.dimensions != null && c.dimensions!.isNotEmpty)
          ? c.dimensions
          : (c.lengthM != null && c.breadthM != null && c.heightM != null)
              ? '${c.lengthM!.toStringAsFixed(2)}m × ${c.breadthM!.toStringAsFixed(2)}m × ${c.heightM!.toStringAsFixed(2)}m'
              : _cleaningDetails?.dimensions;
      final areaVal = c.totalAreaVolume ??
          ((c.lengthM != null && c.breadthM != null && c.heightM != null)
              ? c.lengthM! * c.breadthM! * c.heightM!
              : _cleaningDetails?.totalAreaVolume);
      final volVal = c.volumeTons ??
          (areaVal != null ? areaVal * 0.8 : _cleaningDetails?.volumeTons);

      setState(() {
        _hasCleaning = true;
        _cleaningDetails = DumpsiteInspectionCleaningSummary(
          id: c.id,
          cleaningDate: c.cleaningDate ?? _cleaningDetails?.cleaningDate,
          cleanedBy: c.cleanedByName ?? _cleaningDetails?.cleanedBy,
          dimensions: dimStr,
          totalAreaVolume: areaVal,
          volumeTons: volVal,
          totalWeightKg: c.totalWeightKg ?? _cleaningDetails?.totalWeightKg,
          status: c.status,
          beforePhotos: c.beforePhotos,
          duringPhotos: c.duringPhotos,
          afterPhotos: c.afterPhotos,
        );
      });
    }
  }

  Future<void> _onDumpsiteSelected(dynamic dumpsiteId) async {
    setState(() {
      _selectedDumpsiteId = dumpsiteId;
      _selectedDumpsiteDetails = _dumpsites
          .where((d) => d.id.toString() == dumpsiteId?.toString())
          .firstOrNull;
      _hasCleaning = false;
      _cleaningDetails = null;
      _isLoadingDumpsiteDetail = dumpsiteId != null;
    });

    if (dumpsiteId == null) return;

    final repo = di.sl<DumpsiteRepository>();
    final res = await repo.getDumpsiteInspectionCreateMeta(
      dumpsiteId: dumpsiteId,
    );
    if (!mounted) return;
    if (res is Success<DumpsiteInspectionFormMetadata>) {
      final meta = res.data;
      setState(() {
        _isLoadingDumpsiteDetail = false;
        if (meta.selectedDumpsite != null) {
          _selectedDumpsiteDetails = meta.selectedDumpsite;
        }
        _selectedBlockName = meta.selectedBlockName ?? _selectedBlockName;
        _selectedPanchayatName =
            meta.selectedPanchayatName ?? _selectedPanchayatName;
        _selectedDistrictName =
            meta.selectedDistrictName ?? _selectedDistrictName;
        _hasCleaning = meta.hasCleaning;
        _cleaningDetails = meta.cleaning;
      });
      await _enrichCleaningDetails(dumpsiteId, meta.cleaning?.id);
    } else {
      setState(() => _isLoadingDumpsiteDetail = false);
      await _enrichCleaningDetails(dumpsiteId, null);
    }
  }

  Future<void> _determineCurrentPosition() async {
    if (!mounted) return;
    setState(() => _isLocating = true);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.whileInUse ||
          permission == LocationPermission.always) {
        if (_latController.text.trim().isEmpty ||
            _lngController.text.trim().isEmpty) {
          final lastPos = await Geolocator.getLastKnownPosition();
          if (lastPos != null && mounted) {
            setState(() {
              _latController.text = lastPos.latitude.toStringAsFixed(6);
              _lngController.text = lastPos.longitude.toStringAsFixed(6);
            });
          }
        }

        Position? pos;
        try {
          pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.high,
            timeLimit: const Duration(seconds: 10),
          );
        } catch (_) {
          pos = await Geolocator.getCurrentPosition(
            desiredAccuracy: LocationAccuracy.medium,
            timeLimit: const Duration(seconds: 7),
          );
        }

        if (mounted) {
          setState(() {
            _latController.text = pos!.latitude.toStringAsFixed(6);
            _lngController.text = pos.longitude.toStringAsFixed(6);
          });
        }
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _capturePhoto() async {
    final double? lat = double.tryParse(_latController.text.trim());
    final double? lng = double.tryParse(_lngController.text.trim());

    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Dumpsite Inspection Photo',
      fallbackLat: lat,
      fallbackLng: lng,
    );

    if (photo != null && mounted) {
      setState(() => _photo = photo);
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (!isEdit && _photo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Inspection photo is mandatory'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (isEdit) {
      context.read<DumpsiteBloc>().add(
            UpdateDumpsiteInspectionRequested(
              id: widget.item!.id,
              dumpsiteId: _selectedDumpsiteId,
              inspectionStatus: _inspectionStatus,
              inspectionDate: _inspectionDate,
              latitude: _latController.text.trim(),
              longitude: _lngController.text.trim(),
              remarks: _remarksController.text.trim(),
              photo: _photo,
            ),
          );
    } else {
      context.read<DumpsiteBloc>().add(
            CreateDumpsiteInspectionRequested(
              dumpsiteId: _selectedDumpsiteId,
              inspectionStatus: _inspectionStatus,
              inspectionDate: _inspectionDate,
              latitude: _latController.text.trim(),
              longitude: _lngController.text.trim(),
              remarks: _remarksController.text.trim(),
              photo: _photo,
            ),
          );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final authState = context.watch<AuthBloc>().state;
    final defaultOfficer = authState is Authenticated
        ? '${authState.user.fullName.isNotEmpty ? authState.user.fullName : authState.user.username} (${authState.user.role})'
        : 'Inspection Officer';
    final effectiveOfficer = _officerDisplay ?? defaultOfficer;

    final matchedDumpsite = _dumpsites
        .where((d) => d.id.toString() == _selectedDumpsiteId?.toString())
        .firstOrNull;
    final detailSite = _selectedDumpsiteDetails ?? matchedDumpsite;

    return BlocListener<DumpsiteBloc, DumpsiteState>(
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
              backgroundColor: Colors.redAccent,
            ),
          );
        }
      },
      child: Scaffold(
        appBar: AppBar(
          leading: IconButton(
            tooltip: isTamil ? 'பின்னே' : 'Back',
            icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
            onPressed: () => Navigator.pop(context),
          ),
          title: Text(
            isEdit
                ? (isTamil
                    ? 'குப்பை தளம் ஆய்வு புதுப்பிப்பு'
                    : 'Edit Dump Site Inspection')
                : (isTamil
                    ? 'குப்பை தளம் ஆய்வு பதிவு'
                    : 'Add Dump Site Inspection'),
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        body: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              if (_isLoadingMeta) ...[
                const LinearProgressIndicator(minHeight: 3),
                const SizedBox(height: 12),
              ],

              // 1. Dump Site Location & Details
              _buildSectionCard(
                title: isTamil
                    ? 'குப்பை தளம் ஆய்வு விவரங்கள்'
                    : 'Dump Site Inspection Details',
                icon: Icons.fact_check_rounded,
                isDark: isDark,
                child: Builder(
                  builder: (context) {
                    final configState = context.watch<ConfigBloc>().state;
                    final config =
                        configState is ConfigLoaded ? configState.config : null;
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
                    final filteredDumpsites = _dumpsites.where((d) {
                      if (_selectedDistrictCode != null &&
                          _selectedDistrictCode!.isNotEmpty &&
                          d.districtCode != null &&
                          d.districtCode!.isNotEmpty &&
                          d.districtCode != _selectedDistrictCode) {
                        return false;
                      }
                      if (_selectedBlockCode != null &&
                          _selectedBlockCode!.isNotEmpty &&
                          d.blockCode != null &&
                          d.blockCode!.isNotEmpty &&
                          d.blockCode != _selectedBlockCode) {
                        return false;
                      }
                      if (_selectedPanchayatCode != null &&
                          _selectedPanchayatCode!.isNotEmpty &&
                          d.panchayatCode != null &&
                          d.panchayatCode!.isNotEmpty &&
                          d.panchayatCode != _selectedPanchayatCode) {
                        return false;
                      }
                      return true;
                    }).toList();
                    final effectiveMatchedDumpsite = filteredDumpsites.any(
                          (d) => d.id.toString() == _selectedDumpsiteId?.toString(),
                        )
                        ? filteredDumpsites.firstWhere(
                            (d) =>
                                d.id.toString() ==
                                _selectedDumpsiteId?.toString(),
                          )
                        : null;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTamil ? 'மாவட்டம் *' : 'District Name *',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : const Color(0xFF334155),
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
                          decoration: InputDecoration(
                            hintText: isTamil
                                ? '-- மாவட்டம் --'
                                : '-- Choose District --',
                            filled: true,
                            fillColor: isDark ? const Color(0xFF2D3748) : Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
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
                                  .where(
                                    (p) => p.blockCode == _selectedBlockCode,
                                  )
                                  .toList();
                              _selectedPanchayatCode = nextPanchayats.isNotEmpty
                                  ? nextPanchayats.first.panchayatCode
                                  : null;
                              _selectedDumpsiteId = null;
                              _selectedDumpsiteDetails = null;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isTamil ? 'வட்டாரம் *' : 'Block Name *',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : const Color(0xFF334155),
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
                          decoration: InputDecoration(
                            hintText: isTamil
                                ? '-- வட்டாரம் --'
                                : '-- Choose Block --',
                            filled: true,
                            fillColor: isDark ? const Color(0xFF2D3748) : Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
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
                              _selectedDumpsiteId = null;
                              _selectedDumpsiteDetails = null;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isTamil ? 'ஊராட்சி *' : 'Panchayat Name *',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: isDark ? Colors.white70 : const Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<String>(
                          value: panchayats.any(
                                (p) =>
                                    p.panchayatCode == _selectedPanchayatCode,
                              )
                              ? _selectedPanchayatCode
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            hintText: isTamil
                                ? '-- ஊராட்சி --'
                                : '-- Choose Panchayat --',
                            filled: true,
                            fillColor: isDark ? const Color(0xFF2D3748) : Colors.white,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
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
                              _selectedDumpsiteId = null;
                              _selectedDumpsiteDetails = null;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<dynamic>(
                          value: effectiveMatchedDumpsite?.id,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'குப்பை தள இடம் *'
                                : 'Dump Site Location *',
                            hintText: isTamil
                                ? '-- குப்பை தளம் தேர்வு --'
                                : '-- Select Dump Site --',
                            prefixIcon: const Icon(Icons.location_on_outlined),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: filteredDumpsites.map((d) {
                            return DropdownMenuItem<dynamic>(
                              value: d.id,
                              child: Text(
                                d.displayName,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          validator: (v) =>
                              v == null ? (isTamil ? 'தேவை' : 'Required') : null,
                          onChanged: _onDumpsiteSelected,
                        ),

                    if (detailSite != null) ...[
                      const SizedBox(height: 12),
                      _buildSelectedDumpsiteCard(detailSite, isDark, isTamil),
                    ],

                    if (_isLoadingDumpsiteDetail) ...[
                      const SizedBox(height: 12),
                      const LinearProgressIndicator(minHeight: 2),
                    ] else if (_selectedDumpsiteId != null) ...[
                      const SizedBox(height: 12),
                      _buildCleaningDetailsCard(isDark, isTamil),
                    ],
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // 2. Inspection Observations & Status
              _buildSectionCard(
                title: isTamil
                    ? 'ஆய்வு நிலை & பதிவு விவரங்கள்'
                    : 'Inspection Status & Observations',
                icon: Icons.assignment_turned_in_outlined,
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                            ? configStatuses
                                .map(InspectionStatusOption.fromConfigItem)
                                .toList()
                            : [
                                InspectionStatusOption(
                                  value: 'cleaned',
                                  label: isTamil
                                      ? 'சுத்தம் செய்யப்பட்டது (Cleaned)'
                                      : 'Cleaned',
                                  description: isTamil
                                      ? 'குப்பை கொட்டும் இடம் சுத்தமாக உள்ளது.'
                                      : 'Dump site is cleared & maintained.',
                                  color: badgeColorFromConfig('success', 'cleaned'),
                                  icon: iconForStatusKey('cleaned', 'success'),
                                ),
                                InspectionStatusOption(
                                  value: 'needs_attention',
                                  label: isTamil
                                      ? 'கவனம் தேவை (Needs Attention)'
                                      : 'Needs Attention',
                                  description: isTamil
                                      ? 'பகுதி சுத்தம் / பின்தொடர்தல் தேவை.'
                                      : 'Partial / Follow-up needed.',
                                  color: badgeColorFromConfig(
                                      'warning', 'needs_attention'),
                                  icon: iconForStatusKey(
                                      'needs_attention', 'warning'),
                                ),
                                InspectionStatusOption(
                                  value: 'not_cleaned',
                                  label: isTamil
                                      ? 'சுத்தம் செய்யப்படவில்லை (Not Cleaned)'
                                      : 'Not Cleaned',
                                  description: isTamil
                                      ? 'குப்பை இன்னும் உள்ளது.'
                                      : 'Waste still present.',
                                  color:
                                      badgeColorFromConfig('danger', 'not_cleaned'),
                                  icon: iconForStatusKey(
                                      'not_cleaned', 'danger'),
                                ),
                              ];
                        return InspectionStatusSelector(
                          options: options,
                          selectedValue: _inspectionStatus,
                          isDark: isDark,
                          onChanged: (val) =>
                              setState(() => _inspectionStatus = val),
                        );
                      },
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      key: ValueKey('ins_date_$_inspectionDate'),
                      initialValue: _inspectionDate,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: isTamil
                            ? 'ஆய்வு தேதி *'
                            : 'Inspection Date *',
                        prefixIcon: const Icon(Icons.calendar_today_rounded),
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withOpacity(0.04)
                            : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    TextFormField(
                      key: ValueKey('officer_$effectiveOfficer'),
                      initialValue: effectiveOfficer,
                      readOnly: true,
                      decoration: InputDecoration(
                        labelText: isTamil
                            ? 'ஆய்வு அதிகாரி'
                            : 'Inspecting Officer',
                        prefixIcon: const Icon(Icons.person_outline_rounded),
                        filled: true,
                        fillColor: isDark
                            ? Colors.white.withOpacity(0.04)
                            : Colors.grey.shade100,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    if (_isLocating) ...[
                      const LinearProgressIndicator(minHeight: 3),
                      const SizedBox(height: 6),
                      Text(
                        isTamil
                            ? 'ஜிபிஎஸ் இருப்பிடம் பெறப்படுகிறது...'
                            : 'Fetching GPS coordinates...',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _latController,
                            decoration: InputDecoration(
                              labelText: isTamil
                                  ? 'ஜிபிஎஸ் அட்சரேகை *'
                                  : 'GPS Latitude *',
                              hintText: 'e.g., 10.520000',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Required'
                                : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _lngController,
                            decoration: InputDecoration(
                              labelText: isTamil
                                  ? 'ஜிபிஎஸ் தீர்க்கரேகை *'
                                  : 'GPS Longitude *',
                              hintText: 'e.g., 76.990000',
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            keyboardType: const TextInputType.numberWithOptions(
                              decimal: true,
                            ),
                            validator: (v) => v == null || v.trim().isEmpty
                                ? 'Required'
                                : null,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Inspection Photo *
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          isTamil
                              ? 'ஆய்வு புகைப்படம் *'
                              : 'Inspection Photo *',
                          style: const TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        OutlinedButton.icon(
                          onPressed: _capturePhoto,
                          icon: const Icon(Icons.camera_alt, size: 16),
                          label: Text(
                            _photo != null || _existingPhotoUrl != null
                                ? 'Retake Photo'
                                : 'Capture Photo',
                            style: const TextStyle(fontSize: 12),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (_photo != null) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _photo!,
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ] else if (_existingPhotoUrl != null &&
                        _existingPhotoUrl!.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          _existingPhotoUrl!,
                          height: 140,
                          width: double.infinity,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            height: 100,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(Icons.broken_image, size: 28),
                            ),
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 14),

                    TextFormField(
                      controller: _remarksController,
                      maxLines: 3,
                      decoration: InputDecoration(
                        labelText: isTamil
                            ? 'ஆய்வு குறிப்புகள் / அவதானிப்புகள்'
                            : 'Inspection Remarks / Observations',
                        hintText:
                            'Describe dumpsite cleaning status, overflowing waste, or follow-up instructions...',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),

              BlocBuilder<DumpsiteBloc, DumpsiteState>(
                builder: (context, state) {
                  return SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF15803D),
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        elevation: 2,
                      ),
                      onPressed: state.isSubmitting ? null : _submit,
                      icon: state.isSubmitting
                          ? const SizedBox(
                              width: 20,
                              height: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_circle_rounded),
                      label: Text(
                        state.isSubmitting
                            ? (isTamil ? 'சேமிக்கப்படுகிறது...' : 'Submitting...')
                            : (isEdit
                                ? (isTamil
                                    ? 'ஆய்வை புதுப்பிக்கவும்'
                                    : 'Update Inspection')
                                : (isTamil
                                    ? 'ஆய்வை சேமிக்கவும்'
                                    : 'Save Inspection')),
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  );
                },
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSelectedDumpsiteCard(
    DumpsiteEntity site,
    bool isDark,
    bool isTamil,
  ) {
    final blockDist = [
      if (_selectedBlockName != null && _selectedBlockName!.isNotEmpty)
        _selectedBlockName!,
      if (_selectedDistrictName != null && _selectedDistrictName!.isNotEmpty)
        _selectedDistrictName!,
    ].join(', ');

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade300,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.place_rounded, size: 16, color: Color(0xFF15803D)),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isTamil
                      ? 'தேர்ந்தெடுக்கப்பட்ட குப்பை தளம் விவரங்கள்'
                      : 'Selected Dump Site Details',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF15803D),
                  ),
                ),
              ),
              if (site.code.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade600,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    site.code,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          _infoLine('Site Name', site.name),
          if (site.streetName != null && site.streetName!.isNotEmpty)
            _infoLine('Street Name', site.streetName!),
          if (site.landmark != null && site.landmark!.isNotEmpty)
            _infoLine('Landmark', site.landmark!),
          if (site.habitationName != null && site.habitationName!.isNotEmpty)
            _infoLine('Habitation', site.habitationName!),
          if (_selectedPanchayatName != null && _selectedPanchayatName!.isNotEmpty)
            _infoLine('Village / Panchayat', _selectedPanchayatName!),
          if (blockDist.isNotEmpty) _infoLine('Block / District', blockDist),
        ],
      ),
    );
  }

  Widget _buildCleaningDetailsCard(bool isDark, bool isTamil) {
    final c = _cleaningDetails;
    if (!_hasCleaning || c == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isDark
              ? Colors.orange.withOpacity(0.08)
              : Colors.orange.shade50,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: Colors.orange.shade200),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline, size: 18, color: Colors.orange.shade800),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isTamil
                    ? 'இந்த குப்பை தளத்திற்கு தூய்மை பணி பதிவு இல்லை.'
                    : 'No cleaning work record found for this dumpsite.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.orange.shade200 : Colors.orange.shade900,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF0F9FF),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.blue.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.cleaning_services_rounded,
                size: 16,
                color: Color(0xFF0284C7),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isTamil
                      ? 'தூய்மை பணி விவரங்கள் & புகைப்படங்கள்'
                      : 'Cleaning Work Documentation & Photos',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0284C7),
                  ),
                ),
              ),
              if (c.cleaningDate != null && c.cleaningDate!.isNotEmpty)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0284C7),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Cleaning Date: ${c.cleaningDate}',
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (c.cleanedBy != null && c.cleanedBy!.isNotEmpty)
            _infoLine('Cleaned By', c.cleanedBy!),
          if (c.dimensions != null && c.dimensions!.isNotEmpty)
            _infoLine('Dimensions', c.dimensions!),
          if (c.totalAreaVolume != null)
            _infoLine(
              'Total Area (L*B*H)',
              '${c.totalAreaVolume!.toStringAsFixed(2)} m³',
            ),
          if (c.volumeTons != null)
            _infoLine(
              'Volume (Tons)',
              '${c.volumeTons!.toStringAsFixed(2)} Tons',
            ),
          if (c.totalWeightKg != null && c.totalWeightKg!.isNotEmpty)
            _infoLine('Total Weight', '${c.totalWeightKg} kg'),
          if (c.status != null && c.status!.isNotEmpty)
            _infoLine('Status', c.status!.toUpperCase()),
          if (c.beforePhotos.isNotEmpty ||
              c.duringPhotos.isNotEmpty ||
              c.afterPhotos.isNotEmpty) ...[
            const Divider(height: 16),
            _buildCleaningPhotoRow('Before Cleaning Photos', c.beforePhotos),
            _buildCleaningPhotoRow('During Cleaning Photos', c.duringPhotos),
            _buildCleaningPhotoRow('After Cleaning Photos', c.afterPhotos),
          ],
        ],
      ),
    );
  }

  Widget _buildCleaningPhotoRow(String label, List<String> urls) {
    if (urls.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 4),
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: urls.length,
              separatorBuilder: (_, __) => const SizedBox(width: 6),
              itemBuilder: (_, i) => ClipRRect(
                borderRadius: BorderRadius.circular(6),
                child: Image.network(
                  urls[i],
                  width: 60,
                  height: 60,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 60,
                    height: 60,
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.broken_image, size: 18),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _infoLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
          ),
          Expanded(
            child: Text(value, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    required bool isDark,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? Colors.white12 : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: AppColors.primary),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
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
}
