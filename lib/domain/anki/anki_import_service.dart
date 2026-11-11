import 'package:drift/drift.dart';

import '../../data/database.dart';
import '../deck_service.dart';
import '../import_service.dart';
import '../rule_error.dart';
import 'anki_collection.dart';
import 'anki_text.dart';

/// Um campo do Anki e o texto dele na primeira nota (MAP-01).
class AnkiFieldPreview {
  const AnkiFieldPreview(this.name, this.example);

  final String name;
  final String example;
}

/// Qual campo, por ordem, vira Frente, Verso e Leitura.
class AnkiFieldMapping {
  const AnkiFieldMapping({this.front, this.back, this.reading});

  final int? front;
  final int? back;
  final int? reading;
}

/// O que a tela mostra de um tipo de nota com cartões importáveis.
class AnkiNoteTypePreview {
  const AnkiNoteTypePreview({
    required this.noteTypeId,
    required this.name,
    required this.fields,
    required this.suggested,
  });

  final int noteTypeId;
  final String name;
  final List<AnkiFieldPreview> fields;
  final AnkiFieldMapping suggested;
}

/// O que entrou e o que ficou de fora.
class AnkiImportResult {
  const AnkiImportResult({required this.cards, required this.decks, required this.ignored});

  final int cards;
  final int decks;
  final int ignored;
}

/// Regras da importação do Anki. Toda a leitura já aconteceu em `ApkgReader`.
class AnkiImportService {
  AnkiImportService(this._db, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final AppDatabase _db;
  final DateTime Function() _now;

  /// Cria os decks, os cartões e as revisões com os campos de [mapping], por
  /// tipo de nota, em uma transação: qualquer erro não muda nada (IMP-01).
  Future<AnkiImportResult> importWith(
    AnkiCollection collection,
    Map<int, AnkiFieldMapping> mapping,
    DeckLanguage? language,
  ) async {
    for (final type in preview(collection)) {
      final fields = mapping[type.noteTypeId];
      if (fields?.front == null || fields?.back == null) {
        throw const RuleError(RuleCode.ankiFieldsMissing, 'Escolha os campos de Frente e Verso.');
      }
    }
    if (language == null) throw const RuleError(RuleCode.deckLanguageMissing);

    return _db.transaction(() => _write(collection, mapping, language));
  }

  Future<AnkiImportResult> _write(
    AnkiCollection collection,
    Map<int, AnkiFieldMapping> mapping,
    DeckLanguage language,
  ) async {
    final deckService = DeckService(_db);
    final deckIds = <int, int>{};
    var cards = 0;
    var ignored = 0;

    // SUB-05: a fila ordena por `createdAt` e `id`, e o `id` desempata notas do mesmo segundo.
    final notes = [...collection.notes]..sort((a, b) => a.id.compareTo(b.id));
    for (final note in notes) {
      if (!_importable(note)) {
        ignored++;
        continue;
      }
      final fields = mapping[note.noteTypeId]!;
      final front = _text(note, fields.front!);
      final back = _text(note, fields.back!);
      if (front.isEmpty || back.isEmpty) {
        ignored++;
        continue;
      }
      final reading = fields.reading == null ? '' : _text(note, fields.reading!);

      // O deck só existe se ao menos um cartão entrar (SUB-01, SUB-03).
      final deckId = deckIds[note.deckId] ??= await _db.into(_db.decks).insert(DecksCompanion.insert(
            name: await ImportService.freeName(deckService, note.deckName),
            language: language,
            createdAt: _now(),
          ));
      final cardId = await _db.into(_db.cards).insert(CardsCompanion.insert(
            deckId: deckId,
            front: front,
            back: back,
            reading: Value(reading.isEmpty ? null : reading),
            createdAt: DateTime.fromMillisecondsSinceEpoch(note.id),
          ));
      cards++;

      // A agenda sai dessas revisões pelo `Scheduler` (HIS-05).
      for (final review in note.reviews) {
        final grade = _grades[review.ease];
        if (grade == null) continue; // HIS-03
        await _db.into(_db.reviews).insert(ReviewsCompanion.insert(
              cardId: cardId,
              grade: grade,
              isPractice: Value(review.type == _filteredDeckType),
              reviewedAt: DateTime.fromMillisecondsSinceEpoch(review.id),
            ));
      }
    }
    // Os campos escolhidos podem deixar todas as notas vazias (ANKI-06).
    if (cards == 0) throw _noCards;
    return AnkiImportResult(cards: cards, decks: deckIds.length, ignored: ignored);
  }

  /// Tipos de nota com cartões importáveis, com exemplo e sugestão (MAP-01, MAP-02).
  /// Sem nenhum, recusa o arquivo (ANKI-06).
  List<AnkiNoteTypePreview> preview(AnkiCollection collection) {
    final firstNotes = <int, AnkiNote>{};
    for (final note in collection.notes.where(_importable)) {
      firstNotes.putIfAbsent(note.noteTypeId, () => note);
    }
    if (firstNotes.isEmpty) throw _noCards;

    return [
      for (final type in collection.noteTypes)
        if (firstNotes[type.id] case final note?)
          AnkiNoteTypePreview(
            noteTypeId: type.id,
            name: type.name,
            fields: [
              for (final (index, name) in type.fields.indexed) AnkiFieldPreview(name, _text(note, index)),
            ],
            suggested: AnkiFieldMapping(
              front: type.fields.isNotEmpty ? 0 : null,
              back: type.fields.length > 1 ? 1 : null,
              reading: type.fields.length > 2 ? 2 : null,
            ),
          ),
    ];
  }

  static bool _importable(AnkiNote note) => !note.isCloze && note.fields.any((f) => AnkiText.clean(f).isNotEmpty);

  /// O Anki aceita nota com menos campos que o tipo: o que falta é vazio.
  static String _text(AnkiNote note, int index) =>
      index < note.fields.length ? AnkiText.clean(note.fields[index]) : '';

  /// HIS-01: as quatro respostas do Anki.
  static const _grades = {1: Grade.again, 2: Grade.hard, 3: Grade.good, 4: Grade.easy};

  /// HIS-02: `revlog.type` de revisão em deck filtrado.
  static const _filteredDeckType = 3;

  static const _noCards = RuleError.invalidImport(ImportReason.apkgNoCards, 'nenhum cartão para importar');
}
