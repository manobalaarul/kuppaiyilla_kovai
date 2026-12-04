import 'package:flutter/material.dart';

import '../../../../core/constants/app_colors.dart';
import '../../domain/entities/segregation_shed_operation_entity.dart';

/// Interactive modal sheet displaying the Waste Processing Allocation Master.
/// Matches the web portal at kuppaiyillakovai.com/waste-processing-rules?module=segregation
class WasteAllocationMasterSheet extends StatefulWidget {
  final String initialModule; // 'segregation' or 'compost'
  final List<WasteProcessingRule> rules;

  const WasteAllocationMasterSheet({
    super.key,
    this.initialModule = 'segregation',
    this.rules = const [],
  });

  static Future<void> show(
    BuildContext context, {
    String initialModule = 'segregation',
    List<WasteProcessingRule> rules = const [],
  }) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => WasteAllocationMasterSheet(
        initialModule: initialModule,
        rules: rules,
      ),
    );
  }

  @override
  State<WasteAllocationMasterSheet> createState() =>
      _WasteAllocationMasterSheetState();
}

class _WasteAllocationMasterSheetState
    extends State<WasteAllocationMasterSheet> {
  late String _activeModule;

  @override
  void initState() {
    super.initState();
    _activeModule = widget.initialModule;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final segregationRules = _getSegregationRules();
    final compostRules = _getCompostRules();

    final activeRules =
        _activeModule == 'segregation' ? segregationRules : compostRules;

    return Container(
      height: MediaQuery.of(context).size.height * 0.88,
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Drag handle
          const SizedBox(height: 12),
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey.withValues(alpha: 0.3),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),

          // Header
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.rule_folder_rounded,
                    color: Color(0xFF0F766E),
                    size: 22,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Waste Processing Allocation Master',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Dynamic Waste-to-Processing Unit Mapping & Validation Logic',
                        style: TextStyle(
                          fontSize: 11,
                          color: isDark ? Colors.white60 : Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 16),

          // Module Switcher Tabs (Matching Web UI)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: _buildModuleTab(
                    label: 'Compost Unit Operations (3)',
                    icon: Icons.compost_rounded,
                    isSelected: _activeModule == 'compost',
                    onTap: () => setState(() => _activeModule = 'compost'),
                    isDark: isDark,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildModuleTab(
                    label: 'Segregation Shed Operations (3)',
                    icon: Icons.warehouse_rounded,
                    isSelected: _activeModule == 'segregation',
                    onTap: () => setState(() => _activeModule = 'segregation'),
                    isDark: isDark,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Active Module Banner
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: const Color(0xFF0F766E).withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: const Color(0xFF0F766E).withValues(alpha: 0.25),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.info_outline,
                    color: Color(0xFF0F766E),
                    size: 18,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      _activeModule == 'segregation'
                          ? 'Segregation Shed Operations: Rules governing secondary waste movement from Segregation Sheds to MCC, Vermicompost, Plastic, and Other units.'
                          : 'Compost Unit Operations: Rules governing waste movement from Compost Units to MCC, Vermicompost, Shed, Plastic, and Other units.',
                      style: const TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF0F766E),
                      ),
                    ),
                  ),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFF0F766E),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: const Text(
                      '3 Rules',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Rules List
          Expanded(
            child: ListView.separated(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
              itemCount: activeRules.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, idx) {
                final rule = activeRules[idx];
                return _buildRuleCard(rule, idx + 1, isDark);
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildModuleTab({
    required String label,
    required IconData icon,
    required bool isSelected,
    required VoidCallback onTap,
    required bool isDark,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
        decoration: BoxDecoration(
          color: isSelected
              ? const Color(0xFF0F766E)
              : (isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9)),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: isSelected
                ? const Color(0xFF0F766E)
                : (isDark ? AppColors.darkCardBorder : const Color(0xFFCBD5E1)),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 16,
              color: isSelected
                  ? Colors.white
                  : (isDark ? Colors.white70 : const Color(0xFF334155)),
            ),
            const SizedBox(width: 6),
            Flexible(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: isSelected
                      ? Colors.white
                      : (isDark ? Colors.white70 : const Color(0xFF334155)),
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRuleCard(_MasterRuleItem rule, int index, bool isDark) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: isDark ? const Color(0xFF1E293B) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE2E8F0),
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
          // Header: Rule #, Name & Active Badge
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 24,
                height: 24,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: const Color(0xFF0F766E).withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Text(
                  '$index',
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F766E),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      rule.ruleName,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      rule.description,
                      style: TextStyle(
                        fontSize: 11,
                        color: isDark ? Colors.white70 : const Color(0xFF475569),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(
                    color: const Color(0xFF16A34A).withValues(alpha: 0.3),
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.check_circle,
                      size: 11,
                      color: Color(0xFF16A34A),
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Active',
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF16A34A),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 20),

          // Waste Types -> Allocated Units Mapping (Matching Web Table Columns)
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Waste Types Received
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'WASTE TYPES RECEIVED',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[500],
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: rule.wasteTypes.map((wt) {
                        return _buildWasteTypePill(wt);
                      }).toList(),
                    ),
                  ],
                ),
              ),

              // Arrow
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.arrow_forward_rounded,
                    size: 16,
                    color: Color(0xFF0F766E),
                  ),
                ),
              ),

              // Allocated Processing Units
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'ALLOCATED PROCESSING UNITS',
                      style: TextStyle(
                        fontSize: 9,
                        fontWeight: FontWeight.bold,
                        color: Colors.grey[500],
                        letterSpacing: 0.5,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: rule.processingUnits.map((pu) {
                        return _buildProcessingUnitPill(pu);
                      }).toList(),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWasteTypePill(String type) {
    Color bg;
    Color fg;
    String label = type;

    switch (type.toLowerCase()) {
      case 'wet waste':
      case 'wet_waste_received':
      case 'wet':
        label = 'Wet Waste';
        bg = const Color(0xFF1E3A8A); // Dark Blue
        fg = Colors.white;
        break;
      case 'plastic waste':
      case 'plastic_waste_received':
      case 'plastic':
        label = 'Plastic Waste';
        bg = const Color(0xFF0284C7); // Cyan
        fg = Colors.white;
        break;
      case 'sanitary waste':
      case 'sanitary_waste_received':
      case 'sanitary':
        label = 'Sanitary Waste';
        bg = const Color(0xFFD97706); // Amber / Orange
        fg = Colors.white;
        break;
      case 'electronic waste':
      case 'electronic_waste_received':
      case 'electronic':
      case 'e-waste':
        label = 'Electronic Waste';
        bg = const Color(0xFF475569); // Slate Grey
        fg = Colors.white;
        break;
      case 'dry waste':
      case 'dry_waste_received':
      case 'dry':
        label = 'Dry Waste';
        bg = const Color(0xFF2563EB); // Royal Blue
        fg = Colors.white;
        break;
      default:
        bg = Colors.grey[700]!;
        fg = Colors.white;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  Widget _buildProcessingUnitPill(String unit) {
    Color bg;
    Color fg;
    Color? border;
    String label = unit;

    switch (unit.toLowerCase()) {
      case 'mcc':
      case 'mcc unit':
        label = 'MCC Unit';
        bg = const Color(0xFF0F766E); // Teal
        fg = Colors.white;
        break;
      case 'vermicompost':
      case 'vermicompost unit':
        label = 'Vermicompost Unit';
        bg = const Color(0xFFF0FDF4);
        fg = const Color(0xFF16A34A);
        border = const Color(0xFF86EFAC);
        break;
      case 'plastic':
      case 'pwmu':
      case 'plastic unit (pwmu)':
      case 'plastic unit':
        label = 'Plastic Unit (PWMU)';
        bg = const Color(0xFFE0F2FE);
        fg = const Color(0xFF0369A1);
        border = const Color(0xFF7DD3FC);
        break;
      case 'other':
      case 'other unit':
        label = 'Other Unit';
        bg = const Color(0xFFFEF3C7);
        fg = const Color(0xFFB45309);
        border = const Color(0xFFFCD34D);
        break;
      case 'segregation shed':
      case 'segregation shed unit':
      case 'shed':
        label = 'Segregation Shed Unit';
        bg = const Color(0xFFEFF6FF);
        fg = const Color(0xFF1D4ED8);
        border = const Color(0xFF93C5FD);
        break;
      default:
        bg = Colors.grey[200]!;
        fg = Colors.black87;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(6),
        border: border != null ? Border.all(color: border) : null,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: fg,
        ),
      ),
    );
  }

  List<_MasterRuleItem> _getSegregationRules() {
    return const [
      _MasterRuleItem(
        ruleName: 'Wet Waste Allocation',
        description:
            'Wet waste in Segregation Shed must be allocated to MCC Unit or Vermicompost Unit.',
        wasteTypes: ['Wet Waste'],
        processingUnits: ['MCC Unit', 'Vermicompost Unit'],
      ),
      _MasterRuleItem(
        ruleName: 'Plastic Waste Allocation',
        description:
            'Plastic waste in Segregation Shed must be allocated to Plastic Unit (PWMU).',
        wasteTypes: ['Plastic Waste'],
        processingUnits: ['Plastic Unit (PWMU)'],
      ),
      _MasterRuleItem(
        ruleName: 'Dry, Sanitary & Electronic Waste Allocation',
        description:
            'Dry, sanitary, and electronic waste in Segregation Shed must be allocated to Other Unit.',
        wasteTypes: ['Sanitary Waste', 'Electronic Waste'],
        processingUnits: ['Other Unit'],
      ),
    ];
  }

  List<_MasterRuleItem> _getCompostRules() {
    return const [
      _MasterRuleItem(
        ruleName: 'Wet Waste Allocation',
        description:
            'Wet waste must be allocated to MCC Unit or Vermicompost Unit.',
        wasteTypes: ['Wet Waste'],
        processingUnits: ['MCC Unit', 'Vermicompost Unit'],
      ),
      _MasterRuleItem(
        ruleName: 'Dry & Plastic Waste Allocation',
        description:
            'Dry and plastic waste must be allocated to Segregation Shed or Plastic Unit (PWMU).',
        wasteTypes: ['Dry Waste', 'Plastic Waste'],
        processingUnits: ['Segregation Shed Unit', 'Plastic Unit (PWMU)'],
      ),
      _MasterRuleItem(
        ruleName: 'Sanitary & Electronic Waste Allocation',
        description:
            'Sanitary and electronic waste must be allocated to Other Unit.',
        wasteTypes: ['Sanitary Waste', 'Electronic Waste'],
        processingUnits: ['Other Unit'],
      ),
    ];
  }
}

class _MasterRuleItem {
  final String ruleName;
  final String description;
  final List<String> wasteTypes;
  final List<String> processingUnits;

  const _MasterRuleItem({
    required this.ruleName,
    required this.description,
    required this.wasteTypes,
    required this.processingUnits,
  });
}
