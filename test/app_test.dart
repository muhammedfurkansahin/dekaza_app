import 'dart:io';

import 'package:dekaza_app/controller/cubit/settings_cubit.dart';
import 'package:dekaza_app/controller/database/card_database.dart';
import 'package:dekaza_app/main.dart';
import 'package:dekaza_app/view/pages/entry_page.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'support.dart';

/// `SHOTS=klasör flutter test test/app_test.dart` ekran görüntülerini de yazar.
final shots = Platform.environment['SHOTS'];

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('tr_TR');
    await loadFonts();
  });

  Future<AppDatabase> start(WidgetTester t,
      {Size size = const Size(390, 844), bool dark = false, bool demo = true, int tab = 0, double text = 1, Map<String, Object?>? widget}) async {
    mockPlugins(widget ?? {});
    t.view.physicalSize = size * 2;
    t.view.devicePixelRatio = 2;
    t.platformDispatcher.textScaleFactorTestValue = text;
    addTearDown(t.view.reset);
    addTearDown(t.platformDispatcher.clearAllTestValues);
    SharedPreferences.setMockInitialValues({'theme': dark ? 'dark' : 'light'});
    late AppDatabase db;
    await t.runAsync(() async {
      db = AppDatabase(NativeDatabase.memory());
      await db.ensureAccount();
      if (demo) await seedDemo(db, DateTime.now());
      final prefs = await SharedPreferences.getInstance();
      await t.pumpWidget(DekazaApp(db: db, settings: SettingsCubit(prefs), initialTab: tab));
      await Future.delayed(const Duration(milliseconds: 500));
    });
    await t.pumpAndSettle();
    return db;
  }

  Future<void> settle(WidgetTester t) async {
    await t.runAsync(() => Future.delayed(const Duration(milliseconds: 200)));
    await t.pumpAndSettle();
  }

  Future<void> stop(WidgetTester t, AppDatabase db) async {
    await t.pumpWidget(const SizedBox());
    // Kapanış, akışların sahte saatteki zamanlayıcılarını bekler; ikisini birlikte ilerlet.
    final closing = db.close();
    await t.pump(const Duration(seconds: 1));
    await t.runAsync(() => closing.timeout(const Duration(seconds: 2), onTimeout: () {}));
  }

  Future<void> shot(WidgetTester t, String name) async {
    if (shots == null) return;
    await expectLater(find.byType(MaterialApp), matchesGoldenFile(Uri.file('$shots/$name.png')));
  }

  for (final dark in [false, true]) {
    final s = dark ? '_koyu' : '';
    testWidgets('sekmeler taşmadan çizilir$s', (t) async {
      final db = await start(t, dark: dark);
      await shot(t, 'ozet$s');
      await t.drag(find.byType(ListView).first, const Offset(0, -640));
      await t.pumpAndSettle();
      await shot(t, 'ozet_2$s');
      await t.tap(find.text('Plan'));
      await t.pumpAndSettle();
      await shot(t, 'butce$s');
      await t.tap(find.text('Abonelikler'));
      await t.pumpAndSettle();
      await shot(t, 'abonelikler$s');
      await t.tap(find.text('Kartlar'));
      await t.pumpAndSettle();
      await shot(t, 'kartlar$s');
      await t.tap(find.byIcon(Icons.add_rounded));
      await t.pumpAndSettle();
      await shot(t, 'ekle$s');
      await stop(t, db);
    });

    testWidgets('grafikler tek uzun sayfada$s', (t) async {
      final db = await start(t, dark: dark, tab: 1, size: const Size(390, 3700));
      await shot(t, 'grafikler_ay$s');
      await t.tap(find.text('Yıl'));
      await t.pumpAndSettle();
      await shot(t, 'grafikler_yil$s');
      await t.tap(find.text('Hafta'));
      await t.pumpAndSettle();
      await shot(t, 'grafikler_hafta$s');
      await stop(t, db);
    });
  }

  testWidgets('dar ekran ve büyük yazı taşmaz', (t) async {
    final db = await start(t, size: const Size(320, 3000), text: 1.4);
    for (final tab in ['Grafikler', 'Plan', 'Kartlar']) {
      await t.tap(find.text(tab).last);
      await t.pumpAndSettle();
    }
    await stop(t, db);
  });

  testWidgets('küçük telefonda kayıt ekranı sığar', (t) async {
    final db = await start(t, size: const Size(320, 568), text: 1.3);
    await t.tap(find.bySemanticsLabel('İşlem ekle'));
    await t.pumpAndSettle();
    expect(find.text('Gider ekle').hitTestable(), findsOneWidget);
    await shot(t, 'ekle_kucuk');
    await stop(t, db);
  });

  testWidgets('boş uygulama yol gösterir', (t) async {
    final db = await start(t, demo: false);
    expect(find.text('Henüz işlem yok'), findsOneWidget);
    await shot(t, 'bos');
    await t.tap(find.text('Grafikler'));
    await t.pumpAndSettle();
    expect(find.text('Bu ayda işlem yok'), findsOneWidget);
    await stop(t, db);
  });

  testWidgets('tuş takımıyla gider eklenir ve kaydırarak silinip geri alınır', (t) async {
    final db = await start(t, demo: false);
    await t.tap(find.bySemanticsLabel('İşlem ekle'));
    await t.pumpAndSettle();
    final page = find.byType(EntryPage);
    for (final k in ['1', '2', '5', ',', '5']) {
      await t.tap(find.descendant(of: page, matching: find.text(k)).last);
      await t.pump();
    }
    expect(find.text('125,5 ₺'), findsOneWidget);
    await t.tap(find.text('Gider ekle'));
    await settle(t);
    expect(page, findsNothing);
    expect(find.text('−125,50 ₺'), findsWidgets);

    await t.drag(find.byType(Dismissible), const Offset(-400, 0));
    await t.pumpAndSettle();
    await settle(t);
    expect(find.text('Henüz işlem yok'), findsOneWidget);
    await t.tap(find.text('Geri al'));
    await settle(t);
    expect(find.text('−125,50 ₺'), findsWidgets);
    await stop(t, db);
  });

  testWidgets('kart ve abonelik formları', (t) async {
    final db = await start(t, demo: false, tab: 3);
    await t.tap(find.text('Kart ekle'));
    await t.pumpAndSettle();
    await shot(t, 'kart_ekle');
    await t.ensureVisible(find.text('Hesabı kaydet'));
    await t.tap(find.text('Hesabı kaydet'));
    await t.pumpAndSettle();
    expect(find.text('Hesaba bir ad ver'), findsOneWidget);
    await t.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Maaş kartı');
    await t.enterText(find.widgetWithText(TextFormField, 'Şu anki bakiye'), '1.500');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Hesabı kaydet'));
    await t.tap(find.text('Hesabı kaydet'));
    await settle(t);
    expect(find.text('Toplam 1.500 ₺'), findsOneWidget);

    await t.tap(find.text('Plan'));
    await t.pumpAndSettle();
    await t.tap(find.text('Abonelikler'));
    await t.pumpAndSettle();
    await t.tap(find.text('Abonelik ekle').last);
    await t.pumpAndSettle();
    await shot(t, 'abonelik_ekle');
    await t.enterText(find.widgetWithText(TextFormField, 'Ad'), 'Müzik');
    await t.enterText(find.widgetWithText(TextFormField, 'Tutar'), '100');
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Aboneliği kaydet'));
    await t.tap(find.text('Aboneliği kaydet'));
    await settle(t);
    expect(find.text('Müzik'), findsOneWidget);
    // Bugün vadesi gelen ilk ödeme hemen işlenir.
    final e = await t.runAsync(() => db.watchEntries().first);
    expect(e!.where((x) => x.description == 'Müzik').length, 1);
    await stop(t, db);
  });

  testWidgets('widget kuyruğu açılışta veritabanına aktarılır', (t) async {
    final store = <String, Object?>{
      'w_pending': '[{"id":"a","k":25000,"in":false,"t":${DateTime.now().millisecondsSinceEpoch}}]',
    };
    final db = await start(t, demo: false, widget: store);
    expect(find.text('Hızlı gider'), findsOneWidget);
    await settle(t);
    expect(store['w_pending'], '[]');
    expect(store['w_balance'], '-25000');
    expect(store['w_spent'], '25000');
    expect(store['w_presets'], '50,100,250,500');
    await stop(t, db);
  });

  testWidgets('ayarlar açılır', (t) async {
    final db = await start(t);
    await t.tap(find.byIcon(Icons.settings_rounded));
    await t.pumpAndSettle();
    await shot(t, 'ayarlar');
    expect(find.text('Yedek al'), findsOneWidget);
    await stop(t, db);
  });
}
