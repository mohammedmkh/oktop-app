import 'package:dartz/dartz.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oktop_app/core/database/local/app_database.dart';
import 'package:oktop_app/core/errors/failure.dart';
import 'package:oktop_app/features/customers/data/repositories/customers_repository_impl.dart';
import 'package:oktop_app/core/utils/dial_code.dart';
import 'package:oktop_app/features/customers/domain/entities/phone_text.dart';
import 'package:oktop_app/features/customers/domain/entities/picked_contact.dart';
import 'package:oktop_app/features/customers/domain/repositories/phone_contacts_source.dart';
import 'package:oktop_app/features/customers/domain/usecases/customers_usecases.dart';
import 'package:oktop_app/features/customers/presentation/cubit/add_customer_cubit.dart';
import 'package:oktop_app/features/sync/data/datasources/changes_applier.dart';
import 'package:oktop_app/features/sync/data/datasources/outbox_store.dart';
import 'package:oktop_app/features/sync/data/datasources/sync_state_store.dart';

class _Contacts extends PhoneContactsSource {
  Either<Failure, PickedContact?> answer = const Right(null);
  @override
  Future<Either<Failure, PickedContact?>> pick() async => answer;
}

void main() {
  late AppDatabase db;
  late CustomersRepositoryImpl repo;
  late _Contacts contacts;
  late AddCustomerCubit cubit;
  var n = 0;

  setUp(() {
    n = 0;
    db = AppDatabase.inMemory();
    repo = CustomersRepositoryImpl(
        db: db,
        state: SyncStateStore(db),
        outbox: OutboxStore(db, nowMs: () => 1),
        newId: () => 'c${++n}');
    contacts = _Contacts();
    cubit = AddCustomerCubit(
        addCustomerUseCase: AddCustomerUseCase(repository: repo),
        contacts: contacts);
  });
  tearDown(() async {
    await cubit.close();
    await db.close();
  });

  test(
      'a phone is kept local in the business\'s country, with its code otherwise (Z229)',
      () {
    // a Palestinian business: 970 is local, 972 stays, so WhatsApp opens the right account
    expect(cleanPhone('+970 59-809-9091', home: '970'), '0598099091');
    expect(cleanPhone('970598099091', home: '970'), '0598099091');
    expect(cleanPhone('+972 59-809-9091', home: '970'), '+972598099091');
    expect(joinPhone('972', '0598099091', home: '970'), '+972598099091');
    expect(joinPhone('970', '598099091', home: '970'), '0598099091');
    expect(splitPhone('+972598099091', home: '970'),
        (code: '972', number: '598099091'));
    // a Saudi business: its local numbers go to 966 on WhatsApp, not 970
    expect(internationalPhone('0551234567', home: '966'), '966551234567');
    expect(internationalPhone('+972598099091', home: '966'), '972598099091');
    // a digit missing is warned about; a whole number and another country's are not
    expect(oddPhoneLength('+97259809909', home: '970'), isTrue);
    expect(oddPhoneLength('0598099091', home: '970'), isFalse);
    expect(oddPhoneLength('+962790000000', home: '970'), isFalse);
    expect(cleanPhone('+962 79 000 0000'), '+962790000000');
    expect(cleanPhone('(059) 809 9091'), '0598099091');
    expect(cleanPhone('  '), '');
    expect(cleanPhone('abc'), '');
  });

  group('the repository', () {
    test('a customer is written on the phone and queued to be sent', () async {
      final r =
          await repo.addCustomer(name: ' محمد مخيمر ', phone: '059 809 9091');
      expect(r.fold((_) => '', (id) => id), 'c1');
      final row = await db.select(db.contacts).getSingle();
      expect(row.name, 'محمد مخيمر');
      expect(row.phone, '0598099091');
      final queued = await db.select(db.outbox).getSingle();
      expect(queued.kind, 'contact');
      expect(queued.payload, {
        'id': 'c1',
        'kind': 'customer',
        'name': 'محمد مخيمر',
        'phone': '0598099091',
        'notes': null
      });
    });

    test('a name is required; the phone may be left out', () async {
      final empty = await repo.addCustomer(name: '  ');
      expect(empty.fold((f) => f.code, (_) => ''), 'NAME_REQUIRED');
      expect(await db.select(db.contacts).get(), isEmpty);
      final noPhone = await repo.addCustomer(name: 'سلمى');
      expect(noPhone.isRight(), isTrue);
      expect((await db.select(db.outbox).getSingle()).payload['phone'], isNull);
    });

    test('the same number is the same person: no second customer is made',
        () async {
      await ChangesApplier(db).apply({
        'contacts': [
          {
            'id': 'old',
            'deleted': false,
            'syncVersion': 1,
            'name': 'أبو سامي',
            'phone': '+970598099091',
            'notes': null,
            'balances': <String, int>{},
            'lastEntryAt': null,
          },
        ],
      });
      final r = await repo.addCustomer(name: 'سامي', phone: '0598099091');
      expect(r.fold((_) => '', (id) => id), 'old');
      expect(await db.select(db.contacts).get(), hasLength(1));
      expect(await db.select(db.outbox).get(), isEmpty);
    });
  });

  group('the form', () {
    test(
        'picking a contact fills the name and the number, which can still be edited',
        () async {
      contacts.answer = const Right(
          PickedContact(name: 'Ali Abu Samra', phone: '+970 598 276 050'));
      cubit.setKind('customer');
      await cubit.pickFromContacts();
      expect(cubit.state.name, 'Ali Abu Samra');
      expect(cubit.state.pickedVersion, 1);
      cubit.setName('علي أبو سمرة');
      await cubit.save();
      expect(cubit.state.createdId, 'c1');
      final row = await db.select(db.contacts).getSingle();
      expect(row.name, 'علي أبو سمرة');
      expect(row.phone, '0598276050');
    });

    test('closing the picker changes nothing; a refused permission says so',
        () async {
      await cubit.pickFromContacts();
      expect(cubit.state.name, '');
      expect(cubit.state.failureCode, isNull);
      contacts.answer = Left(Failure(code: 'CONTACTS_DENIED'));
      await cubit.pickFromContacts();
      expect(cubit.state.failureCode, 'CONTACTS_DENIED');
      // typing by hand still works
      cubit.setKind('customer');
      cubit.setName('سلمى');
      expect(cubit.state.canSave, isTrue);
    });

    test('nothing is saved without a name', () async {
      expect(cubit.state.canSave, isFalse);
      await cubit.save();
      expect(cubit.state.createdId, isNull);
      expect(await db.select(db.contacts).get(), isEmpty);
    });
  });
}
