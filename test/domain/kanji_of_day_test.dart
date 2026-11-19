import 'package:diving_down/domain/catalog/catalog.dart';
import 'package:diving_down/domain/kanji_of_day.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Os kanji do deck kanji-basicos do catálogo real, pelo asset que o app usa.
Future<List<KanjiEntry>> bundledKanji() async {
  final catalog = Catalog.parse(await rootBundle.loadString('assets/catalog/catalog_ja_v1.json'));
  return catalog.decks.singleWhere((d) => d.id == 'kanji-basicos').kanji;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('LOBBY-37 kanji do dia fica igual no dia e muda no seguinte', () async {
    final kanji = await bundledKanji();
    expect(kanji.length, greaterThan(1));

    // Mesmo dia local: 00:00 e 23:59 dão o mesmo kanji.
    final morning = KanjiOfDay.pick(kanji, DateTime(2026, 11, 18));
    expect(KanjiOfDay.pick(kanji, DateTime(2026, 11, 18, 12, 30)).kanji, morning.kanji);
    expect(KanjiOfDay.pick(kanji, DateTime(2026, 11, 18, 23, 59, 59)).kanji, morning.kanji);

    // Dia seguinte: outro kanji.
    expect(KanjiOfDay.pick(kanji, DateTime(2026, 11, 19)).kanji, isNot(morning.kanji));

    // Trocas de horário de verão (EUA em 8/3 e 1/11, Europa em 29/3 e 25/10):
    // cada dia local é um kanji só e o seguinte é outro.
    for (final day in [DateTime(2026, 3, 8), DateTime(2026, 3, 29), DateTime(2026, 10, 25), DateTime(2026, 11, 1)]) {
      final start = KanjiOfDay.pick(kanji, DateTime(day.year, day.month, day.day));
      final end = KanjiOfDay.pick(kanji, DateTime(day.year, day.month, day.day, 23, 59));
      final next = KanjiOfDay.pick(kanji, DateTime(day.year, day.month, day.day + 1));
      expect(end.kanji, start.kanji, reason: 'dia $day');
      expect(next.kanji, isNot(start.kanji), reason: 'dia seguinte a $day');
    }

    // A lista real não repete em `length` dias seguidos, atravessando as trocas de horário.
    final seen = <String>{};
    for (var i = 0; i < kanji.length; i++) {
      seen.add(KanjiOfDay.pick(kanji, DateTime(2026, 2, 20 + i, 9)).kanji);
    }
    expect(seen, hasLength(kanji.length));
  });

  test('LOBBY-38 kanji do dia depende só da data', () async {
    final kanji = await bundledKanji();
    final date = DateTime(2026, 11, 18, 8);
    final first = KanjiOfDay.pick(kanji, date);

    // A mesma data dá o mesmo kanji em qualquer chamada e a qualquer hora.
    for (var i = 0; i < 5; i++) {
      expect(KanjiOfDay.pick(kanji, date).kanji, first.kanji);
    }
    expect(KanjiOfDay.pick(kanji, DateTime(2026, 11, 18, 21)).kanji, first.kanji);
    // Uma cópia da lista (sem nada além dos dados do catálogo) dá o mesmo resultado.
    expect(KanjiOfDay.pick([...kanji], date).kanji, first.kanji);
    // O kanji escolhido é da lista.
    expect(kanji.map((k) => k.kanji), contains(first.kanji));
  });
}
