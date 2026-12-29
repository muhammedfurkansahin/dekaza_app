import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState extends Equatable {
  final ThemeMode theme;

  /// Widget'tan eklenen kayıtların yazılacağı hesap; boşsa ilk hesap.
  final int? widgetAccount;
  final List<int> presets;
  const SettingsState({this.theme = ThemeMode.system, this.widgetAccount, this.presets = defaultPresets});

  static const defaultPresets = [50, 100, 250, 500];

  @override
  List<Object?> get props => [theme, widgetAccount, presets];
}

class SettingsCubit extends Cubit<SettingsState> {
  final SharedPreferences prefs;

  SettingsCubit(this.prefs)
      : super(SettingsState(
          theme: ThemeMode.values.asNameMap()[prefs.getString('theme')] ?? ThemeMode.system,
          widgetAccount: prefs.getInt('widgetAccount'),
          presets: _parse(prefs.getStringList('presets')),
        ));

  static List<int> _parse(List<String>? v) {
    final out = [for (final s in v ?? const <String>[]) int.tryParse(s) ?? 0].where((x) => x > 0).toList();
    return out.length == 4 ? out : SettingsState.defaultPresets;
  }

  void setTheme(ThemeMode m) {
    prefs.setString('theme', m.name);
    emit(SettingsState(theme: m, widgetAccount: state.widgetAccount, presets: state.presets));
  }

  void setWidgetAccount(int id) {
    prefs.setInt('widgetAccount', id);
    emit(SettingsState(theme: state.theme, widgetAccount: id, presets: state.presets));
  }

  void setPresets(List<int> p) {
    prefs.setStringList('presets', [for (final x in p) '$x']);
    emit(SettingsState(theme: state.theme, widgetAccount: state.widgetAccount, presets: p));
  }
}
