// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $AccountsTable extends Accounts with TableInfo<$AccountsTable, Account> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AccountsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 80),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _typeMeta = const VerificationMeta('type');
  @override
  late final GeneratedColumn<String> type = GeneratedColumn<String>(
      'type', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isLiquidMeta =
      const VerificationMeta('isLiquid');
  @override
  late final GeneratedColumn<bool> isLiquid = GeneratedColumn<bool>(
      'is_liquid', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_liquid" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, type, category, isLiquid, isArchived, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'accounts';
  @override
  VerificationContext validateIntegrity(Insertable<Account> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('type')) {
      context.handle(
          _typeMeta, type.isAcceptableOrUnknown(data['type']!, _typeMeta));
    } else if (isInserting) {
      context.missing(_typeMeta);
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('is_liquid')) {
      context.handle(_isLiquidMeta,
          isLiquid.isAcceptableOrUnknown(data['is_liquid']!, _isLiquidMeta));
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Account map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Account(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      isLiquid: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_liquid'])!,
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $AccountsTable createAlias(String alias) {
    return $AccountsTable(attachedDatabase, alias);
  }
}

class Account extends DataClass implements Insertable<Account> {
  final int id;
  final String name;
  final String type;
  final String category;
  final bool isLiquid;
  final bool isArchived;
  final DateTime createdAt;
  const Account(
      {required this.id,
      required this.name,
      required this.type,
      required this.category,
      required this.isLiquid,
      required this.isArchived,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['type'] = Variable<String>(type);
    map['category'] = Variable<String>(category);
    map['is_liquid'] = Variable<bool>(isLiquid);
    map['is_archived'] = Variable<bool>(isArchived);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  AccountsCompanion toCompanion(bool nullToAbsent) {
    return AccountsCompanion(
      id: Value(id),
      name: Value(name),
      type: Value(type),
      category: Value(category),
      isLiquid: Value(isLiquid),
      isArchived: Value(isArchived),
      createdAt: Value(createdAt),
    );
  }

  factory Account.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Account(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: serializer.fromJson<String>(json['type']),
      category: serializer.fromJson<String>(json['category']),
      isLiquid: serializer.fromJson<bool>(json['isLiquid']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'type': serializer.toJson<String>(type),
      'category': serializer.toJson<String>(category),
      'isLiquid': serializer.toJson<bool>(isLiquid),
      'isArchived': serializer.toJson<bool>(isArchived),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Account copyWith(
          {int? id,
          String? name,
          String? type,
          String? category,
          bool? isLiquid,
          bool? isArchived,
          DateTime? createdAt}) =>
      Account(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type ?? this.type,
        category: category ?? this.category,
        isLiquid: isLiquid ?? this.isLiquid,
        isArchived: isArchived ?? this.isArchived,
        createdAt: createdAt ?? this.createdAt,
      );
  Account copyWithCompanion(AccountsCompanion data) {
    return Account(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      category: data.category.present ? data.category.value : this.category,
      isLiquid: data.isLiquid.present ? data.isLiquid.value : this.isLiquid,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Account(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('isLiquid: $isLiquid, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, type, category, isLiquid, isArchived, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Account &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.category == this.category &&
          other.isLiquid == this.isLiquid &&
          other.isArchived == this.isArchived &&
          other.createdAt == this.createdAt);
}

class AccountsCompanion extends UpdateCompanion<Account> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> type;
  final Value<String> category;
  final Value<bool> isLiquid;
  final Value<bool> isArchived;
  final Value<DateTime> createdAt;
  const AccountsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.category = const Value.absent(),
    this.isLiquid = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  AccountsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String type,
    required String category,
    this.isLiquid = const Value.absent(),
    this.isArchived = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : name = Value(name),
        type = Value(type),
        category = Value(category);
  static Insertable<Account> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<String>? category,
    Expression<bool>? isLiquid,
    Expression<bool>? isArchived,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (category != null) 'category': category,
      if (isLiquid != null) 'is_liquid': isLiquid,
      if (isArchived != null) 'is_archived': isArchived,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  AccountsCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? type,
      Value<String>? category,
      Value<bool>? isLiquid,
      Value<bool>? isArchived,
      Value<DateTime>? createdAt}) {
    return AccountsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      category: category ?? this.category,
      isLiquid: isLiquid ?? this.isLiquid,
      isArchived: isArchived ?? this.isArchived,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(type.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (isLiquid.present) {
      map['is_liquid'] = Variable<bool>(isLiquid.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AccountsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('category: $category, ')
          ..write('isLiquid: $isLiquid, ')
          ..write('isArchived: $isArchived, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $SnapshotsTable extends Snapshots
    with TableInfo<$SnapshotsTable, Snapshot> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SnapshotsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _snapshotDateMeta =
      const VerificationMeta('snapshotDate');
  @override
  late final GeneratedColumn<DateTime> snapshotDate = GeneratedColumn<DateTime>(
      'snapshot_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _totalAssetsMeta =
      const VerificationMeta('totalAssets');
  @override
  late final GeneratedColumn<int> totalAssets = GeneratedColumn<int>(
      'total_assets', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _totalLiabilitiesMeta =
      const VerificationMeta('totalLiabilities');
  @override
  late final GeneratedColumn<int> totalLiabilities = GeneratedColumn<int>(
      'total_liabilities', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _netWorthMeta =
      const VerificationMeta('netWorth');
  @override
  late final GeneratedColumn<int> netWorth = GeneratedColumn<int>(
      'net_worth', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _liquidNetWorthMeta =
      const VerificationMeta('liquidNetWorth');
  @override
  late final GeneratedColumn<int> liquidNetWorth = GeneratedColumn<int>(
      'liquid_net_worth', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        snapshotDate,
        totalAssets,
        totalLiabilities,
        netWorth,
        liquidNetWorth,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'snapshots';
  @override
  VerificationContext validateIntegrity(Insertable<Snapshot> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('snapshot_date')) {
      context.handle(
          _snapshotDateMeta,
          snapshotDate.isAcceptableOrUnknown(
              data['snapshot_date']!, _snapshotDateMeta));
    } else if (isInserting) {
      context.missing(_snapshotDateMeta);
    }
    if (data.containsKey('total_assets')) {
      context.handle(
          _totalAssetsMeta,
          totalAssets.isAcceptableOrUnknown(
              data['total_assets']!, _totalAssetsMeta));
    } else if (isInserting) {
      context.missing(_totalAssetsMeta);
    }
    if (data.containsKey('total_liabilities')) {
      context.handle(
          _totalLiabilitiesMeta,
          totalLiabilities.isAcceptableOrUnknown(
              data['total_liabilities']!, _totalLiabilitiesMeta));
    } else if (isInserting) {
      context.missing(_totalLiabilitiesMeta);
    }
    if (data.containsKey('net_worth')) {
      context.handle(_netWorthMeta,
          netWorth.isAcceptableOrUnknown(data['net_worth']!, _netWorthMeta));
    } else if (isInserting) {
      context.missing(_netWorthMeta);
    }
    if (data.containsKey('liquid_net_worth')) {
      context.handle(
          _liquidNetWorthMeta,
          liquidNetWorth.isAcceptableOrUnknown(
              data['liquid_net_worth']!, _liquidNetWorthMeta));
    } else if (isInserting) {
      context.missing(_liquidNetWorthMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Snapshot map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Snapshot(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      snapshotDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}snapshot_date'])!,
      totalAssets: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_assets'])!,
      totalLiabilities: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}total_liabilities'])!,
      netWorth: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}net_worth'])!,
      liquidNetWorth: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}liquid_net_worth'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
    );
  }

  @override
  $SnapshotsTable createAlias(String alias) {
    return $SnapshotsTable(attachedDatabase, alias);
  }
}

class Snapshot extends DataClass implements Insertable<Snapshot> {
  final int id;
  final DateTime snapshotDate;
  final int totalAssets;
  final int totalLiabilities;
  final int netWorth;
  final int liquidNetWorth;
  final String? notes;
  const Snapshot(
      {required this.id,
      required this.snapshotDate,
      required this.totalAssets,
      required this.totalLiabilities,
      required this.netWorth,
      required this.liquidNetWorth,
      this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['snapshot_date'] = Variable<DateTime>(snapshotDate);
    map['total_assets'] = Variable<int>(totalAssets);
    map['total_liabilities'] = Variable<int>(totalLiabilities);
    map['net_worth'] = Variable<int>(netWorth);
    map['liquid_net_worth'] = Variable<int>(liquidNetWorth);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    return map;
  }

  SnapshotsCompanion toCompanion(bool nullToAbsent) {
    return SnapshotsCompanion(
      id: Value(id),
      snapshotDate: Value(snapshotDate),
      totalAssets: Value(totalAssets),
      totalLiabilities: Value(totalLiabilities),
      netWorth: Value(netWorth),
      liquidNetWorth: Value(liquidNetWorth),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
    );
  }

  factory Snapshot.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Snapshot(
      id: serializer.fromJson<int>(json['id']),
      snapshotDate: serializer.fromJson<DateTime>(json['snapshotDate']),
      totalAssets: serializer.fromJson<int>(json['totalAssets']),
      totalLiabilities: serializer.fromJson<int>(json['totalLiabilities']),
      netWorth: serializer.fromJson<int>(json['netWorth']),
      liquidNetWorth: serializer.fromJson<int>(json['liquidNetWorth']),
      notes: serializer.fromJson<String?>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'snapshotDate': serializer.toJson<DateTime>(snapshotDate),
      'totalAssets': serializer.toJson<int>(totalAssets),
      'totalLiabilities': serializer.toJson<int>(totalLiabilities),
      'netWorth': serializer.toJson<int>(netWorth),
      'liquidNetWorth': serializer.toJson<int>(liquidNetWorth),
      'notes': serializer.toJson<String?>(notes),
    };
  }

  Snapshot copyWith(
          {int? id,
          DateTime? snapshotDate,
          int? totalAssets,
          int? totalLiabilities,
          int? netWorth,
          int? liquidNetWorth,
          Value<String?> notes = const Value.absent()}) =>
      Snapshot(
        id: id ?? this.id,
        snapshotDate: snapshotDate ?? this.snapshotDate,
        totalAssets: totalAssets ?? this.totalAssets,
        totalLiabilities: totalLiabilities ?? this.totalLiabilities,
        netWorth: netWorth ?? this.netWorth,
        liquidNetWorth: liquidNetWorth ?? this.liquidNetWorth,
        notes: notes.present ? notes.value : this.notes,
      );
  Snapshot copyWithCompanion(SnapshotsCompanion data) {
    return Snapshot(
      id: data.id.present ? data.id.value : this.id,
      snapshotDate: data.snapshotDate.present
          ? data.snapshotDate.value
          : this.snapshotDate,
      totalAssets:
          data.totalAssets.present ? data.totalAssets.value : this.totalAssets,
      totalLiabilities: data.totalLiabilities.present
          ? data.totalLiabilities.value
          : this.totalLiabilities,
      netWorth: data.netWorth.present ? data.netWorth.value : this.netWorth,
      liquidNetWorth: data.liquidNetWorth.present
          ? data.liquidNetWorth.value
          : this.liquidNetWorth,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Snapshot(')
          ..write('id: $id, ')
          ..write('snapshotDate: $snapshotDate, ')
          ..write('totalAssets: $totalAssets, ')
          ..write('totalLiabilities: $totalLiabilities, ')
          ..write('netWorth: $netWorth, ')
          ..write('liquidNetWorth: $liquidNetWorth, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, snapshotDate, totalAssets,
      totalLiabilities, netWorth, liquidNetWorth, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Snapshot &&
          other.id == this.id &&
          other.snapshotDate == this.snapshotDate &&
          other.totalAssets == this.totalAssets &&
          other.totalLiabilities == this.totalLiabilities &&
          other.netWorth == this.netWorth &&
          other.liquidNetWorth == this.liquidNetWorth &&
          other.notes == this.notes);
}

class SnapshotsCompanion extends UpdateCompanion<Snapshot> {
  final Value<int> id;
  final Value<DateTime> snapshotDate;
  final Value<int> totalAssets;
  final Value<int> totalLiabilities;
  final Value<int> netWorth;
  final Value<int> liquidNetWorth;
  final Value<String?> notes;
  const SnapshotsCompanion({
    this.id = const Value.absent(),
    this.snapshotDate = const Value.absent(),
    this.totalAssets = const Value.absent(),
    this.totalLiabilities = const Value.absent(),
    this.netWorth = const Value.absent(),
    this.liquidNetWorth = const Value.absent(),
    this.notes = const Value.absent(),
  });
  SnapshotsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime snapshotDate,
    required int totalAssets,
    required int totalLiabilities,
    required int netWorth,
    required int liquidNetWorth,
    this.notes = const Value.absent(),
  })  : snapshotDate = Value(snapshotDate),
        totalAssets = Value(totalAssets),
        totalLiabilities = Value(totalLiabilities),
        netWorth = Value(netWorth),
        liquidNetWorth = Value(liquidNetWorth);
  static Insertable<Snapshot> custom({
    Expression<int>? id,
    Expression<DateTime>? snapshotDate,
    Expression<int>? totalAssets,
    Expression<int>? totalLiabilities,
    Expression<int>? netWorth,
    Expression<int>? liquidNetWorth,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (snapshotDate != null) 'snapshot_date': snapshotDate,
      if (totalAssets != null) 'total_assets': totalAssets,
      if (totalLiabilities != null) 'total_liabilities': totalLiabilities,
      if (netWorth != null) 'net_worth': netWorth,
      if (liquidNetWorth != null) 'liquid_net_worth': liquidNetWorth,
      if (notes != null) 'notes': notes,
    });
  }

  SnapshotsCompanion copyWith(
      {Value<int>? id,
      Value<DateTime>? snapshotDate,
      Value<int>? totalAssets,
      Value<int>? totalLiabilities,
      Value<int>? netWorth,
      Value<int>? liquidNetWorth,
      Value<String?>? notes}) {
    return SnapshotsCompanion(
      id: id ?? this.id,
      snapshotDate: snapshotDate ?? this.snapshotDate,
      totalAssets: totalAssets ?? this.totalAssets,
      totalLiabilities: totalLiabilities ?? this.totalLiabilities,
      netWorth: netWorth ?? this.netWorth,
      liquidNetWorth: liquidNetWorth ?? this.liquidNetWorth,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (snapshotDate.present) {
      map['snapshot_date'] = Variable<DateTime>(snapshotDate.value);
    }
    if (totalAssets.present) {
      map['total_assets'] = Variable<int>(totalAssets.value);
    }
    if (totalLiabilities.present) {
      map['total_liabilities'] = Variable<int>(totalLiabilities.value);
    }
    if (netWorth.present) {
      map['net_worth'] = Variable<int>(netWorth.value);
    }
    if (liquidNetWorth.present) {
      map['liquid_net_worth'] = Variable<int>(liquidNetWorth.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotsCompanion(')
          ..write('id: $id, ')
          ..write('snapshotDate: $snapshotDate, ')
          ..write('totalAssets: $totalAssets, ')
          ..write('totalLiabilities: $totalLiabilities, ')
          ..write('netWorth: $netWorth, ')
          ..write('liquidNetWorth: $liquidNetWorth, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

class $SnapshotEntriesTable extends SnapshotEntries
    with TableInfo<$SnapshotEntriesTable, SnapshotEntry> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SnapshotEntriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _snapshotIdMeta =
      const VerificationMeta('snapshotId');
  @override
  late final GeneratedColumn<int> snapshotId = GeneratedColumn<int>(
      'snapshot_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _accountIdMeta =
      const VerificationMeta('accountId');
  @override
  late final GeneratedColumn<int> accountId = GeneratedColumn<int>(
      'account_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _balanceMeta =
      const VerificationMeta('balance');
  @override
  late final GeneratedColumn<int> balance = GeneratedColumn<int>(
      'balance', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _investedPrincipalMeta =
      const VerificationMeta('investedPrincipal');
  @override
  late final GeneratedColumn<int> investedPrincipal = GeneratedColumn<int>(
      'invested_principal', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns =>
      [id, snapshotId, accountId, balance, investedPrincipal];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'snapshot_entries';
  @override
  VerificationContext validateIntegrity(Insertable<SnapshotEntry> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('snapshot_id')) {
      context.handle(
          _snapshotIdMeta,
          snapshotId.isAcceptableOrUnknown(
              data['snapshot_id']!, _snapshotIdMeta));
    } else if (isInserting) {
      context.missing(_snapshotIdMeta);
    }
    if (data.containsKey('account_id')) {
      context.handle(_accountIdMeta,
          accountId.isAcceptableOrUnknown(data['account_id']!, _accountIdMeta));
    } else if (isInserting) {
      context.missing(_accountIdMeta);
    }
    if (data.containsKey('balance')) {
      context.handle(_balanceMeta,
          balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta));
    } else if (isInserting) {
      context.missing(_balanceMeta);
    }
    if (data.containsKey('invested_principal')) {
      context.handle(
          _investedPrincipalMeta,
          investedPrincipal.isAcceptableOrUnknown(
              data['invested_principal']!, _investedPrincipalMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SnapshotEntry map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SnapshotEntry(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      snapshotId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}snapshot_id'])!,
      accountId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}account_id'])!,
      balance: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}balance'])!,
      investedPrincipal: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}invested_principal']),
    );
  }

  @override
  $SnapshotEntriesTable createAlias(String alias) {
    return $SnapshotEntriesTable(attachedDatabase, alias);
  }
}

class SnapshotEntry extends DataClass implements Insertable<SnapshotEntry> {
  final int id;
  final int snapshotId;
  final int accountId;
  final int balance;
  final int? investedPrincipal;
  const SnapshotEntry(
      {required this.id,
      required this.snapshotId,
      required this.accountId,
      required this.balance,
      this.investedPrincipal});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['snapshot_id'] = Variable<int>(snapshotId);
    map['account_id'] = Variable<int>(accountId);
    map['balance'] = Variable<int>(balance);
    if (!nullToAbsent || investedPrincipal != null) {
      map['invested_principal'] = Variable<int>(investedPrincipal);
    }
    return map;
  }

  SnapshotEntriesCompanion toCompanion(bool nullToAbsent) {
    return SnapshotEntriesCompanion(
      id: Value(id),
      snapshotId: Value(snapshotId),
      accountId: Value(accountId),
      balance: Value(balance),
      investedPrincipal: investedPrincipal == null && nullToAbsent
          ? const Value.absent()
          : Value(investedPrincipal),
    );
  }

  factory SnapshotEntry.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SnapshotEntry(
      id: serializer.fromJson<int>(json['id']),
      snapshotId: serializer.fromJson<int>(json['snapshotId']),
      accountId: serializer.fromJson<int>(json['accountId']),
      balance: serializer.fromJson<int>(json['balance']),
      investedPrincipal: serializer.fromJson<int?>(json['investedPrincipal']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'snapshotId': serializer.toJson<int>(snapshotId),
      'accountId': serializer.toJson<int>(accountId),
      'balance': serializer.toJson<int>(balance),
      'investedPrincipal': serializer.toJson<int?>(investedPrincipal),
    };
  }

  SnapshotEntry copyWith(
          {int? id,
          int? snapshotId,
          int? accountId,
          int? balance,
          Value<int?> investedPrincipal = const Value.absent()}) =>
      SnapshotEntry(
        id: id ?? this.id,
        snapshotId: snapshotId ?? this.snapshotId,
        accountId: accountId ?? this.accountId,
        balance: balance ?? this.balance,
        investedPrincipal: investedPrincipal.present
            ? investedPrincipal.value
            : this.investedPrincipal,
      );
  SnapshotEntry copyWithCompanion(SnapshotEntriesCompanion data) {
    return SnapshotEntry(
      id: data.id.present ? data.id.value : this.id,
      snapshotId:
          data.snapshotId.present ? data.snapshotId.value : this.snapshotId,
      accountId: data.accountId.present ? data.accountId.value : this.accountId,
      balance: data.balance.present ? data.balance.value : this.balance,
      investedPrincipal: data.investedPrincipal.present
          ? data.investedPrincipal.value
          : this.investedPrincipal,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotEntry(')
          ..write('id: $id, ')
          ..write('snapshotId: $snapshotId, ')
          ..write('accountId: $accountId, ')
          ..write('balance: $balance, ')
          ..write('investedPrincipal: $investedPrincipal')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, snapshotId, accountId, balance, investedPrincipal);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SnapshotEntry &&
          other.id == this.id &&
          other.snapshotId == this.snapshotId &&
          other.accountId == this.accountId &&
          other.balance == this.balance &&
          other.investedPrincipal == this.investedPrincipal);
}

class SnapshotEntriesCompanion extends UpdateCompanion<SnapshotEntry> {
  final Value<int> id;
  final Value<int> snapshotId;
  final Value<int> accountId;
  final Value<int> balance;
  final Value<int?> investedPrincipal;
  const SnapshotEntriesCompanion({
    this.id = const Value.absent(),
    this.snapshotId = const Value.absent(),
    this.accountId = const Value.absent(),
    this.balance = const Value.absent(),
    this.investedPrincipal = const Value.absent(),
  });
  SnapshotEntriesCompanion.insert({
    this.id = const Value.absent(),
    required int snapshotId,
    required int accountId,
    required int balance,
    this.investedPrincipal = const Value.absent(),
  })  : snapshotId = Value(snapshotId),
        accountId = Value(accountId),
        balance = Value(balance);
  static Insertable<SnapshotEntry> custom({
    Expression<int>? id,
    Expression<int>? snapshotId,
    Expression<int>? accountId,
    Expression<int>? balance,
    Expression<int>? investedPrincipal,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (snapshotId != null) 'snapshot_id': snapshotId,
      if (accountId != null) 'account_id': accountId,
      if (balance != null) 'balance': balance,
      if (investedPrincipal != null) 'invested_principal': investedPrincipal,
    });
  }

  SnapshotEntriesCompanion copyWith(
      {Value<int>? id,
      Value<int>? snapshotId,
      Value<int>? accountId,
      Value<int>? balance,
      Value<int?>? investedPrincipal}) {
    return SnapshotEntriesCompanion(
      id: id ?? this.id,
      snapshotId: snapshotId ?? this.snapshotId,
      accountId: accountId ?? this.accountId,
      balance: balance ?? this.balance,
      investedPrincipal: investedPrincipal ?? this.investedPrincipal,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (snapshotId.present) {
      map['snapshot_id'] = Variable<int>(snapshotId.value);
    }
    if (accountId.present) {
      map['account_id'] = Variable<int>(accountId.value);
    }
    if (balance.present) {
      map['balance'] = Variable<int>(balance.value);
    }
    if (investedPrincipal.present) {
      map['invested_principal'] = Variable<int>(investedPrincipal.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SnapshotEntriesCompanion(')
          ..write('id: $id, ')
          ..write('snapshotId: $snapshotId, ')
          ..write('accountId: $accountId, ')
          ..write('balance: $balance, ')
          ..write('investedPrincipal: $investedPrincipal')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSetting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _baseCurrencyMeta =
      const VerificationMeta('baseCurrency');
  @override
  late final GeneratedColumn<String> baseCurrency = GeneratedColumn<String>(
      'base_currency', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('INR'));
  static const VerificationMeta _biometricLockEnabledMeta =
      const VerificationMeta('biometricLockEnabled');
  @override
  late final GeneratedColumn<bool> biometricLockEnabled = GeneratedColumn<bool>(
      'biometric_lock_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("biometric_lock_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _privacyMaskEnabledMeta =
      const VerificationMeta('privacyMaskEnabled');
  @override
  late final GeneratedColumn<bool> privacyMaskEnabled = GeneratedColumn<bool>(
      'privacy_mask_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("privacy_mask_enabled" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _hideNetWorthByDefaultMeta =
      const VerificationMeta('hideNetWorthByDefault');
  @override
  late final GeneratedColumn<bool> hideNetWorthByDefault =
      GeneratedColumn<bool>('hide_net_worth_by_default', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("hide_net_worth_by_default" IN (0, 1))'),
          defaultValue: const Constant(true));
  static const VerificationMeta _hideExpensesByDefaultMeta =
      const VerificationMeta('hideExpensesByDefault');
  @override
  late final GeneratedColumn<bool> hideExpensesByDefault =
      GeneratedColumn<bool>('hide_expenses_by_default', aliasedName, false,
          type: DriftSqlType.bool,
          requiredDuringInsert: false,
          defaultConstraints: GeneratedColumn.constraintIsAlways(
              'CHECK ("hide_expenses_by_default" IN (0, 1))'),
          defaultValue: const Constant(false));
  static const VerificationMeta _autoBackupEnabledMeta =
      const VerificationMeta('autoBackupEnabled');
  @override
  late final GeneratedColumn<bool> autoBackupEnabled = GeneratedColumn<bool>(
      'auto_backup_enabled', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("auto_backup_enabled" IN (0, 1))'),
      defaultValue: const Constant(true));
  static const VerificationMeta _lastAutoBackupAtMeta =
      const VerificationMeta('lastAutoBackupAt');
  @override
  late final GeneratedColumn<DateTime> lastAutoBackupAt =
      GeneratedColumn<DateTime>('last_auto_backup_at', aliasedName, true,
          type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
      'onboarding_completed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("onboarding_completed" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        baseCurrency,
        biometricLockEnabled,
        privacyMaskEnabled,
        hideNetWorthByDefault,
        hideExpensesByDefault,
        autoBackupEnabled,
        lastAutoBackupAt,
        onboardingCompleted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(Insertable<AppSetting> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('base_currency')) {
      context.handle(
          _baseCurrencyMeta,
          baseCurrency.isAcceptableOrUnknown(
              data['base_currency']!, _baseCurrencyMeta));
    }
    if (data.containsKey('biometric_lock_enabled')) {
      context.handle(
          _biometricLockEnabledMeta,
          biometricLockEnabled.isAcceptableOrUnknown(
              data['biometric_lock_enabled']!, _biometricLockEnabledMeta));
    }
    if (data.containsKey('privacy_mask_enabled')) {
      context.handle(
          _privacyMaskEnabledMeta,
          privacyMaskEnabled.isAcceptableOrUnknown(
              data['privacy_mask_enabled']!, _privacyMaskEnabledMeta));
    }
    if (data.containsKey('hide_net_worth_by_default')) {
      context.handle(
          _hideNetWorthByDefaultMeta,
          hideNetWorthByDefault.isAcceptableOrUnknown(
              data['hide_net_worth_by_default']!, _hideNetWorthByDefaultMeta));
    }
    if (data.containsKey('hide_expenses_by_default')) {
      context.handle(
          _hideExpensesByDefaultMeta,
          hideExpensesByDefault.isAcceptableOrUnknown(
              data['hide_expenses_by_default']!, _hideExpensesByDefaultMeta));
    }
    if (data.containsKey('auto_backup_enabled')) {
      context.handle(
          _autoBackupEnabledMeta,
          autoBackupEnabled.isAcceptableOrUnknown(
              data['auto_backup_enabled']!, _autoBackupEnabledMeta));
    }
    if (data.containsKey('last_auto_backup_at')) {
      context.handle(
          _lastAutoBackupAtMeta,
          lastAutoBackupAt.isAcceptableOrUnknown(
              data['last_auto_backup_at']!, _lastAutoBackupAtMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
          _onboardingCompletedMeta,
          onboardingCompleted.isAcceptableOrUnknown(
              data['onboarding_completed']!, _onboardingCompletedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      baseCurrency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}base_currency'])!,
      biometricLockEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}biometric_lock_enabled'])!,
      privacyMaskEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}privacy_mask_enabled'])!,
      hideNetWorthByDefault: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}hide_net_worth_by_default'])!,
      hideExpensesByDefault: attachedDatabase.typeMapping.read(
          DriftSqlType.bool,
          data['${effectivePrefix}hide_expenses_by_default'])!,
      autoBackupEnabled: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}auto_backup_enabled'])!,
      lastAutoBackupAt: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}last_auto_backup_at']),
      onboardingCompleted: attachedDatabase.typeMapping.read(
          DriftSqlType.bool, data['${effectivePrefix}onboarding_completed'])!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final String baseCurrency;
  final bool biometricLockEnabled;
  final bool privacyMaskEnabled;
  final bool hideNetWorthByDefault;
  final bool hideExpensesByDefault;
  final bool autoBackupEnabled;
  final DateTime? lastAutoBackupAt;
  final bool onboardingCompleted;
  const AppSetting(
      {required this.id,
      required this.baseCurrency,
      required this.biometricLockEnabled,
      required this.privacyMaskEnabled,
      required this.hideNetWorthByDefault,
      required this.hideExpensesByDefault,
      required this.autoBackupEnabled,
      this.lastAutoBackupAt,
      required this.onboardingCompleted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['base_currency'] = Variable<String>(baseCurrency);
    map['biometric_lock_enabled'] = Variable<bool>(biometricLockEnabled);
    map['privacy_mask_enabled'] = Variable<bool>(privacyMaskEnabled);
    map['hide_net_worth_by_default'] = Variable<bool>(hideNetWorthByDefault);
    map['hide_expenses_by_default'] = Variable<bool>(hideExpensesByDefault);
    map['auto_backup_enabled'] = Variable<bool>(autoBackupEnabled);
    if (!nullToAbsent || lastAutoBackupAt != null) {
      map['last_auto_backup_at'] = Variable<DateTime>(lastAutoBackupAt);
    }
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      baseCurrency: Value(baseCurrency),
      biometricLockEnabled: Value(biometricLockEnabled),
      privacyMaskEnabled: Value(privacyMaskEnabled),
      hideNetWorthByDefault: Value(hideNetWorthByDefault),
      hideExpensesByDefault: Value(hideExpensesByDefault),
      autoBackupEnabled: Value(autoBackupEnabled),
      lastAutoBackupAt: lastAutoBackupAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAutoBackupAt),
      onboardingCompleted: Value(onboardingCompleted),
    );
  }

  factory AppSetting.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      baseCurrency: serializer.fromJson<String>(json['baseCurrency']),
      biometricLockEnabled:
          serializer.fromJson<bool>(json['biometricLockEnabled']),
      privacyMaskEnabled: serializer.fromJson<bool>(json['privacyMaskEnabled']),
      hideNetWorthByDefault:
          serializer.fromJson<bool>(json['hideNetWorthByDefault']),
      hideExpensesByDefault:
          serializer.fromJson<bool>(json['hideExpensesByDefault']),
      autoBackupEnabled: serializer.fromJson<bool>(json['autoBackupEnabled']),
      lastAutoBackupAt:
          serializer.fromJson<DateTime?>(json['lastAutoBackupAt']),
      onboardingCompleted:
          serializer.fromJson<bool>(json['onboardingCompleted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'baseCurrency': serializer.toJson<String>(baseCurrency),
      'biometricLockEnabled': serializer.toJson<bool>(biometricLockEnabled),
      'privacyMaskEnabled': serializer.toJson<bool>(privacyMaskEnabled),
      'hideNetWorthByDefault': serializer.toJson<bool>(hideNetWorthByDefault),
      'hideExpensesByDefault': serializer.toJson<bool>(hideExpensesByDefault),
      'autoBackupEnabled': serializer.toJson<bool>(autoBackupEnabled),
      'lastAutoBackupAt': serializer.toJson<DateTime?>(lastAutoBackupAt),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
    };
  }

  AppSetting copyWith(
          {int? id,
          String? baseCurrency,
          bool? biometricLockEnabled,
          bool? privacyMaskEnabled,
          bool? hideNetWorthByDefault,
          bool? hideExpensesByDefault,
          bool? autoBackupEnabled,
          Value<DateTime?> lastAutoBackupAt = const Value.absent(),
          bool? onboardingCompleted}) =>
      AppSetting(
        id: id ?? this.id,
        baseCurrency: baseCurrency ?? this.baseCurrency,
        biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
        privacyMaskEnabled: privacyMaskEnabled ?? this.privacyMaskEnabled,
        hideNetWorthByDefault:
            hideNetWorthByDefault ?? this.hideNetWorthByDefault,
        hideExpensesByDefault:
            hideExpensesByDefault ?? this.hideExpensesByDefault,
        autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
        lastAutoBackupAt: lastAutoBackupAt.present
            ? lastAutoBackupAt.value
            : this.lastAutoBackupAt,
        onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      baseCurrency: data.baseCurrency.present
          ? data.baseCurrency.value
          : this.baseCurrency,
      biometricLockEnabled: data.biometricLockEnabled.present
          ? data.biometricLockEnabled.value
          : this.biometricLockEnabled,
      privacyMaskEnabled: data.privacyMaskEnabled.present
          ? data.privacyMaskEnabled.value
          : this.privacyMaskEnabled,
      hideNetWorthByDefault: data.hideNetWorthByDefault.present
          ? data.hideNetWorthByDefault.value
          : this.hideNetWorthByDefault,
      hideExpensesByDefault: data.hideExpensesByDefault.present
          ? data.hideExpensesByDefault.value
          : this.hideExpensesByDefault,
      autoBackupEnabled: data.autoBackupEnabled.present
          ? data.autoBackupEnabled.value
          : this.autoBackupEnabled,
      lastAutoBackupAt: data.lastAutoBackupAt.present
          ? data.lastAutoBackupAt.value
          : this.lastAutoBackupAt,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('biometricLockEnabled: $biometricLockEnabled, ')
          ..write('privacyMaskEnabled: $privacyMaskEnabled, ')
          ..write('hideNetWorthByDefault: $hideNetWorthByDefault, ')
          ..write('hideExpensesByDefault: $hideExpensesByDefault, ')
          ..write('autoBackupEnabled: $autoBackupEnabled, ')
          ..write('lastAutoBackupAt: $lastAutoBackupAt, ')
          ..write('onboardingCompleted: $onboardingCompleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      baseCurrency,
      biometricLockEnabled,
      privacyMaskEnabled,
      hideNetWorthByDefault,
      hideExpensesByDefault,
      autoBackupEnabled,
      lastAutoBackupAt,
      onboardingCompleted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.baseCurrency == this.baseCurrency &&
          other.biometricLockEnabled == this.biometricLockEnabled &&
          other.privacyMaskEnabled == this.privacyMaskEnabled &&
          other.hideNetWorthByDefault == this.hideNetWorthByDefault &&
          other.hideExpensesByDefault == this.hideExpensesByDefault &&
          other.autoBackupEnabled == this.autoBackupEnabled &&
          other.lastAutoBackupAt == this.lastAutoBackupAt &&
          other.onboardingCompleted == this.onboardingCompleted);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<String> baseCurrency;
  final Value<bool> biometricLockEnabled;
  final Value<bool> privacyMaskEnabled;
  final Value<bool> hideNetWorthByDefault;
  final Value<bool> hideExpensesByDefault;
  final Value<bool> autoBackupEnabled;
  final Value<DateTime?> lastAutoBackupAt;
  final Value<bool> onboardingCompleted;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.biometricLockEnabled = const Value.absent(),
    this.privacyMaskEnabled = const Value.absent(),
    this.hideNetWorthByDefault = const Value.absent(),
    this.hideExpensesByDefault = const Value.absent(),
    this.autoBackupEnabled = const Value.absent(),
    this.lastAutoBackupAt = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.baseCurrency = const Value.absent(),
    this.biometricLockEnabled = const Value.absent(),
    this.privacyMaskEnabled = const Value.absent(),
    this.hideNetWorthByDefault = const Value.absent(),
    this.hideExpensesByDefault = const Value.absent(),
    this.autoBackupEnabled = const Value.absent(),
    this.lastAutoBackupAt = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<String>? baseCurrency,
    Expression<bool>? biometricLockEnabled,
    Expression<bool>? privacyMaskEnabled,
    Expression<bool>? hideNetWorthByDefault,
    Expression<bool>? hideExpensesByDefault,
    Expression<bool>? autoBackupEnabled,
    Expression<DateTime>? lastAutoBackupAt,
    Expression<bool>? onboardingCompleted,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (baseCurrency != null) 'base_currency': baseCurrency,
      if (biometricLockEnabled != null)
        'biometric_lock_enabled': biometricLockEnabled,
      if (privacyMaskEnabled != null)
        'privacy_mask_enabled': privacyMaskEnabled,
      if (hideNetWorthByDefault != null)
        'hide_net_worth_by_default': hideNetWorthByDefault,
      if (hideExpensesByDefault != null)
        'hide_expenses_by_default': hideExpensesByDefault,
      if (autoBackupEnabled != null) 'auto_backup_enabled': autoBackupEnabled,
      if (lastAutoBackupAt != null) 'last_auto_backup_at': lastAutoBackupAt,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
    });
  }

  AppSettingsCompanion copyWith(
      {Value<int>? id,
      Value<String>? baseCurrency,
      Value<bool>? biometricLockEnabled,
      Value<bool>? privacyMaskEnabled,
      Value<bool>? hideNetWorthByDefault,
      Value<bool>? hideExpensesByDefault,
      Value<bool>? autoBackupEnabled,
      Value<DateTime?>? lastAutoBackupAt,
      Value<bool>? onboardingCompleted}) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      baseCurrency: baseCurrency ?? this.baseCurrency,
      biometricLockEnabled: biometricLockEnabled ?? this.biometricLockEnabled,
      privacyMaskEnabled: privacyMaskEnabled ?? this.privacyMaskEnabled,
      hideNetWorthByDefault:
          hideNetWorthByDefault ?? this.hideNetWorthByDefault,
      hideExpensesByDefault:
          hideExpensesByDefault ?? this.hideExpensesByDefault,
      autoBackupEnabled: autoBackupEnabled ?? this.autoBackupEnabled,
      lastAutoBackupAt: lastAutoBackupAt ?? this.lastAutoBackupAt,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (baseCurrency.present) {
      map['base_currency'] = Variable<String>(baseCurrency.value);
    }
    if (biometricLockEnabled.present) {
      map['biometric_lock_enabled'] =
          Variable<bool>(biometricLockEnabled.value);
    }
    if (privacyMaskEnabled.present) {
      map['privacy_mask_enabled'] = Variable<bool>(privacyMaskEnabled.value);
    }
    if (hideNetWorthByDefault.present) {
      map['hide_net_worth_by_default'] =
          Variable<bool>(hideNetWorthByDefault.value);
    }
    if (hideExpensesByDefault.present) {
      map['hide_expenses_by_default'] =
          Variable<bool>(hideExpensesByDefault.value);
    }
    if (autoBackupEnabled.present) {
      map['auto_backup_enabled'] = Variable<bool>(autoBackupEnabled.value);
    }
    if (lastAutoBackupAt.present) {
      map['last_auto_backup_at'] = Variable<DateTime>(lastAutoBackupAt.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('baseCurrency: $baseCurrency, ')
          ..write('biometricLockEnabled: $biometricLockEnabled, ')
          ..write('privacyMaskEnabled: $privacyMaskEnabled, ')
          ..write('hideNetWorthByDefault: $hideNetWorthByDefault, ')
          ..write('hideExpensesByDefault: $hideExpensesByDefault, ')
          ..write('autoBackupEnabled: $autoBackupEnabled, ')
          ..write('lastAutoBackupAt: $lastAutoBackupAt, ')
          ..write('onboardingCompleted: $onboardingCompleted')
          ..write(')'))
        .toString();
  }
}

class $ExpenseCategoriesTable extends ExpenseCategories
    with TableInfo<$ExpenseCategoriesTable, ExpenseCategory> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpenseCategoriesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 40),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _iconKeyMeta =
      const VerificationMeta('iconKey');
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
      'icon_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _colorValueMeta =
      const VerificationMeta('colorValue');
  @override
  late final GeneratedColumn<int> colorValue = GeneratedColumn<int>(
      'color_value', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _sortOrderMeta =
      const VerificationMeta('sortOrder');
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
      'sort_order', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(0));
  static const VerificationMeta _isArchivedMeta =
      const VerificationMeta('isArchived');
  @override
  late final GeneratedColumn<bool> isArchived = GeneratedColumn<bool>(
      'is_archived', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_archived" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns =>
      [id, name, iconKey, colorValue, sortOrder, isArchived];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expense_categories';
  @override
  VerificationContext validateIntegrity(Insertable<ExpenseCategory> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('icon_key')) {
      context.handle(_iconKeyMeta,
          iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta));
    } else if (isInserting) {
      context.missing(_iconKeyMeta);
    }
    if (data.containsKey('color_value')) {
      context.handle(
          _colorValueMeta,
          colorValue.isAcceptableOrUnknown(
              data['color_value']!, _colorValueMeta));
    } else if (isInserting) {
      context.missing(_colorValueMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(_sortOrderMeta,
          sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta));
    }
    if (data.containsKey('is_archived')) {
      context.handle(
          _isArchivedMeta,
          isArchived.isAcceptableOrUnknown(
              data['is_archived']!, _isArchivedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExpenseCategory map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExpenseCategory(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      iconKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}icon_key'])!,
      colorValue: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}color_value'])!,
      sortOrder: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sort_order'])!,
      isArchived: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_archived'])!,
    );
  }

  @override
  $ExpenseCategoriesTable createAlias(String alias) {
    return $ExpenseCategoriesTable(attachedDatabase, alias);
  }
}

class ExpenseCategory extends DataClass implements Insertable<ExpenseCategory> {
  final int id;
  final String name;
  final String iconKey;
  final int colorValue;
  final int sortOrder;
  final bool isArchived;
  const ExpenseCategory(
      {required this.id,
      required this.name,
      required this.iconKey,
      required this.colorValue,
      required this.sortOrder,
      required this.isArchived});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    map['icon_key'] = Variable<String>(iconKey);
    map['color_value'] = Variable<int>(colorValue);
    map['sort_order'] = Variable<int>(sortOrder);
    map['is_archived'] = Variable<bool>(isArchived);
    return map;
  }

  ExpenseCategoriesCompanion toCompanion(bool nullToAbsent) {
    return ExpenseCategoriesCompanion(
      id: Value(id),
      name: Value(name),
      iconKey: Value(iconKey),
      colorValue: Value(colorValue),
      sortOrder: Value(sortOrder),
      isArchived: Value(isArchived),
    );
  }

  factory ExpenseCategory.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExpenseCategory(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      iconKey: serializer.fromJson<String>(json['iconKey']),
      colorValue: serializer.fromJson<int>(json['colorValue']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      isArchived: serializer.fromJson<bool>(json['isArchived']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'iconKey': serializer.toJson<String>(iconKey),
      'colorValue': serializer.toJson<int>(colorValue),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'isArchived': serializer.toJson<bool>(isArchived),
    };
  }

  ExpenseCategory copyWith(
          {int? id,
          String? name,
          String? iconKey,
          int? colorValue,
          int? sortOrder,
          bool? isArchived}) =>
      ExpenseCategory(
        id: id ?? this.id,
        name: name ?? this.name,
        iconKey: iconKey ?? this.iconKey,
        colorValue: colorValue ?? this.colorValue,
        sortOrder: sortOrder ?? this.sortOrder,
        isArchived: isArchived ?? this.isArchived,
      );
  ExpenseCategory copyWithCompanion(ExpenseCategoriesCompanion data) {
    return ExpenseCategory(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      colorValue:
          data.colorValue.present ? data.colorValue.value : this.colorValue,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      isArchived:
          data.isArchived.present ? data.isArchived.value : this.isArchived,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategory(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, iconKey, colorValue, sortOrder, isArchived);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExpenseCategory &&
          other.id == this.id &&
          other.name == this.name &&
          other.iconKey == this.iconKey &&
          other.colorValue == this.colorValue &&
          other.sortOrder == this.sortOrder &&
          other.isArchived == this.isArchived);
}

class ExpenseCategoriesCompanion extends UpdateCompanion<ExpenseCategory> {
  final Value<int> id;
  final Value<String> name;
  final Value<String> iconKey;
  final Value<int> colorValue;
  final Value<int> sortOrder;
  final Value<bool> isArchived;
  const ExpenseCategoriesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.colorValue = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
  });
  ExpenseCategoriesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required String iconKey,
    required int colorValue,
    this.sortOrder = const Value.absent(),
    this.isArchived = const Value.absent(),
  })  : name = Value(name),
        iconKey = Value(iconKey),
        colorValue = Value(colorValue);
  static Insertable<ExpenseCategory> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? iconKey,
    Expression<int>? colorValue,
    Expression<int>? sortOrder,
    Expression<bool>? isArchived,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (iconKey != null) 'icon_key': iconKey,
      if (colorValue != null) 'color_value': colorValue,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (isArchived != null) 'is_archived': isArchived,
    });
  }

  ExpenseCategoriesCompanion copyWith(
      {Value<int>? id,
      Value<String>? name,
      Value<String>? iconKey,
      Value<int>? colorValue,
      Value<int>? sortOrder,
      Value<bool>? isArchived}) {
    return ExpenseCategoriesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      iconKey: iconKey ?? this.iconKey,
      colorValue: colorValue ?? this.colorValue,
      sortOrder: sortOrder ?? this.sortOrder,
      isArchived: isArchived ?? this.isArchived,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (colorValue.present) {
      map['color_value'] = Variable<int>(colorValue.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (isArchived.present) {
      map['is_archived'] = Variable<bool>(isArchived.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpenseCategoriesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('iconKey: $iconKey, ')
          ..write('colorValue: $colorValue, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('isArchived: $isArchived')
          ..write(')'))
        .toString();
  }
}

class $ExpensesTable extends Expenses with TableInfo<$ExpensesTable, Expense> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExpensesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _categoryIdMeta =
      const VerificationMeta('categoryId');
  @override
  late final GeneratedColumn<int> categoryId = GeneratedColumn<int>(
      'category_id', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
      'title', aliasedName, false,
      additionalChecks:
          GeneratedColumn.checkTextLength(minTextLength: 1, maxTextLength: 120),
      type: DriftSqlType.string,
      requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
      'amount', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _expenseDateMeta =
      const VerificationMeta('expenseDate');
  @override
  late final GeneratedColumn<DateTime> expenseDate = GeneratedColumn<DateTime>(
      'expense_date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, categoryId, title, amount, expenseDate, notes, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'expenses';
  @override
  VerificationContext validateIntegrity(Insertable<Expense> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('category_id')) {
      context.handle(
          _categoryIdMeta,
          categoryId.isAcceptableOrUnknown(
              data['category_id']!, _categoryIdMeta));
    } else if (isInserting) {
      context.missing(_categoryIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
          _titleMeta, title.isAcceptableOrUnknown(data['title']!, _titleMeta));
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('expense_date')) {
      context.handle(
          _expenseDateMeta,
          expenseDate.isAcceptableOrUnknown(
              data['expense_date']!, _expenseDateMeta));
    } else if (isInserting) {
      context.missing(_expenseDateMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Expense map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Expense(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      categoryId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}category_id'])!,
      title: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}title'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}amount'])!,
      expenseDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}expense_date'])!,
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes']),
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $ExpensesTable createAlias(String alias) {
    return $ExpensesTable(attachedDatabase, alias);
  }
}

class Expense extends DataClass implements Insertable<Expense> {
  final int id;
  final int categoryId;
  final String title;
  final int amount;
  final DateTime expenseDate;
  final String? notes;
  final DateTime createdAt;
  const Expense(
      {required this.id,
      required this.categoryId,
      required this.title,
      required this.amount,
      required this.expenseDate,
      this.notes,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['category_id'] = Variable<int>(categoryId);
    map['title'] = Variable<String>(title);
    map['amount'] = Variable<int>(amount);
    map['expense_date'] = Variable<DateTime>(expenseDate);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  ExpensesCompanion toCompanion(bool nullToAbsent) {
    return ExpensesCompanion(
      id: Value(id),
      categoryId: Value(categoryId),
      title: Value(title),
      amount: Value(amount),
      expenseDate: Value(expenseDate),
      notes:
          notes == null && nullToAbsent ? const Value.absent() : Value(notes),
      createdAt: Value(createdAt),
    );
  }

  factory Expense.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Expense(
      id: serializer.fromJson<int>(json['id']),
      categoryId: serializer.fromJson<int>(json['categoryId']),
      title: serializer.fromJson<String>(json['title']),
      amount: serializer.fromJson<int>(json['amount']),
      expenseDate: serializer.fromJson<DateTime>(json['expenseDate']),
      notes: serializer.fromJson<String?>(json['notes']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'categoryId': serializer.toJson<int>(categoryId),
      'title': serializer.toJson<String>(title),
      'amount': serializer.toJson<int>(amount),
      'expenseDate': serializer.toJson<DateTime>(expenseDate),
      'notes': serializer.toJson<String?>(notes),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Expense copyWith(
          {int? id,
          int? categoryId,
          String? title,
          int? amount,
          DateTime? expenseDate,
          Value<String?> notes = const Value.absent(),
          DateTime? createdAt}) =>
      Expense(
        id: id ?? this.id,
        categoryId: categoryId ?? this.categoryId,
        title: title ?? this.title,
        amount: amount ?? this.amount,
        expenseDate: expenseDate ?? this.expenseDate,
        notes: notes.present ? notes.value : this.notes,
        createdAt: createdAt ?? this.createdAt,
      );
  Expense copyWithCompanion(ExpensesCompanion data) {
    return Expense(
      id: data.id.present ? data.id.value : this.id,
      categoryId:
          data.categoryId.present ? data.categoryId.value : this.categoryId,
      title: data.title.present ? data.title.value : this.title,
      amount: data.amount.present ? data.amount.value : this.amount,
      expenseDate:
          data.expenseDate.present ? data.expenseDate.value : this.expenseDate,
      notes: data.notes.present ? data.notes.value : this.notes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Expense(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('expenseDate: $expenseDate, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, categoryId, title, amount, expenseDate, notes, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Expense &&
          other.id == this.id &&
          other.categoryId == this.categoryId &&
          other.title == this.title &&
          other.amount == this.amount &&
          other.expenseDate == this.expenseDate &&
          other.notes == this.notes &&
          other.createdAt == this.createdAt);
}

class ExpensesCompanion extends UpdateCompanion<Expense> {
  final Value<int> id;
  final Value<int> categoryId;
  final Value<String> title;
  final Value<int> amount;
  final Value<DateTime> expenseDate;
  final Value<String?> notes;
  final Value<DateTime> createdAt;
  const ExpensesCompanion({
    this.id = const Value.absent(),
    this.categoryId = const Value.absent(),
    this.title = const Value.absent(),
    this.amount = const Value.absent(),
    this.expenseDate = const Value.absent(),
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ExpensesCompanion.insert({
    this.id = const Value.absent(),
    required int categoryId,
    required String title,
    required int amount,
    required DateTime expenseDate,
    this.notes = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : categoryId = Value(categoryId),
        title = Value(title),
        amount = Value(amount),
        expenseDate = Value(expenseDate);
  static Insertable<Expense> custom({
    Expression<int>? id,
    Expression<int>? categoryId,
    Expression<String>? title,
    Expression<int>? amount,
    Expression<DateTime>? expenseDate,
    Expression<String>? notes,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (categoryId != null) 'category_id': categoryId,
      if (title != null) 'title': title,
      if (amount != null) 'amount': amount,
      if (expenseDate != null) 'expense_date': expenseDate,
      if (notes != null) 'notes': notes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ExpensesCompanion copyWith(
      {Value<int>? id,
      Value<int>? categoryId,
      Value<String>? title,
      Value<int>? amount,
      Value<DateTime>? expenseDate,
      Value<String?>? notes,
      Value<DateTime>? createdAt}) {
    return ExpensesCompanion(
      id: id ?? this.id,
      categoryId: categoryId ?? this.categoryId,
      title: title ?? this.title,
      amount: amount ?? this.amount,
      expenseDate: expenseDate ?? this.expenseDate,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (categoryId.present) {
      map['category_id'] = Variable<int>(categoryId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (expenseDate.present) {
      map['expense_date'] = Variable<DateTime>(expenseDate.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExpensesCompanion(')
          ..write('id: $id, ')
          ..write('categoryId: $categoryId, ')
          ..write('title: $title, ')
          ..write('amount: $amount, ')
          ..write('expenseDate: $expenseDate, ')
          ..write('notes: $notes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $AccountsTable accounts = $AccountsTable(this);
  late final $SnapshotsTable snapshots = $SnapshotsTable(this);
  late final $SnapshotEntriesTable snapshotEntries =
      $SnapshotEntriesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $ExpenseCategoriesTable expenseCategories =
      $ExpenseCategoriesTable(this);
  late final $ExpensesTable expenses = $ExpensesTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        accounts,
        snapshots,
        snapshotEntries,
        appSettings,
        expenseCategories,
        expenses
      ];
}

typedef $$AccountsTableCreateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  required String name,
  required String type,
  required String category,
  Value<bool> isLiquid,
  Value<bool> isArchived,
  Value<DateTime> createdAt,
});
typedef $$AccountsTableUpdateCompanionBuilder = AccountsCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> type,
  Value<String> category,
  Value<bool> isLiquid,
  Value<bool> isArchived,
  Value<DateTime> createdAt,
});

class $$AccountsTableFilterComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isLiquid => $composableBuilder(
      column: $table.isLiquid, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$AccountsTableOrderingComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get category => $composableBuilder(
      column: $table.category, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isLiquid => $composableBuilder(
      column: $table.isLiquid, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$AccountsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AccountsTable> {
  $$AccountsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<bool> get isLiquid =>
      $composableBuilder(column: $table.isLiquid, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$AccountsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AccountsTable,
    Account,
    $$AccountsTableFilterComposer,
    $$AccountsTableOrderingComposer,
    $$AccountsTableAnnotationComposer,
    $$AccountsTableCreateCompanionBuilder,
    $$AccountsTableUpdateCompanionBuilder,
    (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
    Account,
    PrefetchHooks Function()> {
  $$AccountsTableTableManager(_$AppDatabase db, $AccountsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AccountsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AccountsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AccountsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> type = const Value.absent(),
            Value<String> category = const Value.absent(),
            Value<bool> isLiquid = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              AccountsCompanion(
            id: id,
            name: name,
            type: type,
            category: category,
            isLiquid: isLiquid,
            isArchived: isArchived,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String type,
            required String category,
            Value<bool> isLiquid = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              AccountsCompanion.insert(
            id: id,
            name: name,
            type: type,
            category: category,
            isLiquid: isLiquid,
            isArchived: isArchived,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AccountsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AccountsTable,
    Account,
    $$AccountsTableFilterComposer,
    $$AccountsTableOrderingComposer,
    $$AccountsTableAnnotationComposer,
    $$AccountsTableCreateCompanionBuilder,
    $$AccountsTableUpdateCompanionBuilder,
    (Account, BaseReferences<_$AppDatabase, $AccountsTable, Account>),
    Account,
    PrefetchHooks Function()>;
typedef $$SnapshotsTableCreateCompanionBuilder = SnapshotsCompanion Function({
  Value<int> id,
  required DateTime snapshotDate,
  required int totalAssets,
  required int totalLiabilities,
  required int netWorth,
  required int liquidNetWorth,
  Value<String?> notes,
});
typedef $$SnapshotsTableUpdateCompanionBuilder = SnapshotsCompanion Function({
  Value<int> id,
  Value<DateTime> snapshotDate,
  Value<int> totalAssets,
  Value<int> totalLiabilities,
  Value<int> netWorth,
  Value<int> liquidNetWorth,
  Value<String?> notes,
});

class $$SnapshotsTableFilterComposer
    extends Composer<_$AppDatabase, $SnapshotsTable> {
  $$SnapshotsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get snapshotDate => $composableBuilder(
      column: $table.snapshotDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalAssets => $composableBuilder(
      column: $table.totalAssets, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get totalLiabilities => $composableBuilder(
      column: $table.totalLiabilities,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get netWorth => $composableBuilder(
      column: $table.netWorth, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get liquidNetWorth => $composableBuilder(
      column: $table.liquidNetWorth,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));
}

class $$SnapshotsTableOrderingComposer
    extends Composer<_$AppDatabase, $SnapshotsTable> {
  $$SnapshotsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get snapshotDate => $composableBuilder(
      column: $table.snapshotDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalAssets => $composableBuilder(
      column: $table.totalAssets, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get totalLiabilities => $composableBuilder(
      column: $table.totalLiabilities,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get netWorth => $composableBuilder(
      column: $table.netWorth, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get liquidNetWorth => $composableBuilder(
      column: $table.liquidNetWorth,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));
}

class $$SnapshotsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SnapshotsTable> {
  $$SnapshotsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get snapshotDate => $composableBuilder(
      column: $table.snapshotDate, builder: (column) => column);

  GeneratedColumn<int> get totalAssets => $composableBuilder(
      column: $table.totalAssets, builder: (column) => column);

  GeneratedColumn<int> get totalLiabilities => $composableBuilder(
      column: $table.totalLiabilities, builder: (column) => column);

  GeneratedColumn<int> get netWorth =>
      $composableBuilder(column: $table.netWorth, builder: (column) => column);

  GeneratedColumn<int> get liquidNetWorth => $composableBuilder(
      column: $table.liquidNetWorth, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);
}

class $$SnapshotsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SnapshotsTable,
    Snapshot,
    $$SnapshotsTableFilterComposer,
    $$SnapshotsTableOrderingComposer,
    $$SnapshotsTableAnnotationComposer,
    $$SnapshotsTableCreateCompanionBuilder,
    $$SnapshotsTableUpdateCompanionBuilder,
    (Snapshot, BaseReferences<_$AppDatabase, $SnapshotsTable, Snapshot>),
    Snapshot,
    PrefetchHooks Function()> {
  $$SnapshotsTableTableManager(_$AppDatabase db, $SnapshotsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SnapshotsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SnapshotsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SnapshotsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<DateTime> snapshotDate = const Value.absent(),
            Value<int> totalAssets = const Value.absent(),
            Value<int> totalLiabilities = const Value.absent(),
            Value<int> netWorth = const Value.absent(),
            Value<int> liquidNetWorth = const Value.absent(),
            Value<String?> notes = const Value.absent(),
          }) =>
              SnapshotsCompanion(
            id: id,
            snapshotDate: snapshotDate,
            totalAssets: totalAssets,
            totalLiabilities: totalLiabilities,
            netWorth: netWorth,
            liquidNetWorth: liquidNetWorth,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required DateTime snapshotDate,
            required int totalAssets,
            required int totalLiabilities,
            required int netWorth,
            required int liquidNetWorth,
            Value<String?> notes = const Value.absent(),
          }) =>
              SnapshotsCompanion.insert(
            id: id,
            snapshotDate: snapshotDate,
            totalAssets: totalAssets,
            totalLiabilities: totalLiabilities,
            netWorth: netWorth,
            liquidNetWorth: liquidNetWorth,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SnapshotsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SnapshotsTable,
    Snapshot,
    $$SnapshotsTableFilterComposer,
    $$SnapshotsTableOrderingComposer,
    $$SnapshotsTableAnnotationComposer,
    $$SnapshotsTableCreateCompanionBuilder,
    $$SnapshotsTableUpdateCompanionBuilder,
    (Snapshot, BaseReferences<_$AppDatabase, $SnapshotsTable, Snapshot>),
    Snapshot,
    PrefetchHooks Function()>;
typedef $$SnapshotEntriesTableCreateCompanionBuilder = SnapshotEntriesCompanion
    Function({
  Value<int> id,
  required int snapshotId,
  required int accountId,
  required int balance,
  Value<int?> investedPrincipal,
});
typedef $$SnapshotEntriesTableUpdateCompanionBuilder = SnapshotEntriesCompanion
    Function({
  Value<int> id,
  Value<int> snapshotId,
  Value<int> accountId,
  Value<int> balance,
  Value<int?> investedPrincipal,
});

class $$SnapshotEntriesTableFilterComposer
    extends Composer<_$AppDatabase, $SnapshotEntriesTable> {
  $$SnapshotEntriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get snapshotId => $composableBuilder(
      column: $table.snapshotId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get balance => $composableBuilder(
      column: $table.balance, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get investedPrincipal => $composableBuilder(
      column: $table.investedPrincipal,
      builder: (column) => ColumnFilters(column));
}

class $$SnapshotEntriesTableOrderingComposer
    extends Composer<_$AppDatabase, $SnapshotEntriesTable> {
  $$SnapshotEntriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get snapshotId => $composableBuilder(
      column: $table.snapshotId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get accountId => $composableBuilder(
      column: $table.accountId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get balance => $composableBuilder(
      column: $table.balance, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get investedPrincipal => $composableBuilder(
      column: $table.investedPrincipal,
      builder: (column) => ColumnOrderings(column));
}

class $$SnapshotEntriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SnapshotEntriesTable> {
  $$SnapshotEntriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get snapshotId => $composableBuilder(
      column: $table.snapshotId, builder: (column) => column);

  GeneratedColumn<int> get accountId =>
      $composableBuilder(column: $table.accountId, builder: (column) => column);

  GeneratedColumn<int> get balance =>
      $composableBuilder(column: $table.balance, builder: (column) => column);

  GeneratedColumn<int> get investedPrincipal => $composableBuilder(
      column: $table.investedPrincipal, builder: (column) => column);
}

class $$SnapshotEntriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $SnapshotEntriesTable,
    SnapshotEntry,
    $$SnapshotEntriesTableFilterComposer,
    $$SnapshotEntriesTableOrderingComposer,
    $$SnapshotEntriesTableAnnotationComposer,
    $$SnapshotEntriesTableCreateCompanionBuilder,
    $$SnapshotEntriesTableUpdateCompanionBuilder,
    (
      SnapshotEntry,
      BaseReferences<_$AppDatabase, $SnapshotEntriesTable, SnapshotEntry>
    ),
    SnapshotEntry,
    PrefetchHooks Function()> {
  $$SnapshotEntriesTableTableManager(
      _$AppDatabase db, $SnapshotEntriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SnapshotEntriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SnapshotEntriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SnapshotEntriesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> snapshotId = const Value.absent(),
            Value<int> accountId = const Value.absent(),
            Value<int> balance = const Value.absent(),
            Value<int?> investedPrincipal = const Value.absent(),
          }) =>
              SnapshotEntriesCompanion(
            id: id,
            snapshotId: snapshotId,
            accountId: accountId,
            balance: balance,
            investedPrincipal: investedPrincipal,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int snapshotId,
            required int accountId,
            required int balance,
            Value<int?> investedPrincipal = const Value.absent(),
          }) =>
              SnapshotEntriesCompanion.insert(
            id: id,
            snapshotId: snapshotId,
            accountId: accountId,
            balance: balance,
            investedPrincipal: investedPrincipal,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$SnapshotEntriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $SnapshotEntriesTable,
    SnapshotEntry,
    $$SnapshotEntriesTableFilterComposer,
    $$SnapshotEntriesTableOrderingComposer,
    $$SnapshotEntriesTableAnnotationComposer,
    $$SnapshotEntriesTableCreateCompanionBuilder,
    $$SnapshotEntriesTableUpdateCompanionBuilder,
    (
      SnapshotEntry,
      BaseReferences<_$AppDatabase, $SnapshotEntriesTable, SnapshotEntry>
    ),
    SnapshotEntry,
    PrefetchHooks Function()>;
typedef $$AppSettingsTableCreateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<int> id,
  Value<String> baseCurrency,
  Value<bool> biometricLockEnabled,
  Value<bool> privacyMaskEnabled,
  Value<bool> hideNetWorthByDefault,
  Value<bool> hideExpensesByDefault,
  Value<bool> autoBackupEnabled,
  Value<DateTime?> lastAutoBackupAt,
  Value<bool> onboardingCompleted,
});
typedef $$AppSettingsTableUpdateCompanionBuilder = AppSettingsCompanion
    Function({
  Value<int> id,
  Value<String> baseCurrency,
  Value<bool> biometricLockEnabled,
  Value<bool> privacyMaskEnabled,
  Value<bool> hideNetWorthByDefault,
  Value<bool> hideExpensesByDefault,
  Value<bool> autoBackupEnabled,
  Value<DateTime?> lastAutoBackupAt,
  Value<bool> onboardingCompleted,
});

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get biometricLockEnabled => $composableBuilder(
      column: $table.biometricLockEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get privacyMaskEnabled => $composableBuilder(
      column: $table.privacyMaskEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hideNetWorthByDefault => $composableBuilder(
      column: $table.hideNetWorthByDefault,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get hideExpensesByDefault => $composableBuilder(
      column: $table.hideExpensesByDefault,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get autoBackupEnabled => $composableBuilder(
      column: $table.autoBackupEnabled,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastAutoBackupAt => $composableBuilder(
      column: $table.lastAutoBackupAt,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnFilters(column));
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get biometricLockEnabled => $composableBuilder(
      column: $table.biometricLockEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get privacyMaskEnabled => $composableBuilder(
      column: $table.privacyMaskEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hideNetWorthByDefault => $composableBuilder(
      column: $table.hideNetWorthByDefault,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get hideExpensesByDefault => $composableBuilder(
      column: $table.hideExpensesByDefault,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get autoBackupEnabled => $composableBuilder(
      column: $table.autoBackupEnabled,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastAutoBackupAt => $composableBuilder(
      column: $table.lastAutoBackupAt,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted,
      builder: (column) => ColumnOrderings(column));
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get baseCurrency => $composableBuilder(
      column: $table.baseCurrency, builder: (column) => column);

  GeneratedColumn<bool> get biometricLockEnabled => $composableBuilder(
      column: $table.biometricLockEnabled, builder: (column) => column);

  GeneratedColumn<bool> get privacyMaskEnabled => $composableBuilder(
      column: $table.privacyMaskEnabled, builder: (column) => column);

  GeneratedColumn<bool> get hideNetWorthByDefault => $composableBuilder(
      column: $table.hideNetWorthByDefault, builder: (column) => column);

  GeneratedColumn<bool> get hideExpensesByDefault => $composableBuilder(
      column: $table.hideExpensesByDefault, builder: (column) => column);

  GeneratedColumn<bool> get autoBackupEnabled => $composableBuilder(
      column: $table.autoBackupEnabled, builder: (column) => column);

  GeneratedColumn<DateTime> get lastAutoBackupAt => $composableBuilder(
      column: $table.lastAutoBackupAt, builder: (column) => column);

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
      column: $table.onboardingCompleted, builder: (column) => column);
}

class $$AppSettingsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $AppSettingsTable,
    AppSetting,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (AppSetting, BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>),
    AppSetting,
    PrefetchHooks Function()> {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> baseCurrency = const Value.absent(),
            Value<bool> biometricLockEnabled = const Value.absent(),
            Value<bool> privacyMaskEnabled = const Value.absent(),
            Value<bool> hideNetWorthByDefault = const Value.absent(),
            Value<bool> hideExpensesByDefault = const Value.absent(),
            Value<bool> autoBackupEnabled = const Value.absent(),
            Value<DateTime?> lastAutoBackupAt = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
          }) =>
              AppSettingsCompanion(
            id: id,
            baseCurrency: baseCurrency,
            biometricLockEnabled: biometricLockEnabled,
            privacyMaskEnabled: privacyMaskEnabled,
            hideNetWorthByDefault: hideNetWorthByDefault,
            hideExpensesByDefault: hideExpensesByDefault,
            autoBackupEnabled: autoBackupEnabled,
            lastAutoBackupAt: lastAutoBackupAt,
            onboardingCompleted: onboardingCompleted,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> baseCurrency = const Value.absent(),
            Value<bool> biometricLockEnabled = const Value.absent(),
            Value<bool> privacyMaskEnabled = const Value.absent(),
            Value<bool> hideNetWorthByDefault = const Value.absent(),
            Value<bool> hideExpensesByDefault = const Value.absent(),
            Value<bool> autoBackupEnabled = const Value.absent(),
            Value<DateTime?> lastAutoBackupAt = const Value.absent(),
            Value<bool> onboardingCompleted = const Value.absent(),
          }) =>
              AppSettingsCompanion.insert(
            id: id,
            baseCurrency: baseCurrency,
            biometricLockEnabled: biometricLockEnabled,
            privacyMaskEnabled: privacyMaskEnabled,
            hideNetWorthByDefault: hideNetWorthByDefault,
            hideExpensesByDefault: hideExpensesByDefault,
            autoBackupEnabled: autoBackupEnabled,
            lastAutoBackupAt: lastAutoBackupAt,
            onboardingCompleted: onboardingCompleted,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$AppSettingsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $AppSettingsTable,
    AppSetting,
    $$AppSettingsTableFilterComposer,
    $$AppSettingsTableOrderingComposer,
    $$AppSettingsTableAnnotationComposer,
    $$AppSettingsTableCreateCompanionBuilder,
    $$AppSettingsTableUpdateCompanionBuilder,
    (AppSetting, BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>),
    AppSetting,
    PrefetchHooks Function()>;
typedef $$ExpenseCategoriesTableCreateCompanionBuilder
    = ExpenseCategoriesCompanion Function({
  Value<int> id,
  required String name,
  required String iconKey,
  required int colorValue,
  Value<int> sortOrder,
  Value<bool> isArchived,
});
typedef $$ExpenseCategoriesTableUpdateCompanionBuilder
    = ExpenseCategoriesCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<String> iconKey,
  Value<int> colorValue,
  Value<int> sortOrder,
  Value<bool> isArchived,
});

class $$ExpenseCategoriesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get iconKey => $composableBuilder(
      column: $table.iconKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnFilters(column));
}

class $$ExpenseCategoriesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get iconKey => $composableBuilder(
      column: $table.iconKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sortOrder => $composableBuilder(
      column: $table.sortOrder, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => ColumnOrderings(column));
}

class $$ExpenseCategoriesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpenseCategoriesTable> {
  $$ExpenseCategoriesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<int> get colorValue => $composableBuilder(
      column: $table.colorValue, builder: (column) => column);

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<bool> get isArchived => $composableBuilder(
      column: $table.isArchived, builder: (column) => column);
}

class $$ExpenseCategoriesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExpenseCategoriesTable,
    ExpenseCategory,
    $$ExpenseCategoriesTableFilterComposer,
    $$ExpenseCategoriesTableOrderingComposer,
    $$ExpenseCategoriesTableAnnotationComposer,
    $$ExpenseCategoriesTableCreateCompanionBuilder,
    $$ExpenseCategoriesTableUpdateCompanionBuilder,
    (
      ExpenseCategory,
      BaseReferences<_$AppDatabase, $ExpenseCategoriesTable, ExpenseCategory>
    ),
    ExpenseCategory,
    PrefetchHooks Function()> {
  $$ExpenseCategoriesTableTableManager(
      _$AppDatabase db, $ExpenseCategoriesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpenseCategoriesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpenseCategoriesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpenseCategoriesTableAnnotationComposer(
                  $db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> iconKey = const Value.absent(),
            Value<int> colorValue = const Value.absent(),
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
          }) =>
              ExpenseCategoriesCompanion(
            id: id,
            name: name,
            iconKey: iconKey,
            colorValue: colorValue,
            sortOrder: sortOrder,
            isArchived: isArchived,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
            required String iconKey,
            required int colorValue,
            Value<int> sortOrder = const Value.absent(),
            Value<bool> isArchived = const Value.absent(),
          }) =>
              ExpenseCategoriesCompanion.insert(
            id: id,
            name: name,
            iconKey: iconKey,
            colorValue: colorValue,
            sortOrder: sortOrder,
            isArchived: isArchived,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExpenseCategoriesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExpenseCategoriesTable,
    ExpenseCategory,
    $$ExpenseCategoriesTableFilterComposer,
    $$ExpenseCategoriesTableOrderingComposer,
    $$ExpenseCategoriesTableAnnotationComposer,
    $$ExpenseCategoriesTableCreateCompanionBuilder,
    $$ExpenseCategoriesTableUpdateCompanionBuilder,
    (
      ExpenseCategory,
      BaseReferences<_$AppDatabase, $ExpenseCategoriesTable, ExpenseCategory>
    ),
    ExpenseCategory,
    PrefetchHooks Function()>;
typedef $$ExpensesTableCreateCompanionBuilder = ExpensesCompanion Function({
  Value<int> id,
  required int categoryId,
  required String title,
  required int amount,
  required DateTime expenseDate,
  Value<String?> notes,
  Value<DateTime> createdAt,
});
typedef $$ExpensesTableUpdateCompanionBuilder = ExpensesCompanion Function({
  Value<int> id,
  Value<int> categoryId,
  Value<String> title,
  Value<int> amount,
  Value<DateTime> expenseDate,
  Value<String?> notes,
  Value<DateTime> createdAt,
});

class $$ExpensesTableFilterComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get expenseDate => $composableBuilder(
      column: $table.expenseDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));
}

class $$ExpensesTableOrderingComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get title => $composableBuilder(
      column: $table.title, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get expenseDate => $composableBuilder(
      column: $table.expenseDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$ExpensesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExpensesTable> {
  $$ExpensesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get categoryId => $composableBuilder(
      column: $table.categoryId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get expenseDate => $composableBuilder(
      column: $table.expenseDate, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$ExpensesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $ExpensesTable,
    Expense,
    $$ExpensesTableFilterComposer,
    $$ExpensesTableOrderingComposer,
    $$ExpensesTableAnnotationComposer,
    $$ExpensesTableCreateCompanionBuilder,
    $$ExpensesTableUpdateCompanionBuilder,
    (Expense, BaseReferences<_$AppDatabase, $ExpensesTable, Expense>),
    Expense,
    PrefetchHooks Function()> {
  $$ExpensesTableTableManager(_$AppDatabase db, $ExpensesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExpensesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExpensesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExpensesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> categoryId = const Value.absent(),
            Value<String> title = const Value.absent(),
            Value<int> amount = const Value.absent(),
            Value<DateTime> expenseDate = const Value.absent(),
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ExpensesCompanion(
            id: id,
            categoryId: categoryId,
            title: title,
            amount: amount,
            expenseDate: expenseDate,
            notes: notes,
            createdAt: createdAt,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int categoryId,
            required String title,
            required int amount,
            required DateTime expenseDate,
            Value<String?> notes = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
          }) =>
              ExpensesCompanion.insert(
            id: id,
            categoryId: categoryId,
            title: title,
            amount: amount,
            expenseDate: expenseDate,
            notes: notes,
            createdAt: createdAt,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$ExpensesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $ExpensesTable,
    Expense,
    $$ExpensesTableFilterComposer,
    $$ExpensesTableOrderingComposer,
    $$ExpensesTableAnnotationComposer,
    $$ExpensesTableCreateCompanionBuilder,
    $$ExpensesTableUpdateCompanionBuilder,
    (Expense, BaseReferences<_$AppDatabase, $ExpensesTable, Expense>),
    Expense,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$AccountsTableTableManager get accounts =>
      $$AccountsTableTableManager(_db, _db.accounts);
  $$SnapshotsTableTableManager get snapshots =>
      $$SnapshotsTableTableManager(_db, _db.snapshots);
  $$SnapshotEntriesTableTableManager get snapshotEntries =>
      $$SnapshotEntriesTableTableManager(_db, _db.snapshotEntries);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$ExpenseCategoriesTableTableManager get expenseCategories =>
      $$ExpenseCategoriesTableTableManager(_db, _db.expenseCategories);
  $$ExpensesTableTableManager get expenses =>
      $$ExpensesTableTableManager(_db, _db.expenses);
}
