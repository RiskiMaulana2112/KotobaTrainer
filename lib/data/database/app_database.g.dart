// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $ItemProgressTableTable extends ItemProgressTable
    with TableInfo<$ItemProgressTableTable, ItemProgressTableData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ItemProgressTableTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _itemIdMeta = const VerificationMeta('itemId');
  @override
  late final GeneratedColumn<String> itemId = GeneratedColumn<String>(
    'item_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nomorBabMeta = const VerificationMeta(
    'nomorBab',
  );
  @override
  late final GeneratedColumn<int> nomorBab = GeneratedColumn<int>(
    'nomor_bab',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<int> status = GeneratedColumn<int>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recognitionCorrectMeta =
      const VerificationMeta('recognitionCorrect');
  @override
  late final GeneratedColumn<int> recognitionCorrect = GeneratedColumn<int>(
    'recognition_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recognitionTotalMeta = const VerificationMeta(
    'recognitionTotal',
  );
  @override
  late final GeneratedColumn<int> recognitionTotal = GeneratedColumn<int>(
    'recognition_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recallCorrectMeta = const VerificationMeta(
    'recallCorrect',
  );
  @override
  late final GeneratedColumn<int> recallCorrect = GeneratedColumn<int>(
    'recall_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _recallTotalMeta = const VerificationMeta(
    'recallTotal',
  );
  @override
  late final GeneratedColumn<int> recallTotal = GeneratedColumn<int>(
    'recall_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _listeningCorrectMeta = const VerificationMeta(
    'listeningCorrect',
  );
  @override
  late final GeneratedColumn<int> listeningCorrect = GeneratedColumn<int>(
    'listening_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _listeningTotalMeta = const VerificationMeta(
    'listeningTotal',
  );
  @override
  late final GeneratedColumn<int> listeningTotal = GeneratedColumn<int>(
    'listening_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _contextualCorrectMeta = const VerificationMeta(
    'contextualCorrect',
  );
  @override
  late final GeneratedColumn<int> contextualCorrect = GeneratedColumn<int>(
    'contextual_correct',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _contextualTotalMeta = const VerificationMeta(
    'contextualTotal',
  );
  @override
  late final GeneratedColumn<int> contextualTotal = GeneratedColumn<int>(
    'contextual_total',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _easeFactorMeta = const VerificationMeta(
    'easeFactor',
  );
  @override
  late final GeneratedColumn<double> easeFactor = GeneratedColumn<double>(
    'ease_factor',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(2.5),
  );
  static const VerificationMeta _intervalDaysMeta = const VerificationMeta(
    'intervalDays',
  );
  @override
  late final GeneratedColumn<int> intervalDays = GeneratedColumn<int>(
    'interval_days',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _lastReviewedMeta = const VerificationMeta(
    'lastReviewed',
  );
  @override
  late final GeneratedColumn<int> lastReviewed = GeneratedColumn<int>(
    'last_reviewed',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nextReviewDueMeta = const VerificationMeta(
    'nextReviewDue',
  );
  @override
  late final GeneratedColumn<int> nextReviewDue = GeneratedColumn<int>(
    'next_review_due',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<int> isFavorite = GeneratedColumn<int>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _legacyErrorCountMeta = const VerificationMeta(
    'legacyErrorCount',
  );
  @override
  late final GeneratedColumn<int> legacyErrorCount = GeneratedColumn<int>(
    'legacy_error_count',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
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
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().millisecondsSinceEpoch,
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
    requiredDuringInsert: false,
    clientDefault: () => DateTime.now().millisecondsSinceEpoch,
  );
  @override
  List<GeneratedColumn> get $columns => [
    itemId,
    nomorBab,
    status,
    reviewCount,
    correctCount,
    recognitionCorrect,
    recognitionTotal,
    recallCorrect,
    recallTotal,
    listeningCorrect,
    listeningTotal,
    contextualCorrect,
    contextualTotal,
    easeFactor,
    intervalDays,
    lastReviewed,
    nextReviewDue,
    isFavorite,
    legacyErrorCount,
    createdAt,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'item_progress_table';
  @override
  VerificationContext validateIntegrity(
    Insertable<ItemProgressTableData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('item_id')) {
      context.handle(
        _itemIdMeta,
        itemId.isAcceptableOrUnknown(data['item_id']!, _itemIdMeta),
      );
    } else if (isInserting) {
      context.missing(_itemIdMeta);
    }
    if (data.containsKey('nomor_bab')) {
      context.handle(
        _nomorBabMeta,
        nomorBab.isAcceptableOrUnknown(data['nomor_bab']!, _nomorBabMeta),
      );
    } else if (isInserting) {
      context.missing(_nomorBabMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('review_count')) {
      context.handle(
        _reviewCountMeta,
        reviewCount.isAcceptableOrUnknown(
          data['review_count']!,
          _reviewCountMeta,
        ),
      );
    }
    if (data.containsKey('correct_count')) {
      context.handle(
        _correctCountMeta,
        correctCount.isAcceptableOrUnknown(
          data['correct_count']!,
          _correctCountMeta,
        ),
      );
    }
    if (data.containsKey('recognition_correct')) {
      context.handle(
        _recognitionCorrectMeta,
        recognitionCorrect.isAcceptableOrUnknown(
          data['recognition_correct']!,
          _recognitionCorrectMeta,
        ),
      );
    }
    if (data.containsKey('recognition_total')) {
      context.handle(
        _recognitionTotalMeta,
        recognitionTotal.isAcceptableOrUnknown(
          data['recognition_total']!,
          _recognitionTotalMeta,
        ),
      );
    }
    if (data.containsKey('recall_correct')) {
      context.handle(
        _recallCorrectMeta,
        recallCorrect.isAcceptableOrUnknown(
          data['recall_correct']!,
          _recallCorrectMeta,
        ),
      );
    }
    if (data.containsKey('recall_total')) {
      context.handle(
        _recallTotalMeta,
        recallTotal.isAcceptableOrUnknown(
          data['recall_total']!,
          _recallTotalMeta,
        ),
      );
    }
    if (data.containsKey('listening_correct')) {
      context.handle(
        _listeningCorrectMeta,
        listeningCorrect.isAcceptableOrUnknown(
          data['listening_correct']!,
          _listeningCorrectMeta,
        ),
      );
    }
    if (data.containsKey('listening_total')) {
      context.handle(
        _listeningTotalMeta,
        listeningTotal.isAcceptableOrUnknown(
          data['listening_total']!,
          _listeningTotalMeta,
        ),
      );
    }
    if (data.containsKey('contextual_correct')) {
      context.handle(
        _contextualCorrectMeta,
        contextualCorrect.isAcceptableOrUnknown(
          data['contextual_correct']!,
          _contextualCorrectMeta,
        ),
      );
    }
    if (data.containsKey('contextual_total')) {
      context.handle(
        _contextualTotalMeta,
        contextualTotal.isAcceptableOrUnknown(
          data['contextual_total']!,
          _contextualTotalMeta,
        ),
      );
    }
    if (data.containsKey('ease_factor')) {
      context.handle(
        _easeFactorMeta,
        easeFactor.isAcceptableOrUnknown(data['ease_factor']!, _easeFactorMeta),
      );
    }
    if (data.containsKey('interval_days')) {
      context.handle(
        _intervalDaysMeta,
        intervalDays.isAcceptableOrUnknown(
          data['interval_days']!,
          _intervalDaysMeta,
        ),
      );
    }
    if (data.containsKey('last_reviewed')) {
      context.handle(
        _lastReviewedMeta,
        lastReviewed.isAcceptableOrUnknown(
          data['last_reviewed']!,
          _lastReviewedMeta,
        ),
      );
    }
    if (data.containsKey('next_review_due')) {
      context.handle(
        _nextReviewDueMeta,
        nextReviewDue.isAcceptableOrUnknown(
          data['next_review_due']!,
          _nextReviewDueMeta,
        ),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('legacy_error_count')) {
      context.handle(
        _legacyErrorCountMeta,
        legacyErrorCount.isAcceptableOrUnknown(
          data['legacy_error_count']!,
          _legacyErrorCountMeta,
        ),
      );
    }
    if (data.containsKey('created_at')) {
      context.handle(
        _createdAtMeta,
        createdAt.isAcceptableOrUnknown(data['created_at']!, _createdAtMeta),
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
  Set<GeneratedColumn> get $primaryKey => {itemId};
  @override
  ItemProgressTableData map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ItemProgressTableData(
      itemId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}item_id'],
      )!,
      nomorBab: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}nomor_bab'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}status'],
      )!,
      reviewCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}review_count'],
      )!,
      correctCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}correct_count'],
      )!,
      recognitionCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recognition_correct'],
      )!,
      recognitionTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recognition_total'],
      )!,
      recallCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recall_correct'],
      )!,
      recallTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}recall_total'],
      )!,
      listeningCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listening_correct'],
      )!,
      listeningTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}listening_total'],
      )!,
      contextualCorrect: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}contextual_correct'],
      )!,
      contextualTotal: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}contextual_total'],
      )!,
      easeFactor: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ease_factor'],
      )!,
      intervalDays: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_days'],
      )!,
      lastReviewed: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_reviewed'],
      ),
      nextReviewDue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}next_review_due'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}is_favorite'],
      )!,
      legacyErrorCount: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}legacy_error_count'],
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
  $ItemProgressTableTable createAlias(String alias) {
    return $ItemProgressTableTable(attachedDatabase, alias);
  }
}

