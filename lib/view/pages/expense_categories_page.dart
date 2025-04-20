import 'package:flutter/material.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as db;
import 'package:dekaza_app/view/widget/expense_category_chart.dart';

class ExpenseCategoriesPage extends StatefulWidget {
  final List<db.Card>? cards; // Tüm kartlar (isteğe bağlı)
  final List<db.Transaction> transactions; // Tüm işlemler

  const ExpenseCategoriesPage({
    Key? key,
    this.cards,
    required this.transactions,
  }) : super(key: key);

  @override
  State<ExpenseCategoriesPage> createState() => _ExpenseCategoriesPageState();
}

class _ExpenseCategoriesPageState extends State<ExpenseCategoriesPage> {
  int? selectedCardId; // Seçili kartın ID'si (null ise tüm kartlar)

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gider Kategorileri'),
      ),
      body: Column(
        children: [
          // Kart seçimi (eğer kartlar verilmişse)
          if (widget.cards != null && widget.cards!.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: _buildCardSelector(),
            ),

          // Kategori grafiği
          Expanded(
            child: ExpenseCategoryChart(
              transactions: widget.transactions,
              cardId: selectedCardId,
              title: selectedCardId != null ? 'Kart Gider Kategorileri' : 'Tüm Gider Kategorileri',
              height: MediaQuery.of(context).size.height * 0.7,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCardSelector() {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
        child: DropdownButtonHideUnderline(
          child: DropdownButton<int?>(
            isExpanded: true,
            hint: const Text('Kart Seçin'),
            value: selectedCardId,
            items: [
              const DropdownMenuItem<int?>(
                value: null,
                child: Text('Tüm Kartlar'),
              ),
              ...widget.cards!.map((card) {
                return DropdownMenuItem<int?>(
                  value: card.id,
                  child: Text(card.cardName),
                );
              }).toList(),
            ],
            onChanged: (value) {
              setState(() {
                selectedCardId = value;
              });
            },
          ),
        ),
      ),
    );
  }
}
