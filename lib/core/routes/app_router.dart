import 'package:oktop_app/features/customers/presentation/cubit/deleted_cubit.dart';
import 'package:oktop_app/features/customers/presentation/views/deleted_view.dart';
import 'package:oktop_app/features/reports/presentation/views/reports_view.dart';
import 'package:oktop_app/features/reports/presentation/cubit/reports_cubit.dart';
import 'package:oktop_app/features/home/presentation/views/home_view.dart';
import 'package:oktop_app/features/home/presentation/cubit/cash_book_cubit.dart';
import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:oktop_app/core/database/api/token_store.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/core/services/session_events.dart';
import 'package:oktop_app/features/auth/domain/repositories/auth_repository.dart';
import 'package:oktop_app/features/auth/presentation/cubit/change_password_cubit.dart';
import 'package:oktop_app/features/auth/presentation/cubit/login_cubit.dart';
import 'package:oktop_app/features/auth/presentation/views/change_password_view.dart';
import 'package:oktop_app/features/auth/presentation/views/login_view.dart';
import 'package:oktop_app/features/capture/presentation/cubit/capture_cubit.dart';
import 'package:oktop_app/features/capture/presentation/cubit/review_cubit.dart';
import 'package:oktop_app/features/capture/presentation/views/capture_view.dart';
import 'package:oktop_app/features/capture/presentation/views/review_view.dart';
import 'package:oktop_app/features/currencies/presentation/cubit/currencies_cubit.dart';
import 'package:oktop_app/features/currencies/presentation/views/currencies_view.dart';
import 'package:oktop_app/features/backup/presentation/cubit/backup_cubit.dart';
import 'package:oktop_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:oktop_app/features/notifications/presentation/views/notifications_view.dart';
import 'package:oktop_app/features/backup/presentation/views/backup_view.dart';
import 'package:oktop_app/features/customers/presentation/cubit/add_customer_cubit.dart';
import 'package:oktop_app/features/customers/presentation/cubit/customers_cubits.dart';
import 'package:oktop_app/features/customers/presentation/cubit/statement_cubit.dart';
import 'package:oktop_app/features/customers/presentation/views/statement_view.dart';
import 'package:oktop_app/features/customers/presentation/views/add_customer_view.dart';
import 'package:oktop_app/features/customers/presentation/views/customer_view.dart';
import 'package:oktop_app/features/customers/presentation/views/customers_view.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/logic/contact_matcher.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entries_list_cubit.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_details_cubit.dart';
import 'package:oktop_app/features/entries/presentation/cubit/entry_form_cubit.dart';
import 'package:oktop_app/features/entries/presentation/views/entry_details_view.dart';
import 'package:oktop_app/features/entries/presentation/views/entry_form_view.dart';
import 'package:oktop_app/features/entries/presentation/views/quick_entry_view.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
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
    if (!signedIn) return null;
    // a password the operator made must be changed before anything else opens
    final mustChange = await getIt<AuthRepository>().mustChangePassword();
    final atChange = state.matchedLocation == '/change-password';
    if (mustChange && !atChange) return '/change-password';
    if (!mustChange && (atLogin || atChange)) return '/';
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
      path: "/change-password",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<ChangePasswordCubit>(),
        child: const ChangePasswordView(),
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
    // the extended notebook (Z210) keeps the cash book and the reports in «المزيد» when its menu does not show them
    GoRoute(
      path: "/cashBook",
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => getIt<CashBookCubit>()..load()),
          BlocProvider(create: (context) => getIt<BusinessInfoCubit>()..load()),
        ],
        child: const HomeView(),
      ),
    ),
    GoRoute(
      path: "/reportsPage",
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => getIt<ReportsCubit>()),
          BlocProvider(create: (context) => getIt<BusinessInfoCubit>()..load()),
        ],
        child: const ReportsView(),
      ),
    ),
    GoRoute(
      path: "/deleted",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<DeletedCubit>(),
        child: const DeletedView(),
      ),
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
        // the amount keypad with a calculator; `trader=1` words it for a trader, `balances` (`ILS:6000,USD:1000`) shows
        // what the balance in the picked currency becomes
        child: QuickEntryView(
          trader: state.uri.queryParameters['trader'] == '1',
          balances: state.uri.queryParameters.containsKey('contact')
              ? QuickEntryView.parseBalances(
                  state.uri.queryParameters['balances'])
              : null,
          monthTaken:
              int.tryParse(state.uri.queryParameters['monthTaken'] ?? '') ?? 0,
          monthLimit:
              int.tryParse(state.uri.queryParameters['monthLimit'] ?? '') ?? 0,
        ),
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
      path: "/reminders",
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => getIt<RemindersCubit>()),
          // the business's name goes in the WhatsApp reminder
          BlocProvider(create: (context) => getIt<BusinessInfoCubit>()..load()),
        ],
        child: const RemindersView(),
      ),
    ),
    GoRoute(
      path: "/notifications",
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => getIt<NotificationsCubit>()),
          // the support number, to renew
          BlocProvider(create: (context) => getIt<BusinessInfoCubit>()..load()),
        ],
        child: const NotificationsView(),
      ),
    ),
    GoRoute(
      path: "/backup",
      builder: (context, state) => BlocProvider(
        create: (context) => getIt<BackupCubit>(),
        child: const BackupView(),
      ),
    ),
    GoRoute(
      path: "/customers/new",
      builder: (context, state) => BlocProvider(
        // `?kind=trader` comes from the traders tab: the question starts on «تاجر»
        create: (context) {
          final cubit = getIt<AddCustomerCubit>();
          final kind = state.uri.queryParameters['kind'];
          if (kind == 'customer' || kind == 'trader') cubit.setKind(kind!);
          return cubit;
        },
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
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(
              create: (context) =>
                  getIt<CustomerCubit>()..load(state.pathParameters['id']!)),
          // the business's name goes in the WhatsApp reminder
          BlocProvider(create: (context) => getIt<BusinessInfoCubit>()..load()),
        ],
        child: const CustomerView(),
      ),
    ),
    GoRoute(
      path: "/customers/:id/statement",
      // the person comes with the push; without it there is nothing to show
      redirect: (context, state) =>
          state.extra is StatementArgs ? null : '/customers',
      builder: (context, state) => MultiBlocProvider(
        providers: [
          BlocProvider(create: (context) => getIt<StatementCubit>()),
          BlocProvider(create: (context) => getIt<BusinessInfoCubit>()..load()),
        ],
        child: StatementView(args: state.extra! as StatementArgs),
      ),
    ),
  ],
);
