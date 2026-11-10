import 'package:diving_down/data/database.dart';
import 'package:diving_down/domain/deck_service.dart';
import 'package:diving_down/domain/rule_error.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

Matcher throwsRule(RuleCode code) =>
    throwsA(isA<RuleError>().having((e) => e.code, 'code', code));

void main() {
  late AppDatabase db;
  late DeckService decks;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    decks = DeckService(db);
  });

  test('DECK-01 deck salvo aparece na lista', () async {
    await decks.create('Japonês N5', DeckLanguage.ja);

    final list = await decks.list();
    expect(list, hasLength(1));
    expect(list.single.name, 'Japonês N5');
    expect(list.single.language, DeckLanguage.ja);
  });

  test('DECK-02 recusa nome vazio ou só espaços', () async {
    await expectLater(
        decks.create('', DeckLanguage.ja), throwsRule(RuleCode.deckNameEmpty));
    await expectLater(decks.create('   ', DeckLanguage.ja),
        throwsRule(RuleCode.deckNameEmpty));
    expect(await db.select(db.decks).get(), isEmpty);
  });

  test('DECK-03 recusa deck sem idioma', () async {
    await expectLater(decks.create('Japonês N5', null),
        throwsRule(RuleCode.deckLanguageMissing));
    expect(await db.select(db.decks).get(), isEmpty);
  });

  test('DECK-04 recusa nome repetido', () async {
    await decks.create('Japonês', DeckLanguage.ja);

    await expectLater(decks.create('Japonês', DeckLanguage.ja),
        throwsRule(RuleCode.deckNameTaken));
    await expectLater(decks.create('japonês ', DeckLanguage.en),
        throwsRule(RuleCode.deckNameTaken));
    await expectLater(decks.create('  JAPONÊS', DeckLanguage.pt),
        throwsRule(RuleCode.deckNameTaken));

    final rows = await db.select(db.decks).get();
    expect(rows.map((d) => d.name), ['Japonês']);
  });

  test('DECK-04 grava o nome sem os espaços das pontas', () async {
    await decks.create('  Inglês básico  ', DeckLanguage.en);

    final rows = await db.select(db.decks).get();
    expect(rows.single.name, 'Inglês básico');
  });
}
