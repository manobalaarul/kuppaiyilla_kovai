import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/domain/repositories/config_repository.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../../door_to_door/presentation/pages/add_door_to_door_sheet.dart';
import '../../domain/entities/waste_receipt_entity.dart';
import '../bloc/waste_receipt_bloc.dart';

typedef AddWasteReceiptPage = AddWasteReceiptSheet;

class AddWasteReceiptSheet extends StatefulWidget {
  final WasteType initialType;

  const AddWasteReceiptSheet({super.key, this.initialType = WasteType.wet});

  static Future<void> show(
    BuildContext context, {
    WasteType initialType = WasteType.wet,
  }) {
    // Wet & Dry form is commented out in favor of Door to Door collection form
    return AddDoorToDoorSheet.show(context);
  }

  @override
  State<AddWasteReceiptSheet> createState() => _AddWasteReceiptSheetState();
}

class _AddWasteReceiptSheetState extends State<AddWasteReceiptSheet> {
  final _formKey = GlobalKey<FormState>();

  late WasteType _wasteType;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;

  // Cascading Dynamic Blocks & Panchayats (from /api/blocks/{district} & /api/panchayats/{block})
  bool _isLoadingBlocks = false;
  List<MasterBlock> _liveBlocks = [];
  bool _isLoadingPanchayats = false;
  List<MasterPanchayat> _livePanchayats = [];

  // Processing Units (from /api/processing-units)
  bool _isLoadingProcessingUnits = false;
  List<ConfigProcessingUnit> _processingUnits = [];
  ConfigProcessingUnit? _selectedProcessingUnit;

  // Dependent Units (from /api/units/mcc, compost, shed, pwmu)
  bool _isLoadingDependentUnits = false;
  List<ConfigMccUnit> _mccUnits = [];
  String? _selectedMccUnitId;
  List<ConfigCompostUnit> _compostUnits = [];
  String? _selectedCompostUnitId;
  List<ConfigShedUnit> _shedUnits = [];
  String? _selectedShedUnitId;
  List<ConfigPwmuUnit> _pwmuUnits = [];
  String? _selectedPwmuUnitId;

  // Receipt details
  String? _selectedVehicleNumber;
  final _customVehicleController = TextEditingController();
  bool _isCustomVehicle = false;

  String? _selectedQualityStatus;
  final _weightController = TextEditingController();
  final _remarksController = TextEditingController();

  bool _initializedMasters = false;

  @override
  void initState() {
    super.initState();
    _wasteType = widget.initialType;
  }

  @override
  void dispose() {
    _weightController.dispose();
    _remarksController.dispose();
    _customVehicleController.dispose();
    super.dispose();
  }

  void _initializeDefaults(AppConfigModel? config, AuthState authState) {
    if (_initializedMasters || config == null || config.districts.isEmpty) {
      return;
    }
    _initializedMasters = true;

    // Quality Status default
    if (config.qualityStatuses.isNotEmpty) {
      _selectedQualityStatus = config.qualityStatuses.first.statusCode;
    } else {
      _selectedQualityStatus = 'properly_segregated';
    }

    // Vehicle default
    if (config.vehicles.isNotEmpty) {
      _selectedVehicleNumber = config.vehicles.first.vehicleNumber;
    }

    // Dynamic initial location:
    // Only pre-fill if the authenticated user has assigned jurisdiction;
    // DO NOT hardcode TN02 / BLK0201 / PNC020102!
    if (authState is Authenticated) {
      final userDist = authState.user.districtCode;
      final userBlock = authState.user.blockCode;
      final userPanchayat = authState.user.panchayatCode;

      if (userDist != null &&
          userDist.isNotEmpty &&
          config.districts.any((d) => d.districtCode == userDist)) {
        _selectedDistrictCode = userDist;
        _fetchBlocksForDistrict(
          userDist,
          initialBlockCode: userBlock,
          initialPanchayatCode: userPanchayat,
        );
        return;
      }
    }

    // Otherwise, start without preselection so user dynamically chooses District -> Block -> Panchayat -> Processing Unit
    _selectedDistrictCode = null;
    _selectedBlockCode = null;
    _selectedPanchayatCode = null;
    _selectedProcessingUnit = null;
  }

