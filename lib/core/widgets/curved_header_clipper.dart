import 'package:flutter/material.dart';

/// Custom clipper creating the convex curved bottom hero dome
/// featured in official Tamil Nadu Government inspection applications.
class CurvedHeaderClipper extends CustomClipper<Path> {
  final double curveDepth;

  const CurvedHeaderClipper({this.curveDepth = 48.0});

  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - curveDepth);

    // Convex downward curve
    final controlPoint = Offset(size.width / 2, size.height + curveDepth * 0.45);
    final endPoint = Offset(size.width, size.height - curveDepth);

    path.quadraticBezierTo(
      controlPoint.dx,
      controlPoint.dy,
      endPoint.dx,
      endPoint.dy,
    );

    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CurvedHeaderClipper oldClipper) =>
      oldClipper.curveDepth != curveDepth;
}

/// S-shape wave clipper for drawer and modal headers
class DrawerHeaderWaveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 35);
    final firstControl = Offset(size.width * 0.35, size.height);
    final firstEnd = Offset(size.width * 0.7, size.height - 20);
    path.quadraticBezierTo(
      firstControl.dx,
      firstControl.dy,
      firstEnd.dx,
      firstEnd.dy,
    );
    final secondControl = Offset(size.width * 0.88, size.height - 35);
    final secondEnd = Offset(size.width, size.height - 15);
    path.quadraticBezierTo(
      secondControl.dx,
      secondControl.dy,
      secondEnd.dx,
      secondEnd.dy,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) => false;
}

