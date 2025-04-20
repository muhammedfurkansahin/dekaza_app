import 'package:flutter/material.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as db;
import 'package:intl/intl.dart';

class RecentTransactionsWidget extends StatefulWidget {
  final List<db.Transaction> transactions;
  final List<db.Card> cards;
  final double height;
  final Color incomeColor;
  final Color expenseColor;

  const RecentTransactionsWidget({
    Key? key,
    required this.transactions,
    required this.cards,
    this.height = 300,
    this.incomeColor = Colors.green,
    this.expenseColor = Colors.red,
  }) : super(key: key);

  @override
  State<RecentTransactionsWidget> createState() => _RecentTransactionsWidgetState();
}

class _RecentTransactionsWidgetState extends State<RecentTransactionsWidget> {
  bool _isExpanded = false;
  final currencyFormat = NumberFormat.currency(locale: 'tr_TR', symbol: '₺', decimalDigits: 2);

  @override
  Widget build(BuildContext context) {
    // En son yapılan işlemleri tarihe göre sırala (en yeniden en eskiye)
    final sortedTransactions = List<db.Transaction>.from(widget.transactions)..sort((a, b) => b.transactionDate.compareTo(a.transactionDate));

    // Gösterilecek işlemleri belirle
    final displayCount = _isExpanded ? 10 : 5;
    final displayTransactions = sortedTransactions.length > displayCount ? sortedTransactions.sublist(0, displayCount) : sortedTransactions;

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        children: [
          // Başlık
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Son İşlemler',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                IconButton(
                  icon: Icon(_isExpanded ? Icons.expand_less : Icons.expand_more),
                  onPressed: () {
                    setState(() {
                      _isExpanded = !_isExpanded;
                    });
                  },
                  tooltip: _isExpanded ? 'Daralt' : 'Genişlet',
                ),
              ],
            ),
          ),

          // Ayraç
          const Divider(height: 1),

          // İşlem listesi
          displayTransactions.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(24.0),
                  child: Center(
                    child: Text('Henüz işlem bulunmuyor'),
                  ),
                )
              : Container(
                  constraints: BoxConstraints(
                    maxHeight: _isExpanded ? 550 : 300,
                  ),
                  child: ListView.builder(
                    shrinkWrap: true,
                    physics: const BouncingScrollPhysics(),
                    itemCount: displayTransactions.length,
                    itemBuilder: (context, index) {
                      final transaction = displayTransactions[index];
                      return _buildTransactionItem(transaction);
                    },
                  ),
                ),
        ],
      ),
    );
  }

  Widget _buildTransactionItem(db.Transaction transaction) {
    // İşlemin ait olduğu kartı bul
    final card = widget.cards.firstWhere(
      (card) => card.id == transaction.cardId,
      orElse: () => db.Card(
        id: -1,
        cardName: 'Bilinmeyen Kart',
        cardNumber: '',
        expiryDate: '',
        cvv: '',
        balance: 0,
        cardColor: Colors.grey.value,
        createdAt: DateTime.now(),
      ),
    );

    final isIncome = transaction.isIncome;
    final color = isIncome ? widget.incomeColor : widget.expenseColor;

    return Container(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Colors.grey.shade200, width: 1),
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: CircleAvatar(
          backgroundColor: color.withOpacity(0.2),
          child: Icon(
            isIncome ? Icons.arrow_upward : Icons.arrow_downward,
            color: color,
            size: 20,
          ),
        ),
        title: Row(
          children: [
            Expanded(
              child: Text(
                transaction.description,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              currencyFormat.format(transaction.amount),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: isIncome ? widget.incomeColor : widget.expenseColor,
              ),
            ),
          ],
        ),
        subtitle: Row(
          children: [
            Expanded(
              child: Text(
                'Kart: ${card.cardName}',
                style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                overflow: TextOverflow.ellipsis,
              ),
            ),
            Text(
              DateFormat('dd MMM yyyy, HH:mm', 'tr_TR').format(transaction.transactionDate),
              style: TextStyle(fontSize: 12, color: Colors.grey.shade600),
            ),
          ],
        ),
        onTap: () {
          // Gelecekte: İşlem detayları gösterilebilir
        },
      ),
    );
  }
}
