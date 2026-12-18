import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'services/mock_wheelchair_controller.dart';
import 'theme/sanad_theme.dart';

void main() {
  runApp(const SanadApp());
}

class SanadApp extends StatefulWidget {
  const SanadApp({
    super.key,
    this.startHeartbeat = true,
    this.enableRealSpeech = true,
    this.enableRealLocation = true,
  });

  final bool startHeartbeat;
  final bool enableRealSpeech;
  final bool enableRealLocation;

  @override
  State<SanadApp> createState() => _SanadAppState();
}

class _SanadAppState extends State<SanadApp> {
  late final MockWheelchairController _controller;

  @override
  void initState() {
    super.initState();
    _controller = MockWheelchairController(
      startHeartbeat: widget.startHeartbeat,
      enableRealSpeech: widget.enableRealSpeech,
      enableRealLocation: widget.enableRealLocation,
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SANAD — سَنَد',
      debugShowCheckedModeBanner: false,
      theme: buildSanadTheme(),
      home: HomeShell(controller: _controller),
    );
  }
}
