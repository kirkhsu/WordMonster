// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DecksTable extends Decks with TableInfo<$DecksTable, DeckRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DecksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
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
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DeckSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DeckSource>($DecksTable.$convertersource);
  static const VerificationMeta _builtInVersionMeta = const VerificationMeta(
    'builtInVersion',
  );
  @override
  late final GeneratedColumn<String> builtInVersion = GeneratedColumn<String>(
    'built_in_version',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, name, source, builtInVersion];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'decks';
  @override
  VerificationContext validateIntegrity(
    Insertable<DeckRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('built_in_version')) {
      context.handle(
        _builtInVersionMeta,
        builtInVersion.isAcceptableOrUnknown(
          data['built_in_version']!,
          _builtInVersionMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DeckRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DeckRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      source: $DecksTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      builtInVersion: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}built_in_version'],
      ),
    );
  }

  @override
  $DecksTable createAlias(String alias) {
    return $DecksTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DeckSource, String, String> $convertersource =
      const EnumNameConverter<DeckSource>(DeckSource.values);
}

class DeckRow extends DataClass implements Insertable<DeckRow> {
  final String id;
  final String name;
  final DeckSource source;
  final String? builtInVersion;
  const DeckRow({
    required this.id,
    required this.name,
    required this.source,
    this.builtInVersion,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    {
      map['source'] = Variable<String>(
        $DecksTable.$convertersource.toSql(source),
      );
    }
    if (!nullToAbsent || builtInVersion != null) {
      map['built_in_version'] = Variable<String>(builtInVersion);
    }
    return map;
  }

  DecksCompanion toCompanion(bool nullToAbsent) {
    return DecksCompanion(
      id: Value(id),
      name: Value(name),
      source: Value(source),
      builtInVersion: builtInVersion == null && nullToAbsent
          ? const Value.absent()
          : Value(builtInVersion),
    );
  }

  factory DeckRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DeckRow(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      source: $DecksTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      builtInVersion: serializer.fromJson<String?>(json['builtInVersion']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'source': serializer.toJson<String>(
        $DecksTable.$convertersource.toJson(source),
      ),
      'builtInVersion': serializer.toJson<String?>(builtInVersion),
    };
  }

  DeckRow copyWith({
    String? id,
    String? name,
    DeckSource? source,
    Value<String?> builtInVersion = const Value.absent(),
  }) => DeckRow(
    id: id ?? this.id,
    name: name ?? this.name,
    source: source ?? this.source,
    builtInVersion: builtInVersion.present
        ? builtInVersion.value
        : this.builtInVersion,
  );
  DeckRow copyWithCompanion(DecksCompanion data) {
    return DeckRow(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      source: data.source.present ? data.source.value : this.source,
      builtInVersion: data.builtInVersion.present
          ? data.builtInVersion.value
          : this.builtInVersion,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DeckRow(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('builtInVersion: $builtInVersion')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, source, builtInVersion);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DeckRow &&
          other.id == this.id &&
          other.name == this.name &&
          other.source == this.source &&
          other.builtInVersion == this.builtInVersion);
}

class DecksCompanion extends UpdateCompanion<DeckRow> {
  final Value<String> id;
  final Value<String> name;
  final Value<DeckSource> source;
  final Value<String?> builtInVersion;
  final Value<int> rowid;
  const DecksCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.source = const Value.absent(),
    this.builtInVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DecksCompanion.insert({
    required String id,
    required String name,
    required DeckSource source,
    this.builtInVersion = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       source = Value(source);
  static Insertable<DeckRow> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<String>? source,
    Expression<String>? builtInVersion,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (source != null) 'source': source,
      if (builtInVersion != null) 'built_in_version': builtInVersion,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DecksCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<DeckSource>? source,
    Value<String?>? builtInVersion,
    Value<int>? rowid,
  }) {
    return DecksCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      source: source ?? this.source,
      builtInVersion: builtInVersion ?? this.builtInVersion,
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
    if (source.present) {
      map['source'] = Variable<String>(
        $DecksTable.$convertersource.toSql(source.value),
      );
    }
    if (builtInVersion.present) {
      map['built_in_version'] = Variable<String>(builtInVersion.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DecksCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('builtInVersion: $builtInVersion, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CardsTable extends Cards with TableInfo<$CardsTable, CardRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CardsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deckIdMeta = const VerificationMeta('deckId');
  @override
  late final GeneratedColumn<String> deckId = GeneratedColumn<String>(
    'deck_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES decks (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _headwordMeta = const VerificationMeta(
    'headword',
  );
  @override
  late final GeneratedColumn<String> headword = GeneratedColumn<String>(
    'headword',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _headwordKeyMeta = const VerificationMeta(
    'headwordKey',
  );
  @override
  late final GeneratedColumn<String> headwordKey = GeneratedColumn<String>(
    'headword_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _meaningZhMeta = const VerificationMeta(
    'meaningZh',
  );
  @override
  late final GeneratedColumn<String> meaningZh = GeneratedColumn<String>(
    'meaning_zh',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _partOfSpeechMeta = const VerificationMeta(
    'partOfSpeech',
  );
  @override
  late final GeneratedColumn<String> partOfSpeech = GeneratedColumn<String>(
    'part_of_speech',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _phoneticMeta = const VerificationMeta(
    'phonetic',
  );
  @override
  late final GeneratedColumn<String> phonetic = GeneratedColumn<String>(
    'phonetic',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exampleSentenceMeta = const VerificationMeta(
    'exampleSentence',
  );
  @override
  late final GeneratedColumn<String> exampleSentence = GeneratedColumn<String>(
    'example_sentence',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _audioRefMeta = const VerificationMeta(
    'audioRef',
  );
  @override
  late final GeneratedColumn<String> audioRef = GeneratedColumn<String>(
    'audio_ref',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<CardState, String> state =
      GeneratedColumn<String>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardState>($CardsTable.$converterstate);
  static const VerificationMeta _learningStepMeta = const VerificationMeta(
    'learningStep',
  );
  @override
  late final GeneratedColumn<int> learningStep = GeneratedColumn<int>(
    'learning_step',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _stabilityMeta = const VerificationMeta(
    'stability',
  );
  @override
  late final GeneratedColumn<double> stability = GeneratedColumn<double>(
    'stability',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<double> difficulty = GeneratedColumn<double>(
    'difficulty',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> lastReviewedAt =
      GeneratedColumn<int>(
        'last_reviewed_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CardsTable.$converterlastReviewedAtn);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime?, int> dueAt =
      GeneratedColumn<int>(
        'due_at',
        aliasedName,
        true,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
      ).withConverter<DateTime?>($CardsTable.$converterdueAtn);
  static const VerificationMeta _scheduledDaysMeta = const VerificationMeta(
    'scheduledDays',
  );
  @override
  late final GeneratedColumn<int> scheduledDays = GeneratedColumn<int>(
    'scheduled_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _lapsesMeta = const VerificationMeta('lapses');
  @override
  late final GeneratedColumn<int> lapses = GeneratedColumn<int>(
    'lapses',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    deckId,
    headword,
    headwordKey,
    meaningZh,
    partOfSpeech,
    phonetic,
    exampleSentence,
    audioRef,
    state,
    learningStep,
    stability,
    difficulty,
    lastReviewedAt,
    dueAt,
    scheduledDays,
    reps,
    lapses,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cards';
  @override
  VerificationContext validateIntegrity(
    Insertable<CardRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('deck_id')) {
      context.handle(
        _deckIdMeta,
        deckId.isAcceptableOrUnknown(data['deck_id']!, _deckIdMeta),
      );
    } else if (isInserting) {
      context.missing(_deckIdMeta);
    }
    if (data.containsKey('headword')) {
      context.handle(
        _headwordMeta,
        headword.isAcceptableOrUnknown(data['headword']!, _headwordMeta),
      );
    } else if (isInserting) {
      context.missing(_headwordMeta);
    }
    if (data.containsKey('headword_key')) {
      context.handle(
        _headwordKeyMeta,
        headwordKey.isAcceptableOrUnknown(
          data['headword_key']!,
          _headwordKeyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_headwordKeyMeta);
    }
    if (data.containsKey('meaning_zh')) {
      context.handle(
        _meaningZhMeta,
        meaningZh.isAcceptableOrUnknown(data['meaning_zh']!, _meaningZhMeta),
      );
    } else if (isInserting) {
      context.missing(_meaningZhMeta);
    }
    if (data.containsKey('part_of_speech')) {
      context.handle(
        _partOfSpeechMeta,
        partOfSpeech.isAcceptableOrUnknown(
          data['part_of_speech']!,
          _partOfSpeechMeta,
        ),
      );
    }
    if (data.containsKey('phonetic')) {
      context.handle(
        _phoneticMeta,
        phonetic.isAcceptableOrUnknown(data['phonetic']!, _phoneticMeta),
      );
    }
    if (data.containsKey('example_sentence')) {
      context.handle(
        _exampleSentenceMeta,
        exampleSentence.isAcceptableOrUnknown(
          data['example_sentence']!,
          _exampleSentenceMeta,
        ),
      );
    }
    if (data.containsKey('audio_ref')) {
      context.handle(
        _audioRefMeta,
        audioRef.isAcceptableOrUnknown(data['audio_ref']!, _audioRefMeta),
      );
    }
    if (data.containsKey('learning_step')) {
      context.handle(
        _learningStepMeta,
        learningStep.isAcceptableOrUnknown(
          data['learning_step']!,
          _learningStepMeta,
        ),
      );
    }
    if (data.containsKey('stability')) {
      context.handle(
        _stabilityMeta,
        stability.isAcceptableOrUnknown(data['stability']!, _stabilityMeta),
      );
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('scheduled_days')) {
      context.handle(
        _scheduledDaysMeta,
        scheduledDays.isAcceptableOrUnknown(
          data['scheduled_days']!,
          _scheduledDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDaysMeta);
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('lapses')) {
      context.handle(
        _lapsesMeta,
        lapses.isAcceptableOrUnknown(data['lapses']!, _lapsesMeta),
      );
    } else if (isInserting) {
      context.missing(_lapsesMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CardRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CardRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      deckId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}deck_id'],
      )!,
      headword: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headword'],
      )!,
      headwordKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}headword_key'],
      )!,
      meaningZh: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meaning_zh'],
      )!,
      partOfSpeech: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}part_of_speech'],
      ),
      phonetic: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}phonetic'],
      ),
      exampleSentence: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}example_sentence'],
      ),
      audioRef: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}audio_ref'],
      ),
      state: $CardsTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state'],
        )!,
      ),
      learningStep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}learning_step'],
      ),
      stability: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}stability'],
      ),
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty'],
      ),
      lastReviewedAt: $CardsTable.$converterlastReviewedAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}last_reviewed_at'],
        ),
      ),
      dueAt: $CardsTable.$converterdueAtn.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}due_at'],
        ),
      ),
      scheduledDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_days'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      lapses: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}lapses'],
      )!,
    );
  }

  @override
  $CardsTable createAlias(String alias) {
    return $CardsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<CardState, String, String> $converterstate =
      const EnumNameConverter<CardState>(CardState.values);
  static TypeConverter<DateTime, int> $converterlastReviewedAt =
      const UtcMicrosConverter();
  static TypeConverter<DateTime?, int?> $converterlastReviewedAtn =
      NullAwareTypeConverter.wrap($converterlastReviewedAt);
  static TypeConverter<DateTime, int> $converterdueAt =
      const UtcMicrosConverter();
  static TypeConverter<DateTime?, int?> $converterdueAtn =
      NullAwareTypeConverter.wrap($converterdueAt);
}

class CardRow extends DataClass implements Insertable<CardRow> {
  final String id;
  final String deckId;
  final String headword;

  /// Lower-cased headword for case-insensitive duplicate checks (BR-10).
  final String headwordKey;
  final String meaningZh;
  final String? partOfSpeech;
  final String? phonetic;
  final String? exampleSentence;
  final String? audioRef;
  final CardState state;
  final int? learningStep;
  final double? stability;
  final double? difficulty;
  final DateTime? lastReviewedAt;
  final DateTime? dueAt;
  final int scheduledDays;
  final int reps;
  final int lapses;
  const CardRow({
    required this.id,
    required this.deckId,
    required this.headword,
    required this.headwordKey,
    required this.meaningZh,
    this.partOfSpeech,
    this.phonetic,
    this.exampleSentence,
    this.audioRef,
    required this.state,
    this.learningStep,
    this.stability,
    this.difficulty,
    this.lastReviewedAt,
    this.dueAt,
    required this.scheduledDays,
    required this.reps,
    required this.lapses,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['deck_id'] = Variable<String>(deckId);
    map['headword'] = Variable<String>(headword);
    map['headword_key'] = Variable<String>(headwordKey);
    map['meaning_zh'] = Variable<String>(meaningZh);
    if (!nullToAbsent || partOfSpeech != null) {
      map['part_of_speech'] = Variable<String>(partOfSpeech);
    }
    if (!nullToAbsent || phonetic != null) {
      map['phonetic'] = Variable<String>(phonetic);
    }
    if (!nullToAbsent || exampleSentence != null) {
      map['example_sentence'] = Variable<String>(exampleSentence);
    }
    if (!nullToAbsent || audioRef != null) {
      map['audio_ref'] = Variable<String>(audioRef);
    }
    {
      map['state'] = Variable<String>($CardsTable.$converterstate.toSql(state));
    }
    if (!nullToAbsent || learningStep != null) {
      map['learning_step'] = Variable<int>(learningStep);
    }
    if (!nullToAbsent || stability != null) {
      map['stability'] = Variable<double>(stability);
    }
    if (!nullToAbsent || difficulty != null) {
      map['difficulty'] = Variable<double>(difficulty);
    }
    if (!nullToAbsent || lastReviewedAt != null) {
      map['last_reviewed_at'] = Variable<int>(
        $CardsTable.$converterlastReviewedAtn.toSql(lastReviewedAt),
      );
    }
    if (!nullToAbsent || dueAt != null) {
      map['due_at'] = Variable<int>($CardsTable.$converterdueAtn.toSql(dueAt));
    }
    map['scheduled_days'] = Variable<int>(scheduledDays);
    map['reps'] = Variable<int>(reps);
    map['lapses'] = Variable<int>(lapses);
    return map;
  }

  CardsCompanion toCompanion(bool nullToAbsent) {
    return CardsCompanion(
      id: Value(id),
      deckId: Value(deckId),
      headword: Value(headword),
      headwordKey: Value(headwordKey),
      meaningZh: Value(meaningZh),
      partOfSpeech: partOfSpeech == null && nullToAbsent
          ? const Value.absent()
          : Value(partOfSpeech),
      phonetic: phonetic == null && nullToAbsent
          ? const Value.absent()
          : Value(phonetic),
      exampleSentence: exampleSentence == null && nullToAbsent
          ? const Value.absent()
          : Value(exampleSentence),
      audioRef: audioRef == null && nullToAbsent
          ? const Value.absent()
          : Value(audioRef),
      state: Value(state),
      learningStep: learningStep == null && nullToAbsent
          ? const Value.absent()
          : Value(learningStep),
      stability: stability == null && nullToAbsent
          ? const Value.absent()
          : Value(stability),
      difficulty: difficulty == null && nullToAbsent
          ? const Value.absent()
          : Value(difficulty),
      lastReviewedAt: lastReviewedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewedAt),
      dueAt: dueAt == null && nullToAbsent
          ? const Value.absent()
          : Value(dueAt),
      scheduledDays: Value(scheduledDays),
      reps: Value(reps),
      lapses: Value(lapses),
    );
  }

