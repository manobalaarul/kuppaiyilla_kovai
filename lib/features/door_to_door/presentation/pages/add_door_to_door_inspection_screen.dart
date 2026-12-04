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
import '../../domain/entities/door_to_door_entity.dart';
import '../../domain/entities/door_to_door_inspection_entity.dart';
import '../../domain/repositories/door_to_door_repository.dart';
import '../../domain/usecases/door_to_door_usecases.dart';

class AddDoorToDoorInspectionScreen extends StatefulWidget {
  final dynamic collectionId;
  final DoorToDoorEntity? collection;
  final DoorToDoorInspectionEntity? inspection;

  const AddDoorToDoorInspectionScreen({
    super.key,
    this.collectionId,
    this.collection,
    this.inspection,
  });

  static Future<bool?> show(
    BuildContext context, {
    dynamic collectionId,
    DoorToDoorEntity? collection,
    DoorToDoorInspectionEntity? inspection,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => AddDoorToDoorInspectionScreen(
          collectionId: collectionId,
          collection: collection,
          inspection: inspection,
        ),
      ),
    );
  }

  @override
  State<AddDoorToDoorInspectionScreen> createState() =>
      _AddDoorToDoorInspectionScreenState();
}

class _AddDoorToDoorInspectionScreenState
    extends State<AddDoorToDoorInspectionScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  bool _isLoadingData = false;
  String? _loadError;
  DoorToDoorInspectionFormData? _formData;

  // Location fields for standalone create / edit
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  List<DoorToDoorHabitation> _habitations = [];
  bool _isLoadingHabitations = false;
  String? _selectedHabitationCode;
  List<DoorToDoorStreet> _streets = [];
  bool _isLoadingStreets = false;
  String? _selectedStreetCode;

  late DateTime _inspectionDate;
  late TextEditingController _dateController;
  late TextEditingController _officerController;
  final TextEditingController _remarksController = TextEditingController();

  bool get isEdit => widget.inspection != null;
  bool get hasCollectionContext =>
      (widget.collectionId != null &&
          widget.collectionId.toString().isNotEmpty) ||
      widget.collection != null;

  String _inspectionStatus = 'waste_collected';
  File? _inspectionPhoto;
  bool _isSubmitting = false;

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
    final insp = widget.inspection;
    final coll = widget.collection;

    _inspectionDate = insp != null
        ? (DateTime.tryParse(insp.inspectionDate) ?? DateTime.now())
        : DateTime.now();
    _dateController = TextEditingController(
      text: DateFormat('dd-MM-yyyy').format(_inspectionDate),
    );
    if (insp != null) {
      _inspectionStatus = insp.inspectionStatus;
      _remarksController.text = insp.remarks ?? '';
      _selectedDistrictCode = insp.districtCode ?? coll?.districtCode;
      _selectedBlockCode = insp.blockCode ?? coll?.blockCode;
      _selectedPanchayatCode = insp.panchayatCode ?? coll?.panchayatCode;
      _selectedHabitationCode = insp.habitationCode ?? coll?.habitationCode;
      _selectedStreetCode = insp.streetCode ?? coll?.streetCode;
    } else if (coll != null) {
      _selectedDistrictCode = coll.districtCode;
      _selectedBlockCode = coll.blockCode;
      _selectedPanchayatCode = coll.panchayatCode;
      _selectedHabitationCode = coll.habitationCode;
      _selectedStreetCode = coll.streetCode;
    }

    final authState = context.read<AuthBloc>().state;
    String officerName = '';
    if (authState is Authenticated) {
      officerName = authState.user.fullName.isNotEmpty
          ? authState.user.fullName
          : authState.user.username;
      if (!hasCollectionContext && insp == null) {
        _selectedDistrictCode ??= authState.user.districtCode;
        _selectedBlockCode ??= authState.user.blockCode;
        _selectedPanchayatCode ??= authState.user.panchayatCode;
      }
    }
    _officerController = TextEditingController(
      text: (insp?.user?.name.isNotEmpty ?? false)
          ? insp!.user!.name
          : officerName,
    );

    if (widget.collectionId != null &&
        widget.collectionId.toString().isNotEmpty) {
      _fetchFormData();
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final configBloc = context.read<ConfigBloc>();
      if (configBloc.state is! ConfigLoaded) {
        configBloc.add(LoadConfigRequested());
      } else {
        _initLocationDefaults((configBloc.state as ConfigLoaded).config);
      }
    });
  }

  void _initLocationDefaults(AppConfigModel config) {
    if (_selectedDistrictCode == null && config.districts.isNotEmpty) {
      _selectedDistrictCode = config.districts.first.districtCode;
    }
    if (_selectedBlockCode == null && _selectedDistrictCode != null) {
      final blocks = config.blocks
          .where((b) => b.districtCode == _selectedDistrictCode)
          .toList();
      if (blocks.isNotEmpty) _selectedBlockCode = blocks.first.blockCode;
    }
    if (_selectedPanchayatCode == null && _selectedBlockCode != null) {
      final panchayats = config.panchayats
          .where((p) => p.blockCode == _selectedBlockCode)
          .toList();
      if (panchayats.isNotEmpty) {
        _selectedPanchayatCode = panchayats.first.panchayatCode;
      }
    }
    if (mounted) setState(() {});
    _fetchHabitationsForPanchayat(_selectedPanchayatCode, config);
  }

  Future<void> _fetchHabitationsForPanchayat(
    String? panchayatCode,
    AppConfigModel? config,
  ) async {
    if (panchayatCode == null || panchayatCode.isEmpty) {
      setState(() {
        _habitations = [];
        _selectedHabitationCode = null;
        _streets = [];
        _selectedStreetCode = null;
      });
      return;
    }
    setState(() => _isLoadingHabitations = true);
    dynamic pId = panchayatCode;
    if (config != null) {
      final match = config.panchayats.where(
        (p) => p.panchayatCode == panchayatCode,
      );
      if (match.isNotEmpty && match.first.id != null) {
        pId = match.first.id;
      }
    }
    final res = await di.sl<DoorToDoorRepository>().getHabitations(pId);
    if (!mounted) return;
    if (res is Success<List<DoorToDoorHabitation>>) {
      setState(() {
        _isLoadingHabitations = false;
        _habitations = res.data;
        if (_selectedHabitationCode == null ||
            !_habitations.any(
              (h) => h.habitationCode == _selectedHabitationCode,
            )) {
          _selectedHabitationCode = _habitations.isNotEmpty
              ? _habitations.first.habitationCode
              : null;
        }
      });
      _fetchStreetsForHabitation(_selectedHabitationCode);
    } else {
      setState(() => _isLoadingHabitations = false);
    }
  }

  Future<void> _fetchStreetsForHabitation(String? habitationCode) async {
    if (habitationCode == null || habitationCode.isEmpty) {
      setState(() {
        _streets = [];
        _selectedStreetCode = null;
      });
      return;
    }
    setState(() => _isLoadingStreets = true);
    final res = await di.sl<DoorToDoorRepository>().getStreets(habitationCode);
    if (!mounted) return;
    if (res is Success<List<DoorToDoorStreet>>) {
      setState(() {
        _isLoadingStreets = false;
        _streets = res.data;
        if (_selectedStreetCode == null ||
            !_streets.any((s) => s.streetCode == _selectedStreetCode)) {
          _selectedStreetCode = _streets.isNotEmpty
              ? _streets.first.streetCode
              : null;
        }
      });
    } else {
      setState(() => _isLoadingStreets = false);
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _officerController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _fetchFormData() async {
    setState(() {
      _isLoadingData = true;
      _loadError = null;
    });

    final useCase = di.sl<GetDoorToDoorInspectionEditDataUseCase>();
    final result = await useCase(widget.collectionId);

    if (!mounted) return;

    if (result is Success<DoorToDoorInspectionFormData>) {
      setState(() {
        _isLoadingData = false;
        _formData = result.data;
      });
    } else if (result is FailureResult<DoorToDoorInspectionFormData>) {
      setState(() {
        _isLoadingData = false;
        _loadError = result.failure.message;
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
        _dateController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _pickPhoto([ImageSource? _]) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Door-to-Door Inspection Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        _inspectionPhoto = photo;
      });
    }
  }

  Future<void> _submitInspection() async {
    if (!_formKey.currentState!.validate()) return;

    if (!isEdit && _inspectionPhoto == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please capture an inspection photo'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final useCase = di.sl<SubmitDoorToDoorInspectionUseCase>();
    final dateStr = DateFormat('yyyy-MM-dd').format(_inspectionDate);

    final result = await useCase(
      collectionId: widget.collectionId ?? widget.inspection?.collectionId,
      inspectionId: widget.inspection?.id,
      districtCode: _selectedDistrictCode,
      blockCode: _selectedBlockCode,
      panchayatCode: _selectedPanchayatCode,
      habitationCode: _selectedHabitationCode,
      streetCode: _selectedStreetCode,
      inspectionStatus: _inspectionStatus,
      inspectionDate: dateStr,
      photo: _inspectionPhoto,
      remarks: _remarksController.text.trim(),
      returnTo: 'inspection_list',
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result is Success<Map<String, dynamic>>) {
      final msg =
          result.data['message']?.toString() ??
          'Door to door inspection saved successfully!';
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

    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    final statusList =
        (config != null && config.doorToDoorInspectionStatus.isNotEmpty)
        ? config.doorToDoorInspectionStatus
        : _fallbackStatusOptions;

    if (!statusList.any((s) => s.statusCode == _inspectionStatus)) {
      if (statusList.isNotEmpty) {
        _inspectionStatus = statusList.first.statusCode;
      }
    }

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF4F6F9),
      appBar: AppBar(
        title: Text(
          isTamil
              ? 'கதவு தோறும் ஆய்வு (Inspection)'
              : 'Door to Door Inspection',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: _isLoadingData
          ? const Center(child: CircularProgressIndicator())
          : _loadError != null && _formData == null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 48,
                    color: AppColors.error,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    _loadError!,
                    style: const TextStyle(fontSize: 14),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton.icon(
                    onPressed: _fetchFormData,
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
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (hasCollectionContext) ...[
                      _buildCollectionSummaryCard(isTamil, isDark),
                      const SizedBox(height: 16),
                    ] else ...[
                      _buildLocationSelectionCard(config, isTamil, isDark),
                      const SizedBox(height: 16),
                    ],
                    _buildInspectionFormCard(isTamil, isDark, statusList),
                    const SizedBox(height: 24),
                    _buildSubmitButton(isTamil),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildLocationSelectionCard(
    AppConfigModel? config,
    bool isTamil,
    bool isDark,
  ) {
    final lang = isTamil ? 'ta' : 'en';
    final districts = config?.districts ?? [];
    final blocks = (config?.blocks ?? [])
        .where((b) => b.districtCode == _selectedDistrictCode)
        .toList();
    final panchayats = (config?.panchayats ?? [])
        .where((p) => p.blockCode == _selectedBlockCode)
        .toList();

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isTamil ? 'இட விவரங்கள்' : 'Location Hierarchy',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          _buildFieldLabel(isTamil ? 'மாவட்டம் *' : 'District Name *', isDark),
          DropdownButtonFormField<String>(
            value: districts.any((d) => d.districtCode == _selectedDistrictCode)
                ? _selectedDistrictCode
                : null,
            isExpanded: true,
            decoration: _inputDecoration(isDark),
            hint: const Text('-- Choose District --'),
            items: districts
                .map(
                  (d) => DropdownMenuItem(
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
                final bList = (config?.blocks ?? [])
                    .where((b) => b.districtCode == val)
                    .toList();
                _selectedBlockCode = bList.isNotEmpty
                    ? bList.first.blockCode
                    : null;
                final pList = (config?.panchayats ?? [])
                    .where((p) => p.blockCode == _selectedBlockCode)
                    .toList();
                _selectedPanchayatCode = pList.isNotEmpty
                    ? pList.first.panchayatCode
                    : null;
              });
              _fetchHabitationsForPanchayat(_selectedPanchayatCode, config);
            },
            validator: (v) => v == null ? 'Select district' : null,
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(
                      isTamil ? 'வட்டாரம் *' : 'Block Name *',
                      isDark,
                    ),
                    DropdownButtonFormField<String>(
                      value:
                          blocks.any((b) => b.blockCode == _selectedBlockCode)
                          ? _selectedBlockCode
                          : null,
                      isExpanded: true,
                      decoration: _inputDecoration(isDark),
                      hint: const Text('-- Choose Block --'),
                      items: blocks
                          .map(
                            (b) => DropdownMenuItem(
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
                          final pList = (config?.panchayats ?? [])
                              .where((p) => p.blockCode == val)
                              .toList();
                          _selectedPanchayatCode = pList.isNotEmpty
                              ? pList.first.panchayatCode
                              : null;
                        });
                        _fetchHabitationsForPanchayat(
                          _selectedPanchayatCode,
                          config,
                        );
                      },
                      validator: (v) => v == null ? 'Select block' : null,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(
                      isTamil ? 'ஊராட்சி *' : 'Panchayat Name *',
                      isDark,
                    ),
                    DropdownButtonFormField<String>(
                      value:
                          panchayats.any(
                            (p) => p.panchayatCode == _selectedPanchayatCode,
                          )
                          ? _selectedPanchayatCode
                          : null,
                      isExpanded: true,
                      decoration: _inputDecoration(isDark),
                      hint: const Text('-- Choose Panchayat --'),
                      items: panchayats
                          .map(
                            (p) => DropdownMenuItem(
                              value: p.panchayatCode,
                              child: Text(
                                p.getName(lang),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (val) {
                        setState(() => _selectedPanchayatCode = val);
                        _fetchHabitationsForPanchayat(val, config);
                      },
                      validator: (v) => v == null ? 'Select panchayat' : null,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(
                      isTamil ? 'குடியிருப்பு *' : 'Habitation *',
                      isDark,
                    ),
                    _isLoadingHabitations
                        ? const LinearProgressIndicator(minHeight: 2)
                        : DropdownButtonFormField<String>(
                            value:
                                _habitations.any(
                                  (h) =>
                                      h.habitationCode ==
                                      _selectedHabitationCode,
                                )
                                ? _selectedHabitationCode
                                : null,
                            isExpanded: true,
                            decoration: _inputDecoration(isDark),
                            hint: const Text('Choose Habitation'),
                            items: _habitations
                                .map(
                                  (h) => DropdownMenuItem(
                                    value: h.habitationCode,
                                    child: Text(
                                      h.getName(lang),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) {
                              setState(() => _selectedHabitationCode = val);
                              _fetchStreetsForHabitation(val);
                            },
                            validator: (v) =>
                                v == null ? 'Select habitation' : null,
                          ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(isTamil ? 'தெரு *' : 'Street *', isDark),
                    _isLoadingStreets
                        ? const LinearProgressIndicator(minHeight: 2)
                        : DropdownButtonFormField<String>(
                            value:
                                _streets.any(
                                  (s) => s.streetCode == _selectedStreetCode,
                                )
                                ? _selectedStreetCode
                                : null,
                            isExpanded: true,
                            decoration: _inputDecoration(isDark),
                            hint: const Text('Choose Street'),
                            items: _streets
                                .map(
                                  (s) => DropdownMenuItem(
                                    value: s.streetCode,
                                    child: Text(
                                      s.getName(lang),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                )
                                .toList(),
                            onChanged: (val) =>
                                setState(() => _selectedStreetCode = val),
                            validator: (v) =>
                                v == null ? 'Select street' : null,
                          ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCollectionSummaryCard(bool isTamil, bool isDark) {
    final data = _formData;
    final coll = widget.collection;

    final vehicleNo = data?.vehicleNumber ?? coll?.vehicleNumber ?? '-';
    final weightStr =
        data?.weightFormatted ?? (coll != null ? '${coll.weight} kg' : '-');
    final dateStr =
        data?.collectionDateFormatted ??
        (coll != null ? coll.collectionDate : '-');
    final driverStr =
        data?.driverNames ?? (coll != null ? '#${coll.driver}' : '-');
    final locStr = [
      if (data?.streetName != null && data!.streetName!.isNotEmpty)
        data.streetName
      else if (coll?.street != null)
        coll!.street!.getName(isTamil ? 'ta' : 'en'),
      if (data?.panchayatName != null && data!.panchayatName!.isNotEmpty)
        data.panchayatName
      else if (coll?.panchayat != null)
        coll!.panchayat!.getName(isTamil ? 'ta' : 'en'),
      if (data?.blockName != null && data!.blockName!.isNotEmpty)
        data.blockName
      else if (coll?.block != null)
        coll!.block!.getName(isTamil ? 'ta' : 'en'),
    ].where((e) => e != null && e.isNotEmpty).join(', ');

    final photos = data?.photoUrls ?? coll?.photos ?? [];

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(14),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.local_shipping_outlined,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      vehicleNo,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    weightStr,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppColors.primary,
                    ),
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
                if (locStr.isNotEmpty) ...[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.location_on_outlined,
                        size: 16,
                        color: isDark ? Colors.white60 : Colors.grey[600],
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          locStr,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                            color: isDark
                                ? Colors.white70
                                : const Color(0xFF374151),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                ],
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.calendar_today_outlined,
                            size: 15,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                          const SizedBox(width: 6),
                          Text(
                            dateStr,
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark ? Colors.white70 : Colors.grey[700],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            size: 15,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${isTamil ? 'ஓட்டுநர்' : 'Driver'}: $driverStr',
                              style: TextStyle(
                                fontSize: 12,
                                color: isDark
                                    ? Colors.white70
                                    : Colors.grey[700],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (photos.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  const Divider(height: 1),
                  const SizedBox(height: 10),
                  Text(
                    isTamil ? 'சேகரிப்பு புகைப்படங்கள்' : 'Collection Photos',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : Colors.grey[700],
                    ),
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 60,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: photos.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 8),
                      itemBuilder: (ctx, idx) {
                        final url = photos[idx];
                        return GestureDetector(
                          onTap: () => _showFullImageDialog(url),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: Image.network(
                              url,
                              width: 60,
                              height: 60,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) => Container(
                                width: 60,
                                height: 60,
                                color: Colors.grey[300],
                                child: const Icon(Icons.broken_image, size: 24),
                              ),
                            ),
                          ),
                        );
                      },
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

  Widget _buildInspectionFormCard(
    bool isTamil,
    bool isDark,
    List<ConfigDoorToDoorInspectionStatus> statusList,
  ) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.3 : 0.04),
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
              Icon(
                Icons.assignment_turned_in_outlined,
                color: AppColors.primary,
                size: 20,
              ),
              const SizedBox(width: 8),
              Text(
                isTamil ? 'ஆய்வு விவரங்கள்' : 'Inspection Details',
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : const Color(0xFF1F2937),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Inspection Date
          _buildFieldLabel(
            isTamil ? 'ஆய்வு தேதி (Inspection Date) *' : 'Inspection Date *',
            isDark,
          ),
          TextFormField(
            controller: _dateController,
            readOnly: true,
            onTap: _selectDate,
            decoration: _inputDecoration(isDark).copyWith(
              suffixIcon: IconButton(
                icon: Icon(
                  Icons.calendar_month_outlined,
                  color: AppColors.primary,
                  size: 20,
                ),
                onPressed: _selectDate,
              ),
            ),
            validator: (v) =>
                v == null || v.isEmpty ? 'Please select inspection date' : null,
          ),
          const SizedBox(height: 16),

          // Inspection Officer (Read-only ash)
          _buildFieldLabel(
            isTamil ? 'ஆய்வு அதிகாரி' : 'Inspection Officer',
            isDark,
          ),
          TextFormField(
            controller: _officerController,
            readOnly: true,
            decoration: _inputDecoration(isDark).copyWith(
              fillColor: isDark
                  ? const Color(0xFF111827)
                  : const Color(0xFFE5E7EB),
            ),
          ),
          const SizedBox(height: 16),

          // 2. Inspection Status Dropdown (door_to_door_inspection_status from config)
          _buildFieldLabel(
            isTamil
                ? 'ஆய்வு நிலை (Inspection Status) *'
                : 'Inspection Status *',
            isDark,
          ),
          DropdownButtonFormField<String>(
            value: _inspectionStatus,
            isExpanded: true,
            dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
            decoration: _inputDecoration(isDark),
            items: statusList.map((opt) {
              final label = _getInspectionStatusLabel(opt, isTamil);
              return DropdownMenuItem<String>(
                value: opt.statusCode,
                child: Text(label, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: (val) {
              if (val != null) {
                setState(() => _inspectionStatus = val);
              }
            },
            validator: (v) =>
                v == null || v.isEmpty ? 'Please select status' : null,
          ),
          const SizedBox(height: 16),

          // 3. Inspection Photo
          _buildFieldLabel(
            isTamil
                ? 'ஆய்வு புகைப்படம் (Inspection Photo)'
                : 'Inspection Photo',
            isDark,
          ),
          if (_inspectionPhoto != null)
            Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: Image.file(
                    _inspectionPhoto!,
                    width: double.infinity,
                    height: 180,
                    fit: BoxFit.cover,
                  ),
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: InkWell(
                    onTap: () => setState(() => _inspectionPhoto = null),
                    child: Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.black54,
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.close,
                        color: Colors.white,
                        size: 18,
                      ),
                    ),
                  ),
                ),
              ],
            )
          else
            InkWell(
              onTap: () => _pickPhoto(),
              borderRadius: BorderRadius.circular(12),
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 24),
                decoration: BoxDecoration(
                  color: isDark
                      ? AppColors.darkBackground.withValues(alpha: 0.5)
                      : Colors.grey[50],
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : Colors.grey[300]!,
                    style: BorderStyle.solid,
                  ),
                ),
                child: Column(
                  children: [
                    Icon(
                      Icons.camera_alt_outlined,
                      size: 36,
                      color: AppColors.primary,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      isTamil
                          ? 'புகைப்படம் எடுக்க / தேர்ந்தெடுக்க தட்டவும்'
                          : 'Tap to take / choose inspection photo',
                      style: TextStyle(
                        fontSize: 13,
                        color: isDark ? Colors.white70 : Colors.grey[700],
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          const SizedBox(height: 16),

          // 4. Remarks
          _buildFieldLabel(
            isTamil ? 'குறிப்புகள் (Remarks)' : 'Remarks',
            isDark,
          ),
          TextFormField(
            controller: _remarksController,
            maxLines: 3,
            decoration: _inputDecoration(isDark).copyWith(
              hintText: isTamil
                  ? 'ஆய்வுக் குறிப்புகளை உள்ளிடவும்...'
                  : 'Enter inspection remarks...',
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFieldLabel(String label, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 13,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : const Color(0xFF374151),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(bool isDark) {
    return InputDecoration(
      filled: true,
      fillColor: isDark
          ? AppColors.darkBackground.withValues(alpha: 0.5)
          : const Color(0xFFF9FAFB),
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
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
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _buildSubmitButton(bool isTamil) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: _isSubmitting ? null : _submitInspection,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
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
                isTamil ? 'ஆய்வைச் சேமி (Save Inspection)' : 'Save Inspection',
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
      ),
    );
  }

  String _getInspectionStatusLabel(
    ConfigDoorToDoorInspectionStatus opt,
    bool isTamil,
  ) {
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
