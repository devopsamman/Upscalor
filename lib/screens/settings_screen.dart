import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_button.dart';
import '../widgets/glass_card.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: AppTheme.backgroundGradient,
        ),
        child: SafeArea(
          child: SingleChildScrollView(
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
                          'Settings',
                          style: AppTheme.titleLarge,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Profile Header
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GlassCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Container(
                          width: 80,
                          height: 80,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: AppTheme.primaryGradient,
                            boxShadow: AppTheme.cardShadow,
                          ),
                          child: Center(
                            child: Text(
                              'AK',
                              style: AppTheme.headlineMedium.copyWith(
                                fontSize: 32,
                                color: AppTheme.white,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Amman Khan',
                          style: AppTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'heyammanecom@gmail.com',
                          style: AppTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 24),
                // Menu Items
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      _buildMenuItem(
                        icon: Icons.credit_card_rounded,
                        title: 'My Plan',
                        onTap: () {
                          context.push('/credits');
                        },
                      ),
                      const SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.person_rounded,
                        title: 'Account Details',
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.settings_rounded,
                        title: 'Settings',
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.feedback_rounded,
                        title: 'Help Us Improve',
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.chat_rounded,
                        title: 'Join Discord Community',
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.email_rounded,
                        title: 'Contact Us',
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.privacy_tip_rounded,
                        title: 'Privacy Policy',
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.description_rounded,
                        title: 'Terms of Use',
                        onTap: () {},
                      ),
                      const SizedBox(height: 12),
                      _buildMenuItem(
                        icon: Icons.info_rounded,
                        title: 'About Us',
                        onTap: () {},
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Social Media Icons
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildSocialIcon(Icons.close, 'X'),
                      const SizedBox(width: 16),
                      _buildSocialIcon(Icons.facebook, 'Facebook'),
                      const SizedBox(width: 16),
                      _buildSocialIcon(Icons.play_circle_filled, 'YouTube'),
                      const SizedBox(width: 16),
                      _buildSocialIcon(Icons.camera_alt, 'Instagram'),
                      const SizedBox(width: 16),
                      _buildSocialIcon(Icons.business, 'LinkedIn'),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                // Log Out Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: GlassButton(
                    text: 'Log Out',
                    onPressed: () {
                      // Handle logout
                    },
                    isPrimary: true,
                    width: double.infinity,
                  ),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return GlassCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(12),
              gradient: LinearGradient(
                colors: [
                  AppTheme.primaryViolet.withOpacity(0.2),
                  AppTheme.primaryPurple.withOpacity(0.2),
                ],
              ),
            ),
            child: Icon(
              icon,
              color: AppTheme.primaryViolet,
              size: 20,
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Text(
              title,
              style: AppTheme.bodyLarge,
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AppTheme.black.withOpacity(0.3),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialIcon(IconData icon, String platform) {
    return GestureDetector(
      onTap: () {
        // Handle social media link
      },
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: AppTheme.white.withOpacity(0.3),
            width: 1.5,
          ),
          gradient: LinearGradient(
            colors: [
              AppTheme.white.withOpacity(0.25),
              AppTheme.white.withOpacity(0.15),
            ],
          ),
        ),
        child: Icon(
          icon,
          color: AppTheme.black.withOpacity(0.6),
          size: 20,
        ),
      ),
    );
  }
}

