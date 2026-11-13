import '../../data/database.dart';
import '../scheduler.dart';

/// Estado de um kana; a ordem do enum é a ordem de avanço (STATE-07).
enum KanaStatus { newKana, learning, learned }

/// De onde vem o estado mostrado na tela.
enum KanaSource { combined, review, quiz }

/// Regras dos três estados por fonte (STATE-01 a STATE-07).
abstract final class KanaStatusRules {
  /// Intervalo da agenda, em dias, a partir do qual o kana está Aprendido (STATE-03).
  static const learnedIntervalDays = 7;

  /// Dias diferentes com acerto, depois do último erro, para Aprendido no quiz (STATE-05).
  static const learnedQuizDays = 3;

  /// Pela revisão do cartão do kana (STATE-01 a STATE-03), com a agenda da 002.
  static KanaStatus fromReviews(Iterable<Review> reviews) {
    final schedule = Scheduler.fromHistory(reviews);
    if (schedule.firstDay == null) return KanaStatus.newKana;
    return schedule.state.interval >= learnedIntervalDays ? KanaStatus.learned : KanaStatus.learning;
  }

  /// Pelas respostas do quiz desse kana (STATE-04 a STATE-06).
  static KanaStatus fromQuiz(Iterable<KanaQuizAttempt> attempts) {
    final sorted = attempts.toList()
      ..sort((a, b) {
        final byDate = a.answeredAt.compareTo(b.answeredAt);
        return byDate != 0 ? byDate : a.id.compareTo(b.id);
      });
    if (!sorted.any((a) => a.correct)) return KanaStatus.newKana;

    final lastError = sorted.lastIndexWhere((a) => !a.correct);
    final days = <DateTime>{
      for (final a in sorted.skip(lastError + 1))
        if (a.correct) _day(a.answeredAt),
    };
    return days.length >= learnedQuizDays ? KanaStatus.learned : KanaStatus.learning;
  }

  /// Visão Somados: o mais avançado dos dois (STATE-07).
  static KanaStatus combine(KanaStatus a, KanaStatus b) => a.index >= b.index ? a : b;

  static DateTime _day(DateTime at) {
    final local = at.toLocal();
    return DateTime(local.year, local.month, local.day);
  }
}
