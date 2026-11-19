import 'package:shared_preferences/shared_preferences.dart';

/// A última lição aberta, só no aparelho e fora da exportação (LOBBY-31, LOBBY-35).
class LastLessonStore {
  LastLessonStore(this._prefs);

  static const _key = 'lastOpenedLesson';

  final SharedPreferences _prefs;

  /// Chave da lição (`pack:<n>` ou `imported:<id>`); nula se nenhuma foi aberta.
  String? get key => _prefs.getString(_key);

  Future<void> remember(String lessonKey) => _prefs.setString(_key, lessonKey);
}
