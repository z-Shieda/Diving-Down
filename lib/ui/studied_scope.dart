import 'package:flutter/widgets.dart';

/// Entrega às telas o aviso "o usuário estudou" (SYNC-02), passado pela raiz do app,
/// sem passar parâmetro por cada construtor. Sem o escopo (telas soltas nos testes), nada.
class StudiedScope extends InheritedWidget {
  const StudiedScope({super.key, required this.onStudied, required super.child});

  /// Fim de revisão, lição concluída ou atividade: pede uma sincronização.
  final VoidCallback onStudied;

  /// Avisa a raiz; chame com o widget ainda montado.
  static void notify(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StudiedScope>()?.onStudied();

  @override
  bool updateShouldNotify(StudiedScope oldWidget) => onStudied != oldWidget.onStudied;
}
