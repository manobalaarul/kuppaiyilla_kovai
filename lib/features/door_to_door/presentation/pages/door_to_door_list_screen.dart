import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/app_strings.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../../../core/services/app_module_service.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/door_to_door_bloc.dart';
import 'add_door_to_door_inspection_screen.dart';
import 'add_door_to_door_sheet.dart';
import 'door_to_door_inspections_list_screen.dart';

class DoorToDoorListScreen extends StatefulWidget {
  final bool isEmbedded;

  const DoorToDoorListScreen({super.key, this.isEmbedded = false});

  @override
  State<DoorToDoorListScreen> createState() => _DoorToDoorListScreenState();
}

class _DoorToDoorListScreenState extends State<DoorToDoorListScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Trigger initial load if not already loaded
    final bloc = context.read<DoorToDoorBloc>();
    if (bloc.state.allItems.isEmpty && !bloc.state.isLoading) {
      bloc.add(const LoadDoorToDoorListRequested());
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(String raw) {
    try {
      final dt = DateTime.parse(raw);
      return DateFormat('dd-MM-yyyy').format(dt);
    } catch (_) {
      return raw.split('T').first;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTamil =
        context.watch<LanguageBloc>().state.language == AppLanguage.tamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = isTamil ? 'ta' : 'en';

    final d2dState = context.watch<DoorToDoorBloc>().state;
    final authState = context.watch<AuthBloc>().state;
    final currentUser = authState is Authenticated ? authState.user : null;
    final hideInspections = AppModuleService.isDoorToDoorOnlyRole(currentUser);
    final allItems = d2dState.allItems;
    final filteredItems = d2dState.filteredItems;
    final isLoading = d2dState.isLoading;
    final totalWeight = d2dState.totalWeight;

    final content = Column(
      children: [
        // Top Stats Summary Card
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: isDark
                    ? [AppColors.accent, const Color(0xFF1E3A8A)]
                    : [AppColors.primary, AppColors.accent],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withValues(alpha: 0.25),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatPill(
                  label: isTamil ? 'மொத்த சேகரிப்புகள்' : 'Collections',
                  value: '${allItems.length}',
                  icon: Icons.checklist_rounded,
                ),
                Container(height: 36, width: 1, color: Colors.white24),
                _buildStatPill(
                  label: isTamil ? 'மொத்த எடை (kg)' : 'Total Weight',
                  value: totalWeight > 0
                      ? '${totalWeight.toStringAsFixed(1)} kg'
                      : '0.0 kg',
                  icon: Icons.scale_rounded,
                ),
              ],
            ),
          ),
        ),

        // Search Bar & Action
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  onChanged: (val) {
                    context.read<DoorToDoorBloc>().add(
                      SearchDoorToDoorEvent(val.trim()),
                    );
                  },
                  decoration: InputDecoration(
                    hintText: isTamil
                        ? 'வாகனம், ஊராட்சி அல்லது தேதி மூலம் தேடுக...'
                        : 'Search vehicle, panchayat, or date...',
                    hintStyle: TextStyle(
                      fontSize: 13,
                      color: isDark ? Colors.white38 : Colors.grey[400],
                    ),
                    prefixIcon: const Icon(Icons.search, size: 20),
                    suffixIcon: _searchController.text.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear, size: 18),
                            onPressed: () {
                              _searchController.clear();
                              context.read<DoorToDoorBloc>().add(
                                const SearchDoorToDoorEvent(''),
                              );
                            },
                          )
                        : null,
                    filled: true,
                    fillColor: isDark ? AppColors.darkSurface : Colors.white,
                    contentPadding: const EdgeInsets.symmetric(vertical: 10),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: isDark
                            ? AppColors.darkCardBorder
                            : const Color(0xFFE5E7EB),
                      ),
                    ),
                  ),
                ),
              ),
              if (!hideInspections) ...[
                const SizedBox(width: 8),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DoorToDoorInspectionsListScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.assignment_turned_in_outlined, size: 16),
                  label: Text(isTamil ? 'ஆய்வு அறிக்கை' : 'Inspection Report'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primary,
                    side: BorderSide(color: AppColors.primary),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 12,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ],
              const SizedBox(width: 8),
              ElevatedButton.icon(
                onPressed: () async {
                  final added = await AddDoorToDoorSheet.show(context);
                  if (added == true && context.mounted) {
                    context.read<DoorToDoorBloc>().add(
                      const LoadDoorToDoorListRequested(refresh: true),
                    );
                  }
                },
                icon: const Icon(Icons.add, size: 18),
                label: Text(isTamil ? 'சேர்' : 'New'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ],
          ),
        ),

        // List View
        Expanded(
          child: RefreshIndicator(
            onRefresh: () async {
              context.read<DoorToDoorBloc>().add(
                const LoadDoorToDoorListRequested(refresh: true),
              );
            },
            child: isLoading && allItems.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filteredItems.isEmpty
                ? LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      physics: const AlwaysScrollableScrollPhysics(),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: constraints.maxHeight,
                        ),
                        child: Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.inbox_outlined,
                                size: 56,
                                color: isDark
                                    ? Colors.white24
                                    : Colors.grey[300],
                              ),
                              const SizedBox(height: 12),
                              Text(
                                isTamil
                                    ? 'பதிவுகள் எதுவும் இல்லை'
                                    : 'No Door to Door collections recorded yet',
                                style: TextStyle(
                                  fontSize: 14,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.grey[600],
                                ),
                              ),
                              const SizedBox(height: 16),
                              ElevatedButton.icon(
                                onPressed: () async {
                                  final added = await AddDoorToDoorSheet.show(
                                    context,
                                  );
                                  if (added == true && context.mounted) {
                                    context.read<DoorToDoorBloc>().add(
                                      const LoadDoorToDoorListRequested(
                                        refresh: true,
                                      ),
                                    );
                                  }
                                },
                                icon: const Icon(Icons.add),
                                label: Text(
                                  isTamil
                                      ? 'புதிய சேகரிப்பு சேர்க்க'
                                      : 'Add Door to Door Collection',
                                ),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(16, 8, 16, 80),
                    itemCount: filteredItems.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) {
                      final item = filteredItems[index];

                      final districtName = item.getDistrictName(lang);
                      final blockName = item.getBlockName(lang);
                      final panchayatName = item.getPanchayatName(lang);
                      final habitationName = item.getHabitationName(lang);
                      final streetName = item.getStreetName(lang);

                      return Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: isDark ? AppColors.darkSurface : Colors.white,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: isDark
                                ? AppColors.darkCardBorder
                                : const Color(0xFFE5E7EB),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(
                                alpha: isDark ? 0.2 : 0.03,
                              ),
                              blurRadius: 6,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Top row: Vehicle + Weight
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.all(8),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.1,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Icon(
                                        Icons.local_shipping_outlined,
                                        color: AppColors.primary,
                                        size: 18,
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          item.vehicleNumber,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 15,
                                            color: isDark
                                                ? Colors.white
                                                : const Color(0xFF1F2937),
                                          ),
                                        ),
                                        if (item.driver != null &&
                                            item.driver.toString().isNotEmpty)
                                          Text(
                                            '${isTamil ? 'ஓட்டுநர்' : 'Driver'}: #${item.driver}',
                                            style: TextStyle(
                                              fontSize: 11,
                                              color: isDark
                                                  ? Colors.white60
                                                  : Colors.grey[600],
                                            ),
                                          ),
                                      ],
                                    ),
                                  ],
                                ),
                                Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.12,
                                        ),
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                      child: Text(
                                        ' kg',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                          color: AppColors.primary,
                                        ),
                                      ),
                                    ),
                                    if (!hideInspections) ...[
                                      const SizedBox(width: 4),
                                      // Clipboard icon for Add D2D Inspection
                                      IconButton(
                                        tooltip: isTamil
                                            ? 'ஆய்வு சேர்க்க'
                                            : 'Add Inspection',
                                        icon: Text(
                                          'IN',
                                          style: TextStyle(
                                            fontSize: 15,
                                            fontWeight: FontWeight.bold,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        onPressed: () async {
                                          final added =
                                              await AddDoorToDoorInspectionScreen.show(
                                                context,
                                                collectionId: item.id,
                                                collection: item,
                                              );
                                          if (added == true && context.mounted) {
                                            context.read<DoorToDoorBloc>().add(
                                              const LoadDoorToDoorListRequested(
                                                refresh: true,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                    // Edit option: if status is close, don't show edit option
                                    if (!item.isClosed) ...[
                                      IconButton(
                                        tooltip: isTamil ? 'திருத்து' : 'Edit',
                                        icon: const Icon(
                                          Icons.edit_outlined,
                                          size: 20,
                                          color: Color(0xFF0284C7),
                                        ),
                                        padding: EdgeInsets.zero,
                                        constraints: const BoxConstraints(
                                          minWidth: 32,
                                          minHeight: 32,
                                        ),
                                        onPressed: () async {
                                          final updated =
                                              await AddDoorToDoorSheet.show(
                                                context,
                                                editItem: item,
                                              );
                                          if (updated == true &&
                                              context.mounted) {
                                            context.read<DoorToDoorBloc>().add(
                                              const LoadDoorToDoorListRequested(
                                                refresh: true,
                                              ),
                                            );
                                          }
                                        },
                                      ),
                                    ],
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Divider(height: 1),
                            const SizedBox(height: 10),

                            // Location row: Panchayat / Block / District
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.location_on_outlined,
                                  size: 15,
                                  color: isDark
                                      ? Colors.white60
                                      : Colors.grey[600],
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '$panchayatName, $blockName, $districtName',
                                    style: TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w500,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.grey[800],
                                    ),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            ),

                            // Street & Habitation row (if available)
                            if ((streetName != null && streetName.isNotEmpty) ||
                                (habitationName != null &&
                                    habitationName.isNotEmpty)) ...[
                              const SizedBox(height: 6),
                              Padding(
                                padding: const EdgeInsets.only(left: 21),
                                child: Text(
                                  [
                                    if (streetName != null &&
                                        streetName.isNotEmpty)
                                      streetName,
                                    if (habitationName != null &&
                                        habitationName.isNotEmpty)
                                      habitationName,
                                  ].join(' - '),
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: isDark
                                        ? Colors.white54
                                        : Colors.grey[600],
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                            ],

                            const SizedBox(height: 8),

                            // Meta details: Date & Team / Unit Badges
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Row(
                                  children: [
                                    Icon(
                                      Icons.calendar_today_outlined,
                                      size: 13,
                                      color: isDark
                                          ? Colors.white60
                                          : Colors.grey[600],
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      _formatDate(item.collectionDate),
                                      style: TextStyle(
                                        fontSize: 12,
                                        color: isDark
                                            ? Colors.white70
                                            : Colors.grey[700],
                                      ),
                                    ),
                                  ],
                                ),
                                Wrap(
                                  spacing: 6,
                                  children: [
                                    if (item.status != null &&
                                        item.status!.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: item.isClosed
                                              ? Colors.grey.withValues(
                                                  alpha: 0.2,
                                                )
                                              : const Color(
                                                  0xFF10B981,
                                                ).withValues(alpha: 0.15),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          item.isClosed
                                              ? (isTamil
                                                    ? 'மூடப்பட்டது (Close)'
                                                    : 'Close')
                                              : (isTamil
                                                    ? 'திறந்தது (Open)'
                                                    : 'Open'),
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: item.isClosed
                                                ? (isDark
                                                      ? Colors.grey[400]
                                                      : Colors.grey[700])
                                                : const Color(0xFF059669),
                                          ),
                                        ),
                                      ),
                                    if (item.teamMembers.isNotEmpty)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.1,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          '${item.teamMembers.length} ${isTamil ? 'பணியாளர்கள்' : 'Members'}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: AppColors.primary,
                                          ),
                                        ),
                                      ),
                                    if (item.compostUnitId != null)
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 6,
                                          vertical: 2,
                                        ),
                                        decoration: BoxDecoration(
                                          color: Colors.amber.withValues(
                                            alpha: 0.15,
                                          ),
                                          borderRadius: BorderRadius.circular(
                                            6,
                                          ),
                                        ),
                                        child: Text(
                                          'Compost #${item.compostUnitId}',
                                          style: TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.w600,
                                            color: isDark
                                                ? Colors.amber[300]
                                                : Colors.amber[900],
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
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

    if (widget.isEmbedded) {
      return content;
    }

    return Scaffold(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : const Color(0xFFF4F6F9),
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        leading: IconButton(
          tooltip: isTamil ? 'பின்னே' : 'Back',
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          isTamil ? 'வீட்டுக்கு வீடு சேகரிப்புகள்' : 'Door to Door Collections',
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: content,
      floatingActionButton: FloatingActionButton(
        onPressed: () => AddDoorToDoorSheet.show(context),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildStatPill({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: Colors.white70),
            const SizedBox(width: 6),
            Text(
              label,
              style: const TextStyle(fontSize: 12, color: Colors.white70),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
      ],
    );
  }
}
