// TEMPORARY entry point (phase 1): the real capture flow on its own, without the rest of the app.
// Run with:  flutter run -t lib/main_capture.dart -d <device>
// Replaced by the app's own routes once the foundation (phase 2) is in.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/capture/presentation/capture_injection.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/views/capture_view.dart';

void main() {
  initCaptureDependencies();
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3B5BDB), // the indigo direction
        useMaterial3: true,
      ),
      builder: (context, child) =>
          Directionality(textDirection: TextDirection.rtl, child: child!),
      home: BlocProvider(
          create: (_) => getIt<CaptureCubit>(), child: const CaptureView()),
    ),
  );
}
