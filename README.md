# QMath — Flutter

Arena de desafios matemáticos com uma interface inspirada nas **Apple Human Interface Guidelines**, criada inteiramente em Flutter e adaptada para Android, iOS e web.

## Destaques do redesign

- **Liquid Glass com shaders:** `liquid_glass_widgets` 1.23.0 no `GlassScaffold` e `GlassTabBar`, com refração, lente de seleção forte também em repouso e física de toque no Impeller. Voltar, fechar e pausar usam botões de vidro com camada própria; há fallback standard no Skia/Web. Não equivale ao material nativo do sistema Apple e não usa Expo nem dependências JavaScript.
- **Tema claro e escuro:** acompanha automaticamente a aparência do sistema, com contraste e cores adaptados.
- **Design system reutilizável:** tokens visuais, cards de vidro, botões, diálogos, navegação, fundos e indicadores compartilhados.
- **Navegação por abas:** Início, Ranking e Progresso em uma barra inferior flutuante e responsiva.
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

O progresso é salvo localmente com `shared_preferences`.

## Estrutura

```text
lib/
├── models/       # Modos, perguntas e resultados
├── screens/      # Início, partida, resultado, progresso e shell de abas
├── services/     # Geração de questões e persistência local
├── theme/        # Tokens, cores e tipografia
├── utils/        # Formatação compartilhada
└── widgets/      # Design system e componentes de vidro
```

## Privacidade e integrações

Os dados ficam apenas no aparelho. Login, ranking online e sincronização com backend ainda não estão conectados.
