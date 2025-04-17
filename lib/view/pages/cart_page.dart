import 'package:flutter/material.dart';

class CartPage extends StatelessWidget {
  const CartPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sepet'), backgroundColor: Colors.red, foregroundColor: Colors.white),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.shopping_cart, size: 100, color: Colors.red),
            const SizedBox(height: 20),
            Text('Sepet', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            const Text('Sepetinizdeki ürünler burada listelenecek.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
          ],
        ),
      ),
    );
  }
}
