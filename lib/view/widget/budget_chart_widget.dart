import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_charts/charts.dart';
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
    // Ekran boyutlarını MediaQuery ile alalım
    final screenSize = MediaQuery.of(context).size;
    final isSmallScreen = screenSize.width < 600;
    final isVerySmallScreen = screenSize.width < 350;

    // Filtrelenen işlemleri alalım
    final filteredTransactions = _getFilteredTransactions();

    // Gelir ve gider toplamlarını hesaplayalım
    final totalIncome = _calculateTotalIncome();
    final totalExpense = _calculateTotalExpense();
    final balance = totalIncome - totalExpense;

    return Container(
      height: widget.height,
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Başlık ve filtreleme butonları
          isSmallScreen
              ? Column(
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
                )
              : Row(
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
                ),

          const SizedBox(height: 16),

          // Özet bilgiler
          isVerySmallScreen
              ? Column(
                  children: [
                    _buildSummaryItem('Gelir', totalIncome, widget.incomeColor),
                    const SizedBox(height: 8),
                    _buildSummaryItem('Gider', totalExpense, widget.expenseColor),
                    const SizedBox(height: 8),
                    _buildSummaryItem('Bakiye', balance, balance >= 0 ? widget.incomeColor : widget.expenseColor),
                  ],
                )
              : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _buildSummaryItem('Gelir', totalIncome, widget.incomeColor),
                    _buildSummaryItem('Gider', totalExpense, widget.expenseColor),
                    _buildSummaryItem('Bakiye', balance, balance >= 0 ? widget.incomeColor : widget.expenseColor),
                  ],
                ),

          const SizedBox(height: 20),

          // Grafik
          Expanded(
            child: filteredTransactions.isEmpty ? const Center(child: Text('Gösterilecek veri bulunamadı')) : _buildChart(isSmallScreen),
          ),
        ],
      ),
    );
  }

  Widget _buildFilterChip(BudgetChartFilter filter, String label) {
    final isSelected = _currentFilter == filter;
    final color = _getColorForFilter(filter);

    return Padding(
      padding: const EdgeInsets.only(right: 8.0),
      child: Material(
        color: isSelected ? color.withOpacity(0.005) : Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(
            color: isSelected ? color : Colors.grey.shade300,
            width: 1.5,
          ),
        ),
        elevation: isSelected ? 2 : 0,
        child: InkWell(
          onTap: () {
            setState(() {
              _currentFilter = filter;
            });
          },
          borderRadius: BorderRadius.circular(20),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isSelected)
                  Padding(
                    padding: const EdgeInsets.only(right: 6),
                    child: Icon(
                      _getIconForFilter(filter),
                      size: 16,
                      color: color,
                    ),
                  ),
                Text(
                  label,
                  style: TextStyle(
                    color: isSelected ? color : Colors.grey.shade700,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  IconData _getIconForFilter(BudgetChartFilter filter) {
    switch (filter) {
      case BudgetChartFilter.all:
        return Icons.analytics_outlined;
      case BudgetChartFilter.income:
        return Icons.arrow_upward_rounded;
      case BudgetChartFilter.expense:
        return Icons.arrow_downward_rounded;
    }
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

  Widget _buildChart(bool isSmallScreen) {
    switch (_currentFilter) {
      case BudgetChartFilter.all:
        return _buildSfChart(isSmallScreen: isSmallScreen);
      case BudgetChartFilter.income:
        return _buildSfChart(isSmallScreen: isSmallScreen, onlyIncome: true);
      case BudgetChartFilter.expense:
        return _buildSfChart(isSmallScreen: isSmallScreen, onlyExpense: true);
    }
  }

  Widget _buildSfChart({bool isSmallScreen = false, bool onlyIncome = false, bool onlyExpense = false}) {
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

    // Gelir ve gider noktaları için veri hazırlayalım
    final List<TransactionData> incomeData = [];
    final List<TransactionData> expenseData = [];

    for (final transaction in displayTransactions) {
      final data = TransactionData(
        transaction.transactionDate,
        transaction.amount,
        transaction.description,
      );

      if (transaction.isIncome) {
        incomeData.add(data);
      } else {
        expenseData.add(data);
      }
    }

    return SfCartesianChart(
      margin: EdgeInsets.all(isSmallScreen ? 8 : 15),
      primaryXAxis: DateTimeAxis(
        dateFormat: DateFormat('dd/MM'),
        intervalType: DateTimeIntervalType.days,
        majorGridLines: const MajorGridLines(width: 0),
        labelStyle: TextStyle(fontSize: isSmallScreen ? 8 : 10),
      ),
      primaryYAxis: NumericAxis(
        numberFormat: NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 0),
        majorGridLines: const MajorGridLines(width: 0.5, color: Colors.grey),
        labelStyle: TextStyle(fontSize: isSmallScreen ? 8 : 10),
      ),
      tooltipBehavior: TooltipBehavior(
        enable: true,
        format: 'point.description \npoint.y',
        builder: (data, point, series, pointIndex, seriesIndex) {
          final TransactionData transactionData = data;
          final color = seriesIndex == 0 ? widget.incomeColor : widget.expenseColor;
          return Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(5),
              boxShadow: [BoxShadow(color: Colors.grey.withOpacity(0.3), blurRadius: 2)],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(transactionData.description, style: TextStyle(fontWeight: FontWeight.bold)),
                Text(
                  currencyFormat.format(transactionData.amount),
                  style: TextStyle(color: color, fontWeight: FontWeight.bold),
                ),
                Text(
                  DateFormat('dd/MM/yyyy').format(transactionData.date),
                  style: TextStyle(fontSize: 10, color: Colors.grey[700]),
                ),
              ],
            ),
          );
        },
      ),
      legend: Legend(
        isVisible: true,
        position: isSmallScreen ? LegendPosition.bottom : LegendPosition.top,
        overflowMode: LegendItemOverflowMode.wrap,
        textStyle: TextStyle(fontSize: isSmallScreen ? 10 : 12),
      ),
      series: <CartesianSeries>[
        // Gelir serisi
        if (incomeData.isNotEmpty && !onlyExpense)
          SplineAreaSeries<TransactionData, DateTime>(
            name: 'Gelir',
            dataSource: incomeData,
            xValueMapper: (TransactionData data, _) => data.date,
            yValueMapper: (TransactionData data, _) => data.amount,
            color: widget.incomeColor.withOpacity(0.7),
            borderColor: widget.incomeColor,
            borderWidth: 2,
            markerSettings: MarkerSettings(
              isVisible: true,
              color: widget.incomeColor,
              borderColor: Colors.white,
              borderWidth: 2,
              shape: DataMarkerType.circle,
              height: isSmallScreen ? 6 : 8,
              width: isSmallScreen ? 6 : 8,
            ),
          ),
        // Gider serisi
        if (expenseData.isNotEmpty && !onlyIncome)
          SplineAreaSeries<TransactionData, DateTime>(
            name: 'Gider',
            dataSource: expenseData,
            xValueMapper: (TransactionData data, _) => data.date,
            yValueMapper: (TransactionData data, _) => data.amount,
            color: widget.expenseColor.withOpacity(0.7),
            borderColor: widget.expenseColor,
            borderWidth: 2,
            markerSettings: MarkerSettings(
              isVisible: true,
              color: widget.expenseColor,
              borderColor: Colors.white,
              borderWidth: 2,
              shape: DataMarkerType.circle,
              height: isSmallScreen ? 6 : 8,
              width: isSmallScreen ? 6 : 8,
            ),
          ),
      ],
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
}

// Grafik için veri modeli
class TransactionData {
  final DateTime date;
  final double amount;
  final String description;

  TransactionData(this.date, this.amount, this.description);
}
