import 'dart:convert';

import '../../data/database.dart' show DeckLanguage, Grade;
import '../export_service.dart' show gradeFileNames;

/// Nome do arquivo na pasta do app da nuvem (SYNC-08), o mesmo para qualquer nuvem.
const syncFileName = 'diving_down_sync.json';

/// Versão do formato que este app lê e grava (SYNC-08).
const syncFormatVersion = 1;

/// Por que o arquivo da nuvem não foi aceito. Nada é gravado em nenhum dos dois casos.
enum SyncFileError implements Exception {
  /// JSON inválido, campo faltando, `id` repetido, referência quebrada… (ERR-04, ERR-10).
  damaged,

  /// `versao_formato` maior que [syncFormatVersion] (ERR-03).
  newerVersion,
}

/// Item do arquivo: igualdade pelo conteúdo, do jeito que vai para o arquivo.
abstract class SyncItem {
  const SyncItem();

  Map<String, Object?> toJson();

  @override
  bool operator ==(Object other) =>
      other is SyncItem && other.runtimeType == runtimeType && jsonEncode(toJson()) == jsonEncode(other.toJson());

  @override
  int get hashCode => jsonEncode(toJson()).hashCode;

  @override
  String toString() => '$runtimeType${jsonEncode(toJson())}';
}

class SyncDeck extends SyncItem {
  const SyncDeck({
    required this.uuid,
    required this.name,
    required this.language,
    required this.newCardsPerDay,
    required this.catalogId,
    required this.createdAt,
    required this.updatedAt,
    required this.updatedBy,
  });

  final String uuid;
  final String name;
  final DeckLanguage language;
  final int newCardsPerDay;
  final String? catalogId;
  final DateTime createdAt;

  /// ms UTC.
  final int updatedAt;
  final String updatedBy;

  SyncDeck copyWith({String? uuid, String? name, int? updatedAt}) => SyncDeck(
        uuid: uuid ?? this.uuid,
        name: name ?? this.name,
        language: language,
        newCardsPerDay: newCardsPerDay,
        catalogId: catalogId,
        createdAt: createdAt,
        updatedAt: updatedAt ?? this.updatedAt,
        updatedBy: updatedBy,
      );

  @override
  Map<String, Object?> toJson() => {
        'id': uuid,
        'nome': name,
        'idioma': language.name,
        'limite_novos': newCardsPerDay,
        'catalogo': catalogId,
        'criado_em': _iso(createdAt),
        'alterado_em': updatedAt,
        'alterado_por': updatedBy,
      };
}

class SyncCard extends SyncItem {
  const SyncCard({
    required this.uuid,
    required this.deck,
    required this.front,
    required this.back,
    required this.reading,
    required this.createdAt,
    required this.updatedAt,
    required this.updatedBy,
  });

  final String uuid;

  /// `uuid` do deck.
  final String deck;
  final String front;
  final String back;
  final String? reading;
  final DateTime createdAt;
  final int updatedAt;
  final String updatedBy;

  SyncCard copyWith({String? uuid, String? deck}) => SyncCard(
        uuid: uuid ?? this.uuid,
        deck: deck ?? this.deck,
        front: front,
        back: back,
        reading: reading,
        createdAt: createdAt,
        updatedAt: updatedAt,
        updatedBy: updatedBy,
      );

  @override
  Map<String, Object?> toJson() => {
        'id': uuid,
        'deck': deck,
        'frente': front,
        'verso': back,
        'leitura': reading,
        'criado_em': _iso(createdAt),
        'alterado_em': updatedAt,
        'alterado_por': updatedBy,
      };
}

class SyncReview extends SyncItem {
  const SyncReview({
    required this.uuid,
    required this.card,
    required this.grade,
    required this.practice,
    required this.at,
  });

  final String uuid;

  /// `uuid` do cartão.
  final String card;
  final Grade grade;
  final bool practice;
  final DateTime at;

  SyncReview copyWith({String? uuid, String? card}) =>
      SyncReview(uuid: uuid ?? this.uuid, card: card ?? this.card, grade: grade, practice: practice, at: at);

  @override
  Map<String, Object?> toJson() => {
        'id': uuid,
        'cartao': card,
        'resposta': gradeFileNames[grade],
        'treino': practice,
        'data': _iso(at),
      };
}

class SyncLessonWord extends SyncItem {
  const SyncLessonWord({
    required this.writing,
    required this.kana,
    required this.translation,
    required this.example,
    required this.exampleTranslation,
  });

  final String writing;
  final String kana;
  final String translation;
  final String? example;
  final String? exampleTranslation;

