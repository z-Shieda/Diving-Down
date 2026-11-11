/// As três opções de "Gerar lição com Claude" (GEN-01).
enum LessonPromptKind { pdf, theme, progress }

/// Os prompts copiados para o Claude (GEN-03, GEN-06).
///
/// Ficam em português e fora dos `.arb`: são instruções para o Claude, com o
/// formato exato do arquivo de lição (design.md), não textos da interface.
abstract final class LessonPrompts {
  /// Exemplo do arquivo de lição versão 1, lido por `LessonFile.parse`.
  static const exampleFile = '''{
  "tipo": "licao",
  "versao_formato": 1,
  "titulo": "Cumprimentos do dia a dia",
  "idioma": "ja",
  "palavras": [
    {
      "escrita": "今日",
      "kana": "きょう",
      "traducao": "hoje",
      "exemplo": "今日は暑いです。",
      "exemplo_traducao": "Hoje está quente."
    },
    {
      "escrita": "ありがとう",
      "kana": "ありがとう",
      "traducao": "obrigado"
    }
  ]
}''';

  static const _rules = '''
Regras da lição:
- Cerca de 10 palavras ou expressões comuns do japonês, de uso prático.
- "escrita": a palavra como se escreve em japonês, com kanji quando houver. Sem kanji, repita o kana.
- "kana": a leitura só em hiragana ou katakana. Não escreva romaji: o app calcula sozinho.
- "traducao": a tradução em português do Brasil, curta.
- "exemplo" e "exemplo_traducao": uma frase curta em japonês e a tradução dela em português. São opcionais; se usar um, use os dois.
- "escrita", "kana" e "traducao" são obrigatórios e não podem ficar vazios.
- "titulo": um título curto para a lição.
- "tipo", "versao_formato" e "idioma" ficam exatamente como no exemplo.

Formato exato do arquivo (JSON, UTF-8):
```json
$exampleFile
```

Entregue o resultado como um arquivo .json para eu baixar e importar no app, com esse formato e nada além dele.''';

  static const _pdf = '''Crie uma lição de japonês para o meu app de estudo a partir do PDF que vou anexar.
Escolha do material as palavras e expressões mais úteis para quem está aprendendo e use frases do próprio PDF como exemplo quando houver.
$_rules''';

  static const _theme = '''Crie uma lição de japonês para o meu app de estudo sobre um tema que vou dizer logo abaixo deste texto.
Escolha palavras e expressões comuns e práticas desse tema.
$_rules

Tema: ''';

  static const _progress = '''Crie uma lição de japonês para o meu app de estudo a partir do meu progresso.
Vou anexar o arquivo exportado do app. Nele, "cartoes" tem as palavras ("frente", "verso", "leitura") e "revisoes" tem cada resposta, com "cartao" (a posição do cartão na lista, a partir de 0) e "resposta" ("errei", "dificil", "bom" ou "facil").
Priorize as palavras com mais erros (mais respostas "errei") e complete a lição com palavras parecidas ou relacionadas a elas.
$_rules''';

  static String forKind(LessonPromptKind kind) => switch (kind) {
        LessonPromptKind.pdf => _pdf,
        LessonPromptKind.theme => _theme,
        LessonPromptKind.progress => _progress,
      };
}
