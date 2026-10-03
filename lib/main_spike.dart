// THROWAWAY (task 1.1): a screen to try the camera packages on a real phone.
// Run with:  flutter run -t lib/main_spike.dart
// It does not touch the app (no Firebase, no routes). Delete `lib/spike/` and this file after the decision.
import 'package:flutter/material.dart';
import 'package:oktop_app/spike/camera_spike_view.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3B5BDB), // the indigo direction
        useMaterial3: true,
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: const CameraSpikeView(),
    ),
  );
}
