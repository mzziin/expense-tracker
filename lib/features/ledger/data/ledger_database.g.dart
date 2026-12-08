// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ledger_database.dart';

// ignore_for_file: type=lint
class $PeriodsTable extends Periods with TableInfo<$PeriodsTable, Period> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PeriodsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _operationIdMeta = const VerificationMeta(
    'operationId',
  );
  @override
  late final GeneratedColumn<String> operationId = GeneratedColumn<String>(
    'operation_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<String> start = GeneratedColumn<String>(
    'start',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _surplusFromMeta = const VerificationMeta(
    'surplusFrom',
  );
  @override
  late final GeneratedColumn<String> surplusFrom = GeneratedColumn<String>(
    'surplus_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _allowanceMeta = const VerificationMeta(
    'allowance',
  );
  @override
  late final GeneratedColumn<int> allowance = GeneratedColumn<int>(
    'allowance',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationDaysMeta = const VerificationMeta(
    'durationDays',
  );
  @override
  late final GeneratedColumn<int> durationDays = GeneratedColumn<int>(
    'duration_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(BudgetPeriod.defaultDurationDays),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    operationId,
    start,
    name,
    surplusFrom,
    allowance,
    durationDays,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'periods';
  @override
  VerificationContext validateIntegrity(
    Insertable<Period> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('operation_id')) {
      context.handle(
        _operationIdMeta,
        operationId.isAcceptableOrUnknown(
          data['operation_id']!,
          _operationIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_operationIdMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
        _startMeta,
        start.isAcceptableOrUnknown(data['start']!, _startMeta),
      );
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    if (data.containsKey('surplus_from')) {
      context.handle(
        _surplusFromMeta,
        surplusFrom.isAcceptableOrUnknown(
          data['surplus_from']!,
          _surplusFromMeta,
        ),
      );
    }
    if (data.containsKey('allowance')) {
      context.handle(
        _allowanceMeta,
        allowance.isAcceptableOrUnknown(data['allowance']!, _allowanceMeta),
      );
    } else if (isInserting) {
      context.missing(_allowanceMeta);
    }
    if (data.containsKey('duration_days')) {
      context.handle(
        _durationDaysMeta,
        durationDays.isAcceptableOrUnknown(
          data['duration_days']!,
          _durationDaysMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Period map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Period(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      operationId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}operation_id'],
      )!,
      start: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}start'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
      surplusFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}surplus_from'],
      ),
      allowance: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}allowance'],
      )!,
      durationDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_days'],
      )!,
    );
  }

  @override
  $PeriodsTable createAlias(String alias) {
    return $PeriodsTable(attachedDatabase, alias);
  }
}

