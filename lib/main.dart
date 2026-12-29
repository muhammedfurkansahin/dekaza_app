import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app/theme.dart';
import 'controller/cubit/finance_cubit.dart';
import 'controller/cubit/settings_cubit.dart';
import 'controller/database/card_database.dart';
import 'controller/widget_bridge.dart';
import 'view/pages/entry_page.dart';
import 'view/shell.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('tr_TR');
  final prefs = await SharedPreferences.getInstance();
  await WidgetBridge.init();
  await _start(prefs);
}

Future<void> _start(SharedPreferences prefs) async {
  final db = AppDatabase();
  try {
    await db.ensureAccount();
    runApp(DekazaApp(db: db, settings: SettingsCubit(prefs)));
  } catch (e) {
    debugPrint('Veritabanı açılamadı: $e');
    await db.close().catchError((_) {});
    runApp(_FailedApp(onRetry: () => _start(prefs)));
  }
}

MaterialApp _app({required Widget home, ThemeMode mode = ThemeMode.system, GlobalKey<NavigatorState>? nav}) =>
    MaterialApp(
      title: 'Dekaza',
      navigatorKey: nav,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(Brightness.light),
      darkTheme: buildTheme(Brightness.dark),
      themeMode: mode,
      locale: const Locale('tr', 'TR'),
      supportedLocales: const [Locale('tr', 'TR')],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      home: home,
    );

class DekazaApp extends StatefulWidget {
  final AppDatabase db;
  final SettingsCubit settings;
  final int initialTab;
  const DekazaApp({super.key, required this.db, required this.settings, this.initialTab = 0});

  @override
  State<DekazaApp> createState() => _DekazaAppState();
}

class _DekazaAppState extends State<DekazaApp> with WidgetsBindingObserver {
  final nav = GlobalKey<NavigatorState>();
  late final finance = FinanceCubit(widget.db);
  final subs = <StreamSubscription>[];
  Timer? debounce;
  Future<void> syncing = Future.value();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    subs
      ..add(finance.stream.listen((_) => _pushSoon()))
      ..add(widget.settings.stream.listen((_) => _pushSoon()))
      ..add(WidgetBridge.clicks.listen(_open, onError: (_) {}));
    WidgetBridge.launchUri().then(_open, onError: (_) {});
    _sync();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _sync();
  }

  /// Widget kuyruğunu ve günü gelen abonelikleri işler; çağrılar sıraya girer.
  void _sync() {
    syncing = syncing.then((_) async {
      await WidgetBridge.drain(widget.db, () async {
        await widget.db.ensureAccount();
        final accounts = await widget.db.watchAccounts().first;
        final wanted = widget.settings.state.widgetAccount;
        return (accounts.where((a) => a.id == wanted).firstOrNull ?? accounts.firstOrNull)?.id;
      });
      await widget.db.processDueSubscriptions(DateTime.now());
      _pushSoon();
    }).catchError((Object e) {
      debugPrint('Eşitleme hatası: $e');
    });
  }

  void _pushSoon() {
    debounce?.cancel();
    debounce = Timer(const Duration(milliseconds: 300), () {
      if (finance.state.ready) WidgetBridge.push(finance.state, widget.settings.state.presets);
    });
  }

  void _open(Uri? uri) {
    if (uri?.host != 'add') return;
    WidgetsBinding.instance.addPostFrameCallback(
        (_) => nav.currentState?.push(entryRoute(income: uri!.queryParameters['in'] == '1')));
    WidgetsBinding.instance.scheduleFrame();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    debounce?.cancel();
    for (final s in subs) {
      s.cancel();
    }
    finance.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
        providers: [BlocProvider.value(value: finance), BlocProvider.value(value: widget.settings)],
        child: BlocSelector<SettingsCubit, SettingsState, ThemeMode>(
          selector: (s) => s.theme,
          builder: (context, mode) => _app(mode: mode, nav: nav, home: Shell(initialTab: widget.initialTab)),
        ),
      );
}

/// Veritabanı açılamadığında veri silinmez; yalnızca yeniden denenir.
class _FailedApp extends StatelessWidget {
  final VoidCallback onRetry;
  const _FailedApp({required this.onRetry});

  @override
  Widget build(BuildContext context) => _app(
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Text('Veriler açılamadı', style: context.t.headlineMedium),
                  const SizedBox(height: 8),
                  const Text('Cihazında boş alan olduğundan emin olup tekrar dene. Kayıtların silinmedi.',
                      textAlign: TextAlign.center),
                  const SizedBox(height: 24),
                  FilledButton(onPressed: onRetry, child: const Text('Tekrar dene')),
                ]),
              ),
            ),
          ),
        ),
      );
}
