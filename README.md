# QMath — Flutter

Arena de desafios matemáticos com uma interface inspirada nas **Apple Human Interface Guidelines**, criada inteiramente em Flutter e adaptada para Android, iOS e web.

## Destaques do redesign

- **Liquid Glass com shaders:** `liquid_glass_widgets` 1.23.0 no `GlassScaffold` e `GlassTabBar`, com refração, lente de seleção forte também em repouso e física de toque no Impeller. Voltar, fechar e pausar usam botões de vidro com camada própria; há fallback standard no Skia/Web. Não equivale ao material nativo do sistema Apple e não usa Expo nem dependências JavaScript.
- **Tema claro e escuro:** acompanha automaticamente a aparência do sistema, com contraste e cores adaptados.
- **Design system reutilizável:** tokens visuais, cards de vidro, botões, diálogos, navegação, fundos e indicadores compartilhados.
- **Início orientado ao iOS:** título de seção que recolhe na rolagem, resumo real de Partidas/Acertos/Sequência, atalho para Progresso, desafio Brutal em destaque e todos os modos em uma única lista, sem classificação por dificuldade. A configuração usa uma sheet opaca e rolável, adaptada a texto ampliado. Consulte o [estudo da tela inicial](docs/home-ios-review.md).
- **Navegação por abas:** Início, Ranking e Progresso em uma barra inferior flutuante e responsiva.
- **Conta opcional por e-mail:** link de acesso pelo Supabase Auth, retorno automático ao app, sessão persistida, reenvio, logout e estados de erro; não exige senha, código nem impede o jogo offline. Consulte [Autenticação](docs/authentication.md).
- **Ranking local:** pódio e classificação calculados com desafios concluídos, filtro por arena e estados vazios orientados à ação. Não simula competidores ou um serviço online.
- **Carregamento por skeleton:** estrutura equivalente ao Início enquanto o progresso salvo é lido, com movimento desativado quando o sistema solicita redução de animações.
- **Microinterações:** transições suaves, resposta tátil e estados animados, respeitando a configuração de redução de movimento.
- **UI responsiva e refinada:** badges por operação, grupos de métricas, pódio com acertos e destaques de jornada/recorde, com layouts adaptáveis e alvos de toque confortáveis. A partida é fixa, sem overscroll vertical, com X/pause no topo e escolha entre alternativas grandes ou teclado numérico.
- **Acessibilidade:** labels semânticos, feedback que não depende apenas de cor e suporte a escala de texto.
- **Performance:** fundo estático isolado com `RepaintBoundary`, desfoque apenas em superfícies-chave e cronômetro com atualização restrita à sua própria árvore de widgets.

## Recursos do jogo

- 11 arenas: Brutal, adição, subtração, multiplicação, divisão, porcentagem, potenciação, raízes, frações, expressões e equações.
- Modo cronometrado com 15 segundos por questão; Brutal tem uma vida e os outros modos duas.
- Treino livre sem cronômetro e com vidas infinitas nas arenas comuns.
- Resposta por quatro alternativas ou teclado numérico, inclusive decimais com vírgula ou ponto, usando a mesma correção e pontuação.
- Feedback imediato, níveis a cada cinco acertos e pontuação por velocidade/sequência.
- Pausa automática nos modos comuns ao sair do app; o Brutal continua sem pausa.
- Resumo com pontuação e precisão, ranking local, recordes, histórico e conquistas.

## Executar

Requisitos: Flutter 3.47 ou superior (canal stable recomendado). O projeto usa o pacote oficial `material_ui`, sucessor dos componentes Material anteriormente incluídos no SDK.

A estrutura Android já está incluída. Abra um emulador ou conecte um aparelho e execute:

```bash
flutter pub get
flutter run
```

Para gerar as plataformas iOS e web, que não são necessárias para o APK:

```bash
flutter create --project-name=qmath --platforms=ios,web .
```

Para validar o projeto:

```bash
dart analyze
flutter test
```

## Gerar APK

Para validar, compilar e gerar o checksum com um único comando:

```bash
./tool/build_apk.sh
```

O APK universal fica em `build/distribution`. A CI também gera um artefato para teste nos PRs e publica o APK no GitHub Releases quando uma tag `v*` é criada. Consulte [Build e distribuição Android](docs/android.md) para configurar assinatura, secrets e releases.

A escolha da biblioteca, os limites entre plataformas e as decisões de desempenho estão documentados em [Liquid Glass no QMath](docs/liquid-glass.md). Os fluxos de navegação, partida, feedback, pausa, resultado e conquistas estão detalhados na [revisão de interações](docs/interaction-review.md).

O progresso é salvo localmente com `shared_preferences`. A autenticação opcional usa o projeto Supabase configurado em `lib/config/supabase_config.dart`, somente com a chave pública `publishable`; nenhuma chave administrativa pertence ao cliente. O [guia de autenticação](docs/authentication.md) documenta o fluxo, o deep link Android, o template padrão e os cuidados para produção.

## Estrutura

```text
lib/
├── models/       # Modos, perguntas e resultados
├── config/       # Configuração pública do cliente Supabase
├── screens/      # Início, acesso, partida, resultado, progresso e shell
├── services/     # Autenticação, questões e persistência local
├── theme/        # Tokens, cores e tipografia
├── utils/        # Formatação compartilhada
└── widgets/      # Design system e componentes de vidro
```

## Privacidade e integrações

Progresso, histórico e ranking ficam apenas no aparelho. Ao usar a conta opcional, o Supabase processa e-mail, identificador de usuário e sessão para autenticação. Ranking online, sincronização de progresso e exclusão de conta dentro do app ainda não estão conectados.
