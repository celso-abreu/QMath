# QMath — Flutter

Arena de desafios matemáticos com uma interface inspirada nas **Apple Human Interface Guidelines**, criada inteiramente em Flutter e adaptada para Android, iOS e web.

## Destaques do redesign

- **Glassmorphism nativo:** superfícies translúcidas com `BackdropFilter`, desfoque recortado e bordas sutis. Não usa Expo nem dependências JavaScript.
- **Tema claro e escuro:** acompanha automaticamente a aparência do sistema, com contraste e cores adaptados.
- **Design system reutilizável:** tokens visuais, cards de vidro, botões, diálogos, navegação, fundos e indicadores compartilhados.
- **Navegação por abas:** Início e Progresso em uma barra inferior flutuante.
- **Microinterações:** transições suaves, resposta tátil e estados animados, respeitando a configuração de redução de movimento.
- **UI responsiva:** grades que se adaptam ao tamanho da janela, rolagem em telas pequenas e alvos de toque confortáveis.
- **Acessibilidade:** labels semânticos, feedback que não depende apenas de cor e suporte a escala de texto.
- **Performance:** fundo estático isolado com `RepaintBoundary`, desfoque apenas em superfícies-chave e cronômetro com atualização restrita à sua própria árvore de widgets.

## Recursos do jogo

- 11 arenas: Brutal, adição, subtração, multiplicação, divisão, porcentagem, potenciação, raízes, frações, expressões e equações.
- Modo cronometrado com 15 segundos por questão; Brutal tem uma vida e os outros modos duas.
- Treino livre sem cronômetro e com vidas infinitas nas arenas comuns.
- Quatro alternativas, feedback imediato, níveis a cada cinco acertos e pontuação por velocidade/sequência.
- Pausa automática nos modos comuns ao sair do app; o Brutal continua sem pausa.
- Resumo com pontuação e precisão, recordes locais, histórico e conquistas.

## Executar

Requisitos: Flutter 3.47 ou superior (canal stable recomendado). O projeto usa o pacote oficial `material_ui`, sucessor dos componentes Material anteriormente incluídos no SDK.

Este pacote contém o código Dart compartilhado. Se os diretórios de plataforma ainda não existirem, gere-os uma vez na raiz:

```bash
flutter create --project-name=qmath --platforms=android,ios,web .
flutter pub get
flutter run
```

Para Android, abra um emulador ou conecte um aparelho e execute:

```bash
flutter run
```

Para validar o projeto:

```bash
flutter analyze
flutter test
```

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
