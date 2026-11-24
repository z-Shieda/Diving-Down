import 'package:flutter/services.dart';

import '../domain/typing/romaji_kana.dart';

/// Troca o romaji do campo por hiragana enquanto se digita (DIG-05), com o
/// cursor no fim. Kana digitado passa igual (DIG-06), e nada muda enquanto o
/// teclado compõe uma palavra (`composing` ativo), para não brigar com
/// teclados japoneses.
class RomajiKanaFormatter extends TextInputFormatter {
  const RomajiKanaFormatter();

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    if (newValue.composing.isValid && !newValue.composing.isCollapsed) return newValue;
    final converted = RomajiKana.convert(newValue.text);
    if (converted == newValue.text) return newValue;
    return TextEditingValue(text: converted, selection: TextSelection.collapsed(offset: converted.length));
  }
}
