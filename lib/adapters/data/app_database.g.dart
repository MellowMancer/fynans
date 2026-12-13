// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CardsTable extends Cards with TableInfo<$CardsTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _issuerMeta = const VerificationMeta('issuer');
  @override
  late final GeneratedColumn<String> issuer = GeneratedColumn<String>(
      'issuer', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<CardType, String> type =
      GeneratedColumn<String>('type', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<CardType>($CardsTable.$convertertype);
  @override
  late final GeneratedColumnWithTypeConverter<CardStatus, String> status =
      GeneratedColumn<String>('status', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<CardStatus>($CardsTable.$converterstatus);
  static const VerificationMeta _last4Meta = const VerificationMeta('last4');
  @override
  late final GeneratedColumn<String> last4 = GeneratedColumn<String>(
      'last4', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _accountLast4Meta =
      const VerificationMeta('accountLast4');
  @override
  late final GeneratedColumn<String> accountLast4 = GeneratedColumn<String>(
      'account_last4', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _creditLimitMeta =
      const VerificationMeta('creditLimit');
  @override
  late final GeneratedColumn<double> creditLimit = GeneratedColumn<double>(
      'credit_limit', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _nicknameMeta =
      const VerificationMeta('nickname');
  @override
  late final GeneratedColumn<String> nickname = GeneratedColumn<String>(
      'nickname', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _closedOnMeta =
      const VerificationMeta('closedOn');
  @override
  late final GeneratedColumn<DateTime> closedOn = GeneratedColumn<DateTime>(
      'closed_on', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        issuer,
        type,
        status,
        last4,
        accountLast4,
        creditLimit,
        nickname,
        closedOn
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(Insertable<CardRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('issuer')) {
      context.handle(_issuerMeta,
          issuer.isAcceptableOrUnknown(data['issuer']!, _issuerMeta));
    } else if (isInserting) {
      context.missing(_issuerMeta);
    }
    if (data.containsKey('last4')) {
      context.handle(
          _last4Meta, last4.isAcceptableOrUnknown(data['last4']!, _last4Meta));
    } else if (isInserting) {
      context.missing(_last4Meta);
    }
    if (data.containsKey('account_last4')) {
      context.handle(
          _accountLast4Meta,
          accountLast4.isAcceptableOrUnknown(
              data['account_last4']!, _accountLast4Meta));
    }
    if (data.containsKey('credit_limit')) {
      context.handle(
          _creditLimitMeta,
          creditLimit.isAcceptableOrUnknown(
              data['credit_limit']!, _creditLimitMeta));
    }
    if (data.containsKey('nickname')) {
      context.handle(_nicknameMeta,
          nickname.isAcceptableOrUnknown(data['nickname']!, _nicknameMeta));
    }
    if (data.containsKey('closed_on')) {
      context.handle(_closedOnMeta,
          closedOn.isAcceptableOrUnknown(data['closed_on']!, _closedOnMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {issuer, type, last4},
      ];
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      issuer: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}issuer'])!,
      type: $CardsTable.$convertertype.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!),
      status: $CardsTable.$converterstatus.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!),
      last4: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last4'])!,
      accountLast4: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_last4']),
      creditLimit: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}credit_limit']),
      nickname: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}nickname']),
      closedOn: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}closed_on']),
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardType, String, String> $convertertype =
      const EnumNameConverter<CardType>(CardType.values);
  static JsonTypeConverter2<CardStatus, String, String> $converterstatus =
      const EnumNameConverter<CardStatus>(CardStatus.values);
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final int id;
  final String issuer;
  final CardType type;
  final CardStatus status;

  /// 2-4 digits, stored as text so a leading zero survives.
  final String last4;

  /// Bank Acct Last 4 digits. Only for Debit Cards
  final String? accountLast4;

  /// The Credit Limit for any credit card. Only for Credit Cards
  final double? creditLimit;
  final String? nickname;
  final DateTime? closedOn;
  const CardRow(
      {required this.id,
      required this.issuer,
      required this.type,
      required this.status,
      required this.last4,
      this.accountLast4,
      this.creditLimit,
      this.nickname,
      this.closedOn});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['issuer'] = Variable<String>(issuer);
    {
      map['type'] = Variable<String>($CardsTable.$convertertype.toSql(type));
    }
    {
      map['status'] =
          Variable<String>($CardsTable.$converterstatus.toSql(status));
    }
    map['last4'] = Variable<String>(last4);
    if (!nullToAbsent || accountLast4 != null) {
      map['account_last4'] = Variable<String>(accountLast4);
    }
    if (!nullToAbsent || creditLimit != null) {
      map['credit_limit'] = Variable<double>(creditLimit);
    }
    if (!nullToAbsent || nickname != null) {
      map['nickname'] = Variable<String>(nickname);
    }
    if (!nullToAbsent || closedOn != null) {
      map['closed_on'] = Variable<DateTime>(closedOn);
    }
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      issuer: Value(issuer),
      type: Value(type),
      status: Value(status),
      last4: Value(last4),
      accountLast4: accountLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(accountLast4),
      creditLimit: creditLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(creditLimit),
      nickname: nickname == null && nullToAbsent
          ? const Value.absent()
          : Value(nickname),
      closedOn: closedOn == null && nullToAbsent
          ? const Value.absent()
          : Value(closedOn),
    );
  }

  factory CardRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      id: serializer.fromJson<int>(json['id']),
      issuer: serializer.fromJson<String>(json['issuer']),
      type: $CardsTable.$convertertype
          .fromJson(serializer.fromJson<String>(json['type'])),
      status: $CardsTable.$converterstatus
          .fromJson(serializer.fromJson<String>(json['status'])),
      last4: serializer.fromJson<String>(json['last4']),
      accountLast4: serializer.fromJson<String?>(json['accountLast4']),
      creditLimit: serializer.fromJson<double?>(json['creditLimit']),
      nickname: serializer.fromJson<String?>(json['nickname']),
      closedOn: serializer.fromJson<DateTime?>(json['closedOn']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'issuer': serializer.toJson<String>(issuer),
      'type':
          serializer.toJson<String>($CardsTable.$convertertype.toJson(type)),
      'status': serializer
          .toJson<String>($CardsTable.$converterstatus.toJson(status)),
      'last4': serializer.toJson<String>(last4),
      'accountLast4': serializer.toJson<String?>(accountLast4),
      'creditLimit': serializer.toJson<double?>(creditLimit),
      'nickname': serializer.toJson<String?>(nickname),
      'closedOn': serializer.toJson<DateTime?>(closedOn),
    };
  }

  CardRow copyWith(
          {int? id,
          String? issuer,
          CardType? type,
          CardStatus? status,
          String? last4,
          Value<String?> accountLast4 = const Value.absent(),
          Value<double?> creditLimit = const Value.absent(),
          Value<String?> nickname = const Value.absent(),
          Value<DateTime?> closedOn = const Value.absent()}) =>
      CardRow(
        id: id ?? this.id,
        issuer: issuer ?? this.issuer,
        type: type ?? this.type,
        status: status ?? this.status,
        last4: last4 ?? this.last4,
        accountLast4:
            accountLast4.present ? accountLast4.value : this.accountLast4,
        creditLimit: creditLimit.present ? creditLimit.value : this.creditLimit,
        nickname: nickname.present ? nickname.value : this.nickname,
        closedOn: closedOn.present ? closedOn.value : this.closedOn,
      );
  CardRow copyWithCompanion(CardsCompanion data) {
    return CardRow(
      id: data.id.present ? data.id.value : this.id,
      issuer: data.issuer.present ? data.issuer.value : this.issuer,
      type: data.type.present ? data.type.value : this.type,
      status: data.status.present ? data.status.value : this.status,
      last4: data.last4.present ? data.last4.value : this.last4,
      accountLast4: data.accountLast4.present
          ? data.accountLast4.value
          : this.accountLast4,
      creditLimit:
          data.creditLimit.present ? data.creditLimit.value : this.creditLimit,
      nickname: data.nickname.present ? data.nickname.value : this.nickname,
      closedOn: data.closedOn.present ? data.closedOn.value : this.closedOn,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('id: $id, ')
          ..write('issuer: $issuer, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('last4: $last4, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('nickname: $nickname, ')
          ..write('closedOn: $closedOn')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, issuer, type, status, last4, accountLast4,
      creditLimit, nickname, closedOn);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.id == this.id &&
          other.issuer == this.issuer &&
          other.type == this.type &&
          other.status == this.status &&
          other.last4 == this.last4 &&
          other.accountLast4 == this.accountLast4 &&
          other.creditLimit == this.creditLimit &&
          other.nickname == this.nickname &&
          other.closedOn == this.closedOn);
}

class CardsCompanion extends UpdateCompanion<CardRow> {
  final Value<int> id;
  final Value<String> issuer;
  final Value<CardType> type;
  final Value<CardStatus> status;
  final Value<String> last4;
  final Value<String?> accountLast4;
  final Value<double?> creditLimit;
  final Value<String?> nickname;
  final Value<DateTime?> closedOn;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.issuer = const Value.absent(),
    this.type = const Value.absent(),
    this.status = const Value.absent(),
    this.last4 = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.nickname = const Value.absent(),
    this.closedOn = const Value.absent(),
  });
  CardsCompanion.insert({
    this.id = const Value.absent(),
    required String issuer,
    required CardType type,
    required CardStatus status,
    required String last4,
    this.accountLast4 = const Value.absent(),
    this.creditLimit = const Value.absent(),
    this.nickname = const Value.absent(),
    this.closedOn = const Value.absent(),
  })  : issuer = Value(issuer),
        type = Value(type),
        status = Value(status),
        last4 = Value(last4);
  static Insertable<CardRow> custom({
    Expression<int>? id,
    Expression<String>? issuer,
    Expression<String>? type,
    Expression<String>? status,
    Expression<String>? last4,
    Expression<String>? accountLast4,
    Expression<double>? creditLimit,
    Expression<String>? nickname,
    Expression<DateTime>? closedOn,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (issuer != null) 'issuer': issuer,
      if (type != null) 'type': type,
      if (status != null) 'status': status,
      if (last4 != null) 'last4': last4,
      if (accountLast4 != null) 'account_last4': accountLast4,
      if (creditLimit != null) 'credit_limit': creditLimit,
      if (nickname != null) 'nickname': nickname,
      if (closedOn != null) 'closed_on': closedOn,
    });
  }

  CardsCompanion copyWith(
      {Value<int>? id,
      Value<String>? issuer,
      Value<CardType>? type,
      Value<CardStatus>? status,
      Value<String>? last4,
      Value<String?>? accountLast4,
      Value<double?>? creditLimit,
      Value<String?>? nickname,
      Value<DateTime?>? closedOn}) {
    return CardsCompanion(
      id: id ?? this.id,
      issuer: issuer ?? this.issuer,
      type: type ?? this.type,
      status: status ?? this.status,
      last4: last4 ?? this.last4,
      accountLast4: accountLast4 ?? this.accountLast4,
      creditLimit: creditLimit ?? this.creditLimit,
      nickname: nickname ?? this.nickname,
      closedOn: closedOn ?? this.closedOn,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (issuer.present) {
      map['issuer'] = Variable<String>(issuer.value);
    }
    if (type.present) {
      map['type'] =
          Variable<String>($CardsTable.$convertertype.toSql(type.value));
    }
    if (status.present) {
      map['status'] =
          Variable<String>($CardsTable.$converterstatus.toSql(status.value));
    }
    if (last4.present) {
      map['last4'] = Variable<String>(last4.value);
    }
    if (accountLast4.present) {
      map['account_last4'] = Variable<String>(accountLast4.value);
    }
    if (creditLimit.present) {
      map['credit_limit'] = Variable<double>(creditLimit.value);
    }
    if (nickname.present) {
      map['nickname'] = Variable<String>(nickname.value);
    }
    if (closedOn.present) {
      map['closed_on'] = Variable<DateTime>(closedOn.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('issuer: $issuer, ')
          ..write('type: $type, ')
          ..write('status: $status, ')
          ..write('last4: $last4, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('creditLimit: $creditLimit, ')
          ..write('nickname: $nickname, ')
          ..write('closedOn: $closedOn')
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
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
      'date', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _partyMeta = const VerificationMeta('party');
  @override
  late final GeneratedColumn<String> party = GeneratedColumn<String>(
      'party', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isInflowMeta =
      const VerificationMeta('isInflow');
  @override
  late final GeneratedColumn<bool> isInflow = GeneratedColumn<bool>(
      'is_inflow', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_inflow" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  late final GeneratedColumnWithTypeConverter<TransactionKind, String> kind =
      GeneratedColumn<String>('kind', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: Constant(TransactionKind.expense.name))
          .withConverter<TransactionKind>($TransactionsTable.$converterkind);
  static const VerificationMeta _noteMeta = const VerificationMeta('note');
  @override
  late final GeneratedColumn<String> note = GeneratedColumn<String>(
      'note', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _smsIdMeta = const VerificationMeta('smsId');
  @override
  late final GeneratedColumn<String> smsId = GeneratedColumn<String>(
      'sms_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _smsBodyMeta =
      const VerificationMeta('smsBody');
  @override
  late final GeneratedColumn<String> smsBody = GeneratedColumn<String>(
      'sms_body', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> tags =
      GeneratedColumn<String>('tags', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<List<String>>($TransactionsTable.$convertertags);
  @override
  late final GeneratedColumnWithTypeConverter<List<String>, String> groups =
      GeneratedColumn<String>('groups', aliasedName, false,
              type: DriftSqlType.string, requiredDuringInsert: true)
          .withConverter<List<String>>($TransactionsTable.$convertergroups);
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
      'card_id', aliasedName, true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES cards (id)'));
  static const VerificationMeta _cardAvailableLimitMeta =
      const VerificationMeta('cardAvailableLimit');
  @override
  late final GeneratedColumn<double> cardAvailableLimit =
      GeneratedColumn<double>('card_available_limit', aliasedName, true,
          type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _bankMeta = const VerificationMeta('bank');
  @override
  late final GeneratedColumn<String> bank = GeneratedColumn<String>(
      'bank', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountLast4Meta =
      const VerificationMeta('accountLast4');
  @override
  late final GeneratedColumn<String> accountLast4 = GeneratedColumn<String>(
      'account_last4', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _cardLast4Meta =
      const VerificationMeta('cardLast4');
  @override
  late final GeneratedColumn<String> cardLast4 = GeneratedColumn<String>(
      'card_last4', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _balanceAfterMeta =
      const VerificationMeta('balanceAfter');
  @override
  late final GeneratedColumn<double> balanceAfter = GeneratedColumn<double>(
      'balance_after', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
      'sender', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        amount,
        date,
        party,
        isInflow,
        kind,
        note,
        smsId,
        smsBody,
        tags,
        groups,
        cardId,
        cardAvailableLimit,
        bank,
        accountLast4,
        cardLast4,
        balanceAfter,
        sender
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
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
          _dateMeta, date.isAcceptableOrUnknown(data['date']!, _dateMeta));
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('party')) {
      context.handle(
          _partyMeta, party.isAcceptableOrUnknown(data['party']!, _partyMeta));
    } else if (isInserting) {
      context.missing(_partyMeta);
    }
    if (data.containsKey('is_inflow')) {
      context.handle(_isInflowMeta,
          isInflow.isAcceptableOrUnknown(data['is_inflow']!, _isInflowMeta));
    }
    if (data.containsKey('note')) {
      context.handle(
          _noteMeta, note.isAcceptableOrUnknown(data['note']!, _noteMeta));
    }
    if (data.containsKey('sms_id')) {
      context.handle(
          _smsIdMeta, smsId.isAcceptableOrUnknown(data['sms_id']!, _smsIdMeta));
    }
    if (data.containsKey('sms_body')) {
      context.handle(_smsBodyMeta,
          smsBody.isAcceptableOrUnknown(data['sms_body']!, _smsBodyMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(_cardIdMeta,
          cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta));
    }
    if (data.containsKey('card_available_limit')) {
      context.handle(
          _cardAvailableLimitMeta,
          cardAvailableLimit.isAcceptableOrUnknown(
              data['card_available_limit']!, _cardAvailableLimitMeta));
    }
    if (data.containsKey('bank')) {
      context.handle(
          _bankMeta, bank.isAcceptableOrUnknown(data['bank']!, _bankMeta));
    }
    if (data.containsKey('account_last4')) {
      context.handle(
          _accountLast4Meta,
          accountLast4.isAcceptableOrUnknown(
              data['account_last4']!, _accountLast4Meta));
    }
    if (data.containsKey('card_last4')) {
      context.handle(_cardLast4Meta,
          cardLast4.isAcceptableOrUnknown(data['card_last4']!, _cardLast4Meta));
    }
    if (data.containsKey('balance_after')) {
      context.handle(
          _balanceAfterMeta,
          balanceAfter.isAcceptableOrUnknown(
              data['balance_after']!, _balanceAfterMeta));
    }
    if (data.containsKey('sender')) {
      context.handle(_senderMeta,
          sender.isAcceptableOrUnknown(data['sender']!, _senderMeta));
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
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      date: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}date'])!,
      party: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}party'])!,
      isInflow: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_inflow'])!,
      kind: $TransactionsTable.$converterkind.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!),
      note: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}note']),
      smsId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sms_id']),
      smsBody: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sms_body']),
      tags: $TransactionsTable.$convertertags.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}tags'])!),
      groups: $TransactionsTable.$convertergroups.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}groups'])!),
      cardId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}card_id']),
      cardAvailableLimit: attachedDatabase.typeMapping.read(
          DriftSqlType.double, data['${effectivePrefix}card_available_limit']),
      bank: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}bank']),
      accountLast4: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_last4']),
      cardLast4: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_last4']),
      balanceAfter: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}balance_after']),
      sender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender']),
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TransactionKind, String, String> $converterkind =
      const EnumNameConverter<TransactionKind>(TransactionKind.values);
  static JsonTypeConverter2<List<String>, String, List<dynamic>>
      $convertertags = const StringListConverter();
  static JsonTypeConverter2<List<String>, String, List<dynamic>>
      $convertergroups = const StringListConverter();
}

class TransactionRow extends DataClass implements Insertable<TransactionRow> {
  final int id;
  final double amount;
  final DateTime date;
  final String party;
  final bool isInflow;

  /// See `Transaction.kind`. The default exists only because SQLite needs a
  /// value for the rows that already exist when the version 2 migration adds
  /// this NOT NULL column. Every writer sets the kind itself.
  final TransactionKind kind;
  final String? note;

  /// Raw-SMS identity of auto-imported records; null for manual entries.
  ///
  /// Unique, so import idempotency is a schema invariant rather than a
  /// read-then-write check. SQLite treats NULLs as distinct, so any number of
  /// manual entries coexist.
  final String? smsId;
  final String? smsBody;
  final List<String> tags;
  final List<String> groups;

  /// The card this spend/payment belongs to; null for ordinary bank
  /// transactions. `PRAGMA foreign_keys = ON` (see [AppDatabase.migration])
  /// is what actually enforces this reference — SQLite ignores it otherwise.
  final int? cardId;

  /// The available limit reported by this transaction's card SMS, if any.
  /// See `Transaction.cardAvailableLimit`.
  final double? cardAvailableLimit;
  final String? bank;
  final String? accountLast4;
  final String? cardLast4;
  final double? balanceAfter;
  final String? sender;
  const TransactionRow(
      {required this.id,
      required this.amount,
      required this.date,
      required this.party,
      required this.isInflow,
      required this.kind,
      this.note,
      this.smsId,
      this.smsBody,
      required this.tags,
      required this.groups,
      this.cardId,
      this.cardAvailableLimit,
      this.bank,
      this.accountLast4,
      this.cardLast4,
      this.balanceAfter,
      this.sender});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['amount'] = Variable<double>(amount);
    map['date'] = Variable<DateTime>(date);
    map['party'] = Variable<String>(party);
    map['is_inflow'] = Variable<bool>(isInflow);
    {
      map['kind'] =
          Variable<String>($TransactionsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || note != null) {
      map['note'] = Variable<String>(note);
    }
    if (!nullToAbsent || smsId != null) {
      map['sms_id'] = Variable<String>(smsId);
    }
    if (!nullToAbsent || smsBody != null) {
      map['sms_body'] = Variable<String>(smsBody);
    }
    {
      map['tags'] =
          Variable<String>($TransactionsTable.$convertertags.toSql(tags));
    }
    {
      map['groups'] =
          Variable<String>($TransactionsTable.$convertergroups.toSql(groups));
    }
    if (!nullToAbsent || cardId != null) {
      map['card_id'] = Variable<int>(cardId);
    }
    if (!nullToAbsent || cardAvailableLimit != null) {
      map['card_available_limit'] = Variable<double>(cardAvailableLimit);
    }
    if (!nullToAbsent || bank != null) {
      map['bank'] = Variable<String>(bank);
    }
    if (!nullToAbsent || accountLast4 != null) {
      map['account_last4'] = Variable<String>(accountLast4);
    }
    if (!nullToAbsent || cardLast4 != null) {
      map['card_last4'] = Variable<String>(cardLast4);
    }
    if (!nullToAbsent || balanceAfter != null) {
      map['balance_after'] = Variable<double>(balanceAfter);
    }
    if (!nullToAbsent || sender != null) {
      map['sender'] = Variable<String>(sender);
    }
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      amount: Value(amount),
      date: Value(date),
      party: Value(party),
      isInflow: Value(isInflow),
      kind: Value(kind),
      note: note == null && nullToAbsent ? const Value.absent() : Value(note),
      smsId:
          smsId == null && nullToAbsent ? const Value.absent() : Value(smsId),
      smsBody: smsBody == null && nullToAbsent
          ? const Value.absent()
          : Value(smsBody),
      tags: Value(tags),
      groups: Value(groups),
      cardId:
          cardId == null && nullToAbsent ? const Value.absent() : Value(cardId),
      cardAvailableLimit: cardAvailableLimit == null && nullToAbsent
          ? const Value.absent()
          : Value(cardAvailableLimit),
      bank: bank == null && nullToAbsent ? const Value.absent() : Value(bank),
      accountLast4: accountLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(accountLast4),
      cardLast4: cardLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(cardLast4),
      balanceAfter: balanceAfter == null && nullToAbsent
          ? const Value.absent()
          : Value(balanceAfter),
      sender:
          sender == null && nullToAbsent ? const Value.absent() : Value(sender),
    );
  }

  factory TransactionRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TransactionRow(
      id: serializer.fromJson<int>(json['id']),
      amount: serializer.fromJson<double>(json['amount']),
      date: serializer.fromJson<DateTime>(json['date']),
      party: serializer.fromJson<String>(json['party']),
      isInflow: serializer.fromJson<bool>(json['isInflow']),
      kind: $TransactionsTable.$converterkind
          .fromJson(serializer.fromJson<String>(json['kind'])),
      note: serializer.fromJson<String?>(json['note']),
      smsId: serializer.fromJson<String?>(json['smsId']),
      smsBody: serializer.fromJson<String?>(json['smsBody']),
      tags: $TransactionsTable.$convertertags
          .fromJson(serializer.fromJson<List<dynamic>>(json['tags'])),
      groups: $TransactionsTable.$convertergroups
          .fromJson(serializer.fromJson<List<dynamic>>(json['groups'])),
      cardId: serializer.fromJson<int?>(json['cardId']),
      cardAvailableLimit:
          serializer.fromJson<double?>(json['cardAvailableLimit']),
      bank: serializer.fromJson<String?>(json['bank']),
      accountLast4: serializer.fromJson<String?>(json['accountLast4']),
      cardLast4: serializer.fromJson<String?>(json['cardLast4']),
      balanceAfter: serializer.fromJson<double?>(json['balanceAfter']),
      sender: serializer.fromJson<String?>(json['sender']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'amount': serializer.toJson<double>(amount),
      'date': serializer.toJson<DateTime>(date),
      'party': serializer.toJson<String>(party),
      'isInflow': serializer.toJson<bool>(isInflow),
      'kind': serializer
          .toJson<String>($TransactionsTable.$converterkind.toJson(kind)),
      'note': serializer.toJson<String?>(note),
      'smsId': serializer.toJson<String?>(smsId),
      'smsBody': serializer.toJson<String?>(smsBody),
      'tags': serializer.toJson<List<dynamic>>(
          $TransactionsTable.$convertertags.toJson(tags)),
      'groups': serializer.toJson<List<dynamic>>(
          $TransactionsTable.$convertergroups.toJson(groups)),
      'cardId': serializer.toJson<int?>(cardId),
      'cardAvailableLimit': serializer.toJson<double?>(cardAvailableLimit),
      'bank': serializer.toJson<String?>(bank),
      'accountLast4': serializer.toJson<String?>(accountLast4),
      'cardLast4': serializer.toJson<String?>(cardLast4),
      'balanceAfter': serializer.toJson<double?>(balanceAfter),
      'sender': serializer.toJson<String?>(sender),
    };
  }

  TransactionRow copyWith(
          {int? id,
          double? amount,
          DateTime? date,
          String? party,
          bool? isInflow,
          TransactionKind? kind,
          Value<String?> note = const Value.absent(),
          Value<String?> smsId = const Value.absent(),
          Value<String?> smsBody = const Value.absent(),
          List<String>? tags,
          List<String>? groups,
          Value<int?> cardId = const Value.absent(),
          Value<double?> cardAvailableLimit = const Value.absent(),
          Value<String?> bank = const Value.absent(),
          Value<String?> accountLast4 = const Value.absent(),
          Value<String?> cardLast4 = const Value.absent(),
          Value<double?> balanceAfter = const Value.absent(),
          Value<String?> sender = const Value.absent()}) =>
      TransactionRow(
        id: id ?? this.id,
        amount: amount ?? this.amount,
        date: date ?? this.date,
        party: party ?? this.party,
        isInflow: isInflow ?? this.isInflow,
        kind: kind ?? this.kind,
        note: note.present ? note.value : this.note,
        smsId: smsId.present ? smsId.value : this.smsId,
        smsBody: smsBody.present ? smsBody.value : this.smsBody,
        tags: tags ?? this.tags,
        groups: groups ?? this.groups,
        cardId: cardId.present ? cardId.value : this.cardId,
        cardAvailableLimit: cardAvailableLimit.present
            ? cardAvailableLimit.value
            : this.cardAvailableLimit,
        bank: bank.present ? bank.value : this.bank,
        accountLast4:
            accountLast4.present ? accountLast4.value : this.accountLast4,
        cardLast4: cardLast4.present ? cardLast4.value : this.cardLast4,
        balanceAfter:
            balanceAfter.present ? balanceAfter.value : this.balanceAfter,
        sender: sender.present ? sender.value : this.sender,
      );
  TransactionRow copyWithCompanion(TransactionsCompanion data) {
    return TransactionRow(
      id: data.id.present ? data.id.value : this.id,
      amount: data.amount.present ? data.amount.value : this.amount,
      date: data.date.present ? data.date.value : this.date,
      party: data.party.present ? data.party.value : this.party,
      isInflow: data.isInflow.present ? data.isInflow.value : this.isInflow,
      kind: data.kind.present ? data.kind.value : this.kind,
      note: data.note.present ? data.note.value : this.note,
      smsId: data.smsId.present ? data.smsId.value : this.smsId,
      smsBody: data.smsBody.present ? data.smsBody.value : this.smsBody,
      tags: data.tags.present ? data.tags.value : this.tags,
      groups: data.groups.present ? data.groups.value : this.groups,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      cardAvailableLimit: data.cardAvailableLimit.present
          ? data.cardAvailableLimit.value
          : this.cardAvailableLimit,
      bank: data.bank.present ? data.bank.value : this.bank,
      accountLast4: data.accountLast4.present
          ? data.accountLast4.value
          : this.accountLast4,
      cardLast4: data.cardLast4.present ? data.cardLast4.value : this.cardLast4,
      balanceAfter: data.balanceAfter.present
          ? data.balanceAfter.value
          : this.balanceAfter,
      sender: data.sender.present ? data.sender.value : this.sender,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TransactionRow(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('party: $party, ')
          ..write('isInflow: $isInflow, ')
          ..write('kind: $kind, ')
          ..write('note: $note, ')
          ..write('smsId: $smsId, ')
          ..write('smsBody: $smsBody, ')
          ..write('tags: $tags, ')
          ..write('groups: $groups, ')
          ..write('cardId: $cardId, ')
          ..write('cardAvailableLimit: $cardAvailableLimit, ')
          ..write('bank: $bank, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('cardLast4: $cardLast4, ')
          ..write('balanceAfter: $balanceAfter, ')
          ..write('sender: $sender')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      amount,
      date,
      party,
      isInflow,
      kind,
      note,
      smsId,
      smsBody,
      tags,
      groups,
      cardId,
      cardAvailableLimit,
      bank,
      accountLast4,
      cardLast4,
      balanceAfter,
      sender);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TransactionRow &&
          other.id == this.id &&
          other.amount == this.amount &&
          other.date == this.date &&
          other.party == this.party &&
          other.isInflow == this.isInflow &&
          other.kind == this.kind &&
          other.note == this.note &&
          other.smsId == this.smsId &&
          other.smsBody == this.smsBody &&
          other.tags == this.tags &&
          other.groups == this.groups &&
          other.cardId == this.cardId &&
          other.cardAvailableLimit == this.cardAvailableLimit &&
          other.bank == this.bank &&
          other.accountLast4 == this.accountLast4 &&
          other.cardLast4 == this.cardLast4 &&
          other.balanceAfter == this.balanceAfter &&
          other.sender == this.sender);
}

class TransactionsCompanion extends UpdateCompanion<TransactionRow> {
  final Value<int> id;
  final Value<double> amount;
  final Value<DateTime> date;
  final Value<String> party;
  final Value<bool> isInflow;
  final Value<TransactionKind> kind;
  final Value<String?> note;
  final Value<String?> smsId;
  final Value<String?> smsBody;
  final Value<List<String>> tags;
  final Value<List<String>> groups;
  final Value<int?> cardId;
  final Value<double?> cardAvailableLimit;
  final Value<String?> bank;
  final Value<String?> accountLast4;
  final Value<String?> cardLast4;
  final Value<double?> balanceAfter;
  final Value<String?> sender;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.amount = const Value.absent(),
    this.date = const Value.absent(),
    this.party = const Value.absent(),
    this.isInflow = const Value.absent(),
    this.kind = const Value.absent(),
    this.note = const Value.absent(),
    this.smsId = const Value.absent(),
    this.smsBody = const Value.absent(),
    this.tags = const Value.absent(),
    this.groups = const Value.absent(),
    this.cardId = const Value.absent(),
    this.cardAvailableLimit = const Value.absent(),
    this.bank = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.cardLast4 = const Value.absent(),
    this.balanceAfter = const Value.absent(),
    this.sender = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required double amount,
    required DateTime date,
    required String party,
    this.isInflow = const Value.absent(),
    this.kind = const Value.absent(),
    this.note = const Value.absent(),
    this.smsId = const Value.absent(),
    this.smsBody = const Value.absent(),
    required List<String> tags,
    required List<String> groups,
    this.cardId = const Value.absent(),
    this.cardAvailableLimit = const Value.absent(),
    this.bank = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.cardLast4 = const Value.absent(),
    this.balanceAfter = const Value.absent(),
    this.sender = const Value.absent(),
  })  : amount = Value(amount),
        date = Value(date),
        party = Value(party),
        tags = Value(tags),
        groups = Value(groups);
  static Insertable<TransactionRow> custom({
    Expression<int>? id,
    Expression<double>? amount,
    Expression<DateTime>? date,
    Expression<String>? party,
    Expression<bool>? isInflow,
    Expression<String>? kind,
    Expression<String>? note,
    Expression<String>? smsId,
    Expression<String>? smsBody,
    Expression<String>? tags,
    Expression<String>? groups,
    Expression<int>? cardId,
    Expression<double>? cardAvailableLimit,
    Expression<String>? bank,
    Expression<String>? accountLast4,
    Expression<String>? cardLast4,
    Expression<double>? balanceAfter,
    Expression<String>? sender,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (amount != null) 'amount': amount,
      if (date != null) 'date': date,
      if (party != null) 'party': party,
      if (isInflow != null) 'is_inflow': isInflow,
      if (kind != null) 'kind': kind,
      if (note != null) 'note': note,
      if (smsId != null) 'sms_id': smsId,
      if (smsBody != null) 'sms_body': smsBody,
      if (tags != null) 'tags': tags,
      if (groups != null) 'groups': groups,
      if (cardId != null) 'card_id': cardId,
      if (cardAvailableLimit != null)
        'card_available_limit': cardAvailableLimit,
      if (bank != null) 'bank': bank,
      if (accountLast4 != null) 'account_last4': accountLast4,
      if (cardLast4 != null) 'card_last4': cardLast4,
      if (balanceAfter != null) 'balance_after': balanceAfter,
      if (sender != null) 'sender': sender,
    });
  }

  TransactionsCompanion copyWith(
      {Value<int>? id,
      Value<double>? amount,
      Value<DateTime>? date,
      Value<String>? party,
      Value<bool>? isInflow,
      Value<TransactionKind>? kind,
      Value<String?>? note,
      Value<String?>? smsId,
      Value<String?>? smsBody,
      Value<List<String>>? tags,
      Value<List<String>>? groups,
      Value<int?>? cardId,
      Value<double?>? cardAvailableLimit,
      Value<String?>? bank,
      Value<String?>? accountLast4,
      Value<String?>? cardLast4,
      Value<double?>? balanceAfter,
      Value<String?>? sender}) {
    return TransactionsCompanion(
      id: id ?? this.id,
      amount: amount ?? this.amount,
      date: date ?? this.date,
      party: party ?? this.party,
      isInflow: isInflow ?? this.isInflow,
      kind: kind ?? this.kind,
      note: note ?? this.note,
      smsId: smsId ?? this.smsId,
      smsBody: smsBody ?? this.smsBody,
      tags: tags ?? this.tags,
      groups: groups ?? this.groups,
      cardId: cardId ?? this.cardId,
      cardAvailableLimit: cardAvailableLimit ?? this.cardAvailableLimit,
      bank: bank ?? this.bank,
      accountLast4: accountLast4 ?? this.accountLast4,
      cardLast4: cardLast4 ?? this.cardLast4,
      balanceAfter: balanceAfter ?? this.balanceAfter,
      sender: sender ?? this.sender,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (party.present) {
      map['party'] = Variable<String>(party.value);
    }
    if (isInflow.present) {
      map['is_inflow'] = Variable<bool>(isInflow.value);
    }
    if (kind.present) {
      map['kind'] =
          Variable<String>($TransactionsTable.$converterkind.toSql(kind.value));
    }
    if (note.present) {
      map['note'] = Variable<String>(note.value);
    }
    if (smsId.present) {
      map['sms_id'] = Variable<String>(smsId.value);
    }
    if (smsBody.present) {
      map['sms_body'] = Variable<String>(smsBody.value);
    }
    if (tags.present) {
      map['tags'] =
          Variable<String>($TransactionsTable.$convertertags.toSql(tags.value));
    }
    if (groups.present) {
      map['groups'] = Variable<String>(
          $TransactionsTable.$convertergroups.toSql(groups.value));
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (cardAvailableLimit.present) {
      map['card_available_limit'] = Variable<double>(cardAvailableLimit.value);
    }
    if (bank.present) {
      map['bank'] = Variable<String>(bank.value);
    }
    if (accountLast4.present) {
      map['account_last4'] = Variable<String>(accountLast4.value);
    }
    if (cardLast4.present) {
      map['card_last4'] = Variable<String>(cardLast4.value);
    }
    if (balanceAfter.present) {
      map['balance_after'] = Variable<double>(balanceAfter.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('amount: $amount, ')
          ..write('date: $date, ')
          ..write('party: $party, ')
          ..write('isInflow: $isInflow, ')
          ..write('kind: $kind, ')
          ..write('note: $note, ')
          ..write('smsId: $smsId, ')
          ..write('smsBody: $smsBody, ')
          ..write('tags: $tags, ')
          ..write('groups: $groups, ')
          ..write('cardId: $cardId, ')
          ..write('cardAvailableLimit: $cardAvailableLimit, ')
          ..write('bank: $bank, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('cardLast4: $cardLast4, ')
          ..write('balanceAfter: $balanceAfter, ')
          ..write('sender: $sender')
          ..write(')'))
        .toString();
  }
}

class $DetectedCardsTable extends DetectedCards
    with TableInfo<$DetectedCardsTable, DetectedCardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DetectedCardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _issuerGuessMeta =
      const VerificationMeta('issuerGuess');
  @override
  late final GeneratedColumn<String> issuerGuess = GeneratedColumn<String>(
      'issuer_guess', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _senderMeta = const VerificationMeta('sender');
  @override
  late final GeneratedColumn<String> sender = GeneratedColumn<String>(
      'sender', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  late final GeneratedColumnWithTypeConverter<SightingType, String> type =
      GeneratedColumn<String>('type', aliasedName, false,
              type: DriftSqlType.string,
              requiredDuringInsert: false,
              defaultValue: Constant(SightingType.creditCard.name))
          .withConverter<SightingType>($DetectedCardsTable.$convertertype);
  static const VerificationMeta _last4Meta = const VerificationMeta('last4');
  @override
  late final GeneratedColumn<String> last4 = GeneratedColumn<String>(
      'last4', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _accountLast4Meta =
      const VerificationMeta('accountLast4');
  @override
  late final GeneratedColumn<String> accountLast4 = GeneratedColumn<String>(
      'account_last4', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _firstSeenMeta =
      const VerificationMeta('firstSeen');
  @override
  late final GeneratedColumn<DateTime> firstSeen = GeneratedColumn<DateTime>(
      'first_seen', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _lastSeenMeta =
      const VerificationMeta('lastSeen');
  @override
  late final GeneratedColumn<DateTime> lastSeen = GeneratedColumn<DateTime>(
      'last_seen', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _sightingCountMeta =
      const VerificationMeta('sightingCount');
  @override
  late final GeneratedColumn<int> sightingCount = GeneratedColumn<int>(
      'sighting_count', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: const Constant(1));
  static const VerificationMeta _dismissedMeta =
      const VerificationMeta('dismissed');
  @override
  late final GeneratedColumn<bool> dismissed = GeneratedColumn<bool>(
      'dismissed', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("dismissed" IN (0, 1))'),
      defaultValue: const Constant(false));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        issuerGuess,
        sender,
        type,
        last4,
        accountLast4,
        firstSeen,
        lastSeen,
        sightingCount,
        dismissed
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'detected_cards';
  @override
  VerificationContext validateIntegrity(Insertable<DetectedCardRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('issuer_guess')) {
      context.handle(
          _issuerGuessMeta,
          issuerGuess.isAcceptableOrUnknown(
              data['issuer_guess']!, _issuerGuessMeta));
    } else if (isInserting) {
      context.missing(_issuerGuessMeta);
    }
    if (data.containsKey('sender')) {
      context.handle(_senderMeta,
          sender.isAcceptableOrUnknown(data['sender']!, _senderMeta));
    } else if (isInserting) {
      context.missing(_senderMeta);
    }
    if (data.containsKey('last4')) {
      context.handle(
          _last4Meta, last4.isAcceptableOrUnknown(data['last4']!, _last4Meta));
    }
    if (data.containsKey('account_last4')) {
      context.handle(
          _accountLast4Meta,
          accountLast4.isAcceptableOrUnknown(
              data['account_last4']!, _accountLast4Meta));
    }
    if (data.containsKey('first_seen')) {
      context.handle(_firstSeenMeta,
          firstSeen.isAcceptableOrUnknown(data['first_seen']!, _firstSeenMeta));
    } else if (isInserting) {
      context.missing(_firstSeenMeta);
    }
    if (data.containsKey('last_seen')) {
      context.handle(_lastSeenMeta,
          lastSeen.isAcceptableOrUnknown(data['last_seen']!, _lastSeenMeta));
    } else if (isInserting) {
      context.missing(_lastSeenMeta);
    }
    if (data.containsKey('sighting_count')) {
      context.handle(
          _sightingCountMeta,
          sightingCount.isAcceptableOrUnknown(
              data['sighting_count']!, _sightingCountMeta));
    }
    if (data.containsKey('dismissed')) {
      context.handle(_dismissedMeta,
          dismissed.isAcceptableOrUnknown(data['dismissed']!, _dismissedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {issuerGuess, type, last4, accountLast4},
      ];
  @override
  DetectedCardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DetectedCardRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      issuerGuess: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}issuer_guess'])!,
      sender: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sender'])!,
      type: $DetectedCardsTable.$convertertype.fromSql(attachedDatabase
          .typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])!),
      last4: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}last4']),
      accountLast4: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}account_last4']),
      firstSeen: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}first_seen'])!,
      lastSeen: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}last_seen'])!,
      sightingCount: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}sighting_count'])!,
      dismissed: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}dismissed'])!,
    );
  }

  @override
  $DetectedCardsTable createAlias(String alias) {
    return $DetectedCardsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SightingType, String, String> $convertertype =
      const EnumNameConverter<SightingType>(SightingType.values);
}

class DetectedCardRow extends DataClass implements Insertable<DetectedCardRow> {
  final int id;

  /// Best-effort friendly name derived from the sender (e.g. "HDFC"); falls
  /// back to the raw sender when nothing maps. Never authoritative — the user
  /// can retype it when confirming.
  final String issuerGuess;
  final String sender;

  /// What was found. Version 5; every older sighting was a credit card.
  final SightingType type;

  /// The card digits. Null for an account sighting (nullable since
  /// version 5).
  final String? last4;

  /// The bank account digits that the SMS also named, if any. Added in
  /// version 4.
  final String? accountLast4;
  final DateTime firstSeen;
  final DateTime lastSeen;
  final int sightingCount;

  /// True once the user says "not mine" — stays true so the same card isn't
  /// re-prompted on a future sighting.
  final bool dismissed;
  const DetectedCardRow(
      {required this.id,
      required this.issuerGuess,
      required this.sender,
      required this.type,
      this.last4,
      this.accountLast4,
      required this.firstSeen,
      required this.lastSeen,
      required this.sightingCount,
      required this.dismissed});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['issuer_guess'] = Variable<String>(issuerGuess);
    map['sender'] = Variable<String>(sender);
    {
      map['type'] =
          Variable<String>($DetectedCardsTable.$convertertype.toSql(type));
    }
    if (!nullToAbsent || last4 != null) {
      map['last4'] = Variable<String>(last4);
    }
    if (!nullToAbsent || accountLast4 != null) {
      map['account_last4'] = Variable<String>(accountLast4);
    }
    map['first_seen'] = Variable<DateTime>(firstSeen);
    map['last_seen'] = Variable<DateTime>(lastSeen);
    map['sighting_count'] = Variable<int>(sightingCount);
    map['dismissed'] = Variable<bool>(dismissed);
    return map;
  }

  DetectedCardsCompanion toCompanion(bool nullToAbsent) {
    return DetectedCardsCompanion(
      id: Value(id),
      issuerGuess: Value(issuerGuess),
      sender: Value(sender),
      type: Value(type),
      last4:
          last4 == null && nullToAbsent ? const Value.absent() : Value(last4),
      accountLast4: accountLast4 == null && nullToAbsent
          ? const Value.absent()
          : Value(accountLast4),
      firstSeen: Value(firstSeen),
      lastSeen: Value(lastSeen),
      sightingCount: Value(sightingCount),
      dismissed: Value(dismissed),
    );
  }

  factory DetectedCardRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DetectedCardRow(
      id: serializer.fromJson<int>(json['id']),
      issuerGuess: serializer.fromJson<String>(json['issuerGuess']),
      sender: serializer.fromJson<String>(json['sender']),
      type: $DetectedCardsTable.$convertertype
          .fromJson(serializer.fromJson<String>(json['type'])),
      last4: serializer.fromJson<String?>(json['last4']),
      accountLast4: serializer.fromJson<String?>(json['accountLast4']),
      firstSeen: serializer.fromJson<DateTime>(json['firstSeen']),
      lastSeen: serializer.fromJson<DateTime>(json['lastSeen']),
      sightingCount: serializer.fromJson<int>(json['sightingCount']),
      dismissed: serializer.fromJson<bool>(json['dismissed']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'issuerGuess': serializer.toJson<String>(issuerGuess),
      'sender': serializer.toJson<String>(sender),
      'type': serializer
          .toJson<String>($DetectedCardsTable.$convertertype.toJson(type)),
      'last4': serializer.toJson<String?>(last4),
      'accountLast4': serializer.toJson<String?>(accountLast4),
      'firstSeen': serializer.toJson<DateTime>(firstSeen),
      'lastSeen': serializer.toJson<DateTime>(lastSeen),
      'sightingCount': serializer.toJson<int>(sightingCount),
      'dismissed': serializer.toJson<bool>(dismissed),
    };
  }

  DetectedCardRow copyWith(
          {int? id,
          String? issuerGuess,
          String? sender,
          SightingType? type,
          Value<String?> last4 = const Value.absent(),
          Value<String?> accountLast4 = const Value.absent(),
          DateTime? firstSeen,
          DateTime? lastSeen,
          int? sightingCount,
          bool? dismissed}) =>
      DetectedCardRow(
        id: id ?? this.id,
        issuerGuess: issuerGuess ?? this.issuerGuess,
        sender: sender ?? this.sender,
        type: type ?? this.type,
        last4: last4.present ? last4.value : this.last4,
        accountLast4:
            accountLast4.present ? accountLast4.value : this.accountLast4,
        firstSeen: firstSeen ?? this.firstSeen,
        lastSeen: lastSeen ?? this.lastSeen,
        sightingCount: sightingCount ?? this.sightingCount,
        dismissed: dismissed ?? this.dismissed,
      );
  DetectedCardRow copyWithCompanion(DetectedCardsCompanion data) {
    return DetectedCardRow(
      id: data.id.present ? data.id.value : this.id,
      issuerGuess:
          data.issuerGuess.present ? data.issuerGuess.value : this.issuerGuess,
      sender: data.sender.present ? data.sender.value : this.sender,
      type: data.type.present ? data.type.value : this.type,
      last4: data.last4.present ? data.last4.value : this.last4,
      accountLast4: data.accountLast4.present
          ? data.accountLast4.value
          : this.accountLast4,
      firstSeen: data.firstSeen.present ? data.firstSeen.value : this.firstSeen,
      lastSeen: data.lastSeen.present ? data.lastSeen.value : this.lastSeen,
      sightingCount: data.sightingCount.present
          ? data.sightingCount.value
          : this.sightingCount,
      dismissed: data.dismissed.present ? data.dismissed.value : this.dismissed,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DetectedCardRow(')
          ..write('id: $id, ')
          ..write('issuerGuess: $issuerGuess, ')
          ..write('sender: $sender, ')
          ..write('type: $type, ')
          ..write('last4: $last4, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('sightingCount: $sightingCount, ')
          ..write('dismissed: $dismissed')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, issuerGuess, sender, type, last4,
      accountLast4, firstSeen, lastSeen, sightingCount, dismissed);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DetectedCardRow &&
          other.id == this.id &&
          other.issuerGuess == this.issuerGuess &&
          other.sender == this.sender &&
          other.type == this.type &&
          other.last4 == this.last4 &&
          other.accountLast4 == this.accountLast4 &&
          other.firstSeen == this.firstSeen &&
          other.lastSeen == this.lastSeen &&
          other.sightingCount == this.sightingCount &&
          other.dismissed == this.dismissed);
}

class DetectedCardsCompanion extends UpdateCompanion<DetectedCardRow> {
  final Value<int> id;
  final Value<String> issuerGuess;
  final Value<String> sender;
  final Value<SightingType> type;
  final Value<String?> last4;
  final Value<String?> accountLast4;
  final Value<DateTime> firstSeen;
  final Value<DateTime> lastSeen;
  final Value<int> sightingCount;
  final Value<bool> dismissed;
  const DetectedCardsCompanion({
    this.id = const Value.absent(),
    this.issuerGuess = const Value.absent(),
    this.sender = const Value.absent(),
    this.type = const Value.absent(),
    this.last4 = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    this.firstSeen = const Value.absent(),
    this.lastSeen = const Value.absent(),
    this.sightingCount = const Value.absent(),
    this.dismissed = const Value.absent(),
  });
  DetectedCardsCompanion.insert({
    this.id = const Value.absent(),
    required String issuerGuess,
    required String sender,
    this.type = const Value.absent(),
    this.last4 = const Value.absent(),
    this.accountLast4 = const Value.absent(),
    required DateTime firstSeen,
    required DateTime lastSeen,
    this.sightingCount = const Value.absent(),
    this.dismissed = const Value.absent(),
  })  : issuerGuess = Value(issuerGuess),
        sender = Value(sender),
        firstSeen = Value(firstSeen),
        lastSeen = Value(lastSeen);
  static Insertable<DetectedCardRow> custom({
    Expression<int>? id,
    Expression<String>? issuerGuess,
    Expression<String>? sender,
    Expression<String>? type,
    Expression<String>? last4,
    Expression<String>? accountLast4,
    Expression<DateTime>? firstSeen,
    Expression<DateTime>? lastSeen,
    Expression<int>? sightingCount,
    Expression<bool>? dismissed,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (issuerGuess != null) 'issuer_guess': issuerGuess,
      if (sender != null) 'sender': sender,
      if (type != null) 'type': type,
      if (last4 != null) 'last4': last4,
      if (accountLast4 != null) 'account_last4': accountLast4,
      if (firstSeen != null) 'first_seen': firstSeen,
      if (lastSeen != null) 'last_seen': lastSeen,
      if (sightingCount != null) 'sighting_count': sightingCount,
      if (dismissed != null) 'dismissed': dismissed,
    });
  }

  DetectedCardsCompanion copyWith(
      {Value<int>? id,
      Value<String>? issuerGuess,
      Value<String>? sender,
      Value<SightingType>? type,
      Value<String?>? last4,
      Value<String?>? accountLast4,
      Value<DateTime>? firstSeen,
      Value<DateTime>? lastSeen,
      Value<int>? sightingCount,
      Value<bool>? dismissed}) {
    return DetectedCardsCompanion(
      id: id ?? this.id,
      issuerGuess: issuerGuess ?? this.issuerGuess,
      sender: sender ?? this.sender,
      type: type ?? this.type,
      last4: last4 ?? this.last4,
      accountLast4: accountLast4 ?? this.accountLast4,
      firstSeen: firstSeen ?? this.firstSeen,
      lastSeen: lastSeen ?? this.lastSeen,
      sightingCount: sightingCount ?? this.sightingCount,
      dismissed: dismissed ?? this.dismissed,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (issuerGuess.present) {
      map['issuer_guess'] = Variable<String>(issuerGuess.value);
    }
    if (sender.present) {
      map['sender'] = Variable<String>(sender.value);
    }
    if (type.present) {
      map['type'] = Variable<String>(
          $DetectedCardsTable.$convertertype.toSql(type.value));
    }
    if (last4.present) {
      map['last4'] = Variable<String>(last4.value);
    }
    if (accountLast4.present) {
      map['account_last4'] = Variable<String>(accountLast4.value);
    }
    if (firstSeen.present) {
      map['first_seen'] = Variable<DateTime>(firstSeen.value);
    }
    if (lastSeen.present) {
      map['last_seen'] = Variable<DateTime>(lastSeen.value);
    }
    if (sightingCount.present) {
      map['sighting_count'] = Variable<int>(sightingCount.value);
    }
    if (dismissed.present) {
      map['dismissed'] = Variable<bool>(dismissed.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DetectedCardsCompanion(')
          ..write('id: $id, ')
          ..write('issuerGuess: $issuerGuess, ')
          ..write('sender: $sender, ')
          ..write('type: $type, ')
          ..write('last4: $last4, ')
          ..write('accountLast4: $accountLast4, ')
          ..write('firstSeen: $firstSeen, ')
          ..write('lastSeen: $lastSeen, ')
          ..write('sightingCount: $sightingCount, ')
          ..write('dismissed: $dismissed')
          ..write(')'))
        .toString();
  }
}

class $CardStatementsTable extends CardStatements
    with TableInfo<$CardStatementsTable, CardStatementRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardStatementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
      'card_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES cards (id)'));
  static const VerificationMeta _statementDateMeta =
      const VerificationMeta('statementDate');
  @override
  late final GeneratedColumn<DateTime> statementDate =
      GeneratedColumn<DateTime>('statement_date', aliasedName, false,
          type: DriftSqlType.dateTime, requiredDuringInsert: true);
  static const VerificationMeta _dueDateMeta =
      const VerificationMeta('dueDate');
  @override
  late final GeneratedColumn<DateTime> dueDate = GeneratedColumn<DateTime>(
      'due_date', aliasedName, true,
      type: DriftSqlType.dateTime, requiredDuringInsert: false);
  static const VerificationMeta _totalDueMeta =
      const VerificationMeta('totalDue');
  @override
  late final GeneratedColumn<double> totalDue = GeneratedColumn<double>(
      'total_due', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _minimumDueMeta =
      const VerificationMeta('minimumDue');
  @override
  late final GeneratedColumn<double> minimumDue = GeneratedColumn<double>(
      'minimum_due', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _smsIdMeta = const VerificationMeta('smsId');
  @override
  late final GeneratedColumn<String> smsId = GeneratedColumn<String>(
      'sms_id', aliasedName, true,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'));
  static const VerificationMeta _smsBodyMeta =
      const VerificationMeta('smsBody');
  @override
  late final GeneratedColumn<String> smsBody = GeneratedColumn<String>(
      'sms_body', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        cardId,
        statementDate,
        dueDate,
        totalDue,
        minimumDue,
        smsId,
        smsBody
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'card_statements';
  @override
  VerificationContext validateIntegrity(Insertable<CardStatementRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(_cardIdMeta,
          cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta));
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('statement_date')) {
      context.handle(
          _statementDateMeta,
          statementDate.isAcceptableOrUnknown(
              data['statement_date']!, _statementDateMeta));
    } else if (isInserting) {
      context.missing(_statementDateMeta);
    }
    if (data.containsKey('due_date')) {
      context.handle(_dueDateMeta,
          dueDate.isAcceptableOrUnknown(data['due_date']!, _dueDateMeta));
    }
    if (data.containsKey('total_due')) {
      context.handle(_totalDueMeta,
          totalDue.isAcceptableOrUnknown(data['total_due']!, _totalDueMeta));
    }
    if (data.containsKey('minimum_due')) {
      context.handle(
          _minimumDueMeta,
          minimumDue.isAcceptableOrUnknown(
              data['minimum_due']!, _minimumDueMeta));
    }
    if (data.containsKey('sms_id')) {
      context.handle(
          _smsIdMeta, smsId.isAcceptableOrUnknown(data['sms_id']!, _smsIdMeta));
    }
    if (data.containsKey('sms_body')) {
      context.handle(_smsBodyMeta,
          smsBody.isAcceptableOrUnknown(data['sms_body']!, _smsBodyMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
        {cardId, dueDate},
      ];
  @override
  CardStatementRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardStatementRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cardId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}card_id'])!,
      statementDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}statement_date'])!,
      dueDate: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}due_date']),
      totalDue: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}total_due']),
      minimumDue: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}minimum_due']),
      smsId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sms_id']),
      smsBody: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}sms_body']),
    );
  }

  @override
  $CardStatementsTable createAlias(String alias) {
    return $CardStatementsTable(attachedDatabase, alias);
  }
}

class CardStatementRow extends DataClass
    implements Insertable<CardStatementRow> {
  final int id;
  final int cardId;
  final DateTime statementDate;
  final DateTime? dueDate;
  final double? totalDue;
  final double? minimumDue;
  final String? smsId;
  final String? smsBody;
  const CardStatementRow(
      {required this.id,
      required this.cardId,
      required this.statementDate,
      this.dueDate,
      this.totalDue,
      this.minimumDue,
      this.smsId,
      this.smsBody});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    map['statement_date'] = Variable<DateTime>(statementDate);
    if (!nullToAbsent || dueDate != null) {
      map['due_date'] = Variable<DateTime>(dueDate);
    }
    if (!nullToAbsent || totalDue != null) {
      map['total_due'] = Variable<double>(totalDue);
    }
    if (!nullToAbsent || minimumDue != null) {
      map['minimum_due'] = Variable<double>(minimumDue);
    }
    if (!nullToAbsent || smsId != null) {
      map['sms_id'] = Variable<String>(smsId);
    }
    if (!nullToAbsent || smsBody != null) {
      map['sms_body'] = Variable<String>(smsBody);
    }
    return map;
  }

  CardStatementsCompanion toCompanion(bool nullToAbsent) {
    return CardStatementsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      statementDate: Value(statementDate),
      dueDate: dueDate == null && nullToAbsent
          ? const Value.absent()
          : Value(dueDate),
      totalDue: totalDue == null && nullToAbsent
          ? const Value.absent()
          : Value(totalDue),
      minimumDue: minimumDue == null && nullToAbsent
          ? const Value.absent()
          : Value(minimumDue),
      smsId:
          smsId == null && nullToAbsent ? const Value.absent() : Value(smsId),
      smsBody: smsBody == null && nullToAbsent
          ? const Value.absent()
          : Value(smsBody),
    );
  }

  factory CardStatementRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardStatementRow(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      statementDate: serializer.fromJson<DateTime>(json['statementDate']),
      dueDate: serializer.fromJson<DateTime?>(json['dueDate']),
      totalDue: serializer.fromJson<double?>(json['totalDue']),
      minimumDue: serializer.fromJson<double?>(json['minimumDue']),
      smsId: serializer.fromJson<String?>(json['smsId']),
      smsBody: serializer.fromJson<String?>(json['smsBody']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'statementDate': serializer.toJson<DateTime>(statementDate),
      'dueDate': serializer.toJson<DateTime?>(dueDate),
      'totalDue': serializer.toJson<double?>(totalDue),
      'minimumDue': serializer.toJson<double?>(minimumDue),
      'smsId': serializer.toJson<String?>(smsId),
      'smsBody': serializer.toJson<String?>(smsBody),
    };
  }

  CardStatementRow copyWith(
          {int? id,
          int? cardId,
          DateTime? statementDate,
          Value<DateTime?> dueDate = const Value.absent(),
          Value<double?> totalDue = const Value.absent(),
          Value<double?> minimumDue = const Value.absent(),
          Value<String?> smsId = const Value.absent(),
          Value<String?> smsBody = const Value.absent()}) =>
      CardStatementRow(
        id: id ?? this.id,
        cardId: cardId ?? this.cardId,
        statementDate: statementDate ?? this.statementDate,
        dueDate: dueDate.present ? dueDate.value : this.dueDate,
        totalDue: totalDue.present ? totalDue.value : this.totalDue,
        minimumDue: minimumDue.present ? minimumDue.value : this.minimumDue,
        smsId: smsId.present ? smsId.value : this.smsId,
        smsBody: smsBody.present ? smsBody.value : this.smsBody,
      );
  CardStatementRow copyWithCompanion(CardStatementsCompanion data) {
    return CardStatementRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      statementDate: data.statementDate.present
          ? data.statementDate.value
          : this.statementDate,
      dueDate: data.dueDate.present ? data.dueDate.value : this.dueDate,
      totalDue: data.totalDue.present ? data.totalDue.value : this.totalDue,
      minimumDue:
          data.minimumDue.present ? data.minimumDue.value : this.minimumDue,
      smsId: data.smsId.present ? data.smsId.value : this.smsId,
      smsBody: data.smsBody.present ? data.smsBody.value : this.smsBody,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardStatementRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('statementDate: $statementDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('totalDue: $totalDue, ')
          ..write('minimumDue: $minimumDue, ')
          ..write('smsId: $smsId, ')
          ..write('smsBody: $smsBody')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, cardId, statementDate, dueDate, totalDue, minimumDue, smsId, smsBody);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardStatementRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.statementDate == this.statementDate &&
          other.dueDate == this.dueDate &&
          other.totalDue == this.totalDue &&
          other.minimumDue == this.minimumDue &&
          other.smsId == this.smsId &&
          other.smsBody == this.smsBody);
}

