import 'package:flutter/material.dart';

/// Gambar dari internet + indikator loading + fallback kalau gagal
class NetworkImageBox extends StatelessWidget {
  final String? url;
  final BoxFit fit;
  final Object? cacheBust;

  const NetworkImageBox({
    super.key,
    required this.url,
    this.fit = BoxFit.contain,
    this.cacheBust,
  });

  String _effectiveUrl() {
    final raw = url!.trim();
    if (cacheBust == null) return raw;
    final sep = raw.contains('?') ? '&' : '?';
    return '$raw${sep}v=${Uri.encodeComponent(cacheBust.toString())}';
  }

  @override
  Widget build(BuildContext context) {
    if (url == null || url!.trim().isEmpty) return _fallback();
    final resolvedUrl = _effectiveUrl();

    return Image.network(
      resolvedUrl,
      key: ValueKey(resolvedUrl),
      fit: fit,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(
          child: CircularProgressIndicator(
            strokeWidth: 2,
            color: Color(0xFFE2B4C4),
          ),
        );
      },
      errorBuilder: (_, __, ___) => _fallback(),
    );
  }

  Widget _fallback() => Container(
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.05),
          borderRadius: BorderRadius.circular(12),
        ),
        alignment: Alignment.center,
        child: const Icon(
          Icons.broken_image_outlined,
          size: 36,
          color: Color(0xFFE5B8C8),
        ),
      );
}