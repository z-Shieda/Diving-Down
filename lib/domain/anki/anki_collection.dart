/// Dados lidos de um `.apkg`, em memória, antes de qualquer gravação.
class AnkiCollection {
  const AnkiCollection({required this.noteTypes, required this.notes});

  /// Só os tipos que têm notas.
  final List<AnkiNoteType> noteTypes;

  /// Em ordem de criação (`notes.id`).
  final List<AnkiNote> notes;
}

class AnkiNoteType {
  const AnkiNoteType({required this.id, required this.name, required this.fields, required this.isCloze});

  final int id;
  final String name;

  /// Nomes dos campos, em ordem.
  final List<String> fields;
  final bool isCloze;
}

class AnkiNote {
  const AnkiNote({
    required this.id,
    required this.noteTypeId,
    required this.fields,
    required this.deckId,
    required this.deckName,
    required this.isCloze,
    required this.reviews,
  });

  /// Data de criação em milissegundos.
  final int id;
  final int noteTypeId;

  /// Texto bruto dos campos, com HTML.
  final List<String> fields;

  /// Deck do primeiro cartão (CONT-07).
  final int deckId;

  /// Caminho completo do deck, separado por " - " (SUB-02).
  final String deckName;

  /// O tipo é cloze ou um campo tem lacuna (`{{c1::`).
  final bool isCloze;

  /// Revisões do primeiro cartão, em ordem (HIS-04).
  final List<AnkiReview> reviews;
}

/// Uma linha de `revlog`.
class AnkiReview {
  const AnkiReview({required this.id, required this.ease, required this.type});

  /// Data da revisão em milissegundos.
  final int id;

  /// Resposta: 1 a 4, ou 0 quando não conta.
  final int ease;

  /// 3 é revisão em deck filtrado.
  final int type;
}
