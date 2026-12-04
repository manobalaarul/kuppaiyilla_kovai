import 'package:flutter/material.dart';

import '../constants/app_colors.dart';

/// Reusable Government Card inspired by the official Tamil Nadu inspection
/// application layout. Features the iconic top-left curved white quadrant notch
/// decoration and clean primary surface.
class GovernmentCard extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final IconData? icon;
  final Widget? child;
  final List<Widget>? actions;
  final VoidCallback? onTap;
  final Color? cardColor;
  final Axis actionsAxis;

  const GovernmentCard({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
    this.icon,
    this.child,
    this.actions,
    this.onTap,
    this.cardColor,
    this.actionsAxis = Axis.horizontal,
  });

  @override
  Widget build(BuildContext context) {
    final bg = cardColor ?? AppColors.primary;

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: bg.withValues(alpha: 0.28),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Stack(
          children: [
            // Iconic Top-Left White Curved Notch Decoration
            Positioned(
              top: 0,
              left: 0,
              child: CustomPaint(
                size: const Size(48, 48),
                painter: _CornerNotchPainter(),
              ),
            ),

            // Card Content
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Header Row
                  Row(
                    children: [
                      // Space for the corner notch
                      const SizedBox(width: 32),

                      if (icon != null) ...[
                        Icon(icon, color: Colors.white, size: 20),
                        const SizedBox(width: 8),
                      ],

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.2,
                              ),
                            ),
                            if (subtitle != null && subtitle!.isNotEmpty) ...[
                              const SizedBox(height: 2),
                              Text(
                                subtitle!,
                                style: TextStyle(
                                  color: Colors.white.withValues(alpha: 0.85),
                                  fontSize: 11,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),

                      if (trailing != null) trailing!,
                    ],
                  ),

                  if (child != null) ...[
                    const SizedBox(height: 12),
                    child!,
                  ],

                  if (actions != null && actions!.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    // Inner Elevated Action Container
                    Builder(
                      builder: (context) {
                        final isDarkTheme = Theme.of(context).brightness == Brightness.dark;
                        final containerBg = isDarkTheme ? const Color(0xFF1E293B) : Colors.white;
                        final dividerColor = isDarkTheme ? const Color(0xFF334155) : const Color(0xFFF1F5F9);

                        return Container(
                          decoration: BoxDecoration(
                            color: containerBg,
                            borderRadius: BorderRadius.circular(16),
                            boxShadow: [
                              BoxShadow(
                                color: Colors.black.withValues(alpha: isDarkTheme ? 0.2 : 0.08),
                                blurRadius: 6,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                          padding: actionsAxis == Axis.vertical
                              ? const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 4,
                                )
                              : const EdgeInsets.symmetric(
                                  vertical: 4,
                                  horizontal: 8,
                                ),
                          child: actionsAxis == Axis.vertical
                              ? Column(
                                  mainAxisSize: MainAxisSize.min,
                                  crossAxisAlignment: CrossAxisAlignment.stretch,
                                  children: [
                                    for (int i = 0; i < actions!.length; i++) ...[
                                      if (i > 0)
                                        Divider(
                                          height: 1,
                                          thickness: 1,
                                          color: dividerColor,
                                          indent: 8,
                                          endIndent: 8,
                                        ),
                                      actions![i],
                                    ],
                                  ],
                                )
                              : Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                                  children: actions!,
                                ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Custom painter for the top-left white quadrant curve notch
class _CornerNotchPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    final path = Path();
    path.moveTo(0, 0);
    path.lineTo(size.width, 0);
    path.quadraticBezierTo(
      size.width * 0.15,
      size.height * 0.15,
      0,
      size.height,
    );
    path.close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

