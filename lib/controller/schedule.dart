/// Abonelik yenileme dönemleri. `name` veritabanında saklanır.
enum Period {
  haftalik('Haftalık', 'hafta'),
  aylik('Aylık', 'ay'),
  yillik('Yıllık', 'yıl');

  const Period(this.label, this.unit);
  final String label;
  final String unit;

  static Period parse(String v) => values.firstWhere((p) => p.name == v, orElse: () => aylik);

  /// Aynı tutarın aylık karşılığı.
  double monthly(double amount) => switch (this) {
        haftalik => amount * 52 / 12,
        aylik => amount,
        yillik => amount / 12,
      };
}

DateTime dayOf(DateTime d) => DateTime(d.year, d.month, d.day);

int daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// Bir sonraki ödeme günü. Ayın 31'inde başlayan abonelik kısa aylarda ayın
/// son gününe çekilir, uzun ayda tekrar 31'ine döner; bu yüzden [anchorDay] gerekir.
DateTime nextOccurrence(DateTime from, Period period, int anchorDay) {
  switch (period) {
    case Period.haftalik:
      return DateTime(from.year, from.month, from.day + 7);
    case Period.aylik:
    case Period.yillik:
      final first = DateTime(from.year, from.month + (period == Period.aylik ? 1 : 12));
      final last = daysInMonth(first.year, first.month);
      return DateTime(first.year, first.month, anchorDay > last ? last : anchorDay);
  }
}
