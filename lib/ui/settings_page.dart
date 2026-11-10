import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/app_localizations.dart';
import '../l10n/initial_locale.dart';

/// Língua da interface (UI-01, UI-02). A escolha fica guardada no aparelho.
class LocaleController extends ChangeNotifier {
  /// Sem escolha guardada, segue a língua do sistema ([initialLocale]).
  LocaleController(this._prefs, Locale system)
      : _locale = _saved(_prefs) ?? initialLocale(system);

  static const _key = 'interface_language';

  final SharedPreferences _prefs;
  Locale _locale;

  Locale get locale => _locale;

  Future<void> choose(Locale locale) async {
    _locale = locale;
    notifyListeners();
    await _prefs.setString(_key, locale.languageCode);
  }

  static Locale? _saved(SharedPreferences prefs) {
    final code = prefs.getString(_key);
    return code == null ? null : Locale(code);
  }
}

/// Tema da interface (THEME-01 a THEME-04). A escolha fica guardada no aparelho.
class ThemeController extends ChangeNotifier {
  /// Sem escolha guardada, abre escuro.
  ThemeController(this._prefs) : _mode = _saved(_prefs) ?? ThemeMode.dark;

  static const _key = 'interface_theme';

  final SharedPreferences _prefs;
  ThemeMode _mode;

  ThemeMode get mode => _mode;

  Future<void> choose(ThemeMode mode) async {
    _mode = mode;
    notifyListeners();
    await _prefs.setString(_key, mode.name);
  }

  static ThemeMode? _saved(SharedPreferences prefs) =>
      ThemeMode.values.where((m) => m.name == prefs.getString(_key)).firstOrNull;
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.locale, required this.theme});

  final LocaleController locale;
  final ThemeController theme;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final current = Localizations.localeOf(context).languageCode;
    final brightness = Theme.of(context).brightness;
    Widget themeOption(ThemeMode mode, Brightness shows, String label) => ListTile(
          title: Text(label),
          trailing: brightness == shows ? const Icon(Icons.check) : null,
          selected: brightness == shows,
          onTap: () => theme.choose(mode),
        );
    Widget option(String code, String label) => ListTile(
          title: Text(label),
          trailing: current == code ? const Icon(Icons.check) : null,
          selected: current == code,
          onTap: () => locale.choose(Locale(code)),
        );
    return Scaffold(
      appBar: AppBar(title: Text(l.settings)),
      body: ListView(
        children: [
          ListTile(title: Text(l.interfaceLanguage, style: Theme.of(context).textTheme.titleSmall)),
          option('pt', l.settingsPortuguese),
          option('en', l.settingsEnglish),
          ListTile(title: Text(l.interfaceTheme, style: Theme.of(context).textTheme.titleSmall)),
          themeOption(ThemeMode.dark, Brightness.dark, l.themeDark),
          themeOption(ThemeMode.light, Brightness.light, l.themeLight),
        ],
      ),
    );
  }
}
