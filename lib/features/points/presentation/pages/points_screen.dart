import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/points_bloc.dart';
import '../bloc/points_event.dart';
import '../bloc/points_state.dart';

class PointsScreen extends StatefulWidget {
  const PointsScreen({super.key});

  @override
  State<PointsScreen> createState() => _PointsScreenState();
}

class _PointsScreenState extends State<PointsScreen> {
  final TextEditingController _remarksController = TextEditingController();
  File? _photo;
  String? _latitude;
  String? _longitude;
  bool _isLocating = false;

  @override
  void initState() {
    super.initState();
    context.read<PointsBloc>().add(const LoadPointsOverviewRequested());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _determineCurrentPosition();
    });
  }

  @override
  void dispose() {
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
    final double? lng = _longitude != null
        ? double.tryParse(_longitude!)
        : null;
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'Bonus Points Activity',
      fallbackLat: lat,
      fallbackLng: lng,
    );
    if (photo != null && mounted) {
      setState(() => _photo = photo);
    }
  }

  void _addBonusPoints() {
    final authState = context.read<AuthBloc>().state;
    final user = authState is Authenticated ? authState.user : null;

    context.read<PointsBloc>().add(
      AddBonusPointsRequested(
        latitude: _latitude,
        longitude: _longitude,
        remarks: _remarksController.text.trim(),
        attendanceDate: DateFormat('yyyy-MM-dd').format(DateTime.now()),
        districtCode: user?.districtCode,
        blockCode: user?.blockCode,
        panchayatCode: user?.panchayatCode,
        image: _photo,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;

    return BlocListener<PointsBloc, PointsState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          setState(() {
            _photo = null;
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
            isTamil ? 'போனஸ் புள்ளிகள் (Bonus Points)' : 'Bonus Points',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          actions: [
            IconButton(
              icon: const Icon(Icons.refresh_rounded),
              onPressed: () {
                context.read<PointsBloc>().add(
                  const LoadPointsOverviewRequested(),
                );
              },
            ),
          ],
        ),
        body: BlocBuilder<PointsBloc, PointsState>(
          builder: (context, state) {
            final today = state.todayStatus;
            final summary = state.summary;
            final history = state.history;
            final canAddNow = today?.canAddPointsNow ?? false;

            return RefreshIndicator(
              onRefresh: () async {
                context.read<PointsBloc>().add(
                  const LoadPointsOverviewRequested(),
                );
              },
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (state.isLoading || _isLocating) ...[
                    const LinearProgressIndicator(minHeight: 3),
                    const SizedBox(height: 4),
                    Text(
                      state.isLoading
                          ? 'Loading bonus points...'
                          : 'Fetching GPS coordinates...',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : Colors.grey.shade700,
                      ),
                    ),
                    const SizedBox(height: 10),
                  ],

                  // Summary Banner
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.white12 : Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.stars_rounded,
                              color: Color(0xFFD97706),
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Text(
                              summary?.currentMonthLabel ??
                                  'Bonus Points Summary',
                              style: const TextStyle(
                                fontSize: 15,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: [
                            _statBox(
                              'Today',
                              '${today?.pointsEarnedToday ?? summary?.pointsToday ?? 0}/${today?.maxDailyPoints ?? 15}',
                              const Color(0xFF15803D),
                            ),
                            const SizedBox(width: 8),
                            _statBox(
                              'This Month',
                              '${today?.monthlyBonusPoints ?? summary?.monthlyBonusPoints ?? 0}',
                              const Color(0xFF0284C7),
                            ),
                            const SizedBox(width: 8),
                            _statBox(
                              'Total',
                              '${today?.totalBonusPoints ?? summary?.totalBonusPoints ?? 0}',
                              const Color(0xFFD97706),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          'Entries Today: ${today?.entriesToday ?? 0} / ${today?.maxEntriesAllowed ?? 3}  •  +${today?.pointsPerEntry ?? 5} pts per entry',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark
                                ? Colors.white70
                                : Colors.grey.shade700,
                          ),
                        ),
                        if (today?.statusMessage != null &&
                            today!.statusMessage!.isNotEmpty) ...[
                          const SizedBox(height: 8),
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: canAddNow
                                  ? const Color(0xFF15803D).withOpacity(0.1)
                                  : Colors.orange.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              today.statusMessage!,
                              style: TextStyle(
                                fontSize: 12,
                                color: canAddNow
                                    ? const Color(0xFF15803D)
                                    : Colors.orange.shade800,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Add Bonus Points Card
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: isDark ? Colors.white12 : Colors.grey.shade200,
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Record Bonus Point Entry',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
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
                                      ? (isDark
                                            ? Colors.white70
                                            : Colors.grey.shade800)
                                      : Colors.grey.shade500,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            OutlinedButton.icon(
                              onPressed: _capturePhoto,
                              icon: const Icon(Icons.camera_alt, size: 16),
                              label: Text(
                                _photo != null ? 'Photo Ready ✓' : 'Photo',
                                style: const TextStyle(fontSize: 12),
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
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          height: 46,
                          child: ElevatedButton.icon(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: const Color(0xFFD97706),
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(10),
                              ),
                            ),
                            onPressed: (!canAddNow || state.isSubmitting)
                                ? null
                                : _addBonusPoints,
                            icon: state.isSubmitting
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.add_circle_outline_rounded),
                            label: Text(
                              state.isSubmitting
                                  ? 'Submitting...'
                                  : (canAddNow
                                        ? 'Add +${today?.pointsPerEntry ?? 5} Bonus Points'
                                        : (today?.nextAvailableTime != null
                                              ? 'Next at ${today!.nextAvailableTime}'
                                              : 'Limit Reached / Wait')),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // History Section
                  const Text(
                    'Points History',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),
                  if ((history?.entries ?? []).isEmpty)
                    Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Text(
                          'No bonus point entries recorded yet',
                          style: TextStyle(color: Colors.grey.shade600),
                        ),
                      ),
                    )
                  else
                    ...history!.entries.map((e) {
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: const Color(
                              0xFFD97706,
                            ).withOpacity(0.15),
                            child: Text(
                              '+${e.pointsAwarded}',
                              style: const TextStyle(
                                color: Color(0xFFD97706),
                                fontWeight: FontWeight.bold,
                                fontSize: 12,
                              ),
                            ),
                          ),
                          title: Text(
                            e.entryLabel.isNotEmpty
                                ? e.entryLabel
                                : 'Bonus Entry #${e.entryNumber}',
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            [
                              if (e.logTime != null) e.logTime!,
                              if (e.remarks != null && e.remarks!.isNotEmpty)
                                e.remarks!,
                            ].join(' • '),
                            style: const TextStyle(fontSize: 11),
                          ),
                          trailing: e.isVerified
                              ? const Icon(
                                  Icons.verified_rounded,
                                  color: Color(0xFF15803D),
                                  size: 18,
                                )
                              : null,
                        ),
                      );
                    }),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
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
            const SizedBox(height: 2),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w600,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
