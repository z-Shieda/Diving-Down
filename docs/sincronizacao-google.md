# Sincronização com o Google Drive: cadastro no Google Cloud

O Diving Down sincroniza os estudos entre Android, Windows e Linux por um arquivo
(`diving_down_sync.json`) na pasta oculta do app no Google Drive do usuário (`appDataFolder`).
O login do Google só funciona com um app cadastrado no Google Cloud. O cadastro é gratuito,
sem cartão, e é feito uma vez.

Os IDs e o segredo do cadastro **não vão para o git**: o repositório é aberto. Eles ficam no
arquivo `google_ids.json`, que o `.gitignore` já ignora, e entram no app na hora do build.
Quem clonar o repositório faz o próprio cadastro com estes passos.

## 1. Criar o projeto

1. Abra https://console.cloud.google.com e entre com a sua conta Google.
2. No seletor de projetos, no alto, escolha **Novo projeto**. Nome: `Diving Down`. Crie.
3. Confira que o projeto novo está selecionado no alto da página.

## 2. Ativar a Google Drive API

1. Menu **APIs e serviços → Biblioteca**.
2. Procure **Google Drive API**, abra e toque em **Ativar**.

## 3. Tela de consentimento (Google Auth Platform)

1. Menu **Google Auth Platform → Branding** (ou **Tela de permissão OAuth**).
2. Nome do app: `Diving Down`. E-mail de suporte: o seu. Salve.
3. **Público**: escolha **Externo**.
4. **Acesso a dados → Adicionar ou remover escopos**: marque só estes três e salve:
 - `https://www.googleapis.com/auth/drive.appdata` (a pasta do app no Drive; não lê o resto do Drive)
 - `openid`
 - `email`

Os três são não sensíveis: o app pode ir "Em produção" sem a verificação do Google.

## 4. Criar os três clientes

Menu **Google Auth Platform → Clientes → Criar cliente**, três vezes.

### Cliente "App para computador" (Windows e Linux)

1. Tipo de aplicativo: **App para computador**. Nome: `Diving Down PC`.
2. Crie e copie o **ID do cliente** e a **Chave secreta do cliente**.

O Google trata app de computador como cliente público: o segredo vai dentro do app e o login
usa PKCE e retorno em `127.0.0.1`. Não é um segredo de verdade, mas mesmo assim não vai para o git.

### Cliente "Aplicativo da Web" (exigido pelo login do Android)

1. Tipo de aplicativo: **Aplicativo da Web**. Nome: `Diving Down Web`.
2. Não precisa de origens nem de URIs de redirecionamento. Crie e copie o **ID do cliente**.

O `google_sign_in` do Android usa esse ID como `serverClientId`.

### Cliente "Android"

1. Tipo de aplicativo: **Android**. Nome: `Diving Down Android`.
2. Nome do pacote: `dev.shieda.diving_down` (é o `applicationId` em `android/app/build.gradle.kts`).
3. Impressão digital SHA-1: a da chave que assina o APK. O APK do projeto é assinado com a chave de
 debug da máquina onde ele é gerado; aqui, o PC com Windows. Nesse PC, no PowerShell:

 ```powershell
 keytool -list -v -keystore "$env:USERPROFILE\.android\debug.keystore" -alias androiddebugkey -storepass android -keypass android
 ```

 (No Linux ou no macOS: `keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey -storepass android -keypass android`.)
 Copie a linha `SHA1:` e cole no cadastro. O `keytool` vem com o JDK do Android Studio.
4. Crie. Este cliente não tem ID para copiar no app: o Google reconhece o app pelo pacote e pelo SHA-1.

SHA-1 errado faz o login do Android responder "cancelado" sem dizer o motivo. Se gerar o APK em outra
máquina, registre outro cliente Android com o SHA-1 dela.

## 5. Publicar o app ("Em produção")

1. Menu **Google Auth Platform → Público**.
2. Toque em **Publicar app** e confirme. O status passa a **Em produção**.

Em modo Teste, o login expira a cada 7 dias. Com os três escopos acima, publicar não pede verificação.

## Criar o `google_ids.json`

Na raiz do repositório, copie o exemplo e preencha com o que copiou no passo 4:

```sh
cp google_ids.example.json google_ids.json
```

```json
{
 "GOOGLE_DESKTOP_CLIENT_ID": "<ID do cliente App para computador>",
 "GOOGLE_DESKTOP_CLIENT_SECRET": "<Chave secreta do cliente App para computador>",
 "GOOGLE_WEB_CLIENT_ID": "<ID do cliente Aplicativo da Web>"
}
```

Confira que ele está fora do git (o comando sai sem mensagem e com código 0):

```sh
git check-ignore -q google_ids.json
```

## Rodar e compilar com os IDs

Passe o arquivo em todo `flutter run` e `flutter build`:

```sh
flutter run --dart-define-from-file=google_ids.json
flutter build apk --dart-define-from-file=google_ids.json
flutter build windows --dart-define-from-file=google_ids.json
flutter build linux --dart-define-from-file=google_ids.json
```

Sem o `--dart-define-from-file`, o app funciona normalmente e a seção **Configurações →
Sincronização** mostra "O Google Drive não está disponível nesta versão do app."

No Linux, o token fica no chaveiro do sistema (`libsecret`): o build precisa do
`libsecret-1-dev` (`sudo apt install libsecret-1-dev`). No Windows, o build precisa das ATL do C++
(Visual Studio Installer).

## Conferir

1. Abra o app, vá em **Configurações → Sincronização** e toque em **Conectar ao Google Drive**.
2. Entre com a conta Google e aceite. A seção mostra "Conectado ao Google Drive como <e-mail>".
3. Toque em **Sincronizar agora**: aparece "Sincronizado.".
4. Em https://drive.google.com → Configurações → Gerenciar apps, o Diving Down aparece com dados ocultos.
5. Ao desconectar no PC, o app revoga o acesso: ele some de https://myaccount.google.com/permissions.
