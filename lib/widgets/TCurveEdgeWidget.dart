import 'package:alconnect/widgets/TCurveEdgeProfile.dart';
import 'package:flutter/material.dart';
import 'TCurveEdge.dart';

class TCurvedEdgeWidget extends StatelessWidget {
  const TCurvedEdgeWidget({
    super.key,
    this.child,
  });
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipPath(clipper: TCurvedEdges(), child: child);
  }
}

class TCurvedEdgeProfileWidget extends StatelessWidget {
  const TCurvedEdgeProfileWidget({
    super.key,
    this.child,
  });
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return ClipPath(clipper: TCurvedEdgesProfile(), child: child);
  }
}
