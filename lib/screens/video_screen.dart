import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_button.dart';
import '../widgets/glass_card.dart';

class VideoScreen extends StatefulWidget {
  const VideoScreen({super.key});

  @override
  State<VideoScreen> createState() => _VideoScreenState();
}

class _VideoScreenState extends State<VideoScreen> {
  final ImagePicker _picker = ImagePicker();
  final List<XFile> _videos = [];

  Future<void> _pickVideo() async {
    try {
      final XFile? video = await _picker.pickVideo(
        source: ImageSource.gallery,
      );
      if (video != null) {
        setState(() {
          _videos.add(video);
        });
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
                        'My Videos',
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
                  text: 'Upload Video',
                  onPressed: _pickVideo,
                  isPrimary: true,
                  width: double.infinity,
                ),
              ),
              const SizedBox(height: 24),
              // Videos Grid
              Expanded(
                child: _videos.isEmpty
                    ? Center(
                        child: GlassCard(
                          padding: const EdgeInsets.all(48),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.video_library_outlined,
                                size: 64,
                                color: AppTheme.black.withOpacity(0.3),
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No videos yet',
                                style: AppTheme.titleMedium.copyWith(
                                  color: AppTheme.black.withOpacity(0.5),
                                ),
                              ),
                              const SizedBox(height: 8),
                              Text(
                                'Upload your first video to get started',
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
                          itemCount: _videos.length,
                          itemBuilder: (context, index) {
                            return GlassCard(
                              borderRadius: 20,
                              borderColor: AppTheme.primaryViolet.withOpacity(0.3),
                              padding: EdgeInsets.zero,
                              onTap: () {
                                // Play video
                              },
                              child: Stack(
                                children: [
                                  // Video thumbnail placeholder
                                  Container(
                                    width: double.infinity,
                                    height: double.infinity,
                                    decoration: BoxDecoration(
                                      gradient: LinearGradient(
                                        colors: [
                                          AppTheme.primaryViolet.withOpacity(0.3),
                                          AppTheme.primaryPurple.withOpacity(0.3),
                                        ],
                                      ),
                                    ),
                                  ),
                                  // Play icon overlay
                                  Center(
                                    child: Container(
                                      width: 60,
                                      height: 60,
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: AppTheme.primaryGradient,
                                        boxShadow: AppTheme.buttonShadow,
                                      ),
                                      child: const Icon(
                                        Icons.play_arrow_rounded,
                                        size: 36,
                                        color: AppTheme.white,
                                      ),
                                    ),
                                  ),
                                ],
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

