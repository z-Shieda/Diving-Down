# Estado do projeto

Registro das decisões de arquitetura (ADR) do Diving Down. Cada decisão traz o motivo, o trade-off aceito, o escopo e a data; uma decisão substituída fica marcada como tal em vez de ser apagada.

## Decisions

### AD-001
- **Decision**: O app é feito em Flutter (Dart), com um código-base e uma UI para Android e Windows.
- **Reason**: Cobre os dois sistemas com menos peças; sem linguagem prévia, Dart não é desvantagem.
- **Trade-off**: Dart só serve para Flutter. Kotlin/Compose (desktop em JVM), Tauri 2 (Rust + web, mobile menos maduro), .NET MAUI e React Native rejeitados.
- **Scope**: Todas as features.
- **Date**: 2026-11-09
- **Status**: active

### AD-002
- **Decision**: Offline primeiro: todos os dados ficam no dispositivo e estudar nunca depende de internet.
- **Reason**: Uso pessoal em celular e PC, sem servidor próprio.
- **Trade-off**: Sincronização vira feature à parte (004), com conflitos a resolver lá.
- **Scope**: Todas as features.
- **Date**: 2026-11-09
- **Status**: active

### AD-003
- **Decision**: Os dados saem do app em arquivo aberto e versionado (exportar/importar) desde a feature 001.
- **Reason**: Os dados são do usuário; o mesmo arquivo serve de ponte celular↔PC até a 004 e de base para a sincronização.
- **Trade-off**: Toda mudança no modelo de dados precisa manter a importação de versões anteriores ou recusá-las explicitamente.
- **Scope**: 001, 004, 006.
- **Date**: 2026-11-09
- **Status**: active

### AD-004
- **Decision**: Sincronização via Google Drive ou OneDrive do usuário, sem servidor próprio.
- **Reason**: Custo zero de infraestrutura e nada para manter no ar.
- **Trade-off**: Exige login OAuth com Google/Microsoft e uma regra de conflito.
- **Scope**: 004.
- **Date**: 2026-11-09
- **Status**: superseded by AD-017 (2026-11-28)

### AD-005
- **Decision**: Todo texto de interface fica em arquivos de tradução (português e inglês) desde a feature 001.
- **Reason**: Separar textos depois obriga a revisar todas as telas.
- **Trade-off**: Toda tela nova precisa das duas traduções.
- **Scope**: Todas as features com tela.
- **Date**: 2026-11-09
- **Status**: active

### AD-006
- **Decision**: Recursos específicos de caneta (pressão, mesa digitalizadora) só no Windows; no Android a escrita é com o dedo.
- **Reason**: É onde a mesa digitalizadora é usada.
- **Trade-off**: A experiência de escrita difere entre as plataformas.
- **Scope**: 007.
- **Date**: 2026-11-09
- **Status**: active

### AD-007
- **Decision**: Os dados ficam em SQLite via drift (`drift` + `drift_flutter`), com o mesmo código no Android e no Windows.
- **Reason**: Um código só para os dois sistemas, erros de consulta na compilação e transação para a importação "tudo ou nada".
- **Trade-off**: Passo extra de geração de código (`dart run build_runner build`). sqflite + sqflite_common_ffi e arquivo JSON único rejeitados.
- **Scope**: Todas as features.
- **Date**: 2026-11-09
- **Status**: active

### AD-008
- **Decision**: A agenda de revisão usa SM-2 adaptado, escrito no projeto, e é calculada a partir do histórico de revisões.
- **Reason**: As regras aprovadas saem diretas e testáveis com valores exatos, sem dependência.
- **Trade-off**: Menos preciso que FSRS. Como a agenda sai do histórico, dá para trocar depois sem migrar dados.
- **Scope**: 002 e features que usem a agenda.
- **Date**: 2026-11-10
- **Status**: active

### AD-009
- **Decision**: A voz sintetizada usa a voz do sistema via `flutter_tts` (Android TextToSpeech, Windows WinRT), atrás da interface `Speaker`.
- **Reason**: Offline, sem aumentar o app, mesmo código nos dois sistemas.
- **Trade-off**: A voz japonesa precisa estar instalada no aparelho (o app avisa). Voz embutida (sherpa-onnx, ~100 MB) rejeitada.
- **Scope**: 009, 011 e features que falem japonês.
- **Date**: 2026-11-16
- **Status**: active

### AD-010
- **Decision**: A rodada de fala (010) prefere o reconhecimento offline e, sem ele, usa o reconhecimento online do sistema, avisando que precisa de internet. O resto do app segue o AD-002.
- **Reason**: Nem todo aparelho tem o modelo offline de japonês.
- **Trade-off**: A atividade de fala pode não funcionar sem internet.
- **Scope**: 010.
- **Date**: 2026-11-16
- **Status**: active

