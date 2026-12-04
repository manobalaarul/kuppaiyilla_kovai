import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/network/result.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../../door_to_door/domain/entities/door_to_door_entity.dart';
import '../../../door_to_door/domain/repositories/door_to_door_repository.dart';
import '../../../dumpsites/domain/entities/dumpsite_entity.dart';
import '../../../dumpsites/domain/repositories/dumpsite_repository.dart';
import '../../domain/entities/hotspot_cleaning_entity.dart';
import '../bloc/hotspot_cleaning_bloc.dart';

typedef AddHotspotCleaningPage = AddHotspotCleaningSheet;

class AddHotspotCleaningSheet extends StatefulWidget {
  final HotspotCleaningEntity? item;

  const AddHotspotCleaningSheet({super.key, this.item});

  static Future<void> show(
    BuildContext context, {
    HotspotCleaningEntity? item,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<HotspotCleaningBloc>()),
            BlocProvider.value(value: context.read<ConfigBloc>()),
          ],
          child: AddHotspotCleaningSheet(item: item),
        ),
      ),
    );
  }

  @override
  State<AddHotspotCleaningSheet> createState() =>
      _AddHotspotCleaningSheetState();
}

class _AddHotspotCleaningSheetState extends State<AddHotspotCleaningSheet> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  bool get isEdit => widget.item != null;

  ConfigHotspot? _selectedHotspot;
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;

  ConfigUser? _selectedUser;
  ConfigCompostUnit? _selectedCompostUnit;
  String _hotspotCleaned = 'YES';
  String _status = 'completed';

  // Unit Operations Mapping (Compost / Segregation Shed / Dump Site)
  String _operationTargetType = 'compost';
  List<DoorToDoorCompostUnitOperation> _compostOperations = [];
  bool _isLoadingCompostUnits = false;
  dynamic _selectedCompostUnitId;

  List<DoorToDoorSegregationShedOperation> _shedOperations = [];
  bool _isLoadingShedUnits = false;
  dynamic _selectedShedUnitId;

  List<DumpsiteEntity> _dumpsites = [];
  bool _isLoadingDumpsites = false;
  dynamic _selectedDumpsiteId;

  late TextEditingController _dateController;
  late TextEditingController _remarksController;
  late TextEditingController _teamMembersController;
  late TextEditingController _weightController;
  late TextEditingController _collectionIdController;

  final List<File> _beforePhotos = [];
  final List<File> _duringPhotos = [];
  final List<File> _afterPhotos = [];

  List<String> _existingBeforePhotos = [];
  List<String> _existingDuringPhotos = [];
  List<String> _existingAfterPhotos = [];

  DateTime _selectedDate = DateTime.now();
  bool _initialized = false;

  bool _isCheckingPermission = false;
  bool _hasLocationPermission = true;
  String? _locationError;

  @override
  void initState() {
    super.initState();

    final item = widget.item;
    if (item != null) {
      if (item.cleaningDate.isNotEmpty) {
        _selectedDate = DateTime.tryParse(item.cleaningDate) ?? DateTime.now();
      }
      _hotspotCleaned = item.hotspotCleaned.toUpperCase() == 'NO'
          ? 'NO'
          : 'YES';
      _status = item.status.isNotEmpty ? item.status : 'completed';

      _dateController = TextEditingController(
        text: DateFormat('yyyy-MM-dd').format(_selectedDate),
      );
      _remarksController = TextEditingController(text: item.remarks ?? '');
      _weightController = TextEditingController(text: item.totalWeightKg ?? '');
      _collectionIdController = TextEditingController(
        text: item.hotsportCollectionId?.toString() ?? '1',
      );

      final members = item.teamMembersList.isNotEmpty
          ? item.teamMembersList.join(', ')
          : (item.teamMembers > 0 ? '${item.teamMembers}' : '');
      _teamMembersController = TextEditingController(text: members);

      _selectedDistrictCode = item.districtCode;
      _selectedBlockCode = item.blockCode;
      _selectedPanchayatCode = item.panchayatCode;

      _selectedCompostUnitId = item.compostUnitId ?? item.hotsportCollectionId;
      _selectedShedUnitId = item.shedUnitId;
      _selectedDumpsiteId = item.dumpsiteId;
      if (item.operationTargetType != null &&
          item.operationTargetType!.isNotEmpty) {
        _operationTargetType = item.operationTargetType!;
      } else if (item.shedUnitId != null &&
          item.shedUnitId.toString().isNotEmpty) {
        _operationTargetType = 'segregation_shed';
      } else if (item.dumpsiteId != null &&
          item.dumpsiteId.toString().isNotEmpty) {
        _operationTargetType = 'dumpsite';
      } else {
        _operationTargetType = 'compost';
      }

      _existingBeforePhotos = List.from(item.beforePhotos);
      _existingDuringPhotos = List.from(item.duringPhotos);
      _existingAfterPhotos = List.from(item.afterPhotos);
    } else {
      _dateController = TextEditingController(
        text: DateFormat('yyyy-MM-dd').format(_selectedDate),
      );
      _remarksController = TextEditingController(
        text: 'Hotspot cleaned thoroughly and waste mapped to compost unit.',
      );
      _weightController = TextEditingController(text: '');
      _collectionIdController = TextEditingController(text: '1');
      _teamMembersController = TextEditingController(text: '');
      _status = 'completed';
      _hotspotCleaned = 'YES';
    }

    _checkLocationPermission();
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

  Future<void> _checkLocationPermission() async {
    setState(() {
      _isCheckingPermission = true;
      _locationError = null;
    });

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() {
          _isCheckingPermission = false;
          _hasLocationPermission = false;
          _locationError =
              'Device GPS location is turned off. Turn on GPS in settings for geotagging accuracy.';
        });
        return;
      }

      var status = await Permission.location.status;
      if (!status.isGranted) {
        status = await Permission.location.request();
      }

      if (status.isGranted || status.isLimited) {
        setState(() {
          _hasLocationPermission = true;
          _isCheckingPermission = false;
          _locationError = null;
        });
      } else {
        setState(() {
          _hasLocationPermission = false;
          _isCheckingPermission = false;
          _locationError = 'GPS Location permission is optional or denied.';
        });
      }
    } catch (e) {
      setState(() {
        _hasLocationPermission = false;
        _isCheckingPermission = false;
        _locationError = 'Could not check location permission: $e';
      });
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _remarksController.dispose();
    _teamMembersController.dispose();
    _weightController.dispose();
    _collectionIdController.dispose();
    super.dispose();
  }

  void _initializeFromConfig(AppConfigModel? config) {
    if (_initialized || config == null) return;

    final item = widget.item;
    if (item != null) {
      for (final h in config.hotspots) {
        if (h.id?.toString() == item.hotspotId?.toString() ||
            h.hotspotCode.toLowerCase() == item.hotspotCode.toLowerCase()) {
          _selectedHotspot = h;
          break;
        }
      }

      if (_selectedHotspot == null && item.hotspotCode.isNotEmpty) {
        _selectedHotspot = ConfigHotspot(
          id: item.hotspotId ?? 1,
          hotspotCode: item.hotspotCode,
          districtCode: item.districtCode,
          blockCode: item.blockCode,
          panchayatCode: item.panchayatCode,
        );
      }

      for (final u in config.users) {
        if (u.id.toString() == item.cleanedBy?.toString()) {
          _selectedUser = u;
          break;
        }
      }

      for (final c in config.compostUnits) {
        if (c.id?.toString() == item.hotsportCollectionId?.toString() ||
            c.compostUnitId.toString() ==
                item.hotsportCollectionId?.toString()) {
          _selectedCompostUnit = c;
          _collectionIdController.text = c.id?.toString() ?? c.compostUnitId;
          break;
        }
      }
    } else {
      if (config.districts.isNotEmpty) {
        _selectedDistrictCode = config.districts.first.districtCode;
      }
      if (_selectedDistrictCode != null) {
        final blocks = config.blocks
            .where((b) => b.districtCode == _selectedDistrictCode)
            .toList();
        if (blocks.isNotEmpty) {
          _selectedBlockCode = blocks.first.blockCode;
        }
      } else if (config.blocks.isNotEmpty) {
        _selectedBlockCode = config.blocks.first.blockCode;
      }
      if (_selectedBlockCode != null) {
        final panchayats = config.panchayats
            .where((p) => p.blockCode == _selectedBlockCode)
            .toList();
        if (panchayats.isNotEmpty) {
          _selectedPanchayatCode = panchayats.first.panchayatCode;
        }
      } else if (config.panchayats.isNotEmpty) {
        _selectedPanchayatCode = config.panchayats.first.panchayatCode;
      }

      final matchingHotspots = _filteredHotspots(config);
      if (matchingHotspots.isNotEmpty) {
        _selectedHotspot = matchingHotspots.first;
      } else if (config.hotspots.isNotEmpty) {
        // Fallback to first hotspot's location if default location has no hotspots
        _selectedHotspot = config.hotspots.first;
        _selectedDistrictCode =
            _selectedHotspot?.districtCode ?? _selectedDistrictCode;
        _selectedBlockCode = _selectedHotspot?.blockCode ?? _selectedBlockCode;
        _selectedPanchayatCode =
            _selectedHotspot?.panchayatCode ?? _selectedPanchayatCode;
      }

      if (config.users.isNotEmpty) {
        _selectedUser = config.users.first;
      }

      if (config.compostUnits.isNotEmpty) {
        _selectedCompostUnit = config.compostUnits.first;
        _collectionIdController.text =
            _selectedCompostUnit?.id?.toString() ??
            _selectedCompostUnit?.compostUnitId ??
            '1';
      }
    }

    _initialized = true;
  }

  List<ConfigHotspot> _filteredHotspots(AppConfigModel? config) {
    if (config == null) return [];
    return config.hotspots.where((h) {
      if (_selectedDistrictCode != null &&
          _selectedDistrictCode!.isNotEmpty &&
          h.districtCode != null &&
          h.districtCode!.isNotEmpty &&
          h.districtCode != _selectedDistrictCode) {
        return false;
      }
      if (_selectedBlockCode != null &&
          _selectedBlockCode!.isNotEmpty &&
          h.blockCode != null &&
          h.blockCode!.isNotEmpty &&
          h.blockCode != _selectedBlockCode) {
        return false;
      }
      if (_selectedPanchayatCode != null &&
          _selectedPanchayatCode!.isNotEmpty &&
          h.panchayatCode != null &&
          h.panchayatCode!.isNotEmpty &&
          h.panchayatCode != _selectedPanchayatCode) {
        return false;
      }
      return true;
    }).toList();
  }

  void _onHotspotSelected(ConfigHotspot? h) {
    if (h == null) return;
    setState(() {
      _selectedHotspot = h;
      if ((_selectedDistrictCode == null || _selectedDistrictCode!.isEmpty) &&
          h.districtCode != null &&
          h.districtCode!.isNotEmpty) {
        _selectedDistrictCode = h.districtCode;
      }
      if ((_selectedBlockCode == null || _selectedBlockCode!.isEmpty) &&
          h.blockCode != null &&
          h.blockCode!.isNotEmpty) {
        _selectedBlockCode = h.blockCode;
      }
      if ((_selectedPanchayatCode == null || _selectedPanchayatCode!.isEmpty) &&
          h.panchayatCode != null &&
          h.panchayatCode!.isNotEmpty) {
        _selectedPanchayatCode = h.panchayatCode;
      }
    });
  }

  String _getDistrictName(String? code, AppConfigModel? config, String lang) {
    if (code == null || code.isEmpty) return 'Coimbatore';
    final d = config?.districts
        .where((d) => d.districtCode == code)
        .firstOrNull;
    if (d != null) return d.getName(lang);
    if (code == 'TN04') return lang == 'ta' ? 'கோயம்புத்தூர்' : 'Coimbatore';
    return code;
  }

  String _getBlockName(String? code, AppConfigModel? config, String lang) {
    if (code == null || code.isEmpty) return '';
    final b = config?.blocks.where((b) => b.blockCode == code).firstOrNull;
    if (b != null) return b.getName(lang);
    return code;
  }

  String _getPanchayatName(String? code, AppConfigModel? config, String lang) {
    if (code == null || code.isEmpty) return '';
    final p = config?.panchayats
        .where((p) => p.panchayatCode == code)
        .firstOrNull;
    if (p != null) return p.getName(lang);
    return code;
  }

  Future<void> _pickImageFor({required List<File> targetList}) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Hotspot Cleaning Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        targetList.add(photo);
      });
    }
  }

  Future<void> _selectCleaningDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  void _resetForm() {
    _formKey.currentState?.reset();
    setState(() {
      _selectedHotspot = null;
      _selectedDistrictCode = 'TN04';
      _selectedBlockCode = null;
      _selectedPanchayatCode = null;
      _selectedUser = null;
      _selectedCompostUnit = null;
      _operationTargetType = 'compost';
      _selectedCompostUnitId = null;
      _selectedShedUnitId = null;
      _selectedDumpsiteId = null;
      _hotspotCleaned = 'YES';
      _status = 'completed';
      _selectedDate = DateTime.now();
      _dateController.text = DateFormat('yyyy-MM-dd').format(_selectedDate);
      _remarksController.clear();
      _weightController.text = '';
      _collectionIdController.text = '1';
      _teamMembersController.text = '';
      _beforePhotos.clear();
      _duringPhotos.clear();
      _afterPhotos.clear();
    });
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedHotspot == null && !isEdit) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a Hotspot'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    final district =
        _selectedDistrictCode ??
        _selectedHotspot?.districtCode ??
        widget.item?.districtCode ??
        'TN04';
    final block =
        _selectedBlockCode ??
        _selectedHotspot?.blockCode ??
        widget.item?.blockCode ??
        'BLK0401';
    final panchayat =
        _selectedPanchayatCode ??
        _selectedHotspot?.panchayatCode ??
        widget.item?.panchayatCode ??
        'PNC040101';
    final hotspotId = _selectedHotspot?.id ?? widget.item?.hotspotId ?? 1;
    final hotspotCode =
        _selectedHotspot?.hotspotCode ?? widget.item?.hotspotCode ?? 'HS001';
    final cleanedBy = _selectedUser?.id ?? widget.item?.cleanedBy ?? 3;
    final cleaningDate = DateFormat('yyyy-MM-dd').format(_selectedDate);
    final totalWeight = _weightController.text.trim().isNotEmpty
        ? _weightController.text.trim()
        : '';

    final dynamic compostUnitVal =
        _operationTargetType == 'compost' &&
            _selectedCompostUnitId != null &&
            _selectedCompostUnitId.toString().isNotEmpty
        ? (int.tryParse(_selectedCompostUnitId.toString()) ??
              _selectedCompostUnitId)
        : null;
    final dynamic shedUnitVal =
        _operationTargetType == 'segregation_shed' &&
            _selectedShedUnitId != null &&
            _selectedShedUnitId.toString().isNotEmpty
        ? (int.tryParse(_selectedShedUnitId.toString()) ?? _selectedShedUnitId)
        : null;
    final dynamic dumpsiteVal =
        _operationTargetType == 'dumpsite' &&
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

    final collectionId =
        compostUnitVal?.toString() ??
        shedUnitVal?.toString() ??
        dumpsiteVal?.toString() ??
        (_selectedCompostUnit?.id?.toString() ??
            _selectedCompostUnit?.compostUnitId) ??
        (_collectionIdController.text.trim().isNotEmpty
            ? _collectionIdController.text.trim()
            : '1');

    final rawMembers = _teamMembersController.text.trim();
    final teamList = rawMembers.isNotEmpty
        ? rawMembers
              .split(',')
              .map((e) => e.trim())
              .where((e) => e.isNotEmpty)
              .toList()
        : [''];

    if (isEdit) {
      context.read<HotspotCleaningBloc>().add(
        UpdateHotspotCleaningRequested(
          id: widget.item!.id,
          districtCode: district,
          blockCode: block,
          panchayatCode: panchayat,
          hotspotId: hotspotId,
          hotspotCode: hotspotCode,
          hotspotCleaned: _hotspotCleaned,
          cleaningDate: cleaningDate,
          cleanedBy: cleanedBy,
          status: _status,
          totalWeightKg: totalWeight,
          hotsportCollectionId: collectionId,
          operationTargetType: _operationTargetType,
          compostUnitId: compostUnitVal,
          shedUnitId: shedUnitVal,
          dumpsiteId: dumpsiteVal,
          teamMembers: teamList,
          remarks: _remarksController.text.trim(),
          beforePhotosFiles: _beforePhotos,
          duringPhotosFiles: _duringPhotos,
          afterPhotosFiles: _afterPhotos,
        ),
      );
    } else {
      context.read<HotspotCleaningBloc>().add(
        CreateHotspotCleaningRequested(
          districtCode: district,
          blockCode: block,
          panchayatCode: panchayat,
          hotspotId: hotspotId,
          hotspotCode: hotspotCode,
          hotspotCleaned: _hotspotCleaned,
          cleaningDate: cleaningDate,
          cleanedBy: cleanedBy,
          status: _status,
          totalWeightKg: totalWeight,
          hotsportCollectionId: collectionId,
          operationTargetType: _operationTargetType,
          compostUnitId: compostUnitVal,
          shedUnitId: shedUnitVal,
          dumpsiteId: dumpsiteVal,
          teamMembers: teamList,
          remarks: _remarksController.text.trim(),
          beforePhotosFiles: _beforePhotos,
          duringPhotosFiles: _duringPhotos,
          afterPhotosFiles: _afterPhotos,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isTamil = strings.isTamil;
    final lang = isTamil ? 'ta' : 'en';
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final pageTitle = isEdit
        ? (isTamil ? 'ஹாட்ஸ்பாட் சுத்தம் திருத்துக' : 'Edit Hotspot Cleaning')
        : (isTamil ? 'புதிய ஹாட்ஸ்பாட் சுத்தம்' : 'Add Cleaning Detail');

    return BlocBuilder<ConfigBloc, ConfigState>(
      builder: (context, configState) {
        final config = configState is ConfigLoaded ? configState.config : null;
        if (!_initialized && config != null) {
          _initializeFromConfig(config);
        }

        final hotspots = config?.hotspots ?? [];
        final users = config?.users ?? [];
        final compostUnits = config?.compostUnits ?? [];

        return BlocConsumer<HotspotCleaningBloc, HotspotCleaningState>(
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
          builder: (context, state) {
            final isSubmitting = state.isSubmitting;

            return Scaffold(
              backgroundColor: isDark
                  ? AppColors.darkBackground
                  : const Color(0xFFF8FAFC),
              appBar: AppBar(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 1,
                title: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      pageTitle,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    Text(
                      isTamil
                          ? 'ஹாட்ஸ்பாட் தூய்மை பணி விவரங்கள்'
                          : 'Hotspot Cleaning Record & Worker Logs',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body: SafeArea(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // GPS Warning Banner (Non-blocking)
                        if (!_hasLocationPermission &&
                            _locationError != null) ...[
                          Container(
                            margin: const EdgeInsets.only(bottom: 14),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 14,
                              vertical: 10,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.amber.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: Colors.amber.shade400),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.location_off,
                                  color: Colors.amber.shade800,
                                  size: 20,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    _locationError!,
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      color: isDark
                                          ? Colors.amber.shade200
                                          : Colors.amber.shade900,
                                    ),
                                  ),
                                ),
                                TextButton(
                                  onPressed: _checkLocationPermission,
                                  child: Text(
                                    isTamil ? 'சரிபார்க்க' : 'Enable',
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 12,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],

                        // 1. Location Hierarchy Card (Auto-fetched from Hotspot)
                        _buildLocationHierarchyCard(
                          config: config,
                          isDark: isDark,
                          isTamil: isTamil,
                          lang: lang,
                        ),
                        const SizedBox(height: 20),

                        // 2. Hotspot & Cleaning Details Card
                        _buildSectionHeader(
                          title: isTamil
                              ? 'ஹாட்ஸ்பாட் & தூய்மை விவரங்கள்'
                              : 'Hotspot & Cleaning Details',
                          icon: Icons.cleaning_services_outlined,
                        ),
                        const SizedBox(height: 8),
                        _buildCard(
                          isDark: isDark,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Hotspot Dropdown
                              Text(
                                isTamil ? 'ஹாட்ஸ்பாட் *' : 'Hotspot *',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 6),
                              _buildHotspotDropdown(
                                _filteredHotspots(config),
                                isDark,
                                strings,
                                config,
                              ),
                              const SizedBox(height: 14),

                              // Cleaned By Dropdown
                              Text(
                                isTamil ? 'தூய்மை செய்தவர் *' : 'Cleaned By *',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 6),
                              _buildUserDropdown(users, isDark, strings),
                              const SizedBox(height: 14),

                              // Cleaning Date & Cleaned Status (YES/NO)
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cleaning Date
                                  Expanded(
                                    flex: 6,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isTamil
                                              ? 'தூய்மை தேதி *'
                                              : 'Cleaning Date *',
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
                                          onTap: _selectCleaningDate,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 13,
                                            ),
                                            decoration: BoxDecoration(
                                              color: isDark
                                                  ? Colors.white.withValues(
                                                      alpha: 0.05,
                                                    )
                                                  : Colors.white,
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                              border: Border.all(
                                                color: isDark
                                                    ? Colors.white24
                                                    : Colors.grey[350]!,
                                              ),
                                            ),
                                            child: Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  DateFormat(
                                                    'dd-MM-yyyy',
                                                  ).format(_selectedDate),
                                                  style: const TextStyle(
                                                    fontSize: 13,
                                                  ),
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

                                  // Hotspot Cleaned (YES / NO)
                                  Expanded(
                                    flex: 5,
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          isTamil
                                              ? 'தூய்மை செய்யப்பட்டதா *'
                                              : 'Hotspot Cleaned *',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? Colors.white70
                                                : Colors.grey[800],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Container(
                                          height: 48,
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                          ),
                                          decoration: BoxDecoration(
                                            color: isDark
                                                ? Colors.white.withValues(
                                                    alpha: 0.05,
                                                  )
                                                : Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                            border: Border.all(
                                              color: isDark
                                                  ? Colors.white24
                                                  : Colors.grey[350]!,
                                            ),
                                          ),
                                          child: Row(
                                            mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                _hotspotCleaned,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.bold,
                                                  color:
                                                      _hotspotCleaned == 'YES'
                                                      ? AppColors.completed
                                                      : AppColors.error,
                                                ),
                                              ),
                                              Switch(
                                                value: _hotspotCleaned == 'YES',
                                                activeColor:
                                                    AppColors.completed,
                                                onChanged: (val) {
                                                  setState(() {
                                                    _hotspotCleaned = val
                                                        ? 'YES'
                                                        : 'NO';
                                                  });
                                                },
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),

                              // Status Dropdown
                              Text(
                                isTamil ? 'நிலை *' : 'Status *',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 6),
                              Builder(
                                builder: (context) {
                                  final configStatuses =
                                      config?.inspectionStatuses ?? const [];
                                  final statusOptions =
                                      configStatuses.isNotEmpty
                                      ? configStatuses
                                      : const [
                                          ConfigStatusItem(
                                            key: 'completed',
                                            value: 'Completed (நிறைவடைந்தது)',
                                          ),
                                          ConfigStatusItem(
                                            key: 'in_progress',
                                            value: 'In Progress (பணியில் உள்ளது)',
                                          ),
                                          ConfigStatusItem(
                                            key: 'pending',
                                            value: 'Pending (நிலுவையில்)',
                                          ),
                                          ConfigStatusItem(
                                            key: 'draft',
                                            value: 'Draft (வரைவு)',
                                          ),
                                        ];
                                  final matched = statusOptions
                                      .where(
                                        (s) =>
                                            s.key.toLowerCase() ==
                                            _status.toLowerCase(),
                                      )
                                      .firstOrNull;
                                  final effectiveStatus = matched != null
                                      ? matched.key
                                      : statusOptions.first.key;

                                  return DropdownButtonFormField<String>(
                                    value: effectiveStatus,
                                    isExpanded: true,
                                    decoration: _buildFieldDecoration(
                                      isDark: isDark,
                                    ),
                                    items: statusOptions
                                        .map(
                                          (s) => DropdownMenuItem<String>(
                                            value: s.key,
                                            child: Text(s.value),
                                          ),
                                        )
                                        .toList(),
                                    onChanged: (val) {
                                      if (val != null) {
                                        setState(() => _status = val);
                                      }
                                    },
                                  );
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 3. Waste Collection & Team Card
                        _buildSectionHeader(
                          title: isTamil
                              ? 'கழிவு சேகரிப்பு & பணியாளர் விவரங்கள்'
                              : 'Waste Collection & Team',
                          icon: Icons.scale_outlined,
                        ),
                        const SizedBox(height: 8),
                        _buildCard(
                          isDark: isDark,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Total Weight (kg)
                              Text(
                                isTamil
                                    ? 'மொத்த எடை (கிலோ) *'
                                    : 'Total Weight (kg) *',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _weightController,
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                decoration: _buildFieldDecoration(
                                  isDark: isDark,
                                  suffix: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    child: const Text(
                                      'kg',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                        color: Colors.grey,
                                      ),
                                    ),
                                  ),
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Please enter total weight';
                                  }
                                  return null;
                                },
                              ),
                              const SizedBox(height: 14),

                              // Team Members
                              Text(
                                isTamil
                                    ? 'பணியாளர் குழு *'
                                    : 'Team Members (team_members[]) *',
                                style: TextStyle(
                                  fontSize: 12.5,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? Colors.white70
                                      : Colors.grey[800],
                                ),
                              ),
                              const SizedBox(height: 6),
                              TextFormField(
                                controller: _teamMembersController,
                                decoration: _buildFieldDecoration(
                                  isDark: isDark,
                                  hintText: '',
                                ),
                                validator: (val) {
                                  if (val == null || val.trim().isEmpty) {
                                    return 'Please enter team member name';
                                  }
                                  return null;
                                },
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 4. Remarks & Operational Notes Card
                        _buildSectionHeader(
                          title: isTamil
                              ? 'குறிப்புகள் & செயல்பாட்டு குறிப்புக்கள்'
                              : 'Remarks & Operational Notes',
                          icon: Icons.notes_outlined,
                        ),
                        const SizedBox(height: 8),
                        _buildCard(
                          isDark: isDark,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TextFormField(
                                controller: _remarksController,
                                maxLines: 3,
                                decoration: InputDecoration(
                                  hintText: isTamil
                                      ? 'தூய்மை பணி குறிப்புகள் உள்ளிடவும்...'
                                      : 'Enter any cleaning notes or remarks...',
                                  hintStyle: const TextStyle(fontSize: 12),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 5. Photo Proof Uploads Card
                        _buildSectionHeader(
                          title: isTamil
                              ? 'புகைப்பட ஆதாரங்கள் (முன், போது, பின்)'
                              : 'Photo Proof Uploads (before, during & after)',
                          icon: Icons.camera_alt_outlined,
                        ),
                        const SizedBox(height: 8),
                        _buildCard(
                          isDark: isDark,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              // Existing photos if edit mode
                              if (isEdit &&
                                  (_existingBeforePhotos.isNotEmpty ||
                                      _existingDuringPhotos.isNotEmpty ||
                                      _existingAfterPhotos.isNotEmpty)) ...[
                                Text(
                                  isTamil
                                      ? 'தற்போதைய சர்வர் புகைப்படங்கள்'
                                      : 'Current Server Photos',
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                _buildExistingPhotosRow(
                                  isDark: isDark,
                                  isTamil: isTamil,
                                ),
                                const Divider(height: 24),
                              ],

                              // Before Photos
                              _buildPhotoListCard(
                                title: strings.beforePhotos,
                                fieldKey: 'before_photos[]',
                                subtitle:
                                    'Photos taken before commencing cleaning',
                                color: Colors.amber.shade800,
                                photos: _beforePhotos,
                                onAdd: () =>
                                    _pickImageFor(targetList: _beforePhotos),
                                onRemove: (idx) =>
                                    setState(() => _beforePhotos.removeAt(idx)),
                                isDark: isDark,
                              ),
                              const SizedBox(height: 14),

                              // During Photos
                              _buildPhotoListCard(
                                title: strings.duringPhotos,
                                fieldKey: 'during_photos[]',
                                subtitle: 'Cleaning team actively in progress',
                                color: const Color(0xFF0284C7),
                                photos: _duringPhotos,
                                onAdd: () =>
                                    _pickImageFor(targetList: _duringPhotos),
                                onRemove: (idx) =>
                                    setState(() => _duringPhotos.removeAt(idx)),
                                isDark: isDark,
                              ),
                              const SizedBox(height: 14),

                              // After Photos
                              _buildPhotoListCard(
                                title: strings.afterPhotos,
                                fieldKey: 'after_photos[]',
                                subtitle:
                                    'Site after complete cleaning & sanitizing',
                                color: AppColors.completed,
                                photos: _afterPhotos,
                                onAdd: () =>
                                    _pickImageFor(targetList: _afterPhotos),
                                onRemove: (idx) =>
                                    setState(() => _afterPhotos.removeAt(idx)),
                                isDark: isDark,
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 20),

                        // 6. Unit Operations Mapping Card
                        Builder(
                          builder: (context) {
                            final filteredCompostUnits =
                                _getFilteredCompostUnits(config);
                            String? selectedCompostUnitVal =
                                _selectedCompostUnitId?.toString();
                            final hasMatchingCompost = filteredCompostUnits.any(
                              (u) =>
                                  (u.id ?? u.compostUnitCode).toString() ==
                                  selectedCompostUnitVal,
                            );
                            if (!hasMatchingCompost) {
                              selectedCompostUnitVal = null;
                            }

                            final filteredShedUnits = _getFilteredShedUnits(
                              config,
                            );
                            String? selectedShedUnitVal = _selectedShedUnitId
                                ?.toString();
                            final hasMatchingShed = filteredShedUnits.any(
                              (u) =>
                                  (u.id ?? u.shedUnitCode).toString() ==
                                  selectedShedUnitVal,
                            );
                            if (!hasMatchingShed) {
                              selectedShedUnitVal = null;
                            }

                            final filteredDumpsites = _getFilteredDumpsites();
                            String? selectedDumpsiteVal = _selectedDumpsiteId
                                ?.toString();
                            final hasMatchingDumpsite = filteredDumpsites.any(
                              (d) => d.id.toString() == selectedDumpsiteVal,
                            );
                            if (!hasMatchingDumpsite) {
                              selectedDumpsiteVal = null;
                            }

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildSectionHeader(
                                  title: isTamil
                                      ? 'அலகு செயல்பாடுகள் வரைபடம்'
                                      : 'Unit Operations Mapping',
                                  icon: Icons.recycling_outlined,
                                ),
                                const SizedBox(height: 8),
                                _buildCard(
                                  isDark: isDark,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        isTamil
                                            ? 'மாற்றும் இடம் (Transfer Destination) *'
                                            : 'Transfer Destination *',
                                        style: TextStyle(
                                          fontSize: 12.5,
                                          fontWeight: FontWeight.bold,
                                          color: isDark
                                              ? Colors.white70
                                              : Colors.grey[800],
                                        ),
                                      ),
                                      const SizedBox(height: 8),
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
                                            label: isTamil
                                                ? 'குப்பை கொட்டும் இடம்'
                                                : 'Dump Site',
                                            isDark: isDark,
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 14),
                                      if (_operationTargetType ==
                                          'compost') ...[
                                        Text(
                                          isTamil
                                              ? 'உர அலகு (Compost Unit) *'
                                              : 'Compost Unit *',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? Colors.white70
                                                : Colors.grey[800],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        _buildCompostUnitField(
                                          filteredCompostUnits:
                                              filteredCompostUnits,
                                          selectedCompostUnitVal:
                                              selectedCompostUnitVal,
                                          isDark: isDark,
                                          isTamil: isTamil,
                                        ),
                                      ] else if (_operationTargetType ==
                                          'segregation_shed') ...[
                                        Text(
                                          isTamil
                                              ? 'பிரித்தெடுக்கும் கூடம் (Segregation Shed Unit) *'
                                              : 'Segregation Shed Unit *',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? Colors.white70
                                                : Colors.grey[800],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        _buildShedUnitField(
                                          filteredShedUnits: filteredShedUnits,
                                          selectedShedUnitVal:
                                              selectedShedUnitVal,
                                          isDark: isDark,
                                          isTamil: isTamil,
                                        ),
                                      ] else ...[
                                        Text(
                                          isTamil
                                              ? 'குப்பை கொட்டும் இடம் (Dump Site) *'
                                              : 'Dump Site *',
                                          style: TextStyle(
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.bold,
                                            color: isDark
                                                ? Colors.white70
                                                : Colors.grey[800],
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        _buildDumpsiteField(
                                          filteredDumpsites: filteredDumpsites,
                                          selectedDumpsiteVal:
                                              selectedDumpsiteVal,
                                          isDark: isDark,
                                          isTamil: isTamil,
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // 7. Action Buttons (Reset & Save)
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: isSubmitting ? null : _resetForm,
                                icon: const Icon(Icons.close, size: 16),
                                label: Text(
                                  isTamil ? 'மீட்டமை' : 'Reset',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: OutlinedButton.styleFrom(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  foregroundColor: isDark
                                      ? Colors.white70
                                      : const Color(0xFF374151),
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
                                onPressed: isSubmitting ? null : _submitForm,
                                icon: isSubmitting
                                    ? const SizedBox.shrink()
                                    : const Icon(
                                        Icons.check,
                                        size: 18,
                                        color: Colors.white,
                                      ),
                                label: isSubmitting
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child: CircularProgressIndicator(
                                          strokeWidth: 2,
                                          color: Colors.white,
                                        ),
                                      )
                                    : Text(
                                        isEdit
                                            ? (isTamil
                                                  ? 'பதிவை புதுப்பிக்குக'
                                                  : 'Update Cleaning Record')
                                            : (isTamil
                                                  ? 'சேமிக்க'
                                                  : 'Save Cleaning Record'),
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                        ),
                                      ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF16A34A),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 14,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLocationHierarchyCard({
    required AppConfigModel? config,
    required bool isDark,
    required bool isTamil,
    required String lang,
  }) {
    final blockName = _getBlockName(_selectedBlockCode, config, lang);
    final panchayatName = _getPanchayatName(
      _selectedPanchayatCode,
      config,
      lang,
    );

    String facilityBadge = '';
    if (_selectedHotspot != null) {
      facilityBadge = _selectedHotspot!.hotspotCode;
      if (_selectedHotspot!.streetName != null &&
          _selectedHotspot!.streetName!.isNotEmpty) {
        facilityBadge += ' ${_selectedHotspot!.streetName!}';
      }
      if (panchayatName.isNotEmpty || blockName.isNotEmpty) {
        facilityBadge += ' ($panchayatName, $blockName)';
      }
    }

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

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildSectionHeader(
          title: isTamil ? 'இட வரிசை' : 'Location Hierarchy',
          icon: Icons.location_on_outlined,
          badge: isTamil ? 'இடத்தைத் தேர்ந்தெடுக்கவும்' : 'Select Location',
          badgeColor: AppColors.teal,
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(12),
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: AppColors.teal.withValues(alpha: 0.08),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppColors.teal.withValues(alpha: 0.3)),
          ),
          child: Row(
            children: [
              const Icon(Icons.info_outline, size: 18, color: AppColors.teal),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  isTamil
                      ? 'ஹாட்ஸ்பாட்களைப் பார்க்க மாவட்டம், வட்டாரம் மற்றும் ஊராட்சியைத் தேர்ந்தெடுக்கவும்.'
                      : 'Select District, Block, and Panchayat to filter Hotspots.',
                  style: TextStyle(
                    fontSize: 11.5,
                    color: isDark ? Colors.tealAccent : const Color(0xFF0F766E),
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
              if (facilityBadge.isNotEmpty) ...[
                const SizedBox(width: 8),
                Flexible(
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(
                        color: const Color(0xFF10B981).withValues(alpha: 0.5),
                      ),
                    ),
                    child: Text(
                      facilityBadge,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF059669),
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        _buildCard(
          isDark: isDark,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isTamil ? 'மாவட்ட பெயர் *' : 'District Name *',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : Colors.grey[800],
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value:
                    districts.any(
                      (d) => d.districtCode == _selectedDistrictCode,
                    )
                    ? _selectedDistrictCode
                    : null,
                isExpanded: true,
                decoration: _buildFieldDecoration(isDark: isDark),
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
                    final matching = _filteredHotspots(config);
                    _selectedHotspot = matching.isNotEmpty
                        ? matching.first
                        : null;
                  });
                },
                validator: (val) => val == null || val.isEmpty
                    ? 'Please select District'
                    : null,
              ),
              const SizedBox(height: 12),
              Text(
                isTamil ? 'வட்டார பெயர் *' : 'Block Name *',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : Colors.grey[800],
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value: blocks.any((b) => b.blockCode == _selectedBlockCode)
                    ? _selectedBlockCode
                    : null,
                isExpanded: true,
                decoration: _buildFieldDecoration(isDark: isDark),
                hint: Text(isTamil ? '-- வட்டாரம் --' : '-- Choose Block --'),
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
                    final matching = _filteredHotspots(config);
                    _selectedHotspot = matching.isNotEmpty
                        ? matching.first
                        : null;
                  });
                },
                validator: (val) =>
                    val == null || val.isEmpty ? 'Please select Block' : null,
              ),
              const SizedBox(height: 12),
              Text(
                isTamil ? 'ஊராட்சி பெயர் *' : 'Panchayat Name *',
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white70 : Colors.grey[800],
                ),
              ),
              const SizedBox(height: 6),
              DropdownButtonFormField<String>(
                value:
                    panchayats.any(
                      (p) => p.panchayatCode == _selectedPanchayatCode,
                    )
                    ? _selectedPanchayatCode
                    : null,
                isExpanded: true,
                decoration: _buildFieldDecoration(isDark: isDark),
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
                        ),
                      ),
                    )
                    .toList(),
                onChanged: (val) {
                  setState(() {
                    _selectedPanchayatCode = val;
                    final matching = _filteredHotspots(config);
                    _selectedHotspot = matching.isNotEmpty
                        ? matching.first
                        : null;
                  });
                },
                validator: (val) => val == null || val.isEmpty
                    ? 'Please select Panchayat'
                    : null,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildReadOnlyLocationField({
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
            fontSize: 12.5,
            fontWeight: FontWeight.bold,
            color: isDark ? Colors.white70 : Colors.grey[800],
          ),
        ),
        const SizedBox(height: 6),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.05)
                : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? Colors.white12 : const Color(0xFFCBD5E1),
            ),
          ),
          child: Text(
            value,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: isDark ? Colors.white : const Color(0xFF1E293B),
            ),
          ),
        ),
      ],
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
        Icon(icon, size: 18, color: badgeColor ?? AppColors.primary),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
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

  InputDecoration _buildFieldDecoration({
    required bool isDark,
    String? hintText,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hintText,
      hintStyle: const TextStyle(fontSize: 12),
      suffixIcon: suffix,
      filled: true,
      fillColor: isDark ? Colors.white.withValues(alpha: 0.05) : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? Colors.white24 : Colors.grey[350]!,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? Colors.white24 : Colors.grey[350]!,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }

  Widget _buildHotspotDropdown(
    List<ConfigHotspot> hotspots,
    bool isDark,
    AppStrings strings,
    AppConfigModel? config,
  ) {
    final list = List<ConfigHotspot>.from(hotspots);
    if (isEdit &&
        _selectedHotspot != null &&
        !list.any(
          (h) => h.id?.toString() == _selectedHotspot!.id?.toString(),
        )) {
      list.insert(0, _selectedHotspot!);
    }

    if (list.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: Text(
          strings.isTamil
              ? 'தேர்ந்தெடுக்கப்பட்ட இடத்தில் ஹாட்ஸ்பாட்கள் எதுவும் இல்லை.'
              : 'No Hotspots available for the selected location.',
        ),
      );
    }

    final selectedValue =
        list.any(
          (h) =>
              h.id?.toString() == _selectedHotspot?.id?.toString() ||
              h.hotspotCode == _selectedHotspot?.hotspotCode,
        )
        ? list.firstWhere(
            (h) =>
                h.id?.toString() == _selectedHotspot?.id?.toString() ||
                h.hotspotCode == _selectedHotspot?.hotspotCode,
          )
        : null;

    return DropdownButtonFormField<ConfigHotspot>(
      value: selectedValue,
      isExpanded: true,
      hint: Text(strings.isTamil ? '-- ஹாட்ஸ்பாட் --' : '-- Choose Hotspot --'),
      decoration: _buildFieldDecoration(isDark: isDark),
      items: list.map((h) {
        return DropdownMenuItem<ConfigHotspot>(
          value: h,
          child: Text(
            '${h.hotspotCode} - ${h.displayName}',
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (h) => _onHotspotSelected(h),
      validator: (val) => val == null ? 'Please select a Hotspot' : null,
    );
  }

  Widget _buildUserDropdown(
    List<ConfigUser> users,
    bool isDark,
    AppStrings strings,
  ) {
    final list = List<ConfigUser>.from(users);
    if (_selectedUser != null && !list.any((u) => u.id == _selectedUser!.id)) {
      list.insert(0, _selectedUser!);
    }

    if (list.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: const Text('No Users available.'),
      );
    }

    final val = list.any((u) => u.id == _selectedUser?.id)
        ? list.firstWhere((u) => u.id == _selectedUser?.id)
        : list.first;

    return DropdownButtonFormField<ConfigUser>(
      value: val,
      isExpanded: true,
      decoration: _buildFieldDecoration(isDark: isDark),
      items: list.map((u) {
        final label = u.username.isNotEmpty
            ? '${u.name} (@${u.username})'
            : '${u.name} (ID: ${u.id})';
        return DropdownMenuItem<ConfigUser>(
          value: u,
          child: Text(
            label,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (u) {
        if (u != null) setState(() => _selectedUser = u);
      },
      validator: (v) => v == null ? 'Select User' : null,
    );
  }

  Widget _buildCompostUnitDropdown({
    required List<ConfigCompostUnit> compostUnits,
    required bool isDark,
  }) {
    if (compostUnits.isNotEmpty) {
      final list = List<ConfigCompostUnit>.from(compostUnits);
      final currentMatch = list.cast<ConfigCompostUnit?>().firstWhere(
        (c) =>
            c?.id?.toString() == _collectionIdController.text.trim() ||
            c?.compostUnitId.toString() == _collectionIdController.text.trim(),
        orElse: () => null,
      );

      return DropdownButtonFormField<ConfigCompostUnit>(
        value: currentMatch ?? list.first,
        isExpanded: true,
        decoration: _buildFieldDecoration(isDark: isDark),
        items: list.map((c) {
          return DropdownMenuItem<ConfigCompostUnit>(
            value: c,
            child: Text(
              '${c.compostName} (${c.compostUnitId})',
              style: const TextStyle(fontSize: 13),
              overflow: TextOverflow.ellipsis,
            ),
          );
        }).toList(),
        onChanged: (c) {
          if (c != null) {
            setState(() {
              _selectedCompostUnit = c;
              _collectionIdController.text =
                  c.id?.toString() ?? c.compostUnitId;
            });
          }
        },
      );
    }

    return TextFormField(
      controller: _collectionIdController,
      keyboardType: TextInputType.text,
      decoration: _buildFieldDecoration(isDark: isDark, hintText: '1'),
    );
  }

  Widget _buildExistingPhotosRow({
    required bool isDark,
    required bool isTamil,
  }) {
    final allExisting = <MapEntry<String, String>>[];
    for (final p in _existingBeforePhotos) {
      allExisting.add(MapEntry('Before', p));
    }
    for (final p in _existingDuringPhotos) {
      allExisting.add(MapEntry('During', p));
    }
    for (final p in _existingAfterPhotos) {
      allExisting.add(MapEntry('After', p));
    }

    return SizedBox(
      height: 80,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: allExisting.length,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, idx) {
          final entry = allExisting[idx];
          return Stack(
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.4),
                  ),
                ),
                clipBehavior: Clip.antiAlias,
                child: Image.network(
                  entry.value,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    color: Colors.grey.shade300,
                    child: const Icon(Icons.broken_image, size: 24),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  color: Colors.black54,
                  child: Text(
                    entry.key,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 9.5,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPhotoListCard({
    required String title,
    required String fieldKey,
    required String subtitle,
    required Color color,
    required List<File> photos,
    required VoidCallback onAdd,
    required ValueChanged<int> onRemove,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withValues(alpha: 0.03)
            : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? Colors.white12 : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      if (photos.isNotEmpty) ...[
                        const SizedBox(width: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Text(
                            '${photos.length}',
                            style: TextStyle(
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: isDark ? Colors.white60 : Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: onAdd,
                icon: const Icon(Icons.add_a_photo, size: 14),
                label: const Text('Add', style: TextStyle(fontSize: 12)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: color,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
            ],
          ),
          if (photos.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 72,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: photos.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, idx) {
                  final file = photos[idx];
                  return Stack(
                    children: [
                      Container(
                        width: 72,
                        height: 72,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(
                            color: color.withValues(alpha: 0.3),
                          ),
                        ),
                        clipBehavior: Clip.antiAlias,
                        child: Image.file(file, fit: BoxFit.cover),
                      ),
                      Positioned(
                        top: 2,
                        right: 2,
                        child: GestureDetector(
                          onTap: () => onRemove(idx),
                          child: Container(
                            padding: const EdgeInsets.all(2),
                            decoration: const BoxDecoration(
                              color: Colors.black87,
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
      ),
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

  Widget _buildPanchayatFirstPlaceholder(bool isDark, bool isTamil) {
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

  Widget _buildLoadingTargetPlaceholder(String text, bool isDark) {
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
            text,
            style: TextStyle(
              fontSize: 12,
              color: isDark ? Colors.white60 : Colors.grey[600],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyTargetPlaceholder(
    String text,
    VoidCallback onRetry,
    bool isDark,
  ) {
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
              text,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white60 : Colors.grey[600],
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.refresh, size: 18),
            tooltip: 'Retry',
            onPressed: onRetry,
          ),
        ],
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
      return _buildPanchayatFirstPlaceholder(isDark, isTamil);
    }
    if (_isLoadingCompostUnits) {
      return _buildLoadingTargetPlaceholder(
        isTamil ? 'உர அலகுகள் ஏற்றப்படுகின்றன...' : 'Loading compost units...',
        isDark,
      );
    }
    if (filteredCompostUnits.isEmpty) {
      return _buildEmptyTargetPlaceholder(
        isTamil
            ? 'தேர்ந்தெடுக்கப்பட்ட பஞ்சாயத்து/வட்டாரத்திற்கு உர அலகுகள் கிடைக்கவில்லை'
            : 'No compost units found for selected Panchayat/Block',
        _fetchCompostUnitOperations,
        isDark,
      );
    }
    return DropdownButtonFormField<String>(
      value: selectedCompostUnitVal,
      isExpanded: true,
      decoration: _buildFieldDecoration(isDark: isDark),
      hint: Text(
        isTamil
            ? '-- உர அலகைத் தேர்ந்தெடுக்கவும் --'
            : '-- Select Compost Unit --',
      ),
      items: filteredCompostUnits
          .map(
            (u) => DropdownMenuItem<String>(
              value: (u.id ?? u.compostUnitCode).toString(),
              child: Text(u.displayName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (val) => setState(() => _selectedCompostUnitId = val),
    );
  }

  Widget _buildShedUnitField({
    required List<DoorToDoorSegregationShedUnit> filteredShedUnits,
    required String? selectedShedUnitVal,
    required bool isDark,
    required bool isTamil,
  }) {
    if (_selectedPanchayatCode == null || _selectedPanchayatCode!.isEmpty) {
      return _buildPanchayatFirstPlaceholder(isDark, isTamil);
    }
    if (_isLoadingShedUnits) {
      return _buildLoadingTargetPlaceholder(
        isTamil
            ? 'பிரித்தெடுக்கும் கூட அலகுகள் ஏற்றப்படுகின்றன...'
            : 'Loading segregation shed units...',
        isDark,
      );
    }
    if (filteredShedUnits.isEmpty) {
      return _buildEmptyTargetPlaceholder(
        isTamil
            ? 'தேர்ந்தெடுக்கப்பட்ட பஞ்சாயத்து/வட்டாரத்திற்கு பிரித்தெடுக்கும் கூட அலகுகள் இல்லை'
            : 'No segregation shed units found for selected Panchayat/Block',
        _fetchSegregationShedUnitOperations,
        isDark,
      );
    }
    return DropdownButtonFormField<String>(
      value: selectedShedUnitVal,
      isExpanded: true,
      decoration: _buildFieldDecoration(isDark: isDark),
      hint: Text(
        isTamil
            ? '-- பிரித்தெடுக்கும் கூடத்தைத் தேர்ந்தெடுக்கவும் --'
            : '-- Select Segregation Shed Unit --',
      ),
      items: filteredShedUnits
          .map(
            (u) => DropdownMenuItem<String>(
              value: (u.id ?? u.shedUnitCode).toString(),
              child: Text(u.displayName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (val) => setState(() => _selectedShedUnitId = val),
    );
  }

  Widget _buildDumpsiteField({
    required List<DumpsiteEntity> filteredDumpsites,
    required String? selectedDumpsiteVal,
    required bool isDark,
    required bool isTamil,
  }) {
    if (_selectedPanchayatCode == null || _selectedPanchayatCode!.isEmpty) {
      return _buildPanchayatFirstPlaceholder(isDark, isTamil);
    }
    if (_isLoadingDumpsites) {
      return _buildLoadingTargetPlaceholder(
        isTamil
            ? 'குப்பை கொட்டும் இடங்கள் ஏற்றப்படுகின்றன...'
            : 'Loading dump sites...',
        isDark,
      );
    }
    if (filteredDumpsites.isEmpty) {
      return _buildEmptyTargetPlaceholder(
        isTamil
            ? 'தேர்ந்தெடுக்கப்பட்ட பஞ்சாயத்து/வட்டாரத்திற்கு குப்பை கொட்டும் இடங்கள் இல்லை'
            : 'No dump sites found for selected Panchayat/Block',
        _fetchDumpsites,
        isDark,
      );
    }
    return DropdownButtonFormField<String>(
      value: selectedDumpsiteVal,
      isExpanded: true,
      decoration: _buildFieldDecoration(isDark: isDark),
      hint: Text(
        isTamil
            ? '-- குப்பை கொட்டும் இடத்தைத் தேர்ந்தெடுக்கவும் --'
            : '-- Select Dump Site --',
      ),
      items: filteredDumpsites
          .map(
            (d) => DropdownMenuItem<String>(
              value: d.id.toString(),
              child: Text(d.displayName, overflow: TextOverflow.ellipsis),
            ),
          )
          .toList(),
      onChanged: (val) => setState(() => _selectedDumpsiteId = val),
    );
  }
}
