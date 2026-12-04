import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../domain/entities/waste_receipt_entity.dart';
import '../bloc/waste_receipt_bloc.dart';
import 'add_waste_receipt_sheet.dart';

class WasteReceiptsScreen extends StatefulWidget {
  final bool isEmbedded;
  const WasteReceiptsScreen({super.key, this.isEmbedded = false});

  @override
  State<WasteReceiptsScreen> createState() => _WasteReceiptsScreenState();
}

class _WasteReceiptsScreenState extends State<WasteReceiptsScreen> {
  @override
  void initState() {
    super.initState();
    context.read<WasteReceiptBloc>().add(const LoadWasteReceiptsRequested());
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;

    return BlocConsumer<WasteReceiptBloc, WasteReceiptState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
              duration: const Duration(seconds: 2),
            ),
          );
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
        final receipts = state.filteredReceipts;
        final wetKg = state.allReceipts
            .where((r) => r.wasteType == WasteType.wet)
            .fold(0.0, (sum, r) => sum + r.quantityKg);
        final dryKg = state.allReceipts
            .where((r) => r.wasteType == WasteType.dry)
            .fold(0.0, (sum, r) => sum + r.quantityKg);

        return Scaffold(
          backgroundColor: AppColors.background,
          appBar: widget.isEmbedded
              ? null
              : AppBar(
                  backgroundColor: AppColors.primary,
                  elevation: 0,
                  title: Text(
                    strings.tabReceipts,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  ),
                  actions: [
                    IconButton(
                      tooltip: 'Language',
                      icon: const Icon(Icons.translate_rounded, color: Colors.white),
                      onPressed: () {
                        context.read<LanguageBloc>().add(ToggleLanguageEvent());
                      },
                    ),
                    const SizedBox(width: 4),
                  ],
                ),
          body: Column(
            children: [
              // Top Summary Banner
              Container(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkSurface
                    : Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _buildMetricTile(
                        context: context,
                        label: strings.wetWaste,
                        value: '${wetKg.toStringAsFixed(0)} kg',
                        color: AppColors.primary,
                        icon: Icons.water_drop_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildMetricTile(
                        context: context,
                        label: strings.dryWaste,
                        value: '${dryKg.toStringAsFixed(0)} kg',
                        color: Colors.amber[800]!,
                        icon: Icons.recycling_rounded,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _buildMetricTile(
                        context: context,
                        label: 'Total',
                        value: '${state.allReceipts.length}',
                        color: AppColors.info,
                        icon: Icons.receipt_long_rounded,
                      ),
                    ),
                  ],
                ),
              ),

              // Filter Chips Row
              Container(
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkBackground
                    : Colors.white,
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    FilterChip(
                      label: const Text('All Receipts'),
                      selected: state.filterType == null,
                      onSelected: (_) {
                        context.read<WasteReceiptBloc>().add(
                          const FilterWasteTypeSelected(null),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(strings.wetWaste),
                      selected: state.filterType == WasteType.wet,
                      selectedColor: AppColors.primary.withValues(alpha: 0.15),
                      checkmarkColor: AppColors.primary,
                      onSelected: (_) {
                        context.read<WasteReceiptBloc>().add(
                          const FilterWasteTypeSelected(WasteType.wet),
                        );
                      },
                    ),
                    const SizedBox(width: 8),
                    FilterChip(
                      label: Text(strings.dryWaste),
                      selected: state.filterType == WasteType.dry,
                      selectedColor: Colors.amber.withValues(alpha: 0.2),
                      checkmarkColor: Colors.amber[900],
                      onSelected: (_) {
                        context.read<WasteReceiptBloc>().add(
                          const FilterWasteTypeSelected(WasteType.dry),
                        );
                      },
                    ),
                  ],
                ),
              ),
              Divider(
                height: 1,
                color: Theme.of(context).brightness == Brightness.dark
                    ? AppColors.darkCardBorder
                    : const Color(0xFFF3F4F6),
              ),

              // Receipts List
              Expanded(
                child: state.isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : receipts.isEmpty
                    ? const Center(
                        child: Text(
                          'No waste collection receipts found',
                          style: TextStyle(color: Colors.grey),
                        ),
                      )
                    : ListView.builder(
                        padding: EdgeInsets.fromLTRB(
                          16,
                          16,
                          16,
                          widget.isEmbedded ? 100 : 16,
                        ),
                        itemCount: receipts.length,
                        itemBuilder: (context, index) {
                          final receipt = receipts[index];
                          return _buildReceiptCard(receipt, index + 1);
                        },
                      ),
              ),
            ],
          ),
          floatingActionButton: widget.isEmbedded
              ? null
              : FloatingActionButton.extended(
                  onPressed: () => AddWasteReceiptSheet.show(
                    context,
                    initialType: state.filterType ?? WasteType.wet,
                  ),
                  backgroundColor: AppColors.primary,
                  icon: const Icon(Icons.add, color: Colors.white),
                  label: Text(
                    strings.saveReceipt,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
        );
      },
    );
  }

  Widget _buildMetricTile({
    required BuildContext context,
    required String label,
    required String value,
    required Color color,
    required IconData icon,
  }) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final effectiveColor = isDark && color == AppColors.primary
        ? AppColors.primaryLight
        : color;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.18 : 0.08),
        borderRadius: BorderRadius.circular(12),
        border: isDark ? Border.all(color: AppColors.darkCardBorder) : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: effectiveColor),
              const SizedBox(width: 4),
              Expanded(
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: effectiveColor,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: effectiveColor,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReceiptCard(WasteReceiptEntity r, int sNo) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isWet = r.wasteType == WasteType.wet;
    final typeColor = isWet
        ? (isDark ? AppColors.primaryLight : AppColors.primary)
        : Colors.amber[800]!;

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
        ),
        boxShadow: isDark
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.03),
                  blurRadius: 6,
                  offset: const Offset(0, 2),
                ),
              ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              // S.No Badge
              Container(
                width: 24,
                height: 24,
                decoration: BoxDecoration(
                  color: isDark ? const Color(0xFF151C18) : Colors.grey[200],
                  border: isDark
                      ? Border.all(color: AppColors.darkCardBorder)
                      : null,
                  borderRadius: BorderRadius.circular(6),
                ),
                alignment: Alignment.center,
                child: Text(
                  '$sNo',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: isDark ? Colors.white70 : Colors.black87,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      r.unitId,
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: isDark ? Colors.white : const Color(0xFF1F2937),
                      ),
                    ),
                    Text(
                      '${r.panchayatName} • ${r.districtName}',
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark
                            ? Colors.white60
                            : AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: typeColor.withValues(alpha: isDark ? 0.2 : 0.12),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Text(
                  r.wasteType.labelEn,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: typeColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Divider(
            height: 1,
            color: isDark ? AppColors.darkCardBorder : const Color(0xFFF3F4F6),
          ),
          const SizedBox(height: 10),

          // Details Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Icon(
                    Icons.scale_outlined,
                    size: 16,
                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${r.quantityKg.toStringAsFixed(2)} Kg',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
              Row(
                children: [
                  Icon(
                    Icons.local_shipping_outlined,
                    size: 16,
                    color: isDark ? Colors.white60 : AppColors.textSecondary,
                  ),
                  const SizedBox(width: 4),
                  Text(
                    r.vehicleNumber,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                      color: isDark ? Colors.white : const Color(0xFF1F2937),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 8),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: r.qualityStatus.contains('Plastic')
                      ? Colors.orange.withValues(alpha: isDark ? 0.22 : 0.12)
                      : Colors.green.withValues(alpha: isDark ? 0.22 : 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  r.qualityStatus,
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: r.qualityStatus.contains('Plastic')
                        ? Colors.orange[400]
                        : (isDark ? Colors.green[400] : Colors.green[800]),
                  ),
                ),
              ),
              Text(
                '${r.createdAt.day}/${r.createdAt.month}/${r.createdAt.year} ${r.createdAt.hour}:${r.createdAt.minute.toString().padLeft(2, '0')}',
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
