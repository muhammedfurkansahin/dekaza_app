// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'card_database.dart';

// ignore_for_file: type=lint
class $CardsTable extends Cards with TableInfo<$CardsTable, Card> {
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
  static const VerificationMeta _cardNameMeta =
      const VerificationMeta('cardName');
  @override
  late final GeneratedColumn<String> cardName = GeneratedColumn<String>(
      'card_name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cardNumberMeta =
      const VerificationMeta('cardNumber');
  @override
  late final GeneratedColumn<String> cardNumber = GeneratedColumn<String>(
      'card_number', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _expiryDateMeta =
      const VerificationMeta('expiryDate');
  @override
  late final GeneratedColumn<String> expiryDate = GeneratedColumn<String>(
      'expiry_date', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _cvvMeta = const VerificationMeta('cvv');
  @override
  late final GeneratedColumn<String> cvv = GeneratedColumn<String>(
      'cvv', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _ibanMeta = const VerificationMeta('iban');
  @override
  late final GeneratedColumn<String> iban = GeneratedColumn<String>(
      'iban', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _balanceMeta =
      const VerificationMeta('balance');
  @override
  late final GeneratedColumn<double> balance = GeneratedColumn<double>(
      'balance', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  static const VerificationMeta _cardColorMeta =
      const VerificationMeta('cardColor');
  @override
  late final GeneratedColumn<int> cardColor = GeneratedColumn<int>(
      'card_color', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultValue: Constant(Colors.red.value));
  static const VerificationMeta _createdAtMeta =
      const VerificationMeta('createdAt');
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
      'created_at', aliasedName, false,
      type: DriftSqlType.dateTime,
      requiredDuringInsert: false,
      defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        cardName,
        cardNumber,
        expiryDate,
        cvv,
        iban,
        balance,
        cardColor,
        createdAt
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(Insertable<Card> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_name')) {
      context.handle(_cardNameMeta,
          cardName.isAcceptableOrUnknown(data['card_name']!, _cardNameMeta));
    } else if (isInserting) {
      context.missing(_cardNameMeta);
    }
    if (data.containsKey('card_number')) {
      context.handle(
          _cardNumberMeta,
          cardNumber.isAcceptableOrUnknown(
              data['card_number']!, _cardNumberMeta));
    } else if (isInserting) {
      context.missing(_cardNumberMeta);
    }
    if (data.containsKey('expiry_date')) {
      context.handle(
          _expiryDateMeta,
          expiryDate.isAcceptableOrUnknown(
              data['expiry_date']!, _expiryDateMeta));
    } else if (isInserting) {
      context.missing(_expiryDateMeta);
    }
    if (data.containsKey('cvv')) {
      context.handle(
          _cvvMeta, cvv.isAcceptableOrUnknown(data['cvv']!, _cvvMeta));
    } else if (isInserting) {
      context.missing(_cvvMeta);
    }
    if (data.containsKey('iban')) {
      context.handle(
          _ibanMeta, iban.isAcceptableOrUnknown(data['iban']!, _ibanMeta));
    }
    if (data.containsKey('balance')) {
      context.handle(_balanceMeta,
          balance.isAcceptableOrUnknown(data['balance']!, _balanceMeta));
    }
    if (data.containsKey('card_color')) {
      context.handle(_cardColorMeta,
          cardColor.isAcceptableOrUnknown(data['card_color']!, _cardColorMeta));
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
  Card map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Card(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cardName: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_name'])!,
      cardNumber: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}card_number'])!,
      expiryDate: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}expiry_date'])!,
      cvv: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}cvv'])!,
      iban: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}iban']),
      balance: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}balance'])!,
      cardColor: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}card_color'])!,
      createdAt: attachedDatabase.typeMapping
          .read(DriftSqlType.dateTime, data['${effectivePrefix}created_at'])!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class Card extends DataClass implements Insertable<Card> {
  final int id;
  final String cardName;
  final String cardNumber;
  final String expiryDate;
  final String cvv;
  final String? iban;
  final double balance;
  final int cardColor;
  final DateTime createdAt;
  const Card(
      {required this.id,
      required this.cardName,
      required this.cardNumber,
      required this.expiryDate,
      required this.cvv,
      this.iban,
      required this.balance,
      required this.cardColor,
      required this.createdAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_name'] = Variable<String>(cardName);
    map['card_number'] = Variable<String>(cardNumber);
    map['expiry_date'] = Variable<String>(expiryDate);
    map['cvv'] = Variable<String>(cvv);
    if (!nullToAbsent || iban != null) {
      map['iban'] = Variable<String>(iban);
    }
    map['balance'] = Variable<double>(balance);
    map['card_color'] = Variable<int>(cardColor);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      cardName: Value(cardName),
      cardNumber: Value(cardNumber),
      expiryDate: Value(expiryDate),
      cvv: Value(cvv),
      iban: iban == null && nullToAbsent ? const Value.absent() : Value(iban),
      balance: Value(balance),
      cardColor: Value(cardColor),
      createdAt: Value(createdAt),
    );
  }

  factory Card.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Card(
      id: serializer.fromJson<int>(json['id']),
      cardName: serializer.fromJson<String>(json['cardName']),
      cardNumber: serializer.fromJson<String>(json['cardNumber']),
      expiryDate: serializer.fromJson<String>(json['expiryDate']),
      cvv: serializer.fromJson<String>(json['cvv']),
      iban: serializer.fromJson<String?>(json['iban']),
      balance: serializer.fromJson<double>(json['balance']),
      cardColor: serializer.fromJson<int>(json['cardColor']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardName': serializer.toJson<String>(cardName),
      'cardNumber': serializer.toJson<String>(cardNumber),
      'expiryDate': serializer.toJson<String>(expiryDate),
      'cvv': serializer.toJson<String>(cvv),
      'iban': serializer.toJson<String?>(iban),
      'balance': serializer.toJson<double>(balance),
      'cardColor': serializer.toJson<int>(cardColor),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Card copyWith(
          {int? id,
          String? cardName,
          String? cardNumber,
          String? expiryDate,
          String? cvv,
          Value<String?> iban = const Value.absent(),
          double? balance,
          int? cardColor,
          DateTime? createdAt}) =>
      Card(
        id: id ?? this.id,
        cardName: cardName ?? this.cardName,
        cardNumber: cardNumber ?? this.cardNumber,
        expiryDate: expiryDate ?? this.expiryDate,
        cvv: cvv ?? this.cvv,
        iban: iban.present ? iban.value : this.iban,
        balance: balance ?? this.balance,
        cardColor: cardColor ?? this.cardColor,
        createdAt: createdAt ?? this.createdAt,
      );
  @override
  String toString() {
    return (StringBuffer('Card(')
          ..write('id: $id, ')
          ..write('cardName: $cardName, ')
          ..write('cardNumber: $cardNumber, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('cvv: $cvv, ')
          ..write('iban: $iban, ')
          ..write('balance: $balance, ')
          ..write('cardColor: $cardColor, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cardName, cardNumber, expiryDate, cvv,
      iban, balance, cardColor, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Card &&
          other.id == this.id &&
          other.cardName == this.cardName &&
          other.cardNumber == this.cardNumber &&
          other.expiryDate == this.expiryDate &&
          other.cvv == this.cvv &&
          other.iban == this.iban &&
          other.balance == this.balance &&
          other.cardColor == this.cardColor &&
          other.createdAt == this.createdAt);
}

class CardsCompanion extends UpdateCompanion<Card> {
  final Value<int> id;
  final Value<String> cardName;
  final Value<String> cardNumber;
  final Value<String> expiryDate;
  final Value<String> cvv;
  final Value<String?> iban;
  final Value<double> balance;
  final Value<int> cardColor;
  final Value<DateTime> createdAt;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.cardName = const Value.absent(),
    this.cardNumber = const Value.absent(),
    this.expiryDate = const Value.absent(),
    this.cvv = const Value.absent(),
    this.iban = const Value.absent(),
    this.balance = const Value.absent(),
    this.cardColor = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CardsCompanion.insert({
    this.id = const Value.absent(),
    required String cardName,
    required String cardNumber,
    required String expiryDate,
    required String cvv,
    this.iban = const Value.absent(),
    this.balance = const Value.absent(),
    this.cardColor = const Value.absent(),
    this.createdAt = const Value.absent(),
  })  : cardName = Value(cardName),
        cardNumber = Value(cardNumber),
        expiryDate = Value(expiryDate),
        cvv = Value(cvv);
  static Insertable<Card> custom({
    Expression<int>? id,
    Expression<String>? cardName,
    Expression<String>? cardNumber,
    Expression<String>? expiryDate,
    Expression<String>? cvv,
    Expression<String>? iban,
    Expression<double>? balance,
    Expression<int>? cardColor,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardName != null) 'card_name': cardName,
      if (cardNumber != null) 'card_number': cardNumber,
      if (expiryDate != null) 'expiry_date': expiryDate,
      if (cvv != null) 'cvv': cvv,
      if (iban != null) 'iban': iban,
      if (balance != null) 'balance': balance,
      if (cardColor != null) 'card_color': cardColor,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CardsCompanion copyWith(
      {Value<int>? id,
      Value<String>? cardName,
      Value<String>? cardNumber,
      Value<String>? expiryDate,
      Value<String>? cvv,
      Value<String?>? iban,
      Value<double>? balance,
      Value<int>? cardColor,
      Value<DateTime>? createdAt}) {
    return CardsCompanion(
      id: id ?? this.id,
      cardName: cardName ?? this.cardName,
      cardNumber: cardNumber ?? this.cardNumber,
      expiryDate: expiryDate ?? this.expiryDate,
      cvv: cvv ?? this.cvv,
      iban: iban ?? this.iban,
      balance: balance ?? this.balance,
      cardColor: cardColor ?? this.cardColor,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (cardName.present) {
      map['card_name'] = Variable<String>(cardName.value);
    }
    if (cardNumber.present) {
      map['card_number'] = Variable<String>(cardNumber.value);
    }
    if (expiryDate.present) {
      map['expiry_date'] = Variable<String>(expiryDate.value);
    }
    if (cvv.present) {
      map['cvv'] = Variable<String>(cvv.value);
    }
    if (iban.present) {
      map['iban'] = Variable<String>(iban.value);
    }
    if (balance.present) {
      map['balance'] = Variable<double>(balance.value);
    }
    if (cardColor.present) {
      map['card_color'] = Variable<int>(cardColor.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('cardName: $cardName, ')
          ..write('cardNumber: $cardNumber, ')
          ..write('expiryDate: $expiryDate, ')
          ..write('cvv: $cvv, ')
          ..write('iban: $iban, ')
          ..write('balance: $balance, ')
          ..write('cardColor: $cardColor, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $TransactionsTable extends Transactions
    with TableInfo<$TransactionsTable, Transaction> {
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
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
      'card_id', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES cards (id)'));
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _descriptionMeta =
      const VerificationMeta('description');
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
      'description', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _isIncomeMeta =
      const VerificationMeta('isIncome');
  @override
  late final GeneratedColumn<bool> isIncome = GeneratedColumn<bool>(
      'is_income', aliasedName, false,
      type: DriftSqlType.bool,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('CHECK ("is_income" IN (0, 1))'),
      defaultValue: const Constant(false));
  static const VerificationMeta _categoryMeta =
      const VerificationMeta('category');
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
      'category', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('genel'));
  static const VerificationMeta _transactionDateMeta =
      const VerificationMeta('transactionDate');
  @override
  late final GeneratedColumn<DateTime> transactionDate =
      GeneratedColumn<DateTime>('transaction_date', aliasedName, false,
          type: DriftSqlType.dateTime,
          requiredDuringInsert: false,
          defaultValue: currentDateAndTime);
  @override
  List<GeneratedColumn> get $columns =>
      [id, cardId, amount, description, isIncome, category, transactionDate];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'transactions';
  @override
  VerificationContext validateIntegrity(Insertable<Transaction> instance,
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
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
          _descriptionMeta,
          description.isAcceptableOrUnknown(
              data['description']!, _descriptionMeta));
    } else if (isInserting) {
      context.missing(_descriptionMeta);
    }
    if (data.containsKey('is_income')) {
      context.handle(_isIncomeMeta,
          isIncome.isAcceptableOrUnknown(data['is_income']!, _isIncomeMeta));
    }
    if (data.containsKey('category')) {
      context.handle(_categoryMeta,
          category.isAcceptableOrUnknown(data['category']!, _categoryMeta));
    }
    if (data.containsKey('transaction_date')) {
      context.handle(
          _transactionDateMeta,
          transactionDate.isAcceptableOrUnknown(
              data['transaction_date']!, _transactionDateMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Transaction map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Transaction(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      cardId: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}card_id'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
      description: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}description'])!,
      isIncome: attachedDatabase.typeMapping
          .read(DriftSqlType.bool, data['${effectivePrefix}is_income'])!,
      category: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}category'])!,
      transactionDate: attachedDatabase.typeMapping.read(
          DriftSqlType.dateTime, data['${effectivePrefix}transaction_date'])!,
    );
  }

  @override
  $TransactionsTable createAlias(String alias) {
    return $TransactionsTable(attachedDatabase, alias);
  }
}

class Transaction extends DataClass implements Insertable<Transaction> {
  final int id;
  final int cardId;
  final double amount;
  final String description;
  final bool isIncome;
  final String category;
  final DateTime transactionDate;
  const Transaction(
      {required this.id,
      required this.cardId,
      required this.amount,
      required this.description,
      required this.isIncome,
      required this.category,
      required this.transactionDate});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    map['amount'] = Variable<double>(amount);
    map['description'] = Variable<String>(description);
    map['is_income'] = Variable<bool>(isIncome);
    map['category'] = Variable<String>(category);
    map['transaction_date'] = Variable<DateTime>(transactionDate);
    return map;
  }

  TransactionsCompanion toCompanion(bool nullToAbsent) {
    return TransactionsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      amount: Value(amount),
      description: Value(description),
      isIncome: Value(isIncome),
      category: Value(category),
      transactionDate: Value(transactionDate),
    );
  }

  factory Transaction.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Transaction(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      amount: serializer.fromJson<double>(json['amount']),
      description: serializer.fromJson<String>(json['description']),
      isIncome: serializer.fromJson<bool>(json['isIncome']),
      category: serializer.fromJson<String>(json['category']),
      transactionDate: serializer.fromJson<DateTime>(json['transactionDate']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'amount': serializer.toJson<double>(amount),
      'description': serializer.toJson<String>(description),
      'isIncome': serializer.toJson<bool>(isIncome),
      'category': serializer.toJson<String>(category),
      'transactionDate': serializer.toJson<DateTime>(transactionDate),
    };
  }

  Transaction copyWith(
          {int? id,
          int? cardId,
          double? amount,
          String? description,
          bool? isIncome,
          String? category,
          DateTime? transactionDate}) =>
      Transaction(
        id: id ?? this.id,
        cardId: cardId ?? this.cardId,
        amount: amount ?? this.amount,
        description: description ?? this.description,
        isIncome: isIncome ?? this.isIncome,
        category: category ?? this.category,
        transactionDate: transactionDate ?? this.transactionDate,
      );
  @override
  String toString() {
    return (StringBuffer('Transaction(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('isIncome: $isIncome, ')
          ..write('category: $category, ')
          ..write('transactionDate: $transactionDate')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id, cardId, amount, description, isIncome, category, transactionDate);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Transaction &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.amount == this.amount &&
          other.description == this.description &&
          other.isIncome == this.isIncome &&
          other.category == this.category &&
          other.transactionDate == this.transactionDate);
}

class TransactionsCompanion extends UpdateCompanion<Transaction> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<double> amount;
  final Value<String> description;
  final Value<bool> isIncome;
  final Value<String> category;
  final Value<DateTime> transactionDate;
  const TransactionsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.amount = const Value.absent(),
    this.description = const Value.absent(),
    this.isIncome = const Value.absent(),
    this.category = const Value.absent(),
    this.transactionDate = const Value.absent(),
  });
  TransactionsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    required double amount,
    required String description,
    this.isIncome = const Value.absent(),
    this.category = const Value.absent(),
    this.transactionDate = const Value.absent(),
  })  : cardId = Value(cardId),
        amount = Value(amount),
        description = Value(description);
  static Insertable<Transaction> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<double>? amount,
    Expression<String>? description,
    Expression<bool>? isIncome,
    Expression<String>? category,
    Expression<DateTime>? transactionDate,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (amount != null) 'amount': amount,
      if (description != null) 'description': description,
      if (isIncome != null) 'is_income': isIncome,
      if (category != null) 'category': category,
      if (transactionDate != null) 'transaction_date': transactionDate,
    });
  }

  TransactionsCompanion copyWith(
      {Value<int>? id,
      Value<int>? cardId,
      Value<double>? amount,
      Value<String>? description,
      Value<bool>? isIncome,
      Value<String>? category,
      Value<DateTime>? transactionDate}) {
    return TransactionsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      amount: amount ?? this.amount,
      description: description ?? this.description,
      isIncome: isIncome ?? this.isIncome,
      category: category ?? this.category,
      transactionDate: transactionDate ?? this.transactionDate,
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
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (isIncome.present) {
      map['is_income'] = Variable<bool>(isIncome.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (transactionDate.present) {
      map['transaction_date'] = Variable<DateTime>(transactionDate.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TransactionsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('amount: $amount, ')
          ..write('description: $description, ')
          ..write('isIncome: $isIncome, ')
          ..write('category: $category, ')
          ..write('transactionDate: $transactionDate')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  late final $CardsTable cards = $CardsTable(this);
  late final $TransactionsTable transactions = $TransactionsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [cards, transactions];
}
