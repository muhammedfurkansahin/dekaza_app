import 'categories.dart';
import 'database/card_database.dart';
import 'schedule.dart';

/// Grafiklerin beslendiği saf hesaplamalar. Bakiye düzeltmeleri gelir/gider sayılmaz.

enum Span {
  hafta('Hafta'),
  ay('Ay'),
  yil('Yıl');

  const Span(this.label);
  final String label;
}

/// Yarı açık tarih aralığı: [start, end).
class DateSpan {
  final Span span;
  final DateTime start;
  final DateTime end;
  const DateSpan._(this.span, this.start, this.end);

  factory DateSpan.of(Span span, DateTime d) => switch (span) {
        Span.hafta => DateSpan._(span, DateTime(d.year, d.month, d.day - d.weekday + 1),
            DateTime(d.year, d.month, d.day - d.weekday + 8)),
        Span.ay => DateSpan._(span, DateTime(d.year, d.month), DateTime(d.year, d.month + 1)),
        Span.yil => DateSpan._(span, DateTime(d.year), DateTime(d.year + 1)),
      };

  DateSpan shift(int n) => switch (span) {
        Span.hafta => DateSpan.of(span, DateTime(start.year, start.month, start.day + 7 * n)),
        Span.ay => DateSpan.of(span, DateTime(start.year, start.month + n)),
        Span.yil => DateSpan.of(span, DateTime(start.year + n)),
      };

  bool contains(DateTime d) => !d.isBefore(start) && d.isBefore(end);

  /// Yaz saati geçişlerinden etkilenmeyen gün sayısı.
  int get days => dayDiff(start, end);
}

int dayDiff(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day).difference(DateTime.utc(a.year, a.month, a.day)).inDays;

class Totals {
  final double income;
  final double expense;
  const Totals(this.income, this.expense);
  double get net => income - expense;
}

bool _counts(Entry e) => e.category != balanceCategoryId;

List<Entry> entriesIn(Iterable<Entry> all, DateSpan s) =>
    [for (final e in all) if (_counts(e) && s.contains(e.transactionDate)) e];

Totals totalsOf(Iterable<Entry> entries) {
  var i = 0.0, x = 0.0;
  for (final e in entries.where(_counts)) {
    e.isIncome ? i += e.amount : x += e.amount;
  }
  return Totals(i, x);
}

/// Son [count] dönemin toplamları, eskiden yeniye.
List<(DateSpan, Totals)> history(List<Entry> all, DateSpan last, int count) => [
      for (var i = count - 1; i >= 0; i--)
        (last.shift(-i), totalsOf(entriesIn(all, last.shift(-i)))),
    ];

/// Kategoriye göre toplamlar, büyükten küçüğe.
List<MapEntry<String, double>> byCategory(Iterable<Entry> entries, {bool income = false}) {
  final m = <String, double>{};
  for (final e in entries.where((e) => _counts(e) && e.isIncome == income)) {
    m[e.category] = (m[e.category] ?? 0) + e.amount;
  }
  return m.entries.toList()..sort((a, b) => b.value.compareTo(a.value));
}

/// Aralığın her günü için gider toplamı.
List<double> dailyExpense(Iterable<Entry> all, DateSpan s) {
  final out = List.filled(s.days, 0.0);
  for (final e in all) {
    if (_counts(e) && !e.isIncome && s.contains(e.transactionDate)) {
      out[dayDiff(s.start, e.transactionDate)] += e.amount;
    }
  }
  return out;
}

List<double> cumulative(List<double> values) {
  var sum = 0.0;
  return [for (final v in values) sum += v];
}

/// Pazartesiden pazara, haftanın o gününe düşen ortalama gider. [until] sonrası sayılmaz.
List<double> weekdayAverage(Iterable<Entry> all, DateSpan s, DateTime until) {
  final daily = dailyExpense(all, s);
  final sum = List.filled(7, 0.0);
  final n = List.filled(7, 0);
  for (var i = 0; i < daily.length; i++) {
    final d = DateTime(s.start.year, s.start.month, s.start.day + i);
    if (d.isAfter(until)) break;
    sum[d.weekday - 1] += daily[i];
    n[d.weekday - 1]++;
  }
  return [for (var i = 0; i < 7; i++) n[i] == 0 ? 0 : sum[i] / n[i]];
}

/// Toplam bakiyenin verilen günlerin sonundaki değeri; bugünkü bakiyeden geriye doğru hesaplanır.
List<double> balanceAt(List<Entry> all, double currentBalance, List<DateTime> days) => [
      for (final d in days)
        all
            .where((e) => !e.transactionDate.isBefore(DateTime(d.year, d.month, d.day + 1)))
            .fold(currentBalance, (b, e) => b - (e.isIncome ? e.amount : -e.amount)),
    ];

/// Bugün dahil ayın kalanında günlük harcanabilecek tutar; bugünkü harcama gün başına geri eklenir.
double dailyAllowance({required double limit, required double spent, required double spentToday, required DateTime now}) {
  final left = limit - (spent - spentToday);
  final days = daysInMonth(now.year, now.month) - now.day + 1;
  return left / days - spentToday;
}

/// Aktif aboneliklerin aylık toplam karşılığı.
double monthlyCost(Iterable<Subscription> subs) =>
    subs.where((s) => s.active).fold(0, (t, s) => t + Period.parse(s.period).monthly(s.amount));
