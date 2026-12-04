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
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../../door_to_door/domain/entities/door_to_door_entity.dart';
import '../../../door_to_door/domain/repositories/door_to_door_repository.dart';
import '../../domain/entities/dumpsite_cleaning_entity.dart';
import '../../domain/entities/dumpsite_entity.dart';
import '../../domain/repositories/dumpsite_repository.dart';
import '../bloc/dumpsite_bloc.dart';
import '../bloc/dumpsite_event.dart';
import '../bloc/dumpsite_state.dart';

class AddDumpsiteCleaningSheet extends StatefulWidget {
  final DumpsiteCleaningEntity? item;

  const AddDumpsiteCleaningSheet({super.key, this.item});

  static Future<void> show(
    BuildContext context, {
    DumpsiteCleaningEntity? item,
  }) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<DumpsiteBloc>()),
            BlocProvider.value(value: context.read<ConfigBloc>()),
          ],
          child: AddDumpsiteCleaningSheet(item: item),
        ),
      ),
    );
  }

  @override
  State<AddDumpsiteCleaningSheet> createState() =>
      _AddDumpsiteCleaningSheetState();
}

class _AddDumpsiteCleaningSheetState extends State<AddDumpsiteCleaningSheet> {
  final _formKey = GlobalKey<FormState>();

  bool get isEdit => widget.item != null;

  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  String? _selectedHabitationCode;
  dynamic _selectedDumpsiteId;
  dynamic _selectedCleanedById;

  List<DoorToDoorHabitation> _habitations = [];
  bool _isLoadingHabitations = false;
  List<ConfigUser> _editUsers = [];
  bool _isLoadingEditData = false;
  String? _editCleaningDateDisplay;

  late TextEditingController _dumpsiteIdController;
  late TextEditingController _lengthController;
  late TextEditingController _breadthController;
  late TextEditingController _heightController;
  late TextEditingController _ageController;
  late TextEditingController _weightController;
  late TextEditingController _latController;
  late TextEditingController _lngController;
  late TextEditingController _remarksController;

  String _isCleaned = 'YES';
  String _status = 'completed';

  final List<File> _beforePhotos = [];
  final List<File> _duringPhotos = [];
  final List<File> _afterPhotos = [];

  List<String> _existingBeforePhotos = [];
  List<String> _existingDuringPhotos = [];
  List<String> _existingAfterPhotos = [];

  bool _isLocating = false;
  bool _initialized = false;

