# Diving Down

> **English:** offline, open-source (MIT) Japanese-study app for Android, Windows and Linux: spaced repetition, Anki import,
> kanji handwriting recognition, listening, speaking and typing drills. Local-first, no account. Built solo with
> Claude Code as the coding agent; I own the architecture, specs, testing, releases and maintenance.

App de estudo de **japonês** com repetição espaçada, para **Android, Windows e Linux**. Funciona **offline**:
os dados ficam no aparelho e estudar nunca depende de internet.

Feito em **Flutter (Dart)** com **SQLite (drift)**, um código só para os três sistemas.

| Windows (claro) | Android (escuro) |
|---|---|
| ![Início no Windows](.specs/features/014-pagina-inicial/captures/lobby-desktop-claro.running.png) | ![Início no Android](.specs/features/014-pagina-inicial/captures/lobby-celular-escuro.running.png) |

## Download

Gratuito, sem cadastro e sem anúncios. Escolha o seu sistema:

| Sistema | Arquivo | Tamanho |
|---|---|---|
| **Android** (celulares atuais) | [⬇️ DivingDown-v0.20.0-arm64.apk](https://github.com/z-Shieda/Diving-Down/releases/download/v0.20.0/DivingDown-v0.20.0-arm64.apk) | 24 MB |
| **Android** (qualquer celular) | [⬇️ DivingDown-v0.20.0.apk](https://github.com/z-Shieda/Diving-Down/releases/download/v0.20.0/DivingDown-v0.20.0.apk) | 67 MB |
| **Windows** 10 e 11 (64 bits) | [⬇️ DivingDown-v0.20.0-windows.zip](https://github.com/z-Shieda/Diving-Down/releases/download/v0.20.0/DivingDown-v0.20.0-windows.zip) | 15 MB |
| **Linux** x64 | [⬇️ DivingDown-v0.21.0-linux-x64.tar.gz](https://github.com/z-Shieda/Diving-Down/releases/download/v0.21.0/DivingDown-v0.21.0-linux-x64.tar.gz) | 13 MB |

Na dúvida no Android, baixe o `arm64`; se ele não instalar, use o outro.
Depois de baixar, veja [Como instalar](#como-instalar). Todas as versões ficam em [Releases](https://github.com/z-Shieda/Diving-Down/releases).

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
| **Sincronização** | gera um arquivo com todo o estudo e lê o de outro aparelho, juntando os dois sem perder nem duplicar nada; o arquivo viaja pela pasta do Google Drive ou do OneDrive, ou como preferir |
| **Exportar / importar** | arquivo aberto e versionado de cada deck, para ter seus dados fora do app |
| **Interface** | português e inglês; tema claro e escuro; barra lateral no PC e barra inferior no celular |

## Como instalar

Baixe o arquivo do seu sistema na seção [Download](#download).

### Android

1. Baixe o `DivingDown-vX.Y.Z-arm64.apk` (a maioria dos celulares atuais). Se não instalar, use o `DivingDown-vX.Y.Z.apk`, que serve para qualquer celular.
2. Abra o arquivo. O Android pede para permitir a instalação de apps desta fonte: permita só para o navegador ou o gerenciador de arquivos que você usou.
3. Para ouvir a pronúncia, instale a voz japonesa em Configurações → Sistema → Idiomas → Saída de texto para fala (o caminho muda um pouco por fabricante).

### Windows

1. Baixe o `DivingDown-vX.Y.Z-windows.zip` e extraia a pasta inteira.
2. Abra o `diving_down.exe`. O app não tem assinatura digital paga, então o Windows pode mostrar "O Windows protegeu o computador": clique em **Mais informações → Executar assim mesmo**.
3. Para ouvir e falar, adicione o japonês em Configurações → Hora e idioma → Idioma e região, com a voz e o reconhecimento de fala.

### Linux (x64)

```sh
tar -xzf DivingDown-vX.Y.Z-linux-x64.tar.gz
bash diving_down-linux-x64/instalar.sh   # cria o atalho no menu, sem sudo
sudo apt install open-jtalk open-jtalk-mecab-naist-jdic hts-voice-nitech-jp-atr503-m001   # voz japonesa
```

No Linux, o reconhecimento de fala ainda não existe; as outras atividades funcionam.

### Atualizar

Instale a versão nova por cima da antiga. Os dados ficam no aparelho e continuam lá.
Antes de trocar de aparelho, gere o arquivo de sincronização e leve-o junto.

## Decisões de arquitetura

As decisões ficam registradas com motivo e trade-off em [`.specs/STATE.md`](.specs/STATE.md). Algumas:

| Decisão | Por quê | O que custou |
|---|---|---|
| **Flutter** para Android, Windows e Linux (AD-001) | um código e uma UI para todos | Kotlin/Compose, Tauri, MAUI e React Native avaliados e rejeitados |
| **Offline primeiro** (AD-002) | sem servidor próprio, sem custo de infraestrutura | a sincronização vira uma feature à parte, com regra de conflito |
| **Sincronização manual por arquivo** (AD-017) | sem login, sem cadastro em serviço externo e sem segredo no build; a junção resolve conflitos pela versão mais recente | o usuário gera e lê o arquivo; a versão pelo Google Drive foi feita e retirada |
| **SQLite via drift** (AD-007) | erros de consulta na compilação e transação "tudo ou nada" na importação | passo extra de geração de código |
| **SM-2 próprio, calculado do histórico** (AD-008) | regras exatas e testáveis, sem dependência | menos preciso que o FSRS, mas dá para trocar depois sem migrar dados |
| **Voz do sistema** atrás da interface `Speaker` (AD-009) | offline e sem aumentar o app | a voz japonesa precisa estar instalada (o app avisa) |
| **Reconhecimento de fala nativo no Windows** (AD-011) | o plugin do Windows só aceitava inglês | código C++ próprio no runner (SAPI) para manter |
| **Escrita online com reserva offline** (AD-013) | menos erro de reconhecimento, sem perder o uso offline | serviço gratuito pode mudar sem aviso; a reserva cobre isso |

Cada recurso que depende do sistema fica atrás de uma interface (`Speaker`, `Hearer`), com uma
implementação por plataforma em `lib/data/` (`tts_speaker`, `jtalk_speaker` no Linux, `stt_hearer`, `win_hearer`,
`linux_hearer`). As regras ficam em `lib/domain/`, em Dart puro e testáveis sem tela.

## Como foi desenvolvido

O código foi escrito com o **Claude Code** (IA) como agente de programação. As decisões de arquitetura, as
especificações, a revisão dos testes, os builds e as releases são meus.

Cada funcionalidade passou por **especificação → design → tarefas → execução → verificação**
([`.specs/features`](.specs/features), de 001 a 015):

- **spec** com critérios de aceite numerados (ex.: `LOBBY-01` a `LOBBY-54`);
- **design** com as alternativas e a escolhida;
- **tarefas** pequenas, cada uma com o próprio commit;
- **verificação** por um revisor separado do autor: cada critério precisa de um teste que o prove, e a funcionalidade
 só fecha depois de testada no aparelho de verdade.

Resultado: **mais de 900 testes automatizados** (regras e telas), quase 500 commits pequenos e Releases versionadas
no GitHub.

## Estrutura

```
lib/domain/ regras puras: agenda, revisão, sincronização, importação do Anki, kana, escrita, fala, digitação, estatísticas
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

Para regenerar as lições e os dados de escrita, veja [`tool/lesson_pack/README.md`](tool/lesson_pack/README.md)
e [`tool/writing_data/README.md`](tool/writing_data/README.md).

## Privacidade

O Diving Down não tem conta, servidor, anúncios nem estatísticas de uso. O seu estudo fica só no aparelho,
e só sai dele quando você gera um arquivo de exportação ou de sincronização.

Dois recursos usam a internet quando ela está disponível:

- **Reconhecimento de escrita:** os traços do kanji que você desenha (coordenadas e tempo de cada ponto, nada mais)
  vão para um serviço gratuito de reconhecimento de escrita do Google (`inputtools.google.com`). Sem internet, ou se
  o serviço falhar, o app usa o reconhecedor próprio, que roda no aparelho.
- **Reconhecimento de fala no Android:** o app pede primeiro o reconhecimento no próprio aparelho; quando o
  celular não tem o japonês offline, o Android usa o serviço de voz do Google, que recebe o áudio. No Windows o
  reconhecimento é local (SAPI).

Esses serviços seguem as políticas do Google. O app não envia o seu nome, e-mail nem dados de estudo a ninguém.

## Apoie o projeto

O Diving Down é gratuito e sempre vai ser. Se ele te ajuda a estudar e você quiser contribuir com o
desenvolvimento, qualquer valor é bem-vindo:

[![Apoie no Ko-fi](https://img.shields.io/badge/Ko--fi-apoie%20o%20projeto-FF5E5B?logo=ko-fi&logoColor=white)](https://ko-fi.com/zshieda)

Sugestões, relatos de bug e contribuições pelas [issues](https://github.com/z-Shieda/Diving-Down/issues) também ajudam muito.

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
