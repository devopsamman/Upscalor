import 'package:flutter/material.dart';
import '../themes/app_theme.dart';
import '../services/upscale_service.dart';

class QuotaDisplay extends StatefulWidget {
  const QuotaDisplay({super.key});

  @override
  State<QuotaDisplay> createState() => _QuotaDisplayState();
}

class _QuotaDisplayState extends State<QuotaDisplay> {
  Map<String, dynamic>? _accountInfo;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadAccountInfo();
  }

  Future<void> _loadAccountInfo() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final info = await UpscaleService.getAccountInfo();
      setState(() {
        _accountInfo = info;
        _isLoading = false;
      });
    } catch (e) {
      print("Failed to load account info: $e");
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation<Color>(
                  AppTheme.primaryViolet,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              'Loading quota...',
              style: AppTheme.bodyMedium.copyWith(
                fontSize: 12,
                color: AppTheme.black.withOpacity(0.6),
              ),
            ),
          ],
        ),
      );
    }

    if (_accountInfo == null) {
      return const SizedBox.shrink();
    }

    // Parse quota info
    final quota = _accountInfo!['quota'];
    final balance = _accountInfo!['balance'];
    
    double? used = 0;
    double? total = 0;

    if (quota != null) {
      if (quota is String) {
        // Format: "0.3 / 0.3"
        final parts = quota.split(' / ');
        if (parts.length == 2) {
          used = double.tryParse(parts[0]);
          total = double.tryParse(parts[1]);
        }
      } else if (quota is Map) {
        used = (quota['used'] as num?)?.toDouble() ?? 0;
        total = (quota['total'] as num?)?.toDouble() ?? 0;
      }
    }
    
    final remaining = total != null && used != null ? total - used : 0;
    final hasQuota = remaining > 0 || (balance is num && balance > 0);

    return GestureDetector(
      onTap: _loadAccountInfo,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: hasQuota
                ? [
                    AppTheme.primaryViolet.withOpacity(0.1),
                    AppTheme.primaryPurple.withOpacity(0.1),
                  ]
                : [
                    Colors.orange.withOpacity(0.1),
                    Colors.red.withOpacity(0.1),
                  ],
          ),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: hasQuota
                ? AppTheme.primaryViolet.withOpacity(0.3)
                : Colors.orange.withOpacity(0.5),
            width: 1.5,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    Icon(
                      hasQuota ? Icons.check_circle : Icons.warning_amber_rounded,
                      color: hasQuota ? AppTheme.primaryViolet : Colors.orange,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Text(
                      hasQuota ? 'Quota Available' : 'Quota Exhausted',
                      style: AppTheme.bodyLarge.copyWith(
                        fontWeight: FontWeight.w600,
                        color: hasQuota ? AppTheme.primaryViolet : Colors.orange,
                      ),
                    ),
                  ],
                ),
                Text(
                  'Tap to refresh',
                  style: AppTheme.bodyMedium.copyWith(
                    fontSize: 10,
                    color: AppTheme.black.withOpacity(0.4),
                  ),
                ),
              ],
            ),
            if (quota != null) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Free Quota:',
                    style: AppTheme.bodyMedium.copyWith(
                      fontSize: 13,
                      color: AppTheme.black.withOpacity(0.7),
                    ),
                  ),
                  Text(
                    '${remaining.toStringAsFixed(1)} / ${total?.toStringAsFixed(1) ?? '0'}',
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: hasQuota ? AppTheme.primaryViolet : Colors.orange,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Progress bar
              ClipRRect(
                borderRadius: BorderRadius.circular(4),
                child: LinearProgressIndicator(
                  value: total != null && total > 0 ? used! / total : 1.0,
                  backgroundColor: AppTheme.black.withOpacity(0.1),
                  valueColor: AlwaysStoppedAnimation<Color>(
                    hasQuota ? AppTheme.primaryViolet : Colors.orange,
                  ),
                  minHeight: 6,
                ),
              ),
            ],
            if (balance is num && balance > 0) ...[
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Balance:',
                    style: AppTheme.bodyMedium.copyWith(
                      fontSize: 13,
                      color: AppTheme.black.withOpacity(0.7),
                    ),
                  ),
                  Text(
                    '$balance Credits',
                    style: AppTheme.bodyLarge.copyWith(
                      fontWeight: FontWeight.bold,
                      color: AppTheme.primaryViolet,
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}

