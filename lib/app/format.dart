import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

const _tr = 'tr_TR';
final _whole = NumberFormat('#,##0', _tr);
final _cents = NumberFormat('#,##0.00', _tr);
final _compact = NumberFormat.compact(locale: 'tr');

/// "1.250 ₺", kuruş varsa "1.250,40 ₺". [sign] ile + / − eklenir.
String money(double v, {bool sign = false}) {
  final kurus = (v.abs() * 100).round();
  final s = kurus % 100 == 0 ? _whole.format(kurus ~/ 100) : _cents.format(kurus / 100);
  final prefix = kurus == 0 ? '' : (v < 0 ? '−' : (sign ? '+' : ''));
  return '$prefix$s ₺';
}

/// Eksenler ve dar alanlar: "12 B", "1,4 Mn".
String compact(double v) => v.abs() < 10000 ? _whole.format(v.round()) : _compact.format(v);

String monthName(DateTime d) => DateFormat.MMMM(_tr).format(d);
String monthYear(DateTime d) => DateFormat.yMMMM(_tr).format(d);
String monthShort(DateTime d) => DateFormat.MMM(_tr).format(d);
String dayMonth(DateTime d) => DateFormat('d MMMM', _tr).format(d);
String dayMonthShort(DateTime d) => DateFormat('d MMM', _tr).format(d);

String relativeDay(DateTime d, {DateTime? now}) {
  final n = now ?? DateTime.now();
  final diff = DateTime.utc(d.year, d.month, d.day).difference(DateTime.utc(n.year, n.month, n.day)).inDays;
  return switch (diff) {
    0 => 'Bugün',
    -1 => 'Dün',
    1 => 'Yarın',
    > 1 && <= 30 => '$diff gün sonra',
    _ => d.year == n.year ? dayMonth(d) : DateFormat.yMMMMd(_tr).format(d),
  };
}

/// "1.250,40", "1250.4" ve "1.250" yazımlarını kabul eder. Geçersizse null.
double? parseMoney(String input) {
  var s = input.replaceAll(RegExp(r'[\s₺]'), '');
  if (s.isEmpty) return null;
  if (s.contains(',')) {
    s = s.replaceAll('.', '').replaceAll(',', '.');
  } else if (RegExp(r'^-?\d{1,3}(\.\d{3})+$').hasMatch(s)) {
    s = s.replaceAll('.', '');
  }
  final v = double.tryParse(s);
  return v == null || !v.isFinite ? null : v;
}

/// Düzenleme alanına yazılacak hali.
String moneyInput(double v) {
  final kurus = (v * 100).round();
  return kurus % 100 == 0 ? '${kurus ~/ 100}' : (kurus / 100).toStringAsFixed(2).replaceAll('.', ',');
}

final moneyFormatter = FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'));
final signedMoneyFormatter = FilteringTextInputFormatter.allow(RegExp(r'[-0-9.,]'));
