import 'package:flutter/material.dart';
import '../../../../../core/theme/app_colors.dart';

class RestrictionOverlay extends StatelessWidget {
  final String appName;
  final String? message;
  final VoidCallback? onRequestAccess;

  const RestrictionOverlay({
    super.key,
    required this.appName,
    this.message,
    this.onRequestAccess,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black54,
      child: Center(
        child: Card(
          margin: const EdgeInsets.all(32),
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.block_rounded, size: 48, color: AppColors.error),
                const SizedBox(height: 16),
                Text('App Restricted', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Text('"$appName" is currently restricted.', textAlign: TextAlign.center),
                if (message != null) ...[
                  const SizedBox(height: 4),
                  Text(message!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary, fontSize: 13)),
                ],
                const SizedBox(height: 24),
                if (onRequestAccess != null)
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      icon: const Icon(Icons.send_rounded),
                      label: const Text('Request Access'),
                      onPressed: onRequestAccess,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
