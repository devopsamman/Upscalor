import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_button.dart';
import '../widgets/glass_card.dart';
import '../widgets/platform_image.dart';
import 'image_upscale_settings_screen.dart';

class ImageScreen extends StatefulWidget {
  const ImageScreen({super.key});

  @override
  State<ImageScreen> createState() => _ImageScreenState();
}

class _ImageScreenState extends State<ImageScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _images = [];

  Future<void> _pickImage() async {
    try {
      final XFile? image = await _picker.pickImage(
        source: ImageSource.gallery,
      );
      if (image != null) {
        // Navigate to upscale settings screen
        if (context.mounted) {
          Navigator.of(context).push(
            MaterialPageRoute(
              builder: (context) => ImageUpscaleSettingsScreen(
                imagePath: image.path,
              ),
            ),
          );
        }
      }
    } catch (e) {
      // Handle error
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: Column(
            children: [
              // App Bar
              Padding(
                padding: const EdgeInsets.all(16),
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
                        'My Images',
                        style: AppTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              // Upload Button
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: GlassButton(
                  text: 'Upload Image',
                  onPressed: _pickImage,
                  isPrimary: true,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: 24),
              // Images Grid
              Expanded(
                child: _images.isEmpty
                    ? Center(
                        child: GlassCard(
                          padding: const EdgeInsets.all(48),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.image_outlined,
                                size: 64,
                                color: AppTheme.black.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No images yet',
                                style: AppTheme.titleMedium.copyWith(
                                  color: AppTheme.black.withOpacity(0.5),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Upload your first image to get started',
                                style: AppTheme.bodyMedium,
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 16,
                            mainAxisSpacing: 16,
                            childAspectRatio: 0.8,
                          ),
                          itemCount: _images.length,
                          itemBuilder: (context, index) {
                            return GlassCard(
                              borderRadius: 20,
                              borderColor: AppTheme.primaryViolet.withOpacity(0.3),
                              padding: EdgeInsets.zero,
                              onTap: () {
                                // View full image
                              },
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: XFileImage(
                                  path: _images[index].path,
                                  fit: BoxFit.cover,
                                  width: double.infinity,
                                  height: double.infinity,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
              ),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }
}

