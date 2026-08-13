import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';


class AppUsageDetailScreen extends ConsumerWidget {
  final String packageName;
  const AppUsageDetailScreen({super.key, required this.packageName});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text(packageName)),
      body: const Center(child: Text('App usage details')),
    );
  }
}
