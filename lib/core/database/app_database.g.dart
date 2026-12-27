// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $DanceStepsTable extends DanceSteps
    with TableInfo<$DanceStepsTable, DanceStep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DanceStepsTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<DanceCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DanceCategory>($DanceStepsTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<DanceStyle, String> danceStyle =
      GeneratedColumn<String>(
        'dance_style',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DanceStyle>($DanceStepsTable.$converterdanceStyle);
  static const VerificationMeta _notesJsonMeta = const VerificationMeta(
    'notesJson',
  );
  @override
  late final GeneratedColumn<String> notesJson = GeneratedColumn<String>(
    'notes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(defaultStepNotesJson),
  );
  static const VerificationMeta _notesPlainTextMeta = const VerificationMeta(
    'notesPlainText',
  );
  @override
  late final GeneratedColumn<String> notesPlainText = GeneratedColumn<String>(
    'notes_plain_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _iconKeyMeta = const VerificationMeta(
    'iconKey',
  );
  @override
  late final GeneratedColumn<String> iconKey = GeneratedColumn<String>(
    'icon_key',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isSeededMeta = const VerificationMeta(
    'isSeeded',
  );
  @override
  late final GeneratedColumn<bool> isSeeded = GeneratedColumn<bool>(
    'is_seeded',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_seeded" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    danceStyle,
    notesJson,
    notesPlainText,
    iconKey,
    isSeeded,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'dance_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<DanceStep> instance, {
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
    if (data.containsKey('notes_json')) {
      context.handle(
        _notesJsonMeta,
        notesJson.isAcceptableOrUnknown(data['notes_json']!, _notesJsonMeta),
      );
    }
    if (data.containsKey('notes_plain_text')) {
      context.handle(
        _notesPlainTextMeta,
        notesPlainText.isAcceptableOrUnknown(
          data['notes_plain_text']!,
          _notesPlainTextMeta,
        ),
      );
    }
    if (data.containsKey('icon_key')) {
      context.handle(
        _iconKeyMeta,
        iconKey.isAcceptableOrUnknown(data['icon_key']!, _iconKeyMeta),
      );
    }
    if (data.containsKey('is_seeded')) {
      context.handle(
        _isSeededMeta,
        isSeeded.isAcceptableOrUnknown(data['is_seeded']!, _isSeededMeta),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  DanceStep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return DanceStep(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: $DanceStepsTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      danceStyle: $DanceStepsTable.$converterdanceStyle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dance_style'],
        )!,
      ),
      notesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_json'],
      )!,
      notesPlainText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_plain_text'],
      )!,
      iconKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}icon_key'],
      ),
      isSeeded: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_seeded'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $DanceStepsTable createAlias(String alias) {
    return $DanceStepsTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DanceCategory, String, String> $convertercategory =
      const EnumNameConverter<DanceCategory>(DanceCategory.values);
  static JsonTypeConverter2<DanceStyle, String, String> $converterdanceStyle =
      const EnumNameConverter<DanceStyle>(DanceStyle.values);
}

