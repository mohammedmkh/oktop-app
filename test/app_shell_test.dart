import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/core/utils/app_colors.dart';
import 'package:oktop_app/core/utils/app_theme.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_form.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';
import 'package:oktop_app/features/home/domain/repositories/cash_repository.dart';
import 'package:oktop_app/features/home/domain/usecases/watch_cash_usecase.dart';
import 'package:oktop_app/features/home/presentation/cubit/cash_book_cubit.dart';
import 'package:oktop_app/core/services/service_locator.dart';
import 'package:oktop_app/features/notifications/domain/entities/app_notice.dart';
import 'package:oktop_app/features/notifications/domain/repositories/notifications_repository.dart';
import 'package:oktop_app/features/notifications/domain/usecases/notifications_usecases.dart';
import 'package:oktop_app/features/notifications/presentation/cubit/notifications_cubit.dart';
import 'package:oktop_app/features/settings/domain/repositories/settings_repository.dart';
import 'package:oktop_app/features/settings/domain/usecases/get_business_info_usecase.dart';
import 'package:oktop_app/features/settings/presentation/cubit/business_info_cubit.dart';
import 'package:oktop_app/features/home/presentation/views/home_view.dart';
import 'package:oktop_app/features/sync/domain/logic/subscription_access.dart';
import 'package:oktop_app/features/sync/domain/repositories/sync_repository.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_info_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/sync_now_usecase.dart';
import 'package:oktop_app/features/sync/domain/usecases/watch_sync_progress_usecase.dart';
import 'package:oktop_app/features/sync/presentation/cubit/sync_cubit.dart';
import 'package:oktop_app/l10n/app_localizations.dart';

class FakeSyncRepository extends SyncRepository {
  Either<Failure, void> result = const Right(null);
  int pending = 0;
  DateTime? last = DateTime(2026, 10, 3);

  @override
  Future<Either<Failure, void>> sync() async => result;
  @override
  Stream<bool> watchCaptureEnabled() => Stream.value(true);

  @override
  Stream<SyncProgress?> watchProgress() => const Stream.empty();
  @override
  Stream<int> watchPending() => const Stream.empty();
  @override
  Stream<SubscriptionAccess> watchAccess() => const Stream.empty();
  @override
  Future<int> pendingCount() async => pending;
  @override
  Future<List<RejectedFact>> rejectedFacts() async => [];
  @override
  Future<DateTime?> lastSyncAt() async => last;
}

class FakeEntries implements EntriesRepository {
  @override
  Future<EntryFormContext> formContext() async => const EntryFormContext(
      debts: false,
      showTime: false,
      columns: [],
      channels: [],
      currencies: [],
      currency: 'ILS');

