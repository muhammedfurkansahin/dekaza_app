import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:dekaza_app/controller/cubit/card/card_cubit.dart';
import 'package:dekaza_app/controller/cubit/transaction/transaction_cubit.dart';
import 'package:dekaza_app/controller/database/database_provider.dart';
import 'package:dekaza_app/view/pages/add_transaction_page.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as card_db;
import 'package:intl/intl.dart';

class CardDetailPage extends StatefulWidget {
  final int cardId;

  const CardDetailPage({super.key, required this.cardId});

  @override
  State<CardDetailPage> createState() => _CardDetailPageState();
}

class _CardDetailPageState extends State<CardDetailPage> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final database = DatabaseProvider().database;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (context) => CardCubit(database: database)..loadCards()),
        BlocProvider(create: (context) => TransactionCubit(database: database)..loadTransactions(widget.cardId)),
      ],
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kart Detayları'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          bottom: TabBar(
            controller: _tabController,
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Colors.white,
            tabs: const [Tab(text: 'KART BİLGİLERİ'), Tab(text: 'İŞLEMLER')],
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Kartı Sil'),
                    content: const Text('Bu kartı silmek istediğinize emin misiniz? Tüm işlem geçmişi de silinecektir.'),
                    actions: [
                      TextButton(onPressed: () => Navigator.pop(context), child: const Text('İptal')),
                      TextButton(
                        onPressed: () {
                          context.read<CardCubit>().deleteCard(widget.cardId);
                          Navigator.pop(context); // Dialog'u kapat
                          Navigator.pop(context); // Sayfadan çık
                        },
                        child: const Text('Sil', style: TextStyle(color: Colors.red)),
                      ),
                    ],
                  ),
                );
              },
            ),
          ],
        ),
        body: TabBarView(controller: _tabController, children: [_buildCardInfo(), _buildTransactionHistory()]),
        floatingActionButton: Builder(
          builder: (context) {
            return FloatingActionButton(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
              onPressed: () {
                if (_tabController.index == 1) {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AddTransactionPage(cardId: widget.cardId))).then((_) {
                    if (context.mounted) {
                      context.read<TransactionCubit>().loadTransactions(widget.cardId);
                      context.read<CardCubit>().loadCards();
                    }
                  });
                }
              },
              child: const Icon(Icons.add),
            );
          },
        ),
      ),
    );
  }

  Widget _buildCardInfo() {
    return StreamBuilder<dynamic>(
      stream: database.watchAllCards(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator(color: Colors.red));
        }

        if (snapshot.hasError) {
          return Center(child: Text('Hata: ${snapshot.error}'));
        }

        final cards = snapshot.data ?? [];
        final card = cards.firstWhere((c) => c.id == widget.cardId, orElse: () => null);

        if (card == null) {
          return const Center(child: Text('Kart bulunamadı'));
        }

        // Veritabanından kart rengini al
        final cardColor = card_db.intToColor(card.cardColor);

        return SingleChildScrollView(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              CreditCardWidget(
                cardNumber: card.cardNumber,
                expiryDate: card.expiryDate,
                cardHolderName: card.cardName,
                cvvCode: card.cvv,
                showBackView: false,
                onCreditCardWidgetChange: (brand) {},
                obscureCardNumber: false,
                obscureCardCvv: false,
                isHolderNameVisible: true,
                cardBgColor: cardColor,
                labelCardHolder: 'KART SAHİBİ',
                labelExpiredDate: 'SKT',
                bankName: '${card.balance.toStringAsFixed(2)} ₺',
              ),
              const SizedBox(height: 24),
              Card(
                elevation: 2,
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Kart Bilgileri', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: cardColor.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${card.balance.toStringAsFixed(2)} ₺',
                              style: TextStyle(
                                color: cardColor,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const Divider(),
                      _buildInfoRow('Kart Sahibi', card.cardName),
                      _buildInfoRow('Kart Numarası', card.cardNumber),
                      _buildInfoRow('Son Kullanma Tarihi', card.expiryDate),
                      _buildInfoRow('CVV', card.cvv),
                      if (card.iban != null && card.iban.isNotEmpty) _buildInfoRow('IBAN', card.iban),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildInfoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [Text(label, style: const TextStyle(color: Colors.grey)), Text(value, style: const TextStyle(fontWeight: FontWeight.bold))],
      ),
    );
  }

  Widget _buildTransactionHistory() {
    return BlocBuilder<TransactionCubit, TransactionState>(
      builder: (context, state) {
        if (state is TransactionLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.red));
        } else if (state is TransactionLoaded) {
          if (state.transactions.isEmpty) {
            return const Center(child: Text('Henüz işlem bulunmuyor\nYeni bir işlem eklemek için + butonuna dokunun', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.transactions.length,
            itemBuilder: (context, index) {
              final transaction = state.transactions[index];
              return Card(
                elevation: 2,
                margin: const EdgeInsets.only(bottom: 16),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  leading: CircleAvatar(
                    backgroundColor: transaction.isIncome ? Colors.green : Colors.red,
                    foregroundColor: Colors.white,
                    child: Icon(transaction.isIncome ? Icons.arrow_downward : Icons.arrow_upward),
                  ),
                  title: Text(transaction.description, style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text(DateFormat('dd MMMM yyyy, HH:mm', 'tr_TR').format(transaction.transactionDate), style: const TextStyle(color: Colors.grey)),
                  trailing: Text(
                    '${transaction.isIncome ? '+' : '-'}${transaction.amount.toStringAsFixed(2)} ₺',
                    style: TextStyle(color: transaction.isIncome ? Colors.green : Colors.red, fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ),
              );
            },
          );
        } else if (state is TransactionError) {
          return Center(child: Text('Hata: ${state.message}', style: const TextStyle(color: Colors.red)));
        }

        return const SizedBox.shrink();
      },
    );
  }
}