class Period extends DataClass implements Insertable<Period> {
  final int id;
  final String operationId;
  final String start;
  final String? name;
  final String? surplusFrom;
  final int allowance;
  final int durationDays;
  const Period({
    required this.id,
    required this.operationId,
    required this.start,
    this.name,
    this.surplusFrom,
    required this.allowance,
    required this.durationDays,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['operation_id'] = Variable<String>(operationId);
    map['start'] = Variable<String>(start);
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    if (!nullToAbsent || surplusFrom != null) {
      map['surplus_from'] = Variable<String>(surplusFrom);
    }
    map['allowance'] = Variable<int>(allowance);
    map['duration_days'] = Variable<int>(durationDays);
    return map;
  }

  PeriodsCompanion toCompanion(bool nullToAbsent) {
    return PeriodsCompanion(
      id: Value(id),
      operationId: Value(operationId),
      start: Value(start),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
      surplusFrom: surplusFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(surplusFrom),
      allowance: Value(allowance),
      durationDays: Value(durationDays),
    );
  }

  factory Period.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Period(
      id: serializer.fromJson<int>(json['id']),
      operationId: serializer.fromJson<String>(json['operationId']),
      start: serializer.fromJson<String>(json['start']),
      name: serializer.fromJson<String?>(json['name']),
      surplusFrom: serializer.fromJson<String?>(json['surplusFrom']),
      allowance: serializer.fromJson<int>(json['allowance']),
      durationDays: serializer.fromJson<int>(json['durationDays']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'operationId': serializer.toJson<String>(operationId),
      'start': serializer.toJson<String>(start),
      'name': serializer.toJson<String?>(name),
      'surplusFrom': serializer.toJson<String?>(surplusFrom),
      'allowance': serializer.toJson<int>(allowance),
      'durationDays': serializer.toJson<int>(durationDays),
    };
  }

  Period copyWith({
    int? id,
    String? operationId,
    String? start,
    Value<String?> name = const Value.absent(),
    Value<String?> surplusFrom = const Value.absent(),
    int? allowance,
    int? durationDays,
  }) => Period(
    id: id ?? this.id,
    operationId: operationId ?? this.operationId,
    start: start ?? this.start,
    name: name.present ? name.value : this.name,
    surplusFrom: surplusFrom.present ? surplusFrom.value : this.surplusFrom,
    allowance: allowance ?? this.allowance,
    durationDays: durationDays ?? this.durationDays,
  );
  Period copyWithCompanion(PeriodsCompanion data) {
    return Period(
      id: data.id.present ? data.id.value : this.id,
      operationId: data.operationId.present
          ? data.operationId.value
          : this.operationId,
      start: data.start.present ? data.start.value : this.start,
      name: data.name.present ? data.name.value : this.name,
      surplusFrom: data.surplusFrom.present
          ? data.surplusFrom.value
          : this.surplusFrom,
      allowance: data.allowance.present ? data.allowance.value : this.allowance,
      durationDays: data.durationDays.present
          ? data.durationDays.value
          : this.durationDays,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Period(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('start: $start, ')
          ..write('name: $name, ')
          ..write('surplusFrom: $surplusFrom, ')
          ..write('allowance: $allowance, ')
          ..write('durationDays: $durationDays')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    operationId,
    start,
    name,
    surplusFrom,
    allowance,
    durationDays,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Period &&
          other.id == this.id &&
          other.operationId == this.operationId &&
          other.start == this.start &&
          other.name == this.name &&
          other.surplusFrom == this.surplusFrom &&
          other.allowance == this.allowance &&
          other.durationDays == this.durationDays);
}

class PeriodsCompanion extends UpdateCompanion<Period> {
  final Value<int> id;
  final Value<String> operationId;
  final Value<String> start;
  final Value<String?> name;
  final Value<String?> surplusFrom;
  final Value<int> allowance;
  final Value<int> durationDays;
  const PeriodsCompanion({
    this.id = const Value.absent(),
    this.operationId = const Value.absent(),
    this.start = const Value.absent(),
    this.name = const Value.absent(),
    this.surplusFrom = const Value.absent(),
    this.allowance = const Value.absent(),
    this.durationDays = const Value.absent(),
  });
  PeriodsCompanion.insert({
    this.id = const Value.absent(),
    required String operationId,
    required String start,
    this.name = const Value.absent(),
    this.surplusFrom = const Value.absent(),
    required int allowance,
    this.durationDays = const Value.absent(),
  }) : operationId = Value(operationId),
       start = Value(start),
       allowance = Value(allowance);
  static Insertable<Period> custom({
    Expression<int>? id,
    Expression<String>? operationId,
    Expression<String>? start,
    Expression<String>? name,
    Expression<String>? surplusFrom,
    Expression<int>? allowance,
    Expression<int>? durationDays,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (operationId != null) 'operation_id': operationId,
      if (start != null) 'start': start,
      if (name != null) 'name': name,
      if (surplusFrom != null) 'surplus_from': surplusFrom,
      if (allowance != null) 'allowance': allowance,
      if (durationDays != null) 'duration_days': durationDays,
    });
  }

  PeriodsCompanion copyWith({
    Value<int>? id,
    Value<String>? operationId,
    Value<String>? start,
    Value<String?>? name,
    Value<String?>? surplusFrom,
    Value<int>? allowance,
    Value<int>? durationDays,
  }) {
    return PeriodsCompanion(
      id: id ?? this.id,
      operationId: operationId ?? this.operationId,
      start: start ?? this.start,
      name: name ?? this.name,
      surplusFrom: surplusFrom ?? this.surplusFrom,
      allowance: allowance ?? this.allowance,
      durationDays: durationDays ?? this.durationDays,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (operationId.present) {
      map['operation_id'] = Variable<String>(operationId.value);
    }
    if (start.present) {
      map['start'] = Variable<String>(start.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (surplusFrom.present) {
      map['surplus_from'] = Variable<String>(surplusFrom.value);
    }
    if (allowance.present) {
      map['allowance'] = Variable<int>(allowance.value);
    }
    if (durationDays.present) {
      map['duration_days'] = Variable<int>(durationDays.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PeriodsCompanion(')
          ..write('id: $id, ')
          ..write('operationId: $operationId, ')
          ..write('start: $start, ')
          ..write('name: $name, ')
          ..write('surplusFrom: $surplusFrom, ')
          ..write('allowance: $allowance, ')
          ..write('durationDays: $durationDays')
          ..write(')'))
        .toString();
  }
}

class $BillsTable extends Bills with TableInfo<$BillsTable, Bill> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BillsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<int> periodId = GeneratedColumn<int>(
    'period_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES periods (id)',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, periodId, label, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'bills';
  @override
  VerificationContext validateIntegrity(
    Insertable<Bill> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_periodIdMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Bill map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Bill(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
    );
  }

  @override
  $BillsTable createAlias(String alias) {
    return $BillsTable(attachedDatabase, alias);
  }
}

class Bill extends DataClass implements Insertable<Bill> {
  final int id;
  final int periodId;
  final String label;
  final int amount;
  const Bill({
    required this.id,
    required this.periodId,
    required this.label,
    required this.amount,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['period_id'] = Variable<int>(periodId);
    map['label'] = Variable<String>(label);
    map['amount'] = Variable<int>(amount);
    return map;
  }

  BillsCompanion toCompanion(bool nullToAbsent) {
    return BillsCompanion(
      id: Value(id),
      periodId: Value(periodId),
      label: Value(label),
      amount: Value(amount),
    );
  }

  factory Bill.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Bill(
      id: serializer.fromJson<int>(json['id']),
      periodId: serializer.fromJson<int>(json['periodId']),
      label: serializer.fromJson<String>(json['label']),
      amount: serializer.fromJson<int>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'periodId': serializer.toJson<int>(periodId),
      'label': serializer.toJson<String>(label),
      'amount': serializer.toJson<int>(amount),
    };
  }

  Bill copyWith({int? id, int? periodId, String? label, int? amount}) => Bill(
    id: id ?? this.id,
    periodId: periodId ?? this.periodId,
    label: label ?? this.label,
    amount: amount ?? this.amount,
  );
  Bill copyWithCompanion(BillsCompanion data) {
    return Bill(
      id: data.id.present ? data.id.value : this.id,
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      label: data.label.present ? data.label.value : this.label,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Bill(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('label: $label, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, periodId, label, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Bill &&
          other.id == this.id &&
          other.periodId == this.periodId &&
          other.label == this.label &&
          other.amount == this.amount);
}

class BillsCompanion extends UpdateCompanion<Bill> {
  final Value<int> id;
  final Value<int> periodId;
  final Value<String> label;
  final Value<int> amount;
  const BillsCompanion({
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.label = const Value.absent(),
    this.amount = const Value.absent(),
  });
  BillsCompanion.insert({
    this.id = const Value.absent(),
    required int periodId,
    required String label,
    required int amount,
  }) : periodId = Value(periodId),
       label = Value(label),
       amount = Value(amount);
  static Insertable<Bill> custom({
    Expression<int>? id,
    Expression<int>? periodId,
    Expression<String>? label,
    Expression<int>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (periodId != null) 'period_id': periodId,
      if (label != null) 'label': label,
      if (amount != null) 'amount': amount,
    });
  }

  BillsCompanion copyWith({
    Value<int>? id,
    Value<int>? periodId,
    Value<String>? label,
    Value<int>? amount,
  }) {
    return BillsCompanion(
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      label: label ?? this.label,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (periodId.present) {
      map['period_id'] = Variable<int>(periodId.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BillsCompanion(')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('label: $label, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $TagsTable extends Tags with TableInfo<$TagsTable, Tag> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TagsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _archivedMeta = const VerificationMeta(
    'archived',
  );
  @override
  late final GeneratedColumn<bool> archived = GeneratedColumn<bool>(
    'archived',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("archived" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    hasAutoIncrement: true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'PRIMARY KEY AUTOINCREMENT',
    ),
  );
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
    'label',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  @override
  List<GeneratedColumn> get $columns => [archived, id, label];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'tags';
  @override
  VerificationContext validateIntegrity(
    Insertable<Tag> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('archived')) {
      context.handle(
        _archivedMeta,
        archived.isAcceptableOrUnknown(data['archived']!, _archivedMeta),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('label')) {
      context.handle(
        _labelMeta,
        label.isAcceptableOrUnknown(data['label']!, _labelMeta),
      );
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Tag map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Tag(
      archived: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}archived'],
      )!,
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      label: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}label'],
      )!,
    );
  }

  @override
  $TagsTable createAlias(String alias) {
    return $TagsTable(attachedDatabase, alias);
  }
}

class Tag extends DataClass implements Insertable<Tag> {
  final bool archived;
  final int id;
  final String label;
  const Tag({required this.archived, required this.id, required this.label});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['archived'] = Variable<bool>(archived);
    map['id'] = Variable<int>(id);
    map['label'] = Variable<String>(label);
    return map;
  }

  TagsCompanion toCompanion(bool nullToAbsent) {
    return TagsCompanion(
      archived: Value(archived),
      id: Value(id),
      label: Value(label),
    );
  }

  factory Tag.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Tag(
      archived: serializer.fromJson<bool>(json['archived']),
      id: serializer.fromJson<int>(json['id']),
      label: serializer.fromJson<String>(json['label']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'archived': serializer.toJson<bool>(archived),
      'id': serializer.toJson<int>(id),
      'label': serializer.toJson<String>(label),
    };
  }

  Tag copyWith({bool? archived, int? id, String? label}) => Tag(
    archived: archived ?? this.archived,
    id: id ?? this.id,
    label: label ?? this.label,
  );
  Tag copyWithCompanion(TagsCompanion data) {
    return Tag(
      archived: data.archived.present ? data.archived.value : this.archived,
      id: data.id.present ? data.id.value : this.id,
      label: data.label.present ? data.label.value : this.label,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Tag(')
          ..write('archived: $archived, ')
          ..write('id: $id, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(archived, id, label);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Tag &&
          other.archived == this.archived &&
          other.id == this.id &&
          other.label == this.label);
}

class TagsCompanion extends UpdateCompanion<Tag> {
  final Value<bool> archived;
  final Value<int> id;
  final Value<String> label;
  const TagsCompanion({
    this.archived = const Value.absent(),
    this.id = const Value.absent(),
    this.label = const Value.absent(),
  });
  TagsCompanion.insert({
    this.archived = const Value.absent(),
    this.id = const Value.absent(),
    required String label,
  }) : label = Value(label);
  static Insertable<Tag> custom({
    Expression<bool>? archived,
    Expression<int>? id,
    Expression<String>? label,
  }) {
    return RawValuesInsertable({
      if (archived != null) 'archived': archived,
      if (id != null) 'id': id,
      if (label != null) 'label': label,
    });
  }

  TagsCompanion copyWith({
    Value<bool>? archived,
    Value<int>? id,
    Value<String>? label,
  }) {
    return TagsCompanion(
      archived: archived ?? this.archived,
      id: id ?? this.id,
      label: label ?? this.label,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (archived.present) {
      map['archived'] = Variable<bool>(archived.value);
    }
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TagsCompanion(')
          ..write('archived: $archived, ')
          ..write('id: $id, ')
          ..write('label: $label')
          ..write(')'))
        .toString();
  }
}

class $RecordsTable extends Records with TableInfo<$RecordsTable, Record> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _formerPeriodIdMeta = const VerificationMeta(
    'formerPeriodId',
  );
  @override
  late final GeneratedColumn<int> formerPeriodId = GeneratedColumn<int>(
    'former_period_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _formerPeriodNameMeta = const VerificationMeta(
    'formerPeriodName',
  );
  @override
  late final GeneratedColumn<String> formerPeriodName = GeneratedColumn<String>(
    'former_period_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<int> periodId = GeneratedColumn<int>(
    'period_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES periods (id)',
    ),
  );
  static const VerificationMeta _tagIdMeta = const VerificationMeta('tagId');
  @override
  late final GeneratedColumn<int> tagId = GeneratedColumn<int>(
    'tag_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES tags (id)',
    ),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<String> timestamp = GeneratedColumn<String>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<EntryKind, String> kind =
      GeneratedColumn<String>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<EntryKind>($RecordsTable.$converterkind);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<int> amount = GeneratedColumn<int>(
    'amount',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
    'note',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    formerPeriodId,
    formerPeriodName,
    id,
    periodId,
    tagId,
    timestamp,
    kind,
    amount,
    note,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'records';
  @override
  VerificationContext validateIntegrity(
    Insertable<Record> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('former_period_id')) {
      context.handle(
        _formerPeriodIdMeta,
        formerPeriodId.isAcceptableOrUnknown(
          data['former_period_id']!,
          _formerPeriodIdMeta,
        ),
      );
    }
    if (data.containsKey('former_period_name')) {
      context.handle(
        _formerPeriodNameMeta,
        formerPeriodName.isAcceptableOrUnknown(
          data['former_period_name']!,
          _formerPeriodNameMeta,
        ),
      );
    }
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    }
    if (data.containsKey('tag_id')) {
      context.handle(
        _tagIdMeta,
        tagId.isAcceptableOrUnknown(data['tag_id']!, _tagIdMeta),
      );
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('note')) {
      context.handle(
        _noteMeta,
        note.isAcceptableOrUnknown(data['note']!, _noteMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Record map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Record(
      formerPeriodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}former_period_id'],
      ),
      formerPeriodName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}former_period_name'],
      ),
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_id'],
      ),
      tagId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tag_id'],
      ),
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}timestamp'],
      )!,
      kind: $RecordsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}kind'],
        )!,
      ),
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount'],
      )!,
      note: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}note'],
      ),
    );
  }

