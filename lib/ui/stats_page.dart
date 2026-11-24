import 'package:flutter/material.dart';

import '../data/database.dart' hide StudyDays;
import '../l10n/app_localizations.dart';

/// Tela de estatísticas, aberta pelo cartão da sequência no Início (SEQ-09).
class StatsPage extends StatefulWidget {
  const StatsPage({super.key, required this.db, this.now = DateTime.now});

  final AppDatabase db;
  final DateTime Function() now;

  @override
  State<StatsPage> createState() => _StatsPageState();
}

class _StatsPageState extends State<StatsPage> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(appBar: AppBar(title: Text(l.statsTitle)));
  }
}
