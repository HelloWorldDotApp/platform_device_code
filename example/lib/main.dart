import 'package:flutter/material.dart';
import 'dart:async';

import 'package:flutter/services.dart';
import 'package:platform_device_code/platform_device_code.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  String _platformVersion = 'Unknown';
  String _deviceId = '—';
  final _platformDeviceCodePlugin = PlatformDeviceCode();

  @override
  void initState() {
    super.initState();
    initPlatformState();
  }

  Future<void> initPlatformState() async {
    String platformVersion;
    String deviceId = '—';
    try {
      platformVersion =
          await _platformDeviceCodePlugin.getPlatformVersion() ??
          'Unknown platform version';
    } on PlatformException {
      platformVersion = 'Failed to get platform version.';
    }
    try {
      deviceId = await _platformDeviceCodePlugin.getDeviceId() ?? '—';
    } on PlatformException {
      deviceId = 'Failed to get device ID.';
    }

    if (!mounted) return;
    setState(() {
      _platformVersion = platformVersion;
      _deviceId = deviceId;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      home: Scaffold(
        appBar: AppBar(title: const Text('Plugin example app')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('Running on: $_platformVersion'),
              const SizedBox(height: 16),
              Text('Device ID: $_deviceId'),
            ],
          ),
        ),
      ),
    );
  }
}