  /// Calls GET /api/blocks/{district_code}
  Future<void> _fetchBlocksForDistrict(
    String districtCode, {
    String? initialBlockCode,
    String? initialPanchayatCode,
  }) async {
    setState(() {
      _isLoadingBlocks = true;
      _liveBlocks = [];
    });
    final repo = di.sl<ConfigRepository>();
    final res = await repo.fetchBlocksForDistrict(districtCode);

    if (mounted) {
      setState(() {
        _isLoadingBlocks = false;
        if (res is Success<List<MasterBlock>>) {
          _liveBlocks = res.data;
          if (initialBlockCode != null &&
              _liveBlocks.any((b) => b.blockCode == initialBlockCode)) {
            _selectedBlockCode = initialBlockCode;
          } else {
            _selectedBlockCode = null;
          }
        }
      });

      if (_selectedBlockCode != null) {
        _fetchPanchayatsForBlock(
          _selectedBlockCode!,
          initialPanchayatCode: initialPanchayatCode,
        );
      }
    }
  }

  /// Calls GET /api/panchayats/{block_code}
  Future<void> _fetchPanchayatsForBlock(
    String blockCode, {
    String? initialPanchayatCode,
  }) async {
    setState(() {
      _isLoadingPanchayats = true;
      _livePanchayats = [];
    });
    final repo = di.sl<ConfigRepository>();
    final res = await repo.fetchPanchayatsForBlock(blockCode);

    if (mounted) {
      setState(() {
        _isLoadingPanchayats = false;
        if (res is Success<List<MasterPanchayat>>) {
          _livePanchayats = res.data;
          if (initialPanchayatCode != null &&
              _livePanchayats.any(
                (p) => p.panchayatCode == initialPanchayatCode,
              )) {
            _selectedPanchayatCode = initialPanchayatCode;
          } else {
            _selectedPanchayatCode = null;
          }
        }
      });

      if (_selectedPanchayatCode != null) {
        _fetchProcessingUnits();
      }
    }
  }

  /// Calls GET /api/processing-units?district_code=...&block_code=...&panchayat_code=...&waste_type=...
  Future<void> _fetchProcessingUnits() async {
    if (_selectedDistrictCode == null ||
        _selectedBlockCode == null ||
        _selectedPanchayatCode == null) {
      setState(() {
        _processingUnits = [];
        _selectedProcessingUnit = null;
      });
      return;
    }

    setState(() {
      _isLoadingProcessingUnits = true;
      _processingUnits = [];
    });

    final repo = di.sl<ConfigRepository>();
    final res = await repo.fetchProcessingUnits(
      wasteType: _wasteType == WasteType.dry ? 'dry' : 'wet',
      districtCode: _selectedDistrictCode,
      blockCode: _selectedBlockCode,
      panchayatCode: _selectedPanchayatCode,
    );

    if (mounted) {
      setState(() {
        _isLoadingProcessingUnits = false;
        if (res is Success<List<ConfigProcessingUnit>>) {
          _processingUnits = res.data;
          _selectedProcessingUnit = null;
          _selectedMccUnitId = null;
          _selectedCompostUnitId = null;
          _selectedShedUnitId = null;
          _selectedPwmuUnitId = null;
          _mccUnits = [];
          _compostUnits = [];
          _shedUnits = [];
          _pwmuUnits = [];
        }
      });
    }
  }

