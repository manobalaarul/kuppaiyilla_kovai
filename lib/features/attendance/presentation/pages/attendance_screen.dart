import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/attendance_entity.dart';
import '../bloc/attendance_bloc.dart';
import '../bloc/attendance_event.dart';
import '../bloc/attendance_state.dart';

class AttendanceScreen extends StatefulWidget {
  const AttendanceScreen({super.key});

  @override
  State<AttendanceScreen> createState() => _AttendanceScreenState();
}

class _AttendanceScreenState extends State<AttendanceScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _remarksController = TextEditingController();
  final Set<dynamic> _selectedUserIds = {};
  String _searchQuery = '';
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  bool _isDistrictLocked = false;
  bool _isBlockLocked = false;
  bool _isPanchayatLocked = false;
  File? _capturedImage;
  String? _latitude;
  String? _longitude;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    final authState = context.read<AuthBloc>().state;
    if (authState is Authenticated) {
      final user = authState.user;
      if (user.districtCode != null && user.districtCode!.isNotEmpty) {
        _selectedDistrictCode = user.districtCode;
        _isDistrictLocked = true;
      }
      if (user.blockCode != null && user.blockCode!.isNotEmpty) {
        _selectedBlockCode = user.blockCode;
        _isBlockLocked = true;
      }
      if (user.panchayatCode != null && user.panchayatCode!.isNotEmpty) {
        _selectedPanchayatCode = user.panchayatCode;
        _isPanchayatLocked = true;
      }
    }
    _reloadAttendance();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _determineCurrentPosition();
    });
  }

  void _reloadAttendance() {
    context.read<AttendanceBloc>().add(
          LoadAttendanceDataRequested(
            districtCode: _selectedDistrictCode,
            blockCode: _selectedBlockCode,
            panchayatCode: _selectedPanchayatCode,
          ),
        );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _remarksController.dispose();
    super.dispose();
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
        final lastPos = await Geolocator.getLastKnownPosition();
        if (lastPos != null && mounted) {
          setState(() {
            _latitude = lastPos.latitude.toStringAsFixed(6);
            _longitude = lastPos.longitude.toStringAsFixed(6);
          });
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
            _latitude = pos!.latitude.toStringAsFixed(6);
            _longitude = pos.longitude.toStringAsFixed(6);
          });
        }
      }
    } catch (_) {
    } finally {
      if (mounted) setState(() => _isLocating = false);
    }
  }

  Future<void> _capturePhoto() async {
    final double? lat = _latitude != null ? double.tryParse(_latitude!) : null;
    final double? lng =
        _longitude != null ? double.tryParse(_longitude!) : null;

    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Attendance Photo',
      fallbackLat: lat,
      fallbackLng: lng,
    );

    if (photo != null && mounted) {
      setState(() => _capturedImage = photo);
    }
  }

  void _submitAttendance() {
    if (_selectedUserIds.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select at least one user'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }
    if (_capturedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please capture an attendance photo'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    context.read<AttendanceBloc>().add(
          SubmitAttendanceRequested(
            userIds: _selectedUserIds.toList(),
            image: _capturedImage!,
            latitude: _latitude,
            longitude: _longitude,
            remarks: _remarksController.text.trim(),
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    return BlocListener<AttendanceBloc, AttendanceState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          setState(() {
            _selectedUserIds.clear();
            _capturedImage = null;
            _remarksController.clear();
          });
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
            ),
          );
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
            isTamil ? 'வருகைப் பதிவு (Attendance)' : 'Daily Attendance',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              tooltip: 'Refresh',
              onPressed: _reloadAttendance,
            ),
          ],
          bottom: TabBar(
            controller: _tabController,
            indicatorColor: Colors.white,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            tabs: [
              Tab(
                text: isTamil ? 'வருகை பதிவு' : 'Mark Attendance',
              ),
              Tab(
                text: isTamil ? 'இன்றைய பதிவுகள்' : 'Today Records',
              ),
            ],
          ),
        ),
        body: BlocBuilder<AttendanceBloc, AttendanceState>(
          builder: (context, state) {
            final today = state.todayData;
            final usersData = state.usersData;

            return Column(
              children: [
                if (state.isLoading || _isLocating) ...[
                  const LinearProgressIndicator(minHeight: 3),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    color: isDark
                        ? const Color(0xFF0F172A)
                        : const Color(0xFFF1F5F9),
                    child: Text(
                      state.isLoading
                          ? (isTamil
                              ? 'வருகை விவரங்கள் ஏற்றப்படுகிறது...'
                              : 'Loading attendance data...')
                          : (isTamil
                              ? 'ஜிபிஎஸ் இருப்பிடம் பெறப்படுகிறது...'
                              : 'Fetching GPS coordinates...'),
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : Colors.grey.shade700,
                      ),
                    ),
                  ),
                ],

                // Summary Bar
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  color: isDark
                      ? const Color(0xFF0F172A)
                      : const Color(0xFFF1F5F9),
                  child: Row(
                    children: [
                      _summaryChip(
                        label: 'Present',
                        value: '${today?.presentCount ?? 0}',
                        color: const Color(0xFF15803D),
                      ),
                      const SizedBox(width: 8),
                      _summaryChip(
                        label: 'Total Users',
                        value: '${usersData?.totalUsers ?? 0}',
                        color: const Color(0xFF0284C7),
                      ),
                      const SizedBox(width: 8),
                      _summaryChip(
                        label: 'Unmarked',
                        value: '${usersData?.unmarkedTodayCount ?? 0}',
                        color: const Color(0xFFD97706),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: TabBarView(
                    controller: _tabController,
                    children: [
                      _buildMarkAttendanceTab(
                        state,
                        config,
                        isDark,
                        isTamil,
                      ),
                      _buildTodayRecordsTab(state, isDark, isTamil),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _summaryChip({
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMarkAttendanceTab(
    AttendanceState state,
    AppConfigModel? config,
    bool isDark,
    bool isTamil,
  ) {
    final allUsers = state.usersData?.users ?? [];
    final filteredUsers = allUsers.where((u) {
      if (_selectedDistrictCode != null &&
          _selectedDistrictCode!.isNotEmpty &&
          u.districtCode != null &&
          u.districtCode!.isNotEmpty &&
          u.districtCode != _selectedDistrictCode) {
        return false;
      }
      if (_selectedBlockCode != null &&
          _selectedBlockCode!.isNotEmpty &&
          u.blockCode != null &&
          u.blockCode!.isNotEmpty &&
          u.blockCode != _selectedBlockCode) {
        return false;
      }
      if (_selectedPanchayatCode != null &&
          _selectedPanchayatCode!.isNotEmpty &&
          u.panchayatCode != null &&
          u.panchayatCode!.isNotEmpty &&
          u.panchayatCode != _selectedPanchayatCode) {
        return false;
      }
      if (_searchQuery.isNotEmpty) {
        final q = _searchQuery.toLowerCase();
        final matchesName = u.name.toLowerCase().contains(q);
        final matchesUser = u.username.toLowerCase().contains(q);
        final matchesPanchayat =
            (u.panchayatName ?? '').toLowerCase().contains(q);
        return matchesName || matchesUser || matchesPanchayat;
      }
      return true;
    }).toList();

    final districts = config?.masterDistricts ?? [];
    final blocks = (config?.masterBlocks ?? [])
        .where((b) =>
            _selectedDistrictCode == null ||
            _selectedDistrictCode!.isEmpty ||
            b.districtCode == _selectedDistrictCode)
        .toList();
    final panchayats = (config?.masterPanchayats ?? [])
        .where((p) =>
            _selectedBlockCode == null ||
            _selectedBlockCode!.isEmpty ||
            p.blockCode == _selectedBlockCode)
        .toList();

    final validDistrict =
        districts.any((d) => d.districtCode == _selectedDistrictCode)
            ? _selectedDistrictCode
            : null;
    final validBlock = blocks.any((b) => b.blockCode == _selectedBlockCode)
        ? _selectedBlockCode
        : null;
    final validPanchayat =
        panchayats.any((p) => p.panchayatCode == _selectedPanchayatCode)
            ? _selectedPanchayatCode
            : null;

    return Column(
      children: [
        // District, Block, Panchayat & Search Filters
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: validDistrict,
                      isExpanded: true,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'மாவட்டம்' : 'District',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: [
                        if (!_isDistrictLocked)
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text(
                              'All Districts',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ...districts.map(
                          (d) => DropdownMenuItem<String>(
                            value: d.districtCode,
                            child: Text(
                              d.getName(isTamil ? 'ta' : 'en'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: _isDistrictLocked
                          ? null
                          : (val) {
                              setState(() {
                                _selectedDistrictCode = val;
                                _selectedBlockCode = null;
                                _selectedPanchayatCode = null;
                              });
                              _reloadAttendance();
                            },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: validBlock,
                      isExpanded: true,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'வட்டாரம்' : 'Block',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: [
                        if (!_isBlockLocked)
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text(
                              'All Blocks',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ...blocks.map(
                          (b) => DropdownMenuItem<String>(
                            value: b.blockCode,
                            child: Text(
                              b.getName(isTamil ? 'ta' : 'en'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: _isBlockLocked
                          ? null
                          : (val) {
                              setState(() {
                                _selectedBlockCode = val;
                                _selectedPanchayatCode = null;
                              });
                              _reloadAttendance();
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: validPanchayat,
                      isExpanded: true,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'ஊராட்சி' : 'Panchayat',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: [
                        if (!_isPanchayatLocked)
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text(
                              'All Panchayats',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ...panchayats.map(
                          (p) => DropdownMenuItem<String>(
                            value: p.panchayatCode,
                            child: Text(
                              p.getName(isTamil ? 'ta' : 'en'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: _isPanchayatLocked
                          ? null
                          : (val) {
                              setState(() => _selectedPanchayatCode = val);
                              _reloadAttendance();
                            },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _searchController,
                      decoration: InputDecoration(
                        hintText: isTamil
                            ? 'பெயர் / ஊராட்சி...'
                            : 'Search user...',
                        prefixIcon: const Icon(Icons.search, size: 18),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      onChanged: (v) => setState(() => _searchQuery = v.trim()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),

        // Users List
        Expanded(
          child: filteredUsers.isEmpty
              ? Center(
                  child: Text(
                    state.isLoading
                        ? 'Loading users...'
                        : 'No matching users found',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  itemCount: filteredUsers.length,
                  itemBuilder: (context, index) {
                    final u = filteredUsers[index];
                    final isSelected = _selectedUserIds.contains(u.id);
                    return Card(
                      margin: const EdgeInsets.only(bottom: 8),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: CheckboxListTile(
                        value: u.isMarkedToday ? true : isSelected,
                        onChanged: u.isMarkedToday
                            ? null
                            : (checked) {
                                setState(() {
                                  if (checked == true) {
                                    _selectedUserIds.add(u.id);
                                  } else {
                                    _selectedUserIds.remove(u.id);
                                  }
                                });
                              },
                        title: Row(
                          children: [
                            Expanded(
                              child: Text(
                                u.name,
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (u.isMarkedToday)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF15803D)
                                      .withOpacity(0.12),
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: const Text(
                                  'Marked',
                                  style: TextStyle(
                                    fontSize: 10,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF15803D),
                                  ),
                                ),
                              ),
                          ],
                        ),
                        subtitle: Text(
                          [
                            if (u.roleName != null && u.roleName!.isNotEmpty)
                              u.roleName!,
                            if (u.panchayatName != null &&
                                u.panchayatName!.isNotEmpty)
                              u.panchayatName!,
                            if (u.blockName != null && u.blockName!.isNotEmpty)
                              u.blockName!,
                          ].join(' • '),
                          style: const TextStyle(fontSize: 11),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        controlAffinity: ListTileControlAffinity.leading,
                      ),
                    );
                  },
                ),
        ),

        // Bottom Capture & Submit Panel
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : Colors.white,
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, -2),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.my_location_rounded,
                    size: 14,
                    color: _latitude != null
                        ? const Color(0xFF15803D)
                        : Colors.grey.shade500,
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      (_latitude != null && _longitude != null)
                          ? 'Lat: $_latitude  •  Lng: $_longitude'
                          : (_isLocating
                              ? 'Fetching GPS coordinates...'
                              : 'GPS coordinates not available'),
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: _latitude != null
                            ? (isDark ? Colors.white70 : Colors.grey.shade800)
                            : Colors.grey.shade500,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  OutlinedButton.icon(
                    onPressed: _capturePhoto,
                    icon: const Icon(Icons.camera_alt, size: 18),
                    label: Text(
                      _capturedImage != null ? 'Photo Ready ✓' : 'Take Photo *',
                    ),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: _capturedImage != null
                          ? const Color(0xFF15803D)
                          : AppColors.primary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: TextField(
                      controller: _remarksController,
                      decoration: InputDecoration(
                        hintText: 'Remarks (optional)',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF15803D),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: state.isSubmitting ? null : _submitAttendance,
                  icon: state.isSubmitting
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_circle_rounded),
                  label: Text(
                    state.isSubmitting
                        ? 'Submitting...'
                        : 'Submit Attendance (${_selectedUserIds.length} selected)',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTodayRecordsTab(
    AttendanceState state,
    bool isDark,
    bool isTamil,
  ) {
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;
    final districts = config?.districts ?? [];
    final blocks = (config?.blocks ?? [])
        .where((b) =>
            _selectedDistrictCode == null ||
            _selectedDistrictCode!.isEmpty ||
            b.districtCode == _selectedDistrictCode)
        .toList();
    final panchayats = (config?.masterPanchayats ?? [])
        .where((p) =>
            _selectedBlockCode == null ||
            _selectedBlockCode!.isEmpty ||
            p.blockCode == _selectedBlockCode)
        .toList();

    final validDistrict =
        districts.any((d) => d.districtCode == _selectedDistrictCode)
            ? _selectedDistrictCode
            : null;
    final validBlock = blocks.any((b) => b.blockCode == _selectedBlockCode)
        ? _selectedBlockCode
        : null;
    final validPanchayat =
        panchayats.any((p) => p.panchayatCode == _selectedPanchayatCode)
            ? _selectedPanchayatCode
            : null;

    final rawRecords = state.todayData?.records ?? [];
    final records = rawRecords.where((r) {
      if (_selectedDistrictCode != null &&
          _selectedDistrictCode!.isNotEmpty &&
          r.districtCode != null &&
          r.districtCode!.isNotEmpty &&
          r.districtCode != _selectedDistrictCode) {
        return false;
      }
      if (_selectedBlockCode != null &&
          _selectedBlockCode!.isNotEmpty &&
          r.blockCode != null &&
          r.blockCode!.isNotEmpty &&
          r.blockCode != _selectedBlockCode) {
        return false;
      }
      if (_selectedPanchayatCode != null &&
          _selectedPanchayatCode!.isNotEmpty &&
          r.panchayatCode != null &&
          r.panchayatCode!.isNotEmpty &&
          r.panchayatCode != _selectedPanchayatCode) {
        return false;
      }
      return true;
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
          child: Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: validDistrict,
                      isExpanded: true,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'மாவட்டம்' : 'District',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: [
                        if (!_isDistrictLocked)
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text(
                              'All Districts',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ...districts.map(
                          (d) => DropdownMenuItem<String>(
                            value: d.districtCode,
                            child: Text(
                              d.getName(isTamil ? 'ta' : 'en'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: _isDistrictLocked
                          ? null
                          : (val) {
                              setState(() {
                                _selectedDistrictCode = val;
                                _selectedBlockCode = null;
                                _selectedPanchayatCode = null;
                              });
                              _reloadAttendance();
                            },
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: DropdownButtonFormField<String>(
                      value: validBlock,
                      isExpanded: true,
                      isDense: true,
                      decoration: InputDecoration(
                        labelText: isTamil ? 'வட்டாரம்' : 'Block',
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 9,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      items: [
                        if (!_isBlockLocked)
                          const DropdownMenuItem<String>(
                            value: null,
                            child: Text(
                              'All Blocks',
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ...blocks.map(
                          (b) => DropdownMenuItem<String>(
                            value: b.blockCode,
                            child: Text(
                              b.getName(isTamil ? 'ta' : 'en'),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ),
                      ],
                      onChanged: _isBlockLocked
                          ? null
                          : (val) {
                              setState(() {
                                _selectedBlockCode = val;
                                _selectedPanchayatCode = null;
                              });
                              _reloadAttendance();
                            },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: validPanchayat,
                isExpanded: true,
                isDense: true,
                decoration: InputDecoration(
                  labelText: isTamil ? 'ஊராட்சி' : 'Panchayat',
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 9,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                items: [
                  if (!_isPanchayatLocked)
                    const DropdownMenuItem<String>(
                      value: null,
                      child: Text(
                        'All Panchayats',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ...panchayats.map(
                    (p) => DropdownMenuItem<String>(
                      value: p.panchayatCode,
                      child: Text(
                        p.getName(isTamil ? 'ta' : 'en'),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
                onChanged: _isPanchayatLocked
                    ? null
                    : (val) {
                        setState(() => _selectedPanchayatCode = val);
                        _reloadAttendance();
                      },
              ),
            ],
          ),
        ),
        Expanded(
          child: records.isEmpty
              ? Center(
                  child: Text(
                    state.isLoading
                        ? 'Loading today records...'
                        : 'No attendance records for today yet',
                    style: TextStyle(color: Colors.grey.shade600),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: () async => _reloadAttendance(),
                  child: ListView.separated(
                    padding: const EdgeInsets.all(14),
                    itemCount: records.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final r = records[index];
                      return Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDark ? const Color(0xFF1E293B) : Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: isDark ? Colors.white12 : Colors.grey.shade200,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (r.photoUrl != null && r.photoUrl!.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      r.photoUrl!,
                      width: 60,
                      height: 60,
                      fit: BoxFit.cover,
                      errorBuilder: (_, __, ___) => Container(
                        width: 60,
                        height: 60,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.person),
                      ),
                    ),
                  )
                else
                  Container(
                    width: 60,
                    height: 60,
                    decoration: BoxDecoration(
                      color: AppColors.primary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(Icons.person, color: AppColors.primary),
                  ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              r.userName,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFF15803D).withOpacity(0.12),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              r.statusLabel,
                              style: const TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF15803D),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        [
                          if (r.panchayatName != null) r.panchayatName!,
                          if (r.blockName != null) r.blockName!,
                        ].join(' • '),
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white60 : Colors.grey.shade600,
                        ),
                      ),
                      if (r.punchTime != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          'Punch: ${r.punchTime}',
                          style: const TextStyle(fontSize: 11),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          );
                    },
                  ),
                ),
        ),
      ],
    );
  }
}
