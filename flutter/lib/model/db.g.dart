// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'db.dart';

// ignore_for_file: type=lint
class $DLegsTable extends DLegs with TableInfo<$DLegsTable, DLeg> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DLegsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _gameIdMeta = const VerificationMeta('gameId');
  @override
  late final GeneratedColumn<int> gameId = GeneratedColumn<int>(
    'game_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, gameId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'd_legs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DLeg> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('game_id')) {
      context.handle(
        _gameIdMeta,
        gameId.isAcceptableOrUnknown(data['game_id']!, _gameIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DLeg map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DLeg(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      gameId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_id'],
      ),
    );
  }

  @override
  $DLegsTable createAlias(String alias) {
    return $DLegsTable(attachedDatabase, alias);
  }
}

class DLeg extends DataClass implements Insertable<DLeg> {
  final int id;
  final int? gameId;
  const DLeg({required this.id, this.gameId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || gameId != null) {
      map['game_id'] = Variable<int>(gameId);
    }
    return map;
  }

  DLegsCompanion toCompanion(bool nullToAbsent) {
    return DLegsCompanion(
      id: Value(id),
      gameId: gameId == null && nullToAbsent
          ? const Value.absent()
          : Value(gameId),
    );
  }

  factory DLeg.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DLeg(
      id: serializer.fromJson<int>(json['id']),
      gameId: serializer.fromJson<int?>(json['gameId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'gameId': serializer.toJson<int?>(gameId),
    };
  }

  DLeg copyWith({int? id, Value<int?> gameId = const Value.absent()}) => DLeg(
    id: id ?? this.id,
    gameId: gameId.present ? gameId.value : this.gameId,
  );
  DLeg copyWithCompanion(DLegsCompanion data) {
    return DLeg(
      id: data.id.present ? data.id.value : this.id,
      gameId: data.gameId.present ? data.gameId.value : this.gameId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DLeg(')
          ..write('id: $id, ')
          ..write('gameId: $gameId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, gameId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DLeg && other.id == this.id && other.gameId == this.gameId);
}

class DLegsCompanion extends UpdateCompanion<DLeg> {
  final Value<int> id;
  final Value<int?> gameId;
  const DLegsCompanion({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
  });
  DLegsCompanion.insert({
    this.id = const Value.absent(),
    this.gameId = const Value.absent(),
  });
  static Insertable<DLeg> custom({
    Expression<int>? id,
    Expression<int>? gameId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (gameId != null) 'game_id': gameId,
    });
  }

  DLegsCompanion copyWith({Value<int>? id, Value<int?>? gameId}) {
    return DLegsCompanion(id: id ?? this.id, gameId: gameId ?? this.gameId);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (gameId.present) {
      map['game_id'] = Variable<int>(gameId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DLegsCompanion(')
          ..write('id: $id, ')
          ..write('gameId: $gameId')
          ..write(')'))
        .toString();
  }
}

class $DGamesTable extends DGames with TableInfo<$DGamesTable, DGame> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DGamesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _mtchIdMeta = const VerificationMeta('mtchId');
  @override
  late final GeneratedColumn<int> mtchId = GeneratedColumn<int>(
    'mtch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, mtchId, playerId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'd_games';
  @override
  VerificationContext validateIntegrity(
    Insertable<DGame> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mtch_id')) {
      context.handle(
        _mtchIdMeta,
        mtchId.isAcceptableOrUnknown(data['mtch_id']!, _mtchIdMeta),
      );
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DGame map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DGame(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mtchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mtch_id'],
      ),
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      ),
    );
  }

  @override
  $DGamesTable createAlias(String alias) {
    return $DGamesTable(attachedDatabase, alias);
  }
}

class DGame extends DataClass implements Insertable<DGame> {
  final int id;
  final int? mtchId;
  final int? playerId;
  const DGame({required this.id, this.mtchId, this.playerId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || mtchId != null) {
      map['mtch_id'] = Variable<int>(mtchId);
    }
    if (!nullToAbsent || playerId != null) {
      map['player_id'] = Variable<int>(playerId);
    }
    return map;
  }

  DGamesCompanion toCompanion(bool nullToAbsent) {
    return DGamesCompanion(
      id: Value(id),
      mtchId: mtchId == null && nullToAbsent
          ? const Value.absent()
          : Value(mtchId),
      playerId: playerId == null && nullToAbsent
          ? const Value.absent()
          : Value(playerId),
    );
  }

  factory DGame.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DGame(
      id: serializer.fromJson<int>(json['id']),
      mtchId: serializer.fromJson<int?>(json['mtchId']),
      playerId: serializer.fromJson<int?>(json['playerId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mtchId': serializer.toJson<int?>(mtchId),
      'playerId': serializer.toJson<int?>(playerId),
    };
  }

  DGame copyWith({
    int? id,
    Value<int?> mtchId = const Value.absent(),
    Value<int?> playerId = const Value.absent(),
  }) => DGame(
    id: id ?? this.id,
    mtchId: mtchId.present ? mtchId.value : this.mtchId,
    playerId: playerId.present ? playerId.value : this.playerId,
  );
  DGame copyWithCompanion(DGamesCompanion data) {
    return DGame(
      id: data.id.present ? data.id.value : this.id,
      mtchId: data.mtchId.present ? data.mtchId.value : this.mtchId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DGame(')
          ..write('id: $id, ')
          ..write('mtchId: $mtchId, ')
          ..write('playerId: $playerId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, mtchId, playerId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DGame &&
          other.id == this.id &&
          other.mtchId == this.mtchId &&
          other.playerId == this.playerId);
}

class DGamesCompanion extends UpdateCompanion<DGame> {
  final Value<int> id;
  final Value<int?> mtchId;
  final Value<int?> playerId;
  const DGamesCompanion({
    this.id = const Value.absent(),
    this.mtchId = const Value.absent(),
    this.playerId = const Value.absent(),
  });
  DGamesCompanion.insert({
    this.id = const Value.absent(),
    this.mtchId = const Value.absent(),
    this.playerId = const Value.absent(),
  });
  static Insertable<DGame> custom({
    Expression<int>? id,
    Expression<int>? mtchId,
    Expression<int>? playerId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mtchId != null) 'mtch_id': mtchId,
      if (playerId != null) 'player_id': playerId,
    });
  }

  DGamesCompanion copyWith({
    Value<int>? id,
    Value<int?>? mtchId,
    Value<int?>? playerId,
  }) {
    return DGamesCompanion(
      id: id ?? this.id,
      mtchId: mtchId ?? this.mtchId,
      playerId: playerId ?? this.playerId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mtchId.present) {
      map['mtch_id'] = Variable<int>(mtchId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DGamesCompanion(')
          ..write('id: $id, ')
          ..write('mtchId: $mtchId, ')
          ..write('playerId: $playerId')
          ..write(')'))
        .toString();
  }
}

class $DMtchsTable extends DMtchs with TableInfo<$DMtchsTable, DMtch> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DMtchsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _mtchIdMeta = const VerificationMeta('mtchId');
  @override
  late final GeneratedColumn<int> mtchId = GeneratedColumn<int>(
    'mtch_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gameTypeMeta = const VerificationMeta(
    'gameType',
  );
  @override
  late final GeneratedColumn<int> gameType = GeneratedColumn<int>(
    'game_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gameModeMeta = const VerificationMeta(
    'gameMode',
  );
  @override
  late final GeneratedColumn<int> gameMode = GeneratedColumn<int>(
    'game_mode',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _turnMeta = const VerificationMeta('turn');
  @override
  late final GeneratedColumn<int> turn = GeneratedColumn<int>(
    'turn',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _endDateMeta = const VerificationMeta(
    'endDate',
  );
  @override
  late final GeneratedColumn<DateTime> endDate = GeneratedColumn<DateTime>(
    'end_date',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _winnerIdMeta = const VerificationMeta(
    'winnerId',
  );
  @override
  late final GeneratedColumn<int> winnerId = GeneratedColumn<int>(
    'winner_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _baseScoreMeta = const VerificationMeta(
    'baseScore',
  );
  @override
  late final GeneratedColumn<int> baseScore = GeneratedColumn<int>(
    'base_score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isRemoteMeta = const VerificationMeta(
    'isRemote',
  );
  @override
  late final GeneratedColumn<bool> isRemote = GeneratedColumn<bool>(
    'is_remote',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_remote" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _remoteMatchIdMeta = const VerificationMeta(
    'remoteMatchId',
  );
  @override
  late final GeneratedColumn<String> remoteMatchId = GeneratedColumn<String>(
    'remote_match_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mtchId,
    playerId,
    gameType,
    gameMode,
    turn,
    date,
    endDate,
    winnerId,
    baseScore,
    isRemote,
    remoteMatchId,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'd_mtchs';
  @override
  VerificationContext validateIntegrity(
    Insertable<DMtch> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('mtch_id')) {
      context.handle(
        _mtchIdMeta,
        mtchId.isAcceptableOrUnknown(data['mtch_id']!, _mtchIdMeta),
      );
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    }
    if (data.containsKey('game_type')) {
      context.handle(
        _gameTypeMeta,
        gameType.isAcceptableOrUnknown(data['game_type']!, _gameTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_gameTypeMeta);
    }
    if (data.containsKey('game_mode')) {
      context.handle(
        _gameModeMeta,
        gameMode.isAcceptableOrUnknown(data['game_mode']!, _gameModeMeta),
      );
    } else if (isInserting) {
      context.missing(_gameModeMeta);
    }
    if (data.containsKey('turn')) {
      context.handle(
        _turnMeta,
        turn.isAcceptableOrUnknown(data['turn']!, _turnMeta),
      );
    } else if (isInserting) {
      context.missing(_turnMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    }
    if (data.containsKey('end_date')) {
      context.handle(
        _endDateMeta,
        endDate.isAcceptableOrUnknown(data['end_date']!, _endDateMeta),
      );
    }
    if (data.containsKey('winner_id')) {
      context.handle(
        _winnerIdMeta,
        winnerId.isAcceptableOrUnknown(data['winner_id']!, _winnerIdMeta),
      );
    }
    if (data.containsKey('base_score')) {
      context.handle(
        _baseScoreMeta,
        baseScore.isAcceptableOrUnknown(data['base_score']!, _baseScoreMeta),
      );
    }
    if (data.containsKey('is_remote')) {
      context.handle(
        _isRemoteMeta,
        isRemote.isAcceptableOrUnknown(data['is_remote']!, _isRemoteMeta),
      );
    }
    if (data.containsKey('remote_match_id')) {
      context.handle(
        _remoteMatchIdMeta,
        remoteMatchId.isAcceptableOrUnknown(
          data['remote_match_id']!,
          _remoteMatchIdMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DMtch map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DMtch(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      mtchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}mtch_id'],
      ),
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      ),
      gameType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_type'],
      )!,
      gameMode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_mode'],
      )!,
      turn: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}turn'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      endDate: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_date'],
      ),
      winnerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}winner_id'],
      ),
      baseScore: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_score'],
      ),
      isRemote: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_remote'],
      )!,
      remoteMatchId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}remote_match_id'],
      ),
    );
  }

  @override
  $DMtchsTable createAlias(String alias) {
    return $DMtchsTable(attachedDatabase, alias);
  }
}

class DMtch extends DataClass implements Insertable<DMtch> {
  final int id;
  final int? mtchId;
  final int? playerId;
  final int gameType;
  final int gameMode;
  final int turn;
  final DateTime date;
  final DateTime? endDate;
  final int? winnerId;
  final int? baseScore;
  final bool isRemote;
  final String? remoteMatchId;
  const DMtch({
    required this.id,
    this.mtchId,
    this.playerId,
    required this.gameType,
    required this.gameMode,
    required this.turn,
    required this.date,
    this.endDate,
    this.winnerId,
    this.baseScore,
    required this.isRemote,
    this.remoteMatchId,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || mtchId != null) {
      map['mtch_id'] = Variable<int>(mtchId);
    }
    if (!nullToAbsent || playerId != null) {
      map['player_id'] = Variable<int>(playerId);
    }
    map['game_type'] = Variable<int>(gameType);
    map['game_mode'] = Variable<int>(gameMode);
    map['turn'] = Variable<int>(turn);
    map['date'] = Variable<DateTime>(date);
    if (!nullToAbsent || endDate != null) {
      map['end_date'] = Variable<DateTime>(endDate);
    }
    if (!nullToAbsent || winnerId != null) {
      map['winner_id'] = Variable<int>(winnerId);
    }
    if (!nullToAbsent || baseScore != null) {
      map['base_score'] = Variable<int>(baseScore);
    }
    map['is_remote'] = Variable<bool>(isRemote);
    if (!nullToAbsent || remoteMatchId != null) {
      map['remote_match_id'] = Variable<String>(remoteMatchId);
    }
    return map;
  }