  factory CardRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CardRow(
      id: serializer.fromJson<String>(json['id']),
      deckId: serializer.fromJson<String>(json['deckId']),
      headword: serializer.fromJson<String>(json['headword']),
      headwordKey: serializer.fromJson<String>(json['headwordKey']),
      meaningZh: serializer.fromJson<String>(json['meaningZh']),
      partOfSpeech: serializer.fromJson<String?>(json['partOfSpeech']),
      phonetic: serializer.fromJson<String?>(json['phonetic']),
      exampleSentence: serializer.fromJson<String?>(json['exampleSentence']),
      audioRef: serializer.fromJson<String?>(json['audioRef']),
      state: $CardsTable.$converterstate.fromJson(
        serializer.fromJson<String>(json['state']),
      ),
      learningStep: serializer.fromJson<int?>(json['learningStep']),
      stability: serializer.fromJson<double?>(json['stability']),
      difficulty: serializer.fromJson<double?>(json['difficulty']),
      lastReviewedAt: serializer.fromJson<DateTime?>(json['lastReviewedAt']),
      dueAt: serializer.fromJson<DateTime?>(json['dueAt']),
      scheduledDays: serializer.fromJson<int>(json['scheduledDays']),
      reps: serializer.fromJson<int>(json['reps']),
      lapses: serializer.fromJson<int>(json['lapses']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'deckId': serializer.toJson<String>(deckId),
      'headword': serializer.toJson<String>(headword),
      'headwordKey': serializer.toJson<String>(headwordKey),
      'meaningZh': serializer.toJson<String>(meaningZh),
      'partOfSpeech': serializer.toJson<String?>(partOfSpeech),
      'phonetic': serializer.toJson<String?>(phonetic),
      'exampleSentence': serializer.toJson<String?>(exampleSentence),
      'audioRef': serializer.toJson<String?>(audioRef),
      'state': serializer.toJson<String>(
        $CardsTable.$converterstate.toJson(state),
      ),
      'learningStep': serializer.toJson<int?>(learningStep),
      'stability': serializer.toJson<double?>(stability),
      'difficulty': serializer.toJson<double?>(difficulty),
      'lastReviewedAt': serializer.toJson<DateTime?>(lastReviewedAt),
      'dueAt': serializer.toJson<DateTime?>(dueAt),
      'scheduledDays': serializer.toJson<int>(scheduledDays),
      'reps': serializer.toJson<int>(reps),
      'lapses': serializer.toJson<int>(lapses),
    };
  }

