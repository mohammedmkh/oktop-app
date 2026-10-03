import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/views/capture_view.dart';
import 'package:oktop_app/features/home/presentation/views/home_view.dart';

final GoRouter router = GoRouter(
  routes: [
    GoRoute(
      path: "/",
      builder: (context, state) => const HomeView(),
    ),
    GoRoute(
      path: "/capture",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<CaptureCubit>(),
        child: const CaptureView(),
      ),
    ),
  ],
);
