import 'package:flutter/material.dart';
import 'package:mcc_monitoring/features/config/data/models/config_model.dart';

class InspectionStatusOption {
  final String value;
  final String label;
  final String description;
  final Color color;
  final IconData icon;

  const InspectionStatusOption({
    required this.value,
    required this.label,
    required this.description,
    required this.color,
    required this.icon,
  });

  factory InspectionStatusOption.fromConfigItem(ConfigStatusItem item) {
    final color = badgeColorFromConfig(item.badgeColor, item.key);
    final icon = iconForStatusKey(item.key, item.badgeColor);
    return InspectionStatusOption(
      value: item.key,
      label: item.value,
      description: item.description ?? '',
      color: color,
      icon: icon,
    );
  }
}

Color badgeColorFromConfig(String? badgeColor, String key) {
  final badge = (badgeColor ?? '').toLowerCase().trim();
  final k = key.toLowerCase().trim();
  if (badge == 'success' || k == 'cleaned' || k.contains('processed')) {
    return const Color(0xFF16A34A);
  }
  if (badge == 'warning' ||
      k == 'needs_attention' ||
      k.contains('progress') ||
      k.contains('partial')) {
    return const Color(0xFFD97706);
  }
  if (badge == 'danger' || k == 'not_cleaned' || k.contains('not_')) {
    return const Color(0xFFDC2626);
  }
  if (badge == 'secondary' || k == 'draft') {
    return const Color(0xFF64748B);
  }
  return const Color(0xFF0284C7);
}

IconData iconForStatusKey(String key, String? badgeColor) {
  final badge = (badgeColor ?? '').toLowerCase().trim();
  final k = key.toLowerCase().trim();
  if (badge == 'success' || k == 'cleaned' || k.contains('processed')) {
    return Icons.check_circle_outline_rounded;
  }
  if (badge == 'warning' ||
      k == 'needs_attention' ||
      k.contains('progress') ||
      k.contains('partial')) {
    return Icons.warning_amber_rounded;
  }
  if (badge == 'danger' || k == 'not_cleaned' || k.contains('not_')) {
    return Icons.cancel_outlined;
  }
  if (badge == 'secondary' || k == 'draft') {
    return Icons.edit_note_rounded;
  }
  return Icons.fact_check_outlined;
}

class InspectionStatusSelector extends StatelessWidget {
  final List<InspectionStatusOption> options;
  final String? selectedValue;
  final ValueChanged<String> onChanged;
  final bool isDark;

  const InspectionStatusSelector({
    super.key,
    required this.options,
    required this.selectedValue,
    required this.onChanged,
    required this.isDark,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: options.map((opt) {
        final isSelected = selectedValue == opt.value;
        return Padding(
          padding: const EdgeInsets.only(bottom: 10),
          child: InkWell(
            onTap: () => onChanged(opt.value),
            borderRadius: BorderRadius.circular(12),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: isSelected
                    ? opt.color.withValues(alpha: isDark ? 0.16 : 0.08)
                    : (isDark
                        ? const Color(0xFF0F172A).withValues(alpha: 0.4)
                        : const Color(0xFFF8FAFC)),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: isSelected
                      ? opt.color
                      : (isDark ? Colors.white12 : const Color(0xFFE2E8F0)),
                  width: isSelected ? 2 : 1,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    isSelected
                        ? Icons.radio_button_checked_rounded
                        : Icons.radio_button_off_rounded,
                    color: isSelected
                        ? opt.color
                        : (isDark ? Colors.white38 : const Color(0xFF94A3B8)),
                    size: 22,
                  ),
                  const SizedBox(width: 12),
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: opt.color.withValues(alpha: 0.12),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(opt.icon, color: opt.color, size: 18),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      opt.label,
                      style: TextStyle(
                        fontSize: 13.5,
                        fontWeight: FontWeight.w700,
                        color: isSelected
                            ? opt.color
                            : (isDark
                                ? Colors.white
                                : const Color(0xFF1E293B)),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      }).toList(),
    );
  }
}
