import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/app/theme/app_text_styles.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Figma-style auth layout using global [AppColors] and [AppTextStyles].
abstract final class AuthFigmaUi {
  static const double fieldRadius = 12;
  static const double buttonHeight = 52;
  static const double cardRadius = 32;
}

/// White auth shell: back button, scrollable body, optional photo footer.
class AuthFigmaScaffold extends StatelessWidget {
  const AuthFigmaScaffold({
    super.key,
    required this.body,
    this.showBack = false,
    this.onBack,
    this.showPhotoFooter = true,
  });

  final Widget body;
  final bool showBack;
  final VoidCallback? onBack;
  final bool showPhotoFooter;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (showBack)
              Padding(
                padding: const EdgeInsets.fromLTRB(4, 4, 16, 0),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: IconButton(
                    onPressed: onBack ?? () => Navigator.maybePop(context),
                    icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
                  ),
                ),
              ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                physics: const BouncingScrollPhysics(),
                child: body,
              ),
            ),
            if (showPhotoFooter) const AuthPhotoFooter(height: 140),
          ],
        ),
      ),
    );
  }
}

/// Decorative corner arcs (splash) — uses brand [AppColors.accent].
class AuthCornerArcs extends StatelessWidget {
  const AuthCornerArcs({super.key});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _AuthCornerArcsPainter(),
      child: const SizedBox.expand(),
    );
  }
}

class _AuthCornerArcsPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = AppColors.accent.withValues(alpha: 0.28)
      ..style = PaintingStyle.fill;

    canvas.drawCircle(const Offset(-20, -20), 90, paint);
    canvas.drawCircle(Offset(size.width + 20, size.height + 20), 110, paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

/// Centered Origin logo — thick "O" ring + "rigin" (Figma).
class AuthLogoMark extends StatelessWidget {
  const AuthLogoMark({
    super.key,
    this.assetPath,
    this.size = 72,
  });

  final String? assetPath;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (assetPath != null && assetPath!.isNotEmpty) {
      return Image.asset(
        assetPath!,
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _originWordmark(size),
      );
    }
    return _originWordmark(size);
  }

  Widget _originWordmark(double size) {
    final ring = size * 0.52;
    final stroke = size * 0.11;
    final textSize = size * 0.46;

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Container(
          width: ring,
          height: ring,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: AppColors.primary, width: stroke),
          ),
        ),
        Text(
          'rigin',
          style: AppTextStyles.style(
            fontSize: textSize,
            fontWeight: FontWeight.w700,
            color: AppColors.primary,
            letterSpacing: -0.5,
          ),
        ),
      ],
    );
  }
}

class AuthPageTitle extends StatelessWidget {
  const AuthPageTitle({
    super.key,
    required this.title,
    this.subtitle,
    this.centered = false,
  });

  final String title;
  final String? subtitle;
  final bool centered;

  @override
  Widget build(BuildContext context) {
    final align = centered ? CrossAxisAlignment.center : CrossAxisAlignment.start;
    final textAlign = centered ? TextAlign.center : TextAlign.start;

    return Column(
      crossAxisAlignment: align,
      children: [
        Text(
          title,
          textAlign: textAlign,
          style: AppTextStyles.displayTitle(color: AppColors.textPrimary),
        ),
        if (subtitle != null && subtitle!.isNotEmpty) ...[
          const SizedBox(height: 8),
          Text(
            subtitle!,
            textAlign: textAlign,
            style: AppTextStyles.subtitle(color: AppColors.textSecondary),
          ),
        ],
        const SizedBox(height: 24),
      ],
    );
  }
}

/// Label above field — global input colors.
class AuthLabeledField extends StatelessWidget {
  const AuthLabeledField({
    super.key,
    required this.label,
    required this.child,
  });

  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppTextStyles.label(color: AppColors.textPrimary)),
          const SizedBox(height: 8),
          child,
        ],
      ),
    );
  }
}

/// Standard auth text field styling.
class AuthFigmaTextField extends StatelessWidget {
  const AuthFigmaTextField({
    super.key,
    required this.controller,
    this.hintText,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
    this.onTap,
  });

  final TextEditingController controller;
  final String? hintText;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      obscureText: obscureText,
      readOnly: readOnly,
      onTap: onTap,
      style: AppTextStyles.input(color: AppColors.textPrimary),
      cursorColor: AppColors.primary,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surfaceMuted,
        hintText: hintText,
        hintStyle: AppTextStyles.inputHint(color: AppColors.textSecondary),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        enabledBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(AuthFigmaUi.fieldRadius),
          borderSide: BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(AuthFigmaUi.fieldRadius),
          borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}