  @override
  $RecordsTable createAlias(String alias) {
    return $RecordsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<EntryKind, String, String> $converterkind =
      const EnumNameConverter<EntryKind>(EntryKind.values);
}

class Record extends DataClass implements Insertable<Record> {
  final int? formerPeriodId;
  final String? formerPeriodName;
  final String id;
  final int? periodId;
  final int? tagId;
  final String timestamp;
  final EntryKind kind;
  final int amount;
  final String? note;
  const Record({
    this.formerPeriodId,
    this.formerPeriodName,
    required this.id,
    this.periodId,
    this.tagId,
    required this.timestamp,
    required this.kind,
    required this.amount,
    this.note,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (!nullToAbsent || formerPeriodId != null) {
      map['former_period_id'] = Variable<int>(formerPeriodId);
    }
    if (!nullToAbsent || formerPeriodName != null) {
      map['former_period_name'] = Variable<String>(formerPeriodName);
    }
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || periodId != null) {
      map['period_id'] = Variable<int>(periodId);
    }
    if (!nullToAbsent || tagId != null) {
      map['tag_id'] = Variable<int>(tagId);
    }
    map['timestamp'] = Variable<String>(timestamp);
    {
      map['kind'] = Variable<String>($RecordsTable.$converterkind.toSql(kind));
    }
    map['amount'] = Variable<int>(amount);
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    return map;
  }

  RecordsCompanion toCompanion(bool nullToAbsent) {
    return RecordsCompanion(
      formerPeriodId: formerPeriodId == null && nullToAbsent
          ? const Value.absent()
          : Value(formerPeriodId),
      formerPeriodName: formerPeriodName == null && nullToAbsent
          ? const Value.absent()
          : Value(formerPeriodName),
      id: Value(id),
      periodId: periodId == null && nullToAbsent
          ? const Value.absent()
          : Value(periodId),
      tagId: tagId == null && nullToAbsent
          ? const Value.absent()
          : Value(tagId),
      timestamp: Value(timestamp),
      kind: Value(kind),
      amount: Value(amount),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
    );
  }

  factory Record.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Record(
      formerPeriodId: serializer.fromJson<int?>(json['formerPeriodId']),
      formerPeriodName: serializer.fromJson<String?>(json['formerPeriodName']),
      id: serializer.fromJson<String>(json['id']),
      periodId: serializer.fromJson<int?>(json['periodId']),
      tagId: serializer.fromJson<int?>(json['tagId']),
      timestamp: serializer.fromJson<String>(json['timestamp']),
      kind: $RecordsTable.$converterkind.fromJson(
        serializer.fromJson<String>(json['kind']),
      ),
      amount: serializer.fromJson<int>(json['amount']),
      note: serializer.fromJson<String?>(json['note']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'formerPeriodId': serializer.toJson<int?>(formerPeriodId),
      'formerPeriodName': serializer.toJson<String?>(formerPeriodName),
      'id': serializer.toJson<String>(id),
      'periodId': serializer.toJson<int?>(periodId),
      'tagId': serializer.toJson<int?>(tagId),
      'timestamp': serializer.toJson<String>(timestamp),
      'kind': serializer.toJson<String>(
        $RecordsTable.$converterkind.toJson(kind),
      ),
      'amount': serializer.toJson<int>(amount),
      'note': serializer.toJson<String?>(note),
    };
  }

