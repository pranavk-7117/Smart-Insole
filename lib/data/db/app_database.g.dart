// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $SessionsTable extends Sessions with TableInfo<$SessionsTable, Session> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SessionsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _startTimeMeta = const VerificationMeta(
    'startTime',
  );
  @override
  late final GeneratedColumn<DateTime> startTime = GeneratedColumn<DateTime>(
    'start_time',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endTimeMeta = const VerificationMeta(
    'endTime',
  );
  @override
  late final GeneratedColumn<DateTime> endTime = GeneratedColumn<DateTime>(
    'end_time',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _transportKindMeta = const VerificationMeta(
    'transportKind',
  );
  @override
  late final GeneratedColumn<String> transportKind = GeneratedColumn<String>(
    'transport_kind',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _deviceNameMeta = const VerificationMeta(
    'deviceName',
  );
  @override
  late final GeneratedColumn<String> deviceName = GeneratedColumn<String>(
    'device_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _isLeftFootMeta = const VerificationMeta(
    'isLeftFoot',
  );
  @override
  late final GeneratedColumn<bool> isLeftFoot = GeneratedColumn<bool>(
    'is_left_foot',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_left_foot" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _isReplayMeta = const VerificationMeta(
    'isReplay',
  );
  @override
  late final GeneratedColumn<bool> isReplay = GeneratedColumn<bool>(
    'is_replay',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_replay" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _totalStepsMeta = const VerificationMeta(
    'totalSteps',
  );
  @override
  late final GeneratedColumn<int> totalSteps = GeneratedColumn<int>(
    'total_steps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    startTime,
    endTime,
    transportKind,
    deviceName,
    isLeftFoot,
    isReplay,
    totalSteps,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<Session> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('start_time')) {
      context.handle(
        _startTimeMeta,
        startTime.isAcceptableOrUnknown(data['start_time']!, _startTimeMeta),
      );
    } else if (isInserting) {
      context.missing(_startTimeMeta);
    }
    if (data.containsKey('end_time')) {
      context.handle(
        _endTimeMeta,
        endTime.isAcceptableOrUnknown(data['end_time']!, _endTimeMeta),
      );
    }
    if (data.containsKey('transport_kind')) {
      context.handle(
        _transportKindMeta,
        transportKind.isAcceptableOrUnknown(
          data['transport_kind']!,
          _transportKindMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_transportKindMeta);
    }
    if (data.containsKey('device_name')) {
      context.handle(
        _deviceNameMeta,
        deviceName.isAcceptableOrUnknown(data['device_name']!, _deviceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_deviceNameMeta);
    }
    if (data.containsKey('is_left_foot')) {
      context.handle(
        _isLeftFootMeta,
        isLeftFoot.isAcceptableOrUnknown(
          data['is_left_foot']!,
          _isLeftFootMeta,
        ),
      );
    }
    if (data.containsKey('is_replay')) {
      context.handle(
        _isReplayMeta,
        isReplay.isAcceptableOrUnknown(data['is_replay']!, _isReplayMeta),
      );
    }
    if (data.containsKey('total_steps')) {
      context.handle(
        _totalStepsMeta,
        totalSteps.isAcceptableOrUnknown(data['total_steps']!, _totalStepsMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Session map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Session(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      startTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}start_time'],
      )!,
      endTime: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}end_time'],
      ),
      transportKind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}transport_kind'],
      )!,
      deviceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}device_name'],
      )!,
      isLeftFoot: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_left_foot'],
      )!,
      isReplay: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_replay'],
      )!,
      totalSteps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}total_steps'],
      )!,
    );
  }

  @override
  $SessionsTable createAlias(String alias) {
    return $SessionsTable(attachedDatabase, alias);
  }
}

class Session extends DataClass implements Insertable<Session> {
  final int id;
  final DateTime startTime;
  final DateTime? endTime;
  final String transportKind;
  final String deviceName;
  final bool isLeftFoot;
  final bool isReplay;
  final int totalSteps;
  const Session({
    required this.id,
    required this.startTime,
    this.endTime,
    required this.transportKind,
    required this.deviceName,
    required this.isLeftFoot,
    required this.isReplay,
    required this.totalSteps,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['start_time'] = Variable<DateTime>(startTime);
    if (!nullToAbsent || endTime != null) {
      map['end_time'] = Variable<DateTime>(endTime);
    }
    map['transport_kind'] = Variable<String>(transportKind);
    map['device_name'] = Variable<String>(deviceName);
    map['is_left_foot'] = Variable<bool>(isLeftFoot);
    map['is_replay'] = Variable<bool>(isReplay);
    map['total_steps'] = Variable<int>(totalSteps);
    return map;
  }

  SessionsCompanion toCompanion(bool nullToAbsent) {
    return SessionsCompanion(
      id: Value(id),
      startTime: Value(startTime),
      endTime: endTime == null && nullToAbsent
          ? const Value.absent()
          : Value(endTime),
      transportKind: Value(transportKind),
      deviceName: Value(deviceName),
      isLeftFoot: Value(isLeftFoot),
      isReplay: Value(isReplay),
      totalSteps: Value(totalSteps),
    );
  }

  factory Session.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Session(
      id: serializer.fromJson<int>(json['id']),
      startTime: serializer.fromJson<DateTime>(json['startTime']),
      endTime: serializer.fromJson<DateTime?>(json['endTime']),
      transportKind: serializer.fromJson<String>(json['transportKind']),
      deviceName: serializer.fromJson<String>(json['deviceName']),
      isLeftFoot: serializer.fromJson<bool>(json['isLeftFoot']),
      isReplay: serializer.fromJson<bool>(json['isReplay']),
      totalSteps: serializer.fromJson<int>(json['totalSteps']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'startTime': serializer.toJson<DateTime>(startTime),
      'endTime': serializer.toJson<DateTime?>(endTime),
      'transportKind': serializer.toJson<String>(transportKind),
      'deviceName': serializer.toJson<String>(deviceName),
      'isLeftFoot': serializer.toJson<bool>(isLeftFoot),
      'isReplay': serializer.toJson<bool>(isReplay),
      'totalSteps': serializer.toJson<int>(totalSteps),
    };
  }

  Session copyWith({
    int? id,
    DateTime? startTime,
    Value<DateTime?> endTime = const Value.absent(),
    String? transportKind,
    String? deviceName,
    bool? isLeftFoot,
    bool? isReplay,
    int? totalSteps,
  }) => Session(
    id: id ?? this.id,
    startTime: startTime ?? this.startTime,
    endTime: endTime.present ? endTime.value : this.endTime,
    transportKind: transportKind ?? this.transportKind,
    deviceName: deviceName ?? this.deviceName,
    isLeftFoot: isLeftFoot ?? this.isLeftFoot,
    isReplay: isReplay ?? this.isReplay,
    totalSteps: totalSteps ?? this.totalSteps,
  );
  Session copyWithCompanion(SessionsCompanion data) {
    return Session(
      id: data.id.present ? data.id.value : this.id,
      startTime: data.startTime.present ? data.startTime.value : this.startTime,
      endTime: data.endTime.present ? data.endTime.value : this.endTime,
      transportKind: data.transportKind.present
          ? data.transportKind.value
          : this.transportKind,
      deviceName: data.deviceName.present
          ? data.deviceName.value
          : this.deviceName,
      isLeftFoot: data.isLeftFoot.present
          ? data.isLeftFoot.value
          : this.isLeftFoot,
      isReplay: data.isReplay.present ? data.isReplay.value : this.isReplay,
      totalSteps: data.totalSteps.present
          ? data.totalSteps.value
          : this.totalSteps,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Session(')
          ..write('id: $id, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('transportKind: $transportKind, ')
          ..write('deviceName: $deviceName, ')
          ..write('isLeftFoot: $isLeftFoot, ')
          ..write('isReplay: $isReplay, ')
          ..write('totalSteps: $totalSteps')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    startTime,
    endTime,
    transportKind,
    deviceName,
    isLeftFoot,
    isReplay,
    totalSteps,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Session &&
          other.id == this.id &&
          other.startTime == this.startTime &&
          other.endTime == this.endTime &&
          other.transportKind == this.transportKind &&
          other.deviceName == this.deviceName &&
          other.isLeftFoot == this.isLeftFoot &&
          other.isReplay == this.isReplay &&
          other.totalSteps == this.totalSteps);
}

class SessionsCompanion extends UpdateCompanion<Session> {
  final Value<int> id;
  final Value<DateTime> startTime;
  final Value<DateTime?> endTime;
  final Value<String> transportKind;
  final Value<String> deviceName;
  final Value<bool> isLeftFoot;
  final Value<bool> isReplay;
  final Value<int> totalSteps;
  const SessionsCompanion({
    this.id = const Value.absent(),
    this.startTime = const Value.absent(),
    this.endTime = const Value.absent(),
    this.transportKind = const Value.absent(),
    this.deviceName = const Value.absent(),
    this.isLeftFoot = const Value.absent(),
    this.isReplay = const Value.absent(),
    this.totalSteps = const Value.absent(),
  });
  SessionsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime startTime,
    this.endTime = const Value.absent(),
    required String transportKind,
    required String deviceName,
    this.isLeftFoot = const Value.absent(),
    this.isReplay = const Value.absent(),
    this.totalSteps = const Value.absent(),
  }) : startTime = Value(startTime),
       transportKind = Value(transportKind),
       deviceName = Value(deviceName);
  static Insertable<Session> custom({
    Expression<int>? id,
    Expression<DateTime>? startTime,
    Expression<DateTime>? endTime,
    Expression<String>? transportKind,
    Expression<String>? deviceName,
    Expression<bool>? isLeftFoot,
    Expression<bool>? isReplay,
    Expression<int>? totalSteps,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (startTime != null) 'start_time': startTime,
      if (endTime != null) 'end_time': endTime,
      if (transportKind != null) 'transport_kind': transportKind,
      if (deviceName != null) 'device_name': deviceName,
      if (isLeftFoot != null) 'is_left_foot': isLeftFoot,
      if (isReplay != null) 'is_replay': isReplay,
      if (totalSteps != null) 'total_steps': totalSteps,
    });
  }

  SessionsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? startTime,
    Value<DateTime?>? endTime,
    Value<String>? transportKind,
    Value<String>? deviceName,
    Value<bool>? isLeftFoot,
    Value<bool>? isReplay,
    Value<int>? totalSteps,
  }) {
    return SessionsCompanion(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      transportKind: transportKind ?? this.transportKind,
      deviceName: deviceName ?? this.deviceName,
      isLeftFoot: isLeftFoot ?? this.isLeftFoot,
      isReplay: isReplay ?? this.isReplay,
      totalSteps: totalSteps ?? this.totalSteps,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (startTime.present) {
      map['start_time'] = Variable<DateTime>(startTime.value);
    }
    if (endTime.present) {
      map['end_time'] = Variable<DateTime>(endTime.value);
    }
    if (transportKind.present) {
      map['transport_kind'] = Variable<String>(transportKind.value);
    }
    if (deviceName.present) {
      map['device_name'] = Variable<String>(deviceName.value);
    }
    if (isLeftFoot.present) {
      map['is_left_foot'] = Variable<bool>(isLeftFoot.value);
    }
    if (isReplay.present) {
      map['is_replay'] = Variable<bool>(isReplay.value);
    }
    if (totalSteps.present) {
      map['total_steps'] = Variable<int>(totalSteps.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SessionsCompanion(')
          ..write('id: $id, ')
          ..write('startTime: $startTime, ')
          ..write('endTime: $endTime, ')
          ..write('transportKind: $transportKind, ')
          ..write('deviceName: $deviceName, ')
          ..write('isLeftFoot: $isLeftFoot, ')
          ..write('isReplay: $isReplay, ')
          ..write('totalSteps: $totalSteps')
          ..write(')'))
        .toString();
  }
}

class $TelemetrySamplesTable extends TelemetrySamples
    with TableInfo<$TelemetrySamplesTable, TelemetrySample> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TelemetrySamplesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sMeanJsonMeta = const VerificationMeta(
    'sMeanJson',
  );
  @override
  late final GeneratedColumn<String> sMeanJson = GeneratedColumn<String>(
    's_mean_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sMaxJsonMeta = const VerificationMeta(
    'sMaxJson',
  );
  @override
  late final GeneratedColumn<String> sMaxJson = GeneratedColumn<String>(
    's_max_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _uJsonMeta = const VerificationMeta('uJson');
  @override
  late final GeneratedColumn<String> uJson = GeneratedColumn<String>(
    'u_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _rhoJsonMeta = const VerificationMeta(
    'rhoJson',
  );
  @override
  late final GeneratedColumn<String> rhoJson = GeneratedColumn<String>(
    'rho_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _armJsonMeta = const VerificationMeta(
    'armJson',
  );
  @override
  late final GeneratedColumn<String> armJson = GeneratedColumn<String>(
    'arm_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pei60JsonMeta = const VerificationMeta(
    'pei60Json',
  );
  @override
  late final GeneratedColumn<String> pei60Json = GeneratedColumn<String>(
    'pei60_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sbJsonMeta = const VerificationMeta('sbJson');
  @override
  late final GeneratedColumn<String> sbJson = GeneratedColumn<String>(
    'sb_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _priJsonMeta = const VerificationMeta(
    'priJson',
  );
  @override
  late final GeneratedColumn<String> priJson = GeneratedColumn<String>(
    'pri_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flriMeta = const VerificationMeta('flri');
  @override
  late final GeneratedColumn<double> flri = GeneratedColumn<double>(
    'flri',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ptrMinMeta = const VerificationMeta('ptrMin');
  @override
  late final GeneratedColumn<double> ptrMin = GeneratedColumn<double>(
    'ptr_min',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tempCMeta = const VerificationMeta('tempC');
  @override
  late final GeneratedColumn<double> tempC = GeneratedColumn<double>(
    'temp_c',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wetMeta = const VerificationMeta('wet');
  @override
  late final GeneratedColumn<int> wet = GeneratedColumn<int>(
    'wet',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityCodeMeta = const VerificationMeta(
    'activityCode',
  );
  @override
  late final GeneratedColumn<int> activityCode = GeneratedColumn<int>(
    'activity_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _copXMeta = const VerificationMeta('copX');
  @override
  late final GeneratedColumn<double> copX = GeneratedColumn<double>(
    'cop_x',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _copYMeta = const VerificationMeta('copY');
  @override
  late final GeneratedColumn<double> copY = GeneratedColumn<double>(
    'cop_y',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _cadenceSpmMeta = const VerificationMeta(
    'cadenceSpm',
  );
  @override
  late final GeneratedColumn<double> cadenceSpm = GeneratedColumn<double>(
    'cadence_spm',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    timestamp,
    sMeanJson,
    sMaxJson,
    uJson,
    rhoJson,
    armJson,
    pei60Json,
    sbJson,
    priJson,
    flri,
    ptrMin,
    tempC,
    wet,
    activityCode,
    copX,
    copY,
    cadenceSpm,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'telemetry_samples';
  @override
  VerificationContext validateIntegrity(
    Insertable<TelemetrySample> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    } else if (isInserting) {
      context.missing(_sessionIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('s_mean_json')) {
      context.handle(
        _sMeanJsonMeta,
        sMeanJson.isAcceptableOrUnknown(data['s_mean_json']!, _sMeanJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_sMeanJsonMeta);
    }
    if (data.containsKey('s_max_json')) {
      context.handle(
        _sMaxJsonMeta,
        sMaxJson.isAcceptableOrUnknown(data['s_max_json']!, _sMaxJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_sMaxJsonMeta);
    }
    if (data.containsKey('u_json')) {
      context.handle(
        _uJsonMeta,
        uJson.isAcceptableOrUnknown(data['u_json']!, _uJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_uJsonMeta);
    }
    if (data.containsKey('rho_json')) {
      context.handle(
        _rhoJsonMeta,
        rhoJson.isAcceptableOrUnknown(data['rho_json']!, _rhoJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_rhoJsonMeta);
    }
    if (data.containsKey('arm_json')) {
      context.handle(
        _armJsonMeta,
        armJson.isAcceptableOrUnknown(data['arm_json']!, _armJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_armJsonMeta);
    }
    if (data.containsKey('pei60_json')) {
      context.handle(
        _pei60JsonMeta,
        pei60Json.isAcceptableOrUnknown(data['pei60_json']!, _pei60JsonMeta),
      );
    } else if (isInserting) {
      context.missing(_pei60JsonMeta);
    }
    if (data.containsKey('sb_json')) {
      context.handle(
        _sbJsonMeta,
        sbJson.isAcceptableOrUnknown(data['sb_json']!, _sbJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_sbJsonMeta);
    }
    if (data.containsKey('pri_json')) {
      context.handle(
        _priJsonMeta,
        priJson.isAcceptableOrUnknown(data['pri_json']!, _priJsonMeta),
      );
    } else if (isInserting) {
      context.missing(_priJsonMeta);
    }
    if (data.containsKey('flri')) {
      context.handle(
        _flriMeta,
        flri.isAcceptableOrUnknown(data['flri']!, _flriMeta),
      );
    } else if (isInserting) {
      context.missing(_flriMeta);
    }
    if (data.containsKey('ptr_min')) {
      context.handle(
        _ptrMinMeta,
        ptrMin.isAcceptableOrUnknown(data['ptr_min']!, _ptrMinMeta),
      );
    } else if (isInserting) {
      context.missing(_ptrMinMeta);
    }
    if (data.containsKey('temp_c')) {
      context.handle(
        _tempCMeta,
        tempC.isAcceptableOrUnknown(data['temp_c']!, _tempCMeta),
      );
    } else if (isInserting) {
      context.missing(_tempCMeta);
    }
    if (data.containsKey('wet')) {
      context.handle(
        _wetMeta,
        wet.isAcceptableOrUnknown(data['wet']!, _wetMeta),
      );
    } else if (isInserting) {
      context.missing(_wetMeta);
    }
    if (data.containsKey('activity_code')) {
      context.handle(
        _activityCodeMeta,
        activityCode.isAcceptableOrUnknown(
          data['activity_code']!,
          _activityCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityCodeMeta);
    }
    if (data.containsKey('cop_x')) {
      context.handle(
        _copXMeta,
        copX.isAcceptableOrUnknown(data['cop_x']!, _copXMeta),
      );
    } else if (isInserting) {
      context.missing(_copXMeta);
    }
    if (data.containsKey('cop_y')) {
      context.handle(
        _copYMeta,
        copY.isAcceptableOrUnknown(data['cop_y']!, _copYMeta),
      );
    } else if (isInserting) {
      context.missing(_copYMeta);
    }
    if (data.containsKey('cadence_spm')) {
      context.handle(
        _cadenceSpmMeta,
        cadenceSpm.isAcceptableOrUnknown(data['cadence_spm']!, _cadenceSpmMeta),
      );
    } else if (isInserting) {
      context.missing(_cadenceSpmMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  TelemetrySample map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TelemetrySample(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      sMeanJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}s_mean_json'],
      )!,
      sMaxJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}s_max_json'],
      )!,
      uJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}u_json'],
      )!,
      rhoJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rho_json'],
      )!,
      armJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}arm_json'],
      )!,
      pei60Json: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pei60_json'],
      )!,
      sbJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sb_json'],
      )!,
      priJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pri_json'],
      )!,
      flri: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}flri'],
      )!,
      ptrMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ptr_min'],
      )!,
      tempC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}temp_c'],
      )!,
      wet: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wet'],
      )!,
      activityCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}activity_code'],
      )!,
      copX: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cop_x'],
      )!,
      copY: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cop_y'],
      )!,
      cadenceSpm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}cadence_spm'],
      )!,
    );
  }

  @override
  $TelemetrySamplesTable createAlias(String alias) {
    return $TelemetrySamplesTable(attachedDatabase, alias);
  }
}