class CardStatementsCompanion extends UpdateCompanion<CardStatementRow> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<DateTime> statementDate;
  final Value<DateTime?> dueDate;
  final Value<double?> totalDue;
  final Value<double?> minimumDue;
  final Value<String?> smsId;
  final Value<String?> smsBody;
  const CardStatementsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.statementDate = const Value.absent(),
    this.dueDate = const Value.absent(),
    this.totalDue = const Value.absent(),
    this.minimumDue = const Value.absent(),
    this.smsId = const Value.absent(),
    this.smsBody = const Value.absent(),
  });
  CardStatementsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    required DateTime statementDate,
    this.dueDate = const Value.absent(),
    this.totalDue = const Value.absent(),
    this.minimumDue = const Value.absent(),
    this.smsId = const Value.absent(),
    this.smsBody = const Value.absent(),
  })  : cardId = Value(cardId),
        statementDate = Value(statementDate);
  static Insertable<CardStatementRow> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<DateTime>? statementDate,
    Expression<DateTime>? dueDate,
    Expression<double>? totalDue,
    Expression<double>? minimumDue,
    Expression<String>? smsId,
    Expression<String>? smsBody,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (statementDate != null) 'statement_date': statementDate,
      if (dueDate != null) 'due_date': dueDate,
      if (totalDue != null) 'total_due': totalDue,
      if (minimumDue != null) 'minimum_due': minimumDue,
      if (smsId != null) 'sms_id': smsId,
      if (smsBody != null) 'sms_body': smsBody,
    });
  }

  CardStatementsCompanion copyWith(
      {Value<int>? id,
      Value<int>? cardId,
      Value<DateTime>? statementDate,
      Value<DateTime?>? dueDate,
      Value<double?>? totalDue,
      Value<double?>? minimumDue,
      Value<String?>? smsId,
      Value<String?>? smsBody}) {
    return CardStatementsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      statementDate: statementDate ?? this.statementDate,
      dueDate: dueDate ?? this.dueDate,
      totalDue: totalDue ?? this.totalDue,
      minimumDue: minimumDue ?? this.minimumDue,
      smsId: smsId ?? this.smsId,
      smsBody: smsBody ?? this.smsBody,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<int>(cardId.value);
    }
    if (statementDate.present) {
      map['statement_date'] = Variable<DateTime>(statementDate.value);
    }
    if (dueDate.present) {
      map['due_date'] = Variable<DateTime>(dueDate.value);
    }
    if (totalDue.present) {
      map['total_due'] = Variable<double>(totalDue.value);
    }
    if (minimumDue.present) {
      map['minimum_due'] = Variable<double>(minimumDue.value);
    }
    if (smsId.present) {
      map['sms_id'] = Variable<String>(smsId.value);
    }
    if (smsBody.present) {
      map['sms_body'] = Variable<String>(smsBody.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardStatementsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('statementDate: $statementDate, ')
          ..write('dueDate: $dueDate, ')
          ..write('totalDue: $totalDue, ')
          ..write('minimumDue: $minimumDue, ')
          ..write('smsId: $smsId, ')
          ..write('smsBody: $smsBody')
          ..write(')'))
        .toString();
  }
}

