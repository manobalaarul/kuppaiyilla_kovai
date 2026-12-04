import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:permission_handler/permission_handler.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../bloc/csc_bloc.dart';

typedef AddCscPage = AddCscSheet;

class AddCscSheet extends StatefulWidget {
  const AddCscSheet({super.key});

  static Future<void> show(BuildContext context) {
    return Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => MultiBlocProvider(
          providers: [
            BlocProvider.value(value: context.read<CscBloc>()),
            BlocProvider.value(value: context.read<ConfigBloc>()),
          ],
          child: const AddCscSheet(),
        ),
      ),
    );
  }

  @override
  State<AddCscSheet> createState() => _AddCscSheetState();
}

class _AddCscSheetState extends State<AddCscSheet> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  ConfigCscUnit? _selectedCscUnit;
  ConfigWorker? _selectedWorker;
  String? _selectedInspectionStatus;
  bool _isActive = true;

  late TextEditingController _dateController;
  late TextEditingController _latController;
  late TextEditingController _lngController;

  File? _photoBefore;
  File? _photoAfter;
  File? _photoComplete;

  DateTime _selectedDate = DateTime.now();
  bool _initialized = false;

  bool _isCheckingPermission = true;
  bool _hasLocationPermission = false;
  bool _isFetchingLocation = false;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _dateController = TextEditingController(
      text: DateFormat('dd-MM-yyyy').format(_selectedDate),
    );
    _latController = TextEditingController();
    _lngController = TextEditingController();
    _checkLocationPermission();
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
              'Device GPS location service is turned off. Please turn on Location in device settings.';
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
        });
        await _fetchDeviceLocation();
      } else {
        setState(() {
          _hasLocationPermission = false;
          _isCheckingPermission = false;
          _locationError =
              'Location permission is required to geotag and verify CSC inspection.';
        });
      }
    } catch (e) {
      setState(() {
        _hasLocationPermission = false;
        _isCheckingPermission = false;
        _locationError = 'Error: $e';
      });
    }
  }

  Future<void> _fetchDeviceLocation() async {
    setState(() => _isFetchingLocation = true);
    try {
      final pos = await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.high,
          timeLimit: Duration(seconds: 10),
        ),
      );
      _latController.text = pos.latitude.toStringAsFixed(6);
      _lngController.text = pos.longitude.toStringAsFixed(6);
    } catch (_) {
      try {
        final last = await Geolocator.getLastKnownPosition();
        if (last != null) {
          _latController.text = last.latitude.toStringAsFixed(6);
          _lngController.text = last.longitude.toStringAsFixed(6);
        }
      } catch (_) {}
    } finally {
      if (mounted) setState(() => _isFetchingLocation = false);
    }
  }

  @override
  void dispose() {
    _dateController.dispose();
    _latController.dispose();
    _lngController.dispose();
    super.dispose();
  }

  void _initializeFromConfig(AppConfigModel? config) {
    if (_initialized || config == null) return;
    if (config.cscUnits.isNotEmpty) {
      _selectedCscUnit = config.cscUnits.first;
      if (_selectedCscUnit?.latitude != null &&
          _selectedCscUnit!.latitude!.isNotEmpty) {
        _latController.text = _selectedCscUnit!.latitude!;
      }
      if (_selectedCscUnit?.longitude != null &&
          _selectedCscUnit!.longitude!.isNotEmpty) {
        _lngController.text = _selectedCscUnit!.longitude!;
      }
    }
    if (config.workers.isNotEmpty) {
      _selectedWorker = config.workers.first;
    }
    _initialized = true;
  }

  Future<void> _pickImage({
    required Function(File) onImageSelected,
  }) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'CSC Photo',
    );
    if (photo != null && mounted) {
      onImageSelected(photo);
    }
  }

  Future<void> _selectInspectionDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = DateFormat('dd-MM-yyyy').format(picked);
      });
    }
  }

  void _submitForm() {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedCscUnit == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select a CSC Unit'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedWorker == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an assigned Worker'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    context.read<CscBloc>().add(
          CreateCscRequested(
            masterCscId: _selectedCscUnit!.id,
            cscCode: _selectedCscUnit!.cscCode,
            isActive: _isActive ? 1 : 0,
            workerId: _selectedWorker!.id,
            inspectionDate: _dateController.text.trim(),
            latitude: _latController.text.trim(),
            longitude: _lngController.text.trim(),
            photoBefore: _photoBefore,
            photoAfter: _photoAfter,
            photoComplete: _photoComplete,
            inspectionStatus: _selectedInspectionStatus,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return BlocBuilder<ConfigBloc, ConfigState>(
      builder: (context, configState) {
        final config = configState is ConfigLoaded ? configState.config : null;
        if (!_initialized && config != null) {
          _initializeFromConfig(config);
        }

        final cscUnits = config?.cscUnits ?? [];
        final workers = config?.workers ?? [];
        final inspectionStatuses = config?.inspectionStatuses ?? [];

        return BlocConsumer<CscBloc, CscState>(
          listener: (context, cscState) {
            if (cscState.successMessage != null) {
              Navigator.pop(context);
            } else if (cscState.errorMessage != null) {
              ScaffoldMessenger.of(context).hideCurrentSnackBar();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(cscState.errorMessage!),
                  backgroundColor: AppColors.error,
                  behavior: SnackBarBehavior.floating,
                ),
              );
            }
          },
          builder: (context, cscState) {
            final isSubmitting = cscState.isSubmitting;

            return Scaffold(
              backgroundColor: isDark ? AppColors.darkBackground : AppColors.background,
              appBar: AppBar(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                elevation: 0,
                title: Text(
                  strings.isTamil ? 'CSC செயல்பாடுகள்' : 'CSC Operations',
                  style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                ),
                leading: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  onPressed: () => Navigator.pop(context),
                ),
              ),
              body: SafeArea(
                child: Column(
                  children: [
                    if (_isCheckingPermission)
                    const Expanded(
                      child: Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircularProgressIndicator(),
                            SizedBox(height: 16),
                            Text('Checking GPS permission...'),
                          ],
                        ),
                      ),
                    )
                  else if (!_hasLocationPermission)
                    Expanded(
                      child: _buildLocationRestrictedView(
                        context,
                        isDark,
                        strings,
                      ),
                    )
                  else ...[
                    Expanded(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(20),
                        child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildSectionLabel(
                              icon: Icons.business_rounded,
                              label: strings.masterCsc,
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 8),
                            _buildCscUnitDropdown(cscUnits, isDark, strings),
                            const SizedBox(height: 18),
                            _buildSectionLabel(
                              icon: Icons.badge_outlined,
                              label: strings.worker,
                              color: AppColors.teal,
                            ),
                            const SizedBox(height: 8),
                            _buildWorkerDropdown(workers, isDark, strings),
                            const SizedBox(height: 18),
                            _buildSectionLabel(
                              icon: Icons.assignment_turned_in_outlined,
                              label: strings.isTamil
                                  ? 'ஆய்வு நிலை (Inspection Status)'
                                  : 'Inspection Status',
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 8),
                            _buildInspectionStatusDropdown(
                              inspectionStatuses,
                              isDark,
                              strings,
                            ),
                            const SizedBox(height: 18),
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(
                                  flex: 6,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildSectionLabel(
                                        icon: Icons.calendar_month_outlined,
                                        label: strings.inspectionDate,
                                        color: Colors.amber.shade800,
                                      ),
                                      const SizedBox(height: 8),
                                      TextFormField(
                                        controller: _dateController,
                                        readOnly: true,
                                        onTap: _selectInspectionDate,
                                        decoration: _inputDecoration(
                                          isDark: isDark,
                                          hint: 'DD-MM-YYYY',
                                          prefixIcon: Icons.date_range,
                                          suffix: Icon(
                                            Icons.edit_calendar,
                                            size: 18,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        validator: (val) {
                                          if (val == null ||
                                              val.trim().isEmpty) {
                                            return 'Required';
                                          }
                                          return null;
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  flex: 5,
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      _buildSectionLabel(
                                        icon: Icons.toggle_on_outlined,
                                        label: strings.activeStatus,
                                        color: AppColors.completed,
                                      ),
                                      const SizedBox(height: 8),
                                      Container(
                                        height: 52,
                                        padding: const EdgeInsets.symmetric(
                                            horizontal: 10),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.darkSurface
                                              : Colors.grey.shade50,
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: isDark
                                                ? AppColors.darkCardBorder
                                                : Colors.grey.shade300,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              _isActive
                                                  ? strings.statusActive
                                                  : strings.statusInactive,
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.w600,
                                                color: _isActive
                                                    ? AppColors.completed
                                                    : Colors.grey,
                                              ),
                                            ),
                                            Switch(
                                              value: _isActive,
                                              activeColor: AppColors.completed,
                                              onChanged: (val) {
                                                setState(() => _isActive = val);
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
                            const SizedBox(height: 18),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _buildSectionLabel(
                                  icon: Icons.location_on_outlined,
                                  label:
                                      '${strings.latitude} & ${strings.longitude}',
                                  color: AppColors.info,
                                ),
                                if (_isFetchingLocation)
                                  SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: AppColors.primary,
                                    ),
                                  )
                                else
                                  InkWell(
                                    onTap: _fetchDeviceLocation,
                                    borderRadius: BorderRadius.circular(8),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                          horizontal: 6, vertical: 4),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Icon(Icons.refresh,
                                              size: 16, color: AppColors.primary),
                                          const SizedBox(width: 4),
                                          Text(
                                            strings.isTamil
                                                ? 'GPS புதுப்பி'
                                                : 'Refresh GPS',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: AppColors.primary,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            Row(
                              children: [
                                Expanded(
                                  child: TextFormField(
                                    controller: _latController,
                                    readOnly: true,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    decoration: _inputDecoration(
                                      isDark: isDark,
                                      hint: '13.0827',
                                      prefixText: 'Lat: ',
                                    ),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: TextFormField(
                                    controller: _lngController,
                                    readOnly: true,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                            decimal: true),
                                    decoration: _inputDecoration(
                                      isDark: isDark,
                                      hint: '80.2340',
                                      prefixText: 'Lng: ',
                                    ),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      return null;
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),
                            _buildSectionLabel(
                              icon: Icons.add_a_photo_outlined,
                              label: 'Verification Photo Proofs (3 Required)',
                              color: AppColors.primary,
                            ),
                            const SizedBox(height: 12),
                            _buildPhotoUploadCard(
                              title: strings.photoBefore,
                              subtitle: 'Before cleaning / maintenance work',
                              color: Colors.amber.shade700,
                              file: _photoBefore,
                              onPick: () => _pickImage(
                                onImageSelected: (f) =>
                                    setState(() => _photoBefore = f),
                              ),
                              onRemove: () =>
                                  setState(() => _photoBefore = null),
                              isDark: isDark,
                              strings: strings,
                            ),
                            const SizedBox(height: 12),
                            _buildPhotoUploadCard(
                              title: strings.photoAfter,
                              subtitle: 'After cleaning / progress photo',
                              color: AppColors.teal,
                              file: _photoAfter,
                              onPick: () => _pickImage(
                                onImageSelected: (f) =>
                                    setState(() => _photoAfter = f),
                              ),
                              onRemove: () => setState(() => _photoAfter = null),
                              isDark: isDark,
                              strings: strings,
                            ),
                            const SizedBox(height: 12),
                            _buildPhotoUploadCard(
                              title: strings.photoComplete,
                              subtitle: 'Full facility final completion proof',
                              color: AppColors.completed,
                              file: _photoComplete,
                              onPick: () => _pickImage(
                                onImageSelected: (f) =>
                                    setState(() => _photoComplete = f),
                              ),
                              onRemove: () =>
                                  setState(() => _photoComplete = null),
                              isDark: isDark,
                              strings: strings,
                            ),
                            const SizedBox(height: 30),
                          ],
                        ),
                      ),
                    ),
                  ),
                  _buildBottomBar(context, isSubmitting, strings, isDark),
                ],
              ],
            ),
          ),
        );
          },
        );
      },
    );
  }


  Widget _buildSectionLabel({
    required IconData icon,
    required String label,
    required Color color,
  }) {
    return Row(
      children: [
        Icon(icon, size: 16, color: color),
        const SizedBox(width: 6),
        Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.2,
          ),
        ),
      ],
    );
  }

  Widget _buildCscUnitDropdown(
      List<ConfigCscUnit> cscUnits, bool isDark, AppStrings strings) {
    if (cscUnits.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: const Text('No CSC Units available in master config.'),
      );
    }

    return DropdownButtonFormField<ConfigCscUnit>(
      value: _selectedCscUnit,
      isExpanded: true,
      decoration: _inputDecoration(
        isDark: isDark,
        hint: strings.selectCscUnit,
      ),
      items: cscUnits.map((unit) {
        return DropdownMenuItem<ConfigCscUnit>(
          value: unit,
          child: Text(
            '${unit.cscCode} - ${unit.cscName}',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (unit) {
        if (unit != null) {
          setState(() {
            _selectedCscUnit = unit;
            if (unit.latitude != null && unit.latitude!.isNotEmpty) {
              _latController.text = unit.latitude!;
            }
            if (unit.longitude != null && unit.longitude!.isNotEmpty) {
              _lngController.text = unit.longitude!;
            }
          });
        }
      },
      validator: (val) => val == null ? 'Please select a CSC Unit' : null,
    );
  }

  Widget _buildWorkerDropdown(
      List<ConfigWorker> workers, bool isDark, AppStrings strings) {
    if (workers.isEmpty) {
      return Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.amber.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.amber.shade300),
        ),
        child: const Text('No Workers available in master config.'),
      );
    }

    return DropdownButtonFormField<ConfigWorker>(
      value: _selectedWorker,
      isExpanded: true,
      decoration: _inputDecoration(
        isDark: isDark,
        hint: strings.selectWorker,
      ),
      items: workers.map((w) {
        return DropdownMenuItem<ConfigWorker>(
          value: w,
          child: Text(
            '${w.workerName} (ID: ${w.id})',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
            overflow: TextOverflow.ellipsis,
          ),
        );
      }).toList(),
      onChanged: (w) {
        if (w != null) {
          setState(() => _selectedWorker = w);
        }
      },
      validator: (val) => val == null ? 'Please select a Worker' : null,
    );
  }

  Widget _buildInspectionStatusDropdown(
      List<ConfigStatusItem> statuses, bool isDark, AppStrings strings) {
    final list = statuses.isNotEmpty
        ? statuses
        : const [
            ConfigStatusItem(key: 'cleaned', value: 'Cleaned'),
            ConfigStatusItem(key: 'needs_attention', value: 'Needs Attention'),
            ConfigStatusItem(key: 'not_cleaned', value: 'Not Cleaned'),
          ];

    if (_selectedInspectionStatus == null ||
        !list.any((s) => s.key == _selectedInspectionStatus)) {
      _selectedInspectionStatus = list.first.key;
    }

    return DropdownButtonFormField<String>(
      value: _selectedInspectionStatus,
      isExpanded: true,
      dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
      decoration: _inputDecoration(
        isDark: isDark,
        hint: strings.isTamil
            ? 'ஆய்வு நிலை தேர்வு செய்க'
            : 'Select Inspection Status',
      ),
      items: list.map((st) {
        String label = st.value;
        if (strings.isTamil) {
          if (st.key == 'cleaned') {
            label = 'சுத்தம் செய்யப்பட்டது (Cleaned)';
          } else if (st.key == 'needs_attention') {
            label = 'கவனம் தேவை (Needs Attention)';
          } else if (st.key == 'not_cleaned') {
            label = 'சுத்தம் செய்யப்படவில்லை (Not Cleaned)';
          }
        }
        return DropdownMenuItem<String>(
          value: st.key,
          child: Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
        );
      }).toList(),
      onChanged: (val) {
        if (val != null) {
          setState(() => _selectedInspectionStatus = val);
        }
      },
    );
  }

  Widget _buildPhotoUploadCard({
    required String title,
    required String subtitle,
    required Color color,
    required File? file,
    required VoidCallback onPick,
    required VoidCallback onRemove,
    required bool isDark,
    required AppStrings strings,
  }) {
    final hasFile = file != null && file.existsSync();

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.grey.shade50,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: hasFile
              ? color
              : (isDark ? AppColors.darkCardBorder : Colors.grey.shade300),
          width: hasFile ? 1.5 : 1,
        ),
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: onPick,
            child: Container(
              width: 64,
              height: 64,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: color.withValues(alpha: 0.3)),
              ),
              child: hasFile
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(9),
                      child: Image.file(
                        file,
                        fit: BoxFit.cover,
                        width: 64,
                        height: 64,
                      ),
                    )
                  : Icon(Icons.camera_alt_outlined, color: color, size: 28),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (hasFile) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.check_circle,
                          color: AppColors.completed, size: 16),
                    ],
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  hasFile
                      ? 'Photo attached (${(file.lengthSync() / 1024).toStringAsFixed(1)} KB)'
                      : subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: hasFile
                        ? AppColors.completed
                        : (isDark ? Colors.white60 : Colors.grey.shade600),
                  ),
                ),
              ],
            ),
          ),
          if (hasFile) ...[
            IconButton(
              icon: Icon(Icons.edit, size: 20, color: AppColors.primary),
              tooltip: strings.changePhoto,
              onPressed: onPick,
            ),
            IconButton(
              icon: const Icon(Icons.delete_outline,
                  size: 20, color: AppColors.error),
              tooltip: strings.removePhoto,
              onPressed: onRemove,
            ),
          ] else ...[
            TextButton.icon(
              onPressed: onPick,
              icon: const Icon(Icons.upload_file, size: 16),
              label: const Text('Attach', style: TextStyle(fontSize: 12)),
              style: TextButton.styleFrom(
                foregroundColor: color,
                backgroundColor: color.withValues(alpha: 0.1),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildBottomBar(
      BuildContext context, bool isSubmitting, AppStrings strings, bool isDark) {
    return Container(
      padding: EdgeInsets.fromLTRB(
          20, 12, 20, MediaQuery.of(context).viewInsets.bottom + 16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 50,
        child: ElevatedButton(
          onPressed: isSubmitting ? null : _submitForm,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
            elevation: 2,
          ),
          child: isSubmitting
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      strings.uploadingCscData,
                      style: const TextStyle(
                          color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.cloud_upload_outlined,
                        color: Colors.white),
                    const SizedBox(width: 8),
                    Text(
                      strings.submitBtn,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration({
    required bool isDark,
    required String hint,
    IconData? prefixIcon,
    String? prefixText,
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon != null
          ? Icon(prefixIcon, size: 20, color: AppColors.primary)
          : null,
      prefixText: prefixText,
      prefixStyle: TextStyle(
        fontWeight: FontWeight.w700,
        color: AppColors.primary,
        fontSize: 13,
      ),
      suffixIcon: suffix,
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : Colors.grey.shade50,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : Colors.grey.shade300,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : Colors.grey.shade300,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(
          color: AppColors.primary,
          width: 1.8,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppColors.error),
      ),
    );
  }

  Widget _buildLocationRestrictedView(
    BuildContext context,
    bool isDark,
    AppStrings strings,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.error.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.location_off_rounded,
                size: 56,
                color: AppColors.error,
              ),
            ),
            const SizedBox(height: 20),
            const Text(
              'Location Access Required',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              _locationError ??
                  'This inspection form strictly requires your current GPS location to guarantee authenticity. Please grant location permissions and turn on your device GPS.',
              style: TextStyle(
                fontSize: 14,
                color: isDark ? Colors.white70 : Colors.black87,
                height: 1.4,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: _checkLocationPermission,
              icon: const Icon(Icons.refresh_rounded),
              label: const Text('Grant Permission & Retry'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 14,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 12),
            TextButton.icon(
              onPressed: () => openAppSettings(),
              icon: const Icon(Icons.settings_outlined, size: 18),
              label: const Text('Open App Settings'),
              style: TextButton.styleFrom(
                foregroundColor: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
