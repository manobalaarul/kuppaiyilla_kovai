import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../../pit_master/domain/entities/pit_entity.dart';
import '../../../pit_master/domain/repositories/pit_master_repository.dart';
import '../../../pit_master/presentation/pages/pit_detail_screen.dart';
import '../../domain/entities/segregation_shed_operation_entity.dart';
import '../bloc/segregation_shed_bloc.dart';

/// Screen for creating and editing Segregation Shed Unit Operations.
/// Matches the web portal layout at /segregation-shed-unit-operations/create and /edit
class EditSegregationShedScreen extends StatefulWidget {
  final SegregationShedOperationEntity? operation;
  final bool isReadOnly;

  const EditSegregationShedScreen({
    super.key,
    this.operation,
    this.isReadOnly = false,
  });

  static Future<bool?> show(
    BuildContext context, {
    SegregationShedOperationEntity? operation,
    bool isReadOnly = false,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<SegregationShedBloc>(),
          child: EditSegregationShedScreen(
            operation: operation,
            isReadOnly: isReadOnly,
          ),
        ),
      ),
    );
  }

  @override
  State<EditSegregationShedScreen> createState() =>
      _EditSegregationShedScreenState();
}

typedef RecordSegregationShedScreen = EditSegregationShedScreen;

class _EditSegregationShedScreenState extends State<EditSegregationShedScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  bool get isEdit => widget.operation != null;
  bool get isReadOnly => widget.isReadOnly;

  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;

  dynamic _selectedShedUnitId;
  dynamic _selectedCompostUnitId;
  dynamic _selectedWorkerId;
  String _selectedStatus = 'open';
  String _activeMode =
      'recyclable'; // 'recyclable', 'categorization', 'combined'

  late DateTime _selectedDate;

  // Recyclable Waste Sorting & Stock Maintenance Controllers (Mode 1 & 3)
  final TextEditingController _plasticBottlesController =
      TextEditingController();
  final TextEditingController _plasticCoversController =
      TextEditingController();
  final TextEditingController _milkCoverController = TextEditingController();
  final TextEditingController _cardBoardController = TextEditingController();
  final TextEditingController _othersStockController = TextEditingController();

  // Waste Received Categorization Controllers (Mode 2 & 3)
  final TextEditingController _wetWasteController = TextEditingController();
  final TextEditingController _dryWasteController = TextEditingController();
  final TextEditingController _plasticWasteController = TextEditingController();
  final TextEditingController _sanitaryWasteController =
      TextEditingController();
  final TextEditingController _electronicWasteController =
      TextEditingController();

  // Secondary Movement Controllers & Selections
  dynamic _selectedMccUnitId;
  final TextEditingController _mccWeightController = TextEditingController();

  dynamic _selectedVermiUnitId;
  final TextEditingController _vermiWeightController = TextEditingController();

  dynamic _selectedPwmuUnitId;
  final TextEditingController _pwmuWeightController = TextEditingController();

  dynamic _selectedOtherUnitId;
  final TextEditingController _otherWeightController = TextEditingController();

  // Vermicompost Pit Master & Composting Cycle Filling state
  bool _isLoadingVermiPits = false;
  List<PitEntity> _vermiPits = [];
  int? _selectedVermiPitNumber;
  final TextEditingController _vermiPitWeightController =
      TextEditingController();
  final List<File> _attachedVermiPitPhotos = [];

  final TextEditingController _remarksController = TextEditingController();
  final List<File> _attachedPhotos = [];

  @override
  void initState() {
    super.initState();
    final op = widget.operation;

    if (op != null) {
      _selectedDistrictCode = op.districtCode;
      _selectedBlockCode = op.blockCode;
      _selectedPanchayatCode = op.panchayatCode;
      _selectedShedUnitId = op.shedUnitId;
      _selectedCompostUnitId = op.compostUnitId;
      _selectedWorkerId = op.workerId;
      _selectedStatus = op.status.toLowerCase();
      _selectedDate = DateTime.tryParse(op.operationDate) ?? DateTime.now();

      if (op.plasticBottlesWeight > 0) {
        _plasticBottlesController.text = op.plasticBottlesWeight
            .toStringAsFixed(2);
      }
      if (op.plasticCoversWeight > 0) {
        _plasticCoversController.text = op.plasticCoversWeight.toStringAsFixed(
          2,
        );
      }
      if (op.milkCoverWeight > 0) {
        _milkCoverController.text = op.milkCoverWeight.toStringAsFixed(2);
      }
      if (op.cardBoardWeight > 0) {
        _cardBoardController.text = op.cardBoardWeight.toStringAsFixed(2);
      }
      if (op.othersWeight > 0) {
        _othersStockController.text = op.othersWeight.toStringAsFixed(2);
      }

      if (op.wetWasteWeight > 0) {
        _wetWasteController.text = op.wetWasteWeight.toStringAsFixed(2);
      }
      if (op.dryWasteWeight > 0) {
        _dryWasteController.text = op.dryWasteWeight.toStringAsFixed(2);
      }
      if (op.plasticWasteWeight > 0) {
        _plasticWasteController.text = op.plasticWasteWeight.toStringAsFixed(2);
      }
      if (op.sanitaryWasteWeight > 0) {
        _sanitaryWasteController.text = op.sanitaryWasteWeight.toStringAsFixed(
          2,
        );
      }
      if (op.electronicWasteWeight > 0) {
        _electronicWasteController.text = op.electronicWasteWeight
            .toStringAsFixed(2);
      }

      _selectedMccUnitId = op.mccUnitId;
      if (op.mccWeight > 0) {
        _mccWeightController.text = op.mccWeight.toStringAsFixed(2);
      }

      _selectedVermiUnitId = op.vermicompostUnitId;
      if (op.vermicompostWeight > 0) {
        _vermiWeightController.text = op.vermicompostWeight.toStringAsFixed(2);
      }

      _selectedPwmuUnitId = op.pwmuId;
      if (op.pwmuWeight > 0) {
        _pwmuWeightController.text = op.pwmuWeight.toStringAsFixed(2);
      }

      _selectedOtherUnitId = op.otherUnitId;
      if (op.otherWeight > 0) {
        _otherWeightController.text = op.otherWeight.toStringAsFixed(2);
      }

      if (op.pitNumber != null) {
        _selectedVermiPitNumber = op.pitNumber;
      }
      if (op.pitWeightEntry != null && op.pitWeightEntry! > 0) {
        _vermiPitWeightController.text = op.pitWeightEntry!.toStringAsFixed(2);
      } else if (op.vermicompostWeight > 0) {
        _vermiPitWeightController.text = op.vermicompostWeight.toStringAsFixed(
          2,
        );
      }

      if (_selectedVermiUnitId != null) {
        _loadVermiPits(_selectedVermiUnitId);
      }

      final hasStock =
          op.plasticBottlesWeight > 0 ||
          op.plasticCoversWeight > 0 ||
          op.milkCoverWeight > 0 ||
          op.cardBoardWeight > 0 ||
          op.othersWeight > 0;
      final hasCategorization =
          op.wetWasteWeight > 0 ||
          op.dryWasteWeight > 0 ||
          op.plasticWasteWeight > 0 ||
          op.sanitaryWasteWeight > 0 ||
          op.electronicWasteWeight > 0 ||
          op.mccWeight > 0 ||
          op.vermicompostWeight > 0 ||
          op.pwmuWeight > 0 ||
          op.otherWeight > 0;

      if (op.activeMode == 'recyclable' ||
          op.activeMode == 'categorization' ||
          op.activeMode == 'combined') {
        _activeMode = op.activeMode!;
      } else if (hasStock && hasCategorization) {
        _activeMode = 'combined';
      } else if (hasCategorization) {
        _activeMode = 'categorization';
      } else {
        _activeMode = 'recyclable';
      }

      _remarksController.text = op.remarks ?? '';
    } else {
      _selectedDate = DateTime.now();
      // Pre-select defaults from config
      final configState = context.read<ConfigBloc>().state;
      if (configState is ConfigLoaded &&
          configState.config.districts.isNotEmpty) {
        _selectedDistrictCode = configState.config.districts.first.districtCode;
        final blocks = configState.config.blocks
            .where((b) => b.districtCode == _selectedDistrictCode)
            .toList();
        if (blocks.isNotEmpty) {
          _selectedBlockCode = blocks.first.blockCode;
          final panchayats = configState.config.panchayats
              .where((p) => p.blockCode == _selectedBlockCode)
              .toList();
          if (panchayats.isNotEmpty) {
            _selectedPanchayatCode = panchayats.first.panchayatCode;
          }
        }
      }
    }

    // Load form data options (compost units, sheds, mcc, vermi, pwmu, rules)
    context.read<SegregationShedBloc>().add(
      const LoadSegregationShedFormDataRequested(),
    );

    // Listen to weight changes to update totals
    _plasticBottlesController.addListener(_onWeightChanged);
    _plasticCoversController.addListener(_onWeightChanged);
    _milkCoverController.addListener(_onWeightChanged);
    _cardBoardController.addListener(_onWeightChanged);
    _othersStockController.addListener(_onWeightChanged);
    _wetWasteController.addListener(_onWeightChanged);
    _dryWasteController.addListener(_onWeightChanged);
    _plasticWasteController.addListener(_onWeightChanged);
    _sanitaryWasteController.addListener(_onWeightChanged);
    _electronicWasteController.addListener(_onWeightChanged);
    _mccWeightController.addListener(_onWeightChanged);
    _vermiWeightController.addListener(_onWeightChanged);
    _pwmuWeightController.addListener(_onWeightChanged);
    _otherWeightController.addListener(_onWeightChanged);

    // Auto-sync pit weight to vermi weight when user enters vermicompost weight
    _vermiWeightController.addListener(() {
      final vWeight = _parse(_vermiWeightController);
      final pWeight = double.tryParse(_vermiPitWeightController.text) ?? 0.0;
      if (pWeight <= 0 && vWeight > 0) {
        _vermiPitWeightController.text = vWeight.toStringAsFixed(2);
      }
    });
  }

  void _onWeightChanged() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _plasticBottlesController.dispose();
    _plasticCoversController.dispose();
    _milkCoverController.dispose();
    _cardBoardController.dispose();
    _othersStockController.dispose();
    _wetWasteController.dispose();
    _dryWasteController.dispose();
    _plasticWasteController.dispose();
    _sanitaryWasteController.dispose();
    _electronicWasteController.dispose();
    _mccWeightController.dispose();
    _vermiWeightController.dispose();
    _pwmuWeightController.dispose();
    _otherWeightController.dispose();
    _vermiPitWeightController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  double _parse(TextEditingController c) =>
      double.tryParse(c.text.trim()) ?? 0.0;

  double get _totalSortedWeight =>
      _parse(_plasticBottlesController) +
      _parse(_plasticCoversController) +
      _parse(_milkCoverController) +
      _parse(_cardBoardController) +
      _parse(_othersStockController);

  double get _totalReceivedWeight =>
      _parse(_wetWasteController) +
      _parse(_dryWasteController) +
      _parse(_plasticWasteController) +
      _parse(_sanitaryWasteController) +
      _parse(_electronicWasteController);

  double get _totalMovedWeight =>
      _parse(_mccWeightController) +
      _parse(_vermiWeightController) +
      _parse(_pwmuWeightController) +
      _parse(_otherWeightController);

  bool get _hasFixedTotalReceived =>
      isEdit && (widget.operation?.totalWeight ?? 0.0) > 0;

  double get _allocatedTotal {
    switch (_activeMode) {
      case 'recyclable':
        return _totalSortedWeight;
      case 'categorization':
        return _totalReceivedWeight;
      default:
        return _totalSortedWeight + _totalReceivedWeight;
    }
  }

  double get _totalWasteReceived {
    if (_hasFixedTotalReceived) {
      return widget.operation!.totalWeight;
    }
    return _allocatedTotal;
  }

  double get _directSaleStock =>
      _activeMode == 'categorization' ? 0.0 : _totalSortedWeight;

  double get _dispatchedToUnits =>
      _activeMode == 'recyclable' ? 0.0 : _totalMovedWeight;

  bool get _exceedsFixedTotal {
    if (!_hasFixedTotalReceived) return false;
    final fixed = widget.operation!.totalWeight;
    if (_activeMode == 'recyclable') {
      return _totalSortedWeight > fixed + 0.001;
    }
    if (_activeMode == 'categorization') {
      return _totalReceivedWeight > fixed + 0.001 ||
          _totalMovedWeight > fixed + 0.001;
    }
    return (_totalSortedWeight + _totalReceivedWeight) > fixed + 0.001 ||
        (_totalSortedWeight + _totalMovedWeight) > fixed + 0.001;
  }

  double get _balanceWeight {
    final bal = _totalWasteReceived - _directSaleStock - _dispatchedToUnits;
    return bal < 0 ? 0.0 : bal;
  }

  PitEntity? get _selectedVermiPit {
    if (_selectedVermiPitNumber == null) return null;
    try {
      return _vermiPits.firstWhere(
        (p) => p.pitNumber == _selectedVermiPitNumber,
      );
    } catch (_) {
      return null;
    }
  }

  Future<void> _loadVermiPits(dynamic vermiUnitId) async {
    if (vermiUnitId == null) {
      setState(() {
        _vermiPits = [];
        _selectedVermiPitNumber = null;
      });
      return;
    }
    final unitIdInt = int.tryParse(vermiUnitId.toString());
    setState(() => _isLoadingVermiPits = true);
    try {
      final pitRepo = di.sl<PitMasterRepository>();
      final res = await pitRepo.getPits(
        vermicompostUnitId: unitIdInt,
        isVermicompost: true,
      );
      if (mounted && res is Success<List<PitEntity>>) {
        setState(() {
          _vermiPits = res.data;
          _isLoadingVermiPits = false;
          if (_vermiPits.isNotEmpty) {
            final exists = _vermiPits.any(
              (p) => p.pitNumber == _selectedVermiPitNumber,
            );
            if (!exists) {
              final readyPit = _vermiPits.firstWhere(
                (p) => p.cycleStatus.canFill,
                orElse: () => _vermiPits.first,
              );
              _selectedVermiPitNumber = readyPit.pitNumber;
            }
            final currentVermiWeight = _parse(_vermiWeightController);
            if ((double.tryParse(_vermiPitWeightController.text) ?? 0) <= 0 &&
                currentVermiWeight > 0) {
              _vermiPitWeightController.text = currentVermiWeight
                  .toStringAsFixed(2);
            }
          }
        });
      } else {
        if (mounted) setState(() => _isLoadingVermiPits = false);
      }
    } catch (_) {
      if (mounted) setState(() => _isLoadingVermiPits = false);
    }
  }

  Future<void> _pickPhoto() async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Segregation Shed Photo',
    );
    if (photo != null && mounted) {
      setState(() => _attachedPhotos.add(photo));
    }
  }

  Future<void> _pickVermiPitPhoto() async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Vermi Pit Transfer Photo',
    );
    if (photo != null && mounted) {
      setState(() => _attachedVermiPitPhotos.add(photo));
    }
  }

  void _resetForm() {
    setState(() {
      _activeMode = 'recyclable';
      _plasticBottlesController.clear();
      _plasticCoversController.clear();
      _milkCoverController.clear();
      _cardBoardController.clear();
      _othersStockController.clear();
      _wetWasteController.clear();
      _dryWasteController.clear();
      _plasticWasteController.clear();
      _sanitaryWasteController.clear();
      _electronicWasteController.clear();
      _mccWeightController.clear();
      _vermiWeightController.clear();
      _pwmuWeightController.clear();
      _otherWeightController.clear();
      _selectedVermiPitNumber = null;
      _vermiPitWeightController.clear();
      _remarksController.clear();
      _attachedPhotos.clear();
      _attachedVermiPitPhotos.clear();
      _selectedMccUnitId = null;
      _selectedVermiUnitId = null;
      _selectedPwmuUnitId = null;
      _selectedOtherUnitId = null;
      _vermiPits.clear();
    });
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDistrictCode == null ||
        _selectedBlockCode == null ||
        _selectedPanchayatCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select District, Block, and Panchayat'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedShedUnitId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select Segregation Shed Unit'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_totalWasteReceived <= 0 ||
        (_hasFixedTotalReceived && _allocatedTotal <= 0)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Total weight must be greater than 0 kg'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_exceedsFixedTotal) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Allocated/dispatched weight cannot exceed Total Received (${_totalWasteReceived.toStringAsFixed(2)} kg)',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final isRecyclableOnly = _activeMode == 'recyclable';
    final isCategorizationOnly = _activeMode == 'categorization';

    final bottlesWeight = isCategorizationOnly
        ? 0.0
        : _parse(_plasticBottlesController);
    final coversWeight = isCategorizationOnly
        ? 0.0
        : _parse(_plasticCoversController);
    final milkWeight = isCategorizationOnly
        ? 0.0
        : _parse(_milkCoverController);
    final cardBoardWeight = isCategorizationOnly
        ? 0.0
        : _parse(_cardBoardController);
    final othersWeight = isCategorizationOnly
        ? 0.0
        : _parse(_othersStockController);

    // In Mode 1 (recyclable), auto-sync dry/plastic from the 5 stock items and zero wet/sanitary/electronic
    final wetWeight = isRecyclableOnly ? 0.0 : _parse(_wetWasteController);
    final dryWeight = isRecyclableOnly
        ? (cardBoardWeight + othersWeight)
        : _parse(_dryWasteController);
    final plasticWeight = isRecyclableOnly
        ? (bottlesWeight + coversWeight + milkWeight)
        : _parse(_plasticWasteController);
    final sanitaryWeight = isRecyclableOnly
        ? 0.0
        : _parse(_sanitaryWasteController);
    final electronicWeight = isRecyclableOnly
        ? 0.0
        : _parse(_electronicWasteController);

    final mccUnitId = isRecyclableOnly ? null : _selectedMccUnitId;
    final mccWeight = isRecyclableOnly ? 0.0 : _parse(_mccWeightController);
    final vermiUnitId = isRecyclableOnly ? null : _selectedVermiUnitId;
    final vermiWeight = isRecyclableOnly ? 0.0 : _parse(_vermiWeightController);
    final pwmuUnitId = isRecyclableOnly ? null : _selectedPwmuUnitId;
    final pwmuWeight = isRecyclableOnly ? 0.0 : _parse(_pwmuWeightController);
    final otherUnitId = isRecyclableOnly ? null : _selectedOtherUnitId;
    final otherWeight = isRecyclableOnly ? 0.0 : _parse(_otherWeightController);
    final vermiPitNumber = isRecyclableOnly ? null : _selectedVermiPitNumber;
    final vermiPitWeight = isRecyclableOnly
        ? 0.0
        : (double.tryParse(_vermiPitWeightController.text.trim()) ?? 0.0);

    if (!isRecyclableOnly && _dispatchedToUnits > _totalWasteReceived) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Dispatched weight (${_dispatchedToUnits.toStringAsFixed(2)} kg) cannot exceed total weight (${_totalWasteReceived.toStringAsFixed(2)} kg)',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (vermiUnitId != null && vermiWeight > 0) {
      if (vermiPitNumber == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Please select a Vermicompost Pit for composting cycle filling',
            ),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
      if (vermiPitWeight > vermiWeight) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pit Weight Entry must be <= Vermicompost Weight'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    final operationalStatusId =
        (_selectedStatus == 'close' || _selectedStatus == 'closed') ? 2 : 1;
    final dateStr = DateFormat('yyyy-MM-dd').format(_selectedDate);

    if (isEdit) {
      context.read<SegregationShedBloc>().add(
        UpdateSegregationShedOperationRequested(
          id: widget.operation!.id,
          districtCode: _selectedDistrictCode!,
          blockCode: _selectedBlockCode!,
          panchayatCode: _selectedPanchayatCode!,
          operationDate: dateStr,
          totalWeight: _totalWasteReceived,
          shedUnitId: _selectedShedUnitId,
          compostUnitId: null,
          workerId: _selectedWorkerId,
          status: _selectedStatus,
          operationalStatusId: operationalStatusId,
          wetWasteWeight: wetWeight,
          dryWasteWeight: dryWeight,
          plasticWasteWeight: plasticWeight,
          sanitaryWasteWeight: sanitaryWeight,
          electronicWasteWeight: electronicWeight,
          activeMode: _activeMode,
          plasticBottlesWeight: bottlesWeight,
          plasticCoversWeight: coversWeight,
          milkCoverWeight: milkWeight,
          cardBoardWeight: cardBoardWeight,
          othersWeight: othersWeight,
          mccUnitId: mccUnitId,
          mccWeight: mccWeight,
          vermicompostUnitId: vermiUnitId,
          vermicompostWeight: vermiWeight,
          pwmuId: pwmuUnitId,
          pwmuWeight: pwmuWeight,
          otherUnitId: otherUnitId,
          otherWeight: otherWeight,
          pitNumber: vermiPitNumber,
          pitWeightEntry: vermiPitWeight > 0 ? vermiPitWeight : null,
          remarks: _remarksController.text.trim().isEmpty
              ? null
              : _remarksController.text.trim(),
          photos: _attachedPhotos,
          pitPhotos: isRecyclableOnly ? const [] : _attachedVermiPitPhotos,
        ),
      );
    } else {
      context.read<SegregationShedBloc>().add(
        CreateSegregationShedOperationRequested(
          districtCode: _selectedDistrictCode!,
          blockCode: _selectedBlockCode!,
          panchayatCode: _selectedPanchayatCode!,
          operationDate: dateStr,
          totalWeight: _totalWasteReceived,
          shedUnitId: _selectedShedUnitId,
          compostUnitId: null,
          workerId: _selectedWorkerId,
          status: _selectedStatus,
          operationalStatusId: operationalStatusId,
          wetWasteWeight: wetWeight,
          dryWasteWeight: dryWeight,
          plasticWasteWeight: plasticWeight,
          sanitaryWasteWeight: sanitaryWeight,
          electronicWasteWeight: electronicWeight,
          activeMode: _activeMode,
          plasticBottlesWeight: bottlesWeight,
          plasticCoversWeight: coversWeight,
          milkCoverWeight: milkWeight,
          cardBoardWeight: cardBoardWeight,
          othersWeight: othersWeight,
          mccUnitId: mccUnitId,
          mccWeight: mccWeight,
          vermicompostUnitId: vermiUnitId,
          vermicompostWeight: vermiWeight,
          pwmuId: pwmuUnitId,
          pwmuWeight: pwmuWeight,
          otherUnitId: otherUnitId,
          otherWeight: otherWeight,
          pitNumber: vermiPitNumber,
          pitWeightEntry: vermiPitWeight > 0 ? vermiPitWeight : null,
          remarks: _remarksController.text.trim().isEmpty
              ? null
              : _remarksController.text.trim(),
          photos: _attachedPhotos,
          pitPhotos: isRecyclableOnly ? const [] : _attachedVermiPitPhotos,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final lang = isTamil ? 'ta' : 'en';

    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    return BlocConsumer<SegregationShedBloc, SegregationShedState>(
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
        final formData = state.formData;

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
                  isReadOnly
                      ? (isTamil
                            ? 'கொட்டகை விவரங்கள்'
                            : 'Segregation Shed Details')
                      : isEdit
                      ? (isTamil ? 'கொட்டகை திருத்தம்' : 'Edit Shed Operation')
                      : (isTamil
                            ? 'புதிய கொட்டகை பதிவு'
                            : 'Add Segregation Shed Operation'),
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  isTamil
                      ? 'கழிவு வகைப்பாடு & பரிமாற்ற பணிப்பாய்வு'
                      : 'Daily Waste Categorization & Transfer Workflow',
                  style: const TextStyle(fontSize: 10, color: Colors.white70),
                ),
              ],
            ),
          ),
          body: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Top Banner
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F766E).withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: const Color(0xFF0F766E).withValues(alpha: 0.25),
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.warehouse_rounded,
                        color: Color(0xFF0F766E),
                        size: 20,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          isTamil
                              ? 'தினசரி கழிவு வகைப்பாடு, பிரித்தல் & இரண்டாம் நிலை பரிமாற்றம்'
                              : 'Daily Waste Categorization, Segregation & Secondary Transfer',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: Color(0xFF0F766E),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // SECTION 1: Location Hierarchy & Shed Unit
                _buildSectionHeader(
                  icon: Icons.location_on_outlined,
                  title: isTamil
                      ? '1. இட வரிசை & கொட்டகை அலகு'
                      : 'Location Hierarchy & Shed Unit',
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _buildLocationCard(config, formData, lang, isDark),
                const SizedBox(height: 16),

                // SECTION 2: Operation Status
                _buildSectionHeader(
                  icon: Icons.event_note_rounded,
                  title: isTamil
                      ? '2. செயல்பாட்டு நிலை'
                      : 'Operation Status',
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _buildOperationDetailsCard(formData, isDark, isTamil),
                const SizedBox(height: 16),

                // OPERATION FLOW MODE SELECTOR
                _buildFlowModeSelector(isDark, isTamil),
                const SizedBox(height: 12),

                // 4-METRIC SUMMARY BAR
                _buildSummaryBar(isDark, isTamil),
                const SizedBox(height: 16),

                // RECYCLABLE WASTE SORTING & STOCK MAINTENANCE (Mode 1 & Mode 3)
                if (_activeMode == 'recyclable' ||
                    _activeMode == 'combined') ...[
                  _buildSectionHeader(
                    icon: Icons.recycling_rounded,
                    title: isTamil
                        ? 'மறுசுழற்சி கழிவு பிரித்தல் & இருப்பு (kg)'
                        : 'Recyclable Waste Sorting & Stock Maintenance (kg)',
                    trailingBadge:
                        'Sorted: ${_totalSortedWeight.toStringAsFixed(2)} kg',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 8),
                  _buildRecyclableStockCard(isDark, isTamil),
                  const SizedBox(height: 16),
                ],

                // WASTE RECEIVED CATEGORIZATION & SECONDARY UNITS (Mode 2 & Mode 3)
                if (_activeMode == 'categorization' ||
                    _activeMode == 'combined') ...[
                  // SECTION 3: Waste Received Categorization (kg)
                  _buildSectionHeader(
                    icon: Icons.inventory_2_outlined,
                    title: isTamil
                        ? 'பெறப்பட்ட கழிவு வகைப்பாடு (kg)'
                        : 'Waste Received Categorization (kg)',
                    trailingBadge:
                        'Categorized: ${_totalReceivedWeight.toStringAsFixed(2)} kg',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 8),
                  _buildWasteReceivedCard(isDark, isTamil),
                  const SizedBox(height: 16),

                  // SECTION 4: Processing Units & Secondary Waste Movement
                  _buildSectionHeader(
                    icon: Icons.local_shipping_outlined,
                    title: isTamil
                        ? 'செயலாக்க அலகுகள் & இரண்டாம் நிலை கழிவு நகர்வு'
                        : 'Processing Units & Secondary Waste Movement',
                    trailingBadge:
                        'Moved: ${_totalMovedWeight.toStringAsFixed(2)} kg',
                    isDark: isDark,
                  ),
                  const SizedBox(height: 8),
                  _buildSecondaryMovementCard(formData, isDark, isTamil),
                  const SizedBox(height: 16),

                  // SECTION 5: Vermicompost Pit Selection & Composting Cycle Filling
                  if (_selectedVermiUnitId != null) ...[
                    _buildSectionHeader(
                      icon: Icons.grid_view_rounded,
                      title: isTamil
                          ? 'மண்புழு உரக் குழி தேர்வு & சுழற்சி நிரப்புதல்'
                          : 'Vermicompost Pit Selection & Composting Cycle Filling',
                      trailingBadge: '${_vermiPits.length} Total Pits',
                      isDark: isDark,
                    ),
                    const SizedBox(height: 8),
                    _buildVermiPitSelectionCard(isDark, isTamil),
                    const SizedBox(height: 16),
                  ],
                ],

                // PHOTOS & REMARKS
                _buildSectionHeader(
                  icon: Icons.photo_camera_outlined,
                  title: isTamil
                      ? '6. புகைப்படங்கள் & குறிப்புகள்'
                      : 'Photos & Remarks',
                  isDark: isDark,
                ),
                const SizedBox(height: 8),
                _buildPhotosAndRemarksCard(isDark, isTamil),
                const SizedBox(height: 24),

                // Action Buttons (Reset & Save)
                if (!isReadOnly)
                  _buildActionButtons(state.isSubmitting, isDark, isTamil),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildSectionHeader({
    required IconData icon,
    required String title,
    String? trailingBadge,
    required bool isDark,
  }) {
    return Row(
      children: [
        Icon(icon, size: 17, color: const Color(0xFF0F766E)),
        const SizedBox(width: 6),
        Text(
          title,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white : const Color(0xFF0F172A),
          ),
        ),
        if (trailingBadge != null) ...[
          const Spacer(),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: const Color(0xFF0F766E).withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(6),
            ),
            child: Text(
              trailingBadge,
              style: const TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F766E),
              ),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildLocationCard(
    AppConfigModel? config,
    SegregationShedFormData? formData,
    String lang,
    bool isDark,
  ) {
    final districts = config?.districts ?? [];
    final blocks = (config?.blocks ?? [])
        .where((b) => b.districtCode == _selectedDistrictCode)
        .toList();
    final panchayats = (config?.panchayats ?? [])
        .where((p) => p.blockCode == _selectedBlockCode)
        .toList();

    final configSheds = (config?.scshUnits ?? []).where((s) {
      final matchesBlock =
          _selectedBlockCode == null ||
          _selectedBlockCode!.isEmpty ||
          s.blockCode.isEmpty ||
          s.blockCode.toLowerCase() == _selectedBlockCode!.toLowerCase();
      final matchesPanchayat =
          _selectedPanchayatCode == null ||
          _selectedPanchayatCode!.isEmpty ||
          s.panchayatCode.isEmpty ||
          s.panchayatCode.toLowerCase() ==
              _selectedPanchayatCode!.toLowerCase();
      return matchesBlock && matchesPanchayat;
    }).toList();
    final fallbackSheds = (config?.scshUnits ?? []).isEmpty
        ? (formData?.shedUnits ?? [])
        : [];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          // District
          DropdownButtonFormField<String>(
            value: districts.any((d) => d.districtCode == _selectedDistrictCode)
                ? _selectedDistrictCode
                : (districts.isNotEmpty ? districts.first.districtCode : null),
            decoration: _inputDecoration('District Name *', isDark),
            items: districts.map((d) {
              return DropdownMenuItem(
                value: d.districtCode,
                child: Text('${d.districtCode} - ${d.getName(lang)}'),
              );
            }).toList(),
            onChanged: isReadOnly
                ? null
                : (val) {
                    if (val != null && val != _selectedDistrictCode) {
                      setState(() {
                        _selectedDistrictCode = val;
                        _selectedBlockCode = null;
                        _selectedPanchayatCode = null;
                        _selectedShedUnitId = null;
                      });
                    }
                  },
            validator: (v) => v == null ? 'Select district' : null,
          ),
          const SizedBox(height: 10),

          // Block
          DropdownButtonFormField<String>(
            value: blocks.any((b) => b.blockCode == _selectedBlockCode)
                ? _selectedBlockCode
                : (blocks.isNotEmpty ? blocks.first.blockCode : null),
            decoration: _inputDecoration('Block Name *', isDark),
            items: blocks.map((b) {
              return DropdownMenuItem(
                value: b.blockCode,
                child: Text('${b.blockCode} - ${b.getName(lang)}'),
              );
            }).toList(),
            onChanged: isReadOnly
                ? null
                : (val) {
                    setState(() {
                      _selectedBlockCode = val;
                      _selectedPanchayatCode = null;
                      _selectedShedUnitId = null;
                    });
                  },
            validator: (v) => v == null ? 'Select block' : null,
          ),
          const SizedBox(height: 10),

          // Panchayat
          DropdownButtonFormField<String>(
            value:
                panchayats.any((p) => p.panchayatCode == _selectedPanchayatCode)
                ? _selectedPanchayatCode
                : (panchayats.isNotEmpty
                      ? panchayats.first.panchayatCode
                      : null),
            decoration: _inputDecoration('Panchayat Name *', isDark),
            items: panchayats.map((p) {
              return DropdownMenuItem(
                value: p.panchayatCode,
                child: Text('${p.panchayatCode} - ${p.getName(lang)}'),
              );
            }).toList(),
            onChanged: isReadOnly
                ? null
                : (val) => setState(() {
                    _selectedPanchayatCode = val;
                    _selectedShedUnitId = null;
                  }),
            validator: (v) => v == null ? 'Select panchayat' : null,
          ),
          const SizedBox(height: 10),

          // Shed Unit Dropdown (Required, filtered by Block & Panchayat)
          Builder(
            builder: (context) {
              final shedItems = <DropdownMenuItem<dynamic>>[
                const DropdownMenuItem(
                  value: null,
                  child: Text('-- Select Segregation Shed Unit --'),
                ),
                ...configSheds.map((s) {
                  return DropdownMenuItem(
                    value: s.id,
                    child: Text(s.displayName, overflow: TextOverflow.ellipsis),
                  );
                }),
                ...fallbackSheds.map((s) {
                  return DropdownMenuItem(
                    value: s.id,
                    child: Text(s.name, overflow: TextOverflow.ellipsis),
                  );
                }),
              ];

              dynamic effectiveShedId = _selectedShedUnitId;
              if (effectiveShedId != null) {
                final matchingConfig = configSheds.where(
                  (s) =>
                      s.id == effectiveShedId ||
                      s.id.toString() == effectiveShedId.toString() ||
                      s.shedUnitId == effectiveShedId.toString(),
                );
                final matchingFallback = fallbackSheds.where(
                  (s) =>
                      s.id == effectiveShedId ||
                      s.id.toString() == effectiveShedId.toString() ||
                      s.code == effectiveShedId.toString(),
                );
                if (matchingConfig.isNotEmpty) {
                  effectiveShedId = matchingConfig.first.id;
                } else if (matchingFallback.isNotEmpty) {
                  effectiveShedId = matchingFallback.first.id;
                } else {
                  effectiveShedId = null;
                }
              }

              return DropdownButtonFormField<dynamic>(
                value: effectiveShedId,
                isExpanded: true,
                decoration: _inputDecoration('Segregation Shed Unit *', isDark),
                items: shedItems,
                onChanged: isReadOnly
                    ? null
                    : (val) => setState(() => _selectedShedUnitId = val),
                validator: (v) =>
                    v == null ? 'Select segregation shed unit' : null,
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildOperationDetailsCard(
    SegregationShedFormData? formData,
    bool isDark,
    bool isTamil,
  ) {
    final compostUnits = formData?.compostUnits ?? [];
    final statuses = formData?.operationalStatuses ?? [];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          // Operation Status (Open / Close)
          Builder(
            builder: (context) {
              final statusItems = <DropdownMenuItem<String>>[];
              if (statuses.isNotEmpty) {
                for (final s in statuses) {
                  statusItems.add(
                    DropdownMenuItem(
                      value: s.statusCode.toLowerCase(),
                      child: Text(s.statusName),
                    ),
                  );
                }
              } else {
                statusItems.addAll(const [
                  DropdownMenuItem(value: 'open', child: Text('Open')),
                  DropdownMenuItem(value: 'close', child: Text('Close')),
                  DropdownMenuItem(value: 'closed', child: Text('Closed')),
                ]);
              }

              String effectiveStatus = _selectedStatus.toLowerCase();
              if (!statusItems.any((i) => i.value == effectiveStatus)) {
                statusItems.add(
                  DropdownMenuItem(
                    value: effectiveStatus,
                    child: Text(effectiveStatus.toUpperCase()),
                  ),
                );
              }

              return DropdownButtonFormField<String>(
                value: effectiveStatus,
                isExpanded: true,
                decoration: _inputDecoration('Operation Status *', isDark),
                items: statusItems,
                onChanged: isReadOnly
                    ? null
                    : (val) {
                        if (val != null) setState(() => _selectedStatus = val);
                      },
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFlowModeSelector(bool isDark, bool isTamil) {
    final modes = [
      (
        key: 'recyclable',
        label: isTamil
            ? '1. மறுசுழற்சி கழிவு (நேரடி விற்பனை & இருப்பு)'
            : '1. Recyclable Waste (Direct Sale & Stock)',
        icon: Icons.recycling_rounded,
        color: const Color(0xFF1D4ED8),
      ),
      (
        key: 'categorization',
        label: isTamil
            ? '2. கழிவு வகைப்பாடு & இரண்டாம் அலகுகள் (PWMU)'
            : '2. Waste Received Categorization & Secondary Units (PWMU)',
        icon: Icons.hub_outlined,
        color: const Color(0xFF15803D),
      ),
      (
        key: 'combined',
        label: isTamil
            ? '3. ஒருங்கிணைந்த முறை (இரண்டும்)'
            : '3. Combined Mode (Both)',
        icon: Icons.layers_outlined,
        color: const Color(0xFF334155),
      ),
    ];

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.tune_rounded,
                size: 16,
                color: Color(0xFF0F766E),
              ),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  isTamil
                      ? 'செயல்பாட்டு முறை (Operation Flow Mode)'
                      : 'OPERATION FLOW MODE',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.4,
                    color: isDark ? Colors.white : const Color(0xFF0F172A),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: modes.map((m) {
              final selected = _activeMode == m.key;
              return InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: isReadOnly
                    ? null
                    : () => setState(() => _activeMode = m.key),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 9,
                  ),
                  decoration: BoxDecoration(
                    color: selected
                        ? m.color
                        : (isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF8FAFC)),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: selected
                          ? m.color
                          : (isDark
                                ? AppColors.darkCardBorder
                                : const Color(0xFFCBD5E1)),
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        m.icon,
                        size: 15,
                        color: selected
                            ? Colors.white
                            : (isDark
                                  ? Colors.white70
                                  : const Color(0xFF475569)),
                      ),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          m.label,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: selected
                                ? Colors.white
                                : (isDark
                                      ? Colors.white70
                                      : const Color(0xFF334155)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildSummaryBar(bool isDark, bool isTamil) {
    Widget metric(String label, String value, Color valueColor) {
      return Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10,
                color: isDark ? Colors.white60 : const Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: _exceedsFixedTotal
              ? AppColors.error
              : (isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0)),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              metric(
                isTamil ? 'மொத்த கழிவு' : 'Total Received',
                '${_totalWasteReceived.toStringAsFixed(2)} kg',
                isDark ? Colors.white : const Color(0xFF0F172A),
              ),
              metric(
                isTamil ? 'நேரடி இருப்பு' : 'Direct Stock',
                '${_directSaleStock.toStringAsFixed(2)} kg',
                const Color(0xFF2563EB),
              ),
              metric(
                isTamil ? 'அலகுகளுக்கு' : 'Dispatched',
                '${_dispatchedToUnits.toStringAsFixed(2)} kg',
                const Color(0xFF16A34A),
              ),
              metric(
                isTamil ? 'இருப்பு' : 'Shed Balance',
                '${_balanceWeight.toStringAsFixed(2)} kg',
                _exceedsFixedTotal ? AppColors.error : const Color(0xFF0F766E),
              ),
            ],
          ),
          if (_exceedsFixedTotal) ...[
            const SizedBox(height: 6),
            Text(
              'Allocated/dispatched weight exceeds Total Received (${_totalWasteReceived.toStringAsFixed(2)} kg)',
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: AppColors.error,
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildRecyclableStockCard(bool isDark, bool isTamil) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: const Color(0xFF2563EB).withValues(alpha: 0.08),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(
                  Icons.info_outline,
                  size: 16,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    isTamil
                        ? 'நேரடி விற்பனை & இருப்புக்காக 5 மறுசுழற்சி வகைகளில் எடையை உள்ளிடவும்.'
                        : 'Categorize sorted recyclables into these 5 items to maintain shed warehouse inventory for direct sales.',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white70 : const Color(0xFF1E3A8A),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          _buildCategoryWeightRow(
            label: isTamil ? 'பிளாஸ்டிக் பாட்டில்கள்' : 'Plastic Bottles',
            badgeText: 'Stock',
            badgeColor: const Color(0xFF2563EB),
            controller: _plasticBottlesController,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildCategoryWeightRow(
            label: isTamil ? 'பிளாஸ்டிக் கவர்கள்' : 'Plastic Covers',
            badgeText: 'Stock',
            badgeColor: const Color(0xFF0891B2),
            controller: _plasticCoversController,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildCategoryWeightRow(
            label: isTamil ? 'பால் கவர்' : 'Milk Cover',
            badgeText: 'Stock',
            badgeColor: const Color(0xFFD97706),
            controller: _milkCoverController,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildCategoryWeightRow(
            label: isTamil ? 'அட்டைப் பெட்டி' : 'Card Board',
            badgeText: 'Stock',
            badgeColor: const Color(0xFFE11D48),
            controller: _cardBoardController,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildCategoryWeightRow(
            label: isTamil ? 'மற்றவை' : 'Others',
            badgeText: 'Stock',
            badgeColor: const Color(0xFF64748B),
            controller: _othersStockController,
            isDark: isDark,
          ),
          const Divider(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF93C5FD)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Sorted (kg)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                    Text(
                      'Direct Sale Stock sum of 5 items',
                      style: TextStyle(fontSize: 10, color: Color(0xFF1D4ED8)),
                    ),
                  ],
                ),
                Text(
                  '${_totalSortedWeight.toStringAsFixed(2)} kg',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E40AF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWasteReceivedCard(bool isDark, bool isTamil) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildCategoryWeightRow(
            label: 'Wet Waste',
            badgeText: 'Organic',
            badgeColor: const Color(0xFF16A34A),
            controller: _wetWasteController,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildCategoryWeightRow(
            label: 'Dry Waste',
            badgeText: 'Dry',
            badgeColor: const Color(0xFF0284C7),
            controller: _dryWasteController,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildCategoryWeightRow(
            label: 'Plastic Waste',
            badgeText: 'PWMU',
            badgeColor: const Color(0xFF0D9488),
            controller: _plasticWasteController,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildCategoryWeightRow(
            label: 'Sanitary Waste',
            badgeText: 'Sanitary',
            badgeColor: const Color(0xFFD97706),
            controller: _sanitaryWasteController,
            isDark: isDark,
          ),
          const SizedBox(height: 10),
          _buildCategoryWeightRow(
            label: 'E-Waste',
            badgeText: 'Electronic',
            badgeColor: const Color(0xFF7C3AED),
            controller: _electronicWasteController,
            isDark: isDark,
          ),
          const Divider(height: 24),

          // Total Weight auto-calculated
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDF4),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF86EFAC)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Total Weight (kg) *',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF166534),
                      ),
                    ),
                    Text(
                      'Auto-calculated sum of all categories',
                      style: TextStyle(fontSize: 10, color: Color(0xFF15803D)),
                    ),
                  ],
                ),
                Text(
                  '${_totalReceivedWeight.toStringAsFixed(2)} kg',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF166534),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryWeightRow({
    required String label,
    required String badgeText,
    required Color badgeColor,
    required TextEditingController controller,
    required bool isDark,
  }) {
    return Row(
      children: [
        // Label & Pill
        Expanded(
          flex: 3,
          child: Row(
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: badgeColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  badgeText,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: badgeColor,
                  ),
                ),
              ),
            ],
          ),
        ),
        // Input
        Expanded(
          flex: 2,
          child: TextFormField(
            controller: controller,
            readOnly: isReadOnly,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            textAlign: TextAlign.end,
            decoration: InputDecoration(
              hintText: '0.00',
              suffixText: 'kg',
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 8,
              ),
              isDense: true,
              filled: true,
              fillColor: isDark
                  ? const Color(0xFF1E293B)
                  : const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFCBD5E1),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSecondaryMovementCard(
    SegregationShedFormData? formData,
    bool isDark,
    bool isTamil,
  ) {
    final mccUnits = formData?.mccUnits ?? [];
    final vermiUnits = formData?.vermicompostUnits ?? [];
    final pwmuUnits = formData?.pwmuUnits ?? [];
    final otherUnits = formData?.otherUnits ?? [];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // MCC Transfer
          _buildTransferRow(
            label: 'MCC Unit',
            units: mccUnits,
            selectedUnitId: _selectedMccUnitId,
            onUnitChanged: (v) => setState(() => _selectedMccUnitId = v),
            weightController: _mccWeightController,
            isDark: isDark,
          ),
          const SizedBox(height: 12),

          // Vermi Transfer
          _buildTransferRow(
            label: 'Vermicompost Unit',
            units: vermiUnits,
            selectedUnitId: _selectedVermiUnitId,
            onUnitChanged: (v) {
              setState(() => _selectedVermiUnitId = v);
              _loadVermiPits(v);
            },
            weightController: _vermiWeightController,
            isDark: isDark,
          ),
          const SizedBox(height: 12),

          // PWMU Transfer
          _buildTransferRow(
            label: 'Plastic Unit (PWMU)',
            units: pwmuUnits,
            selectedUnitId: _selectedPwmuUnitId,
            onUnitChanged: (v) => setState(() => _selectedPwmuUnitId = v),
            weightController: _pwmuWeightController,
            isDark: isDark,
          ),
          const SizedBox(height: 12),

          // Other Unit Transfer
          _buildTransferRow(
            label: 'Other Unit',
            units: otherUnits,
            selectedUnitId: _selectedOtherUnitId,
            onUnitChanged: (v) => setState(() => _selectedOtherUnitId = v),
            weightController: _otherWeightController,
            isDark: isDark,
          ),
          const Divider(height: 24),

          // Shed Balance Summary
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFF93C5FD)),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shed Balance Weight (auto-calculated)',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E40AF),
                      ),
                    ),
                    Text(
                      'Total Received - Dispatched to Units',
                      style: TextStyle(fontSize: 10, color: Color(0xFF1D4ED8)),
                    ),
                  ],
                ),
                Text(
                  '${_balanceWeight.toStringAsFixed(2)} kg',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1E40AF),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTransferRow({
    required String label,
    String? ruleBadgeText,
    Color? ruleBadgeColor,
    required List<ShedDropdownUnitOption> units,
    required dynamic selectedUnitId,
    required ValueChanged<dynamic> onUnitChanged,
    required TextEditingController weightController,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              label,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
            ),
            if (ruleBadgeText != null) ...[
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: (ruleBadgeColor ?? const Color(0xFF0F766E)).withValues(
                    alpha: 0.12,
                  ),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  ruleBadgeText,
                  style: TextStyle(
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                    color: ruleBadgeColor ?? const Color(0xFF0F766E),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 6),
        Row(
          children: [
            Expanded(
              flex: 3,
              child: Builder(
                builder: (context) {
                  final transferItems = <DropdownMenuItem<dynamic>>[
                    const DropdownMenuItem(
                      value: null,
                      child: Text('-- None --', style: TextStyle(fontSize: 12)),
                    ),
                    ...units.map((u) {
                      return DropdownMenuItem(
                        value: u.id,
                        child: Text(
                          u.name,
                          style: const TextStyle(fontSize: 12),
                          overflow: TextOverflow.ellipsis,
                        ),
                      );
                    }),
                  ];

                  dynamic effectiveUnitId = selectedUnitId;
                  if (effectiveUnitId != null) {
                    final matchingUnit = units.where(
                      (u) =>
                          u.id == effectiveUnitId ||
                          u.id.toString() == effectiveUnitId.toString() ||
                          u.code == effectiveUnitId.toString(),
                    );
                    if (matchingUnit.isNotEmpty) {
                      effectiveUnitId = matchingUnit.first.id;
                    } else if (!transferItems.any(
                      (i) => i.value == effectiveUnitId,
                    )) {
                      transferItems.add(
                        DropdownMenuItem(
                          value: effectiveUnitId,
                          child: Text(
                            'Unit ($effectiveUnitId)',
                            style: const TextStyle(fontSize: 12),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      );
                    }
                  }

                  return DropdownButtonFormField<dynamic>(
                    value: effectiveUnitId,
                    isExpanded: true,
                    decoration: InputDecoration(
                      hintText: '-- Select Unit --',
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                      isDense: true,
                      filled: true,
                      fillColor: isDark
                          ? const Color(0xFF1E293B)
                          : const Color(0xFFF8FAFC),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                        borderSide: BorderSide(
                          color: isDark
                              ? AppColors.darkCardBorder
                              : const Color(0xFFCBD5E1),
                        ),
                      ),
                    ),
                    items: transferItems,
                    onChanged: isReadOnly ? null : onUnitChanged,
                  );
                },
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              flex: 2,
              child: TextFormField(
                controller: weightController,
                readOnly: isReadOnly,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                textAlign: TextAlign.end,
                decoration: InputDecoration(
                  suffixText: 'kg',
                  hintText: '0.00',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  isDense: true,
                  filled: true,
                  fillColor: isDark
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFF8FAFC),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : const Color(0xFFCBD5E1),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildVermiPitSelectionCard(bool isDark, bool isTamil) {
    final pit = _selectedVermiPit;
    final cycle = pit?.cycleStatus;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_isLoadingVermiPits)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 8),
              child: Row(
                children: [
                  SizedBox(
                    width: 14,
                    height: 14,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Loading live vermicompost pits...',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),

          if (_vermiPits.isEmpty && !_isLoadingVermiPits)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Text(
                isTamil
                    ? 'இந்த மண்புழு உர அலகில் குழிகள் எதுவும் இல்லை'
                    : 'No pits found for the selected Vermicompost Unit.',
                style: const TextStyle(fontSize: 12, color: Colors.orange),
              ),
            ),

          // Pit Number Dropdown
          Builder(
            builder: (context) {
              final pitItems = _vermiPits.map((p) {
                final statusText = p.cycleStatus.canFill
                    ? '[Available - Ready for Fill ${p.cycleStatus.fillCount + 1} of ${p.cycleStatus.maxFills}]'
                    : '[${p.cycleStatus.statusLabel.isNotEmpty ? p.cycleStatus.statusLabel : p.status.toUpperCase()}]';
                return DropdownMenuItem(
                  value: p.pitNumber,
                  child: Text(
                    'Pit ${p.pitNumber} $statusText',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: p.cycleStatus.canFill
                          ? FontWeight.bold
                          : FontWeight.normal,
                      color: p.cycleStatus.canFill
                          ? const Color(0xFF16A34A)
                          : null,
                    ),
                  ),
                );
              }).toList();

              int? effectivePitNumber = _selectedVermiPitNumber;
              if (effectivePitNumber != null &&
                  !pitItems.any((i) => i.value == effectivePitNumber)) {
                pitItems.add(
                  DropdownMenuItem(
                    value: effectivePitNumber,
                    child: Text('Pit $effectivePitNumber'),
                  ),
                );
              }

              return DropdownButtonFormField<int>(
                value: effectivePitNumber,
                isExpanded: true,
                decoration: _inputDecoration(
                  isTamil ? 'குழி எண் *' : 'Pit Number *',
                  isDark,
                ),
                items: pitItems,
                onChanged: isReadOnly
                    ? null
                    : (val) {
                        setState(() => _selectedVermiPitNumber = val);
                      },
                validator: (v) {
                  if (_selectedVermiUnitId != null &&
                      _parse(_vermiWeightController) > 0 &&
                      v == null) {
                    return 'Please select a Vermicompost Pit';
                  }
                  return null;
                },
              );
            },
          ),
          const SizedBox(height: 10),

          // Selected Pit Live Info Card
          if (pit != null && cycle != null) ...[
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: isDark ? const Color(0xFF1E293B) : Colors.white,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: cycle.canFill
                      ? const Color(0xFF16A34A).withValues(alpha: 0.4)
                      : const Color(0xFFCBD5E1),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Pit ${pit.pitNumber} [Batch ${cycle.batch}]',
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 3,
                        ),
                        decoration: BoxDecoration(
                          color: cycle.canFill
                              ? const Color(0xFF16A34A).withValues(alpha: 0.15)
                              : Colors.grey.withValues(alpha: 0.15),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          cycle.statusLabel.isNotEmpty
                              ? cycle.statusLabel
                              : (cycle.canFill
                                    ? 'Ready for Fill'
                                    : 'Batch Waiting'),
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: cycle.canFill
                                ? const Color(0xFF16A34A)
                                : Colors.grey[700],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Current Fill: ${cycle.fillCount} of ${cycle.maxFills} fills | Cycle Accumulated Weight: ${cycle.totalWeight.toStringAsFixed(2)} kg',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white70 : const Color(0xFF475569),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    'Next Allowed Date: ${cycle.nextAllowedDate ?? cycle.targetHarvestDate ?? '-'}',
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white54 : const Color(0xFF64748B),
                    ),
                  ),
                  if (cycle.reason != null &&
                      cycle.reason!.isNotEmpty &&
                      !cycle.canFill) ...[
                    const SizedBox(height: 6),
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFEF3C7),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.info_outline,
                            size: 14,
                            color: Color(0xFFB45309),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              cycle.reason!,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Color(0xFFB45309),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                  const SizedBox(height: 8),
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                      ),
                      icon: const Icon(Icons.analytics_outlined, size: 14),
                      label: const Text(
                        'View Pit Analysis',
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        PitDetailScreen.show(
                          context,
                          pit,
                          isVermicompost: true,
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),
          ],

          // Pit Weight Entry (kg)
          TextFormField(
            controller: _vermiPitWeightController,
            readOnly: isReadOnly,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: isTamil
                  ? 'குழியில் நிரப்பப்படும் எடை (kg) *'
                  : 'Pit Weight Entry (kg) * (> 0 and <= vermicompost weight)',
              hintText: '0.00',
              suffixText: 'kg',
              filled: true,
              fillColor: isDark
                  ? const Color(0xFF1E293B)
                  : const Color(0xFFF8FAFC),
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: BorderSide(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFCBD5E1),
                ),
              ),
            ),
            onChanged: (_) => setState(() {}),
            validator: (v) {
              if (_selectedVermiUnitId != null &&
                  _parse(_vermiWeightController) > 0) {
                if (v == null || v.trim().isEmpty)
                  return 'Enter pit weight entry';
                final val = double.tryParse(v.trim());
                if (val == null) return 'Invalid number';
                if (val <= 0) return 'Must be greater than 0';
                final vWeight = _parse(_vermiWeightController);
                if (val > vWeight) {
                  return 'Cannot exceed vermicompost weight ($vWeight kg)';
                }
              }
              return null;
            },
          ),
          const SizedBox(height: 12),

          // Pit Photos
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil ? 'குழி புகைப்படங்கள்' : 'Pit Photos',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (!isReadOnly)
                IconButton(
                  tooltip: 'Take Pit Photo',
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF0F766E),
                    size: 20,
                  ),
                  onPressed: _pickVermiPitPhoto,
                ),
            ],
          ),
          if (_attachedVermiPitPhotos.isNotEmpty) ...[
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _attachedVermiPitPhotos.map((file) {
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.file(
                        file,
                        width: 64,
                        height: 64,
                        fit: BoxFit.cover,
                      ),
                    ),
                    if (!isReadOnly)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => setState(
                            () => _attachedVermiPitPhotos.remove(file),
                          ),
                          child: Container(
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
              }).toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPhotosAndRemarksCard(bool isDark, bool isTamil) {
    final existingPhotos = widget.operation?.photos ?? [];

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Photos Header
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                isTamil ? 'செயல்பாட்டு புகைப்படங்கள்' : 'Operation Photos',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
              if (!isReadOnly)
                IconButton(
                  tooltip: 'Take Photo',
                  icon: const Icon(
                    Icons.camera_alt_outlined,
                    color: Color(0xFF0F766E),
                    size: 20,
                  ),
                  onPressed: _pickPhoto,
                ),
            ],
          ),
          const SizedBox(height: 8),

          // Attached New Photos
          if (_attachedPhotos.isNotEmpty) ...[
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _attachedPhotos.map((file) {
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
                    if (!isReadOnly)
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () =>
                              setState(() => _attachedPhotos.remove(file)),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 16,
                            ),
                          ),
                        ),
                      ),
                  ],
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
          ],

          // Existing Photos (Network)
          if (existingPhotos.isNotEmpty) ...[
            const Text(
              'Existing Uploaded Photos:',
              style: TextStyle(fontSize: 11, color: Colors.grey),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: existingPhotos.map((url) {
                return SafeNetworkImage(
                  imageUrl: url,
                  width: 70,
                  height: 70,
                  fit: BoxFit.cover,
                  borderRadius: BorderRadius.circular(8),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
          ],

          // Remarks
          TextFormField(
            controller: _remarksController,
            readOnly: isReadOnly,
            maxLines: 3,
            decoration: _inputDecoration(
              isTamil ? 'குறிப்புகள் (Remarks)' : 'Remarks / Additional Notes',
              isDark,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons(bool isSubmitting, bool isDark, bool isTamil) {
    return Row(
      children: [
        // Reset
        Expanded(
          flex: 1,
          child: OutlinedButton(
            onPressed: isSubmitting ? null : _resetForm,
            style: OutlinedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: Text(isTamil ? 'மீட்டமைக்க' : 'Reset'),
          ),
        ),
        const SizedBox(width: 12),

        // Save Operation
        Expanded(
          flex: 2,
          child: ElevatedButton.icon(
            onPressed: isSubmitting ? null : _submit,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF16A34A),
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            icon: isSubmitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.check_circle_outline, size: 20),
            label: Text(
              isEdit
                  ? (isTamil ? 'புதுப்பிக்க' : 'Update Operation')
                  : (isTamil ? 'செயல்பாட்டை சேமிக்க' : 'Save Operation'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ),
        ),
      ],
    );
  }

  InputDecoration _inputDecoration(String label, bool isDark) {
    return InputDecoration(
      labelText: label,
      labelStyle: TextStyle(
        fontSize: 12,
        color: isDark ? Colors.white70 : Colors.grey[700],
      ),
      filled: true,
      fillColor: isReadOnly
          ? (isDark ? const Color(0xFF111827) : const Color(0xFFE5E7EB))
          : (isDark ? const Color(0xFF1E293B) : Colors.white),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFCBD5E1),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFCBD5E1),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(10),
        borderSide: const BorderSide(color: Color(0xFF0F766E), width: 1.5),
      ),
    );
  }
}