class TelemetrySample extends DataClass implements Insertable<TelemetrySample> {
  final int id;
  final int sessionId;
  final DateTime timestamp;
  final String sMeanJson;
  final String sMaxJson;
  final String uJson;
  final String rhoJson;
  final String armJson;
  final String pei60Json;
  final String sbJson;
  final String priJson;
  final double flri;
  final double ptrMin;
  final double tempC;
  final int wet;
  final int activityCode;
  final double copX;
  final double copY;
  final double cadenceSpm;
  const TelemetrySample({
    required this.id,
    required this.sessionId,
    required this.timestamp,
    required this.sMeanJson,
    required this.sMaxJson,
    required this.uJson,
    required this.rhoJson,
    required this.armJson,
    required this.pei60Json,
    required this.sbJson,
    required this.priJson,
    required this.flri,
    required this.ptrMin,
    required this.tempC,
    required this.wet,
    required this.activityCode,
    required this.copX,
    required this.copY,
    required this.cadenceSpm,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['session_id'] = Variable<int>(sessionId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['s_mean_json'] = Variable<String>(sMeanJson);
    map['s_max_json'] = Variable<String>(sMaxJson);
    map['u_json'] = Variable<String>(uJson);
    map['rho_json'] = Variable<String>(rhoJson);
    map['arm_json'] = Variable<String>(armJson);
    map['pei60_json'] = Variable<String>(pei60Json);
    map['sb_json'] = Variable<String>(sbJson);
    map['pri_json'] = Variable<String>(priJson);
    map['flri'] = Variable<double>(flri);
    map['ptr_min'] = Variable<double>(ptrMin);
    map['temp_c'] = Variable<double>(tempC);
    map['wet'] = Variable<int>(wet);
    map['activity_code'] = Variable<int>(activityCode);
    map['cop_x'] = Variable<double>(copX);
    map['cop_y'] = Variable<double>(copY);
    map['cadence_spm'] = Variable<double>(cadenceSpm);
    return map;
  }

  TelemetrySamplesCompanion toCompanion(bool nullToAbsent) {
    return TelemetrySamplesCompanion(
      id: Value(id),
      sessionId: Value(sessionId),
      timestamp: Value(timestamp),
      sMeanJson: Value(sMeanJson),
      sMaxJson: Value(sMaxJson),
      uJson: Value(uJson),
      rhoJson: Value(rhoJson),
      armJson: Value(armJson),
      pei60Json: Value(pei60Json),
      sbJson: Value(sbJson),
      priJson: Value(priJson),
      flri: Value(flri),
      ptrMin: Value(ptrMin),
      tempC: Value(tempC),
      wet: Value(wet),
      activityCode: Value(activityCode),
      copX: Value(copX),
      copY: Value(copY),
      cadenceSpm: Value(cadenceSpm),
    );
  }

  factory TelemetrySample.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TelemetrySample(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int>(json['sessionId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      sMeanJson: serializer.fromJson<String>(json['sMeanJson']),
      sMaxJson: serializer.fromJson<String>(json['sMaxJson']),
      uJson: serializer.fromJson<String>(json['uJson']),
      rhoJson: serializer.fromJson<String>(json['rhoJson']),
      armJson: serializer.fromJson<String>(json['armJson']),
      pei60Json: serializer.fromJson<String>(json['pei60Json']),
      sbJson: serializer.fromJson<String>(json['sbJson']),
      priJson: serializer.fromJson<String>(json['priJson']),
      flri: serializer.fromJson<double>(json['flri']),
      ptrMin: serializer.fromJson<double>(json['ptrMin']),
      tempC: serializer.fromJson<double>(json['tempC']),
      wet: serializer.fromJson<int>(json['wet']),
      activityCode: serializer.fromJson<int>(json['activityCode']),
      copX: serializer.fromJson<double>(json['copX']),
      copY: serializer.fromJson<double>(json['copY']),
      cadenceSpm: serializer.fromJson<double>(json['cadenceSpm']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int>(sessionId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'sMeanJson': serializer.toJson<String>(sMeanJson),
      'sMaxJson': serializer.toJson<String>(sMaxJson),
      'uJson': serializer.toJson<String>(uJson),
      'rhoJson': serializer.toJson<String>(rhoJson),
      'armJson': serializer.toJson<String>(armJson),
      'pei60Json': serializer.toJson<String>(pei60Json),
      'sbJson': serializer.toJson<String>(sbJson),
      'priJson': serializer.toJson<String>(priJson),
      'flri': serializer.toJson<double>(flri),
      'ptrMin': serializer.toJson<double>(ptrMin),
      'tempC': serializer.toJson<double>(tempC),
      'wet': serializer.toJson<int>(wet),
      'activityCode': serializer.toJson<int>(activityCode),
      'copX': serializer.toJson<double>(copX),
      'copY': serializer.toJson<double>(copY),
      'cadenceSpm': serializer.toJson<double>(cadenceSpm),
    };
  }

  TelemetrySample copyWith({
    int? id,
    int? sessionId,
    DateTime? timestamp,
    String? sMeanJson,
    String? sMaxJson,
    String? uJson,
    String? rhoJson,
    String? armJson,
    String? pei60Json,
    String? sbJson,
    String? priJson,
    double? flri,
    double? ptrMin,
    double? tempC,
    int? wet,
    int? activityCode,
    double? copX,
    double? copY,
    double? cadenceSpm,
  }) => TelemetrySample(
    id: id ?? this.id,
    sessionId: sessionId ?? this.sessionId,
    timestamp: timestamp ?? this.timestamp,
    sMeanJson: sMeanJson ?? this.sMeanJson,
    sMaxJson: sMaxJson ?? this.sMaxJson,
    uJson: uJson ?? this.uJson,
    rhoJson: rhoJson ?? this.rhoJson,
    armJson: armJson ?? this.armJson,
    pei60Json: pei60Json ?? this.pei60Json,
    sbJson: sbJson ?? this.sbJson,
    priJson: priJson ?? this.priJson,
    flri: flri ?? this.flri,
    ptrMin: ptrMin ?? this.ptrMin,
    tempC: tempC ?? this.tempC,
    wet: wet ?? this.wet,
    activityCode: activityCode ?? this.activityCode,
    copX: copX ?? this.copX,
    copY: copY ?? this.copY,
    cadenceSpm: cadenceSpm ?? this.cadenceSpm,
  );
  TelemetrySample copyWithCompanion(TelemetrySamplesCompanion data) {
    return TelemetrySample(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      sMeanJson: data.sMeanJson.present ? data.sMeanJson.value : this.sMeanJson,
      sMaxJson: data.sMaxJson.present ? data.sMaxJson.value : this.sMaxJson,
      uJson: data.uJson.present ? data.uJson.value : this.uJson,
      rhoJson: data.rhoJson.present ? data.rhoJson.value : this.rhoJson,
      armJson: data.armJson.present ? data.armJson.value : this.armJson,
      pei60Json: data.pei60Json.present ? data.pei60Json.value : this.pei60Json,
      sbJson: data.sbJson.present ? data.sbJson.value : this.sbJson,
      priJson: data.priJson.present ? data.priJson.value : this.priJson,
      flri: data.flri.present ? data.flri.value : this.flri,
      ptrMin: data.ptrMin.present ? data.ptrMin.value : this.ptrMin,
      tempC: data.tempC.present ? data.tempC.value : this.tempC,
      wet: data.wet.present ? data.wet.value : this.wet,
      activityCode: data.activityCode.present
          ? data.activityCode.value
          : this.activityCode,
      copX: data.copX.present ? data.copX.value : this.copX,
      copY: data.copY.present ? data.copY.value : this.copY,
      cadenceSpm: data.cadenceSpm.present
          ? data.cadenceSpm.value
          : this.cadenceSpm,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TelemetrySample(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('timestamp: $timestamp, ')
          ..write('sMeanJson: $sMeanJson, ')
          ..write('sMaxJson: $sMaxJson, ')
          ..write('uJson: $uJson, ')
          ..write('rhoJson: $rhoJson, ')
          ..write('armJson: $armJson, ')
          ..write('pei60Json: $pei60Json, ')
          ..write('sbJson: $sbJson, ')
          ..write('priJson: $priJson, ')
          ..write('flri: $flri, ')
          ..write('ptrMin: $ptrMin, ')
          ..write('tempC: $tempC, ')
          ..write('wet: $wet, ')
          ..write('activityCode: $activityCode, ')
          ..write('copX: $copX, ')
          ..write('copY: $copY, ')
          ..write('cadenceSpm: $cadenceSpm')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    timestamp,
    sMeanJson,
    sMaxJson,
    uJson,
    rhoJson,
    armJson,
    pei60Json,
    sbJson,
    priJson,
    flri,
    ptrMin,
    tempC,
    wet,
    activityCode,
    copX,
    copY,
    cadenceSpm,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TelemetrySample &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.timestamp == this.timestamp &&
          other.sMeanJson == this.sMeanJson &&
          other.sMaxJson == this.sMaxJson &&
          other.uJson == this.uJson &&
          other.rhoJson == this.rhoJson &&
          other.armJson == this.armJson &&
          other.pei60Json == this.pei60Json &&
          other.sbJson == this.sbJson &&
          other.priJson == this.priJson &&
          other.flri == this.flri &&
          other.ptrMin == this.ptrMin &&
          other.tempC == this.tempC &&
          other.wet == this.wet &&
          other.activityCode == this.activityCode &&
          other.copX == this.copX &&
          other.copY == this.copY &&
          other.cadenceSpm == this.cadenceSpm);
}

class TelemetrySamplesCompanion extends UpdateCompanion<TelemetrySample> {
  final Value<int> id;
  final Value<int> sessionId;
  final Value<DateTime> timestamp;
  final Value<String> sMeanJson;
  final Value<String> sMaxJson;
  final Value<String> uJson;
  final Value<String> rhoJson;
  final Value<String> armJson;
  final Value<String> pei60Json;
  final Value<String> sbJson;
  final Value<String> priJson;
  final Value<double> flri;
  final Value<double> ptrMin;
  final Value<double> tempC;
  final Value<int> wet;
  final Value<int> activityCode;
  final Value<double> copX;
  final Value<double> copY;
  final Value<double> cadenceSpm;
  const TelemetrySamplesCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.sMeanJson = const Value.absent(),
    this.sMaxJson = const Value.absent(),
    this.uJson = const Value.absent(),
    this.rhoJson = const Value.absent(),
    this.armJson = const Value.absent(),
    this.pei60Json = const Value.absent(),
    this.sbJson = const Value.absent(),
    this.priJson = const Value.absent(),
    this.flri = const Value.absent(),
    this.ptrMin = const Value.absent(),
    this.tempC = const Value.absent(),
    this.wet = const Value.absent(),
    this.activityCode = const Value.absent(),
    this.copX = const Value.absent(),
    this.copY = const Value.absent(),
    this.cadenceSpm = const Value.absent(),
  });
  TelemetrySamplesCompanion.insert({
    this.id = const Value.absent(),
    required int sessionId,
    required DateTime timestamp,
    required String sMeanJson,
    required String sMaxJson,
    required String uJson,
    required String rhoJson,
    required String armJson,
    required String pei60Json,
    required String sbJson,
    required String priJson,
    required double flri,
    required double ptrMin,
    required double tempC,
    required int wet,
    required int activityCode,
    required double copX,
    required double copY,
    required double cadenceSpm,
  }) : sessionId = Value(sessionId),
       timestamp = Value(timestamp),
       sMeanJson = Value(sMeanJson),
       sMaxJson = Value(sMaxJson),
       uJson = Value(uJson),
       rhoJson = Value(rhoJson),
       armJson = Value(armJson),
       pei60Json = Value(pei60Json),
       sbJson = Value(sbJson),
       priJson = Value(priJson),
       flri = Value(flri),
       ptrMin = Value(ptrMin),
       tempC = Value(tempC),
       wet = Value(wet),
       activityCode = Value(activityCode),
       copX = Value(copX),
       copY = Value(copY),
       cadenceSpm = Value(cadenceSpm);
  static Insertable<TelemetrySample> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<DateTime>? timestamp,
    Expression<String>? sMeanJson,
    Expression<String>? sMaxJson,
    Expression<String>? uJson,
    Expression<String>? rhoJson,
    Expression<String>? armJson,
    Expression<String>? pei60Json,
    Expression<String>? sbJson,
    Expression<String>? priJson,
    Expression<double>? flri,
    Expression<double>? ptrMin,
    Expression<double>? tempC,
    Expression<int>? wet,
    Expression<int>? activityCode,
    Expression<double>? copX,
    Expression<double>? copY,
    Expression<double>? cadenceSpm,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (timestamp != null) 'timestamp': timestamp,
      if (sMeanJson != null) 's_mean_json': sMeanJson,
      if (sMaxJson != null) 's_max_json': sMaxJson,
      if (uJson != null) 'u_json': uJson,
      if (rhoJson != null) 'rho_json': rhoJson,
      if (armJson != null) 'arm_json': armJson,
      if (pei60Json != null) 'pei60_json': pei60Json,
      if (sbJson != null) 'sb_json': sbJson,
      if (priJson != null) 'pri_json': priJson,
      if (flri != null) 'flri': flri,
      if (ptrMin != null) 'ptr_min': ptrMin,
      if (tempC != null) 'temp_c': tempC,
      if (wet != null) 'wet': wet,
      if (activityCode != null) 'activity_code': activityCode,
      if (copX != null) 'cop_x': copX,
      if (copY != null) 'cop_y': copY,
      if (cadenceSpm != null) 'cadence_spm': cadenceSpm,
    });
  }

  TelemetrySamplesCompanion copyWith({
    Value<int>? id,
    Value<int>? sessionId,
    Value<DateTime>? timestamp,
    Value<String>? sMeanJson,
    Value<String>? sMaxJson,
    Value<String>? uJson,
    Value<String>? rhoJson,
    Value<String>? armJson,
    Value<String>? pei60Json,
    Value<String>? sbJson,
    Value<String>? priJson,
    Value<double>? flri,
    Value<double>? ptrMin,
    Value<double>? tempC,
    Value<int>? wet,
    Value<int>? activityCode,
    Value<double>? copX,
    Value<double>? copY,
    Value<double>? cadenceSpm,
  }) {
    return TelemetrySamplesCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      timestamp: timestamp ?? this.timestamp,
      sMeanJson: sMeanJson ?? this.sMeanJson,
      sMaxJson: sMaxJson ?? this.sMaxJson,
      uJson: uJson ?? this.uJson,
      rhoJson: rhoJson ?? this.rhoJson,
      armJson: armJson ?? this.armJson,
      pei60Json: pei60Json ?? this.pei60Json,
      sbJson: sbJson ?? this.sbJson,
      priJson: priJson ?? this.priJson,
      flri: flri ?? this.flri,
      ptrMin: ptrMin ?? this.ptrMin,
      tempC: tempC ?? this.tempC,
      wet: wet ?? this.wet,
      activityCode: activityCode ?? this.activityCode,
      copX: copX ?? this.copX,
      copY: copY ?? this.copY,
      cadenceSpm: cadenceSpm ?? this.cadenceSpm,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (sMeanJson.present) {
      map['s_mean_json'] = Variable<String>(sMeanJson.value);
    }
    if (sMaxJson.present) {
      map['s_max_json'] = Variable<String>(sMaxJson.value);
    }
    if (uJson.present) {
      map['u_json'] = Variable<String>(uJson.value);
    }
    if (rhoJson.present) {
      map['rho_json'] = Variable<String>(rhoJson.value);
    }
    if (armJson.present) {
      map['arm_json'] = Variable<String>(armJson.value);
    }
    if (pei60Json.present) {
      map['pei60_json'] = Variable<String>(pei60Json.value);
    }
    if (sbJson.present) {
      map['sb_json'] = Variable<String>(sbJson.value);
    }
    if (priJson.present) {
      map['pri_json'] = Variable<String>(priJson.value);
    }
    if (flri.present) {
      map['flri'] = Variable<double>(flri.value);
    }
    if (ptrMin.present) {
      map['ptr_min'] = Variable<double>(ptrMin.value);
    }
    if (tempC.present) {
      map['temp_c'] = Variable<double>(tempC.value);
    }
    if (wet.present) {
      map['wet'] = Variable<int>(wet.value);
    }
    if (activityCode.present) {
      map['activity_code'] = Variable<int>(activityCode.value);
    }
    if (copX.present) {
      map['cop_x'] = Variable<double>(copX.value);
    }
    if (copY.present) {
      map['cop_y'] = Variable<double>(copY.value);
    }
    if (cadenceSpm.present) {
      map['cadence_spm'] = Variable<double>(cadenceSpm.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TelemetrySamplesCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('timestamp: $timestamp, ')
          ..write('sMeanJson: $sMeanJson, ')
          ..write('sMaxJson: $sMaxJson, ')
          ..write('uJson: $uJson, ')
          ..write('rhoJson: $rhoJson, ')
          ..write('armJson: $armJson, ')
          ..write('pei60Json: $pei60Json, ')
          ..write('sbJson: $sbJson, ')
          ..write('priJson: $priJson, ')
          ..write('flri: $flri, ')
          ..write('ptrMin: $ptrMin, ')
          ..write('tempC: $tempC, ')
          ..write('wet: $wet, ')
          ..write('activityCode: $activityCode, ')
          ..write('copX: $copX, ')
          ..write('copY: $copY, ')
          ..write('cadenceSpm: $cadenceSpm')
          ..write(')'))
        .toString();
  }
}

class $AlertRecordsTable extends AlertRecords
    with TableInfo<$AlertRecordsTable, AlertRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AlertRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _sessionIdMeta = const VerificationMeta(
    'sessionId',
  );
  @override
  late final GeneratedColumn<int> sessionId = GeneratedColumn<int>(
    'session_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES sessions (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _eventIdMeta = const VerificationMeta(
    'eventId',
  );
  @override
  late final GeneratedColumn<String> eventId = GeneratedColumn<String>(
    'event_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timestampMeta = const VerificationMeta(
    'timestamp',
  );
  @override
  late final GeneratedColumn<DateTime> timestamp = GeneratedColumn<DateTime>(
    'timestamp',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _severityLevelMeta = const VerificationMeta(
    'severityLevel',
  );
  @override
  late final GeneratedColumn<int> severityLevel = GeneratedColumn<int>(
    'severity_level',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _alertTypeMeta = const VerificationMeta(
    'alertType',
  );
  @override
  late final GeneratedColumn<String> alertType = GeneratedColumn<String>(
    'alert_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zoneIndexMeta = const VerificationMeta(
    'zoneIndex',
  );
  @override
  late final GeneratedColumn<int> zoneIndex = GeneratedColumn<int>(
    'zone_index',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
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
  static const VerificationMeta _messageMeta = const VerificationMeta(
    'message',
  );
  @override
  late final GeneratedColumn<String> message = GeneratedColumn<String>(
    'message',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _suggestedActionMeta = const VerificationMeta(
    'suggestedAction',
  );
  @override
  late final GeneratedColumn<String> suggestedAction = GeneratedColumn<String>(
    'suggested_action',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _flriMeta = const VerificationMeta('flri');
  @override
  late final GeneratedColumn<double> flri = GeneratedColumn<double>(
    'flri',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _ptrMinMeta = const VerificationMeta('ptrMin');
  @override
  late final GeneratedColumn<double> ptrMin = GeneratedColumn<double>(
    'ptr_min',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _activityCodeMeta = const VerificationMeta(
    'activityCode',
  );
  @override
  late final GeneratedColumn<int> activityCode = GeneratedColumn<int>(
    'activity_code',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _acknowledgedMeta = const VerificationMeta(
    'acknowledged',
  );
  @override
  late final GeneratedColumn<bool> acknowledged = GeneratedColumn<bool>(
    'acknowledged',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("acknowledged" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    sessionId,
    eventId,
    timestamp,
    severityLevel,
    alertType,
    zoneIndex,
    title,
    message,
    suggestedAction,
    flri,
    ptrMin,
    activityCode,
    acknowledged,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'alert_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<AlertRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('session_id')) {
      context.handle(
        _sessionIdMeta,
        sessionId.isAcceptableOrUnknown(data['session_id']!, _sessionIdMeta),
      );
    }
    if (data.containsKey('event_id')) {
      context.handle(
        _eventIdMeta,
        eventId.isAcceptableOrUnknown(data['event_id']!, _eventIdMeta),
      );
    } else if (isInserting) {
      context.missing(_eventIdMeta);
    }
    if (data.containsKey('timestamp')) {
      context.handle(
        _timestampMeta,
        timestamp.isAcceptableOrUnknown(data['timestamp']!, _timestampMeta),
      );
    } else if (isInserting) {
      context.missing(_timestampMeta);
    }
    if (data.containsKey('severity_level')) {
      context.handle(
        _severityLevelMeta,
        severityLevel.isAcceptableOrUnknown(
          data['severity_level']!,
          _severityLevelMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_severityLevelMeta);
    }
    if (data.containsKey('alert_type')) {
      context.handle(
        _alertTypeMeta,
        alertType.isAcceptableOrUnknown(data['alert_type']!, _alertTypeMeta),
      );
    } else if (isInserting) {
      context.missing(_alertTypeMeta);
    }
    if (data.containsKey('zone_index')) {
      context.handle(
        _zoneIndexMeta,
        zoneIndex.isAcceptableOrUnknown(data['zone_index']!, _zoneIndexMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('message')) {
      context.handle(
        _messageMeta,
        message.isAcceptableOrUnknown(data['message']!, _messageMeta),
      );
    } else if (isInserting) {
      context.missing(_messageMeta);
    }
    if (data.containsKey('suggested_action')) {
      context.handle(
        _suggestedActionMeta,
        suggestedAction.isAcceptableOrUnknown(
          data['suggested_action']!,
          _suggestedActionMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_suggestedActionMeta);
    }
    if (data.containsKey('flri')) {
      context.handle(
        _flriMeta,
        flri.isAcceptableOrUnknown(data['flri']!, _flriMeta),
      );
    } else if (isInserting) {
      context.missing(_flriMeta);
    }
    if (data.containsKey('ptr_min')) {
      context.handle(
        _ptrMinMeta,
        ptrMin.isAcceptableOrUnknown(data['ptr_min']!, _ptrMinMeta),
      );
    } else if (isInserting) {
      context.missing(_ptrMinMeta);
    }
    if (data.containsKey('activity_code')) {
      context.handle(
        _activityCodeMeta,
        activityCode.isAcceptableOrUnknown(
          data['activity_code']!,
          _activityCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityCodeMeta);
    }
    if (data.containsKey('acknowledged')) {
      context.handle(
        _acknowledgedMeta,
        acknowledged.isAcceptableOrUnknown(
          data['acknowledged']!,
          _acknowledgedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AlertRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AlertRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      sessionId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}session_id'],
      ),
      eventId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}event_id'],
      )!,
      timestamp: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}timestamp'],
      )!,
      severityLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}severity_level'],
      )!,
      alertType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}alert_type'],
      )!,
      zoneIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}zone_index'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      message: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}message'],
      )!,
      suggestedAction: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}suggested_action'],
      )!,
      flri: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}flri'],
      )!,
      ptrMin: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ptr_min'],
      )!,
      activityCode: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}activity_code'],
      )!,
      acknowledged: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}acknowledged'],
      )!,
    );
  }

  @override
  $AlertRecordsTable createAlias(String alias) {
    return $AlertRecordsTable(attachedDatabase, alias);
  }
}

