import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/features/customers/domain/entities/customer_item.dart';
import 'package:oktop_app/features/customers/domain/repositories/customers_repository.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/entries/domain/entities/entry_item.dart';
import 'package:oktop_app/features/entries/domain/repositories/entries_repository.dart';
import 'package:oktop_app/features/entries/domain/usecases/entries_usecases.dart';
import 'package:oktop_app/features/home/domain/entities/cash_figure.dart';
import 'package:oktop_app/features/home/domain/repositories/cash_repository.dart';
import 'package:oktop_app/features/home/domain/usecases/watch_cash_usecase.dart';
import 'package:oktop_app/features/reports/presentation/cubit/reports_cubit.dart';

EntryItem _e(String day, String kind, int amount, String contact) => EntryItem(
      id: '$day$kind$contact',
      contactId: contact,
      businessDate: day,
      name: '',
      phone: '',
      amount: amount,
      currency: 'ILS',
      exponent: 2,
      status: 'confirmed',
      entryKind: kind,
      isDuplicateSuspected: false,
    );

class _Entries extends EntriesRepository {
  @override
  Stream<List<EntryItem>> watchEntries(EntryQuery q) => Stream.value([
        _e('2026-12-05', 'debt', 3000, 'c1'),
        _e('2026-12-06', 'repayment', 1000, 'c1'),
        _e('2026-11-05', 'debt', 2000, 'c1'), // the month before, same days
        _e('2026-12-07', 'debt', 500, 't1'), // bought from a trader
      ]);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _People extends CustomersRepository {
  @override
  Stream<List<CustomerItem>> watchCustomers(
          {String search = '', bool onlyOwing = false, String? kind}) =>
      Stream.value([
        const CustomerItem(
            id: 'c1',
            name: 'أبو صبري',
            phone: '',
            balances: [
              CurrencyAmount(currency: 'ILS', exponent: 2, amount: 2000)
            ],
            lastEntryAt: '2026-12-06T10:00:00.000Z'),
        const CustomerItem(
            id: 't1',
            name: 'تاجر',
            phone: '',
            kind: 'trader',
            balances: [
              CurrencyAmount(currency: 'ILS', exponent: 2, amount: 500)
            ],
            lastEntryAt: null),
      ]);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

class _Cash extends CashRepository {
  @override
  Stream<List<CashFigure>> watchCash() => Stream.value(const [
        CashFigure(
            currency: 'ILS', exponent: 2, balance: 700, income: 0, expense: 0)
      ]);

  @override
  dynamic noSuchMethod(Invocation i) => throw UnimplementedError();
}

void main() {
  test(
      'the report stands the business now and the month against the month before',
      () async {
    final cubit = ReportsCubit(
      watchEntriesUseCase: WatchEntriesUseCase(repository: _Entries()),
      watchCustomersUseCase: WatchCustomersUseCase(repository: _People()),
      watchCashUseCase: WatchCashUseCase(repository: _Cash()),
      clock: () => DateTime(2026, 12, 11),
    );
    final s = await cubit.stream.firstWhere((x) => x.loaded);
    expect(
        (s.overview!.customersOwe, s.overview!.owedToTraders, s.overview!.cash),
        (2000, 500, 700));
    expect((s.figures!.newDebts, s.figures!.repayments, s.figures!.purchases),
        (3000, 1000, 500));
    expect(s.figures!.collectionRate, 33);
    expect(s.previous!.newDebts, 2000); // 1-11 November
    await cubit.close();
  });
}
