import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_credit_card/flutter_credit_card.dart';
import 'package:dekaza_app/controller/cubit/card/card_cubit.dart';
import 'package:dekaza_app/controller/database/database_provider.dart';
import 'package:dekaza_app/view/pages/card_detail_page.dart';
import 'package:dekaza_app/view/pages/add_card_page.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as card_db;

class CardsPage extends StatelessWidget {
  const CardsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CardCubit(database: DatabaseProvider().database)..loadCards(),
      child: Scaffold(
        appBar: AppBar(
          title: const Text('Kartlarım'),
          backgroundColor: Colors.red,
          foregroundColor: Colors.white,
          actions: [
            Builder(
              builder: (context) {
                return IconButton(
                  onPressed: () async {
                    final result = await Navigator.push(context, MaterialPageRoute(builder: (context) => const AddCardPage()));

                    if (result == true) {
                      if (context.mounted) {
                        context.read<CardCubit>().loadCards();
                      }
                    }
                  },
                  icon: const Icon(Icons.add),
                );
              },
            ),
          ],
        ),
        body: const _CardsPageContent(),
      ),
    );
  }
}

class _CardsPageContent extends StatelessWidget {
  const _CardsPageContent();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<CardCubit, CardState>(
      builder: (context, state) {
        if (state is CardInitial || state is CardLoading) {
          return const Center(child: CircularProgressIndicator(color: Colors.red));
        } else if (state is CardLoaded) {
          if (state.cards.isEmpty) {
            return const Center(child: Text('Henüz kart eklenmemiş\nYeni bir kart eklemek için + butonuna dokunun', textAlign: TextAlign.center, style: TextStyle(fontSize: 16, color: Colors.grey)));
          }

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: state.cards.length,
            itemBuilder: (context, index) {
              final card = state.cards[index];
              // Veritabanından kart rengini al
              final cardColor = card_db.intToColor(card.cardColor);

              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: InkWell(
                  onTap: () {
                    Navigator.push(context, MaterialPageRoute(builder: (context) => CardDetailPage(cardId: card.id))).then((_) {
                      context.read<CardCubit>().loadCards();
                    });
                  },
                  child: CreditCardWidget(
                    enableFloatingCard: true,
                    cardType: CardType.mastercard,
                    cardNumber: card.cardNumber,
                    expiryDate: card.expiryDate,
                    cardHolderName: card.cardName,
                    cvvCode: card.cvv,
                    showBackView: false,
                    obscureCardNumber: true,
                    obscureCardCvv: true,
                    isHolderNameVisible: true,
                    labelCardHolder: 'KART SAHİBİ',
                    labelExpiredDate: 'SKT',
                    cardBgColor: cardColor,
                    onCreditCardWidgetChange: (brand) {},
                    bankName: '${card.balance.toStringAsFixed(2)} ₺',
                  ),
                ),
              );
            },
          );
        } else if (state is CardError) {
          debugPrint('Hata: ${state.message}');
          return Center(child: Text('Hata: ${state.message}', style: const TextStyle(color: Colors.red)));
        }

        return const SizedBox.shrink();
      },
    );
  }
}
