import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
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
import '../../../dumpsites/domain/entities/dumpsite_entity.dart';
import '../../../dumpsites/domain/repositories/dumpsite_repository.dart';
import '../../domain/entities/door_to_door_entity.dart';
import '../../domain/repositories/door_to_door_repository.dart';
import '../bloc/door_to_door_bloc.dart';

class AddDoorToDoorSheet extends StatefulWidget {
  final DoorToDoorEntity? editItem;

  const AddDoorToDoorSheet({super.key, this.editItem});

  bool get isEdit => editItem != null;

  static Future<bool?> show(
    BuildContext context, {
    DoorToDoorEntity? editItem,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<ConfigBloc>()),
            BlocProvider.value(value: context.read<DoorToDoorBloc>()),
          ],
          child: AddDoorToDoorSheet(editItem: editItem),
        ),
      ),
    );
  }

  @override
  State<AddDoorToDoorSheet> createState() => _AddDoorToDoorSheetState();
}

class _AddDoorToDoorSheetState extends State<AddDoorToDoorSheet> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  // Location Hierarchy
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  final _habitationController = TextEditingController();
  final _streetController = TextEditingController();

  // Vehicle & Team Details
  List<DoorToDoorVehicle> _vehicles = [];
  bool _isLoadingVehicles = false;
  String? _selectedVehicleNumber;
  dynamic _selectedDriverId;
  String? _selectedDriverName;
  final Set<dynamic> _selectedWorkerIds = <dynamic>{};
  final List<String> _assignedWorkerNames = [];

  // Collection Details
  DateTime _collectionDate = DateTime.now();
  late TextEditingController _dateController;
  final _weightController = TextEditingController();
  final _commercialCountController = TextEditingController();
  final _residentialHouseCountController = TextEditingController();
  static const List<ConfigStatusItem> _fallbackOperationStatuses = [
    ConfigStatusItem(key: 'open', value: 'Open'),
    ConfigStatusItem(key: 'close', value: 'Close'),
  ];
  String _operationalStatus = 'open';

  // Unit Operations Mapping (Compost / Segregation Shed / Dump Site)
  String _operationTargetType = 'segregation_shed';

  List<DoorToDoorCompostUnitOperation> _compostOperations = [];
  bool _isLoadingCompostUnits = false;
  dynamic _selectedCompostUnitId;

  List<DoorToDoorSegregationShedOperation> _shedOperations = [];
  bool _isLoadingShedUnits = false;
  dynamic _selectedShedUnitId;

  List<DumpsiteEntity> _dumpsites = [];
  bool _isLoadingDumpsites = false;
  dynamic _selectedDumpsiteId;

  // Habitations & Streets Dropdowns
  List<DoorToDoorHabitation> _habitations = [];
  bool _isLoadingHabitations = false;
  String? _selectedHabitationCode;

  List<DoorToDoorStreet> _streets = [];
  bool _isLoadingStreets = false;
  String? _selectedStreetCode;

  // Photo Uploads
  final List<File> _photos = [];

  bool _initialized = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final edit = widget.editItem;
    if (edit != null) {
      _selectedDistrictCode = edit.districtCode;
      _selectedBlockCode = edit.blockCode;
      _selectedPanchayatCode = edit.panchayatCode;
      _selectedHabitationCode = edit.habitationCode;
      _selectedStreetCode = edit.streetCode;
      _selectedVehicleNumber = edit.vehicleNumber;
      _selectedDriverId = edit.driver;
      if (edit.driver != null) {
        _selectedDriverName = edit.driver.toString();
      }
      for (final tm in edit.teamMembers) {
        final parsed = int.tryParse(tm) ?? tm;
        _selectedWorkerIds.add(parsed);
      }
      _weightController.text = edit.weight;
      if (edit.commercialCount != null) {
        _commercialCountController.text = edit.commercialCount.toString();
      }
      if (edit.residentialHouseCount != null) {
        _residentialHouseCountController.text =
            edit.residentialHouseCount.toString();
      }
      _selectedCompostUnitId = edit.compostUnitId;
      _selectedShedUnitId = edit.shedUnitId;
      if (edit.shedUnitId != null && edit.shedUnitId.toString().isNotEmpty) {
        _operationTargetType = 'segregation_shed';
      } else if (edit.compostUnitId != null &&
          edit.compostUnitId.toString().isNotEmpty) {
        _operationTargetType = 'compost';
      }
      _operationalStatus = edit.status?.toLowerCase() == 'close'
          ? 'close'
          : (edit.status ?? 'open');
      final parsedDate = DateTime.tryParse(edit.collectionDate);
      if (parsedDate != null) {
        _collectionDate = parsedDate;
      }
    }
    _dateController = TextEditingController(
      text: DateFormat('dd-MM-yyyy').format(_collectionDate),
    );
    _fetchCompostUnitOperations();
    _fetchSegregationShedUnitOperations();
    _fetchDumpsites();
  }

  Future<void> _fetchCompostUnitOperations() async {
    setState(() => _isLoadingCompostUnits = true);
    final repo = di.sl<DoorToDoorRepository>();
    final res = await repo.getCompostUnitOperations();
    if (!mounted) return;
    if (res is Success<List<DoorToDoorCompostUnitOperation>>) {
      setState(() {
        _isLoadingCompostUnits = false;
        _compostOperations = res.data;
      });
    } else {
      setState(() => _isLoadingCompostUnits = false);
    }
  }

  Future<void> _fetchDumpsites() async {
    setState(() => _isLoadingDumpsites = true);
    final repo = di.sl<DumpsiteRepository>();
    final res = await repo.getDumpsites(
      districtCode: _selectedDistrictCode,
      blockCode: _selectedBlockCode,
      panchayatCode: _selectedPanchayatCode,
    );
    if (!mounted) return;
    if (res is Success<List<DumpsiteEntity>>) {
      setState(() {
        _isLoadingDumpsites = false;
        _dumpsites = res.data;
      });
    } else {
      setState(() => _isLoadingDumpsites = false);
    }
  }

  List<DoorToDoorCompostUnit> _getFilteredCompostUnits(AppConfigModel? config) {
    final List<DoorToDoorCompostUnit> units = [];
    final Set<String> seenIds = {};

    for (final op in _compostOperations) {
      final bool matchesBlock =
          _selectedBlockCode == null ||
          _selectedBlockCode!.isEmpty ||
          op.blockCode.toLowerCase() == _selectedBlockCode!.toLowerCase() ||
          (op.compostUnit?.blockCode != null &&
              op.compostUnit!.blockCode!.toLowerCase() ==
                  _selectedBlockCode!.toLowerCase());

      final bool matchesPanchayat =
          _selectedPanchayatCode == null ||
          _selectedPanchayatCode!.isEmpty ||
          op.panchayatCode.toLowerCase() ==
              _selectedPanchayatCode!.toLowerCase() ||
          (op.compostUnit?.panchayatCode != null &&
              op.compostUnit!.panchayatCode!.toLowerCase() ==
                  _selectedPanchayatCode!.toLowerCase());

      if (matchesBlock && matchesPanchayat) {
        final u = op.compostUnit;
        if (u != null) {
          final key = (u.id ?? u.compostUnitCode).toString();
          if (key.isNotEmpty && !seenIds.contains(key)) {
            seenIds.add(key);
            units.add(u);
          }
        } else if (op.compostUnitId != null) {
          final key = op.compostUnitId.toString();
          if (!seenIds.contains(key)) {
            seenIds.add(key);
            units.add(
              DoorToDoorCompostUnit(
                id: op.compostUnitId,
                compostUnitCode: key,
                compostName: 'Compost Unit #$key',
                blockCode: op.blockCode,
                panchayatCode: op.panchayatCode,
                districtCode: op.districtCode,
              ),
            );
          }
        }
      }
    }

    if (units.isEmpty && config != null) {
      for (final cu in config.compostUnits) {
        final bool matchesBlock =
            _selectedBlockCode == null ||
            _selectedBlockCode!.isEmpty ||
            cu.blockCode.isEmpty ||
            cu.blockCode.toLowerCase() == _selectedBlockCode!.toLowerCase();

        final bool matchesPanchayat =
            _selectedPanchayatCode == null ||
            _selectedPanchayatCode!.isEmpty ||
            cu.panchayatCode.isEmpty ||
            cu.panchayatCode.toLowerCase() ==
                _selectedPanchayatCode!.toLowerCase();

        if (matchesBlock && matchesPanchayat) {
          final key = (cu.id ?? cu.compostUnitId).toString();
          if (key.isNotEmpty && !seenIds.contains(key)) {
            seenIds.add(key);
            units.add(
              DoorToDoorCompostUnit(
                id: cu.id,
                compostUnitCode: cu.compostUnitId,
                compostName: cu.compostName,
                blockCode: cu.blockCode,
                panchayatCode: cu.panchayatCode,
                districtCode: cu.districtCode,
                status: cu.status,
              ),
            );
          }
        }
      }
    }

    return units;
  }

  List<DumpsiteEntity> _getFilteredDumpsites() {
    return _dumpsites.where((d) {
      final matchesBlock =
          _selectedBlockCode == null ||
          _selectedBlockCode!.isEmpty ||
          d.blockCode == null ||
          d.blockCode!.isEmpty ||
          d.blockCode!.toLowerCase() == _selectedBlockCode!.toLowerCase();
      final matchesPanchayat =
          _selectedPanchayatCode == null ||
          _selectedPanchayatCode!.isEmpty ||
          d.panchayatCode == null ||
          d.panchayatCode!.isEmpty ||
          d.panchayatCode!.toLowerCase() ==
              _selectedPanchayatCode!.toLowerCase();
      return matchesBlock && matchesPanchayat;
    }).toList();
  }

  Future<void> _fetchSegregationShedUnitOperations() async {
    setState(() => _isLoadingShedUnits = true);
    final repo = di.sl<DoorToDoorRepository>();
    final res = await repo.getSegregationShedUnitOperations(
      districtCode: _selectedDistrictCode,
      blockCode: _selectedBlockCode,
      panchayatCode: _selectedPanchayatCode,
    );
    if (!mounted) return;
    if (res is Success<List<DoorToDoorSegregationShedOperation>>) {
      setState(() {
        _isLoadingShedUnits = false;
        _shedOperations = res.data;
      });
    } else {
      setState(() => _isLoadingShedUnits = false);
    }
  }

  List<DoorToDoorSegregationShedUnit> _getFilteredShedUnits(
    AppConfigModel? config,
  ) {
    final List<DoorToDoorSegregationShedUnit> units = [];
    final Set<String> seenIds = {};

    for (final op in _shedOperations) {
      final bool matchesBlock =
          _selectedBlockCode == null ||
          _selectedBlockCode!.isEmpty ||
          op.blockCode.toLowerCase() == _selectedBlockCode!.toLowerCase() ||
          (op.shedUnit?.blockCode != null &&
              op.shedUnit!.blockCode!.toLowerCase() ==
                  _selectedBlockCode!.toLowerCase());

      final bool matchesPanchayat =
          _selectedPanchayatCode == null ||
          _selectedPanchayatCode!.isEmpty ||
          op.panchayatCode.toLowerCase() ==
              _selectedPanchayatCode!.toLowerCase() ||
          (op.shedUnit?.panchayatCode != null &&
              op.shedUnit!.panchayatCode!.toLowerCase() ==
                  _selectedPanchayatCode!.toLowerCase());

      if (matchesBlock && matchesPanchayat) {
        final u = op.shedUnit;
        if (u != null) {
          final key = (u.id ?? u.shedUnitCode).toString();
          if (key.isNotEmpty && !seenIds.contains(key)) {
            seenIds.add(key);
            units.add(u);
          }
        } else if (op.shedUnitId != null) {
          final key = op.shedUnitId.toString();
          if (!seenIds.contains(key)) {
            seenIds.add(key);
            units.add(
              DoorToDoorSegregationShedUnit(
                id: op.shedUnitId,
                shedUnitCode: key,
                shedName: 'Segregation Shed #$key',
                blockCode: op.blockCode,
                panchayatCode: op.panchayatCode,
                districtCode: op.districtCode,
              ),
            );
          }
        }
      }
    }

    if (units.isEmpty && config != null) {
      for (final su in config.scshUnits) {
        final bool matchesBlock =
            _selectedBlockCode == null ||
            _selectedBlockCode!.isEmpty ||
            su.blockCode.isEmpty ||
            su.blockCode.toLowerCase() == _selectedBlockCode!.toLowerCase();

        final bool matchesPanchayat =
            _selectedPanchayatCode == null ||
            _selectedPanchayatCode!.isEmpty ||
            su.panchayatCode.isEmpty ||
            su.panchayatCode.toLowerCase() ==
                _selectedPanchayatCode!.toLowerCase();

        if (matchesBlock && matchesPanchayat) {
          final key = (su.id ?? su.shedUnitId).toString();
          if (key.isNotEmpty && !seenIds.contains(key)) {
            seenIds.add(key);
            units.add(
              DoorToDoorSegregationShedUnit(
                id: su.id,
                shedUnitCode: su.shedUnitId,
                shedName: su.shedName,
                blockCode: su.blockCode,
                panchayatCode: su.panchayatCode,
                districtCode: su.districtCode,
                status: su.status,
              ),
            );
          }
        }
      }
    }

    return units;
  }

  @override
  void dispose() {
    _dateController.dispose();
    _weightController.dispose();
    _commercialCountController.dispose();
    _residentialHouseCountController.dispose();
    _habitationController.dispose();
    _streetController.dispose();
    super.dispose();
  }

  void _initializeDefaults(AppConfigModel? config) {
    if (_initialized || config == null) return;
    _initialized = true;

    if (widget.isEdit) {
      if (_selectedPanchayatCode != null) {
        final panchayats = config.panchayats;
        final matching = panchayats.where(
          (p) => p.panchayatCode == _selectedPanchayatCode,
        );
        final panchayatId = matching.isNotEmpty
            ? matching.first.effectiveId
            : _selectedPanchayatCode;
        _loadEditDropdowns(panchayatId);
      }
      return;
    }

    if (config.districts.isNotEmpty) {
      _selectedDistrictCode = config.districts.first.districtCode;
      final matchingBlocks = config.blocks
          .where((b) => b.districtCode == _selectedDistrictCode)
          .toList();
      if (matchingBlocks.isNotEmpty) {
        _selectedBlockCode = matchingBlocks.first.blockCode;
        final matchingPanchayats = config.panchayats
            .where((p) => p.blockCode == _selectedBlockCode)
            .toList();
        if (matchingPanchayats.isNotEmpty) {
          _selectedPanchayatCode = matchingPanchayats.first.panchayatCode;
        }
      }
    }

    if (_selectedPanchayatCode != null) {
      _fetchHabitationsForPanchayatCode(_selectedPanchayatCode, config);
    }

    if (config.operationStatus.isNotEmpty) {
      final exists = config.operationStatus.any(
        (s) => s.key == _operationalStatus,
      );
      if (!exists) {
        _operationalStatus = config.operationStatus.first.key;
      }
    }
  }

  Future<void> _loadEditDropdowns(dynamic panchayatId) async {
    final repo = di.sl<DoorToDoorRepository>();
    if (panchayatId != null) {
      final habRes = await repo.getHabitations(panchayatId);
      if (mounted && habRes is Success<List<DoorToDoorHabitation>>) {
        setState(() => _habitations = habRes.data);
      }
    }
    if (_selectedHabitationCode != null &&
        _selectedHabitationCode!.isNotEmpty) {
      final strRes = await repo.getStreets(_selectedHabitationCode!);
      if (mounted && strRes is Success<List<DoorToDoorStreet>>) {
        setState(() => _streets = strRes.data);
      }
    }
    final streetCode = (_selectedStreetCode ?? '').trim();
    if (_selectedDistrictCode != null &&
        _selectedBlockCode != null &&
        _selectedPanchayatCode != null &&
        streetCode.isNotEmpty) {
      final vehRes = await repo.getVehicles(
        districtCode: _selectedDistrictCode!,
        blockCode: _selectedBlockCode!,
        panchayatCode: _selectedPanchayatCode!,
        streetCode: streetCode,
      );
      if (mounted && vehRes is Success<List<DoorToDoorVehicle>>) {
        setState(() {
          _vehicles = vehRes.data;
        });
      }
    }
  }

  void _fetchHabitationsForPanchayatCode(
    String? panchayatCode,
    AppConfigModel? config,
  ) {
    if (panchayatCode == null) return;
    final panchayats = config?.panchayats ?? [];
    final matching = panchayats.where((p) => p.panchayatCode == panchayatCode);
    final panchayatId = matching.isNotEmpty
        ? matching.first.effectiveId
        : panchayatCode;
    _fetchHabitations(panchayatId);
  }

  Future<void> _fetchHabitations(dynamic panchayatId) async {
    if (panchayatId == null || panchayatId.toString().isEmpty) return;
    setState(() {
      _isLoadingHabitations = true;
      _habitations = [];
      _selectedHabitationCode = null;
      _streets = [];
      _selectedStreetCode = null;
      _vehicles = [];
      _selectedVehicleNumber = null;
      _selectedDriverId = null;
      _selectedDriverName = null;
      _selectedWorkerIds.clear();
      _assignedWorkerNames.clear();
      _habitationController.clear();
      _streetController.clear();
    });

    final repo = di.sl<DoorToDoorRepository>();
    final res = await repo.getHabitations(panchayatId);

    if (!mounted) return;
    if (res is Success<List<DoorToDoorHabitation>>) {
      setState(() {
        _isLoadingHabitations = false;
        _habitations = res.data;
        if (_habitations.isNotEmpty) {
          _selectedHabitationCode = _habitations.first.habitationCode;
          _habitationController.text = _selectedHabitationCode!;
          _fetchStreets(_selectedHabitationCode!);
        }
      });
    } else {
      setState(() {
        _isLoadingHabitations = false;
      });
    }
  }

  Future<void> _fetchStreets(String habitationCode) async {
    if (habitationCode.isEmpty) return;
    setState(() {
      _isLoadingStreets = true;
      _streets = [];
      _selectedStreetCode = null;
      _vehicles = [];
      _selectedVehicleNumber = null;
      _selectedDriverId = null;
      _selectedDriverName = null;
      _selectedWorkerIds.clear();
      _assignedWorkerNames.clear();
      _streetController.clear();
    });

    final repo = di.sl<DoorToDoorRepository>();
    final res = await repo.getStreets(habitationCode);

    if (!mounted) return;
    if (res is Success<List<DoorToDoorStreet>>) {
      setState(() {
        _isLoadingStreets = false;
        _streets = res.data;
        if (_streets.isNotEmpty) {
          _selectedStreetCode = _streets.first.streetCode;
          _streetController.text = _selectedStreetCode!;
          _fetchVehicles();
        }
      });
    } else {
      setState(() {
        _isLoadingStreets = false;
      });
    }
  }

  Future<void> _fetchVehicles() async {
    final streetCode = (_selectedStreetCode ?? _streetController.text).trim();
    if (_selectedDistrictCode == null ||
        _selectedBlockCode == null ||
        _selectedPanchayatCode == null ||
        streetCode.isEmpty) {
      setState(() {
        _vehicles = [];
        _selectedVehicleNumber = null;
        _selectedDriverId = null;
        _selectedDriverName = null;
        _selectedWorkerIds.clear();
        _assignedWorkerNames.clear();
      });
      return;
    }

    setState(() {
      _isLoadingVehicles = true;
      _vehicles = [];
      _selectedVehicleNumber = null;
      _selectedDriverId = null;
      _selectedDriverName = null;
      _selectedWorkerIds.clear();
      _assignedWorkerNames.clear();
    });

    final repo = di.sl<DoorToDoorRepository>();
    final res = await repo.getVehicles(
      districtCode: _selectedDistrictCode ?? '',
      blockCode: _selectedBlockCode ?? '',
      panchayatCode: _selectedPanchayatCode ?? '',
      streetCode: streetCode,
    );

    if (!mounted) return;
    if (res is Success<List<DoorToDoorVehicle>>) {
      setState(() {
        _isLoadingVehicles = false;
        _vehicles = res.data;
        if (_vehicles.isNotEmpty) {
          _onVehicleSelected(_vehicles.first.vehicleNumber);
        }
      });
    } else {
      setState(() => _isLoadingVehicles = false);
    }
  }

  void _onVehicleSelected(String? vehicleNumber) {
    if (vehicleNumber == null || vehicleNumber.isEmpty) {
      setState(() {
        _selectedVehicleNumber = null;
        _selectedDriverId = null;
        _selectedDriverName = null;
        _selectedWorkerIds.clear();
        _assignedWorkerNames.clear();
      });
      return;
    }

    final matched = _vehicles.where((v) => v.vehicleNumber == vehicleNumber);
    if (matched.isNotEmpty) {
      final v = matched.first;
      setState(() {
        _selectedVehicleNumber = vehicleNumber;
        _selectedDriverId = v.driverId?.toString();
        _selectedDriverName =
            v.driverName ??
            (v.driverId != null ? 'Driver #${v.driverId}' : null);
        _selectedWorkerIds.clear();
        _selectedWorkerIds.addAll(v.teamMemberIds);
        _assignedWorkerNames.clear();
        _assignedWorkerNames.addAll(v.teamMemberNames);
      });
    } else {
      setState(() {
        _selectedVehicleNumber = vehicleNumber;
        _selectedDriverId = null;
        _selectedDriverName = null;
        _selectedWorkerIds.clear();
        _assignedWorkerNames.clear();
      });
    }
  }

  void _resetForm(AppConfigModel? config) {
    setState(() {
      _initialized = false;
      _vehicles.clear();
      _selectedVehicleNumber = null;
      _selectedDriverId = null;
      _selectedDriverName = null;
      _selectedWorkerIds.clear();
      _assignedWorkerNames.clear();
      _weightController.clear();
      _commercialCountController.clear();
      _residentialHouseCountController.clear();
      _habitationController.clear();
      _streetController.clear();
      _habitations.clear();
      _streets.clear();
      _selectedHabitationCode = null;
      _selectedStreetCode = null;
      _selectedCompostUnitId = null;
      _selectedShedUnitId = null;
      _selectedDumpsiteId = null;
      _operationTargetType = 'segregation_shed';
      _operationalStatus = (config != null && config.operationStatus.isNotEmpty)
          ? config.operationStatus.first.key
          : 'open';
      _photos.clear();
      _collectionDate = DateTime.now();
      _dateController.text = DateFormat('dd-MM-yyyy').format(_collectionDate);
      _initializeDefaults(config);
    });
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _collectionDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (picked != null) {
      setState(() {
        _collectionDate = picked;
        _dateController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  Future<void> _pickPhoto([ImageSource? _]) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Door-to-Door Collection Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        _photos.add(photo);
      });
    }
  }

  Future<void> _submitForm(AppConfigModel? config) async {
    if (!_formKey.currentState!.validate()) return;

    if (_selectedDistrictCode == null ||
        _selectedBlockCode == null ||
        _selectedPanchayatCode == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select complete location hierarchy'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedVehicleNumber == null || _selectedVehicleNumber!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a vehicle number'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final dynamic compostUnitVal = _operationTargetType == 'compost' &&
            _selectedCompostUnitId != null &&
            _selectedCompostUnitId.toString().isNotEmpty
        ? (int.tryParse(_selectedCompostUnitId.toString()) ??
              _selectedCompostUnitId)
        : null;
    final dynamic shedUnitVal = _operationTargetType == 'segregation_shed' &&
            _selectedShedUnitId != null &&
            _selectedShedUnitId.toString().isNotEmpty
        ? (int.tryParse(_selectedShedUnitId.toString()) ?? _selectedShedUnitId)
        : null;
    final dynamic dumpsiteVal = _operationTargetType == 'dumpsite' &&
            _selectedDumpsiteId != null &&
            _selectedDumpsiteId.toString().isNotEmpty
        ? (int.tryParse(_selectedDumpsiteId.toString()) ?? _selectedDumpsiteId)
        : null;

    if (compostUnitVal == null && shedUnitVal == null && dumpsiteVal == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a Compost Unit, Segregation Shed Unit, or Dump Site.',
          ),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    final weightNum = double.tryParse(_weightController.text.trim()) ?? 0.0;
    final commercialCountVal =
        _commercialCountController.text.trim().isNotEmpty
            ? int.tryParse(_commercialCountController.text.trim())
            : null;
    final residentialHouseCountVal =
        _residentialHouseCountController.text.trim().isNotEmpty
            ? int.tryParse(_residentialHouseCountController.text.trim())
            : null;
    final habitationVal =
        (_selectedHabitationCode ?? _habitationController.text).trim();
    final streetVal = (_selectedStreetCode ?? _streetController.text).trim();
    final driverVal = _selectedDriverId?.toString() ?? '';
    final teamMembersList = _selectedWorkerIds
        .map((id) => id.toString())
        .toList();

    final repo = di.sl<DoorToDoorRepository>();
    final Result<Map<String, dynamic>> result;
    if (widget.isEdit) {
      result = await repo.updateDoorToDoorCollection(
        id: widget.editItem!.id,
        districtCode: _selectedDistrictCode ?? '',
        blockCode: _selectedBlockCode ?? '',
        panchayatCode: _selectedPanchayatCode ?? '',
        habitationCode: habitationVal,
        streetCode: streetVal,
        vehicleNumber: _selectedVehicleNumber ?? '',
        driver: driverVal,
        teamMembers: teamMembersList,
        collectionDate: DateFormat('yyyy-MM-dd').format(_collectionDate),
        weight: weightNum,
        operationTargetType: _operationTargetType,
        compostUnitId: compostUnitVal,
        shedUnitId: shedUnitVal,
        dumpsiteId: dumpsiteVal,
        status: _operationalStatus,
        commercialCount: commercialCountVal,
        residentialHouseCount: residentialHouseCountVal,
        photosFiles: _photos,
      );
    } else {
      result = await repo.createDoorToDoorCollection(
        districtCode: _selectedDistrictCode ?? '',
        blockCode: _selectedBlockCode ?? '',
        panchayatCode: _selectedPanchayatCode ?? '',
        habitationCode: habitationVal,
        streetCode: streetVal,
        vehicleNumber: _selectedVehicleNumber ?? '',
        driver: driverVal,
        teamMembers: teamMembersList,
        collectionDate: DateFormat('yyyy-MM-dd').format(_collectionDate),
        weight: weightNum,
        operationalStatus: _operationalStatus,
        operationTargetType: _operationTargetType,
        compostUnitId: compostUnitVal,
        shedUnitId: shedUnitVal,
        dumpsiteId: dumpsiteVal,
        commercialCount: commercialCountVal,
        residentialHouseCount: residentialHouseCountVal,
        photosFiles: _photos,
      );
    }

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result is Success<Map<String, dynamic>>) {
      final msg =
          result.data['message']?.toString() ??
          'Door to Door Collection saved successfully!';
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AppColors.completed),
      );
      context.read<DoorToDoorBloc>().add(
        const LoadDoorToDoorListRequested(refresh: true),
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

    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    if (!_initialized && config != null) {
      _initializeDefaults(config);
    }

    final districts = config?.districts ?? [];
    final matchingBlocks =
        config?.blocks
            .where((b) => b.districtCode == _selectedDistrictCode)
            .toList() ??
        [];
    final matchingPanchayats =
        config?.panchayats
            .where((p) => p.blockCode == _selectedBlockCode)
            .toList() ??
        [];
    final vehicles = config?.vehicles ?? [];

    final operationStatuses =
        (config != null && config.operationStatus.isNotEmpty)
        ? config.operationStatus
        : _fallbackOperationStatuses;

    if (!operationStatuses.any((s) => s.key == _operationalStatus)) {
      if (operationStatuses.isNotEmpty) {
        _operationalStatus = operationStatuses.first.key;
      }
    }

    final filteredCompostUnits = _getFilteredCompostUnits(config);
    String? selectedCompostUnitVal;
    if (_selectedCompostUnitId != null) {
      final match = filteredCompostUnits.where(
        (u) =>
            (u.id ?? u.compostUnitCode).toString() ==
            _selectedCompostUnitId.toString(),
      );
      if (match.isNotEmpty) {
        selectedCompostUnitVal =
            (match.first.id ?? match.first.compostUnitCode).toString();
      }
    }
    if (selectedCompostUnitVal == null && filteredCompostUnits.isNotEmpty) {
      selectedCompostUnitVal =
          (filteredCompostUnits.first.id ??
                  filteredCompostUnits.first.compostUnitCode)
              .toString();
      _selectedCompostUnitId =
          filteredCompostUnits.first.id ??
          filteredCompostUnits.first.compostUnitCode;
    }

    final filteredShedUnits = _getFilteredShedUnits(config);

    String? selectedShedUnitVal;
    if (_selectedShedUnitId != null) {
      final match = filteredShedUnits.where(
        (u) =>
            (u.id ?? u.shedUnitCode).toString() ==
            _selectedShedUnitId.toString(),
      );
      if (match.isNotEmpty) {
        selectedShedUnitVal = (match.first.id ?? match.first.shedUnitCode)
            .toString();
      }
    }
    if (selectedShedUnitVal == null && filteredShedUnits.isNotEmpty) {
      selectedShedUnitVal =
          (filteredShedUnits.first.id ?? filteredShedUnits.first.shedUnitCode)
              .toString();
      _selectedShedUnitId =
          filteredShedUnits.first.id ?? filteredShedUnits.first.shedUnitCode;
    }

    final filteredDumpsites = _getFilteredDumpsites();
    String? selectedDumpsiteVal;
    if (_selectedDumpsiteId != null) {
      final match = filteredDumpsites.where(
        (d) => (d.id ?? d.code).toString() == _selectedDumpsiteId.toString(),
      );
      if (match.isNotEmpty) {
        selectedDumpsiteVal =
            (match.first.id ?? match.first.code).toString();
      }
    }
    if (selectedDumpsiteVal == null && filteredDumpsites.isNotEmpty) {
      selectedDumpsiteVal =
          (filteredDumpsites.first.id ?? filteredDumpsites.first.code)
              .toString();
      _selectedDumpsiteId =
          filteredDumpsites.first.id ?? filteredDumpsites.first.code;
    }

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          tooltip: isTamil ? 'பின்னே' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.isEdit
                  ? (isTamil
                        ? 'கதவு தோறும் சேகரிப்பைத் திருத்து'
                        : 'Edit Door to Door Collection')
                  : (isTamil
                        ? 'வீட்டுக்கு வீடு கழிவு சேகரிப்பு'
                        : 'Door to Door Collection'),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            Text(
              isTamil
                  ? 'கழிவு சேகரிப்பு மேலாண்மை'
                  : 'Waste Collection Management',
              style: const TextStyle(fontSize: 12, color: Colors.white70),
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
              // 1. Location Hierarchy Card
              _buildCardContainer(
                title: isTamil ? 'இருப்பிட படிநிலை' : 'Location Hierarchy',
                icon: Icons.location_on_outlined,
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // District, Block, Panchayat
                    _buildFieldLabel('District Name *', isDark),
                    _buildDropdown<String>(
                      value: _selectedDistrictCode,
                      hint: '-- Choose District --',
                      isDark: isDark,
                      items: districts.map((d) {
                        return DropdownMenuItem(
                          value: d.districtCode,
                          child: Text('${d.getName(lang)} (${d.districtCode})'),
                        );
                      }).toList(),
                      onChanged: (val) {
                        setState(() {
                          _selectedDistrictCode = val;
                          final blocks =
                              config?.blocks
                                  .where((b) => b.districtCode == val)
                                  .toList() ??
                              [];
                          _selectedBlockCode = blocks.isNotEmpty
                              ? blocks.first.blockCode
                              : null;
                          final panchayats =
                              config?.panchayats
                                  .where(
                                    (p) => p.blockCode == _selectedBlockCode,
                                  )
                                  .toList() ??
                              [];
                          _selectedPanchayatCode = panchayats.isNotEmpty
                              ? panchayats.first.panchayatCode
                              : null;
                          _selectedCompostUnitId = null;
                          _selectedShedUnitId = null;
                          _selectedDumpsiteId = null;
                        });
                        _fetchHabitationsForPanchayatCode(
                          _selectedPanchayatCode,
                          config,
                        );
                        _fetchSegregationShedUnitOperations();
                        _fetchDumpsites();
                      },
                    ),
                    const SizedBox(height: 14),

                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Block Name *', isDark),
                              _buildDropdown<String>(
                                value: _selectedBlockCode,
                                hint: '-- Choose Block --',
                                isDark: isDark,
                                items: matchingBlocks.map((b) {
                                  return DropdownMenuItem(
                                    value: b.blockCode,
                                    child: Text(
                                      '${b.getName(lang)} (${b.blockCode})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  setState(() {
                                    _selectedBlockCode = val;
                                    final panchayats =
                                        config?.panchayats
                                            .where((p) => p.blockCode == val)
                                            .toList() ??
                                        [];
                                    _selectedPanchayatCode =
                                        panchayats.isNotEmpty
                                        ? panchayats.first.panchayatCode
                                        : null;
                                    _selectedCompostUnitId = null;
                                    _selectedShedUnitId = null;
                                    _selectedDumpsiteId = null;
                                  });
                                  _fetchHabitationsForPanchayatCode(
                                    _selectedPanchayatCode,
                                    config,
                                  );
                                  _fetchSegregationShedUnitOperations();
                                  _fetchDumpsites();
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Panchayat Name *', isDark),
                              _buildDropdown<String>(
                                value: _selectedPanchayatCode,
                                hint: '-- Choose Panchayat --',
                                isDark: isDark,
                                items: matchingPanchayats.map((p) {
                                  return DropdownMenuItem(
                                    value: p.panchayatCode,
                                    child: Text(
                                      '${p.getName(lang)} (${p.panchayatCode})',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  setState(() {
                                    _selectedPanchayatCode = val;
                                    _selectedCompostUnitId = null;
                                    _selectedShedUnitId = null;
                                    _selectedDumpsiteId = null;
                                  });
                                  _fetchHabitationsForPanchayatCode(
                                    val,
                                    config,
                                  );
                                  _fetchSegregationShedUnitOperations();
                                  _fetchDumpsites();
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // Habitation & Street dropdowns
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  _buildFieldLabel(
                                    isTamil
                                        ? 'குடியிருப்பு (Habitation)'
                                        : 'Habitation',
                                    isDark,
                                  ),
                                  if (_isLoadingHabitations) ...[
                                    const SizedBox(width: 6),
                                    SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (_habitations.isNotEmpty)
                                _buildDropdown<String>(
                                  value: _selectedHabitationCode,
                                  hint: '-- Choose Habitation --',
                                  isDark: isDark,
                                  items: _habitations.map((h) {
                                    return DropdownMenuItem(
                                      value: h.habitationCode,
                                      child: Text(
                                        '${h.getName(lang)} (${h.habitationCode})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedHabitationCode = val;
                                      _habitationController.text = val ?? '';
                                    });
                                    if (val != null) {
                                      _fetchStreets(val);
                                    }
                                  },
                                )
                              else
                                TextFormField(
                                  controller: _habitationController,
                                  decoration: _inputDecoration(
                                    hint: _isLoadingHabitations
                                        ? (isTamil
                                              ? 'ஏற்றுகிறது...'
                                              : 'Loading habitations...')
                                        : '-- Choose Habitation --',
                                    isDark: isDark,
                                    suffixIcon: IconButton(
                                      icon: const Icon(Icons.refresh, size: 18),
                                      tooltip: 'Fetch Habitations',
                                      onPressed: () =>
                                          _fetchHabitationsForPanchayatCode(
                                            _selectedPanchayatCode,
                                            config,
                                          ),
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
                              Row(
                                children: [
                                  _buildFieldLabel(
                                    isTamil ? 'தெரு (Street)' : 'Street',
                                    isDark,
                                  ),
                                  if (_isLoadingStreets) ...[
                                    const SizedBox(width: 6),
                                    SizedBox(
                                      width: 12,
                                      height: 12,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                              if (_streets.isNotEmpty)
                                _buildDropdown<String>(
                                  value: _selectedStreetCode,
                                  hint: '-- Choose Street --',
                                  isDark: isDark,
                                  items: _streets.map((s) {
                                    return DropdownMenuItem(
                                      value: s.streetCode,
                                      child: Text(
                                        '${s.getName(lang)} (${s.streetCode})',
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    );
                                  }).toList(),
                                  onChanged: (val) {
                                    setState(() {
                                      _selectedStreetCode = val;
                                      _streetController.text = val ?? '';
                                    });
                                    if (val != null && val.isNotEmpty) {
                                      _fetchVehicles();
                                    } else {
                                      setState(() {
                                        _vehicles.clear();
                                        _selectedVehicleNumber = null;
                                        _selectedDriverId = null;
                                        _selectedDriverName = null;
                                        _selectedWorkerIds.clear();
                                        _assignedWorkerNames.clear();
                                      });
                                    }
                                  },
                                )
                              else
                                TextFormField(
                                  controller: _streetController,
                                  onChanged: (val) {
                                    if (val.trim().isNotEmpty) {
                                      _fetchVehicles();
                                    }
                                  },
                                  decoration: _inputDecoration(
                                    hint: _isLoadingStreets
                                        ? (isTamil
                                              ? 'ஏற்றுகிறது...'
                                              : 'Loading streets...')
                                        : '-- Choose Street --',
                                    isDark: isDark,
                                    suffixIcon: _selectedHabitationCode != null
                                        ? IconButton(
                                            icon: const Icon(
                                              Icons.refresh,
                                              size: 18,
                                            ),
                                            tooltip: 'Fetch Streets',
                                            onPressed: () => _fetchStreets(
                                              _selectedHabitationCode!,
                                            ),
                                          )
                                        : null,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2. Vehicle & Team Details Card
              _buildCardContainer(
                title: isTamil
                    ? 'வாகனம் மற்றும் குழு விவரங்கள்'
                    : 'Vehicle & Team Details',
                icon: Icons.local_shipping_outlined,
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Vehicle Number *', isDark),
                              _buildVehicleNumberField(
                                fallbackVehicles: vehicles,
                                hasStreet:
                                    (_selectedStreetCode != null &&
                                        _selectedStreetCode!.isNotEmpty) ||
                                    _streetController.text.trim().isNotEmpty,
                                isDark: isDark,
                                isTamil: isTamil,
                              ),
                            ],
                          ),
                        ),
                        // const SizedBox(width: 12),
                        // Expanded(
                        //   child: Column(
                        //     crossAxisAlignment: CrossAxisAlignment.start,
                        //     children: [
                        //       _buildFieldLabel(
                        //         isTamil
                        //             ? 'ஓட்டுநர் (விருப்பத்திற்குரியது)'
                        //             : 'Driver (Optional)',
                        //         isDark,
                        //       ),
                        //       _buildDriverField(
                        //         isDark: isDark,
                        //         isTamil: isTamil,
                        //       ),
                        //     ],
                        //   ),
                        // ),
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Team Members (Optional)
                    _buildFieldLabel(
                      isTamil
                          ? 'குழு உறுப்பினர்கள் (விருப்பத்திற்குரியது)'
                          : 'Team Members (Optional)',
                      isDark,
                    ),
                    _buildTeamMembersField(isDark: isDark, isTamil: isTamil),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 3. Collection Details Card
              _buildCardContainer(
                title: isTamil ? 'சேகரிப்பு விவரங்கள்' : 'Collection Details',
                icon: Icons.calendar_month_outlined,
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Collection Date *', isDark),
                              TextFormField(
                                controller: _dateController,
                                readOnly: true,
                                onTap: _selectDate,
                                decoration: _inputDecoration(
                                  hint: 'DD-MM-YYYY',
                                  isDark: isDark,
                                  suffixIcon: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 18,
                                    color: AppColors.primary,
                                  ),
                                ),
                                validator: (val) => val == null || val.isEmpty
                                    ? 'Required'
                                    : null,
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
                                isTamil
                                    ? 'செயல்பாட்டு நிலை (Operational Status) *'
                                    : 'Operational Status *',
                                isDark,
                              ),
                              _buildDropdown<String>(
                                value: _operationalStatus,
                                hint: isTamil ? 'நிலை' : 'Status',
                                isDark: isDark,
                                items: operationStatuses.map((st) {
                                  String label = st.value;
                                  if (isTamil) {
                                    if (st.key.toLowerCase() == 'open') {
                                      label = 'திறந்தது (Open)';
                                    } else if (st.key.toLowerCase() ==
                                            'close' ||
                                        st.key.toLowerCase() == 'closed') {
                                      label = 'மூடப்பட்டது (Close)';
                                    }
                                  }
                                  return DropdownMenuItem<String>(
                                    value: st.key,
                                    child: Text(label),
                                  );
                                }).toList(),
                                onChanged: (val) {
                                  if (val != null) {
                                    setState(() {
                                      _operationalStatus = val;
                                    });
                                  }
                                },
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              _buildFieldLabel('Weight (kg) *', isDark),
                              TextFormField(
                                controller: _weightController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: _inputDecoration(
                                  hint: 'Ex: 250.00',
                                  isDark: isDark,
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Required';
                                  }
                                  if (double.tryParse(val.trim()) == null) {
                                    return 'Enter valid number';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(child: _buildPhotosField(isDark, isTamil)),
                      ],
                    ),
                    const SizedBox(height: 16),
                    Builder(
                      builder: (context) {
                        DoorToDoorStreet? selectedStreet;
                        if (_selectedStreetCode != null && _streets.isNotEmpty) {
                          for (final s in _streets) {
                            if (s.streetCode == _selectedStreetCode) {
                              selectedStreet = s;
                              break;
                            }
                          }
                        }
                        final maxCommercial = selectedStreet?.commercialCount;
                        final maxResidential =
                            selectedStreet?.residentialHouseCount;

                        return Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel(
                                    maxCommercial != null
                                        ? (isTamil
                                              ? 'வணிக எண்ணிக்கை (அதிகபட்சம்: $maxCommercial)'
                                              : 'Commercial Count (Max: $maxCommercial)')
                                        : (isTamil
                                              ? 'வணிக எண்ணிக்கை'
                                              : 'Commercial Count'),
                                    isDark,
                                  ),
                                  TextFormField(
                                    controller: _commercialCountController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: _inputDecoration(
                                      hint: maxCommercial != null
                                          ? '0 - $maxCommercial'
                                          : 'Ex: 10',
                                      isDark: isDark,
                                    ),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return null;
                                      }
                                      final parsed = int.tryParse(val.trim());
                                      if (parsed == null || parsed < 0) {
                                        return isTamil
                                            ? 'சரியான எண்ணை உள்ளிடவும்'
                                            : 'Enter a valid integer (>= 0)';
                                      }
                                      if (maxCommercial != null &&
                                          parsed > maxCommercial) {
                                        return isTamil
                                            ? 'அதிகபட்சம் $maxCommercial ஆக இருக்க வேண்டும்'
                                            : 'Must be <= $maxCommercial';
                                      }
                                      return null;
                                    },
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
                                    maxResidential != null
                                        ? (isTamil
                                              ? 'குடியிருப்பு வீடுகள் (அதிகபட்சம்: $maxResidential)'
                                              : 'Residential House Count (Max: $maxResidential)')
                                        : (isTamil
                                              ? 'குடியிருப்பு வீடுகள் எண்ணிக்கை'
                                              : 'Residential House Count'),
                                    isDark,
                                  ),
                                  TextFormField(
                                    controller: _residentialHouseCountController,
                                    keyboardType: TextInputType.number,
                                    inputFormatters: [
                                      FilteringTextInputFormatter.digitsOnly,
                                    ],
                                    decoration: _inputDecoration(
                                      hint: maxResidential != null
                                          ? '0 - $maxResidential'
                                          : 'Ex: 50',
                                      isDark: isDark,
                                    ),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return null;
                                      }
                                      final parsed = int.tryParse(val.trim());
                                      if (parsed == null || parsed < 0) {
                                        return isTamil
                                            ? 'சரியான எண்ணை உள்ளிடவும்'
                                            : 'Enter a valid integer (>= 0)';
                                      }
                                      if (maxResidential != null &&
                                          parsed > maxResidential) {
                                        return isTamil
                                            ? 'அதிகபட்சம் $maxResidential ஆக இருக்க வேண்டும்'
                                            : 'Must be <= $maxResidential';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4. Unit Operations Mapping Card
              _buildCardContainer(
                title: isTamil
                    ? 'அலகு செயல்பாடுகள் வரைபடம்'
                    : 'Unit Operations Mapping',
                icon: Icons.recycling_outlined,
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildFieldLabel(
                      isTamil
                          ? 'மாற்றும் இடம் (Transfer Destination) *'
                          : 'Transfer Destination *',
                      isDark,
                    ),
                    Wrap(
                      spacing: 8,
                      runSpacing: 6,
                      children: [
                        _buildTargetRadioOption(
                          value: 'compost',
                          label: isTamil
                              ? 'உர அலகு செயல்பாடுகள்'
                              : 'Compost Unit Operations',
                          isDark: isDark,
                        ),
                        _buildTargetRadioOption(
                          value: 'segregation_shed',
                          label: isTamil
                              ? 'பிரித்தெடுக்கும் கூடம்'
                              : 'Segregation Shed Unit Operations',
                          isDark: isDark,
                        ),
                        _buildTargetRadioOption(
                          value: 'dumpsite',
                          label: isTamil ? 'குப்பை கொட்டும் இடம்' : 'Dump Site',
                          isDark: isDark,
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    if (_operationTargetType == 'compost') ...[
                      _buildFieldLabel(
                        isTamil ? 'உர அலகு (Compost Unit) *' : 'Compost Unit *',
                        isDark,
                      ),
                      _buildCompostUnitField(
                        filteredCompostUnits: filteredCompostUnits,
                        selectedCompostUnitVal: selectedCompostUnitVal,
                        isDark: isDark,
                        isTamil: isTamil,
                      ),
                    ] else if (_operationTargetType == 'segregation_shed') ...[
                      _buildFieldLabel(
                        isTamil
                            ? 'பிரித்தெடுக்கும் கூடம் (Segregation Shed Unit) *'
                            : 'Segregation Shed Unit *',
                        isDark,
                      ),
                      _buildShedUnitField(
                        filteredShedUnits: filteredShedUnits,
                        selectedShedUnitVal: selectedShedUnitVal,
                        isDark: isDark,
                        isTamil: isTamil,
                      ),
                    ] else ...[
                      _buildFieldLabel(
                        isTamil ? 'குப்பை கொட்டும் இடம் (Dump Site) *' : 'Dump Site *',
                        isDark,
                      ),
                      _buildDumpsiteField(
                        filteredDumpsites: filteredDumpsites,
                        selectedDumpsiteVal: selectedDumpsiteVal,
                        isDark: isDark,
                        isTamil: isTamil,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 24),

              // Bottom Buttons (Reset & Save Collection)
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  OutlinedButton.icon(
                    onPressed: _isSubmitting ? null : () => _resetForm(config),
                    icon: const Icon(Icons.close_rounded, size: 16),
                    label: Text(isTamil ? 'மீட்டமைக்க' : 'Reset'),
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
                  ),
                  const SizedBox(width: 14),
                  ElevatedButton.icon(
                    onPressed: _isSubmitting ? null : () => _submitForm(config),
                    icon: _isSubmitting
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined, size: 18),
                    label: Text(
                      _isSubmitting
                          ? (isTamil ? 'சேமிக்கிறது...' : 'Saving...')
                          : (widget.isEdit
                                ? (isTamil
                                      ? 'சேகரிப்பைப் புதுப்பி'
                                      : 'Update Collection')
                                : (isTamil
                                      ? 'சேகரிப்பை சேமிக்க'
                                      : 'Save Collection')),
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
                      elevation: 2,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildVehicleNumberField({
    required List<ConfigVehicle> fallbackVehicles,
    required bool hasStreet,
    required bool isDark,
    required bool isTamil,
  }) {
    if (!hasStreet) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isTamil
                  ? '-- முதலில் தெருவைத் தேர்ந்தெடுக்கவும் --'
                  : '-- Choose Street First --',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white38 : Colors.grey[500],
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: isDark ? Colors.white24 : Colors.grey[400],
            ),
          ],
        ),
      );
    }

    if (_isLoadingVehicles) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              isTamil ? 'வாகனங்கள் ஏற்றப்படுகின்றன...' : 'Loading vehicles...',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    final items = <DropdownMenuItem<String>>[];
    final seen = <String>{};

    for (final v in _vehicles) {
      if (seen.add(v.vehicleNumber)) {
        final typeStr = v.vehicleType != null && v.vehicleType!.isNotEmpty
            ? ' (${v.vehicleType})'
            : '';
        items.add(
          DropdownMenuItem(
            value: v.vehicleNumber,
            child: Text(
              '${v.vehicleNumber}$typeStr',
              overflow: TextOverflow.ellipsis,
            ),
          ),
        );
      }
    }

    // Fallback to registered vehicles from config if API returned empty
    if (items.isEmpty) {
      for (final v in fallbackVehicles) {
        if (seen.add(v.vehicleNumber)) {
          items.add(
            DropdownMenuItem(
              value: v.vehicleNumber,
              child: Text(
                '${v.vehicleNumber} (${v.vehicleType})',
                overflow: TextOverflow.ellipsis,
              ),
            ),
          );
        }
      }
    }

    if (items.isEmpty) {
      return Row(
        children: [
          Expanded(
            child: Container(
              height: 48,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              decoration: BoxDecoration(
                color: isDark ? AppColors.darkBackground : Colors.white,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color: isDark
                      ? AppColors.darkCardBorder
                      : const Color(0xFFD1D5DB),
                ),
              ),
              child: Text(
                isTamil
                    ? 'வாகனம் எதுவும் கிடைக்கவில்லை'
                    : 'No vehicles found for street',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white60 : Colors.grey[600],
                ),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, size: 20),
            tooltip: 'Retry',
            onPressed: _fetchVehicles,
          ),
        ],
      );
    }

    return _buildDropdown<String>(
      value: _selectedVehicleNumber,
      hint: isTamil
          ? '-- வாகனத்தைத் தேர்ந்தெடுக்கவும் --'
          : '-- Select Vehicle --',
      isDark: isDark,
      items: items,
      onChanged: (val) => _onVehicleSelected(val),
    );
  }

  Widget _buildDriverField({required bool isDark, required bool isTamil}) {
    final hasVehicle =
        _selectedVehicleNumber != null && _selectedVehicleNumber!.isNotEmpty;
    final hasDriver =
        _selectedDriverName != null && _selectedDriverName!.isNotEmpty;

    return Container(
      constraints: const BoxConstraints(minHeight: 48),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
        ),
      ),
      child: Row(
        children: [
          Icon(
            Icons.person_outline,
            size: 18,
            color: hasDriver
                ? (isDark ? Colors.white70 : const Color(0xFF374151))
                : (isDark ? Colors.white38 : Colors.grey[400]),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              !hasVehicle
                  ? (isTamil
                        ? 'குழுவை ஏற்ற தெரு மற்றும் வாகனத்தைத் தேர்ந்தெடுக்கவும்.'
                        : 'Select a street and vehicle to load its assigned team.')
                  : (hasDriver
                        ? _selectedDriverName!
                        : (isTamil
                              ? 'ஓட்டுநர் ஒதுக்கப்படவில்லை'
                              : 'No driver assigned')),
              style: TextStyle(
                fontSize: 13,
                fontWeight: hasDriver ? FontWeight.w600 : FontWeight.normal,
                color: hasDriver
                    ? (isDark ? Colors.white : const Color(0xFF1F2937))
                    : (isDark ? Colors.white38 : Colors.grey[500]),
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTeamMembersField({required bool isDark, required bool isTamil}) {
    final hasVehicle =
        _selectedVehicleNumber != null && _selectedVehicleNumber!.isNotEmpty;
    final hasWorkers =
        _assignedWorkerNames.isNotEmpty || _selectedWorkerIds.isNotEmpty;

    if (!hasVehicle) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.group_outlined,
              size: 18,
              color: isDark ? Colors.white38 : Colors.grey[400],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isTamil
                    ? 'குழுவை ஏற்ற தெரு மற்றும் வாகனத்தைத் தேர்ந்தெடுக்கவும்.'
                    : 'Select a street and vehicle to load its assigned team.',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white38 : Colors.grey[500],
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      );
    }

    if (!hasWorkers) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.group_outlined,
              size: 18,
              color: isDark ? Colors.white38 : Colors.grey[400],
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                isTamil
                    ? 'குழு உறுப்பினர்கள் ஒதுக்கப்படவில்லை'
                    : 'No team members assigned',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white38 : Colors.grey[500],
                ),
              ),
            ),
          ],
        ),
      );
    }

    final displayList = _assignedWorkerNames.isNotEmpty
        ? _assignedWorkerNames
        : _selectedWorkerIds.map((id) => 'Worker #$id').toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkBackground : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.group_outlined,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  const SizedBox(width: 6),
                  Text(
                    '${displayList.length} ${isTamil ? 'உறுப்பினர்கள் ஒதுக்கப்பட்டனர்' : 'Assigned Member(s)'}',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: isDark ? Colors.white70 : const Color(0xFF374151),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: displayList.map((name) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: isDark
                      ? const Color(0xFF1E293B)
                      : const Color(0xFFE0F2FE),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : const Color(0xFFBAE6FD),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircleAvatar(
                      radius: 10,
                      backgroundColor: AppColors.primary,
                      child: Text(
                        name.isNotEmpty ? name[0].toUpperCase() : 'W',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      name,
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotosField(bool isDark, bool isTamil) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(
          isTamil ? 'சேகரிப்பு புகைப்படங்கள்' : 'Collection Photos',
          isDark,
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: isDark ? AppColors.darkBackground : Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark
                  ? AppColors.darkCardBorder
                  : const Color(0xFFD1D5DB),
            ),
          ),
          child: Row(
            children: [
              ElevatedButton.icon(
                onPressed: () => _pickPhoto(),
                icon: const Icon(Icons.attach_file, size: 16),
                label: Text(
                  isTamil ? 'கோப்புகளைத் தேர்ந்தெடு' : 'Choose Files',
                  style: const TextStyle(fontSize: 12),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: isDark
                      ? const Color(0xFF374151)
                      : const Color(0xFFE5E7EB),
                  foregroundColor: isDark ? Colors.white : Colors.black87,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  _photos.isEmpty
                      ? (isTamil
                            ? 'கோப்பு எதுவும் தேர்வு செய்யப்படவில்லை'
                            : 'No file chosen')
                      : '${_photos.length} ${isTamil ? 'படங்கள் தேர்வு' : 'file(s) chosen'}',
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark ? Colors.white60 : Colors.grey[600],
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (_photos.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 60,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: _photos.length,
              separatorBuilder: (_, __) => const SizedBox(width: 8),
              itemBuilder: (ctx, idx) {
                final file = _photos[idx];
                return Stack(
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(6),
                      child: Image.file(
                        file,
                        width: 60,
                        height: 60,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: 2,
                      right: 2,
                      child: GestureDetector(
                        onTap: () => setState(() => _photos.removeAt(idx)),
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
        ],
      ],
    );
  }

  Widget _buildTargetRadioOption({
    required String value,
    required String label,
    required bool isDark,
  }) {
    final selected = _operationTargetType == value;
    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => setState(() => _operationTargetType = value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.12)
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF8FAFC)),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: selected
                ? AppColors.primary
                : (isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB)),
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              selected ? Icons.radio_button_checked : Icons.radio_button_off,
              size: 16,
              color: selected
                  ? AppColors.primary
                  : (isDark ? Colors.white54 : Colors.grey[600]),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 12,
                fontWeight: selected ? FontWeight.bold : FontWeight.w500,
                color: selected
                    ? AppColors.primary
                    : (isDark ? Colors.white70 : const Color(0xFF374151)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCompostUnitField({
    required List<DoorToDoorCompostUnit> filteredCompostUnits,
    required String? selectedCompostUnitVal,
    required bool isDark,
    required bool isTamil,
  }) {
    if (_selectedPanchayatCode == null || _selectedPanchayatCode!.isEmpty) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isTamil
                  ? '-- முதலில் பஞ்சாயத்தைத் தேர்ந்தெடுக்கவும் --'
                  : '-- Select Panchayat First --',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white38 : Colors.grey[500],
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: isDark ? Colors.white24 : Colors.grey[400],
            ),
          ],
        ),
      );
    }

    if (_isLoadingCompostUnits) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              isTamil
                  ? 'உர அலகுகள் ஏற்றப்படுகின்றன...'
                  : 'Loading compost units...',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    if (filteredCompostUnits.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              size: 18,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isTamil
                    ? 'தேர்ந்தெடுக்கப்பட்ட பஞ்சாயத்து/வட்டாரத்திற்கு உர அலகுகள் கிடைக்கவில்லை'
                    : 'No compost units found for selected Panchayat/Block',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white60 : Colors.grey[600],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, size: 18),
              tooltip: 'Retry',
              onPressed: _fetchCompostUnitOperations,
            ),
          ],
        ),
      );
    }

    return _buildDropdown<String>(
      value: selectedCompostUnitVal,
      hint: isTamil
          ? '-- உர அலகைத் தேர்ந்தெடுக்கவும் --'
          : '-- Select Compost Unit --',
      isDark: isDark,
      items: filteredCompostUnits
          .map(
            (u) => DropdownMenuItem<String>(
              value: (u.id ?? u.compostUnitCode).toString(),
              child: Text(u.displayName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (val) {
        setState(() {
          _selectedCompostUnitId = val;
        });
      },
    );
  }

  Widget _buildDumpsiteField({
    required List<DumpsiteEntity> filteredDumpsites,
    required String? selectedDumpsiteVal,
    required bool isDark,
    required bool isTamil,
  }) {
    if (_selectedPanchayatCode == null || _selectedPanchayatCode!.isEmpty) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isTamil
                  ? '-- முதலில் பஞ்சாயத்தைத் தேர்ந்தெடுக்கவும் --'
                  : '-- Select Panchayat First --',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white38 : Colors.grey[500],
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: isDark ? Colors.white24 : Colors.grey[400],
            ),
          ],
        ),
      );
    }

    if (_isLoadingDumpsites) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              isTamil
                  ? 'குப்பை கொட்டும் இடங்கள் ஏற்றப்படுகின்றன...'
                  : 'Loading dump sites...',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    if (filteredDumpsites.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              size: 18,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isTamil
                    ? 'தேர்ந்தெடுக்கப்பட்ட பஞ்சாயத்து/வட்டாரத்திற்கு குப்பை கொட்டும் இடங்கள் இல்லை'
                    : 'No dump sites found for selected Panchayat/Block',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white60 : Colors.grey[600],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, size: 18),
              tooltip: 'Retry',
              onPressed: _fetchDumpsites,
            ),
          ],
        ),
      );
    }

    return _buildDropdown<String>(
      value: selectedDumpsiteVal,
      hint: isTamil
          ? '-- குப்பை கொட்டும் இடத்தைத் தேர்ந்தெடுக்கவும் --'
          : '-- Select Dump Site --',
      isDark: isDark,
      items: filteredDumpsites
          .map(
            (d) => DropdownMenuItem<String>(
              value: (d.id ?? d.code).toString(),
              child: Text(d.displayName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (val) {
        setState(() {
          _selectedDumpsiteId = val;
        });
      },
    );
  }

  Widget _buildShedUnitField({
    required List<DoorToDoorSegregationShedUnit> filteredShedUnits,
    required String? selectedShedUnitVal,
    required bool isDark,
    required bool isTamil,
  }) {
    if (_selectedPanchayatCode == null || _selectedPanchayatCode!.isEmpty) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : const Color(0xFFF3F4F6),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              isTamil
                  ? '-- முதலில் பஞ்சாயத்தைத் தேர்ந்தெடுக்கவும் --'
                  : '-- Select Panchayat First --',
              style: TextStyle(
                fontSize: 13,
                color: isDark ? Colors.white38 : Colors.grey[500],
              ),
            ),
            Icon(
              Icons.arrow_drop_down,
              color: isDark ? Colors.white24 : Colors.grey[400],
            ),
          ],
        ),
      );
    }

    if (_isLoadingShedUnits) {
      return Container(
        height: 48,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              isTamil
                  ? 'பிரித்தெடுக்கும் கூட அலகுகள் ஏற்றப்படுகின்றன...'
                  : 'Loading segregation shed units...',
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.grey[600],
              ),
            ),
          ],
        ),
      );
    }

    if (filteredShedUnits.isEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkSurface : Colors.white,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
          ),
        ),
        child: Row(
          children: [
            Icon(
              Icons.info_outline,
              size: 18,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                isTamil
                    ? 'தேர்ந்தெடுக்கப்பட்ட பஞ்சாயத்து/வட்டாரத்திற்கு பிரித்தெடுக்கும் கூட அலகுகள் கிடைக்கவில்லை'
                    : 'No segregation shed units found for selected Panchayat/Block',
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white60 : Colors.grey[600],
                ),
              ),
            ),
            IconButton(
              icon: const Icon(Icons.refresh, size: 18),
              tooltip: 'Retry',
              onPressed: _fetchSegregationShedUnitOperations,
            ),
          ],
        ),
      );
    }

    return _buildDropdown<String>(
      value: selectedShedUnitVal,
      hint: isTamil
          ? '-- பிரித்தெடுக்கும் கூடம் தேர்ந்தெடுக்கவும் --'
          : '-- Select Segregation Shed Unit --',
      isDark: isDark,
      items: filteredShedUnits
          .map(
            (u) => DropdownMenuItem<String>(
              value: (u.id ?? u.shedUnitCode).toString(),
              child: Text(u.displayName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (val) {
        setState(() {
          _selectedShedUnitId = val;
        });
      },
    );
  }

  Widget _buildCardContainer({
    required String title,
    required IconData icon,
    required bool isDark,
    required Widget child,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(12),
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
          // Header Bar
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(11),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: Colors.white, size: 18),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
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
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : const Color(0xFF374151),
        ),
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required bool isDark,
    required List<DropdownMenuItem<T>> items,
    required ValueChanged<T?> onChanged,
  }) {
    final seen = <T>{};
    final uniqueItems = <DropdownMenuItem<T>>[];
    for (final item in items) {
      if (item.value != null && seen.add(item.value as T)) {
        uniqueItems.add(item);
      }
    }

    final hasValue = value != null && uniqueItems.any((i) => i.value == value);
    final T? effectiveValue = hasValue ? value : null;

    return DropdownButtonFormField<T>(
      value: effectiveValue,
      isExpanded: true,
      decoration: _inputDecoration(hint: hint, isDark: isDark),
      items: uniqueItems,
      onChanged: onChanged,
      validator: (val) => val == null ? 'Required' : null,
      dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
    );
  }

  InputDecoration _inputDecoration({
    required String hint,
    required bool isDark,
    Widget? suffixIcon,
  }) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13,
        color: isDark ? Colors.white38 : Colors.grey[400],
      ),
      filled: true,
      fillColor: isDark ? AppColors.darkBackground : Colors.white,
      suffixIcon: suffixIcon,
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
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }

  // ignore: unused_element
  void _showTeamMembersPicker({
    required List<ConfigWorker> workers,
    required bool isDark,
    required bool isTamil,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: isDark ? AppColors.darkSurface : Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return DraggableScrollableSheet(
              initialChildSize: 0.6,
              minChildSize: 0.4,
              maxChildSize: 0.9,
              expand: false,
              builder: (_, scrollController) {
                return Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.symmetric(vertical: 10),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            isTamil
                                ? 'குழு உறுப்பினர்களை தேர்வு செய்க'
                                : 'Select Team Members',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF1F2937),
                            ),
                          ),
                          Row(
                            children: [
                              TextButton(
                                onPressed: () {
                                  setModalState(() {
                                    setState(() {
                                      _selectedWorkerIds.clear();
                                      for (final w in workers) {
                                        _selectedWorkerIds.add(w.id);
                                      }
                                    });
                                  });
                                },
                                child: Text(
                                  isTamil ? 'அனைத்தும்' : 'Select All',
                                ),
                              ),
                              TextButton(
                                onPressed: () {
                                  setModalState(() {
                                    setState(() {
                                      _selectedWorkerIds.clear();
                                    });
                                  });
                                },
                                child: Text(isTamil ? 'அழி' : 'Clear'),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const Divider(height: 1),
                    Expanded(
                      child: workers.isEmpty
                          ? Center(
                              child: Text(
                                isTamil
                                    ? 'பணியாளர்கள் இல்லை'
                                    : 'No workers available',
                                style: const TextStyle(color: Colors.grey),
                              ),
                            )
                          : ListView.separated(
                              controller: scrollController,
                              itemCount: workers.length,
                              separatorBuilder: (_, __) =>
                                  const Divider(height: 1),
                              itemBuilder: (context, index) {
                                final w = workers[index];
                                final isSelected =
                                    _selectedWorkerIds.contains(w.id) ||
                                    _selectedWorkerIds.contains(
                                      w.id.toString(),
                                    );
                                return CheckboxListTile(
                                  value: isSelected,
                                  activeColor: AppColors.primary,
                                  title: Text(
                                    w.workerName,
                                    style: TextStyle(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                      color: isDark
                                          ? Colors.white
                                          : const Color(0xFF1F2937),
                                    ),
                                  ),
                                  subtitle:
                                      w.phoneNumber != null &&
                                          w.phoneNumber!.isNotEmpty
                                      ? Text(
                                          w.phoneNumber!,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: isDark
                                                ? Colors.white60
                                                : Colors.grey[600],
                                          ),
                                        )
                                      : null,
                                  onChanged: (checked) {
                                    setModalState(() {
                                      setState(() {
                                        if (checked == true) {
                                          _selectedWorkerIds.add(w.id);
                                        } else {
                                          _selectedWorkerIds.remove(w.id);
                                          _selectedWorkerIds.remove(
                                            w.id.toString(),
                                          );
                                        }
                                      });
                                    });
                                  },
                                );
                              },
                            ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton(
                          onPressed: () => Navigator.pop(ctx),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: Text(
                            isTamil
                                ? 'சரி (${_selectedWorkerIds.length} தேர்வு)'
                                : 'Done (${_selectedWorkerIds.length} selected)',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 15,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}
