import 'package:flutter/material.dart' hide Card;

import '../data/database.dart';
import '../domain/catalog/catalog.dart';
import '../domain/speech/speaking_round.dart';
import '../l10n/app_localizations.dart';
import 'settings_page.dart';

/// Rodada de fala de um deck: uma palavra por vez, o microfone e o resultado.
class SpeakingPage extends StatefulWidget {
  const SpeakingPage({
    super.key,
    required this.deck,
    required this.round,
    required this.reading,
    this.kanji = const {},
  });

  final Deck deck;
  final SpeakingRound round;
  final ReadingSettings reading;

  /// Kanji do catálogo pelo caractere, para o texto dos botões de ouvir.
  final Map<String, KanjiEntry> kanji;

  @override
  State<SpeakingPage> createState() => _SpeakingPageState();
}

class _SpeakingPageState extends State<SpeakingPage> {
  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Scaffold(appBar: AppBar(title: Text(l.speak)));
  }
}
