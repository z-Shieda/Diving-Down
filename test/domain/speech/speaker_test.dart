import 'package:diving_down/domain/speech/speaker.dart';
import 'package:flutter_test/flutter_test.dart';

/// Speaker mínimo sobre o mixin: guarda se a fala do aparelho está tocando.
class _Device with SpeechOwnership {
  bool playing = false;

  @override
  Future<SpeakResult> speakText(String text, {required bool slow}) async {
    playing = true;
    return SpeakResult.spoken;
  }

  @override
  Future<void> stopSpeaking() async => playing = false;
}

void main() {
  test('VOZ-14 stopIfOwner do dono da última fala para', () async {
    final device = _Device();
    final screen = Object();
    await device.speak('ねこ', slow: false, owner: screen);
    expect(device.owner, same(screen));

    await device.stopIfOwner(screen);
    expect(device.playing, isFalse);
    expect(device.owner, isNull);
  });

  test('VOZ-14 stopIfOwner de outro dono não para', () async {
    final device = _Device();
    final row1 = Object();
    final row2 = Object();
    await device.speak('いぬ', slow: false, owner: row1);
    await device.speak('ねこ', slow: true, owner: row2);

    // A linha 1 sai da tela, mas a fala é da linha 2: segue tocando.
    await device.stopIfOwner(row1);
    expect(device.playing, isTrue);
    expect(device.owner, same(row2));
  });

  test('VOZ-14 depois de stop nenhum dono', () async {
    final device = _Device();
    final screen = Object();
    await device.speak('ねこ', slow: false, owner: screen);
    await device.stop();
    expect(device.playing, isFalse);
    expect(device.owner, isNull);

    // Nova fala sem dono: sair da tela antiga não a para.
    await device.speak('いぬ', slow: false);
    await device.stopIfOwner(screen);
    expect(device.playing, isTrue);
  });
}
