import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/localization/language_bloc/language_bloc.dart';
import '../../domain/entities/pwmu_operation_entity.dart';
import '../../../../core/utils/image_url_helper.dart';
import '../../../../core/utils/watermarked_camera_helper.dart';
import '../bloc/pwmu_operations_bloc.dart';

class EditPwmuOperationScreen extends StatefulWidget {
  final PwmuOperationEntity operation;
  final bool isReadOnly;

  const EditPwmuOperationScreen({
    super.key,
    required this.operation,
    this.isReadOnly = false,
  });

  static Future<bool?> show(
    BuildContext context, {
    required PwmuOperationEntity operation,
    bool isReadOnly = false,
  }) {
    return Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: context.read<PwmuOperationsBloc>(),
          child: EditPwmuOperationScreen(
            operation: operation,
            isReadOnly: isReadOnly,
          ),
        ),
      ),
    );
  }

  @override
  State<EditPwmuOperationScreen> createState() =>
      _EditPwmuOperationScreenState();
}

class _EditPwmuOperationScreenState extends State<EditPwmuOperationScreen> {
  final _formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  late DateTime? _machineDate;
  late String _materialType;
  late TextEditingController _totalWeightController;
  late TextEditingController _shedWeightController;
  late TextEditingController _remarksController;
  late double _balanceWeight;
  late String _status;

  final List<File> _newPhotos = [];

  static const List<String> _materialTypes = [
    'Plastic',
    'Recycled',
    'Other',
  ];

  @override
  void initState() {
    super.initState();
    final op = widget.operation;

    if (op.machineDate != null && op.machineDate!.isNotEmpty) {
      _machineDate = DateTime.tryParse(op.machineDate!);
    } else {
      _machineDate = DateTime.now();
    }

    _materialType = _materialTypes.firstWhere(
      (m) => m.toLowerCase() == op.materialType.toLowerCase(),
      orElse: () => 'Plastic',
    );

    _totalWeightController = TextEditingController(text: op.totalWeight);
    _shedWeightController = TextEditingController(text: op.shedWeight);
    _remarksController = TextEditingController(text: op.remarks ?? '');
    _status = op.status.trim().isNotEmpty ? op.status.trim().toUpperCase() : 'N';

    _calculateBalance();
    _totalWeightController.addListener(_calculateBalance);
    _shedWeightController.addListener(_calculateBalance);
  }

  @override
  void dispose() {
    _totalWeightController.dispose();
    _shedWeightController.dispose();
    _remarksController.dispose();
    super.dispose();
  }

  void _calculateBalance() {
    final total = double.tryParse(_totalWeightController.text.trim()) ?? 0.0;
    final shed = double.tryParse(_shedWeightController.text.trim()) ?? 0.0;
    setState(() {
      _balanceWeight = total - shed;
    });
  }

  Future<void> _pickPhoto([ImageSource? _]) async {
    final photo = await WatermarkedCameraHelper.captureAndConfirmPhoto(
      context,
      customTitle: 'PWMU Operation Photo',
    );
    if (photo != null && mounted) {
      setState(() {
        _newPhotos.add(photo);
      });
    }
  }

