// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $DecksTable extends Decks with TableInfo<$DecksTable, Deck> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeckLanguage, String> language =
      GeneratedColumn<String>(
        'language',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeckLanguage>($DecksTable.$converterlanguage);
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newCardsPerDayMeta = const VerificationMeta(
    'newCardsPerDay',
  );
  @override
  late final GeneratedColumn<int> newCardsPerDay = GeneratedColumn<int>(
    'new_cards_per_day',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _catalogIdMeta = const VerificationMeta(
    'catalogId',
  );
  @override
  late final GeneratedColumn<String> catalogId = GeneratedColumn<String>(
    'catalog_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    language,
    createdAt,
    newCardsPerDay,
    catalogId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decks';
  @override
  VerificationContext validateIntegrity(
    Insertable<Deck> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    if (data.containsKey('new_cards_per_day')) {
      context.handle(
        _newCardsPerDayMeta,
        newCardsPerDay.isAcceptableOrUnknown(
          data['new_cards_per_day']!,
          _newCardsPerDayMeta,
        ),
      );
    }
    if (data.containsKey('catalog_id')) {
      context.handle(
        _catalogIdMeta,
        catalogId.isAcceptableOrUnknown(data['catalog_id']!, _catalogIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Deck map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Deck(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      language: $DecksTable.$converterlanguage.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}language'],
        )!,
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
      newCardsPerDay: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_cards_per_day'],
      )!,
      catalogId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}catalog_id'],
      ),
    );
  }

  @override
  $DecksTable createAlias(String alias) {
    return $DecksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DeckLanguage, String, String> $converterlanguage =
      const EnumNameConverter<DeckLanguage>(DeckLanguage.values);
}

class Deck extends DataClass implements Insertable<Deck> {
  final int id;
  final String name;
  final DeckLanguage language;
  final DateTime createdAt;
  final int newCardsPerDay;

  /// Item do catálogo de onde o deck veio (005); nulo nos outros decks.
  final String? catalogId;
  const Deck({
    required this.id,
    required this.name,
    required this.language,
    required this.createdAt,
    required this.newCardsPerDay,
    this.catalogId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['language'] = Variable<String>(
        $DecksTable.$converterlanguage.toSql(language),
      );
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    map['new_cards_per_day'] = Variable<int>(newCardsPerDay);
    if (!nullToAbsent || catalogId != null) {
      map['catalog_id'] = Variable<String>(catalogId);
    }
    return map;
  }

  DecksCompanion toCompanion(bool nullToAbsent) {
    return DecksCompanion(
      id: Value(id),
      name: Value(name),
      language: Value(language),
      createdAt: Value(createdAt),
      newCardsPerDay: Value(newCardsPerDay),
      catalogId: catalogId == null && nullToAbsent
          ? const Value.absent()
          : Value(catalogId),
    );
  }

  factory Deck.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Deck(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      language: $DecksTable.$converterlanguage.fromJson(
        serializer.fromJson<String>(json['language']),
      ),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
      newCardsPerDay: serializer.fromJson<int>(json['newCardsPerDay']),
      catalogId: serializer.fromJson<String?>(json['catalogId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'language': serializer.toJson<String>(
        $DecksTable.$converterlanguage.toJson(language),
      ),
      'createdAt': serializer.toJson<DateTime>(createdAt),
      'newCardsPerDay': serializer.toJson<int>(newCardsPerDay),
      'catalogId': serializer.toJson<String?>(catalogId),
    };
  }

  Deck copyWith({
    int? id,
    String? name,
    DeckLanguage? language,
    DateTime? createdAt,
    int? newCardsPerDay,
    Value<String?> catalogId = const Value.absent(),
  }) => Deck(
    id: id ?? this.id,
    name: name ?? this.name,
    language: language ?? this.language,
    createdAt: createdAt ?? this.createdAt,
    newCardsPerDay: newCardsPerDay ?? this.newCardsPerDay,
    catalogId: catalogId.present ? catalogId.value : this.catalogId,
  );
  Deck copyWithCompanion(DecksCompanion data) {
    return Deck(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      language: data.language.present ? data.language.value : this.language,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      newCardsPerDay: data.newCardsPerDay.present
          ? data.newCardsPerDay.value
          : this.newCardsPerDay,
      catalogId: data.catalogId.present ? data.catalogId.value : this.catalogId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Deck(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('language: $language, ')
          ..write('createdAt: $createdAt, ')
          ..write('newCardsPerDay: $newCardsPerDay, ')
          ..write('catalogId: $catalogId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, name, language, createdAt, newCardsPerDay, catalogId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Deck &&
          other.id == this.id &&
          other.name == this.name &&
          other.language == this.language &&
          other.createdAt == this.createdAt &&
          other.newCardsPerDay == this.newCardsPerDay &&
          other.catalogId == this.catalogId);
}

class DecksCompanion extends UpdateCompanion<Deck> {
  final Value<int> id;
  final Value<String> name;
  final Value<DeckLanguage> language;
  final Value<DateTime> createdAt;
  final Value<int> newCardsPerDay;
  final Value<String?> catalogId;
  const DecksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.language = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.newCardsPerDay = const Value.absent(),
    this.catalogId = const Value.absent(),
  });
  DecksCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DeckLanguage language,
    required DateTime createdAt,
    this.newCardsPerDay = const Value.absent(),
    this.catalogId = const Value.absent(),
  }) : name = Value(name),
       language = Value(language),
       createdAt = Value(createdAt);
  static Insertable<Deck> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? language,
    Expression<DateTime>? createdAt,
    Expression<int>? newCardsPerDay,
    Expression<String>? catalogId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (language != null) 'language': language,
      if (createdAt != null) 'created_at': createdAt,
      if (newCardsPerDay != null) 'new_cards_per_day': newCardsPerDay,
      if (catalogId != null) 'catalog_id': catalogId,
    });
  }

  DecksCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DeckLanguage>? language,
    Value<DateTime>? createdAt,
    Value<int>? newCardsPerDay,
    Value<String?>? catalogId,
  }) {
    return DecksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      language: language ?? this.language,
      createdAt: createdAt ?? this.createdAt,
      newCardsPerDay: newCardsPerDay ?? this.newCardsPerDay,
      catalogId: catalogId ?? this.catalogId,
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
    if (language.present) {
      map['language'] = Variable<String>(
        $DecksTable.$converterlanguage.toSql(language.value),
      );
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    if (newCardsPerDay.present) {
      map['new_cards_per_day'] = Variable<int>(newCardsPerDay.value);
    }
    if (catalogId.present) {
      map['catalog_id'] = Variable<String>(catalogId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('language: $language, ')
          ..write('createdAt: $createdAt, ')
          ..write('newCardsPerDay: $newCardsPerDay, ')
          ..write('catalogId: $catalogId')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, Card> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<int> deckId = GeneratedColumn<int>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks (id)',
    ),
  );
  static const VerificationMeta _frontMeta = const VerificationMeta('front');
  @override
  late final GeneratedColumn<String> front = GeneratedColumn<String>(
    'front',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _backMeta = const VerificationMeta('back');
  @override
  late final GeneratedColumn<String> back = GeneratedColumn<String>(
    'back',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _readingMeta = const VerificationMeta(
    'reading',
  );
  @override
  late final GeneratedColumn<String> reading = GeneratedColumn<String>(
    'reading',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deckId,
    front,
    back,
    reading,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<Card> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('front')) {
      context.handle(
        _frontMeta,
        front.isAcceptableOrUnknown(data['front']!, _frontMeta),
      );
    } else if (isInserting) {
      context.missing(_frontMeta);
    }
    if (data.containsKey('back')) {
      context.handle(
        _backMeta,
        back.isAcceptableOrUnknown(data['back']!, _backMeta),
      );
    } else if (isInserting) {
      context.missing(_backMeta);
    }
    if (data.containsKey('reading')) {
      context.handle(
        _readingMeta,
        reading.isAcceptableOrUnknown(data['reading']!, _readingMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Card map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Card(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}deck_id'],
      )!,
      front: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}front'],
      )!,
      back: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}back'],
      )!,
      reading: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reading'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }
}

class Card extends DataClass implements Insertable<Card> {
  final int id;
  final int deckId;
  final String front;
  final String back;
  final String? reading;
  final DateTime createdAt;
  const Card({
    required this.id,
    required this.deckId,
    required this.front,
    required this.back,
    this.reading,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['deck_id'] = Variable<int>(deckId);
    map['front'] = Variable<String>(front);
    map['back'] = Variable<String>(back);
    if (!nullToAbsent || reading != null) {
      map['reading'] = Variable<String>(reading);
    }
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      deckId: Value(deckId),
      front: Value(front),
      back: Value(back),
      reading: reading == null && nullToAbsent
          ? const Value.absent()
          : Value(reading),
      createdAt: Value(createdAt),
    );
  }

  factory Card.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Card(
      id: serializer.fromJson<int>(json['id']),
      deckId: serializer.fromJson<int>(json['deckId']),
      front: serializer.fromJson<String>(json['front']),
      back: serializer.fromJson<String>(json['back']),
      reading: serializer.fromJson<String?>(json['reading']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'deckId': serializer.toJson<int>(deckId),
      'front': serializer.toJson<String>(front),
      'back': serializer.toJson<String>(back),
      'reading': serializer.toJson<String?>(reading),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  Card copyWith({
    int? id,
    int? deckId,
    String? front,
    String? back,
    Value<String?> reading = const Value.absent(),
    DateTime? createdAt,
  }) => Card(
    id: id ?? this.id,
    deckId: deckId ?? this.deckId,
    front: front ?? this.front,
    back: back ?? this.back,
    reading: reading.present ? reading.value : this.reading,
    createdAt: createdAt ?? this.createdAt,
  );
  Card copyWithCompanion(CardsCompanion data) {
    return Card(
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      front: data.front.present ? data.front.value : this.front,
      back: data.back.present ? data.back.value : this.back,
      reading: data.reading.present ? data.reading.value : this.reading,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Card(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('reading: $reading, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, deckId, front, back, reading, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Card &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.front == this.front &&
          other.back == this.back &&
          other.reading == this.reading &&
          other.createdAt == this.createdAt);
}

class CardsCompanion extends UpdateCompanion<Card> {
  final Value<int> id;
  final Value<int> deckId;
  final Value<String> front;
  final Value<String> back;
  final Value<String?> reading;
  final Value<DateTime> createdAt;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.front = const Value.absent(),
    this.back = const Value.absent(),
    this.reading = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  CardsCompanion.insert({
    this.id = const Value.absent(),
    required int deckId,
    required String front,
    required String back,
    this.reading = const Value.absent(),
    required DateTime createdAt,
  }) : deckId = Value(deckId),
       front = Value(front),
       back = Value(back),
       createdAt = Value(createdAt);
  static Insertable<Card> custom({
    Expression<int>? id,
    Expression<int>? deckId,
    Expression<String>? front,
    Expression<String>? back,
    Expression<String>? reading,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (front != null) 'front': front,
      if (back != null) 'back': back,
      if (reading != null) 'reading': reading,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  CardsCompanion copyWith({
    Value<int>? id,
    Value<int>? deckId,
    Value<String>? front,
    Value<String>? back,
    Value<String?>? reading,
    Value<DateTime>? createdAt,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      front: front ?? this.front,
      back: back ?? this.back,
      reading: reading ?? this.reading,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<int>(deckId.value);
    }
    if (front.present) {
      map['front'] = Variable<String>(front.value);
    }
    if (back.present) {
      map['back'] = Variable<String>(back.value);
    }
    if (reading.present) {
      map['reading'] = Variable<String>(reading.value);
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
          ..write('deckId: $deckId, ')
          ..write('front: $front, ')
          ..write('back: $back, ')
          ..write('reading: $reading, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ReviewsTable extends Reviews with TableInfo<$ReviewsTable, Review> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<int> cardId = GeneratedColumn<int>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id)',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Grade, String> grade =
      GeneratedColumn<String>(
        'grade',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Grade>($ReviewsTable.$convertergrade);
  static const VerificationMeta _isPracticeMeta = const VerificationMeta(
    'isPractice',
  );
  @override
  late final GeneratedColumn<bool> isPractice = GeneratedColumn<bool>(
    'is_practice',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_practice" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _reviewedAtMeta = const VerificationMeta(
    'reviewedAt',
  );
  @override
  late final GeneratedColumn<DateTime> reviewedAt = GeneratedColumn<DateTime>(
    'reviewed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    grade,
    isPractice,
    reviewedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reviews';
  @override
  VerificationContext validateIntegrity(
    Insertable<Review> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('is_practice')) {
      context.handle(
        _isPracticeMeta,
        isPractice.isAcceptableOrUnknown(data['is_practice']!, _isPracticeMeta),
      );
    }
    if (data.containsKey('reviewed_at')) {
      context.handle(
        _reviewedAtMeta,
        reviewedAt.isAcceptableOrUnknown(data['reviewed_at']!, _reviewedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_reviewedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Review map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Review(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}card_id'],
      )!,
      grade: $ReviewsTable.$convertergrade.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}grade'],
        )!,
      ),
      isPractice: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_practice'],
      )!,
      reviewedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}reviewed_at'],
      )!,
    );
  }

  @override
  $ReviewsTable createAlias(String alias) {
    return $ReviewsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Grade, String, String> $convertergrade =
      const EnumNameConverter<Grade>(Grade.values);
}

class Review extends DataClass implements Insertable<Review> {
  final int id;
  final int cardId;
  final Grade grade;
  final bool isPractice;
  final DateTime reviewedAt;
  const Review({
    required this.id,
    required this.cardId,
    required this.grade,
    required this.isPractice,
    required this.reviewedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['card_id'] = Variable<int>(cardId);
    {
      map['grade'] = Variable<String>(
        $ReviewsTable.$convertergrade.toSql(grade),
      );
    }
    map['is_practice'] = Variable<bool>(isPractice);
    map['reviewed_at'] = Variable<DateTime>(reviewedAt);
    return map;
  }

  ReviewsCompanion toCompanion(bool nullToAbsent) {
    return ReviewsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      grade: Value(grade),
      isPractice: Value(isPractice),
      reviewedAt: Value(reviewedAt),
    );
  }

  factory Review.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Review(
      id: serializer.fromJson<int>(json['id']),
      cardId: serializer.fromJson<int>(json['cardId']),
      grade: $ReviewsTable.$convertergrade.fromJson(
        serializer.fromJson<String>(json['grade']),
      ),
      isPractice: serializer.fromJson<bool>(json['isPractice']),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'cardId': serializer.toJson<int>(cardId),
      'grade': serializer.toJson<String>(
        $ReviewsTable.$convertergrade.toJson(grade),
      ),
      'isPractice': serializer.toJson<bool>(isPractice),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
    };
  }

  Review copyWith({
    int? id,
    int? cardId,
    Grade? grade,
    bool? isPractice,
    DateTime? reviewedAt,
  }) => Review(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    grade: grade ?? this.grade,
    isPractice: isPractice ?? this.isPractice,
    reviewedAt: reviewedAt ?? this.reviewedAt,
  );
  Review copyWithCompanion(ReviewsCompanion data) {
    return Review(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      grade: data.grade.present ? data.grade.value : this.grade,
      isPractice: data.isPractice.present
          ? data.isPractice.value
          : this.isPractice,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Review(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('grade: $grade, ')
          ..write('isPractice: $isPractice, ')
          ..write('reviewedAt: $reviewedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, cardId, grade, isPractice, reviewedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Review &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.grade == this.grade &&
          other.isPractice == this.isPractice &&
          other.reviewedAt == this.reviewedAt);
}

class ReviewsCompanion extends UpdateCompanion<Review> {
  final Value<int> id;
  final Value<int> cardId;
  final Value<Grade> grade;
  final Value<bool> isPractice;
  final Value<DateTime> reviewedAt;
  const ReviewsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.grade = const Value.absent(),
    this.isPractice = const Value.absent(),
    this.reviewedAt = const Value.absent(),
  });
  ReviewsCompanion.insert({
    this.id = const Value.absent(),
    required int cardId,
    required Grade grade,
    this.isPractice = const Value.absent(),
    required DateTime reviewedAt,
  }) : cardId = Value(cardId),
       grade = Value(grade),
       reviewedAt = Value(reviewedAt);
  static Insertable<Review> custom({
    Expression<int>? id,
    Expression<int>? cardId,
    Expression<String>? grade,
    Expression<bool>? isPractice,
    Expression<DateTime>? reviewedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (grade != null) 'grade': grade,
      if (isPractice != null) 'is_practice': isPractice,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
    });
  }

  ReviewsCompanion copyWith({
    Value<int>? id,
    Value<int>? cardId,
    Value<Grade>? grade,
    Value<bool>? isPractice,
    Value<DateTime>? reviewedAt,
  }) {
    return ReviewsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      grade: grade ?? this.grade,
      isPractice: isPractice ?? this.isPractice,
      reviewedAt: reviewedAt ?? this.reviewedAt,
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
    if (grade.present) {
      map['grade'] = Variable<String>(
        $ReviewsTable.$convertergrade.toSql(grade.value),
      );
    }
    if (isPractice.present) {
      map['is_practice'] = Variable<bool>(isPractice.value);
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<DateTime>(reviewedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('grade: $grade, ')
          ..write('isPractice: $isPractice, ')
          ..write('reviewedAt: $reviewedAt')
          ..write(')'))
        .toString();
  }
}

class $LessonsTable extends Lessons
    with TableInfo<$LessonsTable, ImportedLesson> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _languageMeta = const VerificationMeta(
    'language',
  );
  @override
  late final GeneratedColumn<String> language = GeneratedColumn<String>(
    'language',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<DateTime> createdAt = GeneratedColumn<DateTime>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, title, language, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lessons';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportedLesson> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('language')) {
      context.handle(
        _languageMeta,
        language.isAcceptableOrUnknown(data['language']!, _languageMeta),
      );
    } else if (isInserting) {
      context.missing(_languageMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    } else if (isInserting) {
      context.missing(_createdAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportedLesson map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportedLesson(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      language: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}language'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $LessonsTable createAlias(String alias) {
    return $LessonsTable(attachedDatabase, alias);
  }
}

class ImportedLesson extends DataClass implements Insertable<ImportedLesson> {
  final int id;
  final String title;
  final String language;
  final DateTime createdAt;
  const ImportedLesson({
    required this.id,
    required this.title,
    required this.language,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['title'] = Variable<String>(title);
    map['language'] = Variable<String>(language);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  LessonsCompanion toCompanion(bool nullToAbsent) {
    return LessonsCompanion(
      id: Value(id),
      title: Value(title),
      language: Value(language),
      createdAt: Value(createdAt),
    );
  }

  factory ImportedLesson.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportedLesson(
      id: serializer.fromJson<int>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      language: serializer.fromJson<String>(json['language']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'title': serializer.toJson<String>(title),
      'language': serializer.toJson<String>(language),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  ImportedLesson copyWith({
    int? id,
    String? title,
    String? language,
    DateTime? createdAt,
  }) => ImportedLesson(
    id: id ?? this.id,
    title: title ?? this.title,
    language: language ?? this.language,
    createdAt: createdAt ?? this.createdAt,
  );
  ImportedLesson copyWithCompanion(LessonsCompanion data) {
    return ImportedLesson(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      language: data.language.present ? data.language.value : this.language,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportedLesson(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, title, language, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportedLesson &&
          other.id == this.id &&
          other.title == this.title &&
          other.language == this.language &&
          other.createdAt == this.createdAt);
}

class LessonsCompanion extends UpdateCompanion<ImportedLesson> {
  final Value<int> id;
  final Value<String> title;
  final Value<String> language;
  final Value<DateTime> createdAt;
  const LessonsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.language = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  LessonsCompanion.insert({
    this.id = const Value.absent(),
    required String title,
    required String language,
    required DateTime createdAt,
  }) : title = Value(title),
       language = Value(language),
       createdAt = Value(createdAt);
  static Insertable<ImportedLesson> custom({
    Expression<int>? id,
    Expression<String>? title,
    Expression<String>? language,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (language != null) 'language': language,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  LessonsCompanion copyWith({
    Value<int>? id,
    Value<String>? title,
    Value<String>? language,
    Value<DateTime>? createdAt,
  }) {
    return LessonsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      language: language ?? this.language,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (language.present) {
      map['language'] = Variable<String>(language.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('language: $language, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $LessonWordsTable extends LessonWords
    with TableInfo<$LessonWordsTable, ImportedLessonWord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LessonWordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _lessonIdMeta = const VerificationMeta(
    'lessonId',
  );
  @override
  late final GeneratedColumn<int> lessonId = GeneratedColumn<int>(
    'lesson_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES lessons (id)',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _writingMeta = const VerificationMeta(
    'writing',
  );
  @override
  late final GeneratedColumn<String> writing = GeneratedColumn<String>(
    'writing',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kanaMeta = const VerificationMeta('kana');
  @override
  late final GeneratedColumn<String> kana = GeneratedColumn<String>(
    'kana',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _translationMeta = const VerificationMeta(
    'translation',
  );
  @override
  late final GeneratedColumn<String> translation = GeneratedColumn<String>(
    'translation',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exampleMeta = const VerificationMeta(
    'example',
  );
  @override
  late final GeneratedColumn<String> example = GeneratedColumn<String>(
    'example',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleTranslationMeta =
      const VerificationMeta('exampleTranslation');
  @override
  late final GeneratedColumn<String> exampleTranslation =
      GeneratedColumn<String>(
        'example_translation',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lessonId,
    position,
    writing,
    kana,
    translation,
    example,
    exampleTranslation,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'lesson_words';
  @override
  VerificationContext validateIntegrity(
    Insertable<ImportedLessonWord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('lesson_id')) {
      context.handle(
        _lessonIdMeta,
        lessonId.isAcceptableOrUnknown(data['lesson_id']!, _lessonIdMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('writing')) {
      context.handle(
        _writingMeta,
        writing.isAcceptableOrUnknown(data['writing']!, _writingMeta),
      );
    } else if (isInserting) {
      context.missing(_writingMeta);
    }
    if (data.containsKey('kana')) {
      context.handle(
        _kanaMeta,
        kana.isAcceptableOrUnknown(data['kana']!, _kanaMeta),
      );
    } else if (isInserting) {
      context.missing(_kanaMeta);
    }
    if (data.containsKey('translation')) {
      context.handle(
        _translationMeta,
        translation.isAcceptableOrUnknown(
          data['translation']!,
          _translationMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_translationMeta);
    }
    if (data.containsKey('example')) {
      context.handle(
        _exampleMeta,
        example.isAcceptableOrUnknown(data['example']!, _exampleMeta),
      );
    }
    if (data.containsKey('example_translation')) {
      context.handle(
        _exampleTranslationMeta,
        exampleTranslation.isAcceptableOrUnknown(
          data['example_translation']!,
          _exampleTranslationMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ImportedLessonWord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ImportedLessonWord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lessonId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lesson_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      writing: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}writing'],
      )!,
      kana: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kana'],
      )!,
      translation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}translation'],
      )!,
      example: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example'],
      ),
      exampleTranslation: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_translation'],
      ),
    );
  }

  @override
  $LessonWordsTable createAlias(String alias) {
    return $LessonWordsTable(attachedDatabase, alias);
  }
}

class ImportedLessonWord extends DataClass
    implements Insertable<ImportedLessonWord> {
  final int id;
  final int lessonId;
  final int position;
  final String writing;
  final String kana;
  final String translation;
  final String? example;
  final String? exampleTranslation;
  const ImportedLessonWord({
    required this.id,
    required this.lessonId,
    required this.position,
    required this.writing,
    required this.kana,
    required this.translation,
    this.example,
    this.exampleTranslation,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['lesson_id'] = Variable<int>(lessonId);
    map['position'] = Variable<int>(position);
    map['writing'] = Variable<String>(writing);
    map['kana'] = Variable<String>(kana);
    map['translation'] = Variable<String>(translation);
    if (!nullToAbsent || example != null) {
      map['example'] = Variable<String>(example);
    }
    if (!nullToAbsent || exampleTranslation != null) {
      map['example_translation'] = Variable<String>(exampleTranslation);
    }
    return map;
  }

  LessonWordsCompanion toCompanion(bool nullToAbsent) {
    return LessonWordsCompanion(
      id: Value(id),
      lessonId: Value(lessonId),
      position: Value(position),
      writing: Value(writing),
      kana: Value(kana),
      translation: Value(translation),
      example: example == null && nullToAbsent
          ? const Value.absent()
          : Value(example),
      exampleTranslation: exampleTranslation == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleTranslation),
    );
  }

  factory ImportedLessonWord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ImportedLessonWord(
      id: serializer.fromJson<int>(json['id']),
      lessonId: serializer.fromJson<int>(json['lessonId']),
      position: serializer.fromJson<int>(json['position']),
      writing: serializer.fromJson<String>(json['writing']),
      kana: serializer.fromJson<String>(json['kana']),
      translation: serializer.fromJson<String>(json['translation']),
      example: serializer.fromJson<String?>(json['example']),
      exampleTranslation: serializer.fromJson<String?>(
        json['exampleTranslation'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lessonId': serializer.toJson<int>(lessonId),
      'position': serializer.toJson<int>(position),
      'writing': serializer.toJson<String>(writing),
      'kana': serializer.toJson<String>(kana),
      'translation': serializer.toJson<String>(translation),
      'example': serializer.toJson<String?>(example),
      'exampleTranslation': serializer.toJson<String?>(exampleTranslation),
    };
  }

  ImportedLessonWord copyWith({
    int? id,
    int? lessonId,
    int? position,
    String? writing,
    String? kana,
    String? translation,
    Value<String?> example = const Value.absent(),
    Value<String?> exampleTranslation = const Value.absent(),
  }) => ImportedLessonWord(
    id: id ?? this.id,
    lessonId: lessonId ?? this.lessonId,
    position: position ?? this.position,
    writing: writing ?? this.writing,
    kana: kana ?? this.kana,
    translation: translation ?? this.translation,
    example: example.present ? example.value : this.example,
    exampleTranslation: exampleTranslation.present
        ? exampleTranslation.value
        : this.exampleTranslation,
  );
  ImportedLessonWord copyWithCompanion(LessonWordsCompanion data) {
    return ImportedLessonWord(
      id: data.id.present ? data.id.value : this.id,
      lessonId: data.lessonId.present ? data.lessonId.value : this.lessonId,
      position: data.position.present ? data.position.value : this.position,
      writing: data.writing.present ? data.writing.value : this.writing,
      kana: data.kana.present ? data.kana.value : this.kana,
      translation: data.translation.present
          ? data.translation.value
          : this.translation,
      example: data.example.present ? data.example.value : this.example,
      exampleTranslation: data.exampleTranslation.present
          ? data.exampleTranslation.value
          : this.exampleTranslation,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ImportedLessonWord(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('writing: $writing, ')
          ..write('kana: $kana, ')
          ..write('translation: $translation, ')
          ..write('example: $example, ')
          ..write('exampleTranslation: $exampleTranslation')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lessonId,
    position,
    writing,
    kana,
    translation,
    example,
    exampleTranslation,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ImportedLessonWord &&
          other.id == this.id &&
          other.lessonId == this.lessonId &&
          other.position == this.position &&
          other.writing == this.writing &&
          other.kana == this.kana &&
          other.translation == this.translation &&
          other.example == this.example &&
          other.exampleTranslation == this.exampleTranslation);
}

class LessonWordsCompanion extends UpdateCompanion<ImportedLessonWord> {
  final Value<int> id;
  final Value<int> lessonId;
  final Value<int> position;
  final Value<String> writing;
  final Value<String> kana;
  final Value<String> translation;
  final Value<String?> example;
  final Value<String?> exampleTranslation;
  const LessonWordsCompanion({
    this.id = const Value.absent(),
    this.lessonId = const Value.absent(),
    this.position = const Value.absent(),
    this.writing = const Value.absent(),
    this.kana = const Value.absent(),
    this.translation = const Value.absent(),
    this.example = const Value.absent(),
    this.exampleTranslation = const Value.absent(),
  });
  LessonWordsCompanion.insert({
    this.id = const Value.absent(),
    required int lessonId,
    required int position,
    required String writing,
    required String kana,
    required String translation,
    this.example = const Value.absent(),
    this.exampleTranslation = const Value.absent(),
  }) : lessonId = Value(lessonId),
       position = Value(position),
       writing = Value(writing),
       kana = Value(kana),
       translation = Value(translation);
  static Insertable<ImportedLessonWord> custom({
    Expression<int>? id,
    Expression<int>? lessonId,
    Expression<int>? position,
    Expression<String>? writing,
    Expression<String>? kana,
    Expression<String>? translation,
    Expression<String>? example,
    Expression<String>? exampleTranslation,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lessonId != null) 'lesson_id': lessonId,
      if (position != null) 'position': position,
      if (writing != null) 'writing': writing,
      if (kana != null) 'kana': kana,
      if (translation != null) 'translation': translation,
      if (example != null) 'example': example,
      if (exampleTranslation != null) 'example_translation': exampleTranslation,
    });
  }

  LessonWordsCompanion copyWith({
    Value<int>? id,
    Value<int>? lessonId,
    Value<int>? position,
    Value<String>? writing,
    Value<String>? kana,
    Value<String>? translation,
    Value<String?>? example,
    Value<String?>? exampleTranslation,
  }) {
    return LessonWordsCompanion(
      id: id ?? this.id,
      lessonId: lessonId ?? this.lessonId,
      position: position ?? this.position,
      writing: writing ?? this.writing,
      kana: kana ?? this.kana,
      translation: translation ?? this.translation,
      example: example ?? this.example,
      exampleTranslation: exampleTranslation ?? this.exampleTranslation,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lessonId.present) {
      map['lesson_id'] = Variable<int>(lessonId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (writing.present) {
      map['writing'] = Variable<String>(writing.value);
    }
    if (kana.present) {
      map['kana'] = Variable<String>(kana.value);
    }
    if (translation.present) {
      map['translation'] = Variable<String>(translation.value);
    }
    if (example.present) {
      map['example'] = Variable<String>(example.value);
    }
    if (exampleTranslation.present) {
      map['example_translation'] = Variable<String>(exampleTranslation.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LessonWordsCompanion(')
          ..write('id: $id, ')
          ..write('lessonId: $lessonId, ')
          ..write('position: $position, ')
          ..write('writing: $writing, ')
          ..write('kana: $kana, ')
          ..write('translation: $translation, ')
          ..write('example: $example, ')
          ..write('exampleTranslation: $exampleTranslation')
          ..write(')'))
        .toString();
  }
}

class $CompletedLessonsTable extends CompletedLessons
    with TableInfo<$CompletedLessonsTable, CompletedLesson> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CompletedLessonsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _lessonKeyMeta = const VerificationMeta(
    'lessonKey',
  );
  @override
  late final GeneratedColumn<String> lessonKey = GeneratedColumn<String>(
    'lesson_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [lessonKey, completedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'completed_lessons';
  @override
  VerificationContext validateIntegrity(
    Insertable<CompletedLesson> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('lesson_key')) {
      context.handle(
        _lessonKeyMeta,
        lessonKey.isAcceptableOrUnknown(data['lesson_key']!, _lessonKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_lessonKeyMeta);
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_completedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {lessonKey};
  @override
  CompletedLesson map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CompletedLesson(
      lessonKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}lesson_key'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
    );
  }

  @override
  $CompletedLessonsTable createAlias(String alias) {
    return $CompletedLessonsTable(attachedDatabase, alias);
  }
}

class CompletedLesson extends DataClass implements Insertable<CompletedLesson> {
  final String lessonKey;
  final DateTime completedAt;
  const CompletedLesson({required this.lessonKey, required this.completedAt});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['lesson_key'] = Variable<String>(lessonKey);
    map['completed_at'] = Variable<DateTime>(completedAt);
    return map;
  }

  CompletedLessonsCompanion toCompanion(bool nullToAbsent) {
    return CompletedLessonsCompanion(
      lessonKey: Value(lessonKey),
      completedAt: Value(completedAt),
    );
  }

  factory CompletedLesson.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CompletedLesson(
      lessonKey: serializer.fromJson<String>(json['lessonKey']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'lessonKey': serializer.toJson<String>(lessonKey),
      'completedAt': serializer.toJson<DateTime>(completedAt),
    };
  }

  CompletedLesson copyWith({String? lessonKey, DateTime? completedAt}) =>
      CompletedLesson(
        lessonKey: lessonKey ?? this.lessonKey,
        completedAt: completedAt ?? this.completedAt,
      );
  CompletedLesson copyWithCompanion(CompletedLessonsCompanion data) {
    return CompletedLesson(
      lessonKey: data.lessonKey.present ? data.lessonKey.value : this.lessonKey,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CompletedLesson(')
          ..write('lessonKey: $lessonKey, ')
          ..write('completedAt: $completedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(lessonKey, completedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CompletedLesson &&
          other.lessonKey == this.lessonKey &&
          other.completedAt == this.completedAt);
}

class CompletedLessonsCompanion extends UpdateCompanion<CompletedLesson> {
  final Value<String> lessonKey;
  final Value<DateTime> completedAt;
  final Value<int> rowid;
  const CompletedLessonsCompanion({
    this.lessonKey = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CompletedLessonsCompanion.insert({
    required String lessonKey,
    required DateTime completedAt,
    this.rowid = const Value.absent(),
  }) : lessonKey = Value(lessonKey),
       completedAt = Value(completedAt);
  static Insertable<CompletedLesson> custom({
    Expression<String>? lessonKey,
    Expression<DateTime>? completedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (lessonKey != null) 'lesson_key': lessonKey,
      if (completedAt != null) 'completed_at': completedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CompletedLessonsCompanion copyWith({
    Value<String>? lessonKey,
    Value<DateTime>? completedAt,
    Value<int>? rowid,
  }) {
    return CompletedLessonsCompanion(
      lessonKey: lessonKey ?? this.lessonKey,
      completedAt: completedAt ?? this.completedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (lessonKey.present) {
      map['lesson_key'] = Variable<String>(lessonKey.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CompletedLessonsCompanion(')
          ..write('lessonKey: $lessonKey, ')
          ..write('completedAt: $completedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $KanaQuizAttemptsTable extends KanaQuizAttempts
    with TableInfo<$KanaQuizAttemptsTable, KanaQuizAttempt> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KanaQuizAttemptsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _kanaMeta = const VerificationMeta('kana');
  @override
  late final GeneratedColumn<String> kana = GeneratedColumn<String>(
    'kana',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctMeta = const VerificationMeta(
    'correct',
  );
  @override
  late final GeneratedColumn<bool> correct = GeneratedColumn<bool>(
    'correct',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("correct" IN (0, 1))',
    ),
  );
  static const VerificationMeta _answeredAtMeta = const VerificationMeta(
    'answeredAt',
  );
  @override
  late final GeneratedColumn<DateTime> answeredAt = GeneratedColumn<DateTime>(
    'answered_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, kana, correct, answeredAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kana_quiz_attempts';
  @override
  VerificationContext validateIntegrity(
    Insertable<KanaQuizAttempt> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('kana')) {
      context.handle(
        _kanaMeta,
        kana.isAcceptableOrUnknown(data['kana']!, _kanaMeta),
      );
    } else if (isInserting) {
      context.missing(_kanaMeta);
    }
    if (data.containsKey('correct')) {
      context.handle(
        _correctMeta,
        correct.isAcceptableOrUnknown(data['correct']!, _correctMeta),
      );
    } else if (isInserting) {
      context.missing(_correctMeta);
    }
    if (data.containsKey('answered_at')) {
      context.handle(
        _answeredAtMeta,
        answeredAt.isAcceptableOrUnknown(data['answered_at']!, _answeredAtMeta),
      );
    } else if (isInserting) {
      context.missing(_answeredAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KanaQuizAttempt map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KanaQuizAttempt(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kana: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kana'],
      )!,
      correct: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}correct'],
      )!,
      answeredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}answered_at'],
      )!,
    );
  }

  @override
  $KanaQuizAttemptsTable createAlias(String alias) {
    return $KanaQuizAttemptsTable(attachedDatabase, alias);
  }
}

class KanaQuizAttempt extends DataClass implements Insertable<KanaQuizAttempt> {
  final int id;
  final String kana;
  final bool correct;
  final DateTime answeredAt;
  const KanaQuizAttempt({
    required this.id,
    required this.kana,
    required this.correct,
    required this.answeredAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['kana'] = Variable<String>(kana);
    map['correct'] = Variable<bool>(correct);
    map['answered_at'] = Variable<DateTime>(answeredAt);
    return map;
  }

  KanaQuizAttemptsCompanion toCompanion(bool nullToAbsent) {
    return KanaQuizAttemptsCompanion(
      id: Value(id),
      kana: Value(kana),
      correct: Value(correct),
      answeredAt: Value(answeredAt),
    );
  }

  factory KanaQuizAttempt.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KanaQuizAttempt(
      id: serializer.fromJson<int>(json['id']),
      kana: serializer.fromJson<String>(json['kana']),
      correct: serializer.fromJson<bool>(json['correct']),
      answeredAt: serializer.fromJson<DateTime>(json['answeredAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kana': serializer.toJson<String>(kana),
      'correct': serializer.toJson<bool>(correct),
      'answeredAt': serializer.toJson<DateTime>(answeredAt),
    };
  }

  KanaQuizAttempt copyWith({
    int? id,
    String? kana,
    bool? correct,
    DateTime? answeredAt,
  }) => KanaQuizAttempt(
    id: id ?? this.id,
    kana: kana ?? this.kana,
    correct: correct ?? this.correct,
    answeredAt: answeredAt ?? this.answeredAt,
  );
  KanaQuizAttempt copyWithCompanion(KanaQuizAttemptsCompanion data) {
    return KanaQuizAttempt(
      id: data.id.present ? data.id.value : this.id,
      kana: data.kana.present ? data.kana.value : this.kana,
      correct: data.correct.present ? data.correct.value : this.correct,
      answeredAt: data.answeredAt.present
          ? data.answeredAt.value
          : this.answeredAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KanaQuizAttempt(')
          ..write('id: $id, ')
          ..write('kana: $kana, ')
          ..write('correct: $correct, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kana, correct, answeredAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KanaQuizAttempt &&
          other.id == this.id &&
          other.kana == this.kana &&
          other.correct == this.correct &&
          other.answeredAt == this.answeredAt);
}

class KanaQuizAttemptsCompanion extends UpdateCompanion<KanaQuizAttempt> {
  final Value<int> id;
  final Value<String> kana;
  final Value<bool> correct;
  final Value<DateTime> answeredAt;
  const KanaQuizAttemptsCompanion({
    this.id = const Value.absent(),
    this.kana = const Value.absent(),
    this.correct = const Value.absent(),
    this.answeredAt = const Value.absent(),
  });
  KanaQuizAttemptsCompanion.insert({
    this.id = const Value.absent(),
    required String kana,
    required bool correct,
    required DateTime answeredAt,
  }) : kana = Value(kana),
       correct = Value(correct),
       answeredAt = Value(answeredAt);
  static Insertable<KanaQuizAttempt> custom({
    Expression<int>? id,
    Expression<String>? kana,
    Expression<bool>? correct,
    Expression<DateTime>? answeredAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kana != null) 'kana': kana,
      if (correct != null) 'correct': correct,
      if (answeredAt != null) 'answered_at': answeredAt,
    });
  }

  KanaQuizAttemptsCompanion copyWith({
    Value<int>? id,
    Value<String>? kana,
    Value<bool>? correct,
    Value<DateTime>? answeredAt,
  }) {
    return KanaQuizAttemptsCompanion(
      id: id ?? this.id,
      kana: kana ?? this.kana,
      correct: correct ?? this.correct,
      answeredAt: answeredAt ?? this.answeredAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kana.present) {
      map['kana'] = Variable<String>(kana.value);
    }
    if (correct.present) {
      map['correct'] = Variable<bool>(correct.value);
    }
    if (answeredAt.present) {
      map['answered_at'] = Variable<DateTime>(answeredAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KanaQuizAttemptsCompanion(')
          ..write('id: $id, ')
          ..write('kana: $kana, ')
          ..write('correct: $correct, ')
          ..write('answeredAt: $answeredAt')
          ..write(')'))
        .toString();
  }
}

class $WrittenKanjiTable extends WrittenKanji
    with TableInfo<$WrittenKanjiTable, WrittenKanjiRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WrittenKanjiTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kanjiMeta = const VerificationMeta('kanji');
  @override
  late final GeneratedColumn<String> kanji = GeneratedColumn<String>(
    'kanji',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countMeta = const VerificationMeta('count');
  @override
  late final GeneratedColumn<int> count = GeneratedColumn<int>(
    'count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lastWrittenAtMeta = const VerificationMeta(
    'lastWrittenAt',
  );
  @override
  late final GeneratedColumn<DateTime> lastWrittenAt =
      GeneratedColumn<DateTime>(
        'last_written_at',
        aliasedName,
        false,
        type: DriftSqlType.dateTime,
        requiredDuringInsert: true,
      );
  @override
  List<GeneratedColumn> get $columns => [kanji, count, lastWrittenAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'written_kanji';
  @override
  VerificationContext validateIntegrity(
    Insertable<WrittenKanjiRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kanji')) {
      context.handle(
        _kanjiMeta,
        kanji.isAcceptableOrUnknown(data['kanji']!, _kanjiMeta),
      );
    } else if (isInserting) {
      context.missing(_kanjiMeta);
    }
    if (data.containsKey('count')) {
      context.handle(
        _countMeta,
        count.isAcceptableOrUnknown(data['count']!, _countMeta),
      );
    } else if (isInserting) {
      context.missing(_countMeta);
    }
    if (data.containsKey('last_written_at')) {
      context.handle(
        _lastWrittenAtMeta,
        lastWrittenAt.isAcceptableOrUnknown(
          data['last_written_at']!,
          _lastWrittenAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_lastWrittenAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kanji};
  @override
  WrittenKanjiRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WrittenKanjiRow(
      kanji: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kanji'],
      )!,
      count: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}count'],
      )!,
      lastWrittenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}last_written_at'],
      )!,
    );
  }

  @override
  $WrittenKanjiTable createAlias(String alias) {
    return $WrittenKanjiTable(attachedDatabase, alias);
  }
}

class WrittenKanjiRow extends DataClass implements Insertable<WrittenKanjiRow> {
  final String kanji;
  final int count;
  final DateTime lastWrittenAt;
  const WrittenKanjiRow({
    required this.kanji,
    required this.count,
    required this.lastWrittenAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kanji'] = Variable<String>(kanji);
    map['count'] = Variable<int>(count);
    map['last_written_at'] = Variable<DateTime>(lastWrittenAt);
    return map;
  }

  WrittenKanjiCompanion toCompanion(bool nullToAbsent) {
    return WrittenKanjiCompanion(
      kanji: Value(kanji),
      count: Value(count),
      lastWrittenAt: Value(lastWrittenAt),
    );
  }

  factory WrittenKanjiRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WrittenKanjiRow(
      kanji: serializer.fromJson<String>(json['kanji']),
      count: serializer.fromJson<int>(json['count']),
      lastWrittenAt: serializer.fromJson<DateTime>(json['lastWrittenAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kanji': serializer.toJson<String>(kanji),
      'count': serializer.toJson<int>(count),
      'lastWrittenAt': serializer.toJson<DateTime>(lastWrittenAt),
    };
  }

  WrittenKanjiRow copyWith({
    String? kanji,
    int? count,
    DateTime? lastWrittenAt,
  }) => WrittenKanjiRow(
    kanji: kanji ?? this.kanji,
    count: count ?? this.count,
    lastWrittenAt: lastWrittenAt ?? this.lastWrittenAt,
  );
  WrittenKanjiRow copyWithCompanion(WrittenKanjiCompanion data) {
    return WrittenKanjiRow(
      kanji: data.kanji.present ? data.kanji.value : this.kanji,
      count: data.count.present ? data.count.value : this.count,
      lastWrittenAt: data.lastWrittenAt.present
          ? data.lastWrittenAt.value
          : this.lastWrittenAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WrittenKanjiRow(')
          ..write('kanji: $kanji, ')
          ..write('count: $count, ')
          ..write('lastWrittenAt: $lastWrittenAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(kanji, count, lastWrittenAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WrittenKanjiRow &&
          other.kanji == this.kanji &&
          other.count == this.count &&
          other.lastWrittenAt == this.lastWrittenAt);
}

class WrittenKanjiCompanion extends UpdateCompanion<WrittenKanjiRow> {
  final Value<String> kanji;
  final Value<int> count;
  final Value<DateTime> lastWrittenAt;
  final Value<int> rowid;
  const WrittenKanjiCompanion({
    this.kanji = const Value.absent(),
    this.count = const Value.absent(),
    this.lastWrittenAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WrittenKanjiCompanion.insert({
    required String kanji,
    required int count,
    required DateTime lastWrittenAt,
    this.rowid = const Value.absent(),
  }) : kanji = Value(kanji),
       count = Value(count),
       lastWrittenAt = Value(lastWrittenAt);
  static Insertable<WrittenKanjiRow> custom({
    Expression<String>? kanji,
    Expression<int>? count,
    Expression<DateTime>? lastWrittenAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kanji != null) 'kanji': kanji,
      if (count != null) 'count': count,
      if (lastWrittenAt != null) 'last_written_at': lastWrittenAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WrittenKanjiCompanion copyWith({
    Value<String>? kanji,
    Value<int>? count,
    Value<DateTime>? lastWrittenAt,
    Value<int>? rowid,
  }) {
    return WrittenKanjiCompanion(
      kanji: kanji ?? this.kanji,
      count: count ?? this.count,
      lastWrittenAt: lastWrittenAt ?? this.lastWrittenAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kanji.present) {
      map['kanji'] = Variable<String>(kanji.value);
    }
    if (count.present) {
      map['count'] = Variable<int>(count.value);
    }
    if (lastWrittenAt.present) {
      map['last_written_at'] = Variable<DateTime>(lastWrittenAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WrittenKanjiCompanion(')
          ..write('kanji: $kanji, ')
          ..write('count: $count, ')
          ..write('lastWrittenAt: $lastWrittenAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WrittenSentencesTable extends WrittenSentences
    with TableInfo<$WrittenSentencesTable, WrittenSentence> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WrittenSentencesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _bodyMeta = const VerificationMeta('body');
  @override
  late final GeneratedColumn<String> body = GeneratedColumn<String>(
    'body',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _savedAtMeta = const VerificationMeta(
    'savedAt',
  );
  @override
  late final GeneratedColumn<DateTime> savedAt = GeneratedColumn<DateTime>(
    'saved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, body, savedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'written_sentences';
  @override
  VerificationContext validateIntegrity(
    Insertable<WrittenSentence> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('body')) {
      context.handle(
        _bodyMeta,
        body.isAcceptableOrUnknown(data['body']!, _bodyMeta),
      );
    } else if (isInserting) {
      context.missing(_bodyMeta);
    }
    if (data.containsKey('saved_at')) {
      context.handle(
        _savedAtMeta,
        savedAt.isAcceptableOrUnknown(data['saved_at']!, _savedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_savedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WrittenSentence map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WrittenSentence(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      body: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}body'],
      )!,
      savedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}saved_at'],
      )!,
    );
  }

  @override
  $WrittenSentencesTable createAlias(String alias) {
    return $WrittenSentencesTable(attachedDatabase, alias);
  }
}

class WrittenSentence extends DataClass implements Insertable<WrittenSentence> {
  final int id;
  final String body;
  final DateTime savedAt;
  const WrittenSentence({
    required this.id,
    required this.body,
    required this.savedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['body'] = Variable<String>(body);
    map['saved_at'] = Variable<DateTime>(savedAt);
    return map;
  }

  WrittenSentencesCompanion toCompanion(bool nullToAbsent) {
    return WrittenSentencesCompanion(
      id: Value(id),
      body: Value(body),
      savedAt: Value(savedAt),
    );
  }

  factory WrittenSentence.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WrittenSentence(
      id: serializer.fromJson<int>(json['id']),
      body: serializer.fromJson<String>(json['body']),
      savedAt: serializer.fromJson<DateTime>(json['savedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'body': serializer.toJson<String>(body),
      'savedAt': serializer.toJson<DateTime>(savedAt),
    };
  }

  WrittenSentence copyWith({int? id, String? body, DateTime? savedAt}) =>
      WrittenSentence(
        id: id ?? this.id,
        body: body ?? this.body,
        savedAt: savedAt ?? this.savedAt,
      );
  WrittenSentence copyWithCompanion(WrittenSentencesCompanion data) {
    return WrittenSentence(
      id: data.id.present ? data.id.value : this.id,
      body: data.body.present ? data.body.value : this.body,
      savedAt: data.savedAt.present ? data.savedAt.value : this.savedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WrittenSentence(')
          ..write('id: $id, ')
          ..write('body: $body, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, body, savedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WrittenSentence &&
          other.id == this.id &&
          other.body == this.body &&
          other.savedAt == this.savedAt);
}

class WrittenSentencesCompanion extends UpdateCompanion<WrittenSentence> {
  final Value<int> id;
  final Value<String> body;
  final Value<DateTime> savedAt;
  const WrittenSentencesCompanion({
    this.id = const Value.absent(),
    this.body = const Value.absent(),
    this.savedAt = const Value.absent(),
  });
  WrittenSentencesCompanion.insert({
    this.id = const Value.absent(),
    required String body,
    required DateTime savedAt,
  }) : body = Value(body),
       savedAt = Value(savedAt);
  static Insertable<WrittenSentence> custom({
    Expression<int>? id,
    Expression<String>? body,
    Expression<DateTime>? savedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (body != null) 'body': body,
      if (savedAt != null) 'saved_at': savedAt,
    });
  }

  WrittenSentencesCompanion copyWith({
    Value<int>? id,
    Value<String>? body,
    Value<DateTime>? savedAt,
  }) {
    return WrittenSentencesCompanion(
      id: id ?? this.id,
      body: body ?? this.body,
      savedAt: savedAt ?? this.savedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (body.present) {
      map['body'] = Variable<String>(body.value);
    }
    if (savedAt.present) {
      map['saved_at'] = Variable<DateTime>(savedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WrittenSentencesCompanion(')
          ..write('id: $id, ')
          ..write('body: $body, ')
          ..write('savedAt: $savedAt')
          ..write(')'))
        .toString();
  }
}

class $StudyDaysTable extends StudyDays
    with TableInfo<$StudyDaysTable, StudyDayRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StudyDaysTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<DateTime> day = GeneratedColumn<DateTime>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [day];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'study_days';
  @override
  VerificationContext validateIntegrity(
    Insertable<StudyDayRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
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
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  StudyDayRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StudyDayRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}day'],
      )!,
    );
  }

  @override
  $StudyDaysTable createAlias(String alias) {
    return $StudyDaysTable(attachedDatabase, alias);
  }
}

class StudyDayRow extends DataClass implements Insertable<StudyDayRow> {
  final DateTime day;
  const StudyDayRow({required this.day});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<DateTime>(day);
    return map;
  }

  StudyDaysCompanion toCompanion(bool nullToAbsent) {
    return StudyDaysCompanion(day: Value(day));
  }

  factory StudyDayRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StudyDayRow(day: serializer.fromJson<DateTime>(json['day']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'day': serializer.toJson<DateTime>(day)};
  }

  StudyDayRow copyWith({DateTime? day}) => StudyDayRow(day: day ?? this.day);
  StudyDayRow copyWithCompanion(StudyDaysCompanion data) {
    return StudyDayRow(day: data.day.present ? data.day.value : this.day);
  }

  @override
  String toString() {
    return (StringBuffer('StudyDayRow(')
          ..write('day: $day')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => day.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) || (other is StudyDayRow && other.day == this.day);
}

class StudyDaysCompanion extends UpdateCompanion<StudyDayRow> {
  final Value<DateTime> day;
  final Value<int> rowid;
  const StudyDaysCompanion({
    this.day = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  StudyDaysCompanion.insert({
    required DateTime day,
    this.rowid = const Value.absent(),
  }) : day = Value(day);
  static Insertable<StudyDayRow> custom({
    Expression<DateTime>? day,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (rowid != null) 'rowid': rowid,
    });
  }

  StudyDaysCompanion copyWith({Value<DateTime>? day, Value<int>? rowid}) {
    return StudyDaysCompanion(day: day ?? this.day, rowid: rowid ?? this.rowid);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<DateTime>(day.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StudyDaysCompanion(')
          ..write('day: $day, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DecksTable decks = $DecksTable(this);
  late final $CardsTable cards = $CardsTable(this);
  late final $ReviewsTable reviews = $ReviewsTable(this);
  late final $LessonsTable lessons = $LessonsTable(this);
  late final $LessonWordsTable lessonWords = $LessonWordsTable(this);
  late final $CompletedLessonsTable completedLessons = $CompletedLessonsTable(
    this,
  );
  late final $KanaQuizAttemptsTable kanaQuizAttempts = $KanaQuizAttemptsTable(
    this,
  );
  late final $WrittenKanjiTable writtenKanji = $WrittenKanjiTable(this);
  late final $WrittenSentencesTable writtenSentences = $WrittenSentencesTable(
    this,
  );
  late final $StudyDaysTable studyDays = $StudyDaysTable(this);
  late final Index reviewsCardId = Index(
    'reviews_card_id',
    'CREATE INDEX reviews_card_id ON reviews (card_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    decks,
    cards,
    reviews,
    lessons,
    lessonWords,
    completedLessons,
    kanaQuizAttempts,
    writtenKanji,
    writtenSentences,
    studyDays,
    reviewsCardId,
  ];
}

typedef $$DecksTableCreateCompanionBuilder = DecksCompanion Function({
  Value<int> id,
  required String name,
  required DeckLanguage language,
  required DateTime createdAt,
  Value<int> newCardsPerDay,
  Value<String?> catalogId,
});
typedef $$DecksTableUpdateCompanionBuilder = DecksCompanion Function({
  Value<int> id,
  Value<String> name,
  Value<DeckLanguage> language,
  Value<DateTime> createdAt,
  Value<int> newCardsPerDay,
  Value<String?> catalogId,
});

final class $$DecksTableReferences
    extends BaseReferences<_$AppDatabase, $DecksTable, Deck> {
  $$DecksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CardsTable, List<Card>> _cardsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cards,
    aliasName: 'decks__id__cards__deck_id',
  );

  $$CardsTableProcessedTableManager get cardsRefs {
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_cardsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DecksTableFilterComposer extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeckLanguage, DeckLanguage, String>
  get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newCardsPerDay => $composableBuilder(
    column: $table.newCardsPerDay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get catalogId => $composableBuilder(
    column: $table.catalogId,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> cardsRefs(
    Expression<bool> Function($$CardsTableFilterComposer f) f,
  ) {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecksTableOrderingComposer
    extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newCardsPerDay => $composableBuilder(
    column: $table.newCardsPerDay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get catalogId => $composableBuilder(
    column: $table.catalogId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DecksTableAnnotationComposer
    extends Composer<_$AppDatabase, $DecksTable> {
  $$DecksTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<DeckLanguage, String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get newCardsPerDay => $composableBuilder(
    column: $table.newCardsPerDay,
    builder: (column) => column,
  );

  GeneratedColumn<String> get catalogId =>
      $composableBuilder(column: $table.catalogId, builder: (column) => column);

  Expression<T> cardsRefs<T extends Object>(
    Expression<T> Function($$CardsTableAnnotationComposer a) f,
  ) {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.deckId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DecksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DecksTable,
          Deck,
          $$DecksTableFilterComposer,
          $$DecksTableOrderingComposer,
          $$DecksTableAnnotationComposer,
          $$DecksTableCreateCompanionBuilder,
          $$DecksTableUpdateCompanionBuilder,
          (Deck, $$DecksTableReferences),
          Deck,
          PrefetchHooks Function({bool cardsRefs})
        > {
  $$DecksTableTableManager(_$AppDatabase db, $DecksTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DecksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DecksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DecksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DeckLanguage> language = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> newCardsPerDay = const Value.absent(),
                Value<String?> catalogId = const Value.absent(),
              }) => DecksCompanion(
                id: id,
                name: name,
                language: language,
                createdAt: createdAt,
                newCardsPerDay: newCardsPerDay,
                catalogId: catalogId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DeckLanguage language,
                required DateTime createdAt,
                Value<int> newCardsPerDay = const Value.absent(),
                Value<String?> catalogId = const Value.absent(),
              }) => DecksCompanion.insert(
                id: id,
                name: name,
                language: language,
                createdAt: createdAt,
                newCardsPerDay: newCardsPerDay,
                catalogId: catalogId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecksTable, Deck>(table),
                  $$DecksTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (cardsRefs) db.cards],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (cardsRefs)
                    await $_getPrefetchedDataByColumns<
                      Deck,
                      $DecksTable,
                      Card,
                      $CardsTable
                    >(
                      currentTable: table,
                      referencedTable: $$DecksTableReferences._cardsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$DecksTableReferences(db, table, p0).cardsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'deck_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$DecksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DecksTable,
      Deck,
      $$DecksTableFilterComposer,
      $$DecksTableOrderingComposer,
      $$DecksTableAnnotationComposer,
      $$DecksTableCreateCompanionBuilder,
      $$DecksTableUpdateCompanionBuilder,
      (Deck, $$DecksTableReferences),
      Deck,
      PrefetchHooks Function({bool cardsRefs})
    >;
typedef $$CardsTableCreateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  required int deckId,
  required String front,
  required String back,
  Value<String?> reading,
  required DateTime createdAt,
});
typedef $$CardsTableUpdateCompanionBuilder = CardsCompanion Function({
  Value<int> id,
  Value<int> deckId,
  Value<String> front,
  Value<String> back,
  Value<String?> reading,
  Value<DateTime> createdAt,
});

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, Card> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DecksTable _deckIdTable(_$AppDatabase db) =>
      db.decks.createAlias('cards__deck_id__decks__id');

  $$DecksTableProcessedTableManager get deckId {
    final $_column = $_itemColumn<int>('deck_id')!;

    final manager = $$DecksTableTableManager(
      $_db,
      $_db.decks,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_deckIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$ReviewsTable, List<Review>> _reviewsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.reviews,
    aliasName: 'cards__id__reviews__card_id',
  );

  $$ReviewsTableProcessedTableManager get reviewsRefs {
    final manager = $$ReviewsTableTableManager(
      $_db,
      $_db.reviews,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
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
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get front => $composableBuilder(
    column: $table.front,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get back => $composableBuilder(
    column: $table.back,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DecksTableFilterComposer get deckId {
    final $$DecksTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableFilterComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> reviewsRefs(
    Expression<bool> Function($$ReviewsTableFilterComposer f) f,
  ) {
    final $$ReviewsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviews,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewsTableFilterComposer(
            $db: $db,
            $table: $db.reviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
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
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get front => $composableBuilder(
    column: $table.front,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get back => $composableBuilder(
    column: $table.back,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reading => $composableBuilder(
    column: $table.reading,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DecksTableOrderingComposer get deckId {
    final $$DecksTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableOrderingComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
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

  GeneratedColumn<String> get front =>
      $composableBuilder(column: $table.front, builder: (column) => column);

  GeneratedColumn<String> get back =>
      $composableBuilder(column: $table.back, builder: (column) => column);

  GeneratedColumn<String> get reading =>
      $composableBuilder(column: $table.reading, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DecksTableAnnotationComposer get deckId {
    final $$DecksTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.deckId,
      referencedTable: $db.decks,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DecksTableAnnotationComposer(
            $db: $db,
            $table: $db.decks,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> reviewsRefs<T extends Object>(
    Expression<T> Function($$ReviewsTableAnnotationComposer a) f,
  ) {
    final $$ReviewsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviews,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviews,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$CardsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CardsTable,
          Card,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (Card, $$CardsTableReferences),
          Card,
          PrefetchHooks Function({bool deckId, bool reviewsRefs})
        > {
  $$CardsTableTableManager(_$AppDatabase db, $CardsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CardsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CardsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CardsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> deckId = const Value.absent(),
                Value<String> front = const Value.absent(),
                Value<String> back = const Value.absent(),
                Value<String?> reading = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                deckId: deckId,
                front: front,
                back: back,
                reading: reading,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int deckId,
                required String front,
                required String back,
                Value<String?> reading = const Value.absent(),
                required DateTime createdAt,
              }) => CardsCompanion.insert(
                id: id,
                deckId: deckId,
                front: front,
                back: back,
                reading: reading,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, Card>(table),
                  $$CardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deckId = false, reviewsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (reviewsRefs) db.reviews],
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
                    if (deckId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.deckId,
                        referencedTable: $$CardsTableReferences._deckIdTable(
                          db,
                        ),
                        referencedColumn: $$CardsTableReferences
                            ._deckIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reviewsRefs)
                    await $_getPrefetchedDataByColumns<
                      Card,
                      $CardsTable,
                      Review,
                      $ReviewsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CardsTableReferences._reviewsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$CardsTableReferences(db, table, p0).reviewsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'card_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$CardsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CardsTable,
      Card,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (Card, $$CardsTableReferences),
      Card,
      PrefetchHooks Function({bool deckId, bool reviewsRefs})
    >;
typedef $$ReviewsTableCreateCompanionBuilder = ReviewsCompanion Function({
  Value<int> id,
  required int cardId,
  required Grade grade,
  Value<bool> isPractice,
  required DateTime reviewedAt,
});
typedef $$ReviewsTableUpdateCompanionBuilder = ReviewsCompanion Function({
  Value<int> id,
  Value<int> cardId,
  Value<Grade> grade,
  Value<bool> isPractice,
  Value<DateTime> reviewedAt,
});

final class $$ReviewsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewsTable, Review> {
  $$ReviewsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('reviews__card_id__cards__id');

  $$CardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<int>('card_id')!;

    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_cardIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ReviewsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<Grade, Grade, String> get grade =>
      $composableBuilder(
        column: $table.grade,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get isPractice => $composableBuilder(
    column: $table.isPractice,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnFilters(column),
  );

  $$CardsTableFilterComposer get cardId {
    final $$CardsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableFilterComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableOrderingComposer({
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

  ColumnOrderings<String> get grade => $composableBuilder(
    column: $table.grade,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPractice => $composableBuilder(
    column: $table.isPractice,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$CardsTableOrderingComposer get cardId {
    final $$CardsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableOrderingComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewsTable> {
  $$ReviewsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Grade, String> get grade =>
      $composableBuilder(column: $table.grade, builder: (column) => column);

  GeneratedColumn<bool> get isPractice => $composableBuilder(
    column: $table.isPractice,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => column,
  );

  $$CardsTableAnnotationComposer get cardId {
    final $$CardsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.cardId,
      referencedTable: $db.cards,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$CardsTableAnnotationComposer(
            $db: $db,
            $table: $db.cards,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ReviewsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewsTable,
          Review,
          $$ReviewsTableFilterComposer,
          $$ReviewsTableOrderingComposer,
          $$ReviewsTableAnnotationComposer,
          $$ReviewsTableCreateCompanionBuilder,
          $$ReviewsTableUpdateCompanionBuilder,
          (Review, $$ReviewsTableReferences),
          Review,
          PrefetchHooks Function({bool cardId})
        > {
  $$ReviewsTableTableManager(_$AppDatabase db, $ReviewsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> cardId = const Value.absent(),
                Value<Grade> grade = const Value.absent(),
                Value<bool> isPractice = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
              }) => ReviewsCompanion(
                id: id,
                cardId: cardId,
                grade: grade,
                isPractice: isPractice,
                reviewedAt: reviewedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int cardId,
                required Grade grade,
                Value<bool> isPractice = const Value.absent(),
                required DateTime reviewedAt,
              }) => ReviewsCompanion.insert(
                id: id,
                cardId: cardId,
                grade: grade,
                isPractice: isPractice,
                reviewedAt: reviewedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewsTable, Review>(table),
                  $$ReviewsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({cardId = false}) {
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
                    if (cardId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.cardId,
                        referencedTable: $$ReviewsTableReferences._cardIdTable(
                          db,
                        ),
                        referencedColumn: $$ReviewsTableReferences
                            ._cardIdTable(db)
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

typedef $$ReviewsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewsTable,
      Review,
      $$ReviewsTableFilterComposer,
      $$ReviewsTableOrderingComposer,
      $$ReviewsTableAnnotationComposer,
      $$ReviewsTableCreateCompanionBuilder,
      $$ReviewsTableUpdateCompanionBuilder,
      (Review, $$ReviewsTableReferences),
      Review,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$LessonsTableCreateCompanionBuilder = LessonsCompanion Function({
  Value<int> id,
  required String title,
  required String language,
  required DateTime createdAt,
});
typedef $$LessonsTableUpdateCompanionBuilder = LessonsCompanion Function({
  Value<int> id,
  Value<String> title,
  Value<String> language,
  Value<DateTime> createdAt,
});

final class $$LessonsTableReferences
    extends BaseReferences<_$AppDatabase, $LessonsTable, ImportedLesson> {
  $$LessonsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$LessonWordsTable, List<ImportedLessonWord>>
  _lessonWordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.lessonWords,
    aliasName: 'lessons__id__lesson_words__lesson_id',
  );

  $$LessonWordsTableProcessedTableManager get lessonWordsRefs {
    final manager = $$LessonWordsTableTableManager(
      $_db,
      $_db.lessonWords,
    ).filter((f) => f.lessonId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_lessonWordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$LessonsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableFilterComposer({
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

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> lessonWordsRefs(
    Expression<bool> Function($$LessonWordsTableFilterComposer f) f,
  ) {
    final $$LessonWordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonWords,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonWordsTableFilterComposer(
            $db: $db,
            $table: $db.lessonWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LessonsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableOrderingComposer({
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

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get language => $composableBuilder(
    column: $table.language,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LessonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonsTable> {
  $$LessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get language =>
      $composableBuilder(column: $table.language, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  Expression<T> lessonWordsRefs<T extends Object>(
    Expression<T> Function($$LessonWordsTableAnnotationComposer a) f,
  ) {
    final $$LessonWordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.lessonWords,
      getReferencedColumn: (t) => t.lessonId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonWordsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessonWords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$LessonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonsTable,
          ImportedLesson,
          $$LessonsTableFilterComposer,
          $$LessonsTableOrderingComposer,
          $$LessonsTableAnnotationComposer,
          $$LessonsTableCreateCompanionBuilder,
          $$LessonsTableUpdateCompanionBuilder,
          (ImportedLesson, $$LessonsTableReferences),
          ImportedLesson,
          PrefetchHooks Function({bool lessonWordsRefs})
        > {
  $$LessonsTableTableManager(_$AppDatabase db, $LessonsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> language = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => LessonsCompanion(
                id: id,
                title: title,
                language: language,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String title,
                required String language,
                required DateTime createdAt,
              }) => LessonsCompanion.insert(
                id: id,
                title: title,
                language: language,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonsTable, ImportedLesson>(table),
                  $$LessonsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonWordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (lessonWordsRefs) db.lessonWords],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (lessonWordsRefs)
                    await $_getPrefetchedDataByColumns<
                      ImportedLesson,
                      $LessonsTable,
                      ImportedLessonWord,
                      $LessonWordsTable
                    >(
                      currentTable: table,
                      referencedTable: $$LessonsTableReferences
                          ._lessonWordsRefsTable(db),
                      managerFromTypedResult: (p0) => $$LessonsTableReferences(
                        db,
                        table,
                        p0,
                      ).lessonWordsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'lesson_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$LessonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonsTable,
      ImportedLesson,
      $$LessonsTableFilterComposer,
      $$LessonsTableOrderingComposer,
      $$LessonsTableAnnotationComposer,
      $$LessonsTableCreateCompanionBuilder,
      $$LessonsTableUpdateCompanionBuilder,
      (ImportedLesson, $$LessonsTableReferences),
      ImportedLesson,
      PrefetchHooks Function({bool lessonWordsRefs})
    >;
typedef $$LessonWordsTableCreateCompanionBuilder =
    LessonWordsCompanion Function({
      Value<int> id,
      required int lessonId,
      required int position,
      required String writing,
      required String kana,
      required String translation,
      Value<String?> example,
      Value<String?> exampleTranslation,
    });
typedef $$LessonWordsTableUpdateCompanionBuilder =
    LessonWordsCompanion Function({
      Value<int> id,
      Value<int> lessonId,
      Value<int> position,
      Value<String> writing,
      Value<String> kana,
      Value<String> translation,
      Value<String?> example,
      Value<String?> exampleTranslation,
    });

final class $$LessonWordsTableReferences
    extends
        BaseReferences<_$AppDatabase, $LessonWordsTable, ImportedLessonWord> {
  $$LessonWordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $LessonsTable _lessonIdTable(_$AppDatabase db) =>
      db.lessons.createAlias('lesson_words__lesson_id__lessons__id');

  $$LessonsTableProcessedTableManager get lessonId {
    final $_column = $_itemColumn<int>('lesson_id')!;

    final manager = $$LessonsTableTableManager(
      $_db,
      $_db.lessons,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_lessonIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$LessonWordsTableFilterComposer
    extends Composer<_$AppDatabase, $LessonWordsTable> {
  $$LessonWordsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get writing => $composableBuilder(
    column: $table.writing,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get kana => $composableBuilder(
    column: $table.kana,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleTranslation => $composableBuilder(
    column: $table.exampleTranslation,
    builder: (column) => ColumnFilters(column),
  );

  $$LessonsTableFilterComposer get lessonId {
    final $$LessonsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableFilterComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonWordsTableOrderingComposer
    extends Composer<_$AppDatabase, $LessonWordsTable> {
  $$LessonWordsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get writing => $composableBuilder(
    column: $table.writing,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get kana => $composableBuilder(
    column: $table.kana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get example => $composableBuilder(
    column: $table.example,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleTranslation => $composableBuilder(
    column: $table.exampleTranslation,
    builder: (column) => ColumnOrderings(column),
  );

  $$LessonsTableOrderingComposer get lessonId {
    final $$LessonsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableOrderingComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonWordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LessonWordsTable> {
  $$LessonWordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get writing =>
      $composableBuilder(column: $table.writing, builder: (column) => column);

  GeneratedColumn<String> get kana =>
      $composableBuilder(column: $table.kana, builder: (column) => column);

  GeneratedColumn<String> get translation => $composableBuilder(
    column: $table.translation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get example =>
      $composableBuilder(column: $table.example, builder: (column) => column);

  GeneratedColumn<String> get exampleTranslation => $composableBuilder(
    column: $table.exampleTranslation,
    builder: (column) => column,
  );

  $$LessonsTableAnnotationComposer get lessonId {
    final $$LessonsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.lessonId,
      referencedTable: $db.lessons,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$LessonsTableAnnotationComposer(
            $db: $db,
            $table: $db.lessons,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$LessonWordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LessonWordsTable,
          ImportedLessonWord,
          $$LessonWordsTableFilterComposer,
          $$LessonWordsTableOrderingComposer,
          $$LessonWordsTableAnnotationComposer,
          $$LessonWordsTableCreateCompanionBuilder,
          $$LessonWordsTableUpdateCompanionBuilder,
          (ImportedLessonWord, $$LessonWordsTableReferences),
          ImportedLessonWord,
          PrefetchHooks Function({bool lessonId})
        > {
  $$LessonWordsTableTableManager(_$AppDatabase db, $LessonWordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LessonWordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LessonWordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LessonWordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> lessonId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> writing = const Value.absent(),
                Value<String> kana = const Value.absent(),
                Value<String> translation = const Value.absent(),
                Value<String?> example = const Value.absent(),
                Value<String?> exampleTranslation = const Value.absent(),
              }) => LessonWordsCompanion(
                id: id,
                lessonId: lessonId,
                position: position,
                writing: writing,
                kana: kana,
                translation: translation,
                example: example,
                exampleTranslation: exampleTranslation,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int lessonId,
                required int position,
                required String writing,
                required String kana,
                required String translation,
                Value<String?> example = const Value.absent(),
                Value<String?> exampleTranslation = const Value.absent(),
              }) => LessonWordsCompanion.insert(
                id: id,
                lessonId: lessonId,
                position: position,
                writing: writing,
                kana: kana,
                translation: translation,
                example: example,
                exampleTranslation: exampleTranslation,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LessonWordsTable, ImportedLessonWord>(table),
                  $$LessonWordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({lessonId = false}) {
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
                    if (lessonId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.lessonId,
                        referencedTable: $$LessonWordsTableReferences
                            ._lessonIdTable(db),
                        referencedColumn: $$LessonWordsTableReferences
                            ._lessonIdTable(db)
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

typedef $$LessonWordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LessonWordsTable,
      ImportedLessonWord,
      $$LessonWordsTableFilterComposer,
      $$LessonWordsTableOrderingComposer,
      $$LessonWordsTableAnnotationComposer,
      $$LessonWordsTableCreateCompanionBuilder,
      $$LessonWordsTableUpdateCompanionBuilder,
      (ImportedLessonWord, $$LessonWordsTableReferences),
      ImportedLessonWord,
      PrefetchHooks Function({bool lessonId})
    >;
typedef $$CompletedLessonsTableCreateCompanionBuilder =
    CompletedLessonsCompanion Function({
      required String lessonKey,
      required DateTime completedAt,
      Value<int> rowid,
    });
typedef $$CompletedLessonsTableUpdateCompanionBuilder =
    CompletedLessonsCompanion Function({
      Value<String> lessonKey,
      Value<DateTime> completedAt,
      Value<int> rowid,
    });

class $$CompletedLessonsTableFilterComposer
    extends Composer<_$AppDatabase, $CompletedLessonsTable> {
  $$CompletedLessonsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get lessonKey => $composableBuilder(
    column: $table.lessonKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CompletedLessonsTableOrderingComposer
    extends Composer<_$AppDatabase, $CompletedLessonsTable> {
  $$CompletedLessonsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get lessonKey => $composableBuilder(
    column: $table.lessonKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CompletedLessonsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CompletedLessonsTable> {
  $$CompletedLessonsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get lessonKey =>
      $composableBuilder(column: $table.lessonKey, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );
}

class $$CompletedLessonsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CompletedLessonsTable,
          CompletedLesson,
          $$CompletedLessonsTableFilterComposer,
          $$CompletedLessonsTableOrderingComposer,
          $$CompletedLessonsTableAnnotationComposer,
          $$CompletedLessonsTableCreateCompanionBuilder,
          $$CompletedLessonsTableUpdateCompanionBuilder,
          (
            CompletedLesson,
            BaseReferences<
              _$AppDatabase,
              $CompletedLessonsTable,
              CompletedLesson
            >,
          ),
          CompletedLesson,
          PrefetchHooks Function()
        > {
  $$CompletedLessonsTableTableManager(
    _$AppDatabase db,
    $CompletedLessonsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CompletedLessonsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CompletedLessonsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CompletedLessonsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> lessonKey = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CompletedLessonsCompanion(
                lessonKey: lessonKey,
                completedAt: completedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String lessonKey,
                required DateTime completedAt,
                Value<int> rowid = const Value.absent(),
              }) => CompletedLessonsCompanion.insert(
                lessonKey: lessonKey,
                completedAt: completedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CompletedLessonsTable, CompletedLesson>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CompletedLessonsTable,
                    CompletedLesson
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CompletedLessonsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CompletedLessonsTable,
      CompletedLesson,
      $$CompletedLessonsTableFilterComposer,
      $$CompletedLessonsTableOrderingComposer,
      $$CompletedLessonsTableAnnotationComposer,
      $$CompletedLessonsTableCreateCompanionBuilder,
      $$CompletedLessonsTableUpdateCompanionBuilder,
      (
        CompletedLesson,
        BaseReferences<_$AppDatabase, $CompletedLessonsTable, CompletedLesson>,
      ),
      CompletedLesson,
      PrefetchHooks Function()
    >;
typedef $$KanaQuizAttemptsTableCreateCompanionBuilder =
    KanaQuizAttemptsCompanion Function({
      Value<int> id,
      required String kana,
      required bool correct,
      required DateTime answeredAt,
    });
typedef $$KanaQuizAttemptsTableUpdateCompanionBuilder =
    KanaQuizAttemptsCompanion Function({
      Value<int> id,
      Value<String> kana,
      Value<bool> correct,
      Value<DateTime> answeredAt,
    });

class $$KanaQuizAttemptsTableFilterComposer
    extends Composer<_$AppDatabase, $KanaQuizAttemptsTable> {
  $$KanaQuizAttemptsTableFilterComposer({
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

  ColumnFilters<String> get kana => $composableBuilder(
    column: $table.kana,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KanaQuizAttemptsTableOrderingComposer
    extends Composer<_$AppDatabase, $KanaQuizAttemptsTable> {
  $$KanaQuizAttemptsTableOrderingComposer({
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

  ColumnOrderings<String> get kana => $composableBuilder(
    column: $table.kana,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get correct => $composableBuilder(
    column: $table.correct,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KanaQuizAttemptsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KanaQuizAttemptsTable> {
  $$KanaQuizAttemptsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kana =>
      $composableBuilder(column: $table.kana, builder: (column) => column);

  GeneratedColumn<bool> get correct =>
      $composableBuilder(column: $table.correct, builder: (column) => column);

  GeneratedColumn<DateTime> get answeredAt => $composableBuilder(
    column: $table.answeredAt,
    builder: (column) => column,
  );
}

class $$KanaQuizAttemptsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KanaQuizAttemptsTable,
          KanaQuizAttempt,
          $$KanaQuizAttemptsTableFilterComposer,
          $$KanaQuizAttemptsTableOrderingComposer,
          $$KanaQuizAttemptsTableAnnotationComposer,
          $$KanaQuizAttemptsTableCreateCompanionBuilder,
          $$KanaQuizAttemptsTableUpdateCompanionBuilder,
          (
            KanaQuizAttempt,
            BaseReferences<
              _$AppDatabase,
              $KanaQuizAttemptsTable,
              KanaQuizAttempt
            >,
          ),
          KanaQuizAttempt,
          PrefetchHooks Function()
        > {
  $$KanaQuizAttemptsTableTableManager(
    _$AppDatabase db,
    $KanaQuizAttemptsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KanaQuizAttemptsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KanaQuizAttemptsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KanaQuizAttemptsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> kana = const Value.absent(),
                Value<bool> correct = const Value.absent(),
                Value<DateTime> answeredAt = const Value.absent(),
              }) => KanaQuizAttemptsCompanion(
                id: id,
                kana: kana,
                correct: correct,
                answeredAt: answeredAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String kana,
                required bool correct,
                required DateTime answeredAt,
              }) => KanaQuizAttemptsCompanion.insert(
                id: id,
                kana: kana,
                correct: correct,
                answeredAt: answeredAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KanaQuizAttemptsTable, KanaQuizAttempt>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $KanaQuizAttemptsTable,
                    KanaQuizAttempt
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KanaQuizAttemptsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KanaQuizAttemptsTable,
      KanaQuizAttempt,
      $$KanaQuizAttemptsTableFilterComposer,
      $$KanaQuizAttemptsTableOrderingComposer,
      $$KanaQuizAttemptsTableAnnotationComposer,
      $$KanaQuizAttemptsTableCreateCompanionBuilder,
      $$KanaQuizAttemptsTableUpdateCompanionBuilder,
      (
        KanaQuizAttempt,
        BaseReferences<_$AppDatabase, $KanaQuizAttemptsTable, KanaQuizAttempt>,
      ),
      KanaQuizAttempt,
      PrefetchHooks Function()
    >;
typedef $$WrittenKanjiTableCreateCompanionBuilder =
    WrittenKanjiCompanion Function({
      required String kanji,
      required int count,
      required DateTime lastWrittenAt,
      Value<int> rowid,
    });
typedef $$WrittenKanjiTableUpdateCompanionBuilder =
    WrittenKanjiCompanion Function({
      Value<String> kanji,
      Value<int> count,
      Value<DateTime> lastWrittenAt,
      Value<int> rowid,
    });

class $$WrittenKanjiTableFilterComposer
    extends Composer<_$AppDatabase, $WrittenKanjiTable> {
  $$WrittenKanjiTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kanji => $composableBuilder(
    column: $table.kanji,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get lastWrittenAt => $composableBuilder(
    column: $table.lastWrittenAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WrittenKanjiTableOrderingComposer
    extends Composer<_$AppDatabase, $WrittenKanjiTable> {
  $$WrittenKanjiTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kanji => $composableBuilder(
    column: $table.kanji,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get count => $composableBuilder(
    column: $table.count,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get lastWrittenAt => $composableBuilder(
    column: $table.lastWrittenAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WrittenKanjiTableAnnotationComposer
    extends Composer<_$AppDatabase, $WrittenKanjiTable> {
  $$WrittenKanjiTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kanji =>
      $composableBuilder(column: $table.kanji, builder: (column) => column);

  GeneratedColumn<int> get count =>
      $composableBuilder(column: $table.count, builder: (column) => column);

  GeneratedColumn<DateTime> get lastWrittenAt => $composableBuilder(
    column: $table.lastWrittenAt,
    builder: (column) => column,
  );
}

class $$WrittenKanjiTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WrittenKanjiTable,
          WrittenKanjiRow,
          $$WrittenKanjiTableFilterComposer,
          $$WrittenKanjiTableOrderingComposer,
          $$WrittenKanjiTableAnnotationComposer,
          $$WrittenKanjiTableCreateCompanionBuilder,
          $$WrittenKanjiTableUpdateCompanionBuilder,
          (
            WrittenKanjiRow,
            BaseReferences<_$AppDatabase, $WrittenKanjiTable, WrittenKanjiRow>,
          ),
          WrittenKanjiRow,
          PrefetchHooks Function()
        > {
  $$WrittenKanjiTableTableManager(_$AppDatabase db, $WrittenKanjiTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WrittenKanjiTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WrittenKanjiTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WrittenKanjiTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kanji = const Value.absent(),
                Value<int> count = const Value.absent(),
                Value<DateTime> lastWrittenAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WrittenKanjiCompanion(
                kanji: kanji,
                count: count,
                lastWrittenAt: lastWrittenAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kanji,
                required int count,
                required DateTime lastWrittenAt,
                Value<int> rowid = const Value.absent(),
              }) => WrittenKanjiCompanion.insert(
                kanji: kanji,
                count: count,
                lastWrittenAt: lastWrittenAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WrittenKanjiTable, WrittenKanjiRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WrittenKanjiTable,
                    WrittenKanjiRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WrittenKanjiTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WrittenKanjiTable,
      WrittenKanjiRow,
      $$WrittenKanjiTableFilterComposer,
      $$WrittenKanjiTableOrderingComposer,
      $$WrittenKanjiTableAnnotationComposer,
      $$WrittenKanjiTableCreateCompanionBuilder,
      $$WrittenKanjiTableUpdateCompanionBuilder,
      (
        WrittenKanjiRow,
        BaseReferences<_$AppDatabase, $WrittenKanjiTable, WrittenKanjiRow>,
      ),
      WrittenKanjiRow,
      PrefetchHooks Function()
    >;
typedef $$WrittenSentencesTableCreateCompanionBuilder =
    WrittenSentencesCompanion Function({
      Value<int> id,
      required String body,
      required DateTime savedAt,
    });
typedef $$WrittenSentencesTableUpdateCompanionBuilder =
    WrittenSentencesCompanion Function({
      Value<int> id,
      Value<String> body,
      Value<DateTime> savedAt,
    });

class $$WrittenSentencesTableFilterComposer
    extends Composer<_$AppDatabase, $WrittenSentencesTable> {
  $$WrittenSentencesTableFilterComposer({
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

  ColumnFilters<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WrittenSentencesTableOrderingComposer
    extends Composer<_$AppDatabase, $WrittenSentencesTable> {
  $$WrittenSentencesTableOrderingComposer({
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

  ColumnOrderings<String> get body => $composableBuilder(
    column: $table.body,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get savedAt => $composableBuilder(
    column: $table.savedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WrittenSentencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WrittenSentencesTable> {
  $$WrittenSentencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get body =>
      $composableBuilder(column: $table.body, builder: (column) => column);

  GeneratedColumn<DateTime> get savedAt =>
      $composableBuilder(column: $table.savedAt, builder: (column) => column);
}

class $$WrittenSentencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WrittenSentencesTable,
          WrittenSentence,
          $$WrittenSentencesTableFilterComposer,
          $$WrittenSentencesTableOrderingComposer,
          $$WrittenSentencesTableAnnotationComposer,
          $$WrittenSentencesTableCreateCompanionBuilder,
          $$WrittenSentencesTableUpdateCompanionBuilder,
          (
            WrittenSentence,
            BaseReferences<
              _$AppDatabase,
              $WrittenSentencesTable,
              WrittenSentence
            >,
          ),
          WrittenSentence,
          PrefetchHooks Function()
        > {
  $$WrittenSentencesTableTableManager(
    _$AppDatabase db,
    $WrittenSentencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WrittenSentencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WrittenSentencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WrittenSentencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> body = const Value.absent(),
            Value<DateTime> savedAt = const Value.absent(),
          }) => WrittenSentencesCompanion(id: id, body: body, savedAt: savedAt),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String body,
                required DateTime savedAt,
              }) => WrittenSentencesCompanion.insert(
                id: id,
                body: body,
                savedAt: savedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WrittenSentencesTable, WrittenSentence>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WrittenSentencesTable,
                    WrittenSentence
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WrittenSentencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WrittenSentencesTable,
      WrittenSentence,
      $$WrittenSentencesTableFilterComposer,
      $$WrittenSentencesTableOrderingComposer,
      $$WrittenSentencesTableAnnotationComposer,
      $$WrittenSentencesTableCreateCompanionBuilder,
      $$WrittenSentencesTableUpdateCompanionBuilder,
      (
        WrittenSentence,
        BaseReferences<_$AppDatabase, $WrittenSentencesTable, WrittenSentence>,
      ),
      WrittenSentence,
      PrefetchHooks Function()
    >;
typedef $$StudyDaysTableCreateCompanionBuilder = StudyDaysCompanion Function({
  required DateTime day,
  Value<int> rowid,
});
typedef $$StudyDaysTableUpdateCompanionBuilder = StudyDaysCompanion Function({
  Value<DateTime> day,
  Value<int> rowid,
});

class $$StudyDaysTableFilterComposer
    extends Composer<_$AppDatabase, $StudyDaysTable> {
  $$StudyDaysTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );
}

class $$StudyDaysTableOrderingComposer
    extends Composer<_$AppDatabase, $StudyDaysTable> {
  $$StudyDaysTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<DateTime> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$StudyDaysTableAnnotationComposer
    extends Composer<_$AppDatabase, $StudyDaysTable> {
  $$StudyDaysTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<DateTime> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);
}

class $$StudyDaysTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StudyDaysTable,
          StudyDayRow,
          $$StudyDaysTableFilterComposer,
          $$StudyDaysTableOrderingComposer,
          $$StudyDaysTableAnnotationComposer,
          $$StudyDaysTableCreateCompanionBuilder,
          $$StudyDaysTableUpdateCompanionBuilder,
          (
            StudyDayRow,
            BaseReferences<_$AppDatabase, $StudyDaysTable, StudyDayRow>,
          ),
          StudyDayRow,
          PrefetchHooks Function()
        > {
  $$StudyDaysTableTableManager(_$AppDatabase db, $StudyDaysTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StudyDaysTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StudyDaysTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StudyDaysTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<DateTime> day = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => StudyDaysCompanion(day: day, rowid: rowid),
          createCompanionCallback: ({
            required DateTime day,
            Value<int> rowid = const Value.absent(),
          }) => StudyDaysCompanion.insert(day: day, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StudyDaysTable, StudyDayRow>(table),
                  BaseReferences<_$AppDatabase, $StudyDaysTable, StudyDayRow>(
                    db,
                    table,
                    e,
                  ),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$StudyDaysTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StudyDaysTable,
      StudyDayRow,
      $$StudyDaysTableFilterComposer,
      $$StudyDaysTableOrderingComposer,
      $$StudyDaysTableAnnotationComposer,
      $$StudyDaysTableCreateCompanionBuilder,
      $$StudyDaysTableUpdateCompanionBuilder,
      (
        StudyDayRow,
        BaseReferences<_$AppDatabase, $StudyDaysTable, StudyDayRow>,
      ),
      StudyDayRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DecksTableTableManager get decks =>
      $$DecksTableTableManager(_db, _db.decks);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$ReviewsTableTableManager get reviews =>
      $$ReviewsTableTableManager(_db, _db.reviews);
  $$LessonsTableTableManager get lessons =>
      $$LessonsTableTableManager(_db, _db.lessons);
  $$LessonWordsTableTableManager get lessonWords =>
      $$LessonWordsTableTableManager(_db, _db.lessonWords);
  $$CompletedLessonsTableTableManager get completedLessons =>
      $$CompletedLessonsTableTableManager(_db, _db.completedLessons);
  $$KanaQuizAttemptsTableTableManager get kanaQuizAttempts =>
      $$KanaQuizAttemptsTableTableManager(_db, _db.kanaQuizAttempts);
  $$WrittenKanjiTableTableManager get writtenKanji =>
      $$WrittenKanjiTableTableManager(_db, _db.writtenKanji);
  $$WrittenSentencesTableTableManager get writtenSentences =>
      $$WrittenSentencesTableTableManager(_db, _db.writtenSentences);
  $$StudyDaysTableTableManager get studyDays =>
      $$StudyDaysTableTableManager(_db, _db.studyDays);
}
