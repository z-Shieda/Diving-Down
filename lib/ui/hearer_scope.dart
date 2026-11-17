import 'package:flutter/widgets.dart';

import '../domain/speech/hearer.dart';

/// Entrega o [Hearer] às telas, sem passar parâmetro por cada construtor.
class HearerScope extends InheritedWidget {
  const HearerScope({super.key, required this.hearer, required super.child});

  final Hearer hearer;

  static Hearer of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<HearerScope>();
    assert(scope != null, 'HearerScope ausente acima deste widget');
    return scope!.hearer;
  }

  @override
  bool updateShouldNotify(HearerScope oldWidget) => hearer != oldWidget.hearer;
}
