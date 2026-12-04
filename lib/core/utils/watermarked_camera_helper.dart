import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:permission_handler/permission_handler.dart';

import '../constants/app_colors.dart';
import '../localization/language_bloc/language_bloc.dart';

/// Centralized Watermarked Camera Helper
/// - Only captures from Camera (No Gallery option)
/// - Automatically stamps Latitude, Longitude, and Date-Time at the bottom of the photo
/// - Shows interactive Confirmation dialog: Confirm to use, or Retake to snap again
class WatermarkedCameraHelper {
  static final ImagePicker _picker = ImagePicker();

  /// Captures a photo using the device camera, stamps GPS & timestamp watermark,
  /// and prompts the user to either Confirm or Retake.
  static Future<File?> captureAndConfirmPhoto(
    BuildContext context, {
    String? customTitle,
    double? fallbackLat,
    double? fallbackLng,
  }) async {
    while (true) {
      // 1. Ensure Camera & Location permissions
      try {
        await [Permission.camera].request();
      } catch (_) {}

      // 2. Obtain current GPS Coordinates
      double lat = fallbackLat ?? 11.0168;
      double lng = fallbackLng ?? 76.9558;
      try {
        final serviceEnabled = await Geolocator.isLocationServiceEnabled();
        if (serviceEnabled) {
          LocationPermission permission = await Geolocator.checkPermission();
          if (permission == LocationPermission.denied) {
            permission = await Geolocator.requestPermission();
          }
          if (permission == LocationPermission.whileInUse ||
              permission == LocationPermission.always) {
            final pos =
                await Geolocator.getCurrentPosition(
                  desiredAccuracy: LocationAccuracy.high,
                  timeLimit: const Duration(seconds: 4),
                ).catchError((_) async {
                  return await Geolocator.getLastKnownPosition() ??
                      Position(
                        latitude: lat,
                        longitude: lng,
                        timestamp: DateTime.now(),
                        accuracy: 0,
                        altitude: 0,
                        altitudeAccuracy: 0,
                        heading: 0,
                        headingAccuracy: 0,
                        speed: 0,
                        speedAccuracy: 0,
                      );
                });
            lat = pos.latitude;
            lng = pos.longitude;
          }
        }
      } catch (_) {}

      // 3. Launch Camera
      XFile? pickedXFile;
      try {
        pickedXFile = await _picker.pickImage(
          source: ImageSource.camera,
          imageQuality: 70,
          maxWidth: 800,
          maxHeight: 800,
        );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Camera error: $e'),
              backgroundColor: AppColors.error,
            ),
          );
        }
        return null;
      }

      if (pickedXFile == null) {
        // User closed/cancelled the camera
        return null;
      }

      final rawFile = File(pickedXFile.path);
      final captureTime = DateTime.now();

      // 4. Show brief progress indicator while applying watermark
      if (!context.mounted) return null;
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (_) => PopScope(
          canPop: false,
          child: Material(
            color: Colors.transparent,
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
                decoration: BoxDecoration(
                  color: Colors.black87,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    ),
                    SizedBox(width: 14),
                    Text(
                      'Watermarking photo...',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                        decoration: TextDecoration.none,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      File watermarkedFile;
      try {
        watermarkedFile = await _applyWatermark(
          imageFile: rawFile,
          latitude: lat,
          longitude: lng,
          dateTime: captureTime,
          tag: customTitle,
        );
      } catch (e) {
        // If watermarking failed for any reason, fallback to raw file
        watermarkedFile = rawFile;
      } finally {
        if (context.mounted) {
          Navigator.of(context, rootNavigator: true).pop();
        }
      }

      if (!context.mounted) return null;

      // 5. Show Confirmation Dialog (Confirm or Retake)
      final action = await _showConfirmationDialog(
        context,
        file: watermarkedFile,
        latitude: lat,
        longitude: lng,
        dateTime: captureTime,
        title: customTitle,
      );

      if (action == _ConfirmAction.confirm) {
        return watermarkedFile;
      } else if (action == _ConfirmAction.retake) {
        // Loop again to launch camera
        continue;
      } else {
        // Dismissed / cancelled
        return null;
      }
    }
  }

  /// Stitches a bottom watermark strip directly onto the photo pixels.
  static Future<File> _applyWatermark({
    required File imageFile,
    required double latitude,
    required double longitude,
    required DateTime dateTime,
    String? tag,
  }) async {
    final bytes = await imageFile.readAsBytes();
    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final ui.Image image = frame.image;

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);

    final width = image.width.toDouble();
    final height = image.height.toDouble();

    // Draw original captured image
    canvas.drawImage(image, Offset.zero, Paint());

    // Proportional typography sizing based on photo resolution
    final scale = (width / 1000.0).clamp(0.75, 3.5);
    final fontSizeTitle = 22.0 * scale;
    final fontSizeBody = 16.0 * scale;
    final padding = 16.0 * scale;

    final latStr = latitude.toStringAsFixed(6);
    final lngStr = longitude.toStringAsFixed(6);
    final dateStr = DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime);

    final headerText = tag != null && tag.isNotEmpty
        ? 'Kuppaiyilla Kovai • $tag'
        : 'Kuppaiyilla Kovai • SBM(G) Tamil Nadu';

    final textPainterTitle = TextPainter(
      text: TextSpan(
        text: headerText,
        style: TextStyle(
          color: const Color(0xFFFACC15), // Yellow-amber
          fontSize: fontSizeTitle,
          fontWeight: FontWeight.bold,
          shadows: const [
            Shadow(blurRadius: 4, color: Colors.black, offset: Offset(1, 1)),
          ],
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: width - (padding * 2));

    final textPainterCoords = TextPainter(
      text: TextSpan(
        text: '📍 Lat: $latStr, Long: $lngStr',
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSizeBody,
          fontWeight: FontWeight.w600,
          shadows: const [
            Shadow(blurRadius: 4, color: Colors.black, offset: Offset(1, 1)),
          ],
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: width - (padding * 2));

    final textPainterTime = TextPainter(
      text: TextSpan(
        text: '🕒 Date & Time: $dateStr',
        style: TextStyle(
          color: Colors.white,
          fontSize: fontSizeBody,
          fontWeight: FontWeight.w500,
          shadows: const [
            Shadow(blurRadius: 4, color: Colors.black, offset: Offset(1, 1)),
          ],
        ),
      ),
      textDirection: ui.TextDirection.ltr,
    )..layout(maxWidth: width - (padding * 2));

    final textContentHeight =
        textPainterTitle.height +
        textPainterCoords.height +
        textPainterTime.height +
        (padding * 0.7);

    final barHeight = textContentHeight + (padding * 1.8);
    final barRect = Rect.fromLTWH(0, height - barHeight, width, barHeight);

    // 1. Bottom Dark Watermark Bar (Dark gradient / translucent black)
    final barPaint = Paint()
      ..color = const Color(0xE00A0A0A)
      ..style = PaintingStyle.fill;
    canvas.drawRect(barRect, barPaint);

    // 2. Top Accent Line on the bar
    final accentPaint = Paint()
      ..color =
          const Color(0xFF0284C7) // Sky blue line
      ..strokeWidth = 3.5 * scale;
    canvas.drawLine(
      Offset(0, height - barHeight),
      Offset(width, height - barHeight),
      accentPaint,
    );

    // 3. Paint Text Elements
    double currentY = height - barHeight + padding;
    textPainterTitle.paint(canvas, Offset(padding, currentY));
    currentY += textPainterTitle.height + (padding * 0.25);
    textPainterCoords.paint(canvas, Offset(padding, currentY));
    currentY += textPainterCoords.height + (padding * 0.25);
    textPainterTime.paint(canvas, Offset(padding, currentY));

    // Finish recording & export PNG
    final picture = recorder.endRecording();
    final watermarkedImage = await picture.toImage(image.width, image.height);
    final byteData = await watermarkedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );
    final pngBytes = byteData!.buffer.asUint8List();

    final targetPath =
        '${imageFile.parent.path}/watermarked_${DateTime.now().millisecondsSinceEpoch}.jpg';
    final resultFile = File(targetPath);
    await resultFile.writeAsBytes(pngBytes, flush: true);

    return resultFile;
  }

  /// Displays an interactive Confirmation Dialog with Photo Preview,
  /// Watermark coordinates, and options to either Confirm or Retake.
  static Future<_ConfirmAction?> _showConfirmationDialog(
    BuildContext context, {
    required File file,
    required double latitude,
    required double longitude,
    required DateTime dateTime,
    String? title,
  }) async {
    final isTamil =
        context.read<LanguageBloc?>()?.state.strings.isTamil ?? false;

    return showDialog<_ConfirmAction>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) {
        final isDark = Theme.of(ctx).brightness == Brightness.dark;
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          backgroundColor: isDark ? const Color(0xFF1E293B) : Colors.white,
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(20),
                  ),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.verified_rounded,
                      color: Colors.white,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title ??
                            (isTamil
                                ? 'புகைப்படத்தை உறுதிசெய்க'
                                : 'Confirm Inspection Photo'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    IconButton(
                      icon: const Icon(
                        Icons.close,
                        color: Colors.white70,
                        size: 20,
                      ),
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      onPressed: () =>
                          Navigator.pop(ctx, _ConfirmAction.cancel),
                    ),
                  ],
                ),
              ),

              // Interactive Image Preview
              Flexible(
                child: Container(
                  constraints: const BoxConstraints(maxHeight: 380),
                  color: Colors.black,
                  child: InteractiveViewer(
                    maxScale: 3.5,
                    child: Image.file(
                      file,
                      fit: BoxFit.contain,
                      width: double.infinity,
                    ),
                  ),
                ),
              ),

              // Watermark Details Strip below preview
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                color: isDark
                    ? const Color(0xFF0F172A)
                    : const Color(0xFFF1F5F9),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(
                          Icons.location_on,
                          color: Color(0xFFEF4444),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            'Lat: ${latitude.toStringAsFixed(6)}, Lng: ${longitude.toStringAsFixed(6)}',
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? Colors.white
                                  : const Color(0xFF0F172A),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        const Icon(
                          Icons.access_time,
                          color: Color(0xFF3B82F6),
                          size: 16,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            DateFormat('yyyy-MM-dd HH:mm:ss').format(dateTime),
                            style: TextStyle(
                              fontSize: 12,
                              color: isDark
                                  ? Colors.white70
                                  : const Color(0xFF475569),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // Action Buttons: Retake vs Confirm
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                child: Row(
                  children: [
                    // Retake Button
                    Expanded(
                      child: OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFFDC2626),
                          side: const BorderSide(color: Color(0xFFDC2626)),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        onPressed: () =>
                            Navigator.pop(ctx, _ConfirmAction.retake),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: Text(
                          isTamil ? 'மீண்டும் எடு (Retake)' : 'Retake',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    // Confirm & Use Button
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF15803D), // Green
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          elevation: 2,
                        ),
                        onPressed: () =>
                            Navigator.pop(ctx, _ConfirmAction.confirm),
                        icon: const Icon(Icons.check_circle_rounded, size: 18),
                        label: Text(
                          isTamil ? 'உறுதி செய் (Confirm)' : 'Confirm',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

enum _ConfirmAction { confirm, retake, cancel }
