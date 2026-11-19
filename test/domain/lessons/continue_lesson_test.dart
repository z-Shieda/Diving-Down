import 'package:diving_down/domain/lessons/continue_lesson.dart';
import 'package:diving_down/domain/lessons/lesson_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const greetings = LessonEntry(key: 'pack:1', title: 'Cumprimentos', wordCount: 8, completed: true);
  const food = LessonEntry(key: 'pack:2', title: 'Comida', wordCount: 10, completed: false);
  const travel = LessonEntry(key: 'imported:3', title: 'Viagem', wordCount: 6, completed: false);
  const entries = [greetings, food, travel];

  test('LOBBY-32 Continuar mostra a lição não concluída', () {
    expect(continueEntry('pack:2', entries), same(food));
    expect(continueEntry('imported:3', entries)?.title, 'Viagem');
  });

  test('LOBBY-34 Continuar some com lição concluída ou ausente', () {
    // Sem chave guardada.
    expect(continueEntry(null, entries), isNull);
    // Chave de uma lição que não existe mais.
    expect(continueEntry('imported:99', entries), isNull);
    expect(continueEntry('pack:2', const []), isNull);
    // Lição concluída.
    expect(continueEntry('pack:1', entries), isNull);
  });
}
