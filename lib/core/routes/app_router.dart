import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/database/api/token_store.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/core/services/session_events.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:oktop_app/features/auth/presentation/views/login_view.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/captures_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/review_cubit.dart';
import 'package:oktop_app/features/capture/presentation/views/capture_guide_view.dart';
import 'package:oktop_app/features/capture/presentation/views/capture_view.dart';
import 'package:oktop_app/features/capture/presentation/views/captures_view.dart';
import 'package:oktop_app/features/capture/presentation/views/review_view.dart';
import 'package:oktop_app/features/currencies/presentation/cubit/currencies_cubit.dart';
import 'package:oktop_app/features/currencies/presentation/views/currencies_view.dart';
import 'package:oktop_app/features/customers/presentation/cubit/add_customer_cubit.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/customers/presentation/views/add_customer_view.dart';
import 'package:oktop_app/features/customers/presentation/views/customer_view.dart';
import 'package:oktop_app/features/customers/presentation/views/customers_view.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/entries/presentation/cubit/channels_cubit.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entries_list_cubit.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_details_cubit.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_form_cubit.dart';
import 'package:oktop_app/features/entries/presentation/views/channels_view.dart';
import 'package:oktop_app/features/entries/presentation/views/entry_details_view.dart';
import 'package:oktop_app/features/entries/presentation/views/entry_form_view.dart';
import 'package:oktop_app/features/entries/presentation/views/ledger_view.dart';
import 'package:oktop_app/features/home/presentation/views/home_shell.dart';
import 'package:oktop_app/features/ledger_setup/presentation/cubit/ledger_setup_cubit.dart';
import 'package:oktop_app/features/reminders/presentation/cubit/reminders_cubit.dart';
import 'package:oktop_app/features/reminders/presentation/views/reminders_view.dart';
import 'package:oktop_app/features/ledger_setup/presentation/views/ledger_setup_view.dart';

/// Makes the router look at the session again when it ends (the server refused the refresh token).
class _SessionRefresh extends ChangeNotifier {
  _SessionRefresh(Stream<void> expired) {
    expired.listen((_) => notifyListeners());
  }
}

final GoRouter router = GoRouter(
  refreshListenable: _SessionRefresh(getIt<SessionEvents>().expired),
  // No session: only the login screen. A session: never the login screen.
  redirect: (context, state) async {
    final signedIn = await getIt<TokenStore>().refreshToken != null;
    final atLogin = state.matchedLocation == '/login';
    if (!signedIn && !atLogin) return '/login';
    if (signedIn && atLogin) return '/';
    return null;
  },
  routes: [
    GoRoute(
      path: "/",
      builder: (context, state) => const HomeShell(),
    ),
    GoRoute(
      path: "/login",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<LoginCubit>(),
        child: const LoginView(),
      ),
    ),
    GoRoute(
      path: "/ledger-setup",
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => getIt<LedgerSetupCubit>()),
          BlocProvider(create: (context) => getIt<CurrenciesCubit>()),
        ],
        child: const LedgerSetupView(),
      ),
    ),
    GoRoute(
      path: "/capture",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<CaptureCubit>(),
        child: const CaptureView(),
      ),
    ),
    GoRoute(
      path: "/captures",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<CapturesCubit>(),
        child: const CapturesView(),
      ),
    ),
    GoRoute(
      path: "/captures/:id/review",
      builder: (context, state) => BlocProvider(
        create: (context) =>
            getIt<ReviewCubit>()..load(state.pathParameters['id']!),
        child: const ReviewView(),
      ),
    ),
    GoRoute(
      path: "/currencies",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<CurrenciesCubit>(),
        child: const CurrenciesView(),
      ),
    ),
    GoRoute(
      path: "/capture-guide",
      builder: (context, state) => const CaptureGuideView(),
    ),
    GoRoute(
      path: "/records",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<EntriesListCubit>(),
        child: const LedgerView(),
      ),
    ),
    GoRoute(
      path: "/entries/new",
      builder: (context, state) => BlocProvider(
        // `?kind=repayment` opens the repayment form of a debts ledger
        // from a customer's screen: `contact` (id, name, phone) and, for a full repayment, `amount`
        create: (context) {
          final q = state.uri.queryParameters;
          return getIt<EntryFormCubit>()
            ..startNew(
              kind: q['kind'] ?? 'payment',
              contact: q['contact'] == null
                  ? null
                  : KnownContact(
                      id: q['contact']!,
                      name: q['name'] ?? '',
                      phone: q['phone']),
              amount: int.tryParse(q['amount'] ?? ''),
              currency: q['currency'],
            );
        },
        child: const EntryFormView(),
      ),
    ),
    GoRoute(
      path: "/entries/:id",
      builder: (context, state) => BlocProvider(
        create: (context) =>
            getIt<EntryDetailsCubit>()..load(state.pathParameters['id']!),
        child: const EntryDetailsView(),
      ),
    ),
    GoRoute(
      path: "/entries/:id/edit",
      builder: (context, state) => BlocProvider(
        create: (context) =>
            getIt<EntryFormCubit>()..startEdit(state.extra as EntryRecord),
        child: const EntryFormView(),
      ),
    ),
    GoRoute(
      path: "/channels",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<ChannelsCubit>(),
        child: const ChannelsView(),
      ),
    ),
    GoRoute(
      path: "/reminders",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<RemindersCubit>(),
        child: const RemindersView(),
      ),
    ),
    GoRoute(
      path: "/customers/new",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<AddCustomerCubit>(),
        child: const AddCustomerView(),
      ),
    ),
    GoRoute(
      path: "/customers",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<CustomersListCubit>(),
        child: const CustomersView(),
      ),
    ),
    GoRoute(
      path: "/customers/:id",
      builder: (context, state) => BlocProvider(
        create: (context) =>
            getIt<CustomerCubit>()..load(state.pathParameters['id']!),
        child: const CustomerView(),
      ),
    ),
  ],
);
