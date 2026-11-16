import 'package:diving_down/domain/speech/speaker.dart';
import 'package:diving_down/ui/speech_scope.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/fake_speaker.dart';

void main() {
  testWidgets('VOZ-03 SpeechScope.of devolve o speaker dado', (tester) async {
    final speaker = FakeSpeaker();
    Speaker? found;
    await tester.pumpWidget(SpeechScope(
      speaker: speaker,
      child: Builder(builder: (context) {
        found = SpeechScope.of(context);
        return const SizedBox();
      }),
    ));

    expect(found, same(speaker));
  });
}