class AlertRecord extends DataClass implements Insertable<AlertRecord> {
  final int id;
  final int? sessionId;
  final String eventId;
  final DateTime timestamp;
  final int severityLevel;
  final String alertType;
  final int? zoneIndex;
  final String title;
  final String message;
  final String suggestedAction;
  final double flri;
  final double ptrMin;
  final int activityCode;
  final bool acknowledged;
  const AlertRecord({
    required this.id,
    this.sessionId,
    required this.eventId,
    required this.timestamp,
    required this.severityLevel,
    required this.alertType,
    this.zoneIndex,
    required this.title,
    required this.message,
    required this.suggestedAction,
    required this.flri,
    required this.ptrMin,
    required this.activityCode,
    required this.acknowledged,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || sessionId != null) {
      map['session_id'] = Variable<int>(sessionId);
    }
    map['event_id'] = Variable<String>(eventId);
    map['timestamp'] = Variable<DateTime>(timestamp);
    map['severity_level'] = Variable<int>(severityLevel);
    map['alert_type'] = Variable<String>(alertType);
    if (!nullToAbsent || zoneIndex != null) {
      map['zone_index'] = Variable<int>(zoneIndex);
    }
    map['title'] = Variable<String>(title);
    map['message'] = Variable<String>(message);
    map['suggested_action'] = Variable<String>(suggestedAction);
    map['flri'] = Variable<double>(flri);
    map['ptr_min'] = Variable<double>(ptrMin);
    map['activity_code'] = Variable<int>(activityCode);
    map['acknowledged'] = Variable<bool>(acknowledged);
    return map;
  }

