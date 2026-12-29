import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../app/format.dart';
import '../../app/theme.dart';
import '../../controller/categories.dart';
import '../../controller/reports.dart';
import '../widget/common.dart';

/// Eksenin üst sınırını 1-2-5 adımlarına yuvarlar; en çok 4 aralık olur.
double niceStep(double maxValue) {
  if (maxValue <= 0) return 25;
  final raw = maxValue / 4;
  final mag = math.pow(10, (math.log(raw) / math.ln10).floor()).toDouble();
  for (final m in const [1, 2, 2.5, 5, 10]) {
    if (raw <= m * mag) return m * mag;
  }
  return 10 * mag;
}

FlGridData _grid(BuildContext context, double step) => FlGridData(
      drawVerticalLine: false,
      horizontalInterval: step,
      getDrawingHorizontalLine: (_) => FlLine(color: context.c.line, strokeWidth: 1),
    );

AxisTitles _left(BuildContext context, double step) => AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 46,
        interval: step,
        getTitlesWidget: (v, meta) => (v / step - (v / step).round()).abs() > .01
            ? const SizedBox()
            : SideTitleWidget(meta: meta, space: 8, child: Text(compact(v), style: context.t.labelSmall)),
      ),
    );

AxisTitles _bottom(BuildContext context, String? Function(int) label) => AxisTitles(
      sideTitles: SideTitles(
        showTitles: true,
        reservedSize: 26,
        interval: 1,
        getTitlesWidget: (v, meta) {
          final s = v == v.roundToDouble() ? label(v.round()) : null;
          return s == null
              ? const SizedBox()
              : SideTitleWidget(meta: meta, space: 8, child: Text(s, style: context.t.labelSmall));
        },
      ),
    );

const _none = AxisTitles();

LineTouchData _lineTouch(BuildContext context, String Function(int x) header, List<String> names) => LineTouchData(
      touchTooltipData: LineTouchTooltipData(
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        tooltipBorderRadius: BorderRadius.circular(12),
        getTooltipColor: (_) => context.c.cherry,
        getTooltipItems: (spots) => [
          for (final (i, s) in spots.indexed)
            LineTooltipItem(
              '${i == 0 ? '${header(s.x.round())}\n' : ''}${names.length > 1 ? '${names[s.barIndex]}: ' : ''}${money(s.y)}',
              context.t.labelMedium!.copyWith(color: Colors.white),
            ),
        ],
      ),
      getTouchedSpotIndicator: (bar, idx) => [
        for (final _ in idx)
          TouchedSpotIndicatorData(
            FlLine(color: context.c.muted, strokeWidth: 1),
            FlDotData(getDotPainter: (_, __, b, ___) => _dot(b.color!, context.c.surface)),
          ),
      ],
    );

FlDotPainter _dot(Color color, Color ring) =>
    FlDotCirclePainter(radius: 5, color: color, strokeWidth: 2, strokeColor: ring);

BarTooltipItem _barTip(BuildContext context, String s) =>
    BarTooltipItem(s, context.t.labelMedium!.copyWith(color: Colors.white), textAlign: TextAlign.start);

BarTouchData _barTouch(BuildContext context, String Function(int x, int rod) text) => BarTouchData(
      touchTooltipData: BarTouchTooltipData(
        fitInsideHorizontally: true,
        fitInsideVertically: true,
        tooltipBorderRadius: BorderRadius.circular(12),
        getTooltipColor: (_) => context.c.cherry,
        getTooltipItem: (g, _, __, i) => _barTip(context, text(g.x, i)),
      ),
    );

const _top = BorderRadius.vertical(top: Radius.circular(4));

/// Gelir ve gider yan yana, son dönemler.
class IncomeExpenseChart extends StatelessWidget {
  final List<(DateSpan, Totals)> data;
  final String Function(DateSpan) label;
  const IncomeExpenseChart({super.key, required this.data, required this.label});

