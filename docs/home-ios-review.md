# Tela inicial — estudo e redesenho inspirado no iOS

## Diagnóstico da versão anterior

A tela era funcional e mantinha boa identidade, mas apresentava três limitações frente aos padrões Apple:

1. **Entrada sem contexto:** o primeiro elemento era um cartão promocional, sem título de navegação ou hierarquia de produto.
2. **Materiais sem separação clara:** o hero e a lista usavam glass dentro da camada de conteúdo. As HIG atuais reservam Liquid Glass principalmente para controles/navegação e recomendam materiais padrão no conteúdo.
3. **Carga de escolha:** dez arenas eram apresentadas em uma única sequência longa, sem divulgação progressiva ou agrupamento por complexidade.
4. **Pouca continuidade:** os recordes existiam nas linhas, mas não havia um resumo escaneável da trajetória nem atalho claro para Progresso.
5. **Sheet pouco nativa:** fechar no lado final, seletor com ícone + texto e excesso de glass afastavam a configuração dos padrões de sheet/segmented control do iOS.

## Referências oficiais estudadas

- [Layout](https://developer.apple.com/design/human-interface-guidelines/layout): importância em ordem de leitura, alinhamento, divulgação progressiva, safe areas e adaptação a Dynamic Type.
- [Toolbars](https://developer.apple.com/design/human-interface-guidelines/toolbars): grande título para orientação e transição para título padrão conforme a rolagem.
- [Resumo no Fitness](https://support.apple.com/guide/iphone/see-your-activity-summary-iph4c34a8a95/ios) e [dados no Saúde](https://support.apple.com/guide/iphone/view-your-health-data-iphe3d379c32/ios): métricas reais, resumo acionável e divulgação progressiva de detalhes.
- [Materials](https://developer.apple.com/design/human-interface-guidelines/materials): Liquid Glass na camada funcional; materiais padrão e contraste no conteúdo.
- [Typography](https://developer.apple.com/design/human-interface-guidelines/typography): fonte do sistema, 17 pt como corpo padrão, pesos legíveis e hierarquia preservada com texto ampliado.
- [Lists and tables](https://developer.apple.com/design/human-interface-guidelines/lists-and-tables): listas agrupadas, texto sucinto, feedback de seleção e chevron para navegação.
- [Segmented controls](https://developer.apple.com/design/human-interface-guidelines/segmented-controls): escolhas relacionadas, poucos segmentos, tamanhos consistentes e preferência por texto ou imagem, não ambos.
- [Sheets](https://developer.apple.com/design/human-interface-guidelines/sheets): tarefa curta e contextual, saída explícita e controle de fechamento no lado inicial.
- [Scroll views](https://developer.apple.com/design/human-interface-guidelines/scroll-views): gestos nativos, contexto de rolagem e scroll edge apenas sob elementos flutuantes.
- [Tab bars](https://developer.apple.com/design/human-interface-guidelines/tab-bars): tabs apenas para seções de alto nível, rótulos visíveis e estado preservado.
- [Color](https://developer.apple.com/design/human-interface-guidelines/color) e [Accessibility](https://developer.apple.com/design/human-interface-guidelines/accessibility): variantes claro/escuro, contraste, redundância além da cor e controles confortáveis.

## Decisões de implementação

- Título grande **QMath** que colapsa para um título compacto durante a rolagem, com atalho de navegação para Progresso.
- Desafio Brutal em superfície sólida de conteúdo; glass permanece no botão e na navegação persistente.
- Resumo com **Partidas, Acertos e Sequência**, derivados de `PlayerProgress`, sem métricas fictícias.
- Arenas Essenciais e Avançadas: segmento no telefone; duas colunas quando houver largura e texto sem zoom elevado.
- Linhas agrupadas opacas, símbolo + título + recorde + disclosure chevron. Todos os dez modos continuam acessíveis.
- Sheet com superfície opaca, fechamento inicial, seletor textual e CTA principal preservado.
- Rolagem única com `ClampingScrollPhysics` explícita, gestos nativos e contenção nas bordas, sem deslocamento residual. Navegação por abas, regras de partida e armazenamento local permanecem inalterados.
- Com texto acima de 130%, os grupos de arenas deixam de usar duas colunas; o seletor e o resumo refluem verticalmente, sem quebrar palavras ou reduzir alvos de toque.
- O conteúdo do hero define explicitamente a largura total do cartão; recorde e CTA ficam em linhas próprias para não competir por espaço.

## Cobertura de comportamento

- Abertura e fechamento explícito da sheet; escolha de Treino livre e início adiado até o término da transição.
- CTA principal abrindo e iniciando Brutal como desafio, não como treino.
- Alternância entre Essenciais e Avançadas, com acesso efetivo a Equações e aos demais modos avançados.
- Resumo alimentado por `sessions`, `totalCorrect`, `bestStreak` e recordes reais; ausência de cartão vazio para um perfil sem partidas.
- Atalho do cabeçalho integrado à aba Progresso e retorno ao Início pelo `MainShell`.
- Dois grupos simultâneos em telas largas e divulgação progressiva no telefone.
- Sheet, título, hero e listas em 320 dp com texto a 200%.
- Limites de rolagem verificados por gestos; estado de rolagem preservado ao trocar de aba.

## Verificação automatizada da implementação

No commit `2eb326e` da implementação:

- [Flutter CI — push `46817486967`](https://github.com/celso-abreu/QMath/actions/runs/46817486967): análise estática e toda a suíte passaram.
- [Flutter CI — pull request `46817492380`](https://github.com/celso-abreu/QMath/actions/runs/46817492380): mesma validação no contexto do PR, aprovada.
- [QMath UI Screenshots — `46817486986`](https://github.com/celso-abreu/QMath/actions/runs/46817486986): oito testes de captura passaram; as imagens foram publicadas no commit `37f2e67`.

## Evidências visuais

- `docs/screenshots/01-home-light.png` e `13-home-dark.png`: hierarquia inicial e variantes cromáticas.
- `02-home-arenas-light.png` e `37-home-advanced-dark.png`: título compacto, grupo avançado e disclosure.
- `17-home-narrow-dark.png`: composição em 320 dp.
- `18-home-tablet-light.png`: dois grupos lado a lado.
- `38-home-zoom-light.png` e `39-home-advanced-zoom-light.png`: texto a 200% e seletor refluido.
- `41-mode-sheet-zoom-light.png`: sheet rolável com texto a 200%.
- `40-home-empty-light.png`: estado inicial sem métricas fictícias.

## Limites da validação

A análise, os testes de widget e as capturas são executados no GitHub Actions. A inspeção das imagens corrige geometria, contraste e hierarquia, mas não equivale a pesquisa com usuários nem comprova paridade pixel a pixel com um app Apple. VoiceOver, gestos e sensação de rolagem em um iPhone físico continuam sendo validações recomendadas. A identidade QMath e os componentes Flutter existentes foram preservados deliberadamente.
