import 'package:alconnect/app/theme/app_colors.dart';
import 'package:alconnect/core/widgets/cached_images.dart';
import 'package:alconnect/models/BusinessModel.dart';
import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';

/// Returns true when [url] looks like a usable remote image URL.
bool isValidBusinessImageUrl(String? url) {
  final trimmed = (url ?? '').trim();
  if (trimmed.isEmpty) return false;

  final lower = trimmed.toLowerCase();
  if (lower == 'null' || lower == 'nill' || lower == 'undefined') {
    return false;
  }
  if (lower.contains('example.com')) return false;

  return trimmed.startsWith('http://') || trimmed.startsWith('https://');
}

/// Cover image with gradient placeholder when URL is missing or fails to load.
class BusinessCoverImage extends StatelessWidget {
  const BusinessCoverImage({
    super.key,
    required this.coverUrl,
    this.fallbackUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius,
    this.iconSize = 48,
  });

  final String coverUrl;
  final String? fallbackUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final BorderRadius? borderRadius;
  final double iconSize;

  String? get _resolvedUrl {
    if (isValidBusinessImageUrl(coverUrl)) return coverUrl.trim();
    if (isValidBusinessImageUrl(fallbackUrl)) return fallbackUrl!.trim();
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final url = _resolvedUrl;
    final placeholder = _BusinessImagePlaceholder(
      icon: Iconsax.image,
      iconSize: iconSize,
    );

    Widget child;
    if (url == null) {
      child = placeholder;
    } else {
      child = AppCachedImage(
        imageUrl: url,
        fit: fit,
        width: width,
        height: height,
        placeholder: (_, __) => placeholder,
        errorWidget: (_, __, ___) => placeholder,
      );
    }

    if (borderRadius != null) {
      child = ClipRRect(borderRadius: borderRadius!, child: child);
    }

    if (width != null || height != null) {
      return SizedBox(width: width, height: height, child: child);
    }

    return child;
  }
}

/// Square business logo with icon fallback on missing or broken URLs.
class BusinessLogoImage extends StatelessWidget {
  const BusinessLogoImage({
    super.key,
    required this.logoUrl,
    this.size = 60,
    this.borderRadius = 8,
  });

  final String logoUrl;
  final double size;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final url = isValidBusinessImageUrl(logoUrl) ? logoUrl.trim() : null;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          BoxShadow(
            color: AppColors.textPrimary.withValues(alpha: 0.15),
            blurRadius: 5,
            spreadRadius: 1,
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: url == null
          ? _BusinessImagePlaceholder(
              icon: Iconsax.building_4,
              iconSize: size * 0.42,
              compact: true,
            )
          : AppCachedImage(
              imageUrl: url,
              fit: BoxFit.cover,
              width: size,
              height: size,
              placeholder: (_, __) => _BusinessImagePlaceholder(
                icon: Iconsax.building_4,
                iconSize: size * 0.42,
                compact: true,
              ),
              errorWidget: (_, __, ___) => _BusinessImagePlaceholder(
                icon: Iconsax.building_4,
                iconSize: size * 0.42,
                compact: true,
              ),
            ),
    );
  }
}

class _BusinessImagePlaceholder extends StatelessWidget {
  const _BusinessImagePlaceholder({
    required this.icon,
    required this.iconSize,
    this.compact = false,
  });

  final IconData icon;
  final double iconSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: compact
              ? [
                  AppColors.primarySurface,
                  AppColors.primarySurface.withValues(alpha: 0.7),
                ]
              : [
                  AppColors.primary.withValues(alpha: 0.88),
                  AppColors.primaryLight.withValues(alpha: 0.72),
                ],
        ),
      ),
      child: Center(
        child: Icon(
          icon,
          size: iconSize,
          color: compact
              ? AppColors.primary.withValues(alpha: 0.55)
              : AppColors.white.withValues(alpha: 0.75),
        ),
      ),
    );
  }
}

extension BusinessModelImageX on BusinessModel {
  bool get hasValidCoverImage => isValidBusinessImageUrl(coverImageUrl);

  bool get hasValidLogoImage => isValidBusinessImageUrl(logoUrl);

  String get displayThumbnailUrl {
    if (hasValidCoverImage) return coverImageUrl.trim();
    if (hasValidLogoImage) return logoUrl.trim();
    return '';
  }
}
