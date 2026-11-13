import 'dart:convert';

import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os pacotes reais, lidos pelo mesmo caminho que o app usa (assets declarados no pubspec).
Future<LessonPack> loadPack(String name) async => LessonPack.parse(await rootBundle.loadString('assets/lessons/$name'));

/// As palavras cruas do pacote 2, com o campo `frequencia` que `LessonFile` ignora.
Future<List<Map<String, Object?>>> rawWords() async {
  final root = jsonDecode(await rootBundle.loadString('assets/lessons/pack_ja_v2.json')) as Map<String, Object?>;
  return [
    for (final l in (root['licoes'] as List<Object?>).cast<Map<String, Object?>>())
      ...(l['palavras'] as List<Object?>).cast<Map<String, Object?>>(),
  ];
}

final kanaOnly = RegExp(r'^[ぁ-ゖァ-ヺー]+$');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('PACK2-02 pacote 2 tem 30 lições de 10 palavras completas', () async {
    final pack = await loadPack('pack_ja_v2.json');

    expect(pack.lessons, hasLength(30));
    for (var i = 0; i < 30; i++) {
      final lesson = pack.lessons[i];
      final prefix = 'Lição ${i + 31} - ';
      expect(lesson.title, startsWith(prefix));
      expect(lesson.title.length, greaterThan(prefix.length), reason: lesson.title);
      expect(lesson.language, 'ja');
      expect(lesson.words, hasLength(10), reason: lesson.title);
      for (final w in lesson.words) {
        final where = '${lesson.title}: ${w.writing}';
        expect(w.writing.trim(), isNotEmpty, reason: where);
        expect(w.kana, matches(kanaOnly), reason: where);
        expect(w.translation.trim(), isNotEmpty, reason: where);
        expect(w.example?.trim(), isNotEmpty, reason: where);
        expect(w.exampleTranslation?.trim(), isNotEmpty, reason: where);
      }
      expect(lesson.words.map((w) => w.translation).toSet(), hasLength(10), reason: lesson.title);
    }
  });

  test('PACK2-03 pacote 2 não repete palavra do pacote 1', () async {
    final v1 = await loadPack('pack_ja_v1.json');
    final v2 = await loadPack('pack_ja_v2.json');

    final first = {for (final l in v1.lessons) for (final w in l.words) (w.writing, w.kana)};
    final second = [for (final l in v2.lessons) for (final w in l.words) (w.writing, w.kana)];
    expect(first, hasLength(300));
    expect(second, hasLength(300));
    expect(second.toSet(), hasLength(300));
    expect(second.where(first.contains), isEmpty);
  });

  test('PACK2-04 pacote 2 segue a frequência', () async {
    final words = await rawWords();

    expect(words, hasLength(300));
    int? previous;
    for (final w in words) {
      final frequency = w['frequencia'];
      expect(frequency, isA<int>(), reason: '${w['escrita']}');
      expect(frequency! as int, greaterThan(0), reason: '${w['escrita']}');
      if (previous != null) expect(frequency as int, lessThanOrEqualTo(previous), reason: '${w['escrita']}');
      previous = frequency as int;
    }
  });
}