/// Full-width primary CTA — [AppColors.primary].
class AuthPrimaryButton extends StatelessWidget {
  const AuthPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AuthFigmaUi.buttonHeight,
      child: FilledButton(
        onPressed: onPressed,
        style: FilledButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.white,
          disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.45),
          disabledForegroundColor: AppColors.white.withValues(alpha: 0.8),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthFigmaUi.fieldRadius),
          ),
          textStyle: AppTextStyles.button(color: AppColors.white),
        ),
        child: icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20),
                  const SizedBox(width: 8),
                  Text(label),
                ],
              )
            : Text(label),
      ),
    );
  }
}

class AuthTextLink extends StatelessWidget {
  const AuthTextLink({
    super.key,
    required this.prompt,
    required this.actionLabel,
    required this.onTap,
  });

  final String prompt;
  final String actionLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Text.rich(
            TextSpan(
              style: AppTextStyles.body(color: AppColors.textSecondary),
              children: [
                TextSpan(text: prompt),
                TextSpan(
                  text: actionLabel,
                  style: AppTextStyles.link(color: AppColors.primary),
                ),
              ],
            ),
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}

/// Plain text link — avoids global [TextButtonTheme] pill outline on auth screens.
class AuthInlineLink extends StatelessWidget {
  const AuthInlineLink({
    super.key,
    required this.label,
    required this.onTap,
    this.alignment = Alignment.centerRight,
  });

  final String label;
  final VoidCallback onTap;
  final Alignment alignment;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: alignment,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Text(
            label,
            style: AppTextStyles.link(color: AppColors.primary)
                .copyWith(fontSize: 14),
          ),
        ),
      ),
    );
  }
}

/// Full-screen illustrated auth background (violet / MNIT theme).
class AuthFullScreenBackground extends StatelessWidget {
  const AuthFullScreenBackground({super.key});

  static const assetPath = 'assets/images/auth/origin_bg.png';

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      assetPath,
      fit: BoxFit.cover,
      alignment: Alignment.center,
      width: double.infinity,
      height: double.infinity,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('[AuthFullScreenBackground] Failed to load $assetPath: $error');
        return ColoredBox(color: AppColors.surfaceMuted);
      },
    );
  }
}

/// Campus photo — full-width background strip at the bottom of auth screens.
class AuthPhotoFooter extends StatelessWidget {
  const AuthPhotoFooter({super.key, this.height});

  static const assetPath = 'assets/images/auth/campus_footer.png';

  /// When set, uses a fixed-height strip (legacy [AuthFigmaScaffold]).
  final double? height;

  @override
  Widget build(BuildContext context) {
    final image = Image.asset(
      assetPath,
      fit: BoxFit.cover,
      alignment: Alignment.bottomCenter,
      width: double.infinity,
      height: height,
      gaplessPlayback: true,
      filterQuality: FilterQuality.medium,
      errorBuilder: (context, error, stackTrace) {
        debugPrint('[AuthPhotoFooter] Failed to load $assetPath: $error');
        return ColoredBox(
          color: AppColors.surfaceMuted,
          child: Center(
            child: Icon(
              Icons.landscape_outlined,
              size: 48,
              color: AppColors.textSecondary,
            ),
          ),
        );
      },
    );

    if (height != null) {
      return SizedBox(height: height, width: double.infinity, child: image);
    }
    return image;
  }
}

/// Figma layout: muted top + campus bottom, floating rounded white card on top.
class AuthFigmaCardScaffold extends StatelessWidget {
  const AuthFigmaCardScaffold({
    super.key,
    required this.body,
    this.onBack,
    this.showBack = true,
    this.showSkip = false,
    this.onSkip,
  });

  final Widget body;
  final VoidCallback? onBack;
  final bool showBack;
  final bool showSkip;
  final VoidCallback? onSkip;

