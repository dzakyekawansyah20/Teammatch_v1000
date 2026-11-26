import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../network/api_service.dart';

/// Helper utilitas untuk menentukan ImageProvider baik dari URL internet maupun Path berkas lokal galeri
class AppImageHelper {
  AppImageHelper._();

  static bool isNetworkSource(String? source) {
    if (source == null || source.isEmpty) return false;
    final lower = source.toLowerCase();
    return lower.startsWith('http://') || lower.startsWith('https://');
  }

  static String? resolveImageUrl(String? source) {
    if (source == null || source.trim().isEmpty) return null;
    final trimmed = source.trim();
    if (trimmed.startsWith('blob:')) return null;
    return ApiService.resolveUrl(trimmed);
  }

  static ImageProvider? getImageProvider(String? source) {
    if (source == null || source.trim().isEmpty) return null;
    final trimmed = source.trim();
    if (trimmed.startsWith('blob:')) return null;

    if (trimmed.startsWith('assets/')) {
      return AssetImage(trimmed);
    }

    if (!kIsWeb) {
      try {
        final file = File(trimmed);
        if (file.existsSync()) {
          return FileImage(file);
        }
      } catch (_) {}
    }

    final resolved = resolveImageUrl(trimmed);
    if (resolved != null && isNetworkSource(resolved)) {
      return NetworkImage(resolved);
    }

    return null;
  }
}

/// Widget gambar cerdas yang otomatis mendeteksi sumber gambar
/// (URL Daring atau Berkas Galeri Lokal) dan menampilkan placeholder jika gagal dimuat.
class AppSmartImage extends StatelessWidget {
  final String? imageSource;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final IconData fallbackIcon;
  final String? fallbackLabel;

  const AppSmartImage({
    super.key,
    required this.imageSource,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.fallbackIcon = Icons.image_outlined,
    this.fallbackLabel,
  });

  @override
  Widget build(BuildContext context) {
    final source = imageSource?.trim();

    Widget placeholder = Container(
      width: width ?? double.infinity,
      height: height,
      color: AppColors.primaryPale,
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(fallbackIcon, size: 28, color: AppColors.primary),
            if (fallbackLabel != null) ...[
              const SizedBox(height: 4),
              Text(
                fallbackLabel!,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ],
        ),
      ),
    );

    final resolved = AppImageHelper.resolveImageUrl(source);
    if (resolved == null || resolved.isEmpty) {
      return _clip(placeholder);
    }

    Widget imageWidget;
    if (AppImageHelper.isNetworkSource(resolved)) {
      imageWidget = Image.network(
        resolved,
        width: width ?? double.infinity,
        height: height,
        fit: fit,
        errorBuilder: (context, error, stackTrace) => placeholder,
      );
    } else if (!kIsWeb) {
      try {
        final file = File(resolved);
        imageWidget = Image.file(
          file,
          width: width ?? double.infinity,
          height: height,
          fit: fit,
          errorBuilder: (context, error, stackTrace) => placeholder,
        );
      } catch (_) {
        imageWidget = placeholder;
      }
    } else {
      imageWidget = placeholder;
    }

    return _clip(imageWidget);
  }

  Widget _clip(Widget child) {
    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: child);
    }
    return child;
  }
}
