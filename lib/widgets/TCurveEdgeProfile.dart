import 'package:flutter/cupertino.dart';

class TCurvedEdgesProfile extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    var path = Path();
    path.lineTo(0, size.height * 0.7);

    // Create a concave circular dip from left to right
    final controlPoint = Offset(size.width / 2, size.height - 200);
    final endPoint = Offset(size.width, size.height * 0.7);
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
  bool shouldReclip(covariant CustomClipper<Path> oldClipper) {
    return true;
  }
}
