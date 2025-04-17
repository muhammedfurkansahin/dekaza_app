import 'package:flutter/material.dart';
import 'package:dekaza_app/view/pages/cards_page.dart';
import 'package:dekaza_app/view/pages/add_card_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ana Sayfa'), backgroundColor: Colors.red, foregroundColor: Colors.white),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.home, size: 100, color: Colors.red),
            const SizedBox(height: 20),
            Text('Ana Sayfa', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            const Text('Hoş geldiniz! Burada ana sayfa içeriği bulunacak.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            const SizedBox(height: 40),

            // Kartlara Giriş Butonu
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => const CardsPage()),
                );
              },
              icon: const Icon(Icons.credit_card, color: Colors.white),
              label: const Text('Kartlarım', style: TextStyle(color: Colors.white)),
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
                );
              },
              icon: const Icon(Icons.add_card, color: Colors.white),
              label: const Text('Yeni Kart Ekle', style: TextStyle(color: Colors.white)),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
              ),
            ),

            const SizedBox(height: 40),

            // Debug bilgisi
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.grey.shade200,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Column(
                children: [
                  Text(
                    'Geliştirici Bilgisi:',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 6),
                  Text(
                    'Alt menüde veya bu ekrandaki butonlarla kart sayfasına erişebilirsiniz',
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
