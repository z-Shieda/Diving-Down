import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../data/database.dart' hide StudyDays;
import '../domain/anki/anki_collection.dart';
import '../domain/anki/anki_import_service.dart';
import '../domain/anki/apkg_reader.dart';
import '../domain/card_service.dart';
import '../domain/daily_queue_service.dart';
import '../domain/lessons/lesson_file.dart';
import '../domain/lessons/lesson_import_service.dart';
import '../domain/review_service.dart';
import '../domain/rule_error.dart';
import '../domain/speech/listening_round.dart';
import '../domain/speech/speaker.dart';
import '../domain/speech/speech_text.dart';
import '../domain/speech/speaking_round.dart';
import '../domain/stats/study_days.dart';
import '../domain/typing/reading_answers.dart';
import '../domain/typing/typing_round.dart';
import '../l10n/app_localizations.dart';
import '../l10n/rule_messages.dart';
import 'anki_import_page.dart';
import 'cards_page.dart';
import 'catalog_page.dart';
import 'decks_page.dart';
import 'lessons_page.dart';
import 'listen_buttons.dart';
import 'listening_page.dart';
import 'review_page.dart';
import 'settings_page.dart';
import 'speaking_page.dart';
import 'speech_scope.dart';
import 'typing_page.dart';

// Ações de deck usadas pela aba Decks e pelo lobby.

/// DECK-01: o formulário de criar deck.
Future<void> createDeck(BuildContext context, DecksController controller) async {
  await showDialog<void>(
    context: context,
    builder: (_) => DeckFormDialog(onSave: controller.create),
  );
}

/// DAY-08: a contagem do dia muda com a revisão e com os cartões editados.
Future<void> openDeck(
  BuildContext context,
  Deck deck, {
  required DecksController controller,
  required AppDatabase db,
  required ReadingSettings reading,
  DateTime Function() now = DateTime.now,
  Random? random,
}) async {
  await Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => CardsPage(db: db, deck: deck, reading: reading, now: now, random: random),
    ),
  );
  if (context.mounted) await controller.load();
}

/// EXP-02/EXP-03: lê o arquivo escolhido; cancelar não muda nada.
/// [onReading] avisa quando a leitura do `.apkg` começa e termina (IMP-02).
Future<void> importDeckFile(
  BuildContext context, {
  required DecksController controller,
  required AppDatabase db,
  required DeckFiles files,
  required LessonPackLoader loadLessonPack,
  required ApkgRead readApkg,
  required void Function(bool reading) onReading,
  AnkiImportService? ankiImport,
  DateTime Function() now = DateTime.now,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final file = await files.open();
  if (file == null || !context.mounted) return;
  if (ApkgReader.isApkg(file.name)) {
    return _importApkg(
      context,
      file.bytes,
      controller: controller,
      service: ankiImport ?? AnkiImportService(db, now: now),
      readApkg: readApkg,
      onReading: onReading,
    );
  }
  String message;
  try {
    final contents = utf8.decode(file.bytes, allowMalformed: true);
    if (LessonFile.isLessonFile(contents)) {
      // LFILE-01 a LFILE-04: a lição vai para o fim da lista de lições.
      final pack = await loadLessonPack();
      final lesson = await LessonImportService(db, pack, now: now).importLesson(contents);
      message = l.lessonImported(lesson.title);
    } else {
      message = l.deckImported((await controller.importFile(contents)).name);
    }
  } on RuleError catch (e) {
    message = ruleMessage(l, e);
  }
  messenger.showSnackBar(SnackBar(content: Text(message)));
}

/// ANKI-01, ANKI-05, ANKI-06: a tela de importação só abre com o que importar.
/// IMP-02: durante a leitura, "Importar" fica desativado.
/// IMP-03: no fim, mostra o resultado e os decks novos.
Future<void> _importApkg(
  BuildContext context,
  Uint8List bytes, {
  required DecksController controller,
  required AnkiImportService service,
  required ApkgRead readApkg,
  required void Function(bool reading) onReading,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final AnkiCollection collection;
  final List<AnkiNoteTypePreview> previews;
  onReading(true);
  try {
    collection = await readApkg(bytes);
    previews = service.preview(collection);
  } on RuleError catch (e) {
    messenger.showSnackBar(SnackBar(content: Text(ruleMessage(l, e))));
    return;
  } catch (_) {
    messenger.showSnackBar(SnackBar(content: Text(l.ankiImportFailed)));
    return;
  } finally {
    onReading(false);
  }
  final result = await navigator.push<AnkiImportResult>(
    MaterialPageRoute(
      builder: (_) => AnkiImportPage(collection: collection, previews: previews, service: service),
    ),
  );
  if (result == null || !context.mounted) return;
  await controller.load();
  messenger.showSnackBar(
    SnackBar(content: Text(l.ankiImportResult(result.cards, result.decks, result.ignored))),
  );
}

/// FALA-03 a FALA-05: a rodada de fala com os cartões elegíveis, ou o aviso
/// quando não há nenhum.
Future<void> startSpeaking(
  BuildContext context,
  Deck deck, {
  required AppDatabase db,
  required ReadingSettings reading,
  required CatalogLoader loadCatalog,
  Random? random,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final eligible = await CardService(db).speakableCards(deck.id);
  if (eligible.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l.speakNoEligible)));
    return;
  }
  final kanji = await catalogKanjiOf(deck, loadCatalog);
  if (!context.mounted) return;
  await navigator.push(MaterialPageRoute<void>(
    builder: (_) => SpeakingPage(
      deck: deck,
      round: SpeakingRound.start(eligible, random: random, kanji: kanji),
      reading: reading,
      studyDays: StudyDays(db),
      kanji: kanji,
    ),
  ));
}

