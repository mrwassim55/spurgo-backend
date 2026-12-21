import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import '../config/app_config.dart';
import 'package:spurgo/core/utils/local_photo.dart';

/// Shows a centered circular indicator or Lottie animation while content is loading.
class LoadingWidget extends StatelessWidget {
  final double size;
  const LoadingWidget({super.key, this.size = 120.0});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Lottie.asset(
        'lib/assets/loading.json',
        width: size,
        height: size,
        fit: BoxFit.contain,
        errorBuilder: (context, error, stackTrace) {
          return const CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF7A00)),
          );
        },
      ),
    );
  }
}

/// Displays an error message with a retry button.
class ErrorWidget extends StatelessWidget {
  final String message;
  final VoidCallback? onRetry;

  const ErrorWidget({super.key, required this.message, this.onRetry});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
            const SizedBox(height: 12),
            Text(
              message,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Primary CTA button with loading state support.
class PrimaryButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;

  const PrimaryButton({
    super.key,
    required this.label,
    this.onPressed,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: 48,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
              )
            : Text(label),
      ),
    );
  }
}

/// A circular avatar that safely handles image loading errors (SocketExceptions etc.)
class SafeNetworkAvatar extends StatelessWidget {
  final String? url;
  final double radius;
  final IconData fallbackIcon;
  final double iconSize;
  final Color iconColor;

  const SafeNetworkAvatar({
    super.key,
    required this.url,
    required this.radius,
    this.fallbackIcon = Icons.person_outline,
    this.iconSize = 20,
    this.iconColor = const Color(0xFFFF7A00),
  });

  String _resolvedUrl() {
    if (url == null || url!.trim().isEmpty) return '';
    final trimmed = url!.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://') || trimmed.startsWith('data:')) {
      return trimmed;
    }
    // A photo just picked on the phone is an absolute file path (iOS: /Users/… or /private/var/…,
    // Android: /data/…). Only treat a leading '/' as a server path when no such file exists.
    if (trimmed.startsWith('/') && !trimmed.startsWith('/uploads/') && isLocalPhoto(trimmed)) {
      return 'file://$trimmed';
    }
    if (trimmed.startsWith('/uploads/') || (trimmed.startsWith('/') && !trimmed.startsWith('/data/'))) {
      try {
        final base = AppConfig.apiBaseUrl;
        final uri = Uri.parse(base);
        final origin = '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
        return '$origin$trimmed';
      } catch (_) {
        return trimmed;
      }
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final double size = radius * 2;
    final resolved = _resolvedUrl();
    final isLocalFile = resolved.startsWith('file://') || resolved.startsWith('/data/') || resolved.startsWith('blob:') || resolved.contains(':\\');

    Widget imageWidget;
    if (resolved.isEmpty) {
      imageWidget = Center(
        child: Icon(fallbackIcon, color: iconColor, size: iconSize),
      );
    } else if (isLocalFile && !resolved.startsWith('http')) {
      final cleanPath = resolved.replaceFirst('file://', '');
      if (isLocalPhoto(cleanPath)) {
        imageWidget = Image(
          image: localPhoto(cleanPath),
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) => Center(
            child: Icon(fallbackIcon, color: iconColor, size: iconSize),
          ),
        );
      } else {
        imageWidget = Center(
          child: Icon(fallbackIcon, color: iconColor, size: iconSize),
        );
      }
    } else {
      imageWidget = Image.network(
        resolved,
        fit: BoxFit.cover,
        cacheWidth: (size * 3).toInt(),
        cacheHeight: (size * 3).toInt(),
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(fallbackIcon, color: iconColor, size: iconSize),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return const Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFFF7A00)),
              ),
            ),
          );
        },
      );
    }

    return ClipOval(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xFFFF7A00).withOpacity(0.1),
        ),
        child: imageWidget,
      ),
    );
  }
}

class SafeNetworkImage extends StatelessWidget {
  final String? url;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final double iconSize;
  final Color? iconColor;
  final Color? backgroundColor;

  const SafeNetworkImage({
    super.key,
    required this.url,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.build_circle_outlined,
    this.iconSize = 28,
    this.iconColor,
    this.backgroundColor,
  });

  String _resolvedUrl() {
    if (url == null || url!.trim().isEmpty) return '';
    final trimmed = url!.trim();
    if (trimmed.startsWith('http://') || trimmed.startsWith('https://') || trimmed.startsWith('data:')) {
      return trimmed;
    }
    // A photo just picked on the phone is an absolute file path (iOS: /Users/… or /private/var/…,
    // Android: /data/…). Only treat a leading '/' as a server path when no such file exists.
    if (trimmed.startsWith('/') && !trimmed.startsWith('/uploads/') && isLocalPhoto(trimmed)) {
      return 'file://$trimmed';
    }
    if (trimmed.startsWith('/uploads/') || (trimmed.startsWith('/') && !trimmed.startsWith('/data/'))) {
      try {
        final base = AppConfig.apiBaseUrl;
        final uri = Uri.parse(base);
        final origin = '${uri.scheme}://${uri.host}${uri.hasPort ? ':${uri.port}' : ''}';
        return '$origin$trimmed';
      } catch (_) {
        return trimmed;
      }
    }
    return trimmed;
  }

  @override
  Widget build(BuildContext context) {
    final effectiveIconColor = iconColor ?? const Color(0xFF3B82F6);
    final effectiveBgColor = backgroundColor ?? (iconColor != null ? iconColor!.withOpacity(0.08) : const Color(0xFFF1F5F9));
    final resolved = _resolvedUrl();
    final isLocalFile = resolved.startsWith('file://') || resolved.startsWith('/data/') || resolved.startsWith('blob:') || resolved.contains(':\\');

    Widget imageWidget;
    if (resolved.isEmpty) {
      imageWidget = Center(
        child: Icon(fallbackIcon, color: effectiveIconColor, size: iconSize),
      );
    } else if (isLocalFile && !resolved.startsWith('http')) {
      final cleanPath = resolved.replaceFirst('file://', '');
      if (isLocalPhoto(cleanPath)) {
        imageWidget = Image(
          image: localPhoto(cleanPath),
          fit: fit,
          errorBuilder: (context, error, stackTrace) => Center(
            child: Icon(fallbackIcon, color: effectiveIconColor, size: iconSize),
          ),
        );
      } else {
        imageWidget = Center(
          child: Icon(fallbackIcon, color: effectiveIconColor, size: iconSize),
        );
      }
    } else {
      imageWidget = Image.network(
        resolved,
        fit: fit,
        errorBuilder: (context, error, stackTrace) {
          return Center(
            child: Icon(fallbackIcon, color: effectiveIconColor, size: iconSize),
          );
        },
        loadingBuilder: (context, child, loadingProgress) {
          if (loadingProgress == null) return child;
          return Center(
            child: SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 1.5,
                valueColor: AlwaysStoppedAnimation<Color>(effectiveIconColor),
              ),
            ),
          );
        },
      );
    }

    final container = Container(
      width: width,
      height: height,
      color: effectiveBgColor,
      child: imageWidget,
    );

    if (borderRadius != null) {
      return ClipRRect(
        borderRadius: borderRadius!,
        child: container,
      );
    }

    return container;
  }
}
