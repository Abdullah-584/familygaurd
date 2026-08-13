import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class ScheduleDetailScreen extends ConsumerWidget {
  final String scheduleId;
  const ScheduleDetailScreen({super.key, required this.scheduleId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('Schedule Details')),
      body: const Center(child: Text('Schedule details - implement full view')),
    );
  }
}
