import 'package:flutter/material.dart';
import 'package:mrx_charts/mrx_charts.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as db;
import 'package:intl/intl.dart';

class ExpenseCategoryChart extends StatefulWidget {
  final List<db.Transaction> transactions;
  final String title;
  final int? cardId; // Belirli bir kartın işlemlerini göstermek için kullanılabilir
  final double height;

  const ExpenseCategoryChart({
    Key? key,
    required this.transactions,
    this.title = 'Gider Kategorileri',
    this.cardId,
    this.height = 300,
  }) : super(key: key);

  @override
  State<ExpenseCategoryChart> createState() => _ExpenseCategoryChartState();
}

class _ExpenseCategoryChartState extends State<ExpenseCategoryChart> {
  final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);

  // Kategorilere göre renk tanımlamaları
  final Map<String, Color> categoryColors = {
    'genel': Colors.blue,
    'gida': Colors.green,
    'saglik': Colors.red,
    'ulasim': Colors.orange,
    'alisveris': Colors.purple,
    'fatura': Colors.yellow,
    'egitim': Colors.teal,
    'eglence': Colors.pink,
    'diger': Colors.brown,
  };

  @override
  Widget build(BuildContext context) {
    // Filtrelenen işlemleri alalım
    final filteredTransactions = _getFilteredTransactions();

    // Kategorilere göre gruplandırma
    final categoryData = _calculateCategoryData(filteredTransactions);

    // Eğer veri yoksa
    if (categoryData.isEmpty) {
      return SizedBox(
        height: widget.height,
        child: Center(
          child: Text('Gösterilecek gider verisi bulunamadı'),
        ),
      );
    }

    return Container(
      height: widget.height,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            widget.title,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 20),
          Expanded(
            child: _buildChart(categoryData),
          ),
          const SizedBox(height: 10),
          _buildLegend(categoryData),
        ],
      ),
    );
  }

  Widget _buildChart(Map<String, double> categoryData) {
    final List<ChartLayer> layers = [
      ChartGroupPieLayer(
        items: [_createPieChartItems(categoryData)],
        settings: const ChartGroupPieSettings(
          thickness: 20,
          angleOffset: 50,
          gapBetweenChartCircles: 70,
          gapSweepAngle: 20,
        ),
      ),
    ];

    return Chart(
      layers: layers,
    );
  }

  List<ChartGroupPieDataItem> _createPieChartItems(Map<String, double> categoryData) {
    final List<ChartGroupPieDataItem> items = [];

    // Toplam gider miktarını hesapla
    final double totalExpense = categoryData.values.fold(0, (a, b) => a + b);

    // Her kategori için bir dilim oluştur
    categoryData.forEach((category, amount) {
      // Kategori adını Türkçe olarak alıyoruz
      final categoryName = db.getCategoryName(db.TransactionCategory.values.firstWhere(
        (e) => e.toString().split('.').last == category,
        orElse: () => db.TransactionCategory.genel,
      ));

      // Yüzde hesapla
      final percentage = (amount / totalExpense) * 100;

      items.add(
        ChartGroupPieDataItem(
          amount: amount,
          color: categoryColors[category] ?? Colors.grey,
          label: '$categoryName\n${percentage.toStringAsFixed(1)}%',
        ),
      );
    });

    return items;
  }

  Widget _buildLegend(Map<String, double> categoryData) {
    return Wrap(
      spacing: 16.0,
      runSpacing: 8.0,
      children: categoryData.entries.map((entry) {
        final categoryName = db.getCategoryName(db.TransactionCategory.values.firstWhere(
          (e) => e.toString().split('.').last == entry.key,
          orElse: () => db.TransactionCategory.genel,
        ));

        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 12,
              height: 12,
              decoration: BoxDecoration(
                color: categoryColors[entry.key] ?? Colors.grey,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 6),
            Text(
              '$categoryName: ${currencyFormat.format(entry.value)}',
              style: const TextStyle(fontSize: 12),
            ),
          ],
        );
      }).toList(),
    );
  }

  Map<String, double> _calculateCategoryData(List<db.Transaction> transactions) {
    // Sadece gider işlemlerini filtrele
    final expenseTransactions = transactions.where((t) => !t.isIncome).toList();

    // Kategorilere göre gruplandırma
    final Map<String, double> result = {};

    for (final transaction in expenseTransactions) {
      final category = transaction.category;
      result[category] = (result[category] ?? 0) + transaction.amount;
    }

    return result;
  }

  List<db.Transaction> _getFilteredTransactions() {
    // Önce tüm işlemleri alırız, sadece gider olanları filtreleriz
    List<db.Transaction> result = widget.transactions.where((t) => !t.isIncome).toList();

    // İstenen karta göre filtreleme
    if (widget.cardId != null) {
      result = result.where((t) => t.cardId == widget.cardId).toList();
    }

    return result;
  }
}
