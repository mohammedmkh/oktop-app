// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $LedgersTable extends Ledgers with TableInfo<$LedgersTable, LedgerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _showTimeMeta =
      const VerificationMeta('showTime');
  @override
  late final GeneratedColumn<bool> showTime = GeneratedColumn<bool>(
      'show_time', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("show_time" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _configuredMeta =
      const VerificationMeta('configured');
  @override
  late final GeneratedColumn<bool> configured = GeneratedColumn<bool>(
      'configured', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("configured" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _syncVersionMeta =
      const VerificationMeta('syncVersion');
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
      'sync_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, type, showTime, configured, syncVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledgers';
  @override
  VerificationContext validateIntegrity(Insertable<LedgerRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    }
    if (data.containsKey('show_time')) {
      context.handle(_showTimeMeta,
          showTime.isAcceptableOrUnknown(data['show_time']!, _showTimeMeta));
    }
    if (data.containsKey('configured')) {
      context.handle(
          _configuredMeta,
          configured.isAcceptableOrUnknown(
              data['configured']!, _configuredMeta));
    }
    if (data.containsKey('sync_version')) {
      context.handle(
          _syncVersionMeta,
          syncVersion.isAcceptableOrUnknown(
              data['sync_version']!, _syncVersionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type']),
      showTime: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}show_time'])!,
      configured: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}configured'])!,
      syncVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sync_version'])!,
    );
  }

  @override
  $LedgersTable createAlias(String alias) {
    return $LedgersTable(attachedDatabase, alias);
  }
}

class LedgerRow extends DataClass implements Insertable<LedgerRow> {
  final String id;
  final String? type;
  final bool showTime;
  final bool configured;
  final int syncVersion;
  const LedgerRow(
      {required this.id,
      this.type,
      required this.showTime,
      required this.configured,
      required this.syncVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>(type);
    }
    map['show_time'] = Variable<bool>(showTime);
    map['configured'] = Variable<bool>(configured);
    map['sync_version'] = Variable<int>(syncVersion);
    return map;
  }

  LedgersCompanion toCompanion(bool nullToAbsent) {
    return LedgersCompanion(
      id: Value(id),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      showTime: Value(showTime),
      configured: Value(configured),
      syncVersion: Value(syncVersion),
    );
  }

  factory LedgerRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerRow(
      id: serializer.fromJson<String>(json['id']),
      type: serializer.fromJson<String?>(json['type']),
      showTime: serializer.fromJson<bool>(json['showTime']),
      configured: serializer.fromJson<bool>(json['configured']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'type': serializer.toJson<String?>(type),
      'showTime': serializer.toJson<bool>(showTime),
      'configured': serializer.toJson<bool>(configured),
      'syncVersion': serializer.toJson<int>(syncVersion),
    };
  }

  LedgerRow copyWith(
          {String? id,
          Value<String?> type = const Value.absent(),
          bool? showTime,
          bool? configured,
          int? syncVersion}) =>
      LedgerRow(
        id: id ?? this.id,
        type: type.present ? type.value : this.type,
        showTime: showTime ?? this.showTime,
        configured: configured ?? this.configured,
        syncVersion: syncVersion ?? this.syncVersion,
      );
  LedgerRow copyWithCompanion(LedgersCompanion data) {
    return LedgerRow(
      id: data.id.present ? data.id.value : this.id,
      type: data.type.present ? data.type.value : this.type,
      showTime: data.showTime.present ? data.showTime.value : this.showTime,
      configured:
          data.configured.present ? data.configured.value : this.configured,
      syncVersion:
          data.syncVersion.present ? data.syncVersion.value : this.syncVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerRow(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('showTime: $showTime, ')
          ..write('configured: $configured, ')
          ..write('syncVersion: $syncVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, type, showTime, configured, syncVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerRow &&
          other.id == this.id &&
          other.type == this.type &&
          other.showTime == this.showTime &&
          other.configured == this.configured &&
          other.syncVersion == this.syncVersion);
}

class LedgersCompanion extends UpdateCompanion<LedgerRow> {
  final Value<String> id;
  final Value<String?> type;
  final Value<bool> showTime;
  final Value<bool> configured;
  final Value<int> syncVersion;
  final Value<int> rowid;
  const LedgersCompanion({
    this.id = const Value.absent(),
    this.type = const Value.absent(),
    this.showTime = const Value.absent(),
    this.configured = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgersCompanion.insert({
    required String id,
    this.type = const Value.absent(),
    this.showTime = const Value.absent(),
    this.configured = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<LedgerRow> custom({
    Expression<String>? id,
    Expression<String>? type,
    Expression<bool>? showTime,
    Expression<bool>? configured,
    Expression<int>? syncVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (type != null) 'type': type,
      if (showTime != null) 'show_time': showTime,
      if (configured != null) 'configured': configured,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgersCompanion copyWith(
      {Value<String>? id,
      Value<String?>? type,
      Value<bool>? showTime,
      Value<bool>? configured,
      Value<int>? syncVersion,
      Value<int>? rowid}) {
    return LedgersCompanion(
      id: id ?? this.id,
      type: type ?? this.type,
      showTime: showTime ?? this.showTime,
      configured: configured ?? this.configured,
      syncVersion: syncVersion ?? this.syncVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (showTime.present) {
      map['show_time'] = Variable<bool>(showTime.value);
    }
    if (configured.present) {
      map['configured'] = Variable<bool>(configured.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgersCompanion(')
          ..write('id: $id, ')
          ..write('type: $type, ')
          ..write('showTime: $showTime, ')
          ..write('configured: $configured, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LedgerColumnsTable extends LedgerColumns
    with TableInfo<$LedgerColumnsTable, LedgerColumnRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LedgerColumnsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ledgerIdMeta =
      const VerificationMeta('ledgerId');
  @override
  late final GeneratedColumn<String> ledgerId = GeneratedColumn<String>(
      'ledger_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _systemKeyMeta =
      const VerificationMeta('systemKey');
  @override
  late final GeneratedColumn<String> systemKey = GeneratedColumn<String>(
      'system_key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
      label = GeneratedColumn<String>('label', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Map<String, dynamic>>(
              $LedgerColumnsTable.$converterlabel);
  static const VerificationMeta _requiredMeta =
      const VerificationMeta('required');
  @override
  late final GeneratedColumn<bool> required = GeneratedColumn<bool>(
      'required', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("required" IN (0, 1))'));
  static const VerificationMeta _removableMeta =
      const VerificationMeta('removable');
  @override
  late final GeneratedColumn<bool> removable = GeneratedColumn<bool>(
      'removable', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("removable" IN (0, 1))'));
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
      'hidden', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("hidden" IN (0, 1))'));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncVersionMeta =
      const VerificationMeta('syncVersion');
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
      'sync_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        ledgerId,
        key,
        systemKey,
        label,
        required,
        removable,
        hidden,
        sortOrder,
        syncVersion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ledger_columns';
  @override
  VerificationContext validateIntegrity(Insertable<LedgerColumnRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('ledger_id')) {
      context.handle(_ledgerIdMeta,
          ledgerId.isAcceptableOrUnknown(data['ledger_id']!, _ledgerIdMeta));
    } else if (isInserting) {
      context.missing(_ledgerIdMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('system_key')) {
      context.handle(_systemKeyMeta,
          systemKey.isAcceptableOrUnknown(data['system_key']!, _systemKeyMeta));
    }
    if (data.containsKey('required')) {
      context.handle(_requiredMeta,
          required.isAcceptableOrUnknown(data['required']!, _requiredMeta));
    } else if (isInserting) {
      context.missing(_requiredMeta);
    }
    if (data.containsKey('removable')) {
      context.handle(_removableMeta,
          removable.isAcceptableOrUnknown(data['removable']!, _removableMeta));
    } else if (isInserting) {
      context.missing(_removableMeta);
    }
    if (data.containsKey('hidden')) {
      context.handle(_hiddenMeta,
          hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta));
    } else if (isInserting) {
      context.missing(_hiddenMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('sync_version')) {
      context.handle(
          _syncVersionMeta,
          syncVersion.isAcceptableOrUnknown(
              data['sync_version']!, _syncVersionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LedgerColumnRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LedgerColumnRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      ledgerId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}ledger_id'])!,
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      systemKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}system_key']),
      label: $LedgerColumnsTable.$converterlabel.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!),
      required: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}required'])!,
      removable: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}removable'])!,
      hidden: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}hidden'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      syncVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sync_version'])!,
    );
  }

  @override
  $LedgerColumnsTable createAlias(String alias) {
    return $LedgerColumnsTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, dynamic>, String> $converterlabel =
      const JsonMapConverter();
}

class LedgerColumnRow extends DataClass implements Insertable<LedgerColumnRow> {
  final String id;
  final String ledgerId;
  final String key;
  final String? systemKey;
  final Map<String, dynamic> label;
  final bool required;
  final bool removable;
  final bool hidden;
  final int sortOrder;
  final int syncVersion;
  const LedgerColumnRow(
      {required this.id,
      required this.ledgerId,
      required this.key,
      this.systemKey,
      required this.label,
      required this.required,
      required this.removable,
      required this.hidden,
      required this.sortOrder,
      required this.syncVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['ledger_id'] = Variable<String>(ledgerId);
    map['key'] = Variable<String>(key);
    if (!nullToAbsent || systemKey != null) {
      map['system_key'] = Variable<String>(systemKey);
    }
    {
      map['label'] =
          Variable<String>($LedgerColumnsTable.$converterlabel.toSql(label));
    }
    map['required'] = Variable<bool>(required);
    map['removable'] = Variable<bool>(removable);
    map['hidden'] = Variable<bool>(hidden);
    map['sort_order'] = Variable<int>(sortOrder);
    map['sync_version'] = Variable<int>(syncVersion);
    return map;
  }

  LedgerColumnsCompanion toCompanion(bool nullToAbsent) {
    return LedgerColumnsCompanion(
      id: Value(id),
      ledgerId: Value(ledgerId),
      key: Value(key),
      systemKey: systemKey == null && nullToAbsent
          ? const Value.absent()
          : Value(systemKey),
      label: Value(label),
      required: Value(required),
      removable: Value(removable),
      hidden: Value(hidden),
      sortOrder: Value(sortOrder),
      syncVersion: Value(syncVersion),
    );
  }

  factory LedgerColumnRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LedgerColumnRow(
      id: serializer.fromJson<String>(json['id']),
      ledgerId: serializer.fromJson<String>(json['ledgerId']),
      key: serializer.fromJson<String>(json['key']),
      systemKey: serializer.fromJson<String?>(json['systemKey']),
      label: serializer.fromJson<Map<String, dynamic>>(json['label']),
      required: serializer.fromJson<bool>(json['required']),
      removable: serializer.fromJson<bool>(json['removable']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'ledgerId': serializer.toJson<String>(ledgerId),
      'key': serializer.toJson<String>(key),
      'systemKey': serializer.toJson<String?>(systemKey),
      'label': serializer.toJson<Map<String, dynamic>>(label),
      'required': serializer.toJson<bool>(required),
      'removable': serializer.toJson<bool>(removable),
      'hidden': serializer.toJson<bool>(hidden),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'syncVersion': serializer.toJson<int>(syncVersion),
    };
  }

  LedgerColumnRow copyWith(
          {String? id,
          String? ledgerId,
          String? key,
          Value<String?> systemKey = const Value.absent(),
          Map<String, dynamic>? label,
          bool? required,
          bool? removable,
          bool? hidden,
          int? sortOrder,
          int? syncVersion}) =>
      LedgerColumnRow(
        id: id ?? this.id,
        ledgerId: ledgerId ?? this.ledgerId,
        key: key ?? this.key,
        systemKey: systemKey.present ? systemKey.value : this.systemKey,
        label: label ?? this.label,
        required: required ?? this.required,
        removable: removable ?? this.removable,
        hidden: hidden ?? this.hidden,
        sortOrder: sortOrder ?? this.sortOrder,
        syncVersion: syncVersion ?? this.syncVersion,
      );
  LedgerColumnRow copyWithCompanion(LedgerColumnsCompanion data) {
    return LedgerColumnRow(
      id: data.id.present ? data.id.value : this.id,
      ledgerId: data.ledgerId.present ? data.ledgerId.value : this.ledgerId,
      key: data.key.present ? data.key.value : this.key,
      systemKey: data.systemKey.present ? data.systemKey.value : this.systemKey,
      label: data.label.present ? data.label.value : this.label,
      required: data.required.present ? data.required.value : this.required,
      removable: data.removable.present ? data.removable.value : this.removable,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      syncVersion:
          data.syncVersion.present ? data.syncVersion.value : this.syncVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LedgerColumnRow(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('key: $key, ')
          ..write('systemKey: $systemKey, ')
          ..write('label: $label, ')
          ..write('required: $required, ')
          ..write('removable: $removable, ')
          ..write('hidden: $hidden, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('syncVersion: $syncVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, ledgerId, key, systemKey, label, required,
      removable, hidden, sortOrder, syncVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LedgerColumnRow &&
          other.id == this.id &&
          other.ledgerId == this.ledgerId &&
          other.key == this.key &&
          other.systemKey == this.systemKey &&
          other.label == this.label &&
          other.required == this.required &&
          other.removable == this.removable &&
          other.hidden == this.hidden &&
          other.sortOrder == this.sortOrder &&
          other.syncVersion == this.syncVersion);
}

class LedgerColumnsCompanion extends UpdateCompanion<LedgerColumnRow> {
  final Value<String> id;
  final Value<String> ledgerId;
  final Value<String> key;
  final Value<String?> systemKey;
  final Value<Map<String, dynamic>> label;
  final Value<bool> required;
  final Value<bool> removable;
  final Value<bool> hidden;
  final Value<int> sortOrder;
  final Value<int> syncVersion;
  final Value<int> rowid;
  const LedgerColumnsCompanion({
    this.id = const Value.absent(),
    this.ledgerId = const Value.absent(),
    this.key = const Value.absent(),
    this.systemKey = const Value.absent(),
    this.label = const Value.absent(),
    this.required = const Value.absent(),
    this.removable = const Value.absent(),
    this.hidden = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LedgerColumnsCompanion.insert({
    required String id,
    required String ledgerId,
    required String key,
    this.systemKey = const Value.absent(),
    required Map<String, dynamic> label,
    required bool required,
    required bool removable,
    required bool hidden,
    required int sortOrder,
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        ledgerId = Value(ledgerId),
        key = Value(key),
        label = Value(label),
        required = Value(required),
        removable = Value(removable),
        hidden = Value(hidden),
        sortOrder = Value(sortOrder);
  static Insertable<LedgerColumnRow> custom({
    Expression<String>? id,
    Expression<String>? ledgerId,
    Expression<String>? key,
    Expression<String>? systemKey,
    Expression<String>? label,
    Expression<bool>? required,
    Expression<bool>? removable,
    Expression<bool>? hidden,
    Expression<int>? sortOrder,
    Expression<int>? syncVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (ledgerId != null) 'ledger_id': ledgerId,
      if (key != null) 'key': key,
      if (systemKey != null) 'system_key': systemKey,
      if (label != null) 'label': label,
      if (required != null) 'required': required,
      if (removable != null) 'removable': removable,
      if (hidden != null) 'hidden': hidden,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LedgerColumnsCompanion copyWith(
      {Value<String>? id,
      Value<String>? ledgerId,
      Value<String>? key,
      Value<String?>? systemKey,
      Value<Map<String, dynamic>>? label,
      Value<bool>? required,
      Value<bool>? removable,
      Value<bool>? hidden,
      Value<int>? sortOrder,
      Value<int>? syncVersion,
      Value<int>? rowid}) {
    return LedgerColumnsCompanion(
      id: id ?? this.id,
      ledgerId: ledgerId ?? this.ledgerId,
      key: key ?? this.key,
      systemKey: systemKey ?? this.systemKey,
      label: label ?? this.label,
      required: required ?? this.required,
      removable: removable ?? this.removable,
      hidden: hidden ?? this.hidden,
      sortOrder: sortOrder ?? this.sortOrder,
      syncVersion: syncVersion ?? this.syncVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (ledgerId.present) {
      map['ledger_id'] = Variable<String>(ledgerId.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (systemKey.present) {
      map['system_key'] = Variable<String>(systemKey.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(
          $LedgerColumnsTable.$converterlabel.toSql(label.value));
    }
    if (required.present) {
      map['required'] = Variable<bool>(required.value);
    }
    if (removable.present) {
      map['removable'] = Variable<bool>(removable.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LedgerColumnsCompanion(')
          ..write('id: $id, ')
          ..write('ledgerId: $ledgerId, ')
          ..write('key: $key, ')
          ..write('systemKey: $systemKey, ')
          ..write('label: $label, ')
          ..write('required: $required, ')
          ..write('removable: $removable, ')
          ..write('hidden: $hidden, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ContactsTable extends Contacts
    with TableInfo<$ContactsTable, ContactRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ContactsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _phoneMeta = const VerificationMeta('phone');
  @override
  late final GeneratedColumn<String> phone = GeneratedColumn<String>(
      'phone', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('customer'));
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, int>, String>
      balances = GeneratedColumn<String>('balances', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('{}'))
          .withConverter<Map<String, int>>($ContactsTable.$converterbalances);
  static const VerificationMeta _lastEntryAtMeta =
      const VerificationMeta('lastEntryAt');
  @override
  late final GeneratedColumn<String> lastEntryAt = GeneratedColumn<String>(
      'last_entry_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _syncVersionMeta =
      const VerificationMeta('syncVersion');
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
      'sync_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, phone, notes, kind, balances, lastEntryAt, syncVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'contacts';
  @override
  VerificationContext validateIntegrity(Insertable<ContactRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('phone')) {
      context.handle(
          _phoneMeta, phone.isAcceptableOrUnknown(data['phone']!, _phoneMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    }
    if (data.containsKey('last_entry_at')) {
      context.handle(
          _lastEntryAtMeta,
          lastEntryAt.isAcceptableOrUnknown(
              data['last_entry_at']!, _lastEntryAtMeta));
    }
    if (data.containsKey('sync_version')) {
      context.handle(
          _syncVersionMeta,
          syncVersion.isAcceptableOrUnknown(
              data['sync_version']!, _syncVersionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ContactRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ContactRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      phone: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}phone']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      balances: $ContactsTable.$converterbalances.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}balances'])!),
      lastEntryAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last_entry_at']),
      syncVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sync_version'])!,
    );
  }

  @override
  $ContactsTable createAlias(String alias) {
    return $ContactsTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, int>, String> $converterbalances =
      const BalancesConverter();
}

class ContactRow extends DataClass implements Insertable<ContactRow> {
  final String id;
  final String name;
  final String? phone;
  final String? notes;

  /// `customer` or `trader` (a supplier); set when the person is added, never changed. On a trader the balance is what
  /// the vendor owes him, a `debt` entry is a purchase on credit and a `repayment` is a payment to him (cash out).
  final String kind;
  final Map<String, int> balances;
  final String? lastEntryAt;
  final int syncVersion;
  const ContactRow(
      {required this.id,
      required this.name,
      this.phone,
      this.notes,
      required this.kind,
      required this.balances,
      this.lastEntryAt,
      required this.syncVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || phone != null) {
      map['phone'] = Variable<String>(phone);
    }
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['kind'] = Variable<String>(kind);
    {
      map['balances'] =
          Variable<String>($ContactsTable.$converterbalances.toSql(balances));
    }
    if (!nullToAbsent || lastEntryAt != null) {
      map['last_entry_at'] = Variable<String>(lastEntryAt);
    }
    map['sync_version'] = Variable<int>(syncVersion);
    return map;
  }

  ContactsCompanion toCompanion(bool nullToAbsent) {
    return ContactsCompanion(
      id: Value(id),
      name: Value(name),
      phone:
          phone == null && nullToAbsent ? const Value.absent() : Value(phone),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      kind: Value(kind),
      balances: Value(balances),
      lastEntryAt: lastEntryAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastEntryAt),
      syncVersion: Value(syncVersion),
    );
  }

  factory ContactRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ContactRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      phone: serializer.fromJson<String?>(json['phone']),
      notes: serializer.fromJson<String?>(json['notes']),
      kind: serializer.fromJson<String>(json['kind']),
      balances: serializer.fromJson<Map<String, int>>(json['balances']),
      lastEntryAt: serializer.fromJson<String?>(json['lastEntryAt']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'phone': serializer.toJson<String?>(phone),
      'notes': serializer.toJson<String?>(notes),
      'kind': serializer.toJson<String>(kind),
      'balances': serializer.toJson<Map<String, int>>(balances),
      'lastEntryAt': serializer.toJson<String?>(lastEntryAt),
      'syncVersion': serializer.toJson<int>(syncVersion),
    };
  }

  ContactRow copyWith(
          {String? id,
          String? name,
          Value<String?> phone = const Value.absent(),
          Value<String?> notes = const Value.absent(),
          String? kind,
          Map<String, int>? balances,
          Value<String?> lastEntryAt = const Value.absent(),
          int? syncVersion}) =>
      ContactRow(
        id: id ?? this.id,
        name: name ?? this.name,
        phone: phone.present ? phone.value : this.phone,
        notes: notes.present ? notes.value : this.notes,
        kind: kind ?? this.kind,
        balances: balances ?? this.balances,
        lastEntryAt: lastEntryAt.present ? lastEntryAt.value : this.lastEntryAt,
        syncVersion: syncVersion ?? this.syncVersion,
      );
  ContactRow copyWithCompanion(ContactsCompanion data) {
    return ContactRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      phone: data.phone.present ? data.phone.value : this.phone,
      notes: data.notes.present ? data.notes.value : this.notes,
      kind: data.kind.present ? data.kind.value : this.kind,
      balances: data.balances.present ? data.balances.value : this.balances,
      lastEntryAt:
          data.lastEntryAt.present ? data.lastEntryAt.value : this.lastEntryAt,
      syncVersion:
          data.syncVersion.present ? data.syncVersion.value : this.syncVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ContactRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('kind: $kind, ')
          ..write('balances: $balances, ')
          ..write('lastEntryAt: $lastEntryAt, ')
          ..write('syncVersion: $syncVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, name, phone, notes, kind, balances, lastEntryAt, syncVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ContactRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.phone == this.phone &&
          other.notes == this.notes &&
          other.kind == this.kind &&
          other.balances == this.balances &&
          other.lastEntryAt == this.lastEntryAt &&
          other.syncVersion == this.syncVersion);
}

class ContactsCompanion extends UpdateCompanion<ContactRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<String?> phone;
  final Value<String?> notes;
  final Value<String> kind;
  final Value<Map<String, int>> balances;
  final Value<String?> lastEntryAt;
  final Value<int> syncVersion;
  final Value<int> rowid;
  const ContactsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.kind = const Value.absent(),
    this.balances = const Value.absent(),
    this.lastEntryAt = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ContactsCompanion.insert({
    required String id,
    required String name,
    this.phone = const Value.absent(),
    this.notes = const Value.absent(),
    this.kind = const Value.absent(),
    this.balances = const Value.absent(),
    this.lastEntryAt = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name);
  static Insertable<ContactRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? phone,
    Expression<String>? notes,
    Expression<String>? kind,
    Expression<String>? balances,
    Expression<String>? lastEntryAt,
    Expression<int>? syncVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (phone != null) 'phone': phone,
      if (notes != null) 'notes': notes,
      if (kind != null) 'kind': kind,
      if (balances != null) 'balances': balances,
      if (lastEntryAt != null) 'last_entry_at': lastEntryAt,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ContactsCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<String?>? phone,
      Value<String?>? notes,
      Value<String>? kind,
      Value<Map<String, int>>? balances,
      Value<String?>? lastEntryAt,
      Value<int>? syncVersion,
      Value<int>? rowid}) {
    return ContactsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      notes: notes ?? this.notes,
      kind: kind ?? this.kind,
      balances: balances ?? this.balances,
      lastEntryAt: lastEntryAt ?? this.lastEntryAt,
      syncVersion: syncVersion ?? this.syncVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (phone.present) {
      map['phone'] = Variable<String>(phone.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (balances.present) {
      map['balances'] = Variable<String>(
          $ContactsTable.$converterbalances.toSql(balances.value));
    }
    if (lastEntryAt.present) {
      map['last_entry_at'] = Variable<String>(lastEntryAt.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ContactsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('phone: $phone, ')
          ..write('notes: $notes, ')
          ..write('kind: $kind, ')
          ..write('balances: $balances, ')
          ..write('lastEntryAt: $lastEntryAt, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChannelsTable extends Channels
    with TableInfo<$ChannelsTable, ChannelRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _isGlobalMeta =
      const VerificationMeta('isGlobal');
  @override
  late final GeneratedColumn<bool> isGlobal = GeneratedColumn<bool>(
      'is_global', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_global" IN (0, 1))'));
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
      label = GeneratedColumn<String>('label', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Map<String, dynamic>>($ChannelsTable.$converterlabel);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> aliases =
      GeneratedColumn<String>('aliases', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('[]'))
          .withConverter<List<String>>($ChannelsTable.$converteraliases);
  static const VerificationMeta _enabledMeta =
      const VerificationMeta('enabled');
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
      'enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("enabled" IN (0, 1))'));
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _syncVersionMeta =
      const VerificationMeta('syncVersion');
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
      'sync_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        key,
        isGlobal,
        label,
        kind,
        aliases,
        enabled,
        sortOrder,
        syncVersion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channels';
  @override
  VerificationContext validateIntegrity(Insertable<ChannelRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    }
    if (data.containsKey('is_global')) {
      context.handle(_isGlobalMeta,
          isGlobal.isAcceptableOrUnknown(data['is_global']!, _isGlobalMeta));
    } else if (isInserting) {
      context.missing(_isGlobalMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(_enabledMeta,
          enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta));
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    } else if (isInserting) {
      context.missing(_sortOrderMeta);
    }
    if (data.containsKey('sync_version')) {
      context.handle(
          _syncVersionMeta,
          syncVersion.isAcceptableOrUnknown(
              data['sync_version']!, _syncVersionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChannelRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key']),
      isGlobal: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_global'])!,
      label: $ChannelsTable.$converterlabel.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!),
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      aliases: $ChannelsTable.$converteraliases.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}aliases'])!),
      enabled: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}enabled'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      syncVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sync_version'])!,
    );
  }

  @override
  $ChannelsTable createAlias(String alias) {
    return $ChannelsTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, dynamic>, String> $converterlabel =
      const JsonMapConverter();
  static TypeConverter<List<String>, String> $converteraliases =
      const JsonStringListConverter();
}

class ChannelRow extends DataClass implements Insertable<ChannelRow> {
  final String id;
  final String? key;
  final bool isGlobal;
  final Map<String, dynamic> label;
  final String kind;
  final List<String> aliases;
  final bool enabled;
  final int sortOrder;
  final int syncVersion;
  const ChannelRow(
      {required this.id,
      this.key,
      required this.isGlobal,
      required this.label,
      required this.kind,
      required this.aliases,
      required this.enabled,
      required this.sortOrder,
      required this.syncVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || key != null) {
      map['key'] = Variable<String>(key);
    }
    map['is_global'] = Variable<bool>(isGlobal);
    {
      map['label'] =
          Variable<String>($ChannelsTable.$converterlabel.toSql(label));
    }
    map['kind'] = Variable<String>(kind);
    {
      map['aliases'] =
          Variable<String>($ChannelsTable.$converteraliases.toSql(aliases));
    }
    map['enabled'] = Variable<bool>(enabled);
    map['sort_order'] = Variable<int>(sortOrder);
    map['sync_version'] = Variable<int>(syncVersion);
    return map;
  }

  ChannelsCompanion toCompanion(bool nullToAbsent) {
    return ChannelsCompanion(
      id: Value(id),
      key: key == null && nullToAbsent ? const Value.absent() : Value(key),
      isGlobal: Value(isGlobal),
      label: Value(label),
      kind: Value(kind),
      aliases: Value(aliases),
      enabled: Value(enabled),
      sortOrder: Value(sortOrder),
      syncVersion: Value(syncVersion),
    );
  }

  factory ChannelRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelRow(
      id: serializer.fromJson<String>(json['id']),
      key: serializer.fromJson<String?>(json['key']),
      isGlobal: serializer.fromJson<bool>(json['isGlobal']),
      label: serializer.fromJson<Map<String, dynamic>>(json['label']),
      kind: serializer.fromJson<String>(json['kind']),
      aliases: serializer.fromJson<List<String>>(json['aliases']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'key': serializer.toJson<String?>(key),
      'isGlobal': serializer.toJson<bool>(isGlobal),
      'label': serializer.toJson<Map<String, dynamic>>(label),
      'kind': serializer.toJson<String>(kind),
      'aliases': serializer.toJson<List<String>>(aliases),
      'enabled': serializer.toJson<bool>(enabled),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'syncVersion': serializer.toJson<int>(syncVersion),
    };
  }

  ChannelRow copyWith(
          {String? id,
          Value<String?> key = const Value.absent(),
          bool? isGlobal,
          Map<String, dynamic>? label,
          String? kind,
          List<String>? aliases,
          bool? enabled,
          int? sortOrder,
          int? syncVersion}) =>
      ChannelRow(
        id: id ?? this.id,
        key: key.present ? key.value : this.key,
        isGlobal: isGlobal ?? this.isGlobal,
        label: label ?? this.label,
        kind: kind ?? this.kind,
        aliases: aliases ?? this.aliases,
        enabled: enabled ?? this.enabled,
        sortOrder: sortOrder ?? this.sortOrder,
        syncVersion: syncVersion ?? this.syncVersion,
      );
  ChannelRow copyWithCompanion(ChannelsCompanion data) {
    return ChannelRow(
      id: data.id.present ? data.id.value : this.id,
      key: data.key.present ? data.key.value : this.key,
      isGlobal: data.isGlobal.present ? data.isGlobal.value : this.isGlobal,
      label: data.label.present ? data.label.value : this.label,
      kind: data.kind.present ? data.kind.value : this.kind,
      aliases: data.aliases.present ? data.aliases.value : this.aliases,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      syncVersion:
          data.syncVersion.present ? data.syncVersion.value : this.syncVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelRow(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('isGlobal: $isGlobal, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('aliases: $aliases, ')
          ..write('enabled: $enabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('syncVersion: $syncVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, key, isGlobal, label, kind, aliases, enabled, sortOrder, syncVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelRow &&
          other.id == this.id &&
          other.key == this.key &&
          other.isGlobal == this.isGlobal &&
          other.label == this.label &&
          other.kind == this.kind &&
          other.aliases == this.aliases &&
          other.enabled == this.enabled &&
          other.sortOrder == this.sortOrder &&
          other.syncVersion == this.syncVersion);
}

class ChannelsCompanion extends UpdateCompanion<ChannelRow> {
  final Value<String> id;
  final Value<String?> key;
  final Value<bool> isGlobal;
  final Value<Map<String, dynamic>> label;
  final Value<String> kind;
  final Value<List<String>> aliases;
  final Value<bool> enabled;
  final Value<int> sortOrder;
  final Value<int> syncVersion;
  final Value<int> rowid;
  const ChannelsCompanion({
    this.id = const Value.absent(),
    this.key = const Value.absent(),
    this.isGlobal = const Value.absent(),
    this.label = const Value.absent(),
    this.kind = const Value.absent(),
    this.aliases = const Value.absent(),
    this.enabled = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChannelsCompanion.insert({
    required String id,
    this.key = const Value.absent(),
    required bool isGlobal,
    required Map<String, dynamic> label,
    required String kind,
    this.aliases = const Value.absent(),
    required bool enabled,
    required int sortOrder,
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        isGlobal = Value(isGlobal),
        label = Value(label),
        kind = Value(kind),
        enabled = Value(enabled),
        sortOrder = Value(sortOrder);
  static Insertable<ChannelRow> custom({
    Expression<String>? id,
    Expression<String>? key,
    Expression<bool>? isGlobal,
    Expression<String>? label,
    Expression<String>? kind,
    Expression<String>? aliases,
    Expression<bool>? enabled,
    Expression<int>? sortOrder,
    Expression<int>? syncVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (key != null) 'key': key,
      if (isGlobal != null) 'is_global': isGlobal,
      if (label != null) 'label': label,
      if (kind != null) 'kind': kind,
      if (aliases != null) 'aliases': aliases,
      if (enabled != null) 'enabled': enabled,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChannelsCompanion copyWith(
      {Value<String>? id,
      Value<String?>? key,
      Value<bool>? isGlobal,
      Value<Map<String, dynamic>>? label,
      Value<String>? kind,
      Value<List<String>>? aliases,
      Value<bool>? enabled,
      Value<int>? sortOrder,
      Value<int>? syncVersion,
      Value<int>? rowid}) {
    return ChannelsCompanion(
      id: id ?? this.id,
      key: key ?? this.key,
      isGlobal: isGlobal ?? this.isGlobal,
      label: label ?? this.label,
      kind: kind ?? this.kind,
      aliases: aliases ?? this.aliases,
      enabled: enabled ?? this.enabled,
      sortOrder: sortOrder ?? this.sortOrder,
      syncVersion: syncVersion ?? this.syncVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (isGlobal.present) {
      map['is_global'] = Variable<bool>(isGlobal.value);
    }
    if (label.present) {
      map['label'] =
          Variable<String>($ChannelsTable.$converterlabel.toSql(label.value));
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (aliases.present) {
      map['aliases'] = Variable<String>(
          $ChannelsTable.$converteraliases.toSql(aliases.value));
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelsCompanion(')
          ..write('id: $id, ')
          ..write('key: $key, ')
          ..write('isGlobal: $isGlobal, ')
          ..write('label: $label, ')
          ..write('kind: $kind, ')
          ..write('aliases: $aliases, ')
          ..write('enabled: $enabled, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ChannelPreferencesTable extends ChannelPreferences
    with TableInfo<$ChannelPreferencesTable, ChannelPreferenceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChannelPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _channelIdMeta =
      const VerificationMeta('channelId');
  @override
  late final GeneratedColumn<String> channelId = GeneratedColumn<String>(
      'channel_id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
      'hidden', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("hidden" IN (0, 1))'));
  static const VerificationMeta _syncVersionMeta =
      const VerificationMeta('syncVersion');
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
      'sync_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [channelId, hidden, syncVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'channel_preferences';
  @override
  VerificationContext validateIntegrity(
      Insertable<ChannelPreferenceRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('channel_id')) {
      context.handle(_channelIdMeta,
          channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta));
    } else if (isInserting) {
      context.missing(_channelIdMeta);
    }
    if (data.containsKey('hidden')) {
      context.handle(_hiddenMeta,
          hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta));
    } else if (isInserting) {
      context.missing(_hiddenMeta);
    }
    if (data.containsKey('sync_version')) {
      context.handle(
          _syncVersionMeta,
          syncVersion.isAcceptableOrUnknown(
              data['sync_version']!, _syncVersionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {channelId};
  @override
  ChannelPreferenceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChannelPreferenceRow(
      channelId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}channel_id'])!,
      hidden: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}hidden'])!,
      syncVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sync_version'])!,
    );
  }

  @override
  $ChannelPreferencesTable createAlias(String alias) {
    return $ChannelPreferencesTable(attachedDatabase, alias);
  }
}

class ChannelPreferenceRow extends DataClass
    implements Insertable<ChannelPreferenceRow> {
  final String channelId;
  final bool hidden;
  final int syncVersion;
  const ChannelPreferenceRow(
      {required this.channelId,
      required this.hidden,
      required this.syncVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['channel_id'] = Variable<String>(channelId);
    map['hidden'] = Variable<bool>(hidden);
    map['sync_version'] = Variable<int>(syncVersion);
    return map;
  }

  ChannelPreferencesCompanion toCompanion(bool nullToAbsent) {
    return ChannelPreferencesCompanion(
      channelId: Value(channelId),
      hidden: Value(hidden),
      syncVersion: Value(syncVersion),
    );
  }

  factory ChannelPreferenceRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChannelPreferenceRow(
      channelId: serializer.fromJson<String>(json['channelId']),
      hidden: serializer.fromJson<bool>(json['hidden']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'channelId': serializer.toJson<String>(channelId),
      'hidden': serializer.toJson<bool>(hidden),
      'syncVersion': serializer.toJson<int>(syncVersion),
    };
  }

  ChannelPreferenceRow copyWith(
          {String? channelId, bool? hidden, int? syncVersion}) =>
      ChannelPreferenceRow(
        channelId: channelId ?? this.channelId,
        hidden: hidden ?? this.hidden,
        syncVersion: syncVersion ?? this.syncVersion,
      );
  ChannelPreferenceRow copyWithCompanion(ChannelPreferencesCompanion data) {
    return ChannelPreferenceRow(
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
      syncVersion:
          data.syncVersion.present ? data.syncVersion.value : this.syncVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChannelPreferenceRow(')
          ..write('channelId: $channelId, ')
          ..write('hidden: $hidden, ')
          ..write('syncVersion: $syncVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(channelId, hidden, syncVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChannelPreferenceRow &&
          other.channelId == this.channelId &&
          other.hidden == this.hidden &&
          other.syncVersion == this.syncVersion);
}

class ChannelPreferencesCompanion
    extends UpdateCompanion<ChannelPreferenceRow> {
  final Value<String> channelId;
  final Value<bool> hidden;
  final Value<int> syncVersion;
  final Value<int> rowid;
  const ChannelPreferencesCompanion({
    this.channelId = const Value.absent(),
    this.hidden = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ChannelPreferencesCompanion.insert({
    required String channelId,
    required bool hidden,
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : channelId = Value(channelId),
        hidden = Value(hidden);
  static Insertable<ChannelPreferenceRow> custom({
    Expression<String>? channelId,
    Expression<bool>? hidden,
    Expression<int>? syncVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (channelId != null) 'channel_id': channelId,
      if (hidden != null) 'hidden': hidden,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ChannelPreferencesCompanion copyWith(
      {Value<String>? channelId,
      Value<bool>? hidden,
      Value<int>? syncVersion,
      Value<int>? rowid}) {
    return ChannelPreferencesCompanion(
      channelId: channelId ?? this.channelId,
      hidden: hidden ?? this.hidden,
      syncVersion: syncVersion ?? this.syncVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (channelId.present) {
      map['channel_id'] = Variable<String>(channelId.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChannelPreferencesCompanion(')
          ..write('channelId: $channelId, ')
          ..write('hidden: $hidden, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, TransactionRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TransactionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessDateMeta =
      const VerificationMeta('businessDate');
  @override
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
      'business_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _occurredAtMeta =
      const VerificationMeta('occurredAt');
  @override
  late final GeneratedColumn<String> occurredAt = GeneratedColumn<String>(
      'occurred_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _recordedAtMeta =
      const VerificationMeta('recordedAt');
  @override
  late final GeneratedColumn<String> recordedAt = GeneratedColumn<String>(
      'recorded_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _contactIdMeta =
      const VerificationMeta('contactId');
  @override
  late final GeneratedColumn<String> contactId = GeneratedColumn<String>(
      'contact_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _counterpartyNameMeta =
      const VerificationMeta('counterpartyName');
  @override
  late final GeneratedColumn<String> counterpartyName = GeneratedColumn<String>(
      'counterparty_name', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _counterpartyPhoneMeta =
      const VerificationMeta('counterpartyPhone');
  @override
  late final GeneratedColumn<String> counterpartyPhone =
      GeneratedColumn<String>('counterparty_phone', aliasedName, true,
          type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
      'amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _currencyMeta =
      const VerificationMeta('currency');
  @override
  late final GeneratedColumn<String> currency = GeneratedColumn<String>(
      'currency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _channelIdMeta =
      const VerificationMeta('channelId');
  @override
  late final GeneratedColumn<String> channelId = GeneratedColumn<String>(
      'channel_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
      fields = GeneratedColumn<String>('fields', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: const Constant('{}'))
          .withConverter<Map<String, dynamic>>(
              $TransactionsTable.$converterfields);
  static const VerificationMeta _entryKindMeta =
      const VerificationMeta('entryKind');
  @override
  late final GeneratedColumn<String> entryKind = GeneratedColumn<String>(
      'entry_kind', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('payment'));
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
      'source', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('manual'));
  static const VerificationMeta _captureIdMeta =
      const VerificationMeta('captureId');
  @override
  late final GeneratedColumn<String> captureId = GeneratedColumn<String>(
      'capture_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _captureRowIndexMeta =
      const VerificationMeta('captureRowIndex');
  @override
  late final GeneratedColumn<int> captureRowIndex = GeneratedColumn<int>(
      'capture_row_index', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _duplicateStateMeta =
      const VerificationMeta('duplicateState');
  @override
  late final GeneratedColumn<String> duplicateState = GeneratedColumn<String>(
      'duplicate_state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('none'));
  static const VerificationMeta _duplicateOfMeta =
      const VerificationMeta('duplicateOf');
  @override
  late final GeneratedColumn<String> duplicateOf = GeneratedColumn<String>(
      'duplicate_of', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _versionMeta =
      const VerificationMeta('version');
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
      'version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _syncVersionMeta =
      const VerificationMeta('syncVersion');
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
      'sync_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessDate,
        occurredAt,
        recordedAt,
        contactId,
        counterpartyName,
        counterpartyPhone,
        amount,
        currency,
        channelId,
        status,
        note,
        fields,
        entryKind,
        source,
        captureId,
        captureRowIndex,
        duplicateState,
        duplicateOf,
        version,
        syncVersion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(Insertable<TransactionRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_date')) {
      context.handle(
          _businessDateMeta,
          businessDate.isAcceptableOrUnknown(
              data['business_date']!, _businessDateMeta));
    } else if (isInserting) {
      context.missing(_businessDateMeta);
    }
    if (data.containsKey('occurred_at')) {
      context.handle(
          _occurredAtMeta,
          occurredAt.isAcceptableOrUnknown(
              data['occurred_at']!, _occurredAtMeta));
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
          _recordedAtMeta,
          recordedAt.isAcceptableOrUnknown(
              data['recorded_at']!, _recordedAtMeta));
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('contact_id')) {
      context.handle(_contactIdMeta,
          contactId.isAcceptableOrUnknown(data['contact_id']!, _contactIdMeta));
    }
    if (data.containsKey('counterparty_name')) {
      context.handle(
          _counterpartyNameMeta,
          counterpartyName.isAcceptableOrUnknown(
              data['counterparty_name']!, _counterpartyNameMeta));
    }
    if (data.containsKey('counterparty_phone')) {
      context.handle(
          _counterpartyPhoneMeta,
          counterpartyPhone.isAcceptableOrUnknown(
              data['counterparty_phone']!, _counterpartyPhoneMeta));
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('currency')) {
      context.handle(_currencyMeta,
          currency.isAcceptableOrUnknown(data['currency']!, _currencyMeta));
    } else if (isInserting) {
      context.missing(_currencyMeta);
    }
    if (data.containsKey('channel_id')) {
      context.handle(_channelIdMeta,
          channelId.isAcceptableOrUnknown(data['channel_id']!, _channelIdMeta));
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('entry_kind')) {
      context.handle(_entryKindMeta,
          entryKind.isAcceptableOrUnknown(data['entry_kind']!, _entryKindMeta));
    }
    if (data.containsKey('source')) {
      context.handle(_sourceMeta,
          source.isAcceptableOrUnknown(data['source']!, _sourceMeta));
    }
    if (data.containsKey('capture_id')) {
      context.handle(_captureIdMeta,
          captureId.isAcceptableOrUnknown(data['capture_id']!, _captureIdMeta));
    }
    if (data.containsKey('capture_row_index')) {
      context.handle(
          _captureRowIndexMeta,
          captureRowIndex.isAcceptableOrUnknown(
              data['capture_row_index']!, _captureRowIndexMeta));
    }
    if (data.containsKey('duplicate_state')) {
      context.handle(
          _duplicateStateMeta,
          duplicateState.isAcceptableOrUnknown(
              data['duplicate_state']!, _duplicateStateMeta));
    }
    if (data.containsKey('duplicate_of')) {
      context.handle(
          _duplicateOfMeta,
          duplicateOf.isAcceptableOrUnknown(
              data['duplicate_of']!, _duplicateOfMeta));
    }
    if (data.containsKey('version')) {
      context.handle(_versionMeta,
          version.isAcceptableOrUnknown(data['version']!, _versionMeta));
    }
    if (data.containsKey('sync_version')) {
      context.handle(
          _syncVersionMeta,
          syncVersion.isAcceptableOrUnknown(
              data['sync_version']!, _syncVersionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TransactionRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TransactionRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_date'])!,
      occurredAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}occurred_at']),
      recordedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}recorded_at'])!,
      contactId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}contact_id']),
      counterpartyName: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}counterparty_name']),
      counterpartyPhone: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}counterparty_phone']),
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      currency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}currency'])!,
      channelId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}channel_id']),
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      fields: $TransactionsTable.$converterfields.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}fields'])!),
      entryKind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}entry_kind'])!,
      source: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}source'])!,
      captureId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}capture_id']),
      captureRowIndex: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}capture_row_index']),
      duplicateState: attachedDatabase.typeMapping.read(
          DriftSqlType.string, data['${effectivePrefix}duplicate_state'])!,
      duplicateOf: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}duplicate_of']),
      version: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}version'])!,
      syncVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sync_version'])!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, dynamic>, String> $converterfields =
      const JsonMapConverter();
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final String id;
  final String businessDate;
  final String? occurredAt;
  final String recordedAt;
  final String? contactId;
  final String? counterpartyName;
  final String? counterpartyPhone;
  final int amount;
  final String currency;
  final String? channelId;
  final String status;
  final String? note;

  /// Values of the ledger's extra text columns, by column key.
  final Map<String, dynamic> fields;
  final String entryKind;
  final String source;
  final String? captureId;
  final int? captureRowIndex;
  final String duplicateState;
  final String? duplicateOf;
  final int version;
  final int syncVersion;
  const TransactionRow(
      {required this.id,
      required this.businessDate,
      this.occurredAt,
      required this.recordedAt,
      this.contactId,
      this.counterpartyName,
      this.counterpartyPhone,
      required this.amount,
      required this.currency,
      this.channelId,
      required this.status,
      this.note,
      required this.fields,
      required this.entryKind,
      required this.source,
      this.captureId,
      this.captureRowIndex,
      required this.duplicateState,
      this.duplicateOf,
      required this.version,
      required this.syncVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_date'] = Variable<String>(businessDate);
    if (!nullToAbsent || occurredAt != null) {
      map['occurred_at'] = Variable<String>(occurredAt);
    }
    map['recorded_at'] = Variable<String>(recordedAt);
    if (!nullToAbsent || contactId != null) {
      map['contact_id'] = Variable<String>(contactId);
    }
    if (!nullToAbsent || counterpartyName != null) {
      map['counterparty_name'] = Variable<String>(counterpartyName);
    }
    if (!nullToAbsent || counterpartyPhone != null) {
      map['counterparty_phone'] = Variable<String>(counterpartyPhone);
    }
    map['amount'] = Variable<int>(amount);
    map['currency'] = Variable<String>(currency);
    if (!nullToAbsent || channelId != null) {
      map['channel_id'] = Variable<String>(channelId);
    }
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    {
      map['fields'] =
          Variable<String>($TransactionsTable.$converterfields.toSql(fields));
    }
    map['entry_kind'] = Variable<String>(entryKind);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || captureId != null) {
      map['capture_id'] = Variable<String>(captureId);
    }
    if (!nullToAbsent || captureRowIndex != null) {
      map['capture_row_index'] = Variable<int>(captureRowIndex);
    }
    map['duplicate_state'] = Variable<String>(duplicateState);
    if (!nullToAbsent || duplicateOf != null) {
      map['duplicate_of'] = Variable<String>(duplicateOf);
    }
    map['version'] = Variable<int>(version);
    map['sync_version'] = Variable<int>(syncVersion);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      businessDate: Value(businessDate),
      occurredAt: occurredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(occurredAt),
      recordedAt: Value(recordedAt),
      contactId: contactId == null && nullToAbsent
          ? const Value.absent()
          : Value(contactId),
      counterpartyName: counterpartyName == null && nullToAbsent
          ? const Value.absent()
          : Value(counterpartyName),
      counterpartyPhone: counterpartyPhone == null && nullToAbsent
          ? const Value.absent()
          : Value(counterpartyPhone),
      amount: Value(amount),
      currency: Value(currency),
      channelId: channelId == null && nullToAbsent
          ? const Value.absent()
          : Value(channelId),
      status: Value(status),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      fields: Value(fields),
      entryKind: Value(entryKind),
      source: Value(source),
      captureId: captureId == null && nullToAbsent
          ? const Value.absent()
          : Value(captureId),
      captureRowIndex: captureRowIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(captureRowIndex),
      duplicateState: Value(duplicateState),
      duplicateOf: duplicateOf == null && nullToAbsent
          ? const Value.absent()
          : Value(duplicateOf),
      version: Value(version),
      syncVersion: Value(syncVersion),
    );
  }

  factory TransactionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<String>(json['id']),
      businessDate: serializer.fromJson<String>(json['businessDate']),
      occurredAt: serializer.fromJson<String?>(json['occurredAt']),
      recordedAt: serializer.fromJson<String>(json['recordedAt']),
      contactId: serializer.fromJson<String?>(json['contactId']),
      counterpartyName: serializer.fromJson<String?>(json['counterpartyName']),
      counterpartyPhone:
          serializer.fromJson<String?>(json['counterpartyPhone']),
      amount: serializer.fromJson<int>(json['amount']),
      currency: serializer.fromJson<String>(json['currency']),
      channelId: serializer.fromJson<String?>(json['channelId']),
      status: serializer.fromJson<String>(json['status']),
      note: serializer.fromJson<String?>(json['note']),
      fields: serializer.fromJson<Map<String, dynamic>>(json['fields']),
      entryKind: serializer.fromJson<String>(json['entryKind']),
      source: serializer.fromJson<String>(json['source']),
      captureId: serializer.fromJson<String?>(json['captureId']),
      captureRowIndex: serializer.fromJson<int?>(json['captureRowIndex']),
      duplicateState: serializer.fromJson<String>(json['duplicateState']),
      duplicateOf: serializer.fromJson<String?>(json['duplicateOf']),
      version: serializer.fromJson<int>(json['version']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessDate': serializer.toJson<String>(businessDate),
      'occurredAt': serializer.toJson<String?>(occurredAt),
      'recordedAt': serializer.toJson<String>(recordedAt),
      'contactId': serializer.toJson<String?>(contactId),
      'counterpartyName': serializer.toJson<String?>(counterpartyName),
      'counterpartyPhone': serializer.toJson<String?>(counterpartyPhone),
      'amount': serializer.toJson<int>(amount),
      'currency': serializer.toJson<String>(currency),
      'channelId': serializer.toJson<String?>(channelId),
      'status': serializer.toJson<String>(status),
      'note': serializer.toJson<String?>(note),
      'fields': serializer.toJson<Map<String, dynamic>>(fields),
      'entryKind': serializer.toJson<String>(entryKind),
      'source': serializer.toJson<String>(source),
      'captureId': serializer.toJson<String?>(captureId),
      'captureRowIndex': serializer.toJson<int?>(captureRowIndex),
      'duplicateState': serializer.toJson<String>(duplicateState),
      'duplicateOf': serializer.toJson<String?>(duplicateOf),
      'version': serializer.toJson<int>(version),
      'syncVersion': serializer.toJson<int>(syncVersion),
    };
  }

  TransactionRow copyWith(
          {String? id,
          String? businessDate,
          Value<String?> occurredAt = const Value.absent(),
          String? recordedAt,
          Value<String?> contactId = const Value.absent(),
          Value<String?> counterpartyName = const Value.absent(),
          Value<String?> counterpartyPhone = const Value.absent(),
          int? amount,
          String? currency,
          Value<String?> channelId = const Value.absent(),
          String? status,
          Value<String?> note = const Value.absent(),
          Map<String, dynamic>? fields,
          String? entryKind,
          String? source,
          Value<String?> captureId = const Value.absent(),
          Value<int?> captureRowIndex = const Value.absent(),
          String? duplicateState,
          Value<String?> duplicateOf = const Value.absent(),
          int? version,
          int? syncVersion}) =>
      TransactionRow(
        id: id ?? this.id,
        businessDate: businessDate ?? this.businessDate,
        occurredAt: occurredAt.present ? occurredAt.value : this.occurredAt,
        recordedAt: recordedAt ?? this.recordedAt,
        contactId: contactId.present ? contactId.value : this.contactId,
        counterpartyName: counterpartyName.present
            ? counterpartyName.value
            : this.counterpartyName,
        counterpartyPhone: counterpartyPhone.present
            ? counterpartyPhone.value
            : this.counterpartyPhone,
        amount: amount ?? this.amount,
        currency: currency ?? this.currency,
        channelId: channelId.present ? channelId.value : this.channelId,
        status: status ?? this.status,
        note: note.present ? note.value : this.note,
        fields: fields ?? this.fields,
        entryKind: entryKind ?? this.entryKind,
        source: source ?? this.source,
        captureId: captureId.present ? captureId.value : this.captureId,
        captureRowIndex: captureRowIndex.present
            ? captureRowIndex.value
            : this.captureRowIndex,
        duplicateState: duplicateState ?? this.duplicateState,
        duplicateOf: duplicateOf.present ? duplicateOf.value : this.duplicateOf,
        version: version ?? this.version,
        syncVersion: syncVersion ?? this.syncVersion,
      );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      businessDate: data.businessDate.present
          ? data.businessDate.value
          : this.businessDate,
      occurredAt:
          data.occurredAt.present ? data.occurredAt.value : this.occurredAt,
      recordedAt:
          data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
      contactId: data.contactId.present ? data.contactId.value : this.contactId,
      counterpartyName: data.counterpartyName.present
          ? data.counterpartyName.value
          : this.counterpartyName,
      counterpartyPhone: data.counterpartyPhone.present
          ? data.counterpartyPhone.value
          : this.counterpartyPhone,
      amount: data.amount.present ? data.amount.value : this.amount,
      currency: data.currency.present ? data.currency.value : this.currency,
      channelId: data.channelId.present ? data.channelId.value : this.channelId,
      status: data.status.present ? data.status.value : this.status,
      note: data.note.present ? data.note.value : this.note,
      fields: data.fields.present ? data.fields.value : this.fields,
      entryKind: data.entryKind.present ? data.entryKind.value : this.entryKind,
      source: data.source.present ? data.source.value : this.source,
      captureId: data.captureId.present ? data.captureId.value : this.captureId,
      captureRowIndex: data.captureRowIndex.present
          ? data.captureRowIndex.value
          : this.captureRowIndex,
      duplicateState: data.duplicateState.present
          ? data.duplicateState.value
          : this.duplicateState,
      duplicateOf:
          data.duplicateOf.present ? data.duplicateOf.value : this.duplicateOf,
      version: data.version.present ? data.version.value : this.version,
      syncVersion:
          data.syncVersion.present ? data.syncVersion.value : this.syncVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('businessDate: $businessDate, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('contactId: $contactId, ')
          ..write('counterpartyName: $counterpartyName, ')
          ..write('counterpartyPhone: $counterpartyPhone, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('channelId: $channelId, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('fields: $fields, ')
          ..write('entryKind: $entryKind, ')
          ..write('source: $source, ')
          ..write('captureId: $captureId, ')
          ..write('captureRowIndex: $captureRowIndex, ')
          ..write('duplicateState: $duplicateState, ')
          ..write('duplicateOf: $duplicateOf, ')
          ..write('version: $version, ')
          ..write('syncVersion: $syncVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
        id,
        businessDate,
        occurredAt,
        recordedAt,
        contactId,
        counterpartyName,
        counterpartyPhone,
        amount,
        currency,
        channelId,
        status,
        note,
        fields,
        entryKind,
        source,
        captureId,
        captureRowIndex,
        duplicateState,
        duplicateOf,
        version,
        syncVersion
      ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.businessDate == this.businessDate &&
          other.occurredAt == this.occurredAt &&
          other.recordedAt == this.recordedAt &&
          other.contactId == this.contactId &&
          other.counterpartyName == this.counterpartyName &&
          other.counterpartyPhone == this.counterpartyPhone &&
          other.amount == this.amount &&
          other.currency == this.currency &&
          other.channelId == this.channelId &&
          other.status == this.status &&
          other.note == this.note &&
          other.fields == this.fields &&
          other.entryKind == this.entryKind &&
          other.source == this.source &&
          other.captureId == this.captureId &&
          other.captureRowIndex == this.captureRowIndex &&
          other.duplicateState == this.duplicateState &&
          other.duplicateOf == this.duplicateOf &&
          other.version == this.version &&
          other.syncVersion == this.syncVersion);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<String> id;
  final Value<String> businessDate;
  final Value<String?> occurredAt;
  final Value<String> recordedAt;
  final Value<String?> contactId;
  final Value<String?> counterpartyName;
  final Value<String?> counterpartyPhone;
  final Value<int> amount;
  final Value<String> currency;
  final Value<String?> channelId;
  final Value<String> status;
  final Value<String?> note;
  final Value<Map<String, dynamic>> fields;
  final Value<String> entryKind;
  final Value<String> source;
  final Value<String?> captureId;
  final Value<int?> captureRowIndex;
  final Value<String> duplicateState;
  final Value<String?> duplicateOf;
  final Value<int> version;
  final Value<int> syncVersion;
  final Value<int> rowid;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.occurredAt = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.contactId = const Value.absent(),
    this.counterpartyName = const Value.absent(),
    this.counterpartyPhone = const Value.absent(),
    this.amount = const Value.absent(),
    this.currency = const Value.absent(),
    this.channelId = const Value.absent(),
    this.status = const Value.absent(),
    this.note = const Value.absent(),
    this.fields = const Value.absent(),
    this.entryKind = const Value.absent(),
    this.source = const Value.absent(),
    this.captureId = const Value.absent(),
    this.captureRowIndex = const Value.absent(),
    this.duplicateState = const Value.absent(),
    this.duplicateOf = const Value.absent(),
    this.version = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  TransactionsCompanion.insert({
    required String id,
    required String businessDate,
    this.occurredAt = const Value.absent(),
    required String recordedAt,
    this.contactId = const Value.absent(),
    this.counterpartyName = const Value.absent(),
    this.counterpartyPhone = const Value.absent(),
    required int amount,
    required String currency,
    this.channelId = const Value.absent(),
    required String status,
    this.note = const Value.absent(),
    this.fields = const Value.absent(),
    this.entryKind = const Value.absent(),
    this.source = const Value.absent(),
    this.captureId = const Value.absent(),
    this.captureRowIndex = const Value.absent(),
    this.duplicateState = const Value.absent(),
    this.duplicateOf = const Value.absent(),
    this.version = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessDate = Value(businessDate),
        recordedAt = Value(recordedAt),
        amount = Value(amount),
        currency = Value(currency),
        status = Value(status);
  static Insertable<TransactionRow> custom({
    Expression<String>? id,
    Expression<String>? businessDate,
    Expression<String>? occurredAt,
    Expression<String>? recordedAt,
    Expression<String>? contactId,
    Expression<String>? counterpartyName,
    Expression<String>? counterpartyPhone,
    Expression<int>? amount,
    Expression<String>? currency,
    Expression<String>? channelId,
    Expression<String>? status,
    Expression<String>? note,
    Expression<String>? fields,
    Expression<String>? entryKind,
    Expression<String>? source,
    Expression<String>? captureId,
    Expression<int>? captureRowIndex,
    Expression<String>? duplicateState,
    Expression<String>? duplicateOf,
    Expression<int>? version,
    Expression<int>? syncVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessDate != null) 'business_date': businessDate,
      if (occurredAt != null) 'occurred_at': occurredAt,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (contactId != null) 'contact_id': contactId,
      if (counterpartyName != null) 'counterparty_name': counterpartyName,
      if (counterpartyPhone != null) 'counterparty_phone': counterpartyPhone,
      if (amount != null) 'amount': amount,
      if (currency != null) 'currency': currency,
      if (channelId != null) 'channel_id': channelId,
      if (status != null) 'status': status,
      if (note != null) 'note': note,
      if (fields != null) 'fields': fields,
      if (entryKind != null) 'entry_kind': entryKind,
      if (source != null) 'source': source,
      if (captureId != null) 'capture_id': captureId,
      if (captureRowIndex != null) 'capture_row_index': captureRowIndex,
      if (duplicateState != null) 'duplicate_state': duplicateState,
      if (duplicateOf != null) 'duplicate_of': duplicateOf,
      if (version != null) 'version': version,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  TransactionsCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessDate,
      Value<String?>? occurredAt,
      Value<String>? recordedAt,
      Value<String?>? contactId,
      Value<String?>? counterpartyName,
      Value<String?>? counterpartyPhone,
      Value<int>? amount,
      Value<String>? currency,
      Value<String?>? channelId,
      Value<String>? status,
      Value<String?>? note,
      Value<Map<String, dynamic>>? fields,
      Value<String>? entryKind,
      Value<String>? source,
      Value<String?>? captureId,
      Value<int?>? captureRowIndex,
      Value<String>? duplicateState,
      Value<String?>? duplicateOf,
      Value<int>? version,
      Value<int>? syncVersion,
      Value<int>? rowid}) {
    return TransactionsCompanion(
      id: id ?? this.id,
      businessDate: businessDate ?? this.businessDate,
      occurredAt: occurredAt ?? this.occurredAt,
      recordedAt: recordedAt ?? this.recordedAt,
      contactId: contactId ?? this.contactId,
      counterpartyName: counterpartyName ?? this.counterpartyName,
      counterpartyPhone: counterpartyPhone ?? this.counterpartyPhone,
      amount: amount ?? this.amount,
      currency: currency ?? this.currency,
      channelId: channelId ?? this.channelId,
      status: status ?? this.status,
      note: note ?? this.note,
      fields: fields ?? this.fields,
      entryKind: entryKind ?? this.entryKind,
      source: source ?? this.source,
      captureId: captureId ?? this.captureId,
      captureRowIndex: captureRowIndex ?? this.captureRowIndex,
      duplicateState: duplicateState ?? this.duplicateState,
      duplicateOf: duplicateOf ?? this.duplicateOf,
      version: version ?? this.version,
      syncVersion: syncVersion ?? this.syncVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (occurredAt.present) {
      map['occurred_at'] = Variable<String>(occurredAt.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<String>(recordedAt.value);
    }
    if (contactId.present) {
      map['contact_id'] = Variable<String>(contactId.value);
    }
    if (counterpartyName.present) {
      map['counterparty_name'] = Variable<String>(counterpartyName.value);
    }
    if (counterpartyPhone.present) {
      map['counterparty_phone'] = Variable<String>(counterpartyPhone.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (currency.present) {
      map['currency'] = Variable<String>(currency.value);
    }
    if (channelId.present) {
      map['channel_id'] = Variable<String>(channelId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (fields.present) {
      map['fields'] = Variable<String>(
          $TransactionsTable.$converterfields.toSql(fields.value));
    }
    if (entryKind.present) {
      map['entry_kind'] = Variable<String>(entryKind.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (captureId.present) {
      map['capture_id'] = Variable<String>(captureId.value);
    }
    if (captureRowIndex.present) {
      map['capture_row_index'] = Variable<int>(captureRowIndex.value);
    }
    if (duplicateState.present) {
      map['duplicate_state'] = Variable<String>(duplicateState.value);
    }
    if (duplicateOf.present) {
      map['duplicate_of'] = Variable<String>(duplicateOf.value);
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('businessDate: $businessDate, ')
          ..write('occurredAt: $occurredAt, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('contactId: $contactId, ')
          ..write('counterpartyName: $counterpartyName, ')
          ..write('counterpartyPhone: $counterpartyPhone, ')
          ..write('amount: $amount, ')
          ..write('currency: $currency, ')
          ..write('channelId: $channelId, ')
          ..write('status: $status, ')
          ..write('note: $note, ')
          ..write('fields: $fields, ')
          ..write('entryKind: $entryKind, ')
          ..write('source: $source, ')
          ..write('captureId: $captureId, ')
          ..write('captureRowIndex: $captureRowIndex, ')
          ..write('duplicateState: $duplicateState, ')
          ..write('duplicateOf: $duplicateOf, ')
          ..write('version: $version, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CapturesTable extends Captures
    with TableInfo<$CapturesTable, CaptureRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CapturesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
      'id', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _businessDateMeta =
      const VerificationMeta('businessDate');
  @override
  late final GeneratedColumn<String> businessDate = GeneratedColumn<String>(
      'business_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _takenAtMeta =
      const VerificationMeta('takenAt');
  @override
  late final GeneratedColumn<String> takenAt = GeneratedColumn<String>(
      'taken_at', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _pageKindMeta =
      const VerificationMeta('pageKind');
  @override
  late final GeneratedColumn<String> pageKind = GeneratedColumn<String>(
      'page_kind', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _errorCodeMeta =
      const VerificationMeta('errorCode');
  @override
  late final GeneratedColumn<String> errorCode = GeneratedColumn<String>(
      'error_code', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _hasResultMeta =
      const VerificationMeta('hasResult');
  @override
  late final GeneratedColumn<bool> hasResult = GeneratedColumn<bool>(
      'has_result', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("has_result" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _imageDeletedMeta =
      const VerificationMeta('imageDeleted');
  @override
  late final GeneratedColumn<bool> imageDeleted = GeneratedColumn<bool>(
      'image_deleted', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("image_deleted" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _committedAtMeta =
      const VerificationMeta('committedAt');
  @override
  late final GeneratedColumn<String> committedAt = GeneratedColumn<String>(
      'committed_at', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _resultJsonMeta =
      const VerificationMeta('resultJson');
  @override
  late final GeneratedColumn<String> resultJson = GeneratedColumn<String>(
      'result_json', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _syncVersionMeta =
      const VerificationMeta('syncVersion');
  @override
  late final GeneratedColumn<int> syncVersion = GeneratedColumn<int>(
      'sync_version', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        businessDate,
        takenAt,
        status,
        pageKind,
        errorCode,
        hasResult,
        imageDeleted,
        committedAt,
        resultJson,
        syncVersion
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'captures';
  @override
  VerificationContext validateIntegrity(Insertable<CaptureRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('business_date')) {
      context.handle(
          _businessDateMeta,
          businessDate.isAcceptableOrUnknown(
              data['business_date']!, _businessDateMeta));
    } else if (isInserting) {
      context.missing(_businessDateMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(_takenAtMeta,
          takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta));
    } else if (isInserting) {
      context.missing(_takenAtMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    } else if (isInserting) {
      context.missing(_statusMeta);
    }
    if (data.containsKey('page_kind')) {
      context.handle(_pageKindMeta,
          pageKind.isAcceptableOrUnknown(data['page_kind']!, _pageKindMeta));
    }
    if (data.containsKey('error_code')) {
      context.handle(_errorCodeMeta,
          errorCode.isAcceptableOrUnknown(data['error_code']!, _errorCodeMeta));
    }
    if (data.containsKey('has_result')) {
      context.handle(_hasResultMeta,
          hasResult.isAcceptableOrUnknown(data['has_result']!, _hasResultMeta));
    }
    if (data.containsKey('image_deleted')) {
      context.handle(
          _imageDeletedMeta,
          imageDeleted.isAcceptableOrUnknown(
              data['image_deleted']!, _imageDeletedMeta));
    }
    if (data.containsKey('committed_at')) {
      context.handle(
          _committedAtMeta,
          committedAt.isAcceptableOrUnknown(
              data['committed_at']!, _committedAtMeta));
    }
    if (data.containsKey('result_json')) {
      context.handle(
          _resultJsonMeta,
          resultJson.isAcceptableOrUnknown(
              data['result_json']!, _resultJsonMeta));
    }
    if (data.containsKey('sync_version')) {
      context.handle(
          _syncVersionMeta,
          syncVersion.isAcceptableOrUnknown(
              data['sync_version']!, _syncVersionMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CaptureRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CaptureRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      businessDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}business_date'])!,
      takenAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}taken_at'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      pageKind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}page_kind']),
      errorCode: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}error_code']),
      hasResult: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}has_result'])!,
      imageDeleted: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}image_deleted'])!,
      committedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}committed_at']),
      resultJson: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}result_json']),
      syncVersion: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sync_version'])!,
    );
  }

  @override
  $CapturesTable createAlias(String alias) {
    return $CapturesTable(attachedDatabase, alias);
  }
}

class CaptureRow extends DataClass implements Insertable<CaptureRow> {
  final String id;
  final String businessDate;
  final String takenAt;
  final String status;
  final String? pageKind;
  final String? errorCode;
  final bool hasResult;
  final bool imageDeleted;
  final String? committedAt;
  final String? resultJson;
  final int syncVersion;
  const CaptureRow(
      {required this.id,
      required this.businessDate,
      required this.takenAt,
      required this.status,
      this.pageKind,
      this.errorCode,
      required this.hasResult,
      required this.imageDeleted,
      this.committedAt,
      this.resultJson,
      required this.syncVersion});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['business_date'] = Variable<String>(businessDate);
    map['taken_at'] = Variable<String>(takenAt);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || pageKind != null) {
      map['page_kind'] = Variable<String>(pageKind);
    }
    if (!nullToAbsent || errorCode != null) {
      map['error_code'] = Variable<String>(errorCode);
    }
    map['has_result'] = Variable<bool>(hasResult);
    map['image_deleted'] = Variable<bool>(imageDeleted);
    if (!nullToAbsent || committedAt != null) {
      map['committed_at'] = Variable<String>(committedAt);
    }
    if (!nullToAbsent || resultJson != null) {
      map['result_json'] = Variable<String>(resultJson);
    }
    map['sync_version'] = Variable<int>(syncVersion);
    return map;
  }

  CapturesCompanion toCompanion(bool nullToAbsent) {
    return CapturesCompanion(
      id: Value(id),
      businessDate: Value(businessDate),
      takenAt: Value(takenAt),
      status: Value(status),
      pageKind: pageKind == null && nullToAbsent
          ? const Value.absent()
          : Value(pageKind),
      errorCode: errorCode == null && nullToAbsent
          ? const Value.absent()
          : Value(errorCode),
      hasResult: Value(hasResult),
      imageDeleted: Value(imageDeleted),
      committedAt: committedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(committedAt),
      resultJson: resultJson == null && nullToAbsent
          ? const Value.absent()
          : Value(resultJson),
      syncVersion: Value(syncVersion),
    );
  }

  factory CaptureRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CaptureRow(
      id: serializer.fromJson<String>(json['id']),
      businessDate: serializer.fromJson<String>(json['businessDate']),
      takenAt: serializer.fromJson<String>(json['takenAt']),
      status: serializer.fromJson<String>(json['status']),
      pageKind: serializer.fromJson<String?>(json['pageKind']),
      errorCode: serializer.fromJson<String?>(json['errorCode']),
      hasResult: serializer.fromJson<bool>(json['hasResult']),
      imageDeleted: serializer.fromJson<bool>(json['imageDeleted']),
      committedAt: serializer.fromJson<String?>(json['committedAt']),
      resultJson: serializer.fromJson<String?>(json['resultJson']),
      syncVersion: serializer.fromJson<int>(json['syncVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'businessDate': serializer.toJson<String>(businessDate),
      'takenAt': serializer.toJson<String>(takenAt),
      'status': serializer.toJson<String>(status),
      'pageKind': serializer.toJson<String?>(pageKind),
      'errorCode': serializer.toJson<String?>(errorCode),
      'hasResult': serializer.toJson<bool>(hasResult),
      'imageDeleted': serializer.toJson<bool>(imageDeleted),
      'committedAt': serializer.toJson<String?>(committedAt),
      'resultJson': serializer.toJson<String?>(resultJson),
      'syncVersion': serializer.toJson<int>(syncVersion),
    };
  }

  CaptureRow copyWith(
          {String? id,
          String? businessDate,
          String? takenAt,
          String? status,
          Value<String?> pageKind = const Value.absent(),
          Value<String?> errorCode = const Value.absent(),
          bool? hasResult,
          bool? imageDeleted,
          Value<String?> committedAt = const Value.absent(),
          Value<String?> resultJson = const Value.absent(),
          int? syncVersion}) =>
      CaptureRow(
        id: id ?? this.id,
        businessDate: businessDate ?? this.businessDate,
        takenAt: takenAt ?? this.takenAt,
        status: status ?? this.status,
        pageKind: pageKind.present ? pageKind.value : this.pageKind,
        errorCode: errorCode.present ? errorCode.value : this.errorCode,
        hasResult: hasResult ?? this.hasResult,
        imageDeleted: imageDeleted ?? this.imageDeleted,
        committedAt: committedAt.present ? committedAt.value : this.committedAt,
        resultJson: resultJson.present ? resultJson.value : this.resultJson,
        syncVersion: syncVersion ?? this.syncVersion,
      );
  CaptureRow copyWithCompanion(CapturesCompanion data) {
    return CaptureRow(
      id: data.id.present ? data.id.value : this.id,
      businessDate: data.businessDate.present
          ? data.businessDate.value
          : this.businessDate,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      status: data.status.present ? data.status.value : this.status,
      pageKind: data.pageKind.present ? data.pageKind.value : this.pageKind,
      errorCode: data.errorCode.present ? data.errorCode.value : this.errorCode,
      hasResult: data.hasResult.present ? data.hasResult.value : this.hasResult,
      imageDeleted: data.imageDeleted.present
          ? data.imageDeleted.value
          : this.imageDeleted,
      committedAt:
          data.committedAt.present ? data.committedAt.value : this.committedAt,
      resultJson:
          data.resultJson.present ? data.resultJson.value : this.resultJson,
      syncVersion:
          data.syncVersion.present ? data.syncVersion.value : this.syncVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CaptureRow(')
          ..write('id: $id, ')
          ..write('businessDate: $businessDate, ')
          ..write('takenAt: $takenAt, ')
          ..write('status: $status, ')
          ..write('pageKind: $pageKind, ')
          ..write('errorCode: $errorCode, ')
          ..write('hasResult: $hasResult, ')
          ..write('imageDeleted: $imageDeleted, ')
          ..write('committedAt: $committedAt, ')
          ..write('resultJson: $resultJson, ')
          ..write('syncVersion: $syncVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, businessDate, takenAt, status, pageKind,
      errorCode, hasResult, imageDeleted, committedAt, resultJson, syncVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CaptureRow &&
          other.id == this.id &&
          other.businessDate == this.businessDate &&
          other.takenAt == this.takenAt &&
          other.status == this.status &&
          other.pageKind == this.pageKind &&
          other.errorCode == this.errorCode &&
          other.hasResult == this.hasResult &&
          other.imageDeleted == this.imageDeleted &&
          other.committedAt == this.committedAt &&
          other.resultJson == this.resultJson &&
          other.syncVersion == this.syncVersion);
}

class CapturesCompanion extends UpdateCompanion<CaptureRow> {
  final Value<String> id;
  final Value<String> businessDate;
  final Value<String> takenAt;
  final Value<String> status;
  final Value<String?> pageKind;
  final Value<String?> errorCode;
  final Value<bool> hasResult;
  final Value<bool> imageDeleted;
  final Value<String?> committedAt;
  final Value<String?> resultJson;
  final Value<int> syncVersion;
  final Value<int> rowid;
  const CapturesCompanion({
    this.id = const Value.absent(),
    this.businessDate = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.status = const Value.absent(),
    this.pageKind = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.hasResult = const Value.absent(),
    this.imageDeleted = const Value.absent(),
    this.committedAt = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CapturesCompanion.insert({
    required String id,
    required String businessDate,
    required String takenAt,
    required String status,
    this.pageKind = const Value.absent(),
    this.errorCode = const Value.absent(),
    this.hasResult = const Value.absent(),
    this.imageDeleted = const Value.absent(),
    this.committedAt = const Value.absent(),
    this.resultJson = const Value.absent(),
    this.syncVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        businessDate = Value(businessDate),
        takenAt = Value(takenAt),
        status = Value(status);
  static Insertable<CaptureRow> custom({
    Expression<String>? id,
    Expression<String>? businessDate,
    Expression<String>? takenAt,
    Expression<String>? status,
    Expression<String>? pageKind,
    Expression<String>? errorCode,
    Expression<bool>? hasResult,
    Expression<bool>? imageDeleted,
    Expression<String>? committedAt,
    Expression<String>? resultJson,
    Expression<int>? syncVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (businessDate != null) 'business_date': businessDate,
      if (takenAt != null) 'taken_at': takenAt,
      if (status != null) 'status': status,
      if (pageKind != null) 'page_kind': pageKind,
      if (errorCode != null) 'error_code': errorCode,
      if (hasResult != null) 'has_result': hasResult,
      if (imageDeleted != null) 'image_deleted': imageDeleted,
      if (committedAt != null) 'committed_at': committedAt,
      if (resultJson != null) 'result_json': resultJson,
      if (syncVersion != null) 'sync_version': syncVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CapturesCompanion copyWith(
      {Value<String>? id,
      Value<String>? businessDate,
      Value<String>? takenAt,
      Value<String>? status,
      Value<String?>? pageKind,
      Value<String?>? errorCode,
      Value<bool>? hasResult,
      Value<bool>? imageDeleted,
      Value<String?>? committedAt,
      Value<String?>? resultJson,
      Value<int>? syncVersion,
      Value<int>? rowid}) {
    return CapturesCompanion(
      id: id ?? this.id,
      businessDate: businessDate ?? this.businessDate,
      takenAt: takenAt ?? this.takenAt,
      status: status ?? this.status,
      pageKind: pageKind ?? this.pageKind,
      errorCode: errorCode ?? this.errorCode,
      hasResult: hasResult ?? this.hasResult,
      imageDeleted: imageDeleted ?? this.imageDeleted,
      committedAt: committedAt ?? this.committedAt,
      resultJson: resultJson ?? this.resultJson,
      syncVersion: syncVersion ?? this.syncVersion,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (businessDate.present) {
      map['business_date'] = Variable<String>(businessDate.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<String>(takenAt.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (pageKind.present) {
      map['page_kind'] = Variable<String>(pageKind.value);
    }
    if (errorCode.present) {
      map['error_code'] = Variable<String>(errorCode.value);
    }
    if (hasResult.present) {
      map['has_result'] = Variable<bool>(hasResult.value);
    }
    if (imageDeleted.present) {
      map['image_deleted'] = Variable<bool>(imageDeleted.value);
    }
    if (committedAt.present) {
      map['committed_at'] = Variable<String>(committedAt.value);
    }
    if (resultJson.present) {
      map['result_json'] = Variable<String>(resultJson.value);
    }
    if (syncVersion.present) {
      map['sync_version'] = Variable<int>(syncVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CapturesCompanion(')
          ..write('id: $id, ')
          ..write('businessDate: $businessDate, ')
          ..write('takenAt: $takenAt, ')
          ..write('status: $status, ')
          ..write('pageKind: $pageKind, ')
          ..write('errorCode: $errorCode, ')
          ..write('hasResult: $hasResult, ')
          ..write('imageDeleted: $imageDeleted, ')
          ..write('committedAt: $committedAt, ')
          ..write('resultJson: $resultJson, ')
          ..write('syncVersion: $syncVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OutboxTable extends Outbox with TableInfo<$OutboxTable, OutboxRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OutboxTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<Map<String, dynamic>, String>
      payload = GeneratedColumn<String>('payload', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<Map<String, dynamic>>($OutboxTable.$converterpayload);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
      'item_id', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMsMeta =
      const VerificationMeta('createdAtMs');
  @override
  late final GeneratedColumn<int> createdAtMs = GeneratedColumn<int>(
      'created_at_ms', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _stateMeta = const VerificationMeta('state');
  @override
  late final GeneratedColumn<String> state = GeneratedColumn<String>(
      'state', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('pending'));
  static const VerificationMeta _attemptsMeta =
      const VerificationMeta('attempts');
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
      'attempts', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _rejectReasonMeta =
      const VerificationMeta('rejectReason');
  @override
  late final GeneratedColumn<String> rejectReason = GeneratedColumn<String>(
      'reject_reason', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _rejectErrorsMeta =
      const VerificationMeta('rejectErrors');
  @override
  late final GeneratedColumn<String> rejectErrors = GeneratedColumn<String>(
      'reject_errors', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        kind,
        payload,
        itemId,
        createdAtMs,
        state,
        attempts,
        rejectReason,
        rejectErrors
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'outbox';
  @override
  VerificationContext validateIntegrity(Insertable<OutboxRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('item_id')) {
      context.handle(_itemIdMeta,
          itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta));
    }
    if (data.containsKey('created_at_ms')) {
      context.handle(
          _createdAtMsMeta,
          createdAtMs.isAcceptableOrUnknown(
              data['created_at_ms']!, _createdAtMsMeta));
    } else if (isInserting) {
      context.missing(_createdAtMsMeta);
    }
    if (data.containsKey('state')) {
      context.handle(
          _stateMeta, state.isAcceptableOrUnknown(data['state']!, _stateMeta));
    }
    if (data.containsKey('attempts')) {
      context.handle(_attemptsMeta,
          attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta));
    }
    if (data.containsKey('reject_reason')) {
      context.handle(
          _rejectReasonMeta,
          rejectReason.isAcceptableOrUnknown(
              data['reject_reason']!, _rejectReasonMeta));
    }
    if (data.containsKey('reject_errors')) {
      context.handle(
          _rejectErrorsMeta,
          rejectErrors.isAcceptableOrUnknown(
              data['reject_errors']!, _rejectErrorsMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  OutboxRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OutboxRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      payload: $OutboxTable.$converterpayload.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payload'])!),
      itemId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}item_id']),
      createdAtMs: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}created_at_ms'])!,
      state: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}state'])!,
      attempts: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}attempts'])!,
      rejectReason: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reject_reason']),
      rejectErrors: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}reject_errors']),
    );
  }

  @override
  $OutboxTable createAlias(String alias) {
    return $OutboxTable(attachedDatabase, alias);
  }

  static TypeConverter<Map<String, dynamic>, String> $converterpayload =
      const JsonMapConverter();
}

class OutboxRow extends DataClass implements Insertable<OutboxRow> {
  final int id;
  final String kind;
  final Map<String, dynamic> payload;

  /// The id inside the payload (`id`, `eventId`, `channelId`), for matching the server's answer.
  final String? itemId;
  final int createdAtMs;
  final String state;
  final int attempts;
  final String? rejectReason;
  final String? rejectErrors;
  const OutboxRow(
      {required this.id,
      required this.kind,
      required this.payload,
      this.itemId,
      required this.createdAtMs,
      required this.state,
      required this.attempts,
      this.rejectReason,
      this.rejectErrors});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kind'] = Variable<String>(kind);
    {
      map['payload'] =
          Variable<String>($OutboxTable.$converterpayload.toSql(payload));
    }
    if (!nullToAbsent || itemId != null) {
      map['item_id'] = Variable<String>(itemId);
    }
    map['created_at_ms'] = Variable<int>(createdAtMs);
    map['state'] = Variable<String>(state);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || rejectReason != null) {
      map['reject_reason'] = Variable<String>(rejectReason);
    }
    if (!nullToAbsent || rejectErrors != null) {
      map['reject_errors'] = Variable<String>(rejectErrors);
    }
    return map;
  }

  OutboxCompanion toCompanion(bool nullToAbsent) {
    return OutboxCompanion(
      id: Value(id),
      kind: Value(kind),
      payload: Value(payload),
      itemId:
          itemId == null && nullToAbsent ? const Value.absent() : Value(itemId),
      createdAtMs: Value(createdAtMs),
      state: Value(state),
      attempts: Value(attempts),
      rejectReason: rejectReason == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectReason),
      rejectErrors: rejectErrors == null && nullToAbsent
          ? const Value.absent()
          : Value(rejectErrors),
    );
  }

  factory OutboxRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OutboxRow(
      id: serializer.fromJson<int>(json['id']),
      kind: serializer.fromJson<String>(json['kind']),
      payload: serializer.fromJson<Map<String, dynamic>>(json['payload']),
      itemId: serializer.fromJson<String?>(json['itemId']),
      createdAtMs: serializer.fromJson<int>(json['createdAtMs']),
      state: serializer.fromJson<String>(json['state']),
      attempts: serializer.fromJson<int>(json['attempts']),
      rejectReason: serializer.fromJson<String?>(json['rejectReason']),
      rejectErrors: serializer.fromJson<String?>(json['rejectErrors']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<String>(kind),
      'payload': serializer.toJson<Map<String, dynamic>>(payload),
      'itemId': serializer.toJson<String?>(itemId),
      'createdAtMs': serializer.toJson<int>(createdAtMs),
      'state': serializer.toJson<String>(state),
      'attempts': serializer.toJson<int>(attempts),
      'rejectReason': serializer.toJson<String?>(rejectReason),
      'rejectErrors': serializer.toJson<String?>(rejectErrors),
    };
  }

  OutboxRow copyWith(
          {int? id,
          String? kind,
          Map<String, dynamic>? payload,
          Value<String?> itemId = const Value.absent(),
          int? createdAtMs,
          String? state,
          int? attempts,
          Value<String?> rejectReason = const Value.absent(),
          Value<String?> rejectErrors = const Value.absent()}) =>
      OutboxRow(
        id: id ?? this.id,
        kind: kind ?? this.kind,
        payload: payload ?? this.payload,
        itemId: itemId.present ? itemId.value : this.itemId,
        createdAtMs: createdAtMs ?? this.createdAtMs,
        state: state ?? this.state,
        attempts: attempts ?? this.attempts,
        rejectReason:
            rejectReason.present ? rejectReason.value : this.rejectReason,
        rejectErrors:
            rejectErrors.present ? rejectErrors.value : this.rejectErrors,
      );
  OutboxRow copyWithCompanion(OutboxCompanion data) {
    return OutboxRow(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      payload: data.payload.present ? data.payload.value : this.payload,
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      createdAtMs:
          data.createdAtMs.present ? data.createdAtMs.value : this.createdAtMs,
      state: data.state.present ? data.state.value : this.state,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      rejectReason: data.rejectReason.present
          ? data.rejectReason.value
          : this.rejectReason,
      rejectErrors: data.rejectErrors.present
          ? data.rejectErrors.value
          : this.rejectErrors,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OutboxRow(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('itemId: $itemId, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('rejectReason: $rejectReason, ')
          ..write('rejectErrors: $rejectErrors')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, payload, itemId, createdAtMs, state,
      attempts, rejectReason, rejectErrors);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OutboxRow &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.payload == this.payload &&
          other.itemId == this.itemId &&
          other.createdAtMs == this.createdAtMs &&
          other.state == this.state &&
          other.attempts == this.attempts &&
          other.rejectReason == this.rejectReason &&
          other.rejectErrors == this.rejectErrors);
}

class OutboxCompanion extends UpdateCompanion<OutboxRow> {
  final Value<int> id;
  final Value<String> kind;
  final Value<Map<String, dynamic>> payload;
  final Value<String?> itemId;
  final Value<int> createdAtMs;
  final Value<String> state;
  final Value<int> attempts;
  final Value<String?> rejectReason;
  final Value<String?> rejectErrors;
  const OutboxCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.payload = const Value.absent(),
    this.itemId = const Value.absent(),
    this.createdAtMs = const Value.absent(),
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rejectReason = const Value.absent(),
    this.rejectErrors = const Value.absent(),
  });
  OutboxCompanion.insert({
    this.id = const Value.absent(),
    required String kind,
    required Map<String, dynamic> payload,
    this.itemId = const Value.absent(),
    required int createdAtMs,
    this.state = const Value.absent(),
    this.attempts = const Value.absent(),
    this.rejectReason = const Value.absent(),
    this.rejectErrors = const Value.absent(),
  })  : kind = Value(kind),
        payload = Value(payload),
        createdAtMs = Value(createdAtMs);
  static Insertable<OutboxRow> custom({
    Expression<int>? id,
    Expression<String>? kind,
    Expression<String>? payload,
    Expression<String>? itemId,
    Expression<int>? createdAtMs,
    Expression<String>? state,
    Expression<int>? attempts,
    Expression<String>? rejectReason,
    Expression<String>? rejectErrors,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (payload != null) 'payload': payload,
      if (itemId != null) 'item_id': itemId,
      if (createdAtMs != null) 'created_at_ms': createdAtMs,
      if (state != null) 'state': state,
      if (attempts != null) 'attempts': attempts,
      if (rejectReason != null) 'reject_reason': rejectReason,
      if (rejectErrors != null) 'reject_errors': rejectErrors,
    });
  }

  OutboxCompanion copyWith(
      {Value<int>? id,
      Value<String>? kind,
      Value<Map<String, dynamic>>? payload,
      Value<String?>? itemId,
      Value<int>? createdAtMs,
      Value<String>? state,
      Value<int>? attempts,
      Value<String?>? rejectReason,
      Value<String?>? rejectErrors}) {
    return OutboxCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      payload: payload ?? this.payload,
      itemId: itemId ?? this.itemId,
      createdAtMs: createdAtMs ?? this.createdAtMs,
      state: state ?? this.state,
      attempts: attempts ?? this.attempts,
      rejectReason: rejectReason ?? this.rejectReason,
      rejectErrors: rejectErrors ?? this.rejectErrors,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (payload.present) {
      map['payload'] =
          Variable<String>($OutboxTable.$converterpayload.toSql(payload.value));
    }
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (createdAtMs.present) {
      map['created_at_ms'] = Variable<int>(createdAtMs.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(state.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (rejectReason.present) {
      map['reject_reason'] = Variable<String>(rejectReason.value);
    }
    if (rejectErrors.present) {
      map['reject_errors'] = Variable<String>(rejectErrors.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OutboxCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('payload: $payload, ')
          ..write('itemId: $itemId, ')
          ..write('createdAtMs: $createdAtMs, ')
          ..write('state: $state, ')
          ..write('attempts: $attempts, ')
          ..write('rejectReason: $rejectReason, ')
          ..write('rejectErrors: $rejectErrors')
          ..write(')'))
        .toString();
  }
}

class $SyncStateTable extends SyncState
    with TableInfo<$SyncStateTable, SyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
      'key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
      'value', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_state';
  @override
  VerificationContext validateIntegrity(Insertable<SyncStateRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
          _keyMeta, key.isAcceptableOrUnknown(data['key']!, _keyMeta));
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
          _valueMeta, value.isAcceptableOrUnknown(data['value']!, _valueMeta));
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  SyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncStateRow(
      key: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}key'])!,
      value: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}value'])!,
    );
  }

  @override
  $SyncStateTable createAlias(String alias) {
    return $SyncStateTable(attachedDatabase, alias);
  }
}

class SyncStateRow extends DataClass implements Insertable<SyncStateRow> {
  final String key;
  final String value;
  const SyncStateRow({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SyncStateCompanion toCompanion(bool nullToAbsent) {
    return SyncStateCompanion(
      key: Value(key),
      value: Value(value),
    );
  }

  factory SyncStateRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncStateRow(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
    };
  }

  SyncStateRow copyWith({String? key, String? value}) => SyncStateRow(
        key: key ?? this.key,
        value: value ?? this.value,
      );
  SyncStateRow copyWithCompanion(SyncStateCompanion data) {
    return SyncStateRow(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateRow(')
          ..write('key: $key, ')
          ..write('value: $value')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncStateRow &&
          other.key == this.key &&
          other.value == this.value);
}

class SyncStateCompanion extends UpdateCompanion<SyncStateRow> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SyncStateCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncStateCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  })  : key = Value(key),
        value = Value(value);
  static Insertable<SyncStateRow> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncStateCompanion copyWith(
      {Value<String>? key, Value<String>? value, Value<int>? rowid}) {
    return SyncStateCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncStateCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $LedgersTable ledgers = $LedgersTable(this);
  late final $LedgerColumnsTable ledgerColumns = $LedgerColumnsTable(this);
  late final $ContactsTable contacts = $ContactsTable(this);
  late final $ChannelsTable channels = $ChannelsTable(this);
  late final $ChannelPreferencesTable channelPreferences =
      $ChannelPreferencesTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $CapturesTable captures = $CapturesTable(this);
  late final $OutboxTable outbox = $OutboxTable(this);
  late final $SyncStateTable syncState = $SyncStateTable(this);
  late final Index transactionsDateIdx = Index('transactions_date_idx',
      'CREATE INDEX transactions_date_idx ON transactions (business_date)');
  late final Index transactionsContactIdx = Index('transactions_contact_idx',
      'CREATE INDEX transactions_contact_idx ON transactions (contact_id)');
  late final Index transactionsStatusIdx = Index('transactions_status_idx',
      'CREATE INDEX transactions_status_idx ON transactions (status)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        ledgers,
        ledgerColumns,
        contacts,
        channels,
        channelPreferences,
        transactions,
        captures,
        outbox,
        syncState,
        transactionsDateIdx,
        transactionsContactIdx,
        transactionsStatusIdx
      ];
}

typedef $$LedgersTableCreateCompanionBuilder = LedgersCompanion Function({
  required String id,
  Value<String?> type,
  Value<bool> showTime,
  Value<bool> configured,
  Value<int> syncVersion,
  Value<int> rowid,
});
typedef $$LedgersTableUpdateCompanionBuilder = LedgersCompanion Function({
  Value<String> id,
  Value<String?> type,
  Value<bool> showTime,
  Value<bool> configured,
  Value<int> syncVersion,
  Value<int> rowid,
});

class $$LedgersTableFilterComposer
    extends Composer<_$AppDatabase, $LedgersTable> {
  $$LedgersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get showTime => $composableBuilder(
      column: $table.showTime, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get configured => $composableBuilder(
      column: $table.configured, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnFilters(column));
}

class $$LedgersTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgersTable> {
  $$LedgersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get showTime => $composableBuilder(
      column: $table.showTime, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get configured => $composableBuilder(
      column: $table.configured, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnOrderings(column));
}

class $$LedgersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgersTable> {
  $$LedgersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get showTime =>
      $composableBuilder(column: $table.showTime, builder: (column) => column);

  GeneratedColumn<bool> get configured => $composableBuilder(
      column: $table.configured, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => column);
}

class $$LedgersTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LedgersTable,
    LedgerRow,
    $$LedgersTableFilterComposer,
    $$LedgersTableOrderingComposer,
    $$LedgersTableAnnotationComposer,
    $$LedgersTableCreateCompanionBuilder,
    $$LedgersTableUpdateCompanionBuilder,
    (LedgerRow, BaseReferences<_$AppDatabase, $LedgersTable, LedgerRow>),
    LedgerRow,
    PrefetchHooks Function()> {
  $$LedgersTableTableManager(_$AppDatabase db, $LedgersTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> type = const Value.absent(),
            Value<bool> showTime = const Value.absent(),
            Value<bool> configured = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LedgersCompanion(
            id: id,
            type: type,
            showTime: showTime,
            configured: configured,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> type = const Value.absent(),
            Value<bool> showTime = const Value.absent(),
            Value<bool> configured = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LedgersCompanion.insert(
            id: id,
            type: type,
            showTime: showTime,
            configured: configured,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LedgersTable, LedgerRow>(table),
                    BaseReferences<_$AppDatabase, $LedgersTable, LedgerRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LedgersTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LedgersTable,
    LedgerRow,
    $$LedgersTableFilterComposer,
    $$LedgersTableOrderingComposer,
    $$LedgersTableAnnotationComposer,
    $$LedgersTableCreateCompanionBuilder,
    $$LedgersTableUpdateCompanionBuilder,
    (LedgerRow, BaseReferences<_$AppDatabase, $LedgersTable, LedgerRow>),
    LedgerRow,
    PrefetchHooks Function()>;
typedef $$LedgerColumnsTableCreateCompanionBuilder = LedgerColumnsCompanion
    Function({
  required String id,
  required String ledgerId,
  required String key,
  Value<String?> systemKey,
  required Map<String, dynamic> label,
  required bool required,
  required bool removable,
  required bool hidden,
  required int sortOrder,
  Value<int> syncVersion,
  Value<int> rowid,
});
typedef $$LedgerColumnsTableUpdateCompanionBuilder = LedgerColumnsCompanion
    Function({
  Value<String> id,
  Value<String> ledgerId,
  Value<String> key,
  Value<String?> systemKey,
  Value<Map<String, dynamic>> label,
  Value<bool> required,
  Value<bool> removable,
  Value<bool> hidden,
  Value<int> sortOrder,
  Value<int> syncVersion,
  Value<int> rowid,
});

class $$LedgerColumnsTableFilterComposer
    extends Composer<_$AppDatabase, $LedgerColumnsTable> {
  $$LedgerColumnsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get systemKey => $composableBuilder(
      column: $table.systemKey, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, dynamic>, Map<String, dynamic>,
          String>
      get label => $composableBuilder(
          column: $table.label,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get required => $composableBuilder(
      column: $table.required, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get removable => $composableBuilder(
      column: $table.removable, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnFilters(column));
}

class $$LedgerColumnsTableOrderingComposer
    extends Composer<_$AppDatabase, $LedgerColumnsTable> {
  $$LedgerColumnsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get ledgerId => $composableBuilder(
      column: $table.ledgerId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get systemKey => $composableBuilder(
      column: $table.systemKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get required => $composableBuilder(
      column: $table.required, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get removable => $composableBuilder(
      column: $table.removable, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnOrderings(column));
}

class $$LedgerColumnsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LedgerColumnsTable> {
  $$LedgerColumnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get ledgerId =>
      $composableBuilder(column: $table.ledgerId, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get systemKey =>
      $composableBuilder(column: $table.systemKey, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<bool> get required =>
      $composableBuilder(column: $table.required, builder: (column) => column);

  GeneratedColumn<bool> get removable =>
      $composableBuilder(column: $table.removable, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => column);
}

class $$LedgerColumnsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $LedgerColumnsTable,
    LedgerColumnRow,
    $$LedgerColumnsTableFilterComposer,
    $$LedgerColumnsTableOrderingComposer,
    $$LedgerColumnsTableAnnotationComposer,
    $$LedgerColumnsTableCreateCompanionBuilder,
    $$LedgerColumnsTableUpdateCompanionBuilder,
    (
      LedgerColumnRow,
      BaseReferences<_$AppDatabase, $LedgerColumnsTable, LedgerColumnRow>
    ),
    LedgerColumnRow,
    PrefetchHooks Function()> {
  $$LedgerColumnsTableTableManager(_$AppDatabase db, $LedgerColumnsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LedgerColumnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LedgerColumnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LedgerColumnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> ledgerId = const Value.absent(),
            Value<String> key = const Value.absent(),
            Value<String?> systemKey = const Value.absent(),
            Value<Map<String, dynamic>> label = const Value.absent(),
            Value<bool> required = const Value.absent(),
            Value<bool> removable = const Value.absent(),
            Value<bool> hidden = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LedgerColumnsCompanion(
            id: id,
            ledgerId: ledgerId,
            key: key,
            systemKey: systemKey,
            label: label,
            required: required,
            removable: removable,
            hidden: hidden,
            sortOrder: sortOrder,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String ledgerId,
            required String key,
            Value<String?> systemKey = const Value.absent(),
            required Map<String, dynamic> label,
            required bool required,
            required bool removable,
            required bool hidden,
            required int sortOrder,
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              LedgerColumnsCompanion.insert(
            id: id,
            ledgerId: ledgerId,
            key: key,
            systemKey: systemKey,
            label: label,
            required: required,
            removable: removable,
            hidden: hidden,
            sortOrder: sortOrder,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$LedgerColumnsTable, LedgerColumnRow>(table),
                    BaseReferences<_$AppDatabase, $LedgerColumnsTable,
                        LedgerColumnRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$LedgerColumnsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $LedgerColumnsTable,
    LedgerColumnRow,
    $$LedgerColumnsTableFilterComposer,
    $$LedgerColumnsTableOrderingComposer,
    $$LedgerColumnsTableAnnotationComposer,
    $$LedgerColumnsTableCreateCompanionBuilder,
    $$LedgerColumnsTableUpdateCompanionBuilder,
    (
      LedgerColumnRow,
      BaseReferences<_$AppDatabase, $LedgerColumnsTable, LedgerColumnRow>
    ),
    LedgerColumnRow,
    PrefetchHooks Function()>;
typedef $$ContactsTableCreateCompanionBuilder = ContactsCompanion Function({
  required String id,
  required String name,
  Value<String?> phone,
  Value<String?> notes,
  Value<String> kind,
  Value<Map<String, int>> balances,
  Value<String?> lastEntryAt,
  Value<int> syncVersion,
  Value<int> rowid,
});
typedef $$ContactsTableUpdateCompanionBuilder = ContactsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<String?> phone,
  Value<String?> notes,
  Value<String> kind,
  Value<Map<String, int>> balances,
  Value<String?> lastEntryAt,
  Value<int> syncVersion,
  Value<int> rowid,
});

class $$ContactsTableFilterComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, int>, Map<String, int>, String>
      get balances => $composableBuilder(
          column: $table.balances,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get lastEntryAt => $composableBuilder(
      column: $table.lastEntryAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnFilters(column));
}

class $$ContactsTableOrderingComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get phone => $composableBuilder(
      column: $table.phone, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get balances => $composableBuilder(
      column: $table.balances, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get lastEntryAt => $composableBuilder(
      column: $table.lastEntryAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnOrderings(column));
}

class $$ContactsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ContactsTable> {
  $$ContactsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get phone =>
      $composableBuilder(column: $table.phone, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, int>, String> get balances =>
      $composableBuilder(column: $table.balances, builder: (column) => column);

  GeneratedColumn<String> get lastEntryAt => $composableBuilder(
      column: $table.lastEntryAt, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => column);
}

class $$ContactsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ContactsTable,
    ContactRow,
    $$ContactsTableFilterComposer,
    $$ContactsTableOrderingComposer,
    $$ContactsTableAnnotationComposer,
    $$ContactsTableCreateCompanionBuilder,
    $$ContactsTableUpdateCompanionBuilder,
    (ContactRow, BaseReferences<_$AppDatabase, $ContactsTable, ContactRow>),
    ContactRow,
    PrefetchHooks Function()> {
  $$ContactsTableTableManager(_$AppDatabase db, $ContactsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ContactsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ContactsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ContactsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String?> phone = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<Map<String, int>> balances = const Value.absent(),
            Value<String?> lastEntryAt = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsCompanion(
            id: id,
            name: name,
            phone: phone,
            notes: notes,
            kind: kind,
            balances: balances,
            lastEntryAt: lastEntryAt,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<String?> phone = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<Map<String, int>> balances = const Value.absent(),
            Value<String?> lastEntryAt = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ContactsCompanion.insert(
            id: id,
            name: name,
            phone: phone,
            notes: notes,
            kind: kind,
            balances: balances,
            lastEntryAt: lastEntryAt,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ContactsTable, ContactRow>(table),
                    BaseReferences<_$AppDatabase, $ContactsTable, ContactRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ContactsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ContactsTable,
    ContactRow,
    $$ContactsTableFilterComposer,
    $$ContactsTableOrderingComposer,
    $$ContactsTableAnnotationComposer,
    $$ContactsTableCreateCompanionBuilder,
    $$ContactsTableUpdateCompanionBuilder,
    (ContactRow, BaseReferences<_$AppDatabase, $ContactsTable, ContactRow>),
    ContactRow,
    PrefetchHooks Function()>;
typedef $$ChannelsTableCreateCompanionBuilder = ChannelsCompanion Function({
  required String id,
  Value<String?> key,
  required bool isGlobal,
  required Map<String, dynamic> label,
  required String kind,
  Value<List<String>> aliases,
  required bool enabled,
  required int sortOrder,
  Value<int> syncVersion,
  Value<int> rowid,
});
typedef $$ChannelsTableUpdateCompanionBuilder = ChannelsCompanion Function({
  Value<String> id,
  Value<String?> key,
  Value<bool> isGlobal,
  Value<Map<String, dynamic>> label,
  Value<String> kind,
  Value<List<String>> aliases,
  Value<bool> enabled,
  Value<int> sortOrder,
  Value<int> syncVersion,
  Value<int> rowid,
});

class $$ChannelsTableFilterComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isGlobal => $composableBuilder(
      column: $table.isGlobal, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, dynamic>, Map<String, dynamic>,
          String>
      get label => $composableBuilder(
          column: $table.label,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
      get aliases => $composableBuilder(
          column: $table.aliases,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnFilters(column));
}

class $$ChannelsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isGlobal => $composableBuilder(
      column: $table.isGlobal, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get aliases => $composableBuilder(
      column: $table.aliases, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get enabled => $composableBuilder(
      column: $table.enabled, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnOrderings(column));
}

class $$ChannelsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChannelsTable> {
  $$ChannelsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<bool> get isGlobal =>
      $composableBuilder(column: $table.isGlobal, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get aliases =>
      $composableBuilder(column: $table.aliases, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => column);
}

class $$ChannelsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChannelsTable,
    ChannelRow,
    $$ChannelsTableFilterComposer,
    $$ChannelsTableOrderingComposer,
    $$ChannelsTableAnnotationComposer,
    $$ChannelsTableCreateCompanionBuilder,
    $$ChannelsTableUpdateCompanionBuilder,
    (ChannelRow, BaseReferences<_$AppDatabase, $ChannelsTable, ChannelRow>),
    ChannelRow,
    PrefetchHooks Function()> {
  $$ChannelsTableTableManager(_$AppDatabase db, $ChannelsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String?> key = const Value.absent(),
            Value<bool> isGlobal = const Value.absent(),
            Value<Map<String, dynamic>> label = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<List<String>> aliases = const Value.absent(),
            Value<bool> enabled = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChannelsCompanion(
            id: id,
            key: key,
            isGlobal: isGlobal,
            label: label,
            kind: kind,
            aliases: aliases,
            enabled: enabled,
            sortOrder: sortOrder,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            Value<String?> key = const Value.absent(),
            required bool isGlobal,
            required Map<String, dynamic> label,
            required String kind,
            Value<List<String>> aliases = const Value.absent(),
            required bool enabled,
            required int sortOrder,
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChannelsCompanion.insert(
            id: id,
            key: key,
            isGlobal: isGlobal,
            label: label,
            kind: kind,
            aliases: aliases,
            enabled: enabled,
            sortOrder: sortOrder,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ChannelsTable, ChannelRow>(table),
                    BaseReferences<_$AppDatabase, $ChannelsTable, ChannelRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChannelsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChannelsTable,
    ChannelRow,
    $$ChannelsTableFilterComposer,
    $$ChannelsTableOrderingComposer,
    $$ChannelsTableAnnotationComposer,
    $$ChannelsTableCreateCompanionBuilder,
    $$ChannelsTableUpdateCompanionBuilder,
    (ChannelRow, BaseReferences<_$AppDatabase, $ChannelsTable, ChannelRow>),
    ChannelRow,
    PrefetchHooks Function()>;
typedef $$ChannelPreferencesTableCreateCompanionBuilder
    = ChannelPreferencesCompanion Function({
  required String channelId,
  required bool hidden,
  Value<int> syncVersion,
  Value<int> rowid,
});
typedef $$ChannelPreferencesTableUpdateCompanionBuilder
    = ChannelPreferencesCompanion Function({
  Value<String> channelId,
  Value<bool> hidden,
  Value<int> syncVersion,
  Value<int> rowid,
});

class $$ChannelPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $ChannelPreferencesTable> {
  $$ChannelPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get channelId => $composableBuilder(
      column: $table.channelId, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnFilters(column));
}

class $$ChannelPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChannelPreferencesTable> {
  $$ChannelPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get channelId => $composableBuilder(
      column: $table.channelId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hidden => $composableBuilder(
      column: $table.hidden, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnOrderings(column));
}

class $$ChannelPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChannelPreferencesTable> {
  $$ChannelPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => column);
}

class $$ChannelPreferencesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ChannelPreferencesTable,
    ChannelPreferenceRow,
    $$ChannelPreferencesTableFilterComposer,
    $$ChannelPreferencesTableOrderingComposer,
    $$ChannelPreferencesTableAnnotationComposer,
    $$ChannelPreferencesTableCreateCompanionBuilder,
    $$ChannelPreferencesTableUpdateCompanionBuilder,
    (
      ChannelPreferenceRow,
      BaseReferences<_$AppDatabase, $ChannelPreferencesTable,
          ChannelPreferenceRow>
    ),
    ChannelPreferenceRow,
    PrefetchHooks Function()> {
  $$ChannelPreferencesTableTableManager(
      _$AppDatabase db, $ChannelPreferencesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChannelPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChannelPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChannelPreferencesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> channelId = const Value.absent(),
            Value<bool> hidden = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChannelPreferencesCompanion(
            channelId: channelId,
            hidden: hidden,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String channelId,
            required bool hidden,
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              ChannelPreferencesCompanion.insert(
            channelId: channelId,
            hidden: hidden,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$ChannelPreferencesTable, ChannelPreferenceRow>(
                        table),
                    BaseReferences<_$AppDatabase, $ChannelPreferencesTable,
                        ChannelPreferenceRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ChannelPreferencesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ChannelPreferencesTable,
    ChannelPreferenceRow,
    $$ChannelPreferencesTableFilterComposer,
    $$ChannelPreferencesTableOrderingComposer,
    $$ChannelPreferencesTableAnnotationComposer,
    $$ChannelPreferencesTableCreateCompanionBuilder,
    $$ChannelPreferencesTableUpdateCompanionBuilder,
    (
      ChannelPreferenceRow,
      BaseReferences<_$AppDatabase, $ChannelPreferencesTable,
          ChannelPreferenceRow>
    ),
    ChannelPreferenceRow,
    PrefetchHooks Function()>;
typedef $$TransactionsTableCreateCompanionBuilder = TransactionsCompanion
    Function({
  required String id,
  required String businessDate,
  Value<String?> occurredAt,
  required String recordedAt,
  Value<String?> contactId,
  Value<String?> counterpartyName,
  Value<String?> counterpartyPhone,
  required int amount,
  required String currency,
  Value<String?> channelId,
  required String status,
  Value<String?> note,
  Value<Map<String, dynamic>> fields,
  Value<String> entryKind,
  Value<String> source,
  Value<String?> captureId,
  Value<int?> captureRowIndex,
  Value<String> duplicateState,
  Value<String?> duplicateOf,
  Value<int> version,
  Value<int> syncVersion,
  Value<int> rowid,
});
typedef $$TransactionsTableUpdateCompanionBuilder = TransactionsCompanion
    Function({
  Value<String> id,
  Value<String> businessDate,
  Value<String?> occurredAt,
  Value<String> recordedAt,
  Value<String?> contactId,
  Value<String?> counterpartyName,
  Value<String?> counterpartyPhone,
  Value<int> amount,
  Value<String> currency,
  Value<String?> channelId,
  Value<String> status,
  Value<String?> note,
  Value<Map<String, dynamic>> fields,
  Value<String> entryKind,
  Value<String> source,
  Value<String?> captureId,
  Value<int?> captureRowIndex,
  Value<String> duplicateState,
  Value<String?> duplicateOf,
  Value<int> version,
  Value<int> syncVersion,
  Value<int> rowid,
});

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessDate => $composableBuilder(
      column: $table.businessDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get contactId => $composableBuilder(
      column: $table.contactId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get counterpartyName => $composableBuilder(
      column: $table.counterpartyName,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get counterpartyPhone => $composableBuilder(
      column: $table.counterpartyPhone,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get channelId => $composableBuilder(
      column: $table.channelId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, dynamic>, Map<String, dynamic>,
          String>
      get fields => $composableBuilder(
          column: $table.fields,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get entryKind => $composableBuilder(
      column: $table.entryKind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get captureId => $composableBuilder(
      column: $table.captureId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get captureRowIndex => $composableBuilder(
      column: $table.captureRowIndex,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get duplicateState => $composableBuilder(
      column: $table.duplicateState,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get duplicateOf => $composableBuilder(
      column: $table.duplicateOf, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnFilters(column));
}

class $$TransactionsTableOrderingComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessDate => $composableBuilder(
      column: $table.businessDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get contactId => $composableBuilder(
      column: $table.contactId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get counterpartyName => $composableBuilder(
      column: $table.counterpartyName,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get counterpartyPhone => $composableBuilder(
      column: $table.counterpartyPhone,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get currency => $composableBuilder(
      column: $table.currency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get channelId => $composableBuilder(
      column: $table.channelId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get fields => $composableBuilder(
      column: $table.fields, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get entryKind => $composableBuilder(
      column: $table.entryKind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get source => $composableBuilder(
      column: $table.source, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get captureId => $composableBuilder(
      column: $table.captureId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get captureRowIndex => $composableBuilder(
      column: $table.captureRowIndex,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get duplicateState => $composableBuilder(
      column: $table.duplicateState,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get duplicateOf => $composableBuilder(
      column: $table.duplicateOf, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get version => $composableBuilder(
      column: $table.version, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnOrderings(column));
}

class $$TransactionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessDate => $composableBuilder(
      column: $table.businessDate, builder: (column) => column);

  GeneratedColumn<String> get occurredAt => $composableBuilder(
      column: $table.occurredAt, builder: (column) => column);

  GeneratedColumn<String> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => column);

  GeneratedColumn<String> get contactId =>
      $composableBuilder(column: $table.contactId, builder: (column) => column);

  GeneratedColumn<String> get counterpartyName => $composableBuilder(
      column: $table.counterpartyName, builder: (column) => column);

  GeneratedColumn<String> get counterpartyPhone => $composableBuilder(
      column: $table.counterpartyPhone, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get currency =>
      $composableBuilder(column: $table.currency, builder: (column) => column);

  GeneratedColumn<String> get channelId =>
      $composableBuilder(column: $table.channelId, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get fields =>
      $composableBuilder(column: $table.fields, builder: (column) => column);

  GeneratedColumn<String> get entryKind =>
      $composableBuilder(column: $table.entryKind, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get captureId =>
      $composableBuilder(column: $table.captureId, builder: (column) => column);

  GeneratedColumn<int> get captureRowIndex => $composableBuilder(
      column: $table.captureRowIndex, builder: (column) => column);

  GeneratedColumn<String> get duplicateState => $composableBuilder(
      column: $table.duplicateState, builder: (column) => column);

  GeneratedColumn<String> get duplicateOf => $composableBuilder(
      column: $table.duplicateOf, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => column);
}

class $$TransactionsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $TransactionsTable,
    TransactionRow,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (
      TransactionRow,
      BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow>
    ),
    TransactionRow,
    PrefetchHooks Function()> {
  $$TransactionsTableTableManager(_$AppDatabase db, $TransactionsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TransactionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TransactionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TransactionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessDate = const Value.absent(),
            Value<String?> occurredAt = const Value.absent(),
            Value<String> recordedAt = const Value.absent(),
            Value<String?> contactId = const Value.absent(),
            Value<String?> counterpartyName = const Value.absent(),
            Value<String?> counterpartyPhone = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<String> currency = const Value.absent(),
            Value<String?> channelId = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<Map<String, dynamic>> fields = const Value.absent(),
            Value<String> entryKind = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String?> captureId = const Value.absent(),
            Value<int?> captureRowIndex = const Value.absent(),
            Value<String> duplicateState = const Value.absent(),
            Value<String?> duplicateOf = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsCompanion(
            id: id,
            businessDate: businessDate,
            occurredAt: occurredAt,
            recordedAt: recordedAt,
            contactId: contactId,
            counterpartyName: counterpartyName,
            counterpartyPhone: counterpartyPhone,
            amount: amount,
            currency: currency,
            channelId: channelId,
            status: status,
            note: note,
            fields: fields,
            entryKind: entryKind,
            source: source,
            captureId: captureId,
            captureRowIndex: captureRowIndex,
            duplicateState: duplicateState,
            duplicateOf: duplicateOf,
            version: version,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessDate,
            Value<String?> occurredAt = const Value.absent(),
            required String recordedAt,
            Value<String?> contactId = const Value.absent(),
            Value<String?> counterpartyName = const Value.absent(),
            Value<String?> counterpartyPhone = const Value.absent(),
            required int amount,
            required String currency,
            Value<String?> channelId = const Value.absent(),
            required String status,
            Value<String?> note = const Value.absent(),
            Value<Map<String, dynamic>> fields = const Value.absent(),
            Value<String> entryKind = const Value.absent(),
            Value<String> source = const Value.absent(),
            Value<String?> captureId = const Value.absent(),
            Value<int?> captureRowIndex = const Value.absent(),
            Value<String> duplicateState = const Value.absent(),
            Value<String?> duplicateOf = const Value.absent(),
            Value<int> version = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              TransactionsCompanion.insert(
            id: id,
            businessDate: businessDate,
            occurredAt: occurredAt,
            recordedAt: recordedAt,
            contactId: contactId,
            counterpartyName: counterpartyName,
            counterpartyPhone: counterpartyPhone,
            amount: amount,
            currency: currency,
            channelId: channelId,
            status: status,
            note: note,
            fields: fields,
            entryKind: entryKind,
            source: source,
            captureId: captureId,
            captureRowIndex: captureRowIndex,
            duplicateState: duplicateState,
            duplicateOf: duplicateOf,
            version: version,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TransactionsTable, TransactionRow>(table),
                    BaseReferences<_$AppDatabase, $TransactionsTable,
                        TransactionRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$TransactionsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $TransactionsTable,
    TransactionRow,
    $$TransactionsTableFilterComposer,
    $$TransactionsTableOrderingComposer,
    $$TransactionsTableAnnotationComposer,
    $$TransactionsTableCreateCompanionBuilder,
    $$TransactionsTableUpdateCompanionBuilder,
    (
      TransactionRow,
      BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow>
    ),
    TransactionRow,
    PrefetchHooks Function()>;
typedef $$CapturesTableCreateCompanionBuilder = CapturesCompanion Function({
  required String id,
  required String businessDate,
  required String takenAt,
  required String status,
  Value<String?> pageKind,
  Value<String?> errorCode,
  Value<bool> hasResult,
  Value<bool> imageDeleted,
  Value<String?> committedAt,
  Value<String?> resultJson,
  Value<int> syncVersion,
  Value<int> rowid,
});
typedef $$CapturesTableUpdateCompanionBuilder = CapturesCompanion Function({
  Value<String> id,
  Value<String> businessDate,
  Value<String> takenAt,
  Value<String> status,
  Value<String?> pageKind,
  Value<String?> errorCode,
  Value<bool> hasResult,
  Value<bool> imageDeleted,
  Value<String?> committedAt,
  Value<String?> resultJson,
  Value<int> syncVersion,
  Value<int> rowid,
});

class $$CapturesTableFilterComposer
    extends Composer<_$AppDatabase, $CapturesTable> {
  $$CapturesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get businessDate => $composableBuilder(
      column: $table.businessDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get takenAt => $composableBuilder(
      column: $table.takenAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get pageKind => $composableBuilder(
      column: $table.pageKind, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get errorCode => $composableBuilder(
      column: $table.errorCode, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hasResult => $composableBuilder(
      column: $table.hasResult, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get imageDeleted => $composableBuilder(
      column: $table.imageDeleted, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get committedAt => $composableBuilder(
      column: $table.committedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnFilters(column));
}

class $$CapturesTableOrderingComposer
    extends Composer<_$AppDatabase, $CapturesTable> {
  $$CapturesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get businessDate => $composableBuilder(
      column: $table.businessDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get takenAt => $composableBuilder(
      column: $table.takenAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get pageKind => $composableBuilder(
      column: $table.pageKind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get errorCode => $composableBuilder(
      column: $table.errorCode, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hasResult => $composableBuilder(
      column: $table.hasResult, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get imageDeleted => $composableBuilder(
      column: $table.imageDeleted,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get committedAt => $composableBuilder(
      column: $table.committedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => ColumnOrderings(column));
}

class $$CapturesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CapturesTable> {
  $$CapturesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get businessDate => $composableBuilder(
      column: $table.businessDate, builder: (column) => column);

  GeneratedColumn<String> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get pageKind =>
      $composableBuilder(column: $table.pageKind, builder: (column) => column);

  GeneratedColumn<String> get errorCode =>
      $composableBuilder(column: $table.errorCode, builder: (column) => column);

  GeneratedColumn<bool> get hasResult =>
      $composableBuilder(column: $table.hasResult, builder: (column) => column);

  GeneratedColumn<bool> get imageDeleted => $composableBuilder(
      column: $table.imageDeleted, builder: (column) => column);

  GeneratedColumn<String> get committedAt => $composableBuilder(
      column: $table.committedAt, builder: (column) => column);

  GeneratedColumn<String> get resultJson => $composableBuilder(
      column: $table.resultJson, builder: (column) => column);

  GeneratedColumn<int> get syncVersion => $composableBuilder(
      column: $table.syncVersion, builder: (column) => column);
}

class $$CapturesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CapturesTable,
    CaptureRow,
    $$CapturesTableFilterComposer,
    $$CapturesTableOrderingComposer,
    $$CapturesTableAnnotationComposer,
    $$CapturesTableCreateCompanionBuilder,
    $$CapturesTableUpdateCompanionBuilder,
    (CaptureRow, BaseReferences<_$AppDatabase, $CapturesTable, CaptureRow>),
    CaptureRow,
    PrefetchHooks Function()> {
  $$CapturesTableTableManager(_$AppDatabase db, $CapturesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CapturesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CapturesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CapturesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> businessDate = const Value.absent(),
            Value<String> takenAt = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<String?> pageKind = const Value.absent(),
            Value<String?> errorCode = const Value.absent(),
            Value<bool> hasResult = const Value.absent(),
            Value<bool> imageDeleted = const Value.absent(),
            Value<String?> committedAt = const Value.absent(),
            Value<String?> resultJson = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CapturesCompanion(
            id: id,
            businessDate: businessDate,
            takenAt: takenAt,
            status: status,
            pageKind: pageKind,
            errorCode: errorCode,
            hasResult: hasResult,
            imageDeleted: imageDeleted,
            committedAt: committedAt,
            resultJson: resultJson,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String businessDate,
            required String takenAt,
            required String status,
            Value<String?> pageKind = const Value.absent(),
            Value<String?> errorCode = const Value.absent(),
            Value<bool> hasResult = const Value.absent(),
            Value<bool> imageDeleted = const Value.absent(),
            Value<String?> committedAt = const Value.absent(),
            Value<String?> resultJson = const Value.absent(),
            Value<int> syncVersion = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              CapturesCompanion.insert(
            id: id,
            businessDate: businessDate,
            takenAt: takenAt,
            status: status,
            pageKind: pageKind,
            errorCode: errorCode,
            hasResult: hasResult,
            imageDeleted: imageDeleted,
            committedAt: committedAt,
            resultJson: resultJson,
            syncVersion: syncVersion,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CapturesTable, CaptureRow>(table),
                    BaseReferences<_$AppDatabase, $CapturesTable, CaptureRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$CapturesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CapturesTable,
    CaptureRow,
    $$CapturesTableFilterComposer,
    $$CapturesTableOrderingComposer,
    $$CapturesTableAnnotationComposer,
    $$CapturesTableCreateCompanionBuilder,
    $$CapturesTableUpdateCompanionBuilder,
    (CaptureRow, BaseReferences<_$AppDatabase, $CapturesTable, CaptureRow>),
    CaptureRow,
    PrefetchHooks Function()>;
typedef $$OutboxTableCreateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  required String kind,
  required Map<String, dynamic> payload,
  Value<String?> itemId,
  required int createdAtMs,
  Value<String> state,
  Value<int> attempts,
  Value<String?> rejectReason,
  Value<String?> rejectErrors,
});
typedef $$OutboxTableUpdateCompanionBuilder = OutboxCompanion Function({
  Value<int> id,
  Value<String> kind,
  Value<Map<String, dynamic>> payload,
  Value<String?> itemId,
  Value<int> createdAtMs,
  Value<String> state,
  Value<int> attempts,
  Value<String?> rejectReason,
  Value<String?> rejectErrors,
});

class $$OutboxTableFilterComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<Map<String, dynamic>, Map<String, dynamic>,
          String>
      get payload => $composableBuilder(
          column: $table.payload,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rejectReason => $composableBuilder(
      column: $table.rejectReason, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get rejectErrors => $composableBuilder(
      column: $table.rejectErrors, builder: (column) => ColumnFilters(column));
}

class $$OutboxTableOrderingComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get payload => $composableBuilder(
      column: $table.payload, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get itemId => $composableBuilder(
      column: $table.itemId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get state => $composableBuilder(
      column: $table.state, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get attempts => $composableBuilder(
      column: $table.attempts, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rejectReason => $composableBuilder(
      column: $table.rejectReason,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get rejectErrors => $composableBuilder(
      column: $table.rejectErrors,
      builder: (column) => ColumnOrderings(column));
}

class $$OutboxTableAnnotationComposer
    extends Composer<_$AppDatabase, $OutboxTable> {
  $$OutboxTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Map<String, dynamic>, String> get payload =>
      $composableBuilder(column: $table.payload, builder: (column) => column);

  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get createdAtMs => $composableBuilder(
      column: $table.createdAtMs, builder: (column) => column);

  GeneratedColumn<String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get rejectReason => $composableBuilder(
      column: $table.rejectReason, builder: (column) => column);

  GeneratedColumn<String> get rejectErrors => $composableBuilder(
      column: $table.rejectErrors, builder: (column) => column);
}

class $$OutboxTableTableManager extends RootTableManager<
    _$AppDatabase,
    $OutboxTable,
    OutboxRow,
    $$OutboxTableFilterComposer,
    $$OutboxTableOrderingComposer,
    $$OutboxTableAnnotationComposer,
    $$OutboxTableCreateCompanionBuilder,
    $$OutboxTableUpdateCompanionBuilder,
    (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
    OutboxRow,
    PrefetchHooks Function()> {
  $$OutboxTableTableManager(_$AppDatabase db, $OutboxTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OutboxTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OutboxTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OutboxTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<Map<String, dynamic>> payload = const Value.absent(),
            Value<String?> itemId = const Value.absent(),
            Value<int> createdAtMs = const Value.absent(),
            Value<String> state = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<String?> rejectReason = const Value.absent(),
            Value<String?> rejectErrors = const Value.absent(),
          }) =>
              OutboxCompanion(
            id: id,
            kind: kind,
            payload: payload,
            itemId: itemId,
            createdAtMs: createdAtMs,
            state: state,
            attempts: attempts,
            rejectReason: rejectReason,
            rejectErrors: rejectErrors,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String kind,
            required Map<String, dynamic> payload,
            Value<String?> itemId = const Value.absent(),
            required int createdAtMs,
            Value<String> state = const Value.absent(),
            Value<int> attempts = const Value.absent(),
            Value<String?> rejectReason = const Value.absent(),
            Value<String?> rejectErrors = const Value.absent(),
          }) =>
              OutboxCompanion.insert(
            id: id,
            kind: kind,
            payload: payload,
            itemId: itemId,
            createdAtMs: createdAtMs,
            state: state,
            attempts: attempts,
            rejectReason: rejectReason,
            rejectErrors: rejectErrors,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$OutboxTable, OutboxRow>(table),
                    BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>(
                        db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$OutboxTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $OutboxTable,
    OutboxRow,
    $$OutboxTableFilterComposer,
    $$OutboxTableOrderingComposer,
    $$OutboxTableAnnotationComposer,
    $$OutboxTableCreateCompanionBuilder,
    $$OutboxTableUpdateCompanionBuilder,
    (OutboxRow, BaseReferences<_$AppDatabase, $OutboxTable, OutboxRow>),
    OutboxRow,
    PrefetchHooks Function()>;
typedef $$SyncStateTableCreateCompanionBuilder = SyncStateCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SyncStateTableUpdateCompanionBuilder = SyncStateCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnFilters(column));
}

class $$SyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
      column: $table.key, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get value => $composableBuilder(
      column: $table.value, builder: (column) => ColumnOrderings(column));
}

class $$SyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $SyncStateTable> {
  $$SyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
}

class $$SyncStateTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SyncStateTable,
    SyncStateRow,
    $$SyncStateTableFilterComposer,
    $$SyncStateTableOrderingComposer,
    $$SyncStateTableAnnotationComposer,
    $$SyncStateTableCreateCompanionBuilder,
    $$SyncStateTableUpdateCompanionBuilder,
    (
      SyncStateRow,
      BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>
    ),
    SyncStateRow,
    PrefetchHooks Function()> {
  $$SyncStateTableTableManager(_$AppDatabase db, $SyncStateTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncStateCompanion(
            key: key,
            value: value,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) =>
              SyncStateCompanion.insert(
            key: key,
            value: value,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$SyncStateTable, SyncStateRow>(table),
                    BaseReferences<_$AppDatabase, $SyncStateTable,
                        SyncStateRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SyncStateTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SyncStateTable,
    SyncStateRow,
    $$SyncStateTableFilterComposer,
    $$SyncStateTableOrderingComposer,
    $$SyncStateTableAnnotationComposer,
    $$SyncStateTableCreateCompanionBuilder,
    $$SyncStateTableUpdateCompanionBuilder,
    (
      SyncStateRow,
      BaseReferences<_$AppDatabase, $SyncStateTable, SyncStateRow>
    ),
    SyncStateRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$LedgersTableTableManager get ledgers =>
      $$LedgersTableTableManager(_db, _db.ledgers);
  $$LedgerColumnsTableTableManager get ledgerColumns =>
      $$LedgerColumnsTableTableManager(_db, _db.ledgerColumns);
  $$ContactsTableTableManager get contacts =>
      $$ContactsTableTableManager(_db, _db.contacts);
  $$ChannelsTableTableManager get channels =>
      $$ChannelsTableTableManager(_db, _db.channels);
  $$ChannelPreferencesTableTableManager get channelPreferences =>
      $$ChannelPreferencesTableTableManager(_db, _db.channelPreferences);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$CapturesTableTableManager get captures =>
      $$CapturesTableTableManager(_db, _db.captures);
  $$OutboxTableTableManager get outbox =>
      $$OutboxTableTableManager(_db, _db.outbox);
  $$SyncStateTableTableManager get syncState =>
      $$SyncStateTableTableManager(_db, _db.syncState);
}
