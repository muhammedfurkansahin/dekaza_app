import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:dekaza_app/view/main_page.dart';
import 'package:dekaza_app/controller/database/database_provider.dart';
import 'package:dekaza_app/controller/cubit/card/card_cubit.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:responsive_sizer/responsive_sizer.dart';

void main() async {
  // Flutter engine'in başlatılmasını sağla (path_provider bunu gerektirir)
  WidgetsFlutterBinding.ensureInitialized();

  // Türkçe tarih formatlaması için locale verilerini yükle
  await initializeDateFormatting('tr_TR', null);

  // Hata yakalama
  FlutterError.onError = (details) {
    FlutterError.presentError(details);
    debugPrint('Flutter hatası: ${details.exception}');
  };

  // Veritabanını dene
  try {
    final databaseProvider = DatabaseProvider();
    debugPrint('Veritabanı başarıyla başlatıldı');
    runApp(MyApp(databaseProvider: databaseProvider));
  } catch (e) {
    debugPrint('Veritabanı başlatılamadı: $e');
    runApp(const FallbackApp());
  }
}

class MyApp extends StatelessWidget {
  final DatabaseProvider databaseProvider;

  const MyApp({super.key, required this.databaseProvider});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => CardCubit(database: databaseProvider.database),
      child: ResponsiveSizer(builder: (context, orientation, screenType) {
        return MaterialApp(
          title: 'Dekaza App',
          debugShowCheckedModeBanner: false,
          theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.red), useMaterial3: true),
          darkTheme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.red), useMaterial3: true),
          themeMode: ThemeMode.system,
          home: const MainPage(),
        );
      }),
    );
  }
}

// Veritabanı başlatılamazsa gösterilecek yedek uygulama
class FallbackApp extends StatelessWidget {
  const FallbackApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ResponsiveSizer(builder: (context, orientation, screenType) {
      return MaterialApp(
        title: 'Dekaza App',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: Colors.red), useMaterial3: true),
        home: Scaffold(
          appBar: AppBar(
            title: const Text('Dekaza App'),
            backgroundColor: Colors.red,
            foregroundColor: Colors.white,
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.error_outline, color: Colors.red, size: 80),
                const SizedBox(height: 24),
                const Text(
                  'Veritabanı başlatılamadı',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 16),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 32),
                  child: Text(
                    'Uygulamayı yeniden başlatmayı deneyin veya teknik desteğe başvurun.',
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: 32),
                ElevatedButton(
                  onPressed: () {
                    main();
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                  ),
                  child: const Text('Yeniden Dene'),
                )
              ],
            ),
          ),
        ),
      );
    });
  }
}