  @override
  Widget build(BuildContext context) {
    final step = niceStep(data.fold(0, (m, e) => math.max(m, math.max(e.$2.income, e.$2.expense))));
    final top = data.fold(0.0, (m, e) => math.max(m, math.max(e.$2.income, e.$2.expense)));
    final c = context.c;
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 18, children: [LegendDot(c.income, 'Gelir'), LegendDot(c.expense, 'Gider')]),
      const SizedBox(height: 14),
      SizedBox(
        height: 200,
        child: BarChart(BarChartData(
          maxY: (top / step).ceil().clamp(1, 5) * step,
          gridData: _grid(context, step),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: _none,
            rightTitles: _none,
            leftTitles: _left(context, step),
            bottomTitles: _bottom(context, (i) => label(data[i].$1)),
          ),
          barTouchData: _barTouch(
              context,
              (x, _) => '${label(data[x].$1)}\nGelir: ${money(data[x].$2.income)}\n'
                  'Gider: ${money(data[x].$2.expense)}'),
          barGroups: [
            for (final (i, e) in data.indexed)
              BarChartGroupData(x: i, barsSpace: 2, barRods: [
                BarChartRodData(toY: e.$2.income, width: 12, color: c.income, borderRadius: _top),
                BarChartRodData(toY: e.$2.expense, width: 12, color: c.expense, borderRadius: _top),
              ]),
          ],
        )),
      ),
    ]);
  }
}

/// Dönem sonunda elde kalan: artı yukarı, eksi aşağı.
class NetChart extends StatelessWidget {
  final List<(DateSpan, Totals)> data;
  final String Function(DateSpan) label;
  const NetChart({super.key, required this.data, required this.label});

  @override
  Widget build(BuildContext context) {
    final hi = data.fold(0.0, (m, e) => math.max(m, e.$2.net));
    final lo = data.fold(0.0, (m, e) => math.min(m, e.$2.net));
    final step = niceStep(hi - lo);
    return SizedBox(
      height: 180,
      child: BarChart(BarChartData(
        maxY: math.max(1, (hi / step).ceil()) * step,
        minY: (lo / step).floor() * step,
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: step,
          getDrawingHorizontalLine: (v) =>
              FlLine(color: v.abs() < step / 100 ? context.c.muted : context.c.line, strokeWidth: 1),
        ),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: _none,
          rightTitles: _none,
          leftTitles: _left(context, step),
          bottomTitles: _bottom(context, (i) => label(data[i].$1)),
        ),
        barTouchData:
            _barTouch(context, (x, _) => '${label(data[x].$1)}\n${money(data[x].$2.net, sign: true)}'),
        barGroups: [
          for (final (i, e) in data.indexed)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: e.$2.net,
                width: 22,
                color: e.$2.net >= 0 ? context.c.income : context.c.expense,
                borderRadius: e.$2.net >= 0 ? _top : const BorderRadius.vertical(bottom: Radius.circular(4)),
              ),
            ]),
        ],
      )),
    );
  }
}

/// Tek serili sütunlar: günlük harcama ve haftanın günleri.
class ColumnsChart extends StatelessWidget {
  final List<double> values;
  final String? Function(int) axis;
  final String Function(int) tip;

  /// En yüksek sütun vurgulanır, kalanlar geri çekilir.
  const ColumnsChart({super.key, required this.values, required this.axis, required this.tip});

  @override
  Widget build(BuildContext context) {
    final top = values.fold(0.0, math.max);
    final step = niceStep(top);
    return SizedBox(
      height: 180,
      child: BarChart(BarChartData(
        maxY: (top / step).ceil().clamp(1, 5) * step,
        gridData: _grid(context, step),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: _none,
          rightTitles: _none,
          leftTitles: _left(context, step),
          bottomTitles: _bottom(context, axis),
        ),
        barTouchData: _barTouch(context, (x, _) => '${tip(x)}\n${money(values[x])}'),
        barGroups: [
          for (final (i, v) in values.indexed)
            BarChartGroupData(x: i, barRods: [
              BarChartRodData(
                toY: v,
                width: 22,
                borderRadius: _top,
                color: v == top ? context.c.expense : context.c.expense.withValues(alpha: .38),
              ),
            ]),
        ],
      )),
    );
  }
}

