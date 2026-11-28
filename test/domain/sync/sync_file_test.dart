import 'dart:convert';

import 'package:diving_down/data/database.dart' show DeckLanguage, Grade;
import 'package:diving_down/data/drive_cloud_file.dart';
import 'package:diving_down/domain/sync/sync_file.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

/// Documento com um item de cada lista do formato (design, "Formato do arquivo na nuvem").
SyncDocument sample() => SyncDocument(
      writtenBy: 'aparelho-a',
      decks: [
        SyncDeck(
          uuid: 'deck-1',
          name: 'Japonês N5',
          language: DeckLanguage.ja,
          newCardsPerDay: 20,
          catalogId: null,
          createdAt: DateTime.utc(2026, 11, 1, 12),
          updatedAt: 1762000000000,
          updatedBy: 'aparelho-a',
        ),
      ],
      cards: [
        SyncCard(
          uuid: 'card-1',
          deck: 'deck-1',
          front: '今日',
          back: 'hoje',
          reading: 'きょう',
          createdAt: DateTime.utc(2026, 11, 1, 12),
          updatedAt: 1762000000000,
          updatedBy: 'aparelho-a',
        ),
      ],
      reviews: [
        SyncReview(uuid: 'rev-1', card: 'card-1', grade: Grade.good, practice: false, at: DateTime.utc(2026, 11, 2, 8, 15)),
      ],
      lessons: [
        SyncLesson(
          uuid: 'lic-1',
          title: 'Lição do Claude',
          language: 'ja',
          createdAt: DateTime.utc(2026, 11, 3),
          updatedAt: 1762000000000,
          updatedBy: 'aparelho-a',
          words: const [
            SyncLessonWord(writing: '今日', kana: 'きょう', translation: 'hoje', example: null, exampleTranslation: null),
          ],
        ),
      ],
      completedLessons: [SyncCompletedLesson(lessonKey: 'pack:3', at: DateTime.utc(2026, 11, 5, 20))],
      writing: [SyncWriting(kanji: '日', device: 'aparelho-a', count: 2, lastAt: DateTime.utc(2026, 11, 20, 10))],
      sentences: [SyncSentence(text: '今日はいい天気', savedAt: DateTime.utc(2026, 11, 21, 9))],
      studyDays: const ['2026-11-20', '2026-11-21'],
      kanaAttempts: [SyncKanaAttempt(uuid: 'kana-1', kana: 'あ', correct: true, at: DateTime.utc(2026, 11, 13, 18))],
      lastLesson: const SyncLastLesson(lessonKey: 'pack:3', at: 1762000000000),
      tombstones: const [SyncTombstone(entity: 'deck', uuid: 'deck-9', at: 1762100000000)],
    );

Map<String, Object?> sampleJson() => jsonDecode(SyncFile.encode(sample())) as Map<String, Object?>;

/// [change] mexe no JSON do exemplo; o texto resultante vai para o parse.
String broken(void Function(Map<String, dynamic> json) change) {
  final json = jsonDecode(SyncFile.encode(sample())) as Map<String, dynamic>;
  change(json);
  return jsonEncode(json);
}