  @override
  Map<String, Object?> toJson() => {
        'escrita': writing,
        'kana': kana,
        'traducao': translation,
        'exemplo': example,
        'traducao_exemplo': exampleTranslation,
      };
}

class SyncLesson extends SyncItem {
  const SyncLesson({
    required this.uuid,
    required this.title,
    required this.language,
    required this.createdAt,
    required this.updatedAt,
    required this.updatedBy,
    required this.words,
  });

  final String uuid;
  final String title;
  final String language;
  final DateTime createdAt;
  final int updatedAt;
  final String updatedBy;

  /// Na ordem da lição.
  final List<SyncLessonWord> words;

  SyncLesson copyWith({String? uuid}) => SyncLesson(
        uuid: uuid ?? this.uuid,
        title: title,
        language: language,
        createdAt: createdAt,
        updatedAt: updatedAt,
        updatedBy: updatedBy,
        words: words,
      );

  @override
  Map<String, Object?> toJson() => {
        'id': uuid,
        'titulo': title,
        'idioma': language,
        'criado_em': _iso(createdAt),
        'alterado_em': updatedAt,
        'alterado_por': updatedBy,
        'palavras': [for (final w in words) w.toJson()],
      };
}

class SyncCompletedLesson extends SyncItem {
  const SyncCompletedLesson({required this.lessonKey, required this.at});

  /// `pack:<n>` ou `imported:<uuid>`.
  final String lessonKey;
  final DateTime at;

  @override
  Map<String, Object?> toJson() => {'licao': lessonKey, 'em': _iso(at)};
}

/// Contagem da escrita de um kanji num aparelho (DATA-01).
class SyncWriting extends SyncItem {
  const SyncWriting({required this.kanji, required this.device, required this.count, required this.lastAt});

  final String kanji;
  final String device;
  final int count;
  final DateTime lastAt;

  @override
  Map<String, Object?> toJson() => {'kanji': kanji, 'aparelho': device, 'vezes': count, 'ultima': _iso(lastAt)};
}

class SyncSentence extends SyncItem {
  const SyncSentence({required this.text, required this.savedAt});

  final String text;
  final DateTime savedAt;

  @override
  Map<String, Object?> toJson() => {'texto': text, 'salva_em': _iso(savedAt)};
}

class SyncKanaAttempt extends SyncItem {
  const SyncKanaAttempt({required this.uuid, required this.kana, required this.correct, required this.at});

  final String uuid;
  final String kana;
  final bool correct;
  final DateTime at;

  @override
  Map<String, Object?> toJson() => {'id': uuid, 'kana': kana, 'certo': correct, 'em': _iso(at)};
}

class SyncLastLesson extends SyncItem {
  const SyncLastLesson({required this.lessonKey, required this.at});

  final String lessonKey;

  /// ms UTC.
  final int at;

  @override
  Map<String, Object?> toJson() => {'licao': lessonKey, 'em': at};
}

/// Marca de apagado: [entity] é `deck`, `card` ou `frase` (a Frase usa o texto como [uuid]).
class SyncTombstone extends SyncItem {
  const SyncTombstone({required this.entity, required this.uuid, required this.at});

  static const entities = {'deck', 'card', 'frase'};

  final String entity;
  final String uuid;

  /// ms UTC.
  final int at;

  @override
  Map<String, Object?> toJson() => {'tipo': entity, 'id': uuid, 'em': at};
}

/// O conteúdo inteiro do arquivo da nuvem (design, "Formato do arquivo na nuvem"). Sem
/// Configurações nem lembrete (MRG-09).
class SyncDocument extends SyncItem {
  const SyncDocument({
    required this.writtenBy,
    this.decks = const [],
    this.cards = const [],
    this.reviews = const [],
    this.lessons = const [],
    this.completedLessons = const [],
    this.writing = const [],
    this.sentences = const [],
    this.studyDays = const [],
    this.kanaAttempts = const [],
    this.lastLesson,
    this.tombstones = const [],
  });

  /// Id do aparelho que gravou.
  final String writtenBy;
  final List<SyncDeck> decks;
  final List<SyncCard> cards;
  final List<SyncReview> reviews;
  final List<SyncLesson> lessons;
  final List<SyncCompletedLesson> completedLessons;
  final List<SyncWriting> writing;
  final List<SyncSentence> sentences;

  /// Dias locais `AAAA-MM-DD`.
  final List<String> studyDays;
  final List<SyncKanaAttempt> kanaAttempts;
  final SyncLastLesson? lastLesson;
  final List<SyncTombstone> tombstones;

