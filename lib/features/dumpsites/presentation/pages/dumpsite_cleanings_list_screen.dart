import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart' as di;
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../config/data/models/config_model.dart';
import '../../../config/presentation/bloc/config_bloc.dart';
import '../../domain/entities/dumpsite_cleaning_entity.dart';
import '../bloc/dumpsite_bloc.dart';
import '../bloc/dumpsite_event.dart';
import '../bloc/dumpsite_state.dart';
import 'add_dumpsite_cleaning_sheet.dart';

class DumpsiteCleaningsListScreen extends StatefulWidget {
  const DumpsiteCleaningsListScreen({super.key});

  @override
  State<DumpsiteCleaningsListScreen> createState() =>
      _DumpsiteCleaningsListScreenState();
}

class _DumpsiteCleaningsListScreenState
    extends State<DumpsiteCleaningsListScreen> {
  String? _selectedDistrictCode;
  String? _selectedBlockCode;
  String? _selectedPanchayatCode;
  bool _filtersInitialized = false;

  @override
  void initState() {
    super.initState();
    context
        .read<DumpsiteBloc>()
        .add(const LoadDumpsiteCleaningsRequested(refresh: true));
  }

  void _onFilterChanged() {
    context.read<DumpsiteBloc>().add(
          LoadDumpsiteCleaningsRequested(
            districtCode: _selectedDistrictCode,
            blockCode: _selectedBlockCode,
            panchayatCode: _selectedPanchayatCode,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final configState = context.watch<ConfigBloc>().state;
    final config = configState is ConfigLoaded ? configState.config : null;

    if (!_filtersInitialized && config != null) {
      _filtersInitialized = true;
      if (config.masterDistricts.isNotEmpty) {
        _selectedDistrictCode = config.masterDistricts.first.districtCode;
      }
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          isTamil
              ? 'குப்பை கொட்டும் இட தூய்மை பணிகள்'
              : 'Dump Site Cleanings',
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Refresh',
            onPressed: () {
              context.read<DumpsiteBloc>().add(
                    LoadDumpsiteCleaningsRequested(
                      refresh: true,
                      districtCode: _selectedDistrictCode,
                      blockCode: _selectedBlockCode,
                      panchayatCode: _selectedPanchayatCode,
                    ),
                  );
            },
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: const Color(0xFF15803D),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add_task_rounded),
        label: Text(
          isTamil ? 'புதிய பணி பதிவு' : 'Record Cleaning',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        onPressed: () => AddDumpsiteCleaningSheet.show(context),
      ),
      body: Column(
        children: [
          // Cascading Filter Header
          Container(
            color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            child: Row(
              children: [
                // Block Filter Dropdown
                Expanded(
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? Colors.white12 : Colors.grey.shade300,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: Text(
                          isTamil ? 'அனைத்து வட்டாரங்கள்' : 'All Blocks',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        value: _selectedBlockCode,
                        items: [
                          DropdownMenuItem<String>(
                            value: null,
                            child: Text(
                              isTamil ? 'அனைத்து வட்டாரங்கள்' : 'All Blocks',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          ...(config?.masterBlocks ?? [])
                              .where((b) =>
                                  _selectedDistrictCode == null ||
                                  b.districtCode == _selectedDistrictCode)
                              .map((b) => DropdownMenuItem(
                                    value: b.blockCode,
                                    child: Text(
                                      b.getName(isTamil ? 'ta' : 'en'),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  )),
                        ],
                        onChanged: (val) {
                          setState(() {
                            _selectedBlockCode = val;
                            _selectedPanchayatCode = null;
                          });
                          _onFilterChanged();
                        },
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Panchayat Filter Dropdown
                Expanded(
                  child: Container(
                    height: 40,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: isDark ? const Color(0xFF1E293B) : Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: isDark ? Colors.white12 : Colors.grey.shade300,
                      ),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        isExpanded: true,
                        hint: Text(
                          isTamil ? 'அனைத்து ஊராட்சிகள்' : 'All Panchayats',
                          style: TextStyle(
                            fontSize: 12,
                            color: isDark ? Colors.white70 : Colors.black87,
                          ),
                        ),
                        value: _selectedPanchayatCode,
                        items: [
                          DropdownMenuItem<String>(
                            value: null,
                            child: Text(
                              isTamil ? 'அனைத்து ஊராட்சிகள்' : 'All Panchayats',
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                          ...(config?.masterPanchayats ?? [])
                              .where((p) =>
                                  _selectedBlockCode == null ||
                                  p.blockCode == _selectedBlockCode)
                              .map((p) => DropdownMenuItem(
                                    value: p.panchayatCode,
                                    child: Text(
                                      p.getName(isTamil ? 'ta' : 'en'),
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  )),
                        ],
                        onChanged: (val) {
                          setState(() => _selectedPanchayatCode = val);
                          _onFilterChanged();
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Main List Content
          Expanded(
            child: BlocBuilder<DumpsiteBloc, DumpsiteState>(
              builder: (context, state) {
                if (state.isLoading && state.cleanings.isEmpty) {
                  return const Center(
                    child: CircularProgressIndicator(),
                  );
                }

                if (state.cleanings.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.cleaning_services_rounded,
                          size: 56,
                          color: Colors.grey.shade400,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          isTamil
                              ? 'தூய்மை பணிகள் எதுவும் கிடைக்கவில்லை'
                              : 'No Dump Site Cleaning records found',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton.icon(
                          onPressed: () => AddDumpsiteCleaningSheet.show(context),
                          icon: const Icon(Icons.add, size: 18),
                          label: Text(
                            isTamil ? 'புதிய பதிவு' : 'Add First Record',
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                          ),
                        ),
                      ],
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async {
                    context.read<DumpsiteBloc>().add(
                          LoadDumpsiteCleaningsRequested(
                            refresh: true,
                            districtCode: _selectedDistrictCode,
                            blockCode: _selectedBlockCode,
                            panchayatCode: _selectedPanchayatCode,
                          ),
                        );
                  },
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 80),
                    itemCount: state.cleanings.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final item = state.cleanings[index];
                      return _buildCleaningCard(context, item, isDark, isTamil);
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCleaningCard(
    BuildContext context,
    DumpsiteCleaningEntity item,
    bool isDark,
    bool isTamil,
  ) {
    final double l = item.lengthM ?? 0.0;
    final double b = item.breadthM ?? 0.0;
    final double h = item.heightM ?? 0.0;
    final String volStr = (l > 0 && b > 0 && h > 0)
        ? '${(l * b * h).toStringAsFixed(1)} m³'
        : 'N/A';

    return Container(
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? Colors.white10 : Colors.grey.shade200,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: Site Name & Status Badge
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Row(
                  children: [
                    const Icon(
                      Icons.delete_sweep_rounded,
                      color: Color(0xFF15803D),
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.dumpsiteName ?? 'Dumpsite #${item.dumpsiteId}',
                        style: const TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFDCFCE7),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.check_circle, size: 12, color: Color(0xFF15803D)),
                    const SizedBox(width: 4),
                    Text(
                      item.status.toUpperCase(),
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF15803D),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Dimension & Weight Badges
          Wrap(
            spacing: 8,
            runSpacing: 6,
            children: [
              _buildMetricChip(
                icon: Icons.square_foot_rounded,
                label: '$l x $b x $h m',
                isDark: isDark,
              ),
              _buildMetricChip(
                icon: Icons.view_in_ar_rounded,
                label: volStr,
                isDark: isDark,
              ),
              if (item.totalWeightKg != null && item.totalWeightKg!.isNotEmpty)
                _buildMetricChip(
                  icon: Icons.scale_rounded,
                  label: '${item.totalWeightKg} kg',
                  isDark: isDark,
                ),
              if (item.dumpsiteAgeMonths != null)
                _buildMetricChip(
                  icon: Icons.calendar_today_rounded,
                  label: '${item.dumpsiteAgeMonths} mos old',
                  isDark: isDark,
                ),
            ],
          ),

          // Photos Preview Row (if any)
          if (item.beforePhotos.isNotEmpty ||
              item.duringPhotos.isNotEmpty ||
              item.afterPhotos.isNotEmpty) ...[
            const SizedBox(height: 10),
            SizedBox(
              height: 52,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: [
                  ...item.beforePhotos.map((url) => _buildPhotoThumb(url, 'Before')),
                  ...item.duringPhotos.map((url) => _buildPhotoThumb(url, 'During')),
                  ...item.afterPhotos.map((url) => _buildPhotoThumb(url, 'After')),
                ],
              ),
            ),
          ],

          if (item.remarks != null && item.remarks!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(
              item.remarks!,
              style: TextStyle(
                fontSize: 12,
                color: isDark ? Colors.white70 : Colors.grey.shade700,
                fontStyle: FontStyle.italic,
              ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],

          const SizedBox(height: 8),
          const Divider(height: 12),

          // Footer Row: Officer & Edit action
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                item.cleanedByName != null
                    ? 'By: ${item.cleanedByName}'
                    : (item.cleaningDate ?? 'Verified'),
                style: TextStyle(
                  fontSize: 11,
                  color: isDark ? Colors.white60 : Colors.grey.shade600,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.edit_outlined, size: 18),
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                tooltip: 'Edit record',
                onPressed: () => AddDumpsiteCleaningSheet.show(context, item: item),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String label,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF0F172A) : const Color(0xFFF1F5F9),
        borderRadius: BorderRadius.circular(6),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: AppColors.primary),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w500,
              color: isDark ? Colors.white70 : Colors.black87,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPhotoThumb(String url, String tag) {
    return Padding(
      padding: const EdgeInsets.only(right: 6),
      child: Stack(
        alignment: Alignment.bottomCenter,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: Image.network(
              url,
              width: 52,
              height: 52,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                width: 52,
                height: 52,
                color: Colors.grey.shade300,
                child: const Icon(Icons.broken_image, size: 16),
              ),
            ),
          ),
          Container(
            width: 52,
            color: Colors.black54,
            padding: const EdgeInsets.symmetric(vertical: 1),
            child: Text(
              tag,
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 8, color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
