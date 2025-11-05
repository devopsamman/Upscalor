import 'dart:io';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/platform_image.dart';
import '../services/upscale_service.dart';

class ImageUpscaleSettingsScreen extends StatefulWidget {
  final String imagePath;

  const ImageUpscaleSettingsScreen({
    super.key,
    required this.imagePath,
  });

  @override
  State<ImageUpscaleSettingsScreen> createState() =>
      _ImageUpscaleSettingsScreenState();
}

class _ImageUpscaleSettingsScreenState
    extends State<ImageUpscaleSettingsScreen> {
  String _selectedModel = 'general';
  int _selectedUpscaleFactor = 4;
  bool _useFaceRestoration = false;
  String _imageDescription = '';

  final List<Map<String, String>> _modelOptions = [
    {
      'value': 'general',
      'label': 'general - a simple vgg net that supports higher resolution',
    },
    {
      'value': 'diffuser',
      'label': 'diffuser - better quality on photos, slow and expensive',
    },
    {
      'value': 'plus',
      'label': 'plus - the original deep RRDB net of ESRGAN',
    },
  ];

  List<int> get _availableUpscaleFactors {
    if (_selectedModel == 'plus') {
      return [2, 4];
    }
    return [1, 2, 3, 4];
  }

  @override
  void initState() {
    super.initState();
    // Adjust default upscale factor based on model
    if (_selectedModel == 'plus' && _selectedUpscaleFactor == 1) {
      _selectedUpscaleFactor = 2;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      body: SafeArea(
        child: Column(
          children: [
            // App Bar
            Container(
              decoration: BoxDecoration(
                color: AppTheme.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => context.pop(),
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: AppTheme.black,
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Upscale Settings',
                      style: AppTheme.titleLarge.copyWith(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            // Content
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Image Preview
                    Container(
                      width: double.infinity,
                      height: 250,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: AppTheme.primaryViolet.withOpacity(0.2),
                          width: 1.5,
                        ),
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(20),
                        child: kIsWeb
                            ? XFileImage(
                                path: widget.imagePath,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              )
                            : PlatformImage(
                                imagePath: widget.imagePath,
                                fit: BoxFit.cover,
                                width: double.infinity,
                                height: double.infinity,
                              ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Model Family Selection
                    Text(
                      'Select a Model Family:',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    GlassCard(
                      padding: EdgeInsets.zero,
                      child: DropdownButtonFormField<String>(
                        value: _selectedModel,
                        isExpanded: true,
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                        ),
                        icon: const Icon(
                          Icons.keyboard_arrow_down_rounded,
                          color: AppTheme.primaryViolet,
                        ),
                        items: _modelOptions.map((model) {
                          return DropdownMenuItem<String>(
                            value: model['value'],
                            child: Text(
                              model['label']!,
                              style: AppTheme.bodyMedium.copyWith(
                                fontSize: 13,
                              ),
                              overflow: TextOverflow.ellipsis,
                              maxLines: 1,
                            ),
                          );
                        }).toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedModel = value!;
                            // Adjust upscale factor if needed
                            if (_selectedModel == 'plus' &&
                                !_availableUpscaleFactors
                                    .contains(_selectedUpscaleFactor)) {
                              _selectedUpscaleFactor = 2;
                            }
                          });
                        },
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Upscale Factor
                    Text(
                      'Upscale Factor',
                      style: AppTheme.titleMedium.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 12,
                      runSpacing: 12,
                      children: _availableUpscaleFactors.map((factor) {
                        final isSelected = _selectedUpscaleFactor == factor;
                        final screenWidth = MediaQuery.of(context).size.width;
                        final buttonWidth = (screenWidth - 60) / 4 - 9; // Responsive width
                        
                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              _selectedUpscaleFactor = factor;
                            });
                          },
                          child: Container(
                            width: buttonWidth,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            decoration: BoxDecoration(
                              color: isSelected
                                  ? AppTheme.primaryViolet
                                  : AppTheme.white,
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppTheme.primaryViolet,
                                width: 1.5,
                              ),
                            ),
                            child: Center(
                              child: Text(
                                '${factor}x',
                                style: AppTheme.bodyLarge.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: isSelected
                                      ? AppTheme.white
                                      : AppTheme.primaryViolet,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 24),
                    // Face Restoration Toggle
                    GlassCard(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'use Face Restoration',
                                  style: AppTheme.bodyLarge.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '(try this option if your result has strange looking faces)',
                                  style: AppTheme.bodyMedium.copyWith(
                                    fontSize: 12,
                                    color: AppTheme.black.withOpacity(0.6),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Switch(
                            value: _useFaceRestoration,
                            onChanged: (value) {
                              setState(() {
                                _useFaceRestoration = value;
                              });
                            },
                            activeColor: AppTheme.primaryViolet,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    // Image Description (only for diffuser model)
                    if (_selectedModel == 'diffuser') ...[
                      Text(
                        'Describe your image',
                        style: AppTheme.titleMedium.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Optional: Provide a description to guide the upscaling',
                        style: AppTheme.bodyMedium.copyWith(
                          color: AppTheme.black.withOpacity(0.6),
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(height: 12),
                      GlassCard(
                        padding: EdgeInsets.zero,
                        child: TextField(
                          maxLines: 4,
                          decoration: InputDecoration(
                            hintText: 'e.g., A portrait photo with natural lighting',
                            hintStyle: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.black.withOpacity(0.4),
                              fontSize: 13,
                            ),
                            border: InputBorder.none,
                            contentPadding: const EdgeInsets.all(16),
                          ),
                          style: AppTheme.bodyMedium.copyWith(fontSize: 14),
                          onChanged: (value) {
                            setState(() {
                              _imageDescription = value;
                            });
                          },
                        ),
                      ),
                      const SizedBox(height: 24),
                    ],
                    // Upscale Button
                    GlassButton(
                      text: 'Start Upscaling',
                      onPressed: () {
                        // Handle upscaling with selected settings
                        _handleUpscale();
                      },
                      isPrimary: true,
                      width: double.infinity,
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleUpscale() {
    // Show processing dialog
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          // Start upscaling process
          _performUpscale(setDialogState).then((result) {
            if (context.mounted) {
              Navigator.of(context).pop(); // Close loading dialog

              if (result != null && result.isNotEmpty) {
                // Show success and navigate to result
                _showResultScreen(result.first);
              } else {
                // Show error message - will be handled by catch block
              }
            }
          }).catchError((error) {
            if (context.mounted) {
              Navigator.of(context).pop(); // Close loading dialog
              
              // Get the REAL error message from API
              String errorMessage = error.toString().replaceFirst('Exception: ', '');
              
              // Log the actual error for debugging - THIS IS REAL DATA FROM API
              print("========================================");
              print("🔴 REAL API ERROR RECEIVED:");
              print("Error Type: ${error.runtimeType}");
              print("Error Message: $errorMessage");
              print("Full Error Object: $error");
              print("");
              print("📡 TO SEE ACTUAL API RESPONSES:");
              print("Check console/logcat above for:");
              print("  - 'UPLOAD API RESPONSE (REAL DATA)'");
              print("  - 'STATUS CHECK API RESPONSE (REAL DATA)'");
              print("  - These show the ACTUAL JSON/status from API");
              print("========================================");
              
              // Show the ACTUAL API error message to user
              // Only format it if it's too technical, but show real info
              if (errorMessage.contains('429') || errorMessage.contains('Too many requests')) {
                // This is the REAL 429 from API - keep the message but make it readable
                if (errorMessage.contains('API says wait')) {
                  // Use the exact retry time from API
                  errorMessage = errorMessage; // Keep original message with retry time
                } else {
                  errorMessage = 'Too many requests. Please wait a moment before trying again.';
                }
              } else if (errorMessage.contains('timeout')) {
                errorMessage = 'Request timed out. Please check your connection and try again.';
              } else if (errorMessage.contains('Network')) {
                errorMessage = 'Network error. Please check your internet connection.';
              } else if (errorMessage.startsWith('API Error:')) {
                // This is a real API error message from response body
                errorMessage = errorMessage.replaceFirst('API Error: ', '');
              }
              
              // If error contains real API response, show it
              print("Final User Message: $errorMessage");
              
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    errorMessage,
                    style: AppTheme.bodyMedium.copyWith(
                      color: AppTheme.white,
                    ),
                  ),
                  backgroundColor: errorMessage.contains('Too many requests') 
                      ? Colors.orange 
                      : Colors.red,
                  duration: Duration(
                    seconds: errorMessage.contains('Too many requests') ? 8 : 6
                  ),
                  action: SnackBarAction(
                    label: 'Retry',
                    textColor: AppTheme.white,
                    onPressed: () {
                      // Wait a bit before retry if it's a rate limit
                      if (errorMessage.contains('Too many requests')) {
                        Future.delayed(const Duration(seconds: 5), () {
                          _handleUpscale();
                        });
                      } else {
                        _handleUpscale();
                      }
                    },
                  ),
                ),
              );
            }
          });

          return AlertDialog(
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(
                    AppTheme.primaryViolet,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  'Upscaling your image...',
                  style: AppTheme.bodyLarge,
                ),
                const SizedBox(height: 8),
                Text(
                  'This may take a few moments',
                  style: AppTheme.bodyMedium.copyWith(
                    color: AppTheme.black.withOpacity(0.6),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  Future<List<dynamic>?> _performUpscale(StateSetter setDialogState) async {
    try {
      // Use XFile for cross-platform compatibility
      final imageFile = XFile(widget.imagePath);

      // Convert model value to API format
      String apiModel = _selectedModel;

      print("Starting upscale process...");
      print("  Model: $apiModel");
      print("  Scale: $_selectedUpscaleFactor");
      print("  Image path: ${widget.imagePath}");

      // Perform upscale - this will throw exception on error
      final result = await UpscaleService.upscaleImage(
        imageFile,
        model: apiModel,
        scale: _selectedUpscaleFactor,
        useFaceEnhance: _useFaceRestoration,
        prompt: _imageDescription.isNotEmpty ? _imageDescription : null,
        creativity: null, // Creative hallucination removed
        onProgress: (progressValue) {
          // Only update if the dialog is still mounted
          if (context.mounted) {
            try {
              setDialogState(() {
                // Update progress if needed
              });
            } catch (e) {
              // Ignore setState errors after dialog is closed
              print('Progress update skipped (dialog closed)');
            }
          }
        },
      );

      // upscaleImage throws exception if result is null/empty, so this should always have data
      if (result == null || result.isEmpty) {
        throw Exception('Upscaling completed but no result returned. The server may still be processing. Please try again.');
      }

      return result;
    } catch (e) {
      print("Upscale Error in _performUpscale: $e");
      // Re-throw to be caught by the calling function
      rethrow;
    }
  }

  void _showResultScreen(dynamic upscaledImage) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => _UpscaleResultScreen(
          originalImagePath: widget.imagePath,
          upscaledImage: upscaledImage,
        ),
      ),
    );
  }
}

// Result Screen Widget
class _UpscaleResultScreen extends StatelessWidget {
  final String originalImagePath;
  final dynamic upscaledImage;

  const _UpscaleResultScreen({
    required this.originalImagePath,
    required this.upscaledImage,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: AppTheme.white,
        elevation: 0,
        leading: IconButton(
          onPressed: () => Navigator.of(context).pop(),
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppTheme.black,
          ),
        ),
        title: Text(
          'Upscaled Result',
          style: AppTheme.titleLarge.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.bold,
          ),
        ),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Original Image
            Text(
              'Original',
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 300,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryViolet.withOpacity(0.2),
                  width: 1.5,
                ),
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: kIsWeb
                    ? XFileImage(
                        path: originalImagePath,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                      )
                    : PlatformImage(
                        imagePath: originalImagePath,
                        fit: BoxFit.contain,
                        width: double.infinity,
                        height: double.infinity,
                      ),
              ),
            ),
            const SizedBox(height: 24),
            // Upscaled Image
            Text(
              'Upscaled',
              style: AppTheme.titleMedium.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              height: 400,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppTheme.primaryViolet,
                  width: 2,
                ),
                boxShadow: [
                  BoxShadow(
                    color: AppTheme.primaryViolet.withOpacity(0.2),
                    blurRadius: 20,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: kIsWeb
                    ? (upscaledImage is XFile
                        ? XFileImage(
                            path: upscaledImage.path,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                          )
                        : _buildPlaceholder())
                    : (upscaledImage is File
                        ? PlatformImage(
                            file: upscaledImage,
                            fit: BoxFit.contain,
                            width: double.infinity,
                            height: double.infinity,
                          )
                        : _buildPlaceholder()),
              ),
            ),
            const SizedBox(height: 24),
            // Save Button
            GlassButton(
              text: 'Save Image',
              onPressed: () async {
                try {
                  if (kIsWeb) {
                    // For web, trigger download
                    if (upscaledImage is XFile) {
                      // Web download functionality would go here
                      // For now, just show success message
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              'Image is ready! (Web download coming soon)',
                              style: AppTheme.bodyMedium.copyWith(
                                color: AppTheme.white,
                              ),
                            ),
                            backgroundColor: AppTheme.primaryViolet,
                            duration: const Duration(seconds: 2),
                          ),
                        );
                      }
                    }
                  } else {
                    // For mobile, image is already saved to app documents
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Image saved successfully to app documents!',
                            style: AppTheme.bodyMedium.copyWith(
                              color: AppTheme.white,
                            ),
                          ),
                          backgroundColor: AppTheme.primaryViolet,
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    }
                  }
                } catch (e) {
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Failed to save image: $e',
                          style: AppTheme.bodyMedium.copyWith(
                            color: AppTheme.white,
                          ),
                        ),
                        backgroundColor: Colors.red,
                        duration: const Duration(seconds: 3),
                      ),
                    );
                  }
                }
              },
              isPrimary: true,
              width: double.infinity,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Container(
      color: Colors.grey[300],
      child: Icon(
        Icons.image_outlined,
        color: Colors.grey[600],
        size: 48,
      ),
    );
  }
}