### AD-011
- **Decision**: No Windows, o reconhecimento de fala usa um canal próprio no runner (C++, SAPI com o reconhecedor japonês do sistema), não o `speech_to_text_windows`.
- **Reason**: O `speech_to_text_windows` 1.0.1 só aceita inglês.
- **Trade-off**: Código nativo nosso para manter; testado pelo walk, não por teste automático.
- **Scope**: 010 e features que ouçam japonês no Windows.
- **Date**: 2026-11-16
- **Status**: active

### AD-012
- **Decision**: No Windows a navegação principal fica numa barra lateral à esquerda; no Android, na barra inferior.
- **Reason**: Numa janela larga a barra inferior fica esticada e longe do conteúdo.
- **Trade-off**: Duas formas de navegação a manter e testar, uma por sistema.
- **Scope**: 014 e telas futuras com navegação principal.
- **Date**: 2026-11-18
- **Status**: active

### AD-013
- **Decision**: Na escrita (007), o reconhecimento usa primeiro o reconhecimento de escrita online do Google (sem chave) e, sem internet ou com erro, um reconhecedor próprio offline com o KanjiVG; a tradução da frase vem do Google Tradutor online e aparece dentro do app. O resto do app segue o AD-002.
- **Reason**: Menos erro de reconhecimento e tradução sem sair do app.
- **Trade-off**: Serviços gratuitos sem contrato podem mudar sem aviso (reservas: offline no reconhecimento, abrir o Google Tradutor na tradução); traços e frases vão ao Google. O Google Tradutor passa internamente pelo inglês (visto em 2026-11-22).
- **Scope**: 007.
- **Date**: 2026-11-22
- **Status**: active

### AD-014
- **Decision**: Na lista de decks, as rodadas de um deck em japonês (fala, ouvir, digitar) ficam num único botão "Atividades" com menu, no lugar de um botão por rodada.
- **Reason**: Com o 4º botão o nome do deck ficava com ~140 px no celular e o toque no meio da linha abria a fala.
- **Trade-off**: Um toque a mais para abrir uma rodada pelo deck. Substitui a forma do FALA (010) e do OUVIR-18 (011), que pediam botões separados.
- **Scope**: 013 e rodadas futuras abertas pelo deck.
- **Date**: 2026-11-24
- **Status**: active

### AD-015
- **Decision**: O app não vai para a Play Store; é distribuído pelas Releases do GitHub e o repositório vai virar open source quando o usuário quiser.
- **Reason**: Projeto pessoal e de portfólio, sem objetivo comercial; o GitHub já entrega os instaladores de cada versão.
- **Trade-off**: Nada de segredo pode entrar no git; planos ligados à Play Store saem do roteiro.
- **Scope**: Todas as features a partir da 004.
- **Date**: 2026-11-27

### AD-016
- **Decision**: Itens sincronizáveis têm `uuid` estável e `updatedAt` em ms; apagar grava marca (`Tombstones`); dados de estudo não ficam no `SharedPreferences`.
- **Reason**: Design da 004 aprovado; sem isso a sincronização não acha o mesmo item entre aparelhos nem sabe o que foi apagado.
- **Trade-off**: Toda tabela nova de dados do usuário precisa dessas colunas, da marca ao apagar e de entrar no `SyncFile`.
- **Scope**: 004 e todas as features seguintes que criam dados de estudo.
- **Date**: 2026-11-27

### AD-017
- **Decision**: A sincronização entre aparelhos é manual: o app gera um arquivo com todo o estudo e lê um arquivo escolhido pelo usuário, juntando os dados pelas regras da 004. O app não acessa nenhuma nuvem; o usuário leva o arquivo pela pasta do Google Drive ou do OneDrive já sincronizada no aparelho, ou como preferir.
- **Reason**: A sincronização pelo Google Drive exigia cadastro no Google Cloud, IDs e segredo fora do git, login OAuth em três sistemas e um cofre de token. Num projeto open source, esse custo de manutenção recai sobre o mantenedor e sobre quem compila o app. A junção, o formato e o banco já estavam prontos e independem do transporte.
- **Trade-off**: Sem sincronização automática: o usuário gera e lê o arquivo. Saem as dependências `google_sign_in`, `oauth2`, `flutter_secure_storage` e `http`.
- **Scope**: 004; substitui AD-004.
- **Date**: 2026-11-28
- **Status**: active
