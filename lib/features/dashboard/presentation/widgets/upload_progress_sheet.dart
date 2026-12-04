import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../domain/entities/area_progress_entity.dart';
import '../bloc/dashboard_bloc.dart';

class UploadProgressSheet extends StatefulWidget {
  final List<AreaProgressEntity> areas;

  const UploadProgressSheet({super.key, required this.areas});

  static void show(BuildContext context, List<AreaProgressEntity> areas) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => BlocProvider.value(
        value: context.read<DashboardBloc>(),
        child: UploadProgressSheet(areas: areas),
      ),
    );
  }

  @override
  State<UploadProgressSheet> createState() => _UploadProgressSheetState();
}

class _UploadProgressSheetState extends State<UploadProgressSheet> {
  final _formKey = GlobalKey<FormState>();
  String? _selectedArea;
  final _kgController = TextEditingController();
  bool _photoAttached = false;

  @override
  void initState() {
    super.initState();
    if (widget.areas.isNotEmpty) {
      _selectedArea = widget.areas.first.areaName;
    }
  }

  @override
  void dispose() {
    _kgController.dispose();
    super.dispose();
  }

  void _submit() {
    if (_formKey.currentState?.validate() ?? false) {
      if (_selectedArea == null) return;
      final kg = double.tryParse(_kgController.text.trim()) ?? 0.0;

      context.read<DashboardBloc>().add(
        RecordCollectionRequested(
          areaName: _selectedArea!,
          additionalKg: kg,
          photoProof: _photoAttached ? 'mock_photo_proof.jpg' : null,
        ),
      );

      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: isDark ? Border.all(color: AppColors.darkCardBorder) : null,
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 44,
                height: 4,
                decoration: BoxDecoration(
                  color: isDark ? AppColors.darkCardBorder : Colors.grey[300],
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 18),
            Text(
              strings.uploadCleaningProgress,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: isDark ? Colors.white : const Color(0xFF1F2937),
              ),
            ),
            const SizedBox(height: 18),

            // Dropdown Select Area
            DropdownButtonFormField<String>(
              value: _selectedArea,
              decoration: InputDecoration(
                labelText: strings.selectArea,
                prefixIcon: const Icon(
                  Icons.location_on_outlined,
                  color: AppColors.textSecondary,
                ),
              ),
              items: widget.areas.map((a) {
                return DropdownMenuItem(
                  value: a.areaName,
                  child: Text('${a.areaName} (${a.wardNo})'),
                );
              }).toList(),
              onChanged: (val) {
                setState(() => _selectedArea = val);
              },
            ),
            const SizedBox(height: 14),

            // Waste Collected (kg)
            TextFormField(
              controller: _kgController,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: strings.wasteCollectedKg,
                prefixIcon: const Icon(
                  Icons.scale_outlined,
                  color: AppColors.textSecondary,
                ),
                suffixText: 'kg',
              ),
              validator: (val) {
                if (val == null || val.trim().isEmpty) {
                  return strings.pleaseFillAllFields;
                }
                if (double.tryParse(val) == null) {
                  return 'Please enter a valid number';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Attach photo proof button
            OutlinedButton.icon(
              onPressed: () {
                setState(() {
                  _photoAttached = !_photoAttached;
                });
              },
              icon: Icon(
                _photoAttached ? Icons.check_circle : Icons.camera_alt_outlined,
                color: _photoAttached ? AppColors.completed : AppColors.primary,
              ),
              label: Text(
                _photoAttached
                    ? strings.photoAttached
                    : strings.attachPhotoProof,
                style: TextStyle(
                  color: _photoAttached
                      ? AppColors.completed
                      : AppColors.primary,
                  fontWeight: FontWeight.w600,
                ),
              ),
              style: OutlinedButton.styleFrom(
                side: BorderSide(
                  color: _photoAttached
                      ? AppColors.completed
                      : AppColors.primary,
                ),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 24),

            // Submit Button
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  elevation: 0,
                ),
                child: Text(
                  strings.submitBtn,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
