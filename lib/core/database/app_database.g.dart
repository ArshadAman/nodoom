// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $RestrictedAppsTable extends RestrictedApps
    with TableInfo<$RestrictedAppsTable, RestrictedApp> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestrictedAppsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _appNameMeta = const VerificationMeta(
    'appName',
  );
  @override
  late final GeneratedColumn<String> appName = GeneratedColumn<String>(
    'app_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _iconBytesMeta = const VerificationMeta(
    'iconBytes',
  );
  @override
  late final GeneratedColumn<Uint8List> iconBytes = GeneratedColumn<Uint8List>(
    'icon_bytes',
    aliasedName,
    true,
    type: DriftSqlType.blob,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyLimitMinutesMeta = const VerificationMeta(
    'dailyLimitMinutes',
  );
  @override
  late final GeneratedColumn<int> dailyLimitMinutes = GeneratedColumn<int>(
    'daily_limit_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(45),
  );
  static const VerificationMeta _isEnabledMeta = const VerificationMeta(
    'isEnabled',
  );
  @override
  late final GeneratedColumn<bool> isEnabled = GeneratedColumn<bool>(
    'is_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    packageName,
    appName,
    iconBytes,
    dailyLimitMinutes,
    isEnabled,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restricted_apps';
  @override
  VerificationContext validateIntegrity(
    Insertable<RestrictedApp> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('app_name')) {
      context.handle(
        _appNameMeta,
        appName.isAcceptableOrUnknown(data['app_name']!, _appNameMeta),
      );
    } else if (isInserting) {
      context.missing(_appNameMeta);
    }
    if (data.containsKey('icon_bytes')) {
      context.handle(
        _iconBytesMeta,
        iconBytes.isAcceptableOrUnknown(data['icon_bytes']!, _iconBytesMeta),
      );
    }
    if (data.containsKey('daily_limit_minutes')) {
      context.handle(
        _dailyLimitMinutesMeta,
        dailyLimitMinutes.isAcceptableOrUnknown(
          data['daily_limit_minutes']!,
          _dailyLimitMinutesMeta,
        ),
      );
    }
    if (data.containsKey('is_enabled')) {
      context.handle(
        _isEnabledMeta,
        isEnabled.isAcceptableOrUnknown(data['is_enabled']!, _isEnabledMeta),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {packageName};
  @override
  RestrictedApp map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return RestrictedApp(
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      appName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}app_name'],
      )!,
      iconBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}icon_bytes'],
      ),
      dailyLimitMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_limit_minutes'],
      )!,
      isEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_enabled'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $RestrictedAppsTable createAlias(String alias) {
    return $RestrictedAppsTable(attachedDatabase, alias);
  }
}

