import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_widget_from_html/flutter_widget_from_html.dart';
import 'package:photo_view/photo_view.dart';

import '../../../core/services/TaskService.dart';

class TaskHtmlWidget extends StatefulWidget {
  final String html;

  const TaskHtmlWidget({super.key, required this.html});

  @override
  State<TaskHtmlWidget> createState() => _TaskHtmlWidgetState();
}

class _TaskHtmlWidgetState extends State<TaskHtmlWidget> {
  late Future<String> _processedHtml;

  @override
  void initState() {
    super.initState();
    _processedHtml = _resolveImageUrls(widget.html);
  }

  @override
  void didUpdateWidget(TaskHtmlWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.html != widget.html) {
      setState(() {
        _processedHtml = _resolveImageUrls(widget.html);
      });
    }
  }

  Future<String> _resolveImageUrls(String html) async {
    if (!html.contains('<img')) return html;

    final srcPattern = RegExp(r'''<img([^>]*?)src=["']([^"']+)["']([^>]*?)>''',
        caseSensitive: false);

    final matches = srcPattern.allMatches(html).toList();
    if (matches.isEmpty) return html;

    final service = TaskService();
    String result = html;

    for (final match in matches) {
      final originalSrc = match.group(2)!;
      if (originalSrc.startsWith('data:')) continue; // base64 — use as-is
      try {
        final signedUrl = await service.downloadUrl(url: originalSrc);
        if (signedUrl.isNotEmpty) {
          result = result.replaceFirst(originalSrc, signedUrl);
        }
      } catch (_) {}
    }

    return result;
  }

  void _openFullScreen(String src) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => _FullScreenImageView(src: src)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<String>(
      future: _processedHtml,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 12),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          );
        }

        final htmlContent = snapshot.data ?? widget.html;

        return HtmlWidget(
          htmlContent,
          textStyle: const TextStyle(
            fontSize: 14,
            color: Color(0xFF333333),
            height: 1.5,
          ),
          onTapImage: (image) {
            final src = image.sources?.firstOrNull?.url;
            if (src != null && src.isNotEmpty) _openFullScreen(src);
          },
          onLoadingBuilder: (_, __, ___) => const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        );
      },
    );
  }
}

class _FullScreenImageView extends StatelessWidget {
  final String src;

  const _FullScreenImageView({required this.src});

  ImageProvider _provider() {
    if (src.startsWith('data:')) {
      final comma = src.indexOf(',');
      if (comma != -1) {
        return MemoryImage(base64Decode(src.substring(comma + 1)));
      }
    }
    return NetworkImage(src);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: PhotoView(
        imageProvider: _provider(),
        minScale: PhotoViewComputedScale.contained,
        maxScale: PhotoViewComputedScale.covered * 3,
        backgroundDecoration: const BoxDecoration(color: Colors.black),
        errorBuilder: (_, __, ___) => const Center(
          child: Icon(Icons.broken_image, color: Colors.white54, size: 64),
        ),
        loadingBuilder: (_, __) => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
      ),
    );
  }
}