/// O deck em japonês de [decks] para uma rodada: um abre direto; vários pedem
/// a escolha; nenhum mostra [noDeckMessage] e devolve `null`, como cancelar.
Future<Deck?> pickJapaneseDeck(BuildContext context, List<Deck> decks, {required String noDeckMessage}) async {
  final l = AppLocalizations.of(context);
  final japanese = [for (final d in decks) if (d.language == DeckLanguage.ja) d];
  if (japanese.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(noDeckMessage)));
    return null;
  }
  if (japanese.length == 1) return japanese.single;
  return showDialog<Deck>(
    context: context,
    builder: (context) => SimpleDialog(
      title: Text(l.lobbyChooseDeck),
      children: [
        for (final d in japanese)
          SimpleDialogOption(onPressed: () => Navigator.of(context).pop(d), child: Text(d.name)),
      ],
    ),
  );
}

/// LOBBY-23 a LOBBY-25: a rodada de fala a partir de [decks]. Um deck em
/// japonês abre direto; vários pedem a escolha; nenhum mostra o aviso.
Future<void> pickJapaneseDeckAndSpeak(
  BuildContext context,
  List<Deck> decks, {
  required AppDatabase db,
  required ReadingSettings reading,
  required CatalogLoader loadCatalog,
  Random? random,
}) async {
  final deck = await pickJapaneseDeck(context, decks,
      noDeckMessage: AppLocalizations.of(context).lobbyNoJapaneseDeck);
  if (deck == null || !context.mounted) return;
  await startSpeaking(context, deck, db: db, reading: reading, loadCatalog: loadCatalog, random: random);
}

/// OUVIR-20: a rodada de ouvir a partir de [decks], com a mesma escolha de
/// deck da rodada de fala.
Future<void> pickJapaneseDeckAndListen(
  BuildContext context,
  List<Deck> decks, {
  required AppDatabase db,
  Speaker? speaker,
  Random? random,
  DateTime Function()? now,
  TargetPlatform? platform,
}) async {
  final deck = await pickJapaneseDeck(context, decks,
      noDeckMessage: AppLocalizations.of(context).lobbyNoJapaneseDeckListen);
  if (deck == null || !context.mounted) return;
  await startListening(context, deck, db: db, speaker: speaker, random: random, now: now, platform: platform);
}