class DanceStep extends DataClass implements Insertable<DanceStep> {
  final int id;
  final String name;
  final DanceCategory category;
  final DanceStyle danceStyle;
  final String notesJson;
  final String notesPlainText;
  final String? iconKey;
  final bool isSeeded;
  final int createdAt;
  final int updatedAt;
  const DanceStep({
    required this.id,
    required this.name,
    required this.category,
    required this.danceStyle,
    required this.notesJson,
    required this.notesPlainText,
    this.iconKey,
    required this.isSeeded,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        $DanceStepsTable.$convertercategory.toSql(category),
      );
    }
    {
      map['dance_style'] = Variable<String>(
        $DanceStepsTable.$converterdanceStyle.toSql(danceStyle),
      );
    }
    map['notes_json'] = Variable<String>(notesJson);
    map['notes_plain_text'] = Variable<String>(notesPlainText);
    if (!nullToAbsent || iconKey != null) {
      map['icon_key'] = Variable<String>(iconKey);
    }
    map['is_seeded'] = Variable<bool>(isSeeded);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  DanceStepsCompanion toCompanion(bool nullToAbsent) {
    return DanceStepsCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      danceStyle: Value(danceStyle),
      notesJson: Value(notesJson),
      notesPlainText: Value(notesPlainText),
      iconKey: iconKey == null && nullToAbsent
          ? const Value.absent()
          : Value(iconKey),
      isSeeded: Value(isSeeded),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory DanceStep.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return DanceStep(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: $DanceStepsTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      danceStyle: $DanceStepsTable.$converterdanceStyle.fromJson(
        serializer.fromJson<String>(json['danceStyle']),
      ),
      notesJson: serializer.fromJson<String>(json['notesJson']),
      notesPlainText: serializer.fromJson<String>(json['notesPlainText']),
      iconKey: serializer.fromJson<String?>(json['iconKey']),
      isSeeded: serializer.fromJson<bool>(json['isSeeded']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(
        $DanceStepsTable.$convertercategory.toJson(category),
      ),
      'danceStyle': serializer.toJson<String>(
        $DanceStepsTable.$converterdanceStyle.toJson(danceStyle),
      ),
      'notesJson': serializer.toJson<String>(notesJson),
      'notesPlainText': serializer.toJson<String>(notesPlainText),
      'iconKey': serializer.toJson<String?>(iconKey),
      'isSeeded': serializer.toJson<bool>(isSeeded),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  DanceStep copyWith({
    int? id,
    String? name,
    DanceCategory? category,
    DanceStyle? danceStyle,
    String? notesJson,
    String? notesPlainText,
    Value<String?> iconKey = const Value.absent(),
    bool? isSeeded,
    int? createdAt,
    int? updatedAt,
  }) => DanceStep(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    danceStyle: danceStyle ?? this.danceStyle,
    notesJson: notesJson ?? this.notesJson,
    notesPlainText: notesPlainText ?? this.notesPlainText,
    iconKey: iconKey.present ? iconKey.value : this.iconKey,
    isSeeded: isSeeded ?? this.isSeeded,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  DanceStep copyWithCompanion(DanceStepsCompanion data) {
    return DanceStep(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      danceStyle: data.danceStyle.present
          ? data.danceStyle.value
          : this.danceStyle,
      notesJson: data.notesJson.present ? data.notesJson.value : this.notesJson,
      notesPlainText: data.notesPlainText.present
          ? data.notesPlainText.value
          : this.notesPlainText,
      iconKey: data.iconKey.present ? data.iconKey.value : this.iconKey,
      isSeeded: data.isSeeded.present ? data.isSeeded.value : this.isSeeded,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('DanceStep(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('danceStyle: $danceStyle, ')
          ..write('notesJson: $notesJson, ')
          ..write('notesPlainText: $notesPlainText, ')
          ..write('iconKey: $iconKey, ')
          ..write('isSeeded: $isSeeded, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    danceStyle,
    notesJson,
    notesPlainText,
    iconKey,
    isSeeded,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is DanceStep &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.danceStyle == this.danceStyle &&
          other.notesJson == this.notesJson &&
          other.notesPlainText == this.notesPlainText &&
          other.iconKey == this.iconKey &&
          other.isSeeded == this.isSeeded &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class DanceStepsCompanion extends UpdateCompanion<DanceStep> {
  final Value<int> id;
  final Value<String> name;
  final Value<DanceCategory> category;
  final Value<DanceStyle> danceStyle;
  final Value<String> notesJson;
  final Value<String> notesPlainText;
  final Value<String?> iconKey;
  final Value<bool> isSeeded;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const DanceStepsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.danceStyle = const Value.absent(),
    this.notesJson = const Value.absent(),
    this.notesPlainText = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.isSeeded = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  DanceStepsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DanceCategory category,
    required DanceStyle danceStyle,
    this.notesJson = const Value.absent(),
    this.notesPlainText = const Value.absent(),
    this.iconKey = const Value.absent(),
    this.isSeeded = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : name = Value(name),
       category = Value(category),
       danceStyle = Value(danceStyle),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<DanceStep> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? danceStyle,
    Expression<String>? notesJson,
    Expression<String>? notesPlainText,
    Expression<String>? iconKey,
    Expression<bool>? isSeeded,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (danceStyle != null) 'dance_style': danceStyle,
      if (notesJson != null) 'notes_json': notesJson,
      if (notesPlainText != null) 'notes_plain_text': notesPlainText,
      if (iconKey != null) 'icon_key': iconKey,
      if (isSeeded != null) 'is_seeded': isSeeded,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  DanceStepsCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DanceCategory>? category,
    Value<DanceStyle>? danceStyle,
    Value<String>? notesJson,
    Value<String>? notesPlainText,
    Value<String?>? iconKey,
    Value<bool>? isSeeded,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return DanceStepsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      danceStyle: danceStyle ?? this.danceStyle,
      notesJson: notesJson ?? this.notesJson,
      notesPlainText: notesPlainText ?? this.notesPlainText,
      iconKey: iconKey ?? this.iconKey,
      isSeeded: isSeeded ?? this.isSeeded,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (category.present) {
      map['category'] = Variable<String>(
        $DanceStepsTable.$convertercategory.toSql(category.value),
      );
    }
    if (danceStyle.present) {
      map['dance_style'] = Variable<String>(
        $DanceStepsTable.$converterdanceStyle.toSql(danceStyle.value),
      );
    }
    if (notesJson.present) {
      map['notes_json'] = Variable<String>(notesJson.value);
    }
    if (notesPlainText.present) {
      map['notes_plain_text'] = Variable<String>(notesPlainText.value);
    }
    if (iconKey.present) {
      map['icon_key'] = Variable<String>(iconKey.value);
    }
    if (isSeeded.present) {
      map['is_seeded'] = Variable<bool>(isSeeded.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DanceStepsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('danceStyle: $danceStyle, ')
          ..write('notesJson: $notesJson, ')
          ..write('notesPlainText: $notesPlainText, ')
          ..write('iconKey: $iconKey, ')
          ..write('isSeeded: $isSeeded, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $StepVideosTable extends StepVideos
    with TableInfo<$StepVideosTable, StepVideo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $StepVideosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _stepIdMeta = const VerificationMeta('stepId');
  @override
  late final GeneratedColumn<int> stepId = GeneratedColumn<int>(
    'step_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dance_steps (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _originalNameMeta = const VerificationMeta(
    'originalName',
  );
  @override
  late final GeneratedColumn<String> originalName = GeneratedColumn<String>(
    'original_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    stepId,
    relativePath,
    originalName,
    durationMs,
    sizeBytes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'step_videos';
  @override
  VerificationContext validateIntegrity(
    Insertable<StepVideo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('step_id')) {
      context.handle(
        _stepIdMeta,
        stepId.isAcceptableOrUnknown(data['step_id']!, _stepIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIdMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('original_name')) {
      context.handle(
        _originalNameMeta,
        originalName.isAcceptableOrUnknown(
          data['original_name']!,
          _originalNameMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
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
  StepVideo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return StepVideo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      stepId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      originalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_name'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $StepVideosTable createAlias(String alias) {
    return $StepVideosTable(attachedDatabase, alias);
  }
}

class StepVideo extends DataClass implements Insertable<StepVideo> {
  final int id;
  final int stepId;
  final String relativePath;
  final String? originalName;
  final int? durationMs;
  final int? sizeBytes;
  final int createdAt;
  const StepVideo({
    required this.id,
    required this.stepId,
    required this.relativePath,
    this.originalName,
    this.durationMs,
    this.sizeBytes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['step_id'] = Variable<int>(stepId);
    map['relative_path'] = Variable<String>(relativePath);
    if (!nullToAbsent || originalName != null) {
      map['original_name'] = Variable<String>(originalName);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  StepVideosCompanion toCompanion(bool nullToAbsent) {
    return StepVideosCompanion(
      id: Value(id),
      stepId: Value(stepId),
      relativePath: Value(relativePath),
      originalName: originalName == null && nullToAbsent
          ? const Value.absent()
          : Value(originalName),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      createdAt: Value(createdAt),
    );
  }

  factory StepVideo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return StepVideo(
      id: serializer.fromJson<int>(json['id']),
      stepId: serializer.fromJson<int>(json['stepId']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      originalName: serializer.fromJson<String?>(json['originalName']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'stepId': serializer.toJson<int>(stepId),
      'relativePath': serializer.toJson<String>(relativePath),
      'originalName': serializer.toJson<String?>(originalName),
      'durationMs': serializer.toJson<int?>(durationMs),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  StepVideo copyWith({
    int? id,
    int? stepId,
    String? relativePath,
    Value<String?> originalName = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> sizeBytes = const Value.absent(),
    int? createdAt,
  }) => StepVideo(
    id: id ?? this.id,
    stepId: stepId ?? this.stepId,
    relativePath: relativePath ?? this.relativePath,
    originalName: originalName.present ? originalName.value : this.originalName,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    createdAt: createdAt ?? this.createdAt,
  );
  StepVideo copyWithCompanion(StepVideosCompanion data) {
    return StepVideo(
      id: data.id.present ? data.id.value : this.id,
      stepId: data.stepId.present ? data.stepId.value : this.stepId,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      originalName: data.originalName.present
          ? data.originalName.value
          : this.originalName,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('StepVideo(')
          ..write('id: $id, ')
          ..write('stepId: $stepId, ')
          ..write('relativePath: $relativePath, ')
          ..write('originalName: $originalName, ')
          ..write('durationMs: $durationMs, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    stepId,
    relativePath,
    originalName,
    durationMs,
    sizeBytes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is StepVideo &&
          other.id == this.id &&
          other.stepId == this.stepId &&
          other.relativePath == this.relativePath &&
          other.originalName == this.originalName &&
          other.durationMs == this.durationMs &&
          other.sizeBytes == this.sizeBytes &&
          other.createdAt == this.createdAt);
}

class StepVideosCompanion extends UpdateCompanion<StepVideo> {
  final Value<int> id;
  final Value<int> stepId;
  final Value<String> relativePath;
  final Value<String?> originalName;
  final Value<int?> durationMs;
  final Value<int?> sizeBytes;
  final Value<int> createdAt;
  const StepVideosCompanion({
    this.id = const Value.absent(),
    this.stepId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.originalName = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  StepVideosCompanion.insert({
    this.id = const Value.absent(),
    required int stepId,
    required String relativePath,
    this.originalName = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required int createdAt,
  }) : stepId = Value(stepId),
       relativePath = Value(relativePath),
       createdAt = Value(createdAt);
  static Insertable<StepVideo> custom({
    Expression<int>? id,
    Expression<int>? stepId,
    Expression<String>? relativePath,
    Expression<String>? originalName,
    Expression<int>? durationMs,
    Expression<int>? sizeBytes,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (stepId != null) 'step_id': stepId,
      if (relativePath != null) 'relative_path': relativePath,
      if (originalName != null) 'original_name': originalName,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  StepVideosCompanion copyWith({
    Value<int>? id,
    Value<int>? stepId,
    Value<String>? relativePath,
    Value<String?>? originalName,
    Value<int?>? durationMs,
    Value<int?>? sizeBytes,
    Value<int>? createdAt,
  }) {
    return StepVideosCompanion(
      id: id ?? this.id,
      stepId: stepId ?? this.stepId,
      relativePath: relativePath ?? this.relativePath,
      originalName: originalName ?? this.originalName,
      durationMs: durationMs ?? this.durationMs,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (stepId.present) {
      map['step_id'] = Variable<int>(stepId.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (originalName.present) {
      map['original_name'] = Variable<String>(originalName.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('StepVideosCompanion(')
          ..write('id: $id, ')
          ..write('stepId: $stepId, ')
          ..write('relativePath: $relativePath, ')
          ..write('originalName: $originalName, ')
          ..write('durationMs: $durationMs, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ChoreographiesTable extends Choreographies
    with TableInfo<$ChoreographiesTable, Choreography> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChoreographiesTable(this.attachedDatabase, [this._alias]);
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
  late final GeneratedColumnWithTypeConverter<DanceCategory, String> category =
      GeneratedColumn<String>(
        'category',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DanceCategory>($ChoreographiesTable.$convertercategory);
  @override
  late final GeneratedColumnWithTypeConverter<DanceStyle, String> danceStyle =
      GeneratedColumn<String>(
        'dance_style',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: true,
      ).withConverter<DanceStyle>($ChoreographiesTable.$converterdanceStyle);
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _notesJsonMeta = const VerificationMeta(
    'notesJson',
  );
  @override
  late final GeneratedColumn<String> notesJson = GeneratedColumn<String>(
    'notes_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(defaultStepNotesJson),
  );
  static const VerificationMeta _notesPlainTextMeta = const VerificationMeta(
    'notesPlainText',
  );
  @override
  late final GeneratedColumn<String> notesPlainText = GeneratedColumn<String>(
    'notes_plain_text',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    category,
    danceStyle,
    sortOrder,
    notesJson,
    notesPlainText,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'choreographies';
  @override
  VerificationContext validateIntegrity(
    Insertable<Choreography> instance, {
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
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('notes_json')) {
      context.handle(
        _notesJsonMeta,
        notesJson.isAcceptableOrUnknown(data['notes_json']!, _notesJsonMeta),
      );
    }
    if (data.containsKey('notes_plain_text')) {
      context.handle(
        _notesPlainTextMeta,
        notesPlainText.isAcceptableOrUnknown(
          data['notes_plain_text']!,
          _notesPlainTextMeta,
        ),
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Choreography map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Choreography(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      category: $ChoreographiesTable.$convertercategory.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}category'],
        )!,
      ),
      danceStyle: $ChoreographiesTable.$converterdanceStyle.fromSql(
        attachedDatabase.typeMapping.read(
          DriftSqlType.string,
          data['${effectivePrefix}dance_style'],
        )!,
      ),
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      notesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_json'],
      )!,
      notesPlainText: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes_plain_text'],
      )!,
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $ChoreographiesTable createAlias(String alias) {
    return $ChoreographiesTable(attachedDatabase, alias);
  }

  static JsonTypeConverter2<DanceCategory, String, String> $convertercategory =
      const EnumNameConverter<DanceCategory>(DanceCategory.values);
  static JsonTypeConverter2<DanceStyle, String, String> $converterdanceStyle =
      const EnumNameConverter<DanceStyle>(DanceStyle.values);
}

class Choreography extends DataClass implements Insertable<Choreography> {
  final int id;
  final String name;
  final DanceCategory category;
  final DanceStyle danceStyle;
  final int sortOrder;
  final String notesJson;
  final String notesPlainText;
  final int createdAt;
  final int updatedAt;
  const Choreography({
    required this.id,
    required this.name,
    required this.category,
    required this.danceStyle,
    required this.sortOrder,
    required this.notesJson,
    required this.notesPlainText,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    {
      map['category'] = Variable<String>(
        $ChoreographiesTable.$convertercategory.toSql(category),
      );
    }
    {
      map['dance_style'] = Variable<String>(
        $ChoreographiesTable.$converterdanceStyle.toSql(danceStyle),
      );
    }
    map['sort_order'] = Variable<int>(sortOrder);
    map['notes_json'] = Variable<String>(notesJson);
    map['notes_plain_text'] = Variable<String>(notesPlainText);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ChoreographiesCompanion toCompanion(bool nullToAbsent) {
    return ChoreographiesCompanion(
      id: Value(id),
      name: Value(name),
      category: Value(category),
      danceStyle: Value(danceStyle),
      sortOrder: Value(sortOrder),
      notesJson: Value(notesJson),
      notesPlainText: Value(notesPlainText),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory Choreography.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Choreography(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      category: $ChoreographiesTable.$convertercategory.fromJson(
        serializer.fromJson<String>(json['category']),
      ),
      danceStyle: $ChoreographiesTable.$converterdanceStyle.fromJson(
        serializer.fromJson<String>(json['danceStyle']),
      ),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      notesJson: serializer.fromJson<String>(json['notesJson']),
      notesPlainText: serializer.fromJson<String>(json['notesPlainText']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
      'category': serializer.toJson<String>(
        $ChoreographiesTable.$convertercategory.toJson(category),
      ),
      'danceStyle': serializer.toJson<String>(
        $ChoreographiesTable.$converterdanceStyle.toJson(danceStyle),
      ),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'notesJson': serializer.toJson<String>(notesJson),
      'notesPlainText': serializer.toJson<String>(notesPlainText),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  Choreography copyWith({
    int? id,
    String? name,
    DanceCategory? category,
    DanceStyle? danceStyle,
    int? sortOrder,
    String? notesJson,
    String? notesPlainText,
    int? createdAt,
    int? updatedAt,
  }) => Choreography(
    id: id ?? this.id,
    name: name ?? this.name,
    category: category ?? this.category,
    danceStyle: danceStyle ?? this.danceStyle,
    sortOrder: sortOrder ?? this.sortOrder,
    notesJson: notesJson ?? this.notesJson,
    notesPlainText: notesPlainText ?? this.notesPlainText,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  Choreography copyWithCompanion(ChoreographiesCompanion data) {
    return Choreography(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      category: data.category.present ? data.category.value : this.category,
      danceStyle: data.danceStyle.present
          ? data.danceStyle.value
          : this.danceStyle,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      notesJson: data.notesJson.present ? data.notesJson.value : this.notesJson,
      notesPlainText: data.notesPlainText.present
          ? data.notesPlainText.value
          : this.notesPlainText,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Choreography(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('danceStyle: $danceStyle, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('notesJson: $notesJson, ')
          ..write('notesPlainText: $notesPlainText, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    name,
    category,
    danceStyle,
    sortOrder,
    notesJson,
    notesPlainText,
    createdAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Choreography &&
          other.id == this.id &&
          other.name == this.name &&
          other.category == this.category &&
          other.danceStyle == this.danceStyle &&
          other.sortOrder == this.sortOrder &&
          other.notesJson == this.notesJson &&
          other.notesPlainText == this.notesPlainText &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ChoreographiesCompanion extends UpdateCompanion<Choreography> {
  final Value<int> id;
  final Value<String> name;
  final Value<DanceCategory> category;
  final Value<DanceStyle> danceStyle;
  final Value<int> sortOrder;
  final Value<String> notesJson;
  final Value<String> notesPlainText;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  const ChoreographiesCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.category = const Value.absent(),
    this.danceStyle = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.notesJson = const Value.absent(),
    this.notesPlainText = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  ChoreographiesCompanion.insert({
    this.id = const Value.absent(),
    required String name,
    required DanceCategory category,
    required DanceStyle danceStyle,
    this.sortOrder = const Value.absent(),
    this.notesJson = const Value.absent(),
    this.notesPlainText = const Value.absent(),
    required int createdAt,
    required int updatedAt,
  }) : name = Value(name),
       category = Value(category),
       danceStyle = Value(danceStyle),
       createdAt = Value(createdAt),
       updatedAt = Value(updatedAt);
  static Insertable<Choreography> custom({
    Expression<int>? id,
    Expression<String>? name,
    Expression<String>? category,
    Expression<String>? danceStyle,
    Expression<int>? sortOrder,
    Expression<String>? notesJson,
    Expression<String>? notesPlainText,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (category != null) 'category': category,
      if (danceStyle != null) 'dance_style': danceStyle,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (notesJson != null) 'notes_json': notesJson,
      if (notesPlainText != null) 'notes_plain_text': notesPlainText,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  ChoreographiesCompanion copyWith({
    Value<int>? id,
    Value<String>? name,
    Value<DanceCategory>? category,
    Value<DanceStyle>? danceStyle,
    Value<int>? sortOrder,
    Value<String>? notesJson,
    Value<String>? notesPlainText,
    Value<int>? createdAt,
    Value<int>? updatedAt,
  }) {
    return ChoreographiesCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      category: category ?? this.category,
      danceStyle: danceStyle ?? this.danceStyle,
      sortOrder: sortOrder ?? this.sortOrder,
      notesJson: notesJson ?? this.notesJson,
      notesPlainText: notesPlainText ?? this.notesPlainText,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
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
    if (category.present) {
      map['category'] = Variable<String>(
        $ChoreographiesTable.$convertercategory.toSql(category.value),
      );
    }
    if (danceStyle.present) {
      map['dance_style'] = Variable<String>(
        $ChoreographiesTable.$converterdanceStyle.toSql(danceStyle.value),
      );
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (notesJson.present) {
      map['notes_json'] = Variable<String>(notesJson.value);
    }
    if (notesPlainText.present) {
      map['notes_plain_text'] = Variable<String>(notesPlainText.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChoreographiesCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('category: $category, ')
          ..write('danceStyle: $danceStyle, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('notesJson: $notesJson, ')
          ..write('notesPlainText: $notesPlainText, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }
}

class $ChoreographyVideosTable extends ChoreographyVideos
    with TableInfo<$ChoreographyVideosTable, ChoreographyVideo> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChoreographyVideosTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _choreographyIdMeta = const VerificationMeta(
    'choreographyId',
  );
  @override
  late final GeneratedColumn<int> choreographyId = GeneratedColumn<int>(
    'choreography_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES choreographies (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _relativePathMeta = const VerificationMeta(
    'relativePath',
  );
  @override
  late final GeneratedColumn<String> relativePath = GeneratedColumn<String>(
    'relative_path',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _originalNameMeta = const VerificationMeta(
    'originalName',
  );
  @override
  late final GeneratedColumn<String> originalName = GeneratedColumn<String>(
    'original_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMsMeta = const VerificationMeta(
    'durationMs',
  );
  @override
  late final GeneratedColumn<int> durationMs = GeneratedColumn<int>(
    'duration_ms',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sizeBytesMeta = const VerificationMeta(
    'sizeBytes',
  );
  @override
  late final GeneratedColumn<int> sizeBytes = GeneratedColumn<int>(
    'size_bytes',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _createdAtMeta = const VerificationMeta(
    'createdAt',
  );
  @override
  late final GeneratedColumn<int> createdAt = GeneratedColumn<int>(
    'created_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    choreographyId,
    relativePath,
    originalName,
    durationMs,
    sizeBytes,
    createdAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'choreography_videos';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChoreographyVideo> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('choreography_id')) {
      context.handle(
        _choreographyIdMeta,
        choreographyId.isAcceptableOrUnknown(
          data['choreography_id']!,
          _choreographyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_choreographyIdMeta);
    }
    if (data.containsKey('relative_path')) {
      context.handle(
        _relativePathMeta,
        relativePath.isAcceptableOrUnknown(
          data['relative_path']!,
          _relativePathMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_relativePathMeta);
    }
    if (data.containsKey('original_name')) {
      context.handle(
        _originalNameMeta,
        originalName.isAcceptableOrUnknown(
          data['original_name']!,
          _originalNameMeta,
        ),
      );
    }
    if (data.containsKey('duration_ms')) {
      context.handle(
        _durationMsMeta,
        durationMs.isAcceptableOrUnknown(data['duration_ms']!, _durationMsMeta),
      );
    }
    if (data.containsKey('size_bytes')) {
      context.handle(
        _sizeBytesMeta,
        sizeBytes.isAcceptableOrUnknown(data['size_bytes']!, _sizeBytesMeta),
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
  ChoreographyVideo map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChoreographyVideo(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      choreographyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}choreography_id'],
      )!,
      relativePath: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}relative_path'],
      )!,
      originalName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}original_name'],
      ),
      durationMs: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_ms'],
      ),
      sizeBytes: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}size_bytes'],
      ),
      createdAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at'],
      )!,
    );
  }

  @override
  $ChoreographyVideosTable createAlias(String alias) {
    return $ChoreographyVideosTable(attachedDatabase, alias);
  }
}

class ChoreographyVideo extends DataClass
    implements Insertable<ChoreographyVideo> {
  final int id;
  final int choreographyId;
  final String relativePath;
  final String? originalName;
  final int? durationMs;
  final int? sizeBytes;
  final int createdAt;
  const ChoreographyVideo({
    required this.id,
    required this.choreographyId,
    required this.relativePath,
    this.originalName,
    this.durationMs,
    this.sizeBytes,
    required this.createdAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['choreography_id'] = Variable<int>(choreographyId);
    map['relative_path'] = Variable<String>(relativePath);
    if (!nullToAbsent || originalName != null) {
      map['original_name'] = Variable<String>(originalName);
    }
    if (!nullToAbsent || durationMs != null) {
      map['duration_ms'] = Variable<int>(durationMs);
    }
    if (!nullToAbsent || sizeBytes != null) {
      map['size_bytes'] = Variable<int>(sizeBytes);
    }
    map['created_at'] = Variable<int>(createdAt);
    return map;
  }

  ChoreographyVideosCompanion toCompanion(bool nullToAbsent) {
    return ChoreographyVideosCompanion(
      id: Value(id),
      choreographyId: Value(choreographyId),
      relativePath: Value(relativePath),
      originalName: originalName == null && nullToAbsent
          ? const Value.absent()
          : Value(originalName),
      durationMs: durationMs == null && nullToAbsent
          ? const Value.absent()
          : Value(durationMs),
      sizeBytes: sizeBytes == null && nullToAbsent
          ? const Value.absent()
          : Value(sizeBytes),
      createdAt: Value(createdAt),
    );
  }

  factory ChoreographyVideo.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChoreographyVideo(
      id: serializer.fromJson<int>(json['id']),
      choreographyId: serializer.fromJson<int>(json['choreographyId']),
      relativePath: serializer.fromJson<String>(json['relativePath']),
      originalName: serializer.fromJson<String?>(json['originalName']),
      durationMs: serializer.fromJson<int?>(json['durationMs']),
      sizeBytes: serializer.fromJson<int?>(json['sizeBytes']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'choreographyId': serializer.toJson<int>(choreographyId),
      'relativePath': serializer.toJson<String>(relativePath),
      'originalName': serializer.toJson<String?>(originalName),
      'durationMs': serializer.toJson<int?>(durationMs),
      'sizeBytes': serializer.toJson<int?>(sizeBytes),
      'createdAt': serializer.toJson<int>(createdAt),
    };
  }

  ChoreographyVideo copyWith({
    int? id,
    int? choreographyId,
    String? relativePath,
    Value<String?> originalName = const Value.absent(),
    Value<int?> durationMs = const Value.absent(),
    Value<int?> sizeBytes = const Value.absent(),
    int? createdAt,
  }) => ChoreographyVideo(
    id: id ?? this.id,
    choreographyId: choreographyId ?? this.choreographyId,
    relativePath: relativePath ?? this.relativePath,
    originalName: originalName.present ? originalName.value : this.originalName,
    durationMs: durationMs.present ? durationMs.value : this.durationMs,
    sizeBytes: sizeBytes.present ? sizeBytes.value : this.sizeBytes,
    createdAt: createdAt ?? this.createdAt,
  );
  ChoreographyVideo copyWithCompanion(ChoreographyVideosCompanion data) {
    return ChoreographyVideo(
      id: data.id.present ? data.id.value : this.id,
      choreographyId: data.choreographyId.present
          ? data.choreographyId.value
          : this.choreographyId,
      relativePath: data.relativePath.present
          ? data.relativePath.value
          : this.relativePath,
      originalName: data.originalName.present
          ? data.originalName.value
          : this.originalName,
      durationMs: data.durationMs.present
          ? data.durationMs.value
          : this.durationMs,
      sizeBytes: data.sizeBytes.present ? data.sizeBytes.value : this.sizeBytes,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChoreographyVideo(')
          ..write('id: $id, ')
          ..write('choreographyId: $choreographyId, ')
          ..write('relativePath: $relativePath, ')
          ..write('originalName: $originalName, ')
          ..write('durationMs: $durationMs, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    choreographyId,
    relativePath,
    originalName,
    durationMs,
    sizeBytes,
    createdAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChoreographyVideo &&
          other.id == this.id &&
          other.choreographyId == this.choreographyId &&
          other.relativePath == this.relativePath &&
          other.originalName == this.originalName &&
          other.durationMs == this.durationMs &&
          other.sizeBytes == this.sizeBytes &&
          other.createdAt == this.createdAt);
}

class ChoreographyVideosCompanion extends UpdateCompanion<ChoreographyVideo> {
  final Value<int> id;
  final Value<int> choreographyId;
  final Value<String> relativePath;
  final Value<String?> originalName;
  final Value<int?> durationMs;
  final Value<int?> sizeBytes;
  final Value<int> createdAt;
  const ChoreographyVideosCompanion({
    this.id = const Value.absent(),
    this.choreographyId = const Value.absent(),
    this.relativePath = const Value.absent(),
    this.originalName = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    this.createdAt = const Value.absent(),
  });
  ChoreographyVideosCompanion.insert({
    this.id = const Value.absent(),
    required int choreographyId,
    required String relativePath,
    this.originalName = const Value.absent(),
    this.durationMs = const Value.absent(),
    this.sizeBytes = const Value.absent(),
    required int createdAt,
  }) : choreographyId = Value(choreographyId),
       relativePath = Value(relativePath),
       createdAt = Value(createdAt);
  static Insertable<ChoreographyVideo> custom({
    Expression<int>? id,
    Expression<int>? choreographyId,
    Expression<String>? relativePath,
    Expression<String>? originalName,
    Expression<int>? durationMs,
    Expression<int>? sizeBytes,
    Expression<int>? createdAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (choreographyId != null) 'choreography_id': choreographyId,
      if (relativePath != null) 'relative_path': relativePath,
      if (originalName != null) 'original_name': originalName,
      if (durationMs != null) 'duration_ms': durationMs,
      if (sizeBytes != null) 'size_bytes': sizeBytes,
      if (createdAt != null) 'created_at': createdAt,
    });
  }

  ChoreographyVideosCompanion copyWith({
    Value<int>? id,
    Value<int>? choreographyId,
    Value<String>? relativePath,
    Value<String?>? originalName,
    Value<int?>? durationMs,
    Value<int?>? sizeBytes,
    Value<int>? createdAt,
  }) {
    return ChoreographyVideosCompanion(
      id: id ?? this.id,
      choreographyId: choreographyId ?? this.choreographyId,
      relativePath: relativePath ?? this.relativePath,
      originalName: originalName ?? this.originalName,
      durationMs: durationMs ?? this.durationMs,
      sizeBytes: sizeBytes ?? this.sizeBytes,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (choreographyId.present) {
      map['choreography_id'] = Variable<int>(choreographyId.value);
    }
    if (relativePath.present) {
      map['relative_path'] = Variable<String>(relativePath.value);
    }
    if (originalName.present) {
      map['original_name'] = Variable<String>(originalName.value);
    }
    if (durationMs.present) {
      map['duration_ms'] = Variable<int>(durationMs.value);
    }
    if (sizeBytes.present) {
      map['size_bytes'] = Variable<int>(sizeBytes.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChoreographyVideosCompanion(')
          ..write('id: $id, ')
          ..write('choreographyId: $choreographyId, ')
          ..write('relativePath: $relativePath, ')
          ..write('originalName: $originalName, ')
          ..write('durationMs: $durationMs, ')
          ..write('sizeBytes: $sizeBytes, ')
          ..write('createdAt: $createdAt')
          ..write(')'))
        .toString();
  }
}

class $ChoreographyStepsTable extends ChoreographySteps
    with TableInfo<$ChoreographyStepsTable, ChoreographyStep> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ChoreographyStepsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _choreographyIdMeta = const VerificationMeta(
    'choreographyId',
  );
  @override
  late final GeneratedColumn<int> choreographyId = GeneratedColumn<int>(
    'choreography_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES choreographies (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _stepIdMeta = const VerificationMeta('stepId');
  @override
  late final GeneratedColumn<int> stepId = GeneratedColumn<int>(
    'step_id',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES dance_steps (id) ON DELETE CASCADE',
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
  @override
  List<GeneratedColumn> get $columns => [id, choreographyId, stepId, position];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'choreography_steps';
  @override
  VerificationContext validateIntegrity(
    Insertable<ChoreographyStep> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('choreography_id')) {
      context.handle(
        _choreographyIdMeta,
        choreographyId.isAcceptableOrUnknown(
          data['choreography_id']!,
          _choreographyIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_choreographyIdMeta);
    }
    if (data.containsKey('step_id')) {
      context.handle(
        _stepIdMeta,
        stepId.isAcceptableOrUnknown(data['step_id']!, _stepIdMeta),
      );
    } else if (isInserting) {
      context.missing(_stepIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ChoreographyStep map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ChoreographyStep(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      choreographyId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}choreography_id'],
      )!,
      stepId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}step_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
    );
  }

  @override
  $ChoreographyStepsTable createAlias(String alias) {
    return $ChoreographyStepsTable(attachedDatabase, alias);
  }
}

class ChoreographyStep extends DataClass
    implements Insertable<ChoreographyStep> {
  final int id;
  final int choreographyId;
  final int stepId;
  final int position;
  const ChoreographyStep({
    required this.id,
    required this.choreographyId,
    required this.stepId,
    required this.position,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['choreography_id'] = Variable<int>(choreographyId);
    map['step_id'] = Variable<int>(stepId);
    map['position'] = Variable<int>(position);
    return map;
  }

  ChoreographyStepsCompanion toCompanion(bool nullToAbsent) {
    return ChoreographyStepsCompanion(
      id: Value(id),
      choreographyId: Value(choreographyId),
      stepId: Value(stepId),
      position: Value(position),
    );
  }

  factory ChoreographyStep.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ChoreographyStep(
      id: serializer.fromJson<int>(json['id']),
      choreographyId: serializer.fromJson<int>(json['choreographyId']),
      stepId: serializer.fromJson<int>(json['stepId']),
      position: serializer.fromJson<int>(json['position']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'choreographyId': serializer.toJson<int>(choreographyId),
      'stepId': serializer.toJson<int>(stepId),
      'position': serializer.toJson<int>(position),
    };
  }

  ChoreographyStep copyWith({
    int? id,
    int? choreographyId,
    int? stepId,
    int? position,
  }) => ChoreographyStep(
    id: id ?? this.id,
    choreographyId: choreographyId ?? this.choreographyId,
    stepId: stepId ?? this.stepId,
    position: position ?? this.position,
  );
  ChoreographyStep copyWithCompanion(ChoreographyStepsCompanion data) {
    return ChoreographyStep(
      id: data.id.present ? data.id.value : this.id,
      choreographyId: data.choreographyId.present
          ? data.choreographyId.value
          : this.choreographyId,
      stepId: data.stepId.present ? data.stepId.value : this.stepId,
      position: data.position.present ? data.position.value : this.position,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ChoreographyStep(')
          ..write('id: $id, ')
          ..write('choreographyId: $choreographyId, ')
          ..write('stepId: $stepId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, choreographyId, stepId, position);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ChoreographyStep &&
          other.id == this.id &&
          other.choreographyId == this.choreographyId &&
          other.stepId == this.stepId &&
          other.position == this.position);
}

class ChoreographyStepsCompanion extends UpdateCompanion<ChoreographyStep> {
  final Value<int> id;
  final Value<int> choreographyId;
  final Value<int> stepId;
  final Value<int> position;
  const ChoreographyStepsCompanion({
    this.id = const Value.absent(),
    this.choreographyId = const Value.absent(),
    this.stepId = const Value.absent(),
    this.position = const Value.absent(),
  });
  ChoreographyStepsCompanion.insert({
    this.id = const Value.absent(),
    required int choreographyId,
    required int stepId,
    required int position,
  }) : choreographyId = Value(choreographyId),
       stepId = Value(stepId),
       position = Value(position);
  static Insertable<ChoreographyStep> custom({
    Expression<int>? id,
    Expression<int>? choreographyId,
    Expression<int>? stepId,
    Expression<int>? position,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (choreographyId != null) 'choreography_id': choreographyId,
      if (stepId != null) 'step_id': stepId,
      if (position != null) 'position': position,
    });
  }

  ChoreographyStepsCompanion copyWith({
    Value<int>? id,
    Value<int>? choreographyId,
    Value<int>? stepId,
    Value<int>? position,
  }) {
    return ChoreographyStepsCompanion(
      id: id ?? this.id,
      choreographyId: choreographyId ?? this.choreographyId,
      stepId: stepId ?? this.stepId,
      position: position ?? this.position,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (choreographyId.present) {
      map['choreography_id'] = Variable<int>(choreographyId.value);
    }
    if (stepId.present) {
      map['step_id'] = Variable<int>(stepId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ChoreographyStepsCompanion(')
          ..write('id: $id, ')
          ..write('choreographyId: $choreographyId, ')
          ..write('stepId: $stepId, ')
          ..write('position: $position')
          ..write(')'))
        .toString();
  }
}

class $KttMonthsTable extends KttMonths
    with TableInfo<$KttMonthsTable, KttMonth> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $KttMonthsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _yearMonthMeta = const VerificationMeta(
    'yearMonth',
  );
  @override
  late final GeneratedColumn<String> yearMonth = GeneratedColumn<String>(
    'year_month',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
  );
  static const VerificationMeta _basePricePlnMeta = const VerificationMeta(
    'basePricePln',
  );
  @override
  late final GeneratedColumn<int> basePricePln = GeneratedColumn<int>(
    'base_price_pln',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
    $customConstraints:
        'NOT NULL CHECK (base_price_pln >= 10 AND base_price_pln <= 500)',
  );
  static const VerificationMeta _checkInsMeta = const VerificationMeta(
    'checkIns',
  );
  @override
  late final GeneratedColumn<int> checkIns = GeneratedColumn<int>(
    'check_ins',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    $customConstraints: 'NOT NULL DEFAULT 0 CHECK (check_ins >= 0)',
    defaultValue: const CustomExpression('0'),
  );
  static const VerificationMeta _isPaidMeta = const VerificationMeta('isPaid');
  @override
  late final GeneratedColumn<bool> isPaid = GeneratedColumn<bool>(
    'is_paid',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_paid" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _paidAtMeta = const VerificationMeta('paidAt');
  @override
  late final GeneratedColumn<int> paidAt = GeneratedColumn<int>(
    'paid_at',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<int> updatedAt = GeneratedColumn<int>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    yearMonth,
    basePricePln,
    checkIns,
    isPaid,
    paidAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'ktt_months';
  @override
  VerificationContext validateIntegrity(
    Insertable<KttMonth> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('year_month')) {
      context.handle(
        _yearMonthMeta,
        yearMonth.isAcceptableOrUnknown(data['year_month']!, _yearMonthMeta),
      );
    } else if (isInserting) {
      context.missing(_yearMonthMeta);
    }
    if (data.containsKey('base_price_pln')) {
      context.handle(
        _basePricePlnMeta,
        basePricePln.isAcceptableOrUnknown(
          data['base_price_pln']!,
          _basePricePlnMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_basePricePlnMeta);
    }
    if (data.containsKey('check_ins')) {
      context.handle(
        _checkInsMeta,
        checkIns.isAcceptableOrUnknown(data['check_ins']!, _checkInsMeta),
      );
    }
    if (data.containsKey('is_paid')) {
      context.handle(
        _isPaidMeta,
        isPaid.isAcceptableOrUnknown(data['is_paid']!, _isPaidMeta),
      );
    }
    if (data.containsKey('paid_at')) {
      context.handle(
        _paidAtMeta,
        paidAt.isAcceptableOrUnknown(data['paid_at']!, _paidAtMeta),
      );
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
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  KttMonth map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return KttMonth(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      yearMonth: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}year_month'],
      )!,
      basePricePln: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}base_price_pln'],
      )!,
      checkIns: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}check_ins'],
      )!,
      isPaid: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_paid'],
      )!,
      paidAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}paid_at'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $KttMonthsTable createAlias(String alias) {
    return $KttMonthsTable(attachedDatabase, alias);
  }
}

class KttMonth extends DataClass implements Insertable<KttMonth> {
  final int id;
  final String yearMonth;
  final int basePricePln;
  final int checkIns;
  final bool isPaid;
  final int? paidAt;
  final int updatedAt;
  const KttMonth({
    required this.id,
    required this.yearMonth,
    required this.basePricePln,
    required this.checkIns,
    required this.isPaid,
    this.paidAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['year_month'] = Variable<String>(yearMonth);
    map['base_price_pln'] = Variable<int>(basePricePln);
    map['check_ins'] = Variable<int>(checkIns);
    map['is_paid'] = Variable<bool>(isPaid);
    if (!nullToAbsent || paidAt != null) {
      map['paid_at'] = Variable<int>(paidAt);
    }
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  KttMonthsCompanion toCompanion(bool nullToAbsent) {
    return KttMonthsCompanion(
      id: Value(id),
      yearMonth: Value(yearMonth),
      basePricePln: Value(basePricePln),
      checkIns: Value(checkIns),
      isPaid: Value(isPaid),
      paidAt: paidAt == null && nullToAbsent
          ? const Value.absent()
          : Value(paidAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory KttMonth.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return KttMonth(
      id: serializer.fromJson<int>(json['id']),
      yearMonth: serializer.fromJson<String>(json['yearMonth']),
      basePricePln: serializer.fromJson<int>(json['basePricePln']),
      checkIns: serializer.fromJson<int>(json['checkIns']),
      isPaid: serializer.fromJson<bool>(json['isPaid']),
      paidAt: serializer.fromJson<int?>(json['paidAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'yearMonth': serializer.toJson<String>(yearMonth),
      'basePricePln': serializer.toJson<int>(basePricePln),
      'checkIns': serializer.toJson<int>(checkIns),
      'isPaid': serializer.toJson<bool>(isPaid),
      'paidAt': serializer.toJson<int?>(paidAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  KttMonth copyWith({
    int? id,
    String? yearMonth,
    int? basePricePln,
    int? checkIns,
    bool? isPaid,
    Value<int?> paidAt = const Value.absent(),
    int? updatedAt,
  }) => KttMonth(
    id: id ?? this.id,
    yearMonth: yearMonth ?? this.yearMonth,
    basePricePln: basePricePln ?? this.basePricePln,
    checkIns: checkIns ?? this.checkIns,
    isPaid: isPaid ?? this.isPaid,
    paidAt: paidAt.present ? paidAt.value : this.paidAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  KttMonth copyWithCompanion(KttMonthsCompanion data) {
    return KttMonth(
      id: data.id.present ? data.id.value : this.id,
      yearMonth: data.yearMonth.present ? data.yearMonth.value : this.yearMonth,
      basePricePln: data.basePricePln.present
          ? data.basePricePln.value
          : this.basePricePln,
      checkIns: data.checkIns.present ? data.checkIns.value : this.checkIns,
      isPaid: data.isPaid.present ? data.isPaid.value : this.isPaid,
      paidAt: data.paidAt.present ? data.paidAt.value : this.paidAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('KttMonth(')
          ..write('id: $id, ')
          ..write('yearMonth: $yearMonth, ')
          ..write('basePricePln: $basePricePln, ')
          ..write('checkIns: $checkIns, ')
          ..write('isPaid: $isPaid, ')
          ..write('paidAt: $paidAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    yearMonth,
    basePricePln,
    checkIns,
    isPaid,
    paidAt,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is KttMonth &&
          other.id == this.id &&
          other.yearMonth == this.yearMonth &&
          other.basePricePln == this.basePricePln &&
          other.checkIns == this.checkIns &&
          other.isPaid == this.isPaid &&
          other.paidAt == this.paidAt &&
          other.updatedAt == this.updatedAt);
}

class KttMonthsCompanion extends UpdateCompanion<KttMonth> {
  final Value<int> id;
  final Value<String> yearMonth;
  final Value<int> basePricePln;
  final Value<int> checkIns;
  final Value<bool> isPaid;
  final Value<int?> paidAt;
  final Value<int> updatedAt;
  const KttMonthsCompanion({
    this.id = const Value.absent(),
    this.yearMonth = const Value.absent(),
    this.basePricePln = const Value.absent(),
    this.checkIns = const Value.absent(),
    this.isPaid = const Value.absent(),
    this.paidAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
  });
  KttMonthsCompanion.insert({
    this.id = const Value.absent(),
    required String yearMonth,
    required int basePricePln,
    this.checkIns = const Value.absent(),
    this.isPaid = const Value.absent(),
    this.paidAt = const Value.absent(),
    required int updatedAt,
  }) : yearMonth = Value(yearMonth),
       basePricePln = Value(basePricePln),
       updatedAt = Value(updatedAt);
  static Insertable<KttMonth> custom({
    Expression<int>? id,
    Expression<String>? yearMonth,
    Expression<int>? basePricePln,
    Expression<int>? checkIns,
    Expression<bool>? isPaid,
    Expression<int>? paidAt,
    Expression<int>? updatedAt,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (yearMonth != null) 'year_month': yearMonth,
      if (basePricePln != null) 'base_price_pln': basePricePln,
      if (checkIns != null) 'check_ins': checkIns,
      if (isPaid != null) 'is_paid': isPaid,
      if (paidAt != null) 'paid_at': paidAt,
      if (updatedAt != null) 'updated_at': updatedAt,
    });
  }

  KttMonthsCompanion copyWith({
    Value<int>? id,
    Value<String>? yearMonth,
    Value<int>? basePricePln,
    Value<int>? checkIns,
    Value<bool>? isPaid,
    Value<int?>? paidAt,
    Value<int>? updatedAt,
  }) {
    return KttMonthsCompanion(
      id: id ?? this.id,
      yearMonth: yearMonth ?? this.yearMonth,
      basePricePln: basePricePln ?? this.basePricePln,
      checkIns: checkIns ?? this.checkIns,
      isPaid: isPaid ?? this.isPaid,
      paidAt: paidAt ?? this.paidAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (yearMonth.present) {
      map['year_month'] = Variable<String>(yearMonth.value);
    }
    if (basePricePln.present) {
      map['base_price_pln'] = Variable<int>(basePricePln.value);
    }
    if (checkIns.present) {
      map['check_ins'] = Variable<int>(checkIns.value);
    }
    if (isPaid.present) {
      map['is_paid'] = Variable<bool>(isPaid.value);
    }
    if (paidAt.present) {
      map['paid_at'] = Variable<int>(paidAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('KttMonthsCompanion(')
          ..write('id: $id, ')
          ..write('yearMonth: $yearMonth, ')
          ..write('basePricePln: $basePricePln, ')
          ..write('checkIns: $checkIns, ')
          ..write('isPaid: $isPaid, ')
          ..write('paidAt: $paidAt, ')
          ..write('updatedAt: $updatedAt')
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
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSetting> instance, {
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
  AppSetting map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSetting(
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
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSetting extends DataClass implements Insertable<AppSetting> {
  final String key;
  final String value;
  const AppSetting({required this.key, required this.value});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(key: Value(key), value: Value(value));
  }

  factory AppSetting.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSetting(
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

  AppSetting copyWith({String? key, String? value}) =>
      AppSetting(key: key ?? this.key, value: value ?? this.value);
  AppSetting copyWithCompanion(AppSettingsCompanion data) {
    return AppSetting(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSetting(')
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
      (other is AppSetting &&
          other.key == this.key &&
          other.value == this.value);
}

class AppSettingsCompanion extends UpdateCompanion<AppSetting> {
  final Value<String> key;
  final Value<String> value;
  final Value<int> rowid;
  const AppSettingsCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    required String key,
    required String value,
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<AppSetting> custom({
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

  AppSettingsCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<int>? rowid,
  }) {
    return AppSettingsCompanion(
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
    return (StringBuffer('AppSettingsCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $DanceStepsTable danceSteps = $DanceStepsTable(this);
  late final $StepVideosTable stepVideos = $StepVideosTable(this);
  late final $ChoreographiesTable choreographies = $ChoreographiesTable(this);
  late final $ChoreographyVideosTable choreographyVideos =
      $ChoreographyVideosTable(this);
  late final $ChoreographyStepsTable choreographySteps =
      $ChoreographyStepsTable(this);
  late final $KttMonthsTable kttMonths = $KttMonthsTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final Index idxDanceStepsStyleName = Index(
    'idx_dance_steps_style_name',
    'CREATE INDEX idx_dance_steps_style_name ON dance_steps (dance_style, name)',
  );
  late final Index idxStepVideosStepId = Index(
    'idx_step_videos_step_id',
    'CREATE INDEX idx_step_videos_step_id ON step_videos (step_id)',
  );
  late final Index idxChoreographiesStyleSort = Index(
    'idx_choreographies_style_sort',
    'CREATE INDEX idx_choreographies_style_sort ON choreographies (dance_style, sort_order)',
  );
  late final Index idxChoreographyVideosChoreoId = Index(
    'idx_choreography_videos_choreo_id',
    'CREATE INDEX idx_choreography_videos_choreo_id ON choreography_videos (choreography_id)',
  );
  late final Index idxChoreographyStepsChoreoPos = Index(
    'idx_choreography_steps_choreo_pos',
    'CREATE INDEX idx_choreography_steps_choreo_pos ON choreography_steps (choreography_id, position)',
  );
  late final Index idxChoreographyStepsStepId = Index(
    'idx_choreography_steps_step_id',
    'CREATE INDEX idx_choreography_steps_step_id ON choreography_steps (step_id)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    danceSteps,
    stepVideos,
    choreographies,
    choreographyVideos,
    choreographySteps,
    kttMonths,
    appSettings,
    idxDanceStepsStyleName,
    idxStepVideosStepId,
    idxChoreographiesStyleSort,
    idxChoreographyVideosChoreoId,
    idxChoreographyStepsChoreoPos,
    idxChoreographyStepsStepId,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dance_steps',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('step_videos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'choreographies',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('choreography_videos', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'choreographies',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('choreography_steps', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'dance_steps',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('choreography_steps', kind: UpdateKind.delete)],
    ),
  ]);
}

typedef $$DanceStepsTableCreateCompanionBuilder =
    DanceStepsCompanion Function({
      Value<int> id,
      required String name,
      required DanceCategory category,
      required DanceStyle danceStyle,
      Value<String> notesJson,
      Value<String> notesPlainText,
      Value<String?> iconKey,
      Value<bool> isSeeded,
      required int createdAt,
      required int updatedAt,
    });
typedef $$DanceStepsTableUpdateCompanionBuilder =
    DanceStepsCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DanceCategory> category,
      Value<DanceStyle> danceStyle,
      Value<String> notesJson,
      Value<String> notesPlainText,
      Value<String?> iconKey,
      Value<bool> isSeeded,
      Value<int> createdAt,
      Value<int> updatedAt,
    });

final class $$DanceStepsTableReferences
    extends BaseReferences<_$AppDatabase, $DanceStepsTable, DanceStep> {
  $$DanceStepsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$StepVideosTable, List<StepVideo>>
  _stepVideosRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.stepVideos,
    aliasName: $_aliasNameGenerator(db.danceSteps.id, db.stepVideos.stepId),
  );

  $$StepVideosTableProcessedTableManager get stepVideosRefs {
    final manager = $$StepVideosTableTableManager(
      $_db,
      $_db.stepVideos,
    ).filter((f) => f.stepId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_stepVideosRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChoreographyStepsTable, List<ChoreographyStep>>
  _choreographyStepsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.choreographySteps,
        aliasName: $_aliasNameGenerator(
          db.danceSteps.id,
          db.choreographySteps.stepId,
        ),
      );

  $$ChoreographyStepsTableProcessedTableManager get choreographyStepsRefs {
    final manager = $$ChoreographyStepsTableTableManager(
      $_db,
      $_db.choreographySteps,
    ).filter((f) => f.stepId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _choreographyStepsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$DanceStepsTableFilterComposer
    extends Composer<_$AppDatabase, $DanceStepsTable> {
  $$DanceStepsTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DanceCategory, DanceCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DanceStyle, DanceStyle, String>
  get danceStyle => $composableBuilder(
    column: $table.danceStyle,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<String> get notesJson => $composableBuilder(
    column: $table.notesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notesPlainText => $composableBuilder(
    column: $table.notesPlainText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isSeeded => $composableBuilder(
    column: $table.isSeeded,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> stepVideosRefs(
    Expression<bool> Function($$StepVideosTableFilterComposer f) f,
  ) {
    final $$StepVideosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stepVideos,
      getReferencedColumn: (t) => t.stepId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StepVideosTableFilterComposer(
            $db: $db,
            $table: $db.stepVideos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> choreographyStepsRefs(
    Expression<bool> Function($$ChoreographyStepsTableFilterComposer f) f,
  ) {
    final $$ChoreographyStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.choreographySteps,
      getReferencedColumn: (t) => t.stepId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographyStepsTableFilterComposer(
            $db: $db,
            $table: $db.choreographySteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$DanceStepsTableOrderingComposer
    extends Composer<_$AppDatabase, $DanceStepsTable> {
  $$DanceStepsTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get danceStyle => $composableBuilder(
    column: $table.danceStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesJson => $composableBuilder(
    column: $table.notesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesPlainText => $composableBuilder(
    column: $table.notesPlainText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get iconKey => $composableBuilder(
    column: $table.iconKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isSeeded => $composableBuilder(
    column: $table.isSeeded,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$DanceStepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $DanceStepsTable> {
  $$DanceStepsTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<DanceCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DanceStyle, String> get danceStyle =>
      $composableBuilder(
        column: $table.danceStyle,
        builder: (column) => column,
      );

  GeneratedColumn<String> get notesJson =>
      $composableBuilder(column: $table.notesJson, builder: (column) => column);

  GeneratedColumn<String> get notesPlainText => $composableBuilder(
    column: $table.notesPlainText,
    builder: (column) => column,
  );

  GeneratedColumn<String> get iconKey =>
      $composableBuilder(column: $table.iconKey, builder: (column) => column);

  GeneratedColumn<bool> get isSeeded =>
      $composableBuilder(column: $table.isSeeded, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> stepVideosRefs<T extends Object>(
    Expression<T> Function($$StepVideosTableAnnotationComposer a) f,
  ) {
    final $$StepVideosTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.stepVideos,
      getReferencedColumn: (t) => t.stepId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$StepVideosTableAnnotationComposer(
            $db: $db,
            $table: $db.stepVideos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<T> choreographyStepsRefs<T extends Object>(
    Expression<T> Function($$ChoreographyStepsTableAnnotationComposer a) f,
  ) {
    final $$ChoreographyStepsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.choreographySteps,
          getReferencedColumn: (t) => t.stepId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChoreographyStepsTableAnnotationComposer(
                $db: $db,
                $table: $db.choreographySteps,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$DanceStepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $DanceStepsTable,
          DanceStep,
          $$DanceStepsTableFilterComposer,
          $$DanceStepsTableOrderingComposer,
          $$DanceStepsTableAnnotationComposer,
          $$DanceStepsTableCreateCompanionBuilder,
          $$DanceStepsTableUpdateCompanionBuilder,
          (DanceStep, $$DanceStepsTableReferences),
          DanceStep,
          PrefetchHooks Function({
            bool stepVideosRefs,
            bool choreographyStepsRefs,
          })
        > {
  $$DanceStepsTableTableManager(_$AppDatabase db, $DanceStepsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DanceStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DanceStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DanceStepsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DanceCategory> category = const Value.absent(),
                Value<DanceStyle> danceStyle = const Value.absent(),
                Value<String> notesJson = const Value.absent(),
                Value<String> notesPlainText = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<bool> isSeeded = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => DanceStepsCompanion(
                id: id,
                name: name,
                category: category,
                danceStyle: danceStyle,
                notesJson: notesJson,
                notesPlainText: notesPlainText,
                iconKey: iconKey,
                isSeeded: isSeeded,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DanceCategory category,
                required DanceStyle danceStyle,
                Value<String> notesJson = const Value.absent(),
                Value<String> notesPlainText = const Value.absent(),
                Value<String?> iconKey = const Value.absent(),
                Value<bool> isSeeded = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => DanceStepsCompanion.insert(
                id: id,
                name: name,
                category: category,
                danceStyle: danceStyle,
                notesJson: notesJson,
                notesPlainText: notesPlainText,
                iconKey: iconKey,
                isSeeded: isSeeded,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$DanceStepsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({stepVideosRefs = false, choreographyStepsRefs = false}) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (stepVideosRefs) db.stepVideos,
                    if (choreographyStepsRefs) db.choreographySteps,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (stepVideosRefs)
                        await $_getPrefetchedData<
                          DanceStep,
                          $DanceStepsTable,
                          StepVideo
                        >(
                          currentTable: table,
                          referencedTable: $$DanceStepsTableReferences
                              ._stepVideosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DanceStepsTableReferences(
                                db,
                                table,
                                p0,
                              ).stepVideosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.stepId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (choreographyStepsRefs)
                        await $_getPrefetchedData<
                          DanceStep,
                          $DanceStepsTable,
                          ChoreographyStep
                        >(
                          currentTable: table,
                          referencedTable: $$DanceStepsTableReferences
                              ._choreographyStepsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$DanceStepsTableReferences(
                                db,
                                table,
                                p0,
                              ).choreographyStepsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.stepId == item.id,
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

typedef $$DanceStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $DanceStepsTable,
      DanceStep,
      $$DanceStepsTableFilterComposer,
      $$DanceStepsTableOrderingComposer,
      $$DanceStepsTableAnnotationComposer,
      $$DanceStepsTableCreateCompanionBuilder,
      $$DanceStepsTableUpdateCompanionBuilder,
      (DanceStep, $$DanceStepsTableReferences),
      DanceStep,
      PrefetchHooks Function({bool stepVideosRefs, bool choreographyStepsRefs})
    >;
typedef $$StepVideosTableCreateCompanionBuilder =
    StepVideosCompanion Function({
      Value<int> id,
      required int stepId,
      required String relativePath,
      Value<String?> originalName,
      Value<int?> durationMs,
      Value<int?> sizeBytes,
      required int createdAt,
    });
typedef $$StepVideosTableUpdateCompanionBuilder =
    StepVideosCompanion Function({
      Value<int> id,
      Value<int> stepId,
      Value<String> relativePath,
      Value<String?> originalName,
      Value<int?> durationMs,
      Value<int?> sizeBytes,
      Value<int> createdAt,
    });

final class $$StepVideosTableReferences
    extends BaseReferences<_$AppDatabase, $StepVideosTable, StepVideo> {
  $$StepVideosTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $DanceStepsTable _stepIdTable(_$AppDatabase db) =>
      db.danceSteps.createAlias(
        $_aliasNameGenerator(db.stepVideos.stepId, db.danceSteps.id),
      );

  $$DanceStepsTableProcessedTableManager get stepId {
    final $_column = $_itemColumn<int>('step_id')!;

    final manager = $$DanceStepsTableTableManager(
      $_db,
      $_db.danceSteps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_stepIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$StepVideosTableFilterComposer
    extends Composer<_$AppDatabase, $StepVideosTable> {
  $$StepVideosTableFilterComposer({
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

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$DanceStepsTableFilterComposer get stepId {
    final $$DanceStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.danceSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DanceStepsTableFilterComposer(
            $db: $db,
            $table: $db.danceSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StepVideosTableOrderingComposer
    extends Composer<_$AppDatabase, $StepVideosTable> {
  $$StepVideosTableOrderingComposer({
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

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$DanceStepsTableOrderingComposer get stepId {
    final $$DanceStepsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.danceSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DanceStepsTableOrderingComposer(
            $db: $db,
            $table: $db.danceSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StepVideosTableAnnotationComposer
    extends Composer<_$AppDatabase, $StepVideosTable> {
  $$StepVideosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$DanceStepsTableAnnotationComposer get stepId {
    final $$DanceStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.danceSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DanceStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.danceSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$StepVideosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $StepVideosTable,
          StepVideo,
          $$StepVideosTableFilterComposer,
          $$StepVideosTableOrderingComposer,
          $$StepVideosTableAnnotationComposer,
          $$StepVideosTableCreateCompanionBuilder,
          $$StepVideosTableUpdateCompanionBuilder,
          (StepVideo, $$StepVideosTableReferences),
          StepVideo,
          PrefetchHooks Function({bool stepId})
        > {
  $$StepVideosTableTableManager(_$AppDatabase db, $StepVideosTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$StepVideosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$StepVideosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$StepVideosTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> stepId = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<String?> originalName = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => StepVideosCompanion(
                id: id,
                stepId: stepId,
                relativePath: relativePath,
                originalName: originalName,
                durationMs: durationMs,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int stepId,
                required String relativePath,
                Value<String?> originalName = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                required int createdAt,
              }) => StepVideosCompanion.insert(
                id: id,
                stepId: stepId,
                relativePath: relativePath,
                originalName: originalName,
                durationMs: durationMs,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$StepVideosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({stepId = false}) {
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
                    if (stepId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.stepId,
                                referencedTable: $$StepVideosTableReferences
                                    ._stepIdTable(db),
                                referencedColumn: $$StepVideosTableReferences
                                    ._stepIdTable(db)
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

typedef $$StepVideosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $StepVideosTable,
      StepVideo,
      $$StepVideosTableFilterComposer,
      $$StepVideosTableOrderingComposer,
      $$StepVideosTableAnnotationComposer,
      $$StepVideosTableCreateCompanionBuilder,
      $$StepVideosTableUpdateCompanionBuilder,
      (StepVideo, $$StepVideosTableReferences),
      StepVideo,
      PrefetchHooks Function({bool stepId})
    >;
typedef $$ChoreographiesTableCreateCompanionBuilder =
    ChoreographiesCompanion Function({
      Value<int> id,
      required String name,
      required DanceCategory category,
      required DanceStyle danceStyle,
      Value<int> sortOrder,
      Value<String> notesJson,
      Value<String> notesPlainText,
      required int createdAt,
      required int updatedAt,
    });
typedef $$ChoreographiesTableUpdateCompanionBuilder =
    ChoreographiesCompanion Function({
      Value<int> id,
      Value<String> name,
      Value<DanceCategory> category,
      Value<DanceStyle> danceStyle,
      Value<int> sortOrder,
      Value<String> notesJson,
      Value<String> notesPlainText,
      Value<int> createdAt,
      Value<int> updatedAt,
    });

final class $$ChoreographiesTableReferences
    extends BaseReferences<_$AppDatabase, $ChoreographiesTable, Choreography> {
  $$ChoreographiesTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static MultiTypedResultKey<$ChoreographyVideosTable, List<ChoreographyVideo>>
  _choreographyVideosRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.choreographyVideos,
        aliasName: $_aliasNameGenerator(
          db.choreographies.id,
          db.choreographyVideos.choreographyId,
        ),
      );

  $$ChoreographyVideosTableProcessedTableManager get choreographyVideosRefs {
    final manager = $$ChoreographyVideosTableTableManager(
      $_db,
      $_db.choreographyVideos,
    ).filter((f) => f.choreographyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _choreographyVideosRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }

  static MultiTypedResultKey<$ChoreographyStepsTable, List<ChoreographyStep>>
  _choreographyStepsRefsTable(_$AppDatabase db) =>
      MultiTypedResultKey.fromTable(
        db.choreographySteps,
        aliasName: $_aliasNameGenerator(
          db.choreographies.id,
          db.choreographySteps.choreographyId,
        ),
      );

  $$ChoreographyStepsTableProcessedTableManager get choreographyStepsRefs {
    final manager = $$ChoreographyStepsTableTableManager(
      $_db,
      $_db.choreographySteps,
    ).filter((f) => f.choreographyId.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(
      _choreographyStepsRefsTable($_db),
    );
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$ChoreographiesTableFilterComposer
    extends Composer<_$AppDatabase, $ChoreographiesTable> {
  $$ChoreographiesTableFilterComposer({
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

  ColumnWithTypeConverterFilters<DanceCategory, DanceCategory, String>
  get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnWithTypeConverterFilters<DanceStyle, DanceStyle, String>
  get danceStyle => $composableBuilder(
    column: $table.danceStyle,
    builder: (column) => ColumnWithTypeConverterFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notesJson => $composableBuilder(
    column: $table.notesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notesPlainText => $composableBuilder(
    column: $table.notesPlainText,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> choreographyVideosRefs(
    Expression<bool> Function($$ChoreographyVideosTableFilterComposer f) f,
  ) {
    final $$ChoreographyVideosTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.choreographyVideos,
      getReferencedColumn: (t) => t.choreographyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographyVideosTableFilterComposer(
            $db: $db,
            $table: $db.choreographyVideos,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }

  Expression<bool> choreographyStepsRefs(
    Expression<bool> Function($$ChoreographyStepsTableFilterComposer f) f,
  ) {
    final $$ChoreographyStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.choreographySteps,
      getReferencedColumn: (t) => t.choreographyId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographyStepsTableFilterComposer(
            $db: $db,
            $table: $db.choreographySteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$ChoreographiesTableOrderingComposer
    extends Composer<_$AppDatabase, $ChoreographiesTable> {
  $$ChoreographiesTableOrderingComposer({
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

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get danceStyle => $composableBuilder(
    column: $table.danceStyle,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesJson => $composableBuilder(
    column: $table.notesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notesPlainText => $composableBuilder(
    column: $table.notesPlainText,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ChoreographiesTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChoreographiesTable> {
  $$ChoreographiesTableAnnotationComposer({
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

  GeneratedColumnWithTypeConverter<DanceCategory, String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumnWithTypeConverter<DanceStyle, String> get danceStyle =>
      $composableBuilder(
        column: $table.danceStyle,
        builder: (column) => column,
      );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<String> get notesJson =>
      $composableBuilder(column: $table.notesJson, builder: (column) => column);

  GeneratedColumn<String> get notesPlainText => $composableBuilder(
    column: $table.notesPlainText,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  Expression<T> choreographyVideosRefs<T extends Object>(
    Expression<T> Function($$ChoreographyVideosTableAnnotationComposer a) f,
  ) {
    final $$ChoreographyVideosTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.choreographyVideos,
          getReferencedColumn: (t) => t.choreographyId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChoreographyVideosTableAnnotationComposer(
                $db: $db,
                $table: $db.choreographyVideos,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }

  Expression<T> choreographyStepsRefs<T extends Object>(
    Expression<T> Function($$ChoreographyStepsTableAnnotationComposer a) f,
  ) {
    final $$ChoreographyStepsTableAnnotationComposer composer =
        $composerBuilder(
          composer: this,
          getCurrentColumn: (t) => t.id,
          referencedTable: $db.choreographySteps,
          getReferencedColumn: (t) => t.choreographyId,
          builder:
              (
                joinBuilder, {
                $addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer,
              }) => $$ChoreographyStepsTableAnnotationComposer(
                $db: $db,
                $table: $db.choreographySteps,
                $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
                joinBuilder: joinBuilder,
                $removeJoinBuilderFromRootComposer:
                    $removeJoinBuilderFromRootComposer,
              ),
        );
    return f(composer);
  }
}

class $$ChoreographiesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChoreographiesTable,
          Choreography,
          $$ChoreographiesTableFilterComposer,
          $$ChoreographiesTableOrderingComposer,
          $$ChoreographiesTableAnnotationComposer,
          $$ChoreographiesTableCreateCompanionBuilder,
          $$ChoreographiesTableUpdateCompanionBuilder,
          (Choreography, $$ChoreographiesTableReferences),
          Choreography,
          PrefetchHooks Function({
            bool choreographyVideosRefs,
            bool choreographyStepsRefs,
          })
        > {
  $$ChoreographiesTableTableManager(
    _$AppDatabase db,
    $ChoreographiesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChoreographiesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChoreographiesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChoreographiesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<DanceCategory> category = const Value.absent(),
                Value<DanceStyle> danceStyle = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<String> notesJson = const Value.absent(),
                Value<String> notesPlainText = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => ChoreographiesCompanion(
                id: id,
                name: name,
                category: category,
                danceStyle: danceStyle,
                sortOrder: sortOrder,
                notesJson: notesJson,
                notesPlainText: notesPlainText,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String name,
                required DanceCategory category,
                required DanceStyle danceStyle,
                Value<int> sortOrder = const Value.absent(),
                Value<String> notesJson = const Value.absent(),
                Value<String> notesPlainText = const Value.absent(),
                required int createdAt,
                required int updatedAt,
              }) => ChoreographiesCompanion.insert(
                id: id,
                name: name,
                category: category,
                danceStyle: danceStyle,
                sortOrder: sortOrder,
                notesJson: notesJson,
                notesPlainText: notesPlainText,
                createdAt: createdAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChoreographiesTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback:
              ({
                choreographyVideosRefs = false,
                choreographyStepsRefs = false,
              }) {
                return PrefetchHooks(
                  db: db,
                  explicitlyWatchedTables: [
                    if (choreographyVideosRefs) db.choreographyVideos,
                    if (choreographyStepsRefs) db.choreographySteps,
                  ],
                  addJoins: null,
                  getPrefetchedDataCallback: (items) async {
                    return [
                      if (choreographyVideosRefs)
                        await $_getPrefetchedData<
                          Choreography,
                          $ChoreographiesTable,
                          ChoreographyVideo
                        >(
                          currentTable: table,
                          referencedTable: $$ChoreographiesTableReferences
                              ._choreographyVideosRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChoreographiesTableReferences(
                                db,
                                table,
                                p0,
                              ).choreographyVideosRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.choreographyId == item.id,
                              ),
                          typedResults: items,
                        ),
                      if (choreographyStepsRefs)
                        await $_getPrefetchedData<
                          Choreography,
                          $ChoreographiesTable,
                          ChoreographyStep
                        >(
                          currentTable: table,
                          referencedTable: $$ChoreographiesTableReferences
                              ._choreographyStepsRefsTable(db),
                          managerFromTypedResult: (p0) =>
                              $$ChoreographiesTableReferences(
                                db,
                                table,
                                p0,
                              ).choreographyStepsRefs,
                          referencedItemsForCurrentItem:
                              (item, referencedItems) => referencedItems.where(
                                (e) => e.choreographyId == item.id,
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

typedef $$ChoreographiesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChoreographiesTable,
      Choreography,
      $$ChoreographiesTableFilterComposer,
      $$ChoreographiesTableOrderingComposer,
      $$ChoreographiesTableAnnotationComposer,
      $$ChoreographiesTableCreateCompanionBuilder,
      $$ChoreographiesTableUpdateCompanionBuilder,
      (Choreography, $$ChoreographiesTableReferences),
      Choreography,
      PrefetchHooks Function({
        bool choreographyVideosRefs,
        bool choreographyStepsRefs,
      })
    >;
typedef $$ChoreographyVideosTableCreateCompanionBuilder =
    ChoreographyVideosCompanion Function({
      Value<int> id,
      required int choreographyId,
      required String relativePath,
      Value<String?> originalName,
      Value<int?> durationMs,
      Value<int?> sizeBytes,
      required int createdAt,
    });
typedef $$ChoreographyVideosTableUpdateCompanionBuilder =
    ChoreographyVideosCompanion Function({
      Value<int> id,
      Value<int> choreographyId,
      Value<String> relativePath,
      Value<String?> originalName,
      Value<int?> durationMs,
      Value<int?> sizeBytes,
      Value<int> createdAt,
    });

final class $$ChoreographyVideosTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ChoreographyVideosTable,
          ChoreographyVideo
        > {
  $$ChoreographyVideosTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChoreographiesTable _choreographyIdTable(_$AppDatabase db) =>
      db.choreographies.createAlias(
        $_aliasNameGenerator(
          db.choreographyVideos.choreographyId,
          db.choreographies.id,
        ),
      );

  $$ChoreographiesTableProcessedTableManager get choreographyId {
    final $_column = $_itemColumn<int>('choreography_id')!;

    final manager = $$ChoreographiesTableTableManager(
      $_db,
      $_db.choreographies,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_choreographyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChoreographyVideosTableFilterComposer
    extends Composer<_$AppDatabase, $ChoreographyVideosTable> {
  $$ChoreographyVideosTableFilterComposer({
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

  ColumnFilters<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnFilters(column),
  );

  $$ChoreographiesTableFilterComposer get choreographyId {
    final $$ChoreographiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.choreographyId,
      referencedTable: $db.choreographies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographiesTableFilterComposer(
            $db: $db,
            $table: $db.choreographies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChoreographyVideosTableOrderingComposer
    extends Composer<_$AppDatabase, $ChoreographyVideosTable> {
  $$ChoreographyVideosTableOrderingComposer({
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

  ColumnOrderings<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sizeBytes => $composableBuilder(
    column: $table.sizeBytes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAt => $composableBuilder(
    column: $table.createdAt,
    builder: (column) => ColumnOrderings(column),
  );

  $$ChoreographiesTableOrderingComposer get choreographyId {
    final $$ChoreographiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.choreographyId,
      referencedTable: $db.choreographies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographiesTableOrderingComposer(
            $db: $db,
            $table: $db.choreographies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChoreographyVideosTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChoreographyVideosTable> {
  $$ChoreographyVideosTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get relativePath => $composableBuilder(
    column: $table.relativePath,
    builder: (column) => column,
  );

  GeneratedColumn<String> get originalName => $composableBuilder(
    column: $table.originalName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMs => $composableBuilder(
    column: $table.durationMs,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sizeBytes =>
      $composableBuilder(column: $table.sizeBytes, builder: (column) => column);

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  $$ChoreographiesTableAnnotationComposer get choreographyId {
    final $$ChoreographiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.choreographyId,
      referencedTable: $db.choreographies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographiesTableAnnotationComposer(
            $db: $db,
            $table: $db.choreographies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChoreographyVideosTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChoreographyVideosTable,
          ChoreographyVideo,
          $$ChoreographyVideosTableFilterComposer,
          $$ChoreographyVideosTableOrderingComposer,
          $$ChoreographyVideosTableAnnotationComposer,
          $$ChoreographyVideosTableCreateCompanionBuilder,
          $$ChoreographyVideosTableUpdateCompanionBuilder,
          (ChoreographyVideo, $$ChoreographyVideosTableReferences),
          ChoreographyVideo,
          PrefetchHooks Function({bool choreographyId})
        > {
  $$ChoreographyVideosTableTableManager(
    _$AppDatabase db,
    $ChoreographyVideosTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChoreographyVideosTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChoreographyVideosTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChoreographyVideosTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> choreographyId = const Value.absent(),
                Value<String> relativePath = const Value.absent(),
                Value<String?> originalName = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
              }) => ChoreographyVideosCompanion(
                id: id,
                choreographyId: choreographyId,
                relativePath: relativePath,
                originalName: originalName,
                durationMs: durationMs,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int choreographyId,
                required String relativePath,
                Value<String?> originalName = const Value.absent(),
                Value<int?> durationMs = const Value.absent(),
                Value<int?> sizeBytes = const Value.absent(),
                required int createdAt,
              }) => ChoreographyVideosCompanion.insert(
                id: id,
                choreographyId: choreographyId,
                relativePath: relativePath,
                originalName: originalName,
                durationMs: durationMs,
                sizeBytes: sizeBytes,
                createdAt: createdAt,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChoreographyVideosTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({choreographyId = false}) {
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
                    if (choreographyId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.choreographyId,
                                referencedTable:
                                    $$ChoreographyVideosTableReferences
                                        ._choreographyIdTable(db),
                                referencedColumn:
                                    $$ChoreographyVideosTableReferences
                                        ._choreographyIdTable(db)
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

typedef $$ChoreographyVideosTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChoreographyVideosTable,
      ChoreographyVideo,
      $$ChoreographyVideosTableFilterComposer,
      $$ChoreographyVideosTableOrderingComposer,
      $$ChoreographyVideosTableAnnotationComposer,
      $$ChoreographyVideosTableCreateCompanionBuilder,
      $$ChoreographyVideosTableUpdateCompanionBuilder,
      (ChoreographyVideo, $$ChoreographyVideosTableReferences),
      ChoreographyVideo,
      PrefetchHooks Function({bool choreographyId})
    >;
typedef $$ChoreographyStepsTableCreateCompanionBuilder =
    ChoreographyStepsCompanion Function({
      Value<int> id,
      required int choreographyId,
      required int stepId,
      required int position,
    });
typedef $$ChoreographyStepsTableUpdateCompanionBuilder =
    ChoreographyStepsCompanion Function({
      Value<int> id,
      Value<int> choreographyId,
      Value<int> stepId,
      Value<int> position,
    });

final class $$ChoreographyStepsTableReferences
    extends
        BaseReferences<
          _$AppDatabase,
          $ChoreographyStepsTable,
          ChoreographyStep
        > {
  $$ChoreographyStepsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $ChoreographiesTable _choreographyIdTable(_$AppDatabase db) =>
      db.choreographies.createAlias(
        $_aliasNameGenerator(
          db.choreographySteps.choreographyId,
          db.choreographies.id,
        ),
      );

  $$ChoreographiesTableProcessedTableManager get choreographyId {
    final $_column = $_itemColumn<int>('choreography_id')!;

    final manager = $$ChoreographiesTableTableManager(
      $_db,
      $_db.choreographies,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_choreographyIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }

  static $DanceStepsTable _stepIdTable(_$AppDatabase db) =>
      db.danceSteps.createAlias(
        $_aliasNameGenerator(db.choreographySteps.stepId, db.danceSteps.id),
      );

  $$DanceStepsTableProcessedTableManager get stepId {
    final $_column = $_itemColumn<int>('step_id')!;

    final manager = $$DanceStepsTableTableManager(
      $_db,
      $_db.danceSteps,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_stepIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$ChoreographyStepsTableFilterComposer
    extends Composer<_$AppDatabase, $ChoreographyStepsTable> {
  $$ChoreographyStepsTableFilterComposer({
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

  $$ChoreographiesTableFilterComposer get choreographyId {
    final $$ChoreographiesTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.choreographyId,
      referencedTable: $db.choreographies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographiesTableFilterComposer(
            $db: $db,
            $table: $db.choreographies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DanceStepsTableFilterComposer get stepId {
    final $$DanceStepsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.danceSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DanceStepsTableFilterComposer(
            $db: $db,
            $table: $db.danceSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChoreographyStepsTableOrderingComposer
    extends Composer<_$AppDatabase, $ChoreographyStepsTable> {
  $$ChoreographyStepsTableOrderingComposer({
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

  $$ChoreographiesTableOrderingComposer get choreographyId {
    final $$ChoreographiesTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.choreographyId,
      referencedTable: $db.choreographies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographiesTableOrderingComposer(
            $db: $db,
            $table: $db.choreographies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DanceStepsTableOrderingComposer get stepId {
    final $$DanceStepsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.danceSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DanceStepsTableOrderingComposer(
            $db: $db,
            $table: $db.danceSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChoreographyStepsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ChoreographyStepsTable> {
  $$ChoreographyStepsTableAnnotationComposer({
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

  $$ChoreographiesTableAnnotationComposer get choreographyId {
    final $$ChoreographiesTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.choreographyId,
      referencedTable: $db.choreographies,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$ChoreographiesTableAnnotationComposer(
            $db: $db,
            $table: $db.choreographies,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }

  $$DanceStepsTableAnnotationComposer get stepId {
    final $$DanceStepsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.stepId,
      referencedTable: $db.danceSteps,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$DanceStepsTableAnnotationComposer(
            $db: $db,
            $table: $db.danceSteps,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$ChoreographyStepsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ChoreographyStepsTable,
          ChoreographyStep,
          $$ChoreographyStepsTableFilterComposer,
          $$ChoreographyStepsTableOrderingComposer,
          $$ChoreographyStepsTableAnnotationComposer,
          $$ChoreographyStepsTableCreateCompanionBuilder,
          $$ChoreographyStepsTableUpdateCompanionBuilder,
          (ChoreographyStep, $$ChoreographyStepsTableReferences),
          ChoreographyStep,
          PrefetchHooks Function({bool choreographyId, bool stepId})
        > {
  $$ChoreographyStepsTableTableManager(
    _$AppDatabase db,
    $ChoreographyStepsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ChoreographyStepsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ChoreographyStepsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ChoreographyStepsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int> choreographyId = const Value.absent(),
                Value<int> stepId = const Value.absent(),
                Value<int> position = const Value.absent(),
              }) => ChoreographyStepsCompanion(
                id: id,
                choreographyId: choreographyId,
                stepId: stepId,
                position: position,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required int choreographyId,
                required int stepId,
                required int position,
              }) => ChoreographyStepsCompanion.insert(
                id: id,
                choreographyId: choreographyId,
                stepId: stepId,
                position: position,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable(table),
                  $$ChoreographyStepsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({choreographyId = false, stepId = false}) {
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
                    if (choreographyId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.choreographyId,
                                referencedTable:
                                    $$ChoreographyStepsTableReferences
                                        ._choreographyIdTable(db),
                                referencedColumn:
                                    $$ChoreographyStepsTableReferences
                                        ._choreographyIdTable(db)
                                        .id,
                              )
                              as T;
                    }
                    if (stepId) {
                      state =
                          state.withJoin(
                                currentTable: table,
                                currentColumn: table.stepId,
                                referencedTable:
                                    $$ChoreographyStepsTableReferences
                                        ._stepIdTable(db),
                                referencedColumn:
                                    $$ChoreographyStepsTableReferences
                                        ._stepIdTable(db)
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

typedef $$ChoreographyStepsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ChoreographyStepsTable,
      ChoreographyStep,
      $$ChoreographyStepsTableFilterComposer,
      $$ChoreographyStepsTableOrderingComposer,
      $$ChoreographyStepsTableAnnotationComposer,
      $$ChoreographyStepsTableCreateCompanionBuilder,
      $$ChoreographyStepsTableUpdateCompanionBuilder,
      (ChoreographyStep, $$ChoreographyStepsTableReferences),
      ChoreographyStep,
      PrefetchHooks Function({bool choreographyId, bool stepId})
    >;
typedef $$KttMonthsTableCreateCompanionBuilder =
    KttMonthsCompanion Function({
      Value<int> id,
      required String yearMonth,
      required int basePricePln,
      Value<int> checkIns,
      Value<bool> isPaid,
      Value<int?> paidAt,
      required int updatedAt,
    });
typedef $$KttMonthsTableUpdateCompanionBuilder =
    KttMonthsCompanion Function({
      Value<int> id,
      Value<String> yearMonth,
      Value<int> basePricePln,
      Value<int> checkIns,
      Value<bool> isPaid,
      Value<int?> paidAt,
      Value<int> updatedAt,
    });

class $$KttMonthsTableFilterComposer
    extends Composer<_$AppDatabase, $KttMonthsTable> {
  $$KttMonthsTableFilterComposer({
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

  ColumnFilters<String> get yearMonth => $composableBuilder(
    column: $table.yearMonth,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get basePricePln => $composableBuilder(
    column: $table.basePricePln,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get checkIns => $composableBuilder(
    column: $table.checkIns,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPaid => $composableBuilder(
    column: $table.isPaid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$KttMonthsTableOrderingComposer
    extends Composer<_$AppDatabase, $KttMonthsTable> {
  $$KttMonthsTableOrderingComposer({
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

  ColumnOrderings<String> get yearMonth => $composableBuilder(
    column: $table.yearMonth,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get basePricePln => $composableBuilder(
    column: $table.basePricePln,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get checkIns => $composableBuilder(
    column: $table.checkIns,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPaid => $composableBuilder(
    column: $table.isPaid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get paidAt => $composableBuilder(
    column: $table.paidAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$KttMonthsTableAnnotationComposer
    extends Composer<_$AppDatabase, $KttMonthsTable> {
  $$KttMonthsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get yearMonth =>
      $composableBuilder(column: $table.yearMonth, builder: (column) => column);

  GeneratedColumn<int> get basePricePln => $composableBuilder(
    column: $table.basePricePln,
    builder: (column) => column,
  );

  GeneratedColumn<int> get checkIns =>
      $composableBuilder(column: $table.checkIns, builder: (column) => column);

  GeneratedColumn<bool> get isPaid =>
      $composableBuilder(column: $table.isPaid, builder: (column) => column);

  GeneratedColumn<int> get paidAt =>
      $composableBuilder(column: $table.paidAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$KttMonthsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $KttMonthsTable,
          KttMonth,
          $$KttMonthsTableFilterComposer,
          $$KttMonthsTableOrderingComposer,
          $$KttMonthsTableAnnotationComposer,
          $$KttMonthsTableCreateCompanionBuilder,
          $$KttMonthsTableUpdateCompanionBuilder,
          (KttMonth, BaseReferences<_$AppDatabase, $KttMonthsTable, KttMonth>),
          KttMonth,
          PrefetchHooks Function()
        > {
  $$KttMonthsTableTableManager(_$AppDatabase db, $KttMonthsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$KttMonthsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$KttMonthsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$KttMonthsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> yearMonth = const Value.absent(),
                Value<int> basePricePln = const Value.absent(),
                Value<int> checkIns = const Value.absent(),
                Value<bool> isPaid = const Value.absent(),
                Value<int?> paidAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
              }) => KttMonthsCompanion(
                id: id,
                yearMonth: yearMonth,
                basePricePln: basePricePln,
                checkIns: checkIns,
                isPaid: isPaid,
                paidAt: paidAt,
                updatedAt: updatedAt,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                required String yearMonth,
                required int basePricePln,
                Value<int> checkIns = const Value.absent(),
                Value<bool> isPaid = const Value.absent(),
                Value<int?> paidAt = const Value.absent(),
                required int updatedAt,
              }) => KttMonthsCompanion.insert(
                id: id,
                yearMonth: yearMonth,
                basePricePln: basePricePln,
                checkIns: checkIns,
                isPaid: isPaid,
                paidAt: paidAt,
                updatedAt: updatedAt,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$KttMonthsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $KttMonthsTable,
      KttMonth,
      $$KttMonthsTableFilterComposer,
      $$KttMonthsTableOrderingComposer,
      $$KttMonthsTableAnnotationComposer,
      $$KttMonthsTableCreateCompanionBuilder,
      $$KttMonthsTableUpdateCompanionBuilder,
      (KttMonth, BaseReferences<_$AppDatabase, $KttMonthsTable, KttMonth>),
      KttMonth,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      required String key,
      required String value,
      Value<int> rowid,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<int> rowid,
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
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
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
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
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
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);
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
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion(key: key, value: value, rowid: rowid),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<int> rowid = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                key: key,
                value: value,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map((e) => (e.readTable(table), BaseReferences(db, table, e)))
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
  $$DanceStepsTableTableManager get danceSteps =>
      $$DanceStepsTableTableManager(_db, _db.danceSteps);
  $$StepVideosTableTableManager get stepVideos =>
      $$StepVideosTableTableManager(_db, _db.stepVideos);
  $$ChoreographiesTableTableManager get choreographies =>
      $$ChoreographiesTableTableManager(_db, _db.choreographies);
  $$ChoreographyVideosTableTableManager get choreographyVideos =>
      $$ChoreographyVideosTableTableManager(_db, _db.choreographyVideos);
  $$ChoreographyStepsTableTableManager get choreographySteps =>
      $$ChoreographyStepsTableTableManager(_db, _db.choreographySteps);
  $$KttMonthsTableTableManager get kttMonths =>
      $$KttMonthsTableTableManager(_db, _db.kttMonths);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
