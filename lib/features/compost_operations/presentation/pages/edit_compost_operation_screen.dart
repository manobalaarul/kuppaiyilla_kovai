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
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../data/models/compost_create_form_data_model.dart';
import '../../domain/entities/compost_create_form_data.dart';
import '../../domain/entities/compost_operation_entity.dart';
import '../../domain/usecases/compost_operations_usecases.dart';
import '../bloc/compost_operations_bloc.dart';

class EditCompostOperationScreen extends StatefulWidget {
  final CompostOperationEntity operation;
  final bool isReadOnly;

  const EditCompostOperationScreen({
    super.key,
    required this.operation,
    this.isReadOnly = false,
  });

  static Future<bool?> show(
    BuildContext context, {
    required CompostOperationEntity operation,
    bool isReadOnly = false,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<CompostOperationsBloc>()),
            BlocProvider.value(value: context.read<ConfigBloc>()),
          ],
          child: EditCompostOperationScreen(
            operation: operation,
            isReadOnly: isReadOnly,
          ),
        ),
      ),
    );
  }

  @override
  State<EditCompostOperationScreen> createState() =>
      _EditCompostOperationScreenState();
}

class _EditCompostOperationScreenState
    extends State<EditCompostOperationScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  // Waste Received Controllers
  late TextEditingController _wetWasteController;
  late TextEditingController _dryWasteController;
  late TextEditingController _plasticWasteController;
  late TextEditingController _sanitaryWasteController;
  late TextEditingController _electronicWasteController;
  late TextEditingController _remarksController;

  // Allocated Weight Controllers for Processing Units
  late TextEditingController _mccWeightController;
  late TextEditingController _vermicompostWeightController;
  late TextEditingController _segregationWeightController;
  late TextEditingController _plasticWeightController;
  late TextEditingController _otherWeightController;

  // Processing Units options & selections
  List<ProcessingUnitOption> _mccUnits = [];
  List<ProcessingUnitOption> _pwmuUnits = [];
  List<ProcessingUnitOption> _segregationUnits = [];
  List<ProcessingUnitOption> _vermicompostUnits = [];
  List<ProcessingUnitOption> _otherUnits = [];
  bool _isLoadingFormData = false;

  dynamic _selectedMccUnitId;
  dynamic _selectedSegregationUnitId;
  dynamic _selectedVermicompostUnitId;
  dynamic _selectedPlasticUnitId;
  dynamic _selectedOtherUnitId;

  // Allocation & Calculation Rules fetched from API
  List<WasteProcessingRule> _wasteProcessingRules =
      CompostCreateFormDataModel.defaultRules;
  List<OperationalStatus> _operationalStatuses = [];

  // Calculation State
  double _calculatedBalanceWeight = 0.0;
  double _totalReceivedWaste = 0.0;
  double _totalAllocatedWaste = 0.0;

  // Rule 1: Wet Waste Allocation
  double _rule1WetReceived = 0.0;
  double _rule1WetAllocated = 0.0;
  double _rule1Balance = 0.0;
  bool _rule1Exceeded = false;

  // Rule 2: Dry & Plastic Waste Allocation
  double _rule2DryPlasticReceived = 0.0;
  double _rule2DryPlasticAllocated = 0.0;
  double _rule2Balance = 0.0;
  bool _rule2Exceeded = false;

  // Rule 3: Sanitary & Electronic Waste Allocation
  double _rule3SanitaryElecReceived = 0.0;
  double _rule3SanitaryElecAllocated = 0.0;
  double _rule3Balance = 0.0;
  bool _rule3Exceeded = false;

  // Status, Processing Flow & Photos
  String _status = 'open';
  String _processingMode = '41_days'; // 'direct' or '41_days'
  int _selectedPitNumber = 1; // Static Pit 1 or Pit 2
  late DateTime _compostStartDate;
  final List<File> _newPhotos = [];
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    final op = widget.operation;

    _wetWasteController = TextEditingController(text: op.wetWasteReceived);
    _dryWasteController = TextEditingController(text: op.dryWasteReceived);
    _plasticWasteController = TextEditingController(
      text: op.plasticWasteReceived,
    );
    _sanitaryWasteController = TextEditingController(
      text: op.sanitaryWasteReceived,
    );
    _electronicWasteController = TextEditingController(
      text: op.electronicWasteReceived,
    );
    _remarksController = TextEditingController(text: op.remarks ?? '');

    // Initialize allocated unit weights from record or previous allocations
    _mccWeightController = TextEditingController(
      text:
          op.mccWeight ??
          (op.mccUnitId != null && op.wetWasteReceived != '0.00'
              ? op.wetWasteReceived
              : ''),
    );
    _vermicompostWeightController = TextEditingController(
      text: op.vermicompostWeight ?? '',
    );
    _segregationWeightController = TextEditingController(
      text:
          op.segregationWeight ??
          (op.segregationUnitId != null && op.dryWasteReceived != '0.00'
              ? op.dryWasteReceived
              : ''),
    );
    _plasticWeightController = TextEditingController(
      text:
          op.plasticWeight ??
          (op.plasticUnitId != null && op.plasticWasteReceived != '0.00'
              ? op.plasticWasteReceived
              : ''),
    );
    _otherWeightController = TextEditingController(text: op.otherWeight ?? '');

    dynamic sanitizeId(dynamic id) {
      if (id == null) return null;
      final str = id.toString().trim();
      if (str.isEmpty || str.toLowerCase() == 'null' || str == '0') return null;
      return id;
    }

    final rawStatus = op.status.trim().toLowerCase();
    if (rawStatus == 'close' || rawStatus == 'closed' || rawStatus == 'c') {
      _status = 'close';
    } else {
      _status = 'open';
    }
    _selectedMccUnitId = sanitizeId(op.mccUnitId);
    _selectedSegregationUnitId = sanitizeId(op.segregationUnitId);
    _selectedVermicompostUnitId = sanitizeId(op.vermicompostUnitId);
    _selectedPlasticUnitId = sanitizeId(op.plasticUnitId);
    _selectedOtherUnitId = sanitizeId(op.otherUnitId);

    _compostStartDate = DateTime.tryParse(op.operationDate) ?? DateTime.now();
    final hasDownstream = _selectedMccUnitId != null ||
        _selectedSegregationUnitId != null ||
        _selectedVermicompostUnitId != null ||
        _selectedPlasticUnitId != null ||
        _selectedOtherUnitId != null;
    _processingMode = hasDownstream ? 'direct' : '41_days';

    _calculateRulesAndBalances();

    // Attach listeners to all waste and unit weight controllers
    _wetWasteController.addListener(_calculateRulesAndBalances);
    _dryWasteController.addListener(_calculateRulesAndBalances);
    _plasticWasteController.addListener(_calculateRulesAndBalances);
    _sanitaryWasteController.addListener(_calculateRulesAndBalances);
    _electronicWasteController.addListener(_calculateRulesAndBalances);

    _mccWeightController.addListener(_calculateRulesAndBalances);
    _vermicompostWeightController.addListener(_calculateRulesAndBalances);
    _segregationWeightController.addListener(_calculateRulesAndBalances);
    _plasticWeightController.addListener(_calculateRulesAndBalances);
    _otherWeightController.addListener(_calculateRulesAndBalances);

    _loadFormDataAndUnits();
  }

  @override
  void dispose() {
    _wetWasteController.dispose();
    _dryWasteController.dispose();
    _plasticWasteController.dispose();
    _sanitaryWasteController.dispose();
    _electronicWasteController.dispose();
    _remarksController.dispose();

    _mccWeightController.dispose();
    _vermicompostWeightController.dispose();
    _segregationWeightController.dispose();
    _plasticWeightController.dispose();
    _otherWeightController.dispose();
    super.dispose();
  }

  /// Calculates dynamic allocation balances for each rule and overall total.
  void _calculateRulesAndBalances() {
    final wet = double.tryParse(_wetWasteController.text.trim()) ?? 0.0;
    final dry = double.tryParse(_dryWasteController.text.trim()) ?? 0.0;
    final plastic = double.tryParse(_plasticWasteController.text.trim()) ?? 0.0;
    final sanitary =
        double.tryParse(_sanitaryWasteController.text.trim()) ?? 0.0;
    final electronic =
        double.tryParse(_electronicWasteController.text.trim()) ?? 0.0;

    final mccW = _selectedMccUnitId != null
        ? (double.tryParse(_mccWeightController.text.trim()) ?? 0.0)
        : 0.0;
    final vermiW = _selectedVermicompostUnitId != null
        ? (double.tryParse(_vermicompostWeightController.text.trim()) ?? 0.0)
        : 0.0;
    final segW = _selectedSegregationUnitId != null
        ? (double.tryParse(_segregationWeightController.text.trim()) ?? 0.0)
        : 0.0;
    final plasticW = _selectedPlasticUnitId != null
        ? (double.tryParse(_plasticWeightController.text.trim()) ?? 0.0)
        : 0.0;
    final otherW = _selectedOtherUnitId != null
        ? (double.tryParse(_otherWeightController.text.trim()) ?? 0.0)
        : 0.0;

    // Rule 1: Wet Waste Allocation -> Wet Waste must be allocated to MCC or Vermicompost Unit
    _rule1WetReceived = wet;
    _rule1WetAllocated = mccW + vermiW;
    _rule1Balance = _rule1WetReceived - _rule1WetAllocated;
    _rule1Exceeded = _rule1WetAllocated > (_rule1WetReceived + 0.0001);

    // Rule 2: Dry & Plastic Waste Allocation -> Dry & Plastic must be allocated to Segregation Shed or PWMU
    _rule2DryPlasticReceived = dry + plastic;
    _rule2DryPlasticAllocated = segW + plasticW;
    _rule2Balance = _rule2DryPlasticReceived - _rule2DryPlasticAllocated;
    _rule2Exceeded =
        _rule2DryPlasticAllocated > (_rule2DryPlasticReceived + 0.0001);

    // Rule 3: Sanitary & Electronic Waste Allocation -> Sanitary & Electronic must be allocated to Other Unit
    _rule3SanitaryElecReceived = sanitary + electronic;
    _rule3SanitaryElecAllocated = otherW;
    _rule3Balance = _rule3SanitaryElecReceived - _rule3SanitaryElecAllocated;
    _rule3Exceeded =
        _rule3SanitaryElecAllocated > (_rule3SanitaryElecReceived + 0.0001);

    _totalReceivedWaste = wet + dry + plastic + sanitary + electronic;
    _totalAllocatedWaste = mccW + vermiW + segW + plasticW + otherW;

    final totalBaseline = widget.operation.totalWeightAsDouble > 0
        ? widget.operation.totalWeightAsDouble
        : _totalReceivedWaste;

    final bal = totalBaseline - _totalAllocatedWaste;
    _calculatedBalanceWeight = bal;

    if (mounted) {
      setState(() {});
    }
  }

  /// Fetches create endpoint formData containing dynamic calculation rules, operational statuses and units.
  Future<void> _loadFormDataAndUnits() async {
    setState(() => _isLoadingFormData = true);
    try {
      final createUseCase = di.sl<GetCompostCreateFormDataUseCase>();
      final result = await createUseCase();

      if (result is Success<CompostCreateFormData>) {
        final data = result.data;
        if (data.wasteProcessingRules.isNotEmpty) {
          _wasteProcessingRules = data.wasteProcessingRules;
        }
        if (data.operationalStatuses.isNotEmpty) {
          _operationalStatuses = data.operationalStatuses;
        }

        if (data.mccUnits.isNotEmpty) _mccUnits = data.mccUnits;
        if (data.pwmuUnits.isNotEmpty) _pwmuUnits = data.pwmuUnits;
        if (data.segregationUnits.isNotEmpty) {
          _segregationUnits = data.segregationUnits;
        }
        if (data.vermicompostUnits.isNotEmpty) {
          _vermicompostUnits = data.vermicompostUnits;
        }
        if (data.otherUnits.isNotEmpty) _otherUnits = data.otherUnits;
      }
    } catch (_) {}

    // Also fetch district-specific units to ensure all relevant units are available
    try {
      final districtUseCase = di.sl<GetProcessingUnitsByDistrictUseCase>();
      final distUnits = await districtUseCase(widget.operation.districtCode);

      List<ProcessingUnitOption> merge(
        List<ProcessingUnitOption> a,
        List<ProcessingUnitOption> b,
      ) {
        final map = <String, ProcessingUnitOption>{};
        for (final u in a) {
          final k = u.id.toString();
          if (k.isNotEmpty) map[k] = u;
        }
        for (final u in b) {
          final k = u.id.toString();
          if (k.isNotEmpty) map[k] = u;
        }
        return map.values.toList();
      }

      _mccUnits = merge(_mccUnits, distUnits.mccUnits);
      _pwmuUnits = merge(_pwmuUnits, distUnits.pwmuUnits);
      _segregationUnits = merge(_segregationUnits, distUnits.segregationUnits);
      _vermicompostUnits = merge(
        _vermicompostUnits,
        distUnits.vermicompostUnits,
      );
      _otherUnits = merge(_otherUnits, distUnits.otherUnits);
    } catch (_) {}

    if (mounted) {
      setState(() => _isLoadingFormData = false);
      _calculateRulesAndBalances();
    }
  }

  Future<void> _pickPhoto([ImageSource? _]) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Compost Operation Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        _newPhotos.add(photo);
      });
    }
  }

  Future<void> _saveChanges() async {
    if (!_formKey.currentState!.validate()) return;

    final isPitMode = _processingMode == '41_days';

    if (!isPitMode) {
      // Validate Rule 1: Wet Waste Allocation
      if (_rule1Exceeded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Rule 1 Violation: Allocated Wet Waste (${_rule1WetAllocated.toStringAsFixed(2)} kg) cannot exceed Received Wet Waste (${_rule1WetReceived.toStringAsFixed(2)} kg).',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // Validate Rule 2: Dry & Plastic Waste Allocation
      if (_rule2Exceeded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Rule 2 Violation: Allocated Dry & Plastic Waste (${_rule2DryPlasticAllocated.toStringAsFixed(2)} kg) cannot exceed Received Dry & Plastic Waste (${_rule2DryPlasticReceived.toStringAsFixed(2)} kg).',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }

      // Validate Rule 3: Sanitary & Electronic Waste Allocation
      if (_rule3Exceeded) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Rule 3 Violation: Allocated Other Waste (${_rule3SanitaryElecAllocated.toStringAsFixed(2)} kg) cannot exceed Received Sanitary & Electronic Waste (${_rule3SanitaryElecReceived.toStringAsFixed(2)} kg).',
            ),
            backgroundColor: AppColors.error,
          ),
        );
        return;
      }
    }

    double parseWeight(TextEditingController ctrl) {
      final t = ctrl.text.trim();
      if (t.isEmpty) return 0.0;
      return double.tryParse(t) ?? 0.0;
    }

    final mccW = _selectedMccUnitId != null
        ? parseWeight(_mccWeightController)
        : 0.0;
    final vermiW = _selectedVermicompostUnitId != null
        ? parseWeight(_vermicompostWeightController)
        : 0.0;
    final segW = _selectedSegregationUnitId != null
        ? parseWeight(_segregationWeightController)
        : 0.0;
    final plasticW = _selectedPlasticUnitId != null
        ? parseWeight(_plasticWeightController)
        : 0.0;
    final otherW = _selectedOtherUnitId != null
        ? parseWeight(_otherWeightController)
        : 0.0;

    if (mccW < 0 || vermiW < 0 || segW < 0 || plasticW < 0 || otherW < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Allocated weights cannot be negative.'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSaving = true);

    final wet = double.tryParse(_wetWasteController.text.trim()) ?? 0.0;
    final dry = double.tryParse(_dryWasteController.text.trim()) ?? 0.0;
    final plastic = double.tryParse(_plasticWasteController.text.trim()) ?? 0.0;
    final sanitary =
        double.tryParse(_sanitaryWasteController.text.trim()) ?? 0.0;
    final electronic =
        double.tryParse(_electronicWasteController.text.trim()) ?? 0.0;
    final totalBaseline = widget.operation.totalWeightAsDouble > 0
        ? widget.operation.totalWeightAsDouble
        : _totalReceivedWaste;
    final operationalStatusId =
        (_status == 'close' || _status == 'closed' || _status == 'c') ? 2 : 1;

    final useCase = di.sl<UpdateCompostOperationUseCase>();
    final result = await useCase(
      id: widget.operation.id,
      districtCode: widget.operation.districtCode,
      blockCode: widget.operation.blockCode,
      panchayatCode: widget.operation.panchayatCode,
      compostUnitId: widget.operation.compostUnitId,
      wetWaste: isPitMode ? (wet > 0 ? wet : totalBaseline) : wet,
      dryWaste: isPitMode ? 0.0 : dry,
      plasticWaste: isPitMode ? 0.0 : plastic,
      sanitaryWaste: isPitMode ? 0.0 : sanitary,
      electronicWaste: isPitMode ? 0.0 : electronic,
      totalWeightKg: totalBaseline,
      existingPhotos: widget.operation.photos.isNotEmpty ? 1 : 0,
      mccUnitId: isPitMode ? null : _selectedMccUnitId,
      segregationUnitId: isPitMode ? null : _selectedSegregationUnitId,
      vermicompostUnitId: isPitMode ? null : _selectedVermicompostUnitId,
      plasticUnitId: isPitMode ? null : _selectedPlasticUnitId,
      otherUnitId: isPitMode ? null : _selectedOtherUnitId,
      mccWeight: (!isPitMode && _selectedMccUnitId != null) ? mccW : 0.0,
      segregationWeight:
          (!isPitMode && _selectedSegregationUnitId != null) ? segW : 0.0,
      vermicompostWeight:
          (!isPitMode && _selectedVermicompostUnitId != null) ? vermiW : 0.0,
      plasticWeight:
          (!isPitMode && _selectedPlasticUnitId != null) ? plasticW : 0.0,
      otherWeight: (!isPitMode && _selectedOtherUnitId != null) ? otherW : 0.0,
      balanceWeight: isPitMode
          ? (operationalStatusId == 2 ? 0.0 : totalBaseline)
          : (_calculatedBalanceWeight < 0 ? 0.0 : _calculatedBalanceWeight),
      processingMode: _processingMode,
      pitNumber: isPitMode ? _selectedPitNumber : null,
      compostStartDate: isPitMode
          ? DateFormat('yyyy-MM-dd').format(_compostStartDate)
          : null,
      operationalStatusId: operationalStatusId,
      remarks: _remarksController.text.trim(),
      status: _status,
      photos: _newPhotos,
    );

    if (!mounted) return;
    setState(() => _isSaving = false);

    if (result is Success<Map<String, dynamic>>) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Compost Operation updated successfully!'),
          backgroundColor: AppColors.completed,
        ),
      );
      context.read<CompostOperationsBloc>().add(
        const LoadCompostOperationsRequested(refresh: true),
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
    final op = widget.operation;
    final readOnly =
        widget.isReadOnly ||
        op.isConfirmed ||
        op.isOperationalStatusClosed ||
        !op.canEdit;

    // Operational Status from config / create API
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    final List<ConfigStatusItem> fallbackOperationStatuses = const [
      ConfigStatusItem(key: 'open', value: 'Open'),
      ConfigStatusItem(key: 'close', value: 'Close'),
    ];

    final operationStatuses =
        (config != null && config.operationStatus.isNotEmpty)
        ? config.operationStatus
        : (_operationalStatuses.isNotEmpty
              ? _operationalStatuses
                    .map(
                      (s) => ConfigStatusItem(
                        key: s.statusCode,
                        value: s.statusName,
                      ),
                    )
                    .toList()
              : fallbackOperationStatuses);

    // Ensure currently selected operational status key is present in dropdown
    final currentStatusKey =
        operationStatuses.any(
          (s) => s.key.toLowerCase() == _status.toLowerCase(),
        )
        ? operationStatuses
              .firstWhere((s) => s.key.toLowerCase() == _status.toLowerCase())
              .key
        : (operationStatuses.isNotEmpty
              ? operationStatuses.first.key
              : _status);

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              readOnly
                  ? (isTamil
                        ? 'உர அலகு விவரங்கள்'
                        : 'Compost Operation Details')
                  : (isTamil
                        ? 'உர அலகு செயல்பாட்டைத் திருத்து'
                        : 'Edit Compost Unit Operation'),
              style: const TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              isTamil
                  ? 'பதிவு எண்: #${op.id}'
                  : 'Update Compost Operation Record #${op.id}',
              style: const TextStyle(fontSize: 11, color: Colors.white70),
            ),
          ],
        ),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Record Details Card
              _buildSectionCard(
                title: isTamil ? 'பதிவு விவரங்கள்' : 'Record Details',
                icon: Icons.lock_outline_rounded,
                isDark: isDark,
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildReadOnlyField(
                            label: isTamil ? 'மாவட்டம்' : 'District',
                            value: op.getDistrictName(lang),
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildReadOnlyField(
                            label: isTamil ? 'வட்டாரம்' : 'Block',
                            value: op.getBlockName(lang),
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildReadOnlyField(
                            label: isTamil ? 'ஊராட்சி' : 'Panchayat',
                            value: op.getPanchayatName(lang),
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildReadOnlyField(
                            label: isTamil ? 'உர அலகு' : 'Compost Unit',
                            value: op.compostUnitName,
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildBadgeField(
                            label: isTamil
                                ? 'மொத்த எடை (Total Weight)'
                                : 'Total Weight',
                            value:
                                '${widget.operation.totalWeightAsDouble > 0 ? widget.operation.totalWeightAsDouble.toStringAsFixed(2) : _totalReceivedWaste.toStringAsFixed(2)} kg',
                            badgeColor: AppColors.primary,
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildBadgeField(
                            label: isTamil
                                ? 'மீதமுள்ள எடை (Balance Weight)'
                                : 'Balance Weight',
                            value:
                                '${_calculatedBalanceWeight.toStringAsFixed(2)} kg',
                            badgeColor: _calculatedBalanceWeight < -0.0001
                                ? AppColors.error
                                : (_calculatedBalanceWeight == 0
                                      ? AppColors.completed
                                      : AppColors.accent),
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String>(
                      value: currentStatusKey,
                      isExpanded: true,
                      decoration: InputDecoration(
                        labelText: isTamil
                            ? 'செயல்பாட்டு நிலை *'
                            : 'Operation Status *',
                        filled: true,
                        fillColor: readOnly
                            ? (isDark
                                ? const Color(0xFF111827)
                                : const Color(0xFFE5E7EB))
                            : (isDark ? const Color(0xFF1E293B) : Colors.white),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                      ),
                      items: operationStatuses
                          .map(
                            (s) => DropdownMenuItem<String>(
                              value: s.key,
                              child: Text(s.value),
                            ),
                          )
                          .toList(),
                      onChanged: readOnly
                          ? null
                          : (val) {
                              if (val != null) {
                                setState(() => _status = val);
                              }
                            },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. Compost Processing Flow (Direct Dispatch or 41-Day Pit)
              _buildCompostProcessingFlowCard(readOnly, isDark, isTamil),
              const SizedBox(height: 18),

              if (_processingMode == 'direct') ...[
                // Waste Received (kg) Card
                _buildSectionCard(
                title: isTamil
                    ? 'பெறப்பட்ட கழிவு (Waste Received)'
                    : 'Waste Received (kg)',
                icon: Icons.delete_outline_rounded,
                isDark: isDark,
                trailing: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 3,
                  ),
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    'Total: ${_totalReceivedWaste.toStringAsFixed(2)} kg',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _buildNumberInputField(
                            label: isTamil ? 'ஈரக் கழிவு *' : 'Wet Waste *',
                            controller: _wetWasteController,
                            readOnly: readOnly,
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildNumberInputField(
                            label: isTamil ? 'உலர் கழிவு *' : 'Dry Waste *',
                            controller: _dryWasteController,
                            readOnly: readOnly,
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildNumberInputField(
                            label: isTamil
                                ? 'பிளாஸ்டிக் கழிவு *'
                                : 'Plastic Waste *',
                            controller: _plasticWasteController,
                            readOnly: readOnly,
                            isDark: isDark,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildNumberInputField(
                            label: isTamil
                                ? 'சுகாதார கழிவு *'
                                : 'Sanitary Waste *',
                            controller: _sanitaryWasteController,
                            readOnly: readOnly,
                            isDark: isDark,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: _buildNumberInputField(
                            label: isTamil
                                ? 'மின்னணு கழிவு *'
                                : 'Electronic Waste *',
                            controller: _electronicWasteController,
                            readOnly: readOnly,
                            isDark: isDark,
                          ),
                        ),
                        const Expanded(child: SizedBox()),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 3. Processing Units Card
              _buildProcessingUnitsCard(readOnly, isDark, isTamil),
              const SizedBox(height: 18),
              ],

              // 5. Photos & Remarks Card
              _buildPhotosAndRemarksCard(
                readOnly: readOnly,
                isDark: isDark,
                isTamil: isTamil,
                operationStatuses: operationStatuses,
                currentStatusKey: currentStatusKey,
              ),
              const SizedBox(height: 24),

              // Action Buttons
              if (!readOnly)
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: isDark
                            ? Colors.white70
                            : Colors.grey[700],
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
                      onPressed: _isSaving ? null : _saveChanges,
                      icon: _isSaving
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.check_circle_outline, size: 18),
                      label: Text(
                        _isSaving
                            ? (isTamil ? 'சேமிக்கிறது...' : 'Saving...')
                            : (isTamil
                                  ? 'பதிவை புதுப்பிக்க'
                                  : 'Update Operation Record'),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCompostProcessingFlowCard(
    bool readOnly,
    bool isDark,
    bool isTamil,
  ) {
    final totalBaseline = widget.operation.totalWeightAsDouble > 0
        ? widget.operation.totalWeightAsDouble
        : _totalReceivedWaste;
    final readyDate = _compostStartDate.add(const Duration(days: 41));
    final isOpen = _status.toLowerCase() == 'open';

    Widget buildStaticPitCard(int pitNum) {
      final isSelected = _selectedPitNumber == pitNum;
      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: readOnly
              ? null
              : () => setState(() => _selectedPitNumber = pitNum),
          child: Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isSelected
                  ? const Color(0xFFECFDF5)
                  : (isDark ? const Color(0xFF1E293B) : Colors.white),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? const Color(0xFF16A34A)
                    : (isDark
                        ? AppColors.darkCardBorder
                        : const Color(0xFFD1D5DB)),
                width: isSelected ? 1.5 : 1.0,
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      'Pit $pitNum',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 13,
                        color: isDark && !isSelected
                            ? Colors.white
                            : const Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFDBEAFE),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        'Ready to Fill',
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1D4ED8),
                        ),
                      ),
                    ),
                    const Spacer(),
                    if (isSelected)
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF16A34A),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: const Text(
                          'Selected',
                          style: TextStyle(
                            fontSize: 9,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                Text(
                  '41-Day Compost Pit $pitNum',
                  style: TextStyle(
                    fontSize: 11,
                    color: isDark && !isSelected
                        ? Colors.white60
                        : const Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return _buildSectionCard(
      title: isTamil
          ? 'உர செயலாக்க முறை (நேரடி அல்லது 41-நாள் குழி)'
          : 'Compost Processing Flow (Direct Dispatch or 41-Day Pit)',
      icon: Icons.hourglass_bottom_rounded,
      isDark: isDark,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          'Pit / Balance: ${totalBaseline.toStringAsFixed(2)} kg',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DropdownButtonFormField<String>(
            value: _processingMode,
            isExpanded: true,
            decoration: InputDecoration(
              labelText: isTamil ? 'செயலாக்க வகை *' : 'Processing Type *',
              filled: true,
              fillColor: readOnly
                  ? (isDark
                      ? const Color(0xFF111827)
                      : const Color(0xFFE5E7EB))
                  : (isDark ? const Color(0xFF1E293B) : Colors.white),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 12,
              ),
            ),
            items: const [
              DropdownMenuItem(
                value: '41_days',
                child: Text(
                  'Compost Pit Process (Fill Pit & Cure 41 Days)',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              DropdownMenuItem(
                value: 'direct',
                child: Text(
                  'Direct Move to Downstream Units & Close',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
            onChanged: readOnly
                ? null
                : (val) {
                    if (val != null) setState(() => _processingMode = val);
                  },
          ),
          if (_processingMode == '41_days') ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<int>(
                    value: _selectedPitNumber,
                    isExpanded: true,
                    decoration: InputDecoration(
                      labelText: isTamil ? 'குழி தேர்வு *' : 'Select Pit *',
                      filled: true,
                      fillColor: readOnly
                          ? (isDark
                              ? const Color(0xFF111827)
                              : const Color(0xFFE5E7EB))
                          : (isDark ? const Color(0xFF1E293B) : Colors.white),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 12,
                      ),
                    ),
                    items: const [
                      DropdownMenuItem(value: 1, child: Text('Pit 1')),
                      DropdownMenuItem(value: 2, child: Text('Pit 2')),
                    ],
                    onChanged: readOnly
                        ? null
                        : (val) {
                            if (val != null) {
                              setState(() => _selectedPitNumber = val);
                            }
                          },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: InkWell(
                    onTap: readOnly
                        ? null
                        : () async {
                            final picked = await showDatePicker(
                              context: context,
                              initialDate: _compostStartDate,
                              firstDate: DateTime(2020),
                              lastDate: DateTime.now().add(
                                const Duration(days: 30),
                              ),
                            );
                            if (picked != null) {
                              setState(() => _compostStartDate = picked);
                            }
                          },
                    child: InputDecorator(
                      decoration: InputDecoration(
                        labelText: isTamil
                            ? 'தொடக்க தேதி *'
                            : 'Pit Start Date *',
                        filled: true,
                        fillColor: readOnly
                            ? (isDark
                                ? const Color(0xFF111827)
                                : const Color(0xFFE5E7EB))
                            : (isDark ? const Color(0xFF1E293B) : Colors.white),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 12,
                        ),
                        suffixIcon: const Icon(
                          Icons.calendar_today_outlined,
                          size: 16,
                        ),
                      ),
                      child: Text(
                        DateFormat('dd-MM-yyyy').format(_compostStartDate),
                        style: const TextStyle(fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _buildReadOnlyField(
                    label: isTamil
                        ? '41-நாள் தயார் தேதி'
                        : '41-Day Ready Date',
                    value:
                        'Day 1 / 41  •  Ready: ${DateFormat('dd-MM-yyyy').format(readyDate)}',
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _buildBadgeField(
                    label: isTamil
                        ? 'குழி இருப்பு (kg)'
                        : 'Balance / Pit Stock (kg)',
                    value: '${totalBaseline.toStringAsFixed(2)} kg',
                    badgeColor: const Color(0xFF2563EB),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                buildStaticPitCard(1),
                const SizedBox(width: 10),
                buildStaticPitCard(2),
              ],
            ),
            if (isOpen && !readOnly) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF9C3),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFFDE047)),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.info_outline,
                      size: 16,
                      color: Color(0xFF854D0E),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Operation Status is Open. Set Status to Close to send ${totalBaseline.toStringAsFixed(2)} kg into Pit $_selectedPitNumber.',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Color(0xFF854D0E),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton(
                      onPressed: () => setState(() => _status = 'close'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      child: const Text(
                        'Close Now',
                        style: TextStyle(fontSize: 11),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  /// Builds the Active Allocation & Validation Rules Card matching web portal specifications.
  Widget _buildAllocationRulesCard(bool isDark, bool isTamil) {
    return _buildSectionCard(
      title: isTamil
          ? 'கழிவு ஒதுக்கீடு & கணக்கீட்டு விதிகள்'
          : 'Active Allocation & Validation Rules',
      icon: Icons.alt_route_rounded,
      isDark: isDark,
      trailing: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(6),
        ),
        child: Text(
          '${_wasteProcessingRules.length} Rules',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isTamil
                ? 'உர அலகில் பெறப்பட்ட கழிவுகளை செயலாக்க அலகுகளுக்கு பகிர்ந்தளிக்கும் விதிகள் மற்றும் கணக்கீடுகள்:'
                : 'Rules governing waste movement from Compost Units to MCC, Vermicompost, Shed, Plastic, and Other units.',
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white60 : const Color(0xFF6B7280),
            ),
          ),
          const SizedBox(height: 14),

          // Rule 1: Wet Waste Allocation
          _buildRuleStatusTile(
            ruleNumber: 1,
            ruleName: isTamil ? 'ஈரக் கழிவு ஒதுக்கீடு' : 'Wet Waste Allocation',
            description: isTamil
                ? 'ஈரக் கழிவு MCC அலகு அல்லது மண்புழு உரம் அலகுக்கு மட்டுமே ஒதுக்கப்பட வேண்டும்.'
                : 'Wet waste must be allocated to MCC Unit or Vermicompost Unit.',
            wasteBadges: ['Wet Waste'],
            unitBadges: ['MCC Unit', 'Vermicompost Unit'],
            receivedWeight: _rule1WetReceived,
            allocatedWeight: _rule1WetAllocated,
            balanceWeight: _rule1Balance,
            isExceeded: _rule1Exceeded,
            isDark: isDark,
            isTamil: isTamil,
          ),
          const SizedBox(height: 12),

          // Rule 2: Dry & Plastic Waste Allocation
          _buildRuleStatusTile(
            ruleNumber: 2,
            ruleName: isTamil
                ? 'உலர் & பிளாஸ்டிக் கழிவு ஒதுக்கீடு'
                : 'Dry & Plastic Waste Allocation',
            description: isTamil
                ? 'உலர் மற்றும் பிளாஸ்டிக் கழிவுகள் பிரித்தல் கொட்டகை அல்லது பிளாஸ்டிக் அலகுக்கு (PWMU) ஒதுக்கப்பட வேண்டும்.'
                : 'Dry and plastic waste must be allocated to Segregation Shed or Plastic Unit (PWMU).',
            wasteBadges: ['Dry Waste', 'Plastic Waste'],
            unitBadges: ['Segregation Shed Unit', 'Plastic Unit (PWMU)'],
            receivedWeight: _rule2DryPlasticReceived,
            allocatedWeight: _rule2DryPlasticAllocated,
            balanceWeight: _rule2Balance,
            isExceeded: _rule2Exceeded,
            isDark: isDark,
            isTamil: isTamil,
          ),
          const SizedBox(height: 12),

          // Rule 3: Sanitary & Electronic Waste Allocation
          _buildRuleStatusTile(
            ruleNumber: 3,
            ruleName: isTamil
                ? 'சுகாதார & மின்னணு கழிவு ஒதுக்கீடு'
                : 'Sanitary & Electronic Waste Allocation',
            description: isTamil
                ? 'சுகாதார மற்றும் மின்னணு கழிவுகள் பிற அலகுக்கு (Other Unit) ஒதுக்கப்பட வேண்டும்.'
                : 'Sanitary and electronic waste must be allocated to Other Unit.',
            wasteBadges: ['Sanitary Waste', 'Electronic Waste'],
            unitBadges: ['Other Unit'],
            receivedWeight: _rule3SanitaryElecReceived,
            allocatedWeight: _rule3SanitaryElecAllocated,
            balanceWeight: _rule3Balance,
            isExceeded: _rule3Exceeded,
            isDark: isDark,
            isTamil: isTamil,
          ),
        ],
      ),
    );
  }

  Widget _buildRuleStatusTile({
    required int ruleNumber,
    required String ruleName,
    required String description,
    required List<String> wasteBadges,
    required List<String> unitBadges,
    required double receivedWeight,
    required double allocatedWeight,
    required double balanceWeight,
    required bool isExceeded,
    required bool isDark,
    required bool isTamil,
  }) {
    Color statusColor;
    String statusText;
    IconData statusIcon;

    if (isExceeded) {
      statusColor = AppColors.error;
      statusText = isTamil
          ? 'வரம்பை மீறியது (${(allocatedWeight - receivedWeight).toStringAsFixed(2)} kg)'
          : 'Exceeded by ${(allocatedWeight - receivedWeight).toStringAsFixed(2)} kg';
      statusIcon = Icons.warning_rounded;
    } else if (receivedWeight > 0 && balanceWeight == 0) {
      statusColor = AppColors.completed;
      statusText = isTamil ? 'முழுமையாக ஒதுக்கப்பட்டது' : 'Fully Allocated';
      statusIcon = Icons.check_circle_rounded;
    } else if (receivedWeight > 0 && allocatedWeight > 0) {
      statusColor = const Color(0xFFD97706);
      statusText = isTamil
          ? 'மீதி: ${balanceWeight.toStringAsFixed(2)} kg'
          : 'Pending: ${balanceWeight.toStringAsFixed(2)} kg';
      statusIcon = Icons.timelapse_rounded;
    } else if (receivedWeight > 0) {
      statusColor = AppColors.accent;
      statusText = isTamil
          ? 'ஒதுக்கப்படவில்லை (${balanceWeight.toStringAsFixed(2)} kg)'
          : 'Unallocated (${balanceWeight.toStringAsFixed(2)} kg)';
      statusIcon = Icons.info_outline;
    } else {
      statusColor = Colors.grey;
      statusText = isTamil ? 'கழிவு இல்லை' : 'No Waste';
      statusIcon = Icons.remove_circle_outline;
    }

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF9FAFB),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isExceeded
              ? AppColors.error.withValues(alpha: 0.6)
              : (isDark ? const Color(0xFF334155) : const Color(0xFFE5E7EB)),
          width: isExceeded ? 1.5 : 1.0,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 12,
                backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                child: Text(
                  '$ruleNumber',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  ruleName,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white : const Color(0xFF1F2937),
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: statusColor.withValues(alpha: 0.3)),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(statusIcon, size: 12, color: statusColor),
                    const SizedBox(width: 4),
                    Text(
                      statusText,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: statusColor,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            description,
            style: TextStyle(
              fontSize: 11.5,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),

          // Badges: Waste Types -> Allocated Processing Units
          Wrap(
            spacing: 6,
            runSpacing: 4,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              ...wasteBadges.map(_buildWasteBadge),
              const Icon(
                Icons.arrow_forward_rounded,
                size: 14,
                color: Colors.grey,
              ),
              ...unitBadges.map(_buildUnitBadge),
            ],
          ),
          const SizedBox(height: 10),

          // Live Calculation Values Row
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isDark ? Colors.black26 : Colors.white,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(
                color: isDark ? Colors.white10 : Colors.grey[200]!,
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                _buildCalcItem(
                  label: isTamil ? 'பெறப்பட்டது' : 'Received',
                  value: '${receivedWeight.toStringAsFixed(2)} kg',
                  isDark: isDark,
                ),
                const Text(
                  '|',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                _buildCalcItem(
                  label: isTamil ? 'ஒதுக்கப்பட்டது' : 'Allocated',
                  value: '${allocatedWeight.toStringAsFixed(2)} kg',
                  isDark: isDark,
                  color: isExceeded ? AppColors.error : AppColors.primary,
                ),
                const Text(
                  '|',
                  style: TextStyle(color: Colors.grey, fontSize: 12),
                ),
                _buildCalcItem(
                  label: isTamil ? 'மீதம்' : 'Balance',
                  value: '${balanceWeight.toStringAsFixed(2)} kg',
                  isDark: isDark,
                  color: balanceWeight == 0 && receivedWeight > 0
                      ? AppColors.completed
                      : null,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCalcItem({
    required String label,
    required String value,
    required bool isDark,
    Color? color,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? Colors.white54 : Colors.grey[600],
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color ?? (isDark ? Colors.white70 : const Color(0xFF1F2937)),
          ),
        ),
      ],
    );
  }

  Widget _buildWasteBadge(String name) {
    Color bg;
    Color fg = Colors.white;

    switch (name) {
      case 'Wet Waste':
        bg = const Color(0xFF1E3A8A); // Dark navy blue
        break;
      case 'Dry Waste':
        bg = const Color(0xFF2563EB); // Vibrant blue
        break;
      case 'Plastic Waste':
        bg = const Color(0xFF0891B2); // Cyan / Teal
        break;
      case 'Sanitary Waste':
        bg = const Color(0xFFD97706); // Warm Amber
        break;
      case 'Electronic Waste':
        bg = const Color(0xFF64748B); // Slate Grey
        break;
      default:
        bg = AppColors.primary;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        name,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }

  Widget _buildUnitBadge(String name) {
    Color bg;
    Color fg;
    Border? border;

    switch (name) {
      case 'MCC Unit':
        bg = const Color(0xFF0F766E); // Dark Teal
        fg = Colors.white;
        break;
      case 'Vermicompost Unit':
        bg = const Color(0xFFD1FAE5); // Mint light green
        fg = const Color(0xFF065F46); // Dark green
        border = Border.all(color: const Color(0xFFA7F3D0));
        break;
      case 'Segregation Shed Unit':
        bg = const Color(0xFF2563EB); // Vibrant Blue
        fg = Colors.white;
        break;
      case 'Plastic Unit (PWMU)':
        bg = const Color(0xFFE0F2FE); // Light sky cyan
        fg = const Color(0xFF0369A1); // Deep cyan
        border = Border.all(color: const Color(0xFFBAE6FD));
        break;
      case 'Other Unit':
        bg = const Color(0xFFFEF3C7); // Light Amber/Yellow
        fg = const Color(0xFF92400E); // Deep Warm Amber
        border = Border.all(color: const Color(0xFFFDE68A));
        break;
      default:
        bg = const Color(0xFFF3F4F6);
        fg = const Color(0xFF374151);
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2.5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
        border: border,
      ),
      child: Text(
        name,
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w600, color: fg),
      ),
    );
  }

  /// Builds Section 3: Processing Units grouped by their active allocation rules.
  Widget _buildProcessingUnitsCard(bool readOnly, bool isDark, bool isTamil) {
    return _buildSectionCard(
      title: isTamil
          ? 'செயலாக்க அலகுகள் (Processing Units)'
          : 'Processing Units',
      icon: Icons.factory_outlined,
      isDark: isDark,
      trailing: _isLoadingFormData
          ? SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            )
          : null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Subhead 1: Wet Waste Units (Rule 1)
          _buildGroupHeader(
            ruleName: isTamil
                ? 'விதி 1: ஈரக் கழிவு அலகுகள் (MCC / மண்புழு உரம்)'
                : 'Rule 1: Wet Waste Units (MCC / Vermicompost)',
            remainingWeight: _rule1Balance,
            isDark: isDark,
            isTamil: isTamil,
          ),
          const SizedBox(height: 8),

          // MCC Unit
          _buildOptionalDropdown(
            label: isTamil ? 'MCC அலகு (விருப்பமானது)' : 'MCC Unit',
            hint: '-- Select MCC Unit --',
            value: _selectedMccUnitId?.toString(),
            items: _mccUnits,
            readOnly: readOnly,
            isDark: isDark,
            onChanged: (val) {
              setState(() {
                _selectedMccUnitId = val;
                if (val != null && _mccWeightController.text.trim().isEmpty) {
                  if (_rule1Balance > 0) {
                    _mccWeightController.text = _rule1Balance.toStringAsFixed(
                      2,
                    );
                  }
                } else if (val == null) {
                  _mccWeightController.clear();
                }
              });
              _calculateRulesAndBalances();
            },
          ),
          if (_selectedMccUnitId != null) ...[
            const SizedBox(height: 8),
            _buildUnitWeightRow(
              label: isTamil
                  ? 'MCC ஈரக் கழிவு எடை (Wet Weight)'
                  : 'MCC Allocated Wet Weight (kg)',
              controller: _mccWeightController,
              ruleBalance: _rule1Balance,
              ruleName: 'Wet Waste',
              readOnly: readOnly,
              isDark: isDark,
              isTamil: isTamil,
              onAutoFill: () {
                final current =
                    double.tryParse(_mccWeightController.text.trim()) ?? 0.0;
                final newWeight = current + _rule1Balance;
                if (newWeight >= 0) {
                  _mccWeightController.text = newWeight.toStringAsFixed(2);
                }
              },
            ),
          ],
          const SizedBox(height: 14),

          // Vermicompost Unit
          _buildOptionalDropdown(
            label: isTamil
                ? 'மண்புழு உரம் அலகு (விருப்பமானது)'
                : 'Vermicompost Unit',
            hint: '-- Select Vermicompost Unit --',
            value: _selectedVermicompostUnitId?.toString(),
            items: _vermicompostUnits,
            readOnly: readOnly,
            isDark: isDark,
            onChanged: (val) {
              setState(() {
                _selectedVermicompostUnitId = val;
                if (val != null &&
                    _vermicompostWeightController.text.trim().isEmpty) {
                  if (_rule1Balance > 0) {
                    _vermicompostWeightController.text = _rule1Balance
                        .toStringAsFixed(2);
                  }
                } else if (val == null) {
                  _vermicompostWeightController.clear();
                }
              });
              _calculateRulesAndBalances();
            },
          ),
          if (_selectedVermicompostUnitId != null) ...[
            const SizedBox(height: 8),
            _buildUnitWeightRow(
              label: isTamil
                  ? 'மண்புழு உரம் எடை (Vermicompost Wet Weight)'
                  : 'Vermicompost Allocated Wet Weight (kg)',
              controller: _vermicompostWeightController,
              ruleBalance: _rule1Balance,
              ruleName: 'Wet Waste',
              readOnly: readOnly,
              isDark: isDark,
              isTamil: isTamil,
              onAutoFill: () {
                final current =
                    double.tryParse(
                      _vermicompostWeightController.text.trim(),
                    ) ??
                    0.0;
                final newWeight = current + _rule1Balance;
                if (newWeight >= 0) {
                  _vermicompostWeightController.text = newWeight
                      .toStringAsFixed(2);
                }
              },
            ),
          ],
          const SizedBox(height: 20),

          // Subhead 2: Dry & Plastic Waste Units (Rule 2)
          _buildGroupHeader(
            ruleName: isTamil
                ? 'விதி 2: உலர் & பிளாஸ்டிக் கழிவு அலகுகள் (பிரித்தல் கொட்டகை / PWMU)'
                : 'Rule 2: Dry & Plastic Waste Units (Segregation / PWMU)',
            remainingWeight: _rule2Balance,
            isDark: isDark,
            isTamil: isTamil,
          ),
          const SizedBox(height: 8),

          // Segregation Shed Unit
          _buildOptionalDropdown(
            label: isTamil
                ? 'பிரித்தல் கொட்டகை அலகு (விருப்பமானது)'
                : 'Segregation Shed Unit',
            hint: '-- Select Segregation Unit --',
            value: _selectedSegregationUnitId?.toString(),
            items: _segregationUnits,
            readOnly: readOnly,
            isDark: isDark,
            onChanged: (val) {
              setState(() {
                _selectedSegregationUnitId = val;
                if (val != null &&
                    _segregationWeightController.text.trim().isEmpty) {
                  if (_rule2Balance > 0) {
                    _segregationWeightController.text = _rule2Balance
                        .toStringAsFixed(2);
                  }
                } else if (val == null) {
                  _segregationWeightController.clear();
                }
              });
              _calculateRulesAndBalances();
            },
          ),
          if (_selectedSegregationUnitId != null) ...[
            const SizedBox(height: 8),
            _buildUnitWeightRow(
              label: isTamil
                  ? 'பிரித்தல் கொட்டகை உலர் கழிவு எடை'
                  : 'Segregation Shed Allocated Weight (kg)',
              controller: _segregationWeightController,
              ruleBalance: _rule2Balance,
              ruleName: 'Dry & Plastic',
              readOnly: readOnly,
              isDark: isDark,
              isTamil: isTamil,
              onAutoFill: () {
                final current =
                    double.tryParse(_segregationWeightController.text.trim()) ??
                    0.0;
                final newWeight = current + _rule2Balance;
                if (newWeight >= 0) {
                  _segregationWeightController.text = newWeight.toStringAsFixed(
                    2,
                  );
                }
              },
            ),
          ],
          const SizedBox(height: 14),

          // Plastic Unit (PWMU)
          _buildOptionalDropdown(
            label: isTamil
                ? 'பிளாஸ்டிக் அலகு PWMU (விருப்பமானது)'
                : 'Plastic Unit (PWMU)',
            hint: '-- Select Plastic Unit --',
            value: _selectedPlasticUnitId?.toString(),
            items: _pwmuUnits,
            readOnly: readOnly,
            isDark: isDark,
            onChanged: (val) {
              setState(() {
                _selectedPlasticUnitId = val;
                if (val != null &&
                    _plasticWeightController.text.trim().isEmpty) {
                  if (_rule2Balance > 0) {
                    _plasticWeightController.text = _rule2Balance
                        .toStringAsFixed(2);
                  }
                } else if (val == null) {
                  _plasticWeightController.clear();
                }
              });
              _calculateRulesAndBalances();
            },
          ),
          if (_selectedPlasticUnitId != null) ...[
            const SizedBox(height: 8),
            _buildUnitWeightRow(
              label: isTamil
                  ? 'PWMU பிளாஸ்டிக் கழிவு எடை'
                  : 'PWMU Plastic Allocated Weight (kg)',
              controller: _plasticWeightController,
              ruleBalance: _rule2Balance,
              ruleName: 'Dry & Plastic',
              readOnly: readOnly,
              isDark: isDark,
              isTamil: isTamil,
              onAutoFill: () {
                final current =
                    double.tryParse(_plasticWeightController.text.trim()) ??
                    0.0;
                final newWeight = current + _rule2Balance;
                if (newWeight >= 0) {
                  _plasticWeightController.text = newWeight.toStringAsFixed(2);
                }
              },
            ),
          ],
          const SizedBox(height: 20),

          // Subhead 3: Sanitary & Electronic Waste Units (Rule 3)
          _buildGroupHeader(
            ruleName: isTamil
                ? 'விதி 3: பிற கழிவு அலகு (சுகாதாரம் & மின்னணு)'
                : 'Rule 3: Other Unit (Sanitary & Electronic)',
            remainingWeight: _rule3Balance,
            isDark: isDark,
            isTamil: isTamil,
          ),
          const SizedBox(height: 8),

          // Other Unit
          _buildOptionalDropdown(
            label: isTamil ? 'பிற அலகு (விருப்பமானது)' : 'Other Unit',
            hint: '-- Select Other Unit --',
            value: _selectedOtherUnitId?.toString(),
            items: _otherUnits,
            readOnly: readOnly,
            isDark: isDark,
            onChanged: (val) {
              setState(() {
                _selectedOtherUnitId = val;
                if (val != null && _otherWeightController.text.trim().isEmpty) {
                  if (_rule3Balance > 0) {
                    _otherWeightController.text = _rule3Balance.toStringAsFixed(
                      2,
                    );
                  }
                } else if (val == null) {
                  _otherWeightController.clear();
                }
              });
              _calculateRulesAndBalances();
            },
          ),
          if (_selectedOtherUnitId != null) ...[
            const SizedBox(height: 8),
            _buildUnitWeightRow(
              label: isTamil
                  ? 'பிற அலகு கழிவு எடை (Other Unit Weight)'
                  : 'Other Unit Allocated Weight (kg)',
              controller: _otherWeightController,
              ruleBalance: _rule3Balance,
              ruleName: 'Sanitary & Electronic',
              readOnly: readOnly,
              isDark: isDark,
              isTamil: isTamil,
              onAutoFill: () {
                final current =
                    double.tryParse(_otherWeightController.text.trim()) ?? 0.0;
                final newWeight = current + _rule3Balance;
                if (newWeight >= 0) {
                  _otherWeightController.text = newWeight.toStringAsFixed(2);
                }
              },
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildGroupHeader({
    required String ruleName,
    required double remainingWeight,
    required bool isDark,
    required bool isTamil,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Expanded(
            child: Text(
              ruleName,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white70 : const Color(0xFF334155),
              ),
            ),
          ),
          Text(
            isTamil
                ? 'மீதம்: ${remainingWeight.toStringAsFixed(2)} kg'
                : 'Available: ${remainingWeight.toStringAsFixed(2)} kg',
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: remainingWeight < 0 ? AppColors.error : AppColors.primary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosAndRemarksCard({
    required bool readOnly,
    required bool isDark,
    required bool isTamil,
    required List<ConfigStatusItem> operationStatuses,
    required String currentStatusKey,
  }) {
    final op = widget.operation;

    return _buildSectionCard(
      title: isTamil ? 'புகைப்படங்கள் & குறிப்புகள்' : 'Photos & Remarks',
      icon: Icons.camera_alt_outlined,
      isDark: isDark,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildFieldLabel('Photos', isDark),
          Text(
            isTamil
                ? 'JPG அல்லது PNG. ஒன்றுக்கு மேற்பட்ட புகைப்படங்களை இணைக்கலாம்.'
                : 'JPG or PNG. You can choose more than one photo.',
            style: TextStyle(
              fontSize: 11,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
          ),
          const SizedBox(height: 10),

          // Existing Photos
          if (op.photos.isNotEmpty) ...[
            Text(
              isTamil ? 'தற்போதுள்ள புகைப்படங்கள்:' : 'Existing photos:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 85,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: op.photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (ctx, idx) {
                  return ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      op.photos[idx],
                      width: 85,
                      height: 85,
                      fit: BoxFit.cover,
                      loadingBuilder: (_, child, progress) {
                        if (progress == null) return child;
                        return Container(
                          width: 85,
                          height: 85,
                          color: Colors.grey[200],
                          alignment: Alignment.center,
                          child: const SizedBox(
                            width: 20,
                            height: 20,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          ),
                        );
                      },
                      errorBuilder: (_, __, ___) => Container(
                        width: 85,
                        height: 85,
                        color: Colors.grey[300],
                        alignment: Alignment.center,
                        child: const Icon(Icons.broken_image, size: 24),
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Newly Attached Photos
          if (_newPhotos.isNotEmpty) ...[
            Text(
              isTamil ? 'புதிய புகைப்படங்கள்:' : 'New photos to upload:',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: isDark ? Colors.white70 : Colors.grey[700],
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 85,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: _newPhotos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (ctx, idx) {
                  return Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.file(
                          _newPhotos[idx],
                          width: 85,
                          height: 85,
                          fit: BoxFit.cover,
                        ),
                      ),
                      if (!readOnly)
                        Positioned(
                          top: 4,
                          right: 4,
                          child: GestureDetector(
                            onTap: () =>
                                setState(() => _newPhotos.removeAt(idx)),
                            child: Container(
                              padding: const EdgeInsets.all(2),
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.close,
                                color: Colors.white,
                                size: 14,
                              ),
                            ),
                          ),
                        ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
          ],

          if (!readOnly)
            OutlinedButton.icon(
              onPressed: () => _pickPhoto(),
              icon: const Icon(Icons.add_a_photo_outlined, size: 16),
              label: Text(
                isTamil ? 'புகைப்படம் சேர்க்க' : 'Choose Files',
                style: const TextStyle(fontWeight: FontWeight.w600),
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

          // Remarks
          _buildFieldLabel(
            isTamil ? 'குறிப்புகள் (Remarks)' : 'Remarks',
            isDark,
          ),
          TextFormField(
            controller: _remarksController,
            readOnly: readOnly,
            maxLines: 3,
            decoration: _inputDecoration(
              hint: 'Additional notes...',
              isDark: isDark,
            ),
          ),
          const SizedBox(height: 16),

          // Operational Status Dropdown
          _buildFieldLabel(
            isTamil
                ? 'செயல்பாட்டு நிலை (Operational Status) *'
                : 'Operational Status *',
            isDark,
          ),
          DropdownButtonFormField<String>(
            value: currentStatusKey,
            dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
            decoration: _inputDecoration(
              hint: isTamil ? 'செயல்பாட்டு நிலை' : 'Operational Status',
              isDark: isDark,
            ),
            items: operationStatuses.map((st) {
              String label = st.value;
              if (isTamil) {
                if (st.key.toLowerCase() == 'open') {
                  label = 'திறந்தது (Open)';
                } else if (st.key.toLowerCase() == 'close' ||
                    st.key.toLowerCase() == 'closed') {
                  label = 'மூடப்பட்டது (Close)';
                }
              }
              return DropdownMenuItem<String>(
                value: st.key,
                child: Text(label),
              );
            }).toList(),
            onChanged: readOnly
                ? null
                : (val) {
                    if (val != null) setState(() => _status = val);
                  },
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
    Widget? trailing,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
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
                Icon(icon, size: 18, color: AppColors.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: AppColors.primary,
                    ),
                  ),
                ),
                if (trailing != null) trailing,
              ],
            ),
          ),
          Padding(padding: const EdgeInsets.all(16), child: child),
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

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isDark),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: isDark ? Colors.black26 : const Color(0xFFF3F4F6),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark
                  ? AppColors.darkCardBorder
                  : const Color(0xFFE5E7EB),
            ),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : const Color(0xFF374151),
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  Widget _buildBadgeField({
    required String label,
    required String value,
    required Color badgeColor,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isDark),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: isDark ? 0.2 : 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: badgeColor.withValues(alpha: 0.3)),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: badgeColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildNumberInputField({
    required String label,
    required TextEditingController controller,
    required bool readOnly,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isDark),
        TextFormField(
          controller: controller,
          readOnly: readOnly,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: _inputDecoration(hint: '0.00', isDark: isDark),
          validator: (val) {
            if (val == null || val.trim().isEmpty) return 'Required';
            if (double.tryParse(val.trim()) == null) {
              return 'Invalid number';
            }
            return null;
          },
        ),
      ],
    );
  }

  Widget _buildOptionalDropdown({
    required String label,
    required String hint,
    required String? value,
    required List<ProcessingUnitOption> items,
    required bool readOnly,
    required bool isDark,
    required ValueChanged<dynamic> onChanged,
  }) {
    final uniqueItems = <ProcessingUnitOption>[];
    final seen = <String>{};
    for (final item in items) {
      final key = item.id.toString();
      if (key.isNotEmpty && seen.add(key)) {
        uniqueItems.add(item);
      }
    }

    String? validValue;
    if (value != null && value.isNotEmpty && value != 'null' && value != '0') {
      if (uniqueItems.any((i) => i.id.toString() == value)) {
        validValue = value;
      } else {
        final match = uniqueItems.where((i) => i.unitCode == value).toList();
        if (match.isNotEmpty) {
          validValue = match.first.id.toString();
        }
      }
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isDark),
        Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String>(
                value: validValue,
                isExpanded: true,
                dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
                decoration: _inputDecoration(hint: hint, isDark: isDark),
                items: uniqueItems
                    .map(
                      (u) => DropdownMenuItem<String>(
                        value: u.id.toString(),
                        child: Text(
                          u.displayName,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    )
                    .toList(),
                onChanged: readOnly ? null : onChanged,
              ),
            ),
            if (validValue != null && !readOnly) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.clear, size: 20),
                tooltip: 'Clear Selection',
                onPressed: () => onChanged(null),
              ),
            ],
          ],
        ),
      ],
    );
  }

  Widget _buildUnitWeightRow({
    required String label,
    required TextEditingController controller,
    required double ruleBalance,
    required String ruleName,
    required bool readOnly,
    required bool isDark,
    required bool isTamil,
    VoidCallback? onAutoFill,
  }) {
    final isExceeded = ruleBalance < -0.0001;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: isExceeded
              ? AppColors.error
              : (isDark ? const Color(0xFF334155) : const Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 6,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(label, isDark),
                    TextFormField(
                      controller: controller,
                      readOnly: readOnly,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: _inputDecoration(
                        hint: '0.00',
                        isDark: isDark,
                      ),
                      validator: (val) {
                        if (val != null && val.trim().isNotEmpty) {
                          final parsed = double.tryParse(val.trim());
                          if (parsed == null || parsed < 0) {
                            return 'Invalid number';
                          }
                        }
                        return null;
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 4,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(
                      isTamil ? 'விதி இருப்பு' : '$ruleName Bal.',
                      isDark,
                    ),
                    Container(
                      height: 48,
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      decoration: BoxDecoration(
                        color: isDark
                            ? const Color(0xFF0F172A)
                            : const Color(0xFFE2E8F0),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: isExceeded
                              ? AppColors.error
                              : (isDark ? Colors.white12 : Colors.grey[300]!),
                        ),
                      ),
                      child: Text(
                        '${ruleBalance.toStringAsFixed(2)} kg',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 12.5,
                          color: isExceeded
                              ? AppColors.error
                              : (ruleBalance == 0
                                    ? AppColors.completed
                                    : (isDark
                                          ? Colors.white70
                                          : Colors.black87)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (!readOnly && onAutoFill != null && ruleBalance > 0) ...[
            const SizedBox(height: 6),
            Align(
              alignment: Alignment.centerRight,
              child: InkWell(
                onTap: onAutoFill,
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: 2,
                    horizontal: 4,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.add_circle_outline,
                        size: 13,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isTamil
                            ? 'மீதியை நிரப்பு (+${ruleBalance.toStringAsFixed(2)} kg)'
                            : 'Fill remaining (+${ruleBalance.toStringAsFixed(2)} kg)',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required bool isDark,
  }) {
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
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
