# Diving Down — instruções do projeto

- Responda em português (pt-BR). Em trabalho longo, mostre uma barra de progresso em texto.
- App Flutter (Android + Windows), offline primeiro. Decisões em `.specs/STATE.md` (AD-001 a AD-008).
- Fluxo: skill `tlc-spec-driven`. Para retomar, leia o `## Handoff` do `.specs/STATE.md` e o `tasks.md` da feature.
- Mantenha o Handoff atualizado a cada passo: a usuária pode pausar a qualquer momento (o agente não vê o saldo de créditos).
- Sugira uma conversa nova ao fim de cada feature. Mantenha a saída dos comandos curta.

## Ambiente (Windows, PowerShell 5.1)

- Flutter fora do PATH: comece os comandos com `$env:Path = "C:\Users\Shieda\Flutter\flutter_windows_3.47.9-stable\flutter\bin;" + $env:Path`.
- Build do Windows precisa do `nuget.exe` (flutter_tts, 009), instalado via winget em `C:\Users\Shieda\AppData\Local\Microsoft\WinGet\Links`; se faltar no PATH, acrescente essa pasta.
- Python: `py -3`. GitHub CLI: `C:\Program Files\GitHub CLI\gh.exe`.
- Testes: `flutter test -r github`. Build: `dart run build_runner build --delete-conflicting-outputs; flutter analyze; flutter build windows --debug; flutter build apk --debug`.
- Commit com mensagem em arquivo (`git commit -F <arquivo>`); here-string falha. Fim da mensagem: `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>`.
- Push, tag e Release no GitHub no fim de cada lote (combinado com a usuária).

## Não faça

- Não versione o arquivo pessoal `All Decks.apkg` nem dados baixados.
- Não copie a lista Routledge/Kanshudo; conteúdo só de fontes abertas (JMdict, KANJIDIC, Tatoeba) com créditos.
