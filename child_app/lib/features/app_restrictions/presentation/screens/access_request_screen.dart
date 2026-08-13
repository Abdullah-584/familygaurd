import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/services/supabase_service.dart';
import '../../../../../core/storage/encrypted_preferences.dart';

class ChildAccessRequestScreen extends StatefulWidget {
  final String? appName;
  const ChildAccessRequestScreen({super.key, this.appName});

  @override
  State<ChildAccessRequestScreen> createState() => _ChildAccessRequestScreenState();
}

class _ChildAccessRequestScreenState extends State<ChildAccessRequestScreen> {
  final _reasonController = TextEditingController();
  int _selectedMinutes = 15;
  bool _isSending = false;

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  Future<void> _sendRequest() async {
    setState(() => _isSending = true);
    try {
      final prefs = EncryptedPreferences.instance;
      final deviceId = await prefs.deviceId;
      if (deviceId != null) {
        await SupabaseService().client.from('access_requests').insert({
          'device_id': deviceId,
          'package_name': widget.appName ?? 'unknown',
          'reason': _reasonController.text.trim(),
          'requested_minutes': _selectedMinutes,
          'status': 'pending',
        });
      }
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Access request sent to parent')),
        );
        context.go('/status');
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Failed to send request: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Request Access')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Container(
              width: 80, height: 80,
              decoration: BoxDecoration(
                color: AppColors.warning.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: const Icon(Icons.send_rounded, size: 40, color: AppColors.warning),
            ),
            const SizedBox(height: 24),
            Text('Request More Time', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text('Send a request to your parent for additional access time',
                textAlign: TextAlign.center, style: TextStyle(color: AppColors.textSecondary)),
            const SizedBox(height: 32),
            if (widget.appName != null)
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.backgroundLight,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.apps_rounded, color: AppColors.primary),
                    const SizedBox(width: 8),
                    Text(widget.appName!, style: const TextStyle(fontWeight: FontWeight.w500)),
                  ],
                ),
              ),
            const SizedBox(height: 24),
            Text('Request Duration', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              children: [15, 30, 45, 60].map((minutes) {
                final selected = _selectedMinutes == minutes;
                return ChoiceChip(
                  label: Text('${minutes}min'),
                  selected: selected,
                  onSelected: (_) => setState(() => _selectedMinutes = minutes),
                );
              }).toList(),
            ),
            const SizedBox(height: 24),
            TextField(
              controller: _reasonController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Reason (optional)',
                hintText: 'Tell your parent why you need more time...',
                alignLabelWithHint: true,
              ),
            ),
            const SizedBox(height: 32),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _isSending ? null : _sendRequest,
                child: _isSending
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Text('Send Request'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
