import 'package:diving_down/data/linux_hearer.dart';
import 'package:diving_down/domain/speech/hearer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('LNX-20 LinuxHearer responde indisponível', () async {
    const hearer = LinuxHearer();
    final result = await hearer.hear();

    expect(result, isA<HearFailure>());
    expect((result as HearFailure).kind, HearFailureKind.unavailable);
    expect(hearer.onlineOnly, isFalse);
    // Parar não falha e não muda a resposta seguinte.
    await hearer.stop();
    expect(((await hearer.hear()) as HearFailure).kind, HearFailureKind.unavailable);
  });
}
