import 'package:flutter/widgets.dart';

import '../domain/speech/speaker.dart';

/// Entrega o [Speaker] às telas, sem passar parâmetro por cada construtor.
class SpeechScope extends InheritedWidget {
  const SpeechScope({super.key, required this.speaker, required super.child});

  final Speaker speaker;

  static Speaker of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<SpeechScope>();
    assert(scope != null, 'SpeechScope ausente acima deste widget');
    return scope!.speaker;
  }

  @override
  bool updateShouldNotify(SpeechScope oldWidget) => speaker != oldWidget.speaker;
}