  CardRow copyWith({
    String? id,
    String? deckId,
    String? headword,
    String? headwordKey,
    String? meaningZh,
    Value<String?> partOfSpeech = const Value.absent(),
    Value<String?> phonetic = const Value.absent(),
    Value<String?> exampleSentence = const Value.absent(),
    Value<String?> audioRef = const Value.absent(),
    CardState? state,
    Value<int?> learningStep = const Value.absent(),
    Value<double?> stability = const Value.absent(),
    Value<double?> difficulty = const Value.absent(),
    Value<DateTime?> lastReviewedAt = const Value.absent(),
    Value<DateTime?> dueAt = const Value.absent(),
    int? scheduledDays,
    int? reps,
    int? lapses,
  }) => CardRow(
    id: id ?? this.id,
    deckId: deckId ?? this.deckId,
    headword: headword ?? this.headword,
    headwordKey: headwordKey ?? this.headwordKey,
    meaningZh: meaningZh ?? this.meaningZh,
    partOfSpeech: partOfSpeech.present ? partOfSpeech.value : this.partOfSpeech,
    phonetic: phonetic.present ? phonetic.value : this.phonetic,
    exampleSentence: exampleSentence.present
        ? exampleSentence.value
        : this.exampleSentence,
    audioRef: audioRef.present ? audioRef.value : this.audioRef,
    state: state ?? this.state,
    learningStep: learningStep.present ? learningStep.value : this.learningStep,
    stability: stability.present ? stability.value : this.stability,
    difficulty: difficulty.present ? difficulty.value : this.difficulty,
    lastReviewedAt: lastReviewedAt.present
        ? lastReviewedAt.value
        : this.lastReviewedAt,
    dueAt: dueAt.present ? dueAt.value : this.dueAt,
    scheduledDays: scheduledDays ?? this.scheduledDays,
    reps: reps ?? this.reps,
    lapses: lapses ?? this.lapses,
  );
  CardRow copyWithCompanion(CardsCompanion data) {
    return CardRow(
      id: data.id.present ? data.id.value : this.id,
      deckId: data.deckId.present ? data.deckId.value : this.deckId,
      headword: data.headword.present ? data.headword.value : this.headword,
      headwordKey: data.headwordKey.present
          ? data.headwordKey.value
          : this.headwordKey,
      meaningZh: data.meaningZh.present ? data.meaningZh.value : this.meaningZh,
      partOfSpeech: data.partOfSpeech.present
          ? data.partOfSpeech.value
          : this.partOfSpeech,
      phonetic: data.phonetic.present ? data.phonetic.value : this.phonetic,
      exampleSentence: data.exampleSentence.present
          ? data.exampleSentence.value
          : this.exampleSentence,
      audioRef: data.audioRef.present ? data.audioRef.value : this.audioRef,
      state: data.state.present ? data.state.value : this.state,
      learningStep: data.learningStep.present
          ? data.learningStep.value
          : this.learningStep,
      stability: data.stability.present ? data.stability.value : this.stability,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      lastReviewedAt: data.lastReviewedAt.present
          ? data.lastReviewedAt.value
          : this.lastReviewedAt,
      dueAt: data.dueAt.present ? data.dueAt.value : this.dueAt,
      scheduledDays: data.scheduledDays.present
          ? data.scheduledDays.value
          : this.scheduledDays,
      reps: data.reps.present ? data.reps.value : this.reps,
      lapses: data.lapses.present ? data.lapses.value : this.lapses,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CardRow(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('headword: $headword, ')
          ..write('headwordKey: $headwordKey, ')
          ..write('meaningZh: $meaningZh, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('phonetic: $phonetic, ')
          ..write('exampleSentence: $exampleSentence, ')
          ..write('audioRef: $audioRef, ')
          ..write('state: $state, ')
          ..write('learningStep: $learningStep, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('dueAt: $dueAt, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    deckId,
    headword,
    headwordKey,
    meaningZh,
    partOfSpeech,
    phonetic,
    exampleSentence,
    audioRef,
    state,
    learningStep,
    stability,
    difficulty,
    lastReviewedAt,
    dueAt,
    scheduledDays,
    reps,
    lapses,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CardRow &&
          other.id == this.id &&
          other.deckId == this.deckId &&
          other.headword == this.headword &&
          other.headwordKey == this.headwordKey &&
          other.meaningZh == this.meaningZh &&
          other.partOfSpeech == this.partOfSpeech &&
          other.phonetic == this.phonetic &&
          other.exampleSentence == this.exampleSentence &&
          other.audioRef == this.audioRef &&
          other.state == this.state &&
          other.learningStep == this.learningStep &&
          other.stability == this.stability &&
          other.difficulty == this.difficulty &&
          other.lastReviewedAt == this.lastReviewedAt &&
          other.dueAt == this.dueAt &&
          other.scheduledDays == this.scheduledDays &&
          other.reps == this.reps &&
          other.lapses == this.lapses);
}

class CardsCompanion extends UpdateCompanion<CardRow> {
  final Value<String> id;
  final Value<String> deckId;
  final Value<String> headword;
  final Value<String> headwordKey;
  final Value<String> meaningZh;
  final Value<String?> partOfSpeech;
  final Value<String?> phonetic;
  final Value<String?> exampleSentence;
  final Value<String?> audioRef;
  final Value<CardState> state;
  final Value<int?> learningStep;
  final Value<double?> stability;
  final Value<double?> difficulty;
  final Value<DateTime?> lastReviewedAt;
  final Value<DateTime?> dueAt;
  final Value<int> scheduledDays;
  final Value<int> reps;
  final Value<int> lapses;
  final Value<int> rowid;
  const CardsCompanion({
    this.id = const Value.absent(),
    this.deckId = const Value.absent(),
    this.headword = const Value.absent(),
    this.headwordKey = const Value.absent(),
    this.meaningZh = const Value.absent(),
    this.partOfSpeech = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.exampleSentence = const Value.absent(),
    this.audioRef = const Value.absent(),
    this.state = const Value.absent(),
    this.learningStep = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.dueAt = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.reps = const Value.absent(),
    this.lapses = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CardsCompanion.insert({
    required String id,
    required String deckId,
    required String headword,
    required String headwordKey,
    required String meaningZh,
    this.partOfSpeech = const Value.absent(),
    this.phonetic = const Value.absent(),
    this.exampleSentence = const Value.absent(),
    this.audioRef = const Value.absent(),
    required CardState state,
    this.learningStep = const Value.absent(),
    this.stability = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.lastReviewedAt = const Value.absent(),
    this.dueAt = const Value.absent(),
    required int scheduledDays,
    required int reps,
    required int lapses,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       deckId = Value(deckId),
       headword = Value(headword),
       headwordKey = Value(headwordKey),
       meaningZh = Value(meaningZh),
       state = Value(state),
       scheduledDays = Value(scheduledDays),
       reps = Value(reps),
       lapses = Value(lapses);
  static Insertable<CardRow> custom({
    Expression<String>? id,
    Expression<String>? deckId,
    Expression<String>? headword,
    Expression<String>? headwordKey,
    Expression<String>? meaningZh,
    Expression<String>? partOfSpeech,
    Expression<String>? phonetic,
    Expression<String>? exampleSentence,
    Expression<String>? audioRef,
    Expression<String>? state,
    Expression<int>? learningStep,
    Expression<double>? stability,
    Expression<double>? difficulty,
    Expression<int>? lastReviewedAt,
    Expression<int>? dueAt,
    Expression<int>? scheduledDays,
    Expression<int>? reps,
    Expression<int>? lapses,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (deckId != null) 'deck_id': deckId,
      if (headword != null) 'headword': headword,
      if (headwordKey != null) 'headword_key': headwordKey,
      if (meaningZh != null) 'meaning_zh': meaningZh,
      if (partOfSpeech != null) 'part_of_speech': partOfSpeech,
      if (phonetic != null) 'phonetic': phonetic,
      if (exampleSentence != null) 'example_sentence': exampleSentence,
      if (audioRef != null) 'audio_ref': audioRef,
      if (state != null) 'state': state,
      if (learningStep != null) 'learning_step': learningStep,
      if (stability != null) 'stability': stability,
      if (difficulty != null) 'difficulty': difficulty,
      if (lastReviewedAt != null) 'last_reviewed_at': lastReviewedAt,
      if (dueAt != null) 'due_at': dueAt,
      if (scheduledDays != null) 'scheduled_days': scheduledDays,
      if (reps != null) 'reps': reps,
      if (lapses != null) 'lapses': lapses,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CardsCompanion copyWith({
    Value<String>? id,
    Value<String>? deckId,
    Value<String>? headword,
    Value<String>? headwordKey,
    Value<String>? meaningZh,
    Value<String?>? partOfSpeech,
    Value<String?>? phonetic,
    Value<String?>? exampleSentence,
    Value<String?>? audioRef,
    Value<CardState>? state,
    Value<int?>? learningStep,
    Value<double?>? stability,
    Value<double?>? difficulty,
    Value<DateTime?>? lastReviewedAt,
    Value<DateTime?>? dueAt,
    Value<int>? scheduledDays,
    Value<int>? reps,
    Value<int>? lapses,
    Value<int>? rowid,
  }) {
    return CardsCompanion(
      id: id ?? this.id,
      deckId: deckId ?? this.deckId,
      headword: headword ?? this.headword,
      headwordKey: headwordKey ?? this.headwordKey,
      meaningZh: meaningZh ?? this.meaningZh,
      partOfSpeech: partOfSpeech ?? this.partOfSpeech,
      phonetic: phonetic ?? this.phonetic,
      exampleSentence: exampleSentence ?? this.exampleSentence,
      audioRef: audioRef ?? this.audioRef,
      state: state ?? this.state,
      learningStep: learningStep ?? this.learningStep,
      stability: stability ?? this.stability,
      difficulty: difficulty ?? this.difficulty,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      dueAt: dueAt ?? this.dueAt,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      reps: reps ?? this.reps,
      lapses: lapses ?? this.lapses,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (deckId.present) {
      map['deck_id'] = Variable<String>(deckId.value);
    }
    if (headword.present) {
      map['headword'] = Variable<String>(headword.value);
    }
    if (headwordKey.present) {
      map['headword_key'] = Variable<String>(headwordKey.value);
    }
    if (meaningZh.present) {
      map['meaning_zh'] = Variable<String>(meaningZh.value);
    }
    if (partOfSpeech.present) {
      map['part_of_speech'] = Variable<String>(partOfSpeech.value);
    }
    if (phonetic.present) {
      map['phonetic'] = Variable<String>(phonetic.value);
    }
    if (exampleSentence.present) {
      map['example_sentence'] = Variable<String>(exampleSentence.value);
    }
    if (audioRef.present) {
      map['audio_ref'] = Variable<String>(audioRef.value);
    }
    if (state.present) {
      map['state'] = Variable<String>(
        $CardsTable.$converterstate.toSql(state.value),
      );
    }
    if (learningStep.present) {
      map['learning_step'] = Variable<int>(learningStep.value);
    }
    if (stability.present) {
      map['stability'] = Variable<double>(stability.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<double>(difficulty.value);
    }
    if (lastReviewedAt.present) {
      map['last_reviewed_at'] = Variable<int>(
        $CardsTable.$converterlastReviewedAtn.toSql(lastReviewedAt.value),
      );
    }
    if (dueAt.present) {
      map['due_at'] = Variable<int>(
        $CardsTable.$converterdueAtn.toSql(dueAt.value),
      );
    }
    if (scheduledDays.present) {
      map['scheduled_days'] = Variable<int>(scheduledDays.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (lapses.present) {
      map['lapses'] = Variable<int>(lapses.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CardsCompanion(')
          ..write('id: $id, ')
          ..write('deckId: $deckId, ')
          ..write('headword: $headword, ')
          ..write('headwordKey: $headwordKey, ')
          ..write('meaningZh: $meaningZh, ')
          ..write('partOfSpeech: $partOfSpeech, ')
          ..write('phonetic: $phonetic, ')
          ..write('exampleSentence: $exampleSentence, ')
          ..write('audioRef: $audioRef, ')
          ..write('state: $state, ')
          ..write('learningStep: $learningStep, ')
          ..write('stability: $stability, ')
          ..write('difficulty: $difficulty, ')
          ..write('lastReviewedAt: $lastReviewedAt, ')
          ..write('dueAt: $dueAt, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('reps: $reps, ')
          ..write('lapses: $lapses, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ReviewLogsTable extends ReviewLogs
    with TableInfo<$ReviewLogsTable, ReviewLogRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReviewLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cardIdMeta = const VerificationMeta('cardId');
  @override
  late final GeneratedColumn<String> cardId = GeneratedColumn<String>(
    'card_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES cards (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Rating, String> rating =
      GeneratedColumn<String>(
        'rating',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<Rating>($ReviewLogsTable.$converterrating);
  @override
  late final GeneratedColumnWithTypeConverter<ReviewSource, String> source =
      GeneratedColumn<String>(
        'source',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<ReviewSource>($ReviewLogsTable.$convertersource);
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> reviewedAt =
      GeneratedColumn<int>(
        'reviewed_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($ReviewLogsTable.$converterreviewedAt);
  @override
  late final GeneratedColumnWithTypeConverter<CardState, String> stateBefore =
      GeneratedColumn<String>(
        'state_before',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<CardState>($ReviewLogsTable.$converterstateBefore);
  static const VerificationMeta _scheduledDaysMeta = const VerificationMeta(
    'scheduledDays',
  );
  @override
  late final GeneratedColumn<int> scheduledDays = GeneratedColumn<int>(
    'scheduled_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _affectsScheduleMeta = const VerificationMeta(
    'affectsSchedule',
  );
  @override
  late final GeneratedColumn<bool> affectsSchedule = GeneratedColumn<bool>(
    'affects_schedule',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("affects_schedule" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    cardId,
    rating,
    source,
    reviewedAt,
    stateBefore,
    scheduledDays,
    affectsSchedule,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'review_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReviewLogRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('card_id')) {
      context.handle(
        _cardIdMeta,
        cardId.isAcceptableOrUnknown(data['card_id']!, _cardIdMeta),
      );
    } else if (isInserting) {
      context.missing(_cardIdMeta);
    }
    if (data.containsKey('scheduled_days')) {
      context.handle(
        _scheduledDaysMeta,
        scheduledDays.isAcceptableOrUnknown(
          data['scheduled_days']!,
          _scheduledDaysMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_scheduledDaysMeta);
    }
    if (data.containsKey('affects_schedule')) {
      context.handle(
        _affectsScheduleMeta,
        affectsSchedule.isAcceptableOrUnknown(
          data['affects_schedule']!,
          _affectsScheduleMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_affectsScheduleMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ReviewLogRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReviewLogRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      cardId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}card_id'],
      )!,
      rating: $ReviewLogsTable.$converterrating.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}rating'],
        )!,
      ),
      source: $ReviewLogsTable.$convertersource.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}source'],
        )!,
      ),
      reviewedAt: $ReviewLogsTable.$converterreviewedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}reviewed_at'],
        )!,
      ),
      stateBefore: $ReviewLogsTable.$converterstateBefore.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}state_before'],
        )!,
      ),
      scheduledDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}scheduled_days'],
      )!,
      affectsSchedule: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}affects_schedule'],
      )!,
    );
  }

  @override
  $ReviewLogsTable createAlias(String alias) {
    return $ReviewLogsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Rating, String, String> $converterrating =
      const EnumNameConverter<Rating>(Rating.values);
  static JsonTypeConverter2<ReviewSource, String, String> $convertersource =
      const EnumNameConverter<ReviewSource>(ReviewSource.values);
  static TypeConverter<DateTime, int> $converterreviewedAt =
      const UtcMicrosConverter();
  static JsonTypeConverter2<CardState, String, String> $converterstateBefore =
      const EnumNameConverter<CardState>(CardState.values);
}

class ReviewLogRow extends DataClass implements Insertable<ReviewLogRow> {
  final String id;
  final String cardId;
  final Rating rating;
  final ReviewSource source;
  final DateTime reviewedAt;
  final CardState stateBefore;
  final int scheduledDays;
  final bool affectsSchedule;
  const ReviewLogRow({
    required this.id,
    required this.cardId,
    required this.rating,
    required this.source,
    required this.reviewedAt,
    required this.stateBefore,
    required this.scheduledDays,
    required this.affectsSchedule,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['card_id'] = Variable<String>(cardId);
    {
      map['rating'] = Variable<String>(
        $ReviewLogsTable.$converterrating.toSql(rating),
      );
    }
    {
      map['source'] = Variable<String>(
        $ReviewLogsTable.$convertersource.toSql(source),
      );
    }
    {
      map['reviewed_at'] = Variable<int>(
        $ReviewLogsTable.$converterreviewedAt.toSql(reviewedAt),
      );
    }
    {
      map['state_before'] = Variable<String>(
        $ReviewLogsTable.$converterstateBefore.toSql(stateBefore),
      );
    }
    map['scheduled_days'] = Variable<int>(scheduledDays);
    map['affects_schedule'] = Variable<bool>(affectsSchedule);
    return map;
  }

  ReviewLogsCompanion toCompanion(bool nullToAbsent) {
    return ReviewLogsCompanion(
      id: Value(id),
      cardId: Value(cardId),
      rating: Value(rating),
      source: Value(source),
      reviewedAt: Value(reviewedAt),
      stateBefore: Value(stateBefore),
      scheduledDays: Value(scheduledDays),
      affectsSchedule: Value(affectsSchedule),
    );
  }

  factory ReviewLogRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReviewLogRow(
      id: serializer.fromJson<String>(json['id']),
      cardId: serializer.fromJson<String>(json['cardId']),
      rating: $ReviewLogsTable.$converterrating.fromJson(
        serializer.fromJson<String>(json['rating']),
      ),
      source: $ReviewLogsTable.$convertersource.fromJson(
        serializer.fromJson<String>(json['source']),
      ),
      reviewedAt: serializer.fromJson<DateTime>(json['reviewedAt']),
      stateBefore: $ReviewLogsTable.$converterstateBefore.fromJson(
        serializer.fromJson<String>(json['stateBefore']),
      ),
      scheduledDays: serializer.fromJson<int>(json['scheduledDays']),
      affectsSchedule: serializer.fromJson<bool>(json['affectsSchedule']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'cardId': serializer.toJson<String>(cardId),
      'rating': serializer.toJson<String>(
        $ReviewLogsTable.$converterrating.toJson(rating),
      ),
      'source': serializer.toJson<String>(
        $ReviewLogsTable.$convertersource.toJson(source),
      ),
      'reviewedAt': serializer.toJson<DateTime>(reviewedAt),
      'stateBefore': serializer.toJson<String>(
        $ReviewLogsTable.$converterstateBefore.toJson(stateBefore),
      ),
      'scheduledDays': serializer.toJson<int>(scheduledDays),
      'affectsSchedule': serializer.toJson<bool>(affectsSchedule),
    };
  }

  ReviewLogRow copyWith({
    String? id,
    String? cardId,
    Rating? rating,
    ReviewSource? source,
    DateTime? reviewedAt,
    CardState? stateBefore,
    int? scheduledDays,
    bool? affectsSchedule,
  }) => ReviewLogRow(
    id: id ?? this.id,
    cardId: cardId ?? this.cardId,
    rating: rating ?? this.rating,
    source: source ?? this.source,
    reviewedAt: reviewedAt ?? this.reviewedAt,
    stateBefore: stateBefore ?? this.stateBefore,
    scheduledDays: scheduledDays ?? this.scheduledDays,
    affectsSchedule: affectsSchedule ?? this.affectsSchedule,
  );
  ReviewLogRow copyWithCompanion(ReviewLogsCompanion data) {
    return ReviewLogRow(
      id: data.id.present ? data.id.value : this.id,
      cardId: data.cardId.present ? data.cardId.value : this.cardId,
      rating: data.rating.present ? data.rating.value : this.rating,
      source: data.source.present ? data.source.value : this.source,
      reviewedAt: data.reviewedAt.present
          ? data.reviewedAt.value
          : this.reviewedAt,
      stateBefore: data.stateBefore.present
          ? data.stateBefore.value
          : this.stateBefore,
      scheduledDays: data.scheduledDays.present
          ? data.scheduledDays.value
          : this.scheduledDays,
      affectsSchedule: data.affectsSchedule.present
          ? data.affectsSchedule.value
          : this.affectsSchedule,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogRow(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('source: $source, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('stateBefore: $stateBefore, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('affectsSchedule: $affectsSchedule')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    cardId,
    rating,
    source,
    reviewedAt,
    stateBefore,
    scheduledDays,
    affectsSchedule,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReviewLogRow &&
          other.id == this.id &&
          other.cardId == this.cardId &&
          other.rating == this.rating &&
          other.source == this.source &&
          other.reviewedAt == this.reviewedAt &&
          other.stateBefore == this.stateBefore &&
          other.scheduledDays == this.scheduledDays &&
          other.affectsSchedule == this.affectsSchedule);
}

class ReviewLogsCompanion extends UpdateCompanion<ReviewLogRow> {
  final Value<String> id;
  final Value<String> cardId;
  final Value<Rating> rating;
  final Value<ReviewSource> source;
  final Value<DateTime> reviewedAt;
  final Value<CardState> stateBefore;
  final Value<int> scheduledDays;
  final Value<bool> affectsSchedule;
  final Value<int> rowid;
  const ReviewLogsCompanion({
    this.id = const Value.absent(),
    this.cardId = const Value.absent(),
    this.rating = const Value.absent(),
    this.source = const Value.absent(),
    this.reviewedAt = const Value.absent(),
    this.stateBefore = const Value.absent(),
    this.scheduledDays = const Value.absent(),
    this.affectsSchedule = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReviewLogsCompanion.insert({
    required String id,
    required String cardId,
    required Rating rating,
    required ReviewSource source,
    required DateTime reviewedAt,
    required CardState stateBefore,
    required int scheduledDays,
    required bool affectsSchedule,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       cardId = Value(cardId),
       rating = Value(rating),
       source = Value(source),
       reviewedAt = Value(reviewedAt),
       stateBefore = Value(stateBefore),
       scheduledDays = Value(scheduledDays),
       affectsSchedule = Value(affectsSchedule);
  static Insertable<ReviewLogRow> custom({
    Expression<String>? id,
    Expression<String>? cardId,
    Expression<String>? rating,
    Expression<String>? source,
    Expression<int>? reviewedAt,
    Expression<String>? stateBefore,
    Expression<int>? scheduledDays,
    Expression<bool>? affectsSchedule,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (cardId != null) 'card_id': cardId,
      if (rating != null) 'rating': rating,
      if (source != null) 'source': source,
      if (reviewedAt != null) 'reviewed_at': reviewedAt,
      if (stateBefore != null) 'state_before': stateBefore,
      if (scheduledDays != null) 'scheduled_days': scheduledDays,
      if (affectsSchedule != null) 'affects_schedule': affectsSchedule,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReviewLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? cardId,
    Value<Rating>? rating,
    Value<ReviewSource>? source,
    Value<DateTime>? reviewedAt,
    Value<CardState>? stateBefore,
    Value<int>? scheduledDays,
    Value<bool>? affectsSchedule,
    Value<int>? rowid,
  }) {
    return ReviewLogsCompanion(
      id: id ?? this.id,
      cardId: cardId ?? this.cardId,
      rating: rating ?? this.rating,
      source: source ?? this.source,
      reviewedAt: reviewedAt ?? this.reviewedAt,
      stateBefore: stateBefore ?? this.stateBefore,
      scheduledDays: scheduledDays ?? this.scheduledDays,
      affectsSchedule: affectsSchedule ?? this.affectsSchedule,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (cardId.present) {
      map['card_id'] = Variable<String>(cardId.value);
    }
    if (rating.present) {
      map['rating'] = Variable<String>(
        $ReviewLogsTable.$converterrating.toSql(rating.value),
      );
    }
    if (source.present) {
      map['source'] = Variable<String>(
        $ReviewLogsTable.$convertersource.toSql(source.value),
      );
    }
    if (reviewedAt.present) {
      map['reviewed_at'] = Variable<int>(
        $ReviewLogsTable.$converterreviewedAt.toSql(reviewedAt.value),
      );
    }
    if (stateBefore.present) {
      map['state_before'] = Variable<String>(
        $ReviewLogsTable.$converterstateBefore.toSql(stateBefore.value),
      );
    }
    if (scheduledDays.present) {
      map['scheduled_days'] = Variable<int>(scheduledDays.value);
    }
    if (affectsSchedule.present) {
      map['affects_schedule'] = Variable<bool>(affectsSchedule.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReviewLogsCompanion(')
          ..write('id: $id, ')
          ..write('cardId: $cardId, ')
          ..write('rating: $rating, ')
          ..write('source: $source, ')
          ..write('reviewedAt: $reviewedAt, ')
          ..write('stateBefore: $stateBefore, ')
          ..write('scheduledDays: $scheduledDays, ')
          ..write('affectsSchedule: $affectsSchedule, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearnersTable extends Learners
    with TableInfo<$LearnersTable, LearnerRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyNewLimitMeta = const VerificationMeta(
    'dailyNewLimit',
  );
  @override
  late final GeneratedColumn<int> dailyNewLimit = GeneratedColumn<int>(
    'daily_new_limit',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _desiredRetentionMeta = const VerificationMeta(
    'desiredRetention',
  );
  @override
  late final GeneratedColumn<double> desiredRetention = GeneratedColumn<double>(
    'desired_retention',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderHourMeta = const VerificationMeta(
    'reminderHour',
  );
  @override
  late final GeneratedColumn<int> reminderHour = GeneratedColumn<int>(
    'reminder_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderMinuteMeta = const VerificationMeta(
    'reminderMinute',
  );
  @override
  late final GeneratedColumn<int> reminderMinute = GeneratedColumn<int>(
    'reminder_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weakWindowSizeMeta = const VerificationMeta(
    'weakWindowSize',
  );
  @override
  late final GeneratedColumn<int> weakWindowSize = GeneratedColumn<int>(
    'weak_window_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weakThresholdMeta = const VerificationMeta(
    'weakThreshold',
  );
  @override
  late final GeneratedColumn<double> weakThreshold = GeneratedColumn<double>(
    'weak_threshold',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reminderEnabledMeta = const VerificationMeta(
    'reminderEnabled',
  );
  @override
  late final GeneratedColumn<bool> reminderEnabled = GeneratedColumn<bool>(
    'reminder_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("reminder_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    dailyNewLimit,
    desiredRetention,
    reminderHour,
    reminderMinute,
    weakWindowSize,
    weakThreshold,
    reminderEnabled,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learners';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnerRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_displayNameMeta);
    }
    if (data.containsKey('daily_new_limit')) {
      context.handle(
        _dailyNewLimitMeta,
        dailyNewLimit.isAcceptableOrUnknown(
          data['daily_new_limit']!,
          _dailyNewLimitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyNewLimitMeta);
    }
    if (data.containsKey('desired_retention')) {
      context.handle(
        _desiredRetentionMeta,
        desiredRetention.isAcceptableOrUnknown(
          data['desired_retention']!,
          _desiredRetentionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_desiredRetentionMeta);
    }
    if (data.containsKey('reminder_hour')) {
      context.handle(
        _reminderHourMeta,
        reminderHour.isAcceptableOrUnknown(
          data['reminder_hour']!,
          _reminderHourMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderHourMeta);
    }
    if (data.containsKey('reminder_minute')) {
      context.handle(
        _reminderMinuteMeta,
        reminderMinute.isAcceptableOrUnknown(
          data['reminder_minute']!,
          _reminderMinuteMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reminderMinuteMeta);
    }
    if (data.containsKey('weak_window_size')) {
      context.handle(
        _weakWindowSizeMeta,
        weakWindowSize.isAcceptableOrUnknown(
          data['weak_window_size']!,
          _weakWindowSizeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weakWindowSizeMeta);
    }
    if (data.containsKey('weak_threshold')) {
      context.handle(
        _weakThresholdMeta,
        weakThreshold.isAcceptableOrUnknown(
          data['weak_threshold']!,
          _weakThresholdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_weakThresholdMeta);
    }
    if (data.containsKey('reminder_enabled')) {
      context.handle(
        _reminderEnabledMeta,
        reminderEnabled.isAcceptableOrUnknown(
          data['reminder_enabled']!,
          _reminderEnabledMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LearnerRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnerRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      dailyNewLimit: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_new_limit'],
      )!,
      desiredRetention: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}desired_retention'],
      )!,
      reminderHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_hour'],
      )!,
      reminderMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reminder_minute'],
      )!,
      weakWindowSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weak_window_size'],
      )!,
      weakThreshold: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weak_threshold'],
      )!,
      reminderEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}reminder_enabled'],
      )!,
    );
  }

  @override
  $LearnersTable createAlias(String alias) {
    return $LearnersTable(attachedDatabase, alias);
  }
}

class LearnerRow extends DataClass implements Insertable<LearnerRow> {
  final String id;
  final String displayName;
  final int dailyNewLimit;
  final double desiredRetention;
  final int reminderHour;
  final int reminderMinute;
  final int weakWindowSize;
  final double weakThreshold;

  /// Added in schema version 2 (FR-13).
  final bool reminderEnabled;
  const LearnerRow({
    required this.id,
    required this.displayName,
    required this.dailyNewLimit,
    required this.desiredRetention,
    required this.reminderHour,
    required this.reminderMinute,
    required this.weakWindowSize,
    required this.weakThreshold,
    required this.reminderEnabled,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['display_name'] = Variable<String>(displayName);
    map['daily_new_limit'] = Variable<int>(dailyNewLimit);
    map['desired_retention'] = Variable<double>(desiredRetention);
    map['reminder_hour'] = Variable<int>(reminderHour);
    map['reminder_minute'] = Variable<int>(reminderMinute);
    map['weak_window_size'] = Variable<int>(weakWindowSize);
    map['weak_threshold'] = Variable<double>(weakThreshold);
    map['reminder_enabled'] = Variable<bool>(reminderEnabled);
    return map;
  }

  LearnersCompanion toCompanion(bool nullToAbsent) {
    return LearnersCompanion(
      id: Value(id),
      displayName: Value(displayName),
      dailyNewLimit: Value(dailyNewLimit),
      desiredRetention: Value(desiredRetention),
      reminderHour: Value(reminderHour),
      reminderMinute: Value(reminderMinute),
      weakWindowSize: Value(weakWindowSize),
      weakThreshold: Value(weakThreshold),
      reminderEnabled: Value(reminderEnabled),
    );
  }

  factory LearnerRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnerRow(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      dailyNewLimit: serializer.fromJson<int>(json['dailyNewLimit']),
      desiredRetention: serializer.fromJson<double>(json['desiredRetention']),
      reminderHour: serializer.fromJson<int>(json['reminderHour']),
      reminderMinute: serializer.fromJson<int>(json['reminderMinute']),
      weakWindowSize: serializer.fromJson<int>(json['weakWindowSize']),
      weakThreshold: serializer.fromJson<double>(json['weakThreshold']),
      reminderEnabled: serializer.fromJson<bool>(json['reminderEnabled']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String>(displayName),
      'dailyNewLimit': serializer.toJson<int>(dailyNewLimit),
      'desiredRetention': serializer.toJson<double>(desiredRetention),
      'reminderHour': serializer.toJson<int>(reminderHour),
      'reminderMinute': serializer.toJson<int>(reminderMinute),
      'weakWindowSize': serializer.toJson<int>(weakWindowSize),
      'weakThreshold': serializer.toJson<double>(weakThreshold),
      'reminderEnabled': serializer.toJson<bool>(reminderEnabled),
    };
  }

  LearnerRow copyWith({
    String? id,
    String? displayName,
    int? dailyNewLimit,
    double? desiredRetention,
    int? reminderHour,
    int? reminderMinute,
    int? weakWindowSize,
    double? weakThreshold,
    bool? reminderEnabled,
  }) => LearnerRow(
    id: id ?? this.id,
    displayName: displayName ?? this.displayName,
    dailyNewLimit: dailyNewLimit ?? this.dailyNewLimit,
    desiredRetention: desiredRetention ?? this.desiredRetention,
    reminderHour: reminderHour ?? this.reminderHour,
    reminderMinute: reminderMinute ?? this.reminderMinute,
    weakWindowSize: weakWindowSize ?? this.weakWindowSize,
    weakThreshold: weakThreshold ?? this.weakThreshold,
    reminderEnabled: reminderEnabled ?? this.reminderEnabled,
  );
  LearnerRow copyWithCompanion(LearnersCompanion data) {
    return LearnerRow(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      dailyNewLimit: data.dailyNewLimit.present
          ? data.dailyNewLimit.value
          : this.dailyNewLimit,
      desiredRetention: data.desiredRetention.present
          ? data.desiredRetention.value
          : this.desiredRetention,
      reminderHour: data.reminderHour.present
          ? data.reminderHour.value
          : this.reminderHour,
      reminderMinute: data.reminderMinute.present
          ? data.reminderMinute.value
          : this.reminderMinute,
      weakWindowSize: data.weakWindowSize.present
          ? data.weakWindowSize.value
          : this.weakWindowSize,
      weakThreshold: data.weakThreshold.present
          ? data.weakThreshold.value
          : this.weakThreshold,
      reminderEnabled: data.reminderEnabled.present
          ? data.reminderEnabled.value
          : this.reminderEnabled,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnerRow(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('dailyNewLimit: $dailyNewLimit, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('weakWindowSize: $weakWindowSize, ')
          ..write('weakThreshold: $weakThreshold, ')
          ..write('reminderEnabled: $reminderEnabled')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    dailyNewLimit,
    desiredRetention,
    reminderHour,
    reminderMinute,
    weakWindowSize,
    weakThreshold,
    reminderEnabled,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnerRow &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.dailyNewLimit == this.dailyNewLimit &&
          other.desiredRetention == this.desiredRetention &&
          other.reminderHour == this.reminderHour &&
          other.reminderMinute == this.reminderMinute &&
          other.weakWindowSize == this.weakWindowSize &&
          other.weakThreshold == this.weakThreshold &&
          other.reminderEnabled == this.reminderEnabled);
}

class LearnersCompanion extends UpdateCompanion<LearnerRow> {
  final Value<String> id;
  final Value<String> displayName;
  final Value<int> dailyNewLimit;
  final Value<double> desiredRetention;
  final Value<int> reminderHour;
  final Value<int> reminderMinute;
  final Value<int> weakWindowSize;
  final Value<double> weakThreshold;
  final Value<bool> reminderEnabled;
  final Value<int> rowid;
  const LearnersCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.dailyNewLimit = const Value.absent(),
    this.desiredRetention = const Value.absent(),
    this.reminderHour = const Value.absent(),
    this.reminderMinute = const Value.absent(),
    this.weakWindowSize = const Value.absent(),
    this.weakThreshold = const Value.absent(),
    this.reminderEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearnersCompanion.insert({
    required String id,
    required String displayName,
    required int dailyNewLimit,
    required double desiredRetention,
    required int reminderHour,
    required int reminderMinute,
    required int weakWindowSize,
    required double weakThreshold,
    this.reminderEnabled = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       displayName = Value(displayName),
       dailyNewLimit = Value(dailyNewLimit),
       desiredRetention = Value(desiredRetention),
       reminderHour = Value(reminderHour),
       reminderMinute = Value(reminderMinute),
       weakWindowSize = Value(weakWindowSize),
       weakThreshold = Value(weakThreshold);
  static Insertable<LearnerRow> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<int>? dailyNewLimit,
    Expression<double>? desiredRetention,
    Expression<int>? reminderHour,
    Expression<int>? reminderMinute,
    Expression<int>? weakWindowSize,
    Expression<double>? weakThreshold,
    Expression<bool>? reminderEnabled,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (dailyNewLimit != null) 'daily_new_limit': dailyNewLimit,
      if (desiredRetention != null) 'desired_retention': desiredRetention,
      if (reminderHour != null) 'reminder_hour': reminderHour,
      if (reminderMinute != null) 'reminder_minute': reminderMinute,
      if (weakWindowSize != null) 'weak_window_size': weakWindowSize,
      if (weakThreshold != null) 'weak_threshold': weakThreshold,
      if (reminderEnabled != null) 'reminder_enabled': reminderEnabled,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearnersCompanion copyWith({
    Value<String>? id,
    Value<String>? displayName,
    Value<int>? dailyNewLimit,
    Value<double>? desiredRetention,
    Value<int>? reminderHour,
    Value<int>? reminderMinute,
    Value<int>? weakWindowSize,
    Value<double>? weakThreshold,
    Value<bool>? reminderEnabled,
    Value<int>? rowid,
  }) {
    return LearnersCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      dailyNewLimit: dailyNewLimit ?? this.dailyNewLimit,
      desiredRetention: desiredRetention ?? this.desiredRetention,
      reminderHour: reminderHour ?? this.reminderHour,
      reminderMinute: reminderMinute ?? this.reminderMinute,
      weakWindowSize: weakWindowSize ?? this.weakWindowSize,
      weakThreshold: weakThreshold ?? this.weakThreshold,
      reminderEnabled: reminderEnabled ?? this.reminderEnabled,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (dailyNewLimit.present) {
      map['daily_new_limit'] = Variable<int>(dailyNewLimit.value);
    }
    if (desiredRetention.present) {
      map['desired_retention'] = Variable<double>(desiredRetention.value);
    }
    if (reminderHour.present) {
      map['reminder_hour'] = Variable<int>(reminderHour.value);
    }
    if (reminderMinute.present) {
      map['reminder_minute'] = Variable<int>(reminderMinute.value);
    }
    if (weakWindowSize.present) {
      map['weak_window_size'] = Variable<int>(weakWindowSize.value);
    }
    if (weakThreshold.present) {
      map['weak_threshold'] = Variable<double>(weakThreshold.value);
    }
    if (reminderEnabled.present) {
      map['reminder_enabled'] = Variable<bool>(reminderEnabled.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnersCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('dailyNewLimit: $dailyNewLimit, ')
          ..write('desiredRetention: $desiredRetention, ')
          ..write('reminderHour: $reminderHour, ')
          ..write('reminderMinute: $reminderMinute, ')
          ..write('weakWindowSize: $weakWindowSize, ')
          ..write('weakThreshold: $weakThreshold, ')
          ..write('reminderEnabled: $reminderEnabled, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $OwnedMonstersTable extends OwnedMonsters
    with TableInfo<$OwnedMonstersTable, OwnedMonsterRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $OwnedMonstersTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _speciesIdMeta = const VerificationMeta(
    'speciesId',
  );
  @override
  late final GeneratedColumn<String> speciesId = GeneratedColumn<String>(
    'species_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expMeta = const VerificationMeta('exp');
  @override
  late final GeneratedColumn<int> exp = GeneratedColumn<int>(
    'exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<DateTime, int> capturedAt =
      GeneratedColumn<int>(
        'captured_at',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<DateTime>($OwnedMonstersTable.$convertercapturedAt);
  @override
  List<GeneratedColumn> get $columns => [speciesId, exp, capturedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'owned_monsters';
  @override
  VerificationContext validateIntegrity(
    Insertable<OwnedMonsterRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('species_id')) {
      context.handle(
        _speciesIdMeta,
        speciesId.isAcceptableOrUnknown(data['species_id']!, _speciesIdMeta),
      );
    } else if (isInserting) {
      context.missing(_speciesIdMeta);
    }
    if (data.containsKey('exp')) {
      context.handle(
        _expMeta,
        exp.isAcceptableOrUnknown(data['exp']!, _expMeta),
      );
    } else if (isInserting) {
      context.missing(_expMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {speciesId};
  @override
  OwnedMonsterRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return OwnedMonsterRow(
      speciesId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}species_id'],
      )!,
      exp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}exp'],
      )!,
      capturedAt: $OwnedMonstersTable.$convertercapturedAt.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}captured_at'],
        )!,
      ),
    );
  }

  @override
  $OwnedMonstersTable createAlias(String alias) {
    return $OwnedMonstersTable(attachedDatabase, alias);
  }

  static TypeConverter<DateTime, int> $convertercapturedAt =
      const UtcMicrosConverter();
}

class OwnedMonsterRow extends DataClass implements Insertable<OwnedMonsterRow> {
  final String speciesId;
  final int exp;
  final DateTime capturedAt;
  const OwnedMonsterRow({
    required this.speciesId,
    required this.exp,
    required this.capturedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['species_id'] = Variable<String>(speciesId);
    map['exp'] = Variable<int>(exp);
    {
      map['captured_at'] = Variable<int>(
        $OwnedMonstersTable.$convertercapturedAt.toSql(capturedAt),
      );
    }
    return map;
  }

  OwnedMonstersCompanion toCompanion(bool nullToAbsent) {
    return OwnedMonstersCompanion(
      speciesId: Value(speciesId),
      exp: Value(exp),
      capturedAt: Value(capturedAt),
    );
  }

  factory OwnedMonsterRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return OwnedMonsterRow(
      speciesId: serializer.fromJson<String>(json['speciesId']),
      exp: serializer.fromJson<int>(json['exp']),
      capturedAt: serializer.fromJson<DateTime>(json['capturedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'speciesId': serializer.toJson<String>(speciesId),
      'exp': serializer.toJson<int>(exp),
      'capturedAt': serializer.toJson<DateTime>(capturedAt),
    };
  }

  OwnedMonsterRow copyWith({
    String? speciesId,
    int? exp,
    DateTime? capturedAt,
  }) => OwnedMonsterRow(
    speciesId: speciesId ?? this.speciesId,
    exp: exp ?? this.exp,
    capturedAt: capturedAt ?? this.capturedAt,
  );
  OwnedMonsterRow copyWithCompanion(OwnedMonstersCompanion data) {
    return OwnedMonsterRow(
      speciesId: data.speciesId.present ? data.speciesId.value : this.speciesId,
      exp: data.exp.present ? data.exp.value : this.exp,
      capturedAt: data.capturedAt.present
          ? data.capturedAt.value
          : this.capturedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('OwnedMonsterRow(')
          ..write('speciesId: $speciesId, ')
          ..write('exp: $exp, ')
          ..write('capturedAt: $capturedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(speciesId, exp, capturedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is OwnedMonsterRow &&
          other.speciesId == this.speciesId &&
          other.exp == this.exp &&
          other.capturedAt == this.capturedAt);
}

class OwnedMonstersCompanion extends UpdateCompanion<OwnedMonsterRow> {
  final Value<String> speciesId;
  final Value<int> exp;
  final Value<DateTime> capturedAt;
  final Value<int> rowid;
  const OwnedMonstersCompanion({
    this.speciesId = const Value.absent(),
    this.exp = const Value.absent(),
    this.capturedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  OwnedMonstersCompanion.insert({
    required String speciesId,
    required int exp,
    required DateTime capturedAt,
    this.rowid = const Value.absent(),
  }) : speciesId = Value(speciesId),
       exp = Value(exp),
       capturedAt = Value(capturedAt);
  static Insertable<OwnedMonsterRow> custom({
    Expression<String>? speciesId,
    Expression<int>? exp,
    Expression<int>? capturedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (speciesId != null) 'species_id': speciesId,
      if (exp != null) 'exp': exp,
      if (capturedAt != null) 'captured_at': capturedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  OwnedMonstersCompanion copyWith({
    Value<String>? speciesId,
    Value<int>? exp,
    Value<DateTime>? capturedAt,
    Value<int>? rowid,
  }) {
    return OwnedMonstersCompanion(
      speciesId: speciesId ?? this.speciesId,
      exp: exp ?? this.exp,
      capturedAt: capturedAt ?? this.capturedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (speciesId.present) {
      map['species_id'] = Variable<String>(speciesId.value);
    }
    if (exp.present) {
      map['exp'] = Variable<int>(exp.value);
    }
    if (capturedAt.present) {
      map['captured_at'] = Variable<int>(
        $OwnedMonstersTable.$convertercapturedAt.toSql(capturedAt.value),
      );
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('OwnedMonstersCompanion(')
          ..write('speciesId: $speciesId, ')
          ..write('exp: $exp, ')
          ..write('capturedAt: $capturedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LearnerProgressTableTable extends LearnerProgressTable
    with TableInfo<$LearnerProgressTableTable, LearnerProgressRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LearnerProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _totalExpMeta = const VerificationMeta(
    'totalExp',
  );
  @override
  late final GeneratedColumn<int> totalExp = GeneratedColumn<int>(
    'total_exp',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakCurrentMeta = const VerificationMeta(
    'streakCurrent',
  );
  @override
  late final GeneratedColumn<int> streakCurrent = GeneratedColumn<int>(
    'streak_current',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakLongestMeta = const VerificationMeta(
    'streakLongest',
  );
  @override
  late final GeneratedColumn<int> streakLongest = GeneratedColumn<int>(
    'streak_longest',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _streakLastDayMeta = const VerificationMeta(
    'streakLastDay',
  );
  @override
  late final GeneratedColumn<String> streakLastDay = GeneratedColumn<String>(
    'streak_last_day',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    totalExp,
    streakCurrent,
    streakLongest,
    streakLastDay,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'learner_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LearnerProgressRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('total_exp')) {
      context.handle(
        _totalExpMeta,
        totalExp.isAcceptableOrUnknown(data['total_exp']!, _totalExpMeta),
      );
    } else if (isInserting) {
      context.missing(_totalExpMeta);
    }
    if (data.containsKey('streak_current')) {
      context.handle(
        _streakCurrentMeta,
        streakCurrent.isAcceptableOrUnknown(
          data['streak_current']!,
          _streakCurrentMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_streakCurrentMeta);
    }
    if (data.containsKey('streak_longest')) {
      context.handle(
        _streakLongestMeta,
        streakLongest.isAcceptableOrUnknown(
          data['streak_longest']!,
          _streakLongestMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_streakLongestMeta);
    }
    if (data.containsKey('streak_last_day')) {
      context.handle(
        _streakLastDayMeta,
        streakLastDay.isAcceptableOrUnknown(
          data['streak_last_day']!,
          _streakLastDayMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LearnerProgressRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LearnerProgressRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      totalExp: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_exp'],
      )!,
      streakCurrent: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_current'],
      )!,
      streakLongest: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_longest'],
      )!,
      streakLastDay: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}streak_last_day'],
      ),
    );
  }

  @override
  $LearnerProgressTableTable createAlias(String alias) {
    return $LearnerProgressTableTable(attachedDatabase, alias);
  }
}

class LearnerProgressRow extends DataClass
    implements Insertable<LearnerProgressRow> {
  final String id;
  final int totalExp;
  final int streakCurrent;
  final int streakLongest;

  /// `YYYY-MM-DD` of the last study day, null before the first review.
  final String? streakLastDay;
  const LearnerProgressRow({
    required this.id,
    required this.totalExp,
    required this.streakCurrent,
    required this.streakLongest,
    this.streakLastDay,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['total_exp'] = Variable<int>(totalExp);
    map['streak_current'] = Variable<int>(streakCurrent);
    map['streak_longest'] = Variable<int>(streakLongest);
    if (!nullToAbsent || streakLastDay != null) {
      map['streak_last_day'] = Variable<String>(streakLastDay);
    }
    return map;
  }

  LearnerProgressTableCompanion toCompanion(bool nullToAbsent) {
    return LearnerProgressTableCompanion(
      id: Value(id),
      totalExp: Value(totalExp),
      streakCurrent: Value(streakCurrent),
      streakLongest: Value(streakLongest),
      streakLastDay: streakLastDay == null && nullToAbsent
          ? const Value.absent()
          : Value(streakLastDay),
    );
  }

  factory LearnerProgressRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LearnerProgressRow(
      id: serializer.fromJson<String>(json['id']),
      totalExp: serializer.fromJson<int>(json['totalExp']),
      streakCurrent: serializer.fromJson<int>(json['streakCurrent']),
      streakLongest: serializer.fromJson<int>(json['streakLongest']),
      streakLastDay: serializer.fromJson<String?>(json['streakLastDay']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'totalExp': serializer.toJson<int>(totalExp),
      'streakCurrent': serializer.toJson<int>(streakCurrent),
      'streakLongest': serializer.toJson<int>(streakLongest),
      'streakLastDay': serializer.toJson<String?>(streakLastDay),
    };
  }

  LearnerProgressRow copyWith({
    String? id,
    int? totalExp,
    int? streakCurrent,
    int? streakLongest,
    Value<String?> streakLastDay = const Value.absent(),
  }) => LearnerProgressRow(
    id: id ?? this.id,
    totalExp: totalExp ?? this.totalExp,
    streakCurrent: streakCurrent ?? this.streakCurrent,
    streakLongest: streakLongest ?? this.streakLongest,
    streakLastDay: streakLastDay.present
        ? streakLastDay.value
        : this.streakLastDay,
  );
  LearnerProgressRow copyWithCompanion(LearnerProgressTableCompanion data) {
    return LearnerProgressRow(
      id: data.id.present ? data.id.value : this.id,
      totalExp: data.totalExp.present ? data.totalExp.value : this.totalExp,
      streakCurrent: data.streakCurrent.present
          ? data.streakCurrent.value
          : this.streakCurrent,
      streakLongest: data.streakLongest.present
          ? data.streakLongest.value
          : this.streakLongest,
      streakLastDay: data.streakLastDay.present
          ? data.streakLastDay.value
          : this.streakLastDay,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LearnerProgressRow(')
          ..write('id: $id, ')
          ..write('totalExp: $totalExp, ')
          ..write('streakCurrent: $streakCurrent, ')
          ..write('streakLongest: $streakLongest, ')
          ..write('streakLastDay: $streakLastDay')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, totalExp, streakCurrent, streakLongest, streakLastDay);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LearnerProgressRow &&
          other.id == this.id &&
          other.totalExp == this.totalExp &&
          other.streakCurrent == this.streakCurrent &&
          other.streakLongest == this.streakLongest &&
          other.streakLastDay == this.streakLastDay);
}

class LearnerProgressTableCompanion
    extends UpdateCompanion<LearnerProgressRow> {
  final Value<String> id;
  final Value<int> totalExp;
  final Value<int> streakCurrent;
  final Value<int> streakLongest;
  final Value<String?> streakLastDay;
  final Value<int> rowid;
  const LearnerProgressTableCompanion({
    this.id = const Value.absent(),
    this.totalExp = const Value.absent(),
    this.streakCurrent = const Value.absent(),
    this.streakLongest = const Value.absent(),
    this.streakLastDay = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LearnerProgressTableCompanion.insert({
    required String id,
    required int totalExp,
    required int streakCurrent,
    required int streakLongest,
    this.streakLastDay = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       totalExp = Value(totalExp),
       streakCurrent = Value(streakCurrent),
       streakLongest = Value(streakLongest);
  static Insertable<LearnerProgressRow> custom({
    Expression<String>? id,
    Expression<int>? totalExp,
    Expression<int>? streakCurrent,
    Expression<int>? streakLongest,
    Expression<String>? streakLastDay,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (totalExp != null) 'total_exp': totalExp,
      if (streakCurrent != null) 'streak_current': streakCurrent,
      if (streakLongest != null) 'streak_longest': streakLongest,
      if (streakLastDay != null) 'streak_last_day': streakLastDay,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LearnerProgressTableCompanion copyWith({
    Value<String>? id,
    Value<int>? totalExp,
    Value<int>? streakCurrent,
    Value<int>? streakLongest,
    Value<String?>? streakLastDay,
    Value<int>? rowid,
  }) {
    return LearnerProgressTableCompanion(
      id: id ?? this.id,
      totalExp: totalExp ?? this.totalExp,
      streakCurrent: streakCurrent ?? this.streakCurrent,
      streakLongest: streakLongest ?? this.streakLongest,
      streakLastDay: streakLastDay ?? this.streakLastDay,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (totalExp.present) {
      map['total_exp'] = Variable<int>(totalExp.value);
    }
    if (streakCurrent.present) {
      map['streak_current'] = Variable<int>(streakCurrent.value);
    }
    if (streakLongest.present) {
      map['streak_longest'] = Variable<int>(streakLongest.value);
    }
    if (streakLastDay.present) {
      map['streak_last_day'] = Variable<String>(streakLastDay.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LearnerProgressTableCompanion(')
          ..write('id: $id, ')
          ..write('totalExp: $totalExp, ')
          ..write('streakCurrent: $streakCurrent, ')
          ..write('streakLongest: $streakLongest, ')
          ..write('streakLastDay: $streakLastDay, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyActivitiesTable extends DailyActivities
    with TableInfo<$DailyActivitiesTable, DailyActivityRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyActivitiesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
    'day',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reviewCountMeta = const VerificationMeta(
    'reviewCount',
  );
  @override
  late final GeneratedColumn<int> reviewCount = GeneratedColumn<int>(
    'review_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _newCardCountMeta = const VerificationMeta(
    'newCardCount',
  );
  @override
  late final GeneratedColumn<int> newCardCount = GeneratedColumn<int>(
    'new_card_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _battleCountMeta = const VerificationMeta(
    'battleCount',
  );
  @override
  late final GeneratedColumn<int> battleCount = GeneratedColumn<int>(
    'battle_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _correctCountMeta = const VerificationMeta(
    'correctCount',
  );
  @override
  late final GeneratedColumn<int> correctCount = GeneratedColumn<int>(
    'correct_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyQueueCompletedMeta =
      const VerificationMeta('dailyQueueCompleted');
  @override
  late final GeneratedColumn<bool> dailyQueueCompleted = GeneratedColumn<bool>(
    'daily_queue_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("daily_queue_completed" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [
    day,
    reviewCount,
    newCardCount,
    battleCount,
    correctCount,
    dailyQueueCompleted,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_activities';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyActivityRow> instance, {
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
    if (data.containsKey('review_count')) {
      context.handle(
        _reviewCountMeta,
        reviewCount.isAcceptableOrUnknown(
          data['review_count']!,
          _reviewCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_reviewCountMeta);
    }
    if (data.containsKey('new_card_count')) {
      context.handle(
        _newCardCountMeta,
        newCardCount.isAcceptableOrUnknown(
          data['new_card_count']!,
          _newCardCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_newCardCountMeta);
    }
    if (data.containsKey('battle_count')) {
      context.handle(
        _battleCountMeta,
        battleCount.isAcceptableOrUnknown(
          data['battle_count']!,
          _battleCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_battleCountMeta);
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_correctCountMeta);
    }
    if (data.containsKey('daily_queue_completed')) {
      context.handle(
        _dailyQueueCompletedMeta,
        dailyQueueCompleted.isAcceptableOrUnknown(
          data['daily_queue_completed']!,
          _dailyQueueCompletedMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_dailyQueueCompletedMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {day};
  @override
  DailyActivityRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyActivityRow(
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}day'],
      )!,
      reviewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_count'],
      )!,
      newCardCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}new_card_count'],
      )!,
      battleCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}battle_count'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      dailyQueueCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}daily_queue_completed'],
      )!,
    );
  }

  @override
  $DailyActivitiesTable createAlias(String alias) {
    return $DailyActivitiesTable(attachedDatabase, alias);
  }
}

class DailyActivityRow extends DataClass
    implements Insertable<DailyActivityRow> {
  final String day;
  final int reviewCount;
  final int newCardCount;
  final int battleCount;
  final int correctCount;
  final bool dailyQueueCompleted;
  const DailyActivityRow({
    required this.day,
    required this.reviewCount,
    required this.newCardCount,
    required this.battleCount,
    required this.correctCount,
    required this.dailyQueueCompleted,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['day'] = Variable<String>(day);
    map['review_count'] = Variable<int>(reviewCount);
    map['new_card_count'] = Variable<int>(newCardCount);
    map['battle_count'] = Variable<int>(battleCount);
    map['correct_count'] = Variable<int>(correctCount);
    map['daily_queue_completed'] = Variable<bool>(dailyQueueCompleted);
    return map;
  }

  DailyActivitiesCompanion toCompanion(bool nullToAbsent) {
    return DailyActivitiesCompanion(
      day: Value(day),
      reviewCount: Value(reviewCount),
      newCardCount: Value(newCardCount),
      battleCount: Value(battleCount),
      correctCount: Value(correctCount),
      dailyQueueCompleted: Value(dailyQueueCompleted),
    );
  }

  factory DailyActivityRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyActivityRow(
      day: serializer.fromJson<String>(json['day']),
      reviewCount: serializer.fromJson<int>(json['reviewCount']),
      newCardCount: serializer.fromJson<int>(json['newCardCount']),
      battleCount: serializer.fromJson<int>(json['battleCount']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      dailyQueueCompleted: serializer.fromJson<bool>(
        json['dailyQueueCompleted'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'day': serializer.toJson<String>(day),
      'reviewCount': serializer.toJson<int>(reviewCount),
      'newCardCount': serializer.toJson<int>(newCardCount),
      'battleCount': serializer.toJson<int>(battleCount),
      'correctCount': serializer.toJson<int>(correctCount),
      'dailyQueueCompleted': serializer.toJson<bool>(dailyQueueCompleted),
    };
  }

  DailyActivityRow copyWith({
    String? day,
    int? reviewCount,
    int? newCardCount,
    int? battleCount,
    int? correctCount,
    bool? dailyQueueCompleted,
  }) => DailyActivityRow(
    day: day ?? this.day,
    reviewCount: reviewCount ?? this.reviewCount,
    newCardCount: newCardCount ?? this.newCardCount,
    battleCount: battleCount ?? this.battleCount,
    correctCount: correctCount ?? this.correctCount,
    dailyQueueCompleted: dailyQueueCompleted ?? this.dailyQueueCompleted,
  );
  DailyActivityRow copyWithCompanion(DailyActivitiesCompanion data) {
    return DailyActivityRow(
      day: data.day.present ? data.day.value : this.day,
      reviewCount: data.reviewCount.present
          ? data.reviewCount.value
          : this.reviewCount,
      newCardCount: data.newCardCount.present
          ? data.newCardCount.value
          : this.newCardCount,
      battleCount: data.battleCount.present
          ? data.battleCount.value
          : this.battleCount,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      dailyQueueCompleted: data.dailyQueueCompleted.present
          ? data.dailyQueueCompleted.value
          : this.dailyQueueCompleted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyActivityRow(')
          ..write('day: $day, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('newCardCount: $newCardCount, ')
          ..write('battleCount: $battleCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('dailyQueueCompleted: $dailyQueueCompleted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    day,
    reviewCount,
    newCardCount,
    battleCount,
    correctCount,
    dailyQueueCompleted,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyActivityRow &&
          other.day == this.day &&
          other.reviewCount == this.reviewCount &&
          other.newCardCount == this.newCardCount &&
          other.battleCount == this.battleCount &&
          other.correctCount == this.correctCount &&
          other.dailyQueueCompleted == this.dailyQueueCompleted);
}

class DailyActivitiesCompanion extends UpdateCompanion<DailyActivityRow> {
  final Value<String> day;
  final Value<int> reviewCount;
  final Value<int> newCardCount;
  final Value<int> battleCount;
  final Value<int> correctCount;
  final Value<bool> dailyQueueCompleted;
  final Value<int> rowid;
  const DailyActivitiesCompanion({
    this.day = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.newCardCount = const Value.absent(),
    this.battleCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.dailyQueueCompleted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyActivitiesCompanion.insert({
    required String day,
    required int reviewCount,
    required int newCardCount,
    required int battleCount,
    required int correctCount,
    required bool dailyQueueCompleted,
    this.rowid = const Value.absent(),
  }) : day = Value(day),
       reviewCount = Value(reviewCount),
       newCardCount = Value(newCardCount),
       battleCount = Value(battleCount),
       correctCount = Value(correctCount),
       dailyQueueCompleted = Value(dailyQueueCompleted);
  static Insertable<DailyActivityRow> custom({
    Expression<String>? day,
    Expression<int>? reviewCount,
    Expression<int>? newCardCount,
    Expression<int>? battleCount,
    Expression<int>? correctCount,
    Expression<bool>? dailyQueueCompleted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (day != null) 'day': day,
      if (reviewCount != null) 'review_count': reviewCount,
      if (newCardCount != null) 'new_card_count': newCardCount,
      if (battleCount != null) 'battle_count': battleCount,
      if (correctCount != null) 'correct_count': correctCount,
      if (dailyQueueCompleted != null)
        'daily_queue_completed': dailyQueueCompleted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyActivitiesCompanion copyWith({
    Value<String>? day,
    Value<int>? reviewCount,
    Value<int>? newCardCount,
    Value<int>? battleCount,
    Value<int>? correctCount,
    Value<bool>? dailyQueueCompleted,
    Value<int>? rowid,
  }) {
    return DailyActivitiesCompanion(
      day: day ?? this.day,
      reviewCount: reviewCount ?? this.reviewCount,
      newCardCount: newCardCount ?? this.newCardCount,
      battleCount: battleCount ?? this.battleCount,
      correctCount: correctCount ?? this.correctCount,
      dailyQueueCompleted: dailyQueueCompleted ?? this.dailyQueueCompleted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (reviewCount.present) {
      map['review_count'] = Variable<int>(reviewCount.value);
    }
    if (newCardCount.present) {
      map['new_card_count'] = Variable<int>(newCardCount.value);
    }
    if (battleCount.present) {
      map['battle_count'] = Variable<int>(battleCount.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (dailyQueueCompleted.present) {
      map['daily_queue_completed'] = Variable<bool>(dailyQueueCompleted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DailyActivitiesCompanion(')
          ..write('day: $day, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('newCardCount: $newCardCount, ')
          ..write('battleCount: $battleCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('dailyQueueCompleted: $dailyQueueCompleted, ')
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
  late final $ReviewLogsTable reviewLogs = $ReviewLogsTable(this);
  late final $LearnersTable learners = $LearnersTable(this);
  late final $OwnedMonstersTable ownedMonsters = $OwnedMonstersTable(this);
  late final $LearnerProgressTableTable learnerProgressTable =
      $LearnerProgressTableTable(this);
  late final $DailyActivitiesTable dailyActivities = $DailyActivitiesTable(
    this,
  );
  late final Index idxCardsDeckStateDue = Index(
    'idx_cards_deck_state_due',
    'CREATE INDEX idx_cards_deck_state_due ON cards (deck_id, state, due_at)',
  );
  late final Index idxCardsDeckHeadwordKey = Index(
    'idx_cards_deck_headword_key',
    'CREATE INDEX idx_cards_deck_headword_key ON cards (deck_id, headword_key)',
  );
  late final Index idxReviewLogsCardTime = Index(
    'idx_review_logs_card_time',
    'CREATE INDEX idx_review_logs_card_time ON review_logs (card_id, reviewed_at)',
  );
  late final Index idxReviewLogsTime = Index(
    'idx_review_logs_time',
    'CREATE INDEX idx_review_logs_time ON review_logs (reviewed_at)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    decks,
    cards,
    reviewLogs,
    learners,
    ownedMonsters,
    learnerProgressTable,
    dailyActivities,
    idxCardsDeckStateDue,
    idxCardsDeckHeadwordKey,
    idxReviewLogsCardTime,
    idxReviewLogsTime,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'decks',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('cards', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'cards',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('review_logs', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DecksTableCreateCompanionBuilder =
    DecksCompanion Function({
      required String id,
      required String name,
      required DeckSource source,
      Value<String?> builtInVersion,
      Value<int> rowid,
    });
typedef $$DecksTableUpdateCompanionBuilder =
    DecksCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<DeckSource> source,
      Value<String?> builtInVersion,
      Value<int> rowid,
    });

final class $$DecksTableReferences
    extends BaseReferences<_$AppDatabase, $DecksTable, DeckRow> {
  $$DecksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$CardsTable, List<CardRow>> _cardsRefsTable(
    _$AppDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.cards,
    aliasName: 'decks__id__cards__deck_id',
  );

  $$CardsTableProcessedTableManager get cardsRefs {
    final manager = $$CardsTableTableManager(
      $_db,
      $_db.cards,
    ).filter((f) => f.deckId.id.sqlEquals($_itemColumn<String>('id')!));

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
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DeckSource, DeckSource, String> get source =>
      $composableBuilder(
        column: $table.source,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get builtInVersion => $composableBuilder(
    column: $table.builtInVersion,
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
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get builtInVersion => $composableBuilder(
    column: $table.builtInVersion,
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
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DeckSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get builtInVersion => $composableBuilder(
    column: $table.builtInVersion,
    builder: (column) => column,
  );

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
          DeckRow,
          $$DecksTableFilterComposer,
          $$DecksTableOrderingComposer,
          $$DecksTableAnnotationComposer,
          $$DecksTableCreateCompanionBuilder,
          $$DecksTableUpdateCompanionBuilder,
          (DeckRow, $$DecksTableReferences),
          DeckRow,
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
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DeckSource> source = const Value.absent(),
                Value<String?> builtInVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DecksCompanion(
                id: id,
                name: name,
                source: source,
                builtInVersion: builtInVersion,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required DeckSource source,
                Value<String?> builtInVersion = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DecksCompanion.insert(
                id: id,
                name: name,
                source: source,
                builtInVersion: builtInVersion,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DecksTable, DeckRow>(table),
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
                      DeckRow,
                      $DecksTable,
                      CardRow,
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
      DeckRow,
      $$DecksTableFilterComposer,
      $$DecksTableOrderingComposer,
      $$DecksTableAnnotationComposer,
      $$DecksTableCreateCompanionBuilder,
      $$DecksTableUpdateCompanionBuilder,
      (DeckRow, $$DecksTableReferences),
      DeckRow,
      PrefetchHooks Function({bool cardsRefs})
    >;
typedef $$CardsTableCreateCompanionBuilder =
    CardsCompanion Function({
      required String id,
      required String deckId,
      required String headword,
      required String headwordKey,
      required String meaningZh,
      Value<String?> partOfSpeech,
      Value<String?> phonetic,
      Value<String?> exampleSentence,
      Value<String?> audioRef,
      required CardState state,
      Value<int?> learningStep,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<DateTime?> lastReviewedAt,
      Value<DateTime?> dueAt,
      required int scheduledDays,
      required int reps,
      required int lapses,
      Value<int> rowid,
    });
typedef $$CardsTableUpdateCompanionBuilder =
    CardsCompanion Function({
      Value<String> id,
      Value<String> deckId,
      Value<String> headword,
      Value<String> headwordKey,
      Value<String> meaningZh,
      Value<String?> partOfSpeech,
      Value<String?> phonetic,
      Value<String?> exampleSentence,
      Value<String?> audioRef,
      Value<CardState> state,
      Value<int?> learningStep,
      Value<double?> stability,
      Value<double?> difficulty,
      Value<DateTime?> lastReviewedAt,
      Value<DateTime?> dueAt,
      Value<int> scheduledDays,
      Value<int> reps,
      Value<int> lapses,
      Value<int> rowid,
    });

final class $$CardsTableReferences
    extends BaseReferences<_$AppDatabase, $CardsTable, CardRow> {
  $$CardsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DecksTable _deckIdTable(_$AppDatabase db) =>
      db.decks.createAlias('cards__deck_id__decks__id');

  $$DecksTableProcessedTableManager get deckId {
    final $_column = $_itemColumn<String>('deck_id')!;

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

  static MultiTypedResultKey<$ReviewLogsTable, List<ReviewLogRow>>
  _reviewLogsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.reviewLogs,
    aliasName: 'cards__id__review_logs__card_id',
  );

  $$ReviewLogsTableProcessedTableManager get reviewLogsRefs {
    final manager = $$ReviewLogsTableTableManager(
      $_db,
      $_db.reviewLogs,
    ).filter((f) => f.cardId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_reviewLogsRefsTable($_db));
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
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headword => $composableBuilder(
    column: $table.headword,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get headwordKey => $composableBuilder(
    column: $table.headwordKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get meaningZh => $composableBuilder(
    column: $table.meaningZh,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exampleSentence => $composableBuilder(
    column: $table.exampleSentence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get audioRef => $composableBuilder(
    column: $table.audioRef,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<CardState, CardState, String> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get learningStep => $composableBuilder(
    column: $table.learningStep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get lastReviewedAt =>
      $composableBuilder(
        column: $table.lastReviewedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<DateTime?, DateTime, int> get dueAt =>
      $composableBuilder(
        column: $table.dueAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lapses => $composableBuilder(
    column: $table.lapses,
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

  Expression<bool> reviewLogsRefs(
    Expression<bool> Function($$ReviewLogsTableFilterComposer f) f,
  ) {
    final $$ReviewLogsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableFilterComposer(
            $db: $db,
            $table: $db.reviewLogs,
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
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headword => $composableBuilder(
    column: $table.headword,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get headwordKey => $composableBuilder(
    column: $table.headwordKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get meaningZh => $composableBuilder(
    column: $table.meaningZh,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get phonetic => $composableBuilder(
    column: $table.phonetic,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exampleSentence => $composableBuilder(
    column: $table.exampleSentence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get audioRef => $composableBuilder(
    column: $table.audioRef,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get learningStep => $composableBuilder(
    column: $table.learningStep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get stability => $composableBuilder(
    column: $table.stability,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewedAt => $composableBuilder(
    column: $table.lastReviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dueAt => $composableBuilder(
    column: $table.dueAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lapses => $composableBuilder(
    column: $table.lapses,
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
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get headword =>
      $composableBuilder(column: $table.headword, builder: (column) => column);

  GeneratedColumn<String> get headwordKey => $composableBuilder(
    column: $table.headwordKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get meaningZh =>
      $composableBuilder(column: $table.meaningZh, builder: (column) => column);

  GeneratedColumn<String> get partOfSpeech => $composableBuilder(
    column: $table.partOfSpeech,
    builder: (column) => column,
  );

  GeneratedColumn<String> get phonetic =>
      $composableBuilder(column: $table.phonetic, builder: (column) => column);

  GeneratedColumn<String> get exampleSentence => $composableBuilder(
    column: $table.exampleSentence,
    builder: (column) => column,
  );

  GeneratedColumn<String> get audioRef =>
      $composableBuilder(column: $table.audioRef, builder: (column) => column);

  GeneratedColumnWithTypeConverter<CardState, String> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get learningStep => $composableBuilder(
    column: $table.learningStep,
    builder: (column) => column,
  );

  GeneratedColumn<double> get stability =>
      $composableBuilder(column: $table.stability, builder: (column) => column);

  GeneratedColumn<double> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<DateTime?, int> get lastReviewedAt =>
      $composableBuilder(
        column: $table.lastReviewedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<DateTime?, int> get dueAt =>
      $composableBuilder(column: $table.dueAt, builder: (column) => column);

  GeneratedColumn<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<int> get lapses =>
      $composableBuilder(column: $table.lapses, builder: (column) => column);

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

  Expression<T> reviewLogsRefs<T extends Object>(
    Expression<T> Function($$ReviewLogsTableAnnotationComposer a) f,
  ) {
    final $$ReviewLogsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.reviewLogs,
      getReferencedColumn: (t) => t.cardId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ReviewLogsTableAnnotationComposer(
            $db: $db,
            $table: $db.reviewLogs,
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
          CardRow,
          $$CardsTableFilterComposer,
          $$CardsTableOrderingComposer,
          $$CardsTableAnnotationComposer,
          $$CardsTableCreateCompanionBuilder,
          $$CardsTableUpdateCompanionBuilder,
          (CardRow, $$CardsTableReferences),
          CardRow,
          PrefetchHooks Function({bool deckId, bool reviewLogsRefs})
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
                Value<String> id = const Value.absent(),
                Value<String> deckId = const Value.absent(),
                Value<String> headword = const Value.absent(),
                Value<String> headwordKey = const Value.absent(),
                Value<String> meaningZh = const Value.absent(),
                Value<String?> partOfSpeech = const Value.absent(),
                Value<String?> phonetic = const Value.absent(),
                Value<String?> exampleSentence = const Value.absent(),
                Value<String?> audioRef = const Value.absent(),
                Value<CardState> state = const Value.absent(),
                Value<int?> learningStep = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<int> lapses = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion(
                id: id,
                deckId: deckId,
                headword: headword,
                headwordKey: headwordKey,
                meaningZh: meaningZh,
                partOfSpeech: partOfSpeech,
                phonetic: phonetic,
                exampleSentence: exampleSentence,
                audioRef: audioRef,
                state: state,
                learningStep: learningStep,
                stability: stability,
                difficulty: difficulty,
                lastReviewedAt: lastReviewedAt,
                dueAt: dueAt,
                scheduledDays: scheduledDays,
                reps: reps,
                lapses: lapses,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String deckId,
                required String headword,
                required String headwordKey,
                required String meaningZh,
                Value<String?> partOfSpeech = const Value.absent(),
                Value<String?> phonetic = const Value.absent(),
                Value<String?> exampleSentence = const Value.absent(),
                Value<String?> audioRef = const Value.absent(),
                required CardState state,
                Value<int?> learningStep = const Value.absent(),
                Value<double?> stability = const Value.absent(),
                Value<double?> difficulty = const Value.absent(),
                Value<DateTime?> lastReviewedAt = const Value.absent(),
                Value<DateTime?> dueAt = const Value.absent(),
                required int scheduledDays,
                required int reps,
                required int lapses,
                Value<int> rowid = const Value.absent(),
              }) => CardsCompanion.insert(
                id: id,
                deckId: deckId,
                headword: headword,
                headwordKey: headwordKey,
                meaningZh: meaningZh,
                partOfSpeech: partOfSpeech,
                phonetic: phonetic,
                exampleSentence: exampleSentence,
                audioRef: audioRef,
                state: state,
                learningStep: learningStep,
                stability: stability,
                difficulty: difficulty,
                lastReviewedAt: lastReviewedAt,
                dueAt: dueAt,
                scheduledDays: scheduledDays,
                reps: reps,
                lapses: lapses,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CardsTable, CardRow>(table),
                  $$CardsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({deckId = false, reviewLogsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (reviewLogsRefs) db.reviewLogs],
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
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.deckId,
                                referencedTable: $$CardsTableReferences
                                    ._deckIdTable(db),
                                referencedColumn: $$CardsTableReferences
                                    ._deckIdTable(db)
                                    .id,
                              )
                              as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (reviewLogsRefs)
                    await $_getPrefetchedDataByColumns<
                      CardRow,
                      $CardsTable,
                      ReviewLogRow,
                      $ReviewLogsTable
                    >(
                      currentTable: table,
                      referencedTable: $$CardsTableReferences
                          ._reviewLogsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$CardsTableReferences(db, table, p0).reviewLogsRefs,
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
      CardRow,
      $$CardsTableFilterComposer,
      $$CardsTableOrderingComposer,
      $$CardsTableAnnotationComposer,
      $$CardsTableCreateCompanionBuilder,
      $$CardsTableUpdateCompanionBuilder,
      (CardRow, $$CardsTableReferences),
      CardRow,
      PrefetchHooks Function({bool deckId, bool reviewLogsRefs})
    >;
typedef $$ReviewLogsTableCreateCompanionBuilder =
    ReviewLogsCompanion Function({
      required String id,
      required String cardId,
      required Rating rating,
      required ReviewSource source,
      required DateTime reviewedAt,
      required CardState stateBefore,
      required int scheduledDays,
      required bool affectsSchedule,
      Value<int> rowid,
    });
typedef $$ReviewLogsTableUpdateCompanionBuilder =
    ReviewLogsCompanion Function({
      Value<String> id,
      Value<String> cardId,
      Value<Rating> rating,
      Value<ReviewSource> source,
      Value<DateTime> reviewedAt,
      Value<CardState> stateBefore,
      Value<int> scheduledDays,
      Value<bool> affectsSchedule,
      Value<int> rowid,
    });

final class $$ReviewLogsTableReferences
    extends BaseReferences<_$AppDatabase, $ReviewLogsTable, ReviewLogRow> {
  $$ReviewLogsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $CardsTable _cardIdTable(_$AppDatabase db) =>
      db.cards.createAlias('review_logs__card_id__cards__id');

  $$CardsTableProcessedTableManager get cardId {
    final $_column = $_itemColumn<String>('card_id')!;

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

class $$ReviewLogsTableFilterComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Rating, Rating, String> get rating =>
      $composableBuilder(
        column: $table.rating,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<ReviewSource, ReviewSource, String>
  get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get reviewedAt =>
      $composableBuilder(
        column: $table.reviewedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnWithTypeConverterFilters<CardState, CardState, String>
  get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get affectsSchedule => $composableBuilder(
    column: $table.affectsSchedule,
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

class $$ReviewLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rating => $composableBuilder(
    column: $table.rating,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewedAt => $composableBuilder(
    column: $table.reviewedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stateBefore => $composableBuilder(
    column: $table.stateBefore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get affectsSchedule => $composableBuilder(
    column: $table.affectsSchedule,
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

class $$ReviewLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReviewLogsTable> {
  $$ReviewLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<Rating, String> get rating =>
      $composableBuilder(column: $table.rating, builder: (column) => column);

  GeneratedColumnWithTypeConverter<ReviewSource, String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get reviewedAt =>
      $composableBuilder(
        column: $table.reviewedAt,
        builder: (column) => column,
      );

  GeneratedColumnWithTypeConverter<CardState, String> get stateBefore =>
      $composableBuilder(
        column: $table.stateBefore,
        builder: (column) => column,
      );

  GeneratedColumn<int> get scheduledDays => $composableBuilder(
    column: $table.scheduledDays,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get affectsSchedule => $composableBuilder(
    column: $table.affectsSchedule,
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

class $$ReviewLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReviewLogsTable,
          ReviewLogRow,
          $$ReviewLogsTableFilterComposer,
          $$ReviewLogsTableOrderingComposer,
          $$ReviewLogsTableAnnotationComposer,
          $$ReviewLogsTableCreateCompanionBuilder,
          $$ReviewLogsTableUpdateCompanionBuilder,
          (ReviewLogRow, $$ReviewLogsTableReferences),
          ReviewLogRow,
          PrefetchHooks Function({bool cardId})
        > {
  $$ReviewLogsTableTableManager(_$AppDatabase db, $ReviewLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReviewLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReviewLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReviewLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> cardId = const Value.absent(),
                Value<Rating> rating = const Value.absent(),
                Value<ReviewSource> source = const Value.absent(),
                Value<DateTime> reviewedAt = const Value.absent(),
                Value<CardState> stateBefore = const Value.absent(),
                Value<int> scheduledDays = const Value.absent(),
                Value<bool> affectsSchedule = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion(
                id: id,
                cardId: cardId,
                rating: rating,
                source: source,
                reviewedAt: reviewedAt,
                stateBefore: stateBefore,
                scheduledDays: scheduledDays,
                affectsSchedule: affectsSchedule,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String cardId,
                required Rating rating,
                required ReviewSource source,
                required DateTime reviewedAt,
                required CardState stateBefore,
                required int scheduledDays,
                required bool affectsSchedule,
                Value<int> rowid = const Value.absent(),
              }) => ReviewLogsCompanion.insert(
                id: id,
                cardId: cardId,
                rating: rating,
                source: source,
                reviewedAt: reviewedAt,
                stateBefore: stateBefore,
                scheduledDays: scheduledDays,
                affectsSchedule: affectsSchedule,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReviewLogsTable, ReviewLogRow>(table),
                  $$ReviewLogsTableReferences(db, table, e),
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
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.cardId,
                                referencedTable: $$ReviewLogsTableReferences
                                    ._cardIdTable(db),
                                referencedColumn: $$ReviewLogsTableReferences
                                    ._cardIdTable(db)
                                    .id,
                              )
                              as T;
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

typedef $$ReviewLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReviewLogsTable,
      ReviewLogRow,
      $$ReviewLogsTableFilterComposer,
      $$ReviewLogsTableOrderingComposer,
      $$ReviewLogsTableAnnotationComposer,
      $$ReviewLogsTableCreateCompanionBuilder,
      $$ReviewLogsTableUpdateCompanionBuilder,
      (ReviewLogRow, $$ReviewLogsTableReferences),
      ReviewLogRow,
      PrefetchHooks Function({bool cardId})
    >;
typedef $$LearnersTableCreateCompanionBuilder =
    LearnersCompanion Function({
      required String id,
      required String displayName,
      required int dailyNewLimit,
      required double desiredRetention,
      required int reminderHour,
      required int reminderMinute,
      required int weakWindowSize,
      required double weakThreshold,
      Value<bool> reminderEnabled,
      Value<int> rowid,
    });
typedef $$LearnersTableUpdateCompanionBuilder =
    LearnersCompanion Function({
      Value<String> id,
      Value<String> displayName,
      Value<int> dailyNewLimit,
      Value<double> desiredRetention,
      Value<int> reminderHour,
      Value<int> reminderMinute,
      Value<int> weakWindowSize,
      Value<double> weakThreshold,
      Value<bool> reminderEnabled,
      Value<int> rowid,
    });

class $$LearnersTableFilterComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyNewLimit => $composableBuilder(
    column: $table.dailyNewLimit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weakWindowSize => $composableBuilder(
    column: $table.weakWindowSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weakThreshold => $composableBuilder(
    column: $table.weakThreshold,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnersTableOrderingComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyNewLimit => $composableBuilder(
    column: $table.dailyNewLimit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weakWindowSize => $composableBuilder(
    column: $table.weakWindowSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weakThreshold => $composableBuilder(
    column: $table.weakThreshold,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnersTableAnnotationComposer
    extends Composer<_$AppDatabase, $LearnersTable> {
  $$LearnersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyNewLimit => $composableBuilder(
    column: $table.dailyNewLimit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get desiredRetention => $composableBuilder(
    column: $table.desiredRetention,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderHour => $composableBuilder(
    column: $table.reminderHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get reminderMinute => $composableBuilder(
    column: $table.reminderMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weakWindowSize => $composableBuilder(
    column: $table.weakWindowSize,
    builder: (column) => column,
  );

  GeneratedColumn<double> get weakThreshold => $composableBuilder(
    column: $table.weakThreshold,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get reminderEnabled => $composableBuilder(
    column: $table.reminderEnabled,
    builder: (column) => column,
  );
}

class $$LearnersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LearnersTable,
          LearnerRow,
          $$LearnersTableFilterComposer,
          $$LearnersTableOrderingComposer,
          $$LearnersTableAnnotationComposer,
          $$LearnersTableCreateCompanionBuilder,
          $$LearnersTableUpdateCompanionBuilder,
          (
            LearnerRow,
            BaseReferences<_$AppDatabase, $LearnersTable, LearnerRow>,
          ),
          LearnerRow,
          PrefetchHooks Function()
        > {
  $$LearnersTableTableManager(_$AppDatabase db, $LearnersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LearnersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<int> dailyNewLimit = const Value.absent(),
                Value<double> desiredRetention = const Value.absent(),
                Value<int> reminderHour = const Value.absent(),
                Value<int> reminderMinute = const Value.absent(),
                Value<int> weakWindowSize = const Value.absent(),
                Value<double> weakThreshold = const Value.absent(),
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnersCompanion(
                id: id,
                displayName: displayName,
                dailyNewLimit: dailyNewLimit,
                desiredRetention: desiredRetention,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                weakWindowSize: weakWindowSize,
                weakThreshold: weakThreshold,
                reminderEnabled: reminderEnabled,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String displayName,
                required int dailyNewLimit,
                required double desiredRetention,
                required int reminderHour,
                required int reminderMinute,
                required int weakWindowSize,
                required double weakThreshold,
                Value<bool> reminderEnabled = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnersCompanion.insert(
                id: id,
                displayName: displayName,
                dailyNewLimit: dailyNewLimit,
                desiredRetention: desiredRetention,
                reminderHour: reminderHour,
                reminderMinute: reminderMinute,
                weakWindowSize: weakWindowSize,
                weakThreshold: weakThreshold,
                reminderEnabled: reminderEnabled,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnersTable, LearnerRow>(table),
                  BaseReferences<_$AppDatabase, $LearnersTable, LearnerRow>(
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

typedef $$LearnersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LearnersTable,
      LearnerRow,
      $$LearnersTableFilterComposer,
      $$LearnersTableOrderingComposer,
      $$LearnersTableAnnotationComposer,
      $$LearnersTableCreateCompanionBuilder,
      $$LearnersTableUpdateCompanionBuilder,
      (LearnerRow, BaseReferences<_$AppDatabase, $LearnersTable, LearnerRow>),
      LearnerRow,
      PrefetchHooks Function()
    >;
typedef $$OwnedMonstersTableCreateCompanionBuilder =
    OwnedMonstersCompanion Function({
      required String speciesId,
      required int exp,
      required DateTime capturedAt,
      Value<int> rowid,
    });
typedef $$OwnedMonstersTableUpdateCompanionBuilder =
    OwnedMonstersCompanion Function({
      Value<String> speciesId,
      Value<int> exp,
      Value<DateTime> capturedAt,
      Value<int> rowid,
    });

class $$OwnedMonstersTableFilterComposer
    extends Composer<_$AppDatabase, $OwnedMonstersTable> {
  $$OwnedMonstersTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get exp => $composableBuilder(
    column: $table.exp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<DateTime, DateTime, int> get capturedAt =>
      $composableBuilder(
        column: $table.capturedAt,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );
}

class $$OwnedMonstersTableOrderingComposer
    extends Composer<_$AppDatabase, $OwnedMonstersTable> {
  $$OwnedMonstersTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get speciesId => $composableBuilder(
    column: $table.speciesId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get exp => $composableBuilder(
    column: $table.exp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get capturedAt => $composableBuilder(
    column: $table.capturedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$OwnedMonstersTableAnnotationComposer
    extends Composer<_$AppDatabase, $OwnedMonstersTable> {
  $$OwnedMonstersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get speciesId =>
      $composableBuilder(column: $table.speciesId, builder: (column) => column);

  GeneratedColumn<int> get exp =>
      $composableBuilder(column: $table.exp, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DateTime, int> get capturedAt =>
      $composableBuilder(
        column: $table.capturedAt,
        builder: (column) => column,
      );
}

class $$OwnedMonstersTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $OwnedMonstersTable,
          OwnedMonsterRow,
          $$OwnedMonstersTableFilterComposer,
          $$OwnedMonstersTableOrderingComposer,
          $$OwnedMonstersTableAnnotationComposer,
          $$OwnedMonstersTableCreateCompanionBuilder,
          $$OwnedMonstersTableUpdateCompanionBuilder,
          (
            OwnedMonsterRow,
            BaseReferences<_$AppDatabase, $OwnedMonstersTable, OwnedMonsterRow>,
          ),
          OwnedMonsterRow,
          PrefetchHooks Function()
        > {
  $$OwnedMonstersTableTableManager(_$AppDatabase db, $OwnedMonstersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$OwnedMonstersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$OwnedMonstersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$OwnedMonstersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> speciesId = const Value.absent(),
                Value<int> exp = const Value.absent(),
                Value<DateTime> capturedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => OwnedMonstersCompanion(
                speciesId: speciesId,
                exp: exp,
                capturedAt: capturedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String speciesId,
                required int exp,
                required DateTime capturedAt,
                Value<int> rowid = const Value.absent(),
              }) => OwnedMonstersCompanion.insert(
                speciesId: speciesId,
                exp: exp,
                capturedAt: capturedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$OwnedMonstersTable, OwnedMonsterRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $OwnedMonstersTable,
                    OwnedMonsterRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$OwnedMonstersTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $OwnedMonstersTable,
      OwnedMonsterRow,
      $$OwnedMonstersTableFilterComposer,
      $$OwnedMonstersTableOrderingComposer,
      $$OwnedMonstersTableAnnotationComposer,
      $$OwnedMonstersTableCreateCompanionBuilder,
      $$OwnedMonstersTableUpdateCompanionBuilder,
      (
        OwnedMonsterRow,
        BaseReferences<_$AppDatabase, $OwnedMonstersTable, OwnedMonsterRow>,
      ),
      OwnedMonsterRow,
      PrefetchHooks Function()
    >;
typedef $$LearnerProgressTableTableCreateCompanionBuilder =
    LearnerProgressTableCompanion Function({
      required String id,
      required int totalExp,
      required int streakCurrent,
      required int streakLongest,
      Value<String?> streakLastDay,
      Value<int> rowid,
    });
typedef $$LearnerProgressTableTableUpdateCompanionBuilder =
    LearnerProgressTableCompanion Function({
      Value<String> id,
      Value<int> totalExp,
      Value<int> streakCurrent,
      Value<int> streakLongest,
      Value<String?> streakLastDay,
      Value<int> rowid,
    });

class $$LearnerProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $LearnerProgressTableTable> {
  $$LearnerProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalExp => $composableBuilder(
    column: $table.totalExp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakCurrent => $composableBuilder(
    column: $table.streakCurrent,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakLongest => $composableBuilder(
    column: $table.streakLongest,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get streakLastDay => $composableBuilder(
    column: $table.streakLastDay,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LearnerProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $LearnerProgressTableTable> {
  $$LearnerProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalExp => $composableBuilder(
    column: $table.totalExp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakCurrent => $composableBuilder(
    column: $table.streakCurrent,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakLongest => $composableBuilder(
    column: $table.streakLongest,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get streakLastDay => $composableBuilder(
    column: $table.streakLastDay,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LearnerProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $LearnerProgressTableTable> {
  $$LearnerProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get totalExp =>
      $composableBuilder(column: $table.totalExp, builder: (column) => column);

  GeneratedColumn<int> get streakCurrent => $composableBuilder(
    column: $table.streakCurrent,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakLongest => $composableBuilder(
    column: $table.streakLongest,
    builder: (column) => column,
  );

  GeneratedColumn<String> get streakLastDay => $composableBuilder(
    column: $table.streakLastDay,
    builder: (column) => column,
  );
}

class $$LearnerProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LearnerProgressTableTable,
          LearnerProgressRow,
          $$LearnerProgressTableTableFilterComposer,
          $$LearnerProgressTableTableOrderingComposer,
          $$LearnerProgressTableTableAnnotationComposer,
          $$LearnerProgressTableTableCreateCompanionBuilder,
          $$LearnerProgressTableTableUpdateCompanionBuilder,
          (
            LearnerProgressRow,
            BaseReferences<
              _$AppDatabase,
              $LearnerProgressTableTable,
              LearnerProgressRow
            >,
          ),
          LearnerProgressRow,
          PrefetchHooks Function()
        > {
  $$LearnerProgressTableTableTableManager(
    _$AppDatabase db,
    $LearnerProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LearnerProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LearnerProgressTableTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LearnerProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> totalExp = const Value.absent(),
                Value<int> streakCurrent = const Value.absent(),
                Value<int> streakLongest = const Value.absent(),
                Value<String?> streakLastDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnerProgressTableCompanion(
                id: id,
                totalExp: totalExp,
                streakCurrent: streakCurrent,
                streakLongest: streakLongest,
                streakLastDay: streakLastDay,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int totalExp,
                required int streakCurrent,
                required int streakLongest,
                Value<String?> streakLastDay = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LearnerProgressTableCompanion.insert(
                id: id,
                totalExp: totalExp,
                streakCurrent: streakCurrent,
                streakLongest: streakLongest,
                streakLastDay: streakLastDay,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LearnerProgressTableTable, LearnerProgressRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LearnerProgressTableTable,
                    LearnerProgressRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LearnerProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LearnerProgressTableTable,
      LearnerProgressRow,
      $$LearnerProgressTableTableFilterComposer,
      $$LearnerProgressTableTableOrderingComposer,
      $$LearnerProgressTableTableAnnotationComposer,
      $$LearnerProgressTableTableCreateCompanionBuilder,
      $$LearnerProgressTableTableUpdateCompanionBuilder,
      (
        LearnerProgressRow,
        BaseReferences<
          _$AppDatabase,
          $LearnerProgressTableTable,
          LearnerProgressRow
        >,
      ),
      LearnerProgressRow,
      PrefetchHooks Function()
    >;
typedef $$DailyActivitiesTableCreateCompanionBuilder =
    DailyActivitiesCompanion Function({
      required String day,
      required int reviewCount,
      required int newCardCount,
      required int battleCount,
      required int correctCount,
      required bool dailyQueueCompleted,
      Value<int> rowid,
    });
typedef $$DailyActivitiesTableUpdateCompanionBuilder =
    DailyActivitiesCompanion Function({
      Value<String> day,
      Value<int> reviewCount,
      Value<int> newCardCount,
      Value<int> battleCount,
      Value<int> correctCount,
      Value<bool> dailyQueueCompleted,
      Value<int> rowid,
    });

class $$DailyActivitiesTableFilterComposer
    extends Composer<_$AppDatabase, $DailyActivitiesTable> {
  $$DailyActivitiesTableFilterComposer({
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

  ColumnFilters<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newCardCount => $composableBuilder(
    column: $table.newCardCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get battleCount => $composableBuilder(
    column: $table.battleCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dailyQueueCompleted => $composableBuilder(
    column: $table.dailyQueueCompleted,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyActivitiesTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyActivitiesTable> {
  $$DailyActivitiesTableOrderingComposer({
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

  ColumnOrderings<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newCardCount => $composableBuilder(
    column: $table.newCardCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get battleCount => $composableBuilder(
    column: $table.battleCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dailyQueueCompleted => $composableBuilder(
    column: $table.dailyQueueCompleted,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyActivitiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyActivitiesTable> {
  $$DailyActivitiesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newCardCount => $composableBuilder(
    column: $table.newCardCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get battleCount => $composableBuilder(
    column: $table.battleCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get dailyQueueCompleted => $composableBuilder(
    column: $table.dailyQueueCompleted,
    builder: (column) => column,
  );
}

class $$DailyActivitiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyActivitiesTable,
          DailyActivityRow,
          $$DailyActivitiesTableFilterComposer,
          $$DailyActivitiesTableOrderingComposer,
          $$DailyActivitiesTableAnnotationComposer,
          $$DailyActivitiesTableCreateCompanionBuilder,
          $$DailyActivitiesTableUpdateCompanionBuilder,
          (
            DailyActivityRow,
            BaseReferences<
              _$AppDatabase,
              $DailyActivitiesTable,
              DailyActivityRow
            >,
          ),
          DailyActivityRow,
          PrefetchHooks Function()
        > {
  $$DailyActivitiesTableTableManager(
    _$AppDatabase db,
    $DailyActivitiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyActivitiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyActivitiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyActivitiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> day = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> newCardCount = const Value.absent(),
                Value<int> battleCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<bool> dailyQueueCompleted = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyActivitiesCompanion(
                day: day,
                reviewCount: reviewCount,
                newCardCount: newCardCount,
                battleCount: battleCount,
                correctCount: correctCount,
                dailyQueueCompleted: dailyQueueCompleted,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String day,
                required int reviewCount,
                required int newCardCount,
                required int battleCount,
                required int correctCount,
                required bool dailyQueueCompleted,
                Value<int> rowid = const Value.absent(),
              }) => DailyActivitiesCompanion.insert(
                day: day,
                reviewCount: reviewCount,
                newCardCount: newCardCount,
                battleCount: battleCount,
                correctCount: correctCount,
                dailyQueueCompleted: dailyQueueCompleted,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyActivitiesTable, DailyActivityRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyActivitiesTable,
                    DailyActivityRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyActivitiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyActivitiesTable,
      DailyActivityRow,
      $$DailyActivitiesTableFilterComposer,
      $$DailyActivitiesTableOrderingComposer,
      $$DailyActivitiesTableAnnotationComposer,
      $$DailyActivitiesTableCreateCompanionBuilder,
      $$DailyActivitiesTableUpdateCompanionBuilder,
      (
        DailyActivityRow,
        BaseReferences<_$AppDatabase, $DailyActivitiesTable, DailyActivityRow>,
      ),
      DailyActivityRow,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$DecksTableTableManager get decks =>
      $$DecksTableTableManager(_db, _db.decks);
  $$CardsTableTableManager get cards =>
      $$CardsTableTableManager(_db, _db.cards);
  $$ReviewLogsTableTableManager get reviewLogs =>
      $$ReviewLogsTableTableManager(_db, _db.reviewLogs);
  $$LearnersTableTableManager get learners =>
      $$LearnersTableTableManager(_db, _db.learners);
  $$OwnedMonstersTableTableManager get ownedMonsters =>
      $$OwnedMonstersTableTableManager(_db, _db.ownedMonsters);
  $$LearnerProgressTableTableTableManager get learnerProgressTable =>
      $$LearnerProgressTableTableTableManager(_db, _db.learnerProgressTable);
  $$DailyActivitiesTableTableManager get dailyActivities =>
      $$DailyActivitiesTableTableManager(_db, _db.dailyActivities);
}