/// OUVIR-01, EDGE-01, EDGE-03 a EDGE-05: monta a rodada de ouvir do [deck] com
/// os cartões elegíveis (os na data primeiro) e fala a 1ª palavra; sem voz
/// japonesa mostra o aviso da 009 e não abre. [speaker] padrão: o do [SpeechScope].
Future<void> startListening(
  BuildContext context,
  Deck deck, {
  required AppDatabase db,
  Speaker? speaker,
  Random? random,
  DateTime Function()? now,
  TargetPlatform? platform,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final voice = speaker ?? SpeechScope.of(context);
  final eligible = await CardService(db).speakableCards(deck.id);
  if (eligible.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l.listenNoEligible)));
    return;
  }
  if (!ListeningRound.hasEnoughMeanings(eligible)) {
    messenger.showSnackBar(SnackBar(content: Text(l.listenNeedMeanings)));
    return;
  }
  final due = await DailyQueueService(db, now: now).dueCardIds(deck.id);
  final round = ListeningRound.start(eligible, due, random: random);
  final first = round.current;
  // Elegível tem texto para falar (FALA-05).
  final text = SpeechText.forCard(language: deck.language, front: first.front, reading: first.reading)!;
  // A fala é da rodada: a página a para ao sair. Erro do mecanismo depois de
  // começar (VOZ-26) mostra o aviso por cima da rodada.
  final result = await voice.speak(text, slow: false, owner: round, onFailure: () {
    if (context.mounted) showNoVoiceDialog(context, platform: platform);
  });
  if (!context.mounted) return;
  if (result == SpeakResult.noJapaneseVoice) {
    await showNoVoiceDialog(context, platform: platform);
    return;
  }
  // Outra falha da voz: o aviso, e a rodada abre (dá para tocar "Ouvir de novo").
  if (result == SpeakResult.failed) await showNoVoiceDialog(context, platform: platform);
  if (!context.mounted) return;
  await navigator.push(MaterialPageRoute<void>(
    builder: (_) => ListeningPage(
      deck: deck,
      round: round,
      reviews: ReviewService(db, now: now),
      studyDays: StudyDays(db, now: now),
      platform: platform,
    ),
  ));
}

/// DIG-01, DIG-20: monta a rodada de digitar do [deck] com os cartões
/// elegíveis (os na data primeiro, kanji do catálogo pelas leituras do
/// KANJIDIC); sem elegíveis mostra o aviso e não abre.
Future<void> startTyping(
  BuildContext context,
  Deck deck, {
  required AppDatabase db,
  required CatalogLoader loadCatalog,
  Random? random,
  DateTime Function()? now,
}) async {
  final l = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context);
  final kanji = await catalogKanjiOf(deck, loadCatalog);
  final eligible = await CardService(db).typeableCards(deck.id, kanji: kanji);
  if (eligible.isEmpty) {
    messenger.showSnackBar(SnackBar(content: Text(l.typeNoEligible)));
    return;
  }
  final answers = {
    for (final c in eligible) c.id: ReadingAnswers.forCard(reading: c.reading, kanji: kanji[c.front]),
  };
  final due = await DailyQueueService(db, now: now).dueCardIds(deck.id);
  final round = TypingRound.start(eligible, due, answers, random: random);
  if (!context.mounted) return;
  await navigator.push(MaterialPageRoute<void>(
    builder: (_) => TypingPage(
      deck: deck,
      round: round,
      reviews: ReviewService(db, now: now),
      studyDays: StudyDays(db, now: now),
    ),
  ));
}

/// DIG-21, DIG-22: a rodada de digitar a partir de [decks], com a mesma
/// escolha de deck das rodadas de fala e de ouvir.
Future<void> pickJapaneseDeckAndType(
  BuildContext context,
  List<Deck> decks, {
  required AppDatabase db,
  required CatalogLoader loadCatalog,
  Random? random,
  DateTime Function()? now,
}) async {
  final deck = await pickJapaneseDeck(context, decks,
      noDeckMessage: AppLocalizations.of(context).lobbyNoJapaneseDeckType);
  if (deck == null || !context.mounted) return;
  await startTyping(context, deck, db: db, loadCatalog: loadCatalog, random: random, now: now);
}
