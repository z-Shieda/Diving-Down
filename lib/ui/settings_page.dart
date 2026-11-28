import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/notifier.dart';
import '../domain/stats/reminder_sync.dart';
import '../domain/sync/sync_controller.dart';
import '../l10n/app_localizations.dart';
import '../l10n/initial_locale.dart';
import 'catalog_page.dart';
import 'credits_page.dart';
import 'lessons_page.dart';
import 'sync_section.dart';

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

/// Opções de leitura (READ-01, READ-02, READ-04), guardadas como o tema.
class ReadingSettings extends ChangeNotifier {
  /// Sem escolha guardada, mostra o kana e o romaji.
  ReadingSettings(this._prefs)
      : _showRomaji = _prefs.getBool(_romajiKey) ?? true,
        _showKana = _prefs.getBool(_kanaKey) ?? true;

  static const _romajiKey = 'reading_show_romaji';
  static const _kanaKey = 'reading_show_kana';

  final SharedPreferences _prefs;
  bool _showRomaji;
  bool _showKana;

  /// A opção "Mostrar romaji".
  bool get showRomaji => _showRomaji;

  /// A opção "Mostrar kana".
  bool get showKana => _showKana;

  /// READ-02: sem o kana, o romaji também fica escondido.
  bool get romajiVisible => _showRomaji && _showKana;

  Future<void> setShowRomaji(bool value) async {
    _showRomaji = value;
    notifyListeners();
    await _prefs.setBool(_romajiKey, value);
  }

  Future<void> setShowKana(bool value) async {
    _showKana = value;
    notifyListeners();
    await _prefs.setBool(_kanaKey, value);
  }
}

/// "Esconder traduções" da aba Escrever, lembrado entre aberturas do app (HIDE-04).
class WritingSettings extends ChangeNotifier {
  /// Sem escolha guardada, as traduções aparecem.
  WritingSettings(this._prefs) : _hideTranslations = _prefs.getBool(_hideKey) ?? false;

  /// Gravada como `flutter.writing_hide_translations`.
  static const _hideKey = 'writing_hide_translations';

  final SharedPreferences _prefs;
  bool _hideTranslations;

  bool get hideTranslations => _hideTranslations;

  Future<void> setHideTranslations(bool value) async {
    _hideTranslations = value;
    notifyListeners();
    await _prefs.setBool(_hideKey, value);
  }
}

/// "Lembrete diário" no Android: ligado e horário, lembrados entre aberturas do app (LEMB-01, LEMB-11).
class ReminderSettings extends ChangeNotifier implements ReminderConfig {
  /// Na primeira vez, desligado e às 20:00.
  ReminderSettings(this._prefs)
      : _enabled = _prefs.getBool(_enabledKey) ?? false,
        _time = TimeOfDay(hour: _prefs.getInt(_hourKey) ?? 20, minute: _prefs.getInt(_minuteKey) ?? 0);

  static const _enabledKey = 'reminder_enabled';
  static const _hourKey = 'reminder_hour';
  static const _minuteKey = 'reminder_minute';

  final SharedPreferences _prefs;
  bool _enabled;
  TimeOfDay _time;

  @override
  bool get enabled => _enabled;

  TimeOfDay get time => _time;

  @override
  int get hour => _time.hour;

  @override
  int get minute => _time.minute;

  Future<void> setEnabled(bool value) async {
    _enabled = value;
    notifyListeners();
    await _prefs.setBool(_enabledKey, value);
  }

  Future<void> setTime(TimeOfDay value) async {
    _time = value;
    notifyListeners();
    await _prefs.setInt(_hourKey, value.hour);
    await _prefs.setInt(_minuteKey, value.minute);
  }
}