  /// Calls:
  /// GET /api/units/mcc?district_code=...&block_code=...&panchayat_code=...
  /// GET /api/units/compost?district_code=...&block_code=...&panchayat_code=...
  /// GET /api/units/shed?district_code=...&block_code=...&panchayat_code=...
  /// GET /api/units/pwmu?district_code=...&block_code=...&panchayat_code=...
  Future<void> _fetchDependentUnits() async {
    if (_selectedDistrictCode == null || _selectedProcessingUnit == null) {
      return;
    }

    setState(() {
      _isLoadingDependentUnits = true;
      _mccUnits = [];
      _compostUnits = [];
      _shedUnits = [];
      _pwmuUnits = [];
    });
    final repo = di.sl<ConfigRepository>();

    if (_wasteType == WasteType.wet) {
      final mccRes = await repo.fetchMccUnits(
        districtCode: _selectedDistrictCode,
        blockCode: _selectedBlockCode,
        panchayatCode: _selectedPanchayatCode,
      );
      final compostRes = await repo.fetchCompostUnits(
        districtCode: _selectedDistrictCode,
        blockCode: _selectedBlockCode,
        panchayatCode: _selectedPanchayatCode,
      );

      if (mounted) {
        setState(() {
          _isLoadingDependentUnits = false;
          _mccUnits = mccRes is Success<List<ConfigMccUnit>> ? mccRes.data : [];
          _compostUnits = compostRes is Success<List<ConfigCompostUnit>>
              ? compostRes.data
              : [];
          if (_mccUnits.isNotEmpty && _selectedMccUnitId == null) {
            _selectedMccUnitId =
                _mccUnits.first.id?.toString() ?? _mccUnits.first.mccUnitId;
          }
          if (_compostUnits.isNotEmpty && _selectedCompostUnitId == null) {
            _selectedCompostUnitId =
                _compostUnits.first.id?.toString() ??
                _compostUnits.first.compostUnitId;
          }
        });
      }
    } else {
      final shedRes = await repo.fetchShedUnits(
        districtCode: _selectedDistrictCode,
        blockCode: _selectedBlockCode,
        panchayatCode: _selectedPanchayatCode,
      );
      final pwmuRes = await repo.fetchPwmuUnits(
        districtCode: _selectedDistrictCode,
        blockCode: _selectedBlockCode,
        panchayatCode: _selectedPanchayatCode,
      );

      if (mounted) {
        setState(() {
          _isLoadingDependentUnits = false;
          _shedUnits = shedRes is Success<List<ConfigShedUnit>>
              ? shedRes.data
              : [];
          _pwmuUnits = pwmuRes is Success<List<ConfigPwmuUnit>>
              ? pwmuRes.data
              : [];
          if (_shedUnits.isNotEmpty && _selectedShedUnitId == null) {
            _selectedShedUnitId =
                _shedUnits.first.id?.toString() ?? _shedUnits.first.shedUnitId;
          }
          if (_pwmuUnits.isNotEmpty && _selectedPwmuUnitId == null) {
            _selectedPwmuUnitId =
                _pwmuUnits.first.id?.toString() ?? _pwmuUnits.first.pwmuUnitId;
          }
        });
      }
    }
  }

