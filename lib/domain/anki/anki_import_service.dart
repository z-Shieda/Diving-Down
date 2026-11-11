import '../../data/database.dart';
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

/// Regras da importação do Anki. Toda a leitura já aconteceu em `ApkgReader`.
class AnkiImportService {
  AnkiImportService(this._db);

  // ignore: unused_field
  final AppDatabase _db;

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

  static const _noCards = RuleError.invalidImport(ImportReason.apkgNoCards, 'nenhum cartão para importar');
}
