import 'package:diving_down/data/database.dart' show DeckLanguage, Grade;
import 'package:diving_down/domain/sync/sync_file.dart';

/// Documentos montados à mão para os testes da junção.
SyncDeck deck(String uuid, String name,
        {DeckLanguage language = DeckLanguage.ja, int created = 1, int at = 1000, String by = 'a', int limit = 20}) =>
    SyncDeck(
      uuid: uuid,
      name: name,
      language: language,
      newCardsPerDay: limit,
      catalogId: null,
      createdAt: DateTime.utc(2026, 11, created),
      updatedAt: at,
      updatedBy: by,
    );

SyncCard card(String uuid, String deck, String front,
        {String back = 'verso', String? reading, int at = 1000, String by = 'a', int created = 1}) =>
    SyncCard(
      uuid: uuid,
      deck: deck,
      front: front,
      back: back,
      reading: reading,
      createdAt: DateTime.utc(2026, 11, created),
      updatedAt: at,
      updatedBy: by,
    );

SyncReview review(String uuid, String card, {Grade grade = Grade.good, bool practice = false, DateTime? at}) =>
    SyncReview(uuid: uuid, card: card, grade: grade, practice: practice, at: at ?? DateTime.utc(2026, 11, 2, 8));

SyncLesson lesson(String uuid, String title, List<(String, String, String)> words, {int at = 1000, String by = 'a'}) =>
    SyncLesson(
      uuid: uuid,
      title: title,
      language: 'ja',
      createdAt: DateTime.utc(2026, 11, 3),
      updatedAt: at,
      updatedBy: by,
      words: [
        for (final (w, k, t) in words)
          SyncLessonWord(writing: w, kana: k, translation: t, example: null, exampleTranslation: null),
      ],
    );

SyncTombstone mark(String entity, String uuid, int at) => SyncTombstone(entity: entity, uuid: uuid, at: at);

/// Texto do documento, para comparar conteúdo inteiro.
String text(SyncDocument d) => SyncFile.encode(d);
