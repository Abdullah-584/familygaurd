import 'package:flutter/material.dart';
import 'package:device_info_plus/device_info_plus.dart';

class DeviceInfoScreen extends StatefulWidget {
  const DeviceInfoScreen({super.key});

  @override
  State<DeviceInfoScreen> createState() => _DeviceInfoScreenState();
}

class _DeviceInfoScreenState extends State<DeviceInfoScreen> {
  Map<String, dynamic>? _deviceInfo;

  @override
  void initState() {
    super.initState();
    _loadInfo();
  }

  Future<void> _loadInfo() async {
    final deviceInfo = DeviceInfoPlugin();
    final androidInfo = await deviceInfo.androidInfo;
    setState(() {
      _deviceInfo = {
        'Model': androidInfo.model,
        'Brand': androidInfo.brand,
        'Manufacturer': androidInfo.manufacturer,
        'Android Version': androidInfo.version.release,
        'SDK': androidInfo.version.sdkInt.toString(),
        'Device': androidInfo.device,
      };
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Device Info')),
      body: _deviceInfo == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: _deviceInfo!.entries.map((entry) {
                return Card(
                  child: ListTile(
                    title: Text(entry.value.toString()),
                    subtitle: Text(entry.key),
                  ),
                );
              }).toList(),
            ),
    );
  }
}