  void _saveChanges() {
    if (!_formKey.currentState!.validate()) return;

    final dateStr = _machineDate != null
        ? DateFormat('yyyy-MM-dd').format(_machineDate!)
        : DateFormat('yyyy-MM-dd').format(DateTime.now());

    final total = double.tryParse(_totalWeightController.text.trim()) ?? 0.0;
    final shed = double.tryParse(_shedWeightController.text.trim()) ?? 0.0;

    final op = widget.operation;

    context.read<PwmuOperationsBloc>().add(
          UpdatePwmuOperationRequested(
            id: op.id,
            districtCode: op.districtCode,
            blockCode: op.blockCode,
            panchayatCode: op.panchayatCode,
            pwmuUnitId: op.pwmuUnitId,
            operationDate: op.operationDate,
            machineDate: dateStr,
            materialType: _materialType,
            totalWeight: total,
            shedWeight: shed,
            balanceWeight: _balanceWeight,
            workerId: op.workerId,
            compostUnitId: op.compostUnitId,
            status: _status,
            remarks: _remarksController.text.trim(),
            plasticOpeningStock:
                double.tryParse(op.pwmuUnit?.plasticOpeningStock ?? '0.00') ??
                    0.00,
            plasticCurrentStock:
                double.tryParse(op.pwmuUnit?.plasticCurrentStock ?? '0.00') ??
                    0.00,
            recycledOpeningStock:
                double.tryParse(op.pwmuUnit?.recycledOpeningStock ?? '0.00') ??
                    0.00,
            recycledCurrentStock:
                double.tryParse(op.pwmuUnit?.recycledCurrentStock ?? '0.00') ??
                    0.00,
            otherOpeningStock:
                double.tryParse(op.pwmuUnit?.otherOpeningStock ?? '0.00') ??
                    0.00,
            otherCurrentStock:
                double.tryParse(op.pwmuUnit?.otherCurrentStock ?? '0.00') ??
                    0.00,
            existingPhotos: op.photos,
            photos: _newPhotos,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = context.watch<LanguageBloc>().state.strings.isTamil;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final lang = isTamil ? 'ta' : 'en';
    final op = widget.operation;
    final readOnly = widget.isReadOnly || op.isConfirmed;

    // Get stock values for summary
    final plasticStock =
        double.tryParse(op.pwmuUnit?.plasticCurrentStock ?? '0.00') ?? 0.0;
    final recycledStock =
        double.tryParse(op.pwmuUnit?.recycledCurrentStock ?? '0.00') ?? 0.0;
    final otherStock =
        double.tryParse(op.pwmuUnit?.otherCurrentStock ?? '0.00') ?? 0.0;

    double selectedCurrentStock = 0.0;
    if (_materialType == 'Plastic') selectedCurrentStock = plasticStock;
    if (_materialType == 'Recycled') selectedCurrentStock = recycledStock;
    if (_materialType == 'Other') selectedCurrentStock = otherStock;

    return BlocConsumer<PwmuOperationsBloc, PwmuOperationsState>(
      listener: (context, state) {
        if (state.successMessage != null) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(state.successMessage!),
              backgroundColor: AppColors.completed,
            ),
          );
          Navigator.pop(context, true);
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
        return Scaffold(
          backgroundColor: isDark
              ? AppColors.darkBackground
              : const Color(0xFFF4F6F9),
          appBar: AppBar(
            backgroundColor: AppColors.primary,
            elevation: 0,
            title: Text(
              readOnly
                  ? (isTamil ? 'PWMU பதிவு விவரம்' : 'View PWMU Operation')
                  : (isTamil
                      ? 'PWMU பதிவை புதுப்பிக்க'
                      : 'Update PWMU Operation Record'),
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17),
            ),
            actions: [
              TextButton.icon(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.arrow_back, color: Colors.white, size: 18),
                label: Text(
                  isTamil ? 'பின்னே' : 'Back',
                  style: const TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Form(
              key: _formKey,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // 1. Record Details Card
                  _buildSectionCard(
                    title: isTamil ? 'பதிவு விவரங்கள்' : 'Record details',
                    icon: Icons.info_outline,
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: _buildReadOnlyField(
                                label: isTamil ? 'மாவட்டம்' : 'District',
                                value: op.district?.getName(lang) ??
                                    op.districtCode,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildReadOnlyField(
                                label: isTamil ? 'வட்டாரம்' : 'Block',
                                value: op.block?.getName(lang) ?? op.blockCode,
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildReadOnlyField(
                                label: isTamil ? 'ஊராட்சி' : 'Panchayat',
                                value: op.panchayat?.getName(lang) ??
                                    op.panchayatCode,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildReadOnlyField(
                                label: isTamil ? 'பணியாளர்' : 'Worker',
                                value: op.workerId != null
                                    ? 'Worker #${op.workerId}'
                                    : 'N/A',
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: _buildReadOnlyField(
                                label: isTamil ? 'PWMU அலகு' : 'PWMU Unit',
                                value: op.pwmuUnit?.displayName ?? op.pwmuUnitId,
                                isDark: isDark,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildReadOnlyField(
                                label: isTamil
                                    ? 'செயல்பாட்டு தேதி'
                                    : 'Operation Date',
                                value: op.operationDate.isNotEmpty
                                    ? op.operationDate.split('T').first
                                    : 'N/A',
                                isDark: isDark,
                              ),
                            ),
                          ],
                        ),
                        if (op.compostUnitName != null ||
                            op.compostUnitId != null) ...[
                          const SizedBox(height: 12),
                          _buildReadOnlyField(
                            label: isTamil ? 'உர அலகு' : 'Compost Unit',
                            value: op.compostUnitName ??
                                'Unit #${op.compostUnitId}',
                            isDark: isDark,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 2. Weight Details (kg) Card
                  _buildSectionCard(
                    title: isTamil ? 'எடை விவரங்கள் (kg)' : 'Weight Details (kg)',
                    icon: Icons.scale_outlined,
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            // Machine Date
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel(
                                    isTamil ? 'இயந்திர தேதி' : 'Machine Date',
                                    isDark,
                                  ),
                                  InkWell(
                                    onTap: readOnly
                                        ? null
                                        : () async {
                                            final picked = await showDatePicker(
                                              context: context,
                                              initialDate: _machineDate ??
                                                  DateTime.now(),
                                              firstDate: DateTime(2020),
                                              lastDate: DateTime.now().add(
                                                const Duration(days: 365),
                                              ),
                                            );
                                            if (picked != null) {
                                              setState(() {
                                                _machineDate = picked;
                                              });
                                            }
                                          },
                                    child: Container(
                                      height: 48,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: isDark
                                            ? AppColors.darkSurface
                                            : Colors.white,
                                        borderRadius: BorderRadius.circular(8),
                                        border: Border.all(
                                          color: isDark
                                              ? AppColors.darkCardBorder
                                              : const Color(0xFFD1D5DB),
                                        ),
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              _machineDate != null
                                                  ? DateFormat('dd-MM-yyyy')
                                                      .format(_machineDate!)
                                                  : 'dd-mm-yyyy',
                                              style: TextStyle(
                                                fontSize: 13,
                                                color: _machineDate != null
                                                    ? (isDark
                                                        ? Colors.white
                                                        : Colors.black87)
                                                    : Colors.grey,
                                              ),
                                            ),
                                          ),
                                          const Icon(
                                            Icons.calendar_today_outlined,
                                            size: 16,
                                            color: Colors.grey,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Material Type
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel(
                                    isTamil ? 'பொருள் வகை *' : 'Material Type *',
                                    isDark,
                                  ),
                                  DropdownButtonFormField<String>(
                                    value: _materialTypes.contains(_materialType)
                                        ? _materialType
                                        : (_materialTypes.isNotEmpty
                                            ? _materialTypes.first
                                            : null),
                                    isExpanded: true,
                                    dropdownColor: isDark
                                        ? AppColors.darkSurface
                                        : Colors.white,
                                    decoration: _inputDecoration(isDark),
                                    items: _materialTypes.map((m) {
                                      return DropdownMenuItem<String>(
                                        value: m,
                                        child: Text(m),
                                      );
                                    }).toList(),
                                    onChanged: readOnly
                                        ? null
                                        : (val) {
                                            if (val != null) {
                                              setState(() => _materialType = val);
                                            }
                                          },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        Row(
                          children: [
                            // Total Weight
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel(
                                    isTamil ? 'மொத்த எடை' : 'Total Weight',
                                    isDark,
                                  ),
                                  TextFormField(
                                    controller: _totalWeightController,
                                    readOnly: readOnly,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: _inputDecoration(isDark, hint: '0.00'),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),

                            // Shed Weight
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  _buildFieldLabel(
                                    isTamil ? 'கொட்டகை எடை *' : 'Shed Weight *',
                                    isDark,
                                  ),
                                  TextFormField(
                                    controller: _shedWeightController,
                                    readOnly: readOnly,
                                    keyboardType:
                                        const TextInputType.numberWithOptions(
                                      decimal: true,
                                    ),
                                    decoration: _inputDecoration(isDark, hint: '0.00'),
                                    validator: (val) {
                                      if (val == null || val.trim().isEmpty) {
                                        return 'Required';
                                      }
                                      if (double.tryParse(val.trim()) == null) {
                                        return 'Invalid number';
                                      }
                                      return null;
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Balance Weight
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _buildFieldLabel(
                              isTamil ? 'மீதமுள்ள எடை' : 'Balance Weight',
                              isDark,
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 12,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? const Color(0xFF1E293B)
                                    : const Color(0xFFF1F5F9),
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isDark
                                      ? AppColors.darkCardBorder
                                      : const Color(0xFFD1D5DB),
                                ),
                              ),
                              child: Text(
                                '${_balanceWeight.toStringAsFixed(2)} kg',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: _balanceWeight < 0
                                      ? AppColors.error
                                      : (isDark
                                          ? Colors.white
                                          : Colors.black87),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 3. Material Stock Levels (kg) Card
                  _buildSectionCard(
                    title: isTamil
                        ? 'பொருள் இருப்பு நிலை (kg)'
                        : 'Material Stock Levels (kg)',
                    icon: Icons.inventory_2_outlined,
                    isDark: isDark,
                    headerColor: const Color(0xFF06B6D4), // Cyan
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Current Stock: ${selectedCurrentStock.toStringAsFixed(2)} kg',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 4. Complete Stock Summary (kg) Card
                  _buildSectionCard(
                    title: isTamil
                        ? 'முழு இருப்பு சுருக்கம் (kg)'
                        : 'Complete Stock Summary (kg)',
                    icon: Icons.table_chart_outlined,
                    isDark: isDark,
                    headerColor: const Color(0xFF2563EB), // Royal Blue
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: DataTable(
                        headingRowHeight: 38,
                        dataRowMinHeight: 34,
                        dataRowMaxHeight: 38,
                        columns: const [
                          DataColumn(label: Text('Material Type', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          DataColumn(label: Text('Opening Stock', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          DataColumn(label: Text('Total Operations', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          DataColumn(label: Text('Current Stock', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          DataColumn(label: Text('Total Shed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                          DataColumn(label: Text('Balance After Shed', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12))),
                        ],
                        rows: [
                          _buildStockRow(
                            'Plastic',
                            op.pwmuUnit?.plasticOpeningStock ?? '0.00',
                            '0.00',
                            plasticStock.toStringAsFixed(2),
                            op.shedWeight,
                            (plasticStock - op.shedWeightAsDouble).toStringAsFixed(2),
                          ),
                          _buildStockRow(
                            'Recycled',
                            op.pwmuUnit?.recycledOpeningStock ?? '0.00',
                            '500.00',
                            recycledStock.toStringAsFixed(2),
                            '0.00',
                            recycledStock.toStringAsFixed(2),
                          ),
                          _buildStockRow(
                            'Other',
                            op.pwmuUnit?.otherOpeningStock ?? '0.00',
                            '0.00',
                            otherStock.toStringAsFixed(2),
                            '0.00',
                            otherStock.toStringAsFixed(2),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // 5. Photos & Remarks Card
                  _buildSectionCard(
                    title: isTamil
                        ? 'புகைப்படங்கள் & குறிப்புகள்'
                        : 'Photos & Remarks',
                    icon: Icons.camera_alt_outlined,
                    isDark: isDark,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _buildFieldLabel(isTamil ? 'புகைப்படங்கள்' : 'Photos', isDark),
                        Text(
                          isTamil
                              ? 'JPG அல்லது PNG. ஒன்றுக்கு மேற்பட்ட புகைப்படங்களை இணைக்கலாம்.'
                              : 'JPG or PNG. You can choose more than one photo.',
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white60 : Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Existing Photos
                        if (op.photos.isNotEmpty) ...[
                          Text(
                            isTamil ? 'தற்போதுள்ள புகைப்படங்கள்:' : 'Existing photos:',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 75,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: op.photos.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemBuilder: (ctx, idx) => SafeNetworkImage(
                                imageUrl: op.photos[idx],
                                width: 75,
                                height: 75,
                                fit: BoxFit.cover,
                                borderRadius: BorderRadius.circular(8),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // New Photos
                        if (_newPhotos.isNotEmpty) ...[
                          Text(
                            isTamil ? 'புதிய புகைப்படங்கள்:' : 'New photos to upload:',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
                          ),
                          const SizedBox(height: 6),
                          SizedBox(
                            height: 75,
                            child: ListView.separated(
                              scrollDirection: Axis.horizontal,
                              itemCount: _newPhotos.length,
                              separatorBuilder: (_, __) => const SizedBox(width: 8),
                              itemBuilder: (ctx, idx) => Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.file(
                                      _newPhotos[idx],
                                      width: 75,
                                      height: 75,
                                      fit: BoxFit.cover,
                                    ),
                                  ),
                                  if (!readOnly)
                                    Positioned(
                                      top: 2,
                                      right: 2,
                                      child: InkWell(
                                        onTap: () => setState(() => _newPhotos.removeAt(idx)),
                                        child: const CircleAvatar(
                                          radius: 10,
                                          backgroundColor: Colors.black54,
                                          child: Icon(Icons.close, size: 12, color: Colors.white),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        if (!readOnly) ...[
                          OutlinedButton.icon(
                            onPressed: _pickPhoto,
                            icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                            label: Text(isTamil ? 'புகைப்படம் இணைக்க' : 'Choose Photo'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                            ),
                          ),
                          const SizedBox(height: 14),
                        ],

                        // Remarks
                        _buildFieldLabel(isTamil ? 'குறிப்புகள்' : 'Remarks', isDark),
                        TextFormField(
                          controller: _remarksController,
                          readOnly: readOnly,
                          maxLines: 3,
                          decoration: _inputDecoration(isDark, hint: 'Additional notes...'),
                        ),
                        const SizedBox(height: 14),

                        // Status
                        _buildFieldLabel(isTamil ? 'நிலை' : 'Status', isDark),
                        DropdownButtonFormField<String>(
                          value: _status,
                          isExpanded: true,
                          dropdownColor: isDark ? AppColors.darkSurface : Colors.white,
                          decoration: _inputDecoration(isDark),
                          items: const [
                            DropdownMenuItem(value: 'N', child: Text('N - New')),
                            DropdownMenuItem(value: 'C', child: Text('C - Confirmed')),
                          ],
                          onChanged: readOnly
                              ? null
                              : (val) {
                                  if (val != null) setState(() => _status = val);
                                },
                        ),
                        const SizedBox(height: 4),
                        Text(
                          isTamil
                              ? "நிலை 'C' (உறுதிப்படுத்தப்பட்டது) எனில் மட்டுமே இருப்பு சேர்க்கப்படும்."
                              : "Stock is only added when status is 'C' (Confirmed)",
                          style: TextStyle(
                            fontSize: 11,
                            color: isDark ? Colors.white54 : Colors.grey[600],
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Actions
                  if (!readOnly)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.pop(context),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: isDark ? Colors.white70 : Colors.grey[700],
                            side: BorderSide(
                              color: isDark ? Colors.white30 : Colors.grey[400]!,
                            ),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                          child: Text(isTamil ? 'ரத்துசெய்' : 'Cancel'),
                        ),
                        const SizedBox(width: 14),
                        ElevatedButton.icon(
                          onPressed: state.isSubmitting ? null : _saveChanges,
                          icon: state.isSubmitting
                              ? const SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                )
                              : const Icon(Icons.check_circle_outline, size: 18),
                          label: Text(
                            state.isSubmitting
                                ? (isTamil ? 'சேமிக்கிறது...' : 'Saving...')
                                : (isTamil ? 'பதிவை புதுப்பிக்க' : 'Update PWMU Operation'),
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                          ),
                        ),
                      ],
                    ),
                  const SizedBox(height: 40),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  DataRow _buildStockRow(
    String type,
    String open,
    String ops,
    String cur,
    String shed,
    String bal,
  ) {
    return DataRow(
      cells: [
        DataCell(Text(type, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
        DataCell(Text(open, style: const TextStyle(fontSize: 11))),
        DataCell(Text(ops, style: const TextStyle(fontSize: 11))),
        DataCell(Text(cur, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 11))),
        DataCell(Text(shed, style: const TextStyle(fontSize: 11))),
        DataCell(Text(bal, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 11))),
      ],
    );
  }

  Widget _buildSectionCard({
    required String title,
    required IconData icon,
    required Widget child,
    required bool isDark,
    Color? headerColor,
  }) {
    final col = headerColor ?? AppColors.primary;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkSurface : Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFE5E7EB),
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
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkSurface : col.withValues(alpha: 0.08),
              borderRadius: const BorderRadius.vertical(top: Radius.circular(13)),
            ),
            child: Row(
              children: [
                Icon(icon, size: 18, color: col),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      color: isDark ? Colors.white : col,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ],
      ),
    );
  }

  Widget _buildReadOnlyField({
    required String label,
    required String value,
    required bool isDark,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildFieldLabel(label, isDark),
        Container(
          width: double.infinity,
          height: 44,
          alignment: Alignment.centerLeft,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          decoration: BoxDecoration(
            color: isDark ? const Color(0xFF1E293B) : const Color(0xFFF1F5F9),
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
            ),
          ),
          child: Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }

  Widget _buildFieldLabel(String label, bool isDark) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isDark ? Colors.white70 : const Color(0xFF374151),
        ),
      ),
    );
  }

  InputDecoration _inputDecoration(bool isDark, {String? hint}) {
    return InputDecoration(
      hintText: hint,
      hintStyle: TextStyle(
        fontSize: 13,
        color: isDark ? Colors.white38 : Colors.grey[400],
      ),
      filled: true,
      fillColor: isDark ? AppColors.darkSurface : Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(8),
        borderSide: BorderSide(
          color: isDark ? AppColors.darkCardBorder : const Color(0xFFD1D5DB),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: const BorderRadius.all(Radius.circular(8)),
        borderSide: BorderSide(color: AppColors.primary, width: 1.5),
      ),
    );
  }
}