class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.locale,
    required this.theme,
    required this.reading,
    this.reminder,
    this.reminderSync,
    this.notifier,
    this.platform,
    this.loadLessonPack = loadBundledLessonPack,
    this.loadCatalog = loadBundledCatalog,
    this.sync,
    this.syncClouds = const [],
    this.cancelSyncConnect,
  });

  final LocaleController locale;
  final ThemeController theme;
  final ReadingSettings reading;

  /// "Lembrete diário" (LEMB-01 a LEMB-06); sem eles, o item não aparece.
  final ReminderSettings? reminder;
  final ReminderSync? reminderSync;
  final Notifier? notifier;

  /// Sistema em que o app roda; padrão `defaultTargetPlatform`. O lembrete é só do Android (LEMB-02).
  final TargetPlatform? platform;
  final LessonPackLoader loadLessonPack;
  final CatalogLoader loadCatalog;

  /// Sincronização (004); sem ela, a seção não aparece.
  final SyncController? sync;

  /// As nuvens disponíveis (`availableClouds`, CONN-07).
  final List<String> syncClouds;

  /// "Cancelar" do login do PC.
  final VoidCallback? cancelSyncConnect;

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
          ListTile(title: Text(l.settingsReading, style: Theme.of(context).textTheme.titleSmall)),
          ListenableBuilder(
            listenable: reading,
            builder: (context, _) => Column(
              children: [
                SwitchListTile(
                  title: Text(l.settingsShowRomaji),
                  value: reading.showRomaji,
                  onChanged: reading.setShowRomaji,
                ),
                SwitchListTile(
                  title: Text(l.settingsShowKana),
                  value: reading.showKana,
                  onChanged: reading.setShowKana,
                ),
              ],
            ),
          ),
          if (sync case final sync?) SyncSection(controller: sync, clouds: syncClouds, cancelConnect: cancelSyncConnect),
          // CRED-01: as fontes do conteúdo das lições e do catálogo.
          ListTile(
            leading: const Icon(Icons.info_outline),
            title: Text(l.settingsCredits),
            onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => CreditsPage(loadPack: loadLessonPack, loadCatalog: loadCatalog)),
            ),
          ),
          ?_reminderSection(context),
        ],
      ),
    );
  }

  /// LEMB-01, LEMB-02: "Lembrete diário" com interruptor e horário, só no Android.
  Widget? _reminderSection(BuildContext context) {
    final reminder = this.reminder;
    final sync = reminderSync;
    final notifier = this.notifier;
    if ((platform ?? defaultTargetPlatform) != TargetPlatform.android) return null;
    if (reminder == null || sync == null || notifier == null) return null;
    final l = AppLocalizations.of(context);

    Future<void> refresh() {
      // LEMB-07: o aviso na língua da interface.
      sync
        ..title = l.appTitle
        ..body = l.reminderNotificationBody;
      return sync.refresh();
    }

    Future<void> toggle(bool on) async {
      if (!on) {
        // LEMB-06: desligar cancela os avisos.
        await reminder.setEnabled(false);
        await refresh();
        return;
      }
      // LEMB-03: ligar pede a permissão; concedida, agenda.
      if (await notifier.requestPermission()) {
        await reminder.setEnabled(true);
        await refresh();
      } else if (context.mounted) {
        // LEMB-04: negada, o interruptor fica desligado e o aviso explica.
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.reminderDenied)));
      }
    }

    Future<void> pickTime() async {
      final picked = await showTimePicker(context: context, initialTime: reminder.time);
      if (picked == null) return;
      // LEMB-05: grava o horário e reagenda.
      await reminder.setTime(picked);
      await refresh();
    }

    return ListenableBuilder(
      listenable: reminder,
      builder: (context, _) => Column(
        children: [
          SwitchListTile(
            key: const ValueKey('reminder-switch'),
            title: Text(l.reminderTitle),
            value: reminder.enabled,
            onChanged: toggle,
          ),
          ListTile(
            key: const ValueKey('reminder-time'),
            title: Text(l.reminderTime),
            trailing: Text(reminder.time.format(context)),
            onTap: pickTime,
          ),
        ],
      ),
    );
  }
}
