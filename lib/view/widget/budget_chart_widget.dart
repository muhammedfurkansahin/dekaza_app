import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as db;
import 'package:intl/intl.dart';

enum BudgetChartFilter {
  all,
  income,
  expense,
}

class BudgetChartWidget extends StatefulWidget {
  final List<db.Transaction> transactions;
  final String title;
  final Color incomeColor;
  final Color expenseColor;
  final double height;
  final int? cardId; // Belirli bir kartın işlemlerini göstermek için kullanılabilir

  const BudgetChartWidget({
    Key? key,
    required this.transactions,
    this.title = 'Bütçe Durumu',
    this.incomeColor = Colors.green,
    this.expenseColor = Colors.red,
    this.height = 300,
    this.cardId,
  }) : super(key: key);

  @override
  State<BudgetChartWidget> createState() => _BudgetChartWidgetState();
}

class _BudgetChartWidgetState extends State<BudgetChartWidget> {
  BudgetChartFilter _currentFilter = BudgetChartFilter.all;
  final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);

  @override
  Widget build(BuildContext context) {
    // Filtrelenen işlemleri alalım
    final filteredTransactions = _getFilteredTransactions();

    // Gelir ve gider toplamlarını hesaplayalım
    final totalIncome = _calculateTotalIncome();
    final totalExpense = _calculateTotalExpense();
    final balance = totalIncome - totalExpense;

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık ve filtreleme butonları
          LayoutBuilder(builder: (context, constraints) {
            return constraints.maxWidth > 500
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      Row(
                        children: [
                          _buildFilterChip(BudgetChartFilter.all, 'Tümü'),
                          const SizedBox(width: 8),
                          _buildFilterChip(BudgetChartFilter.income, 'Gelir'),
                          const SizedBox(width: 8),
                          _buildFilterChip(BudgetChartFilter.expense, 'Gider'),
                        ],
                      ),
                    ],
                  )
                : Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.title,
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            _buildFilterChip(BudgetChartFilter.all, 'Tümü'),
                            const SizedBox(width: 8),
                            _buildFilterChip(BudgetChartFilter.income, 'Gelir'),
                            const SizedBox(width: 8),
                            _buildFilterChip(BudgetChartFilter.expense, 'Gider'),
                          ],
                        ),
                      ),
                    ],
                  );
          }),

          const SizedBox(height: 16),

          // Özet bilgiler
          LayoutBuilder(builder: (context, constraints) {
            return constraints.maxWidth > 350
                ? Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummaryItem('Gelir', totalIncome, widget.incomeColor),
                      _buildSummaryItem('Gider', totalExpense, widget.expenseColor),
                      _buildSummaryItem('Bakiye', balance, balance >= 0 ? widget.incomeColor : widget.expenseColor),
                    ],
                  )
                : Column(
                    children: [
                      _buildSummaryItem('Gelir', totalIncome, widget.incomeColor),
                      const SizedBox(height: 8),
                      _buildSummaryItem('Gider', totalExpense, widget.expenseColor),
                      const SizedBox(height: 8),
                      _buildSummaryItem('Bakiye', balance, balance >= 0 ? widget.incomeColor : widget.expenseColor),
                    ],
                  );
          }),

          const SizedBox(height: 20),

          // Grafik
          Expanded(
            child: filteredTransactions.isEmpty ? const Center(child: Text('Gösterilecek veri bulunamadı')) : _buildChart(),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BudgetChartFilter filter, String label) {
    final isSelected = _currentFilter == filter;
    return FilterChip(
      selected: isSelected,
      label: Text(label),
      backgroundColor: Colors.grey[200],
      selectedColor: _getColorForFilter(filter).withOpacity(0.2),
      labelStyle: TextStyle(
        color: isSelected ? _getColorForFilter(filter) : Colors.black,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      onSelected: (selected) {
        setState(() {
          _currentFilter = filter;
        });
      },
    );
  }

  Color _getColorForFilter(BudgetChartFilter filter) {
    switch (filter) {
      case BudgetChartFilter.income:
        return widget.incomeColor;
      case BudgetChartFilter.expense:
        return widget.expenseColor;
      default:
        return Colors.blue;
    }
  }

  Widget _buildSummaryItem(String label, double amount, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 4),
        Text(
          currencyFormat.format(amount),
          style: TextStyle(fontSize: 16, color: color, fontWeight: FontWeight.bold),
        ),
      ],
    );
  }

  Widget _buildChart() {
    switch (_currentFilter) {
      case BudgetChartFilter.all:
        return _buildLineChart();
      case BudgetChartFilter.income:
        return _buildLineChart(onlyIncome: true);
      case BudgetChartFilter.expense:
        return _buildLineChart(onlyExpense: true);
    }
  }

  Widget _buildLineChart({bool onlyIncome = false, bool onlyExpense = false}) {
    final filteredTransactions = _getFilteredTransactions();

    // İşlemler yoksa
    if (filteredTransactions.isEmpty) {
      return const Center(child: Text('Bu kategoride işlem bulunmuyor'));
    }

    // Tarihe göre sıralayalım (eskiden yeniye)
    filteredTransactions.sort((a, b) => a.transactionDate.compareTo(b.transactionDate));

    // Son 10 işlemi gösterelim, yeterli işlem yoksa tümünü gösterelim
    final displayCount = filteredTransactions.length > 10 ? 10 : filteredTransactions.length;
    final displayTransactions = filteredTransactions.length > displayCount ? filteredTransactions.sublist(filteredTransactions.length - displayCount) : filteredTransactions;

    // Gelir ve gider noktaları için ayrı listeler
    final List<FlSpot> incomeSpots = [];
    final List<FlSpot> expenseSpots = [];

    // İşlemleri grafik noktalarına dönüştürelim
    for (int i = 0; i < displayTransactions.length; i++) {
      final transaction = displayTransactions[i];
      final spot = FlSpot(i.toDouble(), transaction.amount);

      if (transaction.isIncome) {
        incomeSpots.add(spot);
      } else {
        expenseSpots.add(spot);
      }
    }

    // Grafik y-ekseni için maksimum değer
    final maxY = _getMaxAmount(displayTransactions) * 1.2;

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: true,
          horizontalInterval: maxY / 5,
          getDrawingHorizontalLine: (value) {
            return FlLine(
              color: Colors.grey.withOpacity(0.3),
              strokeWidth: 1,
            );
          },
          getDrawingVerticalLine: (value) {
            return FlLine(
              color: Colors.grey.withOpacity(0.3),
              strokeWidth: 1,
            );
          },
        ),
        titlesData: FlTitlesData(
          show: true,
          rightTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: AxisTitles(sideTitles: SideTitles(showTitles: false)),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 30,
              interval: 1,
              getTitlesWidget: (value, meta) {
                if (value.toInt() >= 0 && value.toInt() < displayTransactions.length) {
                  final transaction = displayTransactions[value.toInt()];
                  final date = DateFormat('dd/MM').format(transaction.transactionDate);
                  return Padding(
                    padding: const EdgeInsets.only(top: 8.0),
                    child: Text(
                      date,
                      style: const TextStyle(fontSize: 10),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              interval: maxY / 5,
              getTitlesWidget: (value, meta) {
                return Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: Text(
                    '₺${value.toInt()}',
                    style: const TextStyle(fontSize: 10),
                  ),
                );
              },
              reservedSize: 40,
            ),
          ),
        ),
        borderData: FlBorderData(show: true, border: Border.all(color: Colors.grey.withOpacity(0.5))),
        minX: 0,
        maxX: (displayTransactions.length - 1).toDouble(),
        minY: 0,
        maxY: maxY,
        lineTouchData: LineTouchData(
          enabled: true,
          touchTooltipData: LineTouchTooltipData(
            getTooltipItems: (touchedSpots) {
              return touchedSpots.map((touchedSpot) {
                final transaction = displayTransactions[touchedSpot.x.toInt()];
                final color = transaction.isIncome ? widget.incomeColor : widget.expenseColor;
                return LineTooltipItem(
                  '${transaction.description}\n${currencyFormat.format(touchedSpot.y)}',
                  TextStyle(color: color, fontWeight: FontWeight.bold),
                );
              }).toList();
            },
          ),
        ),
        lineBarsData: [
          // Gelir çizgisi
          if (incomeSpots.isNotEmpty && !onlyExpense)
            LineChartBarData(
              spots: incomeSpots,
              isCurved: true,
              color: widget.incomeColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: widget.incomeColor.withOpacity(0.2),
              ),
            ),
          // Gider çizgisi
          if (expenseSpots.isNotEmpty && !onlyIncome)
            LineChartBarData(
              spots: expenseSpots,
              isCurved: true,
              color: widget.expenseColor,
              barWidth: 3,
              isStrokeCapRound: true,
              dotData: FlDotData(show: true),
              belowBarData: BarAreaData(
                show: true,
                color: widget.expenseColor.withOpacity(0.2),
              ),
            ),
        ],
      ),
    );
  }

  double _calculateTotalIncome() {
    return widget.transactions.where((t) => t.isIncome).fold(0, (sum, t) => sum + t.amount);
  }

  double _calculateTotalExpense() {
    return widget.transactions.where((t) => !t.isIncome).fold(0, (sum, t) => sum + t.amount);
  }

  List<db.Transaction> _getFilteredTransactions() {
    // Önce tüm işlemleri alırız, sonra istenen karta filtreleriz
    List<db.Transaction> result = widget.cardId != null ? widget.transactions.where((t) => t.cardId == widget.cardId).toList() : widget.transactions;

    // Sonra gelir/gider filtresini uygularız
    switch (_currentFilter) {
      case BudgetChartFilter.income:
        return result.where((t) => t.isIncome).toList();
      case BudgetChartFilter.expense:
        return result.where((t) => !t.isIncome).toList();
      default:
        return result;
    }
  }

  double _getMaxAmount(List<db.Transaction> transactions) {
    if (transactions.isEmpty) return 100; // Varsayılan değer
    return transactions.map((t) => t.amount).reduce((a, b) => a > b ? a : b);
  }
}