  @override
  void initState() {
    super.initState();
    final item = widget.item;

    _dumpsiteIdController = TextEditingController(
      text: item?.dumpsiteId?.toString() ?? '',
    );
    _lengthController = TextEditingController(
      text: item?.lengthM != null ? item!.lengthM.toString() : '10.0',
    );
    _breadthController = TextEditingController(
      text: item?.breadthM != null ? item!.breadthM.toString() : '4.0',
    );
    _heightController = TextEditingController(
      text: item?.heightM != null ? item!.heightM.toString() : '2.0',
    );
    _ageController = TextEditingController(
      text: item?.dumpsiteAgeMonths != null
          ? item!.dumpsiteAgeMonths.toString()
          : '6',
    );
    _weightController = TextEditingController(
      text: item?.totalWeightKg ?? '5000',
    );
    _latController = TextEditingController(text: item?.latitude ?? '');
    _lngController = TextEditingController(text: item?.longitude ?? '');
    _remarksController = TextEditingController(text: item?.remarks ?? '');

    if (item != null) {
      _selectedDumpsiteId = item.dumpsiteId;
      _selectedHabitationCode = item.habitationCode;
      _selectedCleanedById = item.cleanedBy;
      _isCleaned = item.isCleaned;
      _status = item.status;
      _existingBeforePhotos = List.from(item.beforePhotos);
      _existingDuringPhotos = List.from(item.duringPhotos);
      _existingAfterPhotos = List.from(item.afterPhotos);
      if ((item.latitude == null || item.latitude!.trim().isEmpty) ||
          (item.longitude == null || item.longitude!.trim().isEmpty)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _determineCurrentPosition();
        });
      }
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _fetchEditDetails();
      });
    } else {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _determineCurrentPosition();
      });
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
        // Populate immediately from last known position if fields are empty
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

  @override
  void dispose() {
    _dumpsiteIdController.dispose();
    _lengthController.dispose();
    _breadthController.dispose();
    _heightController.dispose();
    _ageController.dispose();
    _weightController.dispose();
    _latController.dispose();
    _lngController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  Future<void> _takePhoto(String type) async {
    String title = 'Dumpsite Cleaning Photo';
    if (type == 'before') title = 'Dumpsite Before Cleaning Photo';
    if (type == 'during') title = 'Dumpsite During Cleaning Photo';
    if (type == 'after') title = 'Dumpsite After Cleaning Photo';

    final double? lat = double.tryParse(_latController.text.trim());
    final double? lng = double.tryParse(_lngController.text.trim());

    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: title,
      fallbackLat: lat,
      fallbackLng: lng,
    );

    if (photo != null && mounted) {
      setState(() {
        if (type == 'before') _beforePhotos.add(photo);
        if (type == 'during') _duringPhotos.add(photo);
        if (type == 'after') _afterPhotos.add(photo);
      });
    }
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;

    if (_beforePhotos.isEmpty && _existingBeforePhotos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Before photo is mandatory'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    if (_afterPhotos.isEmpty && _existingAfterPhotos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('After photo is mandatory'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final lengthM = double.tryParse(_lengthController.text.trim()) ?? 0.0;
    final breadthM = double.tryParse(_breadthController.text.trim()) ?? 0.0;
    final heightM = double.tryParse(_heightController.text.trim()) ?? 0.0;
    final area = lengthM * breadthM * heightM;
    final volume = area * 0.8;
    final ageMonths = int.tryParse(_ageController.text.trim()) ?? 0;
    final rawWeight = _weightController.text.trim();
    final weight = rawWeight.isEmpty ? '0.00' : rawWeight;
    final lat = _latController.text.trim();
    final lng = _lngController.text.trim();
    final dumpsiteId = _selectedDumpsiteId ?? _dumpsiteIdController.text.trim();

    final authState = context.read<AuthBloc>().state;
    dynamic currentUserId = 1;
    if (authState is Authenticated) {
      currentUserId = authState.user.id;
    }
    final cleanedById = _selectedCleanedById ?? currentUserId;

    if (isEdit) {
      context.read<DumpsiteBloc>().add(
        UpdateDumpsiteCleaningRequested(
          id: widget.item!.id,
          dumpsiteId: dumpsiteId,
          lengthM: lengthM,
          breadthM: breadthM,
          heightM: heightM,
          area: area,
          volume: volume,
          isCleaned: _isCleaned,
          status: _status,
          latitude: lat,
          longitude: lng,
          dumpsiteAgeMonths: ageMonths,
          totalWeightKg: weight,
          cleanedBy: cleanedById,
          remarks: _remarksController.text.trim(),
          beforePhotos: _beforePhotos,
          duringPhotos: _duringPhotos,
          afterPhotos: _afterPhotos,
        ),
      );
    } else {
      context.read<DumpsiteBloc>().add(
        CreateDumpsiteCleaningRequested(
          dumpsiteId: dumpsiteId,
          lengthM: lengthM,
          breadthM: breadthM,
          heightM: heightM,
          area: area,
          volume: volume,
          isCleaned: _isCleaned,
          status: _status,
          latitude: lat,
          longitude: lng,
          dumpsiteAgeMonths: ageMonths,
          totalWeightKg: weight,
          cleanedBy: cleanedById,
          remarks: _remarksController.text.trim(),
          beforePhotos: _beforePhotos,
          duringPhotos: _duringPhotos,
          afterPhotos: _afterPhotos,
        ),
      );
    }
  }

  void _fetchHabitationsForPanchayatCode(
    String? panchayatCode,
    AppConfigModel? config,
  ) {
    if (panchayatCode == null || panchayatCode.isEmpty) return;
    final panchayats = config?.panchayats ?? [];
    final matching = panchayats.where((p) => p.panchayatCode == panchayatCode);
    final panchayatId = matching.isNotEmpty
        ? matching.first.effectiveId
        : panchayatCode;
    _fetchHabitations(panchayatId);
  }

  Future<void> _fetchHabitations(dynamic panchayatId) async {
    if (panchayatId == null || panchayatId.toString().isEmpty) return;
    if (mounted) {
      setState(() {
        _isLoadingHabitations = true;
        _habitations = [];
      });
    }

    final repo = di.sl<DoorToDoorRepository>();
    final res = await repo.getHabitations(panchayatId);

    if (!mounted) return;
    if (res is Success<List<DoorToDoorHabitation>>) {
      setState(() {
        _isLoadingHabitations = false;
        _habitations = res.data;
        if (!isEdit &&
            _habitations.isNotEmpty &&
            _selectedHabitationCode == null) {
          _selectedHabitationCode = _habitations.first.habitationCode;
        }
      });
    } else {
      setState(() {
        _isLoadingHabitations = false;
      });
    }
  }

  Future<void> _fetchEditDetails() async {
    final item = widget.item;
    if (item == null) return;
    if (mounted) setState(() => _isLoadingEditData = true);

    final repo = di.sl<DumpsiteRepository>();
    final res = await repo.getDumpsiteCleaningEditData(item.id);
    if (!mounted) return;

    if (res is Success<({DumpsiteCleaningEntity cleaning, List<ConfigUser> users})>) {
      final c = res.data.cleaning;
      final configState = context.read<ConfigBloc>().state;
      final config = configState is ConfigLoaded ? configState.config : null;

      setState(() {
        _isLoadingEditData = false;
        _editUsers = res.data.users;
        _selectedDumpsiteId = c.dumpsiteId ?? _selectedDumpsiteId;
        _dumpsiteIdController.text = _selectedDumpsiteId?.toString() ?? '';
        if (c.districtCode != null && c.districtCode!.isNotEmpty) {
          _selectedDistrictCode = c.districtCode;
        }
        if (c.blockCode != null && c.blockCode!.isNotEmpty) {
          _selectedBlockCode = c.blockCode;
        }
        if (c.panchayatCode != null && c.panchayatCode!.isNotEmpty) {
          _selectedPanchayatCode = c.panchayatCode;
        }
        if (c.habitationCode != null && c.habitationCode!.isNotEmpty) {
          _selectedHabitationCode = c.habitationCode;
        }
        _selectedCleanedById = c.cleanedBy ?? _selectedCleanedById;
        _isCleaned = c.isCleaned;
        _status = c.status;
        _editCleaningDateDisplay = c.cleaningDate;
        if (c.lengthM != null) _lengthController.text = c.lengthM.toString();
        if (c.breadthM != null) _breadthController.text = c.breadthM.toString();
        if (c.heightM != null) _heightController.text = c.heightM.toString();
        if (c.dumpsiteAgeMonths != null) {
          _ageController.text = c.dumpsiteAgeMonths.toString();
        }
        if (c.totalWeightKg != null && c.totalWeightKg!.isNotEmpty) {
          _weightController.text = c.totalWeightKg!;
        }
        if (c.latitude != null && c.latitude!.isNotEmpty) {
          _latController.text = c.latitude!;
        }
        if (c.longitude != null && c.longitude!.isNotEmpty) {
          _lngController.text = c.longitude!;
        }
        if (c.remarks != null) _remarksController.text = c.remarks!;
        _existingBeforePhotos = List.from(c.beforePhotos);
        _existingDuringPhotos = List.from(c.duringPhotos);
        _existingAfterPhotos = List.from(c.afterPhotos);
      });

      _fetchHabitationsForPanchayatCode(_selectedPanchayatCode, config);
      _loadDumpsites();
    } else {
      setState(() => _isLoadingEditData = false);
    }
  }

  void _loadDumpsites() {
    context.read<DumpsiteBloc>().add(
      LoadDumpsitesRequested(
        districtCode: _selectedDistrictCode,
        blockCode: _selectedBlockCode,
        panchayatCode: _selectedPanchayatCode,
        habitationCode: _selectedHabitationCode,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    if (!_initialized && config != null) {
      _initialized = true;
      final item = widget.item;
      if (item != null &&
          item.districtCode != null &&
          item.districtCode!.isNotEmpty) {
        _selectedDistrictCode = item.districtCode;
      } else if (config.masterDistricts.isNotEmpty) {
        _selectedDistrictCode = config.masterDistricts.first.districtCode;
      }

      final blocks = config.masterBlocks
          .where((b) => b.districtCode == _selectedDistrictCode)
          .toList();
      if (item != null &&
          item.blockCode != null &&
          item.blockCode!.isNotEmpty) {
        _selectedBlockCode = item.blockCode;
      } else if (blocks.isNotEmpty) {
        _selectedBlockCode = blocks.first.blockCode;
      }

      final panchayats = config.masterPanchayats
          .where((p) => p.blockCode == _selectedBlockCode)
          .toList();
      if (item != null &&
          item.panchayatCode != null &&
          item.panchayatCode!.isNotEmpty) {
        _selectedPanchayatCode = item.panchayatCode;
      } else if (panchayats.isNotEmpty) {
        _selectedPanchayatCode = panchayats.first.panchayatCode;
      }

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        _fetchHabitationsForPanchayatCode(_selectedPanchayatCode, config);
        _loadDumpsites();
      });
    }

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
          title: Text(
            isEdit
                ? (isTamil
                      ? 'குப்பை கொட்டும் இடம் புதுப்பிப்பு'
                      : 'Edit Dump Site Cleaning')
                : (isTamil
                      ? 'குப்பை கொட்டும் இடம் தூய்மை பணி'
                      : 'Record Dump Site Cleaning Work'),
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
              if (_isLoadingEditData) ...[
                const LinearProgressIndicator(minHeight: 3),
                const SizedBox(height: 12),
              ],
              // Hierarchy Location Card
              _buildSectionCard(
                title: isTamil
                    ? 'குப்பை தளம் இருப்பிட விவரங்கள்'
                    : 'Dump Site Location Details',
                icon: Icons.location_on_rounded,
                isDark: isDark,
                child: BlocBuilder<DumpsiteBloc, DumpsiteState>(
                  builder: (context, dumpsiteState) {
                    final districts = config?.masterDistricts ?? [];
                    final blocks = (config?.masterBlocks ?? [])
                        .where((b) => b.districtCode == _selectedDistrictCode)
                        .toList();
                    final panchayats = (config?.masterPanchayats ?? [])
                        .where((p) => p.blockCode == _selectedBlockCode)
                        .toList();

                    // Build habitation options from API or fallback from loaded dumpsites
                    final Map<String, String> habitationOptions = {};
                    for (final h in _habitations) {
                      if (h.habitationCode.isNotEmpty) {
                        habitationOptions[h.habitationCode] = h.getName(
                          isTamil ? 'ta' : 'en',
                        );
                      }
                    }
                    if (habitationOptions.isEmpty) {
                      for (final d in dumpsiteState.dumpsites) {
                        final hCode = d.habitationCode;
                        if (hCode != null && hCode.isNotEmpty) {
                          final matchesPanchayat =
                              _selectedPanchayatCode == null ||
                              d.panchayatCode == null ||
                              d.panchayatCode == _selectedPanchayatCode;
                          if (matchesPanchayat) {
                            habitationOptions[hCode] =
                                (d.habitationName != null &&
                                    d.habitationName!.isNotEmpty)
                                ? d.habitationName!
                                : hCode;
                          }
                        }
                      }
                    }

                    final filteredDumpsites = dumpsiteState.dumpsites.where((
                      d,
                    ) {
                      if (!d.isActive) return false;
                      if (_selectedDistrictCode != null &&
                          d.districtCode != null &&
                          d.districtCode!.isNotEmpty &&
                          d.districtCode != _selectedDistrictCode) {
                        return false;
                      }
                      if (_selectedBlockCode != null &&
                          d.blockCode != null &&
                          d.blockCode!.isNotEmpty &&
                          d.blockCode != _selectedBlockCode) {
                        return false;
                      }
                      if (_selectedPanchayatCode != null &&
                          d.panchayatCode != null &&
                          d.panchayatCode!.isNotEmpty &&
                          d.panchayatCode != _selectedPanchayatCode) {
                        return false;
                      }
                      if (_selectedHabitationCode != null &&
                          _selectedHabitationCode!.isNotEmpty &&
                          d.habitationCode != null &&
                          d.habitationCode!.isNotEmpty &&
                          d.habitationCode != _selectedHabitationCode) {
                        return false;
                      }
                      return true;
                    }).toList();

                    final DumpsiteEntity? matchedDumpsite = filteredDumpsites
                        .where(
                          (d) =>
                              d.id.toString() ==
                              _selectedDumpsiteId?.toString(),
                        )
                        .firstOrNull;

                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // District Dropdown
                        DropdownButtonFormField<String>(
                          value:
                              districts.any(
                                (d) => d.districtCode == _selectedDistrictCode,
                              )
                              ? _selectedDistrictCode
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil ? 'மாவட்டம்' : 'District',
                            prefixIcon: const Icon(Icons.map_rounded),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: districts.map((d) {
                            return DropdownMenuItem(
                              value: d.districtCode,
                              child: Text(
                                d.getName(isTamil ? 'ta' : 'en'),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedDistrictCode = val;
                              _selectedBlockCode = null;
                              _selectedPanchayatCode = null;
                              _selectedHabitationCode = null;
                              _habitations = [];
                              _selectedDumpsiteId = null;
                              _dumpsiteIdController.clear();
                            });
                            _loadDumpsites();
                          },
                        ),
                        const SizedBox(height: 12),

                        // Block Dropdown
                        DropdownButtonFormField<String>(
                          value:
                              blocks.any(
                                (b) => b.blockCode == _selectedBlockCode,
                              )
                              ? _selectedBlockCode
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil ? 'வட்டாரம் (Block)' : 'Block',
                            prefixIcon: const Icon(
                              Icons.holiday_village_rounded,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: blocks.map((b) {
                            return DropdownMenuItem(
                              value: b.blockCode,
                              child: Text(
                                b.getName(isTamil ? 'ta' : 'en'),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedBlockCode = val;
                              _selectedPanchayatCode = null;
                              _selectedHabitationCode = null;
                              _habitations = [];
                              _selectedDumpsiteId = null;
                              _dumpsiteIdController.clear();
                            });
                            _loadDumpsites();
                          },
                        ),
                        const SizedBox(height: 12),

                        // Village / Panchayat Dropdown
                        DropdownButtonFormField<String>(
                          value:
                              panchayats.any(
                                (p) =>
                                    p.panchayatCode == _selectedPanchayatCode,
                              )
                              ? _selectedPanchayatCode
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'கிராமம் / ஊராட்சி'
                                : 'Village / Panchayat',
                            prefixIcon: const Icon(Icons.location_city_rounded),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: panchayats.map((p) {
                            return DropdownMenuItem(
                              value: p.panchayatCode,
                              child: Text(
                                p.getName(isTamil ? 'ta' : 'en'),
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedPanchayatCode = val;
                              _selectedHabitationCode = null;
                              _habitations = [];
                              _selectedDumpsiteId = null;
                              _dumpsiteIdController.clear();
                            });
                            _fetchHabitationsForPanchayatCode(val, config);
                            _loadDumpsites();
                          },
                        ),
                        const SizedBox(height: 12),

                        // Habitation Dropdown
                        DropdownButtonFormField<String>(
                          value:
                              habitationOptions.containsKey(
                                _selectedHabitationCode,
                              )
                              ? _selectedHabitationCode
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'குடியிருப்பு (Habitation)'
                                : 'Habitation',
                            hintText: _isLoadingHabitations
                                ? (isTamil ? 'ஏற்றுகிறது...' : 'Loading...')
                                : (isTamil
                                      ? '-- குடியிருப்பு தேர்வு --'
                                      : '-- Choose Habitation --'),
                            prefixIcon: const Icon(Icons.home_work_outlined),
                            suffixIcon: _isLoadingHabitations
                                ? const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                      ),
                                    ),
                                  )
                                : null,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: habitationOptions.entries.map((entry) {
                            return DropdownMenuItem<String>(
                              value: entry.key,
                              child: Text(
                                entry.value,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (val) {
                            setState(() {
                              _selectedHabitationCode = val;
                              _selectedDumpsiteId = null;
                              _dumpsiteIdController.clear();
                            });
                            _loadDumpsites();
                          },
                        ),
                        const SizedBox(height: 12),

                        // Dump Site Dropdown
                        DropdownButtonFormField<dynamic>(
                          value: matchedDumpsite?.id,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'குப்பை தளம் *'
                                : 'Dump Site *',
                            hintText: isTamil
                                ? '-- குப்பை தளம் தேர்வு --'
                                : '-- Choose Dump Site --',
                            prefixIcon: const Icon(
                              Icons.delete_outline_rounded,
                            ),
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
                          validator: (v) => v == null
                              ? (isTamil ? 'தேவை' : 'Required')
                              : null,
                          onChanged: (val) {
                            setState(() {
                              _selectedDumpsiteId = val;
                              _dumpsiteIdController.text =
                                  val?.toString() ?? '';
                            });
                          },
                        ),
                        if (matchedDumpsite != null &&
                            matchedDumpsite.detailsSummary.isNotEmpty) ...[
                          const SizedBox(height: 12),
                          TextFormField(
                            key: ValueKey('details_${matchedDumpsite.id}'),
                            initialValue: matchedDumpsite.detailsSummary,
                            readOnly: true,
                            maxLines: 2,
                            minLines: 1,
                            decoration: InputDecoration(
                              labelText: isTamil
                                  ? 'குப்பை தளம் விவரங்கள் (பெயர் | தெரு | அடையாளம்)'
                                  : 'Dump Site Details (Name | Street | Landmark)',
                              prefixIcon: const Icon(
                                Icons.info_outline_rounded,
                              ),
                              filled: true,
                              fillColor: isDark
                                  ? Colors.white.withOpacity(0.04)
                                  : Colors.grey.shade100,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                          ),
                        ],
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(height: 16),

              // 2. Inspection & Cleaning Work Details Card
              Builder(
                builder: (context) {
                  final todayStr = DateFormat(
                    'dd-MM-yyyy',
                  ).format(DateTime.now());
                  final effectiveDate =
                      _editCleaningDateDisplay ?? widget.item?.cleaningDate;
                  final displayDate =
                      (isEdit &&
                          effectiveDate != null &&
                          effectiveDate.isNotEmpty)
                      ? effectiveDate
                      : todayStr;
                  final authState = context.watch<AuthBloc>().state;
                  final configUsers = _editUsers.isNotEmpty
                      ? _editUsers
                      : (config?.users ?? []);
                  if (_selectedCleanedById == null && configUsers.isNotEmpty) {
                    final loggedInId = authState is Authenticated
                        ? authState.user.id
                        : null;
                    final matchedAuthUser = loggedInId != null
                        ? configUsers
                              .where(
                                (u) => u.id.toString() == loggedInId.toString(),
                              )
                              .firstOrNull
                        : null;
                    _selectedCleanedById =
                        matchedAuthUser?.id ?? configUsers.first.id;
                  }
                  final matchedCleanedByUser = configUsers
                      .where(
                        (u) =>
                            u.id.toString() == _selectedCleanedById?.toString(),
                      )
                      .firstOrNull;

                  final l =
                      double.tryParse(_lengthController.text.trim()) ?? 0.0;
                  final b =
                      double.tryParse(_breadthController.text.trim()) ?? 0.0;
                  final h =
                      double.tryParse(_heightController.text.trim()) ?? 0.0;
                  final totalArea = l * b * h;
                  final volumeTons = totalArea * 0.8;

                  return _buildSectionCard(
                    title: isTamil
                        ? '2. ஆய்வு மற்றும் தூய்மை பணி விவரங்கள்'
                        : '2. Inspection & Cleaning Work Details',
                    icon: Icons.fact_check_outlined,
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Date of Work / Inspection *
                        TextFormField(
                          key: ValueKey('date_$displayDate'),
                          initialValue: displayDate,
                          readOnly: true,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'பணி / ஆய்வு தேதி *'
                                : 'Date of Work / Inspection *',
                            helperText: isTamil
                                ? 'இன்றைய தேதிக்கு பூட்டப்பட்டுள்ளது ($displayDate)'
                                : 'Date locked to today ($displayDate)',
                            helperStyle: TextStyle(
                              color: Colors.green.shade700,
                              fontSize: 11,
                            ),
                            prefixIcon: const Icon(
                              Icons.calendar_today_rounded,
                            ),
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

                        // Inspected / Cleaned By *
                        DropdownButtonFormField<dynamic>(
                          value: matchedCleanedByUser?.id,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'ஆய்வு / சுத்தம் செய்தவர் *'
                                : 'Inspected / Cleaned By *',
                            hintText: isTamil
                                ? '-- பயனரைத் தேர்வு செய்க --'
                                : '-- Select User --',
                            prefixIcon: const Icon(
                              Icons.person_outline_rounded,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: configUsers.map((u) {
                            final label = u.email.isNotEmpty
                                ? '${u.name} (${u.email})'
                                : u.displayName;
                            return DropdownMenuItem<dynamic>(
                              value: u.id,
                              child: Text(
                                label,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          validator: (v) => v == null
                              ? (isTamil ? 'தேவை' : 'Required')
                              : null,
                          onChanged: (val) =>
                              setState(() => _selectedCleanedById = val),
                        ),
                        const SizedBox(height: 12),

                        // Dumpsite Cleaned? * & Work Status *
                        DropdownButtonFormField<String>(
                          value: _isCleaned,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'குப்பை தளம் சுத்தம் செய்யப்பட்டதா? *'
                                : 'Dumpsite Cleaned? *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(value: 'YES', child: Text('YES')),
                            DropdownMenuItem(value: 'NO', child: Text('NO')),
                          ],
                          onChanged: (val) =>
                              setState(() => _isCleaned = val ?? 'YES'),
                        ),
                        const SizedBox(height: 12),

                        DropdownButtonFormField<String>(
                          value: _status,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: isTamil ? 'பணி நிலை *' : 'Work Status *',
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          items: const [
                            DropdownMenuItem(
                              value: 'completed',
                              child: Text('Completed'),
                            ),
                            DropdownMenuItem(
                              value: 'in_progress',
                              child: Text('In Progress'),
                            ),
                            DropdownMenuItem(
                              value: 'pending',
                              child: Text('Pending'),
                            ),
                          ],
                          onChanged: (val) =>
                              setState(() => _status = val ?? 'completed'),
                        ),
                        const SizedBox(height: 12),

                        // Age of the dumpsite (in months)
                        TextFormField(
                          controller: _ageController,
                          decoration: InputDecoration(
                            labelText: isTamil
                                ? 'குப்பை தளத்தின் வயது (மாதங்களில்)'
                                : 'Age of the dumpsite (in months)',
                            hintText: 'e.g., 14',
                            suffixText: 'months',
                            prefixIcon: const Icon(Icons.schedule_rounded),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),

                        // Length, Breadth, Height
                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _lengthController,
                                decoration: InputDecoration(
                                  labelText: isTamil
                                      ? 'மொத்த நீளம் (m) *'
                                      : 'Total Length (m) *',
                                  hintText: 'e.g., 237',
                                  suffixText: 'm',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _breadthController,
                                decoration: InputDecoration(
                                  labelText: isTamil
                                      ? 'மொத்த அகலம் (m) *'
                                      : 'Total Breadth (m) *',
                                  hintText: 'e.g., 30',
                                  suffixText: 'm',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            Expanded(
                              child: TextFormField(
                                controller: _heightController,
                                decoration: InputDecoration(
                                  labelText: isTamil
                                      ? 'மொத்த உயரம் (m) *'
                                      : 'Total Height (m) *',
                                  hintText: 'e.g., 1.2',
                                  suffixText: 'm',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                validator: (v) => v == null || v.trim().isEmpty
                                    ? 'Required'
                                    : null,
                                onChanged: (_) => setState(() {}),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                key: ValueKey(
                                  'area_${totalArea.toStringAsFixed(2)}',
                                ),
                                initialValue: totalArea.toStringAsFixed(2),
                                readOnly: true,
                                decoration: InputDecoration(
                                  labelText: isTamil
                                      ? 'மொத்த பரப்பளவு (L*B*H)'
                                      : 'Total Area in Mtrs (L*B*H)',
                                  suffixText: 'm³',
                                  filled: true,
                                  fillColor: isDark
                                      ? Colors.white.withOpacity(0.04)
                                      : Colors.grey.shade100,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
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
                              child: TextFormField(
                                key: ValueKey(
                                  'vol_${volumeTons.toStringAsFixed(2)}',
                                ),
                                initialValue: volumeTons.toStringAsFixed(2),
                                readOnly: true,
                                decoration: InputDecoration(
                                  labelText: isTamil
                                      ? 'அளவு டன்கள் (Area*0.8)'
                                      : 'Volume Tons (Area*0.8)',
                                  suffixText: 'Tons',
                                  filled: true,
                                  fillColor: isDark
                                      ? Colors.white.withOpacity(0.04)
                                      : Colors.grey.shade100,
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: TextFormField(
                                controller: _weightController,
                                decoration: InputDecoration(
                                  labelText: isTamil
                                      ? 'மொத்த எடை (kg)'
                                      : 'Total Weight (kg)',
                                  hintText: '0.00',
                                  suffixText: 'kg',
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                keyboardType:
                                    const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 16),

              // 3. GPS Coordinates Card (Mandatory)
              _buildSectionCard(
                title: isTamil
                    ? '3. ஜிபிஎஸ் ஆயத்தொலைவுகள் (கட்டாயம்)'
                    : '3. GPS Coordinates (Mandatory)',
                icon: Icons.my_location_rounded,
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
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
                                  ? 'அட்சரேகை (Latitude) *'
                                  : 'Latitude *',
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
                                  ? 'தீர்க்கரேகை (Longitude) *'
                                  : 'Longitude *',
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
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 4. Photo Documentation Card (Before & After Mandatory)
              _buildSectionCard(
                title: isTamil
                    ? '4. புகைப்பட ஆவணங்கள் (முன் & பின் கட்டாயம்)'
                    : '4. Photo Documentation (Before & After Mandatory)',
                icon: Icons.photo_camera_rounded,
                isDark: isDark,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildPhotoSection(
                      title: isTamil
                          ? 'சுத்தம் செய்வதற்கு முன் (Before) *'
                          : 'Before Photos *',
                      photos: _beforePhotos,
                      existingPhotos: _existingBeforePhotos,
                      onAdd: () => _takePhoto('before'),
                      isDark: isDark,
                    ),
                    const Divider(height: 24),
                    _buildPhotoSection(
                      title: isTamil
                          ? 'பணியின் போது (During)'
                          : 'During Photos',
                      photos: _duringPhotos,
                      existingPhotos: _existingDuringPhotos,
                      onAdd: () => _takePhoto('during'),
                      isDark: isDark,
                    ),
                    const Divider(height: 24),
                    _buildPhotoSection(
                      title: isTamil
                          ? 'பணி முடிந்த பின் (After) *'
                          : 'After Photos *',
                      photos: _afterPhotos,
                      existingPhotos: _existingAfterPhotos,
                      onAdd: () => _takePhoto('after'),
                      isDark: isDark,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // Remarks Card
              _buildSectionCard(
                title: isTamil
                    ? 'குறிப்புகள் / பணி அவதானிப்புகள்'
                    : 'Remarks / Work Observations',
                icon: Icons.notes_rounded,
                isDark: isDark,
                child: TextFormField(
                  controller: _remarksController,
                  maxLines: 3,
                  decoration: InputDecoration(
                    hintText: isTamil
                        ? 'தூய்மை பணி பற்றிய குறிப்புகளை உள்ளிடவும்...'
                        : 'Enter notes or observations...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Submit Button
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
                            ? (isTamil
                                  ? 'சேமிக்கப்படுகிறது...'
                                  : 'Submitting...')
                            : (isEdit
                                  ? (isTamil
                                        ? 'புதுப்பிக்கவும்'
                                        : 'Update Record')
                                  : (isTamil
                                        ? 'பதிவை சேமிக்கவும்'
                                        : 'Save Record')),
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
              Text(
                title,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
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

  Widget _buildPhotoSection({
    required String title,
    required List<File> photos,
    required List<String> existingPhotos,
    required VoidCallback onAdd,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
            OutlinedButton.icon(
              onPressed: onAdd,
              icon: const Icon(Icons.camera_alt, size: 16),
              label: const Text('Add Photo', style: TextStyle(fontSize: 12)),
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
        if (photos.isNotEmpty || existingPhotos.isNotEmpty) ...[
          const SizedBox(height: 8),
          SizedBox(
            height: 72,
            child: ListView(
              scrollDirection: Axis.horizontal,
              children: [
                ...photos.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: Stack(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.file(
                            f,
                            width: 72,
                            height: 72,
                            fit: BoxFit.cover,
                          ),
                        ),
                        Positioned(
                          top: 2,
                          right: 2,
                          child: GestureDetector(
                            onTap: () => setState(() => photos.remove(f)),
                            child: Container(
                              decoration: const BoxDecoration(
                                color: Colors.black54,
                                shape: BoxShape.circle,
                              ),
                              padding: const EdgeInsets.all(2),
                              child: const Icon(
                                Icons.close,
                                size: 14,
                                color: Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                ...existingPhotos.map(
                  (url) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: Image.network(
                        url,
                        width: 72,
                        height: 72,
                        fit: BoxFit.cover,
                        errorBuilder: (_, __, ___) => Container(
                          width: 72,
                          height: 72,
                          color: Colors.grey.shade300,
                          child: const Icon(Icons.broken_image, size: 24),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
