import 'dart:convert';
import 'package:flutter/material.dart';

class ImageUrlHelper {
  static const String baseUrl = 'https://kuppaiyillakovai.com';

  /// Converts a storage relative path or URL to an absolute storage URL
  static String getStorageUrl(String? path) {
    if (path == null || path.isEmpty) return '';
    return normalize(path);
  }

  /// Robust parser for raw photos field from API responses (can be List, JSON String, single URL, Map)
  static List<String> parsePhotoList(dynamic raw) {
    if (raw == null) return [];
    if (raw is String) {
      final trimmed = raw.trim();
      if (trimmed.isEmpty || trimmed == 'null' || trimmed == '[]') return [];
      if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
        try {
          final decoded = jsonDecode(trimmed);
          return parsePhotoList(decoded);
        } catch (_) {
          return [];
        }
      }
      final normalized = normalize(trimmed);
      return normalized.isNotEmpty ? [normalized] : [];
    }
    if (raw is List) {
      final result = <String>[];
      for (final p in raw) {
        if (p is String && p.trim().isNotEmpty) {
          final trimmed = p.trim();
          if (trimmed.startsWith('[') || trimmed.startsWith('{')) {
            result.addAll(parsePhotoList(trimmed));
          } else {
            final normalized = normalize(trimmed);
            if (normalized.isNotEmpty) result.add(normalized);
          }
        } else if (p is Map) {
          final url = p['url'] ?? p['path'] ?? p['file'];
          if (url != null) {
            final normalized = normalize(url.toString());
            if (normalized.isNotEmpty) result.add(normalized);
          }
        }
      }
      return result;
    }
    if (raw is Map) {
      final url = raw['url'] ?? raw['path'] ?? raw['file'];
      if (url != null) {
        final normalized = normalize(url.toString());
        return normalized.isNotEmpty ? [normalized] : [];
      }
    }
    return [];
  }

  /// Normalizes and cleans image URLs:
  /// - Prevents JSON fragments or malformed strings from causing FormatException
  /// - Ensures /storage/ path prefix where Laravel storage symlink is required
  /// - Guarantees a valid http/https scheme and authority
  static String normalize(String? rawUrl) {
    if (rawUrl == null) return '';
    var url = rawUrl.trim();
    if (url.isEmpty || url == 'null' || url == '[]' || url == '{}') return '';

    // Ignore unparsed JSON substrings
    if (url.startsWith('[') ||
        url.startsWith('{') ||
        url.contains('"url":') ||
        url.contains('{"')) {
      return '';
    }

    // Fix leading slashes or missing domains
    if (url.startsWith('http://') || url.startsWith('https://')) {
      // Fix missing /storage/ for known directories
      const knownFolders = [
        'pwmu-unit-operations/',
        'segregation-shed-operations/',
        'segregation-shed-unit-operations/',
        'compost-unit-operations/',
        'csc-inspections/',
        'hotspot-cleaning/',
      ];
      for (final folder in knownFolders) {
        if (url.contains('pbtwinsdigitech.com/$folder') &&
            !url.contains('pbtwinsdigitech.com/storage/$folder')) {
          url = url.replaceFirst(
            'pbtwinsdigitech.com/$folder',
            'pbtwinsdigitech.com/storage/$folder',
          );
          break;
        }
      }
    } else if (url.startsWith('/storage/')) {
      url = '$baseUrl$url';
    } else if (url.startsWith('storage/')) {
      url = '$baseUrl/$url';
    } else if (url.startsWith('/')) {
      url = '$baseUrl/storage$url';
    } else if (!url.contains('://')) {
      url = '$baseUrl/storage/$url';
    }

    final uri = Uri.tryParse(url);
    if (uri == null ||
        (!uri.isScheme('http') && !uri.isScheme('https')) ||
        uri.host.isEmpty) {
      return '';
    }

    return url;
  }
}

class SafeNetworkImage extends StatelessWidget {
  final String imageUrl;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? fallback;

  const SafeNetworkImage({
    super.key,
    required this.imageUrl,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.fallback,
  });

  @override
  Widget build(BuildContext context) {
    final cleanUrl = ImageUrlHelper.normalize(imageUrl);
    final fallbackWidget = fallback ??
        Container(
          width: width,
          height: height,
          color: Colors.grey[300],
          alignment: Alignment.center,
          child: const Icon(Icons.broken_image, size: 20, color: Colors.grey),
        );

    if (cleanUrl.isEmpty) {
      return borderRadius != null
          ? ClipRRect(borderRadius: borderRadius!, child: fallbackWidget)
          : fallbackWidget;
    }

    final imageWidget = Image.network(
      cleanUrl,
      width: width,
      height: height,
      fit: fit,
      errorBuilder: (_, __, ___) => fallbackWidget,
      loadingBuilder: placeholder != null
          ? (ctx, child, progress) {
              if (progress == null) return child;
              return placeholder!;
            }
          : null,
    );

    return borderRadius != null
        ? ClipRRect(borderRadius: borderRadius!, child: imageWidget)
        : imageWidget;
  }
}

