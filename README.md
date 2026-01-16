# deeplink_test

App Flutter com autenticacao manual e autenticacao via deeplink (custom scheme)
usando JWT no query param.

## Requisitos

- Flutter SDK instalado
- Ambiente Android/iOS configurado

## Como executar

```bash
flutter pub get
flutter run
```

## Autenticacao manual

- Usuario: `teste`
- Senha: `123456`
- Qualquer outro valor mostra o Bottom Sheet "Usuario ou senha invalidos."

## Autenticacao via deeplink (JWT)

Formato obrigatorio do link:

```
testapp://auth?jwt=<JWT>
```

O payload do JWT deve conter:

- `credencial` (string)
- `username` (string)
- `password` (string)

Credencial valida:

```
d7cb8bf6-3e75-4dd0-86d9-329c6531be2e
```

Nao ha validacao de assinatura. O app apenas separa o token, decodifica o
payload Base64URL e valida os campos.

## Gerar JWT de teste

Exemplo rapido para gerar um JWT valido localmente:

```bash
python - <<'PY'
import base64, json

def b64url(data):
    return base64.urlsafe_b64encode(data).rstrip(b"=").decode()

header = {"alg": "none", "typ": "JWT"}
payload = {
    "credencial": "d7cb8bf6-3e75-4dd0-86d9-329c6531be2e",
    "username": "teste",
    "password": "123456",
}

token = f"{b64url(json.dumps(header).encode())}.{b64url(json.dumps(payload).encode())}.sig"
print(token)
PY
```

JWT valido pronto para uso:

```
eyJhbGciOiJub25lIiwidHlwIjoiSldUIn0.eyJjcmVkZW5jaWFsIjoiZDdjYjhiZjYtM2U3NS00ZGQwLTg2ZDktMzI5YzY1MzFiZTJlIiwidXNlcm5hbWUiOiJ0ZXN0ZSIsInBhc3N3b3JkIjoiMTIzNDU2In0.sig
```

## Testar deeplink

Android (adb):

```bash
adb shell am start -a android.intent.action.VIEW -d "testapp://auth?jwt=SEU_JWT"
```

iOS Simulator:

```bash
xcrun simctl openurl booted "testapp://auth?jwt=SEU_JWT"
```

## Testar em dispositivos fisicos e a partir de outros apps

Android (dispositivo fisico):

- Conecte via USB e confirme no `adb devices`.
- Execute:

```bash
adb -s <DEVICE_ID> shell am start -a android.intent.action.VIEW -d "testapp://auth?jwt=SEU_JWT"
```

Android (outros apps):

- Cole o link em um app que abre URLs (Chrome, Gmail, WhatsApp, Notes).
- Ao tocar no link, o sistema deve abrir o app e processar o deeplink.

iOS (dispositivo fisico):

- Use o Safari e digite/cole o link completo na barra de enderecos.
- Ou envie o link para Notas/Mensagens e toque no link.

iOS (outros apps):

- Qualquer app que abra URLs (Safari, Mail, Notes) deve disparar o deeplink.

## Comportamento esperado

- JWT valido + credencial correta + username/senha corretos: vai direto para Home.
- Qualquer erro: Bottom Sheet "Credenciais do link invalidas." e retorna para a Auth.
