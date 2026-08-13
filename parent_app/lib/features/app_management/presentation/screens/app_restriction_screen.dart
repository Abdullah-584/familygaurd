import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/app_colors.dart';
import '../../data/repositories/app_management_repository.dart';
import '../../data/models/app_restriction_model.dart';

class AppRestrictionScreen extends ConsumerStatefulWidget {
  final String deviceId;
  final String packageName;

  const AppRestrictionScreen({super.key, required this.deviceId, required this.packageName});

  @override
  ConsumerState<AppRestrictionScreen> createState() => _AppRestrictionScreenState();
}

class _AppRestrictionScreenState extends ConsumerState<AppRestrictionScreen> {
  String _restrictionType = 'allow';
  bool _enabled = true;
  final _dailyLimitController = TextEditingController();
  bool _hasLimit = false;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadExisting();
  }

  Future<void> _loadExisting() async {
    final restriction = await ref.read(appManagementRepositoryProvider)
        .getAppRestriction(widget.deviceId, widget.packageName);
    if (restriction != null && mounted) {
      setState(() {
        _restrictionType = restriction.restrictionType;
        _enabled = restriction.enabled;
        if (restriction.dailyLimitMinutes != null) {
          _hasLimit = true;
          _dailyLimitController.text = restriction.dailyLimitMinutes.toString();
        }
      });
    }
  }

  @override
  void dispose() {
    _dailyLimitController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    setState(() => _isSaving = true);
    try {
      await ref.read(appManagementRepositoryProvider).setAppRestriction(
        AppRestriction(
          deviceId: widget.deviceId,
          packageName: widget.packageName,
          restrictionType: _restrictionType,
          enabled: _enabled,
          dailyLimitMinutes: _hasLimit ? int.tryParse(_dailyLimitController.text) : null,
        ),
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Restriction saved')),
        );
        context.pop();
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: $e')),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('App Restriction')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Restriction Type', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                  const SizedBox(height: 16),
                  _restrictionOption('allow', 'Allow App', 'App can be used freely', Icons.check_circle_outline),
                  _restrictionOption('block', 'Block App', 'App is completely blocked', Icons.block_outlined),
                  _restrictionOption('limit', 'Daily Limit', 'App allowed up to a time limit', Icons.timer_outlined),
                ],
              ),
            ),
          ),
          if (_restrictionType == 'limit') ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Usage Limit', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _dailyLimitController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Daily Limit (minutes)',
                        prefixIcon: Icon(Icons.timer_outlined),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          if (_restrictionType != 'allow') ...[
            const SizedBox(height: 16),
            Card(
              child: SwitchListTile(
                title: const Text('Enable Restriction'),
                subtitle: Text(_enabled ? 'Restriction is active' : 'Restriction is disabled'),
                value: _enabled,
                onChanged: (v) => setState(() => _enabled = v),
              ),
            ),
          ],
          const SizedBox(height: 24),
          FilledButton(
            onPressed: _isSaving ? null : _save,
            child: _isSaving
                ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                : const Text('Save Restriction'),
          ),
        ],
      ),
    );
  }

  Widget _restrictionOption(String type, String title, String subtitle, IconData icon) {
    final isSelected = _restrictionType == type;
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () => setState(() => _restrictionType = type),
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: isSelected ? AppColors.primary.withValues(alpha: 0.08) : null,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isSelected ? AppColors.primary : AppColors.textTertiary.withValues(alpha: 0.2),
              width: isSelected ? 2 : 1,
            ),
          ),
          child: Row(
            children: [
              Icon(icon, color: isSelected ? AppColors.primary : AppColors.textSecondary),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                    Text(subtitle, style: Theme.of(context).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary)),
                  ],
                ),
              ),
              if (isSelected)
                Icon(Icons.check_circle, color: AppColors.primary),
            ],
          ),
        ),
      ),
    );
  }
}