class ItemProgressTableData extends DataClass
    implements Insertable<ItemProgressTableData> {
  /// Kunci unik stabil: "nomorBab:kana:romaji"
  /// Tetap valid meski urutan item di JSON berubah.
  final String itemId;

  /// Nomor bab asal (denormalisasi untuk query cepat per bab)
  final int nomorBab;

  /// Status pembelajaran: 0=baru, 1=belajar, 2=lemah, 3=review, 4=dikuasai
  final int status;

  /// Total review (benar + salah)
  final int reviewCount;

  /// Jumlah jawaban benar total
  final int correctCount;

  /// Recognition: JP → ID
  final int recognitionCorrect;
  final int recognitionTotal;

  /// Recall: ID → JP
  final int recallCorrect;
  final int recallTotal;

  /// Listening: audio → arti/ketik
  final int listeningCorrect;
  final int listeningTotal;

  /// Contextual: kalimat → arti target
  final int contextualCorrect;
  final int contextualTotal;

  /// Faktor kemudahan SM-2 (default 2.5)
  final double easeFactor;

  /// Interval hari ke depan (0 = due sekarang)
  final int intervalDays;

  /// Timestamp review terakhir (milliseconds since epoch, nullable)
  final int? lastReviewed;

  /// Timestamp jadwal review berikutnya (milliseconds since epoch, nullable)
  final int? nextReviewDue;

  /// Favorit (boolean sebagai integer 0/1)
  final int isFavorite;

  /// Jumlah kesalahan lama (dari SharedPreferences migrasi)
  /// Disimpan terpisah agar tidak tercampur dengan reviewCount yang baru.
  final int legacyErrorCount;

  /// Timestamp dibuat (milliseconds since epoch)
  final int createdAt;

  /// Timestamp diperbarui (milliseconds since epoch)
  final int updatedAt;
  const ItemProgressTableData({
    required this.itemId,
    required this.nomorBab,
    required this.status,
    required this.reviewCount,
    required this.correctCount,
    required this.recognitionCorrect,
    required this.recognitionTotal,
    required this.recallCorrect,
    required this.recallTotal,
    required this.listeningCorrect,
    required this.listeningTotal,
    required this.contextualCorrect,
    required this.contextualTotal,
    required this.easeFactor,
    required this.intervalDays,
    this.lastReviewed,
    this.nextReviewDue,
    required this.isFavorite,
    required this.legacyErrorCount,
    required this.createdAt,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['item_id'] = Variable<String>(itemId);
    map['nomor_bab'] = Variable<int>(nomorBab);
    map['status'] = Variable<int>(status);
    map['review_count'] = Variable<int>(reviewCount);
    map['correct_count'] = Variable<int>(correctCount);
    map['recognition_correct'] = Variable<int>(recognitionCorrect);
    map['recognition_total'] = Variable<int>(recognitionTotal);
    map['recall_correct'] = Variable<int>(recallCorrect);
    map['recall_total'] = Variable<int>(recallTotal);
    map['listening_correct'] = Variable<int>(listeningCorrect);
    map['listening_total'] = Variable<int>(listeningTotal);
    map['contextual_correct'] = Variable<int>(contextualCorrect);
    map['contextual_total'] = Variable<int>(contextualTotal);
    map['ease_factor'] = Variable<double>(easeFactor);
    map['interval_days'] = Variable<int>(intervalDays);
    if (!nullToAbsent || lastReviewed != null) {
      map['last_reviewed'] = Variable<int>(lastReviewed);
    }
    if (!nullToAbsent || nextReviewDue != null) {
      map['next_review_due'] = Variable<int>(nextReviewDue);
    }
    map['is_favorite'] = Variable<int>(isFavorite);
    map['legacy_error_count'] = Variable<int>(legacyErrorCount);
    map['created_at'] = Variable<int>(createdAt);
    map['updated_at'] = Variable<int>(updatedAt);
    return map;
  }

  ItemProgressTableCompanion toCompanion(bool nullToAbsent) {
    return ItemProgressTableCompanion(
      itemId: Value(itemId),
      nomorBab: Value(nomorBab),
      status: Value(status),
      reviewCount: Value(reviewCount),
      correctCount: Value(correctCount),
      recognitionCorrect: Value(recognitionCorrect),
      recognitionTotal: Value(recognitionTotal),
      recallCorrect: Value(recallCorrect),
      recallTotal: Value(recallTotal),
      listeningCorrect: Value(listeningCorrect),
      listeningTotal: Value(listeningTotal),
      contextualCorrect: Value(contextualCorrect),
      contextualTotal: Value(contextualTotal),
      easeFactor: Value(easeFactor),
      intervalDays: Value(intervalDays),
      lastReviewed: lastReviewed == null && nullToAbsent
          ? const Value.absent()
          : Value(lastReviewed),
      nextReviewDue: nextReviewDue == null && nullToAbsent
          ? const Value.absent()
          : Value(nextReviewDue),
      isFavorite: Value(isFavorite),
      legacyErrorCount: Value(legacyErrorCount),
      createdAt: Value(createdAt),
      updatedAt: Value(updatedAt),
    );
  }

  factory ItemProgressTableData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ItemProgressTableData(
      itemId: serializer.fromJson<String>(json['itemId']),
      nomorBab: serializer.fromJson<int>(json['nomorBab']),
      status: serializer.fromJson<int>(json['status']),
      reviewCount: serializer.fromJson<int>(json['reviewCount']),
      correctCount: serializer.fromJson<int>(json['correctCount']),
      recognitionCorrect: serializer.fromJson<int>(json['recognitionCorrect']),
      recognitionTotal: serializer.fromJson<int>(json['recognitionTotal']),
      recallCorrect: serializer.fromJson<int>(json['recallCorrect']),
      recallTotal: serializer.fromJson<int>(json['recallTotal']),
      listeningCorrect: serializer.fromJson<int>(json['listeningCorrect']),
      listeningTotal: serializer.fromJson<int>(json['listeningTotal']),
      contextualCorrect: serializer.fromJson<int>(json['contextualCorrect']),
      contextualTotal: serializer.fromJson<int>(json['contextualTotal']),
      easeFactor: serializer.fromJson<double>(json['easeFactor']),
      intervalDays: serializer.fromJson<int>(json['intervalDays']),
      lastReviewed: serializer.fromJson<int?>(json['lastReviewed']),
      nextReviewDue: serializer.fromJson<int?>(json['nextReviewDue']),
      isFavorite: serializer.fromJson<int>(json['isFavorite']),
      legacyErrorCount: serializer.fromJson<int>(json['legacyErrorCount']),
      createdAt: serializer.fromJson<int>(json['createdAt']),
      updatedAt: serializer.fromJson<int>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'itemId': serializer.toJson<String>(itemId),
      'nomorBab': serializer.toJson<int>(nomorBab),
      'status': serializer.toJson<int>(status),
      'reviewCount': serializer.toJson<int>(reviewCount),
      'correctCount': serializer.toJson<int>(correctCount),
      'recognitionCorrect': serializer.toJson<int>(recognitionCorrect),
      'recognitionTotal': serializer.toJson<int>(recognitionTotal),
      'recallCorrect': serializer.toJson<int>(recallCorrect),
      'recallTotal': serializer.toJson<int>(recallTotal),
      'listeningCorrect': serializer.toJson<int>(listeningCorrect),
      'listeningTotal': serializer.toJson<int>(listeningTotal),
      'contextualCorrect': serializer.toJson<int>(contextualCorrect),
      'contextualTotal': serializer.toJson<int>(contextualTotal),
      'easeFactor': serializer.toJson<double>(easeFactor),
      'intervalDays': serializer.toJson<int>(intervalDays),
      'lastReviewed': serializer.toJson<int?>(lastReviewed),
      'nextReviewDue': serializer.toJson<int?>(nextReviewDue),
      'isFavorite': serializer.toJson<int>(isFavorite),
      'legacyErrorCount': serializer.toJson<int>(legacyErrorCount),
      'createdAt': serializer.toJson<int>(createdAt),
      'updatedAt': serializer.toJson<int>(updatedAt),
    };
  }

  ItemProgressTableData copyWith({
    String? itemId,
    int? nomorBab,
    int? status,
    int? reviewCount,
    int? correctCount,
    int? recognitionCorrect,
    int? recognitionTotal,
    int? recallCorrect,
    int? recallTotal,
    int? listeningCorrect,
    int? listeningTotal,
    int? contextualCorrect,
    int? contextualTotal,
    double? easeFactor,
    int? intervalDays,
    Value<int?> lastReviewed = const Value.absent(),
    Value<int?> nextReviewDue = const Value.absent(),
    int? isFavorite,
    int? legacyErrorCount,
    int? createdAt,
    int? updatedAt,
  }) => ItemProgressTableData(
    itemId: itemId ?? this.itemId,
    nomorBab: nomorBab ?? this.nomorBab,
    status: status ?? this.status,
    reviewCount: reviewCount ?? this.reviewCount,
    correctCount: correctCount ?? this.correctCount,
    recognitionCorrect: recognitionCorrect ?? this.recognitionCorrect,
    recognitionTotal: recognitionTotal ?? this.recognitionTotal,
    recallCorrect: recallCorrect ?? this.recallCorrect,
    recallTotal: recallTotal ?? this.recallTotal,
    listeningCorrect: listeningCorrect ?? this.listeningCorrect,
    listeningTotal: listeningTotal ?? this.listeningTotal,
    contextualCorrect: contextualCorrect ?? this.contextualCorrect,
    contextualTotal: contextualTotal ?? this.contextualTotal,
    easeFactor: easeFactor ?? this.easeFactor,
    intervalDays: intervalDays ?? this.intervalDays,
    lastReviewed: lastReviewed.present ? lastReviewed.value : this.lastReviewed,
    nextReviewDue: nextReviewDue.present
        ? nextReviewDue.value
        : this.nextReviewDue,
    isFavorite: isFavorite ?? this.isFavorite,
    legacyErrorCount: legacyErrorCount ?? this.legacyErrorCount,
    createdAt: createdAt ?? this.createdAt,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  ItemProgressTableData copyWithCompanion(ItemProgressTableCompanion data) {
    return ItemProgressTableData(
      itemId: data.itemId.present ? data.itemId.value : this.itemId,
      nomorBab: data.nomorBab.present ? data.nomorBab.value : this.nomorBab,
      status: data.status.present ? data.status.value : this.status,
      reviewCount: data.reviewCount.present
          ? data.reviewCount.value
          : this.reviewCount,
      correctCount: data.correctCount.present
          ? data.correctCount.value
          : this.correctCount,
      recognitionCorrect: data.recognitionCorrect.present
          ? data.recognitionCorrect.value
          : this.recognitionCorrect,
      recognitionTotal: data.recognitionTotal.present
          ? data.recognitionTotal.value
          : this.recognitionTotal,
      recallCorrect: data.recallCorrect.present
          ? data.recallCorrect.value
          : this.recallCorrect,
      recallTotal: data.recallTotal.present
          ? data.recallTotal.value
          : this.recallTotal,
      listeningCorrect: data.listeningCorrect.present
          ? data.listeningCorrect.value
          : this.listeningCorrect,
      listeningTotal: data.listeningTotal.present
          ? data.listeningTotal.value
          : this.listeningTotal,
      contextualCorrect: data.contextualCorrect.present
          ? data.contextualCorrect.value
          : this.contextualCorrect,
      contextualTotal: data.contextualTotal.present
          ? data.contextualTotal.value
          : this.contextualTotal,
      easeFactor: data.easeFactor.present
          ? data.easeFactor.value
          : this.easeFactor,
      intervalDays: data.intervalDays.present
          ? data.intervalDays.value
          : this.intervalDays,
      lastReviewed: data.lastReviewed.present
          ? data.lastReviewed.value
          : this.lastReviewed,
      nextReviewDue: data.nextReviewDue.present
          ? data.nextReviewDue.value
          : this.nextReviewDue,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      legacyErrorCount: data.legacyErrorCount.present
          ? data.legacyErrorCount.value
          : this.legacyErrorCount,
      createdAt: data.createdAt.present ? data.createdAt.value : this.createdAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ItemProgressTableData(')
          ..write('itemId: $itemId, ')
          ..write('nomorBab: $nomorBab, ')
          ..write('status: $status, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('recognitionCorrect: $recognitionCorrect, ')
          ..write('recognitionTotal: $recognitionTotal, ')
          ..write('recallCorrect: $recallCorrect, ')
          ..write('recallTotal: $recallTotal, ')
          ..write('listeningCorrect: $listeningCorrect, ')
          ..write('listeningTotal: $listeningTotal, ')
          ..write('contextualCorrect: $contextualCorrect, ')
          ..write('contextualTotal: $contextualTotal, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('nextReviewDue: $nextReviewDue, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('legacyErrorCount: $legacyErrorCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    itemId,
    nomorBab,
    status,
    reviewCount,
    correctCount,
    recognitionCorrect,
    recognitionTotal,
    recallCorrect,
    recallTotal,
    listeningCorrect,
    listeningTotal,
    contextualCorrect,
    contextualTotal,
    easeFactor,
    intervalDays,
    lastReviewed,
    nextReviewDue,
    isFavorite,
    legacyErrorCount,
    createdAt,
    updatedAt,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ItemProgressTableData &&
          other.itemId == this.itemId &&
          other.nomorBab == this.nomorBab &&
          other.status == this.status &&
          other.reviewCount == this.reviewCount &&
          other.correctCount == this.correctCount &&
          other.recognitionCorrect == this.recognitionCorrect &&
          other.recognitionTotal == this.recognitionTotal &&
          other.recallCorrect == this.recallCorrect &&
          other.recallTotal == this.recallTotal &&
          other.listeningCorrect == this.listeningCorrect &&
          other.listeningTotal == this.listeningTotal &&
          other.contextualCorrect == this.contextualCorrect &&
          other.contextualTotal == this.contextualTotal &&
          other.easeFactor == this.easeFactor &&
          other.intervalDays == this.intervalDays &&
          other.lastReviewed == this.lastReviewed &&
          other.nextReviewDue == this.nextReviewDue &&
          other.isFavorite == this.isFavorite &&
          other.legacyErrorCount == this.legacyErrorCount &&
          other.createdAt == this.createdAt &&
          other.updatedAt == this.updatedAt);
}

class ItemProgressTableCompanion
    extends UpdateCompanion<ItemProgressTableData> {
  final Value<String> itemId;
  final Value<int> nomorBab;
  final Value<int> status;
  final Value<int> reviewCount;
  final Value<int> correctCount;
  final Value<int> recognitionCorrect;
  final Value<int> recognitionTotal;
  final Value<int> recallCorrect;
  final Value<int> recallTotal;
  final Value<int> listeningCorrect;
  final Value<int> listeningTotal;
  final Value<int> contextualCorrect;
  final Value<int> contextualTotal;
  final Value<double> easeFactor;
  final Value<int> intervalDays;
  final Value<int?> lastReviewed;
  final Value<int?> nextReviewDue;
  final Value<int> isFavorite;
  final Value<int> legacyErrorCount;
  final Value<int> createdAt;
  final Value<int> updatedAt;
  final Value<int> rowid;
  const ItemProgressTableCompanion({
    this.itemId = const Value.absent(),
    this.nomorBab = const Value.absent(),
    this.status = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.recognitionCorrect = const Value.absent(),
    this.recognitionTotal = const Value.absent(),
    this.recallCorrect = const Value.absent(),
    this.recallTotal = const Value.absent(),
    this.listeningCorrect = const Value.absent(),
    this.listeningTotal = const Value.absent(),
    this.contextualCorrect = const Value.absent(),
    this.contextualTotal = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    this.nextReviewDue = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.legacyErrorCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ItemProgressTableCompanion.insert({
    required String itemId,
    required int nomorBab,
    this.status = const Value.absent(),
    this.reviewCount = const Value.absent(),
    this.correctCount = const Value.absent(),
    this.recognitionCorrect = const Value.absent(),
    this.recognitionTotal = const Value.absent(),
    this.recallCorrect = const Value.absent(),
    this.recallTotal = const Value.absent(),
    this.listeningCorrect = const Value.absent(),
    this.listeningTotal = const Value.absent(),
    this.contextualCorrect = const Value.absent(),
    this.contextualTotal = const Value.absent(),
    this.easeFactor = const Value.absent(),
    this.intervalDays = const Value.absent(),
    this.lastReviewed = const Value.absent(),
    this.nextReviewDue = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.legacyErrorCount = const Value.absent(),
    this.createdAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : itemId = Value(itemId),
       nomorBab = Value(nomorBab);
  static Insertable<ItemProgressTableData> custom({
    Expression<String>? itemId,
    Expression<int>? nomorBab,
    Expression<int>? status,
    Expression<int>? reviewCount,
    Expression<int>? correctCount,
    Expression<int>? recognitionCorrect,
    Expression<int>? recognitionTotal,
    Expression<int>? recallCorrect,
    Expression<int>? recallTotal,
    Expression<int>? listeningCorrect,
    Expression<int>? listeningTotal,
    Expression<int>? contextualCorrect,
    Expression<int>? contextualTotal,
    Expression<double>? easeFactor,
    Expression<int>? intervalDays,
    Expression<int>? lastReviewed,
    Expression<int>? nextReviewDue,
    Expression<int>? isFavorite,
    Expression<int>? legacyErrorCount,
    Expression<int>? createdAt,
    Expression<int>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (itemId != null) 'item_id': itemId,
      if (nomorBab != null) 'nomor_bab': nomorBab,
      if (status != null) 'status': status,
      if (reviewCount != null) 'review_count': reviewCount,
      if (correctCount != null) 'correct_count': correctCount,
      if (recognitionCorrect != null) 'recognition_correct': recognitionCorrect,
      if (recognitionTotal != null) 'recognition_total': recognitionTotal,
      if (recallCorrect != null) 'recall_correct': recallCorrect,
      if (recallTotal != null) 'recall_total': recallTotal,
      if (listeningCorrect != null) 'listening_correct': listeningCorrect,
      if (listeningTotal != null) 'listening_total': listeningTotal,
      if (contextualCorrect != null) 'contextual_correct': contextualCorrect,
      if (contextualTotal != null) 'contextual_total': contextualTotal,
      if (easeFactor != null) 'ease_factor': easeFactor,
      if (intervalDays != null) 'interval_days': intervalDays,
      if (lastReviewed != null) 'last_reviewed': lastReviewed,
      if (nextReviewDue != null) 'next_review_due': nextReviewDue,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (legacyErrorCount != null) 'legacy_error_count': legacyErrorCount,
      if (createdAt != null) 'created_at': createdAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ItemProgressTableCompanion copyWith({
    Value<String>? itemId,
    Value<int>? nomorBab,
    Value<int>? status,
    Value<int>? reviewCount,
    Value<int>? correctCount,
    Value<int>? recognitionCorrect,
    Value<int>? recognitionTotal,
    Value<int>? recallCorrect,
    Value<int>? recallTotal,
    Value<int>? listeningCorrect,
    Value<int>? listeningTotal,
    Value<int>? contextualCorrect,
    Value<int>? contextualTotal,
    Value<double>? easeFactor,
    Value<int>? intervalDays,
    Value<int?>? lastReviewed,
    Value<int?>? nextReviewDue,
    Value<int>? isFavorite,
    Value<int>? legacyErrorCount,
    Value<int>? createdAt,
    Value<int>? updatedAt,
    Value<int>? rowid,
  }) {
    return ItemProgressTableCompanion(
      itemId: itemId ?? this.itemId,
      nomorBab: nomorBab ?? this.nomorBab,
      status: status ?? this.status,
      reviewCount: reviewCount ?? this.reviewCount,
      correctCount: correctCount ?? this.correctCount,
      recognitionCorrect: recognitionCorrect ?? this.recognitionCorrect,
      recognitionTotal: recognitionTotal ?? this.recognitionTotal,
      recallCorrect: recallCorrect ?? this.recallCorrect,
      recallTotal: recallTotal ?? this.recallTotal,
      listeningCorrect: listeningCorrect ?? this.listeningCorrect,
      listeningTotal: listeningTotal ?? this.listeningTotal,
      contextualCorrect: contextualCorrect ?? this.contextualCorrect,
      contextualTotal: contextualTotal ?? this.contextualTotal,
      easeFactor: easeFactor ?? this.easeFactor,
      intervalDays: intervalDays ?? this.intervalDays,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      nextReviewDue: nextReviewDue ?? this.nextReviewDue,
      isFavorite: isFavorite ?? this.isFavorite,
      legacyErrorCount: legacyErrorCount ?? this.legacyErrorCount,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (itemId.present) {
      map['item_id'] = Variable<String>(itemId.value);
    }
    if (nomorBab.present) {
      map['nomor_bab'] = Variable<int>(nomorBab.value);
    }
    if (status.present) {
      map['status'] = Variable<int>(status.value);
    }
    if (reviewCount.present) {
      map['review_count'] = Variable<int>(reviewCount.value);
    }
    if (correctCount.present) {
      map['correct_count'] = Variable<int>(correctCount.value);
    }
    if (recognitionCorrect.present) {
      map['recognition_correct'] = Variable<int>(recognitionCorrect.value);
    }
    if (recognitionTotal.present) {
      map['recognition_total'] = Variable<int>(recognitionTotal.value);
    }
    if (recallCorrect.present) {
      map['recall_correct'] = Variable<int>(recallCorrect.value);
    }
    if (recallTotal.present) {
      map['recall_total'] = Variable<int>(recallTotal.value);
    }
    if (listeningCorrect.present) {
      map['listening_correct'] = Variable<int>(listeningCorrect.value);
    }
    if (listeningTotal.present) {
      map['listening_total'] = Variable<int>(listeningTotal.value);
    }
    if (contextualCorrect.present) {
      map['contextual_correct'] = Variable<int>(contextualCorrect.value);
    }
    if (contextualTotal.present) {
      map['contextual_total'] = Variable<int>(contextualTotal.value);
    }
    if (easeFactor.present) {
      map['ease_factor'] = Variable<double>(easeFactor.value);
    }
    if (intervalDays.present) {
      map['interval_days'] = Variable<int>(intervalDays.value);
    }
    if (lastReviewed.present) {
      map['last_reviewed'] = Variable<int>(lastReviewed.value);
    }
    if (nextReviewDue.present) {
      map['next_review_due'] = Variable<int>(nextReviewDue.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<int>(isFavorite.value);
    }
    if (legacyErrorCount.present) {
      map['legacy_error_count'] = Variable<int>(legacyErrorCount.value);
    }
    if (createdAt.present) {
      map['created_at'] = Variable<int>(createdAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<int>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ItemProgressTableCompanion(')
          ..write('itemId: $itemId, ')
          ..write('nomorBab: $nomorBab, ')
          ..write('status: $status, ')
          ..write('reviewCount: $reviewCount, ')
          ..write('correctCount: $correctCount, ')
          ..write('recognitionCorrect: $recognitionCorrect, ')
          ..write('recognitionTotal: $recognitionTotal, ')
          ..write('recallCorrect: $recallCorrect, ')
          ..write('recallTotal: $recallTotal, ')
          ..write('listeningCorrect: $listeningCorrect, ')
          ..write('listeningTotal: $listeningTotal, ')
          ..write('contextualCorrect: $contextualCorrect, ')
          ..write('contextualTotal: $contextualTotal, ')
          ..write('easeFactor: $easeFactor, ')
          ..write('intervalDays: $intervalDays, ')
          ..write('lastReviewed: $lastReviewed, ')
          ..write('nextReviewDue: $nextReviewDue, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('legacyErrorCount: $legacyErrorCount, ')
          ..write('createdAt: $createdAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $ItemProgressTableTable itemProgressTable =
      $ItemProgressTableTable(this);
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [itemProgressTable];
}

typedef $$ItemProgressTableTableCreateCompanionBuilder =
    ItemProgressTableCompanion Function({
      required String itemId,
      required int nomorBab,
      Value<int> status,
      Value<int> reviewCount,
      Value<int> correctCount,
      Value<int> recognitionCorrect,
      Value<int> recognitionTotal,
      Value<int> recallCorrect,
      Value<int> recallTotal,
      Value<int> listeningCorrect,
      Value<int> listeningTotal,
      Value<int> contextualCorrect,
      Value<int> contextualTotal,
      Value<double> easeFactor,
      Value<int> intervalDays,
      Value<int?> lastReviewed,
      Value<int?> nextReviewDue,
      Value<int> isFavorite,
      Value<int> legacyErrorCount,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });
typedef $$ItemProgressTableTableUpdateCompanionBuilder =
    ItemProgressTableCompanion Function({
      Value<String> itemId,
      Value<int> nomorBab,
      Value<int> status,
      Value<int> reviewCount,
      Value<int> correctCount,
      Value<int> recognitionCorrect,
      Value<int> recognitionTotal,
      Value<int> recallCorrect,
      Value<int> recallTotal,
      Value<int> listeningCorrect,
      Value<int> listeningTotal,
      Value<int> contextualCorrect,
      Value<int> contextualTotal,
      Value<double> easeFactor,
      Value<int> intervalDays,
      Value<int?> lastReviewed,
      Value<int?> nextReviewDue,
      Value<int> isFavorite,
      Value<int> legacyErrorCount,
      Value<int> createdAt,
      Value<int> updatedAt,
      Value<int> rowid,
    });

class $$ItemProgressTableTableFilterComposer
    extends Composer<_$AppDatabase, $ItemProgressTableTable> {
  $$ItemProgressTableTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nomorBab => $composableBuilder(
    column: $table.nomorBab,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recognitionCorrect => $composableBuilder(
    column: $table.recognitionCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recognitionTotal => $composableBuilder(
    column: $table.recognitionTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recallCorrect => $composableBuilder(
    column: $table.recallCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get recallTotal => $composableBuilder(
    column: $table.recallTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listeningCorrect => $composableBuilder(
    column: $table.listeningCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get listeningTotal => $composableBuilder(
    column: $table.listeningTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contextualCorrect => $composableBuilder(
    column: $table.contextualCorrect,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get contextualTotal => $composableBuilder(
    column: $table.contextualTotal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastReviewed => $composableBuilder(
    column: $table.lastReviewed,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get nextReviewDue => $composableBuilder(
    column: $table.nextReviewDue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get legacyErrorCount => $composableBuilder(
    column: $table.legacyErrorCount,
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
}

class $$ItemProgressTableTableOrderingComposer
    extends Composer<_$AppDatabase, $ItemProgressTableTable> {
  $$ItemProgressTableTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get itemId => $composableBuilder(
    column: $table.itemId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nomorBab => $composableBuilder(
    column: $table.nomorBab,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recognitionCorrect => $composableBuilder(
    column: $table.recognitionCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recognitionTotal => $composableBuilder(
    column: $table.recognitionTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recallCorrect => $composableBuilder(
    column: $table.recallCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get recallTotal => $composableBuilder(
    column: $table.recallTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listeningCorrect => $composableBuilder(
    column: $table.listeningCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get listeningTotal => $composableBuilder(
    column: $table.listeningTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contextualCorrect => $composableBuilder(
    column: $table.contextualCorrect,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get contextualTotal => $composableBuilder(
    column: $table.contextualTotal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastReviewed => $composableBuilder(
    column: $table.lastReviewed,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get nextReviewDue => $composableBuilder(
    column: $table.nextReviewDue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get legacyErrorCount => $composableBuilder(
    column: $table.legacyErrorCount,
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

class $$ItemProgressTableTableAnnotationComposer
    extends Composer<_$AppDatabase, $ItemProgressTableTable> {
  $$ItemProgressTableTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get itemId =>
      $composableBuilder(column: $table.itemId, builder: (column) => column);

  GeneratedColumn<int> get nomorBab =>
      $composableBuilder(column: $table.nomorBab, builder: (column) => column);

  GeneratedColumn<int> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get reviewCount => $composableBuilder(
    column: $table.reviewCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get correctCount => $composableBuilder(
    column: $table.correctCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recognitionCorrect => $composableBuilder(
    column: $table.recognitionCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recognitionTotal => $composableBuilder(
    column: $table.recognitionTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recallCorrect => $composableBuilder(
    column: $table.recallCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get recallTotal => $composableBuilder(
    column: $table.recallTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get listeningCorrect => $composableBuilder(
    column: $table.listeningCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get listeningTotal => $composableBuilder(
    column: $table.listeningTotal,
    builder: (column) => column,
  );

  GeneratedColumn<int> get contextualCorrect => $composableBuilder(
    column: $table.contextualCorrect,
    builder: (column) => column,
  );

  GeneratedColumn<int> get contextualTotal => $composableBuilder(
    column: $table.contextualTotal,
    builder: (column) => column,
  );

  GeneratedColumn<double> get easeFactor => $composableBuilder(
    column: $table.easeFactor,
    builder: (column) => column,
  );

  GeneratedColumn<int> get intervalDays => $composableBuilder(
    column: $table.intervalDays,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastReviewed => $composableBuilder(
    column: $table.lastReviewed,
    builder: (column) => column,
  );

  GeneratedColumn<int> get nextReviewDue => $composableBuilder(
    column: $table.nextReviewDue,
    builder: (column) => column,
  );

  GeneratedColumn<int> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<int> get legacyErrorCount => $composableBuilder(
    column: $table.legacyErrorCount,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAt =>
      $composableBuilder(column: $table.createdAt, builder: (column) => column);

  GeneratedColumn<int> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$ItemProgressTableTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ItemProgressTableTable,
          ItemProgressTableData,
          $$ItemProgressTableTableFilterComposer,
          $$ItemProgressTableTableOrderingComposer,
          $$ItemProgressTableTableAnnotationComposer,
          $$ItemProgressTableTableCreateCompanionBuilder,
          $$ItemProgressTableTableUpdateCompanionBuilder,
          (
            ItemProgressTableData,
            BaseReferences<
              _$AppDatabase,
              $ItemProgressTableTable,
              ItemProgressTableData
            >,
          ),
          ItemProgressTableData,
          PrefetchHooks Function()
        > {
  $$ItemProgressTableTableTableManager(
    _$AppDatabase db,
    $ItemProgressTableTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ItemProgressTableTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ItemProgressTableTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ItemProgressTableTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> itemId = const Value.absent(),
                Value<int> nomorBab = const Value.absent(),
                Value<int> status = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> recognitionCorrect = const Value.absent(),
                Value<int> recognitionTotal = const Value.absent(),
                Value<int> recallCorrect = const Value.absent(),
                Value<int> recallTotal = const Value.absent(),
                Value<int> listeningCorrect = const Value.absent(),
                Value<int> listeningTotal = const Value.absent(),
                Value<int> contextualCorrect = const Value.absent(),
                Value<int> contextualTotal = const Value.absent(),
                Value<double> easeFactor = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<int?> lastReviewed = const Value.absent(),
                Value<int?> nextReviewDue = const Value.absent(),
                Value<int> isFavorite = const Value.absent(),
                Value<int> legacyErrorCount = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemProgressTableCompanion(
                itemId: itemId,
                nomorBab: nomorBab,
                status: status,
                reviewCount: reviewCount,
                correctCount: correctCount,
                recognitionCorrect: recognitionCorrect,
                recognitionTotal: recognitionTotal,
                recallCorrect: recallCorrect,
                recallTotal: recallTotal,
                listeningCorrect: listeningCorrect,
                listeningTotal: listeningTotal,
                contextualCorrect: contextualCorrect,
                contextualTotal: contextualTotal,
                easeFactor: easeFactor,
                intervalDays: intervalDays,
                lastReviewed: lastReviewed,
                nextReviewDue: nextReviewDue,
                isFavorite: isFavorite,
                legacyErrorCount: legacyErrorCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String itemId,
                required int nomorBab,
                Value<int> status = const Value.absent(),
                Value<int> reviewCount = const Value.absent(),
                Value<int> correctCount = const Value.absent(),
                Value<int> recognitionCorrect = const Value.absent(),
                Value<int> recognitionTotal = const Value.absent(),
                Value<int> recallCorrect = const Value.absent(),
                Value<int> recallTotal = const Value.absent(),
                Value<int> listeningCorrect = const Value.absent(),
                Value<int> listeningTotal = const Value.absent(),
                Value<int> contextualCorrect = const Value.absent(),
                Value<int> contextualTotal = const Value.absent(),
                Value<double> easeFactor = const Value.absent(),
                Value<int> intervalDays = const Value.absent(),
                Value<int?> lastReviewed = const Value.absent(),
                Value<int?> nextReviewDue = const Value.absent(),
                Value<int> isFavorite = const Value.absent(),
                Value<int> legacyErrorCount = const Value.absent(),
                Value<int> createdAt = const Value.absent(),
                Value<int> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ItemProgressTableCompanion.insert(
                itemId: itemId,
                nomorBab: nomorBab,
                status: status,
                reviewCount: reviewCount,
                correctCount: correctCount,
                recognitionCorrect: recognitionCorrect,
                recognitionTotal: recognitionTotal,
                recallCorrect: recallCorrect,
                recallTotal: recallTotal,
                listeningCorrect: listeningCorrect,
                listeningTotal: listeningTotal,
                contextualCorrect: contextualCorrect,
                contextualTotal: contextualTotal,
                easeFactor: easeFactor,
                intervalDays: intervalDays,
                lastReviewed: lastReviewed,
                nextReviewDue: nextReviewDue,
                isFavorite: isFavorite,
                legacyErrorCount: legacyErrorCount,
                createdAt: createdAt,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ItemProgressTableTable, ItemProgressTableData>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ItemProgressTableTable,
                    ItemProgressTableData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ItemProgressTableTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ItemProgressTableTable,
      ItemProgressTableData,
      $$ItemProgressTableTableFilterComposer,
      $$ItemProgressTableTableOrderingComposer,
      $$ItemProgressTableTableAnnotationComposer,
      $$ItemProgressTableTableCreateCompanionBuilder,
      $$ItemProgressTableTableUpdateCompanionBuilder,
      (
        ItemProgressTableData,
        BaseReferences<
          _$AppDatabase,
          $ItemProgressTableTable,
          ItemProgressTableData
        >,
      ),
      ItemProgressTableData,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$ItemProgressTableTableTableManager get itemProgressTable =>
      $$ItemProgressTableTableTableManager(_db, _db.itemProgressTable);
}
