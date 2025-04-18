import 'package:flutter/material.dart';
import 'package:dekaza_app/view/pages/cards_page.dart';
import 'package:dekaza_app/view/pages/add_card_page.dart';
import 'package:dekaza_app/view/widget/card_carousel_widget.dart';
import 'package:dekaza_app/view/widget/budget_chart_widget.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as db;
import 'package:flutter_bloc/flutter_bloc.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late db.AppDatabase _database;
  List<db.Card> _cards = [];
  List<db.Transaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _database = db.AppDatabase();
    _loadData();
  }

  @override
  void dispose() {
    _database.close();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      // Kartları ve işlemleri yükle
      final cards = await _database.getAllCards();
      final allTransactions = <db.Transaction>[];

      // Tüm kartların işlemlerini topla
      for (final card in cards) {
        final cardTransactions = await _database.getTransactionsForCard(card.id);
        allTransactions.addAll(cardTransactions);
      }

      setState(() {
        _cards = cards;
        _transactions = allTransactions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Veriler yüklenirken hata oluştu: $e')),
        );
      }
    }
  }

  void _navigateToCardDetails(int cardId) {
    // Kart detaylarına git
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CardsPage(),
      ),
    ).then((_) => _loadData());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ana Sayfa'), backgroundColor: Colors.red, foregroundColor: Colors.white),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 16.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Kartlar Carousel
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : CardCarouselWidget(
                        cards: _cards,
                        height: 220,
                        onCardTap: _navigateToCardDetails,
                        autoPlay: true,
                      ),

                const SizedBox(height: 20),

                // Bütçe Grafiği
                _isLoading
                    ? const Center(child: CircularProgressIndicator())
                    : BudgetChartWidget(
                        transactions: _transactions,
                        title: 'Genel Bütçe Grafiği',
                        height: 350,
                        incomeColor: Colors.green.shade600,
                        expenseColor: Colors.red.shade600,
                      ),

                const SizedBox(height: 30),

                // Kartlara Giriş Butonu
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const CardsPage()),
                    ).then((_) => _loadData());
                  },
                  icon: const Icon(Icons.credit_card, color: Colors.white),
                  label: const Text('Tüm Kartlarım', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                ),

                const SizedBox(height: 20),

                // Yeni Kart Ekleme Butonu
                ElevatedButton.icon(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(builder: (context) => const AddCardPage()),
                    ).then((_) => _loadData());
                  },
                  icon: const Icon(Icons.add_card, color: Colors.white),
                  label: const Text('Yeni Kart Ekle', style: TextStyle(color: Colors.white)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                    padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  ),
                ),

                const SizedBox(height: 30),

                // Debug bilgisi
                if (_cards.isEmpty && !_isLoading)
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          'Kartınız bulunmuyor',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Yeni bir kart eklemek için "Yeni Kart Ekle" butonuna tıklayın',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 12),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