void main() {
  test('SYNC-08 arquivo único versionado na pasta do app', () async {
    final text = SyncFile.encode(sample());
    final json = jsonDecode(text) as Map<String, Object?>;

    expect(syncFileName, 'diving_down_sync.json');
    expect(json['tipo'], 'sincronizacao');
    expect(json['versao_formato'], 1);
    // Ida e volta igual byte a byte, e o documento lido é o mesmo.
    expect(SyncFile.parse(text), sample());
    expect(utf8.encode(SyncFile.encode(SyncFile.parse(text))), utf8.encode(text));
    // Formato aberto: o arquivo é JSON legível, com as datas em UTC ao segundo.
    expect((json['revisoes'] as List).single, {
      'id': 'rev-1',
      'cartao': 'card-1',
      'resposta': 'bom',
      'treino': false,
      'data': '2026-11-02T08:15:00Z',
    });

    // Na pasta oculta do app (appDataFolder): o Drive procura, cria e grava ali um só arquivo,
    // com esse nome, e cada gravação devolve a version nova.
    final requests = <http.Request>[];
    final drive = DriveCloudFile(MockClient((r) async {
      requests.add(r);
      final body = switch (r.method) {
        'GET' => {'files': <Object>[]},
        'POST' => {'id': 'novo', 'version': '1'},
        _ => {'id': 'novo', 'version': '2'},
      };
      return http.Response(jsonEncode(body), 200, headers: {'content-type': 'application/json'});
    }), ({bool refresh = false}) async => 'token');
    expect(DriveCloudFile.fileName, syncFileName);

    expect(await drive.stat(), isEmpty);
    final created = await drive.create(utf8.encode(text));
    final updated = await drive.update(created.id, utf8.encode(text));

    final [stat, create, update] = requests;
    expect(stat.url.queryParameters['spaces'], 'appDataFolder');
    expect(stat.url.queryParameters['q'], "name='$syncFileName' and trashed=false");
    final multipart = utf8.decode(create.bodyBytes);
    expect(multipart, contains('{"name":"$syncFileName","parents":["appDataFolder"]}'));
    expect(multipart, contains(text));
    expect(update.method, 'PATCH');
    expect(update.url.path, '/upload/drive/v3/files/novo');
    expect(utf8.decode(update.bodyBytes), text);
    expect((created.id, created.version), ('novo', 1));
    expect((updated.id, updated.version), ('novo', 2));
  });

  test('SYNC-08 o mesmo conteúdo em outra ordem gera os mesmos bytes', () {
    final a = SyncDocument(writtenBy: 'x', studyDays: const ['2026-11-21', '2026-11-20'], tombstones: const [
      SyncTombstone(entity: 'frase', uuid: 'b', at: 1),
      SyncTombstone(entity: 'deck', uuid: 'a', at: 2),
    ], sentences: [
      SyncSentence(text: 'い', savedAt: DateTime.utc(2026)),
      SyncSentence(text: 'あ', savedAt: DateTime.utc(2026)),
    ]);
    final b = SyncDocument(writtenBy: 'x', studyDays: const ['2026-11-20', '2026-11-21'], tombstones: const [
      SyncTombstone(entity: 'deck', uuid: 'a', at: 2),
      SyncTombstone(entity: 'frase', uuid: 'b', at: 1),
    ], sentences: [
      SyncSentence(text: 'あ', savedAt: DateTime.utc(2026)),
      SyncSentence(text: 'い', savedAt: DateTime.utc(2026)),
    ]);

    expect(SyncFile.encode(a), SyncFile.encode(b));
    // Milissegundos não entram: o banco grava datas ao segundo.
    expect(
      SyncFile.encode(SyncDocument(writtenBy: 'x', sentences: [SyncSentence(text: 'あ', savedAt: DateTime.utc(2026, 1, 1, 0, 0, 0, 999))])),
      SyncFile.encode(SyncDocument(writtenBy: 'x', sentences: [SyncSentence(text: 'あ', savedAt: DateTime.utc(2026))])),
    );
  });

  test('MRG-09 arquivo sem configurações nem lembrete', () {
    final json = sampleJson();
    Set<String> keysOf(String list) => ((json[list] as List).single as Map).keys.cast<String>().toSet();

    expect(json.keys.toList(), [
      'tipo', 'versao_formato', 'gravado_por', 'decks', 'cartoes', 'revisoes', 'licoes', 'licoes_concluidas',
      'escrita', 'frases', 'dias_estudados', 'quiz_kana', 'ultima_licao', 'apagados',
    ]);
    expect(keysOf('decks'), {'id', 'nome', 'idioma', 'limite_novos', 'catalogo', 'criado_em', 'alterado_em', 'alterado_por'});
    expect(keysOf('cartoes'), {'id', 'deck', 'frente', 'verso', 'leitura', 'criado_em', 'alterado_em', 'alterado_por'});
    expect(keysOf('revisoes'), {'id', 'cartao', 'resposta', 'treino', 'data'});
    expect(keysOf('licoes'), {'id', 'titulo', 'idioma', 'criado_em', 'alterado_em', 'alterado_por', 'palavras'});
    expect(((json['licoes'] as List).single as Map)['palavras'], [
      {'escrita': '今日', 'kana': 'きょう', 'traducao': 'hoje', 'exemplo': null, 'traducao_exemplo': null},
    ]);
    expect(keysOf('licoes_concluidas'), {'licao', 'em'});
    expect(keysOf('escrita'), {'kanji', 'aparelho', 'vezes', 'ultima'});
    expect(keysOf('frases'), {'texto', 'salva_em'});
    expect(keysOf('quiz_kana'), {'id', 'kana', 'certo', 'em'});
    expect((json['ultima_licao'] as Map).keys.toSet(), {'licao', 'em'});
    expect(keysOf('apagados'), {'tipo', 'id', 'em'});
    final text = SyncFile.encode(sample());
    for (final setting in ['tema', 'lembrete', 'romaji', 'idioma_app', 'locale', 'theme', 'reminder']) {
      expect(text.contains('"$setting"'), isFalse, reason: setting);
    }
  });

  test('ERR-03 versão nova do arquivo pede atualizar o app', () {
    expect(() => SyncFile.parse(broken((j) => j['versao_formato'] = 2)), throwsA(SyncFileError.newerVersion));
    // Mesmo com campos que esta versão não conhece.
    expect(
      () => SyncFile.parse(jsonEncode({'tipo': 'sincronizacao', 'versao_formato': 7, 'outra_coisa': []})),
      throwsA(SyncFileError.newerVersion),
    );
  });

  test('ERR-04 arquivo danificado não muda nada', () {
    final reasons = <String, String>{
      'não é JSON': '{"tipo": "sincronizacao", ',
      'não é objeto': '[1, 2]',
      'tipo diferente': broken((j) => j['tipo'] = 'deck'),
      'sem tipo': broken((j) => j.remove('tipo')),
      'versão 0': broken((j) => j['versao_formato'] = 0),
      'versão em texto': broken((j) => j['versao_formato'] = '1'),
      'sem decks': broken((j) => j.remove('decks')),
      'deck sem nome': broken((j) => (j['decks'][0] as Map).remove('nome')),
      'deck com nome vazio': broken((j) => j['decks'][0]['nome'] = '  '),
      'idioma desconhecido': broken((j) => j['decks'][0]['idioma'] = 'xx'),
      'limite inválido': broken((j) => j['decks'][0]['limite_novos'] = 1000),
      'alterado_em em texto': broken((j) => j['decks'][0]['alterado_em'] = '1'),
      'cartão sem frente': broken((j) => j['cartoes'][0]['frente'] = ''),
      'revisão sem treino': broken((j) => (j['revisoes'][0] as Map).remove('treino')),
      'id repetido': broken((j) => (j['revisoes'] as List).add({...j['revisoes'][0] as Map})),
      'deck repetido': broken((j) => (j['decks'] as List).add({...j['decks'][0] as Map, 'nome': 'Outro'})),
      'cartão de deck inexistente': broken((j) => j['cartoes'][0]['deck'] = 'deck-nenhum'),
      'revisão de cartão inexistente': broken((j) => j['revisoes'][0]['cartao'] = 'card-nenhum'),
      'resposta desconhecida': broken((j) => j['revisoes'][0]['resposta'] = 'otimo'),
      'data inválida': broken((j) => j['revisoes'][0]['data'] = 'ontem'),
      'dia inválido': broken((j) => (j['dias_estudados'] as List).add('2026-02-30')),
      'marca de tipo desconhecido': broken((j) => j['apagados'][0]['tipo'] = 'licao'),
      'palavra sem kana': broken((j) => (j['licoes'][0]['palavras'][0] as Map).remove('kana')),
      'última lição sem data': broken((j) => (j['ultima_licao'] as Map).remove('em')),
    };
    for (final entry in reasons.entries) {
      expect(() => SyncFile.parse(entry.value), throwsA(SyncFileError.damaged), reason: entry.key);
    }
    // Referência a item apagado (com marca) é aceita.
    final marked = broken((j) {
      j['cartoes'][0]['deck'] = 'deck-9';
    });
    expect(SyncFile.parse(marked).cards.single.deck, 'deck-9');
  });
}
