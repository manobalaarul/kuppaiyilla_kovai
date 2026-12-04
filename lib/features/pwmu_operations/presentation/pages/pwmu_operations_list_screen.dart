import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../domain/entities/pwmu_operation_entity.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../bloc/pwmu_operations_bloc.dart';
import 'add_pwmu_operation_screen.dart';
import 'edit_pwmu_operation_screen.dart';
import 'pwmu_inspections_list_screen.dart';

class PwmuOperationsListScreen extends StatefulWidget {
  final bool isEmbedded;

  const PwmuOperationsListScreen({super.key, this.isEmbedded = false});

  @override
  State<PwmuOperationsListScreen> createState() =>
      _PwmuOperationsListScreenState();
}

class _PwmuOperationsListScreenState extends State<PwmuOperationsListScreen> {
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    context
        .read<PwmuOperationsBloc>()
        .add(const LoadPwmuOperationsRequested(refresh: true));
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _showImageDialog(BuildContext context, String imageUrl, String title) {
    showDialog(
      context: context,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        child: Stack(
          alignment: Alignment.topRight,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    color: Colors.black87,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          title,
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Colors.white),
                          onPressed: () => Navigator.pop(ctx),
                        ),
                      ],
                    ),
                  ),
                  SafeNetworkImage(
                    imageUrl: imageUrl,
                    fit: BoxFit.contain,
                    fallback: Container(
                      height: 200,
                      color: Colors.grey[800],
                      alignment: Alignment.center,
                      child: const Icon(
                        Icons.broken_image,
                        color: Colors.white54,
                        size: 40,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context, PwmuOperationEntity item) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Delete PWMU Operation'),
        content: Text(
          'Are you sure you want to delete this operation for ${item.pwmuUnit?.displayName ?? item.pwmuUnitId}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              context
                  .read<PwmuOperationsBloc>()
                  .add(DeletePwmuOperationRequested(item.id));
            },
            child: const Text('Delete'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = isTamil ? 'ta' : 'en';

    return BlocConsumer<PwmuOperationsBloc, PwmuOperationsState>(
      listener: (context, state) {
        if (state.successMessage != null) {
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
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
      builder: (context, state) {
        final items = state.filteredItems;
        final totalCount = state.allItems.length;
        final confirmedCount =
            state.allItems.where((i) => i.isConfirmed).length;
        final newCount = state.allItems.where((i) => i.isNew).length;

        return Scaffold(
          backgroundColor: isDark
              ? AppColors.darkBackground
              : const Color(0xFFF4F6F9),
          appBar: widget.isEmbedded
              ? null
              : AppBar(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  title: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        isTamil
                            ? 'PWMU செயல்பாடுகள்'
                            : 'PWMU Unit Operations',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
                      Text(
                        isTamil
                            ? 'பிளாஸ்டிக் கழிவு மேலாண்மை அலகுகள்'
                            : 'Plastic Waste Management Units',
                        style: const TextStyle(
                          fontSize: 11,
                          color: Colors.white70,
                        ),
                      ),
                    ],
                  ),
                  actions: [
                    IconButton(
                      tooltip: isTamil ? 'ஆய்வுகள் பட்டியல்' : 'PWMU Inspections',
                      icon: const Icon(Icons.fact_check_rounded, color: Colors.white),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const PwmuInspectionsListScreen(),
                          ),
                        );
                      },
                    ),
                    IconButton(
                      tooltip: isTamil ? 'புதுப்பி' : 'Refresh',
                      icon: const Icon(Icons.refresh, color: Colors.white),
                      onPressed: () {
                        context.read<PwmuOperationsBloc>().add(
                              const LoadPwmuOperationsRequested(refresh: true),
                            );
                      },
                    ),
                  ],
                ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: () async {
              final result = await AddPwmuOperationScreen.show(context);
              if (result == true && context.mounted) {
                context.read<PwmuOperationsBloc>().add(
                      const LoadPwmuOperationsRequested(refresh: true),
                    );
              }
            },
            backgroundColor: AppColors.primary,
            icon: const Icon(Icons.add, color: Colors.white),
            label: Text(
              isTamil ? 'புதிய பதிவு' : 'Add Operation',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
          ),
          body: RefreshIndicator(
            color: AppColors.primary,
            onRefresh: () async {
              context.read<PwmuOperationsBloc>().add(
                    const LoadPwmuOperationsRequested(refresh: true),
                  );
            },
            child: Column(
              children: [
                // Top Search & Summary Header
                Container(
                  color: isDark ? AppColors.darkSurface : Colors.white,
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: [
                      // Search Bar
                      TextField(
                        controller: _searchController,
                        onChanged: (q) {
                          context
                              .read<PwmuOperationsBloc>()
                              .add(SearchPwmuOperationsEvent(q));
                        },
                        decoration: InputDecoration(
                          hintText: isTamil
                              ? 'தேடுக: PWMU அலகு, கிராமம், பொருள்...'
                              : 'Search PWMU unit, village, material...',
                          hintStyle: TextStyle(
                            fontSize: 13,
                            color: isDark ? Colors.white38 : Colors.grey[400],
                          ),
                          prefixIcon: Icon(
                            Icons.search,
                            size: 20,
                            color: AppColors.primary,
                          ),
                          suffixIcon: _searchController.text.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear, size: 18),
                                  onPressed: () {
                                    _searchController.clear();
                                    context
                                        .read<PwmuOperationsBloc>()
                                        .add(const SearchPwmuOperationsEvent(''));
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: isDark
                              ? const Color(0xFF1E293B)
                              : const Color(0xFFF1F5F9),
                          contentPadding:
                              const EdgeInsets.symmetric(vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10),

                      // Metric Summary Chips
                      Row(
                        children: [
                          _buildMetricChip(
                            label: isTamil ? 'மொத்தம்' : 'Total',
                            count: totalCount,
                            color: AppColors.primary,
                            isDark: isDark,
                          ),
                          const SizedBox(width: 8),
                          _buildMetricChip(
                            label: isTamil ? 'உறுதிப்பட்டது' : 'Confirmed',
                            count: confirmedCount,
                            color: const Color(0xFF0284C7), // Blue
                            isDark: isDark,
                          ),
                          const SizedBox(width: 8),
                          _buildMetricChip(
                            label: isTamil ? 'புதியது' : 'New',
                            count: newCount,
                            color: const Color(0xFF64748B), // Slate
                            isDark: isDark,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Main Content
                Expanded(
                  child: state.isLoading && items.isEmpty
                      ? Center(
                          child: CircularProgressIndicator(
                            color: AppColors.primary,
                          ),
                        )
                      : items.isEmpty
                          ? Center(
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.recycling_outlined,
                                    size: 56,
                                    color: isDark
                                        ? Colors.white24
                                        : Colors.grey[400],
                                  ),
                                  const SizedBox(height: 12),
                                  Text(
                                    isTamil
                                        ? 'செயல்பாட்டு பதிவுகள் இல்லை'
                                        : 'No PWMU operations found',
                                    style: TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 15,
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.grey[700],
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    isTamil
                                        ? 'புதிய பதிவுகள் தோன்றும்போது இங்கே காட்டப்படும்'
                                        : 'Entries will appear here once processed',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: isDark
                                          ? Colors.white38
                                          : Colors.grey[500],
                                    ),
                                  ),
                                ],
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              itemCount: items.length,
                              separatorBuilder: (_, __) =>
                                  const SizedBox(height: 12),
                              itemBuilder: (context, index) {
                                final item = items[index];
                                return _buildOperationCard(
                                  context: context,
                                  sNo: index + 1,
                                  item: item,
                                  isDark: isDark,
                                  lang: lang,
                                  isTamil: isTamil,
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildMetricChip({
    required String label,
    required int count,
    required Color color,
    required bool isDark,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.2 : 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
          const SizedBox(width: 5),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              '$count',
              style: const TextStyle(
                fontSize: 10,
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOperationCard({
    required BuildContext context,
    required int sNo,
    required PwmuOperationEntity item,
    required bool isDark,
    required String lang,
    required bool isTamil,
  }) {
    final distName = item.district?.getName(lang) ?? item.districtCode;
    final blkName = item.block?.getName(lang) ?? item.blockCode;
    final pncName = item.panchayat?.getName(lang) ?? item.panchayatCode;
    final unitName = item.pwmuUnit?.displayName ?? item.pwmuUnitId;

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
            blurRadius: 6,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Bar with S.No & Status
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: isDark ? 0.15 : 0.06),
              borderRadius:
                  const BorderRadius.vertical(top: Radius.circular(11)),
            ),
            child: Row(
              children: [
                // S.No badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppColors.primary,
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Text(
                    '#$sNo',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                ),
                const SizedBox(width: 8),

                // Unit Name
                Expanded(
                  child: Text(
                    unitName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),

                // Status Badge
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: item.isConfirmed
                        ? const Color(0xFF0284C7).withValues(alpha: 0.15)
                        : Colors.grey.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(
                      color: item.isConfirmed
                          ? const Color(0xFF0284C7).withValues(alpha: 0.3)
                          : Colors.grey.withValues(alpha: 0.3),
                    ),
                  ),
                  child: Text(
                    item.isConfirmed ? 'C - Confirmed' : 'N - New',
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                      color: item.isConfirmed
                          ? const Color(0xFF0284C7)
                          : (isDark ? Colors.white70 : Colors.grey[700]),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Location Details
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.location_on_outlined,
                      size: 15,
                      color: AppColors.primary,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        '$distName  •  $blkName  •  $pncName',
                        style: TextStyle(
                          fontSize: 12,
                          color: isDark ? Colors.white70 : Colors.grey[800],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),

                // Dates: Operation Date & Machine Date
                Row(
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.calendar_today_outlined,
                            size: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.operationDate.isNotEmpty
                                ? item.operationDate.split('T').first
                                : 'N/A',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      child: Row(
                        children: [
                          const Icon(
                            Icons.precision_manufacturing_outlined,
                            size: 13,
                            color: Colors.grey,
                          ),
                          const SizedBox(width: 5),
                          Text(
                            item.machineDate != null &&
                                    item.machineDate!.isNotEmpty
                                ? item.machineDate!.split('T').first
                                : 'Machine: N/A',
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.grey,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),

                // Weight Badges Grid
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: isDark
                        ? const Color(0xFF1E293B)
                        : const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark
                          ? const Color(0xFF334155)
                          : const Color(0xFFE2E8F0),
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildWeightItem(
                        label: isTamil ? 'மொத்த எடை' : 'Total Wt',
                        value: '${item.totalWeight} kg',
                        color: AppColors.primary,
                        isDark: isDark,
                      ),
                      Container(
                        height: 24,
                        width: 1,
                        color: isDark ? Colors.white12 : Colors.grey[300],
                      ),
                      _buildWeightItem(
                        label: isTamil ? 'கொட்டகை எடை' : 'Shed Wt',
                        value: '${item.shedWeight} kg',
                        color: const Color(0xFF0284C7),
                        isDark: isDark,
                      ),
                      Container(
                        height: 24,
                        width: 1,
                        color: isDark ? Colors.white12 : Colors.grey[300],
                      ),
                      _buildWeightItem(
                        label: isTamil ? 'மீதம்' : 'Balance',
                        value: '${item.balanceWeight} kg',
                        color: item.balanceWeightAsDouble < 0
                            ? AppColors.error
                            : AppColors.primary,
                        isDark: isDark,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 10),

                // Photos & Actions Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    // Photos
                    item.photos.isNotEmpty
                        ? InkWell(
                            onTap: () => _showImageDialog(
                              context,
                              item.photos.first,
                              'PWMU Operation Photo',
                            ),
                            child: SafeNetworkImage(
                              imageUrl: item.photos.first,
                              width: 42,
                              height: 42,
                              fit: BoxFit.cover,
                              borderRadius: BorderRadius.circular(6),
                            ),
                          )
                        : Text(
                            isTamil ? 'புகைப்படங்கள் இல்லை' : 'No photos',
                            style: TextStyle(
                              fontSize: 11,
                              color: isDark ? Colors.white38 : Colors.grey[500],
                              fontStyle: FontStyle.italic,
                            ),
                          ),

                    // Actions: View (Eye), Edit (Pencil), Delete (Trash)
                    Row(
                      children: [
                        // View Button (Blue Eye)
                        IconButton(
                          tooltip: 'View Details',
                          icon: const Icon(
                            Icons.visibility_outlined,
                            size: 20,
                            color: Color(0xFF0284C7),
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 36,
                            minHeight: 36,
                          ),
                          padding: EdgeInsets.zero,
                          onPressed: () {
                            EditPwmuOperationScreen.show(
                              context,
                              operation: item,
                              isReadOnly: true,
                            );
                          },
                        ),

                        // Edit Button (Orange Pencil) - Hidden if Confirmed ('C')
                        if (!item.isConfirmed)
                          IconButton(
                            tooltip: 'Edit Operation',
                            icon: const Icon(
                              Icons.edit_outlined,
                              size: 20,
                              color: Color(0xFFF59E0B),
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () {
                              EditPwmuOperationScreen.show(
                                context,
                                operation: item,
                                isReadOnly: false,
                              );
                            },
                          ),

                        // Delete Button (Red Trash) - Only shown if operation can be deleted
                        if (item.canDelete)
                          IconButton(
                            tooltip: 'Delete Operation',
                            icon: const Icon(
                              Icons.delete_outline,
                              size: 20,
                              color: AppColors.error,
                            ),
                            constraints: const BoxConstraints(
                              minWidth: 36,
                              minHeight: 36,
                            ),
                            padding: EdgeInsets.zero,
                            onPressed: () => _confirmDelete(context, item),
                          ),
                      ],
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeightItem({
    required String label,
    required String value,
    required Color color,
    required bool isDark,
  }) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 10,
            color: isDark ? Colors.white54 : Colors.grey[600],
          ),
        ),
        const SizedBox(height: 2),
        Text(
          value,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}