/// Birikimli harcama: bu dönem, önceki dönem ve varsa bütçe sınırı.
class CumulativeChart extends StatelessWidget {
  final List<double> current;
  final List<double> previous;
  final double? limit;
  final String? Function(int) axis;
  final String Function(int) tip;
  final String currentName, previousName;
  const CumulativeChart({
    super.key,
    required this.current,
    required this.previous,
    required this.axis,
    required this.tip,
    required this.currentName,
    required this.previousName,
    this.limit,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.c;
    final top = [...current, ...previous, limit ?? 0.0].fold(0.0, math.max);
    final step = niceStep(top);
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Wrap(spacing: 18, children: [
        LegendDot(c.expense, currentName),
        if (previous.isNotEmpty) LegendDot(c.muted.withValues(alpha: .6), previousName),
      ]),
      const SizedBox(height: 14),
      SizedBox(
        height: 200,
        child: LineChart(LineChartData(
          minX: 0,
          maxX: math.max(1, math.max(current.length, previous.length) - 1).toDouble(),
          minY: 0,
          maxY: (top / step).ceil().clamp(1, 5) * step,
          gridData: _grid(context, step),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            topTitles: _none,
            rightTitles: _none,
            leftTitles: _left(context, step),
            bottomTitles: _bottom(context, axis),
          ),
          extraLinesData: ExtraLinesData(horizontalLines: [
            if (limit != null)
              HorizontalLine(
                y: limit!,
                color: c.muted,
                strokeWidth: 1.5,
                dashArray: const [6, 4],
                label: HorizontalLineLabel(
                  show: true,
                  alignment: Alignment.topLeft,
                  padding: const EdgeInsets.only(left: 4, bottom: 3),
                  style: context.t.labelSmall,
                  labelResolver: (_) => 'Bütçe ${money(limit!)}',
                ),
              ),
          ]),
          lineTouchData: _lineTouch(context, tip, [previousName, currentName]),
          lineBarsData: [
            LineChartBarData(
              spots: [for (final (i, v) in previous.indexed) FlSpot(i.toDouble(), v)],
              color: c.muted.withValues(alpha: .6),
              barWidth: 2,
              isStrokeCapRound: true,
              dotData: const FlDotData(show: false),
            ),
            LineChartBarData(
              spots: [for (final (i, v) in current.indexed) FlSpot(i.toDouble(), v)],
              color: c.expense,
              barWidth: 3,
              isStrokeCapRound: true,
              belowBarData: BarAreaData(show: true, color: c.expense.withValues(alpha: .1)),
              dotData: FlDotData(
                checkToShowDot: (s, b) => s == b.spots.last,
                getDotPainter: (_, __, ___, ____) => _dot(c.expense, c.surface),
              ),
            ),
          ],
        )),
      ),
    ]);
  }
}

/// Toplam varlığın zaman içindeki seyri.
class BalanceChart extends StatelessWidget {
  final List<double> values;
  final String? Function(int) axis;
  final String Function(int) tip;
  const BalanceChart({super.key, required this.values, required this.axis, required this.tip});

  @override
  Widget build(BuildContext context) {
    final color = context.c.series[0];
    final hi = values.reduce(math.max), lo = values.reduce(math.min);
    final spread = hi - lo;
    final step = niceStep(spread == 0 ? hi.abs() : spread);
    // Çizgi grafiğin tabanı sıfır olmak zorunda değil; değişim görünür kalsın.
    final minY = (lo / step).floor() * step;
    final maxY = math.max((hi / step).ceil() * step, minY + step);
    return SizedBox(
      height: 190,
      child: LineChart(LineChartData(
        minX: 0,
        maxX: math.max(1, values.length - 1).toDouble(),
        minY: minY,
        maxY: maxY,
        gridData: _grid(context, step),
        borderData: FlBorderData(show: false),
        titlesData: FlTitlesData(
          topTitles: _none,
          rightTitles: _none,
          leftTitles: _left(context, step),
          bottomTitles: _bottom(context, axis),
        ),
        lineTouchData: _lineTouch(context, tip, const ['']),
        lineBarsData: [
          LineChartBarData(
            spots: [for (final (i, v) in values.indexed) FlSpot(i.toDouble(), v)],
            color: color,
            barWidth: 2.5,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(show: true, color: color.withValues(alpha: .1)),
            dotData: FlDotData(
              checkToShowDot: (s, b) => s == b.spots.last,
              getDotPainter: (_, __, ___, ____) => _dot(color, context.c.surface),
            ),
          ),
        ],
      )),
    );
  }
}

/// Halka ve yanında tutarlı liste. İlk 6 kategori ayrı, kalanı "Diğerleri".
class CategoryDonut extends StatefulWidget {
  final List<MapEntry<String, double>> data;
  final bool income;
  const CategoryDonut({super.key, required this.data, required this.income});