  void _onSave(AppConfigModel? config, String lang) {
    if (_formKey.currentState?.validate() ?? false) {
      final qty = double.tryParse(_weightController.text.trim()) ?? 0.0;

      final districtObj = config?.districts.cast<MasterDistrict?>().firstWhere(
        (d) => d?.districtCode == _selectedDistrictCode,
        orElse: () => null,
      );
      final blockObj = _liveBlocks.cast<MasterBlock?>().firstWhere(
        (b) => b?.blockCode == _selectedBlockCode,
        orElse: () => null,
      );
      final panchayatObj = _livePanchayats.cast<MasterPanchayat?>().firstWhere(
        (p) => p?.panchayatCode == _selectedPanchayatCode,
        orElse: () => null,
      );

      final districtName =
          districtObj?.getName(lang) ?? _selectedDistrictCode ?? '';
      final blockName = blockObj?.getName(lang) ?? _selectedBlockCode ?? '';
      final panchayatName =
          panchayatObj?.getName(lang) ?? _selectedPanchayatCode ?? '';

      final vehicle = _isCustomVehicle
          ? _customVehicleController.text.trim()
          : (_selectedVehicleNumber ?? '');

      final unitName =
          _selectedProcessingUnit?.displayName ??
          _selectedProcessingUnit?.unitName ??
          '';

      final receipt = WasteReceiptEntity(
        id: '',
        wasteType: _wasteType,
        districtCode: _selectedDistrictCode,
        districtName: districtName,
        blockCode: _selectedBlockCode,
        blockName: blockName,
        panchayatCode: _selectedPanchayatCode,
        panchayatName: panchayatName,
        unitId: unitName,
        processingUnitId: _selectedProcessingUnit?.id,
        processingUnitName: unitName,
        quantityKg: qty,
        qualityStatus: _selectedQualityStatus ?? 'properly_segregated',
        vehicleNumber: vehicle,
        remarks: _remarksController.text.trim(),
        mccUnitId: _selectedMccUnitId,
        compostUnitId: _selectedCompostUnitId,
        shedUnitId: _selectedShedUnitId,
        pwmuUnitId: _selectedPwmuUnitId,
        createdAt: DateTime.now(),
      );

      context.read<WasteReceiptBloc>().add(AddWasteReceiptRequested(receipt));
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;
    final lang = isTamil ? 'ta' : 'en';

    final configState = context.watch<ConfigBloc>().state;
    final authState = context.watch<AuthBloc>().state;

    AppConfigModel? config;
    if (configState is ConfigLoaded) {
      config = configState.config;
    }

    _initializeDefaults(config, authState);

    final activeDistricts =
        config?.districts.where((d) => d.isActive).toList() ?? [];

    final vehicles = config?.vehicles ?? [];
    final qualityStatuses = config?.qualityStatuses ?? [];

    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocConsumer<WasteReceiptBloc, WasteReceiptState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
              duration: const Duration(seconds: 2),
            ),
          );
        } else if (state.errorMessage != null) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.errorMessage!),
              backgroundColor: AppColors.error,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      },
      builder: (context, wasteState) {
        final isSubmitting = wasteState.isSubmitting;

        return Scaffold(
          backgroundColor: isDark
              ? AppColors.darkSurface
              : AppColors.background,
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            elevation: 0,
            title: Text(
              strings.addWasteReceipt,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
            ),
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_rounded),
              onPressed: () => Navigator.pop(context),
            ),
          ),
          body: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Sky Blue Top Banner
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF094255)
                            : const Color(0xFF0D5C75),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.recycling,
                            color: Colors.white,
                            size: 20,
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              _wasteType == WasteType.wet
                                  ? (isTamil
                                        ? 'ஈர கழிவு ரசீது சேர்க்க'
                                        : 'Add Wet Waste Receipt')
                                  : (isTamil
                                        ? 'உலர் கழிவு ரசீது சேர்க்க'
                                        : 'Add Dry Waste Receipt'),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? AppColors.darkSurface
                                  : Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              _wasteType == WasteType.wet
                                  ? (isTamil ? 'ஈர கழிவு' : 'Wet Waste')
                                  : (isTamil ? 'உலர் கழிவு' : 'Dry Waste'),
                              style: TextStyle(
                                color: isDark
                                    ? Colors.white
                                    : const Color(0xFF0D5C75),
                                fontWeight: FontWeight.bold,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // ==========================================
                    // SECTION 1: WASTE TYPE SELECTION
                    // ==========================================
                    _buildSectionHeader(
                      Icons.recycling_outlined,
                      'WASTE TYPE SELECTION',
                    ),
                    const SizedBox(height: 8),
                    _buildFieldLabel('waste_type'),
                    DropdownButtonFormField<WasteType>(
                      value: _wasteType,
                      decoration: _buildInputDecoration(
                        hintText: 'Select waste type',
                      ),
                      items: [
                        DropdownMenuItem(
                          value: WasteType.wet,
                          child: Text(
                            isTamil ? 'ஈர கழிவு (Wet Waste)' : 'Wet Waste',
                          ),
                        ),
                        DropdownMenuItem(
                          value: WasteType.dry,
                          child: Text(
                            isTamil ? 'உலர் கழிவு (Dry Waste)' : 'Dry Waste',
                          ),
                        ),
                      ],
                      onChanged: (val) {
                        if (val != null && val != _wasteType) {
                          setState(() {
                            _wasteType = val;
                            _selectedProcessingUnit = null;
                            _selectedMccUnitId = null;
                            _selectedCompostUnitId = null;
                            _selectedShedUnitId = null;
                            _selectedPwmuUnitId = null;
                          });
                          _fetchProcessingUnits();
                        }
                      },
                    ),
                    const SizedBox(height: 20),

                    // ==========================================
                    // SECTION 2: LOCATION INFORMATION
                    // ==========================================
                    _buildSectionHeader(
                      Icons.location_on_outlined,
                      'LOCATION INFORMATION',
                    ),
                    const SizedBox(height: 10),

                    // District & Block
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // District Name
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('District Name'),
                              DropdownButtonFormField<String>(
                                value: _selectedDistrictCode,
                                isExpanded: true,
                                decoration: _buildInputDecoration(
                                  hintText: '-- Choose District --',
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text(
                                      '-- Choose District --',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                  ...activeDistricts.map((d) {
                                    return DropdownMenuItem<String>(
                                      value: d.districtCode,
                                      child: Text(
                                        d.getName(lang),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: (newDist) {
                                  if (newDist == null) return;
                                  setState(() {
                                    _selectedDistrictCode = newDist;
                                    _selectedBlockCode = null;
                                    _selectedPanchayatCode = null;
                                    _selectedProcessingUnit = null;
                                    _processingUnits = [];
                                    _mccUnits = [];
                                    _compostUnits = [];
                                    _shedUnits = [];
                                    _pwmuUnits = [];
                                  });
                                  _fetchBlocksForDistrict(newDist);
                                },
                                validator: (val) => val == null
                                    ? 'Please select district'
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Block Name (GET /api/blocks/{district_code})
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildFieldLabel('Block Name'),
                                  if (_isLoadingBlocks) ...[
                                    const SizedBox(width: 4),
                                    const SizedBox(
                                      width: 9,
                                      height: 9,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              DropdownButtonFormField<String>(
                                value: _selectedBlockCode,
                                isExpanded: true,
                                decoration: _buildInputDecoration(
                                  hintText: '-- Choose Block --',
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text(
                                      '-- Choose Block --',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                  ..._liveBlocks.map((b) {
                                    return DropdownMenuItem<String>(
                                      value: b.blockCode,
                                      child: Text(
                                        b.getName(lang),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: _selectedDistrictCode == null
                                    ? null
                                    : (newBlock) {
                                        if (newBlock == null) return;
                                        setState(() {
                                          _selectedBlockCode = newBlock;
                                          _selectedPanchayatCode = null;
                                          _selectedProcessingUnit = null;
                                          _processingUnits = [];
                                        });
                                        _fetchPanchayatsForBlock(newBlock);
                                      },
                                validator: (val) =>
                                    val == null ? 'Please select block' : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Panchayat & Processing Unit
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Panchayat Name (GET /api/panchayats/{block_code})
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildFieldLabel('Panchayat Name'),
                                  if (_isLoadingPanchayats) ...[
                                    const SizedBox(width: 4),
                                    const SizedBox(
                                      width: 9,
                                      height: 9,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 1.5,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              DropdownButtonFormField<String>(
                                value: _selectedPanchayatCode,
                                isExpanded: true,
                                decoration: _buildInputDecoration(
                                  hintText: '-- Choose Panchayat --',
                                ),
                                items: [
                                  const DropdownMenuItem<String>(
                                    value: null,
                                    child: Text(
                                      '-- Choose Panchayat --',
                                      style: TextStyle(color: Colors.grey),
                                    ),
                                  ),
                                  ..._livePanchayats.map((p) {
                                    return DropdownMenuItem<String>(
                                      value: p.panchayatCode,
                                      child: Text(
                                        p.getName(lang),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: _selectedBlockCode == null
                                    ? null
                                    : (newPanchayat) {
                                        if (newPanchayat == null) return;
                                        setState(() {
                                          _selectedPanchayatCode = newPanchayat;
                                          _selectedProcessingUnit = null;
                                        });
                                        _fetchProcessingUnits();
                                      },
                                validator: (val) => val == null
                                    ? 'Please select panchayat'
                                    : null,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // processing_unit (Calls GET /api/processing-units)
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildFieldLabel('processing_unit'),
                                  if (_isLoadingProcessingUnits) ...[
                                    const SizedBox(width: 6),
                                    const SizedBox(
                                      width: 10,
                                      height: 10,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              DropdownButtonFormField<ConfigProcessingUnit>(
                                value: _selectedProcessingUnit,
                                isExpanded: true,
                                decoration: _buildInputDecoration(
                                  hintText: _selectedPanchayatCode == null
                                      ? 'choose_processing_unit'
                                      : '-- Choose Processing Unit --',
                                  fillColor: _selectedPanchayatCode == null
                                      ? (isDark
                                            ? const Color(0xFF151C18)
                                            : const Color(0xFFF3F4F6))
                                      : (isDark
                                            ? AppColors.darkSurface
                                            : Colors.white),
                                ),
                                items: [
                                  const DropdownMenuItem<ConfigProcessingUnit>(
                                    value: null,
                                    child: Text(
                                      '-- Choose Processing Unit --',
                                      style: TextStyle(color: Colors.grey),
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                  ..._processingUnits.map((u) {
                                    return DropdownMenuItem<
                                      ConfigProcessingUnit
                                    >(
                                      value: u,
                                      child: Text(
                                        u.displayName,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }),
                                ],
                                onChanged: _selectedPanchayatCode == null
                                    ? null
                                    : (unit) {
                                        setState(() {
                                          _selectedProcessingUnit = unit;
                                          _selectedMccUnitId = null;
                                          _selectedCompostUnitId = null;
                                          _selectedShedUnitId = null;
                                          _selectedPwmuUnitId = null;
                                        });
                                        if (unit != null) {
                                          _fetchDependentUnits();
                                        }
                                      },
                                validator: (val) => val == null
                                    ? 'Please select processing unit'
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // ==========================================
                    // DEPENDENT UNITS (Screenshot 1: MCC Unit & compost_unit)
                    // ==========================================
                    if (_selectedProcessingUnit != null) ...[
                      if (_wasteType == WasteType.wet) ...[
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // MCC Unit (Calls GET /api/units/mcc)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _buildFieldLabel('MCC Unit'),
                                      if (_isLoadingDependentUnits) ...[
                                        const SizedBox(width: 4),
                                        const SizedBox(
                                          width: 9,
                                          height: 9,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  DropdownButtonFormField<String>(
                                    value: _selectedMccUnitId,
                                    isExpanded: true,
                                    decoration: _buildInputDecoration(
                                      hintText: '-- Select MCC Unit --',
                                    ),
                                    items: [
                                      const DropdownMenuItem<String>(
                                        value: null,
                                        child: Text(
                                          '-- Select MCC Unit --',
                                          style: TextStyle(color: Colors.grey),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      ..._mccUnits.map((m) {
                                        final val =
                                            m.id?.toString() ?? m.mccUnitId;
                                        return DropdownMenuItem<String>(
                                          value: val,
                                          child: Text(
                                            m.displayName,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }),
                                    ],
                                    onChanged: (val) => setState(
                                      () => _selectedMccUnitId = val,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),

                            // compost_unit (Calls GET /api/units/compost)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _buildFieldLabel('compost_unit'),
                                      if (_isLoadingDependentUnits) ...[
                                        const SizedBox(width: 4),
                                        const SizedBox(
                                          width: 9,
                                          height: 9,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  DropdownButtonFormField<String>(
                                    value: _selectedCompostUnitId,
                                    isExpanded: true,
                                    decoration: _buildInputDecoration(
                                      hintText: '-- Select Compost Unit --',
                                    ),
                                    items: [
                                      const DropdownMenuItem<String>(
                                        value: null,
                                        child: Text(
                                          '-- Select Compost Unit --',
                                          style: TextStyle(color: Colors.grey),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      ..._compostUnits.map((c) {
                                        final val =
                                            c.id?.toString() ?? c.compostUnitId;
                                        return DropdownMenuItem<String>(
                                          value: val,
                                          child: Text(
                                            c.displayName,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }),
                                    ],
                                    onChanged: (val) => setState(
                                      () => _selectedCompostUnitId = val,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ] else ...[
                        // Dry Waste: Segregation Shed Unit & PWMU Unit
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Segregation Shed Unit (Calls GET /api/units/shed)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _buildFieldLabel('Segregation Shed Unit'),
                                      if (_isLoadingDependentUnits) ...[
                                        const SizedBox(width: 4),
                                        const SizedBox(
                                          width: 9,
                                          height: 9,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  DropdownButtonFormField<String>(
                                    value: _shedUnits.any((s) => (s.id?.toString() ?? s.shedUnitId) == _selectedShedUnitId)
                                        ? _selectedShedUnitId
                                        : null,
                                    isExpanded: true,
                                    decoration: _buildInputDecoration(
                                      hintText: '-- Select Shed Unit --',
                                    ),
                                    items: [
                                      const DropdownMenuItem<String>(
                                        value: null,
                                        child: Text(
                                          '-- Select Shed Unit --',
                                          style: TextStyle(color: Colors.grey),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      ..._shedUnits.map((s) {
                                        final val =
                                            s.id?.toString() ?? s.shedUnitId;
                                        return DropdownMenuItem<String>(
                                          value: val,
                                          child: Text(
                                            s.displayName,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }),
                                    ],
                                    onChanged: (val) => setState(
                                      () => _selectedShedUnitId = val,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),

                            // PWMU Unit (Calls GET /api/units/pwmu)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      _buildFieldLabel('PWMU Unit'),
                                      if (_isLoadingDependentUnits) ...[
                                        const SizedBox(width: 4),
                                        const SizedBox(
                                          width: 9,
                                          height: 9,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 1.5,
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                  DropdownButtonFormField<String>(
                                    value: _selectedPwmuUnitId,
                                    isExpanded: true,
                                    decoration: _buildInputDecoration(
                                      hintText: '-- Select PWMU Unit --',
                                    ),
                                    items: [
                                      const DropdownMenuItem<String>(
                                        value: null,
                                        child: Text(
                                          '-- Select PWMU Unit --',
                                          style: TextStyle(color: Colors.grey),
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      ..._pwmuUnits.map((p) {
                                        final val =
                                            p.id?.toString() ?? p.pwmuUnitId;
                                        return DropdownMenuItem<String>(
                                          value: val,
                                          child: Text(
                                            p.displayName,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }),
                                    ],
                                    onChanged: (val) => setState(
                                      () => _selectedPwmuUnitId = val,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                    const SizedBox(height: 20),

                    // ==========================================
                    // SECTION 3: RECEIPT DETAILS
                    // ==========================================
                    _buildSectionHeader(
                      Icons.receipt_long_outlined,
                      'RECEIPT DETAILS',
                    ),
                    const SizedBox(height: 10),

                    // Vehicle Number & Quality Status
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Vehicle Number
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Vehicle Number'),
                              if (!_isCustomVehicle)
                                DropdownButtonFormField<String>(
                                  value: _selectedVehicleNumber,
                                  isExpanded: true,
                                  decoration: _buildInputDecoration(
                                    hintText: 'Select Vehicle',
                                  ),
                                  items: [
                                    ...vehicles.map((v) {
                                      return DropdownMenuItem<String>(
                                        value: v.vehicleNumber,
                                        child: Text(
                                          '${v.vehicleNumber} (${v.vehicleType})',
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      );
                                    }),
                                    DropdownMenuItem<String>(
                                      value: '__custom__',
                                      child: Text(
                                        'Custom Vehicle Number',
                                        style: TextStyle(
                                          color: AppColors.primary,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ],
                                  onChanged: (v) {
                                    if (v == '__custom__') {
                                      setState(() => _isCustomVehicle = true);
                                    } else {
                                      setState(
                                        () => _selectedVehicleNumber = v,
                                      );
                                    }
                                  },
                                  validator: (val) =>
                                      val == null ? 'Select vehicle' : null,
                                )
                              else
                                Row(
                                  children: [
                                    Expanded(
                                      child: TextFormField(
                                        controller: _customVehicleController,
                                        textCapitalization:
                                            TextCapitalization.characters,
                                        decoration: _buildInputDecoration(
                                          hintText: 'Enter Vehicle Number',
                                        ),
                                        validator: (v) => v == null || v.isEmpty
                                            ? 'Enter vehicle'
                                            : null,
                                      ),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.close, size: 20),
                                      onPressed: () => setState(
                                        () => _isCustomVehicle = false,
                                      ),
                                    ),
                                  ],
                                ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Quality Status
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Quality Status'),
                              DropdownButtonFormField<String>(
                                value: _selectedQualityStatus,
                                isExpanded: true,
                                decoration: _buildInputDecoration(
                                  hintText: 'Select Quality Status',
                                ),
                                items: qualityStatuses.isNotEmpty
                                    ? qualityStatuses.map((q) {
                                        return DropdownMenuItem<String>(
                                          value: q.statusCode,
                                          child: Text(
                                            q.getName(lang),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        );
                                      }).toList()
                                    : const [
                                        DropdownMenuItem(
                                          value: 'properly_segregated',
                                          child: Text('Properly Segregated'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'mixed_with_plastic',
                                          child: Text('Mixed with Plastic'),
                                        ),
                                        DropdownMenuItem(
                                          value: 'partially_segregated',
                                          child: Text('Partially Segregated'),
                                        ),
                                      ],
                                onChanged: (v) =>
                                    setState(() => _selectedQualityStatus = v),
                                validator: (val) => val == null
                                    ? 'Select quality status'
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // weight_kg & Remarks
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // weight_kg
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('weight_kg'),
                              TextFormField(
                                controller: _weightController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: _buildInputDecoration(
                                  hintText: 'weight_ph',
                                  suffixText: 'kg',
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Enter weight';
                                  }
                                  if (double.tryParse(val.trim()) == null) {
                                    return 'Invalid weight';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),

                        // Remarks
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Remarks'),
                              TextFormField(
                                controller: _remarksController,
                                decoration: _buildInputDecoration(
                                  hintText: 'Enter notes or quality issues...',
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // ==========================================
                    // ACTION BUTTONS (Save Receipt / Cancel)
                    // ==========================================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        // Save Receipt (Green button)
                        ElevatedButton.icon(
                          onPressed: isSubmitting
                              ? null
                              : () => _onSave(config, lang),
                          icon: isSubmitting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(
                                  Icons.check_circle_outline,
                                  size: 16,
                                ),
                          label: Text(
                            isSubmitting
                                ? (isTamil
                                      ? 'சேமிக்கப்படுகிறது...'
                                      : 'Saving...')
                                : (isTamil
                                      ? strings.saveReceipt
                                      : 'Save Receipt'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF16A34A),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),

                        // Cancel (Red button)
                        ElevatedButton(
                          onPressed: () => Navigator.pop(context),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 12,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(
                            isTamil ? strings.cancel : 'Cancel',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader(IconData icon, String title) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final color = isDark ? AppColors.primaryLight : const Color(0xFF0D5C75);

    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : const Color(0xFF374151),
        ),
      ),
    );
  }

  InputDecoration _buildInputDecoration({
    required String hintText,
    String? suffixText,
    Color? fillColor,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final defaultBorderColor = isDark
        ? AppColors.darkCardBorder
        : const Color(0xFFD1D5DB);
    final focusedBorderColor = isDark
        ? AppColors.primaryLight
        : const Color(0xFF0D5C75);

    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: 12,
        color: isDark ? Colors.white38 : Colors.grey,
      ),
      suffixText: suffixText,
      suffixStyle: TextStyle(color: isDark ? Colors.white70 : null),
      filled: fillColor != null || isDark,
      fillColor: fillColor ?? (isDark ? const Color(0xFF151C18) : null),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: defaultBorderColor),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: defaultBorderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: focusedBorderColor, width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: Colors.red),
      ),
    );
  }
}
