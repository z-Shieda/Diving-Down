import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:diving_down/domain/lessons/romaji.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// O pacote real, lido pelo mesmo caminho que o app usa (asset declarado no pubspec).
Future<LessonPack> loadPack() async =>
    LessonPack.parse(await rootBundle.loadString('assets/lessons/pack_ja_v1.json'));

final kanaOnly = RegExp(r'^[ぁ-ゖァ-ヺー]+$');
final kanji = RegExp(r'[一-鿿々]');

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LES-04 pacote embutido tem 30 lições de 10 palavras, numeradas em ordem', () async {
    final pack = await loadPack();

    expect(pack.lessons, hasLength(30));
    for (var i = 0; i < pack.lessons.length; i++) {
      final lesson = pack.lessons[i];
      expect(lesson.title, startsWith('Lição ${i + 1} - '));
      expect(lesson.title.length, greaterThan('Lição ${i + 1} - '.length));
      expect(lesson.language, 'ja');
      expect(lesson.words, hasLength(10), reason: lesson.title);
    }
  });

  test('WORD-01 pacote traz cada palavra com kana, tradução e exemplo traduzido', () async {
    final pack = await loadPack();

    for (final lesson in pack.lessons) {
      for (final w in lesson.words) {
        final where = '${lesson.title}: ${w.writing}';
        expect(w.kana, matches(kanaOnly), reason: where);
        expect(w.translation.trim(), isNotEmpty, reason: where);
        expect(w.example?.trim(), isNotEmpty, reason: where);
        expect(w.exampleTranslation?.trim(), isNotEmpty, reason: where);
        // O romaji sai do kana inteiro, só com letras (READ-05).
        expect(Romaji.fromKana(w.kana), matches(RegExp(r"^[a-z']+$")), reason: where);
      }
    }
  });

  test('WORD-02 pacote: palavra sem kanji tem a escrita igual ao kana', () async {
    final pack = await loadPack();

    final withoutKanji = [
      for (final lesson in pack.lessons)
        for (final w in lesson.words)
          if (!kanji.hasMatch(w.writing)) w,
    ];
    expect(withoutKanji, isNotEmpty);
    for (final w in withoutKanji) {
      expect(w.writing, w.kana);
    }
  });

  test('LES-01 pacote não repete palavra nem tradução dentro da lição', () async {
    final pack = await loadPack();

    final writings = [for (final l in pack.lessons) for (final w in l.words) w.writing];
    expect(writings.toSet(), hasLength(300));
    // As opções do exercício saem das traduções da lição (EXE-02): nenhuma igual.
    for (final lesson in pack.lessons) {
      expect(lesson.words.map((w) => w.translation).toSet(), hasLength(10), reason: lesson.title);
    }
  });

  test('CRED-01 pacote lista as fontes com nome, licença e site', () async {
    final pack = await loadPack();

    expect(pack.sources.map((s) => (s.name, s.license, s.site)), [
      ('JMdict (EDRDG)', 'CC BY-SA 4.0', 'https://www.edrdg.org/wiki/index.php/JMdict-EDICT_Dictionary_Project'),
      ('Tatoeba', 'CC BY 2.0 FR', 'https://tatoeba.org'),
    ]);
  });
}
