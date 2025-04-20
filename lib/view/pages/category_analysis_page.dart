import 'package:flutter/material.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as db;
import 'package:dekaza_app/view/pages/income_categories_page.dart';
import 'package:dekaza_app/view/pages/expense_categories_page.dart';

class CategoryAnalysisPage extends StatefulWidget {
  const CategoryAnalysisPage({Key? key}) : super(key: key);

  @override
  State<CategoryAnalysisPage> createState() => _CategoryAnalysisPageState();
}

class _CategoryAnalysisPageState extends State<CategoryAnalysisPage> {
  late db.AppDatabase _db;
  List<db.Card> _cards = [];
  List<db.Transaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _db = db.AppDatabase();
    _loadData();
  }

  @override
  void dispose() {
    _db.close();
    super.dispose();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final cards = await _db.getAllCards();

      // Tüm kartlar için işlemleri al
      final transactions = <db.Transaction>[];
      for (final card in cards) {
        final cardTransactions = await _db.getTransactionsForCard(card.id);
        transactions.addAll(cardTransactions);
      }

      setState(() {
        _cards = cards;
        _transactions = transactions;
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kategori Analizi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Verileri Yenile',
          ),
        ],
      ),
      body: _isLoading ? const Center(child: CircularProgressIndicator()) : _buildContent(),
    );
  }

  Widget _buildContent() {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Kategori Analizi',
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Gelir kategorileri kartı
          _buildCategoryCard(
            title: 'Gelir Kategorileri',
            description: 'Gelirlerinizin kategorilere göre dağılımını görün',
            icon: Icons.arrow_upward,
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => IncomeCategoriesPage(
                    cards: _cards,
                    transactions: _transactions,
                  ),
                ),
              );
            },
          ),

          const SizedBox(height: 16),

          // Gider kategorileri kartı
          _buildCategoryCard(
            title: 'Gider Kategorileri',
            description: 'Harcamalarınızın kategorilere göre dağılımını görün',
            icon: Icons.arrow_downward,
            color: Colors.red,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExpenseCategoriesPage(
                    cards: _cards,
                    transactions: _transactions,
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryCard({
    required String title,
    required String description,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              Icon(
                icon,
                size: 48,
                color: color,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                description,
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
