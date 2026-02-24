
// views/file_viewer_screen.dart

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_pdfview/flutter_pdfview.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:photo_view/photo_view.dart';

class FileViewerScreen extends StatefulWidget {
  final String url;
  final bool isPdf;

  const FileViewerScreen({
    super.key,
    required this.url,
    required this.isPdf,
  });

  @override
  State<FileViewerScreen> createState() => _FileViewerScreenState();
}

class _FileViewerScreenState extends State<FileViewerScreen> {
  bool isLoading = true;
  String? localPdfPath;
  String? errorMsg;

  @override
  void initState() {
    super.initState();
    if (widget.isPdf) _downloadPdf();
    else setState(() => isLoading = false);
  }

  Future<void> _downloadPdf() async {
    try {
      final response = await http.get(Uri.parse(widget.url));
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/temp_view.pdf');
      await file.writeAsBytes(response.bodyBytes);
      setState(() {
        localPdfPath = file.path;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        errorMsg = 'Failed to load file: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text('View File',
            style: TextStyle(color: Colors.white)),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.white),
            SizedBox(height: 12),
            Text('Loading file...', style: TextStyle(color: Colors.white)),
          ],
        ),
      );
    }

    if (errorMsg != null) {
      return Center(
        child: Text(errorMsg!,
            style: const TextStyle(color: Colors.red)),
      );
    }

    // PDF Viewer
    if (widget.isPdf && localPdfPath != null) {
      return PDFView(
        filePath: localPdfPath!,
        enableSwipe: true,
        swipeHorizontal: false,
        autoSpacing: true,
        pageFling: true,
      );
    }

    // Image Viewer (pinch-zoom)
    return PhotoView(
      imageProvider: NetworkImage(widget.url),
      loadingBuilder: (_, __) => const Center(
        child: CircularProgressIndicator(color: Colors.white),
      ),
      errorBuilder: (_, __, ___) => const Center(
        child: Text('Failed to load image',
            style: TextStyle(color: Colors.red)),
      ),
      minScale: PhotoViewComputedScale.contained,
      maxScale: PhotoViewComputedScale.covered * 4,
    );
  }
}