import 'package:flutter/material.dart';
import '../themes/app_theme.dart';

class GlassButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final bool isPrimary;
  final double? width;
  final EdgeInsetsGeometry? padding;

  const GlassButton({
    super.key,
    required this.text,
    this.onPressed,
    this.isPrimary = false,
    this.width,
    this.padding,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(25),
        gradient: isPrimary ? AppTheme.primaryGradient : null,
        border: isPrimary
            ? null
            : Border.all(
                color: AppTheme.white.withOpacity(0.3),
                width: 1.5,
              ),
        boxShadow: isPrimary ? AppTheme.buttonShadow : null,
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(25),
          child: Container(
            padding: padding ?? const EdgeInsets.symmetric(
              horizontal: 24,
              vertical: 14,
            ),
            child: Center(
              child: Text(
                text,
                style: AppTheme.labelLarge,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

