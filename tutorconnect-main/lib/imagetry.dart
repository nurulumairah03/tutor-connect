import 'dart:io';

import 'package:flutter/material.dart';

class LocalImageDisplayPage extends StatelessWidget {
  final String localImagePath; // Local file path for the image

  const LocalImageDisplayPage({
    Key? key,
    required this.localImagePath,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Check if the local image file exists
    final bool imageExists = File(localImagePath).existsSync();

    return Scaffold(
      appBar: AppBar(
        flexibleSpace: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [Color(0xFF9370DB), Color(0xFFB19CD9)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
        title: const Text(
          'Image Viewer',
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Center(
        child: imageExists
            ? Padding(
                padding: const EdgeInsets.all(16.0),
                child: Image.file(File(localImagePath)),
              )
            : const Center(
                child: Text(
                  'Image not found.',
                  style: TextStyle(color: Colors.red, fontSize: 16),
                ),
              ),
      ),
    );
  }
}
