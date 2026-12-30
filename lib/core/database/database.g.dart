// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PlacesTable extends Places with TableInfo<$PlacesTable, PlaceRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PlacesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _countryCodeMeta = const VerificationMeta(
    'countryCode',
  );
  @override
  late final GeneratedColumn<String> countryCode = GeneratedColumn<String>(
    'country_code',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _countryMeta = const VerificationMeta(
    'country',
  );
  @override
  late final GeneratedColumn<String> country = GeneratedColumn<String>(
    'country',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _regionMeta = const VerificationMeta('region');
  @override
  late final GeneratedColumn<String> region = GeneratedColumn<String>(
    'region',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _districtMeta = const VerificationMeta(
    'district',
  );
  @override
  late final GeneratedColumn<String> district = GeneratedColumn<String>(
    'district',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    countryCode,
    country,
    region,
    district,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'places';
  @override
  VerificationContext validateIntegrity(
    Insertable<PlaceRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('country_code')) {
      context.handle(
        _countryCodeMeta,
        countryCode.isAcceptableOrUnknown(
          data['country_code']!,
          _countryCodeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_countryCodeMeta);
    }
    if (data.containsKey('country')) {
      context.handle(
        _countryMeta,
        country.isAcceptableOrUnknown(data['country']!, _countryMeta),
      );
    } else if (isInserting) {
      context.missing(_countryMeta);
    }
    if (data.containsKey('region')) {
      context.handle(
        _regionMeta,
        region.isAcceptableOrUnknown(data['region']!, _regionMeta),
      );
    } else if (isInserting) {
      context.missing(_regionMeta);
    }
    if (data.containsKey('district')) {
      context.handle(
        _districtMeta,
        district.isAcceptableOrUnknown(data['district']!, _districtMeta),
      );
    } else if (isInserting) {
      context.missing(_districtMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {countryCode, region, district},
  ];
  @override
  PlaceRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return PlaceRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      countryCode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country_code'],
      )!,
      country: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}country'],
      )!,
      region: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}region'],
      )!,
      district: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}district'],
      )!,
    );
  }

  @override
  $PlacesTable createAlias(String alias) {
    return $PlacesTable(attachedDatabase, alias);
  }
}

class PlaceRow extends DataClass implements Insertable<PlaceRow> {
  final int id;
  final String countryCode;
  final String country;
  final String region;
  final String district;
  const PlaceRow({
    required this.id,
    required this.countryCode,
    required this.country,
    required this.region,
    required this.district,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['country_code'] = Variable<String>(countryCode);
    map['country'] = Variable<String>(country);
    map['region'] = Variable<String>(region);
    map['district'] = Variable<String>(district);
    return map;
  }

  PlacesCompanion toCompanion(bool nullToAbsent) {
    return PlacesCompanion(
      id: Value(id),
      countryCode: Value(countryCode),
      country: Value(country),
      region: Value(region),
      district: Value(district),
    );
  }

  factory PlaceRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return PlaceRow(
      id: serializer.fromJson<int>(json['id']),
      countryCode: serializer.fromJson<String>(json['countryCode']),
      country: serializer.fromJson<String>(json['country']),
      region: serializer.fromJson<String>(json['region']),
      district: serializer.fromJson<String>(json['district']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'countryCode': serializer.toJson<String>(countryCode),
      'country': serializer.toJson<String>(country),
      'region': serializer.toJson<String>(region),
      'district': serializer.toJson<String>(district),
    };
  }

  PlaceRow copyWith({
    int? id,
    String? countryCode,
    String? country,
    String? region,
    String? district,
  }) => PlaceRow(
    id: id ?? this.id,
    countryCode: countryCode ?? this.countryCode,
    country: country ?? this.country,
    region: region ?? this.region,
    district: district ?? this.district,
  );
  PlaceRow copyWithCompanion(PlacesCompanion data) {
    return PlaceRow(
      id: data.id.present ? data.id.value : this.id,
      countryCode: data.countryCode.present
          ? data.countryCode.value
          : this.countryCode,
      country: data.country.present ? data.country.value : this.country,
      region: data.region.present ? data.region.value : this.region,
      district: data.district.present ? data.district.value : this.district,
    );
  }

  @override
  String toString() {
    return (StringBuffer('PlaceRow(')
          ..write('id: $id, ')
          ..write('countryCode: $countryCode, ')
          ..write('country: $country, ')
          ..write('region: $region, ')
          ..write('district: $district')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, countryCode, country, region, district);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is PlaceRow &&
          other.id == this.id &&
          other.countryCode == this.countryCode &&
          other.country == this.country &&
          other.region == this.region &&
          other.district == this.district);
}

class PlacesCompanion extends UpdateCompanion<PlaceRow> {
  final Value<int> id;
  final Value<String> countryCode;
  final Value<String> country;
  final Value<String> region;
  final Value<String> district;
  const PlacesCompanion({
    this.id = const Value.absent(),
    this.countryCode = const Value.absent(),
    this.country = const Value.absent(),
    this.region = const Value.absent(),
    this.district = const Value.absent(),
  });
  PlacesCompanion.insert({
    this.id = const Value.absent(),
    required String countryCode,
    required String country,
    required String region,
    required String district,
  }) : countryCode = Value(countryCode),
       country = Value(country),
       region = Value(region),
       district = Value(district);
  static Insertable<PlaceRow> custom({
    Expression<int>? id,
    Expression<String>? countryCode,
    Expression<String>? country,
    Expression<String>? region,
    Expression<String>? district,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (countryCode != null) 'country_code': countryCode,
      if (country != null) 'country': country,
      if (region != null) 'region': region,
      if (district != null) 'district': district,
    });
  }

  PlacesCompanion copyWith({
    Value<int>? id,
    Value<String>? countryCode,
    Value<String>? country,
    Value<String>? region,
    Value<String>? district,
  }) {
    return PlacesCompanion(
      id: id ?? this.id,
      countryCode: countryCode ?? this.countryCode,
      country: country ?? this.country,
      region: region ?? this.region,
      district: district ?? this.district,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (countryCode.present) {
      map['country_code'] = Variable<String>(countryCode.value);
    }
    if (country.present) {
      map['country'] = Variable<String>(country.value);
    }
    if (region.present) {
      map['region'] = Variable<String>(region.value);
    }
    if (district.present) {
      map['district'] = Variable<String>(district.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PlacesCompanion(')
          ..write('id: $id, ')
          ..write('countryCode: $countryCode, ')
          ..write('country: $country, ')
          ..write('region: $region, ')
          ..write('district: $district')
          ..write(')'))
        .toString();
  }
}

class $AssetsTable extends Assets with TableInfo<$AssetsTable, Asset> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AssetsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<String> volume = GeneratedColumn<String>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _platformIdMeta = const VerificationMeta(
    'platformId',
  );
  @override
  late final GeneratedColumn<String> platformId = GeneratedColumn<String>(
    'platform_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  static const VerificationMeta _pathMeta = const VerificationMeta('path');
  @override
  late final GeneratedColumn<String> path = GeneratedColumn<String>(
    'path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mimeMeta = const VerificationMeta('mime');
  @override
  late final GeneratedColumn<String> mime = GeneratedColumn<String>(
    'mime',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sizeMeta = const VerificationMeta('size');
  @override
  late final GeneratedColumn<int> size = GeneratedColumn<int>(
    'size',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _widthMeta = const VerificationMeta('width');
  @override
  late final GeneratedColumn<int> width = GeneratedColumn<int>(
    'width',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _heightMeta = const VerificationMeta('height');
  @override
  late final GeneratedColumn<int> height = GeneratedColumn<int>(
    'height',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _takenAtMeta = const VerificationMeta(
    'takenAt',
  );
  @override
  late final GeneratedColumn<int> takenAt = GeneratedColumn<int>(
    'taken_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _takenFromFileMeta = const VerificationMeta(
    'takenFromFile',
  );
  @override
  late final GeneratedColumn<bool> takenFromFile = GeneratedColumn<bool>(
    'taken_from_file',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("taken_from_file" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _offsetMinutesMeta = const VerificationMeta(
    'offsetMinutes',
  );
  @override
  late final GeneratedColumn<int> offsetMinutes = GeneratedColumn<int>(
    'offset_minutes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<int> day = GeneratedColumn<int>(
    'day',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _modifiedAtMeta = const VerificationMeta(
    'modifiedAt',
  );
  @override
  late final GeneratedColumn<int> modifiedAt = GeneratedColumn<int>(
    'modified_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _placeIdMeta = const VerificationMeta(
    'placeId',
  );
  @override
  late final GeneratedColumn<int> placeId = GeneratedColumn<int>(
    'place_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES places (id)',
    ),
  );
  static const VerificationMeta _locationReadMeta = const VerificationMeta(
    'locationRead',
  );
  @override
  late final GeneratedColumn<bool> locationRead = GeneratedColumn<bool>(
    'location_read',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("location_read" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  late final GeneratedColumnWithTypeConverter<Visibility, int> visibility =
      GeneratedColumn<int>(
        'visibility',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<Visibility>($AssetsTable.$convertervisibility);
  @override
  List<GeneratedColumn> get $columns => [
    id,
    volume,
    platformId,
    name,
    path,
    mime,
    size,
    width,
    height,
    takenAt,
    takenFromFile,
    offsetMinutes,
    day,
    modifiedAt,
    latitude,
    longitude,
    placeId,
    locationRead,
    visibility,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'assets';
  @override
  VerificationContext validateIntegrity(
    Insertable<Asset> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeMeta);
    }
    if (data.containsKey('platform_id')) {
      context.handle(
        _platformIdMeta,
        platformId.isAcceptableOrUnknown(data['platform_id']!, _platformIdMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('path')) {
      context.handle(
        _pathMeta,
        path.isAcceptableOrUnknown(data['path']!, _pathMeta),
      );
    } else if (isInserting) {
      context.missing(_pathMeta);
    }
    if (data.containsKey('mime')) {
      context.handle(
        _mimeMeta,
        mime.isAcceptableOrUnknown(data['mime']!, _mimeMeta),
      );
    } else if (isInserting) {
      context.missing(_mimeMeta);
    }
    if (data.containsKey('size')) {
      context.handle(
        _sizeMeta,
        size.isAcceptableOrUnknown(data['size']!, _sizeMeta),
      );
    } else if (isInserting) {
      context.missing(_sizeMeta);
    }
    if (data.containsKey('width')) {
      context.handle(
        _widthMeta,
        width.isAcceptableOrUnknown(data['width']!, _widthMeta),
      );
    } else if (isInserting) {
      context.missing(_widthMeta);
    }
    if (data.containsKey('height')) {
      context.handle(
        _heightMeta,
        height.isAcceptableOrUnknown(data['height']!, _heightMeta),
      );
    } else if (isInserting) {
      context.missing(_heightMeta);
    }
    if (data.containsKey('taken_at')) {
      context.handle(
        _takenAtMeta,
        takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta),
      );
    }
    if (data.containsKey('taken_from_file')) {
      context.handle(
        _takenFromFileMeta,
        takenFromFile.isAcceptableOrUnknown(
          data['taken_from_file']!,
          _takenFromFileMeta,
        ),
      );
    }
    if (data.containsKey('offset_minutes')) {
      context.handle(
        _offsetMinutesMeta,
        offsetMinutes.isAcceptableOrUnknown(
          data['offset_minutes']!,
          _offsetMinutesMeta,
        ),
      );
    }
    if (data.containsKey('day')) {
      context.handle(
        _dayMeta,
        day.isAcceptableOrUnknown(data['day']!, _dayMeta),
      );
    }
    if (data.containsKey('modified_at')) {
      context.handle(
        _modifiedAtMeta,
        modifiedAt.isAcceptableOrUnknown(data['modified_at']!, _modifiedAtMeta),
      );
    } else if (isInserting) {
      context.missing(_modifiedAtMeta);
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    }
    if (data.containsKey('place_id')) {
      context.handle(
        _placeIdMeta,
        placeId.isAcceptableOrUnknown(data['place_id']!, _placeIdMeta),
      );
    }
    if (data.containsKey('location_read')) {
      context.handle(
        _locationReadMeta,
        locationRead.isAcceptableOrUnknown(
          data['location_read']!,
          _locationReadMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {volume, platformId},
  ];
  @override
  Asset map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Asset(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}volume'],
      )!,
      platformId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}platform_id'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      path: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}path'],
      )!,
      mime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}mime'],
      )!,
      size: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size'],
      )!,
      width: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}width'],
      )!,
      height: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}height'],
      )!,
      takenAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}taken_at'],
      ),
      takenFromFile: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}taken_from_file'],
      )!,
      offsetMinutes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}offset_minutes'],
      ),
      day: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}day'],
      ),
      modifiedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}modified_at'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      ),
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      ),
      placeId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}place_id'],
      ),
      locationRead: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}location_read'],
      )!,
      visibility: $AssetsTable.$convertervisibility.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}visibility'],
        )!,
      ),
    );
  }

  @override
  $AssetsTable createAlias(String alias) {
    return $AssetsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<Visibility, int, int> $convertervisibility =
      const EnumIndexConverter<Visibility>(Visibility.values);
}

class Asset extends DataClass implements Insertable<Asset> {
  final int id;
  final String volume;

  /// OS가 붙인 ID. null이면 연결이 끊겨 다시 찾는 중이다.
  final String? platformId;
  final String name;
  final String path;
  final String mime;
  final int size;
  final int width;
  final int height;

  /// UTC 밀리초. OS 값이 없으면 사진 파일에서 읽은 값, 둘 다 없으면 null.
  final int? takenAt;
  final bool takenFromFile;
  final int? offsetMinutes;

  /// 찍은 곳의 날짜(20261003). 시차를 모르면 읽을 때 기기의 시간대로 정한다. 날짜 앨범의 기준이다.
  final int? day;

  /// 파일이 바뀐 시각. 촬영일로 쓰지 않는다.
  final int modifiedAt;
  final double? latitude;
  final double? longitude;
  final int? placeId;

  /// 위치 권한이 있는 상태에서 읽었는가. 아니면 권한을 받은 뒤 다시 읽는다.
  final bool locationRead;
  final Visibility visibility;
  const Asset({
    required this.id,
    required this.volume,
    this.platformId,
    required this.name,
    required this.path,
    required this.mime,
    required this.size,
    required this.width,
    required this.height,
    this.takenAt,
    required this.takenFromFile,
    this.offsetMinutes,
    this.day,
    required this.modifiedAt,
    this.latitude,
    this.longitude,
    this.placeId,
    required this.locationRead,
    required this.visibility,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['volume'] = Variable<String>(volume);
    if (!nullToAbsent || platformId != null) {
      map['platform_id'] = Variable<String>(platformId);
    }
    map['name'] = Variable<String>(name);
    map['path'] = Variable<String>(path);
    map['mime'] = Variable<String>(mime);
    map['size'] = Variable<int>(size);
    map['width'] = Variable<int>(width);
    map['height'] = Variable<int>(height);
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<int>(takenAt);
    }
    map['taken_from_file'] = Variable<bool>(takenFromFile);
    if (!nullToAbsent || offsetMinutes != null) {
      map['offset_minutes'] = Variable<int>(offsetMinutes);
    }
    if (!nullToAbsent || day != null) {
      map['day'] = Variable<int>(day);
    }
    map['modified_at'] = Variable<int>(modifiedAt);
    if (!nullToAbsent || latitude != null) {
      map['latitude'] = Variable<double>(latitude);
    }
    if (!nullToAbsent || longitude != null) {
      map['longitude'] = Variable<double>(longitude);
    }
    if (!nullToAbsent || placeId != null) {
      map['place_id'] = Variable<int>(placeId);
    }
    map['location_read'] = Variable<bool>(locationRead);
    {
      map['visibility'] = Variable<int>(
        $AssetsTable.$convertervisibility.toSql(visibility),
      );
    }
    return map;
  }