  @override
  Stream<List<EntryItem>> watchEntries(EntryQuery query) =>
      Stream.value(const []);

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCash extends CashRepository {
  @override
  Stream<List<CashFigure>> watchCash() => Stream.value(const [
        CashFigure(
            currency: 'ILS',
            exponent: 2,
            balance: 49500,
            income: 52500,
            expense: 3000),
      ]);
}

class FakeSettings extends SettingsRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class FakeCustomers extends Fake implements CustomersRepository {
  @override
  Stream<List<CustomerItem>> watchCustomers(
          {String search = '', bool onlyOwing = false, String? kind}) =>
      Stream.value(const []);
}

class FakeNotices extends NotificationsRepository {
  @override
  Stream<List<AppNotice>> watch() => Stream.value(const []);
  @override
  Future<void> markRead([String? id]) async {}
  @override
  Future<void> clear() async {}
}

class FakeConnectivity extends Fake implements Connectivity {
  final changes = StreamController<List<ConnectivityResult>>.broadcast();
  @override
  Stream<List<ConnectivityResult>> get onConnectivityChanged => changes.stream;
}

SyncCubit syncCubit(FakeSyncRepository repo,
        [FakeConnectivity? connectivity]) =>
    SyncCubit(
      syncNowUseCase: SyncNowUseCase(repository: repo),
      syncInfoUseCase: SyncInfoUseCase(repository: repo),
      watchSyncProgressUseCase: WatchSyncProgressUseCase(repository: repo),
      connectivity: connectivity ?? FakeConnectivity(),
    );

Widget app(SyncCubit sync) => MaterialApp(
      theme: AppTheme.light(),
      locale: const Locale('ar'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: MultiBlocProvider(
        providers: [
          BlocProvider.value(value: sync),
          BlocProvider(
            create: (_) => CashBookCubit(
              watchCashUseCase: WatchCashUseCase(repository: FakeCash()),
              watchEntriesUseCase:
                  WatchEntriesUseCase(repository: FakeEntries()),
              watchCustomersUseCase:
                  WatchCustomersUseCase(repository: FakeCustomers()),
              watchCaptureEnabledUseCase:
                  WatchCaptureEnabledUseCase(repository: FakeSyncRepository()),
            )..load(),
          ),
          BlocProvider(
            create: (_) => BusinessInfoCubit(
                getBusinessInfoUseCase:
                    GetBusinessInfoUseCase(repository: FakeSettings()),
                saveMonthlyDebtLimitUseCase:
                    SaveMonthlyDebtLimitUseCase(repository: FakeSettings()),
                saveHiddenCurrenciesUseCase:
                    SaveHiddenCurrenciesUseCase(repository: FakeSettings())),
          ),
        ],
        child: const HomeView(),
      ),
    );

void main() {
  // the bell of the home header
  setUpAll(() => getIt.registerFactory(() => NotificationsCubit(
      watchNoticesUseCase: WatchNoticesUseCase(repository: FakeNotices()),
      markNoticesReadUseCase:
          MarkNoticesReadUseCase(repository: FakeNotices()),
      clearNoticesUseCase: ClearNoticesUseCase(repository: FakeNotices()))));

  testWidgets('home speaks Arabic, right to left, and shows the sync status',
      (tester) async {
    final repo = FakeSyncRepository();
    final sync = syncCubit(repo);
    await sync.sync();
    await tester.pumpWidget(app(sync));
    await tester.pumpAndSettle();
    // reading and the pages live in the Paper AI tab, the records in the settings: not on the cash home
    expect(find.text('قراءة صفحة'), findsNothing);
    expect(find.textContaining('495.00'), findsOneWidget); // the cash balance
    expect(find.text('محدّث'), findsOneWidget);
    final direction = Directionality.of(tester.element(find.byType(Scaffold)));
    expect(direction, TextDirection.rtl);
  });

  testWidgets('facts waiting to be sent show the orange status',
      (tester) async {
    final repo = FakeSyncRepository()..pending = 3;
    final sync = syncCubit(repo);
    await sync.sync();
    await tester.pumpWidget(app(sync));
    await tester.pumpAndSettle();
    expect(find.text('3 بانتظار الرفع'), findsOneWidget);
  });

  test(
      'sync status: green, offline, failed, revoked (and a revoked phone stops syncing)',
      () async {
    final repo = FakeSyncRepository();
    final sync = syncCubit(repo);
    await sync.sync();
    expect(sync.state.isGreen, isTrue);

    repo.result = Left(Failure(code: 'NETWORK_ERROR'));
    await sync.sync();
    expect(sync.state.phase.name, 'offline');
    expect(sync.state.isGreen, isFalse);

    repo.result = Left(Failure(code: 'INTERNAL'));
    await sync.sync();
    expect(sync.state.phase.name, 'failed');

    repo.result = Left(Failure(code: 'DEVICE_REVOKED'));
    await sync.sync();
    expect(sync.state.phase.name, 'revoked');

    repo.result = const Right(null);
    await sync.sync();
    expect(sync.state.phase.name, 'revoked'); // no sync is tried any more
  });

  test(
      'a suspended business and an app that is too old stop syncing; signing in again clears it',
      () async {
    final repo = FakeSyncRepository()
      ..result = Left(Failure(code: 'TENANT_SUSPENDED'));
    final sync = syncCubit(repo);
    await sync.sync();
    expect(sync.state.phase.name, 'suspended');
    repo.result = const Right(null);
    await sync.sync();
    expect(sync.state.phase.name, 'suspended'); // not tried

    await sync.start(); // opened again
    expect(sync.state.isGreen, isTrue);
    sync.stop();

    repo.result = Left(Failure(code: 'CLIENT_UPGRADE_REQUIRED'));
    await sync.sync();
    expect(sync.state.phase.name, 'upgradeRequired');
  });

  test('too many requests: a failure now, one more try after the wait',
      () async {
    final repo = FakeSyncRepository()
      ..result = Left(Failure(code: 'RATE_LIMITED'));
    final sync = syncCubit(repo);
    await sync.sync();
    expect(sync.state.phase.name, 'failed');
    expect(sync.state.failureCode, 'RATE_LIMITED');
    repo.result = const Right(null);
    await sync.sync(); // the user taps; the timer is cancelled on stop
    expect(sync.state.isGreen, isTrue);
    sync.stop();
  });

  test('the connection coming back syncs again', () async {
    final repo = FakeSyncRepository()
      ..result = Left(Failure(code: 'NETWORK_ERROR'));
    final connectivity = FakeConnectivity();
    final sync = syncCubit(repo, connectivity);
    await sync.start();
    expect(sync.state.phase.name, 'offline');

    repo.result = const Right(null);
    connectivity.changes.add([ConnectivityResult.wifi]);
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(sync.state.isGreen, isTrue);
    sync.stop();
  });

  test('the whole color scheme follows one seed color', () {
    final theme = AppTheme.light();
    expect(theme.colorScheme.primary, isNot(AppColors.confirmed));
    expect(theme.textTheme.bodyMedium?.fontFamily, AppTheme.fontFamily);
  });

  test('the four status colors are all different', () {
    final colors = {
      AppColors.confirmed,
      AppColors.unconfirmed,
      AppColors.debt,
      AppColors.voided,
    };
    expect(colors.length, 4);
  });
}
