import 'package:flutter/material.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:dekaza_app/controller/database/card_database.dart' as db;
import 'package:flutter_credit_card/flutter_credit_card.dart';

class CardCarouselWidget extends StatelessWidget {
  final List<db.Card> cards;
  final Function(int)? onCardTap;
  final double height;
  final double width;
  final bool autoPlay;

  const CardCarouselWidget({
    Key? key,
    required this.cards,
    this.onCardTap,
    this.height = 200,
    this.width = double.infinity,
    this.autoPlay = false,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    if (cards.isEmpty) {
      return _buildEmptyCarousel(context);
    }

    return Container(
      height: height,
      width: width,
      child: CarouselSlider.builder(
        itemCount: cards.length,
        itemBuilder: (context, index, realIndex) {
          final card = cards[index];
          return GestureDetector(
            onTap: () {
              if (onCardTap != null) {
                onCardTap!(card.id);
              }
            },
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 5.0),
              child: _buildCreditCard(card, context),
            ),
          );
        },
        options: CarouselOptions(
          height: height,
          aspectRatio: 16 / 9,
          viewportFraction: 0.8,
          initialPage: 0,
          enableInfiniteScroll: cards.length > 1,
          reverse: false,
          autoPlay: autoPlay && cards.length > 1,
          autoPlayInterval: const Duration(seconds: 5),
          autoPlayAnimationDuration: const Duration(milliseconds: 800),
          autoPlayCurve: Curves.fastOutSlowIn,
          enlargeCenterPage: true,
          scrollDirection: Axis.horizontal,
        ),
      ),
    );
  }

  Widget _buildCreditCard(db.Card card, BuildContext context) {
    // Kart rengini oluştur
    final cardColor = Color(card.cardColor);

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(15),
      ),
      child: CreditCardWidget(
        enableFloatingCard: true,
        cardNumber: card.cardNumber,
        expiryDate: card.expiryDate,
        cardHolderName: card.cardName,
        cvvCode: '',
        showBackView: false,
        cardBgColor: cardColor,
        obscureCardNumber: true,
        obscureCardCvv: true,
        isHolderNameVisible: true,
        height: height,
        width: width,
        animationDuration: Duration(milliseconds: 800),
        onCreditCardWidgetChange: (_) {},
      ),
    );
  }

  Widget _buildEmptyCarousel(BuildContext context) {
    return Container(
      height: height,
      width: width,
      child: Card(
        elevation: 4,
        margin: EdgeInsets.symmetric(horizontal: 30),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
        ),
        color: Colors.grey[200],
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.credit_card, size: 50, color: Colors.grey),
              SizedBox(height: 15),
              Text(
                'Henüz kart eklenmemiş',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
