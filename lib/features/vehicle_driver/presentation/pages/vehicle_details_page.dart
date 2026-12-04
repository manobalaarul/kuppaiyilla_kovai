import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../bloc/vehicle_driver_bloc.dart';
import 'driver_details_page.dart';

class VehicleDetailsPage extends StatefulWidget {
  const VehicleDetailsPage({super.key});

  @override
  State<VehicleDetailsPage> createState() => _VehicleDetailsPageState();
}

class _VehicleDetailsPageState extends State<VehicleDetailsPage> {
  final _formKey = GlobalKey<FormState>();
  String _selectedVehicleType = 'Compactor';
  final _vehicleNumberController = TextEditingController(text: 'TN-38-BZ-4521');
  final _capacityController = TextEditingController(text: '5500');

  @override
  void dispose() {
    _vehicleNumberController.dispose();
    _capacityController.dispose();
    super.dispose();
  }

  void _onContinue() {
    if (_formKey.currentState?.validate() ?? false) {
      final capacity = double.tryParse(_capacityController.text.trim()) ?? 0.0;
      context.read<VehicleDriverBloc>().add(
        SubmitVehicleDraftStep1(
          vehicleType: _selectedVehicleType,
          vehicleNumber: _vehicleNumberController.text.trim(),
          capacityKg: capacity,
        ),
      );

      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const DriverDetailsPage()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<LanguageBloc>().state.strings;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primary,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          strings.vehicleDetailsTitle,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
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
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      // Top Green Card matching media_1790082439068.jpg
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: AppColors.primary.withValues(alpha: 0.25),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: Colors.white.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: const Icon(
                                Icons.local_shipping_outlined,
                                color: Colors.white,
                                size: 28,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Text(
                              strings.vehicleDetailsTitle,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              strings.step1Of2,
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            const SizedBox(height: 14),
                            // 50% Progress Bar
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: const LinearProgressIndicator(
                                value: 0.5,
                                minHeight: 6,
                                backgroundColor: Colors.white24,
                                valueColor: AlwaysStoppedAnimation(
                                  Colors.white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 16),

                      // Form Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: Theme.of(context).brightness == Brightness.dark
                              ? AppColors.darkSurface
                              : Colors.white,
                          borderRadius: BorderRadius.circular(20),
                          border:
                              Theme.of(context).brightness == Brightness.dark
                              ? Border.all(color: AppColors.darkCardBorder)
                              : null,
                          boxShadow:
                              Theme.of(context).brightness == Brightness.dark
                              ? null
                              : [
                                  BoxShadow(
                                    color: Colors.black.withValues(alpha: 0.04),
                                    blurRadius: 10,
                                    offset: const Offset(0, 2),
                                  ),
                                ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Vehicle Type Dropdown
                            DropdownButtonFormField<String>(
                              value: _selectedVehicleType,
                              decoration: InputDecoration(
                                labelText: strings.vehicleType,
                                prefixIcon: const Icon(
                                  Icons.category_outlined,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              items: AppConstants.vehicleTypes.map((type) {
                                return DropdownMenuItem(
                                  value: type,
                                  child: Text(type),
                                );
                              }).toList(),
                              onChanged: (val) {
                                if (val != null) {
                                  setState(() => _selectedVehicleType = val);
                                }
                              },
                            ),
                            const SizedBox(height: 16),

                            // Vehicle Number Field
                            TextFormField(
                              controller: _vehicleNumberController,
                              textCapitalization: TextCapitalization.characters,
                              decoration: InputDecoration(
                                hintText: strings.vehicleNumber,
                                labelText: strings.vehicleNumber,
                                prefixIcon: const Icon(
                                  Icons.pin_outlined,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return strings.pleaseFillAllFields;
                                }
                                return null;
                              },
                            ),
                            const SizedBox(height: 16),

                            // Capacity (kg) Field
                            TextFormField(
                              controller: _capacityController,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                              decoration: InputDecoration(
                                hintText: strings.capacityKg,
                                labelText: strings.capacityKg,
                                prefixIcon: const Icon(
                                  Icons.hourglass_empty_rounded,
                                  color: AppColors.textSecondary,
                                ),
                                suffixText: 'kg',
                              ),
                              validator: (val) {
                                if (val == null || val.trim().isEmpty) {
                                  return strings.pleaseFillAllFields;
                                }
                                if (double.tryParse(val) == null) {
                                  return 'Enter a valid number';
                                }
                                return null;
                              },
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            // Bottom Continue Action Button
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _onContinue,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                    elevation: 0,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.arrow_forward_rounded, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        strings.continueBtn,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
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
