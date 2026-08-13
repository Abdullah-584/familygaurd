import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors.dart';

class BlockedAppScreen extends StatelessWidget {
  final String appName;
  final String? restrictionReason;
  final String? remainingTime;

  const BlockedAppScreen({
    super.key,
    required this.appName,
    this.restrictionReason,
    this.remainingTime,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 100, height: 100,
                decoration: BoxDecoration(
                  color: AppColors.error.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const Icon(Icons.block_rounded, size: 50, color: AppColors.error),
              ),
              const SizedBox(height: 24),
              Text(
                'App Restricted',
                style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 12),
              Text(
                '"$appName" is currently restricted by your parent.',
                textAlign: TextAlign.center,
                style: TextStyle(color: AppColors.textSecondary, fontSize: 16, height: 1.5),
              ),
              if (restrictionReason != null) ...[
                const SizedBox(height: 12),
                Text(restrictionReason!, textAlign: TextAlign.center, style: const TextStyle(color: AppColors.textSecondary)),
              ],
              if (remainingTime != null) ...[
                const SizedBox(height: 24),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Remaining: $remainingTime', style: const TextStyle(color: AppColors.warning, fontWeight: FontWeight.w500)),
                ),
              ],
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  icon: const Icon(Icons.send_rounded),
                  label: const Text('Request Access'),
                  onPressed: () => context.push('/access-request', extra: appName),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/status'),
                child: const Text('Back to Status'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
