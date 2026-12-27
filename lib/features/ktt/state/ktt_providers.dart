import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:want2dance/core/database/app_database.dart';
import 'package:want2dance/core/providers.dart';
import 'package:want2dance/features/ktt/data/ktt_repository.dart';

const List<String> _polishMonthNames = [
  'Styczeń',
  'Luty',
  'Marzec',
  'Kwiecień',
  'Maj',
  'Czerwiec',
  'Lipiec',
  'Sierpień',
  'Wrzesień',
  'Październik',
  'Listopad',
  'Grudzień',
];

final kttMonthsProvider = StreamProvider<List<KttMonth>>(
  (ref) => ref.watch(kttRepositoryProvider).watchAllMonths(),
);

final kttCurrentYearMonthProvider = Provider<String>(
  (ref) => KttRepository.formatYearMonth(DateTime.now()),
);

final kttControllerProvider = Provider<KttController>(
  (ref) => KttController(
    ref.watch(kttRepositoryProvider),
    () => ref.read(kttCurrentYearMonthProvider),
  ),
);

class KttController {
  KttController(this._repository, this._readCurrentYearMonth);

  final KttRepository _repository;
  final String Function() _readCurrentYearMonth;

  Future<KttMonth> ensureCurrentMonth() {
    return _repository.ensureMonth(_readCurrentYearMonth());
  }

  Future<KttMonth> increment(int monthId) {
    return _repository.incrementCheckIns(monthId);
  }

  Future<KttMonth> decrement(int monthId) {
    return _repository.decrementCheckIns(monthId);
  }

  Future<KttMonth> updateBasePrice({
    required int monthId,
    required int basePricePln,
  }) {
    return _repository.updateBasePrice(
      monthId: monthId,
      basePricePln: basePricePln,
    );
  }

  Future<KttMonth> setPaidStatus({required int monthId, required bool isPaid}) {
    return _repository.setPaidStatus(monthId: monthId, isPaid: isPaid);
  }
}

/// Formats a `YYYY-MM` key into a Polish label such as `"Grudzień 2026"`
/// without requiring `intl` locale initialization.
String formatKttMonthLabel(String yearMonth) {
  final parts = yearMonth.split('-');
  if (parts.length != 2) return yearMonth;

  final year = int.tryParse(parts[0]);
  final month = int.tryParse(parts[1]);
  if (year == null || month == null || month < 1 || month > 12) {
    return yearMonth;
  }

  return '${_polishMonthNames[month - 1]} $year';
}

/// Formats an epoch millisecond timestamp as `dd.MM.yyyy`.
String formatKttDate(int epochMs) {
  final date = DateTime.fromMillisecondsSinceEpoch(epochMs);
  final day = date.day.toString().padLeft(2, '0');
  final month = date.month.toString().padLeft(2, '0');
  final year = date.year.toString().padLeft(4, '0');
  return '$day.$month.$year';
}

/// Returns proper Polish pluralization for MultiSport check-ins.
String formatCheckInsCount(int count) {
  if (count == 1) return '1 wejście';
  final mod100 = count % 100;
  final mod10 = count % 10;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
    return '$count wejścia';
  }
  return '$count wejść';
}