  @override
  State<CategoryDonut> createState() => _CategoryDonutState();
}

class _CategoryDonutState extends State<CategoryDonut> {
  int? touched;

  @override
  void didUpdateWidget(CategoryDonut old) {
    super.didUpdateWidget(old);
    touched = null;
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.data.fold(0.0, (t, e) => t + e.value);
    final used = <int>{};
    final parts = <(String, double, Color)>[];
    for (final e in widget.data.take(6)) {
      final cat = categoryById(e.key, income: widget.income);
      // Kategorinin rengi sabittir; aynı renk halkada zaten varsa sıradaki boş renge geçer.
      var slot = cat.slot;
      while (!used.add(slot)) {
        slot = (slot + 1) % context.c.series.length;
      }
      parts.add((cat.name, e.value, context.c.series[slot]));
    }
    final rest = widget.data.skip(6).fold(0.0, (t, e) => t + e.value);
    if (rest > 0) parts.add(('Diğerleri', rest, context.c.muted));
    final sel = touched != null && touched! < parts.length ? parts[touched!] : null;

    return Column(children: [
      SizedBox(
        height: 210,
        child: Stack(alignment: Alignment.center, children: [
          PieChart(PieChartData(
            sectionsSpace: 2,
            centerSpaceRadius: 70,
            startDegreeOffset: -90,
            pieTouchData: PieTouchData(touchCallback: (e, r) {
              if (e is! FlTapUpEvent) return;
              final i = r?.touchedSection?.touchedSectionIndex ?? -1;
              setState(() => touched = i < 0 || i == touched ? null : i);
            }),
            sections: [
              for (final (i, p) in parts.indexed)
                PieChartSectionData(
                  value: p.$2,
                  color: sel == null || i == touched ? p.$3 : p.$3.withValues(alpha: .35),
                  radius: i == touched ? 32 : 26,
                  showTitle: false,
                ),
            ],
          )),
          SizedBox(
            width: 116,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(sel?.$1 ?? 'Toplam', style: context.t.bodySmall),
              FittedBox(child: Text(money((sel?.$2 ?? total).roundToDouble()), style: context.t.headlineMedium)),
            ]),
          ),
        ]),
      ),
      const SizedBox(height: 14),
      for (final (i, p) in parts.indexed)
        InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: () => setState(() => touched = i == touched ? null : i),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 7),
            child: Row(children: [
              Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(color: p.$3, borderRadius: BorderRadius.circular(3.5))),
              const SizedBox(width: 10),
              Expanded(child: Text(p.$1, style: context.t.titleSmall)),
              Text(money(p.$2), style: context.t.labelLarge!.copyWith(fontSize: 14)),
              SizedBox(
                width: 48,
                child: Text('%${(p.$2 / total * 100).round()}', textAlign: TextAlign.end, style: context.t.labelSmall),
              ),
            ]),
          ),
        ),
    ]);
  }
}

Color _heat(BuildContext context, double v, double max) => v <= 0 || max <= 0
    ? context.c.raised
    // Karekök ölçek: tek büyük harcama diğer günleri silikleştirmesin.
    : context.c.heat[(math.sqrt(v / max) * 5).ceil().clamp(1, 5) - 1];

class _HeatLegend extends StatelessWidget {
  const _HeatLegend();
  @override
  Widget build(BuildContext context) => Row(children: [
        Text('Az', style: context.t.labelSmall),
        const SizedBox(width: 6),
        for (final color in [context.c.raised, ...context.c.heat])
          Container(
            width: 16,
            height: 10,
            margin: const EdgeInsets.only(right: 2),
            decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(3)),
          ),
        const SizedBox(width: 4),
        Text('Çok', style: context.t.labelSmall),
      ]);
}

/// Ay takvimi; koyu gün daha çok harcanan gün. Güne dokununca tutarı yazar.
class MonthHeatmap extends StatefulWidget {
  final DateSpan month;
  final List<double> daily;
  final DateTime now;
  const MonthHeatmap({super.key, required this.month, required this.daily, required this.now});

  @override
  State<MonthHeatmap> createState() => _MonthHeatmapState();
}

