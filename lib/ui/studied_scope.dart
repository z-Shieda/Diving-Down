import 'package:flutter/widgets.dart';

/// Entrega às telas o aviso "o usuário estudou" (SYNC-02), passado pela raiz do app,
/// sem passar parâmetro por cada construtor. Sem o escopo (telas soltas nos testes), nada.
class StudiedScope extends InheritedWidget {
  const StudiedScope({super.key, required this.onStudied, required super.child});

  /// Fim de revisão, lição concluída ou atividade: pede uma sincronização.
  final VoidCallback onStudied;

  /// Avisa a raiz; chame com o widget ainda montado.
  static void notify(BuildContext context) => of(context)?.call();

  /// O aviso da raiz, para guardar e chamar depois (ao fim de uma gravação, ao sair da tela).
  static VoidCallback? of(BuildContext context) => context.getInheritedWidgetOfExactType<StudiedScope>()?.onStudied;

  /// Pede uma sincronização quando [saved] termina: a última resposta da rodada já está no banco.
  static void notifyAfter(BuildContext context, Future<void> saved) {
    final onStudied = of(context);
    if (onStudied != null) saved.whenComplete(onStudied);
  }

  @override
  bool updateShouldNotify(StudiedScope oldWidget) => onStudied != oldWidget.onStudied;
}