  /// Listas ordenadas pela identidade: o mesmo conteúdo dá os mesmos bytes (MRG-08).
  @override
  Map<String, Object?> toJson() => {
        'tipo': 'sincronizacao',
        'versao_formato': syncFormatVersion,
        'gravado_por': writtenBy,
        'decks': _sorted(decks, (d) => d.uuid),
        'cartoes': _sorted(cards, (c) => c.uuid),
        'revisoes': _sorted(reviews, (r) => r.uuid),
        'licoes': _sorted(lessons, (l) => l.uuid),
        'licoes_concluidas': _sorted(completedLessons, (c) => c.lessonKey),
        'escrita': _sorted(writing, (w) => '${w.kanji}\u0000${w.device}'),
        'frases': _sorted(sentences, (s) => s.text),
        'dias_estudados': [...studyDays]..sort(),
        'quiz_kana': _sorted(kanaAttempts, (k) => k.uuid),
        'ultima_licao': lastLesson?.toJson(),
        'apagados': _sorted(tombstones, (t) => '${t.entity}\u0000${t.uuid}'),
      };

  static List<Map<String, Object?>> _sorted<T extends SyncItem>(List<T> items, String Function(T) key) =>
      [for (final i in [...items]..sort((a, b) => key(a).compareTo(key(b)))) i.toJson()];
}

/// Lê e escreve o formato versão 1 (SYNC-08). A validação segue o estilo da importação (001).
class SyncFile {
  const SyncFile._();

  /// Texto do arquivo; o mesmo conteúdo gera sempre o mesmo texto.
  static String encode(SyncDocument doc) => jsonEncode(doc.toJson());

  /// Lança [SyncFileError] se o arquivo não for aceito (ERR-03, ERR-04).
  static SyncDocument parse(String text) {
    final Object? root;
    try {
      root = jsonDecode(text);
    } on FormatException {
      throw SyncFileError.damaged;
    }
    final r = _map(root);
    if (r['tipo'] != 'sincronizacao') throw SyncFileError.damaged;
    final version = r['versao_formato'];
    if (version is! int || version < 1) throw SyncFileError.damaged;
    if (version > syncFormatVersion) throw SyncFileError.newerVersion;

    final decks = [
      for (final d in _list(r['decks']).map(_map))
        SyncDeck(
          uuid: _id(d['id']),
          name: _text(d['nome']),
          language: DeckLanguage.values.firstWhere((l) => l.name == d['idioma'], orElse: () => throw SyncFileError.damaged),
          newCardsPerDay: _limit(d['limite_novos']),
          catalogId: _optional(d['catalogo']),
          createdAt: _date(d['criado_em']),
          updatedAt: _int(d['alterado_em']),
          updatedBy: _string(d['alterado_por']),
        ),
    ];
    final cards = [
      for (final c in _list(r['cartoes']).map(_map))
        SyncCard(
          uuid: _id(c['id']),
          deck: _id(c['deck']),
          front: _text(c['frente']),
          back: _text(c['verso']),
          reading: _optional(c['leitura']),
          createdAt: _date(c['criado_em']),
          updatedAt: _int(c['alterado_em']),
          updatedBy: _string(c['alterado_por']),
        ),
    ];
    final reviews = [
      for (final v in _list(r['revisoes']).map(_map))
        SyncReview(
          uuid: _id(v['id']),
          card: _id(v['cartao']),
          grade: gradeFileNames.entries
              .firstWhere((e) => e.value == v['resposta'], orElse: () => throw SyncFileError.damaged)
              .key,
          practice: _bool(v['treino']),
          at: _date(v['data']),
        ),
    ];
    final lessons = [
      for (final l in _list(r['licoes']).map(_map))
        SyncLesson(
          uuid: _id(l['id']),
          title: _text(l['titulo']),
          language: _text(l['idioma']),
          createdAt: _date(l['criado_em']),
          updatedAt: _int(l['alterado_em']),
          updatedBy: _string(l['alterado_por']),
          words: [
            for (final w in _list(l['palavras']).map(_map))
              SyncLessonWord(
                writing: _string(w['escrita']),
                kana: _string(w['kana']),
                translation: _string(w['traducao']),
                example: _optional(w['exemplo']),
                exampleTranslation: _optional(w['traducao_exemplo']),
              ),
          ],
        ),
    ];
    final completed = [
      for (final c in _list(r['licoes_concluidas']).map(_map))
        SyncCompletedLesson(lessonKey: _id(c['licao']), at: _date(c['em'])),
    ];
    final writing = [
      for (final w in _list(r['escrita']).map(_map))
        SyncWriting(kanji: _id(w['kanji']), device: _string(w['aparelho']), count: _int(w['vezes']), lastAt: _date(w['ultima'])),
    ];
    final sentences = [
      for (final s in _list(r['frases']).map(_map)) SyncSentence(text: _text(s['texto']), savedAt: _date(s['salva_em'])),
    ];
    final days = [for (final d in _list(r['dias_estudados'])) _day(d)];
    final kana = [
      for (final k in _list(r['quiz_kana']).map(_map))
        SyncKanaAttempt(uuid: _id(k['id']), kana: _id(k['kana']), correct: _bool(k['certo']), at: _date(k['em'])),
    ];
    final rawLast = r['ultima_licao'];
    final last = rawLast == null ? null : _map(rawLast);
    final lastLesson = last == null ? null : SyncLastLesson(lessonKey: _id(last['licao']), at: _int(last['em']));
    final tombstones = [
      for (final t in _list(r['apagados']).map(_map))
        SyncTombstone(
          entity: SyncTombstone.entities.contains(t['tipo']) ? t['tipo'] as String : throw SyncFileError.damaged,
          uuid: _id(t['id']),
          at: _int(t['em']),
        ),
    ];

    for (final ids in [
      decks.map((d) => d.uuid),
      cards.map((c) => c.uuid),
      reviews.map((v) => v.uuid),
      lessons.map((l) => l.uuid),
      kana.map((k) => k.uuid),
    ]) {
      final list = ids.toList();
      if (list.toSet().length != list.length) throw SyncFileError.damaged;
    }
    // Referência a item que não está no arquivo só vale se ele tem marca de apagado.
    Set<String> marked(String entity) => {for (final t in tombstones) if (t.entity == entity) t.uuid};
    final deckIds = {...decks.map((d) => d.uuid), ...marked('deck')};
    final cardIds = {...cards.map((c) => c.uuid), ...marked('card')};
    if (cards.any((c) => !deckIds.contains(c.deck))) throw SyncFileError.damaged;
    if (reviews.any((v) => !cardIds.contains(v.card))) throw SyncFileError.damaged;

    return SyncDocument(
      writtenBy: _string(r['gravado_por']),
      decks: decks,
      cards: cards,
      reviews: reviews,
      lessons: lessons,
      completedLessons: completed,
      writing: writing,
      sentences: sentences,
      studyDays: days,
      kanaAttempts: kana,
      lastLesson: lastLesson,
      tombstones: tombstones,
    );
  }

