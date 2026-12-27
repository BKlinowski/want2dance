import 'dart:math';

import 'package:drift/drift.dart';
import 'package:want2dance/core/database/app_database.dart';

class KttRepository {
  KttRepository(this._db);

  static const String defaultBasePriceSettingKey = 'ktt_default_base_price_pln';
  static const int discountPerCheckInPln = 10;
  static const int minBasePricePln = 10;
  static const int maxBasePricePln = 500;
  static const int defaultBasePricePln = 200;

  static final RegExp _yearMonthPattern = RegExp(r'^\d{4}-(0[1-9]|1[0-2])$');

  final AppDatabase _db;

  static String formatYearMonth(DateTime date) {
    final year = date.year.toString().padLeft(4, '0');
    final month = date.month.toString().padLeft(2, '0');
    return '$year-$month';
  }

  static int calculateDiscount({
    required int basePricePln,
    required int checkIns,
  }) {
    final effectiveBase = max(0, basePricePln);
    final effectiveCheckIns = max(0, checkIns);
    return min(effectiveBase, effectiveCheckIns * discountPerCheckInPln);
  }

  static int calculateAmountPayable({
    required int basePricePln,
    required int checkIns,
  }) {
    final effectiveBase = max(0, basePricePln);
    return max(
      0,
      effectiveBase -
          calculateDiscount(basePricePln: effectiveBase, checkIns: checkIns),
    );
  }

  Stream<List<KttMonth>> watchAllMonths() {
    final query = _db.select(_db.kttMonths)
      ..orderBy([(t) => OrderingTerm.desc(t.yearMonth)]);
    return query.watch();
  }

  Future<int> getDefaultBasePricePln() async {
    final row =
        await (_db.select(_db.appSettings)
              ..where((t) => t.key.equals(defaultBasePriceSettingKey)))
            .getSingleOrNull();
    if (row == null) {
      return defaultBasePricePln;
    }

    final parsed = int.tryParse(row.value);
    if (parsed == null ||
        parsed < minBasePricePln ||
        parsed > maxBasePricePln) {
      return defaultBasePricePln;
    }

    return parsed;
  }

  Future<void> setDefaultBasePricePln(int price) async {
    _validateBasePrice(price);
    await _upsertDefaultBasePrice(price);
  }

  Future<KttMonth> ensureMonth(String yearMonth) async {
    _validateYearMonth(yearMonth);

    return _db.transaction(() async {
      final existing = await (_db.select(
        _db.kttMonths,
      )..where((t) => t.yearMonth.equals(yearMonth))).getSingleOrNull();
      if (existing != null) {
        return existing;
      }

      final basePrice = await getDefaultBasePricePln();
      final now = DateTime.now().millisecondsSinceEpoch;
      return _db
          .into(_db.kttMonths)
          .insertReturning(
            KttMonthsCompanion.insert(
              yearMonth: yearMonth,
              basePricePln: basePrice,
              checkIns: const Value(0),
              isPaid: const Value(false),
              paidAt: const Value(null),
              updatedAt: now,
            ),
          );
    });
  }

  Future<KttMonth> incrementCheckIns(int monthId) async {
    return _db.transaction(() async {
      final month = await _requireMonth(monthId);
      if (month.isPaid) {
        throw StateError('Cannot modify check-ins for a paid month.');
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final rows =
          await (_db.update(
            _db.kttMonths,
          )..where((t) => t.id.equals(monthId))).writeReturning(
            KttMonthsCompanion(
              checkIns: Value(month.checkIns + 1),
              updatedAt: Value(now),
            ),
          );
      return rows.single;
    });
  }

  Future<KttMonth> decrementCheckIns(int monthId) async {
    return _db.transaction(() async {
      final month = await _requireMonth(monthId);
      if (month.isPaid) {
        throw StateError('Cannot modify check-ins for a paid month.');
      }
      if (month.checkIns <= 0) {
        return month;
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final rows =
          await (_db.update(
            _db.kttMonths,
          )..where((t) => t.id.equals(monthId))).writeReturning(
            KttMonthsCompanion(
              checkIns: Value(month.checkIns - 1),
              updatedAt: Value(now),
            ),
          );
      return rows.single;
    });
  }

  Future<KttMonth> updateBasePrice({
    required int monthId,
    required int basePricePln,
  }) async {
    _validateBasePrice(basePricePln);

    return _db.transaction(() async {
      final month = await _requireMonth(monthId);
      if (month.isPaid) {
        throw StateError('Cannot update base price for a paid month.');
      }

      final now = DateTime.now().millisecondsSinceEpoch;
      final rows =
          await (_db.update(
            _db.kttMonths,
          )..where((t) => t.id.equals(monthId))).writeReturning(
            KttMonthsCompanion(
              basePricePln: Value(basePricePln),
              updatedAt: Value(now),
            ),
          );

      await _upsertDefaultBasePrice(basePricePln);
      return rows.single;
    });
  }

  Future<KttMonth> setPaidStatus({
    required int monthId,
    required bool isPaid,
  }) async {
    return _db.transaction(() async {
      await _requireMonth(monthId);

      final now = DateTime.now().millisecondsSinceEpoch;
      final rows =
          await (_db.update(
            _db.kttMonths,
          )..where((t) => t.id.equals(monthId))).writeReturning(
            KttMonthsCompanion(
              isPaid: Value(isPaid),
              paidAt: Value(isPaid ? now : null),
              updatedAt: Value(now),
            ),
          );
      return rows.single;
    });
  }

  Future<KttMonth> _requireMonth(int monthId) async {
    final month = await (_db.select(
      _db.kttMonths,
    )..where((t) => t.id.equals(monthId))).getSingleOrNull();
    if (month == null) {
      throw StateError('KTT month with id $monthId was not found.');
    }
    return month;
  }

  Future<void> _upsertDefaultBasePrice(int price) async {
    await _db
        .into(_db.appSettings)
        .insertOnConflictUpdate(
          AppSettingsCompanion.insert(
            key: defaultBasePriceSettingKey,
            value: price.toString(),
          ),
        );
  }

  static void _validateBasePrice(int price) {
    if (price < minBasePricePln || price > maxBasePricePln) {
      throw ArgumentError.value(
        price,
        'basePricePln',
        'Base price must be between $minBasePricePln and $maxBasePricePln PLN.',
      );
    }
  }

  static void _validateYearMonth(String yearMonth) {
    if (!_yearMonthPattern.hasMatch(yearMonth)) {
      throw ArgumentError.value(
        yearMonth,
        'yearMonth',
        'Expected YYYY-MM format.',
      );
    }
  }
}
