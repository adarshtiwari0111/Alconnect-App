import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/features/auth/presentation/widgets/auth_ui.dart';
import 'package:alconnect/features/auth/presentation/widgets/get_started_background.dart';
import 'package:flutter/material.dart';

import 'TCurveEdgeWidget.dart';

class MainBackWidget extends StatelessWidget {
  const MainBackWidget({
    super.key,
    required this.path,
    this.isIcon = true,
    required this.child,
    this.isChild = false,
    this.height = 280,
    this.isImage = true,
  });
  final String path;
  final bool isIcon;
  final bool isChild;
  final bool? isImage;
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return TCurvedEdgeWidget(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (isImage == true)
              const GetStartedBackground()
            else
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: [AppColors.indigoAccent, AppColors.blueAccent],
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                  ),
                ),
              ),
            if (path.isNotEmpty)
              Center(child: AuthHeroLogo(logoPath: path, size: 110)),
            if (isChild) child,
          ],
        ),
      ),
    );
  }
}

class ProfileBackWidget extends StatelessWidget {
  const ProfileBackWidget({
    super.key,
    this.isIcon = true,
    required this.child,
    this.isChild = false,
    this.height = 300,
  });
  final bool isIcon;
  final bool isChild;
  final Widget child;
  final double height;

  @override
  Widget build(BuildContext context) {
    return TCurvedEdgeProfileWidget(
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: const Stack(
          fit: StackFit.expand,
          children: [
            GetStartedBackground(),
          ],
        ),
      ),
    );
  }
}
