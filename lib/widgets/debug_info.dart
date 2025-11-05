import 'package:flutter/material.dart';

/// Widget to show API debug information (can be removed in production)
class DebugInfoWidget extends StatelessWidget {
  final Map<String, dynamic>? apiResponse;
  final String? error;
  
  const DebugInfoWidget({
    super.key,
    this.apiResponse,
    this.error,
  });

  @override
  Widget build(BuildContext context) {
    if (apiResponse == null && error == null) {
      return const SizedBox.shrink();
    }

    return Container(
      margin: const EdgeInsets.all(16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[900],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withOpacity(0.1)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          const Row(
            children: [
              Icon(Icons.bug_report, color: Colors.orange, size: 20),
              SizedBox(width: 8),
              Text(
                'API Debug Info (Real Response)',
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (error != null)
            Text(
              'Error: $error',
              style: TextStyle(color: Colors.red[300], fontSize: 11),
            ),
          if (apiResponse != null) ...[
            const SizedBox(height: 4),
            Text(
              'Response: ${apiResponse.toString()}',
              style: const TextStyle(color: Colors.white70, fontSize: 10),
              maxLines: 5,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ],
      ),
    );
  }
}