  static List<BoxShadow> get _cardShadow => [
        BoxShadow(
          color: AppColors.primary.withValues(alpha: 0.18),
          blurRadius: 28,
          spreadRadius: 1,
          offset: const Offset(0, 10),
        ),
        const BoxShadow(
          color: AppColors.black12,
          blurRadius: 14,
          offset: Offset(0, 4),
        ),
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.surfaceMuted,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const AuthFullScreenBackground(),
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AuthTopBar(
                  onBack: onBack,
                  showBack: showBack,
                  showSkip: showSkip,
                  onSkip: onSkip,
                ),
                // Expanded(
                Flexible(
                fit: FlexFit.loose,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: AppColors.surface,
                        borderRadius:
                            BorderRadius.circular(AuthFigmaUi.cardRadius),
                        boxShadow: _cardShadow,
                      ),
                      child: ClipRRect(
                        borderRadius:
                            BorderRadius.circular(AuthFigmaUi.cardRadius),
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                          physics: const BouncingScrollPhysics(),
                          child: body,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AuthTopBar extends StatelessWidget {
  const AuthTopBar({
    super.key,
    this.onBack,
    this.showSkip = false,
    this.onSkip,
    this.showBack = true,
  });

  final VoidCallback? onBack;
  final bool showSkip;
  final VoidCallback? onSkip;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 16, 4),
      child: Row(
        children: [
          if (showBack)
            Material(
              color: AppColors.primary.withValues(alpha: 0.12),
              shape: const CircleBorder(),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: onBack ?? () => Navigator.maybePop(context),
                customBorder: const CircleBorder(),
                child: const Padding(
                  padding: EdgeInsets.all(10),
                  child: Icon(
                    Icons.arrow_back,
                    size: 20,
                    color: AppColors.primary,
                  ),
                ),
              ),
            )
          else
            const SizedBox(width: 40),
          const Expanded(
            child: Center(child: AuthLogoMark(size: 44)),
          ),
          if (showSkip)
            GestureDetector(
              onTap: onSkip,
              behavior: HitTestBehavior.opaque,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
                child: Text(
                  'Skip',
                  style: AppTextStyles.link(color: AppColors.primary),
                ),
              ),
            )
          else
            const SizedBox(width: 40),
        ],
      ),
    );
  }
}

class AuthIconField extends StatelessWidget {
  const AuthIconField({
    super.key,
    required this.label,
    required this.controller,
    this.hintText,
    this.icon = Icons.edit_outlined,
    this.keyboardType,
    this.obscureText = false,
    this.readOnly = false,
    this.onTap,
    this.suffix,
    this.errorText,
    this.onChanged,
  });

  final String label;
  final TextEditingController controller;
  final String? hintText;
  final IconData icon;
  final TextInputType? keyboardType;
  final bool obscureText;
  final bool readOnly;
  final VoidCallback? onTap;
  final Widget? suffix;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    return AuthLabeledField(
      label: label,
      child: TextField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        readOnly: readOnly,
        onTap: onTap,
        onChanged: onChanged,
        style: AppTextStyles.input(color: AppColors.textPrimary),
        cursorColor: AppColors.primary,
        decoration: InputDecoration(
          filled: true,
          fillColor: AppColors.surfaceMuted,
          hintText: hintText,
          hintStyle: AppTextStyles.inputHint(color: AppColors.textSecondary),
          errorText: errorText,
          errorMaxLines: 3,
          prefixIcon: Icon(icon, size: 20, color: AppColors.textSecondary),
          suffixIcon: suffix,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AuthFigmaUi.fieldRadius),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(AuthFigmaUi.fieldRadius),
            borderSide: const BorderSide(color: AppColors.primary, width: 1.5),
          ),
        ),
      ),
    );
  }
}

class AuthOutlineButton extends StatelessWidget {
  const AuthOutlineButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: AuthFigmaUi.buttonHeight,
      child: OutlinedButton(
        onPressed: onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AuthFigmaUi.fieldRadius),
          ),
        ),
        child: icon != null
            ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(icon, size: 20, color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    label,
                    style: AppTextStyles.buttonOutlined(
                      color: AppColors.primary,
                    ),
                  ),
                ],
              )
            : Text(
                label,
                style: AppTextStyles.buttonOutlined(color: AppColors.primary),
              ),
      ),
    );
  }
}

class AuthOtpInput extends StatefulWidget {
  const AuthOtpInput({
    super.key,
    required this.length,
    required this.onChanged,
    this.onCompleted,
  });

  final int length;
  final ValueChanged<String> onChanged;
  final ValueChanged<String>? onCompleted;

  @override
  State<AuthOtpInput> createState() => _AuthOtpInputState();
}