class RestrictedApp extends DataClass implements Insertable<RestrictedApp> {
  final String packageName;
  final String appName;
  final Uint8List? iconBytes;
  final int dailyLimitMinutes;
  final bool isEnabled;
  final DateTime createdAt;
  const RestrictedApp({
    required this.packageName,
    required this.appName,
    this.iconBytes,
    required this.dailyLimitMinutes,
    required this.isEnabled,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['package_name'] = Variable<String>(packageName);
    map['app_name'] = Variable<String>(appName);
    if (!nullToAbsent || iconBytes != null) {
      map['icon_bytes'] = Variable<Uint8List>(iconBytes);
    }
    map['daily_limit_minutes'] = Variable<int>(dailyLimitMinutes);
    map['is_enabled'] = Variable<bool>(isEnabled);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  RestrictedAppsCompanion toCompanion(bool nullToAbsent) {
    return RestrictedAppsCompanion(
      packageName: Value(packageName),
      appName: Value(appName),
      iconBytes: iconBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(iconBytes),
      dailyLimitMinutes: Value(dailyLimitMinutes),
      isEnabled: Value(isEnabled),
      createdAt: Value(createdAt),
    );
  }

  factory RestrictedApp.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return RestrictedApp(
      packageName: serializer.fromJson<String>(json['packageName']),
      appName: serializer.fromJson<String>(json['appName']),
      iconBytes: serializer.fromJson<Uint8List?>(json['iconBytes']),
      dailyLimitMinutes: serializer.fromJson<int>(json['dailyLimitMinutes']),
      isEnabled: serializer.fromJson<bool>(json['isEnabled']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'packageName': serializer.toJson<String>(packageName),
      'appName': serializer.toJson<String>(appName),
      'iconBytes': serializer.toJson<Uint8List?>(iconBytes),
      'dailyLimitMinutes': serializer.toJson<int>(dailyLimitMinutes),
      'isEnabled': serializer.toJson<bool>(isEnabled),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  RestrictedApp copyWith({
    String? packageName,
    String? appName,
    Value<Uint8List?> iconBytes = const Value.absent(),
    int? dailyLimitMinutes,
    bool? isEnabled,
    DateTime? createdAt,
  }) => RestrictedApp(
    packageName: packageName ?? this.packageName,
    appName: appName ?? this.appName,
    iconBytes: iconBytes.present ? iconBytes.value : this.iconBytes,
    dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
    isEnabled: isEnabled ?? this.isEnabled,
    createdAt: createdAt ?? this.createdAt,
  );
  RestrictedApp copyWithCompanion(RestrictedAppsCompanion data) {
    return RestrictedApp(
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      appName: data.appName.present ? data.appName.value : this.appName,
      iconBytes: data.iconBytes.present ? data.iconBytes.value : this.iconBytes,
      dailyLimitMinutes: data.dailyLimitMinutes.present
          ? data.dailyLimitMinutes.value
          : this.dailyLimitMinutes,
      isEnabled: data.isEnabled.present ? data.isEnabled.value : this.isEnabled,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('RestrictedApp(')
          ..write('packageName: $packageName, ')
          ..write('appName: $appName, ')
          ..write('iconBytes: $iconBytes, ')
          ..write('dailyLimitMinutes: $dailyLimitMinutes, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    packageName,
    appName,
    $driftBlobEquality.hash(iconBytes),
    dailyLimitMinutes,
    isEnabled,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is RestrictedApp &&
          other.packageName == this.packageName &&
          other.appName == this.appName &&
          $driftBlobEquality.equals(other.iconBytes, this.iconBytes) &&
          other.dailyLimitMinutes == this.dailyLimitMinutes &&
          other.isEnabled == this.isEnabled &&
          other.createdAt == this.createdAt);
}

class RestrictedAppsCompanion extends UpdateCompanion<RestrictedApp> {
  final Value<String> packageName;
  final Value<String> appName;
  final Value<Uint8List?> iconBytes;
  final Value<int> dailyLimitMinutes;
  final Value<bool> isEnabled;
  final Value<DateTime> createdAt;
  final Value<int> rowid;
  const RestrictedAppsCompanion({
    this.packageName = const Value.absent(),
    this.appName = const Value.absent(),
    this.iconBytes = const Value.absent(),
    this.dailyLimitMinutes = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  RestrictedAppsCompanion.insert({
    required String packageName,
    required String appName,
    this.iconBytes = const Value.absent(),
    this.dailyLimitMinutes = const Value.absent(),
    this.isEnabled = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : packageName = Value(packageName),
       appName = Value(appName);
  static Insertable<RestrictedApp> custom({
    Expression<String>? packageName,
    Expression<String>? appName,
    Expression<Uint8List>? iconBytes,
    Expression<int>? dailyLimitMinutes,
    Expression<bool>? isEnabled,
    Expression<DateTime>? createdAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (packageName != null) 'package_name': packageName,
      if (appName != null) 'app_name': appName,
      if (iconBytes != null) 'icon_bytes': iconBytes,
      if (dailyLimitMinutes != null) 'daily_limit_minutes': dailyLimitMinutes,
      if (isEnabled != null) 'is_enabled': isEnabled,
      if (createdAt != null) 'created_at': createdAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  RestrictedAppsCompanion copyWith({
    Value<String>? packageName,
    Value<String>? appName,
    Value<Uint8List?>? iconBytes,
    Value<int>? dailyLimitMinutes,
    Value<bool>? isEnabled,
    Value<DateTime>? createdAt,
    Value<int>? rowid,
  }) {
    return RestrictedAppsCompanion(
      packageName: packageName ?? this.packageName,
      appName: appName ?? this.appName,
      iconBytes: iconBytes ?? this.iconBytes,
      dailyLimitMinutes: dailyLimitMinutes ?? this.dailyLimitMinutes,
      isEnabled: isEnabled ?? this.isEnabled,
      createdAt: createdAt ?? this.createdAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (appName.present) {
      map['app_name'] = Variable<String>(appName.value);
    }
    if (iconBytes.present) {
      map['icon_bytes'] = Variable<Uint8List>(iconBytes.value);
    }
    if (dailyLimitMinutes.present) {
      map['daily_limit_minutes'] = Variable<int>(dailyLimitMinutes.value);
    }
    if (isEnabled.present) {
      map['is_enabled'] = Variable<bool>(isEnabled.value);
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
    return (StringBuffer('RestrictedAppsCompanion(')
          ..write('packageName: $packageName, ')
          ..write('appName: $appName, ')
          ..write('iconBytes: $iconBytes, ')
          ..write('dailyLimitMinutes: $dailyLimitMinutes, ')
          ..write('isEnabled: $isEnabled, ')
          ..write('createdAt: $createdAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $DailyUsageRecordsTable extends DailyUsageRecords
    with TableInfo<$DailyUsageRecordsTable, DailyUsageRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DailyUsageRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _dateKeyMeta = const VerificationMeta(
    'dateKey',
  );
  @override
  late final GeneratedColumn<String> dateKey = GeneratedColumn<String>(
    'date_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _usedMinutesMeta = const VerificationMeta(
    'usedMinutes',
  );
  @override
  late final GeneratedColumn<int> usedMinutes = GeneratedColumn<int>(
    'used_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _limitMinutesMeta = const VerificationMeta(
    'limitMinutes',
  );
  @override
  late final GeneratedColumn<int> limitMinutes = GeneratedColumn<int>(
    'limit_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(45),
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    dateKey,
    packageName,
    usedMinutes,
    limitMinutes,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'daily_usage_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<DailyUsageRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('date_key')) {
      context.handle(
        _dateKeyMeta,
        dateKey.isAcceptableOrUnknown(data['date_key']!, _dateKeyMeta),
      );
    } else if (isInserting) {
      context.missing(_dateKeyMeta);
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('used_minutes')) {
      context.handle(
        _usedMinutesMeta,
        usedMinutes.isAcceptableOrUnknown(
          data['used_minutes']!,
          _usedMinutesMeta,
        ),
      );
    }
    if (data.containsKey('limit_minutes')) {
      context.handle(
        _limitMinutesMeta,
        limitMinutes.isAcceptableOrUnknown(
          data['limit_minutes']!,
          _limitMinutesMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {dateKey, packageName};
  @override
  DailyUsageRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DailyUsageRecord(
      dateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}date_key'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      usedMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}used_minutes'],
      )!,
      limitMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}limit_minutes'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DailyUsageRecordsTable createAlias(String alias) {
    return $DailyUsageRecordsTable(attachedDatabase, alias);
  }
}

class DailyUsageRecord extends DataClass
    implements Insertable<DailyUsageRecord> {
  final String dateKey;
  final String packageName;
  final int usedMinutes;
  final int limitMinutes;
  final DateTime updatedAt;
  const DailyUsageRecord({
    required this.dateKey,
    required this.packageName,
    required this.usedMinutes,
    required this.limitMinutes,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['date_key'] = Variable<String>(dateKey);
    map['package_name'] = Variable<String>(packageName);
    map['used_minutes'] = Variable<int>(usedMinutes);
    map['limit_minutes'] = Variable<int>(limitMinutes);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  DailyUsageRecordsCompanion toCompanion(bool nullToAbsent) {
    return DailyUsageRecordsCompanion(
      dateKey: Value(dateKey),
      packageName: Value(packageName),
      usedMinutes: Value(usedMinutes),
      limitMinutes: Value(limitMinutes),
      updatedAt: Value(updatedAt),
    );
  }

  factory DailyUsageRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DailyUsageRecord(
      dateKey: serializer.fromJson<String>(json['dateKey']),
      packageName: serializer.fromJson<String>(json['packageName']),
      usedMinutes: serializer.fromJson<int>(json['usedMinutes']),
      limitMinutes: serializer.fromJson<int>(json['limitMinutes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'dateKey': serializer.toJson<String>(dateKey),
      'packageName': serializer.toJson<String>(packageName),
      'usedMinutes': serializer.toJson<int>(usedMinutes),
      'limitMinutes': serializer.toJson<int>(limitMinutes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  DailyUsageRecord copyWith({
    String? dateKey,
    String? packageName,
    int? usedMinutes,
    int? limitMinutes,
    DateTime? updatedAt,
  }) => DailyUsageRecord(
    dateKey: dateKey ?? this.dateKey,
    packageName: packageName ?? this.packageName,
    usedMinutes: usedMinutes ?? this.usedMinutes,
    limitMinutes: limitMinutes ?? this.limitMinutes,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DailyUsageRecord copyWithCompanion(DailyUsageRecordsCompanion data) {
    return DailyUsageRecord(
      dateKey: data.dateKey.present ? data.dateKey.value : this.dateKey,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      usedMinutes: data.usedMinutes.present
          ? data.usedMinutes.value
          : this.usedMinutes,
      limitMinutes: data.limitMinutes.present
          ? data.limitMinutes.value
          : this.limitMinutes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DailyUsageRecord(')
          ..write('dateKey: $dateKey, ')
          ..write('packageName: $packageName, ')
          ..write('usedMinutes: $usedMinutes, ')
          ..write('limitMinutes: $limitMinutes, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(dateKey, packageName, usedMinutes, limitMinutes, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DailyUsageRecord &&
          other.dateKey == this.dateKey &&
          other.packageName == this.packageName &&
          other.usedMinutes == this.usedMinutes &&
          other.limitMinutes == this.limitMinutes &&
          other.updatedAt == this.updatedAt);
}

class DailyUsageRecordsCompanion extends UpdateCompanion<DailyUsageRecord> {
  final Value<String> dateKey;
  final Value<String> packageName;
  final Value<int> usedMinutes;
  final Value<int> limitMinutes;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const DailyUsageRecordsCompanion({
    this.dateKey = const Value.absent(),
    this.packageName = const Value.absent(),
    this.usedMinutes = const Value.absent(),
    this.limitMinutes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DailyUsageRecordsCompanion.insert({
    required String dateKey,
    required String packageName,
    this.usedMinutes = const Value.absent(),
    this.limitMinutes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : dateKey = Value(dateKey),
       packageName = Value(packageName);
  static Insertable<DailyUsageRecord> custom({
    Expression<String>? dateKey,
    Expression<String>? packageName,
    Expression<int>? usedMinutes,
    Expression<int>? limitMinutes,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (dateKey != null) 'date_key': dateKey,
      if (packageName != null) 'package_name': packageName,
      if (usedMinutes != null) 'used_minutes': usedMinutes,
      if (limitMinutes != null) 'limit_minutes': limitMinutes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DailyUsageRecordsCompanion copyWith({
    Value<String>? dateKey,
    Value<String>? packageName,
    Value<int>? usedMinutes,
    Value<int>? limitMinutes,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return DailyUsageRecordsCompanion(
      dateKey: dateKey ?? this.dateKey,
      packageName: packageName ?? this.packageName,
      usedMinutes: usedMinutes ?? this.usedMinutes,
      limitMinutes: limitMinutes ?? this.limitMinutes,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (dateKey.present) {
      map['date_key'] = Variable<String>(dateKey.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (usedMinutes.present) {
      map['used_minutes'] = Variable<int>(usedMinutes.value);
    }
    if (limitMinutes.present) {
      map['limit_minutes'] = Variable<int>(limitMinutes.value);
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
    return (StringBuffer('DailyUsageRecordsCompanion(')
          ..write('dateKey: $dateKey, ')
          ..write('packageName: $packageName, ')
          ..write('usedMinutes: $usedMinutes, ')
          ..write('limitMinutes: $limitMinutes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $BreakPassUnlocksTable extends BreakPassUnlocks
    with TableInfo<$BreakPassUnlocksTable, BreakPassUnlock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BreakPassUnlocksTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _packageNameMeta = const VerificationMeta(
    'packageName',
  );
  @override
  late final GeneratedColumn<String> packageName = GeneratedColumn<String>(
    'package_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _expiresAtMeta = const VerificationMeta(
    'expiresAt',
  );
  @override
  late final GeneratedColumn<DateTime> expiresAt = GeneratedColumn<DateTime>(
    'expires_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _durationMinutesMeta = const VerificationMeta(
    'durationMinutes',
  );
  @override
  late final GeneratedColumn<int> durationMinutes = GeneratedColumn<int>(
    'duration_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _pricePaiseMeta = const VerificationMeta(
    'pricePaise',
  );
  @override
  late final GeneratedColumn<int> pricePaise = GeneratedColumn<int>(
    'price_paise',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    packageName,
    unlockedAt,
    expiresAt,
    durationMinutes,
    pricePaise,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'break_pass_unlocks';
  @override
  VerificationContext validateIntegrity(
    Insertable<BreakPassUnlock> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('package_name')) {
      context.handle(
        _packageNameMeta,
        packageName.isAcceptableOrUnknown(
          data['package_name']!,
          _packageNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_packageNameMeta);
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_unlockedAtMeta);
    }
    if (data.containsKey('expires_at')) {
      context.handle(
        _expiresAtMeta,
        expiresAt.isAcceptableOrUnknown(data['expires_at']!, _expiresAtMeta),
      );
    } else if (isInserting) {
      context.missing(_expiresAtMeta);
    }
    if (data.containsKey('duration_minutes')) {
      context.handle(
        _durationMinutesMeta,
        durationMinutes.isAcceptableOrUnknown(
          data['duration_minutes']!,
          _durationMinutesMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinutesMeta);
    }
    if (data.containsKey('price_paise')) {
      context.handle(
        _pricePaiseMeta,
        pricePaise.isAcceptableOrUnknown(data['price_paise']!, _pricePaiseMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BreakPassUnlock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BreakPassUnlock(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      packageName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}package_name'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      )!,
      expiresAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}expires_at'],
      )!,
      durationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_minutes'],
      )!,
      pricePaise: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}price_paise'],
      )!,
    );
  }

  @override
  $BreakPassUnlocksTable createAlias(String alias) {
    return $BreakPassUnlocksTable(attachedDatabase, alias);
  }
}

class BreakPassUnlock extends DataClass implements Insertable<BreakPassUnlock> {
  final int id;
  final String packageName;
  final DateTime unlockedAt;
  final DateTime expiresAt;
  final int durationMinutes;
  final int pricePaise;
  const BreakPassUnlock({
    required this.id,
    required this.packageName,
    required this.unlockedAt,
    required this.expiresAt,
    required this.durationMinutes,
    required this.pricePaise,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['package_name'] = Variable<String>(packageName);
    map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    map['expires_at'] = Variable<DateTime>(expiresAt);
    map['duration_minutes'] = Variable<int>(durationMinutes);
    map['price_paise'] = Variable<int>(pricePaise);
    return map;
  }

  BreakPassUnlocksCompanion toCompanion(bool nullToAbsent) {
    return BreakPassUnlocksCompanion(
      id: Value(id),
      packageName: Value(packageName),
      unlockedAt: Value(unlockedAt),
      expiresAt: Value(expiresAt),
      durationMinutes: Value(durationMinutes),
      pricePaise: Value(pricePaise),
    );
  }

  factory BreakPassUnlock.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BreakPassUnlock(
      id: serializer.fromJson<int>(json['id']),
      packageName: serializer.fromJson<String>(json['packageName']),
      unlockedAt: serializer.fromJson<DateTime>(json['unlockedAt']),
      expiresAt: serializer.fromJson<DateTime>(json['expiresAt']),
      durationMinutes: serializer.fromJson<int>(json['durationMinutes']),
      pricePaise: serializer.fromJson<int>(json['pricePaise']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'packageName': serializer.toJson<String>(packageName),
      'unlockedAt': serializer.toJson<DateTime>(unlockedAt),
      'expiresAt': serializer.toJson<DateTime>(expiresAt),
      'durationMinutes': serializer.toJson<int>(durationMinutes),
      'pricePaise': serializer.toJson<int>(pricePaise),
    };
  }

  BreakPassUnlock copyWith({
    int? id,
    String? packageName,
    DateTime? unlockedAt,
    DateTime? expiresAt,
    int? durationMinutes,
    int? pricePaise,
  }) => BreakPassUnlock(
    id: id ?? this.id,
    packageName: packageName ?? this.packageName,
    unlockedAt: unlockedAt ?? this.unlockedAt,
    expiresAt: expiresAt ?? this.expiresAt,
    durationMinutes: durationMinutes ?? this.durationMinutes,
    pricePaise: pricePaise ?? this.pricePaise,
  );
  BreakPassUnlock copyWithCompanion(BreakPassUnlocksCompanion data) {
    return BreakPassUnlock(
      id: data.id.present ? data.id.value : this.id,
      packageName: data.packageName.present
          ? data.packageName.value
          : this.packageName,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      expiresAt: data.expiresAt.present ? data.expiresAt.value : this.expiresAt,
      durationMinutes: data.durationMinutes.present
          ? data.durationMinutes.value
          : this.durationMinutes,
      pricePaise: data.pricePaise.present
          ? data.pricePaise.value
          : this.pricePaise,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BreakPassUnlock(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('pricePaise: $pricePaise')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    packageName,
    unlockedAt,
    expiresAt,
    durationMinutes,
    pricePaise,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BreakPassUnlock &&
          other.id == this.id &&
          other.packageName == this.packageName &&
          other.unlockedAt == this.unlockedAt &&
          other.expiresAt == this.expiresAt &&
          other.durationMinutes == this.durationMinutes &&
          other.pricePaise == this.pricePaise);
}

class BreakPassUnlocksCompanion extends UpdateCompanion<BreakPassUnlock> {
  final Value<int> id;
  final Value<String> packageName;
  final Value<DateTime> unlockedAt;
  final Value<DateTime> expiresAt;
  final Value<int> durationMinutes;
  final Value<int> pricePaise;
  const BreakPassUnlocksCompanion({
    this.id = const Value.absent(),
    this.packageName = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.expiresAt = const Value.absent(),
    this.durationMinutes = const Value.absent(),
    this.pricePaise = const Value.absent(),
  });
  BreakPassUnlocksCompanion.insert({
    this.id = const Value.absent(),
    required String packageName,
    required DateTime unlockedAt,
    required DateTime expiresAt,
    required int durationMinutes,
    this.pricePaise = const Value.absent(),
  }) : packageName = Value(packageName),
       unlockedAt = Value(unlockedAt),
       expiresAt = Value(expiresAt),
       durationMinutes = Value(durationMinutes);
  static Insertable<BreakPassUnlock> custom({
    Expression<int>? id,
    Expression<String>? packageName,
    Expression<DateTime>? unlockedAt,
    Expression<DateTime>? expiresAt,
    Expression<int>? durationMinutes,
    Expression<int>? pricePaise,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (packageName != null) 'package_name': packageName,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (expiresAt != null) 'expires_at': expiresAt,
      if (durationMinutes != null) 'duration_minutes': durationMinutes,
      if (pricePaise != null) 'price_paise': pricePaise,
    });
  }

  BreakPassUnlocksCompanion copyWith({
    Value<int>? id,
    Value<String>? packageName,
    Value<DateTime>? unlockedAt,
    Value<DateTime>? expiresAt,
    Value<int>? durationMinutes,
    Value<int>? pricePaise,
  }) {
    return BreakPassUnlocksCompanion(
      id: id ?? this.id,
      packageName: packageName ?? this.packageName,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      pricePaise: pricePaise ?? this.pricePaise,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (packageName.present) {
      map['package_name'] = Variable<String>(packageName.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (expiresAt.present) {
      map['expires_at'] = Variable<DateTime>(expiresAt.value);
    }
    if (durationMinutes.present) {
      map['duration_minutes'] = Variable<int>(durationMinutes.value);
    }
    if (pricePaise.present) {
      map['price_paise'] = Variable<int>(pricePaise.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BreakPassUnlocksCompanion(')
          ..write('id: $id, ')
          ..write('packageName: $packageName, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('expiresAt: $expiresAt, ')
          ..write('durationMinutes: $durationMinutes, ')
          ..write('pricePaise: $pricePaise')
          ..write(')'))
        .toString();
  }
}

class $BreakPassLedgerTable extends BreakPassLedger
    with TableInfo<$BreakPassLedgerTable, BreakPassLedgerData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $BreakPassLedgerTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _deltaMeta = const VerificationMeta('delta');
  @override
  late final GeneratedColumn<int> delta = GeneratedColumn<int>(
    'delta',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _reasonMeta = const VerificationMeta('reason');
  @override
  late final GeneratedColumn<String> reason = GeneratedColumn<String>(
    'reason',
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
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [id, delta, reason, createdAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'break_pass_ledger';
  @override
  VerificationContext validateIntegrity(
    Insertable<BreakPassLedgerData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('delta')) {
      context.handle(
        _deltaMeta,
        delta.isAcceptableOrUnknown(data['delta']!, _deltaMeta),
      );
    } else if (isInserting) {
      context.missing(_deltaMeta);
    }
    if (data.containsKey('reason')) {
      context.handle(
        _reasonMeta,
        reason.isAcceptableOrUnknown(data['reason']!, _reasonMeta),
      );
    } else if (isInserting) {
      context.missing(_reasonMeta);
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  BreakPassLedgerData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return BreakPassLedgerData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      delta: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}delta'],
      )!,
      reason: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}reason'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $BreakPassLedgerTable createAlias(String alias) {
    return $BreakPassLedgerTable(attachedDatabase, alias);
  }
}

class BreakPassLedgerData extends DataClass
    implements Insertable<BreakPassLedgerData> {
  final int id;
  final int delta;
  final String reason;
  final DateTime createdAt;
  const BreakPassLedgerData({
    required this.id,
    required this.delta,
    required this.reason,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['delta'] = Variable<int>(delta);
    map['reason'] = Variable<String>(reason);
    map['created_at'] = Variable<DateTime>(createdAt);
    return map;
  }

  BreakPassLedgerCompanion toCompanion(bool nullToAbsent) {
    return BreakPassLedgerCompanion(
      id: Value(id),
      delta: Value(delta),
      reason: Value(reason),
      createdAt: Value(createdAt),
    );
  }

  factory BreakPassLedgerData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return BreakPassLedgerData(
      id: serializer.fromJson<int>(json['id']),
      delta: serializer.fromJson<int>(json['delta']),
      reason: serializer.fromJson<String>(json['reason']),
      createdAt: serializer.fromJson<DateTime>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'delta': serializer.toJson<int>(delta),
      'reason': serializer.toJson<String>(reason),
      'createdAt': serializer.toJson<DateTime>(createdAt),
    };
  }

  BreakPassLedgerData copyWith({
    int? id,
    int? delta,
    String? reason,
    DateTime? createdAt,
  }) => BreakPassLedgerData(
    id: id ?? this.id,
    delta: delta ?? this.delta,
    reason: reason ?? this.reason,
    createdAt: createdAt ?? this.createdAt,
  );
  BreakPassLedgerData copyWithCompanion(BreakPassLedgerCompanion data) {
    return BreakPassLedgerData(
      id: data.id.present ? data.id.value : this.id,
      delta: data.delta.present ? data.delta.value : this.delta,
      reason: data.reason.present ? data.reason.value : this.reason,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('BreakPassLedgerData(')
          ..write('id: $id, ')
          ..write('delta: $delta, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, delta, reason, createdAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is BreakPassLedgerData &&
          other.id == this.id &&
          other.delta == this.delta &&
          other.reason == this.reason &&
          other.createdAt == this.createdAt);
}

class BreakPassLedgerCompanion extends UpdateCompanion<BreakPassLedgerData> {
  final Value<int> id;
  final Value<int> delta;
  final Value<String> reason;
  final Value<DateTime> createdAt;
  const BreakPassLedgerCompanion({
    this.id = const Value.absent(),
    this.delta = const Value.absent(),
    this.reason = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  BreakPassLedgerCompanion.insert({
    this.id = const Value.absent(),
    required int delta,
    required String reason,
    this.createdAt = const Value.absent(),
  }) : delta = Value(delta),
       reason = Value(reason);
  static Insertable<BreakPassLedgerData> custom({
    Expression<int>? id,
    Expression<int>? delta,
    Expression<String>? reason,
    Expression<DateTime>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (delta != null) 'delta': delta,
      if (reason != null) 'reason': reason,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  BreakPassLedgerCompanion copyWith({
    Value<int>? id,
    Value<int>? delta,
    Value<String>? reason,
    Value<DateTime>? createdAt,
  }) {
    return BreakPassLedgerCompanion(
      id: id ?? this.id,
      delta: delta ?? this.delta,
      reason: reason ?? this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (delta.present) {
      map['delta'] = Variable<int>(delta.value);
    }
    if (reason.present) {
      map['reason'] = Variable<String>(reason.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<DateTime>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('BreakPassLedgerCompanion(')
          ..write('id: $id, ')
          ..write('delta: $delta, ')
          ..write('reason: $reason, ')
          ..write('createdAt: $createdAt')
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
    'id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(1),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _breakPassDurationMinutesMeta =
      const VerificationMeta('breakPassDurationMinutes');
  @override
  late final GeneratedColumn<int> breakPassDurationMinutes =
      GeneratedColumn<int>(
        'break_pass_duration_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(15),
      );
  static const VerificationMeta _focusLockPausedMeta = const VerificationMeta(
    'focusLockPaused',
  );
  @override
  late final GeneratedColumn<bool> focusLockPaused = GeneratedColumn<bool>(
    'focus_lock_paused',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("focus_lock_paused" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _themeModeIndexMeta = const VerificationMeta(
    'themeModeIndex',
  );
  @override
  late final GeneratedColumn<int> themeModeIndex = GeneratedColumn<int>(
    'theme_mode_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _simUsageAccessGrantedMeta =
      const VerificationMeta('simUsageAccessGranted');
  @override
  late final GeneratedColumn<bool> simUsageAccessGranted =
      GeneratedColumn<bool>(
        'sim_usage_access_granted',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sim_usage_access_granted" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _simAccessibilityGrantedMeta =
      const VerificationMeta('simAccessibilityGranted');
  @override
  late final GeneratedColumn<bool> simAccessibilityGranted =
      GeneratedColumn<bool>(
        'sim_accessibility_granted',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("sim_accessibility_granted" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _notificationsEnabledMeta =
      const VerificationMeta('notificationsEnabled');
  @override
  late final GeneratedColumn<bool> notificationsEnabled = GeneratedColumn<bool>(
    'notifications_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("notifications_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _eveningRecapHourMeta = const VerificationMeta(
    'eveningRecapHour',
  );
  @override
  late final GeneratedColumn<int> eveningRecapHour = GeneratedColumn<int>(
    'evening_recap_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(20),
  );
  static const VerificationMeta _eveningRecapMinuteMeta =
      const VerificationMeta('eveningRecapMinute');
  @override
  late final GeneratedColumn<int> eveningRecapMinute = GeneratedColumn<int>(
    'evening_recap_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(30),
  );
  static const VerificationMeta _statusBarPetEnabledMeta =
      const VerificationMeta('statusBarPetEnabled');
  @override
  late final GeneratedColumn<bool> statusBarPetEnabled = GeneratedColumn<bool>(
    'status_bar_pet_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("status_bar_pet_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _lastCuredDateKeyMeta = const VerificationMeta(
    'lastCuredDateKey',
  );
  @override
  late final GeneratedColumn<String> lastCuredDateKey = GeneratedColumn<String>(
    'last_cured_date_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _curedAtMinutesMeta = const VerificationMeta(
    'curedAtMinutes',
  );
  @override
  late final GeneratedColumn<int> curedAtMinutes = GeneratedColumn<int>(
    'cured_at_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sleepStartHourMeta = const VerificationMeta(
    'sleepStartHour',
  );
  @override
  late final GeneratedColumn<int> sleepStartHour = GeneratedColumn<int>(
    'sleep_start_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(23),
  );
  static const VerificationMeta _sleepStartMinuteMeta = const VerificationMeta(
    'sleepStartMinute',
  );
  @override
  late final GeneratedColumn<int> sleepStartMinute = GeneratedColumn<int>(
    'sleep_start_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _sleepEndHourMeta = const VerificationMeta(
    'sleepEndHour',
  );
  @override
  late final GeneratedColumn<int> sleepEndHour = GeneratedColumn<int>(
    'sleep_end_hour',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(7),
  );
  static const VerificationMeta _sleepEndMinuteMeta = const VerificationMeta(
    'sleepEndMinute',
  );
  @override
  late final GeneratedColumn<int> sleepEndMinute = GeneratedColumn<int>(
    'sleep_end_minute',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lateNightPenaltyMinutesMeta =
      const VerificationMeta('lateNightPenaltyMinutes');
  @override
  late final GeneratedColumn<int> lateNightPenaltyMinutes =
      GeneratedColumn<int>(
        'late_night_penalty_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _lateNightDateKeyMeta = const VerificationMeta(
    'lateNightDateKey',
  );
  @override
  late final GeneratedColumn<String> lateNightDateKey = GeneratedColumn<String>(
    'late_night_date_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _simLateNightMeta = const VerificationMeta(
    'simLateNight',
  );
  @override
  late final GeneratedColumn<bool> simLateNight = GeneratedColumn<bool>(
    'sim_late_night',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sim_late_night" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _pausedUntilEpochMsMeta =
      const VerificationMeta('pausedUntilEpochMs');
  @override
  late final GeneratedColumn<int> pausedUntilEpochMs = GeneratedColumn<int>(
    'paused_until_epoch_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastPauseDateKeyMeta = const VerificationMeta(
    'lastPauseDateKey',
  );
  @override
  late final GeneratedColumn<String> lastPauseDateKey = GeneratedColumn<String>(
    'last_pause_date_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _streakDaysMeta = const VerificationMeta(
    'streakDays',
  );
  @override
  late final GeneratedColumn<int> streakDays = GeneratedColumn<int>(
    'streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastRewardedDateKeyMeta =
      const VerificationMeta('lastRewardedDateKey');
  @override
  late final GeneratedColumn<String> lastRewardedDateKey =
      GeneratedColumn<String>(
        'last_rewarded_date_key',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _bonusFocusMinutesMeta = const VerificationMeta(
    'bonusFocusMinutes',
  );
  @override
  late final GeneratedColumn<int> bonusFocusMinutes = GeneratedColumn<int>(
    'bonus_focus_minutes',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _diedAtEpochMsMeta = const VerificationMeta(
    'diedAtEpochMs',
  );
  @override
  late final GeneratedColumn<int> diedAtEpochMs = GeneratedColumn<int>(
    'died_at_epoch_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _familyLostMeta = const VerificationMeta(
    'familyLost',
  );
  @override
  late final GeneratedColumn<bool> familyLost = GeneratedColumn<bool>(
    'family_lost',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("family_lost" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _enforcementOffsetsJsonMeta =
      const VerificationMeta('enforcementOffsetsJson');
  @override
  late final GeneratedColumn<String> enforcementOffsetsJson =
      GeneratedColumn<String>(
        'enforcement_offsets_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('{}'),
      );
  static const VerificationMeta _enforcementOffsetsDateKeyMeta =
      const VerificationMeta('enforcementOffsetsDateKey');
  @override
  late final GeneratedColumn<String> enforcementOffsetsDateKey =
      GeneratedColumn<String>(
        'enforcement_offsets_date_key',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _notificationGraceEnabledMeta =
      const VerificationMeta('notificationGraceEnabled');
  @override
  late final GeneratedColumn<bool> notificationGraceEnabled =
      GeneratedColumn<bool>(
        'notification_grace_enabled',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notification_grace_enabled" IN (0, 1))',
        ),
        defaultValue: const Constant(true),
      );
  static const VerificationMeta _urgesResistedTotalMeta =
      const VerificationMeta('urgesResistedTotal');
  @override
  late final GeneratedColumn<int> urgesResistedTotal = GeneratedColumn<int>(
    'urges_resisted_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _urgesResistedTodayMeta =
      const VerificationMeta('urgesResistedToday');
  @override
  late final GeneratedColumn<int> urgesResistedToday = GeneratedColumn<int>(
    'urges_resisted_today',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _urgesResistedDateKeyMeta =
      const VerificationMeta('urgesResistedDateKey');
  @override
  late final GeneratedColumn<String> urgesResistedDateKey =
      GeneratedColumn<String>(
        'urges_resisted_date_key',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _weeklyQuestWeekKeyMeta =
      const VerificationMeta('weeklyQuestWeekKey');
  @override
  late final GeneratedColumn<String> weeklyQuestWeekKey =
      GeneratedColumn<String>(
        'weekly_quest_week_key',
        aliasedName,
        true,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
      );
  static const VerificationMeta _weeklyUrgesResistedMeta =
      const VerificationMeta('weeklyUrgesResisted');
  @override
  late final GeneratedColumn<int> weeklyUrgesResisted = GeneratedColumn<int>(
    'weekly_urges_resisted',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _weeklyCleanDaysMeta = const VerificationMeta(
    'weeklyCleanDays',
  );
  @override
  late final GeneratedColumn<int> weeklyCleanDays = GeneratedColumn<int>(
    'weekly_clean_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _weeklySleepNightsMeta = const VerificationMeta(
    'weeklySleepNights',
  );
  @override
  late final GeneratedColumn<int> weeklySleepNights = GeneratedColumn<int>(
    'weekly_sleep_nights',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _weeklyClaimedMaskMeta = const VerificationMeta(
    'weeklyClaimedMask',
  );
  @override
  late final GeneratedColumn<int> weeklyClaimedMask = GeneratedColumn<int>(
    'weekly_claimed_mask',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastCelebratedLifeStageMeta =
      const VerificationMeta('lastCelebratedLifeStage');
  @override
  late final GeneratedColumn<int> lastCelebratedLifeStage =
      GeneratedColumn<int>(
        'last_celebrated_life_stage',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _bestStreakDaysMeta = const VerificationMeta(
    'bestStreakDays',
  );
  @override
  late final GeneratedColumn<int> bestStreakDays = GeneratedColumn<int>(
    'best_streak_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _selectedBiomeIndexMeta =
      const VerificationMeta('selectedBiomeIndex');
  @override
  late final GeneratedColumn<int> selectedBiomeIndex = GeneratedColumn<int>(
    'selected_biome_index',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(-1),
  );
  static const VerificationMeta _pomodoroEndsAtEpochMsMeta =
      const VerificationMeta('pomodoroEndsAtEpochMs');
  @override
  late final GeneratedColumn<int> pomodoroEndsAtEpochMs = GeneratedColumn<int>(
    'pomodoro_ends_at_epoch_ms',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _pomodoroDurationMinutesMeta =
      const VerificationMeta('pomodoroDurationMinutes');
  @override
  late final GeneratedColumn<int> pomodoroDurationMinutes =
      GeneratedColumn<int>(
        'pomodoro_duration_minutes',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(25),
      );
  static const VerificationMeta _pomodoroSessionsCompletedMeta =
      const VerificationMeta('pomodoroSessionsCompleted');
  @override
  late final GeneratedColumn<int> pomodoroSessionsCompleted =
      GeneratedColumn<int>(
        'pomodoro_sessions_completed',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _soundEffectsEnabledMeta =
      const VerificationMeta('soundEffectsEnabled');
  @override
  late final GeneratedColumn<bool> soundEffectsEnabled = GeneratedColumn<bool>(
    'sound_effects_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("sound_effects_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _pomodoroSoundscapeMeta =
      const VerificationMeta('pomodoroSoundscape');
  @override
  late final GeneratedColumn<String> pomodoroSoundscape =
      GeneratedColumn<String>(
        'pomodoro_soundscape',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('rain'),
      );
  static const VerificationMeta _pomodoroBreakEndsAtEpochMsMeta =
      const VerificationMeta('pomodoroBreakEndsAtEpochMs');
  @override
  late final GeneratedColumn<int> pomodoroBreakEndsAtEpochMs =
      GeneratedColumn<int>(
        'pomodoro_break_ends_at_epoch_ms',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  static const VerificationMeta _urgePointsProgressMeta =
      const VerificationMeta('urgePointsProgress');
  @override
  late final GeneratedColumn<int> urgePointsProgress = GeneratedColumn<int>(
    'urge_points_progress',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastUrgeRecordedAtEpochMsMeta =
      const VerificationMeta('lastUrgeRecordedAtEpochMs');
  @override
  late final GeneratedColumn<int> lastUrgeRecordedAtEpochMs =
      GeneratedColumn<int>(
        'last_urge_recorded_at_epoch_ms',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    onboardingCompleted,
    breakPassDurationMinutes,
    focusLockPaused,
    themeModeIndex,
    simUsageAccessGranted,
    simAccessibilityGranted,
    notificationsEnabled,
    eveningRecapHour,
    eveningRecapMinute,
    statusBarPetEnabled,
    lastCuredDateKey,
    curedAtMinutes,
    sleepStartHour,
    sleepStartMinute,
    sleepEndHour,
    sleepEndMinute,
    lateNightPenaltyMinutes,
    lateNightDateKey,
    simLateNight,
    pausedUntilEpochMs,
    lastPauseDateKey,
    streakDays,
    lastRewardedDateKey,
    bonusFocusMinutes,
    diedAtEpochMs,
    familyLost,
    enforcementOffsetsJson,
    enforcementOffsetsDateKey,
    notificationGraceEnabled,
    urgesResistedTotal,
    urgesResistedToday,
    urgesResistedDateKey,
    weeklyQuestWeekKey,
    weeklyUrgesResisted,
    weeklyCleanDays,
    weeklySleepNights,
    weeklyClaimedMask,
    lastCelebratedLifeStage,
    bestStreakDays,
    selectedBiomeIndex,
    pomodoroEndsAtEpochMs,
    pomodoroDurationMinutes,
    pomodoroSessionsCompleted,
    soundEffectsEnabled,
    pomodoroSoundscape,
    pomodoroBreakEndsAtEpochMs,
    urgePointsProgress,
    lastUrgeRecordedAtEpochMs,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('break_pass_duration_minutes')) {
      context.handle(
        _breakPassDurationMinutesMeta,
        breakPassDurationMinutes.isAcceptableOrUnknown(
          data['break_pass_duration_minutes']!,
          _breakPassDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('focus_lock_paused')) {
      context.handle(
        _focusLockPausedMeta,
        focusLockPaused.isAcceptableOrUnknown(
          data['focus_lock_paused']!,
          _focusLockPausedMeta,
        ),
      );
    }
    if (data.containsKey('theme_mode_index')) {
      context.handle(
        _themeModeIndexMeta,
        themeModeIndex.isAcceptableOrUnknown(
          data['theme_mode_index']!,
          _themeModeIndexMeta,
        ),
      );
    }
    if (data.containsKey('sim_usage_access_granted')) {
      context.handle(
        _simUsageAccessGrantedMeta,
        simUsageAccessGranted.isAcceptableOrUnknown(
          data['sim_usage_access_granted']!,
          _simUsageAccessGrantedMeta,
        ),
      );
    }
    if (data.containsKey('sim_accessibility_granted')) {
      context.handle(
        _simAccessibilityGrantedMeta,
        simAccessibilityGranted.isAcceptableOrUnknown(
          data['sim_accessibility_granted']!,
          _simAccessibilityGrantedMeta,
        ),
      );
    }
    if (data.containsKey('notifications_enabled')) {
      context.handle(
        _notificationsEnabledMeta,
        notificationsEnabled.isAcceptableOrUnknown(
          data['notifications_enabled']!,
          _notificationsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('evening_recap_hour')) {
      context.handle(
        _eveningRecapHourMeta,
        eveningRecapHour.isAcceptableOrUnknown(
          data['evening_recap_hour']!,
          _eveningRecapHourMeta,
        ),
      );
    }
    if (data.containsKey('evening_recap_minute')) {
      context.handle(
        _eveningRecapMinuteMeta,
        eveningRecapMinute.isAcceptableOrUnknown(
          data['evening_recap_minute']!,
          _eveningRecapMinuteMeta,
        ),
      );
    }
    if (data.containsKey('status_bar_pet_enabled')) {
      context.handle(
        _statusBarPetEnabledMeta,
        statusBarPetEnabled.isAcceptableOrUnknown(
          data['status_bar_pet_enabled']!,
          _statusBarPetEnabledMeta,
        ),
      );
    }
    if (data.containsKey('last_cured_date_key')) {
      context.handle(
        _lastCuredDateKeyMeta,
        lastCuredDateKey.isAcceptableOrUnknown(
          data['last_cured_date_key']!,
          _lastCuredDateKeyMeta,
        ),
      );
    }
    if (data.containsKey('cured_at_minutes')) {
      context.handle(
        _curedAtMinutesMeta,
        curedAtMinutes.isAcceptableOrUnknown(
          data['cured_at_minutes']!,
          _curedAtMinutesMeta,
        ),
      );
    }
    if (data.containsKey('sleep_start_hour')) {
      context.handle(
        _sleepStartHourMeta,
        sleepStartHour.isAcceptableOrUnknown(
          data['sleep_start_hour']!,
          _sleepStartHourMeta,
        ),
      );
    }
    if (data.containsKey('sleep_start_minute')) {
      context.handle(
        _sleepStartMinuteMeta,
        sleepStartMinute.isAcceptableOrUnknown(
          data['sleep_start_minute']!,
          _sleepStartMinuteMeta,
        ),
      );
    }
    if (data.containsKey('sleep_end_hour')) {
      context.handle(
        _sleepEndHourMeta,
        sleepEndHour.isAcceptableOrUnknown(
          data['sleep_end_hour']!,
          _sleepEndHourMeta,
        ),
      );
    }
    if (data.containsKey('sleep_end_minute')) {
      context.handle(
        _sleepEndMinuteMeta,
        sleepEndMinute.isAcceptableOrUnknown(
          data['sleep_end_minute']!,
          _sleepEndMinuteMeta,
        ),
      );
    }
    if (data.containsKey('late_night_penalty_minutes')) {
      context.handle(
        _lateNightPenaltyMinutesMeta,
        lateNightPenaltyMinutes.isAcceptableOrUnknown(
          data['late_night_penalty_minutes']!,
          _lateNightPenaltyMinutesMeta,
        ),
      );
    }
    if (data.containsKey('late_night_date_key')) {
      context.handle(
        _lateNightDateKeyMeta,
        lateNightDateKey.isAcceptableOrUnknown(
          data['late_night_date_key']!,
          _lateNightDateKeyMeta,
        ),
      );
    }
    if (data.containsKey('sim_late_night')) {
      context.handle(
        _simLateNightMeta,
        simLateNight.isAcceptableOrUnknown(
          data['sim_late_night']!,
          _simLateNightMeta,
        ),
      );
    }
    if (data.containsKey('paused_until_epoch_ms')) {
      context.handle(
        _pausedUntilEpochMsMeta,
        pausedUntilEpochMs.isAcceptableOrUnknown(
          data['paused_until_epoch_ms']!,
          _pausedUntilEpochMsMeta,
        ),
      );
    }
    if (data.containsKey('last_pause_date_key')) {
      context.handle(
        _lastPauseDateKeyMeta,
        lastPauseDateKey.isAcceptableOrUnknown(
          data['last_pause_date_key']!,
          _lastPauseDateKeyMeta,
        ),
      );
    }
    if (data.containsKey('streak_days')) {
      context.handle(
        _streakDaysMeta,
        streakDays.isAcceptableOrUnknown(data['streak_days']!, _streakDaysMeta),
      );
    }
    if (data.containsKey('last_rewarded_date_key')) {
      context.handle(
        _lastRewardedDateKeyMeta,
        lastRewardedDateKey.isAcceptableOrUnknown(
          data['last_rewarded_date_key']!,
          _lastRewardedDateKeyMeta,
        ),
      );
    }
    if (data.containsKey('bonus_focus_minutes')) {
      context.handle(
        _bonusFocusMinutesMeta,
        bonusFocusMinutes.isAcceptableOrUnknown(
          data['bonus_focus_minutes']!,
          _bonusFocusMinutesMeta,
        ),
      );
    }
    if (data.containsKey('died_at_epoch_ms')) {
      context.handle(
        _diedAtEpochMsMeta,
        diedAtEpochMs.isAcceptableOrUnknown(
          data['died_at_epoch_ms']!,
          _diedAtEpochMsMeta,
        ),
      );
    }
    if (data.containsKey('family_lost')) {
      context.handle(
        _familyLostMeta,
        familyLost.isAcceptableOrUnknown(data['family_lost']!, _familyLostMeta),
      );
    }
    if (data.containsKey('enforcement_offsets_json')) {
      context.handle(
        _enforcementOffsetsJsonMeta,
        enforcementOffsetsJson.isAcceptableOrUnknown(
          data['enforcement_offsets_json']!,
          _enforcementOffsetsJsonMeta,
        ),
      );
    }
    if (data.containsKey('enforcement_offsets_date_key')) {
      context.handle(
        _enforcementOffsetsDateKeyMeta,
        enforcementOffsetsDateKey.isAcceptableOrUnknown(
          data['enforcement_offsets_date_key']!,
          _enforcementOffsetsDateKeyMeta,
        ),
      );
    }
    if (data.containsKey('notification_grace_enabled')) {
      context.handle(
        _notificationGraceEnabledMeta,
        notificationGraceEnabled.isAcceptableOrUnknown(
          data['notification_grace_enabled']!,
          _notificationGraceEnabledMeta,
        ),
      );
    }
    if (data.containsKey('urges_resisted_total')) {
      context.handle(
        _urgesResistedTotalMeta,
        urgesResistedTotal.isAcceptableOrUnknown(
          data['urges_resisted_total']!,
          _urgesResistedTotalMeta,
        ),
      );
    }
    if (data.containsKey('urges_resisted_today')) {
      context.handle(
        _urgesResistedTodayMeta,
        urgesResistedToday.isAcceptableOrUnknown(
          data['urges_resisted_today']!,
          _urgesResistedTodayMeta,
        ),
      );
    }
    if (data.containsKey('urges_resisted_date_key')) {
      context.handle(
        _urgesResistedDateKeyMeta,
        urgesResistedDateKey.isAcceptableOrUnknown(
          data['urges_resisted_date_key']!,
          _urgesResistedDateKeyMeta,
        ),
      );
    }
    if (data.containsKey('weekly_quest_week_key')) {
      context.handle(
        _weeklyQuestWeekKeyMeta,
        weeklyQuestWeekKey.isAcceptableOrUnknown(
          data['weekly_quest_week_key']!,
          _weeklyQuestWeekKeyMeta,
        ),
      );
    }
    if (data.containsKey('weekly_urges_resisted')) {
      context.handle(
        _weeklyUrgesResistedMeta,
        weeklyUrgesResisted.isAcceptableOrUnknown(
          data['weekly_urges_resisted']!,
          _weeklyUrgesResistedMeta,
        ),
      );
    }
    if (data.containsKey('weekly_clean_days')) {
      context.handle(
        _weeklyCleanDaysMeta,
        weeklyCleanDays.isAcceptableOrUnknown(
          data['weekly_clean_days']!,
          _weeklyCleanDaysMeta,
        ),
      );
    }
    if (data.containsKey('weekly_sleep_nights')) {
      context.handle(
        _weeklySleepNightsMeta,
        weeklySleepNights.isAcceptableOrUnknown(
          data['weekly_sleep_nights']!,
          _weeklySleepNightsMeta,
        ),
      );
    }
    if (data.containsKey('weekly_claimed_mask')) {
      context.handle(
        _weeklyClaimedMaskMeta,
        weeklyClaimedMask.isAcceptableOrUnknown(
          data['weekly_claimed_mask']!,
          _weeklyClaimedMaskMeta,
        ),
      );
    }
    if (data.containsKey('last_celebrated_life_stage')) {
      context.handle(
        _lastCelebratedLifeStageMeta,
        lastCelebratedLifeStage.isAcceptableOrUnknown(
          data['last_celebrated_life_stage']!,
          _lastCelebratedLifeStageMeta,
        ),
      );
    }
    if (data.containsKey('best_streak_days')) {
      context.handle(
        _bestStreakDaysMeta,
        bestStreakDays.isAcceptableOrUnknown(
          data['best_streak_days']!,
          _bestStreakDaysMeta,
        ),
      );
    }
    if (data.containsKey('selected_biome_index')) {
      context.handle(
        _selectedBiomeIndexMeta,
        selectedBiomeIndex.isAcceptableOrUnknown(
          data['selected_biome_index']!,
          _selectedBiomeIndexMeta,
        ),
      );
    }
    if (data.containsKey('pomodoro_ends_at_epoch_ms')) {
      context.handle(
        _pomodoroEndsAtEpochMsMeta,
        pomodoroEndsAtEpochMs.isAcceptableOrUnknown(
          data['pomodoro_ends_at_epoch_ms']!,
          _pomodoroEndsAtEpochMsMeta,
        ),
      );
    }
    if (data.containsKey('pomodoro_duration_minutes')) {
      context.handle(
        _pomodoroDurationMinutesMeta,
        pomodoroDurationMinutes.isAcceptableOrUnknown(
          data['pomodoro_duration_minutes']!,
          _pomodoroDurationMinutesMeta,
        ),
      );
    }
    if (data.containsKey('pomodoro_sessions_completed')) {
      context.handle(
        _pomodoroSessionsCompletedMeta,
        pomodoroSessionsCompleted.isAcceptableOrUnknown(
          data['pomodoro_sessions_completed']!,
          _pomodoroSessionsCompletedMeta,
        ),
      );
    }
    if (data.containsKey('sound_effects_enabled')) {
      context.handle(
        _soundEffectsEnabledMeta,
        soundEffectsEnabled.isAcceptableOrUnknown(
          data['sound_effects_enabled']!,
          _soundEffectsEnabledMeta,
        ),
      );
    }
    if (data.containsKey('pomodoro_soundscape')) {
      context.handle(
        _pomodoroSoundscapeMeta,
        pomodoroSoundscape.isAcceptableOrUnknown(
          data['pomodoro_soundscape']!,
          _pomodoroSoundscapeMeta,
        ),
      );
    }
    if (data.containsKey('pomodoro_break_ends_at_epoch_ms')) {
      context.handle(
        _pomodoroBreakEndsAtEpochMsMeta,
        pomodoroBreakEndsAtEpochMs.isAcceptableOrUnknown(
          data['pomodoro_break_ends_at_epoch_ms']!,
          _pomodoroBreakEndsAtEpochMsMeta,
        ),
      );
    }
    if (data.containsKey('urge_points_progress')) {
      context.handle(
        _urgePointsProgressMeta,
        urgePointsProgress.isAcceptableOrUnknown(
          data['urge_points_progress']!,
          _urgePointsProgressMeta,
        ),
      );
    }
    if (data.containsKey('last_urge_recorded_at_epoch_ms')) {
      context.handle(
        _lastUrgeRecordedAtEpochMsMeta,
        lastUrgeRecordedAtEpochMs.isAcceptableOrUnknown(
          data['last_urge_recorded_at_epoch_ms']!,
          _lastUrgeRecordedAtEpochMsMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      breakPassDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}break_pass_duration_minutes'],
      )!,
      focusLockPaused: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}focus_lock_paused'],
      )!,
      themeModeIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}theme_mode_index'],
      )!,
      simUsageAccessGranted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sim_usage_access_granted'],
      )!,
      simAccessibilityGranted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sim_accessibility_granted'],
      )!,
      notificationsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_enabled'],
      )!,
      eveningRecapHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}evening_recap_hour'],
      )!,
      eveningRecapMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}evening_recap_minute'],
      )!,
      statusBarPetEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}status_bar_pet_enabled'],
      )!,
      lastCuredDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_cured_date_key'],
      ),
      curedAtMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}cured_at_minutes'],
      )!,
      sleepStartHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_start_hour'],
      )!,
      sleepStartMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_start_minute'],
      )!,
      sleepEndHour: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_end_hour'],
      )!,
      sleepEndMinute: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sleep_end_minute'],
      )!,
      lateNightPenaltyMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}late_night_penalty_minutes'],
      )!,
      lateNightDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}late_night_date_key'],
      ),
      simLateNight: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sim_late_night'],
      )!,
      pausedUntilEpochMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paused_until_epoch_ms'],
      )!,
      lastPauseDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_pause_date_key'],
      ),
      streakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}streak_days'],
      )!,
      lastRewardedDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_rewarded_date_key'],
      ),
      bonusFocusMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}bonus_focus_minutes'],
      )!,
      diedAtEpochMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}died_at_epoch_ms'],
      )!,
      familyLost: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}family_lost'],
      )!,
      enforcementOffsetsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enforcement_offsets_json'],
      )!,
      enforcementOffsetsDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}enforcement_offsets_date_key'],
      ),
      notificationGraceEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notification_grace_enabled'],
      )!,
      urgesResistedTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urges_resisted_total'],
      )!,
      urgesResistedToday: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urges_resisted_today'],
      )!,
      urgesResistedDateKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}urges_resisted_date_key'],
      ),
      weeklyQuestWeekKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weekly_quest_week_key'],
      ),
      weeklyUrgesResisted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_urges_resisted'],
      )!,
      weeklyCleanDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_clean_days'],
      )!,
      weeklySleepNights: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_sleep_nights'],
      )!,
      weeklyClaimedMask: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}weekly_claimed_mask'],
      )!,
      lastCelebratedLifeStage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_celebrated_life_stage'],
      )!,
      bestStreakDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_streak_days'],
      )!,
      selectedBiomeIndex: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}selected_biome_index'],
      )!,
      pomodoroEndsAtEpochMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pomodoro_ends_at_epoch_ms'],
      )!,
      pomodoroDurationMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pomodoro_duration_minutes'],
      )!,
      pomodoroSessionsCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pomodoro_sessions_completed'],
      )!,
      soundEffectsEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}sound_effects_enabled'],
      )!,
      pomodoroSoundscape: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pomodoro_soundscape'],
      )!,
      pomodoroBreakEndsAtEpochMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}pomodoro_break_ends_at_epoch_ms'],
      )!,
      urgePointsProgress: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}urge_points_progress'],
      )!,
      lastUrgeRecordedAtEpochMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_urge_recorded_at_epoch_ms'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final int id;
  final bool onboardingCompleted;
  final int breakPassDurationMinutes;
  final bool focusLockPaused;
  final int themeModeIndex;
  final bool simUsageAccessGranted;
  final bool simAccessibilityGranted;
  final bool notificationsEnabled;
  final int eveningRecapHour;
  final int eveningRecapMinute;
  final bool statusBarPetEnabled;
  final String? lastCuredDateKey;
  final int curedAtMinutes;
  final int sleepStartHour;
  final int sleepStartMinute;
  final int sleepEndHour;
  final int sleepEndMinute;
  final int lateNightPenaltyMinutes;
  final String? lateNightDateKey;
  final bool simLateNight;
  final int pausedUntilEpochMs;
  final String? lastPauseDateKey;
  final int streakDays;
  final String? lastRewardedDateKey;
  final int bonusFocusMinutes;
  final int diedAtEpochMs;
  final bool familyLost;
  final String enforcementOffsetsJson;
  final String? enforcementOffsetsDateKey;
  final bool notificationGraceEnabled;
  final int urgesResistedTotal;
  final int urgesResistedToday;
  final String? urgesResistedDateKey;
  final String? weeklyQuestWeekKey;
  final int weeklyUrgesResisted;
  final int weeklyCleanDays;
  final int weeklySleepNights;
  final int weeklyClaimedMask;
  final int lastCelebratedLifeStage;
  final int bestStreakDays;
  final int selectedBiomeIndex;
  final int pomodoroEndsAtEpochMs;
  final int pomodoroDurationMinutes;
  final int pomodoroSessionsCompleted;
  final bool soundEffectsEnabled;
  final String pomodoroSoundscape;
  final int pomodoroBreakEndsAtEpochMs;
  final int urgePointsProgress;
  final int lastUrgeRecordedAtEpochMs;
  const AppSetting({
    required this.id,
    required this.onboardingCompleted,
    required this.breakPassDurationMinutes,
    required this.focusLockPaused,
    required this.themeModeIndex,
    required this.simUsageAccessGranted,
    required this.simAccessibilityGranted,
    required this.notificationsEnabled,
    required this.eveningRecapHour,
    required this.eveningRecapMinute,
    required this.statusBarPetEnabled,
    this.lastCuredDateKey,
    required this.curedAtMinutes,
    required this.sleepStartHour,
    required this.sleepStartMinute,
    required this.sleepEndHour,
    required this.sleepEndMinute,
    required this.lateNightPenaltyMinutes,
    this.lateNightDateKey,
    required this.simLateNight,
    required this.pausedUntilEpochMs,
    this.lastPauseDateKey,
    required this.streakDays,
    this.lastRewardedDateKey,
    required this.bonusFocusMinutes,
    required this.diedAtEpochMs,
    required this.familyLost,
    required this.enforcementOffsetsJson,
    this.enforcementOffsetsDateKey,
    required this.notificationGraceEnabled,
    required this.urgesResistedTotal,
    required this.urgesResistedToday,
    this.urgesResistedDateKey,
    this.weeklyQuestWeekKey,
    required this.weeklyUrgesResisted,
    required this.weeklyCleanDays,
    required this.weeklySleepNights,
    required this.weeklyClaimedMask,
    required this.lastCelebratedLifeStage,
    required this.bestStreakDays,
    required this.selectedBiomeIndex,
    required this.pomodoroEndsAtEpochMs,
    required this.pomodoroDurationMinutes,
    required this.pomodoroSessionsCompleted,
    required this.soundEffectsEnabled,
    required this.pomodoroSoundscape,
    required this.pomodoroBreakEndsAtEpochMs,
    required this.urgePointsProgress,
    required this.lastUrgeRecordedAtEpochMs,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    map['break_pass_duration_minutes'] = Variable<int>(
      breakPassDurationMinutes,
    );
    map['focus_lock_paused'] = Variable<bool>(focusLockPaused);
    map['theme_mode_index'] = Variable<int>(themeModeIndex);
    map['sim_usage_access_granted'] = Variable<bool>(simUsageAccessGranted);
    map['sim_accessibility_granted'] = Variable<bool>(simAccessibilityGranted);
    map['notifications_enabled'] = Variable<bool>(notificationsEnabled);
    map['evening_recap_hour'] = Variable<int>(eveningRecapHour);
    map['evening_recap_minute'] = Variable<int>(eveningRecapMinute);
    map['status_bar_pet_enabled'] = Variable<bool>(statusBarPetEnabled);
    if (!nullToAbsent || lastCuredDateKey != null) {
      map['last_cured_date_key'] = Variable<String>(lastCuredDateKey);
    }
    map['cured_at_minutes'] = Variable<int>(curedAtMinutes);
    map['sleep_start_hour'] = Variable<int>(sleepStartHour);
    map['sleep_start_minute'] = Variable<int>(sleepStartMinute);
    map['sleep_end_hour'] = Variable<int>(sleepEndHour);
    map['sleep_end_minute'] = Variable<int>(sleepEndMinute);
    map['late_night_penalty_minutes'] = Variable<int>(lateNightPenaltyMinutes);
    if (!nullToAbsent || lateNightDateKey != null) {
      map['late_night_date_key'] = Variable<String>(lateNightDateKey);
    }
    map['sim_late_night'] = Variable<bool>(simLateNight);
    map['paused_until_epoch_ms'] = Variable<int>(pausedUntilEpochMs);
    if (!nullToAbsent || lastPauseDateKey != null) {
      map['last_pause_date_key'] = Variable<String>(lastPauseDateKey);
    }
    map['streak_days'] = Variable<int>(streakDays);
    if (!nullToAbsent || lastRewardedDateKey != null) {
      map['last_rewarded_date_key'] = Variable<String>(lastRewardedDateKey);
    }
    map['bonus_focus_minutes'] = Variable<int>(bonusFocusMinutes);
    map['died_at_epoch_ms'] = Variable<int>(diedAtEpochMs);
    map['family_lost'] = Variable<bool>(familyLost);
    map['enforcement_offsets_json'] = Variable<String>(enforcementOffsetsJson);
    if (!nullToAbsent || enforcementOffsetsDateKey != null) {
      map['enforcement_offsets_date_key'] = Variable<String>(
        enforcementOffsetsDateKey,
      );
    }
    map['notification_grace_enabled'] = Variable<bool>(
      notificationGraceEnabled,
    );
    map['urges_resisted_total'] = Variable<int>(urgesResistedTotal);
    map['urges_resisted_today'] = Variable<int>(urgesResistedToday);
    if (!nullToAbsent || urgesResistedDateKey != null) {
      map['urges_resisted_date_key'] = Variable<String>(urgesResistedDateKey);
    }
    if (!nullToAbsent || weeklyQuestWeekKey != null) {
      map['weekly_quest_week_key'] = Variable<String>(weeklyQuestWeekKey);
    }
    map['weekly_urges_resisted'] = Variable<int>(weeklyUrgesResisted);
    map['weekly_clean_days'] = Variable<int>(weeklyCleanDays);
    map['weekly_sleep_nights'] = Variable<int>(weeklySleepNights);
    map['weekly_claimed_mask'] = Variable<int>(weeklyClaimedMask);
    map['last_celebrated_life_stage'] = Variable<int>(lastCelebratedLifeStage);
    map['best_streak_days'] = Variable<int>(bestStreakDays);
    map['selected_biome_index'] = Variable<int>(selectedBiomeIndex);
    map['pomodoro_ends_at_epoch_ms'] = Variable<int>(pomodoroEndsAtEpochMs);
    map['pomodoro_duration_minutes'] = Variable<int>(pomodoroDurationMinutes);
    map['pomodoro_sessions_completed'] = Variable<int>(
      pomodoroSessionsCompleted,
    );
    map['sound_effects_enabled'] = Variable<bool>(soundEffectsEnabled);
    map['pomodoro_soundscape'] = Variable<String>(pomodoroSoundscape);
    map['pomodoro_break_ends_at_epoch_ms'] = Variable<int>(
      pomodoroBreakEndsAtEpochMs,
    );
    map['urge_points_progress'] = Variable<int>(urgePointsProgress);
    map['last_urge_recorded_at_epoch_ms'] = Variable<int>(
      lastUrgeRecordedAtEpochMs,
    );
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      onboardingCompleted: Value(onboardingCompleted),
      breakPassDurationMinutes: Value(breakPassDurationMinutes),
      focusLockPaused: Value(focusLockPaused),
      themeModeIndex: Value(themeModeIndex),
      simUsageAccessGranted: Value(simUsageAccessGranted),
      simAccessibilityGranted: Value(simAccessibilityGranted),
      notificationsEnabled: Value(notificationsEnabled),
      eveningRecapHour: Value(eveningRecapHour),
      eveningRecapMinute: Value(eveningRecapMinute),
      statusBarPetEnabled: Value(statusBarPetEnabled),
      lastCuredDateKey: lastCuredDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(lastCuredDateKey),
      curedAtMinutes: Value(curedAtMinutes),
      sleepStartHour: Value(sleepStartHour),
      sleepStartMinute: Value(sleepStartMinute),
      sleepEndHour: Value(sleepEndHour),
      sleepEndMinute: Value(sleepEndMinute),
      lateNightPenaltyMinutes: Value(lateNightPenaltyMinutes),
      lateNightDateKey: lateNightDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(lateNightDateKey),
      simLateNight: Value(simLateNight),
      pausedUntilEpochMs: Value(pausedUntilEpochMs),
      lastPauseDateKey: lastPauseDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(lastPauseDateKey),
      streakDays: Value(streakDays),
      lastRewardedDateKey: lastRewardedDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(lastRewardedDateKey),
      bonusFocusMinutes: Value(bonusFocusMinutes),
      diedAtEpochMs: Value(diedAtEpochMs),
      familyLost: Value(familyLost),
      enforcementOffsetsJson: Value(enforcementOffsetsJson),
      enforcementOffsetsDateKey:
          enforcementOffsetsDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(enforcementOffsetsDateKey),
      notificationGraceEnabled: Value(notificationGraceEnabled),
      urgesResistedTotal: Value(urgesResistedTotal),
      urgesResistedToday: Value(urgesResistedToday),
      urgesResistedDateKey: urgesResistedDateKey == null && nullToAbsent
          ? const Value.absent()
          : Value(urgesResistedDateKey),
      weeklyQuestWeekKey: weeklyQuestWeekKey == null && nullToAbsent
          ? const Value.absent()
          : Value(weeklyQuestWeekKey),
      weeklyUrgesResisted: Value(weeklyUrgesResisted),
      weeklyCleanDays: Value(weeklyCleanDays),
      weeklySleepNights: Value(weeklySleepNights),
      weeklyClaimedMask: Value(weeklyClaimedMask),
      lastCelebratedLifeStage: Value(lastCelebratedLifeStage),
      bestStreakDays: Value(bestStreakDays),
      selectedBiomeIndex: Value(selectedBiomeIndex),
      pomodoroEndsAtEpochMs: Value(pomodoroEndsAtEpochMs),
      pomodoroDurationMinutes: Value(pomodoroDurationMinutes),
      pomodoroSessionsCompleted: Value(pomodoroSessionsCompleted),
      soundEffectsEnabled: Value(soundEffectsEnabled),
      pomodoroSoundscape: Value(pomodoroSoundscape),
      pomodoroBreakEndsAtEpochMs: Value(pomodoroBreakEndsAtEpochMs),
      urgePointsProgress: Value(urgePointsProgress),
      lastUrgeRecordedAtEpochMs: Value(lastUrgeRecordedAtEpochMs),
    );
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
      id: serializer.fromJson<int>(json['id']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      breakPassDurationMinutes: serializer.fromJson<int>(
        json['breakPassDurationMinutes'],
      ),
      focusLockPaused: serializer.fromJson<bool>(json['focusLockPaused']),
      themeModeIndex: serializer.fromJson<int>(json['themeModeIndex']),
      simUsageAccessGranted: serializer.fromJson<bool>(
        json['simUsageAccessGranted'],
      ),
      simAccessibilityGranted: serializer.fromJson<bool>(
        json['simAccessibilityGranted'],
      ),
      notificationsEnabled: serializer.fromJson<bool>(
        json['notificationsEnabled'],
      ),
      eveningRecapHour: serializer.fromJson<int>(json['eveningRecapHour']),
      eveningRecapMinute: serializer.fromJson<int>(json['eveningRecapMinute']),
      statusBarPetEnabled: serializer.fromJson<bool>(
        json['statusBarPetEnabled'],
      ),
      lastCuredDateKey: serializer.fromJson<String?>(json['lastCuredDateKey']),
      curedAtMinutes: serializer.fromJson<int>(json['curedAtMinutes']),
      sleepStartHour: serializer.fromJson<int>(json['sleepStartHour']),
      sleepStartMinute: serializer.fromJson<int>(json['sleepStartMinute']),
      sleepEndHour: serializer.fromJson<int>(json['sleepEndHour']),
      sleepEndMinute: serializer.fromJson<int>(json['sleepEndMinute']),
      lateNightPenaltyMinutes: serializer.fromJson<int>(
        json['lateNightPenaltyMinutes'],
      ),
      lateNightDateKey: serializer.fromJson<String?>(json['lateNightDateKey']),
      simLateNight: serializer.fromJson<bool>(json['simLateNight']),
      pausedUntilEpochMs: serializer.fromJson<int>(json['pausedUntilEpochMs']),
      lastPauseDateKey: serializer.fromJson<String?>(json['lastPauseDateKey']),
      streakDays: serializer.fromJson<int>(json['streakDays']),
      lastRewardedDateKey: serializer.fromJson<String?>(
        json['lastRewardedDateKey'],
      ),
      bonusFocusMinutes: serializer.fromJson<int>(json['bonusFocusMinutes']),
      diedAtEpochMs: serializer.fromJson<int>(json['diedAtEpochMs']),
      familyLost: serializer.fromJson<bool>(json['familyLost']),
      enforcementOffsetsJson: serializer.fromJson<String>(
        json['enforcementOffsetsJson'],
      ),
      enforcementOffsetsDateKey: serializer.fromJson<String?>(
        json['enforcementOffsetsDateKey'],
      ),
      notificationGraceEnabled: serializer.fromJson<bool>(
        json['notificationGraceEnabled'],
      ),
      urgesResistedTotal: serializer.fromJson<int>(json['urgesResistedTotal']),
      urgesResistedToday: serializer.fromJson<int>(json['urgesResistedToday']),
      urgesResistedDateKey: serializer.fromJson<String?>(
        json['urgesResistedDateKey'],
      ),
      weeklyQuestWeekKey: serializer.fromJson<String?>(
        json['weeklyQuestWeekKey'],
      ),
      weeklyUrgesResisted: serializer.fromJson<int>(
        json['weeklyUrgesResisted'],
      ),
      weeklyCleanDays: serializer.fromJson<int>(json['weeklyCleanDays']),
      weeklySleepNights: serializer.fromJson<int>(json['weeklySleepNights']),
      weeklyClaimedMask: serializer.fromJson<int>(json['weeklyClaimedMask']),
      lastCelebratedLifeStage: serializer.fromJson<int>(
        json['lastCelebratedLifeStage'],
      ),
      bestStreakDays: serializer.fromJson<int>(json['bestStreakDays']),
      selectedBiomeIndex: serializer.fromJson<int>(json['selectedBiomeIndex']),
      pomodoroEndsAtEpochMs: serializer.fromJson<int>(
        json['pomodoroEndsAtEpochMs'],
      ),
      pomodoroDurationMinutes: serializer.fromJson<int>(
        json['pomodoroDurationMinutes'],
      ),
      pomodoroSessionsCompleted: serializer.fromJson<int>(
        json['pomodoroSessionsCompleted'],
      ),
      soundEffectsEnabled: serializer.fromJson<bool>(
        json['soundEffectsEnabled'],
      ),
      pomodoroSoundscape: serializer.fromJson<String>(
        json['pomodoroSoundscape'],
      ),
      pomodoroBreakEndsAtEpochMs: serializer.fromJson<int>(
        json['pomodoroBreakEndsAtEpochMs'],
      ),
      urgePointsProgress: serializer.fromJson<int>(json['urgePointsProgress']),
      lastUrgeRecordedAtEpochMs: serializer.fromJson<int>(
        json['lastUrgeRecordedAtEpochMs'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'breakPassDurationMinutes': serializer.toJson<int>(
        breakPassDurationMinutes,
      ),
      'focusLockPaused': serializer.toJson<bool>(focusLockPaused),
      'themeModeIndex': serializer.toJson<int>(themeModeIndex),
      'simUsageAccessGranted': serializer.toJson<bool>(simUsageAccessGranted),
      'simAccessibilityGranted': serializer.toJson<bool>(
        simAccessibilityGranted,
      ),
      'notificationsEnabled': serializer.toJson<bool>(notificationsEnabled),
      'eveningRecapHour': serializer.toJson<int>(eveningRecapHour),
      'eveningRecapMinute': serializer.toJson<int>(eveningRecapMinute),
      'statusBarPetEnabled': serializer.toJson<bool>(statusBarPetEnabled),
      'lastCuredDateKey': serializer.toJson<String?>(lastCuredDateKey),
      'curedAtMinutes': serializer.toJson<int>(curedAtMinutes),
      'sleepStartHour': serializer.toJson<int>(sleepStartHour),
      'sleepStartMinute': serializer.toJson<int>(sleepStartMinute),
      'sleepEndHour': serializer.toJson<int>(sleepEndHour),
      'sleepEndMinute': serializer.toJson<int>(sleepEndMinute),
      'lateNightPenaltyMinutes': serializer.toJson<int>(
        lateNightPenaltyMinutes,
      ),
      'lateNightDateKey': serializer.toJson<String?>(lateNightDateKey),
      'simLateNight': serializer.toJson<bool>(simLateNight),
      'pausedUntilEpochMs': serializer.toJson<int>(pausedUntilEpochMs),
      'lastPauseDateKey': serializer.toJson<String?>(lastPauseDateKey),
      'streakDays': serializer.toJson<int>(streakDays),
      'lastRewardedDateKey': serializer.toJson<String?>(lastRewardedDateKey),
      'bonusFocusMinutes': serializer.toJson<int>(bonusFocusMinutes),
      'diedAtEpochMs': serializer.toJson<int>(diedAtEpochMs),
      'familyLost': serializer.toJson<bool>(familyLost),
      'enforcementOffsetsJson': serializer.toJson<String>(
        enforcementOffsetsJson,
      ),
      'enforcementOffsetsDateKey': serializer.toJson<String?>(
        enforcementOffsetsDateKey,
      ),
      'notificationGraceEnabled': serializer.toJson<bool>(
        notificationGraceEnabled,
      ),
      'urgesResistedTotal': serializer.toJson<int>(urgesResistedTotal),
      'urgesResistedToday': serializer.toJson<int>(urgesResistedToday),
      'urgesResistedDateKey': serializer.toJson<String?>(urgesResistedDateKey),
      'weeklyQuestWeekKey': serializer.toJson<String?>(weeklyQuestWeekKey),
      'weeklyUrgesResisted': serializer.toJson<int>(weeklyUrgesResisted),
      'weeklyCleanDays': serializer.toJson<int>(weeklyCleanDays),
      'weeklySleepNights': serializer.toJson<int>(weeklySleepNights),
      'weeklyClaimedMask': serializer.toJson<int>(weeklyClaimedMask),
      'lastCelebratedLifeStage': serializer.toJson<int>(
        lastCelebratedLifeStage,
      ),
      'bestStreakDays': serializer.toJson<int>(bestStreakDays),
      'selectedBiomeIndex': serializer.toJson<int>(selectedBiomeIndex),
      'pomodoroEndsAtEpochMs': serializer.toJson<int>(pomodoroEndsAtEpochMs),
      'pomodoroDurationMinutes': serializer.toJson<int>(
        pomodoroDurationMinutes,
      ),
      'pomodoroSessionsCompleted': serializer.toJson<int>(
        pomodoroSessionsCompleted,
      ),
      'soundEffectsEnabled': serializer.toJson<bool>(soundEffectsEnabled),
      'pomodoroSoundscape': serializer.toJson<String>(pomodoroSoundscape),
      'pomodoroBreakEndsAtEpochMs': serializer.toJson<int>(
        pomodoroBreakEndsAtEpochMs,
      ),
      'urgePointsProgress': serializer.toJson<int>(urgePointsProgress),
      'lastUrgeRecordedAtEpochMs': serializer.toJson<int>(
        lastUrgeRecordedAtEpochMs,
      ),
    };
  }

  AppSetting copyWith({
    int? id,
    bool? onboardingCompleted,
    int? breakPassDurationMinutes,
    bool? focusLockPaused,
    int? themeModeIndex,
    bool? simUsageAccessGranted,
    bool? simAccessibilityGranted,
    bool? notificationsEnabled,
    int? eveningRecapHour,
    int? eveningRecapMinute,
    bool? statusBarPetEnabled,
    Value<String?> lastCuredDateKey = const Value.absent(),
    int? curedAtMinutes,
    int? sleepStartHour,
    int? sleepStartMinute,
    int? sleepEndHour,
    int? sleepEndMinute,
    int? lateNightPenaltyMinutes,
    Value<String?> lateNightDateKey = const Value.absent(),
    bool? simLateNight,
    int? pausedUntilEpochMs,
    Value<String?> lastPauseDateKey = const Value.absent(),
    int? streakDays,
    Value<String?> lastRewardedDateKey = const Value.absent(),
    int? bonusFocusMinutes,
    int? diedAtEpochMs,
    bool? familyLost,
    String? enforcementOffsetsJson,
    Value<String?> enforcementOffsetsDateKey = const Value.absent(),
    bool? notificationGraceEnabled,
    int? urgesResistedTotal,
    int? urgesResistedToday,
    Value<String?> urgesResistedDateKey = const Value.absent(),
    Value<String?> weeklyQuestWeekKey = const Value.absent(),
    int? weeklyUrgesResisted,
    int? weeklyCleanDays,
    int? weeklySleepNights,
    int? weeklyClaimedMask,
    int? lastCelebratedLifeStage,
    int? bestStreakDays,
    int? selectedBiomeIndex,
    int? pomodoroEndsAtEpochMs,
    int? pomodoroDurationMinutes,
    int? pomodoroSessionsCompleted,
    bool? soundEffectsEnabled,
    String? pomodoroSoundscape,
    int? pomodoroBreakEndsAtEpochMs,
    int? urgePointsProgress,
    int? lastUrgeRecordedAtEpochMs,
  }) => AppSetting(
    id: id ?? this.id,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    breakPassDurationMinutes:
        breakPassDurationMinutes ?? this.breakPassDurationMinutes,
    focusLockPaused: focusLockPaused ?? this.focusLockPaused,
    themeModeIndex: themeModeIndex ?? this.themeModeIndex,
    simUsageAccessGranted: simUsageAccessGranted ?? this.simUsageAccessGranted,
    simAccessibilityGranted:
        simAccessibilityGranted ?? this.simAccessibilityGranted,
    notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
    eveningRecapHour: eveningRecapHour ?? this.eveningRecapHour,
    eveningRecapMinute: eveningRecapMinute ?? this.eveningRecapMinute,
    statusBarPetEnabled: statusBarPetEnabled ?? this.statusBarPetEnabled,
    lastCuredDateKey: lastCuredDateKey.present
        ? lastCuredDateKey.value
        : this.lastCuredDateKey,
    curedAtMinutes: curedAtMinutes ?? this.curedAtMinutes,
    sleepStartHour: sleepStartHour ?? this.sleepStartHour,
    sleepStartMinute: sleepStartMinute ?? this.sleepStartMinute,
    sleepEndHour: sleepEndHour ?? this.sleepEndHour,
    sleepEndMinute: sleepEndMinute ?? this.sleepEndMinute,
    lateNightPenaltyMinutes:
        lateNightPenaltyMinutes ?? this.lateNightPenaltyMinutes,
    lateNightDateKey: lateNightDateKey.present
        ? lateNightDateKey.value
        : this.lateNightDateKey,
    simLateNight: simLateNight ?? this.simLateNight,
    pausedUntilEpochMs: pausedUntilEpochMs ?? this.pausedUntilEpochMs,
    lastPauseDateKey: lastPauseDateKey.present
        ? lastPauseDateKey.value
        : this.lastPauseDateKey,
    streakDays: streakDays ?? this.streakDays,
    lastRewardedDateKey: lastRewardedDateKey.present
        ? lastRewardedDateKey.value
        : this.lastRewardedDateKey,
    bonusFocusMinutes: bonusFocusMinutes ?? this.bonusFocusMinutes,
    diedAtEpochMs: diedAtEpochMs ?? this.diedAtEpochMs,
    familyLost: familyLost ?? this.familyLost,
    enforcementOffsetsJson:
        enforcementOffsetsJson ?? this.enforcementOffsetsJson,
    enforcementOffsetsDateKey: enforcementOffsetsDateKey.present
        ? enforcementOffsetsDateKey.value
        : this.enforcementOffsetsDateKey,
    notificationGraceEnabled:
        notificationGraceEnabled ?? this.notificationGraceEnabled,
    urgesResistedTotal: urgesResistedTotal ?? this.urgesResistedTotal,
    urgesResistedToday: urgesResistedToday ?? this.urgesResistedToday,
    urgesResistedDateKey: urgesResistedDateKey.present
        ? urgesResistedDateKey.value
        : this.urgesResistedDateKey,
    weeklyQuestWeekKey: weeklyQuestWeekKey.present
        ? weeklyQuestWeekKey.value
        : this.weeklyQuestWeekKey,
    weeklyUrgesResisted: weeklyUrgesResisted ?? this.weeklyUrgesResisted,
    weeklyCleanDays: weeklyCleanDays ?? this.weeklyCleanDays,
    weeklySleepNights: weeklySleepNights ?? this.weeklySleepNights,
    weeklyClaimedMask: weeklyClaimedMask ?? this.weeklyClaimedMask,
    lastCelebratedLifeStage:
        lastCelebratedLifeStage ?? this.lastCelebratedLifeStage,
    bestStreakDays: bestStreakDays ?? this.bestStreakDays,
    selectedBiomeIndex: selectedBiomeIndex ?? this.selectedBiomeIndex,
    pomodoroEndsAtEpochMs: pomodoroEndsAtEpochMs ?? this.pomodoroEndsAtEpochMs,
    pomodoroDurationMinutes:
        pomodoroDurationMinutes ?? this.pomodoroDurationMinutes,
    pomodoroSessionsCompleted:
        pomodoroSessionsCompleted ?? this.pomodoroSessionsCompleted,
    soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
    pomodoroSoundscape: pomodoroSoundscape ?? this.pomodoroSoundscape,
    pomodoroBreakEndsAtEpochMs:
        pomodoroBreakEndsAtEpochMs ?? this.pomodoroBreakEndsAtEpochMs,
    urgePointsProgress: urgePointsProgress ?? this.urgePointsProgress,
    lastUrgeRecordedAtEpochMs:
        lastUrgeRecordedAtEpochMs ?? this.lastUrgeRecordedAtEpochMs,
  );
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      id: data.id.present ? data.id.value : this.id,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      breakPassDurationMinutes: data.breakPassDurationMinutes.present
          ? data.breakPassDurationMinutes.value
          : this.breakPassDurationMinutes,
      focusLockPaused: data.focusLockPaused.present
          ? data.focusLockPaused.value
          : this.focusLockPaused,
      themeModeIndex: data.themeModeIndex.present
          ? data.themeModeIndex.value
          : this.themeModeIndex,
      simUsageAccessGranted: data.simUsageAccessGranted.present
          ? data.simUsageAccessGranted.value
          : this.simUsageAccessGranted,
      simAccessibilityGranted: data.simAccessibilityGranted.present
          ? data.simAccessibilityGranted.value
          : this.simAccessibilityGranted,
      notificationsEnabled: data.notificationsEnabled.present
          ? data.notificationsEnabled.value
          : this.notificationsEnabled,
      eveningRecapHour: data.eveningRecapHour.present
          ? data.eveningRecapHour.value
          : this.eveningRecapHour,
      eveningRecapMinute: data.eveningRecapMinute.present
          ? data.eveningRecapMinute.value
          : this.eveningRecapMinute,
      statusBarPetEnabled: data.statusBarPetEnabled.present
          ? data.statusBarPetEnabled.value
          : this.statusBarPetEnabled,
      lastCuredDateKey: data.lastCuredDateKey.present
          ? data.lastCuredDateKey.value
          : this.lastCuredDateKey,
      curedAtMinutes: data.curedAtMinutes.present
          ? data.curedAtMinutes.value
          : this.curedAtMinutes,
      sleepStartHour: data.sleepStartHour.present
          ? data.sleepStartHour.value
          : this.sleepStartHour,
      sleepStartMinute: data.sleepStartMinute.present
          ? data.sleepStartMinute.value
          : this.sleepStartMinute,
      sleepEndHour: data.sleepEndHour.present
          ? data.sleepEndHour.value
          : this.sleepEndHour,
      sleepEndMinute: data.sleepEndMinute.present
          ? data.sleepEndMinute.value
          : this.sleepEndMinute,
      lateNightPenaltyMinutes: data.lateNightPenaltyMinutes.present
          ? data.lateNightPenaltyMinutes.value
          : this.lateNightPenaltyMinutes,
      lateNightDateKey: data.lateNightDateKey.present
          ? data.lateNightDateKey.value
          : this.lateNightDateKey,
      simLateNight: data.simLateNight.present
          ? data.simLateNight.value
          : this.simLateNight,
      pausedUntilEpochMs: data.pausedUntilEpochMs.present
          ? data.pausedUntilEpochMs.value
          : this.pausedUntilEpochMs,
      lastPauseDateKey: data.lastPauseDateKey.present
          ? data.lastPauseDateKey.value
          : this.lastPauseDateKey,
      streakDays: data.streakDays.present
          ? data.streakDays.value
          : this.streakDays,
      lastRewardedDateKey: data.lastRewardedDateKey.present
          ? data.lastRewardedDateKey.value
          : this.lastRewardedDateKey,
      bonusFocusMinutes: data.bonusFocusMinutes.present
          ? data.bonusFocusMinutes.value
          : this.bonusFocusMinutes,
      diedAtEpochMs: data.diedAtEpochMs.present
          ? data.diedAtEpochMs.value
          : this.diedAtEpochMs,
      familyLost: data.familyLost.present
          ? data.familyLost.value
          : this.familyLost,
      enforcementOffsetsJson: data.enforcementOffsetsJson.present
          ? data.enforcementOffsetsJson.value
          : this.enforcementOffsetsJson,
      enforcementOffsetsDateKey: data.enforcementOffsetsDateKey.present
          ? data.enforcementOffsetsDateKey.value
          : this.enforcementOffsetsDateKey,
      notificationGraceEnabled: data.notificationGraceEnabled.present
          ? data.notificationGraceEnabled.value
          : this.notificationGraceEnabled,
      urgesResistedTotal: data.urgesResistedTotal.present
          ? data.urgesResistedTotal.value
          : this.urgesResistedTotal,
      urgesResistedToday: data.urgesResistedToday.present
          ? data.urgesResistedToday.value
          : this.urgesResistedToday,
      urgesResistedDateKey: data.urgesResistedDateKey.present
          ? data.urgesResistedDateKey.value
          : this.urgesResistedDateKey,
      weeklyQuestWeekKey: data.weeklyQuestWeekKey.present
          ? data.weeklyQuestWeekKey.value
          : this.weeklyQuestWeekKey,
      weeklyUrgesResisted: data.weeklyUrgesResisted.present
          ? data.weeklyUrgesResisted.value
          : this.weeklyUrgesResisted,
      weeklyCleanDays: data.weeklyCleanDays.present
          ? data.weeklyCleanDays.value
          : this.weeklyCleanDays,
      weeklySleepNights: data.weeklySleepNights.present
          ? data.weeklySleepNights.value
          : this.weeklySleepNights,
      weeklyClaimedMask: data.weeklyClaimedMask.present
          ? data.weeklyClaimedMask.value
          : this.weeklyClaimedMask,
      lastCelebratedLifeStage: data.lastCelebratedLifeStage.present
          ? data.lastCelebratedLifeStage.value
          : this.lastCelebratedLifeStage,
      bestStreakDays: data.bestStreakDays.present
          ? data.bestStreakDays.value
          : this.bestStreakDays,
      selectedBiomeIndex: data.selectedBiomeIndex.present
          ? data.selectedBiomeIndex.value
          : this.selectedBiomeIndex,
      pomodoroEndsAtEpochMs: data.pomodoroEndsAtEpochMs.present
          ? data.pomodoroEndsAtEpochMs.value
          : this.pomodoroEndsAtEpochMs,
      pomodoroDurationMinutes: data.pomodoroDurationMinutes.present
          ? data.pomodoroDurationMinutes.value
          : this.pomodoroDurationMinutes,
      pomodoroSessionsCompleted: data.pomodoroSessionsCompleted.present
          ? data.pomodoroSessionsCompleted.value
          : this.pomodoroSessionsCompleted,
      soundEffectsEnabled: data.soundEffectsEnabled.present
          ? data.soundEffectsEnabled.value
          : this.soundEffectsEnabled,
      pomodoroSoundscape: data.pomodoroSoundscape.present
          ? data.pomodoroSoundscape.value
          : this.pomodoroSoundscape,
      pomodoroBreakEndsAtEpochMs: data.pomodoroBreakEndsAtEpochMs.present
          ? data.pomodoroBreakEndsAtEpochMs.value
          : this.pomodoroBreakEndsAtEpochMs,
      urgePointsProgress: data.urgePointsProgress.present
          ? data.urgePointsProgress.value
          : this.urgePointsProgress,
      lastUrgeRecordedAtEpochMs: data.lastUrgeRecordedAtEpochMs.present
          ? data.lastUrgeRecordedAtEpochMs.value
          : this.lastUrgeRecordedAtEpochMs,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
          ..write('id: $id, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('breakPassDurationMinutes: $breakPassDurationMinutes, ')
          ..write('focusLockPaused: $focusLockPaused, ')
          ..write('themeModeIndex: $themeModeIndex, ')
          ..write('simUsageAccessGranted: $simUsageAccessGranted, ')
          ..write('simAccessibilityGranted: $simAccessibilityGranted, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('eveningRecapHour: $eveningRecapHour, ')
          ..write('eveningRecapMinute: $eveningRecapMinute, ')
          ..write('statusBarPetEnabled: $statusBarPetEnabled, ')
          ..write('lastCuredDateKey: $lastCuredDateKey, ')
          ..write('curedAtMinutes: $curedAtMinutes, ')
          ..write('sleepStartHour: $sleepStartHour, ')
          ..write('sleepStartMinute: $sleepStartMinute, ')
          ..write('sleepEndHour: $sleepEndHour, ')
          ..write('sleepEndMinute: $sleepEndMinute, ')
          ..write('lateNightPenaltyMinutes: $lateNightPenaltyMinutes, ')
          ..write('lateNightDateKey: $lateNightDateKey, ')
          ..write('simLateNight: $simLateNight, ')
          ..write('pausedUntilEpochMs: $pausedUntilEpochMs, ')
          ..write('lastPauseDateKey: $lastPauseDateKey, ')
          ..write('streakDays: $streakDays, ')
          ..write('lastRewardedDateKey: $lastRewardedDateKey, ')
          ..write('bonusFocusMinutes: $bonusFocusMinutes, ')
          ..write('diedAtEpochMs: $diedAtEpochMs, ')
          ..write('familyLost: $familyLost, ')
          ..write('enforcementOffsetsJson: $enforcementOffsetsJson, ')
          ..write('enforcementOffsetsDateKey: $enforcementOffsetsDateKey, ')
          ..write('notificationGraceEnabled: $notificationGraceEnabled, ')
          ..write('urgesResistedTotal: $urgesResistedTotal, ')
          ..write('urgesResistedToday: $urgesResistedToday, ')
          ..write('urgesResistedDateKey: $urgesResistedDateKey, ')
          ..write('weeklyQuestWeekKey: $weeklyQuestWeekKey, ')
          ..write('weeklyUrgesResisted: $weeklyUrgesResisted, ')
          ..write('weeklyCleanDays: $weeklyCleanDays, ')
          ..write('weeklySleepNights: $weeklySleepNights, ')
          ..write('weeklyClaimedMask: $weeklyClaimedMask, ')
          ..write('lastCelebratedLifeStage: $lastCelebratedLifeStage, ')
          ..write('bestStreakDays: $bestStreakDays, ')
          ..write('selectedBiomeIndex: $selectedBiomeIndex, ')
          ..write('pomodoroEndsAtEpochMs: $pomodoroEndsAtEpochMs, ')
          ..write('pomodoroDurationMinutes: $pomodoroDurationMinutes, ')
          ..write('pomodoroSessionsCompleted: $pomodoroSessionsCompleted, ')
          ..write('soundEffectsEnabled: $soundEffectsEnabled, ')
          ..write('pomodoroSoundscape: $pomodoroSoundscape, ')
          ..write('pomodoroBreakEndsAtEpochMs: $pomodoroBreakEndsAtEpochMs, ')
          ..write('urgePointsProgress: $urgePointsProgress, ')
          ..write('lastUrgeRecordedAtEpochMs: $lastUrgeRecordedAtEpochMs')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    onboardingCompleted,
    breakPassDurationMinutes,
    focusLockPaused,
    themeModeIndex,
    simUsageAccessGranted,
    simAccessibilityGranted,
    notificationsEnabled,
    eveningRecapHour,
    eveningRecapMinute,
    statusBarPetEnabled,
    lastCuredDateKey,
    curedAtMinutes,
    sleepStartHour,
    sleepStartMinute,
    sleepEndHour,
    sleepEndMinute,
    lateNightPenaltyMinutes,
    lateNightDateKey,
    simLateNight,
    pausedUntilEpochMs,
    lastPauseDateKey,
    streakDays,
    lastRewardedDateKey,
    bonusFocusMinutes,
    diedAtEpochMs,
    familyLost,
    enforcementOffsetsJson,
    enforcementOffsetsDateKey,
    notificationGraceEnabled,
    urgesResistedTotal,
    urgesResistedToday,
    urgesResistedDateKey,
    weeklyQuestWeekKey,
    weeklyUrgesResisted,
    weeklyCleanDays,
    weeklySleepNights,
    weeklyClaimedMask,
    lastCelebratedLifeStage,
    bestStreakDays,
    selectedBiomeIndex,
    pomodoroEndsAtEpochMs,
    pomodoroDurationMinutes,
    pomodoroSessionsCompleted,
    soundEffectsEnabled,
    pomodoroSoundscape,
    pomodoroBreakEndsAtEpochMs,
    urgePointsProgress,
    lastUrgeRecordedAtEpochMs,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSetting &&
          other.id == this.id &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.breakPassDurationMinutes == this.breakPassDurationMinutes &&
          other.focusLockPaused == this.focusLockPaused &&
          other.themeModeIndex == this.themeModeIndex &&
          other.simUsageAccessGranted == this.simUsageAccessGranted &&
          other.simAccessibilityGranted == this.simAccessibilityGranted &&
          other.notificationsEnabled == this.notificationsEnabled &&
          other.eveningRecapHour == this.eveningRecapHour &&
          other.eveningRecapMinute == this.eveningRecapMinute &&
          other.statusBarPetEnabled == this.statusBarPetEnabled &&
          other.lastCuredDateKey == this.lastCuredDateKey &&
          other.curedAtMinutes == this.curedAtMinutes &&
          other.sleepStartHour == this.sleepStartHour &&
          other.sleepStartMinute == this.sleepStartMinute &&
          other.sleepEndHour == this.sleepEndHour &&
          other.sleepEndMinute == this.sleepEndMinute &&
          other.lateNightPenaltyMinutes == this.lateNightPenaltyMinutes &&
          other.lateNightDateKey == this.lateNightDateKey &&
          other.simLateNight == this.simLateNight &&
          other.pausedUntilEpochMs == this.pausedUntilEpochMs &&
          other.lastPauseDateKey == this.lastPauseDateKey &&
          other.streakDays == this.streakDays &&
          other.lastRewardedDateKey == this.lastRewardedDateKey &&
          other.bonusFocusMinutes == this.bonusFocusMinutes &&
          other.diedAtEpochMs == this.diedAtEpochMs &&
          other.familyLost == this.familyLost &&
          other.enforcementOffsetsJson == this.enforcementOffsetsJson &&
          other.enforcementOffsetsDateKey == this.enforcementOffsetsDateKey &&
          other.notificationGraceEnabled == this.notificationGraceEnabled &&
          other.urgesResistedTotal == this.urgesResistedTotal &&
          other.urgesResistedToday == this.urgesResistedToday &&
          other.urgesResistedDateKey == this.urgesResistedDateKey &&
          other.weeklyQuestWeekKey == this.weeklyQuestWeekKey &&
          other.weeklyUrgesResisted == this.weeklyUrgesResisted &&
          other.weeklyCleanDays == this.weeklyCleanDays &&
          other.weeklySleepNights == this.weeklySleepNights &&
          other.weeklyClaimedMask == this.weeklyClaimedMask &&
          other.lastCelebratedLifeStage == this.lastCelebratedLifeStage &&
          other.bestStreakDays == this.bestStreakDays &&
          other.selectedBiomeIndex == this.selectedBiomeIndex &&
          other.pomodoroEndsAtEpochMs == this.pomodoroEndsAtEpochMs &&
          other.pomodoroDurationMinutes == this.pomodoroDurationMinutes &&
          other.pomodoroSessionsCompleted == this.pomodoroSessionsCompleted &&
          other.soundEffectsEnabled == this.soundEffectsEnabled &&
          other.pomodoroSoundscape == this.pomodoroSoundscape &&
          other.pomodoroBreakEndsAtEpochMs == this.pomodoroBreakEndsAtEpochMs &&
          other.urgePointsProgress == this.urgePointsProgress &&
          other.lastUrgeRecordedAtEpochMs == this.lastUrgeRecordedAtEpochMs);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<int> id;
  final Value<bool> onboardingCompleted;
  final Value<int> breakPassDurationMinutes;
  final Value<bool> focusLockPaused;
  final Value<int> themeModeIndex;
  final Value<bool> simUsageAccessGranted;
  final Value<bool> simAccessibilityGranted;
  final Value<bool> notificationsEnabled;
  final Value<int> eveningRecapHour;
  final Value<int> eveningRecapMinute;
  final Value<bool> statusBarPetEnabled;
  final Value<String?> lastCuredDateKey;
  final Value<int> curedAtMinutes;
  final Value<int> sleepStartHour;
  final Value<int> sleepStartMinute;
  final Value<int> sleepEndHour;
  final Value<int> sleepEndMinute;
  final Value<int> lateNightPenaltyMinutes;
  final Value<String?> lateNightDateKey;
  final Value<bool> simLateNight;
  final Value<int> pausedUntilEpochMs;
  final Value<String?> lastPauseDateKey;
  final Value<int> streakDays;
  final Value<String?> lastRewardedDateKey;
  final Value<int> bonusFocusMinutes;
  final Value<int> diedAtEpochMs;
  final Value<bool> familyLost;
  final Value<String> enforcementOffsetsJson;
  final Value<String?> enforcementOffsetsDateKey;
  final Value<bool> notificationGraceEnabled;
  final Value<int> urgesResistedTotal;
  final Value<int> urgesResistedToday;
  final Value<String?> urgesResistedDateKey;
  final Value<String?> weeklyQuestWeekKey;
  final Value<int> weeklyUrgesResisted;
  final Value<int> weeklyCleanDays;
  final Value<int> weeklySleepNights;
  final Value<int> weeklyClaimedMask;
  final Value<int> lastCelebratedLifeStage;
  final Value<int> bestStreakDays;
  final Value<int> selectedBiomeIndex;
  final Value<int> pomodoroEndsAtEpochMs;
  final Value<int> pomodoroDurationMinutes;
  final Value<int> pomodoroSessionsCompleted;
  final Value<bool> soundEffectsEnabled;
  final Value<String> pomodoroSoundscape;
  final Value<int> pomodoroBreakEndsAtEpochMs;
  final Value<int> urgePointsProgress;
  final Value<int> lastUrgeRecordedAtEpochMs;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.breakPassDurationMinutes = const Value.absent(),
    this.focusLockPaused = const Value.absent(),
    this.themeModeIndex = const Value.absent(),
    this.simUsageAccessGranted = const Value.absent(),
    this.simAccessibilityGranted = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.eveningRecapHour = const Value.absent(),
    this.eveningRecapMinute = const Value.absent(),
    this.statusBarPetEnabled = const Value.absent(),
    this.lastCuredDateKey = const Value.absent(),
    this.curedAtMinutes = const Value.absent(),
    this.sleepStartHour = const Value.absent(),
    this.sleepStartMinute = const Value.absent(),
    this.sleepEndHour = const Value.absent(),
    this.sleepEndMinute = const Value.absent(),
    this.lateNightPenaltyMinutes = const Value.absent(),
    this.lateNightDateKey = const Value.absent(),
    this.simLateNight = const Value.absent(),
    this.pausedUntilEpochMs = const Value.absent(),
    this.lastPauseDateKey = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.lastRewardedDateKey = const Value.absent(),
    this.bonusFocusMinutes = const Value.absent(),
    this.diedAtEpochMs = const Value.absent(),
    this.familyLost = const Value.absent(),
    this.enforcementOffsetsJson = const Value.absent(),
    this.enforcementOffsetsDateKey = const Value.absent(),
    this.notificationGraceEnabled = const Value.absent(),
    this.urgesResistedTotal = const Value.absent(),
    this.urgesResistedToday = const Value.absent(),
    this.urgesResistedDateKey = const Value.absent(),
    this.weeklyQuestWeekKey = const Value.absent(),
    this.weeklyUrgesResisted = const Value.absent(),
    this.weeklyCleanDays = const Value.absent(),
    this.weeklySleepNights = const Value.absent(),
    this.weeklyClaimedMask = const Value.absent(),
    this.lastCelebratedLifeStage = const Value.absent(),
    this.bestStreakDays = const Value.absent(),
    this.selectedBiomeIndex = const Value.absent(),
    this.pomodoroEndsAtEpochMs = const Value.absent(),
    this.pomodoroDurationMinutes = const Value.absent(),
    this.pomodoroSessionsCompleted = const Value.absent(),
    this.soundEffectsEnabled = const Value.absent(),
    this.pomodoroSoundscape = const Value.absent(),
    this.pomodoroBreakEndsAtEpochMs = const Value.absent(),
    this.urgePointsProgress = const Value.absent(),
    this.lastUrgeRecordedAtEpochMs = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.breakPassDurationMinutes = const Value.absent(),
    this.focusLockPaused = const Value.absent(),
    this.themeModeIndex = const Value.absent(),
    this.simUsageAccessGranted = const Value.absent(),
    this.simAccessibilityGranted = const Value.absent(),
    this.notificationsEnabled = const Value.absent(),
    this.eveningRecapHour = const Value.absent(),
    this.eveningRecapMinute = const Value.absent(),
    this.statusBarPetEnabled = const Value.absent(),
    this.lastCuredDateKey = const Value.absent(),
    this.curedAtMinutes = const Value.absent(),
    this.sleepStartHour = const Value.absent(),
    this.sleepStartMinute = const Value.absent(),
    this.sleepEndHour = const Value.absent(),
    this.sleepEndMinute = const Value.absent(),
    this.lateNightPenaltyMinutes = const Value.absent(),
    this.lateNightDateKey = const Value.absent(),
    this.simLateNight = const Value.absent(),
    this.pausedUntilEpochMs = const Value.absent(),
    this.lastPauseDateKey = const Value.absent(),
    this.streakDays = const Value.absent(),
    this.lastRewardedDateKey = const Value.absent(),
    this.bonusFocusMinutes = const Value.absent(),
    this.diedAtEpochMs = const Value.absent(),
    this.familyLost = const Value.absent(),
    this.enforcementOffsetsJson = const Value.absent(),
    this.enforcementOffsetsDateKey = const Value.absent(),
    this.notificationGraceEnabled = const Value.absent(),
    this.urgesResistedTotal = const Value.absent(),
    this.urgesResistedToday = const Value.absent(),
    this.urgesResistedDateKey = const Value.absent(),
    this.weeklyQuestWeekKey = const Value.absent(),
    this.weeklyUrgesResisted = const Value.absent(),
    this.weeklyCleanDays = const Value.absent(),
    this.weeklySleepNights = const Value.absent(),
    this.weeklyClaimedMask = const Value.absent(),
    this.lastCelebratedLifeStage = const Value.absent(),
    this.bestStreakDays = const Value.absent(),
    this.selectedBiomeIndex = const Value.absent(),
    this.pomodoroEndsAtEpochMs = const Value.absent(),
    this.pomodoroDurationMinutes = const Value.absent(),
    this.pomodoroSessionsCompleted = const Value.absent(),
    this.soundEffectsEnabled = const Value.absent(),
    this.pomodoroSoundscape = const Value.absent(),
    this.pomodoroBreakEndsAtEpochMs = const Value.absent(),
    this.urgePointsProgress = const Value.absent(),
    this.lastUrgeRecordedAtEpochMs = const Value.absent(),
  });
  static Insertable<AppSetting> custom({
    Expression<int>? id,
    Expression<bool>? onboardingCompleted,
    Expression<int>? breakPassDurationMinutes,
    Expression<bool>? focusLockPaused,
    Expression<int>? themeModeIndex,
    Expression<bool>? simUsageAccessGranted,
    Expression<bool>? simAccessibilityGranted,
    Expression<bool>? notificationsEnabled,
    Expression<int>? eveningRecapHour,
    Expression<int>? eveningRecapMinute,
    Expression<bool>? statusBarPetEnabled,
    Expression<String>? lastCuredDateKey,
    Expression<int>? curedAtMinutes,
    Expression<int>? sleepStartHour,
    Expression<int>? sleepStartMinute,
    Expression<int>? sleepEndHour,
    Expression<int>? sleepEndMinute,
    Expression<int>? lateNightPenaltyMinutes,
    Expression<String>? lateNightDateKey,
    Expression<bool>? simLateNight,
    Expression<int>? pausedUntilEpochMs,
    Expression<String>? lastPauseDateKey,
    Expression<int>? streakDays,
    Expression<String>? lastRewardedDateKey,
    Expression<int>? bonusFocusMinutes,
    Expression<int>? diedAtEpochMs,
    Expression<bool>? familyLost,
    Expression<String>? enforcementOffsetsJson,
    Expression<String>? enforcementOffsetsDateKey,
    Expression<bool>? notificationGraceEnabled,
    Expression<int>? urgesResistedTotal,
    Expression<int>? urgesResistedToday,
    Expression<String>? urgesResistedDateKey,
    Expression<String>? weeklyQuestWeekKey,
    Expression<int>? weeklyUrgesResisted,
    Expression<int>? weeklyCleanDays,
    Expression<int>? weeklySleepNights,
    Expression<int>? weeklyClaimedMask,
    Expression<int>? lastCelebratedLifeStage,
    Expression<int>? bestStreakDays,
    Expression<int>? selectedBiomeIndex,
    Expression<int>? pomodoroEndsAtEpochMs,
    Expression<int>? pomodoroDurationMinutes,
    Expression<int>? pomodoroSessionsCompleted,
    Expression<bool>? soundEffectsEnabled,
    Expression<String>? pomodoroSoundscape,
    Expression<int>? pomodoroBreakEndsAtEpochMs,
    Expression<int>? urgePointsProgress,
    Expression<int>? lastUrgeRecordedAtEpochMs,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (breakPassDurationMinutes != null)
        'break_pass_duration_minutes': breakPassDurationMinutes,
      if (focusLockPaused != null) 'focus_lock_paused': focusLockPaused,
      if (themeModeIndex != null) 'theme_mode_index': themeModeIndex,
      if (simUsageAccessGranted != null)
        'sim_usage_access_granted': simUsageAccessGranted,
      if (simAccessibilityGranted != null)
        'sim_accessibility_granted': simAccessibilityGranted,
      if (notificationsEnabled != null)
        'notifications_enabled': notificationsEnabled,
      if (eveningRecapHour != null) 'evening_recap_hour': eveningRecapHour,
      if (eveningRecapMinute != null)
        'evening_recap_minute': eveningRecapMinute,
      if (statusBarPetEnabled != null)
        'status_bar_pet_enabled': statusBarPetEnabled,
      if (lastCuredDateKey != null) 'last_cured_date_key': lastCuredDateKey,
      if (curedAtMinutes != null) 'cured_at_minutes': curedAtMinutes,
      if (sleepStartHour != null) 'sleep_start_hour': sleepStartHour,
      if (sleepStartMinute != null) 'sleep_start_minute': sleepStartMinute,
      if (sleepEndHour != null) 'sleep_end_hour': sleepEndHour,
      if (sleepEndMinute != null) 'sleep_end_minute': sleepEndMinute,
      if (lateNightPenaltyMinutes != null)
        'late_night_penalty_minutes': lateNightPenaltyMinutes,
      if (lateNightDateKey != null) 'late_night_date_key': lateNightDateKey,
      if (simLateNight != null) 'sim_late_night': simLateNight,
      if (pausedUntilEpochMs != null)
        'paused_until_epoch_ms': pausedUntilEpochMs,
      if (lastPauseDateKey != null) 'last_pause_date_key': lastPauseDateKey,
      if (streakDays != null) 'streak_days': streakDays,
      if (lastRewardedDateKey != null)
        'last_rewarded_date_key': lastRewardedDateKey,
      if (bonusFocusMinutes != null) 'bonus_focus_minutes': bonusFocusMinutes,
      if (diedAtEpochMs != null) 'died_at_epoch_ms': diedAtEpochMs,
      if (familyLost != null) 'family_lost': familyLost,
      if (enforcementOffsetsJson != null)
        'enforcement_offsets_json': enforcementOffsetsJson,
      if (enforcementOffsetsDateKey != null)
        'enforcement_offsets_date_key': enforcementOffsetsDateKey,
      if (notificationGraceEnabled != null)
        'notification_grace_enabled': notificationGraceEnabled,
      if (urgesResistedTotal != null)
        'urges_resisted_total': urgesResistedTotal,
      if (urgesResistedToday != null)
        'urges_resisted_today': urgesResistedToday,
      if (urgesResistedDateKey != null)
        'urges_resisted_date_key': urgesResistedDateKey,
      if (weeklyQuestWeekKey != null)
        'weekly_quest_week_key': weeklyQuestWeekKey,
      if (weeklyUrgesResisted != null)
        'weekly_urges_resisted': weeklyUrgesResisted,
      if (weeklyCleanDays != null) 'weekly_clean_days': weeklyCleanDays,
      if (weeklySleepNights != null) 'weekly_sleep_nights': weeklySleepNights,
      if (weeklyClaimedMask != null) 'weekly_claimed_mask': weeklyClaimedMask,
      if (lastCelebratedLifeStage != null)
        'last_celebrated_life_stage': lastCelebratedLifeStage,
      if (bestStreakDays != null) 'best_streak_days': bestStreakDays,
      if (selectedBiomeIndex != null)
        'selected_biome_index': selectedBiomeIndex,
      if (pomodoroEndsAtEpochMs != null)
        'pomodoro_ends_at_epoch_ms': pomodoroEndsAtEpochMs,
      if (pomodoroDurationMinutes != null)
        'pomodoro_duration_minutes': pomodoroDurationMinutes,
      if (pomodoroSessionsCompleted != null)
        'pomodoro_sessions_completed': pomodoroSessionsCompleted,
      if (soundEffectsEnabled != null)
        'sound_effects_enabled': soundEffectsEnabled,
      if (pomodoroSoundscape != null) 'pomodoro_soundscape': pomodoroSoundscape,
      if (pomodoroBreakEndsAtEpochMs != null)
        'pomodoro_break_ends_at_epoch_ms': pomodoroBreakEndsAtEpochMs,
      if (urgePointsProgress != null)
        'urge_points_progress': urgePointsProgress,
      if (lastUrgeRecordedAtEpochMs != null)
        'last_urge_recorded_at_epoch_ms': lastUrgeRecordedAtEpochMs,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<bool>? onboardingCompleted,
    Value<int>? breakPassDurationMinutes,
    Value<bool>? focusLockPaused,
    Value<int>? themeModeIndex,
    Value<bool>? simUsageAccessGranted,
    Value<bool>? simAccessibilityGranted,
    Value<bool>? notificationsEnabled,
    Value<int>? eveningRecapHour,
    Value<int>? eveningRecapMinute,
    Value<bool>? statusBarPetEnabled,
    Value<String?>? lastCuredDateKey,
    Value<int>? curedAtMinutes,
    Value<int>? sleepStartHour,
    Value<int>? sleepStartMinute,
    Value<int>? sleepEndHour,
    Value<int>? sleepEndMinute,
    Value<int>? lateNightPenaltyMinutes,
    Value<String?>? lateNightDateKey,
    Value<bool>? simLateNight,
    Value<int>? pausedUntilEpochMs,
    Value<String?>? lastPauseDateKey,
    Value<int>? streakDays,
    Value<String?>? lastRewardedDateKey,
    Value<int>? bonusFocusMinutes,
    Value<int>? diedAtEpochMs,
    Value<bool>? familyLost,
    Value<String>? enforcementOffsetsJson,
    Value<String?>? enforcementOffsetsDateKey,
    Value<bool>? notificationGraceEnabled,
    Value<int>? urgesResistedTotal,
    Value<int>? urgesResistedToday,
    Value<String?>? urgesResistedDateKey,
    Value<String?>? weeklyQuestWeekKey,
    Value<int>? weeklyUrgesResisted,
    Value<int>? weeklyCleanDays,
    Value<int>? weeklySleepNights,
    Value<int>? weeklyClaimedMask,
    Value<int>? lastCelebratedLifeStage,
    Value<int>? bestStreakDays,
    Value<int>? selectedBiomeIndex,
    Value<int>? pomodoroEndsAtEpochMs,
    Value<int>? pomodoroDurationMinutes,
    Value<int>? pomodoroSessionsCompleted,
    Value<bool>? soundEffectsEnabled,
    Value<String>? pomodoroSoundscape,
    Value<int>? pomodoroBreakEndsAtEpochMs,
    Value<int>? urgePointsProgress,
    Value<int>? lastUrgeRecordedAtEpochMs,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      breakPassDurationMinutes:
          breakPassDurationMinutes ?? this.breakPassDurationMinutes,
      focusLockPaused: focusLockPaused ?? this.focusLockPaused,
      themeModeIndex: themeModeIndex ?? this.themeModeIndex,
      simUsageAccessGranted:
          simUsageAccessGranted ?? this.simUsageAccessGranted,
      simAccessibilityGranted:
          simAccessibilityGranted ?? this.simAccessibilityGranted,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      eveningRecapHour: eveningRecapHour ?? this.eveningRecapHour,
      eveningRecapMinute: eveningRecapMinute ?? this.eveningRecapMinute,
      statusBarPetEnabled: statusBarPetEnabled ?? this.statusBarPetEnabled,
      lastCuredDateKey: lastCuredDateKey ?? this.lastCuredDateKey,
      curedAtMinutes: curedAtMinutes ?? this.curedAtMinutes,
      sleepStartHour: sleepStartHour ?? this.sleepStartHour,
      sleepStartMinute: sleepStartMinute ?? this.sleepStartMinute,
      sleepEndHour: sleepEndHour ?? this.sleepEndHour,
      sleepEndMinute: sleepEndMinute ?? this.sleepEndMinute,
      lateNightPenaltyMinutes:
          lateNightPenaltyMinutes ?? this.lateNightPenaltyMinutes,
      lateNightDateKey: lateNightDateKey ?? this.lateNightDateKey,
      simLateNight: simLateNight ?? this.simLateNight,
      pausedUntilEpochMs: pausedUntilEpochMs ?? this.pausedUntilEpochMs,
      lastPauseDateKey: lastPauseDateKey ?? this.lastPauseDateKey,
      streakDays: streakDays ?? this.streakDays,
      lastRewardedDateKey: lastRewardedDateKey ?? this.lastRewardedDateKey,
      bonusFocusMinutes: bonusFocusMinutes ?? this.bonusFocusMinutes,
      diedAtEpochMs: diedAtEpochMs ?? this.diedAtEpochMs,
      familyLost: familyLost ?? this.familyLost,
      enforcementOffsetsJson:
          enforcementOffsetsJson ?? this.enforcementOffsetsJson,
      enforcementOffsetsDateKey:
          enforcementOffsetsDateKey ?? this.enforcementOffsetsDateKey,
      notificationGraceEnabled:
          notificationGraceEnabled ?? this.notificationGraceEnabled,
      urgesResistedTotal: urgesResistedTotal ?? this.urgesResistedTotal,
      urgesResistedToday: urgesResistedToday ?? this.urgesResistedToday,
      urgesResistedDateKey: urgesResistedDateKey ?? this.urgesResistedDateKey,
      weeklyQuestWeekKey: weeklyQuestWeekKey ?? this.weeklyQuestWeekKey,
      weeklyUrgesResisted: weeklyUrgesResisted ?? this.weeklyUrgesResisted,
      weeklyCleanDays: weeklyCleanDays ?? this.weeklyCleanDays,
      weeklySleepNights: weeklySleepNights ?? this.weeklySleepNights,
      weeklyClaimedMask: weeklyClaimedMask ?? this.weeklyClaimedMask,
      lastCelebratedLifeStage:
          lastCelebratedLifeStage ?? this.lastCelebratedLifeStage,
      bestStreakDays: bestStreakDays ?? this.bestStreakDays,
      selectedBiomeIndex: selectedBiomeIndex ?? this.selectedBiomeIndex,
      pomodoroEndsAtEpochMs:
          pomodoroEndsAtEpochMs ?? this.pomodoroEndsAtEpochMs,
      pomodoroDurationMinutes:
          pomodoroDurationMinutes ?? this.pomodoroDurationMinutes,
      pomodoroSessionsCompleted:
          pomodoroSessionsCompleted ?? this.pomodoroSessionsCompleted,
      soundEffectsEnabled: soundEffectsEnabled ?? this.soundEffectsEnabled,
      pomodoroSoundscape: pomodoroSoundscape ?? this.pomodoroSoundscape,
      pomodoroBreakEndsAtEpochMs:
          pomodoroBreakEndsAtEpochMs ?? this.pomodoroBreakEndsAtEpochMs,
      urgePointsProgress: urgePointsProgress ?? this.urgePointsProgress,
      lastUrgeRecordedAtEpochMs:
          lastUrgeRecordedAtEpochMs ?? this.lastUrgeRecordedAtEpochMs,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (breakPassDurationMinutes.present) {
      map['break_pass_duration_minutes'] = Variable<int>(
        breakPassDurationMinutes.value,
      );
    }
    if (focusLockPaused.present) {
      map['focus_lock_paused'] = Variable<bool>(focusLockPaused.value);
    }
    if (themeModeIndex.present) {
      map['theme_mode_index'] = Variable<int>(themeModeIndex.value);
    }
    if (simUsageAccessGranted.present) {
      map['sim_usage_access_granted'] = Variable<bool>(
        simUsageAccessGranted.value,
      );
    }
    if (simAccessibilityGranted.present) {
      map['sim_accessibility_granted'] = Variable<bool>(
        simAccessibilityGranted.value,
      );
    }
    if (notificationsEnabled.present) {
      map['notifications_enabled'] = Variable<bool>(notificationsEnabled.value);
    }
    if (eveningRecapHour.present) {
      map['evening_recap_hour'] = Variable<int>(eveningRecapHour.value);
    }
    if (eveningRecapMinute.present) {
      map['evening_recap_minute'] = Variable<int>(eveningRecapMinute.value);
    }
    if (statusBarPetEnabled.present) {
      map['status_bar_pet_enabled'] = Variable<bool>(statusBarPetEnabled.value);
    }
    if (lastCuredDateKey.present) {
      map['last_cured_date_key'] = Variable<String>(lastCuredDateKey.value);
    }
    if (curedAtMinutes.present) {
      map['cured_at_minutes'] = Variable<int>(curedAtMinutes.value);
    }
    if (sleepStartHour.present) {
      map['sleep_start_hour'] = Variable<int>(sleepStartHour.value);
    }
    if (sleepStartMinute.present) {
      map['sleep_start_minute'] = Variable<int>(sleepStartMinute.value);
    }
    if (sleepEndHour.present) {
      map['sleep_end_hour'] = Variable<int>(sleepEndHour.value);
    }
    if (sleepEndMinute.present) {
      map['sleep_end_minute'] = Variable<int>(sleepEndMinute.value);
    }
    if (lateNightPenaltyMinutes.present) {
      map['late_night_penalty_minutes'] = Variable<int>(
        lateNightPenaltyMinutes.value,
      );
    }
    if (lateNightDateKey.present) {
      map['late_night_date_key'] = Variable<String>(lateNightDateKey.value);
    }
    if (simLateNight.present) {
      map['sim_late_night'] = Variable<bool>(simLateNight.value);
    }
    if (pausedUntilEpochMs.present) {
      map['paused_until_epoch_ms'] = Variable<int>(pausedUntilEpochMs.value);
    }
    if (lastPauseDateKey.present) {
      map['last_pause_date_key'] = Variable<String>(lastPauseDateKey.value);
    }
    if (streakDays.present) {
      map['streak_days'] = Variable<int>(streakDays.value);
    }
    if (lastRewardedDateKey.present) {
      map['last_rewarded_date_key'] = Variable<String>(
        lastRewardedDateKey.value,
      );
    }
    if (bonusFocusMinutes.present) {
      map['bonus_focus_minutes'] = Variable<int>(bonusFocusMinutes.value);
    }
    if (diedAtEpochMs.present) {
      map['died_at_epoch_ms'] = Variable<int>(diedAtEpochMs.value);
    }
    if (familyLost.present) {
      map['family_lost'] = Variable<bool>(familyLost.value);
    }
    if (enforcementOffsetsJson.present) {
      map['enforcement_offsets_json'] = Variable<String>(
        enforcementOffsetsJson.value,
      );
    }
    if (enforcementOffsetsDateKey.present) {
      map['enforcement_offsets_date_key'] = Variable<String>(
        enforcementOffsetsDateKey.value,
      );
    }
    if (notificationGraceEnabled.present) {
      map['notification_grace_enabled'] = Variable<bool>(
        notificationGraceEnabled.value,
      );
    }
    if (urgesResistedTotal.present) {
      map['urges_resisted_total'] = Variable<int>(urgesResistedTotal.value);
    }
    if (urgesResistedToday.present) {
      map['urges_resisted_today'] = Variable<int>(urgesResistedToday.value);
    }
    if (urgesResistedDateKey.present) {
      map['urges_resisted_date_key'] = Variable<String>(
        urgesResistedDateKey.value,
      );
    }
    if (weeklyQuestWeekKey.present) {
      map['weekly_quest_week_key'] = Variable<String>(weeklyQuestWeekKey.value);
    }
    if (weeklyUrgesResisted.present) {
      map['weekly_urges_resisted'] = Variable<int>(weeklyUrgesResisted.value);
    }
    if (weeklyCleanDays.present) {
      map['weekly_clean_days'] = Variable<int>(weeklyCleanDays.value);
    }
    if (weeklySleepNights.present) {
      map['weekly_sleep_nights'] = Variable<int>(weeklySleepNights.value);
    }
    if (weeklyClaimedMask.present) {
      map['weekly_claimed_mask'] = Variable<int>(weeklyClaimedMask.value);
    }
    if (lastCelebratedLifeStage.present) {
      map['last_celebrated_life_stage'] = Variable<int>(
        lastCelebratedLifeStage.value,
      );
    }
    if (bestStreakDays.present) {
      map['best_streak_days'] = Variable<int>(bestStreakDays.value);
    }
    if (selectedBiomeIndex.present) {
      map['selected_biome_index'] = Variable<int>(selectedBiomeIndex.value);
    }
    if (pomodoroEndsAtEpochMs.present) {
      map['pomodoro_ends_at_epoch_ms'] = Variable<int>(
        pomodoroEndsAtEpochMs.value,
      );
    }
    if (pomodoroDurationMinutes.present) {
      map['pomodoro_duration_minutes'] = Variable<int>(
        pomodoroDurationMinutes.value,
      );
    }
    if (pomodoroSessionsCompleted.present) {
      map['pomodoro_sessions_completed'] = Variable<int>(
        pomodoroSessionsCompleted.value,
      );
    }
    if (soundEffectsEnabled.present) {
      map['sound_effects_enabled'] = Variable<bool>(soundEffectsEnabled.value);
    }
    if (pomodoroSoundscape.present) {
      map['pomodoro_soundscape'] = Variable<String>(pomodoroSoundscape.value);
    }
    if (pomodoroBreakEndsAtEpochMs.present) {
      map['pomodoro_break_ends_at_epoch_ms'] = Variable<int>(
        pomodoroBreakEndsAtEpochMs.value,
      );
    }
    if (urgePointsProgress.present) {
      map['urge_points_progress'] = Variable<int>(urgePointsProgress.value);
    }
    if (lastUrgeRecordedAtEpochMs.present) {
      map['last_urge_recorded_at_epoch_ms'] = Variable<int>(
        lastUrgeRecordedAtEpochMs.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('breakPassDurationMinutes: $breakPassDurationMinutes, ')
          ..write('focusLockPaused: $focusLockPaused, ')
          ..write('themeModeIndex: $themeModeIndex, ')
          ..write('simUsageAccessGranted: $simUsageAccessGranted, ')
          ..write('simAccessibilityGranted: $simAccessibilityGranted, ')
          ..write('notificationsEnabled: $notificationsEnabled, ')
          ..write('eveningRecapHour: $eveningRecapHour, ')
          ..write('eveningRecapMinute: $eveningRecapMinute, ')
          ..write('statusBarPetEnabled: $statusBarPetEnabled, ')
          ..write('lastCuredDateKey: $lastCuredDateKey, ')
          ..write('curedAtMinutes: $curedAtMinutes, ')
          ..write('sleepStartHour: $sleepStartHour, ')
          ..write('sleepStartMinute: $sleepStartMinute, ')
          ..write('sleepEndHour: $sleepEndHour, ')
          ..write('sleepEndMinute: $sleepEndMinute, ')
          ..write('lateNightPenaltyMinutes: $lateNightPenaltyMinutes, ')
          ..write('lateNightDateKey: $lateNightDateKey, ')
          ..write('simLateNight: $simLateNight, ')
          ..write('pausedUntilEpochMs: $pausedUntilEpochMs, ')
          ..write('lastPauseDateKey: $lastPauseDateKey, ')
          ..write('streakDays: $streakDays, ')
          ..write('lastRewardedDateKey: $lastRewardedDateKey, ')
          ..write('bonusFocusMinutes: $bonusFocusMinutes, ')
          ..write('diedAtEpochMs: $diedAtEpochMs, ')
          ..write('familyLost: $familyLost, ')
          ..write('enforcementOffsetsJson: $enforcementOffsetsJson, ')
          ..write('enforcementOffsetsDateKey: $enforcementOffsetsDateKey, ')
          ..write('notificationGraceEnabled: $notificationGraceEnabled, ')
          ..write('urgesResistedTotal: $urgesResistedTotal, ')
          ..write('urgesResistedToday: $urgesResistedToday, ')
          ..write('urgesResistedDateKey: $urgesResistedDateKey, ')
          ..write('weeklyQuestWeekKey: $weeklyQuestWeekKey, ')
          ..write('weeklyUrgesResisted: $weeklyUrgesResisted, ')
          ..write('weeklyCleanDays: $weeklyCleanDays, ')
          ..write('weeklySleepNights: $weeklySleepNights, ')
          ..write('weeklyClaimedMask: $weeklyClaimedMask, ')
          ..write('lastCelebratedLifeStage: $lastCelebratedLifeStage, ')
          ..write('bestStreakDays: $bestStreakDays, ')
          ..write('selectedBiomeIndex: $selectedBiomeIndex, ')
          ..write('pomodoroEndsAtEpochMs: $pomodoroEndsAtEpochMs, ')
          ..write('pomodoroDurationMinutes: $pomodoroDurationMinutes, ')
          ..write('pomodoroSessionsCompleted: $pomodoroSessionsCompleted, ')
          ..write('soundEffectsEnabled: $soundEffectsEnabled, ')
          ..write('pomodoroSoundscape: $pomodoroSoundscape, ')
          ..write('pomodoroBreakEndsAtEpochMs: $pomodoroBreakEndsAtEpochMs, ')
          ..write('urgePointsProgress: $urgePointsProgress, ')
          ..write('lastUrgeRecordedAtEpochMs: $lastUrgeRecordedAtEpochMs')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $RestrictedAppsTable restrictedApps = $RestrictedAppsTable(this);
  late final $DailyUsageRecordsTable dailyUsageRecords =
      $DailyUsageRecordsTable(this);
  late final $BreakPassUnlocksTable breakPassUnlocks = $BreakPassUnlocksTable(
    this,
  );
  late final $BreakPassLedgerTable breakPassLedger = $BreakPassLedgerTable(
    this,
  );
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    restrictedApps,
    dailyUsageRecords,
    breakPassUnlocks,
    breakPassLedger,
    appSettings,
  ];
}

typedef $$RestrictedAppsTableCreateCompanionBuilder =
    RestrictedAppsCompanion Function({
      required String packageName,
      required String appName,
      Value<Uint8List?> iconBytes,
      Value<int> dailyLimitMinutes,
      Value<bool> isEnabled,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });
typedef $$RestrictedAppsTableUpdateCompanionBuilder =
    RestrictedAppsCompanion Function({
      Value<String> packageName,
      Value<String> appName,
      Value<Uint8List?> iconBytes,
      Value<int> dailyLimitMinutes,
      Value<bool> isEnabled,
      Value<DateTime> createdAt,
      Value<int> rowid,
    });

class $$RestrictedAppsTableFilterComposer
    extends Composer<_$AppDatabase, $RestrictedAppsTable> {
  $$RestrictedAppsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get appName => $composableBuilder(
    column: $table.appName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<Uint8List> get iconBytes => $composableBuilder(
    column: $table.iconBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyLimitMinutes => $composableBuilder(
    column: $table.dailyLimitMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$RestrictedAppsTableOrderingComposer
    extends Composer<_$AppDatabase, $RestrictedAppsTable> {
  $$RestrictedAppsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get appName => $composableBuilder(
    column: $table.appName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<Uint8List> get iconBytes => $composableBuilder(
    column: $table.iconBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyLimitMinutes => $composableBuilder(
    column: $table.dailyLimitMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isEnabled => $composableBuilder(
    column: $table.isEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$RestrictedAppsTableAnnotationComposer
    extends Composer<_$AppDatabase, $RestrictedAppsTable> {
  $$RestrictedAppsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get appName =>
      $composableBuilder(column: $table.appName, builder: (column) => column);

  GeneratedColumn<Uint8List> get iconBytes =>
      $composableBuilder(column: $table.iconBytes, builder: (column) => column);

  GeneratedColumn<int> get dailyLimitMinutes => $composableBuilder(
    column: $table.dailyLimitMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get isEnabled =>
      $composableBuilder(column: $table.isEnabled, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$RestrictedAppsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $RestrictedAppsTable,
          RestrictedApp,
          $$RestrictedAppsTableFilterComposer,
          $$RestrictedAppsTableOrderingComposer,
          $$RestrictedAppsTableAnnotationComposer,
          $$RestrictedAppsTableCreateCompanionBuilder,
          $$RestrictedAppsTableUpdateCompanionBuilder,
          (
            RestrictedApp,
            BaseReferences<_$AppDatabase, $RestrictedAppsTable, RestrictedApp>,
          ),
          RestrictedApp,
          PrefetchHooks Function()
        > {
  $$RestrictedAppsTableTableManager(
    _$AppDatabase db,
    $RestrictedAppsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestrictedAppsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RestrictedAppsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RestrictedAppsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> packageName = const Value.absent(),
                Value<String> appName = const Value.absent(),
                Value<Uint8List?> iconBytes = const Value.absent(),
                Value<int> dailyLimitMinutes = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RestrictedAppsCompanion(
                packageName: packageName,
                appName: appName,
                iconBytes: iconBytes,
                dailyLimitMinutes: dailyLimitMinutes,
                isEnabled: isEnabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String packageName,
                required String appName,
                Value<Uint8List?> iconBytes = const Value.absent(),
                Value<int> dailyLimitMinutes = const Value.absent(),
                Value<bool> isEnabled = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => RestrictedAppsCompanion.insert(
                packageName: packageName,
                appName: appName,
                iconBytes: iconBytes,
                dailyLimitMinutes: dailyLimitMinutes,
                isEnabled: isEnabled,
                createdAt: createdAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$RestrictedAppsTable, RestrictedApp>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $RestrictedAppsTable,
                    RestrictedApp
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$RestrictedAppsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $RestrictedAppsTable,
      RestrictedApp,
      $$RestrictedAppsTableFilterComposer,
      $$RestrictedAppsTableOrderingComposer,
      $$RestrictedAppsTableAnnotationComposer,
      $$RestrictedAppsTableCreateCompanionBuilder,
      $$RestrictedAppsTableUpdateCompanionBuilder,
      (
        RestrictedApp,
        BaseReferences<_$AppDatabase, $RestrictedAppsTable, RestrictedApp>,
      ),
      RestrictedApp,
      PrefetchHooks Function()
    >;
typedef $$DailyUsageRecordsTableCreateCompanionBuilder =
    DailyUsageRecordsCompanion Function({
      required String dateKey,
      required String packageName,
      Value<int> usedMinutes,
      Value<int> limitMinutes,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$DailyUsageRecordsTableUpdateCompanionBuilder =
    DailyUsageRecordsCompanion Function({
      Value<String> dateKey,
      Value<String> packageName,
      Value<int> usedMinutes,
      Value<int> limitMinutes,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$DailyUsageRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $DailyUsageRecordsTable> {
  $$DailyUsageRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get usedMinutes => $composableBuilder(
    column: $table.usedMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get limitMinutes => $composableBuilder(
    column: $table.limitMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$DailyUsageRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $DailyUsageRecordsTable> {
  $$DailyUsageRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get dateKey => $composableBuilder(
    column: $table.dateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get usedMinutes => $composableBuilder(
    column: $table.usedMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get limitMinutes => $composableBuilder(
    column: $table.limitMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DailyUsageRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DailyUsageRecordsTable> {
  $$DailyUsageRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get dateKey =>
      $composableBuilder(column: $table.dateKey, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get usedMinutes => $composableBuilder(
    column: $table.usedMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get limitMinutes => $composableBuilder(
    column: $table.limitMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$DailyUsageRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DailyUsageRecordsTable,
          DailyUsageRecord,
          $$DailyUsageRecordsTableFilterComposer,
          $$DailyUsageRecordsTableOrderingComposer,
          $$DailyUsageRecordsTableAnnotationComposer,
          $$DailyUsageRecordsTableCreateCompanionBuilder,
          $$DailyUsageRecordsTableUpdateCompanionBuilder,
          (
            DailyUsageRecord,
            BaseReferences<
              _$AppDatabase,
              $DailyUsageRecordsTable,
              DailyUsageRecord
            >,
          ),
          DailyUsageRecord,
          PrefetchHooks Function()
        > {
  $$DailyUsageRecordsTableTableManager(
    _$AppDatabase db,
    $DailyUsageRecordsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DailyUsageRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DailyUsageRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DailyUsageRecordsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> dateKey = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<int> usedMinutes = const Value.absent(),
                Value<int> limitMinutes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyUsageRecordsCompanion(
                dateKey: dateKey,
                packageName: packageName,
                usedMinutes: usedMinutes,
                limitMinutes: limitMinutes,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String dateKey,
                required String packageName,
                Value<int> usedMinutes = const Value.absent(),
                Value<int> limitMinutes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => DailyUsageRecordsCompanion.insert(
                dateKey: dateKey,
                packageName: packageName,
                usedMinutes: usedMinutes,
                limitMinutes: limitMinutes,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$DailyUsageRecordsTable, DailyUsageRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $DailyUsageRecordsTable,
                    DailyUsageRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$DailyUsageRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DailyUsageRecordsTable,
      DailyUsageRecord,
      $$DailyUsageRecordsTableFilterComposer,
      $$DailyUsageRecordsTableOrderingComposer,
      $$DailyUsageRecordsTableAnnotationComposer,
      $$DailyUsageRecordsTableCreateCompanionBuilder,
      $$DailyUsageRecordsTableUpdateCompanionBuilder,
      (
        DailyUsageRecord,
        BaseReferences<
          _$AppDatabase,
          $DailyUsageRecordsTable,
          DailyUsageRecord
        >,
      ),
      DailyUsageRecord,
      PrefetchHooks Function()
    >;
typedef $$BreakPassUnlocksTableCreateCompanionBuilder =
    BreakPassUnlocksCompanion Function({
      Value<int> id,
      required String packageName,
      required DateTime unlockedAt,
      required DateTime expiresAt,
      required int durationMinutes,
      Value<int> pricePaise,
    });
typedef $$BreakPassUnlocksTableUpdateCompanionBuilder =
    BreakPassUnlocksCompanion Function({
      Value<int> id,
      Value<String> packageName,
      Value<DateTime> unlockedAt,
      Value<DateTime> expiresAt,
      Value<int> durationMinutes,
      Value<int> pricePaise,
    });

class $$BreakPassUnlocksTableFilterComposer
    extends Composer<_$AppDatabase, $BreakPassUnlocksTable> {
  $$BreakPassUnlocksTableFilterComposer({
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

  ColumnFilters<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BreakPassUnlocksTableOrderingComposer
    extends Composer<_$AppDatabase, $BreakPassUnlocksTable> {
  $$BreakPassUnlocksTableOrderingComposer({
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

  ColumnOrderings<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get expiresAt => $composableBuilder(
    column: $table.expiresAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BreakPassUnlocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $BreakPassUnlocksTable> {
  $$BreakPassUnlocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get packageName => $composableBuilder(
    column: $table.packageName,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get expiresAt =>
      $composableBuilder(column: $table.expiresAt, builder: (column) => column);

  GeneratedColumn<int> get durationMinutes => $composableBuilder(
    column: $table.durationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pricePaise => $composableBuilder(
    column: $table.pricePaise,
    builder: (column) => column,
  );
}

class $$BreakPassUnlocksTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BreakPassUnlocksTable,
          BreakPassUnlock,
          $$BreakPassUnlocksTableFilterComposer,
          $$BreakPassUnlocksTableOrderingComposer,
          $$BreakPassUnlocksTableAnnotationComposer,
          $$BreakPassUnlocksTableCreateCompanionBuilder,
          $$BreakPassUnlocksTableUpdateCompanionBuilder,
          (
            BreakPassUnlock,
            BaseReferences<
              _$AppDatabase,
              $BreakPassUnlocksTable,
              BreakPassUnlock
            >,
          ),
          BreakPassUnlock,
          PrefetchHooks Function()
        > {
  $$BreakPassUnlocksTableTableManager(
    _$AppDatabase db,
    $BreakPassUnlocksTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BreakPassUnlocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BreakPassUnlocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BreakPassUnlocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> packageName = const Value.absent(),
                Value<DateTime> unlockedAt = const Value.absent(),
                Value<DateTime> expiresAt = const Value.absent(),
                Value<int> durationMinutes = const Value.absent(),
                Value<int> pricePaise = const Value.absent(),
              }) => BreakPassUnlocksCompanion(
                id: id,
                packageName: packageName,
                unlockedAt: unlockedAt,
                expiresAt: expiresAt,
                durationMinutes: durationMinutes,
                pricePaise: pricePaise,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String packageName,
                required DateTime unlockedAt,
                required DateTime expiresAt,
                required int durationMinutes,
                Value<int> pricePaise = const Value.absent(),
              }) => BreakPassUnlocksCompanion.insert(
                id: id,
                packageName: packageName,
                unlockedAt: unlockedAt,
                expiresAt: expiresAt,
                durationMinutes: durationMinutes,
                pricePaise: pricePaise,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BreakPassUnlocksTable, BreakPassUnlock>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $BreakPassUnlocksTable,
                    BreakPassUnlock
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BreakPassUnlocksTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BreakPassUnlocksTable,
      BreakPassUnlock,
      $$BreakPassUnlocksTableFilterComposer,
      $$BreakPassUnlocksTableOrderingComposer,
      $$BreakPassUnlocksTableAnnotationComposer,
      $$BreakPassUnlocksTableCreateCompanionBuilder,
      $$BreakPassUnlocksTableUpdateCompanionBuilder,
      (
        BreakPassUnlock,
        BaseReferences<_$AppDatabase, $BreakPassUnlocksTable, BreakPassUnlock>,
      ),
      BreakPassUnlock,
      PrefetchHooks Function()
    >;
typedef $$BreakPassLedgerTableCreateCompanionBuilder =
    BreakPassLedgerCompanion Function({
      Value<int> id,
      required int delta,
      required String reason,
      Value<DateTime> createdAt,
    });
typedef $$BreakPassLedgerTableUpdateCompanionBuilder =
    BreakPassLedgerCompanion Function({
      Value<int> id,
      Value<int> delta,
      Value<String> reason,
      Value<DateTime> createdAt,
    });

class $$BreakPassLedgerTableFilterComposer
    extends Composer<_$AppDatabase, $BreakPassLedgerTable> {
  $$BreakPassLedgerTableFilterComposer({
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

  ColumnFilters<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$BreakPassLedgerTableOrderingComposer
    extends Composer<_$AppDatabase, $BreakPassLedgerTable> {
  $$BreakPassLedgerTableOrderingComposer({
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

  ColumnOrderings<int> get delta => $composableBuilder(
    column: $table.delta,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get reason => $composableBuilder(
    column: $table.reason,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$BreakPassLedgerTableAnnotationComposer
    extends Composer<_$AppDatabase, $BreakPassLedgerTable> {
  $$BreakPassLedgerTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get delta =>
      $composableBuilder(column: $table.delta, builder: (column) => column);

  GeneratedColumn<String> get reason =>
      $composableBuilder(column: $table.reason, builder: (column) => column);

  GeneratedColumn<DateTime> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);
}

class $$BreakPassLedgerTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $BreakPassLedgerTable,
          BreakPassLedgerData,
          $$BreakPassLedgerTableFilterComposer,
          $$BreakPassLedgerTableOrderingComposer,
          $$BreakPassLedgerTableAnnotationComposer,
          $$BreakPassLedgerTableCreateCompanionBuilder,
          $$BreakPassLedgerTableUpdateCompanionBuilder,
          (
            BreakPassLedgerData,
            BaseReferences<
              _$AppDatabase,
              $BreakPassLedgerTable,
              BreakPassLedgerData
            >,
          ),
          BreakPassLedgerData,
          PrefetchHooks Function()
        > {
  $$BreakPassLedgerTableTableManager(
    _$AppDatabase db,
    $BreakPassLedgerTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$BreakPassLedgerTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$BreakPassLedgerTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$BreakPassLedgerTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> delta = const Value.absent(),
                Value<String> reason = const Value.absent(),
                Value<DateTime> createdAt = const Value.absent(),
              }) => BreakPassLedgerCompanion(
                id: id,
                delta: delta,
                reason: reason,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int delta,
                required String reason,
                Value<DateTime> createdAt = const Value.absent(),
              }) => BreakPassLedgerCompanion.insert(
                id: id,
                delta: delta,
                reason: reason,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$BreakPassLedgerTable, BreakPassLedgerData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $BreakPassLedgerTable,
                    BreakPassLedgerData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$BreakPassLedgerTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $BreakPassLedgerTable,
      BreakPassLedgerData,
      $$BreakPassLedgerTableFilterComposer,
      $$BreakPassLedgerTableOrderingComposer,
      $$BreakPassLedgerTableAnnotationComposer,
      $$BreakPassLedgerTableCreateCompanionBuilder,
      $$BreakPassLedgerTableUpdateCompanionBuilder,
      (
        BreakPassLedgerData,
        BaseReferences<
          _$AppDatabase,
          $BreakPassLedgerTable,
          BreakPassLedgerData
        >,
      ),
      BreakPassLedgerData,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> onboardingCompleted,
      Value<int> breakPassDurationMinutes,
      Value<bool> focusLockPaused,
      Value<int> themeModeIndex,
      Value<bool> simUsageAccessGranted,
      Value<bool> simAccessibilityGranted,
      Value<bool> notificationsEnabled,
      Value<int> eveningRecapHour,
      Value<int> eveningRecapMinute,
      Value<bool> statusBarPetEnabled,
      Value<String?> lastCuredDateKey,
      Value<int> curedAtMinutes,
      Value<int> sleepStartHour,
      Value<int> sleepStartMinute,
      Value<int> sleepEndHour,
      Value<int> sleepEndMinute,
      Value<int> lateNightPenaltyMinutes,
      Value<String?> lateNightDateKey,
      Value<bool> simLateNight,
      Value<int> pausedUntilEpochMs,
      Value<String?> lastPauseDateKey,
      Value<int> streakDays,
      Value<String?> lastRewardedDateKey,
      Value<int> bonusFocusMinutes,
      Value<int> diedAtEpochMs,
      Value<bool> familyLost,
      Value<String> enforcementOffsetsJson,
      Value<String?> enforcementOffsetsDateKey,
      Value<bool> notificationGraceEnabled,
      Value<int> urgesResistedTotal,
      Value<int> urgesResistedToday,
      Value<String?> urgesResistedDateKey,
      Value<String?> weeklyQuestWeekKey,
      Value<int> weeklyUrgesResisted,
      Value<int> weeklyCleanDays,
      Value<int> weeklySleepNights,
      Value<int> weeklyClaimedMask,
      Value<int> lastCelebratedLifeStage,
      Value<int> bestStreakDays,
      Value<int> selectedBiomeIndex,
      Value<int> pomodoroEndsAtEpochMs,
      Value<int> pomodoroDurationMinutes,
      Value<int> pomodoroSessionsCompleted,
      Value<bool> soundEffectsEnabled,
      Value<String> pomodoroSoundscape,
      Value<int> pomodoroBreakEndsAtEpochMs,
      Value<int> urgePointsProgress,
      Value<int> lastUrgeRecordedAtEpochMs,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<bool> onboardingCompleted,
      Value<int> breakPassDurationMinutes,
      Value<bool> focusLockPaused,
      Value<int> themeModeIndex,
      Value<bool> simUsageAccessGranted,
      Value<bool> simAccessibilityGranted,
      Value<bool> notificationsEnabled,
      Value<int> eveningRecapHour,
      Value<int> eveningRecapMinute,
      Value<bool> statusBarPetEnabled,
      Value<String?> lastCuredDateKey,
      Value<int> curedAtMinutes,
      Value<int> sleepStartHour,
      Value<int> sleepStartMinute,
      Value<int> sleepEndHour,
      Value<int> sleepEndMinute,
      Value<int> lateNightPenaltyMinutes,
      Value<String?> lateNightDateKey,
      Value<bool> simLateNight,
      Value<int> pausedUntilEpochMs,
      Value<String?> lastPauseDateKey,
      Value<int> streakDays,
      Value<String?> lastRewardedDateKey,
      Value<int> bonusFocusMinutes,
      Value<int> diedAtEpochMs,
      Value<bool> familyLost,
      Value<String> enforcementOffsetsJson,
      Value<String?> enforcementOffsetsDateKey,
      Value<bool> notificationGraceEnabled,
      Value<int> urgesResistedTotal,
      Value<int> urgesResistedToday,
      Value<String?> urgesResistedDateKey,
      Value<String?> weeklyQuestWeekKey,
      Value<int> weeklyUrgesResisted,
      Value<int> weeklyCleanDays,
      Value<int> weeklySleepNights,
      Value<int> weeklyClaimedMask,
      Value<int> lastCelebratedLifeStage,
      Value<int> bestStreakDays,
      Value<int> selectedBiomeIndex,
      Value<int> pomodoroEndsAtEpochMs,
      Value<int> pomodoroDurationMinutes,
      Value<int> pomodoroSessionsCompleted,
      Value<bool> soundEffectsEnabled,
      Value<String> pomodoroSoundscape,
      Value<int> pomodoroBreakEndsAtEpochMs,
      Value<int> urgePointsProgress,
      Value<int> lastUrgeRecordedAtEpochMs,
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
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get breakPassDurationMinutes => $composableBuilder(
    column: $table.breakPassDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get focusLockPaused => $composableBuilder(
    column: $table.focusLockPaused,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get themeModeIndex => $composableBuilder(
    column: $table.themeModeIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get simUsageAccessGranted => $composableBuilder(
    column: $table.simUsageAccessGranted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get simAccessibilityGranted => $composableBuilder(
    column: $table.simAccessibilityGranted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eveningRecapHour => $composableBuilder(
    column: $table.eveningRecapHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get eveningRecapMinute => $composableBuilder(
    column: $table.eveningRecapMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get statusBarPetEnabled => $composableBuilder(
    column: $table.statusBarPetEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastCuredDateKey => $composableBuilder(
    column: $table.lastCuredDateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get curedAtMinutes => $composableBuilder(
    column: $table.curedAtMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepStartHour => $composableBuilder(
    column: $table.sleepStartHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepStartMinute => $composableBuilder(
    column: $table.sleepStartMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepEndHour => $composableBuilder(
    column: $table.sleepEndHour,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sleepEndMinute => $composableBuilder(
    column: $table.sleepEndMinute,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lateNightPenaltyMinutes => $composableBuilder(
    column: $table.lateNightPenaltyMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lateNightDateKey => $composableBuilder(
    column: $table.lateNightDateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get simLateNight => $composableBuilder(
    column: $table.simLateNight,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pausedUntilEpochMs => $composableBuilder(
    column: $table.pausedUntilEpochMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastPauseDateKey => $composableBuilder(
    column: $table.lastPauseDateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastRewardedDateKey => $composableBuilder(
    column: $table.lastRewardedDateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bonusFocusMinutes => $composableBuilder(
    column: $table.bonusFocusMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get diedAtEpochMs => $composableBuilder(
    column: $table.diedAtEpochMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get familyLost => $composableBuilder(
    column: $table.familyLost,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enforcementOffsetsJson => $composableBuilder(
    column: $table.enforcementOffsetsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get enforcementOffsetsDateKey => $composableBuilder(
    column: $table.enforcementOffsetsDateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationGraceEnabled => $composableBuilder(
    column: $table.notificationGraceEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgesResistedTotal => $composableBuilder(
    column: $table.urgesResistedTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgesResistedToday => $composableBuilder(
    column: $table.urgesResistedToday,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get urgesResistedDateKey => $composableBuilder(
    column: $table.urgesResistedDateKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weeklyQuestWeekKey => $composableBuilder(
    column: $table.weeklyQuestWeekKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyUrgesResisted => $composableBuilder(
    column: $table.weeklyUrgesResisted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyCleanDays => $composableBuilder(
    column: $table.weeklyCleanDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklySleepNights => $composableBuilder(
    column: $table.weeklySleepNights,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get weeklyClaimedMask => $composableBuilder(
    column: $table.weeklyClaimedMask,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastCelebratedLifeStage => $composableBuilder(
    column: $table.lastCelebratedLifeStage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestStreakDays => $composableBuilder(
    column: $table.bestStreakDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get selectedBiomeIndex => $composableBuilder(
    column: $table.selectedBiomeIndex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pomodoroEndsAtEpochMs => $composableBuilder(
    column: $table.pomodoroEndsAtEpochMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pomodoroDurationMinutes => $composableBuilder(
    column: $table.pomodoroDurationMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pomodoroSessionsCompleted => $composableBuilder(
    column: $table.pomodoroSessionsCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get soundEffectsEnabled => $composableBuilder(
    column: $table.soundEffectsEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get pomodoroSoundscape => $composableBuilder(
    column: $table.pomodoroSoundscape,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get pomodoroBreakEndsAtEpochMs => $composableBuilder(
    column: $table.pomodoroBreakEndsAtEpochMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get urgePointsProgress => $composableBuilder(
    column: $table.urgePointsProgress,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastUrgeRecordedAtEpochMs => $composableBuilder(
    column: $table.lastUrgeRecordedAtEpochMs,
    builder: (column) => ColumnFilters(column),
  );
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
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get breakPassDurationMinutes => $composableBuilder(
    column: $table.breakPassDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get focusLockPaused => $composableBuilder(
    column: $table.focusLockPaused,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get themeModeIndex => $composableBuilder(
    column: $table.themeModeIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get simUsageAccessGranted => $composableBuilder(
    column: $table.simUsageAccessGranted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get simAccessibilityGranted => $composableBuilder(
    column: $table.simAccessibilityGranted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eveningRecapHour => $composableBuilder(
    column: $table.eveningRecapHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get eveningRecapMinute => $composableBuilder(
    column: $table.eveningRecapMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get statusBarPetEnabled => $composableBuilder(
    column: $table.statusBarPetEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastCuredDateKey => $composableBuilder(
    column: $table.lastCuredDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get curedAtMinutes => $composableBuilder(
    column: $table.curedAtMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepStartHour => $composableBuilder(
    column: $table.sleepStartHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepStartMinute => $composableBuilder(
    column: $table.sleepStartMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepEndHour => $composableBuilder(
    column: $table.sleepEndHour,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sleepEndMinute => $composableBuilder(
    column: $table.sleepEndMinute,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lateNightPenaltyMinutes => $composableBuilder(
    column: $table.lateNightPenaltyMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lateNightDateKey => $composableBuilder(
    column: $table.lateNightDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get simLateNight => $composableBuilder(
    column: $table.simLateNight,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pausedUntilEpochMs => $composableBuilder(
    column: $table.pausedUntilEpochMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastPauseDateKey => $composableBuilder(
    column: $table.lastPauseDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastRewardedDateKey => $composableBuilder(
    column: $table.lastRewardedDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bonusFocusMinutes => $composableBuilder(
    column: $table.bonusFocusMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get diedAtEpochMs => $composableBuilder(
    column: $table.diedAtEpochMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get familyLost => $composableBuilder(
    column: $table.familyLost,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enforcementOffsetsJson => $composableBuilder(
    column: $table.enforcementOffsetsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get enforcementOffsetsDateKey => $composableBuilder(
    column: $table.enforcementOffsetsDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationGraceEnabled => $composableBuilder(
    column: $table.notificationGraceEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgesResistedTotal => $composableBuilder(
    column: $table.urgesResistedTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgesResistedToday => $composableBuilder(
    column: $table.urgesResistedToday,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get urgesResistedDateKey => $composableBuilder(
    column: $table.urgesResistedDateKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weeklyQuestWeekKey => $composableBuilder(
    column: $table.weeklyQuestWeekKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyUrgesResisted => $composableBuilder(
    column: $table.weeklyUrgesResisted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyCleanDays => $composableBuilder(
    column: $table.weeklyCleanDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklySleepNights => $composableBuilder(
    column: $table.weeklySleepNights,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get weeklyClaimedMask => $composableBuilder(
    column: $table.weeklyClaimedMask,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastCelebratedLifeStage => $composableBuilder(
    column: $table.lastCelebratedLifeStage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestStreakDays => $composableBuilder(
    column: $table.bestStreakDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get selectedBiomeIndex => $composableBuilder(
    column: $table.selectedBiomeIndex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pomodoroEndsAtEpochMs => $composableBuilder(
    column: $table.pomodoroEndsAtEpochMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pomodoroDurationMinutes => $composableBuilder(
    column: $table.pomodoroDurationMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pomodoroSessionsCompleted => $composableBuilder(
    column: $table.pomodoroSessionsCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get soundEffectsEnabled => $composableBuilder(
    column: $table.soundEffectsEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get pomodoroSoundscape => $composableBuilder(
    column: $table.pomodoroSoundscape,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get pomodoroBreakEndsAtEpochMs => $composableBuilder(
    column: $table.pomodoroBreakEndsAtEpochMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get urgePointsProgress => $composableBuilder(
    column: $table.urgePointsProgress,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastUrgeRecordedAtEpochMs => $composableBuilder(
    column: $table.lastUrgeRecordedAtEpochMs,
    builder: (column) => ColumnOrderings(column),
  );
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

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get breakPassDurationMinutes => $composableBuilder(
    column: $table.breakPassDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get focusLockPaused => $composableBuilder(
    column: $table.focusLockPaused,
    builder: (column) => column,
  );

  GeneratedColumn<int> get themeModeIndex => $composableBuilder(
    column: $table.themeModeIndex,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get simUsageAccessGranted => $composableBuilder(
    column: $table.simUsageAccessGranted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get simAccessibilityGranted => $composableBuilder(
    column: $table.simAccessibilityGranted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsEnabled => $composableBuilder(
    column: $table.notificationsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eveningRecapHour => $composableBuilder(
    column: $table.eveningRecapHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get eveningRecapMinute => $composableBuilder(
    column: $table.eveningRecapMinute,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get statusBarPetEnabled => $composableBuilder(
    column: $table.statusBarPetEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastCuredDateKey => $composableBuilder(
    column: $table.lastCuredDateKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get curedAtMinutes => $composableBuilder(
    column: $table.curedAtMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sleepStartHour => $composableBuilder(
    column: $table.sleepStartHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sleepStartMinute => $composableBuilder(
    column: $table.sleepStartMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sleepEndHour => $composableBuilder(
    column: $table.sleepEndHour,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sleepEndMinute => $composableBuilder(
    column: $table.sleepEndMinute,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lateNightPenaltyMinutes => $composableBuilder(
    column: $table.lateNightPenaltyMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lateNightDateKey => $composableBuilder(
    column: $table.lateNightDateKey,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get simLateNight => $composableBuilder(
    column: $table.simLateNight,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pausedUntilEpochMs => $composableBuilder(
    column: $table.pausedUntilEpochMs,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastPauseDateKey => $composableBuilder(
    column: $table.lastPauseDateKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get streakDays => $composableBuilder(
    column: $table.streakDays,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastRewardedDateKey => $composableBuilder(
    column: $table.lastRewardedDateKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bonusFocusMinutes => $composableBuilder(
    column: $table.bonusFocusMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get diedAtEpochMs => $composableBuilder(
    column: $table.diedAtEpochMs,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get familyLost => $composableBuilder(
    column: $table.familyLost,
    builder: (column) => column,
  );

  GeneratedColumn<String> get enforcementOffsetsJson => $composableBuilder(
    column: $table.enforcementOffsetsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get enforcementOffsetsDateKey => $composableBuilder(
    column: $table.enforcementOffsetsDateKey,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationGraceEnabled => $composableBuilder(
    column: $table.notificationGraceEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<int> get urgesResistedTotal => $composableBuilder(
    column: $table.urgesResistedTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get urgesResistedToday => $composableBuilder(
    column: $table.urgesResistedToday,
    builder: (column) => column,
  );

  GeneratedColumn<String> get urgesResistedDateKey => $composableBuilder(
    column: $table.urgesResistedDateKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weeklyQuestWeekKey => $composableBuilder(
    column: $table.weeklyQuestWeekKey,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyUrgesResisted => $composableBuilder(
    column: $table.weeklyUrgesResisted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyCleanDays => $composableBuilder(
    column: $table.weeklyCleanDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklySleepNights => $composableBuilder(
    column: $table.weeklySleepNights,
    builder: (column) => column,
  );

  GeneratedColumn<int> get weeklyClaimedMask => $composableBuilder(
    column: $table.weeklyClaimedMask,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastCelebratedLifeStage => $composableBuilder(
    column: $table.lastCelebratedLifeStage,
    builder: (column) => column,
  );

  GeneratedColumn<int> get bestStreakDays => $composableBuilder(
    column: $table.bestStreakDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get selectedBiomeIndex => $composableBuilder(
    column: $table.selectedBiomeIndex,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pomodoroEndsAtEpochMs => $composableBuilder(
    column: $table.pomodoroEndsAtEpochMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pomodoroDurationMinutes => $composableBuilder(
    column: $table.pomodoroDurationMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pomodoroSessionsCompleted => $composableBuilder(
    column: $table.pomodoroSessionsCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get soundEffectsEnabled => $composableBuilder(
    column: $table.soundEffectsEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<String> get pomodoroSoundscape => $composableBuilder(
    column: $table.pomodoroSoundscape,
    builder: (column) => column,
  );

  GeneratedColumn<int> get pomodoroBreakEndsAtEpochMs => $composableBuilder(
    column: $table.pomodoroBreakEndsAtEpochMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get urgePointsProgress => $composableBuilder(
    column: $table.urgePointsProgress,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastUrgeRecordedAtEpochMs => $composableBuilder(
    column: $table.lastUrgeRecordedAtEpochMs,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSetting,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSetting,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
          ),
          AppSetting,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<int> breakPassDurationMinutes = const Value.absent(),
                Value<bool> focusLockPaused = const Value.absent(),
                Value<int> themeModeIndex = const Value.absent(),
                Value<bool> simUsageAccessGranted = const Value.absent(),
                Value<bool> simAccessibilityGranted = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<int> eveningRecapHour = const Value.absent(),
                Value<int> eveningRecapMinute = const Value.absent(),
                Value<bool> statusBarPetEnabled = const Value.absent(),
                Value<String?> lastCuredDateKey = const Value.absent(),
                Value<int> curedAtMinutes = const Value.absent(),
                Value<int> sleepStartHour = const Value.absent(),
                Value<int> sleepStartMinute = const Value.absent(),
                Value<int> sleepEndHour = const Value.absent(),
                Value<int> sleepEndMinute = const Value.absent(),
                Value<int> lateNightPenaltyMinutes = const Value.absent(),
                Value<String?> lateNightDateKey = const Value.absent(),
                Value<bool> simLateNight = const Value.absent(),
                Value<int> pausedUntilEpochMs = const Value.absent(),
                Value<String?> lastPauseDateKey = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<String?> lastRewardedDateKey = const Value.absent(),
                Value<int> bonusFocusMinutes = const Value.absent(),
                Value<int> diedAtEpochMs = const Value.absent(),
                Value<bool> familyLost = const Value.absent(),
                Value<String> enforcementOffsetsJson = const Value.absent(),
                Value<String?> enforcementOffsetsDateKey = const Value.absent(),
                Value<bool> notificationGraceEnabled = const Value.absent(),
                Value<int> urgesResistedTotal = const Value.absent(),
                Value<int> urgesResistedToday = const Value.absent(),
                Value<String?> urgesResistedDateKey = const Value.absent(),
                Value<String?> weeklyQuestWeekKey = const Value.absent(),
                Value<int> weeklyUrgesResisted = const Value.absent(),
                Value<int> weeklyCleanDays = const Value.absent(),
                Value<int> weeklySleepNights = const Value.absent(),
                Value<int> weeklyClaimedMask = const Value.absent(),
                Value<int> lastCelebratedLifeStage = const Value.absent(),
                Value<int> bestStreakDays = const Value.absent(),
                Value<int> selectedBiomeIndex = const Value.absent(),
                Value<int> pomodoroEndsAtEpochMs = const Value.absent(),
                Value<int> pomodoroDurationMinutes = const Value.absent(),
                Value<int> pomodoroSessionsCompleted = const Value.absent(),
                Value<bool> soundEffectsEnabled = const Value.absent(),
                Value<String> pomodoroSoundscape = const Value.absent(),
                Value<int> pomodoroBreakEndsAtEpochMs = const Value.absent(),
                Value<int> urgePointsProgress = const Value.absent(),
                Value<int> lastUrgeRecordedAtEpochMs = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                onboardingCompleted: onboardingCompleted,
                breakPassDurationMinutes: breakPassDurationMinutes,
                focusLockPaused: focusLockPaused,
                themeModeIndex: themeModeIndex,
                simUsageAccessGranted: simUsageAccessGranted,
                simAccessibilityGranted: simAccessibilityGranted,
                notificationsEnabled: notificationsEnabled,
                eveningRecapHour: eveningRecapHour,
                eveningRecapMinute: eveningRecapMinute,
                statusBarPetEnabled: statusBarPetEnabled,
                lastCuredDateKey: lastCuredDateKey,
                curedAtMinutes: curedAtMinutes,
                sleepStartHour: sleepStartHour,
                sleepStartMinute: sleepStartMinute,
                sleepEndHour: sleepEndHour,
                sleepEndMinute: sleepEndMinute,
                lateNightPenaltyMinutes: lateNightPenaltyMinutes,
                lateNightDateKey: lateNightDateKey,
                simLateNight: simLateNight,
                pausedUntilEpochMs: pausedUntilEpochMs,
                lastPauseDateKey: lastPauseDateKey,
                streakDays: streakDays,
                lastRewardedDateKey: lastRewardedDateKey,
                bonusFocusMinutes: bonusFocusMinutes,
                diedAtEpochMs: diedAtEpochMs,
                familyLost: familyLost,
                enforcementOffsetsJson: enforcementOffsetsJson,
                enforcementOffsetsDateKey: enforcementOffsetsDateKey,
                notificationGraceEnabled: notificationGraceEnabled,
                urgesResistedTotal: urgesResistedTotal,
                urgesResistedToday: urgesResistedToday,
                urgesResistedDateKey: urgesResistedDateKey,
                weeklyQuestWeekKey: weeklyQuestWeekKey,
                weeklyUrgesResisted: weeklyUrgesResisted,
                weeklyCleanDays: weeklyCleanDays,
                weeklySleepNights: weeklySleepNights,
                weeklyClaimedMask: weeklyClaimedMask,
                lastCelebratedLifeStage: lastCelebratedLifeStage,
                bestStreakDays: bestStreakDays,
                selectedBiomeIndex: selectedBiomeIndex,
                pomodoroEndsAtEpochMs: pomodoroEndsAtEpochMs,
                pomodoroDurationMinutes: pomodoroDurationMinutes,
                pomodoroSessionsCompleted: pomodoroSessionsCompleted,
                soundEffectsEnabled: soundEffectsEnabled,
                pomodoroSoundscape: pomodoroSoundscape,
                pomodoroBreakEndsAtEpochMs: pomodoroBreakEndsAtEpochMs,
                urgePointsProgress: urgePointsProgress,
                lastUrgeRecordedAtEpochMs: lastUrgeRecordedAtEpochMs,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<int> breakPassDurationMinutes = const Value.absent(),
                Value<bool> focusLockPaused = const Value.absent(),
                Value<int> themeModeIndex = const Value.absent(),
                Value<bool> simUsageAccessGranted = const Value.absent(),
                Value<bool> simAccessibilityGranted = const Value.absent(),
                Value<bool> notificationsEnabled = const Value.absent(),
                Value<int> eveningRecapHour = const Value.absent(),
                Value<int> eveningRecapMinute = const Value.absent(),
                Value<bool> statusBarPetEnabled = const Value.absent(),
                Value<String?> lastCuredDateKey = const Value.absent(),
                Value<int> curedAtMinutes = const Value.absent(),
                Value<int> sleepStartHour = const Value.absent(),
                Value<int> sleepStartMinute = const Value.absent(),
                Value<int> sleepEndHour = const Value.absent(),
                Value<int> sleepEndMinute = const Value.absent(),
                Value<int> lateNightPenaltyMinutes = const Value.absent(),
                Value<String?> lateNightDateKey = const Value.absent(),
                Value<bool> simLateNight = const Value.absent(),
                Value<int> pausedUntilEpochMs = const Value.absent(),
                Value<String?> lastPauseDateKey = const Value.absent(),
                Value<int> streakDays = const Value.absent(),
                Value<String?> lastRewardedDateKey = const Value.absent(),
                Value<int> bonusFocusMinutes = const Value.absent(),
                Value<int> diedAtEpochMs = const Value.absent(),
                Value<bool> familyLost = const Value.absent(),
                Value<String> enforcementOffsetsJson = const Value.absent(),
                Value<String?> enforcementOffsetsDateKey = const Value.absent(),
                Value<bool> notificationGraceEnabled = const Value.absent(),
                Value<int> urgesResistedTotal = const Value.absent(),
                Value<int> urgesResistedToday = const Value.absent(),
                Value<String?> urgesResistedDateKey = const Value.absent(),
                Value<String?> weeklyQuestWeekKey = const Value.absent(),
                Value<int> weeklyUrgesResisted = const Value.absent(),
                Value<int> weeklyCleanDays = const Value.absent(),
                Value<int> weeklySleepNights = const Value.absent(),
                Value<int> weeklyClaimedMask = const Value.absent(),
                Value<int> lastCelebratedLifeStage = const Value.absent(),
                Value<int> bestStreakDays = const Value.absent(),
                Value<int> selectedBiomeIndex = const Value.absent(),
                Value<int> pomodoroEndsAtEpochMs = const Value.absent(),
                Value<int> pomodoroDurationMinutes = const Value.absent(),
                Value<int> pomodoroSessionsCompleted = const Value.absent(),
                Value<bool> soundEffectsEnabled = const Value.absent(),
                Value<String> pomodoroSoundscape = const Value.absent(),
                Value<int> pomodoroBreakEndsAtEpochMs = const Value.absent(),
                Value<int> urgePointsProgress = const Value.absent(),
                Value<int> lastUrgeRecordedAtEpochMs = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                onboardingCompleted: onboardingCompleted,
                breakPassDurationMinutes: breakPassDurationMinutes,
                focusLockPaused: focusLockPaused,
                themeModeIndex: themeModeIndex,
                simUsageAccessGranted: simUsageAccessGranted,
                simAccessibilityGranted: simAccessibilityGranted,
                notificationsEnabled: notificationsEnabled,
                eveningRecapHour: eveningRecapHour,
                eveningRecapMinute: eveningRecapMinute,
                statusBarPetEnabled: statusBarPetEnabled,
                lastCuredDateKey: lastCuredDateKey,
                curedAtMinutes: curedAtMinutes,
                sleepStartHour: sleepStartHour,
                sleepStartMinute: sleepStartMinute,
                sleepEndHour: sleepEndHour,
                sleepEndMinute: sleepEndMinute,
                lateNightPenaltyMinutes: lateNightPenaltyMinutes,
                lateNightDateKey: lateNightDateKey,
                simLateNight: simLateNight,
                pausedUntilEpochMs: pausedUntilEpochMs,
                lastPauseDateKey: lastPauseDateKey,
                streakDays: streakDays,
                lastRewardedDateKey: lastRewardedDateKey,
                bonusFocusMinutes: bonusFocusMinutes,
                diedAtEpochMs: diedAtEpochMs,
                familyLost: familyLost,
                enforcementOffsetsJson: enforcementOffsetsJson,
                enforcementOffsetsDateKey: enforcementOffsetsDateKey,
                notificationGraceEnabled: notificationGraceEnabled,
                urgesResistedTotal: urgesResistedTotal,
                urgesResistedToday: urgesResistedToday,
                urgesResistedDateKey: urgesResistedDateKey,
                weeklyQuestWeekKey: weeklyQuestWeekKey,
                weeklyUrgesResisted: weeklyUrgesResisted,
                weeklyCleanDays: weeklyCleanDays,
                weeklySleepNights: weeklySleepNights,
                weeklyClaimedMask: weeklyClaimedMask,
                lastCelebratedLifeStage: lastCelebratedLifeStage,
                bestStreakDays: bestStreakDays,
                selectedBiomeIndex: selectedBiomeIndex,
                pomodoroEndsAtEpochMs: pomodoroEndsAtEpochMs,
                pomodoroDurationMinutes: pomodoroDurationMinutes,
                pomodoroSessionsCompleted: pomodoroSessionsCompleted,
                soundEffectsEnabled: soundEffectsEnabled,
                pomodoroSoundscape: pomodoroSoundscape,
                pomodoroBreakEndsAtEpochMs: pomodoroBreakEndsAtEpochMs,
                urgePointsProgress: urgePointsProgress,
                lastUrgeRecordedAtEpochMs: lastUrgeRecordedAtEpochMs,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSetting>(table),
                  BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>(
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

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSetting,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSetting,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSetting>,
      ),
      AppSetting,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$RestrictedAppsTableTableManager get restrictedApps =>
      $$RestrictedAppsTableTableManager(_db, _db.restrictedApps);
  $$DailyUsageRecordsTableTableManager get dailyUsageRecords =>
      $$DailyUsageRecordsTableTableManager(_db, _db.dailyUsageRecords);
  $$BreakPassUnlocksTableTableManager get breakPassUnlocks =>
      $$BreakPassUnlocksTableTableManager(_db, _db.breakPassUnlocks);
  $$BreakPassLedgerTableTableManager get breakPassLedger =>
      $$BreakPassLedgerTableTableManager(_db, _db.breakPassLedger);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