  AlertRecordsCompanion toCompanion(bool nullToAbsent) {
    return AlertRecordsCompanion(
      id: Value(id),
      sessionId: sessionId == null && nullToAbsent
          ? const Value.absent()
          : Value(sessionId),
      eventId: Value(eventId),
      timestamp: Value(timestamp),
      severityLevel: Value(severityLevel),
      alertType: Value(alertType),
      zoneIndex: zoneIndex == null && nullToAbsent
          ? const Value.absent()
          : Value(zoneIndex),
      title: Value(title),
      message: Value(message),
      suggestedAction: Value(suggestedAction),
      flri: Value(flri),
      ptrMin: Value(ptrMin),
      activityCode: Value(activityCode),
      acknowledged: Value(acknowledged),
    );
  }

  factory AlertRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AlertRecord(
      id: serializer.fromJson<int>(json['id']),
      sessionId: serializer.fromJson<int?>(json['sessionId']),
      eventId: serializer.fromJson<String>(json['eventId']),
      timestamp: serializer.fromJson<DateTime>(json['timestamp']),
      severityLevel: serializer.fromJson<int>(json['severityLevel']),
      alertType: serializer.fromJson<String>(json['alertType']),
      zoneIndex: serializer.fromJson<int?>(json['zoneIndex']),
      title: serializer.fromJson<String>(json['title']),
      message: serializer.fromJson<String>(json['message']),
      suggestedAction: serializer.fromJson<String>(json['suggestedAction']),
      flri: serializer.fromJson<double>(json['flri']),
      ptrMin: serializer.fromJson<double>(json['ptrMin']),
      activityCode: serializer.fromJson<int>(json['activityCode']),
      acknowledged: serializer.fromJson<bool>(json['acknowledged']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'sessionId': serializer.toJson<int?>(sessionId),
      'eventId': serializer.toJson<String>(eventId),
      'timestamp': serializer.toJson<DateTime>(timestamp),
      'severityLevel': serializer.toJson<int>(severityLevel),
      'alertType': serializer.toJson<String>(alertType),
      'zoneIndex': serializer.toJson<int?>(zoneIndex),
      'title': serializer.toJson<String>(title),
      'message': serializer.toJson<String>(message),
      'suggestedAction': serializer.toJson<String>(suggestedAction),
      'flri': serializer.toJson<double>(flri),
      'ptrMin': serializer.toJson<double>(ptrMin),
      'activityCode': serializer.toJson<int>(activityCode),
      'acknowledged': serializer.toJson<bool>(acknowledged),
    };
  }

