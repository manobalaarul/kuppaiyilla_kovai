import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../data/models/pwmu_form_data_model.dart';
import '../../data/models/pwmu_operation_model.dart';
import '../bloc/pwmu_operations_bloc.dart';

class AddPwmuOperationScreen extends StatefulWidget {
  const AddPwmuOperationScreen({super.key});

  static Future<bool?> show(BuildContext context) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<PwmuOperationsBloc>()),
            BlocProvider.value(value: context.read<ConfigBloc>()),
          ],
          child: const AddPwmuOperationScreen(),
        ),
      ),
    );
  }

  @override
  State<AddPwmuOperationScreen> createState() => _AddPwmuOperationScreenState();
}

class _AddPwmuOperationScreenState extends State<AddPwmuOperationScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  // Unit and Location
  PwmuUnitModel? _selectedUnit;
  String _districtName = '';
  String _blockName = '';
  String _panchayatName = '';
  String _districtCode = '';
  String _blockCode = '';
  String _panchayatCode = '';

  // Dates
  DateTime _operationDate = DateTime.now();
  DateTime _machineDate = DateTime.now();

  // Status & Units
  String _operationalStatus = 'open'; // from config: open / close
  String _selectedMaterialType = 'Recycled';

  // Waste weights
  final TextEditingController _plasticWeightController =
      TextEditingController(text: '0.00');
  final TextEditingController _recycledWeightController =
      TextEditingController(text: '0.00');
  final TextEditingController _otherWeightController =
      TextEditingController(text: '0.00');
  final TextEditingController _shedWeightController =
      TextEditingController(text: '0.00');
  final TextEditingController _remarksController = TextEditingController();

  double _totalCategorizedWeight = 0.00;
  double _balanceUnShedWeight = 0.00;

  final List<File> _photos = [];

  @override
  void initState() {
    super.initState();
    context.read<PwmuOperationsBloc>().add(const LoadPwmuFormDataRequested());

    _plasticWeightController.addListener(_calculateWeights);
    _recycledWeightController.addListener(_calculateWeights);
    _otherWeightController.addListener(_calculateWeights);
    _shedWeightController.addListener(_calculateWeights);
  }

  @override
  void dispose() {
    _plasticWeightController.dispose();
    _recycledWeightController.dispose();
    _otherWeightController.dispose();
    _shedWeightController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _calculateWeights() {
    final plastic =
        double.tryParse(_plasticWeightController.text.trim()) ?? 0.0;
    final recycled =
        double.tryParse(_recycledWeightController.text.trim()) ?? 0.0;
    final other = double.tryParse(_otherWeightController.text.trim()) ?? 0.0;
    final shed = double.tryParse(_shedWeightController.text.trim()) ?? 0.0;

    setState(() {
      _totalCategorizedWeight = plastic + recycled + other;
      _balanceUnShedWeight = (recycled - shed).clamp(0.0, double.infinity);

      if (recycled > 0 && _selectedMaterialType != 'Recycled') {
        _selectedMaterialType = 'Recycled';
      }
    });
  }

  void _resolveLocationNames({
    required PwmuUnitModel unit,
    PwmuDropdownsModel? dropdowns,
    AppConfigModel? config,
    required String lang,
  }) {
    // 1. District Name
    String? dName = unit.districtName;
    if (dName == null || dName.isEmpty || dName == _districtCode) {
      final distFromDropdown = dropdowns?.districts.firstWhere(
        (d) => d.code == _districtCode,
        orElse: () => PwmuLocationModel(code: _districtCode),
      );
      dName = distFromDropdown?.getName(lang);
    }
    if (dName == null || dName.isEmpty || dName == _districtCode) {
      final distFromConfig = config?.districts
          .where((d) => d.districtCode == _districtCode)
          .firstOrNull;
      if (distFromConfig != null) {
        dName = distFromConfig.getName(lang);
      }
    }
    _districtName = (dName != null && dName.isNotEmpty && dName != _districtCode)
        ? dName
        : (_districtCode == 'TN04'
            ? (lang == 'ta' ? 'கோயம்புத்தூர்' : 'Coimbatore')
            : _districtCode);

    // 2. Block Name
    String? bName = unit.blockName;
    if (bName == null || bName.isEmpty || bName == _blockCode) {
      final blkFromConfig = config?.blocks
          .where((b) => b.blockCode == _blockCode)
          .firstOrNull;
      if (blkFromConfig != null) {
        bName = blkFromConfig.getName(lang);
      }
    }
    _blockName = (bName != null && bName.isNotEmpty) ? bName : _blockCode;

    // 3. Panchayat Name
    String? pName = unit.panchayatName;
    if (pName == null || pName.isEmpty || pName == _panchayatCode) {
      final pncFromConfig = config?.panchayats
          .where((p) => p.panchayatCode == _panchayatCode)
          .firstOrNull;
      if (pncFromConfig != null) {
        pName = pncFromConfig.getName(lang);
      }
    }
    _panchayatName = (pName != null && pName.isNotEmpty) ? pName : _panchayatCode;
  }

  void _onUnitSelected(
    PwmuUnitModel? unit,
    PwmuDropdownsModel? dropdowns, {
    AppConfigModel? config,
    String lang = 'en',
  }) {
    setState(() {
      _selectedUnit = unit;
      if (unit != null) {
        _districtCode = unit.districtCode ?? 'TN04';
        _blockCode = unit.blockCode ?? '';
        _panchayatCode = unit.panchayatCode ?? '';
        _resolveLocationNames(
          unit: unit,
          dropdowns: dropdowns,
          config: config,
          lang: lang,
        );
      } else {
        _districtCode = '';
        _blockCode = '';
        _panchayatCode = '';
        _districtName = '';
        _blockName = '';
        _panchayatName = '';
      }
    });
  }

  Future<void> _pickPhoto([ImageSource? _]) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'PWMU Operation Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        _photos.add(photo);
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _selectedUnit = null;
      _districtName = '';
      _blockName = '';
      _panchayatName = '';
      _districtCode = '';
      _blockCode = '';
      _panchayatCode = '';
      _operationalStatus = 'open';
      _selectedMaterialType = 'Recycled';
      _operationDate = DateTime.now();
      _machineDate = DateTime.now();
      _plasticWeightController.text = '0.00';
      _recycledWeightController.text = '0.00';
      _otherWeightController.text = '0.00';
      _shedWeightController.text = '0.00';
      _remarksController.clear();
      _photos.clear();
      _totalCategorizedWeight = 0.00;
      _balanceUnShedWeight = 0.00;
    });
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedUnit == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a PWMU Unit'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final shed = double.tryParse(_shedWeightController.text.trim()) ?? 0.0;
    final recycled =
        double.tryParse(_recycledWeightController.text.trim()) ?? 0.0;

    final isTamil = context.read<LanguageBloc>().state.strings.isTamil;
    if (shed > recycled) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            isTamil
                ? 'அரைக்கப்பட்ட எடை (${shed.toStringAsFixed(2)} கிலோ) மறுசுழற்சி கழிவு எடையை (${recycled.toStringAsFixed(2)} கிலோ) விட அதிகமாக இருக்கக்கூடாது.'
                : 'Shed processed weight (${shed.toStringAsFixed(2)} kg) cannot exceed recycled waste weight (${recycled.toStringAsFixed(2)} kg).',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final derivedMaterialType = recycled > 0 ? 'Recycled' : 'Plastic';

    // Map status: In Postman/Backend API, status is 'N' (Open) or 'C' (Close)
    String apiStatus = _operationalStatus;
    if (_operationalStatus.toLowerCase() == 'open') {
      apiStatus = 'N';
    } else if (_operationalStatus.toLowerCase() == 'close' ||
        _operationalStatus.toLowerCase() == 'closed') {
      apiStatus = 'C';
    }

    context.read<PwmuOperationsBloc>().add(
          CreatePwmuOperationRequested(
            districtCode: _districtCode.isNotEmpty ? _districtCode : 'TN04',
            blockCode: _blockCode,
            panchayatCode: _panchayatCode,
            pwmuUnitId: _selectedUnit!.pwmuUnitId,
            operationDate: DateFormat('yyyy-MM-dd').format(_operationDate),
            materialType: derivedMaterialType,
            totalWeight: _totalCategorizedWeight,
            shedWeight: shed,
            workerId: null,
            compostUnitId: null,
            status: apiStatus,
            remarks: _remarksController.text.trim(),
            balanceWeight: _balanceUnShedWeight,
            machineDate: derivedMaterialType.toLowerCase() == 'recycled'
                ? DateFormat('yyyy-MM-dd').format(_machineDate)
                : null,
            photos: _photos,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<PwmuOperationsBloc, PwmuOperationsState>(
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
        final dropdowns = state.dropdowns;
        final configState = context.watch<ConfigBloc>().state;
        AppConfigModel? config;
        if (configState is ConfigLoaded) {
          config = configState.config;
        }

        // Auto-select unit if not selected yet and units available
        if (_selectedUnit == null && dropdowns != null && dropdowns.pwmuUnits.isNotEmpty) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted && _selectedUnit == null && dropdowns.pwmuUnits.isNotEmpty) {
              _onUnitSelected(
                dropdowns.pwmuUnits.first,
                dropdowns,
                config: config,
                lang: isTamil ? 'ta' : 'en',
              );
            }
          });
        } else if (_selectedUnit != null && (_blockName == _blockCode || _panchayatName == _panchayatCode)) {
          _resolveLocationNames(
            unit: _selectedUnit!,
            dropdowns: dropdowns,
            config: config,
            lang: isTamil ? 'ta' : 'en',
          );
        }

        final List<ConfigStatusItem> fallbackOperationStatuses = const [
          ConfigStatusItem(key: 'open', value: 'Open'),
          ConfigStatusItem(key: 'close', value: 'Close'),
        ];

        final operationStatuses =
            (config != null && config.operationStatus.isNotEmpty)
                ? config.operationStatus
                : fallbackOperationStatuses;

        final selectedStatusKey = operationStatuses.any(
          (s) => s.key.toLowerCase() == _operationalStatus.toLowerCase(),
        )
            ? operationStatuses
                .firstWhere(
                  (s) => s.key.toLowerCase() == _operationalStatus.toLowerCase(),
                )
                .key
            : (operationStatuses.isNotEmpty
                ? operationStatuses.first.key
                : 'open');

        // Defensive matching for dropdown values
        PwmuUnitModel? validSelectedUnit;
        if (_selectedUnit != null && dropdowns != null) {
          validSelectedUnit = dropdowns.pwmuUnits
              .cast<PwmuUnitModel?>()
              .firstWhere(
                (u) => u?.pwmuUnitId == _selectedUnit?.pwmuUnitId,
                orElse: () => null,
              );
        }

        return Scaffold(
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 1,
            title: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTamil
                      ? 'புதிய PWMU செயல்பாடு'
                      : 'Add PWMU Unit Operation',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isTamil
                      ? 'பிளாஸ்டிக் கழிவு மேலாண்மை அலகு'
                      : 'Waste Categorization & Shedding Operation',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Colors.white70,
                  ),
                ),
              ],
            ),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Location Hierarchy Card
                  _buildSectionHeader(
                    title: isTamil ? 'இட வரிசை' : 'Location Hierarchy',
                    icon: Icons.location_on_outlined,
                    badge: isTamil
                        ? 'தானியங்கி பெறப்பட்டது'
                        : 'Auto-fetched from PWMU Unit',
                    badgeColor: AppColors.teal,
                  ),
                  const SizedBox(height: 8),
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 12),
                    decoration: BoxDecoration(
                      color: AppColors.teal.withValues(alpha: 0.08),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: AppColors.teal.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.info_outline,
                          size: 18,
                          color: AppColors.teal,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            isTamil
                                ? 'தேர்ந்தெடுக்கப்பட்ட PWMU அலகிலிருந்து மாவட்டம், வட்டாரம் மற்றும் ஊராட்சி தானாகப் பெறப்படும்.'
                                : 'District, Block, and Panchayat are automatically fetched from the selected PWMU Unit facility and cannot be changed',
                            style: TextStyle(
                              fontSize: 11.5,
                              color: isDark ? Colors.white70 : Colors.black87,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (_selectedUnit != null) ...[
                    Container(
                      margin: const EdgeInsets.only(bottom: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE8F5E9),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: const Color(0xFF81C784)),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.check_circle_outline, size: 14, color: Color(0xFF2E7D32)),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              _selectedUnit!.facilityBadgeText.isNotEmpty
                                  ? _selectedUnit!.facilityBadgeText
                                  : '${_selectedUnit!.pwmuUnitId} ${_selectedUnit!.pwmuName} ($_panchayatName, $_blockName)',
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
                  Row(
                    children: [
                      Expanded(
                        child: _buildReadOnlyTile(
                          label: isTamil ? 'மாவட்டம் *' : 'District Name *',
                          value: _districtName.isNotEmpty
                              ? _districtName
                              : (isTamil ? 'தானாகப் பெறப்படும்' : 'Auto-fetched on select'),
                          isDark: isDark,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildReadOnlyTile(
                          label: isTamil ? 'வட்டாரம் *' : 'Block Name *',
                          value: _blockName.isNotEmpty
                              ? _blockName
                              : (isTamil ? 'தானாகப் பெறப்படும்' : 'Auto-fetched on select'),
                          isDark: isDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _buildReadOnlyTile(
                    label: isTamil ? 'ஊராட்சி *' : 'Panchayat Name *',
                    value: _panchayatName.isNotEmpty
                        ? _panchayatName
                        : (isTamil ? 'தானாகப் பெறப்படும்' : 'Auto-fetched on unit select'),
                    isDark: isDark,
                  ),

                  const SizedBox(height: 20),

                  // 2. Unit & Operation Details Card
                  _buildSectionHeader(
                    title: isTamil
                        ? 'அலகு & செயல்பாட்டு விவரங்கள்'
                        : 'Unit & Operation Details',
                    icon: Icons.apartment_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTamil ? 'PWMU அலகு *' : 'PWMU Unit *',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 6),
                        DropdownButtonFormField<PwmuUnitModel>(
                          value: validSelectedUnit,
                          decoration: InputDecoration(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                            hintText: isTamil
                                ? '-- PWMU அலகைத் தேர்ந்தெடுக்கவும் --'
                                : '-- Select PWMU Unit --',
                          ),
                          items: (dropdowns?.pwmuUnits ?? []).map((u) {
                            return DropdownMenuItem<PwmuUnitModel>(
                              value: u,
                              child: Text(
                                u.displayName,
                                style: const TextStyle(fontSize: 13),
                              ),
                            );
                          }).toList(),
                          onChanged: (u) => _onUnitSelected(
                            u,
                            dropdowns,
                            config: config,
                            lang: isTamil ? 'ta' : 'en',
                          ),
                          validator: (u) => u == null
                              ? (isTamil
                                  ? 'PWMU அலகைத் தேர்ந்தெடுக்கவும்'
                                  : 'Select PWMU Unit')
                              : null,
                        ),

                        const SizedBox(height: 14),

                        // Operation Date & Status Row
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isTamil
                                        ? 'செயல்பாட்டு தேதி *'
                                        : 'Operation Date *',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.grey[800],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  InkWell(
                                    onTap: () async {
                                      final picked = await showDatePicker(
                                        context: context,
                                        initialDate: _operationDate,
                                        firstDate: DateTime(2020),
                                        lastDate: DateTime(2030),
                                      );
                                      if (picked != null) {
                                        setState(() => _operationDate = picked);
                                      }
                                    },
                                    child: Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 13,
                                      ),
                                      decoration: BoxDecoration(
                                        border: Border.all(
                                          color: isDark
                                              ? Colors.white24
                                              : Colors.grey[400]!,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.spaceBetween,
                                        children: [
                                          Text(
                                            DateFormat('dd-MM-yyyy')
                                                .format(_operationDate),
                                            style:
                                                const TextStyle(fontSize: 13),
                                          ),
                                          const Icon(
                                            Icons.calendar_today,
                                            size: 16,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isTamil
                                        ? 'செயல்பாட்டு நிலை *'
                                        : 'Operational Status *',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.grey[800],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  DropdownButtonFormField<String>(
                                    value: selectedStatusKey,
                                    decoration: InputDecoration(
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 12,
                                      ),
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    items: operationStatuses.map((st) {
                                      final isKeyOpen =
                                          st.key.toLowerCase() == 'open' ||
                                              st.key.toUpperCase() == 'N';
                                      final isKeyClose =
                                          st.key.toLowerCase() == 'close' ||
                                              st.key.toUpperCase() == 'C';

                                      String label = st.value;
                                      if (isTamil) {
                                        if (isKeyOpen) {
                                          label = 'திறந்துள்ளது (Open)';
                                        } else if (isKeyClose) {
                                          label = 'மூடப்பட்டது (Close)';
                                        }
                                      } else {
                                        if (isKeyOpen) {
                                          label = 'Open';
                                        } else if (isKeyClose) {
                                          label = 'Close';
                                        }
                                      }

                                      return DropdownMenuItem<String>(
                                        value: st.key,
                                        child: Text(
                                          label,
                                          style: const TextStyle(fontSize: 13),
                                        ),
                                      );
                                    }).toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _operationalStatus = val);
                                      }
                                    },
                                  ),
                                  const SizedBox(height: 4),
                                  Row(
                                    children: [
                                      Icon(
                                        Icons.access_time,
                                        size: 13,
                                        color: isDark
                                            ? Colors.white54
                                            : Colors.grey[600],
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          selectedStatusKey.toLowerCase() == 'open' ||
                                                  selectedStatusKey.toUpperCase() == 'N'
                                              ? (isTamil
                                                  ? 'திறந்துள்ளது: செயலில் உள்ள செயல்பாட்டுப் பதிவு'
                                                  : 'Open: Active operation record')
                                              : (isTamil
                                                  ? 'மூடப்பட்டது: நிறைவு செய்யப்பட்ட பதிவு'
                                                  : 'Close: Closed operation record'),
                                          style: TextStyle(
                                            fontSize: 10.5,
                                            color: isDark
                                                ? Colors.white54
                                                : Colors.grey[600],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 3. Waste Categorization by Material Type (kg) Card
                  _buildSectionHeader(
                    title: isTamil
                        ? 'கழிவு வகைப்பாடு (கிலோ)'
                        : 'Waste Categorization by Material Type (kg)',
                    icon: Icons.delete_sweep_outlined,
                    badge:
                        'Categorized: ${_totalCategorizedWeight.toStringAsFixed(2)} kg',
                    badgeColor: const Color(0xFF0284C7),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildWeightInputRow(
                          label: isTamil
                              ? 'பிளாஸ்டிக் கழிவு (Direct Sale)'
                              : 'Plastic Waste (Direct Sale)',
                          tag: 'Direct Sale',
                          tagColor: Colors.green,
                          helper: 'No shedding required - Direct for sale',
                          controller: _plasticWeightController,
                          isDark: isDark,
                        ),
                        const Divider(height: 24),
                        _buildWeightInputRow(
                          label: isTamil
                              ? 'மறுசுழற்சி கழிவு (Requires Shedding)'
                              : 'Recycled Waste (Requires Shedding)',
                          tag: 'Requires Shedding',
                          tagColor: const Color(0xFF0284C7),
                          helper: 'Machine shed weight enters sales stock',
                          controller: _recycledWeightController,
                          isDark: isDark,
                        ),
                        const Divider(height: 24),
                        _buildWeightInputRow(
                          label: isTamil
                              ? 'மற்ற பிளாஸ்டிக் கழிவு (Direct Sale)'
                              : 'Other Plastic Waste (Direct Sale)',
                          tag: 'Direct Sale',
                          tagColor: Colors.green,
                          helper: 'No shedding required - Direct for sale',
                          controller: _otherWeightController,
                          isDark: isDark,
                        ),
                        const Divider(height: 24),
                        Row(
                          children: [
                            Expanded(
                              flex: 3,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    isTamil
                                        ? 'மொத்த வகைப்படுத்தப்பட்ட எடை (கிலோ) *'
                                        : 'Total Categorized Weight (kg) *',
                                    style: const TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Total Weight = Plastic + Recycled + Other',
                                    style: TextStyle(
                                      fontSize: 11,
                                      color: isDark
                                          ? Colors.white54
                                          : Colors.grey[600],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: AppColors.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: AppColors.primary
                                      .withValues(alpha: 0.3),
                                ),
                              ),
                              child: Text(
                                _totalCategorizedWeight.toStringAsFixed(2),
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.primaryLight
                                      : AppColors.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 9,
                          ),
                          decoration: BoxDecoration(
                            color: isDark
                                ? Colors.white.withValues(alpha: 0.04)
                                : const Color(0xFFF8F9FA),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(
                              color: isDark
                                  ? Colors.white12
                                  : const Color(0xFFE2E8F0),
                            ),
                          ),
                          child: Row(
                            children: [
                              Icon(
                                Icons.article_outlined,
                                size: 15,
                                color: isDark
                                    ? Colors.white54
                                    : Colors.grey[600],
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Total Weight = Plastic + Recycled + Other.',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.grey[600],
                                  ),
                                ),
                              ),
                              Text(
                                'Total Categorized: ${_totalCategorizedWeight.toStringAsFixed(2)} kg',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white70
                                      : const Color(0xFF1E293B),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 4. Machine Operation: Recycled Waste Shedding & Baling
                  _buildSectionHeader(
                    title: isTamil
                        ? 'இயந்திர செயல்பாடு: மறுசுழற்சி அரைத்தல் & கட்டுதல்'
                        : 'Machine Operation: Recycled Waste Shedding & Baling',
                    icon: Icons.precision_manufacturing_outlined,
                    badge: (double.tryParse(_recycledWeightController.text.trim()) ?? 0.0) > 0
                        ? (_shedWeightController.text != '0.00' &&
                                _shedWeightController.text.isNotEmpty
                            ? 'Active'
                            : 'Requires Shedding')
                        : 'No Recycled Waste to Shed',
                    badgeColor: (double.tryParse(_recycledWeightController.text.trim()) ?? 0.0) > 0
                        ? const Color(0xFFF59E0B)
                        : (isDark ? Colors.white38 : Colors.grey[600]),
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    isDark: isDark,
                    child: Builder(
                      builder: (context) {
                        final recycledVal = double.tryParse(
                                _recycledWeightController.text.trim()) ??
                            0.0;
                        final shedVal = double.tryParse(
                                _shedWeightController.text.trim()) ??
                            0.0;
                        final isShedExceeded = shedVal > recycledVal;
                        final shedErrorMessage = isShedExceeded
                            ? (isTamil
                                ? 'அரைக்கப்பட்ட எடை மறுசுழற்சி எடையை (${recycledVal.toStringAsFixed(2)} கிலோ) விட அதிகமாக இருக்கக்கூடாது'
                                : 'Cannot exceed recycled waste (${recycledVal.toStringAsFixed(2)} kg)')
                            : null;

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isTamil
                                  ? 'இயந்திர செயலாக்க தேதி'
                                  : 'Machine Processing Date',
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.bold,
                                color: isDark ? Colors.white70 : Colors.grey[800],
                              ),
                            ),
                            const SizedBox(height: 6),
                            InkWell(
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _machineDate,
                                  firstDate: DateTime(2020),
                                  lastDate: DateTime(2030),
                                );
                                if (picked != null) {
                                  setState(() => _machineDate = picked);
                                }
                              },
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 13,
                                ),
                                decoration: BoxDecoration(
                                  border: Border.all(
                                    color: isDark
                                        ? Colors.white24
                                        : Colors.grey[400]!,
                                  ),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      DateFormat('dd-MM-yyyy')
                                          .format(_machineDate),
                                      style: const TextStyle(fontSize: 13),
                                    ),
                                    const Icon(Icons.calendar_today, size: 16),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 14),
                            _buildWeightInputRow(
                              label: isTamil
                                  ? 'அரைக்கப்பட்ட எடை (கிலோ)'
                                  : 'Shed Processed Weight (kg)',
                              tag: 'Recycled Only',
                              tagColor: const Color(0xFF0284C7),
                              helper:
                                  'Recycled weight sent for sales after machine shedding',
                              controller: _shedWeightController,
                              isDark: isDark,
                              errorMessage: shedErrorMessage,
                              validator: (val) {
                                final s =
                                    double.tryParse(val?.trim() ?? '') ?? 0.0;
                                final r = double.tryParse(
                                        _recycledWeightController.text
                                            .trim()) ??
                                    0.0;
                                if (s > r) {
                                  return isTamil
                                      ? 'மறுசுழற்சி எடையை ($r கிலோ) விட அதிகமாக இருக்கக்கூடாது'
                                      : 'Cannot exceed recycled waste ($r kg)';
                                }
                                return null;
                              },
                            ),
                            const Divider(height: 24),
                            Row(
                              children: [
                                Expanded(
                                  flex: 3,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isTamil
                                            ? 'மீதமுள்ள அரைக்கப்படாத எடை (கிலோ)'
                                            : 'Balance Un-shed Recycled Weight (kg)',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                      const SizedBox(height: 2),
                                      Text(
                                        'Recycled weight - Shed processed weight',
                                        style: TextStyle(
                                          fontSize: 11,
                                          color: isDark
                                              ? Colors.white54
                                              : Colors.grey[600],
                                        ),
                                      ),
                                      if (recycledVal > 0) ...[
                                        const SizedBox(height: 3),
                                        Text(
                                          '${recycledVal.toStringAsFixed(2)} - ${shedVal.toStringAsFixed(2)} = ${_balanceUnShedWeight.toStringAsFixed(2)} kg',
                                          style: TextStyle(
                                            fontSize: 11,
                                            fontWeight: FontWeight.w600,
                                            color: isShedExceeded
                                                ? AppColors.error
                                                : const Color(0xFF0284C7),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                    vertical: 10,
                                  ),
                                  decoration: BoxDecoration(
                                    color: (isShedExceeded
                                            ? AppColors.error
                                            : const Color(0xFF0284C7))
                                        .withValues(alpha: 0.1),
                                    borderRadius: BorderRadius.circular(8),
                                    border: Border.all(
                                      color: (isShedExceeded
                                              ? AppColors.error
                                              : const Color(0xFF0284C7))
                                          .withValues(alpha: 0.3),
                                    ),
                                  ),
                                  child: Text(
                                    '${_balanceUnShedWeight.toStringAsFixed(2)} kg',
                                    style: TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                      color: isShedExceeded
                                          ? AppColors.error
                                          : const Color(0xFF0284C7),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),

                  // 5. Photos & Remarks Card
                  _buildSectionHeader(
                    title: isTamil
                        ? 'புகைப்படங்கள் & குறிப்புகள்'
                        : 'Photos & Remarks',
                    icon: Icons.camera_alt_outlined,
                  ),
                  const SizedBox(height: 12),
                  _buildCard(
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTamil
                              ? 'செயல்பாட்டு புகைப்படங்கள்'
                              : 'Operation Photos',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _pickPhoto,
                          icon: const Icon(Icons.add_photo_alternate_outlined),
                          label: Text(
                            isTamil
                                ? 'புகைப்படம் சேர்க்கவும் (${_photos.length})'
                                : 'Choose Files (${_photos.length} selected)',
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        if (_photos.isNotEmpty) ...[
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: _photos.asMap().entries.map((entry) {
                              final idx = entry.key;
                              final file = entry.value;
                              return Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      file,
                                      width: 70,
                                      height: 70,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  Positioned(
                                    top: 2,
                                    right: 2,
                                    child: InkWell(
                                      onTap: () {
                                        setState(() => _photos.removeAt(idx));
                                      },
                                      child: Container(
                                        padding: const EdgeInsets.all(2),
                                        decoration: const BoxDecoration(
                                          color: Colors.black54,
                                          shape: BoxShape.circle,
                                        ),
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
                            }).toList(),
                          ),
                        ],
                        const SizedBox(height: 16),
                        Text(
                          isTamil
                              ? 'குறிப்புகள் & செயல்பாட்டு குறிப்புக்கள்'
                              : 'Remarks & Operational Notes',
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                            color: isDark ? Colors.white70 : Colors.grey[800],
                          ),
                        ),
                        const SizedBox(height: 6),
                        TextFormField(
                          controller: _remarksController,
                          maxLines: 3,
                          decoration: InputDecoration(
                            hintText: isTamil
                                ? 'செயல்பாட்டு குறிப்புகள் அல்லது பேல் விவரங்களை உள்ளிடவும்...'
                                : 'Enter any processing remarks, machine operator notes, or bale details...',
                            hintStyle: const TextStyle(fontSize: 12),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Bottom Action Buttons
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: state.isSubmitting ? null : _resetForm,
                          icon: const Icon(Icons.close, size: 16),
                          label: Text(
                            isTamil ? 'மீட்டமை' : 'Reset',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: OutlinedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            foregroundColor: isDark ? Colors.white70 : const Color(0xFF374151),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        flex: 2,
                        child: ElevatedButton.icon(
                          onPressed: state.isSubmitting ? null : _submitForm,
                          icon: state.isSubmitting
                              ? const SizedBox.shrink()
                              : const Icon(Icons.check, size: 18, color: Colors.white),
                          label: state.isSubmitting
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  isTamil
                                      ? 'PWMU செயல்பாட்டை சேமி'
                                      : 'Save PWMU Operation',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14.5,
                                  ),
                                ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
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
      },
    );
  }

  Widget _buildSectionHeader({
    required String title,
    required IconData icon,
    String? badge,
    Color? badgeColor,
  }) {
    return Row(
      children: [
        Icon(icon, size: 18, color: AppColors.primary),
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
        if (badge != null)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(
              color: (badgeColor ?? AppColors.primary).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: (badgeColor ?? AppColors.primary).withValues(alpha: 0.3),
              ),
            ),
            child: Text(
              badge,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.bold,
                color: badgeColor ?? AppColors.primary,
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildCard({required Widget child, required bool isDark}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: isDark ? 0.2 : 0.03),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: child,
    );
  }

  Widget _buildReadOnlyTile({
    required String label,
    required String value,
    required bool isDark,
  }) {
    final hasAsterisk = label.endsWith('*');
    final cleanLabel =
        hasAsterisk ? label.substring(0, label.length - 1).trim() : label;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withValues(alpha: 0.04) : const Color(0xFFF8F9FA),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          RichText(
            text: TextSpan(
              text: cleanLabel,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : const Color(0xFF475569),
              ),
              children: hasAsterisk
                  ? const [
                      TextSpan(
                        text: ' *',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ]
                  : [],
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightInputRow({
    required String label,
    required String tag,
    required Color tagColor,
    required String helper,
    required TextEditingController controller,
    required bool isDark,
    String? errorMessage,
    String? Function(String?)? validator,
  }) {
    final hasError = errorMessage != null && errorMessage.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              flex: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          label,
                          style: const TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 1,
                        ),
                        decoration: BoxDecoration(
                          color: tagColor.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          tag,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w600,
                            color: tagColor,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    helper,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white38 : Colors.grey[500],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            SizedBox(
              width: 90,
              child: TextFormField(
                controller: controller,
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                textAlign: TextAlign.end,
                validator: validator,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: hasError ? AppColors.error : null,
                ),
                decoration: InputDecoration(
                  isDense: true,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 8,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                      color: hasError ? AppColors.error : Colors.grey,
                    ),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                      color: hasError ? AppColors.error : Colors.grey[400]!,
                    ),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(6),
                    borderSide: BorderSide(
                      color: hasError ? AppColors.error : AppColors.primary,
                      width: 1.5,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        if (hasError) ...[
          const SizedBox(height: 4),
          Row(
            children: [
              const Icon(Icons.error_outline, size: 13, color: AppColors.error),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  errorMessage,
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.error,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}
