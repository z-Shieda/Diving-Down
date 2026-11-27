import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'data/database.dart';
import 'data/last_lesson_store.dart';
import 'ui/app.dart';
import 'ui/settings_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final locale = LocaleController(prefs, PlatformDispatcher.instance.locale);
  final db = AppDatabase();
  runApp(DivingDownApp(db: db, locale: locale, theme: ThemeController(prefs),
      reading: ReadingSettings(prefs), writing: WritingSettings(prefs), lastLesson: LastLessonStore(db, prefs),
      reminder: ReminderSettings(prefs)));
}