  AlertRecord copyWith({
    int? id,
    Value<int?> sessionId = const Value.absent(),
    String? eventId,
    DateTime? timestamp,
    int? severityLevel,
    String? alertType,
    Value<int?> zoneIndex = const Value.absent(),
    String? title,
    String? message,
    String? suggestedAction,
    double? flri,
    double? ptrMin,
    int? activityCode,
    bool? acknowledged,
  }) => AlertRecord(
    id: id ?? this.id,
    sessionId: sessionId.present ? sessionId.value : this.sessionId,
    eventId: eventId ?? this.eventId,
    timestamp: timestamp ?? this.timestamp,
    severityLevel: severityLevel ?? this.severityLevel,
    alertType: alertType ?? this.alertType,
    zoneIndex: zoneIndex.present ? zoneIndex.value : this.zoneIndex,
    title: title ?? this.title,
    message: message ?? this.message,
    suggestedAction: suggestedAction ?? this.suggestedAction,
    flri: flri ?? this.flri,
    ptrMin: ptrMin ?? this.ptrMin,
    activityCode: activityCode ?? this.activityCode,
    acknowledged: acknowledged ?? this.acknowledged,
  );
  AlertRecord copyWithCompanion(AlertRecordsCompanion data) {
    return AlertRecord(
      id: data.id.present ? data.id.value : this.id,
      sessionId: data.sessionId.present ? data.sessionId.value : this.sessionId,
      eventId: data.eventId.present ? data.eventId.value : this.eventId,
      timestamp: data.timestamp.present ? data.timestamp.value : this.timestamp,
      severityLevel: data.severityLevel.present
          ? data.severityLevel.value
          : this.severityLevel,
      alertType: data.alertType.present ? data.alertType.value : this.alertType,
      zoneIndex: data.zoneIndex.present ? data.zoneIndex.value : this.zoneIndex,
      title: data.title.present ? data.title.value : this.title,
      message: data.message.present ? data.message.value : this.message,
      suggestedAction: data.suggestedAction.present
          ? data.suggestedAction.value
          : this.suggestedAction,
      flri: data.flri.present ? data.flri.value : this.flri,
      ptrMin: data.ptrMin.present ? data.ptrMin.value : this.ptrMin,
      activityCode: data.activityCode.present
          ? data.activityCode.value
          : this.activityCode,
      acknowledged: data.acknowledged.present
          ? data.acknowledged.value
          : this.acknowledged,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AlertRecord(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('eventId: $eventId, ')
          ..write('timestamp: $timestamp, ')
          ..write('severityLevel: $severityLevel, ')
          ..write('alertType: $alertType, ')
          ..write('zoneIndex: $zoneIndex, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('suggestedAction: $suggestedAction, ')
          ..write('flri: $flri, ')
          ..write('ptrMin: $ptrMin, ')
          ..write('activityCode: $activityCode, ')
          ..write('acknowledged: $acknowledged')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    sessionId,
    eventId,
    timestamp,
    severityLevel,
    alertType,
    zoneIndex,
    title,
    message,
    suggestedAction,
    flri,
    ptrMin,
    activityCode,
    acknowledged,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AlertRecord &&
          other.id == this.id &&
          other.sessionId == this.sessionId &&
          other.eventId == this.eventId &&
          other.timestamp == this.timestamp &&
          other.severityLevel == this.severityLevel &&
          other.alertType == this.alertType &&
          other.zoneIndex == this.zoneIndex &&
          other.title == this.title &&
          other.message == this.message &&
          other.suggestedAction == this.suggestedAction &&
          other.flri == this.flri &&
          other.ptrMin == this.ptrMin &&
          other.activityCode == this.activityCode &&
          other.acknowledged == this.acknowledged);
}

class AlertRecordsCompanion extends UpdateCompanion<AlertRecord> {
  final Value<int> id;
  final Value<int?> sessionId;
  final Value<String> eventId;
  final Value<DateTime> timestamp;
  final Value<int> severityLevel;
  final Value<String> alertType;
  final Value<int?> zoneIndex;
  final Value<String> title;
  final Value<String> message;
  final Value<String> suggestedAction;
  final Value<double> flri;
  final Value<double> ptrMin;
  final Value<int> activityCode;
  final Value<bool> acknowledged;
  const AlertRecordsCompanion({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    this.eventId = const Value.absent(),
    this.timestamp = const Value.absent(),
    this.severityLevel = const Value.absent(),
    this.alertType = const Value.absent(),
    this.zoneIndex = const Value.absent(),
    this.title = const Value.absent(),
    this.message = const Value.absent(),
    this.suggestedAction = const Value.absent(),
    this.flri = const Value.absent(),
    this.ptrMin = const Value.absent(),
    this.activityCode = const Value.absent(),
    this.acknowledged = const Value.absent(),
  });
  AlertRecordsCompanion.insert({
    this.id = const Value.absent(),
    this.sessionId = const Value.absent(),
    required String eventId,
    required DateTime timestamp,
    required int severityLevel,
    required String alertType,
    this.zoneIndex = const Value.absent(),
    required String title,
    required String message,
    required String suggestedAction,
    required double flri,
    required double ptrMin,
    required int activityCode,
    this.acknowledged = const Value.absent(),
  }) : eventId = Value(eventId),
       timestamp = Value(timestamp),
       severityLevel = Value(severityLevel),
       alertType = Value(alertType),
       title = Value(title),
       message = Value(message),
       suggestedAction = Value(suggestedAction),
       flri = Value(flri),
       ptrMin = Value(ptrMin),
       activityCode = Value(activityCode);
  static Insertable<AlertRecord> custom({
    Expression<int>? id,
    Expression<int>? sessionId,
    Expression<String>? eventId,
    Expression<DateTime>? timestamp,
    Expression<int>? severityLevel,
    Expression<String>? alertType,
    Expression<int>? zoneIndex,
    Expression<String>? title,
    Expression<String>? message,
    Expression<String>? suggestedAction,
    Expression<double>? flri,
    Expression<double>? ptrMin,
    Expression<int>? activityCode,
    Expression<bool>? acknowledged,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (sessionId != null) 'session_id': sessionId,
      if (eventId != null) 'event_id': eventId,
      if (timestamp != null) 'timestamp': timestamp,
      if (severityLevel != null) 'severity_level': severityLevel,
      if (alertType != null) 'alert_type': alertType,
      if (zoneIndex != null) 'zone_index': zoneIndex,
      if (title != null) 'title': title,
      if (message != null) 'message': message,
      if (suggestedAction != null) 'suggested_action': suggestedAction,
      if (flri != null) 'flri': flri,
      if (ptrMin != null) 'ptr_min': ptrMin,
      if (activityCode != null) 'activity_code': activityCode,
      if (acknowledged != null) 'acknowledged': acknowledged,
    });
  }

  AlertRecordsCompanion copyWith({
    Value<int>? id,
    Value<int?>? sessionId,
    Value<String>? eventId,
    Value<DateTime>? timestamp,
    Value<int>? severityLevel,
    Value<String>? alertType,
    Value<int?>? zoneIndex,
    Value<String>? title,
    Value<String>? message,
    Value<String>? suggestedAction,
    Value<double>? flri,
    Value<double>? ptrMin,
    Value<int>? activityCode,
    Value<bool>? acknowledged,
  }) {
    return AlertRecordsCompanion(
      id: id ?? this.id,
      sessionId: sessionId ?? this.sessionId,
      eventId: eventId ?? this.eventId,
      timestamp: timestamp ?? this.timestamp,
      severityLevel: severityLevel ?? this.severityLevel,
      alertType: alertType ?? this.alertType,
      zoneIndex: zoneIndex ?? this.zoneIndex,
      title: title ?? this.title,
      message: message ?? this.message,
      suggestedAction: suggestedAction ?? this.suggestedAction,
      flri: flri ?? this.flri,
      ptrMin: ptrMin ?? this.ptrMin,
      activityCode: activityCode ?? this.activityCode,
      acknowledged: acknowledged ?? this.acknowledged,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (sessionId.present) {
      map['session_id'] = Variable<int>(sessionId.value);
    }
    if (eventId.present) {
      map['event_id'] = Variable<String>(eventId.value);
    }
    if (timestamp.present) {
      map['timestamp'] = Variable<DateTime>(timestamp.value);
    }
    if (severityLevel.present) {
      map['severity_level'] = Variable<int>(severityLevel.value);
    }
    if (alertType.present) {
      map['alert_type'] = Variable<String>(alertType.value);
    }
    if (zoneIndex.present) {
      map['zone_index'] = Variable<int>(zoneIndex.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (message.present) {
      map['message'] = Variable<String>(message.value);
    }
    if (suggestedAction.present) {
      map['suggested_action'] = Variable<String>(suggestedAction.value);
    }
    if (flri.present) {
      map['flri'] = Variable<double>(flri.value);
    }
    if (ptrMin.present) {
      map['ptr_min'] = Variable<double>(ptrMin.value);
    }
    if (activityCode.present) {
      map['activity_code'] = Variable<int>(activityCode.value);
    }
    if (acknowledged.present) {
      map['acknowledged'] = Variable<bool>(acknowledged.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AlertRecordsCompanion(')
          ..write('id: $id, ')
          ..write('sessionId: $sessionId, ')
          ..write('eventId: $eventId, ')
          ..write('timestamp: $timestamp, ')
          ..write('severityLevel: $severityLevel, ')
          ..write('alertType: $alertType, ')
          ..write('zoneIndex: $zoneIndex, ')
          ..write('title: $title, ')
          ..write('message: $message, ')
          ..write('suggestedAction: $suggestedAction, ')
          ..write('flri: $flri, ')
          ..write('ptrMin: $ptrMin, ')
          ..write('activityCode: $activityCode, ')
          ..write('acknowledged: $acknowledged')
          ..write(')'))
        .toString();
  }
}

class $CalibrationRecordsTable extends CalibrationRecords
    with TableInfo<$CalibrationRecordsTable, CalibrationRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CalibrationRecordsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _calibratedAtMeta = const VerificationMeta(
    'calibratedAt',
  );
  @override
  late final GeneratedColumn<DateTime> calibratedAt = GeneratedColumn<DateTime>(
    'calibrated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _zeroOffsetsJsonMeta = const VerificationMeta(
    'zeroOffsetsJson',
  );
  @override
  late final GeneratedColumn<String> zeroOffsetsJson = GeneratedColumn<String>(
    'zero_offsets_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baselineBJsonMeta = const VerificationMeta(
    'baselineBJson',
  );
  @override
  late final GeneratedColumn<String> baselineBJson = GeneratedColumn<String>(
    'baseline_b_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _baselineTempCMeta = const VerificationMeta(
    'baselineTempC',
  );
  @override
  late final GeneratedColumn<double> baselineTempC = GeneratedColumn<double>(
    'baseline_temp_c',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _progressMeta = const VerificationMeta(
    'progress',
  );
  @override
  late final GeneratedColumn<double> progress = GeneratedColumn<double>(
    'progress',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unloadedFlagsJsonMeta = const VerificationMeta(
    'unloadedFlagsJson',
  );
  @override
  late final GeneratedColumn<String> unloadedFlagsJson =
      GeneratedColumn<String>(
        'unloaded_flags_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _standingProfileJsonMeta =
      const VerificationMeta('standingProfileJson');
  @override
  late final GeneratedColumn<String> standingProfileJson =
      GeneratedColumn<String>(
        'standing_profile_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      );
  static const VerificationMeta _isLeftFootMeta = const VerificationMeta(
    'isLeftFoot',
  );
  @override
  late final GeneratedColumn<bool> isLeftFoot = GeneratedColumn<bool>(
    'is_left_foot',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_left_foot" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    calibratedAt,
    zeroOffsetsJson,
    baselineBJson,
    baselineTempC,
    progress,
    unloadedFlagsJson,
    standingProfileJson,
    isLeftFoot,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'calibration_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<CalibrationRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('calibrated_at')) {
      context.handle(
        _calibratedAtMeta,
        calibratedAt.isAcceptableOrUnknown(
          data['calibrated_at']!,
          _calibratedAtMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_calibratedAtMeta);
    }
    if (data.containsKey('zero_offsets_json')) {
      context.handle(
        _zeroOffsetsJsonMeta,
        zeroOffsetsJson.isAcceptableOrUnknown(
          data['zero_offsets_json']!,
          _zeroOffsetsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_zeroOffsetsJsonMeta);
    }
    if (data.containsKey('baseline_b_json')) {
      context.handle(
        _baselineBJsonMeta,
        baselineBJson.isAcceptableOrUnknown(
          data['baseline_b_json']!,
          _baselineBJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baselineBJsonMeta);
    }
    if (data.containsKey('baseline_temp_c')) {
      context.handle(
        _baselineTempCMeta,
        baselineTempC.isAcceptableOrUnknown(
          data['baseline_temp_c']!,
          _baselineTempCMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_baselineTempCMeta);
    }
    if (data.containsKey('progress')) {
      context.handle(
        _progressMeta,
        progress.isAcceptableOrUnknown(data['progress']!, _progressMeta),
      );
    } else if (isInserting) {
      context.missing(_progressMeta);
    }
    if (data.containsKey('unloaded_flags_json')) {
      context.handle(
        _unloadedFlagsJsonMeta,
        unloadedFlagsJson.isAcceptableOrUnknown(
          data['unloaded_flags_json']!,
          _unloadedFlagsJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_unloadedFlagsJsonMeta);
    }
    if (data.containsKey('standing_profile_json')) {
      context.handle(
        _standingProfileJsonMeta,
        standingProfileJson.isAcceptableOrUnknown(
          data['standing_profile_json']!,
          _standingProfileJsonMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_standingProfileJsonMeta);
    }
    if (data.containsKey('is_left_foot')) {
      context.handle(
        _isLeftFootMeta,
        isLeftFoot.isAcceptableOrUnknown(
          data['is_left_foot']!,
          _isLeftFootMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CalibrationRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CalibrationRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      calibratedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}calibrated_at'],
      )!,
      zeroOffsetsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}zero_offsets_json'],
      )!,
      baselineBJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}baseline_b_json'],
      )!,
      baselineTempC: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}baseline_temp_c'],
      )!,
      progress: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}progress'],
      )!,
      unloadedFlagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unloaded_flags_json'],
      )!,
      standingProfileJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}standing_profile_json'],
      )!,
      isLeftFoot: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_left_foot'],
      )!,
    );
  }

  @override
  $CalibrationRecordsTable createAlias(String alias) {
    return $CalibrationRecordsTable(attachedDatabase, alias);
  }
}

class CalibrationRecord extends DataClass
    implements Insertable<CalibrationRecord> {
  final int id;
  final DateTime calibratedAt;
  final String zeroOffsetsJson;
  final String baselineBJson;
  final double baselineTempC;
  final double progress;
  final String unloadedFlagsJson;
  final String standingProfileJson;
  final bool isLeftFoot;
  const CalibrationRecord({
    required this.id,
    required this.calibratedAt,
    required this.zeroOffsetsJson,
    required this.baselineBJson,
    required this.baselineTempC,
    required this.progress,
    required this.unloadedFlagsJson,
    required this.standingProfileJson,
    required this.isLeftFoot,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['calibrated_at'] = Variable<DateTime>(calibratedAt);
    map['zero_offsets_json'] = Variable<String>(zeroOffsetsJson);
    map['baseline_b_json'] = Variable<String>(baselineBJson);
    map['baseline_temp_c'] = Variable<double>(baselineTempC);
    map['progress'] = Variable<double>(progress);
    map['unloaded_flags_json'] = Variable<String>(unloadedFlagsJson);
    map['standing_profile_json'] = Variable<String>(standingProfileJson);
    map['is_left_foot'] = Variable<bool>(isLeftFoot);
    return map;
  }

  CalibrationRecordsCompanion toCompanion(bool nullToAbsent) {
    return CalibrationRecordsCompanion(
      id: Value(id),
      calibratedAt: Value(calibratedAt),
      zeroOffsetsJson: Value(zeroOffsetsJson),
      baselineBJson: Value(baselineBJson),
      baselineTempC: Value(baselineTempC),
      progress: Value(progress),
      unloadedFlagsJson: Value(unloadedFlagsJson),
      standingProfileJson: Value(standingProfileJson),
      isLeftFoot: Value(isLeftFoot),
    );
  }

  factory CalibrationRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CalibrationRecord(
      id: serializer.fromJson<int>(json['id']),
      calibratedAt: serializer.fromJson<DateTime>(json['calibratedAt']),
      zeroOffsetsJson: serializer.fromJson<String>(json['zeroOffsetsJson']),
      baselineBJson: serializer.fromJson<String>(json['baselineBJson']),
      baselineTempC: serializer.fromJson<double>(json['baselineTempC']),
      progress: serializer.fromJson<double>(json['progress']),
      unloadedFlagsJson: serializer.fromJson<String>(json['unloadedFlagsJson']),
      standingProfileJson: serializer.fromJson<String>(
        json['standingProfileJson'],
      ),
      isLeftFoot: serializer.fromJson<bool>(json['isLeftFoot']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'calibratedAt': serializer.toJson<DateTime>(calibratedAt),
      'zeroOffsetsJson': serializer.toJson<String>(zeroOffsetsJson),
      'baselineBJson': serializer.toJson<String>(baselineBJson),
      'baselineTempC': serializer.toJson<double>(baselineTempC),
      'progress': serializer.toJson<double>(progress),
      'unloadedFlagsJson': serializer.toJson<String>(unloadedFlagsJson),
      'standingProfileJson': serializer.toJson<String>(standingProfileJson),
      'isLeftFoot': serializer.toJson<bool>(isLeftFoot),
    };
  }

  CalibrationRecord copyWith({
    int? id,
    DateTime? calibratedAt,
    String? zeroOffsetsJson,
    String? baselineBJson,
    double? baselineTempC,
    double? progress,
    String? unloadedFlagsJson,
    String? standingProfileJson,
    bool? isLeftFoot,
  }) => CalibrationRecord(
    id: id ?? this.id,
    calibratedAt: calibratedAt ?? this.calibratedAt,
    zeroOffsetsJson: zeroOffsetsJson ?? this.zeroOffsetsJson,
    baselineBJson: baselineBJson ?? this.baselineBJson,
    baselineTempC: baselineTempC ?? this.baselineTempC,
    progress: progress ?? this.progress,
    unloadedFlagsJson: unloadedFlagsJson ?? this.unloadedFlagsJson,
    standingProfileJson: standingProfileJson ?? this.standingProfileJson,
    isLeftFoot: isLeftFoot ?? this.isLeftFoot,
  );
  CalibrationRecord copyWithCompanion(CalibrationRecordsCompanion data) {
    return CalibrationRecord(
      id: data.id.present ? data.id.value : this.id,
      calibratedAt: data.calibratedAt.present
          ? data.calibratedAt.value
          : this.calibratedAt,
      zeroOffsetsJson: data.zeroOffsetsJson.present
          ? data.zeroOffsetsJson.value
          : this.zeroOffsetsJson,
      baselineBJson: data.baselineBJson.present
          ? data.baselineBJson.value
          : this.baselineBJson,
      baselineTempC: data.baselineTempC.present
          ? data.baselineTempC.value
          : this.baselineTempC,
      progress: data.progress.present ? data.progress.value : this.progress,
      unloadedFlagsJson: data.unloadedFlagsJson.present
          ? data.unloadedFlagsJson.value
          : this.unloadedFlagsJson,
      standingProfileJson: data.standingProfileJson.present
          ? data.standingProfileJson.value
          : this.standingProfileJson,
      isLeftFoot: data.isLeftFoot.present
          ? data.isLeftFoot.value
          : this.isLeftFoot,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CalibrationRecord(')
          ..write('id: $id, ')
          ..write('calibratedAt: $calibratedAt, ')
          ..write('zeroOffsetsJson: $zeroOffsetsJson, ')
          ..write('baselineBJson: $baselineBJson, ')
          ..write('baselineTempC: $baselineTempC, ')
          ..write('progress: $progress, ')
          ..write('unloadedFlagsJson: $unloadedFlagsJson, ')
          ..write('standingProfileJson: $standingProfileJson, ')
          ..write('isLeftFoot: $isLeftFoot')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    calibratedAt,
    zeroOffsetsJson,
    baselineBJson,
    baselineTempC,
    progress,
    unloadedFlagsJson,
    standingProfileJson,
    isLeftFoot,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CalibrationRecord &&
          other.id == this.id &&
          other.calibratedAt == this.calibratedAt &&
          other.zeroOffsetsJson == this.zeroOffsetsJson &&
          other.baselineBJson == this.baselineBJson &&
          other.baselineTempC == this.baselineTempC &&
          other.progress == this.progress &&
          other.unloadedFlagsJson == this.unloadedFlagsJson &&
          other.standingProfileJson == this.standingProfileJson &&
          other.isLeftFoot == this.isLeftFoot);
}

class CalibrationRecordsCompanion extends UpdateCompanion<CalibrationRecord> {
  final Value<int> id;
  final Value<DateTime> calibratedAt;
  final Value<String> zeroOffsetsJson;
  final Value<String> baselineBJson;
  final Value<double> baselineTempC;
  final Value<double> progress;
  final Value<String> unloadedFlagsJson;
  final Value<String> standingProfileJson;
  final Value<bool> isLeftFoot;
  const CalibrationRecordsCompanion({
    this.id = const Value.absent(),
    this.calibratedAt = const Value.absent(),
    this.zeroOffsetsJson = const Value.absent(),
    this.baselineBJson = const Value.absent(),
    this.baselineTempC = const Value.absent(),
    this.progress = const Value.absent(),
    this.unloadedFlagsJson = const Value.absent(),
    this.standingProfileJson = const Value.absent(),
    this.isLeftFoot = const Value.absent(),
  });
  CalibrationRecordsCompanion.insert({
    this.id = const Value.absent(),
    required DateTime calibratedAt,
    required String zeroOffsetsJson,
    required String baselineBJson,
    required double baselineTempC,
    required double progress,
    required String unloadedFlagsJson,
    required String standingProfileJson,
    this.isLeftFoot = const Value.absent(),
  }) : calibratedAt = Value(calibratedAt),
       zeroOffsetsJson = Value(zeroOffsetsJson),
       baselineBJson = Value(baselineBJson),
       baselineTempC = Value(baselineTempC),
       progress = Value(progress),
       unloadedFlagsJson = Value(unloadedFlagsJson),
       standingProfileJson = Value(standingProfileJson);
  static Insertable<CalibrationRecord> custom({
    Expression<int>? id,
    Expression<DateTime>? calibratedAt,
    Expression<String>? zeroOffsetsJson,
    Expression<String>? baselineBJson,
    Expression<double>? baselineTempC,
    Expression<double>? progress,
    Expression<String>? unloadedFlagsJson,
    Expression<String>? standingProfileJson,
    Expression<bool>? isLeftFoot,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (calibratedAt != null) 'calibrated_at': calibratedAt,
      if (zeroOffsetsJson != null) 'zero_offsets_json': zeroOffsetsJson,
      if (baselineBJson != null) 'baseline_b_json': baselineBJson,
      if (baselineTempC != null) 'baseline_temp_c': baselineTempC,
      if (progress != null) 'progress': progress,
      if (unloadedFlagsJson != null) 'unloaded_flags_json': unloadedFlagsJson,
      if (standingProfileJson != null)
        'standing_profile_json': standingProfileJson,
      if (isLeftFoot != null) 'is_left_foot': isLeftFoot,
    });
  }

  CalibrationRecordsCompanion copyWith({
    Value<int>? id,
    Value<DateTime>? calibratedAt,
    Value<String>? zeroOffsetsJson,
    Value<String>? baselineBJson,
    Value<double>? baselineTempC,
    Value<double>? progress,
    Value<String>? unloadedFlagsJson,
    Value<String>? standingProfileJson,
    Value<bool>? isLeftFoot,
  }) {
    return CalibrationRecordsCompanion(
      id: id ?? this.id,
      calibratedAt: calibratedAt ?? this.calibratedAt,
      zeroOffsetsJson: zeroOffsetsJson ?? this.zeroOffsetsJson,
      baselineBJson: baselineBJson ?? this.baselineBJson,
      baselineTempC: baselineTempC ?? this.baselineTempC,
      progress: progress ?? this.progress,
      unloadedFlagsJson: unloadedFlagsJson ?? this.unloadedFlagsJson,
      standingProfileJson: standingProfileJson ?? this.standingProfileJson,
      isLeftFoot: isLeftFoot ?? this.isLeftFoot,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (calibratedAt.present) {
      map['calibrated_at'] = Variable<DateTime>(calibratedAt.value);
    }
    if (zeroOffsetsJson.present) {
      map['zero_offsets_json'] = Variable<String>(zeroOffsetsJson.value);
    }
    if (baselineBJson.present) {
      map['baseline_b_json'] = Variable<String>(baselineBJson.value);
    }
    if (baselineTempC.present) {
      map['baseline_temp_c'] = Variable<double>(baselineTempC.value);
    }
    if (progress.present) {
      map['progress'] = Variable<double>(progress.value);
    }
    if (unloadedFlagsJson.present) {
      map['unloaded_flags_json'] = Variable<String>(unloadedFlagsJson.value);
    }
    if (standingProfileJson.present) {
      map['standing_profile_json'] = Variable<String>(
        standingProfileJson.value,
      );
    }
    if (isLeftFoot.present) {
      map['is_left_foot'] = Variable<bool>(isLeftFoot.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CalibrationRecordsCompanion(')
          ..write('id: $id, ')
          ..write('calibratedAt: $calibratedAt, ')
          ..write('zeroOffsetsJson: $zeroOffsetsJson, ')
          ..write('baselineBJson: $baselineBJson, ')
          ..write('baselineTempC: $baselineTempC, ')
          ..write('progress: $progress, ')
          ..write('unloadedFlagsJson: $unloadedFlagsJson, ')
          ..write('standingProfileJson: $standingProfileJson, ')
          ..write('isLeftFoot: $isLeftFoot')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $SessionsTable sessions = $SessionsTable(this);
  late final $TelemetrySamplesTable telemetrySamples = $TelemetrySamplesTable(
    this,
  );
  late final $AlertRecordsTable alertRecords = $AlertRecordsTable(this);
  late final $CalibrationRecordsTable calibrationRecords =
      $CalibrationRecordsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    sessions,
    telemetrySamples,
    alertRecords,
    calibrationRecords,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('telemetry_samples', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'sessions',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('alert_records', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$SessionsTableCreateCompanionBuilder =
    SessionsCompanion Function({
      Value<int> id,
      required DateTime startTime,
      Value<DateTime?> endTime,
      required String transportKind,
      required String deviceName,
      Value<bool> isLeftFoot,
      Value<bool> isReplay,
      Value<int> totalSteps,
    });
typedef $$SessionsTableUpdateCompanionBuilder =
    SessionsCompanion Function({
      Value<int> id,
      Value<DateTime> startTime,
      Value<DateTime?> endTime,
      Value<String> transportKind,
      Value<String> deviceName,
      Value<bool> isLeftFoot,
      Value<bool> isReplay,
      Value<int> totalSteps,
    });

final class $$SessionsTableReferences
    extends BaseReferences<_$AppDatabase, $SessionsTable, Session> {
  $$SessionsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TelemetrySamplesTable, List<TelemetrySample>>
  _telemetrySamplesRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.telemetrySamples,
    aliasName: 'sessions__id__telemetry_samples__session_id',
  );

  $$TelemetrySamplesTableProcessedTableManager get telemetrySamplesRefs {
    final manager = $$TelemetrySamplesTableTableManager(
      $_db,
      $_db.telemetrySamples,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _telemetrySamplesRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$AlertRecordsTable, List<AlertRecord>>
  _alertRecordsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.alertRecords,
    aliasName: 'sessions__id__alert_records__session_id',
  );

  $$AlertRecordsTableProcessedTableManager get alertRecordsRefs {
    final manager = $$AlertRecordsTableTableManager(
      $_db,
      $_db.alertRecords,
    ).filter((f) => f.sessionId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_alertRecordsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SessionsTableFilterComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableFilterComposer({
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

  ColumnFilters<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get transportKind => $composableBuilder(
    column: $table.transportKind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLeftFoot => $composableBuilder(
    column: $table.isLeftFoot,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isReplay => $composableBuilder(
    column: $table.isReplay,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get totalSteps => $composableBuilder(
    column: $table.totalSteps,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> telemetrySamplesRefs(
    Expression<bool> Function($$TelemetrySamplesTableFilterComposer f) f,
  ) {
    final $$TelemetrySamplesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.telemetrySamples,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TelemetrySamplesTableFilterComposer(
            $db: $db,
            $table: $db.telemetrySamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> alertRecordsRefs(
    Expression<bool> Function($$AlertRecordsTableFilterComposer f) f,
  ) {
    final $$AlertRecordsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertRecords,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertRecordsTableFilterComposer(
            $db: $db,
            $table: $db.alertRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get startTime => $composableBuilder(
    column: $table.startTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get endTime => $composableBuilder(
    column: $table.endTime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get transportKind => $composableBuilder(
    column: $table.transportKind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLeftFoot => $composableBuilder(
    column: $table.isLeftFoot,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isReplay => $composableBuilder(
    column: $table.isReplay,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get totalSteps => $composableBuilder(
    column: $table.totalSteps,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SessionsTable> {
  $$SessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get startTime =>
      $composableBuilder(column: $table.startTime, builder: (column) => column);

  GeneratedColumn<DateTime> get endTime =>
      $composableBuilder(column: $table.endTime, builder: (column) => column);

  GeneratedColumn<String> get transportKind => $composableBuilder(
    column: $table.transportKind,
    builder: (column) => column,
  );

  GeneratedColumn<String> get deviceName => $composableBuilder(
    column: $table.deviceName,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLeftFoot => $composableBuilder(
    column: $table.isLeftFoot,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isReplay =>
      $composableBuilder(column: $table.isReplay, builder: (column) => column);

  GeneratedColumn<int> get totalSteps => $composableBuilder(
    column: $table.totalSteps,
    builder: (column) => column,
  );

  Expression<T> telemetrySamplesRefs<T extends Object>(
    Expression<T> Function($$TelemetrySamplesTableAnnotationComposer a) f,
  ) {
    final $$TelemetrySamplesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.telemetrySamples,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TelemetrySamplesTableAnnotationComposer(
            $db: $db,
            $table: $db.telemetrySamples,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> alertRecordsRefs<T extends Object>(
    Expression<T> Function($$AlertRecordsTableAnnotationComposer a) f,
  ) {
    final $$AlertRecordsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.alertRecords,
      getReferencedColumn: (t) => t.sessionId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AlertRecordsTableAnnotationComposer(
            $db: $db,
            $table: $db.alertRecords,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SessionsTable,
          Session,
          $$SessionsTableFilterComposer,
          $$SessionsTableOrderingComposer,
          $$SessionsTableAnnotationComposer,
          $$SessionsTableCreateCompanionBuilder,
          $$SessionsTableUpdateCompanionBuilder,
          (Session, $$SessionsTableReferences),
          Session,
          PrefetchHooks Function({
            bool telemetrySamplesRefs,
            bool alertRecordsRefs,
          })
        > {
  $$SessionsTableTableManager(_$AppDatabase db, $SessionsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> startTime = const Value.absent(),
                Value<DateTime?> endTime = const Value.absent(),
                Value<String> transportKind = const Value.absent(),
                Value<String> deviceName = const Value.absent(),
                Value<bool> isLeftFoot = const Value.absent(),
                Value<bool> isReplay = const Value.absent(),
                Value<int> totalSteps = const Value.absent(),
              }) => SessionsCompanion(
                id: id,
                startTime: startTime,
                endTime: endTime,
                transportKind: transportKind,
                deviceName: deviceName,
                isLeftFoot: isLeftFoot,
                isReplay: isReplay,
                totalSteps: totalSteps,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime startTime,
                Value<DateTime?> endTime = const Value.absent(),
                required String transportKind,
                required String deviceName,
                Value<bool> isLeftFoot = const Value.absent(),
                Value<bool> isReplay = const Value.absent(),
                Value<int> totalSteps = const Value.absent(),
              }) => SessionsCompanion.insert(
                id: id,
                startTime: startTime,
                endTime: endTime,
                transportKind: transportKind,
                deviceName: deviceName,
                isLeftFoot: isLeftFoot,
                isReplay: isReplay,
                totalSteps: totalSteps,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$SessionsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({telemetrySamplesRefs = false, alertRecordsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (telemetrySamplesRefs) db.telemetrySamples,
                    if (alertRecordsRefs) db.alertRecords,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (telemetrySamplesRefs)
                        await $_getPrefetchedData<
                          Session,
                          $SessionsTable,
                          TelemetrySample
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._telemetrySamplesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).telemetrySamplesRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (alertRecordsRefs)
                        await $_getPrefetchedData<
                          Session,
                          $SessionsTable,
                          AlertRecord
                        >(
                          currentTable: table,
                          referencedTable: $$SessionsTableReferences
                              ._alertRecordsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$SessionsTableReferences(
                                db,
                                table,
                                p0,
                              ).alertRecordsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.sessionId == item.id,
                              ),
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$SessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SessionsTable,
      Session,
      $$SessionsTableFilterComposer,
      $$SessionsTableOrderingComposer,
      $$SessionsTableAnnotationComposer,
      $$SessionsTableCreateCompanionBuilder,
      $$SessionsTableUpdateCompanionBuilder,
      (Session, $$SessionsTableReferences),
      Session,
      PrefetchHooks Function({bool telemetrySamplesRefs, bool alertRecordsRefs})
    >;
typedef $$TelemetrySamplesTableCreateCompanionBuilder =
    TelemetrySamplesCompanion Function({
      Value<int> id,
      required int sessionId,
      required DateTime timestamp,
      required String sMeanJson,
      required String sMaxJson,
      required String uJson,
      required String rhoJson,
      required String armJson,
      required String pei60Json,
      required String sbJson,
      required String priJson,
      required double flri,
      required double ptrMin,
      required double tempC,
      required int wet,
      required int activityCode,
      required double copX,
      required double copY,
      required double cadenceSpm,
    });
typedef $$TelemetrySamplesTableUpdateCompanionBuilder =
    TelemetrySamplesCompanion Function({
      Value<int> id,
      Value<int> sessionId,
      Value<DateTime> timestamp,
      Value<String> sMeanJson,
      Value<String> sMaxJson,
      Value<String> uJson,
      Value<String> rhoJson,
      Value<String> armJson,
      Value<String> pei60Json,
      Value<String> sbJson,
      Value<String> priJson,
      Value<double> flri,
      Value<double> ptrMin,
      Value<double> tempC,
      Value<int> wet,
      Value<int> activityCode,
      Value<double> copX,
      Value<double> copY,
      Value<double> cadenceSpm,
    });

final class $$TelemetrySamplesTableReferences
    extends
        BaseReferences<_$AppDatabase, $TelemetrySamplesTable, TelemetrySample> {
  $$TelemetrySamplesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('telemetry_samples__session_id__sessions__id');

  $$SessionsTableProcessedTableManager get sessionId {
    final $_column = $_itemColumn<int>('session_id')!;

    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TelemetrySamplesTableFilterComposer
    extends Composer<_$AppDatabase, $TelemetrySamplesTable> {
  $$TelemetrySamplesTableFilterComposer({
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

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sMeanJson => $composableBuilder(
    column: $table.sMeanJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sMaxJson => $composableBuilder(
    column: $table.sMaxJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get uJson => $composableBuilder(
    column: $table.uJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get rhoJson => $composableBuilder(
    column: $table.rhoJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get armJson => $composableBuilder(
    column: $table.armJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pei60Json => $composableBuilder(
    column: $table.pei60Json,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sbJson => $composableBuilder(
    column: $table.sbJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get priJson => $composableBuilder(
    column: $table.priJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get flri => $composableBuilder(
    column: $table.flri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ptrMin => $composableBuilder(
    column: $table.ptrMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get tempC => $composableBuilder(
    column: $table.tempC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wet => $composableBuilder(
    column: $table.wet,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get copX => $composableBuilder(
    column: $table.copX,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get copY => $composableBuilder(
    column: $table.copY,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get cadenceSpm => $composableBuilder(
    column: $table.cadenceSpm,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TelemetrySamplesTableOrderingComposer
    extends Composer<_$AppDatabase, $TelemetrySamplesTable> {
  $$TelemetrySamplesTableOrderingComposer({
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

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sMeanJson => $composableBuilder(
    column: $table.sMeanJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sMaxJson => $composableBuilder(
    column: $table.sMaxJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get uJson => $composableBuilder(
    column: $table.uJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get rhoJson => $composableBuilder(
    column: $table.rhoJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get armJson => $composableBuilder(
    column: $table.armJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pei60Json => $composableBuilder(
    column: $table.pei60Json,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sbJson => $composableBuilder(
    column: $table.sbJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get priJson => $composableBuilder(
    column: $table.priJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get flri => $composableBuilder(
    column: $table.flri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ptrMin => $composableBuilder(
    column: $table.ptrMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get tempC => $composableBuilder(
    column: $table.tempC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wet => $composableBuilder(
    column: $table.wet,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get copX => $composableBuilder(
    column: $table.copX,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get copY => $composableBuilder(
    column: $table.copY,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get cadenceSpm => $composableBuilder(
    column: $table.cadenceSpm,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TelemetrySamplesTableAnnotationComposer
    extends Composer<_$AppDatabase, $TelemetrySamplesTable> {
  $$TelemetrySamplesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<String> get sMeanJson =>
      $composableBuilder(column: $table.sMeanJson, builder: (column) => column);

  GeneratedColumn<String> get sMaxJson =>
      $composableBuilder(column: $table.sMaxJson, builder: (column) => column);

  GeneratedColumn<String> get uJson =>
      $composableBuilder(column: $table.uJson, builder: (column) => column);

  GeneratedColumn<String> get rhoJson =>
      $composableBuilder(column: $table.rhoJson, builder: (column) => column);

  GeneratedColumn<String> get armJson =>
      $composableBuilder(column: $table.armJson, builder: (column) => column);

  GeneratedColumn<String> get pei60Json =>
      $composableBuilder(column: $table.pei60Json, builder: (column) => column);

  GeneratedColumn<String> get sbJson =>
      $composableBuilder(column: $table.sbJson, builder: (column) => column);

  GeneratedColumn<String> get priJson =>
      $composableBuilder(column: $table.priJson, builder: (column) => column);

  GeneratedColumn<double> get flri =>
      $composableBuilder(column: $table.flri, builder: (column) => column);

  GeneratedColumn<double> get ptrMin =>
      $composableBuilder(column: $table.ptrMin, builder: (column) => column);

  GeneratedColumn<double> get tempC =>
      $composableBuilder(column: $table.tempC, builder: (column) => column);

  GeneratedColumn<int> get wet =>
      $composableBuilder(column: $table.wet, builder: (column) => column);

  GeneratedColumn<int> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => column,
  );

  GeneratedColumn<double> get copX =>
      $composableBuilder(column: $table.copX, builder: (column) => column);

  GeneratedColumn<double> get copY =>
      $composableBuilder(column: $table.copY, builder: (column) => column);

  GeneratedColumn<double> get cadenceSpm => $composableBuilder(
    column: $table.cadenceSpm,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TelemetrySamplesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $TelemetrySamplesTable,
          TelemetrySample,
          $$TelemetrySamplesTableFilterComposer,
          $$TelemetrySamplesTableOrderingComposer,
          $$TelemetrySamplesTableAnnotationComposer,
          $$TelemetrySamplesTableCreateCompanionBuilder,
          $$TelemetrySamplesTableUpdateCompanionBuilder,
          (TelemetrySample, $$TelemetrySamplesTableReferences),
          TelemetrySample,
          PrefetchHooks Function({bool sessionId})
        > {
  $$TelemetrySamplesTableTableManager(
    _$AppDatabase db,
    $TelemetrySamplesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TelemetrySamplesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TelemetrySamplesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TelemetrySamplesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> sessionId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<String> sMeanJson = const Value.absent(),
                Value<String> sMaxJson = const Value.absent(),
                Value<String> uJson = const Value.absent(),
                Value<String> rhoJson = const Value.absent(),
                Value<String> armJson = const Value.absent(),
                Value<String> pei60Json = const Value.absent(),
                Value<String> sbJson = const Value.absent(),
                Value<String> priJson = const Value.absent(),
                Value<double> flri = const Value.absent(),
                Value<double> ptrMin = const Value.absent(),
                Value<double> tempC = const Value.absent(),
                Value<int> wet = const Value.absent(),
                Value<int> activityCode = const Value.absent(),
                Value<double> copX = const Value.absent(),
                Value<double> copY = const Value.absent(),
                Value<double> cadenceSpm = const Value.absent(),
              }) => TelemetrySamplesCompanion(
                id: id,
                sessionId: sessionId,
                timestamp: timestamp,
                sMeanJson: sMeanJson,
                sMaxJson: sMaxJson,
                uJson: uJson,
                rhoJson: rhoJson,
                armJson: armJson,
                pei60Json: pei60Json,
                sbJson: sbJson,
                priJson: priJson,
                flri: flri,
                ptrMin: ptrMin,
                tempC: tempC,
                wet: wet,
                activityCode: activityCode,
                copX: copX,
                copY: copY,
                cadenceSpm: cadenceSpm,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int sessionId,
                required DateTime timestamp,
                required String sMeanJson,
                required String sMaxJson,
                required String uJson,
                required String rhoJson,
                required String armJson,
                required String pei60Json,
                required String sbJson,
                required String priJson,
                required double flri,
                required double ptrMin,
                required double tempC,
                required int wet,
                required int activityCode,
                required double copX,
                required double copY,
                required double cadenceSpm,
              }) => TelemetrySamplesCompanion.insert(
                id: id,
                sessionId: sessionId,
                timestamp: timestamp,
                sMeanJson: sMeanJson,
                sMaxJson: sMaxJson,
                uJson: uJson,
                rhoJson: rhoJson,
                armJson: armJson,
                pei60Json: pei60Json,
                sbJson: sbJson,
                priJson: priJson,
                flri: flri,
                ptrMin: ptrMin,
                tempC: tempC,
                wet: wet,
                activityCode: activityCode,
                copX: copX,
                copY: copY,
                cadenceSpm: cadenceSpm,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$TelemetrySamplesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable:
                                    $$TelemetrySamplesTableReferences
                                        ._sessionIdTable(db),
                                referencedColumn:
                                    $$TelemetrySamplesTableReferences
                                        ._sessionIdTable(db)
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

typedef $$TelemetrySamplesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $TelemetrySamplesTable,
      TelemetrySample,
      $$TelemetrySamplesTableFilterComposer,
      $$TelemetrySamplesTableOrderingComposer,
      $$TelemetrySamplesTableAnnotationComposer,
      $$TelemetrySamplesTableCreateCompanionBuilder,
      $$TelemetrySamplesTableUpdateCompanionBuilder,
      (TelemetrySample, $$TelemetrySamplesTableReferences),
      TelemetrySample,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$AlertRecordsTableCreateCompanionBuilder =
    AlertRecordsCompanion Function({
      Value<int> id,
      Value<int?> sessionId,
      required String eventId,
      required DateTime timestamp,
      required int severityLevel,
      required String alertType,
      Value<int?> zoneIndex,
      required String title,
      required String message,
      required String suggestedAction,
      required double flri,
      required double ptrMin,
      required int activityCode,
      Value<bool> acknowledged,
    });
typedef $$AlertRecordsTableUpdateCompanionBuilder =
    AlertRecordsCompanion Function({
      Value<int> id,
      Value<int?> sessionId,
      Value<String> eventId,
      Value<DateTime> timestamp,
      Value<int> severityLevel,
      Value<String> alertType,
      Value<int?> zoneIndex,
      Value<String> title,
      Value<String> message,
      Value<String> suggestedAction,
      Value<double> flri,
      Value<double> ptrMin,
      Value<int> activityCode,
      Value<bool> acknowledged,
    });

final class $$AlertRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $AlertRecordsTable, AlertRecord> {
  $$AlertRecordsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $SessionsTable _sessionIdTable(_$AppDatabase db) =>
      db.sessions.createAlias('alert_records__session_id__sessions__id');

  $$SessionsTableProcessedTableManager? get sessionId {
    final $_column = $_itemColumn<int>('session_id');
    if ($_column == null) return null;
    final manager = $$SessionsTableTableManager(
      $_db,
      $_db.sessions,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_sessionIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$AlertRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableFilterComposer({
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

  ColumnFilters<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get severityLevel => $composableBuilder(
    column: $table.severityLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get zoneIndex => $composableBuilder(
    column: $table.zoneIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get suggestedAction => $composableBuilder(
    column: $table.suggestedAction,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get flri => $composableBuilder(
    column: $table.flri,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ptrMin => $composableBuilder(
    column: $table.ptrMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => ColumnFilters(column),
  );

  $$SessionsTableFilterComposer get sessionId {
    final $$SessionsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableFilterComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableOrderingComposer({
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

  ColumnOrderings<String> get eventId => $composableBuilder(
    column: $table.eventId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get timestamp => $composableBuilder(
    column: $table.timestamp,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get severityLevel => $composableBuilder(
    column: $table.severityLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get alertType => $composableBuilder(
    column: $table.alertType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get zoneIndex => $composableBuilder(
    column: $table.zoneIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get message => $composableBuilder(
    column: $table.message,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get suggestedAction => $composableBuilder(
    column: $table.suggestedAction,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get flri => $composableBuilder(
    column: $table.flri,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ptrMin => $composableBuilder(
    column: $table.ptrMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => ColumnOrderings(column),
  );

  $$SessionsTableOrderingComposer get sessionId {
    final $$SessionsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableOrderingComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AlertRecordsTable> {
  $$AlertRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get eventId =>
      $composableBuilder(column: $table.eventId, builder: (column) => column);

  GeneratedColumn<DateTime> get timestamp =>
      $composableBuilder(column: $table.timestamp, builder: (column) => column);

  GeneratedColumn<int> get severityLevel => $composableBuilder(
    column: $table.severityLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get alertType =>
      $composableBuilder(column: $table.alertType, builder: (column) => column);

  GeneratedColumn<int> get zoneIndex =>
      $composableBuilder(column: $table.zoneIndex, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get message =>
      $composableBuilder(column: $table.message, builder: (column) => column);

  GeneratedColumn<String> get suggestedAction => $composableBuilder(
    column: $table.suggestedAction,
    builder: (column) => column,
  );

  GeneratedColumn<double> get flri =>
      $composableBuilder(column: $table.flri, builder: (column) => column);

  GeneratedColumn<double> get ptrMin =>
      $composableBuilder(column: $table.ptrMin, builder: (column) => column);

  GeneratedColumn<int> get activityCode => $composableBuilder(
    column: $table.activityCode,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get acknowledged => $composableBuilder(
    column: $table.acknowledged,
    builder: (column) => column,
  );

  $$SessionsTableAnnotationComposer get sessionId {
    final $$SessionsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.sessionId,
      referencedTable: $db.sessions,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SessionsTableAnnotationComposer(
            $db: $db,
            $table: $db.sessions,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AlertRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AlertRecordsTable,
          AlertRecord,
          $$AlertRecordsTableFilterComposer,
          $$AlertRecordsTableOrderingComposer,
          $$AlertRecordsTableAnnotationComposer,
          $$AlertRecordsTableCreateCompanionBuilder,
          $$AlertRecordsTableUpdateCompanionBuilder,
          (AlertRecord, $$AlertRecordsTableReferences),
          AlertRecord,
          PrefetchHooks Function({bool sessionId})
        > {
  $$AlertRecordsTableTableManager(_$AppDatabase db, $AlertRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AlertRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AlertRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AlertRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
                Value<String> eventId = const Value.absent(),
                Value<DateTime> timestamp = const Value.absent(),
                Value<int> severityLevel = const Value.absent(),
                Value<String> alertType = const Value.absent(),
                Value<int?> zoneIndex = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> message = const Value.absent(),
                Value<String> suggestedAction = const Value.absent(),
                Value<double> flri = const Value.absent(),
                Value<double> ptrMin = const Value.absent(),
                Value<int> activityCode = const Value.absent(),
                Value<bool> acknowledged = const Value.absent(),
              }) => AlertRecordsCompanion(
                id: id,
                sessionId: sessionId,
                eventId: eventId,
                timestamp: timestamp,
                severityLevel: severityLevel,
                alertType: alertType,
                zoneIndex: zoneIndex,
                title: title,
                message: message,
                suggestedAction: suggestedAction,
                flri: flri,
                ptrMin: ptrMin,
                activityCode: activityCode,
                acknowledged: acknowledged,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> sessionId = const Value.absent(),
                required String eventId,
                required DateTime timestamp,
                required int severityLevel,
                required String alertType,
                Value<int?> zoneIndex = const Value.absent(),
                required String title,
                required String message,
                required String suggestedAction,
                required double flri,
                required double ptrMin,
                required int activityCode,
                Value<bool> acknowledged = const Value.absent(),
              }) => AlertRecordsCompanion.insert(
                id: id,
                sessionId: sessionId,
                eventId: eventId,
                timestamp: timestamp,
                severityLevel: severityLevel,
                alertType: alertType,
                zoneIndex: zoneIndex,
                title: title,
                message: message,
                suggestedAction: suggestedAction,
                flri: flri,
                ptrMin: ptrMin,
                activityCode: activityCode,
                acknowledged: acknowledged,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$AlertRecordsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({sessionId = false}) {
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
                    if (sessionId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.sessionId,
                                referencedTable: $$AlertRecordsTableReferences
                                    ._sessionIdTable(db),
                                referencedColumn: $$AlertRecordsTableReferences
                                    ._sessionIdTable(db)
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

typedef $$AlertRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AlertRecordsTable,
      AlertRecord,
      $$AlertRecordsTableFilterComposer,
      $$AlertRecordsTableOrderingComposer,
      $$AlertRecordsTableAnnotationComposer,
      $$AlertRecordsTableCreateCompanionBuilder,
      $$AlertRecordsTableUpdateCompanionBuilder,
      (AlertRecord, $$AlertRecordsTableReferences),
      AlertRecord,
      PrefetchHooks Function({bool sessionId})
    >;
typedef $$CalibrationRecordsTableCreateCompanionBuilder =
    CalibrationRecordsCompanion Function({
      Value<int> id,
      required DateTime calibratedAt,
      required String zeroOffsetsJson,
      required String baselineBJson,
      required double baselineTempC,
      required double progress,
      required String unloadedFlagsJson,
      required String standingProfileJson,
      Value<bool> isLeftFoot,
    });
typedef $$CalibrationRecordsTableUpdateCompanionBuilder =
    CalibrationRecordsCompanion Function({
      Value<int> id,
      Value<DateTime> calibratedAt,
      Value<String> zeroOffsetsJson,
      Value<String> baselineBJson,
      Value<double> baselineTempC,
      Value<double> progress,
      Value<String> unloadedFlagsJson,
      Value<String> standingProfileJson,
      Value<bool> isLeftFoot,
    });

class $$CalibrationRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $CalibrationRecordsTable> {
  $$CalibrationRecordsTableFilterComposer({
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

  ColumnFilters<DateTime> get calibratedAt => $composableBuilder(
    column: $table.calibratedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get zeroOffsetsJson => $composableBuilder(
    column: $table.zeroOffsetsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get baselineBJson => $composableBuilder(
    column: $table.baselineBJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get baselineTempC => $composableBuilder(
    column: $table.baselineTempC,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unloadedFlagsJson => $composableBuilder(
    column: $table.unloadedFlagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get standingProfileJson => $composableBuilder(
    column: $table.standingProfileJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isLeftFoot => $composableBuilder(
    column: $table.isLeftFoot,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CalibrationRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $CalibrationRecordsTable> {
  $$CalibrationRecordsTableOrderingComposer({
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

  ColumnOrderings<DateTime> get calibratedAt => $composableBuilder(
    column: $table.calibratedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get zeroOffsetsJson => $composableBuilder(
    column: $table.zeroOffsetsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get baselineBJson => $composableBuilder(
    column: $table.baselineBJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get baselineTempC => $composableBuilder(
    column: $table.baselineTempC,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get progress => $composableBuilder(
    column: $table.progress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unloadedFlagsJson => $composableBuilder(
    column: $table.unloadedFlagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get standingProfileJson => $composableBuilder(
    column: $table.standingProfileJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isLeftFoot => $composableBuilder(
    column: $table.isLeftFoot,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CalibrationRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CalibrationRecordsTable> {
  $$CalibrationRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<DateTime> get calibratedAt => $composableBuilder(
    column: $table.calibratedAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get zeroOffsetsJson => $composableBuilder(
    column: $table.zeroOffsetsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get baselineBJson => $composableBuilder(
    column: $table.baselineBJson,
    builder: (column) => column,
  );

  GeneratedColumn<double> get baselineTempC => $composableBuilder(
    column: $table.baselineTempC,
    builder: (column) => column,
  );

  GeneratedColumn<double> get progress =>
      $composableBuilder(column: $table.progress, builder: (column) => column);

  GeneratedColumn<String> get unloadedFlagsJson => $composableBuilder(
    column: $table.unloadedFlagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get standingProfileJson => $composableBuilder(
    column: $table.standingProfileJson,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isLeftFoot => $composableBuilder(
    column: $table.isLeftFoot,
    builder: (column) => column,
  );
}

class $$CalibrationRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CalibrationRecordsTable,
          CalibrationRecord,
          $$CalibrationRecordsTableFilterComposer,
          $$CalibrationRecordsTableOrderingComposer,
          $$CalibrationRecordsTableAnnotationComposer,
          $$CalibrationRecordsTableCreateCompanionBuilder,
          $$CalibrationRecordsTableUpdateCompanionBuilder,
          (
            CalibrationRecord,
            BaseReferences<
              _$AppDatabase,
              $CalibrationRecordsTable,
              CalibrationRecord
            >,
          ),
          CalibrationRecord,
          PrefetchHooks Function()
        > {
  $$CalibrationRecordsTableTableManager(
    _$AppDatabase db,
    $CalibrationRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CalibrationRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CalibrationRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CalibrationRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<DateTime> calibratedAt = const Value.absent(),
                Value<String> zeroOffsetsJson = const Value.absent(),
                Value<String> baselineBJson = const Value.absent(),
                Value<double> baselineTempC = const Value.absent(),
                Value<double> progress = const Value.absent(),
                Value<String> unloadedFlagsJson = const Value.absent(),
                Value<String> standingProfileJson = const Value.absent(),
                Value<bool> isLeftFoot = const Value.absent(),
              }) => CalibrationRecordsCompanion(
                id: id,
                calibratedAt: calibratedAt,
                zeroOffsetsJson: zeroOffsetsJson,
                baselineBJson: baselineBJson,
                baselineTempC: baselineTempC,
                progress: progress,
                unloadedFlagsJson: unloadedFlagsJson,
                standingProfileJson: standingProfileJson,
                isLeftFoot: isLeftFoot,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required DateTime calibratedAt,
                required String zeroOffsetsJson,
                required String baselineBJson,
                required double baselineTempC,
                required double progress,
                required String unloadedFlagsJson,
                required String standingProfileJson,
                Value<bool> isLeftFoot = const Value.absent(),
              }) => CalibrationRecordsCompanion.insert(
                id: id,
                calibratedAt: calibratedAt,
                zeroOffsetsJson: zeroOffsetsJson,
                baselineBJson: baselineBJson,
                baselineTempC: baselineTempC,
                progress: progress,
                unloadedFlagsJson: unloadedFlagsJson,
                standingProfileJson: standingProfileJson,
                isLeftFoot: isLeftFoot,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CalibrationRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CalibrationRecordsTable,
      CalibrationRecord,
      $$CalibrationRecordsTableFilterComposer,
      $$CalibrationRecordsTableOrderingComposer,
      $$CalibrationRecordsTableAnnotationComposer,
      $$CalibrationRecordsTableCreateCompanionBuilder,
      $$CalibrationRecordsTableUpdateCompanionBuilder,
      (
        CalibrationRecord,
        BaseReferences<
          _$AppDatabase,
          $CalibrationRecordsTable,
          CalibrationRecord
        >,
      ),
      CalibrationRecord,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$SessionsTableTableManager get sessions =>
      $$SessionsTableTableManager(_db, _db.sessions);
  $$TelemetrySamplesTableTableManager get telemetrySamples =>
      $$TelemetrySamplesTableTableManager(_db, _db.telemetrySamples);
  $$AlertRecordsTableTableManager get alertRecords =>
      $$AlertRecordsTableTableManager(_db, _db.alertRecords);
  $$CalibrationRecordsTableTableManager get calibrationRecords =>
      $$CalibrationRecordsTableTableManager(_db, _db.calibrationRecords);
}
