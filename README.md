# Diving Down

App de estudo de **japonês** com repetição espaçada, para **Android, Windows e Linux**. Funciona **offline**:
os dados ficam no aparelho e estudar nunca depende de internet.

Feito em **Flutter (Dart)** com **SQLite (drift)**, um código só para os três sistemas.

| Windows (claro) | Android (escuro) |
|---|---|
| ![Início no Windows](.specs/features/014-pagina-inicial/captures/lobby-desktop-claro.running.png) | ![Início no Android](.specs/features/014-pagina-inicial/captures/lobby-celular-escuro.running.png) |

## O problema

Apps de flashcard como o Anki são ótimos para revisar, mas não treinam **escrever, ouvir, falar e digitar**.
Os apps que treinam essas coisas costumam ser online, com assinatura e sem levar os seus dados junto.
O Diving Down junta as duas coisas: os decks e a agenda de revisão, mais atividades de escrita, voz e digitação,
tudo no aparelho e com os dados num arquivo aberto.

## O que faz

| Área | Destaques |
|---|---|
| **Decks e revisão** | decks e cartões; agenda **SM-2 adaptada**, escrita no projeto e calculada a partir do histórico de revisões |
| **Importar do Anki** | lê arquivos `.apkg` (zip + SQLite do Anki) e traz os decks e os cartões |
| **Lições e catálogo** | lições guiadas e catálogo de kanji gerados de fontes abertas (JMdict, KANJIDIC2, Tatoeba) |
| **Escrever** | escreve o kanji com o dedo, o mouse ou a caneta (Ctrl+Z desfaz o traço); reconhecimento online com **reconhecedor próprio offline** de reserva (KanjiVG, ~2.900 kanji + kana); ordem dos traços animada; histórico de tudo o que foi escrito |
| **Ouvir e falar** | pronúncia com a voz do sistema; rodada de ouvir; rodada de fala com reconhecimento de voz em japonês |
| **Digitar** | romaji vira hiragana enquanto você digita (Hepburn e Kunrei, `nn`, consoante dobrada); aceita qualquer leitura válida |
| **Kana** | aba própria de hiragana e katakana |
| **Estatísticas e lembrete** | progresso do dia e notificação de revisão |
| **Exportar / importar** | arquivo aberto e versionado, para ter seus dados fora do app |
| **Interface** | português e inglês; tema claro e escuro; barra lateral no PC e barra inferior no celular |

**Em andamento:** sincronização do progresso pelo Google Drive ou OneDrive do próprio usuário, sem servidor
(spec e design aprovados em [`.specs/features/004-sincronizacao`](.specs/features/004-sincronizacao)).

## Decisões de arquitetura

As decisões ficam registradas com motivo e trade-off em [`.specs/STATE.md`](.specs/STATE.md). Algumas:

| Decisão | Por quê | O que custou |
|---|---|---|
| **Flutter** para Android, Windows e Linux (AD-001) | um código e uma UI para todos | Kotlin/Compose, Tauri, MAUI e React Native avaliados e rejeitados |
| **Offline primeiro** (AD-002) | sem servidor próprio, sem custo de infraestrutura | a sincronização vira uma feature à parte, com regra de conflito |
| **SQLite via drift** (AD-007) | erros de consulta na compilação e transação "tudo ou nada" na importação | passo extra de geração de código |
| **SM-2 próprio, calculado do histórico** (AD-008) | regras exatas e testáveis, sem dependência | menos preciso que o FSRS, mas dá para trocar depois sem migrar dados |
| **Voz do sistema** atrás da interface `Speaker` (AD-009) | offline e sem aumentar o app | a voz japonesa precisa estar instalada (o app avisa) |
| **Reconhecimento de fala nativo no Windows** (AD-011) | o plugin do Windows só aceitava inglês | código C++ próprio no runner (SAPI) para manter |
| **Escrita online com reserva offline** (AD-013) | menos erro de reconhecimento, sem perder o uso offline | serviço gratuito pode mudar sem aviso; a reserva cobre isso |
| **Sem segredos no git** (AD-015) | o projeto vai ser open source | IDs de serviços ficam num arquivo ignorado, lido no build |

Cada recurso que depende do sistema fica atrás de uma interface (`Speaker`, `Hearer`), com uma
implementação por plataforma em `lib/data/` (`tts_speaker`, `jtalk_speaker` no Linux, `stt_hearer`, `win_hearer`,
`linux_hearer`). As regras ficam em `lib/domain/`, em Dart puro e testáveis sem tela.

## Como foi desenvolvido

Cada funcionalidade passou por **especificação → design → tarefas → execução → verificação**
([`.specs/features`](.specs/features), de 001 a 015):

- **spec** com critérios de aceite numerados (ex.: `LOBBY-01` a `LOBBY-54`);
- **design** com as alternativas e a escolhida;
- **tarefas** pequenas, cada uma com o próprio commit;
- **verificação** por um revisor separado do autor: cada critério precisa de um teste que o prove, e a funcionalidade
 só fecha depois de testada no aparelho de verdade.

Resultado: **mais de 900 testes automatizados** (regras e telas), mais de 500 commits pequenos e Releases versionadas
no GitHub.

## Estrutura

```
lib/domain/ regras puras: agenda, revisão, importação do Anki, kana, escrita, fala, digitação, estatísticas
lib/data/ banco (drift), voz, reconhecimento de fala e de escrita, notificações
lib/ui/ telas
lib/l10n/ textos em português e inglês
assets/ lições, catálogo e dados de escrita gerados
tool/ scripts Python que geram os dados a partir das fontes abertas; empacotamento Linux
test/ testes de domínio e de tela
.specs/ especificações, designs, tarefas e decisões
windows/runner código nativo C++ (reconhecimento de fala via SAPI)
```

## Compilar e testar

Requer o **Flutter** (SDK Dart ^3.13).

```sh
flutter pub get
dart run build_runner build --delete-conflicting-outputs
flutter analyze
flutter test
flutter build apk # Android
flutter build windows # Windows
bash tool/linux/package.sh # Linux -> build/diving_down-linux-x64.tar.gz
```

A sincronização com o Google Drive precisa de um cadastro no Google Cloud e do arquivo
`google_ids.json` (fora do git), passado com `--dart-define-from-file=google_ids.json`: veja
[`docs/sincronizacao-google.md`](docs/sincronizacao-google.md).

Para regenerar as lições e os dados de escrita, veja [`tool/lesson_pack/README.md`](tool/lesson_pack/README.md)
e [`tool/writing_data/README.md`](tool/writing_data/README.md).

## Licença

O código está sob a [licença MIT](LICENSE). Os dados de japonês seguem as licenças das fontes abaixo.

## Créditos dos dados

O conteúdo vem só de fontes abertas, com atribuição também na tela de Créditos do app:

- **JMdict** e **KANJIDIC2**, do [EDRDG](https://www.edrdg.org/edrdg/licence.html): CC BY-SA 4.0
- **Tatoeba**, [tatoeba.org](https://tatoeba.org): CC BY 2.0 FR
- **KanjiVG**, de Ulrich Apel, [kanjivg.tagaini.net](https://kanjivg.tagaini.net): CC BY-SA 3.0

Os dados gerados a partir dessas fontes ficam sob as mesmas licenças.

---

Feito por [z-Shieda](https://github.com/z-Shieda).
