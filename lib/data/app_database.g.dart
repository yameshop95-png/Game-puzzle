// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ProgressTable extends Progress
    with TableInfo<$ProgressTable, ProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _imageIdMeta = const VerificationMeta(
    'imageId',
  );
  @override
  late final GeneratedColumn<String> imageId = GeneratedColumn<String>(
    'image_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _modeMeta = const VerificationMeta('mode');
  @override
  late final GeneratedColumn<String> mode = GeneratedColumn<String>(
    'mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _solvedAtMeta = const VerificationMeta(
    'solvedAt',
  );
  @override
  late final GeneratedColumn<DateTime> solvedAt = GeneratedColumn<DateTime>(
    'solved_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _bestTimeMeta = const VerificationMeta(
    'bestTime',
  );
  @override
  late final GeneratedColumn<int> bestTime = GeneratedColumn<int>(
    'best_time',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [imageId, mode, solvedAt, bestTime];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<ProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('image_id')) {
      context.handle(
        _imageIdMeta,
        imageId.isAcceptableOrUnknown(data['image_id']!, _imageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_imageIdMeta);
    }
    if (data.containsKey('mode')) {
      context.handle(
        _modeMeta,
        mode.isAcceptableOrUnknown(data['mode']!, _modeMeta),
      );
    } else if (isInserting) {
      context.missing(_modeMeta);
    }
    if (data.containsKey('solved_at')) {
      context.handle(
        _solvedAtMeta,
        solvedAt.isAcceptableOrUnknown(data['solved_at']!, _solvedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_solvedAtMeta);
    }
    if (data.containsKey('best_time')) {
      context.handle(
        _bestTimeMeta,
        bestTime.isAcceptableOrUnknown(data['best_time']!, _bestTimeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {imageId, mode};
  @override
  ProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ProgressData(
      imageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_id'],
      )!,
      mode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mode'],
      )!,
      solvedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}solved_at'],
      )!,
      bestTime: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_time'],
      ),
    );
  }

  @override
  $ProgressTable createAlias(String alias) {
    return $ProgressTable(attachedDatabase, alias);
  }
}

class ProgressData extends DataClass implements Insertable<ProgressData> {
  final String imageId;
  final String mode;

  /// Stored by drift as epoch seconds (SA-DB-1 note in
  /// contract §3): sub-second precision is dropped and the
  /// value read back may be local time, so callers compare
  /// moments, not wall-clock fields.
  final DateTime solvedAt;

