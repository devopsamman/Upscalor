import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// Cross-platform image widget that works on both mobile and web
class PlatformImage extends StatelessWidget {
  final File? file;
  final String? imagePath;
  final BoxFit? fit;
  final double? width;
  final double? height;

  const PlatformImage({
    super.key,
    this.file,
    this.imagePath,
    this.fit,
    this.width,
    this.height,
  }) : assert(file != null || imagePath != null, 'Either file or imagePath must be provided');

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // For web, we need to use Image.network or Image.memory
      return _buildWebImage();
    } else {
      // For mobile platforms, use Image.file
      final fileToUse = file ?? (imagePath != null ? File(imagePath!) : null);
      if (fileToUse == null) {
        return _buildPlaceholder();
      }
      return Image.file(
        fileToUse,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
      );
    }
  }

  Widget _buildWebImage() {
    // On web, we'll need to convert the file path to a web-compatible format
    // For now, return a placeholder or try to load as network image
    // This requires the file to be accessible via a URL or data URI
    
    // Try to read the file and convert to memory
    return FutureBuilder<Uint8List?>(
      future: _loadFileBytes(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildPlaceholder();
        }
        
        if (snapshot.hasData && snapshot.data != null) {
          return Image.memory(
            snapshot.data!,
            fit: fit,
            width: width,
            height: height,
            errorBuilder: (context, error, stackTrace) {
              return _buildPlaceholder();
            },
          );
        }
        
        return _buildPlaceholder();
      },
    );
  }

  Future<Uint8List?> _loadFileBytes() async {
    try {
      if (!kIsWeb) {
        final fileToUse = file ?? (imagePath != null ? File(imagePath!) : null);
        if (fileToUse == null) return null;
        return await fileToUse.readAsBytes();
      }
      return null;
    } catch (e) {
      return null;
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: Icon(
        Icons.image_outlined,
        color: Colors.grey[600],
        size: 48,
      ),
    );
  }
}

/// Helper widget for displaying images from XFile (works on web and mobile)
class XFileImage extends StatelessWidget {
  final String path;
  final BoxFit? fit;
  final double? width;
  final double? height;

  const XFileImage({
    super.key,
    required this.path,
    this.fit,
    this.width,
    this.height,
  });

  @override
  Widget build(BuildContext context) {
    if (kIsWeb) {
      // On web, XFile path is typically a blob URL or data URL
      return Image.network(
        path,
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
      );
    } else {
      return Image.file(
        File(path),
        fit: fit,
        width: width,
        height: height,
        errorBuilder: (context, error, stackTrace) {
          return _buildPlaceholder();
        },
      );
    }
  }

  Widget _buildPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey[300],
      child: Icon(
        Icons.image_outlined,
        color: Colors.grey[600],
        size: 48,
      ),
    );
  }
}