  Record copyWith({
    Value<int?> formerPeriodId = const Value.absent(),
    Value<String?> formerPeriodName = const Value.absent(),
    String? id,
    Value<int?> periodId = const Value.absent(),
    Value<int?> tagId = const Value.absent(),
    String? timestamp,
    EntryKind? kind,
    int? amount,
    Value<String?> note = const Value.absent(),
  }) => Record(
    formerPeriodId: formerPeriodId.present
        ? formerPeriodId.value
        : this.formerPeriodId,
    formerPeriodName: formerPeriodName.present
        ? formerPeriodName.value
        : this.formerPeriodName,
    id: id ?? this.id,
    periodId: periodId.present ? periodId.value : this.periodId,
    tagId: tagId.present ? tagId.value : this.tagId,
    timestamp: timestamp ?? this.timestamp,
    kind: kind ?? this.kind,
    amount: amount ?? this.amount,
    note: note.present ? note.value : this.note,
  );
  Record copyWithCompanion(RecordsCompanion data) {
    return Record(
      formerPeriodId: data.formerPeriodId.present
          ? data.formerPeriodId.value
          : this.formerPeriodId,
      formerPeriodName: data.formerPeriodName.present
          ? data.formerPeriodName.value
          : this.formerPeriodName,
      id: data.id.present ? data.id.value : this.id,
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      tagId: data.tagId.present ? data.tagId.value : this.tagId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      kind: data.kind.present ? data.kind.value : this.kind,
      amount: data.amount.present ? data.amount.value : this.amount,
      note: data.note.present ? data.note.value : this.note,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Record(')
          ..write('formerPeriodId: $formerPeriodId, ')
          ..write('formerPeriodName: $formerPeriodName, ')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('tagId: $tagId, ')
          ..write('timestamp: $timestamp, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('note: $note')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    formerPeriodId,
    formerPeriodName,
    id,
    periodId,
    tagId,
    timestamp,
    kind,
    amount,
    note,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Record &&
          other.formerPeriodId == this.formerPeriodId &&
          other.formerPeriodName == this.formerPeriodName &&
          other.id == this.id &&
          other.periodId == this.periodId &&
          other.tagId == this.tagId &&
          other.timestamp == this.timestamp &&
          other.kind == this.kind &&
          other.amount == this.amount &&
          other.note == this.note);
}

class RecordsCompanion extends UpdateCompanion<Record> {
  final Value<int?> formerPeriodId;
  final Value<String?> formerPeriodName;
  final Value<String> id;
  final Value<int?> periodId;
  final Value<int?> tagId;
  final Value<String> timestamp;
  final Value<EntryKind> kind;
  final Value<int> amount;
  final Value<String?> note;
  final Value<int> rowid;
  const RecordsCompanion({
    this.formerPeriodId = const Value.absent(),
    this.formerPeriodName = const Value.absent(),
    this.id = const Value.absent(),
    this.periodId = const Value.absent(),
    this.tagId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.kind = const Value.absent(),
    this.amount = const Value.absent(),
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RecordsCompanion.insert({
    this.formerPeriodId = const Value.absent(),
    this.formerPeriodName = const Value.absent(),
    required String id,
    this.periodId = const Value.absent(),
    this.tagId = const Value.absent(),
    required String timestamp,
    required EntryKind kind,
    required int amount,
    this.note = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       timestamp = Value(timestamp),
       kind = Value(kind),
       amount = Value(amount);
  static Insertable<Record> custom({
    Expression<int>? formerPeriodId,
    Expression<String>? formerPeriodName,
    Expression<String>? id,
    Expression<int>? periodId,
    Expression<int>? tagId,
    Expression<String>? timestamp,
    Expression<String>? kind,
    Expression<int>? amount,
    Expression<String>? note,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (formerPeriodId != null) 'former_period_id': formerPeriodId,
      if (formerPeriodName != null) 'former_period_name': formerPeriodName,
      if (id != null) 'id': id,
      if (periodId != null) 'period_id': periodId,
      if (tagId != null) 'tag_id': tagId,
      if (timestamp != null) 'timestamp': timestamp,
      if (kind != null) 'kind': kind,
      if (amount != null) 'amount': amount,
      if (note != null) 'note': note,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RecordsCompanion copyWith({
    Value<int?>? formerPeriodId,
    Value<String?>? formerPeriodName,
    Value<String>? id,
    Value<int?>? periodId,
    Value<int?>? tagId,
    Value<String>? timestamp,
    Value<EntryKind>? kind,
    Value<int>? amount,
    Value<String?>? note,
    Value<int>? rowid,
  }) {
    return RecordsCompanion(
      formerPeriodId: formerPeriodId ?? this.formerPeriodId,
      formerPeriodName: formerPeriodName ?? this.formerPeriodName,
      id: id ?? this.id,
      periodId: periodId ?? this.periodId,
      tagId: tagId ?? this.tagId,
      timestamp: timestamp ?? this.timestamp,
      kind: kind ?? this.kind,
      amount: amount ?? this.amount,
      note: note ?? this.note,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (formerPeriodId.present) {
      map['former_period_id'] = Variable<int>(formerPeriodId.value);
    }
    if (formerPeriodName.present) {
      map['former_period_name'] = Variable<String>(formerPeriodName.value);
    }
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (periodId.present) {
      map['period_id'] = Variable<int>(periodId.value);
    }
    if (tagId.present) {
      map['tag_id'] = Variable<int>(tagId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<String>(timestamp.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(
        $RecordsTable.$converterkind.toSql(kind.value),
      );
    }
    if (amount.present) {
      map['amount'] = Variable<int>(amount.value);
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RecordsCompanion(')
          ..write('formerPeriodId: $formerPeriodId, ')
          ..write('formerPeriodName: $formerPeriodName, ')
          ..write('id: $id, ')
          ..write('periodId: $periodId, ')
          ..write('tagId: $tagId, ')
          ..write('timestamp: $timestamp, ')
          ..write('kind: $kind, ')
          ..write('amount: $amount, ')
          ..write('note: $note, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SurplusDecisionsTable extends SurplusDecisions
    with TableInfo<$SurplusDecisionsTable, SurplusDecision> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SurplusDecisionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _periodIdMeta = const VerificationMeta(
    'periodId',
  );
  @override
  late final GeneratedColumn<int> periodId = GeneratedColumn<int>(
    'period_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES periods (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [periodId, day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'surplus_decisions';
  @override
  VerificationContext validateIntegrity(
    Insertable<SurplusDecision> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('period_id')) {
      context.handle(
        _periodIdMeta,
        periodId.isAcceptableOrUnknown(data['period_id']!, _periodIdMeta),
      );
    } else if (isInserting) {
      context.missing(_periodIdMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {periodId, day};
  @override
  SurplusDecision map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SurplusDecision(
      periodId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}period_id'],
      )!,
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $SurplusDecisionsTable createAlias(String alias) {
    return $SurplusDecisionsTable(attachedDatabase, alias);
  }
}

class SurplusDecision extends DataClass implements Insertable<SurplusDecision> {
  final int periodId;
  final String day;
  const SurplusDecision({required this.periodId, required this.day});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['period_id'] = Variable<int>(periodId);
    map['day'] = Variable<String>(day);
    return map;
  }

  SurplusDecisionsCompanion toCompanion(bool nullToAbsent) {
    return SurplusDecisionsCompanion(
      periodId: Value(periodId),
      day: Value(day),
    );
  }

  factory SurplusDecision.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SurplusDecision(
      periodId: serializer.fromJson<int>(json['periodId']),
      day: serializer.fromJson<String>(json['day']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'periodId': serializer.toJson<int>(periodId),
      'day': serializer.toJson<String>(day),
    };
  }

  SurplusDecision copyWith({int? periodId, String? day}) => SurplusDecision(
    periodId: periodId ?? this.periodId,
    day: day ?? this.day,
  );
  SurplusDecision copyWithCompanion(SurplusDecisionsCompanion data) {
    return SurplusDecision(
      periodId: data.periodId.present ? data.periodId.value : this.periodId,
      day: data.day.present ? data.day.value : this.day,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SurplusDecision(')
          ..write('periodId: $periodId, ')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(periodId, day);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SurplusDecision &&
          other.periodId == this.periodId &&
          other.day == this.day);
}

class SurplusDecisionsCompanion extends UpdateCompanion<SurplusDecision> {
  final Value<int> periodId;
  final Value<String> day;
  final Value<int> rowid;
  const SurplusDecisionsCompanion({
    this.periodId = const Value.absent(),
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SurplusDecisionsCompanion.insert({
    required int periodId,
    required String day,
    this.rowid = const Value.absent(),
  }) : periodId = Value(periodId),
       day = Value(day);
  static Insertable<SurplusDecision> custom({
    Expression<int>? periodId,
    Expression<String>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (periodId != null) 'period_id': periodId,
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SurplusDecisionsCompanion copyWith({
    Value<int>? periodId,
    Value<String>? day,
    Value<int>? rowid,
  }) {
    return SurplusDecisionsCompanion(
      periodId: periodId ?? this.periodId,
      day: day ?? this.day,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (periodId.present) {
      map['period_id'] = Variable<int>(periodId.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SurplusDecisionsCompanion(')
          ..write('periodId: $periodId, ')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$LedgerDatabase extends GeneratedDatabase {
  _$LedgerDatabase(QueryExecutor e) : super(e);
  $LedgerDatabaseManager get managers => $LedgerDatabaseManager(this);
  late final $PeriodsTable periods = $PeriodsTable(this);
  late final $BillsTable bills = $BillsTable(this);
  late final $TagsTable tags = $TagsTable(this);
  late final $RecordsTable records = $RecordsTable(this);
  late final $SurplusDecisionsTable surplusDecisions = $SurplusDecisionsTable(
    this,
  );
  late final Index recordsByDate = Index(
    'records_by_date',
    'CREATE INDEX records_by_date ON records (timestamp)',
  );
  late final Index recordsByPeriodDate = Index(
    'records_by_period_date',
    'CREATE INDEX records_by_period_date ON records (period_id, timestamp)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    periods,
    bills,
    tags,
    records,
    surplusDecisions,
    recordsByDate,
    recordsByPeriodDate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'periods',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('surplus_decisions', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PeriodsTableCreateCompanionBuilder = PeriodsCompanion Function({
  Value<int> id,
  required String operationId,
  required String start,
  Value<String?> name,
  Value<String?> surplusFrom,
  required int allowance,
  Value<int> durationDays,
});
typedef $$PeriodsTableUpdateCompanionBuilder = PeriodsCompanion Function({
  Value<int> id,
  Value<String> operationId,
  Value<String> start,
  Value<String?> name,
  Value<String?> surplusFrom,
  Value<int> allowance,
  Value<int> durationDays,
});

final class $$PeriodsTableReferences
    extends BaseReferences<_$LedgerDatabase, $PeriodsTable, Period> {
  $$PeriodsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$BillsTable, List<Bill>> _billsRefsTable(
    _$LedgerDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.bills,
    aliasName: 'periods__id__bills__period_id',
  );

  $$BillsTableProcessedTableManager get billsRefs {
    final manager = $$BillsTableTableManager(
      $_db,
      $_db.bills,
    ).filter((f) => f.periodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_billsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$RecordsTable, List<Record>> _recordsRefsTable(
    _$LedgerDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.records,
    aliasName: 'periods__id__records__period_id',
  );

  $$RecordsTableProcessedTableManager get recordsRefs {
    final manager = $$RecordsTableTableManager(
      $_db,
      $_db.records,
    ).filter((f) => f.periodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SurplusDecisionsTable, List<SurplusDecision>>
  _surplusDecisionsRefsTable(_$LedgerDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.surplusDecisions,
        aliasName: 'periods__id__surplus_decisions__period_id',
      );

  $$SurplusDecisionsTableProcessedTableManager get surplusDecisionsRefs {
    final manager = $$SurplusDecisionsTableTableManager(
      $_db,
      $_db.surplusDecisions,
    ).filter((f) => f.periodId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _surplusDecisionsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PeriodsTableFilterComposer
    extends Composer<_$LedgerDatabase, $PeriodsTable> {
  $$PeriodsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get surplusFrom => $composableBuilder(
    column: $table.surplusFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get allowance => $composableBuilder(
    column: $table.allowance,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationDays => $composableBuilder(
    column: $table.durationDays,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> billsRefs(
    Expression<bool> Function($$BillsTableFilterComposer f) f,
  ) {
    final $$BillsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableFilterComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> recordsRefs(
    Expression<bool> Function($$RecordsTableFilterComposer f) f,
  ) {
    final $$RecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.records,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordsTableFilterComposer(
            $db: $db,
            $table: $db.records,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> surplusDecisionsRefs(
    Expression<bool> Function($$SurplusDecisionsTableFilterComposer f) f,
  ) {
    final $$SurplusDecisionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.surplusDecisions,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurplusDecisionsTableFilterComposer(
            $db: $db,
            $table: $db.surplusDecisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeriodsTableOrderingComposer
    extends Composer<_$LedgerDatabase, $PeriodsTable> {
  $$PeriodsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get start => $composableBuilder(
    column: $table.start,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get surplusFrom => $composableBuilder(
    column: $table.surplusFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get allowance => $composableBuilder(
    column: $table.allowance,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationDays => $composableBuilder(
    column: $table.durationDays,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PeriodsTableAnnotationComposer
    extends Composer<_$LedgerDatabase, $PeriodsTable> {
  $$PeriodsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get operationId => $composableBuilder(
    column: $table.operationId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get surplusFrom => $composableBuilder(
    column: $table.surplusFrom,
    builder: (column) => column,
  );

  GeneratedColumn<int> get allowance =>
      $composableBuilder(column: $table.allowance, builder: (column) => column);

  GeneratedColumn<int> get durationDays => $composableBuilder(
    column: $table.durationDays,
    builder: (column) => column,
  );

  Expression<T> billsRefs<T extends Object>(
    Expression<T> Function($$BillsTableAnnotationComposer a) f,
  ) {
    final $$BillsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.bills,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$BillsTableAnnotationComposer(
            $db: $db,
            $table: $db.bills,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> recordsRefs<T extends Object>(
    Expression<T> Function($$RecordsTableAnnotationComposer a) f,
  ) {
    final $$RecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.records,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.records,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> surplusDecisionsRefs<T extends Object>(
    Expression<T> Function($$SurplusDecisionsTableAnnotationComposer a) f,
  ) {
    final $$SurplusDecisionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.surplusDecisions,
      getReferencedColumn: (t) => t.periodId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SurplusDecisionsTableAnnotationComposer(
            $db: $db,
            $table: $db.surplusDecisions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PeriodsTableTableManager
    extends
        RootTableManager<
          _$LedgerDatabase,
          $PeriodsTable,
          Period,
          $$PeriodsTableFilterComposer,
          $$PeriodsTableOrderingComposer,
          $$PeriodsTableAnnotationComposer,
          $$PeriodsTableCreateCompanionBuilder,
          $$PeriodsTableUpdateCompanionBuilder,
          (Period, $$PeriodsTableReferences),
          Period,
          PrefetchHooks Function({
            bool billsRefs,
            bool recordsRefs,
            bool surplusDecisionsRefs,
          })
        > {
  $$PeriodsTableTableManager(_$LedgerDatabase db, $PeriodsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PeriodsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PeriodsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PeriodsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> operationId = const Value.absent(),
                Value<String> start = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<String?> surplusFrom = const Value.absent(),
                Value<int> allowance = const Value.absent(),
                Value<int> durationDays = const Value.absent(),
              }) => PeriodsCompanion(
                id: id,
                operationId: operationId,
                start: start,
                name: name,
                surplusFrom: surplusFrom,
                allowance: allowance,
                durationDays: durationDays,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String operationId,
                required String start,
                Value<String?> name = const Value.absent(),
                Value<String?> surplusFrom = const Value.absent(),
                required int allowance,
                Value<int> durationDays = const Value.absent(),
              }) => PeriodsCompanion.insert(
                id: id,
                operationId: operationId,
                start: start,
                name: name,
                surplusFrom: surplusFrom,
                allowance: allowance,
                durationDays: durationDays,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PeriodsTable, Period>(table),
                  $$PeriodsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                billsRefs = false,
                recordsRefs = false,
                surplusDecisionsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (billsRefs) db.bills,
                    if (recordsRefs) db.records,
                    if (surplusDecisionsRefs) db.surplusDecisions,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (billsRefs)
                        await $_getPrefetchedDataByColumns<
                          Period,
                          $PeriodsTable,
                          Bill,
                          $BillsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeriodsTableReferences
                              ._billsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeriodsTableReferences(db, table, p0).billsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'period_id',
                          typedResults: items,
                        ),
                      if (recordsRefs)
                        await $_getPrefetchedDataByColumns<
                          Period,
                          $PeriodsTable,
                          Record,
                          $RecordsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeriodsTableReferences
                              ._recordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeriodsTableReferences(
                                db,
                                table,
                                p0,
                              ).recordsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'period_id',
                          typedResults: items,
                        ),
                      if (surplusDecisionsRefs)
                        await $_getPrefetchedDataByColumns<
                          Period,
                          $PeriodsTable,
                          SurplusDecision,
                          $SurplusDecisionsTable
                        >(
                          currentTable: table,
                          referencedTable: $$PeriodsTableReferences
                              ._surplusDecisionsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$PeriodsTableReferences(
                                db,
                                table,
                                p0,
                              ).surplusDecisionsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'period_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$PeriodsTableProcessedTableManager =
    ProcessedTableManager<
      _$LedgerDatabase,
      $PeriodsTable,
      Period,
      $$PeriodsTableFilterComposer,
      $$PeriodsTableOrderingComposer,
      $$PeriodsTableAnnotationComposer,
      $$PeriodsTableCreateCompanionBuilder,
      $$PeriodsTableUpdateCompanionBuilder,
      (Period, $$PeriodsTableReferences),
      Period,
      PrefetchHooks Function({
        bool billsRefs,
        bool recordsRefs,
        bool surplusDecisionsRefs,
      })
    >;
typedef $$BillsTableCreateCompanionBuilder = BillsCompanion Function({
  Value<int> id,
  required int periodId,
  required String label,
  required int amount,
});
typedef $$BillsTableUpdateCompanionBuilder = BillsCompanion Function({
  Value<int> id,
  Value<int> periodId,
  Value<String> label,
  Value<int> amount,
});

final class $$BillsTableReferences
    extends BaseReferences<_$LedgerDatabase, $BillsTable, Bill> {
  $$BillsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PeriodsTable _periodIdTable(_$LedgerDatabase db) =>
      db.periods.createAlias('bills__period_id__periods__id');

  $$PeriodsTableProcessedTableManager get periodId {
    final $_column = $_itemColumn<int>('period_id')!;

    final manager = $$PeriodsTableTableManager(
      $_db,
      $_db.periods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_periodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$BillsTableFilterComposer
    extends Composer<_$LedgerDatabase, $BillsTable> {
  $$BillsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  $$PeriodsTableFilterComposer get periodId {
    final $$PeriodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableFilterComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillsTableOrderingComposer
    extends Composer<_$LedgerDatabase, $BillsTable> {
  $$BillsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeriodsTableOrderingComposer get periodId {
    final $$PeriodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableOrderingComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillsTableAnnotationComposer
    extends Composer<_$LedgerDatabase, $BillsTable> {
  $$BillsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$PeriodsTableAnnotationComposer get periodId {
    final $$PeriodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableAnnotationComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$BillsTableTableManager
    extends
        RootTableManager<
          _$LedgerDatabase,
          $BillsTable,
          Bill,
          $$BillsTableFilterComposer,
          $$BillsTableOrderingComposer,
          $$BillsTableAnnotationComposer,
          $$BillsTableCreateCompanionBuilder,
          $$BillsTableUpdateCompanionBuilder,
          (Bill, $$BillsTableReferences),
          Bill,
          PrefetchHooks Function({bool periodId})
        > {
  $$BillsTableTableManager(_$LedgerDatabase db, $BillsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BillsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BillsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BillsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> periodId = const Value.absent(),
                Value<String> label = const Value.absent(),
                Value<int> amount = const Value.absent(),
              }) => BillsCompanion(
                id: id,
                periodId: periodId,
                label: label,
                amount: amount,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int periodId,
                required String label,
                required int amount,
              }) => BillsCompanion.insert(
                id: id,
                periodId: periodId,
                label: label,
                amount: amount,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BillsTable, Bill>(table),
                  $$BillsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({periodId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (periodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.periodId,
                        referencedTable: $$BillsTableReferences._periodIdTable(
                          db,
                        ),
                        referencedColumn: $$BillsTableReferences
                            ._periodIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$BillsTableProcessedTableManager =
    ProcessedTableManager<
      _$LedgerDatabase,
      $BillsTable,
      Bill,
      $$BillsTableFilterComposer,
      $$BillsTableOrderingComposer,
      $$BillsTableAnnotationComposer,
      $$BillsTableCreateCompanionBuilder,
      $$BillsTableUpdateCompanionBuilder,
      (Bill, $$BillsTableReferences),
      Bill,
      PrefetchHooks Function({bool periodId})
    >;
typedef $$TagsTableCreateCompanionBuilder = TagsCompanion Function({
  Value<bool> archived,
  Value<int> id,
  required String label,
});
typedef $$TagsTableUpdateCompanionBuilder = TagsCompanion Function({
  Value<bool> archived,
  Value<int> id,
  Value<String> label,
});

final class $$TagsTableReferences
    extends BaseReferences<_$LedgerDatabase, $TagsTable, Tag> {
  $$TagsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$RecordsTable, List<Record>> _recordsRefsTable(
    _$LedgerDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.records,
    aliasName: 'tags__id__records__tag_id',
  );

  $$RecordsTableProcessedTableManager get recordsRefs {
    final manager = $$RecordsTableTableManager(
      $_db,
      $_db.records,
    ).filter((f) => f.tagId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_recordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TagsTableFilterComposer extends Composer<_$LedgerDatabase, $TagsTable> {
  $$TagsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> recordsRefs(
    Expression<bool> Function($$RecordsTableFilterComposer f) f,
  ) {
    final $$RecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.records,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordsTableFilterComposer(
            $db: $db,
            $table: $db.records,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableOrderingComposer
    extends Composer<_$LedgerDatabase, $TagsTable> {
  $$TagsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<bool> get archived => $composableBuilder(
    column: $table.archived,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get label => $composableBuilder(
    column: $table.label,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TagsTableAnnotationComposer
    extends Composer<_$LedgerDatabase, $TagsTable> {
  $$TagsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<bool> get archived =>
      $composableBuilder(column: $table.archived, builder: (column) => column);

  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  Expression<T> recordsRefs<T extends Object>(
    Expression<T> Function($$RecordsTableAnnotationComposer a) f,
  ) {
    final $$RecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.records,
      getReferencedColumn: (t) => t.tagId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$RecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.records,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TagsTableTableManager
    extends
        RootTableManager<
          _$LedgerDatabase,
          $TagsTable,
          Tag,
          $$TagsTableFilterComposer,
          $$TagsTableOrderingComposer,
          $$TagsTableAnnotationComposer,
          $$TagsTableCreateCompanionBuilder,
          $$TagsTableUpdateCompanionBuilder,
          (Tag, $$TagsTableReferences),
          Tag,
          PrefetchHooks Function({bool recordsRefs})
        > {
  $$TagsTableTableManager(_$LedgerDatabase db, $TagsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TagsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TagsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TagsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<bool> archived = const Value.absent(),
            Value<int> id = const Value.absent(),
            Value<String> label = const Value.absent(),
          }) => TagsCompanion(archived: archived, id: id, label: label),
          createCompanionCallback: ({
            Value<bool> archived = const Value.absent(),
            Value<int> id = const Value.absent(),
            required String label,
          }) => TagsCompanion.insert(archived: archived, id: id, label: label),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TagsTable, Tag>(table),
                  $$TagsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({recordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (recordsRefs) db.records],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (recordsRefs)
                    await $_getPrefetchedDataByColumns<
                      Tag,
                      $TagsTable,
                      Record,
                      $RecordsTable
                    >(
                      currentTable: table,
                      referencedTable: $$TagsTableReferences._recordsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$TagsTableReferences(db, table, p0).recordsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'tag_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TagsTableProcessedTableManager =
    ProcessedTableManager<
      _$LedgerDatabase,
      $TagsTable,
      Tag,
      $$TagsTableFilterComposer,
      $$TagsTableOrderingComposer,
      $$TagsTableAnnotationComposer,
      $$TagsTableCreateCompanionBuilder,
      $$TagsTableUpdateCompanionBuilder,
      (Tag, $$TagsTableReferences),
      Tag,
      PrefetchHooks Function({bool recordsRefs})
    >;
typedef $$RecordsTableCreateCompanionBuilder = RecordsCompanion Function({
  Value<int?> formerPeriodId,
  Value<String?> formerPeriodName,
  required String id,
  Value<int?> periodId,
  Value<int?> tagId,
  required String timestamp,
  required EntryKind kind,
  required int amount,
  Value<String?> note,
  Value<int> rowid,
});
typedef $$RecordsTableUpdateCompanionBuilder = RecordsCompanion Function({
  Value<int?> formerPeriodId,
  Value<String?> formerPeriodName,
  Value<String> id,
  Value<int?> periodId,
  Value<int?> tagId,
  Value<String> timestamp,
  Value<EntryKind> kind,
  Value<int> amount,
  Value<String?> note,
  Value<int> rowid,
});

final class $$RecordsTableReferences
    extends BaseReferences<_$LedgerDatabase, $RecordsTable, Record> {
  $$RecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PeriodsTable _periodIdTable(_$LedgerDatabase db) =>
      db.periods.createAlias('records__period_id__periods__id');

  $$PeriodsTableProcessedTableManager? get periodId {
    final $_column = $_itemColumn<int>('period_id');
    if ($_column == null) return null;
    final manager = $$PeriodsTableTableManager(
      $_db,
      $_db.periods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_periodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TagsTable _tagIdTable(_$LedgerDatabase db) =>
      db.tags.createAlias('records__tag_id__tags__id');

  $$TagsTableProcessedTableManager? get tagId {
    final $_column = $_itemColumn<int>('tag_id');
    if ($_column == null) return null;
    final manager = $$TagsTableTableManager(
      $_db,
      $_db.tags,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tagIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$RecordsTableFilterComposer
    extends Composer<_$LedgerDatabase, $RecordsTable> {
  $$RecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get formerPeriodId => $composableBuilder(
    column: $table.formerPeriodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formerPeriodName => $composableBuilder(
    column: $table.formerPeriodName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<EntryKind, EntryKind, String> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnFilters(column),
  );

  $$PeriodsTableFilterComposer get periodId {
    final $$PeriodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableFilterComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableFilterComposer get tagId {
    final $$TagsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableFilterComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordsTableOrderingComposer
    extends Composer<_$LedgerDatabase, $RecordsTable> {
  $$RecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get formerPeriodId => $composableBuilder(
    column: $table.formerPeriodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formerPeriodName => $composableBuilder(
    column: $table.formerPeriodName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get note => $composableBuilder(
    column: $table.note,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeriodsTableOrderingComposer get periodId {
    final $$PeriodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableOrderingComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableOrderingComposer get tagId {
    final $$TagsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableOrderingComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordsTableAnnotationComposer
    extends Composer<_$LedgerDatabase, $RecordsTable> {
  $$RecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get formerPeriodId => $composableBuilder(
    column: $table.formerPeriodId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formerPeriodName => $composableBuilder(
    column: $table.formerPeriodName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumnWithTypeConverter<EntryKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  $$PeriodsTableAnnotationComposer get periodId {
    final $$PeriodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableAnnotationComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TagsTableAnnotationComposer get tagId {
    final $$TagsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tagId,
      referencedTable: $db.tags,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TagsTableAnnotationComposer(
            $db: $db,
            $table: $db.tags,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$RecordsTableTableManager
    extends
        RootTableManager<
          _$LedgerDatabase,
          $RecordsTable,
          Record,
          $$RecordsTableFilterComposer,
          $$RecordsTableOrderingComposer,
          $$RecordsTableAnnotationComposer,
          $$RecordsTableCreateCompanionBuilder,
          $$RecordsTableUpdateCompanionBuilder,
          (Record, $$RecordsTableReferences),
          Record,
          PrefetchHooks Function({bool periodId, bool tagId})
        > {
  $$RecordsTableTableManager(_$LedgerDatabase db, $RecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int?> formerPeriodId = const Value.absent(),
                Value<String?> formerPeriodName = const Value.absent(),
                Value<String> id = const Value.absent(),
                Value<int?> periodId = const Value.absent(),
                Value<int?> tagId = const Value.absent(),
                Value<String> timestamp = const Value.absent(),
                Value<EntryKind> kind = const Value.absent(),
                Value<int> amount = const Value.absent(),
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordsCompanion(
                formerPeriodId: formerPeriodId,
                formerPeriodName: formerPeriodName,
                id: id,
                periodId: periodId,
                tagId: tagId,
                timestamp: timestamp,
                kind: kind,
                amount: amount,
                note: note,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                Value<int?> formerPeriodId = const Value.absent(),
                Value<String?> formerPeriodName = const Value.absent(),
                required String id,
                Value<int?> periodId = const Value.absent(),
                Value<int?> tagId = const Value.absent(),
                required String timestamp,
                required EntryKind kind,
                required int amount,
                Value<String?> note = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RecordsCompanion.insert(
                formerPeriodId: formerPeriodId,
                formerPeriodName: formerPeriodName,
                id: id,
                periodId: periodId,
                tagId: tagId,
                timestamp: timestamp,
                kind: kind,
                amount: amount,
                note: note,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RecordsTable, Record>(table),
                  $$RecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({periodId = false, tagId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (periodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.periodId,
                        referencedTable: $$RecordsTableReferences
                            ._periodIdTable(db),
                        referencedColumn: $$RecordsTableReferences
                            ._periodIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tagId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tagId,
                        referencedTable: $$RecordsTableReferences._tagIdTable(
                          db,
                        ),
                        referencedColumn: $$RecordsTableReferences
                            ._tagIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$RecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$LedgerDatabase,
      $RecordsTable,
      Record,
      $$RecordsTableFilterComposer,
      $$RecordsTableOrderingComposer,
      $$RecordsTableAnnotationComposer,
      $$RecordsTableCreateCompanionBuilder,
      $$RecordsTableUpdateCompanionBuilder,
      (Record, $$RecordsTableReferences),
      Record,
      PrefetchHooks Function({bool periodId, bool tagId})
    >;
typedef $$SurplusDecisionsTableCreateCompanionBuilder =
    SurplusDecisionsCompanion Function({
      required int periodId,
      required String day,
      Value<int> rowid,
    });
typedef $$SurplusDecisionsTableUpdateCompanionBuilder =
    SurplusDecisionsCompanion Function({
      Value<int> periodId,
      Value<String> day,
      Value<int> rowid,
    });

final class $$SurplusDecisionsTableReferences
    extends
        BaseReferences<
          _$LedgerDatabase,
          $SurplusDecisionsTable,
          SurplusDecision
        > {
  $$SurplusDecisionsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $PeriodsTable _periodIdTable(_$LedgerDatabase db) =>
      db.periods.createAlias('surplus_decisions__period_id__periods__id');

  $$PeriodsTableProcessedTableManager get periodId {
    final $_column = $_itemColumn<int>('period_id')!;

    final manager = $$PeriodsTableTableManager(
      $_db,
      $_db.periods,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_periodIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SurplusDecisionsTableFilterComposer
    extends Composer<_$LedgerDatabase, $SurplusDecisionsTable> {
  $$SurplusDecisionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  $$PeriodsTableFilterComposer get periodId {
    final $$PeriodsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableFilterComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SurplusDecisionsTableOrderingComposer
    extends Composer<_$LedgerDatabase, $SurplusDecisionsTable> {
  $$SurplusDecisionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  $$PeriodsTableOrderingComposer get periodId {
    final $$PeriodsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableOrderingComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SurplusDecisionsTableAnnotationComposer
    extends Composer<_$LedgerDatabase, $SurplusDecisionsTable> {
  $$SurplusDecisionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  $$PeriodsTableAnnotationComposer get periodId {
    final $$PeriodsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.periodId,
      referencedTable: $db.periods,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PeriodsTableAnnotationComposer(
            $db: $db,
            $table: $db.periods,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SurplusDecisionsTableTableManager
    extends
        RootTableManager<
          _$LedgerDatabase,
          $SurplusDecisionsTable,
          SurplusDecision,
          $$SurplusDecisionsTableFilterComposer,
          $$SurplusDecisionsTableOrderingComposer,
          $$SurplusDecisionsTableAnnotationComposer,
          $$SurplusDecisionsTableCreateCompanionBuilder,
          $$SurplusDecisionsTableUpdateCompanionBuilder,
          (SurplusDecision, $$SurplusDecisionsTableReferences),
          SurplusDecision,
          PrefetchHooks Function({bool periodId})
        > {
  $$SurplusDecisionsTableTableManager(
    _$LedgerDatabase db,
    $SurplusDecisionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SurplusDecisionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SurplusDecisionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SurplusDecisionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> periodId = const Value.absent(),
                Value<String> day = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SurplusDecisionsCompanion(
                periodId: periodId,
                day: day,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required int periodId,
                required String day,
                Value<int> rowid = const Value.absent(),
              }) => SurplusDecisionsCompanion.insert(
                periodId: periodId,
                day: day,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SurplusDecisionsTable, SurplusDecision>(table),
                  $$SurplusDecisionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({periodId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
                    T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic
                    >
                  >(state) {
                    if (periodId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.periodId,
                        referencedTable: $$SurplusDecisionsTableReferences
                            ._periodIdTable(db),
                        referencedColumn: $$SurplusDecisionsTableReferences
                            ._periodIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SurplusDecisionsTableProcessedTableManager =
    ProcessedTableManager<
      _$LedgerDatabase,
      $SurplusDecisionsTable,
      SurplusDecision,
      $$SurplusDecisionsTableFilterComposer,
      $$SurplusDecisionsTableOrderingComposer,
      $$SurplusDecisionsTableAnnotationComposer,
      $$SurplusDecisionsTableCreateCompanionBuilder,
      $$SurplusDecisionsTableUpdateCompanionBuilder,
      (SurplusDecision, $$SurplusDecisionsTableReferences),
      SurplusDecision,
      PrefetchHooks Function({bool periodId})
    >;

class $LedgerDatabaseManager {
  final _$LedgerDatabase _db;
  $LedgerDatabaseManager(this._db);
  $$PeriodsTableTableManager get periods =>
      $$PeriodsTableTableManager(_db, _db.periods);
  $$BillsTableTableManager get bills =>
      $$BillsTableTableManager(_db, _db.bills);
  $$TagsTableTableManager get tags => $$TagsTableTableManager(_db, _db.tags);
  $$RecordsTableTableManager get records =>
      $$RecordsTableTableManager(_db, _db.records);
  $$SurplusDecisionsTableTableManager get surplusDecisions =>
      $$SurplusDecisionsTableTableManager(_db, _db.surplusDecisions);
}
