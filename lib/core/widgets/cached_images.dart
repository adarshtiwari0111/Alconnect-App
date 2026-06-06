import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

/// Returns true for non-empty remote image URLs.
///
/// Some backend responses send placeholder strings like `"Nill"`, `"null"`,
/// or `"undefined"` instead of a real URL, so we treat those as invalid.
bool isValidNetworkImageUrl(String? url) {
  if (url == null) return false;
  final trimmed = url.trim();
  if (trimmed.isEmpty) return false;

  final lower = trimmed.toLowerCase();
  if (lower == 'nill' || lower == 'null' || lower == 'undefined') return false;

  return true;
}

/// Cached [ImageProvider] for [CircleAvatar], [DecorationImage], etc.
ImageProvider<Object>? cachedNetworkImageProvider(String? url) {
  if (!isValidNetworkImageUrl(url)) return null;
  return CachedNetworkImageProvider(url!.trim());
}

/// Profile-style avatar backed by [CachedNetworkImageProvider].
class AppCachedAvatar extends StatelessWidget {
  const AppCachedAvatar({
    super.key,
    required this.imageUrl,
    this.radius = 20,
    this.icon = Icons.person,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String? imageUrl;
  final double radius;
  final IconData icon;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final hasUrl = isValidNetworkImageUrl(imageUrl);

    return CircleAvatar(
      radius: radius,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      backgroundImage: hasUrl
          ? CachedNetworkImageProvider(imageUrl!.trim())
          : null,
      child: hasUrl ? null : Icon(icon, size: radius),
    );
  }
}

/// General-purpose cached remote image (Cloudinary URLs, etc.).
class AppCachedImage extends StatelessWidget {
  const AppCachedImage({
    super.key,
    required this.imageUrl,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.placeholder,
    this.errorWidget,
  });

  final String? imageUrl;
  final BoxFit fit;
  final double? width;
  final double? height;
  final Widget Function(BuildContext context, String url)? placeholder;
  final Widget Function(BuildContext context, String url, Object error)?
      errorWidget;

  @override
  Widget build(BuildContext context) {
    if (!isValidNetworkImageUrl(imageUrl)) {
      return SizedBox(
        width: width,
        height: height,
        child: errorWidget?.call(context, imageUrl ?? '', 'invalid url') ??
            const Icon(Icons.broken_image),
      );
    }

    return CachedNetworkImage(
      imageUrl: imageUrl!.trim(),
      fit: fit,
      width: width,
      height: height,
      placeholder: placeholder ??
          (context, url) => SizedBox(
                width: width,
                height: height,
                child: const Center(
                  child: SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  ),
                ),
              ),
      errorWidget: errorWidget ??
          (context, url, error) =>
              Icon(Icons.error, size: width ?? height ?? 24),
    );
  }
}
