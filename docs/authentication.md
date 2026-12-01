# Autenticação por link de e-mail — Supabase

## Fluxo escolhido

O QMath usa **Magic Link**: a pessoa informa o e-mail, toca no link recebido e retorna ao app com a sessão conectada. Não há senha nem campo de código. Isso permite usar o template padrão do Supabase, sem configurar SMTP ou editar HTML para o primeiro teste.

O projeto é novo e separado:

- **Nome:** QMath
- **Referência:** `snxuiuqbjiykllagyqjw`
- **Região:** `sa-east-1`
- **Auth:** ativo e íntegro
- **Cadastro por e-mail:** habilitado
- **Confirmação de e-mail:** obrigatória (`mailer_autoconfirm = false`)
- **Redirect permitido:** `qmath://auth-callback`

A entrada fica em **Progresso → Conta → Entrar ou criar conta**. A conta é opcional: quem não entrar continua jogando normalmente.

1. O jogador informa um e-mail válido.
2. `signInWithOtp` envia um link de uso único e cria o usuário quando necessário.
3. A tela mostra **Aguardando confirmação**, sem solicitar código.
4. O jogador toca em **Sign in** no e-mail.
5. O Supabase confirma o endereço e redireciona para `qmath://auth-callback`.
6. O Android entrega o deep link ao QMath e o SDK processa a sessão.
7. `AuthService` recebe a mudança de autenticação; a tela fecha automaticamente e o Progresso mostra o e-mail conectado.
8. O SDK persiste e renova a sessão no aparelho. **Sair** encerra a sessão sem apagar partidas, recordes ou ranking local.

Se o link expirar ou o e-mail não chegar, o jogador pode aguardar o intervalo de 60 segundos e tocar em **Reenviar link**, ou usar **Alterar e-mail**. Os limites de envio do servidor continuam ativos independentemente desse intervalo visual.

## Configuração Android

`AndroidManifest.xml` possui um intent filter `VIEW`, `DEFAULT` e `BROWSABLE` para:

```text
qmath://auth-callback
```

O mesmo endereço está em `emailRedirectTo`, no `site_url` e na lista de redirects permitidos do Supabase. O app precisa estar instalado no aparelho em que o link será aberto. Em um teste com o app já aberto, a sessão confirmada fecha a tela de espera; se o processo tiver sido encerrado, a sessão restaurada aparece na área Conta.

## Chaves e segurança

`lib/config/supabase_config.dart` contém somente a URL e a chave **`publishable`**. Elas identificam o cliente e são projetadas para serem incluídas no APK. Não concedem privilégios administrativos.

Nunca coloque no Flutter, no GitHub ou em capturas:

- chaves `service_role` ou `sb_secret`;
- senha do banco;
- tokens de sessão ou links de acesso recebidos por usuários.

Os links são de uso único e expiram automaticamente. Não habilite confirmação automática para dispensar a verificação do e-mail.

Não há tabelas de progresso nem operações de banco no app. O Supabase recebe apenas os dados necessários à autenticação, como e-mail, ID de usuário e sessão. **Progresso, histórico e ranking continuam exclusivamente locais.** Ainda não há sincronização entre aparelhos nem ranking online.

## SMTP e template são opcionais nesta etapa

O remetente e o template padrão do Supabase são suficientes para o fluxo de Magic Link em desenvolvimento e primeiros testes. **Não é necessário configurar SMTP nem editar o template para usar o link.**

Antes de uma distribuição pública, ainda é recomendável:

- configurar SMTP próprio em **Project Settings → Authentication → SMTP Settings**;
- verificar domínio, SPF, DKIM e DMARC;
- personalizar remetente e template, se desejado;
- testar entrega e spam com Gmail, Outlook e outro provedor;
- manter rate limits ativos e avaliar CAPTCHA em caso de abuso;
- publicar política de privacidade e oferecer exclusão de conta.

A ausência de SMTP próprio pode limitar volume e confiabilidade de entrega; isso não altera o funcionamento do deep link, mas precisa ser considerado antes da produção.

## Verificação manual obrigatória

Os testes automatizados usam um repositório falso e **não enviam e-mails nem criam usuários reais**. Eles verificam validação, envio, espera, retorno automático após uma sessão emitida, reenvio, alteração de e-mail, falha de conexão, logout, redução de movimento e layouts estreitos.

Para validar a integração real:

1. Instale o APK mais recente e abra **Progresso → Conta**.
2. Use um endereço de e-mail que você controla e toque em **Enviar link de acesso**.
3. Confirme que a tela muda para **Aguardando confirmação** sem duplicar o envio.
4. Abra o e-mail no mesmo aparelho e toque em **Sign in**.
5. Se o navegador perguntar qual app abrir, escolha **QMath**.
6. Confirme o retorno automático ao Progresso com o e-mail conectado.
7. Feche e reabra o app para validar a sessão persistida.
8. Saia da conta e confirme que recordes e partidas permanecem.
9. Teste também link expirado, reenvio, alteração de e-mail e comportamento sem internet.

A entrega em uma caixa de entrada real e o deep link em aparelho físico não são comprovados pelos golden tests; o checklist acima é necessário antes de anunciar o recurso como validado em produção.
