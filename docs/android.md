# Build e distribuição Android

## Gerar um APK localmente

Requisitos: Flutter 3.47+, JDK 17 e Android SDK configurados. Verifique com `flutter doctor`.

```bash
./tool/build_apk.sh
```

O comando executa `flutter pub get`, análise estática, testes e build release. Ao final, os arquivos ficam em:

```text
build/distribution/qmath-<versão>-universal.apk
build/distribution/qmath-<versão>-universal.apk.sha256
```

Para repetir somente a compilação quando a CI já tiver validado o código:

```bash
./tool/build_apk.sh --skip-validation
```

Instale em um aparelho com depuração USB ativada:

```bash
adb install -r build/distribution/qmath-<versão>-universal.apk
```

O APK universal é o formato mais simples para testar e compartilhar. A loja pode gerar pacotes otimizados por arquitetura a partir de um AAB em uma etapa futura.

## Assinatura

### APK de teste sem secrets

Se `android/key.properties` não existir, o Gradle usa a assinatura debug e mostra um aviso. O APK continua instalável, mas:

- não deve ser publicado na Play Store;
- aparelhos podem exigir autorização para instalar apps de outras fontes;
- builds debug feitos com chaves diferentes podem exigir desinstalar a versão anterior antes de atualizar.

### Configurar assinatura de produção local

Crie uma chave privada e guarde uma cópia de segurança fora do computador. A mesma chave será necessária para todas as atualizações do app.

```bash
keytool -genkeypair \
  -v \
  -keystore android/app/upload-keystore.jks \
  -alias upload \
  -keyalg RSA \
  -keysize 2048 \
  -validity 10000
```

Crie `android/key.properties`, substituindo os valores pelos seus:

```properties
storePassword=SENHA_DO_KEYSTORE
keyPassword=SENHA_DA_CHAVE
keyAlias=upload
storeFile=upload-keystore.jks
```

Esses arquivos estão ignorados pelo Git. Nunca envie a chave ou as senhas para o repositório, para conversas ou para o APK.

## Configurar assinatura na CI

No repositório, abra **Settings → Secrets and variables → Actions** e crie:

| Secret | Conteúdo |
| --- | --- |
| `ANDROID_KEYSTORE_BASE64` | Conteúdo do `.jks` codificado em Base64 |
| `ANDROID_KEYSTORE_PASSWORD` | Senha do keystore |
| `ANDROID_KEY_ALIAS` | Alias da chave, por exemplo `upload` |
| `ANDROID_KEY_PASSWORD` | Senha da chave |

Com o GitHub CLI, os comandos abaixo leem os valores sem gravá-los no código:

```bash
base64 -w0 android/app/upload-keystore.jks | gh secret set ANDROID_KEYSTORE_BASE64
gh secret set ANDROID_KEYSTORE_PASSWORD
gh secret set ANDROID_KEY_ALIAS
gh secret set ANDROID_KEY_PASSWORD
```

Se os quatro secrets estiverem presentes, o workflow assina com a chave de produção. Caso contrário, gera o APK de teste com assinatura debug.

## Downloads automáticos

### Pull Requests e execução manual

O workflow **Android APK** compila o app em PRs que alteram o Android ou o Dart. O APK e o checksum ficam no artefato `qmath-apk-<commit>`, disponível por 14 dias na página da execução.

Também é possível abrir **Actions → Android APK → Run workflow** para compilar qualquer branch sem criar uma release.

### Publicar uma nova versão

1. Atualize `version` no `pubspec.yaml`, por exemplo `1.2.0+3`.
2. Revise e envie o código para a branch principal.
3. Crie uma tag com a versão semântica, sem o build number:

```bash
git tag v1.2.0
git push origin v1.2.0
```

A tag precisa corresponder à versão do `pubspec.yaml`. O workflow valida essa regra, compila o APK e publica os arquivos em **GitHub Releases**.

## Solução de problemas

- Execute `flutter doctor -v` para verificar SDK, licenças e emulador.
- Aceite as licenças Android com `flutter doctor --android-licenses` quando solicitado.
- Confirme o checksum com `sha256sum -c <arquivo.apk.sha256>` dentro de `build/distribution`.
- Para publicar na Play Store, configure a assinatura de produção e use `flutter build appbundle --release`.