  AssetsCompanion toCompanion(bool nullToAbsent) {
    return AssetsCompanion(
      id: Value(id),
      volume: Value(volume),
      platformId: platformId == null && nullToAbsent
          ? const Value.absent()
          : Value(platformId),
      name: Value(name),
      path: Value(path),
      mime: Value(mime),
      size: Value(size),
      width: Value(width),
      height: Value(height),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
      takenFromFile: Value(takenFromFile),
      offsetMinutes: offsetMinutes == null && nullToAbsent
          ? const Value.absent()
          : Value(offsetMinutes),
      day: day == null && nullToAbsent ? const Value.absent() : Value(day),
      modifiedAt: Value(modifiedAt),
      latitude: latitude == null && nullToAbsent
          ? const Value.absent()
          : Value(latitude),
      longitude: longitude == null && nullToAbsent
          ? const Value.absent()
          : Value(longitude),
      placeId: placeId == null && nullToAbsent
          ? const Value.absent()
          : Value(placeId),
      locationRead: Value(locationRead),
      visibility: Value(visibility),
    );
  }

  factory Asset.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Asset(
      id: serializer.fromJson<int>(json['id']),
      volume: serializer.fromJson<String>(json['volume']),
      platformId: serializer.fromJson<String?>(json['platformId']),
      name: serializer.fromJson<String>(json['name']),
      path: serializer.fromJson<String>(json['path']),
      mime: serializer.fromJson<String>(json['mime']),
      size: serializer.fromJson<int>(json['size']),
      width: serializer.fromJson<int>(json['width']),
      height: serializer.fromJson<int>(json['height']),
      takenAt: serializer.fromJson<int?>(json['takenAt']),
      takenFromFile: serializer.fromJson<bool>(json['takenFromFile']),
      offsetMinutes: serializer.fromJson<int?>(json['offsetMinutes']),
      day: serializer.fromJson<int?>(json['day']),
      modifiedAt: serializer.fromJson<int>(json['modifiedAt']),
      latitude: serializer.fromJson<double?>(json['latitude']),
      longitude: serializer.fromJson<double?>(json['longitude']),
      placeId: serializer.fromJson<int?>(json['placeId']),
      locationRead: serializer.fromJson<bool>(json['locationRead']),
      visibility: $AssetsTable.$convertervisibility.fromJson(
        serializer.fromJson<int>(json['visibility']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'volume': serializer.toJson<String>(volume),
      'platformId': serializer.toJson<String?>(platformId),
      'name': serializer.toJson<String>(name),
      'path': serializer.toJson<String>(path),
      'mime': serializer.toJson<String>(mime),
      'size': serializer.toJson<int>(size),
      'width': serializer.toJson<int>(width),
      'height': serializer.toJson<int>(height),
      'takenAt': serializer.toJson<int?>(takenAt),
      'takenFromFile': serializer.toJson<bool>(takenFromFile),
      'offsetMinutes': serializer.toJson<int?>(offsetMinutes),
      'day': serializer.toJson<int?>(day),
      'modifiedAt': serializer.toJson<int>(modifiedAt),
      'latitude': serializer.toJson<double?>(latitude),
      'longitude': serializer.toJson<double?>(longitude),
      'placeId': serializer.toJson<int?>(placeId),
      'locationRead': serializer.toJson<bool>(locationRead),
      'visibility': serializer.toJson<int>(
        $AssetsTable.$convertervisibility.toJson(visibility),
      ),
    };
  }

  Asset copyWith({
    int? id,
    String? volume,
    Value<String?> platformId = const Value.absent(),
    String? name,
    String? path,
    String? mime,
    int? size,
    int? width,
    int? height,
    Value<int?> takenAt = const Value.absent(),
    bool? takenFromFile,
    Value<int?> offsetMinutes = const Value.absent(),
    Value<int?> day = const Value.absent(),
    int? modifiedAt,
    Value<double?> latitude = const Value.absent(),
    Value<double?> longitude = const Value.absent(),
    Value<int?> placeId = const Value.absent(),
    bool? locationRead,
    Visibility? visibility,
  }) => Asset(
    id: id ?? this.id,
    volume: volume ?? this.volume,
    platformId: platformId.present ? platformId.value : this.platformId,
    name: name ?? this.name,
    path: path ?? this.path,
    mime: mime ?? this.mime,
    size: size ?? this.size,
    width: width ?? this.width,
    height: height ?? this.height,
    takenAt: takenAt.present ? takenAt.value : this.takenAt,
    takenFromFile: takenFromFile ?? this.takenFromFile,
    offsetMinutes: offsetMinutes.present
        ? offsetMinutes.value
        : this.offsetMinutes,
    day: day.present ? day.value : this.day,
    modifiedAt: modifiedAt ?? this.modifiedAt,
    latitude: latitude.present ? latitude.value : this.latitude,
    longitude: longitude.present ? longitude.value : this.longitude,
    placeId: placeId.present ? placeId.value : this.placeId,
    locationRead: locationRead ?? this.locationRead,
    visibility: visibility ?? this.visibility,
  );
  Asset copyWithCompanion(AssetsCompanion data) {
    return Asset(
      id: data.id.present ? data.id.value : this.id,
      volume: data.volume.present ? data.volume.value : this.volume,
      platformId: data.platformId.present
          ? data.platformId.value
          : this.platformId,
      name: data.name.present ? data.name.value : this.name,
      path: data.path.present ? data.path.value : this.path,
      mime: data.mime.present ? data.mime.value : this.mime,
      size: data.size.present ? data.size.value : this.size,
      width: data.width.present ? data.width.value : this.width,
      height: data.height.present ? data.height.value : this.height,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      takenFromFile: data.takenFromFile.present
          ? data.takenFromFile.value
          : this.takenFromFile,
      offsetMinutes: data.offsetMinutes.present
          ? data.offsetMinutes.value
          : this.offsetMinutes,
      day: data.day.present ? data.day.value : this.day,
      modifiedAt: data.modifiedAt.present
          ? data.modifiedAt.value
          : this.modifiedAt,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      placeId: data.placeId.present ? data.placeId.value : this.placeId,
      locationRead: data.locationRead.present
          ? data.locationRead.value
          : this.locationRead,
      visibility: data.visibility.present
          ? data.visibility.value
          : this.visibility,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Asset(')
          ..write('id: $id, ')
          ..write('volume: $volume, ')
          ..write('platformId: $platformId, ')
          ..write('name: $name, ')
          ..write('path: $path, ')
          ..write('mime: $mime, ')
          ..write('size: $size, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('takenAt: $takenAt, ')
          ..write('takenFromFile: $takenFromFile, ')
          ..write('offsetMinutes: $offsetMinutes, ')
          ..write('day: $day, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('placeId: $placeId, ')
          ..write('locationRead: $locationRead, ')
          ..write('visibility: $visibility')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    volume,
    platformId,
    name,
    path,
    mime,
    size,
    width,
    height,
    takenAt,
    takenFromFile,
    offsetMinutes,
    day,
    modifiedAt,
    latitude,
    longitude,
    placeId,
    locationRead,
    visibility,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Asset &&
          other.id == this.id &&
          other.volume == this.volume &&
          other.platformId == this.platformId &&
          other.name == this.name &&
          other.path == this.path &&
          other.mime == this.mime &&
          other.size == this.size &&
          other.width == this.width &&
          other.height == this.height &&
          other.takenAt == this.takenAt &&
          other.takenFromFile == this.takenFromFile &&
          other.offsetMinutes == this.offsetMinutes &&
          other.day == this.day &&
          other.modifiedAt == this.modifiedAt &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.placeId == this.placeId &&
          other.locationRead == this.locationRead &&
          other.visibility == this.visibility);
}

class AssetsCompanion extends UpdateCompanion<Asset> {
  final Value<int> id;
  final Value<String> volume;
  final Value<String?> platformId;
  final Value<String> name;
  final Value<String> path;
  final Value<String> mime;
  final Value<int> size;
  final Value<int> width;
  final Value<int> height;
  final Value<int?> takenAt;
  final Value<bool> takenFromFile;
  final Value<int?> offsetMinutes;
  final Value<int?> day;
  final Value<int> modifiedAt;
  final Value<double?> latitude;
  final Value<double?> longitude;
  final Value<int?> placeId;
  final Value<bool> locationRead;
  final Value<Visibility> visibility;
  const AssetsCompanion({
    this.id = const Value.absent(),
    this.volume = const Value.absent(),
    this.platformId = const Value.absent(),
    this.name = const Value.absent(),
    this.path = const Value.absent(),
    this.mime = const Value.absent(),
    this.size = const Value.absent(),
    this.width = const Value.absent(),
    this.height = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.takenFromFile = const Value.absent(),
    this.offsetMinutes = const Value.absent(),
    this.day = const Value.absent(),
    this.modifiedAt = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.placeId = const Value.absent(),
    this.locationRead = const Value.absent(),
    this.visibility = const Value.absent(),
  });
  AssetsCompanion.insert({
    this.id = const Value.absent(),
    required String volume,
    this.platformId = const Value.absent(),
    required String name,
    required String path,
    required String mime,
    required int size,
    required int width,
    required int height,
    this.takenAt = const Value.absent(),
    this.takenFromFile = const Value.absent(),
    this.offsetMinutes = const Value.absent(),
    this.day = const Value.absent(),
    required int modifiedAt,
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.placeId = const Value.absent(),
    this.locationRead = const Value.absent(),
    this.visibility = const Value.absent(),
  }) : volume = Value(volume),
       name = Value(name),
       path = Value(path),
       mime = Value(mime),
       size = Value(size),
       width = Value(width),
       height = Value(height),
       modifiedAt = Value(modifiedAt);
  static Insertable<Asset> custom({
    Expression<int>? id,
    Expression<String>? volume,
    Expression<String>? platformId,
    Expression<String>? name,
    Expression<String>? path,
    Expression<String>? mime,
    Expression<int>? size,
    Expression<int>? width,
    Expression<int>? height,
    Expression<int>? takenAt,
    Expression<bool>? takenFromFile,
    Expression<int>? offsetMinutes,
    Expression<int>? day,
    Expression<int>? modifiedAt,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<int>? placeId,
    Expression<bool>? locationRead,
    Expression<int>? visibility,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (volume != null) 'volume': volume,
      if (platformId != null) 'platform_id': platformId,
      if (name != null) 'name': name,
      if (path != null) 'path': path,
      if (mime != null) 'mime': mime,
      if (size != null) 'size': size,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (takenAt != null) 'taken_at': takenAt,
      if (takenFromFile != null) 'taken_from_file': takenFromFile,
      if (offsetMinutes != null) 'offset_minutes': offsetMinutes,
      if (day != null) 'day': day,
      if (modifiedAt != null) 'modified_at': modifiedAt,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (placeId != null) 'place_id': placeId,
      if (locationRead != null) 'location_read': locationRead,
      if (visibility != null) 'visibility': visibility,
    });
  }

  AssetsCompanion copyWith({
    Value<int>? id,
    Value<String>? volume,
    Value<String?>? platformId,
    Value<String>? name,
    Value<String>? path,
    Value<String>? mime,
    Value<int>? size,
    Value<int>? width,
    Value<int>? height,
    Value<int?>? takenAt,
    Value<bool>? takenFromFile,
    Value<int?>? offsetMinutes,
    Value<int?>? day,
    Value<int>? modifiedAt,
    Value<double?>? latitude,
    Value<double?>? longitude,
    Value<int?>? placeId,
    Value<bool>? locationRead,
    Value<Visibility>? visibility,
  }) {
    return AssetsCompanion(
      id: id ?? this.id,
      volume: volume ?? this.volume,
      platformId: platformId ?? this.platformId,
      name: name ?? this.name,
      path: path ?? this.path,
      mime: mime ?? this.mime,
      size: size ?? this.size,
      width: width ?? this.width,
      height: height ?? this.height,
      takenAt: takenAt ?? this.takenAt,
      takenFromFile: takenFromFile ?? this.takenFromFile,
      offsetMinutes: offsetMinutes ?? this.offsetMinutes,
      day: day ?? this.day,
      modifiedAt: modifiedAt ?? this.modifiedAt,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      placeId: placeId ?? this.placeId,
      locationRead: locationRead ?? this.locationRead,
      visibility: visibility ?? this.visibility,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (volume.present) {
      map['volume'] = Variable<String>(volume.value);
    }
    if (platformId.present) {
      map['platform_id'] = Variable<String>(platformId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (path.present) {
      map['path'] = Variable<String>(path.value);
    }
    if (mime.present) {
      map['mime'] = Variable<String>(mime.value);
    }
    if (size.present) {
      map['size'] = Variable<int>(size.value);
    }
    if (width.present) {
      map['width'] = Variable<int>(width.value);
    }
    if (height.present) {
      map['height'] = Variable<int>(height.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<int>(takenAt.value);
    }
    if (takenFromFile.present) {
      map['taken_from_file'] = Variable<bool>(takenFromFile.value);
    }
    if (offsetMinutes.present) {
      map['offset_minutes'] = Variable<int>(offsetMinutes.value);
    }
    if (day.present) {
      map['day'] = Variable<int>(day.value);
    }
    if (modifiedAt.present) {
      map['modified_at'] = Variable<int>(modifiedAt.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (placeId.present) {
      map['place_id'] = Variable<int>(placeId.value);
    }
    if (locationRead.present) {
      map['location_read'] = Variable<bool>(locationRead.value);
    }
    if (visibility.present) {
      map['visibility'] = Variable<int>(
        $AssetsTable.$convertervisibility.toSql(visibility.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AssetsCompanion(')
          ..write('id: $id, ')
          ..write('volume: $volume, ')
          ..write('platformId: $platformId, ')
          ..write('name: $name, ')
          ..write('path: $path, ')
          ..write('mime: $mime, ')
          ..write('size: $size, ')
          ..write('width: $width, ')
          ..write('height: $height, ')
          ..write('takenAt: $takenAt, ')
          ..write('takenFromFile: $takenFromFile, ')
          ..write('offsetMinutes: $offsetMinutes, ')
          ..write('day: $day, ')
          ..write('modifiedAt: $modifiedAt, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('placeId: $placeId, ')
          ..write('locationRead: $locationRead, ')
          ..write('visibility: $visibility')
          ..write(')'))
        .toString();
  }
}

class $SpotNamesTable extends SpotNames
    with TableInfo<$SpotNamesTable, SpotName> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SpotNamesTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _latitudeMeta = const VerificationMeta(
    'latitude',
  );
  @override
  late final GeneratedColumn<double> latitude = GeneratedColumn<double>(
    'latitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _longitudeMeta = const VerificationMeta(
    'longitude',
  );
  @override
  late final GeneratedColumn<double> longitude = GeneratedColumn<double>(
    'longitude',
    aliasedName,
    false,
    type: DriftSqlType.double,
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
  List<GeneratedColumn> get $columns => [id, latitude, longitude, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'spot_names';
  @override
  VerificationContext validateIntegrity(
    Insertable<SpotName> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('latitude')) {
      context.handle(
        _latitudeMeta,
        latitude.isAcceptableOrUnknown(data['latitude']!, _latitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_latitudeMeta);
    }
    if (data.containsKey('longitude')) {
      context.handle(
        _longitudeMeta,
        longitude.isAcceptableOrUnknown(data['longitude']!, _longitudeMeta),
      );
    } else if (isInserting) {
      context.missing(_longitudeMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SpotName map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SpotName(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      latitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}latitude'],
      )!,
      longitude: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}longitude'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
    );
  }

  @override
  $SpotNamesTable createAlias(String alias) {
    return $SpotNamesTable(attachedDatabase, alias);
  }
}

class SpotName extends DataClass implements Insertable<SpotName> {
  final int id;
  final double latitude;
  final double longitude;
  final String name;
  const SpotName({
    required this.id,
    required this.latitude,
    required this.longitude,
    required this.name,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['latitude'] = Variable<double>(latitude);
    map['longitude'] = Variable<double>(longitude);
    map['name'] = Variable<String>(name);
    return map;
  }

  SpotNamesCompanion toCompanion(bool nullToAbsent) {
    return SpotNamesCompanion(
      id: Value(id),
      latitude: Value(latitude),
      longitude: Value(longitude),
      name: Value(name),
    );
  }

  factory SpotName.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SpotName(
      id: serializer.fromJson<int>(json['id']),
      latitude: serializer.fromJson<double>(json['latitude']),
      longitude: serializer.fromJson<double>(json['longitude']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'latitude': serializer.toJson<double>(latitude),
      'longitude': serializer.toJson<double>(longitude),
      'name': serializer.toJson<String>(name),
    };
  }

  SpotName copyWith({
    int? id,
    double? latitude,
    double? longitude,
    String? name,
  }) => SpotName(
    id: id ?? this.id,
    latitude: latitude ?? this.latitude,
    longitude: longitude ?? this.longitude,
    name: name ?? this.name,
  );
  SpotName copyWithCompanion(SpotNamesCompanion data) {
    return SpotName(
      id: data.id.present ? data.id.value : this.id,
      latitude: data.latitude.present ? data.latitude.value : this.latitude,
      longitude: data.longitude.present ? data.longitude.value : this.longitude,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SpotName(')
          ..write('id: $id, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, latitude, longitude, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SpotName &&
          other.id == this.id &&
          other.latitude == this.latitude &&
          other.longitude == this.longitude &&
          other.name == this.name);
}

class SpotNamesCompanion extends UpdateCompanion<SpotName> {
  final Value<int> id;
  final Value<double> latitude;
  final Value<double> longitude;
  final Value<String> name;
  const SpotNamesCompanion({
    this.id = const Value.absent(),
    this.latitude = const Value.absent(),
    this.longitude = const Value.absent(),
    this.name = const Value.absent(),
  });
  SpotNamesCompanion.insert({
    this.id = const Value.absent(),
    required double latitude,
    required double longitude,
    required String name,
  }) : latitude = Value(latitude),
       longitude = Value(longitude),
       name = Value(name);
  static Insertable<SpotName> custom({
    Expression<int>? id,
    Expression<double>? latitude,
    Expression<double>? longitude,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (latitude != null) 'latitude': latitude,
      if (longitude != null) 'longitude': longitude,
      if (name != null) 'name': name,
    });
  }

  SpotNamesCompanion copyWith({
    Value<int>? id,
    Value<double>? latitude,
    Value<double>? longitude,
    Value<String>? name,
  }) {
    return SpotNamesCompanion(
      id: id ?? this.id,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (latitude.present) {
      map['latitude'] = Variable<double>(latitude.value);
    }
    if (longitude.present) {
      map['longitude'] = Variable<double>(longitude.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SpotNamesCompanion(')
          ..write('id: $id, ')
          ..write('latitude: $latitude, ')
          ..write('longitude: $longitude, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $StagesTable extends Stages with TableInfo<$StagesTable, Stage> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StagesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stageMeta = const VerificationMeta('stage');
  @override
  late final GeneratedColumn<int> stage = GeneratedColumn<int>(
    'stage',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<StageState, int> state =
      GeneratedColumn<int>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: false,
        defaultValue: const Constant(0),
      ).withConverter<StageState>($StagesTable.$converterstate);
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<int> version = GeneratedColumn<int>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _attemptsMeta = const VerificationMeta(
    'attempts',
  );
  @override
  late final GeneratedColumn<int> attempts = GeneratedColumn<int>(
    'attempts',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _errorMeta = const VerificationMeta('error');
  @override
  late final GeneratedColumn<String> error = GeneratedColumn<String>(
    'error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    assetId,
    stage,
    state,
    version,
    attempts,
    error,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'stages';
  @override
  VerificationContext validateIntegrity(
    Insertable<Stage> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    } else if (isInserting) {
      context.missing(_assetIdMeta);
    }
    if (data.containsKey('stage')) {
      context.handle(
        _stageMeta,
        stage.isAcceptableOrUnknown(data['stage']!, _stageMeta),
      );
    } else if (isInserting) {
      context.missing(_stageMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    }
    if (data.containsKey('attempts')) {
      context.handle(
        _attemptsMeta,
        attempts.isAcceptableOrUnknown(data['attempts']!, _attemptsMeta),
      );
    }
    if (data.containsKey('error')) {
      context.handle(
        _errorMeta,
        error.isAcceptableOrUnknown(data['error']!, _errorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId, stage};
  @override
  Stage map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Stage(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      )!,
      stage: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}stage'],
      )!,
      state: $StagesTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}state'],
        )!,
      ),
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}version'],
      )!,
      attempts: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}attempts'],
      )!,
      error: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}error'],
      ),
    );
  }

  @override
  $StagesTable createAlias(String alias) {
    return $StagesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<StageState, int, int> $converterstate =
      const EnumIndexConverter<StageState>(StageState.values);
  @override
  bool get withoutRowId => true;
}

class Stage extends DataClass implements Insertable<Stage> {
  final int assetId;
  final int stage;
  final StageState state;
  final int version;

  /// 시작할 때 먼저 올린다. 처리 도중 앱이 죽게 만드는 사진을 알아내기 위해서다.
  final int attempts;
  final String? error;
  const Stage({
    required this.assetId,
    required this.stage,
    required this.state,
    required this.version,
    required this.attempts,
    this.error,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<int>(assetId);
    map['stage'] = Variable<int>(stage);
    {
      map['state'] = Variable<int>($StagesTable.$converterstate.toSql(state));
    }
    map['version'] = Variable<int>(version);
    map['attempts'] = Variable<int>(attempts);
    if (!nullToAbsent || error != null) {
      map['error'] = Variable<String>(error);
    }
    return map;
  }

  StagesCompanion toCompanion(bool nullToAbsent) {
    return StagesCompanion(
      assetId: Value(assetId),
      stage: Value(stage),
      state: Value(state),
      version: Value(version),
      attempts: Value(attempts),
      error: error == null && nullToAbsent
          ? const Value.absent()
          : Value(error),
    );
  }

  factory Stage.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Stage(
      assetId: serializer.fromJson<int>(json['assetId']),
      stage: serializer.fromJson<int>(json['stage']),
      state: $StagesTable.$converterstate.fromJson(
        serializer.fromJson<int>(json['state']),
      ),
      version: serializer.fromJson<int>(json['version']),
      attempts: serializer.fromJson<int>(json['attempts']),
      error: serializer.fromJson<String?>(json['error']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<int>(assetId),
      'stage': serializer.toJson<int>(stage),
      'state': serializer.toJson<int>(
        $StagesTable.$converterstate.toJson(state),
      ),
      'version': serializer.toJson<int>(version),
      'attempts': serializer.toJson<int>(attempts),
      'error': serializer.toJson<String?>(error),
    };
  }

  Stage copyWith({
    int? assetId,
    int? stage,
    StageState? state,
    int? version,
    int? attempts,
    Value<String?> error = const Value.absent(),
  }) => Stage(
    assetId: assetId ?? this.assetId,
    stage: stage ?? this.stage,
    state: state ?? this.state,
    version: version ?? this.version,
    attempts: attempts ?? this.attempts,
    error: error.present ? error.value : this.error,
  );
  Stage copyWithCompanion(StagesCompanion data) {
    return Stage(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      stage: data.stage.present ? data.stage.value : this.stage,
      state: data.state.present ? data.state.value : this.state,
      version: data.version.present ? data.version.value : this.version,
      attempts: data.attempts.present ? data.attempts.value : this.attempts,
      error: data.error.present ? data.error.value : this.error,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Stage(')
          ..write('assetId: $assetId, ')
          ..write('stage: $stage, ')
          ..write('state: $state, ')
          ..write('version: $version, ')
          ..write('attempts: $attempts, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(assetId, stage, state, version, attempts, error);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Stage &&
          other.assetId == this.assetId &&
          other.stage == this.stage &&
          other.state == this.state &&
          other.version == this.version &&
          other.attempts == this.attempts &&
          other.error == this.error);
}

class StagesCompanion extends UpdateCompanion<Stage> {
  final Value<int> assetId;
  final Value<int> stage;
  final Value<StageState> state;
  final Value<int> version;
  final Value<int> attempts;
  final Value<String?> error;
  const StagesCompanion({
    this.assetId = const Value.absent(),
    this.stage = const Value.absent(),
    this.state = const Value.absent(),
    this.version = const Value.absent(),
    this.attempts = const Value.absent(),
    this.error = const Value.absent(),
  });
  StagesCompanion.insert({
    required int assetId,
    required int stage,
    this.state = const Value.absent(),
    this.version = const Value.absent(),
    this.attempts = const Value.absent(),
    this.error = const Value.absent(),
  }) : assetId = Value(assetId),
       stage = Value(stage);
  static Insertable<Stage> custom({
    Expression<int>? assetId,
    Expression<int>? stage,
    Expression<int>? state,
    Expression<int>? version,
    Expression<int>? attempts,
    Expression<String>? error,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (stage != null) 'stage': stage,
      if (state != null) 'state': state,
      if (version != null) 'version': version,
      if (attempts != null) 'attempts': attempts,
      if (error != null) 'error': error,
    });
  }

  StagesCompanion copyWith({
    Value<int>? assetId,
    Value<int>? stage,
    Value<StageState>? state,
    Value<int>? version,
    Value<int>? attempts,
    Value<String?>? error,
  }) {
    return StagesCompanion(
      assetId: assetId ?? this.assetId,
      stage: stage ?? this.stage,
      state: state ?? this.state,
      version: version ?? this.version,
      attempts: attempts ?? this.attempts,
      error: error ?? this.error,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (stage.present) {
      map['stage'] = Variable<int>(stage.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(
        $StagesTable.$converterstate.toSql(state.value),
      );
    }
    if (version.present) {
      map['version'] = Variable<int>(version.value);
    }
    if (attempts.present) {
      map['attempts'] = Variable<int>(attempts.value);
    }
    if (error.present) {
      map['error'] = Variable<String>(error.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StagesCompanion(')
          ..write('assetId: $assetId, ')
          ..write('stage: $stage, ')
          ..write('state: $state, ')
          ..write('version: $version, ')
          ..write('attempts: $attempts, ')
          ..write('error: $error')
          ..write(')'))
        .toString();
  }
}

class $PrintsTable extends Prints with TableInfo<$PrintsTable, Print> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PrintsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _hashMeta = const VerificationMeta('hash');
  @override
  late final GeneratedColumn<Uint8List> hash = GeneratedColumn<Uint8List>(
    'hash',
    aliasedName,
    false,
    type: DriftSqlType.blob,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _qualityMeta = const VerificationMeta(
    'quality',
  );
  @override
  late final GeneratedColumn<double> quality = GeneratedColumn<double>(
    'quality',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sharpnessMeta = const VerificationMeta(
    'sharpness',
  );
  @override
  late final GeneratedColumn<double> sharpness = GeneratedColumn<double>(
    'sharpness',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _digestMeta = const VerificationMeta('digest');
  @override
  late final GeneratedColumn<String> digest = GeneratedColumn<String>(
    'digest',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    assetId,
    hash,
    quality,
    sharpness,
    digest,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'prints';
  @override
  VerificationContext validateIntegrity(
    Insertable<Print> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('hash')) {
      context.handle(
        _hashMeta,
        hash.isAcceptableOrUnknown(data['hash']!, _hashMeta),
      );
    } else if (isInserting) {
      context.missing(_hashMeta);
    }
    if (data.containsKey('quality')) {
      context.handle(
        _qualityMeta,
        quality.isAcceptableOrUnknown(data['quality']!, _qualityMeta),
      );
    } else if (isInserting) {
      context.missing(_qualityMeta);
    }
    if (data.containsKey('sharpness')) {
      context.handle(
        _sharpnessMeta,
        sharpness.isAcceptableOrUnknown(data['sharpness']!, _sharpnessMeta),
      );
    } else if (isInserting) {
      context.missing(_sharpnessMeta);
    }
    if (data.containsKey('digest')) {
      context.handle(
        _digestMeta,
        digest.isAcceptableOrUnknown(data['digest']!, _digestMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  Print map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Print(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      )!,
      hash: attachedDatabase.typeMapping.read(
        DriftSqlType.blob,
        data['${effectivePrefix}hash'],
      )!,
      quality: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quality'],
      )!,
      sharpness: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sharpness'],
      )!,
      digest: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}digest'],
      ),
    );
  }

  @override
  $PrintsTable createAlias(String alias) {
    return $PrintsTable(attachedDatabase, alias);
  }
}

class Print extends DataClass implements Insertable<Print> {
  final int assetId;
  final Uint8List hash;
  final double quality;
  final double sharpness;

  /// 파일 전체의 SHA-256. 크기가 같은 다른 사진이 있을 때만 구한다. 빈 값은 읽지 못한 것이다.
  final String? digest;
  const Print({
    required this.assetId,
    required this.hash,
    required this.quality,
    required this.sharpness,
    this.digest,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<int>(assetId);
    map['hash'] = Variable<Uint8List>(hash);
    map['quality'] = Variable<double>(quality);
    map['sharpness'] = Variable<double>(sharpness);
    if (!nullToAbsent || digest != null) {
      map['digest'] = Variable<String>(digest);
    }
    return map;
  }

  PrintsCompanion toCompanion(bool nullToAbsent) {
    return PrintsCompanion(
      assetId: Value(assetId),
      hash: Value(hash),
      quality: Value(quality),
      sharpness: Value(sharpness),
      digest: digest == null && nullToAbsent
          ? const Value.absent()
          : Value(digest),
    );
  }

  factory Print.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Print(
      assetId: serializer.fromJson<int>(json['assetId']),
      hash: serializer.fromJson<Uint8List>(json['hash']),
      quality: serializer.fromJson<double>(json['quality']),
      sharpness: serializer.fromJson<double>(json['sharpness']),
      digest: serializer.fromJson<String?>(json['digest']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<int>(assetId),
      'hash': serializer.toJson<Uint8List>(hash),
      'quality': serializer.toJson<double>(quality),
      'sharpness': serializer.toJson<double>(sharpness),
      'digest': serializer.toJson<String?>(digest),
    };
  }

  Print copyWith({
    int? assetId,
    Uint8List? hash,
    double? quality,
    double? sharpness,
    Value<String?> digest = const Value.absent(),
  }) => Print(
    assetId: assetId ?? this.assetId,
    hash: hash ?? this.hash,
    quality: quality ?? this.quality,
    sharpness: sharpness ?? this.sharpness,
    digest: digest.present ? digest.value : this.digest,
  );
  Print copyWithCompanion(PrintsCompanion data) {
    return Print(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      hash: data.hash.present ? data.hash.value : this.hash,
      quality: data.quality.present ? data.quality.value : this.quality,
      sharpness: data.sharpness.present ? data.sharpness.value : this.sharpness,
      digest: data.digest.present ? data.digest.value : this.digest,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Print(')
          ..write('assetId: $assetId, ')
          ..write('hash: $hash, ')
          ..write('quality: $quality, ')
          ..write('sharpness: $sharpness, ')
          ..write('digest: $digest')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    assetId,
    $driftBlobEquality.hash(hash),
    quality,
    sharpness,
    digest,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Print &&
          other.assetId == this.assetId &&
          $driftBlobEquality.equals(other.hash, this.hash) &&
          other.quality == this.quality &&
          other.sharpness == this.sharpness &&
          other.digest == this.digest);
}

class PrintsCompanion extends UpdateCompanion<Print> {
  final Value<int> assetId;
  final Value<Uint8List> hash;
  final Value<double> quality;
  final Value<double> sharpness;
  final Value<String?> digest;
  const PrintsCompanion({
    this.assetId = const Value.absent(),
    this.hash = const Value.absent(),
    this.quality = const Value.absent(),
    this.sharpness = const Value.absent(),
    this.digest = const Value.absent(),
  });
  PrintsCompanion.insert({
    this.assetId = const Value.absent(),
    required Uint8List hash,
    required double quality,
    required double sharpness,
    this.digest = const Value.absent(),
  }) : hash = Value(hash),
       quality = Value(quality),
       sharpness = Value(sharpness);
  static Insertable<Print> custom({
    Expression<int>? assetId,
    Expression<Uint8List>? hash,
    Expression<double>? quality,
    Expression<double>? sharpness,
    Expression<String>? digest,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (hash != null) 'hash': hash,
      if (quality != null) 'quality': quality,
      if (sharpness != null) 'sharpness': sharpness,
      if (digest != null) 'digest': digest,
    });
  }

  PrintsCompanion copyWith({
    Value<int>? assetId,
    Value<Uint8List>? hash,
    Value<double>? quality,
    Value<double>? sharpness,
    Value<String?>? digest,
  }) {
    return PrintsCompanion(
      assetId: assetId ?? this.assetId,
      hash: hash ?? this.hash,
      quality: quality ?? this.quality,
      sharpness: sharpness ?? this.sharpness,
      digest: digest ?? this.digest,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (hash.present) {
      map['hash'] = Variable<Uint8List>(hash.value);
    }
    if (quality.present) {
      map['quality'] = Variable<double>(quality.value);
    }
    if (sharpness.present) {
      map['sharpness'] = Variable<double>(sharpness.value);
    }
    if (digest.present) {
      map['digest'] = Variable<String>(digest.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PrintsCompanion(')
          ..write('assetId: $assetId, ')
          ..write('hash: $hash, ')
          ..write('quality: $quality, ')
          ..write('sharpness: $sharpness, ')
          ..write('digest: $digest')
          ..write(')'))
        .toString();
  }
}

class $SimilarsTable extends Similars with TableInfo<$SimilarsTable, Similar> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SimilarsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _groupIdMeta = const VerificationMeta(
    'groupId',
  );
  @override
  late final GeneratedColumn<int> groupId = GeneratedColumn<int>(
    'group_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  late final GeneratedColumnWithTypeConverter<SimilarKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<SimilarKind>($SimilarsTable.$converterkind);
  static const VerificationMeta _bestMeta = const VerificationMeta('best');
  @override
  late final GeneratedColumn<bool> best = GeneratedColumn<bool>(
    'best',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("best" IN (0, 1))',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [assetId, groupId, kind, best];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'similars';
  @override
  VerificationContext validateIntegrity(
    Insertable<Similar> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('group_id')) {
      context.handle(
        _groupIdMeta,
        groupId.isAcceptableOrUnknown(data['group_id']!, _groupIdMeta),
      );
    } else if (isInserting) {
      context.missing(_groupIdMeta);
    }
    if (data.containsKey('best')) {
      context.handle(
        _bestMeta,
        best.isAcceptableOrUnknown(data['best']!, _bestMeta),
      );
    } else if (isInserting) {
      context.missing(_bestMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  Similar map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Similar(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      )!,
      groupId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}group_id'],
      )!,
      kind: $SimilarsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      best: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}best'],
      )!,
    );
  }

  @override
  $SimilarsTable createAlias(String alias) {
    return $SimilarsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<SimilarKind, int, int> $converterkind =
      const EnumIndexConverter<SimilarKind>(SimilarKind.values);
}

class Similar extends DataClass implements Insertable<Similar> {
  final int assetId;
  final int groupId;
  final SimilarKind kind;
  final bool best;
  const Similar({
    required this.assetId,
    required this.groupId,
    required this.kind,
    required this.best,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<int>(assetId);
    map['group_id'] = Variable<int>(groupId);
    {
      map['kind'] = Variable<int>($SimilarsTable.$converterkind.toSql(kind));
    }
    map['best'] = Variable<bool>(best);
    return map;
  }

  SimilarsCompanion toCompanion(bool nullToAbsent) {
    return SimilarsCompanion(
      assetId: Value(assetId),
      groupId: Value(groupId),
      kind: Value(kind),
      best: Value(best),
    );
  }

  factory Similar.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Similar(
      assetId: serializer.fromJson<int>(json['assetId']),
      groupId: serializer.fromJson<int>(json['groupId']),
      kind: $SimilarsTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      best: serializer.fromJson<bool>(json['best']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<int>(assetId),
      'groupId': serializer.toJson<int>(groupId),
      'kind': serializer.toJson<int>(
        $SimilarsTable.$converterkind.toJson(kind),
      ),
      'best': serializer.toJson<bool>(best),
    };
  }

  Similar copyWith({
    int? assetId,
    int? groupId,
    SimilarKind? kind,
    bool? best,
  }) => Similar(
    assetId: assetId ?? this.assetId,
    groupId: groupId ?? this.groupId,
    kind: kind ?? this.kind,
    best: best ?? this.best,
  );
  Similar copyWithCompanion(SimilarsCompanion data) {
    return Similar(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      groupId: data.groupId.present ? data.groupId.value : this.groupId,
      kind: data.kind.present ? data.kind.value : this.kind,
      best: data.best.present ? data.best.value : this.best,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Similar(')
          ..write('assetId: $assetId, ')
          ..write('groupId: $groupId, ')
          ..write('kind: $kind, ')
          ..write('best: $best')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(assetId, groupId, kind, best);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Similar &&
          other.assetId == this.assetId &&
          other.groupId == this.groupId &&
          other.kind == this.kind &&
          other.best == this.best);
}

class SimilarsCompanion extends UpdateCompanion<Similar> {
  final Value<int> assetId;
  final Value<int> groupId;
  final Value<SimilarKind> kind;
  final Value<bool> best;
  const SimilarsCompanion({
    this.assetId = const Value.absent(),
    this.groupId = const Value.absent(),
    this.kind = const Value.absent(),
    this.best = const Value.absent(),
  });
  SimilarsCompanion.insert({
    this.assetId = const Value.absent(),
    required int groupId,
    required SimilarKind kind,
    required bool best,
  }) : groupId = Value(groupId),
       kind = Value(kind),
       best = Value(best);
  static Insertable<Similar> custom({
    Expression<int>? assetId,
    Expression<int>? groupId,
    Expression<int>? kind,
    Expression<bool>? best,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (groupId != null) 'group_id': groupId,
      if (kind != null) 'kind': kind,
      if (best != null) 'best': best,
    });
  }

  SimilarsCompanion copyWith({
    Value<int>? assetId,
    Value<int>? groupId,
    Value<SimilarKind>? kind,
    Value<bool>? best,
  }) {
    return SimilarsCompanion(
      assetId: assetId ?? this.assetId,
      groupId: groupId ?? this.groupId,
      kind: kind ?? this.kind,
      best: best ?? this.best,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (groupId.present) {
      map['group_id'] = Variable<int>(groupId.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>(
        $SimilarsTable.$converterkind.toSql(kind.value),
      );
    }
    if (best.present) {
      map['best'] = Variable<bool>(best.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SimilarsCompanion(')
          ..write('assetId: $assetId, ')
          ..write('groupId: $groupId, ')
          ..write('kind: $kind, ')
          ..write('best: $best')
          ..write(')'))
        .toString();
  }
}

class $KeptApartTable extends KeptApart
    with TableInfo<$KeptApartTable, KeptApartData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KeptApartTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id) ON DELETE CASCADE',
    ),
  );
  @override
  List<GeneratedColumn> get $columns => [assetId];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'kept_apart';
  @override
  VerificationContext validateIntegrity(
    Insertable<KeptApartData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  KeptApartData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KeptApartData(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      )!,
    );
  }

  @override
  $KeptApartTable createAlias(String alias) {
    return $KeptApartTable(attachedDatabase, alias);
  }
}

class KeptApartData extends DataClass implements Insertable<KeptApartData> {
  final int assetId;
  const KeptApartData({required this.assetId});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<int>(assetId);
    return map;
  }

  KeptApartCompanion toCompanion(bool nullToAbsent) {
    return KeptApartCompanion(assetId: Value(assetId));
  }

  factory KeptApartData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KeptApartData(assetId: serializer.fromJson<int>(json['assetId']));
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{'assetId': serializer.toJson<int>(assetId)};
  }

  KeptApartData copyWith({int? assetId}) =>
      KeptApartData(assetId: assetId ?? this.assetId);
  KeptApartData copyWithCompanion(KeptApartCompanion data) {
    return KeptApartData(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KeptApartData(')
          ..write('assetId: $assetId')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => assetId.hashCode;
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KeptApartData && other.assetId == this.assetId);
}

class KeptApartCompanion extends UpdateCompanion<KeptApartData> {
  final Value<int> assetId;
  const KeptApartCompanion({this.assetId = const Value.absent()});
  KeptApartCompanion.insert({this.assetId = const Value.absent()});
  static Insertable<KeptApartData> custom({Expression<int>? assetId}) {
    return RawValuesInsertable({if (assetId != null) 'asset_id': assetId});
  }

  KeptApartCompanion copyWith({Value<int>? assetId}) {
    return KeptApartCompanion(assetId: assetId ?? this.assetId);
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KeptApartCompanion(')
          ..write('assetId: $assetId')
          ..write(')'))
        .toString();
  }
}

class $TripsTable extends Trips with TableInfo<$TripsTable, Trip> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripsTable(this.attachedDatabase, [this._alias]);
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
  @override
  late final GeneratedColumnWithTypeConverter<TripKind, int> kind =
      GeneratedColumn<int>(
        'kind',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<TripKind>($TripsTable.$converterkind);
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _kmMeta = const VerificationMeta('km');
  @override
  late final GeneratedColumn<int> km = GeneratedColumn<int>(
    'km',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixedMeta = const VerificationMeta('fixed');
  @override
  late final GeneratedColumn<bool> fixed = GeneratedColumn<bool>(
    'fixed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("fixed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _hiddenMeta = const VerificationMeta('hidden');
  @override
  late final GeneratedColumn<bool> hidden = GeneratedColumn<bool>(
    'hidden',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("hidden" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  @override
  List<GeneratedColumn> get $columns => [id, kind, title, km, fixed, hidden];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trips';
  @override
  VerificationContext validateIntegrity(
    Insertable<Trip> instance, {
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
    }
    if (data.containsKey('km')) {
      context.handle(_kmMeta, km.isAcceptableOrUnknown(data['km']!, _kmMeta));
    }
    if (data.containsKey('fixed')) {
      context.handle(
        _fixedMeta,
        fixed.isAcceptableOrUnknown(data['fixed']!, _fixedMeta),
      );
    }
    if (data.containsKey('hidden')) {
      context.handle(
        _hiddenMeta,
        hidden.isAcceptableOrUnknown(data['hidden']!, _hiddenMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Trip map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Trip(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      kind: $TripsTable.$converterkind.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}kind'],
        )!,
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      ),
      km: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}km'],
      ),
      fixed: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}fixed'],
      )!,
      hidden: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}hidden'],
      )!,
    );
  }

  @override
  $TripsTable createAlias(String alias) {
    return $TripsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TripKind, int, int> $converterkind =
      const EnumIndexConverter<TripKind>(TripKind.values);
}

class Trip extends DataClass implements Insertable<Trip> {
  final int id;
  final TripKind kind;

  /// 사용자가 붙인 이름. null이면 볼 때 장소로 짓는다.
  final String? title;

  /// 자주 찍는 동네와의 거리
  final int? km;
  final bool fixed;

  /// 사용자가 "여행이 아니에요"라고 한 묶음. 다시 만들지 않으려고 남겨 둔다.
  final bool hidden;
  const Trip({
    required this.id,
    required this.kind,
    this.title,
    this.km,
    required this.fixed,
    required this.hidden,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    {
      map['kind'] = Variable<int>($TripsTable.$converterkind.toSql(kind));
    }
    if (!nullToAbsent || title != null) {
      map['title'] = Variable<String>(title);
    }
    if (!nullToAbsent || km != null) {
      map['km'] = Variable<int>(km);
    }
    map['fixed'] = Variable<bool>(fixed);
    map['hidden'] = Variable<bool>(hidden);
    return map;
  }

  TripsCompanion toCompanion(bool nullToAbsent) {
    return TripsCompanion(
      id: Value(id),
      kind: Value(kind),
      title: title == null && nullToAbsent
          ? const Value.absent()
          : Value(title),
      km: km == null && nullToAbsent ? const Value.absent() : Value(km),
      fixed: Value(fixed),
      hidden: Value(hidden),
    );
  }

  factory Trip.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Trip(
      id: serializer.fromJson<int>(json['id']),
      kind: $TripsTable.$converterkind.fromJson(
        serializer.fromJson<int>(json['kind']),
      ),
      title: serializer.fromJson<String?>(json['title']),
      km: serializer.fromJson<int?>(json['km']),
      fixed: serializer.fromJson<bool>(json['fixed']),
      hidden: serializer.fromJson<bool>(json['hidden']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'kind': serializer.toJson<int>($TripsTable.$converterkind.toJson(kind)),
      'title': serializer.toJson<String?>(title),
      'km': serializer.toJson<int?>(km),
      'fixed': serializer.toJson<bool>(fixed),
      'hidden': serializer.toJson<bool>(hidden),
    };
  }

  Trip copyWith({
    int? id,
    TripKind? kind,
    Value<String?> title = const Value.absent(),
    Value<int?> km = const Value.absent(),
    bool? fixed,
    bool? hidden,
  }) => Trip(
    id: id ?? this.id,
    kind: kind ?? this.kind,
    title: title.present ? title.value : this.title,
    km: km.present ? km.value : this.km,
    fixed: fixed ?? this.fixed,
    hidden: hidden ?? this.hidden,
  );
  Trip copyWithCompanion(TripsCompanion data) {
    return Trip(
      id: data.id.present ? data.id.value : this.id,
      kind: data.kind.present ? data.kind.value : this.kind,
      title: data.title.present ? data.title.value : this.title,
      km: data.km.present ? data.km.value : this.km,
      fixed: data.fixed.present ? data.fixed.value : this.fixed,
      hidden: data.hidden.present ? data.hidden.value : this.hidden,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Trip(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('km: $km, ')
          ..write('fixed: $fixed, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, kind, title, km, fixed, hidden);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Trip &&
          other.id == this.id &&
          other.kind == this.kind &&
          other.title == this.title &&
          other.km == this.km &&
          other.fixed == this.fixed &&
          other.hidden == this.hidden);
}

class TripsCompanion extends UpdateCompanion<Trip> {
  final Value<int> id;
  final Value<TripKind> kind;
  final Value<String?> title;
  final Value<int?> km;
  final Value<bool> fixed;
  final Value<bool> hidden;
  const TripsCompanion({
    this.id = const Value.absent(),
    this.kind = const Value.absent(),
    this.title = const Value.absent(),
    this.km = const Value.absent(),
    this.fixed = const Value.absent(),
    this.hidden = const Value.absent(),
  });
  TripsCompanion.insert({
    this.id = const Value.absent(),
    required TripKind kind,
    this.title = const Value.absent(),
    this.km = const Value.absent(),
    this.fixed = const Value.absent(),
    this.hidden = const Value.absent(),
  }) : kind = Value(kind);
  static Insertable<Trip> custom({
    Expression<int>? id,
    Expression<int>? kind,
    Expression<String>? title,
    Expression<int>? km,
    Expression<bool>? fixed,
    Expression<bool>? hidden,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (kind != null) 'kind': kind,
      if (title != null) 'title': title,
      if (km != null) 'km': km,
      if (fixed != null) 'fixed': fixed,
      if (hidden != null) 'hidden': hidden,
    });
  }

  TripsCompanion copyWith({
    Value<int>? id,
    Value<TripKind>? kind,
    Value<String?>? title,
    Value<int?>? km,
    Value<bool>? fixed,
    Value<bool>? hidden,
  }) {
    return TripsCompanion(
      id: id ?? this.id,
      kind: kind ?? this.kind,
      title: title ?? this.title,
      km: km ?? this.km,
      fixed: fixed ?? this.fixed,
      hidden: hidden ?? this.hidden,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (kind.present) {
      map['kind'] = Variable<int>($TripsTable.$converterkind.toSql(kind.value));
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (km.present) {
      map['km'] = Variable<int>(km.value);
    }
    if (fixed.present) {
      map['fixed'] = Variable<bool>(fixed.value);
    }
    if (hidden.present) {
      map['hidden'] = Variable<bool>(hidden.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripsCompanion(')
          ..write('id: $id, ')
          ..write('kind: $kind, ')
          ..write('title: $title, ')
          ..write('km: $km, ')
          ..write('fixed: $fixed, ')
          ..write('hidden: $hidden')
          ..write(')'))
        .toString();
  }
}

class $TripPhotosTable extends TripPhotos
    with TableInfo<$TripPhotosTable, TripPhoto> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $TripPhotosTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _assetIdMeta = const VerificationMeta(
    'assetId',
  );
  @override
  late final GeneratedColumn<int> assetId = GeneratedColumn<int>(
    'asset_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES assets (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _tripIdMeta = const VerificationMeta('tripId');
  @override
  late final GeneratedColumn<int> tripId = GeneratedColumn<int>(
    'trip_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES trips (id) ON DELETE CASCADE',
    ),
  );
  @override
  late final GeneratedColumnWithTypeConverter<TripPhotoState, int> state =
      GeneratedColumn<int>(
        'state',
        aliasedName,
        false,
        type: DriftSqlType.int,
        requiredDuringInsert: true,
      ).withConverter<TripPhotoState>($TripPhotosTable.$converterstate);
  @override
  List<GeneratedColumn> get $columns => [assetId, tripId, state];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'trip_photos';
  @override
  VerificationContext validateIntegrity(
    Insertable<TripPhoto> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('asset_id')) {
      context.handle(
        _assetIdMeta,
        assetId.isAcceptableOrUnknown(data['asset_id']!, _assetIdMeta),
      );
    }
    if (data.containsKey('trip_id')) {
      context.handle(
        _tripIdMeta,
        tripId.isAcceptableOrUnknown(data['trip_id']!, _tripIdMeta),
      );
    } else if (isInserting) {
      context.missing(_tripIdMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {assetId};
  @override
  TripPhoto map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return TripPhoto(
      assetId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}asset_id'],
      )!,
      tripId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}trip_id'],
      )!,
      state: $TripPhotosTable.$converterstate.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.int,
          data['${effectivePrefix}state'],
        )!,
      ),
    );
  }

  @override
  $TripPhotosTable createAlias(String alias) {
    return $TripPhotosTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<TripPhotoState, int, int> $converterstate =
      const EnumIndexConverter<TripPhotoState>(TripPhotoState.values);
}

class TripPhoto extends DataClass implements Insertable<TripPhoto> {
  final int assetId;
  final int tripId;
  final TripPhotoState state;
  const TripPhoto({
    required this.assetId,
    required this.tripId,
    required this.state,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['asset_id'] = Variable<int>(assetId);
    map['trip_id'] = Variable<int>(tripId);
    {
      map['state'] = Variable<int>(
        $TripPhotosTable.$converterstate.toSql(state),
      );
    }
    return map;
  }

  TripPhotosCompanion toCompanion(bool nullToAbsent) {
    return TripPhotosCompanion(
      assetId: Value(assetId),
      tripId: Value(tripId),
      state: Value(state),
    );
  }

  factory TripPhoto.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return TripPhoto(
      assetId: serializer.fromJson<int>(json['assetId']),
      tripId: serializer.fromJson<int>(json['tripId']),
      state: $TripPhotosTable.$converterstate.fromJson(
        serializer.fromJson<int>(json['state']),
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'assetId': serializer.toJson<int>(assetId),
      'tripId': serializer.toJson<int>(tripId),
      'state': serializer.toJson<int>(
        $TripPhotosTable.$converterstate.toJson(state),
      ),
    };
  }

  TripPhoto copyWith({int? assetId, int? tripId, TripPhotoState? state}) =>
      TripPhoto(
        assetId: assetId ?? this.assetId,
        tripId: tripId ?? this.tripId,
        state: state ?? this.state,
      );
  TripPhoto copyWithCompanion(TripPhotosCompanion data) {
    return TripPhoto(
      assetId: data.assetId.present ? data.assetId.value : this.assetId,
      tripId: data.tripId.present ? data.tripId.value : this.tripId,
      state: data.state.present ? data.state.value : this.state,
    );
  }

  @override
  String toString() {
    return (StringBuffer('TripPhoto(')
          ..write('assetId: $assetId, ')
          ..write('tripId: $tripId, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(assetId, tripId, state);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is TripPhoto &&
          other.assetId == this.assetId &&
          other.tripId == this.tripId &&
          other.state == this.state);
}

class TripPhotosCompanion extends UpdateCompanion<TripPhoto> {
  final Value<int> assetId;
  final Value<int> tripId;
  final Value<TripPhotoState> state;
  const TripPhotosCompanion({
    this.assetId = const Value.absent(),
    this.tripId = const Value.absent(),
    this.state = const Value.absent(),
  });
  TripPhotosCompanion.insert({
    this.assetId = const Value.absent(),
    required int tripId,
    required TripPhotoState state,
  }) : tripId = Value(tripId),
       state = Value(state);
  static Insertable<TripPhoto> custom({
    Expression<int>? assetId,
    Expression<int>? tripId,
    Expression<int>? state,
  }) {
    return RawValuesInsertable({
      if (assetId != null) 'asset_id': assetId,
      if (tripId != null) 'trip_id': tripId,
      if (state != null) 'state': state,
    });
  }

  TripPhotosCompanion copyWith({
    Value<int>? assetId,
    Value<int>? tripId,
    Value<TripPhotoState>? state,
  }) {
    return TripPhotosCompanion(
      assetId: assetId ?? this.assetId,
      tripId: tripId ?? this.tripId,
      state: state ?? this.state,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (assetId.present) {
      map['asset_id'] = Variable<int>(assetId.value);
    }
    if (tripId.present) {
      map['trip_id'] = Variable<int>(tripId.value);
    }
    if (state.present) {
      map['state'] = Variable<int>(
        $TripPhotosTable.$converterstate.toSql(state.value),
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('TripPhotosCompanion(')
          ..write('assetId: $assetId, ')
          ..write('tripId: $tripId, ')
          ..write('state: $state')
          ..write(')'))
        .toString();
  }
}

class $SyncPointsTable extends SyncPoints
    with TableInfo<$SyncPointsTable, SyncPoint> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SyncPointsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _volumeMeta = const VerificationMeta('volume');
  @override
  late final GeneratedColumn<String> volume = GeneratedColumn<String>(
    'volume',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _versionMeta = const VerificationMeta(
    'version',
  );
  @override
  late final GeneratedColumn<String> version = GeneratedColumn<String>(
    'version',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _generationMeta = const VerificationMeta(
    'generation',
  );
  @override
  late final GeneratedColumn<int> generation = GeneratedColumn<int>(
    'generation',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _scopeMeta = const VerificationMeta('scope');
  @override
  late final GeneratedColumn<String> scope = GeneratedColumn<String>(
    'scope',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [volume, version, generation, scope];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sync_points';
  @override
  VerificationContext validateIntegrity(
    Insertable<SyncPoint> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('volume')) {
      context.handle(
        _volumeMeta,
        volume.isAcceptableOrUnknown(data['volume']!, _volumeMeta),
      );
    } else if (isInserting) {
      context.missing(_volumeMeta);
    }
    if (data.containsKey('version')) {
      context.handle(
        _versionMeta,
        version.isAcceptableOrUnknown(data['version']!, _versionMeta),
      );
    } else if (isInserting) {
      context.missing(_versionMeta);
    }
    if (data.containsKey('generation')) {
      context.handle(
        _generationMeta,
        generation.isAcceptableOrUnknown(data['generation']!, _generationMeta),
      );
    } else if (isInserting) {
      context.missing(_generationMeta);
    }
    if (data.containsKey('scope')) {
      context.handle(
        _scopeMeta,
        scope.isAcceptableOrUnknown(data['scope']!, _scopeMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {volume};
  @override
  SyncPoint map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SyncPoint(
      volume: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}volume'],
      )!,
      version: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}version'],
      )!,
      generation: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}generation'],
      )!,
      scope: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}scope'],
      ),
    );
  }

  @override
  $SyncPointsTable createAlias(String alias) {
    return $SyncPointsTable(attachedDatabase, alias);
  }
}

class SyncPoint extends DataClass implements Insertable<SyncPoint> {
  final String volume;
  final String version;
  final int generation;
  final String? scope;
  const SyncPoint({
    required this.volume,
    required this.version,
    required this.generation,
    this.scope,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['volume'] = Variable<String>(volume);
    map['version'] = Variable<String>(version);
    map['generation'] = Variable<int>(generation);
    if (!nullToAbsent || scope != null) {
      map['scope'] = Variable<String>(scope);
    }
    return map;
  }

  SyncPointsCompanion toCompanion(bool nullToAbsent) {
    return SyncPointsCompanion(
      volume: Value(volume),
      version: Value(version),
      generation: Value(generation),
      scope: scope == null && nullToAbsent
          ? const Value.absent()
          : Value(scope),
    );
  }

  factory SyncPoint.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SyncPoint(
      volume: serializer.fromJson<String>(json['volume']),
      version: serializer.fromJson<String>(json['version']),
      generation: serializer.fromJson<int>(json['generation']),
      scope: serializer.fromJson<String?>(json['scope']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'volume': serializer.toJson<String>(volume),
      'version': serializer.toJson<String>(version),
      'generation': serializer.toJson<int>(generation),
      'scope': serializer.toJson<String?>(scope),
    };
  }

  SyncPoint copyWith({
    String? volume,
    String? version,
    int? generation,
    Value<String?> scope = const Value.absent(),
  }) => SyncPoint(
    volume: volume ?? this.volume,
    version: version ?? this.version,
    generation: generation ?? this.generation,
    scope: scope.present ? scope.value : this.scope,
  );
  SyncPoint copyWithCompanion(SyncPointsCompanion data) {
    return SyncPoint(
      volume: data.volume.present ? data.volume.value : this.volume,
      version: data.version.present ? data.version.value : this.version,
      generation: data.generation.present
          ? data.generation.value
          : this.generation,
      scope: data.scope.present ? data.scope.value : this.scope,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SyncPoint(')
          ..write('volume: $volume, ')
          ..write('version: $version, ')
          ..write('generation: $generation, ')
          ..write('scope: $scope')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(volume, version, generation, scope);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SyncPoint &&
          other.volume == this.volume &&
          other.version == this.version &&
          other.generation == this.generation &&
          other.scope == this.scope);
}

class SyncPointsCompanion extends UpdateCompanion<SyncPoint> {
  final Value<String> volume;
  final Value<String> version;
  final Value<int> generation;
  final Value<String?> scope;
  final Value<int> rowid;
  const SyncPointsCompanion({
    this.volume = const Value.absent(),
    this.version = const Value.absent(),
    this.generation = const Value.absent(),
    this.scope = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SyncPointsCompanion.insert({
    required String volume,
    required String version,
    required int generation,
    this.scope = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : volume = Value(volume),
       version = Value(version),
       generation = Value(generation);
  static Insertable<SyncPoint> custom({
    Expression<String>? volume,
    Expression<String>? version,
    Expression<int>? generation,
    Expression<String>? scope,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (volume != null) 'volume': volume,
      if (version != null) 'version': version,
      if (generation != null) 'generation': generation,
      if (scope != null) 'scope': scope,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SyncPointsCompanion copyWith({
    Value<String>? volume,
    Value<String>? version,
    Value<int>? generation,
    Value<String?>? scope,
    Value<int>? rowid,
  }) {
    return SyncPointsCompanion(
      volume: volume ?? this.volume,
      version: version ?? this.version,
      generation: generation ?? this.generation,
      scope: scope ?? this.scope,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (volume.present) {
      map['volume'] = Variable<String>(volume.value);
    }
    if (version.present) {
      map['version'] = Variable<String>(version.value);
    }
    if (generation.present) {
      map['generation'] = Variable<int>(generation.value);
    }
    if (scope.present) {
      map['scope'] = Variable<String>(scope.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SyncPointsCompanion(')
          ..write('volume: $volume, ')
          ..write('version: $version, ')
          ..write('generation: $generation, ')
          ..write('scope: $scope, ')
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

abstract class _$AlbumDatabase extends GeneratedDatabase {
  _$AlbumDatabase(QueryExecutor e) : super(e);
  $AlbumDatabaseManager get managers => $AlbumDatabaseManager(this);
  late final $PlacesTable places = $PlacesTable(this);
  late final $AssetsTable assets = $AssetsTable(this);
  late final $SpotNamesTable spotNames = $SpotNamesTable(this);
  late final $StagesTable stages = $StagesTable(this);
  late final $PrintsTable prints = $PrintsTable(this);
  late final $SimilarsTable similars = $SimilarsTable(this);
  late final $KeptApartTable keptApart = $KeptApartTable(this);
  late final $TripsTable trips = $TripsTable(this);
  late final $TripPhotosTable tripPhotos = $TripPhotosTable(this);
  late final $SyncPointsTable syncPoints = $SyncPointsTable(this);
  late final $SettingsTable settings = $SettingsTable(this);
  late final Index assetsTimeline = Index(
    'assets_timeline',
    'CREATE INDEX assets_timeline ON assets (visibility, taken_at)',
  );
  late final Index assetsDay = Index(
    'assets_day',
    'CREATE INDEX assets_day ON assets (visibility, day, taken_at)',
  );
  late final Index assetsPlace = Index(
    'assets_place',
    'CREATE INDEX assets_place ON assets (visibility, place_id, day)',
  );
  late final Index assetsPrint = Index(
    'assets_print',
    'CREATE INDEX assets_print ON assets (volume, name, path, size)',
  );
  late final Index assetsBytes = Index(
    'assets_bytes',
    'CREATE INDEX assets_bytes ON assets (size, width, height)',
  );
  late final Index stagesTodo = Index(
    'stages_todo',
    'CREATE INDEX stages_todo ON stages (stage, state)',
  );
  late final Index printsHash = Index(
    'prints_hash',
    'CREATE INDEX prints_hash ON prints (hash)',
  );
  late final Index similarsGroup = Index(
    'similars_group',
    'CREATE INDEX similars_group ON similars (group_id)',
  );
  late final Index tripPhotosTrip = Index(
    'trip_photos_trip',
    'CREATE INDEX trip_photos_trip ON trip_photos (trip_id, state)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    places,
    assets,
    spotNames,
    stages,
    prints,
    similars,
    keptApart,
    trips,
    tripPhotos,
    syncPoints,
    settings,
    assetsTimeline,
    assetsDay,
    assetsPlace,
    assetsPrint,
    assetsBytes,
    stagesTodo,
    printsHash,
    similarsGroup,
    tripPhotosTrip,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('stages', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('prints', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('similars', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('kept_apart', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'assets',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('trip_photos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'trips',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('trip_photos', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$PlacesTableCreateCompanionBuilder = PlacesCompanion Function({
  Value<int> id,
  required String countryCode,
  required String country,
  required String region,
  required String district,
});
typedef $$PlacesTableUpdateCompanionBuilder = PlacesCompanion Function({
  Value<int> id,
  Value<String> countryCode,
  Value<String> country,
  Value<String> region,
  Value<String> district,
});

final class $$PlacesTableReferences
    extends BaseReferences<_$AlbumDatabase, $PlacesTable, PlaceRow> {
  $$PlacesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$AssetsTable, List<Asset>> _assetsRefsTable(
    _$AlbumDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.assets,
    aliasName: 'places__id__assets__place_id',
  );

  $$AssetsTableProcessedTableManager get assetsRefs {
    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.placeId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_assetsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$PlacesTableFilterComposer
    extends Composer<_$AlbumDatabase, $PlacesTable> {
  $$PlacesTableFilterComposer({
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

  ColumnFilters<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> assetsRefs(
    Expression<bool> Function($$AssetsTableFilterComposer f) f,
  ) {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlacesTableOrderingComposer
    extends Composer<_$AlbumDatabase, $PlacesTable> {
  $$PlacesTableOrderingComposer({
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

  ColumnOrderings<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get country => $composableBuilder(
    column: $table.country,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get region => $composableBuilder(
    column: $table.region,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get district => $composableBuilder(
    column: $table.district,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$PlacesTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $PlacesTable> {
  $$PlacesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get countryCode => $composableBuilder(
    column: $table.countryCode,
    builder: (column) => column,
  );

  GeneratedColumn<String> get country =>
      $composableBuilder(column: $table.country, builder: (column) => column);

  GeneratedColumn<String> get region =>
      $composableBuilder(column: $table.region, builder: (column) => column);

  GeneratedColumn<String> get district =>
      $composableBuilder(column: $table.district, builder: (column) => column);

  Expression<T> assetsRefs<T extends Object>(
    Expression<T> Function($$AssetsTableAnnotationComposer a) f,
  ) {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.placeId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$PlacesTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $PlacesTable,
          PlaceRow,
          $$PlacesTableFilterComposer,
          $$PlacesTableOrderingComposer,
          $$PlacesTableAnnotationComposer,
          $$PlacesTableCreateCompanionBuilder,
          $$PlacesTableUpdateCompanionBuilder,
          (PlaceRow, $$PlacesTableReferences),
          PlaceRow,
          PrefetchHooks Function({bool assetsRefs})
        > {
  $$PlacesTableTableManager(_$AlbumDatabase db, $PlacesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PlacesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PlacesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PlacesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> countryCode = const Value.absent(),
                Value<String> country = const Value.absent(),
                Value<String> region = const Value.absent(),
                Value<String> district = const Value.absent(),
              }) => PlacesCompanion(
                id: id,
                countryCode: countryCode,
                country: country,
                region: region,
                district: district,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String countryCode,
                required String country,
                required String region,
                required String district,
              }) => PlacesCompanion.insert(
                id: id,
                countryCode: countryCode,
                country: country,
                region: region,
                district: district,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PlacesTable, PlaceRow>(table),
                  $$PlacesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (assetsRefs) db.assets],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (assetsRefs)
                    await $_getPrefetchedDataByColumns<
                      PlaceRow,
                      $PlacesTable,
                      Asset,
                      $AssetsTable
                    >(
                      currentTable: table,
                      referencedTable: $$PlacesTableReferences._assetsRefsTable(
                        db,
                      ),
                      managerFromTypedResult: (p0) =>
                          $$PlacesTableReferences(db, table, p0).assetsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'place_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$PlacesTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $PlacesTable,
      PlaceRow,
      $$PlacesTableFilterComposer,
      $$PlacesTableOrderingComposer,
      $$PlacesTableAnnotationComposer,
      $$PlacesTableCreateCompanionBuilder,
      $$PlacesTableUpdateCompanionBuilder,
      (PlaceRow, $$PlacesTableReferences),
      PlaceRow,
      PrefetchHooks Function({bool assetsRefs})
    >;
typedef $$AssetsTableCreateCompanionBuilder = AssetsCompanion Function({
  Value<int> id,
  required String volume,
  Value<String?> platformId,
  required String name,
  required String path,
  required String mime,
  required int size,
  required int width,
  required int height,
  Value<int?> takenAt,
  Value<bool> takenFromFile,
  Value<int?> offsetMinutes,
  Value<int?> day,
  required int modifiedAt,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<int?> placeId,
  Value<bool> locationRead,
  Value<Visibility> visibility,
});
typedef $$AssetsTableUpdateCompanionBuilder = AssetsCompanion Function({
  Value<int> id,
  Value<String> volume,
  Value<String?> platformId,
  Value<String> name,
  Value<String> path,
  Value<String> mime,
  Value<int> size,
  Value<int> width,
  Value<int> height,
  Value<int?> takenAt,
  Value<bool> takenFromFile,
  Value<int?> offsetMinutes,
  Value<int?> day,
  Value<int> modifiedAt,
  Value<double?> latitude,
  Value<double?> longitude,
  Value<int?> placeId,
  Value<bool> locationRead,
  Value<Visibility> visibility,
});

final class $$AssetsTableReferences
    extends BaseReferences<_$AlbumDatabase, $AssetsTable, Asset> {
  $$AssetsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PlacesTable _placeIdTable(_$AlbumDatabase db) =>
      db.places.createAlias('assets__place_id__places__id');

  $$PlacesTableProcessedTableManager? get placeId {
    final $_column = $_itemColumn<int>('place_id');
    if ($_column == null) return null;
    final manager = $$PlacesTableTableManager(
      $_db,
      $_db.places,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_placeIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static MultiTypedResultKey<$StagesTable, List<Stage>> _stagesRefsTable(
    _$AlbumDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.stages,
    aliasName: 'assets__id__stages__asset_id',
  );

  $$StagesTableProcessedTableManager get stagesRefs {
    final manager = $$StagesTableTableManager(
      $_db,
      $_db.stages,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stagesRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$PrintsTable, List<Print>> _printsRefsTable(
    _$AlbumDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.prints,
    aliasName: 'assets__id__prints__asset_id',
  );

  $$PrintsTableProcessedTableManager get printsRefs {
    final manager = $$PrintsTableTableManager(
      $_db,
      $_db.prints,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_printsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$SimilarsTable, List<Similar>> _similarsRefsTable(
    _$AlbumDatabase db,
  ) => MultiTypedResultKey.fromTable(
    db.similars,
    aliasName: 'assets__id__similars__asset_id',
  );

  $$SimilarsTableProcessedTableManager get similarsRefs {
    final manager = $$SimilarsTableTableManager(
      $_db,
      $_db.similars,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_similarsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$KeptApartTable, List<KeptApartData>>
  _keptApartRefsTable(_$AlbumDatabase db) => MultiTypedResultKey.fromTable(
    db.keptApart,
    aliasName: 'assets__id__kept_apart__asset_id',
  );

  $$KeptApartTableProcessedTableManager get keptApartRefs {
    final manager = $$KeptApartTableTableManager(
      $_db,
      $_db.keptApart,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_keptApartRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$TripPhotosTable, List<TripPhoto>>
  _tripPhotosRefsTable(_$AlbumDatabase db) => MultiTypedResultKey.fromTable(
    db.tripPhotos,
    aliasName: 'assets__id__trip_photos__asset_id',
  );

  $$TripPhotosTableProcessedTableManager get tripPhotosRefs {
    final manager = $$TripPhotosTableTableManager(
      $_db,
      $_db.tripPhotos,
    ).filter((f) => f.assetId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tripPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$AssetsTableFilterComposer
    extends Composer<_$AlbumDatabase, $AssetsTable> {
  $$AssetsTableFilterComposer({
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

  ColumnFilters<String> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get takenFromFile => $composableBuilder(
    column: $table.takenFromFile,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get locationRead => $composableBuilder(
    column: $table.locationRead,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<Visibility, Visibility, int> get visibility =>
      $composableBuilder(
        column: $table.visibility,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  $$PlacesTableFilterComposer get placeId {
    final $$PlacesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableFilterComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<bool> stagesRefs(
    Expression<bool> Function($$StagesTableFilterComposer f) f,
  ) {
    final $$StagesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stages,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StagesTableFilterComposer(
            $db: $db,
            $table: $db.stages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> printsRefs(
    Expression<bool> Function($$PrintsTableFilterComposer f) f,
  ) {
    final $$PrintsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintsTableFilterComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> similarsRefs(
    Expression<bool> Function($$SimilarsTableFilterComposer f) f,
  ) {
    final $$SimilarsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.similars,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SimilarsTableFilterComposer(
            $db: $db,
            $table: $db.similars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> keptApartRefs(
    Expression<bool> Function($$KeptApartTableFilterComposer f) f,
  ) {
    final $$KeptApartTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.keptApart,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KeptApartTableFilterComposer(
            $db: $db,
            $table: $db.keptApart,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> tripPhotosRefs(
    Expression<bool> Function($$TripPhotosTableFilterComposer f) f,
  ) {
    final $$TripPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tripPhotos,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripPhotosTableFilterComposer(
            $db: $db,
            $table: $db.tripPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssetsTableOrderingComposer
    extends Composer<_$AlbumDatabase, $AssetsTable> {
  $$AssetsTableOrderingComposer({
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

  ColumnOrderings<String> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get path => $composableBuilder(
    column: $table.path,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mime => $composableBuilder(
    column: $table.mime,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get size => $composableBuilder(
    column: $table.size,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get width => $composableBuilder(
    column: $table.width,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get height => $composableBuilder(
    column: $table.height,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get takenAt => $composableBuilder(
    column: $table.takenAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get takenFromFile => $composableBuilder(
    column: $table.takenFromFile,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get day => $composableBuilder(
    column: $table.day,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get locationRead => $composableBuilder(
    column: $table.locationRead,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get visibility => $composableBuilder(
    column: $table.visibility,
    builder: (column) => ColumnOrderings(column),
  );

  $$PlacesTableOrderingComposer get placeId {
    final $$PlacesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableOrderingComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$AssetsTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $AssetsTable> {
  $$AssetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<String> get platformId => $composableBuilder(
    column: $table.platformId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get path =>
      $composableBuilder(column: $table.path, builder: (column) => column);

  GeneratedColumn<String> get mime =>
      $composableBuilder(column: $table.mime, builder: (column) => column);

  GeneratedColumn<int> get size =>
      $composableBuilder(column: $table.size, builder: (column) => column);

  GeneratedColumn<int> get width =>
      $composableBuilder(column: $table.width, builder: (column) => column);

  GeneratedColumn<int> get height =>
      $composableBuilder(column: $table.height, builder: (column) => column);

  GeneratedColumn<int> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<bool> get takenFromFile => $composableBuilder(
    column: $table.takenFromFile,
    builder: (column) => column,
  );

  GeneratedColumn<int> get offsetMinutes => $composableBuilder(
    column: $table.offsetMinutes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get modifiedAt => $composableBuilder(
    column: $table.modifiedAt,
    builder: (column) => column,
  );

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<bool> get locationRead => $composableBuilder(
    column: $table.locationRead,
    builder: (column) => column,
  );

  GeneratedColumnWithTypeConverter<Visibility, int> get visibility =>
      $composableBuilder(
        column: $table.visibility,
        builder: (column) => column,
      );

  $$PlacesTableAnnotationComposer get placeId {
    final $$PlacesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.placeId,
      referencedTable: $db.places,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PlacesTableAnnotationComposer(
            $db: $db,
            $table: $db.places,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  Expression<T> stagesRefs<T extends Object>(
    Expression<T> Function($$StagesTableAnnotationComposer a) f,
  ) {
    final $$StagesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stages,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StagesTableAnnotationComposer(
            $db: $db,
            $table: $db.stages,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> printsRefs<T extends Object>(
    Expression<T> Function($$PrintsTableAnnotationComposer a) f,
  ) {
    final $$PrintsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.prints,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$PrintsTableAnnotationComposer(
            $db: $db,
            $table: $db.prints,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> similarsRefs<T extends Object>(
    Expression<T> Function($$SimilarsTableAnnotationComposer a) f,
  ) {
    final $$SimilarsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.similars,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SimilarsTableAnnotationComposer(
            $db: $db,
            $table: $db.similars,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> keptApartRefs<T extends Object>(
    Expression<T> Function($$KeptApartTableAnnotationComposer a) f,
  ) {
    final $$KeptApartTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.keptApart,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$KeptApartTableAnnotationComposer(
            $db: $db,
            $table: $db.keptApart,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> tripPhotosRefs<T extends Object>(
    Expression<T> Function($$TripPhotosTableAnnotationComposer a) f,
  ) {
    final $$TripPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tripPhotos,
      getReferencedColumn: (t) => t.assetId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.tripPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$AssetsTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $AssetsTable,
          Asset,
          $$AssetsTableFilterComposer,
          $$AssetsTableOrderingComposer,
          $$AssetsTableAnnotationComposer,
          $$AssetsTableCreateCompanionBuilder,
          $$AssetsTableUpdateCompanionBuilder,
          (Asset, $$AssetsTableReferences),
          Asset,
          PrefetchHooks Function({
            bool placeId,
            bool stagesRefs,
            bool printsRefs,
            bool similarsRefs,
            bool keptApartRefs,
            bool tripPhotosRefs,
          })
        > {
  $$AssetsTableTableManager(_$AlbumDatabase db, $AssetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AssetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AssetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AssetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> volume = const Value.absent(),
                Value<String?> platformId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> path = const Value.absent(),
                Value<String> mime = const Value.absent(),
                Value<int> size = const Value.absent(),
                Value<int> width = const Value.absent(),
                Value<int> height = const Value.absent(),
                Value<int?> takenAt = const Value.absent(),
                Value<bool> takenFromFile = const Value.absent(),
                Value<int?> offsetMinutes = const Value.absent(),
                Value<int?> day = const Value.absent(),
                Value<int> modifiedAt = const Value.absent(),
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int?> placeId = const Value.absent(),
                Value<bool> locationRead = const Value.absent(),
                Value<Visibility> visibility = const Value.absent(),
              }) => AssetsCompanion(
                id: id,
                volume: volume,
                platformId: platformId,
                name: name,
                path: path,
                mime: mime,
                size: size,
                width: width,
                height: height,
                takenAt: takenAt,
                takenFromFile: takenFromFile,
                offsetMinutes: offsetMinutes,
                day: day,
                modifiedAt: modifiedAt,
                latitude: latitude,
                longitude: longitude,
                placeId: placeId,
                locationRead: locationRead,
                visibility: visibility,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String volume,
                Value<String?> platformId = const Value.absent(),
                required String name,
                required String path,
                required String mime,
                required int size,
                required int width,
                required int height,
                Value<int?> takenAt = const Value.absent(),
                Value<bool> takenFromFile = const Value.absent(),
                Value<int?> offsetMinutes = const Value.absent(),
                Value<int?> day = const Value.absent(),
                required int modifiedAt,
                Value<double?> latitude = const Value.absent(),
                Value<double?> longitude = const Value.absent(),
                Value<int?> placeId = const Value.absent(),
                Value<bool> locationRead = const Value.absent(),
                Value<Visibility> visibility = const Value.absent(),
              }) => AssetsCompanion.insert(
                id: id,
                volume: volume,
                platformId: platformId,
                name: name,
                path: path,
                mime: mime,
                size: size,
                width: width,
                height: height,
                takenAt: takenAt,
                takenFromFile: takenFromFile,
                offsetMinutes: offsetMinutes,
                day: day,
                modifiedAt: modifiedAt,
                latitude: latitude,
                longitude: longitude,
                placeId: placeId,
                locationRead: locationRead,
                visibility: visibility,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AssetsTable, Asset>(table),
                  $$AssetsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                placeId = false,
                stagesRefs = false,
                printsRefs = false,
                similarsRefs = false,
                keptApartRefs = false,
                tripPhotosRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stagesRefs) db.stages,
                    if (printsRefs) db.prints,
                    if (similarsRefs) db.similars,
                    if (keptApartRefs) db.keptApart,
                    if (tripPhotosRefs) db.tripPhotos,
                  ],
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
                        if (placeId) {
                          state = state.withJoin(
                            currentTable: table,
                            currentColumn: table.placeId,
                            referencedTable: $$AssetsTableReferences
                                ._placeIdTable(db),
                            referencedColumn: $$AssetsTableReferences
                                ._placeIdTable(db)
                                .id,
                          ) as T;
                        }

                        return state;
                      },
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stagesRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          $AssetsTable,
                          Stage,
                          $StagesTable
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._stagesRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(db, table, p0).stagesRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (printsRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          $AssetsTable,
                          Print,
                          $PrintsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._printsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(db, table, p0).printsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (similarsRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          $AssetsTable,
                          Similar,
                          $SimilarsTable
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._similarsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).similarsRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (keptApartRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          $AssetsTable,
                          KeptApartData,
                          $KeptApartTable
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._keptApartRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).keptApartRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                      if (tripPhotosRefs)
                        await $_getPrefetchedDataByColumns<
                          Asset,
                          $AssetsTable,
                          TripPhoto,
                          $TripPhotosTable
                        >(
                          currentTable: table,
                          referencedTable: $$AssetsTableReferences
                              ._tripPhotosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$AssetsTableReferences(
                                db,
                                table,
                                p0,
                              ).tripPhotosRefs,
                          currentColumn: 'id',
                          referencedColumn: 'asset_id',
                          typedResults: items,
                        ),
                    ];
                  },
                );
              },
        ),
      );
}

typedef $$AssetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $AssetsTable,
      Asset,
      $$AssetsTableFilterComposer,
      $$AssetsTableOrderingComposer,
      $$AssetsTableAnnotationComposer,
      $$AssetsTableCreateCompanionBuilder,
      $$AssetsTableUpdateCompanionBuilder,
      (Asset, $$AssetsTableReferences),
      Asset,
      PrefetchHooks Function({
        bool placeId,
        bool stagesRefs,
        bool printsRefs,
        bool similarsRefs,
        bool keptApartRefs,
        bool tripPhotosRefs,
      })
    >;
typedef $$SpotNamesTableCreateCompanionBuilder = SpotNamesCompanion Function({
  Value<int> id,
  required double latitude,
  required double longitude,
  required String name,
});
typedef $$SpotNamesTableUpdateCompanionBuilder = SpotNamesCompanion Function({
  Value<int> id,
  Value<double> latitude,
  Value<double> longitude,
  Value<String> name,
});

class $$SpotNamesTableFilterComposer
    extends Composer<_$AlbumDatabase, $SpotNamesTable> {
  $$SpotNamesTableFilterComposer({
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

  ColumnFilters<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SpotNamesTableOrderingComposer
    extends Composer<_$AlbumDatabase, $SpotNamesTable> {
  $$SpotNamesTableOrderingComposer({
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

  ColumnOrderings<double> get latitude => $composableBuilder(
    column: $table.latitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get longitude => $composableBuilder(
    column: $table.longitude,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SpotNamesTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $SpotNamesTable> {
  $$SpotNamesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<double> get latitude =>
      $composableBuilder(column: $table.latitude, builder: (column) => column);

  GeneratedColumn<double> get longitude =>
      $composableBuilder(column: $table.longitude, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);
}

class $$SpotNamesTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $SpotNamesTable,
          SpotName,
          $$SpotNamesTableFilterComposer,
          $$SpotNamesTableOrderingComposer,
          $$SpotNamesTableAnnotationComposer,
          $$SpotNamesTableCreateCompanionBuilder,
          $$SpotNamesTableUpdateCompanionBuilder,
          (
            SpotName,
            BaseReferences<_$AlbumDatabase, $SpotNamesTable, SpotName>,
          ),
          SpotName,
          PrefetchHooks Function()
        > {
  $$SpotNamesTableTableManager(_$AlbumDatabase db, $SpotNamesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SpotNamesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SpotNamesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SpotNamesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<double> latitude = const Value.absent(),
                Value<double> longitude = const Value.absent(),
                Value<String> name = const Value.absent(),
              }) => SpotNamesCompanion(
                id: id,
                latitude: latitude,
                longitude: longitude,
                name: name,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required double latitude,
                required double longitude,
                required String name,
              }) => SpotNamesCompanion.insert(
                id: id,
                latitude: latitude,
                longitude: longitude,
                name: name,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SpotNamesTable, SpotName>(table),
                  BaseReferences<_$AlbumDatabase, $SpotNamesTable, SpotName>(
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

typedef $$SpotNamesTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $SpotNamesTable,
      SpotName,
      $$SpotNamesTableFilterComposer,
      $$SpotNamesTableOrderingComposer,
      $$SpotNamesTableAnnotationComposer,
      $$SpotNamesTableCreateCompanionBuilder,
      $$SpotNamesTableUpdateCompanionBuilder,
      (SpotName, BaseReferences<_$AlbumDatabase, $SpotNamesTable, SpotName>),
      SpotName,
      PrefetchHooks Function()
    >;
typedef $$StagesTableCreateCompanionBuilder = StagesCompanion Function({
  required int assetId,
  required int stage,
  Value<StageState> state,
  Value<int> version,
  Value<int> attempts,
  Value<String?> error,
});
typedef $$StagesTableUpdateCompanionBuilder = StagesCompanion Function({
  Value<int> assetId,
  Value<int> stage,
  Value<StageState> state,
  Value<int> version,
  Value<int> attempts,
  Value<String?> error,
});

final class $$StagesTableReferences
    extends BaseReferences<_$AlbumDatabase, $StagesTable, Stage> {
  $$StagesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AlbumDatabase db) =>
      db.assets.createAlias('stages__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StagesTableFilterComposer
    extends Composer<_$AlbumDatabase, $StagesTable> {
  $$StagesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<StageState, StageState, int> get state =>
      $composableBuilder(
        column: $table.state,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnFilters(column),
  );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StagesTableOrderingComposer
    extends Composer<_$AlbumDatabase, $StagesTable> {
  $$StagesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get stage => $composableBuilder(
    column: $table.stage,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get attempts => $composableBuilder(
    column: $table.attempts,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get error => $composableBuilder(
    column: $table.error,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StagesTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $StagesTable> {
  $$StagesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get stage =>
      $composableBuilder(column: $table.stage, builder: (column) => column);

  GeneratedColumnWithTypeConverter<StageState, int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  GeneratedColumn<int> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get attempts =>
      $composableBuilder(column: $table.attempts, builder: (column) => column);

  GeneratedColumn<String> get error =>
      $composableBuilder(column: $table.error, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StagesTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $StagesTable,
          Stage,
          $$StagesTableFilterComposer,
          $$StagesTableOrderingComposer,
          $$StagesTableAnnotationComposer,
          $$StagesTableCreateCompanionBuilder,
          $$StagesTableUpdateCompanionBuilder,
          (Stage, $$StagesTableReferences),
          Stage,
          PrefetchHooks Function({bool assetId})
        > {
  $$StagesTableTableManager(_$AlbumDatabase db, $StagesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StagesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StagesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StagesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                Value<int> stage = const Value.absent(),
                Value<StageState> state = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> error = const Value.absent(),
              }) => StagesCompanion(
                assetId: assetId,
                stage: stage,
                state: state,
                version: version,
                attempts: attempts,
                error: error,
              ),
          createCompanionCallback:
              ({
                required int assetId,
                required int stage,
                Value<StageState> state = const Value.absent(),
                Value<int> version = const Value.absent(),
                Value<int> attempts = const Value.absent(),
                Value<String?> error = const Value.absent(),
              }) => StagesCompanion.insert(
                assetId: assetId,
                stage: stage,
                state: state,
                version: version,
                attempts: attempts,
                error: error,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$StagesTable, Stage>(table),
                  $$StagesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$StagesTableReferences._assetIdTable(
                          db,
                        ),
                        referencedColumn: $$StagesTableReferences
                            ._assetIdTable(db)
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

typedef $$StagesTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $StagesTable,
      Stage,
      $$StagesTableFilterComposer,
      $$StagesTableOrderingComposer,
      $$StagesTableAnnotationComposer,
      $$StagesTableCreateCompanionBuilder,
      $$StagesTableUpdateCompanionBuilder,
      (Stage, $$StagesTableReferences),
      Stage,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$PrintsTableCreateCompanionBuilder = PrintsCompanion Function({
  Value<int> assetId,
  required Uint8List hash,
  required double quality,
  required double sharpness,
  Value<String?> digest,
});
typedef $$PrintsTableUpdateCompanionBuilder = PrintsCompanion Function({
  Value<int> assetId,
  Value<Uint8List> hash,
  Value<double> quality,
  Value<double> sharpness,
  Value<String?> digest,
});

final class $$PrintsTableReferences
    extends BaseReferences<_$AlbumDatabase, $PrintsTable, Print> {
  $$PrintsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AlbumDatabase db) =>
      db.assets.createAlias('prints__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$PrintsTableFilterComposer
    extends Composer<_$AlbumDatabase, $PrintsTable> {
  $$PrintsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<Uint8List> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sharpness => $composableBuilder(
    column: $table.sharpness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnFilters(column),
  );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrintsTableOrderingComposer
    extends Composer<_$AlbumDatabase, $PrintsTable> {
  $$PrintsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<Uint8List> get hash => $composableBuilder(
    column: $table.hash,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quality => $composableBuilder(
    column: $table.quality,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sharpness => $composableBuilder(
    column: $table.sharpness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get digest => $composableBuilder(
    column: $table.digest,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrintsTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $PrintsTable> {
  $$PrintsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<Uint8List> get hash =>
      $composableBuilder(column: $table.hash, builder: (column) => column);

  GeneratedColumn<double> get quality =>
      $composableBuilder(column: $table.quality, builder: (column) => column);

  GeneratedColumn<double> get sharpness =>
      $composableBuilder(column: $table.sharpness, builder: (column) => column);

  GeneratedColumn<String> get digest =>
      $composableBuilder(column: $table.digest, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$PrintsTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $PrintsTable,
          Print,
          $$PrintsTableFilterComposer,
          $$PrintsTableOrderingComposer,
          $$PrintsTableAnnotationComposer,
          $$PrintsTableCreateCompanionBuilder,
          $$PrintsTableUpdateCompanionBuilder,
          (Print, $$PrintsTableReferences),
          Print,
          PrefetchHooks Function({bool assetId})
        > {
  $$PrintsTableTableManager(_$AlbumDatabase db, $PrintsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PrintsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PrintsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PrintsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                Value<Uint8List> hash = const Value.absent(),
                Value<double> quality = const Value.absent(),
                Value<double> sharpness = const Value.absent(),
                Value<String?> digest = const Value.absent(),
              }) => PrintsCompanion(
                assetId: assetId,
                hash: hash,
                quality: quality,
                sharpness: sharpness,
                digest: digest,
              ),
          createCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                required Uint8List hash,
                required double quality,
                required double sharpness,
                Value<String?> digest = const Value.absent(),
              }) => PrintsCompanion.insert(
                assetId: assetId,
                hash: hash,
                quality: quality,
                sharpness: sharpness,
                digest: digest,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$PrintsTable, Print>(table),
                  $$PrintsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$PrintsTableReferences._assetIdTable(
                          db,
                        ),
                        referencedColumn: $$PrintsTableReferences
                            ._assetIdTable(db)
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

typedef $$PrintsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $PrintsTable,
      Print,
      $$PrintsTableFilterComposer,
      $$PrintsTableOrderingComposer,
      $$PrintsTableAnnotationComposer,
      $$PrintsTableCreateCompanionBuilder,
      $$PrintsTableUpdateCompanionBuilder,
      (Print, $$PrintsTableReferences),
      Print,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$SimilarsTableCreateCompanionBuilder = SimilarsCompanion Function({
  Value<int> assetId,
  required int groupId,
  required SimilarKind kind,
  required bool best,
});
typedef $$SimilarsTableUpdateCompanionBuilder = SimilarsCompanion Function({
  Value<int> assetId,
  Value<int> groupId,
  Value<SimilarKind> kind,
  Value<bool> best,
});

final class $$SimilarsTableReferences
    extends BaseReferences<_$AlbumDatabase, $SimilarsTable, Similar> {
  $$SimilarsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AlbumDatabase db) =>
      db.assets.createAlias('similars__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SimilarsTableFilterComposer
    extends Composer<_$AlbumDatabase, $SimilarsTable> {
  $$SimilarsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnWithTypeConverterFilters<SimilarKind, SimilarKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<bool> get best => $composableBuilder(
    column: $table.best,
    builder: (column) => ColumnFilters(column),
  );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SimilarsTableOrderingComposer
    extends Composer<_$AlbumDatabase, $SimilarsTable> {
  $$SimilarsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get groupId => $composableBuilder(
    column: $table.groupId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get best => $composableBuilder(
    column: $table.best,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SimilarsTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $SimilarsTable> {
  $$SimilarsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get groupId =>
      $composableBuilder(column: $table.groupId, builder: (column) => column);

  GeneratedColumnWithTypeConverter<SimilarKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get best =>
      $composableBuilder(column: $table.best, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SimilarsTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $SimilarsTable,
          Similar,
          $$SimilarsTableFilterComposer,
          $$SimilarsTableOrderingComposer,
          $$SimilarsTableAnnotationComposer,
          $$SimilarsTableCreateCompanionBuilder,
          $$SimilarsTableUpdateCompanionBuilder,
          (Similar, $$SimilarsTableReferences),
          Similar,
          PrefetchHooks Function({bool assetId})
        > {
  $$SimilarsTableTableManager(_$AlbumDatabase db, $SimilarsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SimilarsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SimilarsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SimilarsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                Value<int> groupId = const Value.absent(),
                Value<SimilarKind> kind = const Value.absent(),
                Value<bool> best = const Value.absent(),
              }) => SimilarsCompanion(
                assetId: assetId,
                groupId: groupId,
                kind: kind,
                best: best,
              ),
          createCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                required int groupId,
                required SimilarKind kind,
                required bool best,
              }) => SimilarsCompanion.insert(
                assetId: assetId,
                groupId: groupId,
                kind: kind,
                best: best,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SimilarsTable, Similar>(table),
                  $$SimilarsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$SimilarsTableReferences
                            ._assetIdTable(db),
                        referencedColumn: $$SimilarsTableReferences
                            ._assetIdTable(db)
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

typedef $$SimilarsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $SimilarsTable,
      Similar,
      $$SimilarsTableFilterComposer,
      $$SimilarsTableOrderingComposer,
      $$SimilarsTableAnnotationComposer,
      $$SimilarsTableCreateCompanionBuilder,
      $$SimilarsTableUpdateCompanionBuilder,
      (Similar, $$SimilarsTableReferences),
      Similar,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$KeptApartTableCreateCompanionBuilder = KeptApartCompanion Function({
  Value<int> assetId,
});
typedef $$KeptApartTableUpdateCompanionBuilder = KeptApartCompanion Function({
  Value<int> assetId,
});

final class $$KeptApartTableReferences
    extends BaseReferences<_$AlbumDatabase, $KeptApartTable, KeptApartData> {
  $$KeptApartTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AlbumDatabase db) =>
      db.assets.createAlias('kept_apart__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$KeptApartTableFilterComposer
    extends Composer<_$AlbumDatabase, $KeptApartTable> {
  $$KeptApartTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeptApartTableOrderingComposer
    extends Composer<_$AlbumDatabase, $KeptApartTable> {
  $$KeptApartTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeptApartTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $KeptApartTable> {
  $$KeptApartTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$KeptApartTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $KeptApartTable,
          KeptApartData,
          $$KeptApartTableFilterComposer,
          $$KeptApartTableOrderingComposer,
          $$KeptApartTableAnnotationComposer,
          $$KeptApartTableCreateCompanionBuilder,
          $$KeptApartTableUpdateCompanionBuilder,
          (KeptApartData, $$KeptApartTableReferences),
          KeptApartData,
          PrefetchHooks Function({bool assetId})
        > {
  $$KeptApartTableTableManager(_$AlbumDatabase db, $KeptApartTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KeptApartTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KeptApartTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KeptApartTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> assetId = const Value.absent(),
          }) => KeptApartCompanion(assetId: assetId),
          createCompanionCallback: ({
            Value<int> assetId = const Value.absent(),
          }) => KeptApartCompanion.insert(assetId: assetId),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$KeptApartTable, KeptApartData>(table),
                  $$KeptApartTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false}) {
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
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$KeptApartTableReferences
                            ._assetIdTable(db),
                        referencedColumn: $$KeptApartTableReferences
                            ._assetIdTable(db)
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

typedef $$KeptApartTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $KeptApartTable,
      KeptApartData,
      $$KeptApartTableFilterComposer,
      $$KeptApartTableOrderingComposer,
      $$KeptApartTableAnnotationComposer,
      $$KeptApartTableCreateCompanionBuilder,
      $$KeptApartTableUpdateCompanionBuilder,
      (KeptApartData, $$KeptApartTableReferences),
      KeptApartData,
      PrefetchHooks Function({bool assetId})
    >;
typedef $$TripsTableCreateCompanionBuilder = TripsCompanion Function({
  Value<int> id,
  required TripKind kind,
  Value<String?> title,
  Value<int?> km,
  Value<bool> fixed,
  Value<bool> hidden,
});
typedef $$TripsTableUpdateCompanionBuilder = TripsCompanion Function({
  Value<int> id,
  Value<TripKind> kind,
  Value<String?> title,
  Value<int?> km,
  Value<bool> fixed,
  Value<bool> hidden,
});

final class $$TripsTableReferences
    extends BaseReferences<_$AlbumDatabase, $TripsTable, Trip> {
  $$TripsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$TripPhotosTable, List<TripPhoto>>
  _tripPhotosRefsTable(_$AlbumDatabase db) => MultiTypedResultKey.fromTable(
    db.tripPhotos,
    aliasName: 'trips__id__trip_photos__trip_id',
  );

  $$TripPhotosTableProcessedTableManager get tripPhotosRefs {
    final manager = $$TripPhotosTableTableManager(
      $_db,
      $_db.tripPhotos,
    ).filter((f) => f.tripId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_tripPhotosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$TripsTableFilterComposer
    extends Composer<_$AlbumDatabase, $TripsTable> {
  $$TripsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<TripKind, TripKind, int> get kind =>
      $composableBuilder(
        column: $table.kind,
        builder: (column) => ColumnWithTypeConverterFilters(column),
      );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get fixed => $composableBuilder(
    column: $table.fixed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> tripPhotosRefs(
    Expression<bool> Function($$TripPhotosTableFilterComposer f) f,
  ) {
    final $$TripPhotosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tripPhotos,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripPhotosTableFilterComposer(
            $db: $db,
            $table: $db.tripPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TripsTableOrderingComposer
    extends Composer<_$AlbumDatabase, $TripsTable> {
  $$TripsTableOrderingComposer({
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

  ColumnOrderings<int> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get km => $composableBuilder(
    column: $table.km,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get fixed => $composableBuilder(
    column: $table.fixed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hidden => $composableBuilder(
    column: $table.hidden,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$TripsTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $TripsTable> {
  $$TripsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumnWithTypeConverter<TripKind, int> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<int> get km =>
      $composableBuilder(column: $table.km, builder: (column) => column);

  GeneratedColumn<bool> get fixed =>
      $composableBuilder(column: $table.fixed, builder: (column) => column);

  GeneratedColumn<bool> get hidden =>
      $composableBuilder(column: $table.hidden, builder: (column) => column);

  Expression<T> tripPhotosRefs<T extends Object>(
    Expression<T> Function($$TripPhotosTableAnnotationComposer a) f,
  ) {
    final $$TripPhotosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.tripPhotos,
      getReferencedColumn: (t) => t.tripId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripPhotosTableAnnotationComposer(
            $db: $db,
            $table: $db.tripPhotos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$TripsTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $TripsTable,
          Trip,
          $$TripsTableFilterComposer,
          $$TripsTableOrderingComposer,
          $$TripsTableAnnotationComposer,
          $$TripsTableCreateCompanionBuilder,
          $$TripsTableUpdateCompanionBuilder,
          (Trip, $$TripsTableReferences),
          Trip,
          PrefetchHooks Function({bool tripPhotosRefs})
        > {
  $$TripsTableTableManager(_$AlbumDatabase db, $TripsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<TripKind> kind = const Value.absent(),
                Value<String?> title = const Value.absent(),
                Value<int?> km = const Value.absent(),
                Value<bool> fixed = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
              }) => TripsCompanion(
                id: id,
                kind: kind,
                title: title,
                km: km,
                fixed: fixed,
                hidden: hidden,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required TripKind kind,
                Value<String?> title = const Value.absent(),
                Value<int?> km = const Value.absent(),
                Value<bool> fixed = const Value.absent(),
                Value<bool> hidden = const Value.absent(),
              }) => TripsCompanion.insert(
                id: id,
                kind: kind,
                title: title,
                km: km,
                fixed: fixed,
                hidden: hidden,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripsTable, Trip>(table),
                  $$TripsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({tripPhotosRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (tripPhotosRefs) db.tripPhotos],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (tripPhotosRefs)
                    await $_getPrefetchedDataByColumns<
                      Trip,
                      $TripsTable,
                      TripPhoto,
                      $TripPhotosTable
                    >(
                      currentTable: table,
                      referencedTable: $$TripsTableReferences
                          ._tripPhotosRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$TripsTableReferences(db, table, p0).tripPhotosRefs,
                      currentColumn: 'id',
                      referencedColumn: 'trip_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$TripsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $TripsTable,
      Trip,
      $$TripsTableFilterComposer,
      $$TripsTableOrderingComposer,
      $$TripsTableAnnotationComposer,
      $$TripsTableCreateCompanionBuilder,
      $$TripsTableUpdateCompanionBuilder,
      (Trip, $$TripsTableReferences),
      Trip,
      PrefetchHooks Function({bool tripPhotosRefs})
    >;
typedef $$TripPhotosTableCreateCompanionBuilder = TripPhotosCompanion Function({
  Value<int> assetId,
  required int tripId,
  required TripPhotoState state,
});
typedef $$TripPhotosTableUpdateCompanionBuilder = TripPhotosCompanion Function({
  Value<int> assetId,
  Value<int> tripId,
  Value<TripPhotoState> state,
});

final class $$TripPhotosTableReferences
    extends BaseReferences<_$AlbumDatabase, $TripPhotosTable, TripPhoto> {
  $$TripPhotosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $AssetsTable _assetIdTable(_$AlbumDatabase db) =>
      db.assets.createAlias('trip_photos__asset_id__assets__id');

  $$AssetsTableProcessedTableManager get assetId {
    final $_column = $_itemColumn<int>('asset_id')!;

    final manager = $$AssetsTableTableManager(
      $_db,
      $_db.assets,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_assetIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $TripsTable _tripIdTable(_$AlbumDatabase db) =>
      db.trips.createAlias('trip_photos__trip_id__trips__id');

  $$TripsTableProcessedTableManager get tripId {
    final $_column = $_itemColumn<int>('trip_id')!;

    final manager = $$TripsTableTableManager(
      $_db,
      $_db.trips,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_tripIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$TripPhotosTableFilterComposer
    extends Composer<_$AlbumDatabase, $TripPhotosTable> {
  $$TripPhotosTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnWithTypeConverterFilters<TripPhotoState, TripPhotoState, int>
  get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  $$AssetsTableFilterComposer get assetId {
    final $$AssetsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableFilterComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TripsTableFilterComposer get tripId {
    final $$TripsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableFilterComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TripPhotosTableOrderingComposer
    extends Composer<_$AlbumDatabase, $TripPhotosTable> {
  $$TripPhotosTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get state => $composableBuilder(
    column: $table.state,
    builder: (column) => ColumnOrderings(column),
  );

  $$AssetsTableOrderingComposer get assetId {
    final $$AssetsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableOrderingComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TripsTableOrderingComposer get tripId {
    final $$TripsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableOrderingComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TripPhotosTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $TripPhotosTable> {
  $$TripPhotosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumnWithTypeConverter<TripPhotoState, int> get state =>
      $composableBuilder(column: $table.state, builder: (column) => column);

  $$AssetsTableAnnotationComposer get assetId {
    final $$AssetsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.assetId,
      referencedTable: $db.assets,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$AssetsTableAnnotationComposer(
            $db: $db,
            $table: $db.assets,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$TripsTableAnnotationComposer get tripId {
    final $$TripsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.tripId,
      referencedTable: $db.trips,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$TripsTableAnnotationComposer(
            $db: $db,
            $table: $db.trips,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$TripPhotosTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $TripPhotosTable,
          TripPhoto,
          $$TripPhotosTableFilterComposer,
          $$TripPhotosTableOrderingComposer,
          $$TripPhotosTableAnnotationComposer,
          $$TripPhotosTableCreateCompanionBuilder,
          $$TripPhotosTableUpdateCompanionBuilder,
          (TripPhoto, $$TripPhotosTableReferences),
          TripPhoto,
          PrefetchHooks Function({bool assetId, bool tripId})
        > {
  $$TripPhotosTableTableManager(_$AlbumDatabase db, $TripPhotosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$TripPhotosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$TripPhotosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$TripPhotosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                Value<int> tripId = const Value.absent(),
                Value<TripPhotoState> state = const Value.absent(),
              }) => TripPhotosCompanion(
                assetId: assetId,
                tripId: tripId,
                state: state,
              ),
          createCompanionCallback:
              ({
                Value<int> assetId = const Value.absent(),
                required int tripId,
                required TripPhotoState state,
              }) => TripPhotosCompanion.insert(
                assetId: assetId,
                tripId: tripId,
                state: state,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$TripPhotosTable, TripPhoto>(table),
                  $$TripPhotosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({assetId = false, tripId = false}) {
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
                    if (assetId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.assetId,
                        referencedTable: $$TripPhotosTableReferences
                            ._assetIdTable(db),
                        referencedColumn: $$TripPhotosTableReferences
                            ._assetIdTable(db)
                            .id,
                      ) as T;
                    }
                    if (tripId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.tripId,
                        referencedTable: $$TripPhotosTableReferences
                            ._tripIdTable(db),
                        referencedColumn: $$TripPhotosTableReferences
                            ._tripIdTable(db)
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

typedef $$TripPhotosTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $TripPhotosTable,
      TripPhoto,
      $$TripPhotosTableFilterComposer,
      $$TripPhotosTableOrderingComposer,
      $$TripPhotosTableAnnotationComposer,
      $$TripPhotosTableCreateCompanionBuilder,
      $$TripPhotosTableUpdateCompanionBuilder,
      (TripPhoto, $$TripPhotosTableReferences),
      TripPhoto,
      PrefetchHooks Function({bool assetId, bool tripId})
    >;
typedef $$SyncPointsTableCreateCompanionBuilder = SyncPointsCompanion Function({
  required String volume,
  required String version,
  required int generation,
  Value<String?> scope,
  Value<int> rowid,
});
typedef $$SyncPointsTableUpdateCompanionBuilder = SyncPointsCompanion Function({
  Value<String> volume,
  Value<String> version,
  Value<int> generation,
  Value<String?> scope,
  Value<int> rowid,
});

class $$SyncPointsTableFilterComposer
    extends Composer<_$AlbumDatabase, $SyncPointsTable> {
  $$SyncPointsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SyncPointsTableOrderingComposer
    extends Composer<_$AlbumDatabase, $SyncPointsTable> {
  $$SyncPointsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get volume => $composableBuilder(
    column: $table.volume,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get version => $composableBuilder(
    column: $table.version,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scope => $composableBuilder(
    column: $table.scope,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SyncPointsTableAnnotationComposer
    extends Composer<_$AlbumDatabase, $SyncPointsTable> {
  $$SyncPointsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get volume =>
      $composableBuilder(column: $table.volume, builder: (column) => column);

  GeneratedColumn<String> get version =>
      $composableBuilder(column: $table.version, builder: (column) => column);

  GeneratedColumn<int> get generation => $composableBuilder(
    column: $table.generation,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scope =>
      $composableBuilder(column: $table.scope, builder: (column) => column);
}

class $$SyncPointsTableTableManager
    extends
        RootTableManager<
          _$AlbumDatabase,
          $SyncPointsTable,
          SyncPoint,
          $$SyncPointsTableFilterComposer,
          $$SyncPointsTableOrderingComposer,
          $$SyncPointsTableAnnotationComposer,
          $$SyncPointsTableCreateCompanionBuilder,
          $$SyncPointsTableUpdateCompanionBuilder,
          (
            SyncPoint,
            BaseReferences<_$AlbumDatabase, $SyncPointsTable, SyncPoint>,
          ),
          SyncPoint,
          PrefetchHooks Function()
        > {
  $$SyncPointsTableTableManager(_$AlbumDatabase db, $SyncPointsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SyncPointsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SyncPointsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SyncPointsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> volume = const Value.absent(),
                Value<String> version = const Value.absent(),
                Value<int> generation = const Value.absent(),
                Value<String?> scope = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncPointsCompanion(
                volume: volume,
                version: version,
                generation: generation,
                scope: scope,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String volume,
                required String version,
                required int generation,
                Value<String?> scope = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SyncPointsCompanion.insert(
                volume: volume,
                version: version,
                generation: generation,
                scope: scope,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SyncPointsTable, SyncPoint>(table),
                  BaseReferences<_$AlbumDatabase, $SyncPointsTable, SyncPoint>(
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

typedef $$SyncPointsTableProcessedTableManager =
    ProcessedTableManager<
      _$AlbumDatabase,
      $SyncPointsTable,
      SyncPoint,
      $$SyncPointsTableFilterComposer,
      $$SyncPointsTableOrderingComposer,
      $$SyncPointsTableAnnotationComposer,
      $$SyncPointsTableCreateCompanionBuilder,
      $$SyncPointsTableUpdateCompanionBuilder,
      (SyncPoint, BaseReferences<_$AlbumDatabase, $SyncPointsTable, SyncPoint>),
      SyncPoint,
      PrefetchHooks Function()
    >;
typedef $$SettingsTableCreateCompanionBuilder = SettingsCompanion Function({
  required String key,
  required String value,
  Value<int> rowid,
});
typedef $$SettingsTableUpdateCompanionBuilder = SettingsCompanion Function({
  Value<String> key,
  Value<String> value,
  Value<int> rowid,
});

class $$SettingsTableFilterComposer
    extends Composer<_$AlbumDatabase, $SettingsTable> {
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
    extends Composer<_$AlbumDatabase, $SettingsTable> {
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
    extends Composer<_$AlbumDatabase, $SettingsTable> {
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
          _$AlbumDatabase,
          $SettingsTable,
          Setting,
          $$SettingsTableFilterComposer,
          $$SettingsTableOrderingComposer,
          $$SettingsTableAnnotationComposer,
          $$SettingsTableCreateCompanionBuilder,
          $$SettingsTableUpdateCompanionBuilder,
          (Setting, BaseReferences<_$AlbumDatabase, $SettingsTable, Setting>),
          Setting,
          PrefetchHooks Function()
        > {
  $$SettingsTableTableManager(_$AlbumDatabase db, $SettingsTable table)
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
          updateCompanionCallback: ({
            Value<String> key = const Value.absent(),
            Value<String> value = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback: ({
            required String key,
            required String value,
            Value<int> rowid = const Value.absent(),
          }) => SettingsCompanion.insert(key: key, value: value, rowid: rowid),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SettingsTable, Setting>(table),
                  BaseReferences<_$AlbumDatabase, $SettingsTable, Setting>(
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
      _$AlbumDatabase,
      $SettingsTable,
      Setting,
      $$SettingsTableFilterComposer,
      $$SettingsTableOrderingComposer,
      $$SettingsTableAnnotationComposer,
      $$SettingsTableCreateCompanionBuilder,
      $$SettingsTableUpdateCompanionBuilder,
      (Setting, BaseReferences<_$AlbumDatabase, $SettingsTable, Setting>),
      Setting,
      PrefetchHooks Function()
    >;

class $AlbumDatabaseManager {
  final _$AlbumDatabase _db;
  $AlbumDatabaseManager(this._db);
  $$PlacesTableTableManager get places =>
      $$PlacesTableTableManager(_db, _db.places);
  $$AssetsTableTableManager get assets =>
      $$AssetsTableTableManager(_db, _db.assets);
  $$SpotNamesTableTableManager get spotNames =>
      $$SpotNamesTableTableManager(_db, _db.spotNames);
  $$StagesTableTableManager get stages =>
      $$StagesTableTableManager(_db, _db.stages);
  $$PrintsTableTableManager get prints =>
      $$PrintsTableTableManager(_db, _db.prints);
  $$SimilarsTableTableManager get similars =>
      $$SimilarsTableTableManager(_db, _db.similars);
  $$KeptApartTableTableManager get keptApart =>
      $$KeptApartTableTableManager(_db, _db.keptApart);
  $$TripsTableTableManager get trips =>
      $$TripsTableTableManager(_db, _db.trips);
  $$TripPhotosTableTableManager get tripPhotos =>
      $$TripPhotosTableTableManager(_db, _db.tripPhotos);
  $$SyncPointsTableTableManager get syncPoints =>
      $$SyncPointsTableTableManager(_db, _db.syncPoints);
  $$SettingsTableTableManager get settings =>
      $$SettingsTableTableManager(_db, _db.settings);
}
