import 'package:flutter/material.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Profil'), backgroundColor: Colors.red, foregroundColor: Colors.white),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircleAvatar(radius: 50, backgroundColor: Colors.red.shade100, child: Icon(Icons.person, size: 70, color: Colors.red)),
            const SizedBox(height: 20),
            Text('Kullanıcı Profili', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 20),
            const Text('Profil bilgileriniz burada görüntülenecek.', textAlign: TextAlign.center, style: TextStyle(fontSize: 16)),
            const SizedBox(height: 30),
            ElevatedButton(onPressed: () {}, style: ElevatedButton.styleFrom(backgroundColor: Colors.red, foregroundColor: Colors.white), child: const Text('Profili Düzenle')),
          ],
        ),
      ),
    );
  }
}
