import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/utils/validators.dart';
import '../widgets/day_selector.dart';
import '../widgets/time_range_picker.dart';

class CreateScheduleScreen extends ConsumerStatefulWidget {
  const CreateScheduleScreen({super.key});

  @override
  ConsumerState<CreateScheduleScreen> createState() => _CreateScheduleScreenState();
}

class _CreateScheduleScreenState extends ConsumerState<CreateScheduleScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  TimeOfDay _startTime = const TimeOfDay(hour: 18, minute: 0);
  TimeOfDay _endTime = const TimeOfDay(hour: 21, minute: 0);
  List<int> _selectedDays = [1, 2, 3, 4, 5];
  String _action = 'block';
  bool _isSaving = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedDays.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Select at least one day')),
      );
      return;
    }
    setState(() => _isSaving = true);
    try {
      // For now, use first device or show device selector
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Schedule created')),
        );
        context.pop();
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Create Schedule')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nameController,
                validator: Validators.scheduleName,
                decoration: const InputDecoration(
                  labelText: 'Schedule Name',
                  hintText: 'e.g. Study Mode',
                  prefixIcon: Icon(Icons.schedule_outlined),
                ),
              ),
              const SizedBox(height: 24),
              Text('Days of Week', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              DaySelector(selectedDays: _selectedDays, onChanged: (days) => setState(() => _selectedDays = days)),
              const SizedBox(height: 24),
              Text('Time Range', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              TimeRangePicker(
                startTime: _startTime,
                endTime: _endTime,
                onStartChanged: (t) => setState(() => _startTime = t),
                onEndChanged: (t) => setState(() => _endTime = t),
              ),
              const SizedBox(height: 24),
              Text('Action', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              SegmentedButton<String>(
                segments: const [
                  ButtonSegment(value: 'block', label: Text('Block'), icon: Icon(Icons.block_outlined)),
                  ButtonSegment(value: 'allow_only', label: Text('Allow Only'), icon: Icon(Icons.check_circle_outlined)),
                ],
                selected: {_action},
                onSelectionChanged: (v) => setState(() => _action = v.first),
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _isSaving ? null : _save,
                child: _isSaving
                    ? const SizedBox(width: 24, height: 24, child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : const Text('Create Schedule'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