class $PayeesTable extends Payees with TableInfo<$PayeesTable, PayeeRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayeesTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<PersonType?, String> type =
      GeneratedColumn<String>('type', aliasedName, true,
              type: DriftSqlType.string, requiredDuringInsert: false)
          .withConverter<PersonType?>($PayeesTable.$convertertypen);
  static const VerificationMeta _pinnedMeta = const VerificationMeta('pinned');
  @override
  late final GeneratedColumn<bool> pinned = GeneratedColumn<bool>(
      'pinned', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("pinned" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, name, type, pinned, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payees';
  @override
  VerificationContext validateIntegrity(Insertable<PayeeRow> instance,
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
    if (data.containsKey('pinned')) {
      context.handle(_pinnedMeta,
          pinned.isAcceptableOrUnknown(data['pinned']!, _pinnedMeta));
    }
    if (data.containsKey('created_at')) {
      context.handle(_createdAtMeta,
          createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta));
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  PayeeRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayeeRow(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      type: $PayeesTable.$convertertypen.fromSql(attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}type'])),
      pinned: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}pinned'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $PayeesTable createAlias(String alias) {
    return $PayeesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<PersonType, String, String> $convertertype =
      const EnumNameConverter<PersonType>(PersonType.values);
  static JsonTypeConverter2<PersonType?, String?, String?> $convertertypen =
      JsonTypeConverter2.asNullable($convertertype);
}

class PayeeRow extends DataClass implements Insertable<PayeeRow> {
  /// A UUID, so that the row can sync between phones later.
  final String id;
  final String name;

  /// The type the user chose; null lets the app classify the person.
  final PersonType? type;
  final bool pinned;
  final DateTime createdAt;
  const PayeeRow(
      {required this.id,
      required this.name,
      this.type,
      required this.pinned,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || type != null) {
      map['type'] = Variable<String>($PayeesTable.$convertertypen.toSql(type));
    }
    map['pinned'] = Variable<bool>(pinned);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  PayeesCompanion toCompanion(bool nullToAbsent) {
    return PayeesCompanion(
      id: Value(id),
      name: Value(name),
      type: type == null && nullToAbsent ? const Value.absent() : Value(type),
      pinned: Value(pinned),
      createdAt: Value(createdAt),
    );
  }

  factory PayeeRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayeeRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      type: $PayeesTable.$convertertypen
          .fromJson(serializer.fromJson<String?>(json['type'])),
      pinned: serializer.fromJson<bool>(json['pinned']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'type':
          serializer.toJson<String?>($PayeesTable.$convertertypen.toJson(type)),
      'pinned': serializer.toJson<bool>(pinned),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  PayeeRow copyWith(
          {String? id,
          String? name,
          Value<PersonType?> type = const Value.absent(),
          bool? pinned,
          DateTime? createdAt}) =>
      PayeeRow(
        id: id ?? this.id,
        name: name ?? this.name,
        type: type.present ? type.value : this.type,
        pinned: pinned ?? this.pinned,
        createdAt: createdAt ?? this.createdAt,
      );
  PayeeRow copyWithCompanion(PayeesCompanion data) {
    return PayeeRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      type: data.type.present ? data.type.value : this.type,
      pinned: data.pinned.present ? data.pinned.value : this.pinned,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayeeRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('pinned: $pinned, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, type, pinned, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayeeRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.type == this.type &&
          other.pinned == this.pinned &&
          other.createdAt == this.createdAt);
}

class PayeesCompanion extends UpdateCompanion<PayeeRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<PersonType?> type;
  final Value<bool> pinned;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const PayeesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.type = const Value.absent(),
    this.pinned = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayeesCompanion.insert({
    required String id,
    required String name,
    this.type = const Value.absent(),
    this.pinned = const Value.absent(),
    required DateTime createdAt,
    this.rowid = const Value.absent(),
  })  : id = Value(id),
        name = Value(name),
        createdAt = Value(createdAt);
  static Insertable<PayeeRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? type,
    Expression<bool>? pinned,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (type != null) 'type': type,
      if (pinned != null) 'pinned': pinned,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayeesCompanion copyWith(
      {Value<String>? id,
      Value<String>? name,
      Value<PersonType?>? type,
      Value<bool>? pinned,
      Value<DateTime>? createdAt,
      Value<int>? rowid}) {
    return PayeesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      type: type ?? this.type,
      pinned: pinned ?? this.pinned,
      createdAt: createdAt ?? this.createdAt,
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
    if (type.present) {
      map['type'] =
          Variable<String>($PayeesTable.$convertertypen.toSql(type.value));
    }
    if (pinned.present) {
      map['pinned'] = Variable<bool>(pinned.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayeesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('type: $type, ')
          ..write('pinned: $pinned, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $PayeeAliasesTable extends PayeeAliases
    with TableInfo<$PayeeAliasesTable, PayeeAliasRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PayeeAliasesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _aliasMeta = const VerificationMeta('alias');
  @override
  late final GeneratedColumn<String> alias = GeneratedColumn<String>(
      'alias', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _payeeIdMeta =
      const VerificationMeta('payeeId');
  @override
  late final GeneratedColumn<String> payeeId = GeneratedColumn<String>(
      'payee_id', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES payees (id)'));
  @override
  List<GeneratedColumn> get $columns => [alias, payeeId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'payee_aliases';
  @override
  VerificationContext validateIntegrity(Insertable<PayeeAliasRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('alias')) {
      context.handle(
          _aliasMeta, alias.isAcceptableOrUnknown(data['alias']!, _aliasMeta));
    } else if (isInserting) {
      context.missing(_aliasMeta);
    }
    if (data.containsKey('payee_id')) {
      context.handle(_payeeIdMeta,
          payeeId.isAcceptableOrUnknown(data['payee_id']!, _payeeIdMeta));
    } else if (isInserting) {
      context.missing(_payeeIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {alias};
  @override
  PayeeAliasRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PayeeAliasRow(
      alias: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}alias'])!,
      payeeId: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}payee_id'])!,
    );
  }

  @override
  $PayeeAliasesTable createAlias(String alias) {
    return $PayeeAliasesTable(attachedDatabase, alias);
  }
}

class PayeeAliasRow extends DataClass implements Insertable<PayeeAliasRow> {
  final String alias;
  final String payeeId;
  const PayeeAliasRow({required this.alias, required this.payeeId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['alias'] = Variable<String>(alias);
    map['payee_id'] = Variable<String>(payeeId);
    return map;
  }

  PayeeAliasesCompanion toCompanion(bool nullToAbsent) {
    return PayeeAliasesCompanion(
      alias: Value(alias),
      payeeId: Value(payeeId),
    );
  }

  factory PayeeAliasRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PayeeAliasRow(
      alias: serializer.fromJson<String>(json['alias']),
      payeeId: serializer.fromJson<String>(json['payeeId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'alias': serializer.toJson<String>(alias),
      'payeeId': serializer.toJson<String>(payeeId),
    };
  }

  PayeeAliasRow copyWith({String? alias, String? payeeId}) => PayeeAliasRow(
        alias: alias ?? this.alias,
        payeeId: payeeId ?? this.payeeId,
      );
  PayeeAliasRow copyWithCompanion(PayeeAliasesCompanion data) {
    return PayeeAliasRow(
      alias: data.alias.present ? data.alias.value : this.alias,
      payeeId: data.payeeId.present ? data.payeeId.value : this.payeeId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PayeeAliasRow(')
          ..write('alias: $alias, ')
          ..write('payeeId: $payeeId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(alias, payeeId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PayeeAliasRow &&
          other.alias == this.alias &&
          other.payeeId == this.payeeId);
}

class PayeeAliasesCompanion extends UpdateCompanion<PayeeAliasRow> {
  final Value<String> alias;
  final Value<String> payeeId;
  final Value<int> rowid;
  const PayeeAliasesCompanion({
    this.alias = const Value.absent(),
    this.payeeId = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  PayeeAliasesCompanion.insert({
    required String alias,
    required String payeeId,
    this.rowid = const Value.absent(),
  })  : alias = Value(alias),
        payeeId = Value(payeeId);
  static Insertable<PayeeAliasRow> custom({
    Expression<String>? alias,
    Expression<String>? payeeId,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (alias != null) 'alias': alias,
      if (payeeId != null) 'payee_id': payeeId,
      if (rowid != null) 'rowid': rowid,
    });
  }

  PayeeAliasesCompanion copyWith(
      {Value<String>? alias, Value<String>? payeeId, Value<int>? rowid}) {
    return PayeeAliasesCompanion(
      alias: alias ?? this.alias,
      payeeId: payeeId ?? this.payeeId,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (alias.present) {
      map['alias'] = Variable<String>(alias.value);
    }
    if (payeeId.present) {
      map['payee_id'] = Variable<String>(payeeId.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PayeeAliasesCompanion(')
          ..write('alias: $alias, ')
          ..write('payeeId: $payeeId, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MergeDismissalsTable extends MergeDismissals
    with TableInfo<$MergeDismissalsTable, MergeDismissalRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MergeDismissalsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _pairKeyMeta =
      const VerificationMeta('pairKey');
  @override
  late final GeneratedColumn<String> pairKey = GeneratedColumn<String>(
      'pair_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [pairKey];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'merge_dismissals';
  @override
  VerificationContext validateIntegrity(Insertable<MergeDismissalRow> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('pair_key')) {
      context.handle(_pairKeyMeta,
          pairKey.isAcceptableOrUnknown(data['pair_key']!, _pairKeyMeta));
    } else if (isInserting) {
      context.missing(_pairKeyMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {pairKey};
  @override
  MergeDismissalRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MergeDismissalRow(
      pairKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}pair_key'])!,
    );
  }

  @override
  $MergeDismissalsTable createAlias(String alias) {
    return $MergeDismissalsTable(attachedDatabase, alias);
  }
}

class MergeDismissalRow extends DataClass
    implements Insertable<MergeDismissalRow> {
  final String pairKey;
  const MergeDismissalRow({required this.pairKey});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['pair_key'] = Variable<String>(pairKey);
    return map;
  }

  MergeDismissalsCompanion toCompanion(bool nullToAbsent) {
    return MergeDismissalsCompanion(
      pairKey: Value(pairKey),
    );
  }

  factory MergeDismissalRow.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MergeDismissalRow(
      pairKey: serializer.fromJson<String>(json['pairKey']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'pairKey': serializer.toJson<String>(pairKey),
    };
  }

  MergeDismissalRow copyWith({String? pairKey}) => MergeDismissalRow(
        pairKey: pairKey ?? this.pairKey,
      );
  MergeDismissalRow copyWithCompanion(MergeDismissalsCompanion data) {
    return MergeDismissalRow(
      pairKey: data.pairKey.present ? data.pairKey.value : this.pairKey,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MergeDismissalRow(')
          ..write('pairKey: $pairKey')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => pairKey.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MergeDismissalRow && other.pairKey == this.pairKey);
}

class MergeDismissalsCompanion extends UpdateCompanion<MergeDismissalRow> {
  final Value<String> pairKey;
  final Value<int> rowid;
  const MergeDismissalsCompanion({
    this.pairKey = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MergeDismissalsCompanion.insert({
    required String pairKey,
    this.rowid = const Value.absent(),
  }) : pairKey = Value(pairKey);
  static Insertable<MergeDismissalRow> custom({
    Expression<String>? pairKey,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (pairKey != null) 'pair_key': pairKey,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MergeDismissalsCompanion copyWith(
      {Value<String>? pairKey, Value<int>? rowid}) {
    return MergeDismissalsCompanion(
      pairKey: pairKey ?? this.pairKey,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (pairKey.present) {
      map['pair_key'] = Variable<String>(pairKey.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MergeDismissalsCompanion(')
          ..write('pairKey: $pairKey, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  late final $DetectedCardsTable detectedCards = $DetectedCardsTable(this);
  late final $CardStatementsTable cardStatements = $CardStatementsTable(this);
  late final $PayeesTable payees = $PayeesTable(this);
  late final $PayeeAliasesTable payeeAliases = $PayeeAliasesTable(this);
  late final $MergeDismissalsTable mergeDismissals =
      $MergeDismissalsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        cards,
        transactions,
        detectedCards,
        cardStatements,
        payees,
        payeeAliases,
        mergeDismissals
      ];
}

typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  required String issuer,
  required CardType type,
  required CardStatus status,
  required String last4,
  Value<String?> accountLast4,
  Value<double?> creditLimit,
  Value<String?> nickname,
  Value<DateTime?> closedOn,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  Value<String> issuer,
  Value<CardType> type,
  Value<CardStatus> status,
  Value<String> last4,
  Value<String?> accountLast4,
  Value<double?> creditLimit,
  Value<String?> nickname,
  Value<DateTime?> closedOn,
});

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, CardRow> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TransactionsTable, List<TransactionRow>>
      _transactionsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.transactions,
              aliasName: 'cards__id__transactions__card_id');

  $$TransactionsTableProcessedTableManager get transactionsRefs {
    final manager = $$TransactionsTableTableManager($_db, $_db.transactions)
        .filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_transactionsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$CardStatementsTable, List<CardStatementRow>>
      _cardStatementsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.cardStatements,
              aliasName: 'cards__id__card_statements__card_id');

  $$CardStatementsTableProcessedTableManager get cardStatementsRefs {
    final manager = $$CardStatementsTableTableManager($_db, $_db.cardStatements)
        .filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardStatementsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$CardsTableFilterComposer extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get issuer => $composableBuilder(
      column: $table.issuer, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<CardType, CardType, String> get type =>
      $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<CardStatus, CardStatus, String> get status =>
      $composableBuilder(
          column: $table.status,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get last4 => $composableBuilder(
      column: $table.last4, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get nickname => $composableBuilder(
      column: $table.nickname, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get closedOn => $composableBuilder(
      column: $table.closedOn, builder: (column) => ColumnFilters(column));

  Expression<bool> transactionsRefs(
      Expression<bool> Function($$TransactionsTableFilterComposer f) f) {
    final $$TransactionsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.cardId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableFilterComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> cardStatementsRefs(
      Expression<bool> Function($$CardStatementsTableFilterComposer f) f) {
    final $$CardStatementsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.cardStatements,
        getReferencedColumn: (t) => t.cardId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardStatementsTableFilterComposer(
              $db: $db,
              $table: $db.cardStatements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CardsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get issuer => $composableBuilder(
      column: $table.issuer, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get last4 => $composableBuilder(
      column: $table.last4, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get nickname => $composableBuilder(
      column: $table.nickname, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get closedOn => $composableBuilder(
      column: $table.closedOn, builder: (column) => ColumnOrderings(column));
}

class $$CardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardsTable> {
  $$CardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get issuer =>
      $composableBuilder(column: $table.issuer, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardStatus, String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<String> get last4 =>
      $composableBuilder(column: $table.last4, builder: (column) => column);

  GeneratedColumn<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4, builder: (column) => column);

  GeneratedColumn<double> get creditLimit => $composableBuilder(
      column: $table.creditLimit, builder: (column) => column);

  GeneratedColumn<String> get nickname =>
      $composableBuilder(column: $table.nickname, builder: (column) => column);

  GeneratedColumn<DateTime> get closedOn =>
      $composableBuilder(column: $table.closedOn, builder: (column) => column);

  Expression<T> transactionsRefs<T extends Object>(
      Expression<T> Function($$TransactionsTableAnnotationComposer a) f) {
    final $$TransactionsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.transactions,
        getReferencedColumn: (t) => t.cardId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$TransactionsTableAnnotationComposer(
              $db: $db,
              $table: $db.transactions,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> cardStatementsRefs<T extends Object>(
      Expression<T> Function($$CardStatementsTableAnnotationComposer a) f) {
    final $$CardStatementsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.cardStatements,
        getReferencedColumn: (t) => t.cardId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardStatementsTableAnnotationComposer(
              $db: $db,
              $table: $db.cardStatements,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$CardsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CardsTable,
    CardRow,
    $$CardsTableFilterComposer,
    $$CardsTableOrderingComposer,
    $$CardsTableAnnotationComposer,
    $$CardsTableCreateCompanionBuilder,
    $$CardsTableUpdateCompanionBuilder,
    (CardRow, $$CardsTableReferences),
    CardRow,
    PrefetchHooks Function({bool transactionsRefs, bool cardStatementsRefs})> {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> issuer = const Value.absent(),
            Value<CardType> type = const Value.absent(),
            Value<CardStatus> status = const Value.absent(),
            Value<String> last4 = const Value.absent(),
            Value<String?> accountLast4 = const Value.absent(),
            Value<double?> creditLimit = const Value.absent(),
            Value<String?> nickname = const Value.absent(),
            Value<DateTime?> closedOn = const Value.absent(),
          }) =>
              CardsCompanion(
            id: id,
            issuer: issuer,
            type: type,
            status: status,
            last4: last4,
            accountLast4: accountLast4,
            creditLimit: creditLimit,
            nickname: nickname,
            closedOn: closedOn,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String issuer,
            required CardType type,
            required CardStatus status,
            required String last4,
            Value<String?> accountLast4 = const Value.absent(),
            Value<double?> creditLimit = const Value.absent(),
            Value<String?> nickname = const Value.absent(),
            Value<DateTime?> closedOn = const Value.absent(),
          }) =>
              CardsCompanion.insert(
            id: id,
            issuer: issuer,
            type: type,
            status: status,
            last4: last4,
            accountLast4: accountLast4,
            creditLimit: creditLimit,
            nickname: nickname,
            closedOn: closedOn,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CardsTable, CardRow>(table),
                    $$CardsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {transactionsRefs = false, cardStatementsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (transactionsRefs) db.transactions,
                if (cardStatementsRefs) db.cardStatements
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (transactionsRefs)
                    await $_getPrefetchedDataByColumns<CardRow, $CardsTable,
                            TransactionRow, $TransactionsTable>(
                        currentTable: table,
                        referencedTable:
                            $$CardsTableReferences._transactionsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CardsTableReferences(db, table, p0)
                                .transactionsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'card_id',
                        typedResults: items),
                  if (cardStatementsRefs)
                    await $_getPrefetchedDataByColumns<CardRow, $CardsTable,
                            CardStatementRow, $CardStatementsTable>(
                        currentTable: table,
                        referencedTable:
                            $$CardsTableReferences._cardStatementsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$CardsTableReferences(db, table, p0)
                                .cardStatementsRefs,
                        currentColumn: 'id',
                        referencedColumn: 'card_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$CardsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CardsTable,
    CardRow,
    $$CardsTableFilterComposer,
    $$CardsTableOrderingComposer,
    $$CardsTableAnnotationComposer,
    $$CardsTableCreateCompanionBuilder,
    $$CardsTableUpdateCompanionBuilder,
    (CardRow, $$CardsTableReferences),
    CardRow,
    PrefetchHooks Function({bool transactionsRefs, bool cardStatementsRefs})>;
typedef $$TransactionsTableCreateCompanionBuilder = TransactionsCompanion
    Function({
  Value<int> id,
  required double amount,
  required DateTime date,
  required String party,
  Value<bool> isInflow,
  Value<TransactionKind> kind,
  Value<String?> note,
  Value<String?> smsId,
  Value<String?> smsBody,
  required List<String> tags,
  required List<String> groups,
  Value<int?> cardId,
  Value<double?> cardAvailableLimit,
  Value<String?> bank,
  Value<String?> accountLast4,
  Value<String?> cardLast4,
  Value<double?> balanceAfter,
  Value<String?> sender,
});
typedef $$TransactionsTableUpdateCompanionBuilder = TransactionsCompanion
    Function({
  Value<int> id,
  Value<double> amount,
  Value<DateTime> date,
  Value<String> party,
  Value<bool> isInflow,
  Value<TransactionKind> kind,
  Value<String?> note,
  Value<String?> smsId,
  Value<String?> smsBody,
  Value<List<String>> tags,
  Value<List<String>> groups,
  Value<int?> cardId,
  Value<double?> cardAvailableLimit,
  Value<String?> bank,
  Value<String?> accountLast4,
  Value<String?> cardLast4,
  Value<double?> balanceAfter,
  Value<String?> sender,
});

final class $$TransactionsTableReferences
    extends BaseReferences<_$AppDatabase, $TransactionsTable, TransactionRow> {
  $$TransactionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('transactions__card_id__cards__id');

  $$CardsTableProcessedTableManager? get cardId {
    final $_column = $_itemColumn<int>('card_id');
    if ($_column == null) return null;
    final manager = $$CardsTableTableManager($_db, $_db.cards)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$TransactionsTableFilterComposer
    extends Composer<_$AppDatabase, $TransactionsTable> {
  $$TransactionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get party => $composableBuilder(
      column: $table.party, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get isInflow => $composableBuilder(
      column: $table.isInflow, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<TransactionKind, TransactionKind, String>
      get kind => $composableBuilder(
          column: $table.kind,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get smsId => $composableBuilder(
      column: $table.smsId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get smsBody => $composableBuilder(
      column: $table.smsBody, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String> get tags =>
      $composableBuilder(
          column: $table.tags,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnWithTypeConverterFilters<List<String>, List<String>, String>
      get groups => $composableBuilder(
          column: $table.groups,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<double> get cardAvailableLimit => $composableBuilder(
      column: $table.cardAvailableLimit,
      builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get bank => $composableBuilder(
      column: $table.bank, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get cardLast4 => $composableBuilder(
      column: $table.cardLast4, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get balanceAfter => $composableBuilder(
      column: $table.balanceAfter, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sender => $composableBuilder(
      column: $table.sender, builder: (column) => ColumnFilters(column));

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cardId,
        referencedTable: $db.cards,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardsTableFilterComposer(
              $db: $db,
              $table: $db.cards,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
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
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get date => $composableBuilder(
      column: $table.date, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get party => $composableBuilder(
      column: $table.party, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get isInflow => $composableBuilder(
      column: $table.isInflow, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get note => $composableBuilder(
      column: $table.note, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get smsId => $composableBuilder(
      column: $table.smsId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get smsBody => $composableBuilder(
      column: $table.smsBody, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get tags => $composableBuilder(
      column: $table.tags, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get groups => $composableBuilder(
      column: $table.groups, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get cardAvailableLimit => $composableBuilder(
      column: $table.cardAvailableLimit,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get bank => $composableBuilder(
      column: $table.bank, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get cardLast4 => $composableBuilder(
      column: $table.cardLast4, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get balanceAfter => $composableBuilder(
      column: $table.balanceAfter,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sender => $composableBuilder(
      column: $table.sender, builder: (column) => ColumnOrderings(column));

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cardId,
        referencedTable: $db.cards,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardsTableOrderingComposer(
              $db: $db,
              $table: $db.cards,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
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
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<String> get party =>
      $composableBuilder(column: $table.party, builder: (column) => column);

  GeneratedColumn<bool> get isInflow =>
      $composableBuilder(column: $table.isInflow, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TransactionKind, String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get note =>
      $composableBuilder(column: $table.note, builder: (column) => column);

  GeneratedColumn<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => column);

  GeneratedColumn<String> get smsBody =>
      $composableBuilder(column: $table.smsBody, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get tags =>
      $composableBuilder(column: $table.tags, builder: (column) => column);

  GeneratedColumnWithTypeConverter<List<String>, String> get groups =>
      $composableBuilder(column: $table.groups, builder: (column) => column);

  GeneratedColumn<double> get cardAvailableLimit => $composableBuilder(
      column: $table.cardAvailableLimit, builder: (column) => column);

  GeneratedColumn<String> get bank =>
      $composableBuilder(column: $table.bank, builder: (column) => column);

  GeneratedColumn<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4, builder: (column) => column);

  GeneratedColumn<String> get cardLast4 =>
      $composableBuilder(column: $table.cardLast4, builder: (column) => column);

  GeneratedColumn<double> get balanceAfter => $composableBuilder(
      column: $table.balanceAfter, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cardId,
        referencedTable: $db.cards,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardsTableAnnotationComposer(
              $db: $db,
              $table: $db.cards,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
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
    (TransactionRow, $$TransactionsTableReferences),
    TransactionRow,
    PrefetchHooks Function({bool cardId})> {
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
            Value<int> id = const Value.absent(),
            Value<double> amount = const Value.absent(),
            Value<DateTime> date = const Value.absent(),
            Value<String> party = const Value.absent(),
            Value<bool> isInflow = const Value.absent(),
            Value<TransactionKind> kind = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> smsId = const Value.absent(),
            Value<String?> smsBody = const Value.absent(),
            Value<List<String>> tags = const Value.absent(),
            Value<List<String>> groups = const Value.absent(),
            Value<int?> cardId = const Value.absent(),
            Value<double?> cardAvailableLimit = const Value.absent(),
            Value<String?> bank = const Value.absent(),
            Value<String?> accountLast4 = const Value.absent(),
            Value<String?> cardLast4 = const Value.absent(),
            Value<double?> balanceAfter = const Value.absent(),
            Value<String?> sender = const Value.absent(),
          }) =>
              TransactionsCompanion(
            id: id,
            amount: amount,
            date: date,
            party: party,
            isInflow: isInflow,
            kind: kind,
            note: note,
            smsId: smsId,
            smsBody: smsBody,
            tags: tags,
            groups: groups,
            cardId: cardId,
            cardAvailableLimit: cardAvailableLimit,
            bank: bank,
            accountLast4: accountLast4,
            cardLast4: cardLast4,
            balanceAfter: balanceAfter,
            sender: sender,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required double amount,
            required DateTime date,
            required String party,
            Value<bool> isInflow = const Value.absent(),
            Value<TransactionKind> kind = const Value.absent(),
            Value<String?> note = const Value.absent(),
            Value<String?> smsId = const Value.absent(),
            Value<String?> smsBody = const Value.absent(),
            required List<String> tags,
            required List<String> groups,
            Value<int?> cardId = const Value.absent(),
            Value<double?> cardAvailableLimit = const Value.absent(),
            Value<String?> bank = const Value.absent(),
            Value<String?> accountLast4 = const Value.absent(),
            Value<String?> cardLast4 = const Value.absent(),
            Value<double?> balanceAfter = const Value.absent(),
            Value<String?> sender = const Value.absent(),
          }) =>
              TransactionsCompanion.insert(
            id: id,
            amount: amount,
            date: date,
            party: party,
            isInflow: isInflow,
            kind: kind,
            note: note,
            smsId: smsId,
            smsBody: smsBody,
            tags: tags,
            groups: groups,
            cardId: cardId,
            cardAvailableLimit: cardAvailableLimit,
            bank: bank,
            accountLast4: accountLast4,
            cardLast4: cardLast4,
            balanceAfter: balanceAfter,
            sender: sender,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$TransactionsTable, TransactionRow>(table),
                    $$TransactionsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (cardId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.cardId,
                    referencedTable:
                        $$TransactionsTableReferences._cardIdTable(db),
                    referencedColumn:
                        $$TransactionsTableReferences._cardIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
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
    (TransactionRow, $$TransactionsTableReferences),
    TransactionRow,
    PrefetchHooks Function({bool cardId})>;
typedef $$DetectedCardsTableCreateCompanionBuilder = DetectedCardsCompanion
    Function({
  Value<int> id,
  required String issuerGuess,
  required String sender,
  Value<SightingType> type,
  Value<String?> last4,
  Value<String?> accountLast4,
  required DateTime firstSeen,
  required DateTime lastSeen,
  Value<int> sightingCount,
  Value<bool> dismissed,
});
typedef $$DetectedCardsTableUpdateCompanionBuilder = DetectedCardsCompanion
    Function({
  Value<int> id,
  Value<String> issuerGuess,
  Value<String> sender,
  Value<SightingType> type,
  Value<String?> last4,
  Value<String?> accountLast4,
  Value<DateTime> firstSeen,
  Value<DateTime> lastSeen,
  Value<int> sightingCount,
  Value<bool> dismissed,
});

class $$DetectedCardsTableFilterComposer
    extends Composer<_$AppDatabase, $DetectedCardsTable> {
  $$DetectedCardsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get issuerGuess => $composableBuilder(
      column: $table.issuerGuess, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get sender => $composableBuilder(
      column: $table.sender, builder: (column) => ColumnFilters(column));

  ColumnWithTypeConverterFilters<SightingType, SightingType, String> get type =>
      $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<String> get last4 => $composableBuilder(
      column: $table.last4, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get firstSeen => $composableBuilder(
      column: $table.firstSeen, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get lastSeen => $composableBuilder(
      column: $table.lastSeen, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get sightingCount => $composableBuilder(
      column: $table.sightingCount, builder: (column) => ColumnFilters(column));

  ColumnFilters<bool> get dismissed => $composableBuilder(
      column: $table.dismissed, builder: (column) => ColumnFilters(column));
}

class $$DetectedCardsTableOrderingComposer
    extends Composer<_$AppDatabase, $DetectedCardsTable> {
  $$DetectedCardsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get issuerGuess => $composableBuilder(
      column: $table.issuerGuess, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get sender => $composableBuilder(
      column: $table.sender, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get last4 => $composableBuilder(
      column: $table.last4, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get firstSeen => $composableBuilder(
      column: $table.firstSeen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get lastSeen => $composableBuilder(
      column: $table.lastSeen, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get sightingCount => $composableBuilder(
      column: $table.sightingCount,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get dismissed => $composableBuilder(
      column: $table.dismissed, builder: (column) => ColumnOrderings(column));
}

class $$DetectedCardsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DetectedCardsTable> {
  $$DetectedCardsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get issuerGuess => $composableBuilder(
      column: $table.issuerGuess, builder: (column) => column);

  GeneratedColumn<String> get sender =>
      $composableBuilder(column: $table.sender, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SightingType, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<String> get last4 =>
      $composableBuilder(column: $table.last4, builder: (column) => column);

  GeneratedColumn<String> get accountLast4 => $composableBuilder(
      column: $table.accountLast4, builder: (column) => column);

  GeneratedColumn<DateTime> get firstSeen =>
      $composableBuilder(column: $table.firstSeen, builder: (column) => column);

  GeneratedColumn<DateTime> get lastSeen =>
      $composableBuilder(column: $table.lastSeen, builder: (column) => column);

  GeneratedColumn<int> get sightingCount => $composableBuilder(
      column: $table.sightingCount, builder: (column) => column);

  GeneratedColumn<bool> get dismissed =>
      $composableBuilder(column: $table.dismissed, builder: (column) => column);
}

class $$DetectedCardsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DetectedCardsTable,
    DetectedCardRow,
    $$DetectedCardsTableFilterComposer,
    $$DetectedCardsTableOrderingComposer,
    $$DetectedCardsTableAnnotationComposer,
    $$DetectedCardsTableCreateCompanionBuilder,
    $$DetectedCardsTableUpdateCompanionBuilder,
    (
      DetectedCardRow,
      BaseReferences<_$AppDatabase, $DetectedCardsTable, DetectedCardRow>
    ),
    DetectedCardRow,
    PrefetchHooks Function()> {
  $$DetectedCardsTableTableManager(_$AppDatabase db, $DetectedCardsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DetectedCardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DetectedCardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DetectedCardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> issuerGuess = const Value.absent(),
            Value<String> sender = const Value.absent(),
            Value<SightingType> type = const Value.absent(),
            Value<String?> last4 = const Value.absent(),
            Value<String?> accountLast4 = const Value.absent(),
            Value<DateTime> firstSeen = const Value.absent(),
            Value<DateTime> lastSeen = const Value.absent(),
            Value<int> sightingCount = const Value.absent(),
            Value<bool> dismissed = const Value.absent(),
          }) =>
              DetectedCardsCompanion(
            id: id,
            issuerGuess: issuerGuess,
            sender: sender,
            type: type,
            last4: last4,
            accountLast4: accountLast4,
            firstSeen: firstSeen,
            lastSeen: lastSeen,
            sightingCount: sightingCount,
            dismissed: dismissed,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String issuerGuess,
            required String sender,
            Value<SightingType> type = const Value.absent(),
            Value<String?> last4 = const Value.absent(),
            Value<String?> accountLast4 = const Value.absent(),
            required DateTime firstSeen,
            required DateTime lastSeen,
            Value<int> sightingCount = const Value.absent(),
            Value<bool> dismissed = const Value.absent(),
          }) =>
              DetectedCardsCompanion.insert(
            id: id,
            issuerGuess: issuerGuess,
            sender: sender,
            type: type,
            last4: last4,
            accountLast4: accountLast4,
            firstSeen: firstSeen,
            lastSeen: lastSeen,
            sightingCount: sightingCount,
            dismissed: dismissed,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$DetectedCardsTable, DetectedCardRow>(table),
                    BaseReferences<_$AppDatabase, $DetectedCardsTable,
                        DetectedCardRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$DetectedCardsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DetectedCardsTable,
    DetectedCardRow,
    $$DetectedCardsTableFilterComposer,
    $$DetectedCardsTableOrderingComposer,
    $$DetectedCardsTableAnnotationComposer,
    $$DetectedCardsTableCreateCompanionBuilder,
    $$DetectedCardsTableUpdateCompanionBuilder,
    (
      DetectedCardRow,
      BaseReferences<_$AppDatabase, $DetectedCardsTable, DetectedCardRow>
    ),
    DetectedCardRow,
    PrefetchHooks Function()>;
typedef $$CardStatementsTableCreateCompanionBuilder = CardStatementsCompanion
    Function({
  Value<int> id,
  required int cardId,
  required DateTime statementDate,
  Value<DateTime?> dueDate,
  Value<double?> totalDue,
  Value<double?> minimumDue,
  Value<String?> smsId,
  Value<String?> smsBody,
});
typedef $$CardStatementsTableUpdateCompanionBuilder = CardStatementsCompanion
    Function({
  Value<int> id,
  Value<int> cardId,
  Value<DateTime> statementDate,
  Value<DateTime?> dueDate,
  Value<double?> totalDue,
  Value<double?> minimumDue,
  Value<String?> smsId,
  Value<String?> smsBody,
});

final class $$CardStatementsTableReferences extends BaseReferences<
    _$AppDatabase, $CardStatementsTable, CardStatementRow> {
  $$CardStatementsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('card_statements__card_id__cards__id');

  $$CardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CardsTableTableManager($_db, $_db.cards)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$CardStatementsTableFilterComposer
    extends Composer<_$AppDatabase, $CardStatementsTable> {
  $$CardStatementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get statementDate => $composableBuilder(
      column: $table.statementDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get totalDue => $composableBuilder(
      column: $table.totalDue, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get minimumDue => $composableBuilder(
      column: $table.minimumDue, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get smsId => $composableBuilder(
      column: $table.smsId, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get smsBody => $composableBuilder(
      column: $table.smsBody, builder: (column) => ColumnFilters(column));

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cardId,
        referencedTable: $db.cards,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardsTableFilterComposer(
              $db: $db,
              $table: $db.cards,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CardStatementsTableOrderingComposer
    extends Composer<_$AppDatabase, $CardStatementsTable> {
  $$CardStatementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get statementDate => $composableBuilder(
      column: $table.statementDate,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get dueDate => $composableBuilder(
      column: $table.dueDate, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get totalDue => $composableBuilder(
      column: $table.totalDue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get minimumDue => $composableBuilder(
      column: $table.minimumDue, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get smsId => $composableBuilder(
      column: $table.smsId, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get smsBody => $composableBuilder(
      column: $table.smsBody, builder: (column) => ColumnOrderings(column));

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cardId,
        referencedTable: $db.cards,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardsTableOrderingComposer(
              $db: $db,
              $table: $db.cards,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CardStatementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CardStatementsTable> {
  $$CardStatementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get statementDate => $composableBuilder(
      column: $table.statementDate, builder: (column) => column);

  GeneratedColumn<DateTime> get dueDate =>
      $composableBuilder(column: $table.dueDate, builder: (column) => column);

  GeneratedColumn<double> get totalDue =>
      $composableBuilder(column: $table.totalDue, builder: (column) => column);

  GeneratedColumn<double> get minimumDue => $composableBuilder(
      column: $table.minimumDue, builder: (column) => column);

  GeneratedColumn<String> get smsId =>
      $composableBuilder(column: $table.smsId, builder: (column) => column);

  GeneratedColumn<String> get smsBody =>
      $composableBuilder(column: $table.smsBody, builder: (column) => column);

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.cardId,
        referencedTable: $db.cards,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$CardsTableAnnotationComposer(
              $db: $db,
              $table: $db.cards,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$CardStatementsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $CardStatementsTable,
    CardStatementRow,
    $$CardStatementsTableFilterComposer,
    $$CardStatementsTableOrderingComposer,
    $$CardStatementsTableAnnotationComposer,
    $$CardStatementsTableCreateCompanionBuilder,
    $$CardStatementsTableUpdateCompanionBuilder,
    (CardStatementRow, $$CardStatementsTableReferences),
    CardStatementRow,
    PrefetchHooks Function({bool cardId})> {
  $$CardStatementsTableTableManager(
      _$AppDatabase db, $CardStatementsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardStatementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardStatementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardStatementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> cardId = const Value.absent(),
            Value<DateTime> statementDate = const Value.absent(),
            Value<DateTime?> dueDate = const Value.absent(),
            Value<double?> totalDue = const Value.absent(),
            Value<double?> minimumDue = const Value.absent(),
            Value<String?> smsId = const Value.absent(),
            Value<String?> smsBody = const Value.absent(),
          }) =>
              CardStatementsCompanion(
            id: id,
            cardId: cardId,
            statementDate: statementDate,
            dueDate: dueDate,
            totalDue: totalDue,
            minimumDue: minimumDue,
            smsId: smsId,
            smsBody: smsBody,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int cardId,
            required DateTime statementDate,
            Value<DateTime?> dueDate = const Value.absent(),
            Value<double?> totalDue = const Value.absent(),
            Value<double?> minimumDue = const Value.absent(),
            Value<String?> smsId = const Value.absent(),
            Value<String?> smsBody = const Value.absent(),
          }) =>
              CardStatementsCompanion.insert(
            id: id,
            cardId: cardId,
            statementDate: statementDate,
            dueDate: dueDate,
            totalDue: totalDue,
            minimumDue: minimumDue,
            smsId: smsId,
            smsBody: smsBody,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$CardStatementsTable, CardStatementRow>(table),
                    $$CardStatementsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (cardId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.cardId,
                    referencedTable:
                        $$CardStatementsTableReferences._cardIdTable(db),
                    referencedColumn:
                        $$CardStatementsTableReferences._cardIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$CardStatementsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $CardStatementsTable,
    CardStatementRow,
    $$CardStatementsTableFilterComposer,
    $$CardStatementsTableOrderingComposer,
    $$CardStatementsTableAnnotationComposer,
    $$CardStatementsTableCreateCompanionBuilder,
    $$CardStatementsTableUpdateCompanionBuilder,
    (CardStatementRow, $$CardStatementsTableReferences),
    CardStatementRow,
    PrefetchHooks Function({bool cardId})>;
typedef $$PayeesTableCreateCompanionBuilder = PayeesCompanion Function({
  required String id,
  required String name,
  Value<PersonType?> type,
  Value<bool> pinned,
  required DateTime createdAt,
  Value<int> rowid,
});
typedef $$PayeesTableUpdateCompanionBuilder = PayeesCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<PersonType?> type,
  Value<bool> pinned,
  Value<DateTime> createdAt,
  Value<int> rowid,
});

final class $$PayeesTableReferences
    extends BaseReferences<_$AppDatabase, $PayeesTable, PayeeRow> {
  $$PayeesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$PayeeAliasesTable, List<PayeeAliasRow>>
      _payeeAliasesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.payeeAliases,
              aliasName: 'payees__id__payee_aliases__payee_id');

  $$PayeeAliasesTableProcessedTableManager get payeeAliasesRefs {
    final manager = $$PayeeAliasesTableTableManager($_db, $_db.payeeAliases)
        .filter((f) => f.payeeId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_payeeAliasesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PayeesTableFilterComposer
    extends Composer<_$AppDatabase, $PayeesTable> {
  $$PayeesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<PersonType?, PersonType, String> get type =>
      $composableBuilder(
          column: $table.type,
          builder: (column) => ColumnWithTypeConverterFilters(column));

  ColumnFilters<bool> get pinned => $composableBuilder(
      column: $table.pinned, builder: (column) => ColumnFilters(column));

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnFilters(column));

  Expression<bool> payeeAliasesRefs(
      Expression<bool> Function($$PayeeAliasesTableFilterComposer f) f) {
    final $$PayeeAliasesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.payeeAliases,
        getReferencedColumn: (t) => t.payeeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PayeeAliasesTableFilterComposer(
              $db: $db,
              $table: $db.payeeAliases,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PayeesTableOrderingComposer
    extends Composer<_$AppDatabase, $PayeesTable> {
  $$PayeesTableOrderingComposer({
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

  ColumnOrderings<String> get type => $composableBuilder(
      column: $table.type, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<bool> get pinned => $composableBuilder(
      column: $table.pinned, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
      column: $table.createdAt, builder: (column) => ColumnOrderings(column));
}

class $$PayeesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PayeesTable> {
  $$PayeesTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<PersonType?, String> get type =>
      $composableBuilder(column: $table.type, builder: (column) => column);

  GeneratedColumn<bool> get pinned =>
      $composableBuilder(column: $table.pinned, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> payeeAliasesRefs<T extends Object>(
      Expression<T> Function($$PayeeAliasesTableAnnotationComposer a) f) {
    final $$PayeeAliasesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.payeeAliases,
        getReferencedColumn: (t) => t.payeeId,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PayeeAliasesTableAnnotationComposer(
              $db: $db,
              $table: $db.payeeAliases,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PayeesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PayeesTable,
    PayeeRow,
    $$PayeesTableFilterComposer,
    $$PayeesTableOrderingComposer,
    $$PayeesTableAnnotationComposer,
    $$PayeesTableCreateCompanionBuilder,
    $$PayeesTableUpdateCompanionBuilder,
    (PayeeRow, $$PayeesTableReferences),
    PayeeRow,
    PrefetchHooks Function({bool payeeAliasesRefs})> {
  $$PayeesTableTableManager(_$AppDatabase db, $PayeesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayeesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayeesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayeesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> id = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<PersonType?> type = const Value.absent(),
            Value<bool> pinned = const Value.absent(),
            Value<DateTime> createdAt = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PayeesCompanion(
            id: id,
            name: name,
            type: type,
            pinned: pinned,
            createdAt: createdAt,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String id,
            required String name,
            Value<PersonType?> type = const Value.absent(),
            Value<bool> pinned = const Value.absent(),
            required DateTime createdAt,
            Value<int> rowid = const Value.absent(),
          }) =>
              PayeesCompanion.insert(
            id: id,
            name: name,
            type: type,
            pinned: pinned,
            createdAt: createdAt,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PayeesTable, PayeeRow>(table),
                    $$PayeesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({payeeAliasesRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (payeeAliasesRefs) db.payeeAliases],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (payeeAliasesRefs)
                    await $_getPrefetchedDataByColumns<PayeeRow, $PayeesTable,
                            PayeeAliasRow, $PayeeAliasesTable>(
                        currentTable: table,
                        referencedTable:
                            $$PayeesTableReferences._payeeAliasesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PayeesTableReferences(db, table, p0)
                                .payeeAliasesRefs,
                        currentColumn: 'id',
                        referencedColumn: 'payee_id',
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$PayeesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PayeesTable,
    PayeeRow,
    $$PayeesTableFilterComposer,
    $$PayeesTableOrderingComposer,
    $$PayeesTableAnnotationComposer,
    $$PayeesTableCreateCompanionBuilder,
    $$PayeesTableUpdateCompanionBuilder,
    (PayeeRow, $$PayeesTableReferences),
    PayeeRow,
    PrefetchHooks Function({bool payeeAliasesRefs})>;
typedef $$PayeeAliasesTableCreateCompanionBuilder = PayeeAliasesCompanion
    Function({
  required String alias,
  required String payeeId,
  Value<int> rowid,
});
typedef $$PayeeAliasesTableUpdateCompanionBuilder = PayeeAliasesCompanion
    Function({
  Value<String> alias,
  Value<String> payeeId,
  Value<int> rowid,
});

final class $$PayeeAliasesTableReferences
    extends BaseReferences<_$AppDatabase, $PayeeAliasesTable, PayeeAliasRow> {
  $$PayeeAliasesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PayeesTable _payeeIdTable(_$AppDatabase db) =>
      db.payees.createAlias('payee_aliases__payee_id__payees__id');

  $$PayeesTableProcessedTableManager get payeeId {
    final $_column = $_itemColumn<String>('payee_id')!;

    final manager = $$PayeesTableTableManager($_db, $_db.payees)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_payeeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$PayeeAliasesTableFilterComposer
    extends Composer<_$AppDatabase, $PayeeAliasesTable> {
  $$PayeeAliasesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get alias => $composableBuilder(
      column: $table.alias, builder: (column) => ColumnFilters(column));

  $$PayeesTableFilterComposer get payeeId {
    final $$PayeesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.payeeId,
        referencedTable: $db.payees,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PayeesTableFilterComposer(
              $db: $db,
              $table: $db.payees,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PayeeAliasesTableOrderingComposer
    extends Composer<_$AppDatabase, $PayeeAliasesTable> {
  $$PayeeAliasesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get alias => $composableBuilder(
      column: $table.alias, builder: (column) => ColumnOrderings(column));

  $$PayeesTableOrderingComposer get payeeId {
    final $$PayeesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.payeeId,
        referencedTable: $db.payees,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PayeesTableOrderingComposer(
              $db: $db,
              $table: $db.payees,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PayeeAliasesTableAnnotationComposer
    extends Composer<_$AppDatabase, $PayeeAliasesTable> {
  $$PayeeAliasesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get alias =>
      $composableBuilder(column: $table.alias, builder: (column) => column);

  $$PayeesTableAnnotationComposer get payeeId {
    final $$PayeesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.payeeId,
        referencedTable: $db.payees,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PayeesTableAnnotationComposer(
              $db: $db,
              $table: $db.payees,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$PayeeAliasesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PayeeAliasesTable,
    PayeeAliasRow,
    $$PayeeAliasesTableFilterComposer,
    $$PayeeAliasesTableOrderingComposer,
    $$PayeeAliasesTableAnnotationComposer,
    $$PayeeAliasesTableCreateCompanionBuilder,
    $$PayeeAliasesTableUpdateCompanionBuilder,
    (PayeeAliasRow, $$PayeeAliasesTableReferences),
    PayeeAliasRow,
    PrefetchHooks Function({bool payeeId})> {
  $$PayeeAliasesTableTableManager(_$AppDatabase db, $PayeeAliasesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PayeeAliasesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PayeeAliasesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PayeeAliasesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> alias = const Value.absent(),
            Value<String> payeeId = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              PayeeAliasesCompanion(
            alias: alias,
            payeeId: payeeId,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String alias,
            required String payeeId,
            Value<int> rowid = const Value.absent(),
          }) =>
              PayeeAliasesCompanion.insert(
            alias: alias,
            payeeId: payeeId,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$PayeeAliasesTable, PayeeAliasRow>(table),
                    $$PayeeAliasesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({payeeId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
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
                      dynamic>>(state) {
                if (payeeId) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.payeeId,
                    referencedTable:
                        $$PayeeAliasesTableReferences._payeeIdTable(db),
                    referencedColumn:
                        $$PayeeAliasesTableReferences._payeeIdTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$PayeeAliasesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PayeeAliasesTable,
    PayeeAliasRow,
    $$PayeeAliasesTableFilterComposer,
    $$PayeeAliasesTableOrderingComposer,
    $$PayeeAliasesTableAnnotationComposer,
    $$PayeeAliasesTableCreateCompanionBuilder,
    $$PayeeAliasesTableUpdateCompanionBuilder,
    (PayeeAliasRow, $$PayeeAliasesTableReferences),
    PayeeAliasRow,
    PrefetchHooks Function({bool payeeId})>;
typedef $$MergeDismissalsTableCreateCompanionBuilder = MergeDismissalsCompanion
    Function({
  required String pairKey,
  Value<int> rowid,
});
typedef $$MergeDismissalsTableUpdateCompanionBuilder = MergeDismissalsCompanion
    Function({
  Value<String> pairKey,
  Value<int> rowid,
});

class $$MergeDismissalsTableFilterComposer
    extends Composer<_$AppDatabase, $MergeDismissalsTable> {
  $$MergeDismissalsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get pairKey => $composableBuilder(
      column: $table.pairKey, builder: (column) => ColumnFilters(column));
}

class $$MergeDismissalsTableOrderingComposer
    extends Composer<_$AppDatabase, $MergeDismissalsTable> {
  $$MergeDismissalsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get pairKey => $composableBuilder(
      column: $table.pairKey, builder: (column) => ColumnOrderings(column));
}

class $$MergeDismissalsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MergeDismissalsTable> {
  $$MergeDismissalsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get pairKey =>
      $composableBuilder(column: $table.pairKey, builder: (column) => column);
}

class $$MergeDismissalsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MergeDismissalsTable,
    MergeDismissalRow,
    $$MergeDismissalsTableFilterComposer,
    $$MergeDismissalsTableOrderingComposer,
    $$MergeDismissalsTableAnnotationComposer,
    $$MergeDismissalsTableCreateCompanionBuilder,
    $$MergeDismissalsTableUpdateCompanionBuilder,
    (
      MergeDismissalRow,
      BaseReferences<_$AppDatabase, $MergeDismissalsTable, MergeDismissalRow>
    ),
    MergeDismissalRow,
    PrefetchHooks Function()> {
  $$MergeDismissalsTableTableManager(
      _$AppDatabase db, $MergeDismissalsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MergeDismissalsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MergeDismissalsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MergeDismissalsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> pairKey = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              MergeDismissalsCompanion(
            pairKey: pairKey,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String pairKey,
            Value<int> rowid = const Value.absent(),
          }) =>
              MergeDismissalsCompanion.insert(
            pairKey: pairKey,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable<$MergeDismissalsTable, MergeDismissalRow>(
                        table),
                    BaseReferences<_$AppDatabase, $MergeDismissalsTable,
                        MergeDismissalRow>(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: null,
        ));
}

typedef $$MergeDismissalsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MergeDismissalsTable,
    MergeDismissalRow,
    $$MergeDismissalsTableFilterComposer,
    $$MergeDismissalsTableOrderingComposer,
    $$MergeDismissalsTableAnnotationComposer,
    $$MergeDismissalsTableCreateCompanionBuilder,
    $$MergeDismissalsTableUpdateCompanionBuilder,
    (
      MergeDismissalRow,
      BaseReferences<_$AppDatabase, $MergeDismissalsTable, MergeDismissalRow>
    ),
    MergeDismissalRow,
    PrefetchHooks Function()>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$TransactionsTableTableManager get transactions =>
      $$TransactionsTableTableManager(_db, _db.transactions);
  $$DetectedCardsTableTableManager get detectedCards =>
      $$DetectedCardsTableTableManager(_db, _db.detectedCards);
  $$CardStatementsTableTableManager get cardStatements =>
      $$CardStatementsTableTableManager(_db, _db.cardStatements);
  $$PayeesTableTableManager get payees =>
      $$PayeesTableTableManager(_db, _db.payees);
  $$PayeeAliasesTableTableManager get payeeAliases =>
      $$PayeeAliasesTableTableManager(_db, _db.payeeAliases);
  $$MergeDismissalsTableTableManager get mergeDismissals =>
      $$MergeDismissalsTableTableManager(_db, _db.mergeDismissals);
}
