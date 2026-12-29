import 'package:dekaza_app/app/format.dart';
import 'package:dekaza_app/controller/categories.dart';
import 'package:dekaza_app/controller/database/card_database.dart';
import 'package:dekaza_app/controller/reports.dart';
import 'package:dekaza_app/controller/schedule.dart';
import 'package:dekaza_app/controller/widget_bridge.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

Entry entry(double amount, DateTime date, {bool income = false, String category = 'gida'}) => Entry(
    id: 0, cardId: 1, amount: amount, description: '', isIncome: income, category: category, transactionDate: date);

void main() {
  setUpAll(() => initializeDateFormatting('tr_TR'));

  test('tutar ayrıştırma ve yazma', () {
    expect(parseMoney('1.250,40'), 1250.40);
    expect(parseMoney('1.250'), 1250);
    expect(parseMoney('1250.4'), 1250.4);
    expect(parseMoney('-3.000'), -3000);
    expect(parseMoney('12,'), 12);
    expect(parseMoney(''), isNull);
    expect(parseMoney('1,2,3'), isNull);
    expect(money(1250.4), '1.250,40 ₺');
    expect(money(-1250), '−1.250 ₺');
    expect(money(0.004, sign: true), '0 ₺');
    expect(parseMoney(moneyInput(1234.5)), 1234.5);
  });

  test('ayın 31\'i kısa aylarda sona çekilir ve geri döner', () {
    final feb = nextOccurrence(DateTime(2026, 1, 31), Period.aylik, 31);
    expect(feb, DateTime(2026, 2, 28));
    expect(nextOccurrence(feb, Period.aylik, 31), DateTime(2026, 3, 31));
    expect(nextOccurrence(DateTime(2028, 2, 29), Period.yillik, 29), DateTime(2029, 2, 28));
    expect(nextOccurrence(DateTime(2026, 12, 15), Period.aylik, 15), DateTime(2027, 1, 15));
    expect(nextOccurrence(DateTime(2026, 12, 28), Period.haftalik, 28), DateTime(2027, 1, 4));
  });

  test('dönemler ve bakiye düzeltmesinin dışarıda kalması', () {
    final m = DateSpan.of(Span.ay, DateTime(2026, 3, 31));
    expect(m.shift(-1).start, DateTime(2026, 2));
    expect(m.shift(-1).days, 28);
    final w = DateSpan.of(Span.hafta, DateTime(2026, 3, 1)); // pazar
    expect(w.start, DateTime(2026, 2, 23));
    expect(w.days, 7);

    final all = [
      entry(100, DateTime(2026, 3, 1)),
      entry(50, DateTime(2026, 3, 31, 23, 59)),
      entry(999, DateTime(2026, 4, 1)),
      entry(5000, DateTime(2026, 3, 2), income: true, category: balanceCategoryId),
      entry(700, DateTime(2026, 3, 2), income: true, category: 'maas'),
    ];
    final t = totalsOf(entriesIn(all, m));
    expect(t.expense, 150);
    expect(t.income, 700);
    final d = dailyExpense(all, m);
    expect(d.length, 31);
    expect(d.first, 100);
    expect(d.last, 50);
    expect(cumulative([1, 2, 3]), [1, 3, 6]);
  });

  test('bakiye geçmişi geriye doğru hesaplanır', () {
    final all = [
      entry(1000, DateTime(2026, 3, 1), income: true, category: balanceCategoryId),
      entry(200, DateTime(2026, 3, 5, 14)),
    ];
    expect(balanceAt(all, 800, [DateTime(2026, 2, 28), DateTime(2026, 3, 4), DateTime(2026, 3, 5)]), [0, 1000, 800]);
  });

  test('günlük pay', () {
    // 30 günlük ayın 21'i: 10 gün kaldı, önceki günlerden 2000 kaldı, bugün 50 harcandı.
    expect(dailyAllowance(limit: 3000, spent: 1050, spentToday: 50, now: DateTime(2026, 4, 21)), 150);
  });

  test('hafta günü ortalaması gelecek günleri saymaz', () {
    final m = DateSpan.of(Span.ay, DateTime(2026, 6, 1)); // pazartesi başlar
    final avg = weekdayAverage([entry(100, DateTime(2026, 6, 1))], m, DateTime(2026, 6, 10));
    expect(avg[0], 50); // iki pazartesi geçti
  });

  test('widget kuyruğu', () {
    const raw = '[{"id":"a","k":5050,"in":false,"t":0},{"id":"b","k":100,"in":true,"t":0}]';
    final p = parsePending(raw);
    expect(p.first.amount, 50.5);
    expect(p.last.isIncome, true);
    expect(parsePending(removePending(raw, {'a'})).single.id, 'b');
    expect(parsePending('bozuk'), isEmpty);
    expect(parsePending(null), isEmpty);
  });
}