class _MonthHeatmapState extends State<MonthHeatmap> {
  int? selected;

  @override
  void didUpdateWidget(MonthHeatmap old) {
    super.didUpdateWidget(old);
    if (old.month.start != widget.month.start) selected = null;
  }

  @override
  Widget build(BuildContext context) {
    final max = widget.daily.fold(0.0, math.max);
    final lead = widget.month.start.weekday - 1;
    final cells = lead + widget.daily.length;
    final today = widget.month.contains(widget.now) ? widget.now.day - 1 : null;
    DateTime day(int i) => DateTime(widget.month.start.year, widget.month.start.month, i + 1);

    Widget cell(int i) {
      if (i < 0 || i >= widget.daily.length) return const SizedBox();
      final v = widget.daily[i];
      final color = _heat(context, v, max);
      final on = v <= 0 ? context.c.muted : (color.computeLuminance() > .3 ? AppColors.light.ink : Colors.white);
      return Semantics(
        label: '${dayMonth(day(i))}, ${money(v)}',
        button: true,
        excludeSemantics: true,
        child: GestureDetector(
          onTap: () => setState(() => selected = i == selected ? null : i),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(9),
              border: i == selected || i == today
                  ? Border.all(color: i == selected ? context.c.ink : context.c.muted, width: i == selected ? 2 : 1.2)
                  : null,
            ),
            child: Text('${i + 1}', style: context.t.labelSmall!.copyWith(color: on)),
          ),
        ),
      );
    }

    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Row(children: [
        for (final d in const ['Pzt', 'Sal', 'Çar', 'Per', 'Cum', 'Cmt', 'Paz'])
          Expanded(child: Center(child: Text(d, style: context.t.labelSmall))),
      ]),
      const SizedBox(height: 6),
      for (var row = 0; row < (cells / 7).ceil(); row++)
        SizedBox(
          height: 42,
          child: Row(children: [
            for (var col = 0; col < 7; col++)
              Expanded(child: Padding(padding: const EdgeInsets.all(2), child: SizedBox.expand(child: cell(row * 7 + col - lead)))),
          ]),
        ),
      const SizedBox(height: 10),
      Row(children: [
        const _HeatLegend(),
        const Spacer(),
        if (selected != null)
          Text('${dayMonth(day(selected!))}: ${money(widget.daily[selected!])}', style: context.t.titleSmall),
      ]),
    ]);
  }
}

/// Yılın her günü küçük bir kare; sütunlar hafta.
class YearHeatmap extends StatelessWidget {
  final DateSpan year;
  final List<double> daily;
  const YearHeatmap({super.key, required this.year, required this.daily});

  static const _cell = 13.0, _gap = 2.0;

  @override
  Widget build(BuildContext context) {
    final lead = year.start.weekday - 1;
    final weeks = ((lead + daily.length) / 7).ceil();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        // Yıl sürüyorsa bugünün olduğu yerden başla.
        reverse: DateTime.now().year == year.start.year && DateTime.now().month > 6,
        child: Semantics(
          label: '${year.start.year} yılı günlük harcama ısı haritası',
          child: CustomPaint(
            size: Size(weeks * (_cell + _gap), 7 * (_cell + _gap) + 18),
            painter: _YearPainter(
              start: year.start,
              lead: lead,
              colors: () {
                final max = daily.fold(0.0, math.max);
                return [for (final v in daily) _heat(context, v, max)];
              }(),
              label: context.t.labelSmall!,
            ),
          ),
        ),
      ),
      const SizedBox(height: 10),
      const _HeatLegend(),
    ]);
  }
}

class _YearPainter extends CustomPainter {
  final DateTime start;
  final int lead;
  final List<Color> colors;
  final TextStyle label;
  _YearPainter({required this.start, required this.lead, required this.colors, required this.label});

  @override
  void paint(Canvas canvas, Size size) {
    const pitch = YearHeatmap._cell + YearHeatmap._gap;
    for (var i = 0; i < colors.length; i++) {
      final n = i + lead;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            Rect.fromLTWH(n ~/ 7 * pitch, 18 + n % 7 * pitch, YearHeatmap._cell, YearHeatmap._cell),
            const Radius.circular(3.5)),
        Paint()..color = colors[i],
      );
    }
    for (var m = 1; m <= 12; m++) {
      final first = DateTime(start.year, m);
      TextPainter(text: TextSpan(text: monthShort(first), style: label), textDirection: TextDirection.ltr)
        ..layout()
        ..paint(canvas, Offset((dayDiff(start, first) + lead) ~/ 7 * pitch, 0));
    }
  }

  @override
  bool shouldRepaint(_YearPainter old) => true;
}

