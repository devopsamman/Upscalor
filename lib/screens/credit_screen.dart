import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../themes/app_theme.dart';
import '../widgets/glass_button.dart';
import '../widgets/glass_card.dart';

class CreditScreen extends StatefulWidget {
  const CreditScreen({super.key});

  @override
  State<CreditScreen> createState() => _CreditScreenState();
}

class _CreditScreenState extends State<CreditScreen> {
  int _selectedPlan = 0; // 0 = Pay As You Go, 1 = Weekly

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
                        'Choose Your Plan',
                        style: AppTheme.titleLarge,
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              // Plan Cards
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    children: [
                      // Pay As You Go
                      _buildPlanCard(
                        title: 'Pay As You Go',
                        icon: Icons.account_balance_wallet_rounded,
                        price: '₹99',
                        priceLabel: 'Per Image',
                        features: [
                          'Flexible pricing',
                          'No commitment',
                          'Use credits anytime',
                        ],
                        index: 0,
                      ),
                      const SizedBox(height: 16),
                      // Weekly Subscription
                      _buildPlanCard(
                        title: 'Weekly Subscription',
                        icon: Icons.calendar_today_rounded,
                        price: '₹599',
                        priceLabel: 'Per Week',
                        features: [
                          'Unlimited images',
                          'Best value',
                          'Cancel anytime',
                        ],
                        index: 1,
                      ),
                    ],
                  ),
                ),
              ),
              // Continue Button
              Padding(
                padding: const EdgeInsets.all(16),
                child: GlassButton(
                  text: 'Continue',
                  onPressed: () {
                    // Handle purchase
                    context.pop();
                  },
                  isPrimary: true,
                  width: double.infinity,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlanCard({
    required String title,
    required IconData icon,
    required String price,
    required String priceLabel,
    required List<String> features,
    required int index,
  }) {
    final isSelected = _selectedPlan == index;
    return GestureDetector(
      onTap: () {
        setState(() {
          _selectedPlan = index;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        child: GlassCard(
          borderRadius: 25,
          borderColor: isSelected
              ? AppTheme.primaryViolet
              : AppTheme.white.withOpacity(0.3),
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 50,
                    height: 50,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(15),
                      gradient: AppTheme.primaryGradient,
                      boxShadow: AppTheme.cardShadow,
                    ),
                    child: Icon(
                      icon,
                      color: AppTheme.white,
                      size: 28,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          priceLabel,
                          style: AppTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ),
                  // Selection Indicator
                  Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: isSelected
                            ? AppTheme.primaryViolet
                            : AppTheme.black.withOpacity(0.3),
                        width: 2,
                      ),
                      gradient: isSelected ? AppTheme.primaryGradient : null,
                    ),
                    child: isSelected
                        ? const Icon(
                            Icons.check,
                            size: 16,
                            color: AppTheme.white,
                          )
                        : null,
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Price
              Row(
                children: [
                  Text(
                    price,
                    style: AppTheme.headlineMedium.copyWith(
                      fontSize: 32,
                      color: AppTheme.primaryViolet,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Padding(
                    padding: const EdgeInsets.only(top: 8),
                    child: Text(
                      '₹',
                      style: AppTheme.bodyMedium.copyWith(
                        fontSize: 18,
                        color: AppTheme.black.withOpacity(0.5),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              // Features
              ...features.map((feature) => Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        const Icon(
                          Icons.check_circle_rounded,
                          color: AppTheme.primaryViolet,
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          feature,
                          style: AppTheme.bodyLarge,
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