  static Map<String, Object?> _map(Object? v) => v is Map<String, Object?> ? v : throw SyncFileError.damaged;
  static List<Object?> _list(Object? v) => v is List ? v.cast<Object?>() : throw SyncFileError.damaged;
  static String _string(Object? v) => v is String ? v : throw SyncFileError.damaged;
  static int _int(Object? v) => v is int ? v : throw SyncFileError.damaged;
  static bool _bool(Object? v) => v is bool ? v : throw SyncFileError.damaged;
  static String? _optional(Object? v) => v == null ? null : _string(v);

  /// Texto não vazio (mesma regra de nome de deck e de cartão).
  static String _text(Object? v) => _string(v).trim().isEmpty ? throw SyncFileError.damaged : v as String;
  static String _id(Object? v) => _string(v).isEmpty ? throw SyncFileError.damaged : v as String;

  static int _limit(Object? v) {
    final n = _int(v);
    return n < 0 || n > 999 ? throw SyncFileError.damaged : n;
  }

  static DateTime _date(Object? v) {
    final parsed = DateTime.tryParse(_string(v));
    if (parsed == null) throw SyncFileError.damaged;
    return _second(parsed);
  }

  static String _day(Object? v) {
    final s = _string(v);
    final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
    if (m == null) throw SyncFileError.damaged;
    final d = DateTime.utc(int.parse(m[1]!), int.parse(m[2]!), int.parse(m[3]!));
    if (d.month != int.parse(m[2]!) || d.day != int.parse(m[3]!)) throw SyncFileError.damaged;
    return s;
  }
}

/// Data em UTC, cortada ao segundo (o banco grava datas em segundos).
DateTime syncDate(DateTime d) => _second(d);

DateTime _second(DateTime d) {
  final utc = d.toUtc();
  return DateTime.utc(utc.year, utc.month, utc.day, utc.hour, utc.minute, utc.second);
}

String _two(int n) => n.toString().padLeft(2, '0');

String _iso(DateTime d) {
  final u = _second(d);
  return '${u.year.toString().padLeft(4, '0')}-${_two(u.month)}-${_two(u.day)}T'
      '${_two(u.hour)}:${_two(u.minute)}:${_two(u.second)}Z';
}

/// Dia local `AAAA-MM-DD` de [d] (dias estudados, DATA-03).
String syncDay(DateTime d) {
  final l = d.toLocal();
  return '${l.year.toString().padLeft(4, '0')}-${_two(l.month)}-${_two(l.day)}';
}