  DMtchsCompanion toCompanion(bool nullToAbsent) {
    return DMtchsCompanion(
      id: Value(id),
      mtchId: mtchId == null && nullToAbsent
          ? const Value.absent()
          : Value(mtchId),
      playerId: playerId == null && nullToAbsent
          ? const Value.absent()
          : Value(playerId),
      gameType: Value(gameType),
      gameMode: Value(gameMode),
      turn: Value(turn),
      date: Value(date),
      endDate: endDate == null && nullToAbsent
          ? const Value.absent()
          : Value(endDate),
      winnerId: winnerId == null && nullToAbsent
          ? const Value.absent()
          : Value(winnerId),
      baseScore: baseScore == null && nullToAbsent
          ? const Value.absent()
          : Value(baseScore),
      isRemote: Value(isRemote),
      remoteMatchId: remoteMatchId == null && nullToAbsent
          ? const Value.absent()
          : Value(remoteMatchId),
    );
  }

  factory DMtch.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DMtch(
      id: serializer.fromJson<int>(json['id']),
      mtchId: serializer.fromJson<int?>(json['mtchId']),
      playerId: serializer.fromJson<int?>(json['playerId']),
      gameType: serializer.fromJson<int>(json['gameType']),
      gameMode: serializer.fromJson<int>(json['gameMode']),
      turn: serializer.fromJson<int>(json['turn']),
      date: serializer.fromJson<DateTime>(json['date']),
      endDate: serializer.fromJson<DateTime?>(json['endDate']),
      winnerId: serializer.fromJson<int?>(json['winnerId']),
      baseScore: serializer.fromJson<int?>(json['baseScore']),
      isRemote: serializer.fromJson<bool>(json['isRemote']),
      remoteMatchId: serializer.fromJson<String?>(json['remoteMatchId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'mtchId': serializer.toJson<int?>(mtchId),
      'playerId': serializer.toJson<int?>(playerId),
      'gameType': serializer.toJson<int>(gameType),
      'gameMode': serializer.toJson<int>(gameMode),
      'turn': serializer.toJson<int>(turn),
      'date': serializer.toJson<DateTime>(date),
      'endDate': serializer.toJson<DateTime?>(endDate),
      'winnerId': serializer.toJson<int?>(winnerId),
      'baseScore': serializer.toJson<int?>(baseScore),
      'isRemote': serializer.toJson<bool>(isRemote),
      'remoteMatchId': serializer.toJson<String?>(remoteMatchId),
    };
  }

  DMtch copyWith({
    int? id,
    Value<int?> mtchId = const Value.absent(),
    Value<int?> playerId = const Value.absent(),
    int? gameType,
    int? gameMode,
    int? turn,
    DateTime? date,
    Value<DateTime?> endDate = const Value.absent(),
    Value<int?> winnerId = const Value.absent(),
    Value<int?> baseScore = const Value.absent(),
    bool? isRemote,
    Value<String?> remoteMatchId = const Value.absent(),
  }) => DMtch(
    id: id ?? this.id,
    mtchId: mtchId.present ? mtchId.value : this.mtchId,
    playerId: playerId.present ? playerId.value : this.playerId,
    gameType: gameType ?? this.gameType,
    gameMode: gameMode ?? this.gameMode,
    turn: turn ?? this.turn,
    date: date ?? this.date,
    endDate: endDate.present ? endDate.value : this.endDate,
    winnerId: winnerId.present ? winnerId.value : this.winnerId,
    baseScore: baseScore.present ? baseScore.value : this.baseScore,
    isRemote: isRemote ?? this.isRemote,
    remoteMatchId: remoteMatchId.present
        ? remoteMatchId.value
        : this.remoteMatchId,
  );
  DMtch copyWithCompanion(DMtchsCompanion data) {
    return DMtch(
      id: data.id.present ? data.id.value : this.id,
      mtchId: data.mtchId.present ? data.mtchId.value : this.mtchId,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      gameType: data.gameType.present ? data.gameType.value : this.gameType,
      gameMode: data.gameMode.present ? data.gameMode.value : this.gameMode,
      turn: data.turn.present ? data.turn.value : this.turn,
      date: data.date.present ? data.date.value : this.date,
      endDate: data.endDate.present ? data.endDate.value : this.endDate,
      winnerId: data.winnerId.present ? data.winnerId.value : this.winnerId,
      baseScore: data.baseScore.present ? data.baseScore.value : this.baseScore,
      isRemote: data.isRemote.present ? data.isRemote.value : this.isRemote,
      remoteMatchId: data.remoteMatchId.present
          ? data.remoteMatchId.value
          : this.remoteMatchId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DMtch(')
          ..write('id: $id, ')
          ..write('mtchId: $mtchId, ')
          ..write('playerId: $playerId, ')
          ..write('gameType: $gameType, ')
          ..write('gameMode: $gameMode, ')
          ..write('turn: $turn, ')
          ..write('date: $date, ')
          ..write('endDate: $endDate, ')
          ..write('winnerId: $winnerId, ')
          ..write('baseScore: $baseScore, ')
          ..write('isRemote: $isRemote, ')
          ..write('remoteMatchId: $remoteMatchId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    mtchId,
    playerId,
    gameType,
    gameMode,
    turn,
    date,
    endDate,
    winnerId,
    baseScore,
    isRemote,
    remoteMatchId,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DMtch &&
          other.id == this.id &&
          other.mtchId == this.mtchId &&
          other.playerId == this.playerId &&
          other.gameType == this.gameType &&
          other.gameMode == this.gameMode &&
          other.turn == this.turn &&
          other.date == this.date &&
          other.endDate == this.endDate &&
          other.winnerId == this.winnerId &&
          other.baseScore == this.baseScore &&
          other.isRemote == this.isRemote &&
          other.remoteMatchId == this.remoteMatchId);
}

class DMtchsCompanion extends UpdateCompanion<DMtch> {
  final Value<int> id;
  final Value<int?> mtchId;
  final Value<int?> playerId;
  final Value<int> gameType;
  final Value<int> gameMode;
  final Value<int> turn;
  final Value<DateTime> date;
  final Value<DateTime?> endDate;
  final Value<int?> winnerId;
  final Value<int?> baseScore;
  final Value<bool> isRemote;
  final Value<String?> remoteMatchId;
  const DMtchsCompanion({
    this.id = const Value.absent(),
    this.mtchId = const Value.absent(),
    this.playerId = const Value.absent(),
    this.gameType = const Value.absent(),
    this.gameMode = const Value.absent(),
    this.turn = const Value.absent(),
    this.date = const Value.absent(),
    this.endDate = const Value.absent(),
    this.winnerId = const Value.absent(),
    this.baseScore = const Value.absent(),
    this.isRemote = const Value.absent(),
    this.remoteMatchId = const Value.absent(),
  });
  DMtchsCompanion.insert({
    this.id = const Value.absent(),
    this.mtchId = const Value.absent(),
    this.playerId = const Value.absent(),
    required int gameType,
    required int gameMode,
    required int turn,
    this.date = const Value.absent(),
    this.endDate = const Value.absent(),
    this.winnerId = const Value.absent(),
    this.baseScore = const Value.absent(),
    this.isRemote = const Value.absent(),
    this.remoteMatchId = const Value.absent(),
  }) : gameType = Value(gameType),
       gameMode = Value(gameMode),
       turn = Value(turn);
  static Insertable<DMtch> custom({
    Expression<int>? id,
    Expression<int>? mtchId,
    Expression<int>? playerId,
    Expression<int>? gameType,
    Expression<int>? gameMode,
    Expression<int>? turn,
    Expression<DateTime>? date,
    Expression<DateTime>? endDate,
    Expression<int>? winnerId,
    Expression<int>? baseScore,
    Expression<bool>? isRemote,
    Expression<String>? remoteMatchId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mtchId != null) 'mtch_id': mtchId,
      if (playerId != null) 'player_id': playerId,
      if (gameType != null) 'game_type': gameType,
      if (gameMode != null) 'game_mode': gameMode,
      if (turn != null) 'turn': turn,
      if (date != null) 'date': date,
      if (endDate != null) 'end_date': endDate,
      if (winnerId != null) 'winner_id': winnerId,
      if (baseScore != null) 'base_score': baseScore,
      if (isRemote != null) 'is_remote': isRemote,
      if (remoteMatchId != null) 'remote_match_id': remoteMatchId,
    });
  }

  DMtchsCompanion copyWith({
    Value<int>? id,
    Value<int?>? mtchId,
    Value<int?>? playerId,
    Value<int>? gameType,
    Value<int>? gameMode,
    Value<int>? turn,
    Value<DateTime>? date,
    Value<DateTime?>? endDate,
    Value<int?>? winnerId,
    Value<int?>? baseScore,
    Value<bool>? isRemote,
    Value<String?>? remoteMatchId,
  }) {
    return DMtchsCompanion(
      id: id ?? this.id,
      mtchId: mtchId ?? this.mtchId,
      playerId: playerId ?? this.playerId,
      gameType: gameType ?? this.gameType,
      gameMode: gameMode ?? this.gameMode,
      turn: turn ?? this.turn,
      date: date ?? this.date,
      endDate: endDate ?? this.endDate,
      winnerId: winnerId ?? this.winnerId,
      baseScore: baseScore ?? this.baseScore,
      isRemote: isRemote ?? this.isRemote,
      remoteMatchId: remoteMatchId ?? this.remoteMatchId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (mtchId.present) {
      map['mtch_id'] = Variable<int>(mtchId.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (gameType.present) {
      map['game_type'] = Variable<int>(gameType.value);
    }
    if (gameMode.present) {
      map['game_mode'] = Variable<int>(gameMode.value);
    }
    if (turn.present) {
      map['turn'] = Variable<int>(turn.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (endDate.present) {
      map['end_date'] = Variable<DateTime>(endDate.value);
    }
    if (winnerId.present) {
      map['winner_id'] = Variable<int>(winnerId.value);
    }
    if (baseScore.present) {
      map['base_score'] = Variable<int>(baseScore.value);
    }
    if (isRemote.present) {
      map['is_remote'] = Variable<bool>(isRemote.value);
    }
    if (remoteMatchId.present) {
      map['remote_match_id'] = Variable<String>(remoteMatchId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DMtchsCompanion(')
          ..write('id: $id, ')
          ..write('mtchId: $mtchId, ')
          ..write('playerId: $playerId, ')
          ..write('gameType: $gameType, ')
          ..write('gameMode: $gameMode, ')
          ..write('turn: $turn, ')
          ..write('date: $date, ')
          ..write('endDate: $endDate, ')
          ..write('winnerId: $winnerId, ')
          ..write('baseScore: $baseScore, ')
          ..write('isRemote: $isRemote, ')
          ..write('remoteMatchId: $remoteMatchId')
          ..write(')'))
        .toString();
  }
}

class $DPlayersTable extends DPlayers with TableInfo<$DPlayersTable, DPlayer> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DPlayersTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _avatarLinkMeta = const VerificationMeta(
    'avatarLink',
  );
  @override
  late final GeneratedColumn<String> avatarLink = GeneratedColumn<String>(
    'avatar_link',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [id, displayName, avatarLink];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'd_players';
  @override
  VerificationContext validateIntegrity(
    Insertable<DPlayer> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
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
    if (data.containsKey('avatar_link')) {
      context.handle(
        _avatarLinkMeta,
        avatarLink.isAcceptableOrUnknown(data['avatar_link']!, _avatarLinkMeta),
      );
    } else if (isInserting) {
      context.missing(_avatarLinkMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DPlayer map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DPlayer(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      )!,
      avatarLink: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_link'],
      )!,
    );
  }

  @override
  $DPlayersTable createAlias(String alias) {
    return $DPlayersTable(attachedDatabase, alias);
  }
}

class DPlayer extends DataClass implements Insertable<DPlayer> {
  final int id;
  final String displayName;
  final String avatarLink;
  const DPlayer({
    required this.id,
    required this.displayName,
    required this.avatarLink,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['display_name'] = Variable<String>(displayName);
    map['avatar_link'] = Variable<String>(avatarLink);
    return map;
  }

  DPlayersCompanion toCompanion(bool nullToAbsent) {
    return DPlayersCompanion(
      id: Value(id),
      displayName: Value(displayName),
      avatarLink: Value(avatarLink),
    );
  }

  factory DPlayer.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DPlayer(
      id: serializer.fromJson<int>(json['id']),
      displayName: serializer.fromJson<String>(json['displayName']),
      avatarLink: serializer.fromJson<String>(json['avatarLink']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'displayName': serializer.toJson<String>(displayName),
      'avatarLink': serializer.toJson<String>(avatarLink),
    };
  }

  DPlayer copyWith({int? id, String? displayName, String? avatarLink}) =>
      DPlayer(
        id: id ?? this.id,
        displayName: displayName ?? this.displayName,
        avatarLink: avatarLink ?? this.avatarLink,
      );
  DPlayer copyWithCompanion(DPlayersCompanion data) {
    return DPlayer(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarLink: data.avatarLink.present
          ? data.avatarLink.value
          : this.avatarLink,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DPlayer(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarLink: $avatarLink')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, displayName, avatarLink);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DPlayer &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.avatarLink == this.avatarLink);
}

class DPlayersCompanion extends UpdateCompanion<DPlayer> {
  final Value<int> id;
  final Value<String> displayName;
  final Value<String> avatarLink;
  const DPlayersCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarLink = const Value.absent(),
  });
  DPlayersCompanion.insert({
    this.id = const Value.absent(),
    required String displayName,
    required String avatarLink,
  }) : displayName = Value(displayName),
       avatarLink = Value(avatarLink);
  static Insertable<DPlayer> custom({
    Expression<int>? id,
    Expression<String>? displayName,
    Expression<String>? avatarLink,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (avatarLink != null) 'avatar_link': avatarLink,
    });
  }

  DPlayersCompanion copyWith({
    Value<int>? id,
    Value<String>? displayName,
    Value<String>? avatarLink,
  }) {
    return DPlayersCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarLink: avatarLink ?? this.avatarLink,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarLink.present) {
      map['avatar_link'] = Variable<String>(avatarLink.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DPlayersCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarLink: $avatarLink')
          ..write(')'))
        .toString();
  }
}

class $DThrwsTable extends DThrws with TableInfo<$DThrwsTable, DThrw> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DThrwsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _multiplicityyMeta = const VerificationMeta(
    'multiplicityy',
  );
  @override
  late final GeneratedColumn<int> multiplicityy = GeneratedColumn<int>(
    'multiplicityy',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sectionMeta = const VerificationMeta(
    'section',
  );
  @override
  late final GeneratedColumn<int> section = GeneratedColumn<int>(
    'section',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _turnIdMeta = const VerificationMeta('turnId');
  @override
  late final GeneratedColumn<int> turnId = GeneratedColumn<int>(
    'turn_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _xCoordMeta = const VerificationMeta('xCoord');
  @override
  late final GeneratedColumn<double> xCoord = GeneratedColumn<double>(
    'x_coord',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _yCoordMeta = const VerificationMeta('yCoord');
  @override
  late final GeneratedColumn<double> yCoord = GeneratedColumn<double>(
    'y_coord',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    multiplicityy,
    section,
    turnId,
    xCoord,
    yCoord,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'd_thrws';
  @override
  VerificationContext validateIntegrity(
    Insertable<DThrw> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('multiplicityy')) {
      context.handle(
        _multiplicityyMeta,
        multiplicityy.isAcceptableOrUnknown(
          data['multiplicityy']!,
          _multiplicityyMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_multiplicityyMeta);
    }
    if (data.containsKey('section')) {
      context.handle(
        _sectionMeta,
        section.isAcceptableOrUnknown(data['section']!, _sectionMeta),
      );
    } else if (isInserting) {
      context.missing(_sectionMeta);
    }
    if (data.containsKey('turn_id')) {
      context.handle(
        _turnIdMeta,
        turnId.isAcceptableOrUnknown(data['turn_id']!, _turnIdMeta),
      );
    }
    if (data.containsKey('x_coord')) {
      context.handle(
        _xCoordMeta,
        xCoord.isAcceptableOrUnknown(data['x_coord']!, _xCoordMeta),
      );
    }
    if (data.containsKey('y_coord')) {
      context.handle(
        _yCoordMeta,
        yCoord.isAcceptableOrUnknown(data['y_coord']!, _yCoordMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DThrw map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DThrw(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      multiplicityy: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}multiplicityy'],
      )!,
      section: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}section'],
      )!,
      turnId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}turn_id'],
      ),
      xCoord: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}x_coord'],
      ),
      yCoord: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}y_coord'],
      ),
    );
  }

  @override
  $DThrwsTable createAlias(String alias) {
    return $DThrwsTable(attachedDatabase, alias);
  }
}

class DThrw extends DataClass implements Insertable<DThrw> {
  final int id;
  final int multiplicityy;
  final int section;
  final int? turnId;
  final double? xCoord;
  final double? yCoord;
  const DThrw({
    required this.id,
    required this.multiplicityy,
    required this.section,
    this.turnId,
    this.xCoord,
    this.yCoord,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['multiplicityy'] = Variable<int>(multiplicityy);
    map['section'] = Variable<int>(section);
    if (!nullToAbsent || turnId != null) {
      map['turn_id'] = Variable<int>(turnId);
    }
    if (!nullToAbsent || xCoord != null) {
      map['x_coord'] = Variable<double>(xCoord);
    }
    if (!nullToAbsent || yCoord != null) {
      map['y_coord'] = Variable<double>(yCoord);
    }
    return map;
  }

  DThrwsCompanion toCompanion(bool nullToAbsent) {
    return DThrwsCompanion(
      id: Value(id),
      multiplicityy: Value(multiplicityy),
      section: Value(section),
      turnId: turnId == null && nullToAbsent
          ? const Value.absent()
          : Value(turnId),
      xCoord: xCoord == null && nullToAbsent
          ? const Value.absent()
          : Value(xCoord),
      yCoord: yCoord == null && nullToAbsent
          ? const Value.absent()
          : Value(yCoord),
    );
  }

  factory DThrw.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DThrw(
      id: serializer.fromJson<int>(json['id']),
      multiplicityy: serializer.fromJson<int>(json['multiplicityy']),
      section: serializer.fromJson<int>(json['section']),
      turnId: serializer.fromJson<int?>(json['turnId']),
      xCoord: serializer.fromJson<double?>(json['xCoord']),
      yCoord: serializer.fromJson<double?>(json['yCoord']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'multiplicityy': serializer.toJson<int>(multiplicityy),
      'section': serializer.toJson<int>(section),
      'turnId': serializer.toJson<int?>(turnId),
      'xCoord': serializer.toJson<double?>(xCoord),
      'yCoord': serializer.toJson<double?>(yCoord),
    };
  }

  DThrw copyWith({
    int? id,
    int? multiplicityy,
    int? section,
    Value<int?> turnId = const Value.absent(),
    Value<double?> xCoord = const Value.absent(),
    Value<double?> yCoord = const Value.absent(),
  }) => DThrw(
    id: id ?? this.id,
    multiplicityy: multiplicityy ?? this.multiplicityy,
    section: section ?? this.section,
    turnId: turnId.present ? turnId.value : this.turnId,
    xCoord: xCoord.present ? xCoord.value : this.xCoord,
    yCoord: yCoord.present ? yCoord.value : this.yCoord,
  );
  DThrw copyWithCompanion(DThrwsCompanion data) {
    return DThrw(
      id: data.id.present ? data.id.value : this.id,
      multiplicityy: data.multiplicityy.present
          ? data.multiplicityy.value
          : this.multiplicityy,
      section: data.section.present ? data.section.value : this.section,
      turnId: data.turnId.present ? data.turnId.value : this.turnId,
      xCoord: data.xCoord.present ? data.xCoord.value : this.xCoord,
      yCoord: data.yCoord.present ? data.yCoord.value : this.yCoord,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DThrw(')
          ..write('id: $id, ')
          ..write('multiplicityy: $multiplicityy, ')
          ..write('section: $section, ')
          ..write('turnId: $turnId, ')
          ..write('xCoord: $xCoord, ')
          ..write('yCoord: $yCoord')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, multiplicityy, section, turnId, xCoord, yCoord);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DThrw &&
          other.id == this.id &&
          other.multiplicityy == this.multiplicityy &&
          other.section == this.section &&
          other.turnId == this.turnId &&
          other.xCoord == this.xCoord &&
          other.yCoord == this.yCoord);
}

class DThrwsCompanion extends UpdateCompanion<DThrw> {
  final Value<int> id;
  final Value<int> multiplicityy;
  final Value<int> section;
  final Value<int?> turnId;
  final Value<double?> xCoord;
  final Value<double?> yCoord;
  const DThrwsCompanion({
    this.id = const Value.absent(),
    this.multiplicityy = const Value.absent(),
    this.section = const Value.absent(),
    this.turnId = const Value.absent(),
    this.xCoord = const Value.absent(),
    this.yCoord = const Value.absent(),
  });
  DThrwsCompanion.insert({
    this.id = const Value.absent(),
    required int multiplicityy,
    required int section,
    this.turnId = const Value.absent(),
    this.xCoord = const Value.absent(),
    this.yCoord = const Value.absent(),
  }) : multiplicityy = Value(multiplicityy),
       section = Value(section);
  static Insertable<DThrw> custom({
    Expression<int>? id,
    Expression<int>? multiplicityy,
    Expression<int>? section,
    Expression<int>? turnId,
    Expression<double>? xCoord,
    Expression<double>? yCoord,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (multiplicityy != null) 'multiplicityy': multiplicityy,
      if (section != null) 'section': section,
      if (turnId != null) 'turn_id': turnId,
      if (xCoord != null) 'x_coord': xCoord,
      if (yCoord != null) 'y_coord': yCoord,
    });
  }

  DThrwsCompanion copyWith({
    Value<int>? id,
    Value<int>? multiplicityy,
    Value<int>? section,
    Value<int?>? turnId,
    Value<double?>? xCoord,
    Value<double?>? yCoord,
  }) {
    return DThrwsCompanion(
      id: id ?? this.id,
      multiplicityy: multiplicityy ?? this.multiplicityy,
      section: section ?? this.section,
      turnId: turnId ?? this.turnId,
      xCoord: xCoord ?? this.xCoord,
      yCoord: yCoord ?? this.yCoord,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (multiplicityy.present) {
      map['multiplicityy'] = Variable<int>(multiplicityy.value);
    }
    if (section.present) {
      map['section'] = Variable<int>(section.value);
    }
    if (turnId.present) {
      map['turn_id'] = Variable<int>(turnId.value);
    }
    if (xCoord.present) {
      map['x_coord'] = Variable<double>(xCoord.value);
    }
    if (yCoord.present) {
      map['y_coord'] = Variable<double>(yCoord.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DThrwsCompanion(')
          ..write('id: $id, ')
          ..write('multiplicityy: $multiplicityy, ')
          ..write('section: $section, ')
          ..write('turnId: $turnId, ')
          ..write('xCoord: $xCoord, ')
          ..write('yCoord: $yCoord')
          ..write(')'))
        .toString();
  }
}

class $DTurnsTable extends DTurns with TableInfo<$DTurnsTable, DTurn> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DTurnsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _scoreMeta = const VerificationMeta('score');
  @override
  late final GeneratedColumn<int> score = GeneratedColumn<int>(
    'score',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _legIdMeta = const VerificationMeta('legId');
  @override
  late final GeneratedColumn<int> legId = GeneratedColumn<int>(
    'leg_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [id, score, legId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'd_turns';
  @override
  VerificationContext validateIntegrity(
    Insertable<DTurn> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('score')) {
      context.handle(
        _scoreMeta,
        score.isAcceptableOrUnknown(data['score']!, _scoreMeta),
      );
    }
    if (data.containsKey('leg_id')) {
      context.handle(
        _legIdMeta,
        legId.isAcceptableOrUnknown(data['leg_id']!, _legIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DTurn map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DTurn(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      score: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}score'],
      ),
      legId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}leg_id'],
      ),
    );
  }

  @override
  $DTurnsTable createAlias(String alias) {
    return $DTurnsTable(attachedDatabase, alias);
  }
}

class DTurn extends DataClass implements Insertable<DTurn> {
  final int id;
  final int? score;
  final int? legId;
  const DTurn({required this.id, this.score, this.legId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || score != null) {
      map['score'] = Variable<int>(score);
    }
    if (!nullToAbsent || legId != null) {
      map['leg_id'] = Variable<int>(legId);
    }
    return map;
  }

  DTurnsCompanion toCompanion(bool nullToAbsent) {
    return DTurnsCompanion(
      id: Value(id),
      score: score == null && nullToAbsent
          ? const Value.absent()
          : Value(score),
      legId: legId == null && nullToAbsent
          ? const Value.absent()
          : Value(legId),
    );
  }

  factory DTurn.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DTurn(
      id: serializer.fromJson<int>(json['id']),
      score: serializer.fromJson<int?>(json['score']),
      legId: serializer.fromJson<int?>(json['legId']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'score': serializer.toJson<int?>(score),
      'legId': serializer.toJson<int?>(legId),
    };
  }

  DTurn copyWith({
    int? id,
    Value<int?> score = const Value.absent(),
    Value<int?> legId = const Value.absent(),
  }) => DTurn(
    id: id ?? this.id,
    score: score.present ? score.value : this.score,
    legId: legId.present ? legId.value : this.legId,
  );
  DTurn copyWithCompanion(DTurnsCompanion data) {
    return DTurn(
      id: data.id.present ? data.id.value : this.id,
      score: data.score.present ? data.score.value : this.score,
      legId: data.legId.present ? data.legId.value : this.legId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DTurn(')
          ..write('id: $id, ')
          ..write('score: $score, ')
          ..write('legId: $legId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, score, legId);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DTurn &&
          other.id == this.id &&
          other.score == this.score &&
          other.legId == this.legId);
}

class DTurnsCompanion extends UpdateCompanion<DTurn> {
  final Value<int> id;
  final Value<int?> score;
  final Value<int?> legId;
  const DTurnsCompanion({
    this.id = const Value.absent(),
    this.score = const Value.absent(),
    this.legId = const Value.absent(),
  });
  DTurnsCompanion.insert({
    this.id = const Value.absent(),
    this.score = const Value.absent(),
    this.legId = const Value.absent(),
  });
  static Insertable<DTurn> custom({
    Expression<int>? id,
    Expression<int>? score,
    Expression<int>? legId,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (score != null) 'score': score,
      if (legId != null) 'leg_id': legId,
    });
  }

  DTurnsCompanion copyWith({
    Value<int>? id,
    Value<int?>? score,
    Value<int?>? legId,
  }) {
    return DTurnsCompanion(
      id: id ?? this.id,
      score: score ?? this.score,
      legId: legId ?? this.legId,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (score.present) {
      map['score'] = Variable<int>(score.value);
    }
    if (legId.present) {
      map['leg_id'] = Variable<int>(legId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DTurnsCompanion(')
          ..write('id: $id, ')
          ..write('score: $score, ')
          ..write('legId: $legId')
          ..write(')'))
        .toString();
  }
}

class $DMatchStatisticsTable extends DMatchStatistics
    with TableInfo<$DMatchStatisticsTable, DMatchStatistic> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DMatchStatisticsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _playerIdMeta = const VerificationMeta(
    'playerId',
  );
  @override
  late final GeneratedColumn<int> playerId = GeneratedColumn<int>(
    'player_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchIdMeta = const VerificationMeta(
    'matchId',
  );
  @override
  late final GeneratedColumn<int> matchId = GeneratedColumn<int>(
    'match_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _gameTypeMeta = const VerificationMeta(
    'gameType',
  );
  @override
  late final GeneratedColumn<int> gameType = GeneratedColumn<int>(
    'game_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dateMeta = const VerificationMeta('date');
  @override
  late final GeneratedColumn<DateTime> date = GeneratedColumn<DateTime>(
    'date',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _averageMeta = const VerificationMeta(
    'average',
  );
  @override
  late final GeneratedColumn<double> average = GeneratedColumn<double>(
    'average',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _firstNineAverageMeta = const VerificationMeta(
    'firstNineAverage',
  );
  @override
  late final GeneratedColumn<double> firstNineAverage = GeneratedColumn<double>(
    'first_nine_average',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _checkoutPercentageMeta =
      const VerificationMeta('checkoutPercentage');
  @override
  late final GeneratedColumn<double> checkoutPercentage =
      GeneratedColumn<double>(
        'checkout_percentage',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _plus60Meta = const VerificationMeta('plus60');
  @override
  late final GeneratedColumn<int> plus60 = GeneratedColumn<int>(
    'plus60',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plus80Meta = const VerificationMeta('plus80');
  @override
  late final GeneratedColumn<int> plus80 = GeneratedColumn<int>(
    'plus80',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plus100Meta = const VerificationMeta(
    'plus100',
  );
  @override
  late final GeneratedColumn<int> plus100 = GeneratedColumn<int>(
    'plus100',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plus120Meta = const VerificationMeta(
    'plus120',
  );
  @override
  late final GeneratedColumn<int> plus120 = GeneratedColumn<int>(
    'plus120',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plus140Meta = const VerificationMeta(
    'plus140',
  );
  @override
  late final GeneratedColumn<int> plus140 = GeneratedColumn<int>(
    'plus140',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _plus180Meta = const VerificationMeta(
    'plus180',
  );
  @override
  late final GeneratedColumn<int> plus180 = GeneratedColumn<int>(
    'plus180',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _legStartMeta = const VerificationMeta(
    'legStart',
  );
  @override
  late final GeneratedColumn<int> legStart = GeneratedColumn<int>(
    'leg_start',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(501),
  );
  static const VerificationMeta _inTypeMeta = const VerificationMeta('inType');
  @override
  late final GeneratedColumn<int> inType = GeneratedColumn<int>(
    'in_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _outTypeMeta = const VerificationMeta(
    'outType',
  );
  @override
  late final GeneratedColumn<int> outType = GeneratedColumn<int>(
    'out_type',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _extraStatsMeta = const VerificationMeta(
    'extraStats',
  );
  @override
  late final GeneratedColumn<String> extraStats = GeneratedColumn<String>(
    'extra_stats',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _modeConfigMeta = const VerificationMeta(
    'modeConfig',
  );
  @override
  late final GeneratedColumn<String> modeConfig = GeneratedColumn<String>(
    'mode_config',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    playerId,
    matchId,
    gameType,
    date,
    average,
    firstNineAverage,
    checkoutPercentage,
    plus60,
    plus80,
    plus100,
    plus120,
    plus140,
    plus180,
    legStart,
    inType,
    outType,
    extraStats,
    modeConfig,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'd_match_statistics';
  @override
  VerificationContext validateIntegrity(
    Insertable<DMatchStatistic> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('player_id')) {
      context.handle(
        _playerIdMeta,
        playerId.isAcceptableOrUnknown(data['player_id']!, _playerIdMeta),
      );
    } else if (isInserting) {
      context.missing(_playerIdMeta);
    }
    if (data.containsKey('match_id')) {
      context.handle(
        _matchIdMeta,
        matchId.isAcceptableOrUnknown(data['match_id']!, _matchIdMeta),
      );
    }
    if (data.containsKey('game_type')) {
      context.handle(
        _gameTypeMeta,
        gameType.isAcceptableOrUnknown(data['game_type']!, _gameTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_gameTypeMeta);
    }
    if (data.containsKey('date')) {
      context.handle(
        _dateMeta,
        date.isAcceptableOrUnknown(data['date']!, _dateMeta),
      );
    } else if (isInserting) {
      context.missing(_dateMeta);
    }
    if (data.containsKey('average')) {
      context.handle(
        _averageMeta,
        average.isAcceptableOrUnknown(data['average']!, _averageMeta),
      );
    } else if (isInserting) {
      context.missing(_averageMeta);
    }
    if (data.containsKey('first_nine_average')) {
      context.handle(
        _firstNineAverageMeta,
        firstNineAverage.isAcceptableOrUnknown(
          data['first_nine_average']!,
          _firstNineAverageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_firstNineAverageMeta);
    }
    if (data.containsKey('checkout_percentage')) {
      context.handle(
        _checkoutPercentageMeta,
        checkoutPercentage.isAcceptableOrUnknown(
          data['checkout_percentage']!,
          _checkoutPercentageMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_checkoutPercentageMeta);
    }
    if (data.containsKey('plus60')) {
      context.handle(
        _plus60Meta,
        plus60.isAcceptableOrUnknown(data['plus60']!, _plus60Meta),
      );
    }
    if (data.containsKey('plus80')) {
      context.handle(
        _plus80Meta,
        plus80.isAcceptableOrUnknown(data['plus80']!, _plus80Meta),
      );
    }
    if (data.containsKey('plus100')) {
      context.handle(
        _plus100Meta,
        plus100.isAcceptableOrUnknown(data['plus100']!, _plus100Meta),
      );
    }
    if (data.containsKey('plus120')) {
      context.handle(
        _plus120Meta,
        plus120.isAcceptableOrUnknown(data['plus120']!, _plus120Meta),
      );
    }
    if (data.containsKey('plus140')) {
      context.handle(
        _plus140Meta,
        plus140.isAcceptableOrUnknown(data['plus140']!, _plus140Meta),
      );
    }
    if (data.containsKey('plus180')) {
      context.handle(
        _plus180Meta,
        plus180.isAcceptableOrUnknown(data['plus180']!, _plus180Meta),
      );
    }
    if (data.containsKey('leg_start')) {
      context.handle(
        _legStartMeta,
        legStart.isAcceptableOrUnknown(data['leg_start']!, _legStartMeta),
      );
    }
    if (data.containsKey('in_type')) {
      context.handle(
        _inTypeMeta,
        inType.isAcceptableOrUnknown(data['in_type']!, _inTypeMeta),
      );
    }
    if (data.containsKey('out_type')) {
      context.handle(
        _outTypeMeta,
        outType.isAcceptableOrUnknown(data['out_type']!, _outTypeMeta),
      );
    }
    if (data.containsKey('extra_stats')) {
      context.handle(
        _extraStatsMeta,
        extraStats.isAcceptableOrUnknown(data['extra_stats']!, _extraStatsMeta),
      );
    }
    if (data.containsKey('mode_config')) {
      context.handle(
        _modeConfigMeta,
        modeConfig.isAcceptableOrUnknown(data['mode_config']!, _modeConfigMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DMatchStatistic map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DMatchStatistic(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      playerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}player_id'],
      )!,
      matchId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}match_id'],
      ),
      gameType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}game_type'],
      )!,
      date: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}date'],
      )!,
      average: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}average'],
      )!,
      firstNineAverage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}first_nine_average'],
      )!,
      checkoutPercentage: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}checkout_percentage'],
      )!,
      plus60: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plus60'],
      )!,
      plus80: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plus80'],
      )!,
      plus100: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plus100'],
      )!,
      plus120: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plus120'],
      )!,
      plus140: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plus140'],
      )!,
      plus180: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}plus180'],
      )!,
      legStart: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}leg_start'],
      )!,
      inType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}in_type'],
      )!,
      outType: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}out_type'],
      )!,
      extraStats: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}extra_stats'],
      )!,
      modeConfig: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode_config'],
      )!,
    );
  }

  @override
  $DMatchStatisticsTable createAlias(String alias) {
    return $DMatchStatisticsTable(attachedDatabase, alias);
  }
}

class DMatchStatistic extends DataClass implements Insertable<DMatchStatistic> {
  final int id;
  final int playerId;
  final int? matchId;
  final int gameType;
  final DateTime date;
  final double average;
  final double firstNineAverage;
  final double checkoutPercentage;
  final int plus60;
  final int plus80;
  final int plus100;
  final int plus120;
  final int plus140;
  final int plus180;
  final int legStart;
  final int inType;
  final int outType;
  final String extraStats;
  final String modeConfig;
  const DMatchStatistic({
    required this.id,
    required this.playerId,
    this.matchId,
    required this.gameType,
    required this.date,
    required this.average,
    required this.firstNineAverage,
    required this.checkoutPercentage,
    required this.plus60,
    required this.plus80,
    required this.plus100,
    required this.plus120,
    required this.plus140,
    required this.plus180,
    required this.legStart,
    required this.inType,
    required this.outType,
    required this.extraStats,
    required this.modeConfig,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['player_id'] = Variable<int>(playerId);
    if (!nullToAbsent || matchId != null) {
      map['match_id'] = Variable<int>(matchId);
    }
    map['game_type'] = Variable<int>(gameType);
    map['date'] = Variable<DateTime>(date);
    map['average'] = Variable<double>(average);
    map['first_nine_average'] = Variable<double>(firstNineAverage);
    map['checkout_percentage'] = Variable<double>(checkoutPercentage);
    map['plus60'] = Variable<int>(plus60);
    map['plus80'] = Variable<int>(plus80);
    map['plus100'] = Variable<int>(plus100);
    map['plus120'] = Variable<int>(plus120);
    map['plus140'] = Variable<int>(plus140);
    map['plus180'] = Variable<int>(plus180);
    map['leg_start'] = Variable<int>(legStart);
    map['in_type'] = Variable<int>(inType);
    map['out_type'] = Variable<int>(outType);
    map['extra_stats'] = Variable<String>(extraStats);
    map['mode_config'] = Variable<String>(modeConfig);
    return map;
  }

  DMatchStatisticsCompanion toCompanion(bool nullToAbsent) {
    return DMatchStatisticsCompanion(
      id: Value(id),
      playerId: Value(playerId),
      matchId: matchId == null && nullToAbsent
          ? const Value.absent()
          : Value(matchId),
      gameType: Value(gameType),
      date: Value(date),
      average: Value(average),
      firstNineAverage: Value(firstNineAverage),
      checkoutPercentage: Value(checkoutPercentage),
      plus60: Value(plus60),
      plus80: Value(plus80),
      plus100: Value(plus100),
      plus120: Value(plus120),
      plus140: Value(plus140),
      plus180: Value(plus180),
      legStart: Value(legStart),
      inType: Value(inType),
      outType: Value(outType),
      extraStats: Value(extraStats),
      modeConfig: Value(modeConfig),
    );
  }

  factory DMatchStatistic.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DMatchStatistic(
      id: serializer.fromJson<int>(json['id']),
      playerId: serializer.fromJson<int>(json['playerId']),
      matchId: serializer.fromJson<int?>(json['matchId']),
      gameType: serializer.fromJson<int>(json['gameType']),
      date: serializer.fromJson<DateTime>(json['date']),
      average: serializer.fromJson<double>(json['average']),
      firstNineAverage: serializer.fromJson<double>(json['firstNineAverage']),
      checkoutPercentage: serializer.fromJson<double>(
        json['checkoutPercentage'],
      ),
      plus60: serializer.fromJson<int>(json['plus60']),
      plus80: serializer.fromJson<int>(json['plus80']),
      plus100: serializer.fromJson<int>(json['plus100']),
      plus120: serializer.fromJson<int>(json['plus120']),
      plus140: serializer.fromJson<int>(json['plus140']),
      plus180: serializer.fromJson<int>(json['plus180']),
      legStart: serializer.fromJson<int>(json['legStart']),
      inType: serializer.fromJson<int>(json['inType']),
      outType: serializer.fromJson<int>(json['outType']),
      extraStats: serializer.fromJson<String>(json['extraStats']),
      modeConfig: serializer.fromJson<String>(json['modeConfig']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'playerId': serializer.toJson<int>(playerId),
      'matchId': serializer.toJson<int?>(matchId),
      'gameType': serializer.toJson<int>(gameType),
      'date': serializer.toJson<DateTime>(date),
      'average': serializer.toJson<double>(average),
      'firstNineAverage': serializer.toJson<double>(firstNineAverage),
      'checkoutPercentage': serializer.toJson<double>(checkoutPercentage),
      'plus60': serializer.toJson<int>(plus60),
      'plus80': serializer.toJson<int>(plus80),
      'plus100': serializer.toJson<int>(plus100),
      'plus120': serializer.toJson<int>(plus120),
      'plus140': serializer.toJson<int>(plus140),
      'plus180': serializer.toJson<int>(plus180),
      'legStart': serializer.toJson<int>(legStart),
      'inType': serializer.toJson<int>(inType),
      'outType': serializer.toJson<int>(outType),
      'extraStats': serializer.toJson<String>(extraStats),
      'modeConfig': serializer.toJson<String>(modeConfig),
    };
  }

  DMatchStatistic copyWith({
    int? id,
    int? playerId,
    Value<int?> matchId = const Value.absent(),
    int? gameType,
    DateTime? date,
    double? average,
    double? firstNineAverage,
    double? checkoutPercentage,
    int? plus60,
    int? plus80,
    int? plus100,
    int? plus120,
    int? plus140,
    int? plus180,
    int? legStart,
    int? inType,
    int? outType,
    String? extraStats,
    String? modeConfig,
  }) => DMatchStatistic(
    id: id ?? this.id,
    playerId: playerId ?? this.playerId,
    matchId: matchId.present ? matchId.value : this.matchId,
    gameType: gameType ?? this.gameType,
    date: date ?? this.date,
    average: average ?? this.average,
    firstNineAverage: firstNineAverage ?? this.firstNineAverage,
    checkoutPercentage: checkoutPercentage ?? this.checkoutPercentage,
    plus60: plus60 ?? this.plus60,
    plus80: plus80 ?? this.plus80,
    plus100: plus100 ?? this.plus100,
    plus120: plus120 ?? this.plus120,
    plus140: plus140 ?? this.plus140,
    plus180: plus180 ?? this.plus180,
    legStart: legStart ?? this.legStart,
    inType: inType ?? this.inType,
    outType: outType ?? this.outType,
    extraStats: extraStats ?? this.extraStats,
    modeConfig: modeConfig ?? this.modeConfig,
  );
  DMatchStatistic copyWithCompanion(DMatchStatisticsCompanion data) {
    return DMatchStatistic(
      id: data.id.present ? data.id.value : this.id,
      playerId: data.playerId.present ? data.playerId.value : this.playerId,
      matchId: data.matchId.present ? data.matchId.value : this.matchId,
      gameType: data.gameType.present ? data.gameType.value : this.gameType,
      date: data.date.present ? data.date.value : this.date,
      average: data.average.present ? data.average.value : this.average,
      firstNineAverage: data.firstNineAverage.present
          ? data.firstNineAverage.value
          : this.firstNineAverage,
      checkoutPercentage: data.checkoutPercentage.present
          ? data.checkoutPercentage.value
          : this.checkoutPercentage,
      plus60: data.plus60.present ? data.plus60.value : this.plus60,
      plus80: data.plus80.present ? data.plus80.value : this.plus80,
      plus100: data.plus100.present ? data.plus100.value : this.plus100,
      plus120: data.plus120.present ? data.plus120.value : this.plus120,
      plus140: data.plus140.present ? data.plus140.value : this.plus140,
      plus180: data.plus180.present ? data.plus180.value : this.plus180,
      legStart: data.legStart.present ? data.legStart.value : this.legStart,
      inType: data.inType.present ? data.inType.value : this.inType,
      outType: data.outType.present ? data.outType.value : this.outType,
      extraStats: data.extraStats.present
          ? data.extraStats.value
          : this.extraStats,
      modeConfig: data.modeConfig.present
          ? data.modeConfig.value
          : this.modeConfig,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DMatchStatistic(')
          ..write('id: $id, ')
          ..write('playerId: $playerId, ')
          ..write('matchId: $matchId, ')
          ..write('gameType: $gameType, ')
          ..write('date: $date, ')
          ..write('average: $average, ')
          ..write('firstNineAverage: $firstNineAverage, ')
          ..write('checkoutPercentage: $checkoutPercentage, ')
          ..write('plus60: $plus60, ')
          ..write('plus80: $plus80, ')
          ..write('plus100: $plus100, ')
          ..write('plus120: $plus120, ')
          ..write('plus140: $plus140, ')
          ..write('plus180: $plus180, ')
          ..write('legStart: $legStart, ')
          ..write('inType: $inType, ')
          ..write('outType: $outType, ')
          ..write('extraStats: $extraStats, ')
          ..write('modeConfig: $modeConfig')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    playerId,
    matchId,
    gameType,
    date,
    average,
    firstNineAverage,
    checkoutPercentage,
    plus60,
    plus80,
    plus100,
    plus120,
    plus140,
    plus180,
    legStart,
    inType,
    outType,
    extraStats,
    modeConfig,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DMatchStatistic &&
          other.id == this.id &&
          other.playerId == this.playerId &&
          other.matchId == this.matchId &&
          other.gameType == this.gameType &&
          other.date == this.date &&
          other.average == this.average &&
          other.firstNineAverage == this.firstNineAverage &&
          other.checkoutPercentage == this.checkoutPercentage &&
          other.plus60 == this.plus60 &&
          other.plus80 == this.plus80 &&
          other.plus100 == this.plus100 &&
          other.plus120 == this.plus120 &&
          other.plus140 == this.plus140 &&
          other.plus180 == this.plus180 &&
          other.legStart == this.legStart &&
          other.inType == this.inType &&
          other.outType == this.outType &&
          other.extraStats == this.extraStats &&
          other.modeConfig == this.modeConfig);
}

class DMatchStatisticsCompanion extends UpdateCompanion<DMatchStatistic> {
  final Value<int> id;
  final Value<int> playerId;
  final Value<int?> matchId;
  final Value<int> gameType;
  final Value<DateTime> date;
  final Value<double> average;
  final Value<double> firstNineAverage;
  final Value<double> checkoutPercentage;
  final Value<int> plus60;
  final Value<int> plus80;
  final Value<int> plus100;
  final Value<int> plus120;
  final Value<int> plus140;
  final Value<int> plus180;
  final Value<int> legStart;
  final Value<int> inType;
  final Value<int> outType;
  final Value<String> extraStats;
  final Value<String> modeConfig;
  const DMatchStatisticsCompanion({
    this.id = const Value.absent(),
    this.playerId = const Value.absent(),
    this.matchId = const Value.absent(),
    this.gameType = const Value.absent(),
    this.date = const Value.absent(),
    this.average = const Value.absent(),
    this.firstNineAverage = const Value.absent(),
    this.checkoutPercentage = const Value.absent(),
    this.plus60 = const Value.absent(),
    this.plus80 = const Value.absent(),
    this.plus100 = const Value.absent(),
    this.plus120 = const Value.absent(),
    this.plus140 = const Value.absent(),
    this.plus180 = const Value.absent(),
    this.legStart = const Value.absent(),
    this.inType = const Value.absent(),
    this.outType = const Value.absent(),
    this.extraStats = const Value.absent(),
    this.modeConfig = const Value.absent(),
  });
  DMatchStatisticsCompanion.insert({
    this.id = const Value.absent(),
    required int playerId,
    this.matchId = const Value.absent(),
    required int gameType,
    required DateTime date,
    required double average,
    required double firstNineAverage,
    required double checkoutPercentage,
    this.plus60 = const Value.absent(),
    this.plus80 = const Value.absent(),
    this.plus100 = const Value.absent(),
    this.plus120 = const Value.absent(),
    this.plus140 = const Value.absent(),
    this.plus180 = const Value.absent(),
    this.legStart = const Value.absent(),
    this.inType = const Value.absent(),
    this.outType = const Value.absent(),
    this.extraStats = const Value.absent(),
    this.modeConfig = const Value.absent(),
  }) : playerId = Value(playerId),
       gameType = Value(gameType),
       date = Value(date),
       average = Value(average),
       firstNineAverage = Value(firstNineAverage),
       checkoutPercentage = Value(checkoutPercentage);
  static Insertable<DMatchStatistic> custom({
    Expression<int>? id,
    Expression<int>? playerId,
    Expression<int>? matchId,
    Expression<int>? gameType,
    Expression<DateTime>? date,
    Expression<double>? average,
    Expression<double>? firstNineAverage,
    Expression<double>? checkoutPercentage,
    Expression<int>? plus60,
    Expression<int>? plus80,
    Expression<int>? plus100,
    Expression<int>? plus120,
    Expression<int>? plus140,
    Expression<int>? plus180,
    Expression<int>? legStart,
    Expression<int>? inType,
    Expression<int>? outType,
    Expression<String>? extraStats,
    Expression<String>? modeConfig,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (playerId != null) 'player_id': playerId,
      if (matchId != null) 'match_id': matchId,
      if (gameType != null) 'game_type': gameType,
      if (date != null) 'date': date,
      if (average != null) 'average': average,
      if (firstNineAverage != null) 'first_nine_average': firstNineAverage,
      if (checkoutPercentage != null) 'checkout_percentage': checkoutPercentage,
      if (plus60 != null) 'plus60': plus60,
      if (plus80 != null) 'plus80': plus80,
      if (plus100 != null) 'plus100': plus100,
      if (plus120 != null) 'plus120': plus120,
      if (plus140 != null) 'plus140': plus140,
      if (plus180 != null) 'plus180': plus180,
      if (legStart != null) 'leg_start': legStart,
      if (inType != null) 'in_type': inType,
      if (outType != null) 'out_type': outType,
      if (extraStats != null) 'extra_stats': extraStats,
      if (modeConfig != null) 'mode_config': modeConfig,
    });
  }

  DMatchStatisticsCompanion copyWith({
    Value<int>? id,
    Value<int>? playerId,
    Value<int?>? matchId,
    Value<int>? gameType,
    Value<DateTime>? date,
    Value<double>? average,
    Value<double>? firstNineAverage,
    Value<double>? checkoutPercentage,
    Value<int>? plus60,
    Value<int>? plus80,
    Value<int>? plus100,
    Value<int>? plus120,
    Value<int>? plus140,
    Value<int>? plus180,
    Value<int>? legStart,
    Value<int>? inType,
    Value<int>? outType,
    Value<String>? extraStats,
    Value<String>? modeConfig,
  }) {
    return DMatchStatisticsCompanion(
      id: id ?? this.id,
      playerId: playerId ?? this.playerId,
      matchId: matchId ?? this.matchId,
      gameType: gameType ?? this.gameType,
      date: date ?? this.date,
      average: average ?? this.average,
      firstNineAverage: firstNineAverage ?? this.firstNineAverage,
      checkoutPercentage: checkoutPercentage ?? this.checkoutPercentage,
      plus60: plus60 ?? this.plus60,
      plus80: plus80 ?? this.plus80,
      plus100: plus100 ?? this.plus100,
      plus120: plus120 ?? this.plus120,
      plus140: plus140 ?? this.plus140,
      plus180: plus180 ?? this.plus180,
      legStart: legStart ?? this.legStart,
      inType: inType ?? this.inType,
      outType: outType ?? this.outType,
      extraStats: extraStats ?? this.extraStats,
      modeConfig: modeConfig ?? this.modeConfig,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (playerId.present) {
      map['player_id'] = Variable<int>(playerId.value);
    }
    if (matchId.present) {
      map['match_id'] = Variable<int>(matchId.value);
    }
    if (gameType.present) {
      map['game_type'] = Variable<int>(gameType.value);
    }
    if (date.present) {
      map['date'] = Variable<DateTime>(date.value);
    }
    if (average.present) {
      map['average'] = Variable<double>(average.value);
    }
    if (firstNineAverage.present) {
      map['first_nine_average'] = Variable<double>(firstNineAverage.value);
    }
    if (checkoutPercentage.present) {
      map['checkout_percentage'] = Variable<double>(checkoutPercentage.value);
    }
    if (plus60.present) {
      map['plus60'] = Variable<int>(plus60.value);
    }
    if (plus80.present) {
      map['plus80'] = Variable<int>(plus80.value);
    }
    if (plus100.present) {
      map['plus100'] = Variable<int>(plus100.value);
    }
    if (plus120.present) {
      map['plus120'] = Variable<int>(plus120.value);
    }
    if (plus140.present) {
      map['plus140'] = Variable<int>(plus140.value);
    }
    if (plus180.present) {
      map['plus180'] = Variable<int>(plus180.value);
    }
    if (legStart.present) {
      map['leg_start'] = Variable<int>(legStart.value);
    }
    if (inType.present) {
      map['in_type'] = Variable<int>(inType.value);
    }
    if (outType.present) {
      map['out_type'] = Variable<int>(outType.value);
    }
    if (extraStats.present) {
      map['extra_stats'] = Variable<String>(extraStats.value);
    }
    if (modeConfig.present) {
      map['mode_config'] = Variable<String>(modeConfig.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DMatchStatisticsCompanion(')
          ..write('id: $id, ')
          ..write('playerId: $playerId, ')
          ..write('matchId: $matchId, ')
          ..write('gameType: $gameType, ')
          ..write('date: $date, ')
          ..write('average: $average, ')
          ..write('firstNineAverage: $firstNineAverage, ')
          ..write('checkoutPercentage: $checkoutPercentage, ')
          ..write('plus60: $plus60, ')
          ..write('plus80: $plus80, ')
          ..write('plus100: $plus100, ')
          ..write('plus120: $plus120, ')
          ..write('plus140: $plus140, ')
          ..write('plus180: $plus180, ')
          ..write('legStart: $legStart, ')
          ..write('inType: $inType, ')
          ..write('outType: $outType, ')
          ..write('extraStats: $extraStats, ')
          ..write('modeConfig: $modeConfig')
          ..write(')'))
        .toString();
  }
}

abstract class _$MyDatabase extends GeneratedDatabase {
  _$MyDatabase(QueryExecutor e) : super(e);
  $MyDatabaseManager get managers => $MyDatabaseManager(this);
  late final $DLegsTable dLegs = $DLegsTable(this);
  late final $DGamesTable dGames = $DGamesTable(this);
  late final $DMtchsTable dMtchs = $DMtchsTable(this);
  late final $DPlayersTable dPlayers = $DPlayersTable(this);
  late final $DThrwsTable dThrws = $DThrwsTable(this);
  late final $DTurnsTable dTurns = $DTurnsTable(this);
  late final $DMatchStatisticsTable dMatchStatistics = $DMatchStatisticsTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    dLegs,
    dGames,
    dMtchs,
    dPlayers,
    dThrws,
    dTurns,
    dMatchStatistics,
  ];
}

typedef $$DLegsTableCreateCompanionBuilder =
    DLegsCompanion Function({Value<int> id, Value<int?> gameId});
typedef $$DLegsTableUpdateCompanionBuilder =
    DLegsCompanion Function({Value<int> id, Value<int?> gameId});

class $$DLegsTableFilterComposer extends Composer<_$MyDatabase, $DLegsTable> {
  $$DLegsTableFilterComposer({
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

  ColumnFilters<int> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DLegsTableOrderingComposer extends Composer<_$MyDatabase, $DLegsTable> {
  $$DLegsTableOrderingComposer({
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

  ColumnOrderings<int> get gameId => $composableBuilder(
    column: $table.gameId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DLegsTableAnnotationComposer
    extends Composer<_$MyDatabase, $DLegsTable> {
  $$DLegsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get gameId =>
      $composableBuilder(column: $table.gameId, builder: (column) => column);
}

class $$DLegsTableTableManager
    extends
        RootTableManager<
          _$MyDatabase,
          $DLegsTable,
          DLeg,
          $$DLegsTableFilterComposer,
          $$DLegsTableOrderingComposer,
          $$DLegsTableAnnotationComposer,
          $$DLegsTableCreateCompanionBuilder,
          $$DLegsTableUpdateCompanionBuilder,
          (DLeg, BaseReferences<_$MyDatabase, $DLegsTable, DLeg>),
          DLeg,
          PrefetchHooks Function()
        > {
  $$DLegsTableTableManager(_$MyDatabase db, $DLegsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DLegsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DLegsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DLegsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> gameId = const Value.absent(),
              }) => DLegsCompanion(id: id, gameId: gameId),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> gameId = const Value.absent(),
              }) => DLegsCompanion.insert(id: id, gameId: gameId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DLegsTable, DLeg>(table),
                  BaseReferences<_$MyDatabase, $DLegsTable, DLeg>(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DLegsTableProcessedTableManager =
    ProcessedTableManager<
      _$MyDatabase,
      $DLegsTable,
      DLeg,
      $$DLegsTableFilterComposer,
      $$DLegsTableOrderingComposer,
      $$DLegsTableAnnotationComposer,
      $$DLegsTableCreateCompanionBuilder,
      $$DLegsTableUpdateCompanionBuilder,
      (DLeg, BaseReferences<_$MyDatabase, $DLegsTable, DLeg>),
      DLeg,
      PrefetchHooks Function()
    >;
typedef $$DGamesTableCreateCompanionBuilder =
    DGamesCompanion Function({
      Value<int> id,
      Value<int?> mtchId,
      Value<int?> playerId,
    });
typedef $$DGamesTableUpdateCompanionBuilder =
    DGamesCompanion Function({
      Value<int> id,
      Value<int?> mtchId,
      Value<int?> playerId,
    });

class $$DGamesTableFilterComposer extends Composer<_$MyDatabase, $DGamesTable> {
  $$DGamesTableFilterComposer({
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

  ColumnFilters<int> get mtchId => $composableBuilder(
    column: $table.mtchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DGamesTableOrderingComposer
    extends Composer<_$MyDatabase, $DGamesTable> {
  $$DGamesTableOrderingComposer({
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

  ColumnOrderings<int> get mtchId => $composableBuilder(
    column: $table.mtchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DGamesTableAnnotationComposer
    extends Composer<_$MyDatabase, $DGamesTable> {
  $$DGamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get mtchId =>
      $composableBuilder(column: $table.mtchId, builder: (column) => column);

  GeneratedColumn<int> get playerId =>
      $composableBuilder(column: $table.playerId, builder: (column) => column);
}

class $$DGamesTableTableManager
    extends
        RootTableManager<
          _$MyDatabase,
          $DGamesTable,
          DGame,
          $$DGamesTableFilterComposer,
          $$DGamesTableOrderingComposer,
          $$DGamesTableAnnotationComposer,
          $$DGamesTableCreateCompanionBuilder,
          $$DGamesTableUpdateCompanionBuilder,
          (DGame, BaseReferences<_$MyDatabase, $DGamesTable, DGame>),
          DGame,
          PrefetchHooks Function()
        > {
  $$DGamesTableTableManager(_$MyDatabase db, $DGamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DGamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DGamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DGamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> mtchId = const Value.absent(),
                Value<int?> playerId = const Value.absent(),
              }) => DGamesCompanion(id: id, mtchId: mtchId, playerId: playerId),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> mtchId = const Value.absent(),
                Value<int?> playerId = const Value.absent(),
              }) => DGamesCompanion.insert(
                id: id,
                mtchId: mtchId,
                playerId: playerId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DGamesTable, DGame>(table),
                  BaseReferences<_$MyDatabase, $DGamesTable, DGame>(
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

typedef $$DGamesTableProcessedTableManager =
    ProcessedTableManager<
      _$MyDatabase,
      $DGamesTable,
      DGame,
      $$DGamesTableFilterComposer,
      $$DGamesTableOrderingComposer,
      $$DGamesTableAnnotationComposer,
      $$DGamesTableCreateCompanionBuilder,
      $$DGamesTableUpdateCompanionBuilder,
      (DGame, BaseReferences<_$MyDatabase, $DGamesTable, DGame>),
      DGame,
      PrefetchHooks Function()
    >;
typedef $$DMtchsTableCreateCompanionBuilder =
    DMtchsCompanion Function({
      Value<int> id,
      Value<int?> mtchId,
      Value<int?> playerId,
      required int gameType,
      required int gameMode,
      required int turn,
      Value<DateTime> date,
      Value<DateTime?> endDate,
      Value<int?> winnerId,
      Value<int?> baseScore,
      Value<bool> isRemote,
      Value<String?> remoteMatchId,
    });
typedef $$DMtchsTableUpdateCompanionBuilder =
    DMtchsCompanion Function({
      Value<int> id,
      Value<int?> mtchId,
      Value<int?> playerId,
      Value<int> gameType,
      Value<int> gameMode,
      Value<int> turn,
      Value<DateTime> date,
      Value<DateTime?> endDate,
      Value<int?> winnerId,
      Value<int?> baseScore,
      Value<bool> isRemote,
      Value<String?> remoteMatchId,
    });

class $$DMtchsTableFilterComposer extends Composer<_$MyDatabase, $DMtchsTable> {
  $$DMtchsTableFilterComposer({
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

  ColumnFilters<int> get mtchId => $composableBuilder(
    column: $table.mtchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gameType => $composableBuilder(
    column: $table.gameType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gameMode => $composableBuilder(
    column: $table.gameMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get turn => $composableBuilder(
    column: $table.turn,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get winnerId => $composableBuilder(
    column: $table.winnerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get baseScore => $composableBuilder(
    column: $table.baseScore,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isRemote => $composableBuilder(
    column: $table.isRemote,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get remoteMatchId => $composableBuilder(
    column: $table.remoteMatchId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DMtchsTableOrderingComposer
    extends Composer<_$MyDatabase, $DMtchsTable> {
  $$DMtchsTableOrderingComposer({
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

  ColumnOrderings<int> get mtchId => $composableBuilder(
    column: $table.mtchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gameType => $composableBuilder(
    column: $table.gameType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gameMode => $composableBuilder(
    column: $table.gameMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get turn => $composableBuilder(
    column: $table.turn,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endDate => $composableBuilder(
    column: $table.endDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get winnerId => $composableBuilder(
    column: $table.winnerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get baseScore => $composableBuilder(
    column: $table.baseScore,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isRemote => $composableBuilder(
    column: $table.isRemote,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get remoteMatchId => $composableBuilder(
    column: $table.remoteMatchId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DMtchsTableAnnotationComposer
    extends Composer<_$MyDatabase, $DMtchsTable> {
  $$DMtchsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get mtchId =>
      $composableBuilder(column: $table.mtchId, builder: (column) => column);

  GeneratedColumn<int> get playerId =>
      $composableBuilder(column: $table.playerId, builder: (column) => column);

  GeneratedColumn<int> get gameType =>
      $composableBuilder(column: $table.gameType, builder: (column) => column);

  GeneratedColumn<int> get gameMode =>
      $composableBuilder(column: $table.gameMode, builder: (column) => column);

  GeneratedColumn<int> get turn =>
      $composableBuilder(column: $table.turn, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<DateTime> get endDate =>
      $composableBuilder(column: $table.endDate, builder: (column) => column);

  GeneratedColumn<int> get winnerId =>
      $composableBuilder(column: $table.winnerId, builder: (column) => column);

  GeneratedColumn<int> get baseScore =>
      $composableBuilder(column: $table.baseScore, builder: (column) => column);

  GeneratedColumn<bool> get isRemote =>
      $composableBuilder(column: $table.isRemote, builder: (column) => column);

  GeneratedColumn<String> get remoteMatchId => $composableBuilder(
    column: $table.remoteMatchId,
    builder: (column) => column,
  );
}

class $$DMtchsTableTableManager
    extends
        RootTableManager<
          _$MyDatabase,
          $DMtchsTable,
          DMtch,
          $$DMtchsTableFilterComposer,
          $$DMtchsTableOrderingComposer,
          $$DMtchsTableAnnotationComposer,
          $$DMtchsTableCreateCompanionBuilder,
          $$DMtchsTableUpdateCompanionBuilder,
          (DMtch, BaseReferences<_$MyDatabase, $DMtchsTable, DMtch>),
          DMtch,
          PrefetchHooks Function()
        > {
  $$DMtchsTableTableManager(_$MyDatabase db, $DMtchsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DMtchsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DMtchsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DMtchsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> mtchId = const Value.absent(),
                Value<int?> playerId = const Value.absent(),
                Value<int> gameType = const Value.absent(),
                Value<int> gameMode = const Value.absent(),
                Value<int> turn = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<int?> winnerId = const Value.absent(),
                Value<int?> baseScore = const Value.absent(),
                Value<bool> isRemote = const Value.absent(),
                Value<String?> remoteMatchId = const Value.absent(),
              }) => DMtchsCompanion(
                id: id,
                mtchId: mtchId,
                playerId: playerId,
                gameType: gameType,
                gameMode: gameMode,
                turn: turn,
                date: date,
                endDate: endDate,
                winnerId: winnerId,
                baseScore: baseScore,
                isRemote: isRemote,
                remoteMatchId: remoteMatchId,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> mtchId = const Value.absent(),
                Value<int?> playerId = const Value.absent(),
                required int gameType,
                required int gameMode,
                required int turn,
                Value<DateTime> date = const Value.absent(),
                Value<DateTime?> endDate = const Value.absent(),
                Value<int?> winnerId = const Value.absent(),
                Value<int?> baseScore = const Value.absent(),
                Value<bool> isRemote = const Value.absent(),
                Value<String?> remoteMatchId = const Value.absent(),
              }) => DMtchsCompanion.insert(
                id: id,
                mtchId: mtchId,
                playerId: playerId,
                gameType: gameType,
                gameMode: gameMode,
                turn: turn,
                date: date,
                endDate: endDate,
                winnerId: winnerId,
                baseScore: baseScore,
                isRemote: isRemote,
                remoteMatchId: remoteMatchId,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DMtchsTable, DMtch>(table),
                  BaseReferences<_$MyDatabase, $DMtchsTable, DMtch>(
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

typedef $$DMtchsTableProcessedTableManager =
    ProcessedTableManager<
      _$MyDatabase,
      $DMtchsTable,
      DMtch,
      $$DMtchsTableFilterComposer,
      $$DMtchsTableOrderingComposer,
      $$DMtchsTableAnnotationComposer,
      $$DMtchsTableCreateCompanionBuilder,
      $$DMtchsTableUpdateCompanionBuilder,
      (DMtch, BaseReferences<_$MyDatabase, $DMtchsTable, DMtch>),
      DMtch,
      PrefetchHooks Function()
    >;
typedef $$DPlayersTableCreateCompanionBuilder =
    DPlayersCompanion Function({
      Value<int> id,
      required String displayName,
      required String avatarLink,
    });
typedef $$DPlayersTableUpdateCompanionBuilder =
    DPlayersCompanion Function({
      Value<int> id,
      Value<String> displayName,
      Value<String> avatarLink,
    });

class $$DPlayersTableFilterComposer
    extends Composer<_$MyDatabase, $DPlayersTable> {
  $$DPlayersTableFilterComposer({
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

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarLink => $composableBuilder(
    column: $table.avatarLink,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DPlayersTableOrderingComposer
    extends Composer<_$MyDatabase, $DPlayersTable> {
  $$DPlayersTableOrderingComposer({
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

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarLink => $composableBuilder(
    column: $table.avatarLink,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DPlayersTableAnnotationComposer
    extends Composer<_$MyDatabase, $DPlayersTable> {
  $$DPlayersTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarLink => $composableBuilder(
    column: $table.avatarLink,
    builder: (column) => column,
  );
}

class $$DPlayersTableTableManager
    extends
        RootTableManager<
          _$MyDatabase,
          $DPlayersTable,
          DPlayer,
          $$DPlayersTableFilterComposer,
          $$DPlayersTableOrderingComposer,
          $$DPlayersTableAnnotationComposer,
          $$DPlayersTableCreateCompanionBuilder,
          $$DPlayersTableUpdateCompanionBuilder,
          (DPlayer, BaseReferences<_$MyDatabase, $DPlayersTable, DPlayer>),
          DPlayer,
          PrefetchHooks Function()
        > {
  $$DPlayersTableTableManager(_$MyDatabase db, $DPlayersTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DPlayersTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DPlayersTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DPlayersTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> displayName = const Value.absent(),
                Value<String> avatarLink = const Value.absent(),
              }) => DPlayersCompanion(
                id: id,
                displayName: displayName,
                avatarLink: avatarLink,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String displayName,
                required String avatarLink,
              }) => DPlayersCompanion.insert(
                id: id,
                displayName: displayName,
                avatarLink: avatarLink,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DPlayersTable, DPlayer>(table),
                  BaseReferences<_$MyDatabase, $DPlayersTable, DPlayer>(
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

typedef $$DPlayersTableProcessedTableManager =
    ProcessedTableManager<
      _$MyDatabase,
      $DPlayersTable,
      DPlayer,
      $$DPlayersTableFilterComposer,
      $$DPlayersTableOrderingComposer,
      $$DPlayersTableAnnotationComposer,
      $$DPlayersTableCreateCompanionBuilder,
      $$DPlayersTableUpdateCompanionBuilder,
      (DPlayer, BaseReferences<_$MyDatabase, $DPlayersTable, DPlayer>),
      DPlayer,
      PrefetchHooks Function()
    >;
typedef $$DThrwsTableCreateCompanionBuilder =
    DThrwsCompanion Function({
      Value<int> id,
      required int multiplicityy,
      required int section,
      Value<int?> turnId,
      Value<double?> xCoord,
      Value<double?> yCoord,
    });
typedef $$DThrwsTableUpdateCompanionBuilder =
    DThrwsCompanion Function({
      Value<int> id,
      Value<int> multiplicityy,
      Value<int> section,
      Value<int?> turnId,
      Value<double?> xCoord,
      Value<double?> yCoord,
    });

class $$DThrwsTableFilterComposer extends Composer<_$MyDatabase, $DThrwsTable> {
  $$DThrwsTableFilterComposer({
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

  ColumnFilters<int> get multiplicityy => $composableBuilder(
    column: $table.multiplicityy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get turnId => $composableBuilder(
    column: $table.turnId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get xCoord => $composableBuilder(
    column: $table.xCoord,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get yCoord => $composableBuilder(
    column: $table.yCoord,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DThrwsTableOrderingComposer
    extends Composer<_$MyDatabase, $DThrwsTable> {
  $$DThrwsTableOrderingComposer({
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

  ColumnOrderings<int> get multiplicityy => $composableBuilder(
    column: $table.multiplicityy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get section => $composableBuilder(
    column: $table.section,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get turnId => $composableBuilder(
    column: $table.turnId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get xCoord => $composableBuilder(
    column: $table.xCoord,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get yCoord => $composableBuilder(
    column: $table.yCoord,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DThrwsTableAnnotationComposer
    extends Composer<_$MyDatabase, $DThrwsTable> {
  $$DThrwsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get multiplicityy => $composableBuilder(
    column: $table.multiplicityy,
    builder: (column) => column,
  );

  GeneratedColumn<int> get section =>
      $composableBuilder(column: $table.section, builder: (column) => column);

  GeneratedColumn<int> get turnId =>
      $composableBuilder(column: $table.turnId, builder: (column) => column);

  GeneratedColumn<double> get xCoord =>
      $composableBuilder(column: $table.xCoord, builder: (column) => column);

  GeneratedColumn<double> get yCoord =>
      $composableBuilder(column: $table.yCoord, builder: (column) => column);
}

class $$DThrwsTableTableManager
    extends
        RootTableManager<
          _$MyDatabase,
          $DThrwsTable,
          DThrw,
          $$DThrwsTableFilterComposer,
          $$DThrwsTableOrderingComposer,
          $$DThrwsTableAnnotationComposer,
          $$DThrwsTableCreateCompanionBuilder,
          $$DThrwsTableUpdateCompanionBuilder,
          (DThrw, BaseReferences<_$MyDatabase, $DThrwsTable, DThrw>),
          DThrw,
          PrefetchHooks Function()
        > {
  $$DThrwsTableTableManager(_$MyDatabase db, $DThrwsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DThrwsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DThrwsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DThrwsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> multiplicityy = const Value.absent(),
                Value<int> section = const Value.absent(),
                Value<int?> turnId = const Value.absent(),
                Value<double?> xCoord = const Value.absent(),
                Value<double?> yCoord = const Value.absent(),
              }) => DThrwsCompanion(
                id: id,
                multiplicityy: multiplicityy,
                section: section,
                turnId: turnId,
                xCoord: xCoord,
                yCoord: yCoord,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int multiplicityy,
                required int section,
                Value<int?> turnId = const Value.absent(),
                Value<double?> xCoord = const Value.absent(),
                Value<double?> yCoord = const Value.absent(),
              }) => DThrwsCompanion.insert(
                id: id,
                multiplicityy: multiplicityy,
                section: section,
                turnId: turnId,
                xCoord: xCoord,
                yCoord: yCoord,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DThrwsTable, DThrw>(table),
                  BaseReferences<_$MyDatabase, $DThrwsTable, DThrw>(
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

typedef $$DThrwsTableProcessedTableManager =
    ProcessedTableManager<
      _$MyDatabase,
      $DThrwsTable,
      DThrw,
      $$DThrwsTableFilterComposer,
      $$DThrwsTableOrderingComposer,
      $$DThrwsTableAnnotationComposer,
      $$DThrwsTableCreateCompanionBuilder,
      $$DThrwsTableUpdateCompanionBuilder,
      (DThrw, BaseReferences<_$MyDatabase, $DThrwsTable, DThrw>),
      DThrw,
      PrefetchHooks Function()
    >;
typedef $$DTurnsTableCreateCompanionBuilder =
    DTurnsCompanion Function({
      Value<int> id,
      Value<int?> score,
      Value<int?> legId,
    });
typedef $$DTurnsTableUpdateCompanionBuilder =
    DTurnsCompanion Function({
      Value<int> id,
      Value<int?> score,
      Value<int?> legId,
    });

class $$DTurnsTableFilterComposer extends Composer<_$MyDatabase, $DTurnsTable> {
  $$DTurnsTableFilterComposer({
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

  ColumnFilters<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get legId => $composableBuilder(
    column: $table.legId,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DTurnsTableOrderingComposer
    extends Composer<_$MyDatabase, $DTurnsTable> {
  $$DTurnsTableOrderingComposer({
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

  ColumnOrderings<int> get score => $composableBuilder(
    column: $table.score,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get legId => $composableBuilder(
    column: $table.legId,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DTurnsTableAnnotationComposer
    extends Composer<_$MyDatabase, $DTurnsTable> {
  $$DTurnsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get score =>
      $composableBuilder(column: $table.score, builder: (column) => column);

  GeneratedColumn<int> get legId =>
      $composableBuilder(column: $table.legId, builder: (column) => column);
}

class $$DTurnsTableTableManager
    extends
        RootTableManager<
          _$MyDatabase,
          $DTurnsTable,
          DTurn,
          $$DTurnsTableFilterComposer,
          $$DTurnsTableOrderingComposer,
          $$DTurnsTableAnnotationComposer,
          $$DTurnsTableCreateCompanionBuilder,
          $$DTurnsTableUpdateCompanionBuilder,
          (DTurn, BaseReferences<_$MyDatabase, $DTurnsTable, DTurn>),
          DTurn,
          PrefetchHooks Function()
        > {
  $$DTurnsTableTableManager(_$MyDatabase db, $DTurnsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DTurnsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DTurnsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DTurnsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> score = const Value.absent(),
                Value<int?> legId = const Value.absent(),
              }) => DTurnsCompanion(id: id, score: score, legId: legId),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> score = const Value.absent(),
                Value<int?> legId = const Value.absent(),
              }) => DTurnsCompanion.insert(id: id, score: score, legId: legId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DTurnsTable, DTurn>(table),
                  BaseReferences<_$MyDatabase, $DTurnsTable, DTurn>(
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

typedef $$DTurnsTableProcessedTableManager =
    ProcessedTableManager<
      _$MyDatabase,
      $DTurnsTable,
      DTurn,
      $$DTurnsTableFilterComposer,
      $$DTurnsTableOrderingComposer,
      $$DTurnsTableAnnotationComposer,
      $$DTurnsTableCreateCompanionBuilder,
      $$DTurnsTableUpdateCompanionBuilder,
      (DTurn, BaseReferences<_$MyDatabase, $DTurnsTable, DTurn>),
      DTurn,
      PrefetchHooks Function()
    >;
typedef $$DMatchStatisticsTableCreateCompanionBuilder =
    DMatchStatisticsCompanion Function({
      Value<int> id,
      required int playerId,
      Value<int?> matchId,
      required int gameType,
      required DateTime date,
      required double average,
      required double firstNineAverage,
      required double checkoutPercentage,
      Value<int> plus60,
      Value<int> plus80,
      Value<int> plus100,
      Value<int> plus120,
      Value<int> plus140,
      Value<int> plus180,
      Value<int> legStart,
      Value<int> inType,
      Value<int> outType,
      Value<String> extraStats,
      Value<String> modeConfig,
    });
typedef $$DMatchStatisticsTableUpdateCompanionBuilder =
    DMatchStatisticsCompanion Function({
      Value<int> id,
      Value<int> playerId,
      Value<int?> matchId,
      Value<int> gameType,
      Value<DateTime> date,
      Value<double> average,
      Value<double> firstNineAverage,
      Value<double> checkoutPercentage,
      Value<int> plus60,
      Value<int> plus80,
      Value<int> plus100,
      Value<int> plus120,
      Value<int> plus140,
      Value<int> plus180,
      Value<int> legStart,
      Value<int> inType,
      Value<int> outType,
      Value<String> extraStats,
      Value<String> modeConfig,
    });

class $$DMatchStatisticsTableFilterComposer
    extends Composer<_$MyDatabase, $DMatchStatisticsTable> {
  $$DMatchStatisticsTableFilterComposer({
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

  ColumnFilters<int> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gameType => $composableBuilder(
    column: $table.gameType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get average => $composableBuilder(
    column: $table.average,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get firstNineAverage => $composableBuilder(
    column: $table.firstNineAverage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get checkoutPercentage => $composableBuilder(
    column: $table.checkoutPercentage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plus60 => $composableBuilder(
    column: $table.plus60,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plus80 => $composableBuilder(
    column: $table.plus80,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plus100 => $composableBuilder(
    column: $table.plus100,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plus120 => $composableBuilder(
    column: $table.plus120,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plus140 => $composableBuilder(
    column: $table.plus140,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get plus180 => $composableBuilder(
    column: $table.plus180,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get legStart => $composableBuilder(
    column: $table.legStart,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get inType => $composableBuilder(
    column: $table.inType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get outType => $composableBuilder(
    column: $table.outType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get extraStats => $composableBuilder(
    column: $table.extraStats,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get modeConfig => $composableBuilder(
    column: $table.modeConfig,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DMatchStatisticsTableOrderingComposer
    extends Composer<_$MyDatabase, $DMatchStatisticsTable> {
  $$DMatchStatisticsTableOrderingComposer({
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

  ColumnOrderings<int> get playerId => $composableBuilder(
    column: $table.playerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get matchId => $composableBuilder(
    column: $table.matchId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gameType => $composableBuilder(
    column: $table.gameType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get date => $composableBuilder(
    column: $table.date,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get average => $composableBuilder(
    column: $table.average,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get firstNineAverage => $composableBuilder(
    column: $table.firstNineAverage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get checkoutPercentage => $composableBuilder(
    column: $table.checkoutPercentage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plus60 => $composableBuilder(
    column: $table.plus60,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plus80 => $composableBuilder(
    column: $table.plus80,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plus100 => $composableBuilder(
    column: $table.plus100,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plus120 => $composableBuilder(
    column: $table.plus120,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plus140 => $composableBuilder(
    column: $table.plus140,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get plus180 => $composableBuilder(
    column: $table.plus180,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get legStart => $composableBuilder(
    column: $table.legStart,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get inType => $composableBuilder(
    column: $table.inType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get outType => $composableBuilder(
    column: $table.outType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get extraStats => $composableBuilder(
    column: $table.extraStats,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get modeConfig => $composableBuilder(
    column: $table.modeConfig,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DMatchStatisticsTableAnnotationComposer
    extends Composer<_$MyDatabase, $DMatchStatisticsTable> {
  $$DMatchStatisticsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get playerId =>
      $composableBuilder(column: $table.playerId, builder: (column) => column);

  GeneratedColumn<int> get matchId =>
      $composableBuilder(column: $table.matchId, builder: (column) => column);

  GeneratedColumn<int> get gameType =>
      $composableBuilder(column: $table.gameType, builder: (column) => column);

  GeneratedColumn<DateTime> get date =>
      $composableBuilder(column: $table.date, builder: (column) => column);

  GeneratedColumn<double> get average =>
      $composableBuilder(column: $table.average, builder: (column) => column);

  GeneratedColumn<double> get firstNineAverage => $composableBuilder(
    column: $table.firstNineAverage,
    builder: (column) => column,
  );

  GeneratedColumn<double> get checkoutPercentage => $composableBuilder(
    column: $table.checkoutPercentage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get plus60 =>
      $composableBuilder(column: $table.plus60, builder: (column) => column);

  GeneratedColumn<int> get plus80 =>
      $composableBuilder(column: $table.plus80, builder: (column) => column);

  GeneratedColumn<int> get plus100 =>
      $composableBuilder(column: $table.plus100, builder: (column) => column);

  GeneratedColumn<int> get plus120 =>
      $composableBuilder(column: $table.plus120, builder: (column) => column);

  GeneratedColumn<int> get plus140 =>
      $composableBuilder(column: $table.plus140, builder: (column) => column);

  GeneratedColumn<int> get plus180 =>
      $composableBuilder(column: $table.plus180, builder: (column) => column);

  GeneratedColumn<int> get legStart =>
      $composableBuilder(column: $table.legStart, builder: (column) => column);

  GeneratedColumn<int> get inType =>
      $composableBuilder(column: $table.inType, builder: (column) => column);

  GeneratedColumn<int> get outType =>
      $composableBuilder(column: $table.outType, builder: (column) => column);

  GeneratedColumn<String> get extraStats => $composableBuilder(
    column: $table.extraStats,
    builder: (column) => column,
  );

  GeneratedColumn<String> get modeConfig => $composableBuilder(
    column: $table.modeConfig,
    builder: (column) => column,
  );
}

class $$DMatchStatisticsTableTableManager
    extends
        RootTableManager<
          _$MyDatabase,
          $DMatchStatisticsTable,
          DMatchStatistic,
          $$DMatchStatisticsTableFilterComposer,
          $$DMatchStatisticsTableOrderingComposer,
          $$DMatchStatisticsTableAnnotationComposer,
          $$DMatchStatisticsTableCreateCompanionBuilder,
          $$DMatchStatisticsTableUpdateCompanionBuilder,
          (
            DMatchStatistic,
            BaseReferences<
              _$MyDatabase,
              $DMatchStatisticsTable,
              DMatchStatistic
            >,
          ),
          DMatchStatistic,
          PrefetchHooks Function()
        > {
  $$DMatchStatisticsTableTableManager(
    _$MyDatabase db,
    $DMatchStatisticsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DMatchStatisticsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DMatchStatisticsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DMatchStatisticsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> playerId = const Value.absent(),
                Value<int?> matchId = const Value.absent(),
                Value<int> gameType = const Value.absent(),
                Value<DateTime> date = const Value.absent(),
                Value<double> average = const Value.absent(),
                Value<double> firstNineAverage = const Value.absent(),
                Value<double> checkoutPercentage = const Value.absent(),
                Value<int> plus60 = const Value.absent(),
                Value<int> plus80 = const Value.absent(),
                Value<int> plus100 = const Value.absent(),
                Value<int> plus120 = const Value.absent(),
                Value<int> plus140 = const Value.absent(),
                Value<int> plus180 = const Value.absent(),
                Value<int> legStart = const Value.absent(),
                Value<int> inType = const Value.absent(),
                Value<int> outType = const Value.absent(),
                Value<String> extraStats = const Value.absent(),
                Value<String> modeConfig = const Value.absent(),
              }) => DMatchStatisticsCompanion(
                id: id,
                playerId: playerId,
                matchId: matchId,
                gameType: gameType,
                date: date,
                average: average,
                firstNineAverage: firstNineAverage,
                checkoutPercentage: checkoutPercentage,
                plus60: plus60,
                plus80: plus80,
                plus100: plus100,
                plus120: plus120,
                plus140: plus140,
                plus180: plus180,
                legStart: legStart,
                inType: inType,
                outType: outType,
                extraStats: extraStats,
                modeConfig: modeConfig,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int playerId,
                Value<int?> matchId = const Value.absent(),
                required int gameType,
                required DateTime date,
                required double average,
                required double firstNineAverage,
                required double checkoutPercentage,
                Value<int> plus60 = const Value.absent(),
                Value<int> plus80 = const Value.absent(),
                Value<int> plus100 = const Value.absent(),
                Value<int> plus120 = const Value.absent(),
                Value<int> plus140 = const Value.absent(),
                Value<int> plus180 = const Value.absent(),
                Value<int> legStart = const Value.absent(),
                Value<int> inType = const Value.absent(),
                Value<int> outType = const Value.absent(),
                Value<String> extraStats = const Value.absent(),
                Value<String> modeConfig = const Value.absent(),
              }) => DMatchStatisticsCompanion.insert(
                id: id,
                playerId: playerId,
                matchId: matchId,
                gameType: gameType,
                date: date,
                average: average,
                firstNineAverage: firstNineAverage,
                checkoutPercentage: checkoutPercentage,
                plus60: plus60,
                plus80: plus80,
                plus100: plus100,
                plus120: plus120,
                plus140: plus140,
                plus180: plus180,
                legStart: legStart,
                inType: inType,
                outType: outType,
                extraStats: extraStats,
                modeConfig: modeConfig,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DMatchStatisticsTable, DMatchStatistic>(table),
                  BaseReferences<
                    _$MyDatabase,
                    $DMatchStatisticsTable,
                    DMatchStatistic
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DMatchStatisticsTableProcessedTableManager =
    ProcessedTableManager<
      _$MyDatabase,
      $DMatchStatisticsTable,
      DMatchStatistic,
      $$DMatchStatisticsTableFilterComposer,
      $$DMatchStatisticsTableOrderingComposer,
      $$DMatchStatisticsTableAnnotationComposer,
      $$DMatchStatisticsTableCreateCompanionBuilder,
      $$DMatchStatisticsTableUpdateCompanionBuilder,
      (
        DMatchStatistic,
        BaseReferences<_$MyDatabase, $DMatchStatisticsTable, DMatchStatistic>,
      ),
      DMatchStatistic,
      PrefetchHooks Function()
    >;

class $MyDatabaseManager {
  final _$MyDatabase _db;
  $MyDatabaseManager(this._db);
  $$DLegsTableTableManager get dLegs =>
      $$DLegsTableTableManager(_db, _db.dLegs);
  $$DGamesTableTableManager get dGames =>
      $$DGamesTableTableManager(_db, _db.dGames);
  $$DMtchsTableTableManager get dMtchs =>
      $$DMtchsTableTableManager(_db, _db.dMtchs);
  $$DPlayersTableTableManager get dPlayers =>
      $$DPlayersTableTableManager(_db, _db.dPlayers);
  $$DThrwsTableTableManager get dThrws =>
      $$DThrwsTableTableManager(_db, _db.dThrws);
  $$DTurnsTableTableManager get dTurns =>
      $$DTurnsTableTableManager(_db, _db.dTurns);
  $$DMatchStatisticsTableTableManager get dMatchStatistics =>
      $$DMatchStatisticsTableTableManager(_db, _db.dMatchStatistics);
}
