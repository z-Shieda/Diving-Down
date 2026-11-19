import 'lesson_repository.dart';

/// A lição do "Continuar": a de [key] se ela existe e não está concluída;
/// senão nulo (LOBBY-32, LOBBY-34).
LessonEntry? continueEntry(String? key, List<LessonEntry> entries) {
  for (final entry in entries) {
    if (entry.key == key) return entry.completed ? null : entry;
  }
  return null;
}