class _AuthOtpInputState extends State<AuthOtpInput> {
  late final List<TextEditingController> _controllers;
  late final List<FocusNode> _nodes;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(widget.length, (_) => TextEditingController());
    _nodes = List.generate(widget.length, (_) => FocusNode());
    for (final node in _nodes) {
      node.addListener(_onFocusOrTextChange);
    }
    for (final controller in _controllers) {
      controller.addListener(_onFocusOrTextChange);
    }
  }

  void _onFocusOrTextChange() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node
        ..removeListener(_onFocusOrTextChange)
        ..dispose();
    }
    for (final c in _controllers) {
      c
        ..removeListener(_onFocusOrTextChange)
        ..dispose();
    }
    super.dispose();
  }

  void _notify() {
    final value = _controllers.map((c) => c.text).join();
    widget.onChanged(value);
    if (value.length == widget.length) {
      widget.onCompleted?.call(value);
    }
  }

  void _fillFromIndex(int startIndex, String digits) {
    final chars = digits.replaceAll(RegExp(r'\D'), '').split('');
    for (var j = 0; j < chars.length && startIndex + j < widget.length; j++) {
      _controllers[startIndex + j].text = chars[j];
    }
    final nextFocus = (startIndex + chars.length).clamp(0, widget.length - 1);
    _nodes[nextFocus].requestFocus();
    _notify();
  }

  InputDecoration get _cellDecoration => const InputDecoration(
        counterText: '',
        isDense: true,
        filled: false,
        contentPadding: EdgeInsets.zero,
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: InputBorder.none,
        disabledBorder: InputBorder.none,
        errorBorder: InputBorder.none,
        focusedErrorBorder: InputBorder.none,
      );

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const gap = 6.0;
        final gapsTotal = gap * (widget.length - 1);
        final cellWidth =
            ((constraints.maxWidth - gapsTotal) / widget.length).floorToDouble();
        final fontSize = (cellWidth * 0.46).clamp(18.0, 24.0);
        final radius = (cellWidth * 0.28).clamp(10.0, 14.0);

        return Row(
          children: [
            for (var i = 0; i < widget.length; i++) ...[
              if (i > 0) const SizedBox(width: gap),
              Expanded(
                child: AspectRatio(
                  aspectRatio: 1,
                  child: _OtpCell(
                    radius: radius,
                    fontSize: fontSize,
                    focused: _nodes[i].hasFocus,
                    filled: _controllers[i].text.isNotEmpty,
                    controller: _controllers[i],
                    focusNode: _nodes[i],
                    decoration: _cellDecoration,
                    onChanged: (v) {
                      if (v.length > 1) {
                        _fillFromIndex(i, v);
                        return;
                      }
                      if (v.isNotEmpty && i < widget.length - 1) {
                        _nodes[i + 1].requestFocus();
                      }
                      if (v.isEmpty && i > 0) {
                        _nodes[i - 1].requestFocus();
                      }
                      _notify();
                    },
                  ),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _OtpCell extends StatelessWidget {
  const _OtpCell({
    required this.radius,
    required this.fontSize,
    required this.focused,
    required this.filled,
    required this.controller,
    required this.focusNode,
    required this.decoration,
    required this.onChanged,
  });

  final double radius;
  final double fontSize;
  final bool focused;
  final bool filled;
  final TextEditingController controller;
  final FocusNode focusNode;
  final InputDecoration decoration;
  final ValueChanged<String> onChanged;

  Color _cellColor() {
    if (focused) return AppColors.primary.withValues(alpha: 0.12);
    if (filled) return AppColors.surfaceMuted;
    return AppColors.surfaceMuted.withValues(alpha: 0.55);
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: _cellColor(),
        borderRadius: BorderRadius.circular(radius),
      ),
      alignment: Alignment.center,
      child: TextField(
        controller: controller,
        focusNode: focusNode,
        textAlign: TextAlign.center,
        textAlignVertical: TextAlignVertical.center,
        keyboardType: TextInputType.number,
        maxLength: 1,
        inputFormatters: [FilteringTextInputFormatter.digitsOnly],
        style: AppTextStyles.style(
          fontSize: fontSize,
          fontWeight: FontWeight.w600,
          color: AppColors.textPrimary,
          height: 1,
        ),
        decoration: decoration,
        onChanged: onChanged,
      ),
    );
  }
}

class AuthResendRow extends StatelessWidget {
  const AuthResendRow({
    super.key,
    required this.secondsRemaining,
    required this.onResend,
    this.canResend = false,
  });

  final int secondsRemaining;
  final VoidCallback onResend;
  final bool canResend;

  @override
  Widget build(BuildContext context) {
    final timer = '00:${secondsRemaining.toString().padLeft(2, '0')}';
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Center(
        child: Text.rich(
          TextSpan(
            style: AppTextStyles.body(color: AppColors.textSecondary),
            children: [
              const TextSpan(text: "Didn't receive the code? "),
              WidgetSpan(
                alignment: PlaceholderAlignment.baseline,
                baseline: TextBaseline.alphabetic,
                child: GestureDetector(
                  onTap: canResend ? onResend : null,
                  child: Text(
                    'Resend',
                    style: AppTextStyles.link(
                      color: canResend
                          ? AppColors.primary
                          : AppColors.textSecondary,
                    ),
                  ),
                ),
              ),
              TextSpan(text: ' $timer'),
            ],
          ),
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}

class AuthLoadingOverlay extends StatelessWidget {
  const AuthLoadingOverlay({super.key, required this.visible});

  final bool visible;

  @override
  Widget build(BuildContext context) {
    if (!visible) return const SizedBox.shrink();
    return Container(
      color: AppColors.textPrimary.withValues(alpha: 0.35),
      child: const Center(
        child: CircularProgressIndicator(color: AppColors.primary),
      ),
    );
  }
}
