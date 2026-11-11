/// Dados lidos de um `.apkg`, em memória, antes de qualquer gravação.
class AnkiCollection {
  const AnkiCollection({required this.noteTypes, required this.notes});

  /// Só os tipos que têm notas.
  final List<AnkiNoteType> noteTypes;

  /// Em ordem de criação (`notes.id`).
  final List<AnkiNote> notes;
}

class AnkiNoteType {
  const AnkiNoteType({required this.id, required this.name, required this.fields});

  final int id;
  final String name;

  /// Nomes dos campos, em ordem.
  final List<String> fields;
}

class AnkiNote {
  const AnkiNote({
    required this.id,
    required this.noteTypeId,
    required this.fields,
    required this.deckId,
    required this.deckName,
  });

  /// Data de criação em milissegundos.
  final int id;
  final int noteTypeId;

  /// Texto bruto dos campos, com HTML.
  final List<String> fields;

  final int deckId;

  /// Caminho completo do deck, separado por " - " (SUB-02).
  final String deckName;
}
