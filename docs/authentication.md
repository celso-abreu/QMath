# Autenticação por e-mail — Supabase

## O que está conectado

O QMath usa um projeto Supabase novo e separado:

- **Nome:** QMath
- **Referência:** `snxuiuqbjiykllagyqjw`
- **Região:** `sa-east-1`
- **Auth:** ativo e íntegro
- **Cadastro por e-mail:** habilitado
- **Confirmação de e-mail:** obrigatória (`mailer_autoconfirm = false`)
- **Formato do OTP:** 8 números, conforme a configuração atual do projeto
- **Redirect permitido:** `qmath://auth-callback`

O fluxo fica em **Progresso → Conta → Entrar ou criar conta**. A conta é opcional: quem não entrar continua jogando normalmente.

1. O jogador informa o e-mail.
2. `signInWithOtp` envia um acesso de uso único e cria o usuário quando necessário.
3. O jogador abre o link do e-mail **ou** informa o código numérico.
4. `verifyOTP(type: OtpType.email)` valida o código e cria a sessão.
5. O SDK mantém e renova a sessão no aparelho; o Progresso mostra o e-mail conectado.
6. **Sair** encerra a sessão sem apagar partidas, recordes ou ranking local.

O campo de código aceita apenas números, tem limite de 8 dígitos, usa o preenchimento de OTP do sistema e valida automaticamente quando completo. Há reenvio com espera de 60 segundos, alteração de e-mail e mensagens para entradas inválidas, código incorreto/expirado, excesso de tentativas e falha de conexão.

## Chaves e segurança

`lib/config/supabase_config.dart` contém somente a URL e a chave **`publishable`**. Elas identificam o cliente e são projetadas para serem incluídas no APK, assim como ocorre em outros apps Supabase. Elas não concedem privilégios administrativos.

Nunca coloque no Flutter, no GitHub ou em capturas:

- chaves `service_role` ou `sb_secret`;
- senha do banco;
- tokens de sessão ou códigos recebidos por usuários.

Não há tabelas de progresso nem operações de banco no app. O Supabase recebe apenas os dados necessários à autenticação, como e-mail, ID de usuário e sessão. **Progresso, histórico e ranking continuam exclusivamente locais.** Ainda não há sincronização entre aparelhos nem ranking online.

## Etapa necessária no painel: mostrar o código no e-mail

O conector usado na configuração permite ativar e-mail, cadastro, redirects e políticas de sessão, mas **não permite alterar assunto ou templates**. Por isso, este passo precisa ser feito no Dashboard:

1. Abra o projeto **QMath** no Supabase.
2. Acesse **Authentication → Emails → Templates → Magic Link** (em algumas versões do painel, **Authentication → Sign In / Providers → Email**).
3. Use o assunto e o conteúdo abaixo e salve.

**Assunto:**

```text
QMath: {{ .Token }} é seu código de acesso
```

**Conteúdo HTML:**

```html
<div style="font-family:Arial,sans-serif;max-width:520px;margin:auto;padding:32px 24px;color:#1d1d1f">
  <p style="font-size:14px;font-weight:700;letter-spacing:1px;color:#007aff">QMATH</p>
  <h1 style="font-size:26px">Seu acesso ao QMath</h1>
  <p style="font-size:16px;line-height:1.6">Digite este código no app para entrar ou criar sua conta:</p>
  <p style="margin:28px 0;font-size:36px;font-weight:700;letter-spacing:9px;text-align:center;color:#0062cc">{{ .Token }}</p>
  <p style="font-size:14px;line-height:1.6">O código é de uso único e expira automaticamente.</p>
  <p style="margin:24px 0"><a href="{{ .ConfirmationURL }}" style="color:#0062cc">Ou toque aqui para abrir o QMath</a></p>
  <p style="font-size:13px;line-height:1.6;color:#6e6e73">Se você não solicitou este acesso, ignore este e-mail.</p>
</div>
```

O template padrão contém o link de acesso, que já funciona com o deep link Android configurado. Para entregar também o **código numérico visível**, o template acima é necessário. Não ative confirmação automática para contornar a verificação.

O comprimento do OTP está em **Authentication → Sign In / Providers → Email**. Se ele for alterado no painel, atualize `SupabaseConfig.otpLength` no app no mesmo build. O valor atual é 8; não há leitura remota dessa configuração.

## E-mail em produção

O remetente padrão do Supabase é adequado para desenvolvimento e primeiros testes, mas possui limites de entrega e não deve ser tratado como serviço definitivo de produção. Antes de publicar:

- configure SMTP próprio em **Project Settings → Authentication → SMTP Settings**;
- valide SPF, DKIM e DMARC no domínio do remetente;
- teste entrega e spam com Gmail, Outlook e um segundo provedor;
- mantenha os limites de envio/verificação do servidor ativos;
- avalie CAPTCHA caso haja abuso;
- publique política de privacidade e um meio de excluir a conta antes da distribuição pública.

Não é necessário desabilitar rate limits para os testes. O intervalo visual de reenvio do app é uma proteção de UX adicional, não uma substituição dos limites do Supabase.

## Verificação manual

Com o APK configurado e o template salvo:

1. Use um endereço de e-mail que você controla.
2. Solicite o código e confirme que a tela muda sem duplicar o envio.
3. Verifique código incompleto, incorreto e expirado.
4. Complete os 8 números e confirme o retorno ao Progresso com o e-mail conectado.
5. Feche e reabra o app para validar a sessão persistida.
6. Teste também o link do e-mail com o app fechado.
7. Saia da conta e confirme que recordes e partidas permanecem.
8. Teste reenvio, alteração de e-mail e comportamento sem internet.

Os testes automatizados usam um repositório falso e **não enviam e-mails nem criam usuários reais**. A entrega em uma caixa de entrada real e a restauração da sessão em aparelho físico exigem a verificação manual acima.