/// Bir bütünün parçaları: hesaplara göre harcama dağılımı.
class ShareBar extends StatelessWidget {
  final List<(String, double, Color)> parts;
  const ShareBar({super.key, required this.parts});

  @override
  Widget build(BuildContext context) {
    final total = parts.fold(0.0, (t, p) => t + p.$2);
    return Column(children: [
      SizedBox(
        height: 28,
        child: Row(children: [
          for (final (i, p) in parts.indexed) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              flex: math.max(1, (p.$2 / total * 1000).round()),
              child: Container(decoration: BoxDecoration(color: p.$3, borderRadius: BorderRadius.circular(5))),
            ),
          ],
        ]),
      ),
      const SizedBox(height: 12),
      for (final p in parts)
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 5),
          child: Row(children: [
            Expanded(child: LegendDot(p.$3, p.$1)),
            Text(money(p.$2), style: context.t.labelLarge!.copyWith(fontSize: 14)),
            SizedBox(
              width: 48,
              child: Text('%${(p.$2 / total * 100).round()}', textAlign: TextAlign.end, style: context.t.labelSmall),
            ),
          ]),
        ),
    ]);
  }
}

/// Özet ekranının üstündeki ay çizgisi: vişne zeminde birikimli harcama.
class HeroLine extends StatelessWidget {
  final List<double> values;
  final int days;
  final double? limit;
  const HeroLine({super.key, required this.values, required this.days, this.limit});

  @override
  Widget build(BuildContext context) {
    const line = Color(0xFFFF6B76);
    final top = math.max(values.fold(0.0, math.max), limit ?? 0);
    final soft = context.t.labelSmall!.copyWith(color: const Color(0xFFDDB6C0));
    return SizedBox(
      height: 150,
      child: LineChart(LineChartData(
        minX: 0,
        maxX: (days - 1).toDouble(),
        minY: 0,
        maxY: top <= 0 ? 1 : top * 1.22,
        gridData: const FlGridData(show: false),
        borderData: FlBorderData(show: false),
        titlesData: const FlTitlesData(show: false),
        extraLinesData: ExtraLinesData(horizontalLines: [
          if (limit != null)
            HorizontalLine(
              y: limit!,
              color: const Color(0xFFDDB6C0),
              strokeWidth: 1.5,
              dashArray: const [6, 4],
              label: HorizontalLineLabel(
                show: true,
                alignment: Alignment.topLeft,
                padding: const EdgeInsets.only(left: 20, bottom: 3),
                style: soft,
                labelResolver: (_) => 'Bütçe ${money(limit!)}',
              ),
            ),
        ]),
        lineTouchData: LineTouchData(
          getTouchedSpotIndicator: (_, idx) => [
            for (final _ in idx)
              TouchedSpotIndicatorData(const FlLine(color: Color(0x66FFFFFF), strokeWidth: 1),
                  FlDotData(getDotPainter: (_, __, ___, ____) => _dot(line, context.c.cherry))),
          ],
          touchTooltipData: LineTouchTooltipData(
            fitInsideHorizontally: true,
            fitInsideVertically: true,
            tooltipBorderRadius: BorderRadius.circular(12),
            getTooltipColor: (_) => Colors.white,
            getTooltipItems: (s) => [
              for (final p in s)
                LineTooltipItem('Ayın ${p.x.round() + 1}. günü\n${money(p.y)}',
                    context.t.labelMedium!.copyWith(color: AppColors.light.ink)),
            ],
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: [for (final (i, v) in values.indexed) FlSpot(i.toDouble(), v)],
            color: line,
            barWidth: 3,
            isStrokeCapRound: true,
            belowBarData: BarAreaData(show: true, color: line.withValues(alpha: .16)),
            dotData: FlDotData(
              checkToShowDot: (s, b) => s == b.spots.last,
              getDotPainter: (_, __, ___, ____) => _dot(line, context.c.cherry),
            ),
          ),
        ],
      )),
    );
  }
}