  /// Best solve time in whole seconds; null when the solve
  /// was not timed (SA-DB-1).
  final int? bestTime;
  const ProgressData({
    required this.imageId,
    required this.mode,
    required this.solvedAt,
    this.bestTime,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['image_id'] = Variable<String>(imageId);
    map['mode'] = Variable<String>(mode);
    map['solved_at'] = Variable<DateTime>(solvedAt);
    if (!nullToAbsent || bestTime != null) {
      map['best_time'] = Variable<int>(bestTime);
    }
    return map;
  }

  ProgressCompanion toCompanion(bool nullToAbsent) {
    return ProgressCompanion(
      imageId: Value(imageId),
      mode: Value(mode),
      solvedAt: Value(solvedAt),
      bestTime: bestTime == null && nullToAbsent
          ? const Value.absent()
          : Value(bestTime),
    );
  }

  factory ProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ProgressData(
      imageId: serializer.fromJson<String>(json['imageId']),
      mode: serializer.fromJson<String>(json['mode']),
      solvedAt: serializer.fromJson<DateTime>(json['solvedAt']),
      bestTime: serializer.fromJson<int?>(json['bestTime']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'imageId': serializer.toJson<String>(imageId),
      'mode': serializer.toJson<String>(mode),
      'solvedAt': serializer.toJson<DateTime>(solvedAt),
      'bestTime': serializer.toJson<int?>(bestTime),
    };
  }

  ProgressData copyWith({
    String? imageId,
    String? mode,
    DateTime? solvedAt,
    Value<int?> bestTime = const Value.absent(),
  }) => ProgressData(
    imageId: imageId ?? this.imageId,
    mode: mode ?? this.mode,
    solvedAt: solvedAt ?? this.solvedAt,
    bestTime: bestTime.present ? bestTime.value : this.bestTime,
  );
  ProgressData copyWithCompanion(ProgressCompanion data) {
    return ProgressData(
      imageId: data.imageId.present ? data.imageId.value : this.imageId,
      mode: data.mode.present ? data.mode.value : this.mode,
      solvedAt: data.solvedAt.present ? data.solvedAt.value : this.solvedAt,
      bestTime: data.bestTime.present ? data.bestTime.value : this.bestTime,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ProgressData(')
          ..write('imageId: $imageId, ')
          ..write('mode: $mode, ')
          ..write('solvedAt: $solvedAt, ')
          ..write('bestTime: $bestTime')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(imageId, mode, solvedAt, bestTime);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ProgressData &&
          other.imageId == this.imageId &&
          other.mode == this.mode &&
          other.solvedAt == this.solvedAt &&
          other.bestTime == this.bestTime);
}

class ProgressCompanion extends UpdateCompanion<ProgressData> {
  final Value<String> imageId;
  final Value<String> mode;
  final Value<DateTime> solvedAt;
  final Value<int?> bestTime;
  final Value<int> rowid;
  const ProgressCompanion({
    this.imageId = const Value.absent(),
    this.mode = const Value.absent(),
    this.solvedAt = const Value.absent(),
    this.bestTime = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ProgressCompanion.insert({
    required String imageId,
    required String mode,
    required DateTime solvedAt,
    this.bestTime = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : imageId = Value(imageId),
       mode = Value(mode),
       solvedAt = Value(solvedAt);
  static Insertable<ProgressData> custom({
    Expression<String>? imageId,
    Expression<String>? mode,
    Expression<DateTime>? solvedAt,
    Expression<int>? bestTime,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (imageId != null) 'image_id': imageId,
      if (mode != null) 'mode': mode,
      if (solvedAt != null) 'solved_at': solvedAt,
      if (bestTime != null) 'best_time': bestTime,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ProgressCompanion copyWith({
    Value<String>? imageId,
    Value<String>? mode,
    Value<DateTime>? solvedAt,
    Value<int?>? bestTime,
    Value<int>? rowid,
  }) {
    return ProgressCompanion(
      imageId: imageId ?? this.imageId,
      mode: mode ?? this.mode,
      solvedAt: solvedAt ?? this.solvedAt,
      bestTime: bestTime ?? this.bestTime,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (imageId.present) {
      map['image_id'] = Variable<String>(imageId.value);
    }
    if (mode.present) {
      map['mode'] = Variable<String>(mode.value);
    }
    if (solvedAt.present) {
      map['solved_at'] = Variable<DateTime>(solvedAt.value);
    }
    if (bestTime.present) {
      map['best_time'] = Variable<int>(bestTime.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ProgressCompanion(')
          ..write('imageId: $imageId, ')
          ..write('mode: $mode, ')
          ..write('solvedAt: $solvedAt, ')
          ..write('bestTime: $bestTime, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SettingsTable extends Settings with TableInfo<$SettingsTable, Setting> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<Setting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  Setting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Setting(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
    );
  }

  @override
  $SettingsTable createAlias(String alias) {
    return $SettingsTable(attachedDatabase, alias);
  }
}

class Setting extends DataClass implements Insertable<Setting> {
  final String key;
  final String value;
  const Setting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  SettingsCompanion toCompanion(bool nullToAbsent) {
    return SettingsCompanion(key: Value(key), value: Value(value));
  }

  factory Setting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Setting(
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

  Setting copyWith({String? key, String? value}) =>
      Setting(key: key ?? this.key, value: value ?? this.value);
  Setting copyWithCompanion(SettingsCompanion data) {
    return Setting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Setting(')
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
      (other is Setting && other.key == this.key && other.value == this.value);
}

class SettingsCompanion extends UpdateCompanion<Setting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const SettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<Setting> custom({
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

  SettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return SettingsCompanion(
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
    return (StringBuffer('SettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $InProgressTable extends InProgress
    with TableInfo<$InProgressTable, InProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _imageIdMeta = const VerificationMeta(
    'imageId',
  );
  @override
  late final GeneratedColumn<String> imageId = GeneratedColumn<String>(
    'image_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _gridSizeMeta = const VerificationMeta(
    'gridSize',
  );
  @override
  late final GeneratedColumn<int> gridSize = GeneratedColumn<int>(
    'grid_size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placedMeta = const VerificationMeta('placed');
  @override
  late final GeneratedColumn<String> placed = GeneratedColumn<String>(
    'placed',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trayOrderMeta = const VerificationMeta(
    'trayOrder',
  );
  @override
  late final GeneratedColumn<String> trayOrder = GeneratedColumn<String>(
    'tray_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    imageId,
    gridSize,
    placed,
    trayOrder,
    elapsedMs,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'in_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<InProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('image_id')) {
      context.handle(
        _imageIdMeta,
        imageId.isAcceptableOrUnknown(data['image_id']!, _imageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_imageIdMeta);
    }
    if (data.containsKey('grid_size')) {
      context.handle(
        _gridSizeMeta,
        gridSize.isAcceptableOrUnknown(data['grid_size']!, _gridSizeMeta),
      );
    } else if (isInserting) {
      context.missing(_gridSizeMeta);
    }
    if (data.containsKey('placed')) {
      context.handle(
        _placedMeta,
        placed.isAcceptableOrUnknown(data['placed']!, _placedMeta),
      );
    } else if (isInserting) {
      context.missing(_placedMeta);
    }
    if (data.containsKey('tray_order')) {
      context.handle(
        _trayOrderMeta,
        trayOrder.isAcceptableOrUnknown(data['tray_order']!, _trayOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_trayOrderMeta);
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_elapsedMsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {imageId, gridSize};
  @override
  InProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InProgressData(
      imageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_id'],
      )!,
      gridSize: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}grid_size'],
      )!,
      placed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}placed'],
      )!,
      trayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tray_order'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $InProgressTable createAlias(String alias) {
    return $InProgressTable(attachedDatabase, alias);
  }
}

class InProgressData extends DataClass implements Insertable<InProgressData> {
  final String imageId;
  final int gridSize;
  final String placed;
  final String trayOrder;
  final int elapsedMs;
  final DateTime updatedAt;
  const InProgressData({
    required this.imageId,
    required this.gridSize,
    required this.placed,
    required this.trayOrder,
    required this.elapsedMs,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['image_id'] = Variable<String>(imageId);
    map['grid_size'] = Variable<int>(gridSize);
    map['placed'] = Variable<String>(placed);
    map['tray_order'] = Variable<String>(trayOrder);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  InProgressCompanion toCompanion(bool nullToAbsent) {
    return InProgressCompanion(
      imageId: Value(imageId),
      gridSize: Value(gridSize),
      placed: Value(placed),
      trayOrder: Value(trayOrder),
      elapsedMs: Value(elapsedMs),
      updatedAt: Value(updatedAt),
    );
  }

  factory InProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InProgressData(
      imageId: serializer.fromJson<String>(json['imageId']),
      gridSize: serializer.fromJson<int>(json['gridSize']),
      placed: serializer.fromJson<String>(json['placed']),
      trayOrder: serializer.fromJson<String>(json['trayOrder']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'imageId': serializer.toJson<String>(imageId),
      'gridSize': serializer.toJson<int>(gridSize),
      'placed': serializer.toJson<String>(placed),
      'trayOrder': serializer.toJson<String>(trayOrder),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  InProgressData copyWith({
    String? imageId,
    int? gridSize,
    String? placed,
    String? trayOrder,
    int? elapsedMs,
    DateTime? updatedAt,
  }) => InProgressData(
    imageId: imageId ?? this.imageId,
    gridSize: gridSize ?? this.gridSize,
    placed: placed ?? this.placed,
    trayOrder: trayOrder ?? this.trayOrder,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  InProgressData copyWithCompanion(InProgressCompanion data) {
    return InProgressData(
      imageId: data.imageId.present ? data.imageId.value : this.imageId,
      gridSize: data.gridSize.present ? data.gridSize.value : this.gridSize,
      placed: data.placed.present ? data.placed.value : this.placed,
      trayOrder: data.trayOrder.present ? data.trayOrder.value : this.trayOrder,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InProgressData(')
          ..write('imageId: $imageId, ')
          ..write('gridSize: $gridSize, ')
          ..write('placed: $placed, ')
          ..write('trayOrder: $trayOrder, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(imageId, gridSize, placed, trayOrder, elapsedMs, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InProgressData &&
          other.imageId == this.imageId &&
          other.gridSize == this.gridSize &&
          other.placed == this.placed &&
          other.trayOrder == this.trayOrder &&
          other.elapsedMs == this.elapsedMs &&
          other.updatedAt == this.updatedAt);
}

class InProgressCompanion extends UpdateCompanion<InProgressData> {
  final Value<String> imageId;
  final Value<int> gridSize;
  final Value<String> placed;
  final Value<String> trayOrder;
  final Value<int> elapsedMs;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const InProgressCompanion({
    this.imageId = const Value.absent(),
    this.gridSize = const Value.absent(),
    this.placed = const Value.absent(),
    this.trayOrder = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InProgressCompanion.insert({
    required String imageId,
    required int gridSize,
    required String placed,
    required String trayOrder,
    required int elapsedMs,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : imageId = Value(imageId),
       gridSize = Value(gridSize),
       placed = Value(placed),
       trayOrder = Value(trayOrder),
       elapsedMs = Value(elapsedMs),
       updatedAt = Value(updatedAt);
  static Insertable<InProgressData> custom({
    Expression<String>? imageId,
    Expression<int>? gridSize,
    Expression<String>? placed,
    Expression<String>? trayOrder,
    Expression<int>? elapsedMs,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (imageId != null) 'image_id': imageId,
      if (gridSize != null) 'grid_size': gridSize,
      if (placed != null) 'placed': placed,
      if (trayOrder != null) 'tray_order': trayOrder,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InProgressCompanion copyWith({
    Value<String>? imageId,
    Value<int>? gridSize,
    Value<String>? placed,
    Value<String>? trayOrder,
    Value<int>? elapsedMs,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return InProgressCompanion(
      imageId: imageId ?? this.imageId,
      gridSize: gridSize ?? this.gridSize,
      placed: placed ?? this.placed,
      trayOrder: trayOrder ?? this.trayOrder,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (imageId.present) {
      map['image_id'] = Variable<String>(imageId.value);
    }
    if (gridSize.present) {
      map['grid_size'] = Variable<int>(gridSize.value);
    }
    if (placed.present) {
      map['placed'] = Variable<String>(placed.value);
    }
    if (trayOrder.present) {
      map['tray_order'] = Variable<String>(trayOrder.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InProgressCompanion(')
          ..write('imageId: $imageId, ')
          ..write('gridSize: $gridSize, ')
          ..write('placed: $placed, ')
          ..write('trayOrder: $trayOrder, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WordsInProgressTable extends WordsInProgress
    with TableInfo<$WordsInProgressTable, WordsInProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WordsInProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _imageIdMeta = const VerificationMeta(
    'imageId',
  );
  @override
  late final GeneratedColumn<String> imageId = GeneratedColumn<String>(
    'image_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sentenceHashMeta = const VerificationMeta(
    'sentenceHash',
  );
  @override
  late final GeneratedColumn<String> sentenceHash = GeneratedColumn<String>(
    'sentence_hash',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _trayOrderMeta = const VerificationMeta(
    'trayOrder',
  );
  @override
  late final GeneratedColumn<String> trayOrder = GeneratedColumn<String>(
    'tray_order',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _placedMeta = const VerificationMeta('placed');
  @override
  late final GeneratedColumn<String> placed = GeneratedColumn<String>(
    'placed',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _hintsUsedMeta = const VerificationMeta(
    'hintsUsed',
  );
  @override
  late final GeneratedColumn<int> hintsUsed = GeneratedColumn<int>(
    'hints_used',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _elapsedMsMeta = const VerificationMeta(
    'elapsedMs',
  );
  @override
  late final GeneratedColumn<int> elapsedMs = GeneratedColumn<int>(
    'elapsed_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    imageId,
    sentenceHash,
    trayOrder,
    placed,
    hintsUsed,
    elapsedMs,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'words_in_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<WordsInProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('image_id')) {
      context.handle(
        _imageIdMeta,
        imageId.isAcceptableOrUnknown(data['image_id']!, _imageIdMeta),
      );
    } else if (isInserting) {
      context.missing(_imageIdMeta);
    }
    if (data.containsKey('sentence_hash')) {
      context.handle(
        _sentenceHashMeta,
        sentenceHash.isAcceptableOrUnknown(
          data['sentence_hash']!,
          _sentenceHashMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_sentenceHashMeta);
    }
    if (data.containsKey('tray_order')) {
      context.handle(
        _trayOrderMeta,
        trayOrder.isAcceptableOrUnknown(data['tray_order']!, _trayOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_trayOrderMeta);
    }
    if (data.containsKey('placed')) {
      context.handle(
        _placedMeta,
        placed.isAcceptableOrUnknown(data['placed']!, _placedMeta),
      );
    } else if (isInserting) {
      context.missing(_placedMeta);
    }
    if (data.containsKey('hints_used')) {
      context.handle(
        _hintsUsedMeta,
        hintsUsed.isAcceptableOrUnknown(data['hints_used']!, _hintsUsedMeta),
      );
    } else if (isInserting) {
      context.missing(_hintsUsedMeta);
    }
    if (data.containsKey('elapsed_ms')) {
      context.handle(
        _elapsedMsMeta,
        elapsedMs.isAcceptableOrUnknown(data['elapsed_ms']!, _elapsedMsMeta),
      );
    } else if (isInserting) {
      context.missing(_elapsedMsMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_updatedAtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {imageId};
  @override
  WordsInProgressData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WordsInProgressData(
      imageId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_id'],
      )!,
      sentenceHash: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sentence_hash'],
      )!,
      trayOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tray_order'],
      )!,
      placed: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}placed'],
      )!,
      hintsUsed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}hints_used'],
      )!,
      elapsedMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}elapsed_ms'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $WordsInProgressTable createAlias(String alias) {
    return $WordsInProgressTable(attachedDatabase, alias);
  }
}

class WordsInProgressData extends DataClass
    implements Insertable<WordsInProgressData> {
  final String imageId;

  /// Which sentence it is a game of, as a short number: a
  /// sentence that has changed since is a new game.
  final String sentenceHash;

  /// JSON: the words in the order of the tray, placed
  /// ones too, each as its place in the sentence.
  final String trayOrder;

  /// JSON: place by place the word that lies there, or -1.
  final String placed;
  final int hintsUsed;
  final int elapsedMs;
  final DateTime updatedAt;
  const WordsInProgressData({
    required this.imageId,
    required this.sentenceHash,
    required this.trayOrder,
    required this.placed,
    required this.hintsUsed,
    required this.elapsedMs,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['image_id'] = Variable<String>(imageId);
    map['sentence_hash'] = Variable<String>(sentenceHash);
    map['tray_order'] = Variable<String>(trayOrder);
    map['placed'] = Variable<String>(placed);
    map['hints_used'] = Variable<int>(hintsUsed);
    map['elapsed_ms'] = Variable<int>(elapsedMs);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  WordsInProgressCompanion toCompanion(bool nullToAbsent) {
    return WordsInProgressCompanion(
      imageId: Value(imageId),
      sentenceHash: Value(sentenceHash),
      trayOrder: Value(trayOrder),
      placed: Value(placed),
      hintsUsed: Value(hintsUsed),
      elapsedMs: Value(elapsedMs),
      updatedAt: Value(updatedAt),
    );
  }

  factory WordsInProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WordsInProgressData(
      imageId: serializer.fromJson<String>(json['imageId']),
      sentenceHash: serializer.fromJson<String>(json['sentenceHash']),
      trayOrder: serializer.fromJson<String>(json['trayOrder']),
      placed: serializer.fromJson<String>(json['placed']),
      hintsUsed: serializer.fromJson<int>(json['hintsUsed']),
      elapsedMs: serializer.fromJson<int>(json['elapsedMs']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'imageId': serializer.toJson<String>(imageId),
      'sentenceHash': serializer.toJson<String>(sentenceHash),
      'trayOrder': serializer.toJson<String>(trayOrder),
      'placed': serializer.toJson<String>(placed),
      'hintsUsed': serializer.toJson<int>(hintsUsed),
      'elapsedMs': serializer.toJson<int>(elapsedMs),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  WordsInProgressData copyWith({
    String? imageId,
    String? sentenceHash,
    String? trayOrder,
    String? placed,
    int? hintsUsed,
    int? elapsedMs,
    DateTime? updatedAt,
  }) => WordsInProgressData(
    imageId: imageId ?? this.imageId,
    sentenceHash: sentenceHash ?? this.sentenceHash,
    trayOrder: trayOrder ?? this.trayOrder,
    placed: placed ?? this.placed,
    hintsUsed: hintsUsed ?? this.hintsUsed,
    elapsedMs: elapsedMs ?? this.elapsedMs,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  WordsInProgressData copyWithCompanion(WordsInProgressCompanion data) {
    return WordsInProgressData(
      imageId: data.imageId.present ? data.imageId.value : this.imageId,
      sentenceHash: data.sentenceHash.present
          ? data.sentenceHash.value
          : this.sentenceHash,
      trayOrder: data.trayOrder.present ? data.trayOrder.value : this.trayOrder,
      placed: data.placed.present ? data.placed.value : this.placed,
      hintsUsed: data.hintsUsed.present ? data.hintsUsed.value : this.hintsUsed,
      elapsedMs: data.elapsedMs.present ? data.elapsedMs.value : this.elapsedMs,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WordsInProgressData(')
          ..write('imageId: $imageId, ')
          ..write('sentenceHash: $sentenceHash, ')
          ..write('trayOrder: $trayOrder, ')
          ..write('placed: $placed, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    imageId,
    sentenceHash,
    trayOrder,
    placed,
    hintsUsed,
    elapsedMs,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WordsInProgressData &&
          other.imageId == this.imageId &&
          other.sentenceHash == this.sentenceHash &&
          other.trayOrder == this.trayOrder &&
          other.placed == this.placed &&
          other.hintsUsed == this.hintsUsed &&
          other.elapsedMs == this.elapsedMs &&
          other.updatedAt == this.updatedAt);
}

class WordsInProgressCompanion extends UpdateCompanion<WordsInProgressData> {
  final Value<String> imageId;
  final Value<String> sentenceHash;
  final Value<String> trayOrder;
  final Value<String> placed;
  final Value<int> hintsUsed;
  final Value<int> elapsedMs;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const WordsInProgressCompanion({
    this.imageId = const Value.absent(),
    this.sentenceHash = const Value.absent(),
    this.trayOrder = const Value.absent(),
    this.placed = const Value.absent(),
    this.hintsUsed = const Value.absent(),
    this.elapsedMs = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WordsInProgressCompanion.insert({
    required String imageId,
    required String sentenceHash,
    required String trayOrder,
    required String placed,
    required int hintsUsed,
    required int elapsedMs,
    required DateTime updatedAt,
    this.rowid = const Value.absent(),
  }) : imageId = Value(imageId),
       sentenceHash = Value(sentenceHash),
       trayOrder = Value(trayOrder),
       placed = Value(placed),
       hintsUsed = Value(hintsUsed),
       elapsedMs = Value(elapsedMs),
       updatedAt = Value(updatedAt);
  static Insertable<WordsInProgressData> custom({
    Expression<String>? imageId,
    Expression<String>? sentenceHash,
    Expression<String>? trayOrder,
    Expression<String>? placed,
    Expression<int>? hintsUsed,
    Expression<int>? elapsedMs,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (imageId != null) 'image_id': imageId,
      if (sentenceHash != null) 'sentence_hash': sentenceHash,
      if (trayOrder != null) 'tray_order': trayOrder,
      if (placed != null) 'placed': placed,
      if (hintsUsed != null) 'hints_used': hintsUsed,
      if (elapsedMs != null) 'elapsed_ms': elapsedMs,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WordsInProgressCompanion copyWith({
    Value<String>? imageId,
    Value<String>? sentenceHash,
    Value<String>? trayOrder,
    Value<String>? placed,
    Value<int>? hintsUsed,
    Value<int>? elapsedMs,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return WordsInProgressCompanion(
      imageId: imageId ?? this.imageId,
      sentenceHash: sentenceHash ?? this.sentenceHash,
      trayOrder: trayOrder ?? this.trayOrder,
      placed: placed ?? this.placed,
      hintsUsed: hintsUsed ?? this.hintsUsed,
      elapsedMs: elapsedMs ?? this.elapsedMs,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (imageId.present) {
      map['image_id'] = Variable<String>(imageId.value);
    }
    if (sentenceHash.present) {
      map['sentence_hash'] = Variable<String>(sentenceHash.value);
    }
    if (trayOrder.present) {
      map['tray_order'] = Variable<String>(trayOrder.value);
    }
    if (placed.present) {
      map['placed'] = Variable<String>(placed.value);
    }
    if (hintsUsed.present) {
      map['hints_used'] = Variable<int>(hintsUsed.value);
    }
    if (elapsedMs.present) {
      map['elapsed_ms'] = Variable<int>(elapsedMs.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WordsInProgressCompanion(')
          ..write('imageId: $imageId, ')
          ..write('sentenceHash: $sentenceHash, ')
          ..write('trayOrder: $trayOrder, ')
          ..write('placed: $placed, ')
          ..write('hintsUsed: $hintsUsed, ')
          ..write('elapsedMs: $elapsedMs, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ProgressTable progress = $ProgressTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final $InProgressTable inProgress = $InProgressTable(this);
  late final $WordsInProgressTable wordsInProgress = $WordsInProgressTable(
    this,
  );
  late final ProgressDao progressDao = ProgressDao(this as AppDatabase);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    progress,
    settings,
    inProgress,
    wordsInProgress,
  ];
}

typedef $$ProgressTableCreateCompanionBuilder =
    ProgressCompanion Function({
      required String imageId,
      required String mode,
      required DateTime solvedAt,
      Value<int?> bestTime,
      Value<int> rowid,
    });
typedef $$ProgressTableUpdateCompanionBuilder =
    ProgressCompanion Function({
      Value<String> imageId,
      Value<String> mode,
      Value<DateTime> solvedAt,
      Value<int?> bestTime,
      Value<int> rowid,
    });

class $$ProgressTableFilterComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get solvedAt => $composableBuilder(
    column: $table.solvedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestTime => $composableBuilder(
    column: $table.bestTime,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mode => $composableBuilder(
    column: $table.mode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get solvedAt => $composableBuilder(
    column: $table.solvedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestTime => $composableBuilder(
    column: $table.bestTime,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $ProgressTable> {
  $$ProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get imageId =>
      $composableBuilder(column: $table.imageId, builder: (column) => column);

  GeneratedColumn<String> get mode =>
      $composableBuilder(column: $table.mode, builder: (column) => column);

  GeneratedColumn<DateTime> get solvedAt =>
      $composableBuilder(column: $table.solvedAt, builder: (column) => column);

  GeneratedColumn<int> get bestTime =>
      $composableBuilder(column: $table.bestTime, builder: (column) => column);
}

class $$ProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ProgressTable,
          ProgressData,
          $$ProgressTableFilterComposer,
          $$ProgressTableOrderingComposer,
          $$ProgressTableAnnotationComposer,
          $$ProgressTableCreateCompanionBuilder,
          $$ProgressTableUpdateCompanionBuilder,
          (
            ProgressData,
            BaseReferences<_$AppDatabase, $ProgressTable, ProgressData>,
          ),
          ProgressData,
          PrefetchHooks Function()
        > {
  $$ProgressTableTableManager(_$AppDatabase db, $ProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> imageId = const Value.absent(),
                Value<String> mode = const Value.absent(),
                Value<DateTime> solvedAt = const Value.absent(),
                Value<int?> bestTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressCompanion(
                imageId: imageId,
                mode: mode,
                solvedAt: solvedAt,
                bestTime: bestTime,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String imageId,
                required String mode,
                required DateTime solvedAt,
                Value<int?> bestTime = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ProgressCompanion.insert(
                imageId: imageId,
                mode: mode,
                solvedAt: solvedAt,
                bestTime: bestTime,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ProgressTable, ProgressData>(table),
                  BaseReferences<_$AppDatabase, $ProgressTable, ProgressData>(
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

typedef $$ProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ProgressTable,
      ProgressData,
      $$ProgressTableFilterComposer,
      $$ProgressTableOrderingComposer,
      $$ProgressTableAnnotationComposer,
      $$ProgressTableCreateCompanionBuilder,
      $$ProgressTableUpdateCompanionBuilder,
      (
        ProgressData,
        BaseReferences<_$AppDatabase, $ProgressTable, ProgressData>,
      ),
      ProgressData,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder =
    SettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$SettingsTableUpdateCompanionBuilder =
    SettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
    });

class $$SettingsTableFilterComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SettingsTable> {
  $$SettingsTableAnnotationComposer({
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

class $$SettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AppDatabase db, $SettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => SettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AppDatabase, $SettingsTable, Setting>(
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

typedef $$SettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AppDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;
typedef $$InProgressTableCreateCompanionBuilder =
    InProgressCompanion Function({
      required String imageId,
      required int gridSize,
      required String placed,
      required String trayOrder,
      required int elapsedMs,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$InProgressTableUpdateCompanionBuilder =
    InProgressCompanion Function({
      Value<String> imageId,
      Value<int> gridSize,
      Value<String> placed,
      Value<String> trayOrder,
      Value<int> elapsedMs,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$InProgressTableFilterComposer
    extends Composer<_$AppDatabase, $InProgressTable> {
  $$InProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get gridSize => $composableBuilder(
    column: $table.gridSize,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placed => $composableBuilder(
    column: $table.placed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trayOrder => $composableBuilder(
    column: $table.trayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $InProgressTable> {
  $$InProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get gridSize => $composableBuilder(
    column: $table.gridSize,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placed => $composableBuilder(
    column: $table.placed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trayOrder => $composableBuilder(
    column: $table.trayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $InProgressTable> {
  $$InProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get imageId =>
      $composableBuilder(column: $table.imageId, builder: (column) => column);

  GeneratedColumn<int> get gridSize =>
      $composableBuilder(column: $table.gridSize, builder: (column) => column);

  GeneratedColumn<String> get placed =>
      $composableBuilder(column: $table.placed, builder: (column) => column);

  GeneratedColumn<String> get trayOrder =>
      $composableBuilder(column: $table.trayOrder, builder: (column) => column);

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$InProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InProgressTable,
          InProgressData,
          $$InProgressTableFilterComposer,
          $$InProgressTableOrderingComposer,
          $$InProgressTableAnnotationComposer,
          $$InProgressTableCreateCompanionBuilder,
          $$InProgressTableUpdateCompanionBuilder,
          (
            InProgressData,
            BaseReferences<_$AppDatabase, $InProgressTable, InProgressData>,
          ),
          InProgressData,
          PrefetchHooks Function()
        > {
  $$InProgressTableTableManager(_$AppDatabase db, $InProgressTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> imageId = const Value.absent(),
                Value<int> gridSize = const Value.absent(),
                Value<String> placed = const Value.absent(),
                Value<String> trayOrder = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InProgressCompanion(
                imageId: imageId,
                gridSize: gridSize,
                placed: placed,
                trayOrder: trayOrder,
                elapsedMs: elapsedMs,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String imageId,
                required int gridSize,
                required String placed,
                required String trayOrder,
                required int elapsedMs,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => InProgressCompanion.insert(
                imageId: imageId,
                gridSize: gridSize,
                placed: placed,
                trayOrder: trayOrder,
                elapsedMs: elapsedMs,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InProgressTable, InProgressData>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InProgressTable,
                    InProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InProgressTable,
      InProgressData,
      $$InProgressTableFilterComposer,
      $$InProgressTableOrderingComposer,
      $$InProgressTableAnnotationComposer,
      $$InProgressTableCreateCompanionBuilder,
      $$InProgressTableUpdateCompanionBuilder,
      (
        InProgressData,
        BaseReferences<_$AppDatabase, $InProgressTable, InProgressData>,
      ),
      InProgressData,
      PrefetchHooks Function()
    >;
typedef $$WordsInProgressTableCreateCompanionBuilder =
    WordsInProgressCompanion Function({
      required String imageId,
      required String sentenceHash,
      required String trayOrder,
      required String placed,
      required int hintsUsed,
      required int elapsedMs,
      required DateTime updatedAt,
      Value<int> rowid,
    });
typedef $$WordsInProgressTableUpdateCompanionBuilder =
    WordsInProgressCompanion Function({
      Value<String> imageId,
      Value<String> sentenceHash,
      Value<String> trayOrder,
      Value<String> placed,
      Value<int> hintsUsed,
      Value<int> elapsedMs,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$WordsInProgressTableFilterComposer
    extends Composer<_$AppDatabase, $WordsInProgressTable> {
  $$WordsInProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sentenceHash => $composableBuilder(
    column: $table.sentenceHash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trayOrder => $composableBuilder(
    column: $table.trayOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get placed => $composableBuilder(
    column: $table.placed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WordsInProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $WordsInProgressTable> {
  $$WordsInProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get imageId => $composableBuilder(
    column: $table.imageId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sentenceHash => $composableBuilder(
    column: $table.sentenceHash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trayOrder => $composableBuilder(
    column: $table.trayOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get placed => $composableBuilder(
    column: $table.placed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get hintsUsed => $composableBuilder(
    column: $table.hintsUsed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get elapsedMs => $composableBuilder(
    column: $table.elapsedMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WordsInProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $WordsInProgressTable> {
  $$WordsInProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get imageId =>
      $composableBuilder(column: $table.imageId, builder: (column) => column);

  GeneratedColumn<String> get sentenceHash => $composableBuilder(
    column: $table.sentenceHash,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trayOrder =>
      $composableBuilder(column: $table.trayOrder, builder: (column) => column);

  GeneratedColumn<String> get placed =>
      $composableBuilder(column: $table.placed, builder: (column) => column);

  GeneratedColumn<int> get hintsUsed =>
      $composableBuilder(column: $table.hintsUsed, builder: (column) => column);

  GeneratedColumn<int> get elapsedMs =>
      $composableBuilder(column: $table.elapsedMs, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$WordsInProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WordsInProgressTable,
          WordsInProgressData,
          $$WordsInProgressTableFilterComposer,
          $$WordsInProgressTableOrderingComposer,
          $$WordsInProgressTableAnnotationComposer,
          $$WordsInProgressTableCreateCompanionBuilder,
          $$WordsInProgressTableUpdateCompanionBuilder,
          (
            WordsInProgressData,
            BaseReferences<
              _$AppDatabase,
              $WordsInProgressTable,
              WordsInProgressData
            >,
          ),
          WordsInProgressData,
          PrefetchHooks Function()
        > {
  $$WordsInProgressTableTableManager(
    _$AppDatabase db,
    $WordsInProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WordsInProgressTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WordsInProgressTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WordsInProgressTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> imageId = const Value.absent(),
                Value<String> sentenceHash = const Value.absent(),
                Value<String> trayOrder = const Value.absent(),
                Value<String> placed = const Value.absent(),
                Value<int> hintsUsed = const Value.absent(),
                Value<int> elapsedMs = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WordsInProgressCompanion(
                imageId: imageId,
                sentenceHash: sentenceHash,
                trayOrder: trayOrder,
                placed: placed,
                hintsUsed: hintsUsed,
                elapsedMs: elapsedMs,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String imageId,
                required String sentenceHash,
                required String trayOrder,
                required String placed,
                required int hintsUsed,
                required int elapsedMs,
                required DateTime updatedAt,
                Value<int> rowid = const Value.absent(),
              }) => WordsInProgressCompanion.insert(
                imageId: imageId,
                sentenceHash: sentenceHash,
                trayOrder: trayOrder,
                placed: placed,
                hintsUsed: hintsUsed,
                elapsedMs: elapsedMs,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WordsInProgressTable, WordsInProgressData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $WordsInProgressTable,
                    WordsInProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WordsInProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WordsInProgressTable,
      WordsInProgressData,
      $$WordsInProgressTableFilterComposer,
      $$WordsInProgressTableOrderingComposer,
      $$WordsInProgressTableAnnotationComposer,
      $$WordsInProgressTableCreateCompanionBuilder,
      $$WordsInProgressTableUpdateCompanionBuilder,
      (
        WordsInProgressData,
        BaseReferences<
          _$AppDatabase,
          $WordsInProgressTable,
          WordsInProgressData
        >,
      ),
      WordsInProgressData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ProgressTableTableManager get progress =>
      $$ProgressTableTableManager(_db, _db.progress);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
  $$InProgressTableTableManager get inProgress =>
      $$InProgressTableTableManager(_db, _db.inProgress);
  $$WordsInProgressTableTableManager get wordsInProgress =>
      $$WordsInProgressTableTableManager(_db, _db.wordsInProgress);
}
