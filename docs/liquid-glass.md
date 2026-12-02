# Liquid Glass no QMath

## Escolha

O QMath usa [`liquid_glass_widgets` 1.23.0](https://pub.dev/packages/liquid_glass_widgets), publicado por `pixel-innovations.com`, sob licença MIT e compatível com Flutter 3.41+. A versão foi conferida na tag [`v1.23.0`](https://github.com/sdegenaar/liquid_glass_widgets/tree/v1.23.0) antes da integração.

A biblioteca foi escolhida porque reúne componentes de navegação prontos, shaders com fallback por plataforma, pré-carregamento, física de interação e agrupamento de backdrop. O QMath não precisa de um renderizador óptico de baixo nível nem de fusão arbitrária de formas; precisa de uma camada de navegação confiável.

## Por que não as alternativas

- [`liquid_glass_renderer`](https://pub.dev/packages/liquid_glass_renderer): continua em `1.0.0-dev` e exige Flutter GPU em preview para o efeito completo. É uma dependência experimental para o fluxo de produção do QMath.
- [`liquid_glass_easy`](https://pub.dev/packages/liquid_glass_easy): alternativa forte quando metaballs genéricos são requisito. O QMath usa apenas uma barra e sua lente de seleção, já cobertas pela biblioteca escolhida.
- [`fluid_glass`](https://pub.dev/packages/fluid_glass): tecnicamente interessante, mas com adoção inicial e sem vantagem funcional para este caso.

## Integração

- `main()` executa `LiquidGlassWidgets.initialize()` antes do `runApp` para pré-carregar os shaders.
- `LiquidGlassWidgets.wrap()` usa `Theme.maybeBrightnessOf` para seguir corretamente os temas claro e escuro do `MaterialApp`.
- `MainShell` usa `GlassScaffold`, mantendo a navegação acima do conteúdo.
- `AppTabBar` usa `GlassTabBar.inline` dentro da área inferior do `GlassScaffold`, com Início, Ranking e Progresso. A barra tem até 330 dp e usa a largura disponível em telas estreitas. Na versão 1.23.0, esse construtor compartilha o `TabBarBottomLayout` do `bottom` e expõe a mola usada pelo QMath.
- O track mantém refração, rim e blur em repouso. A seleção usa um `AnimatedGlassIndicator` persistente: a lente óptica forte continua visível depois do toque, em vez de voltar a ser apenas uma seleção simples.
- Durante toque e arraste, a lente persistente é ocultada e o indicador transitório do próprio `GlassTabBar` assume o gesto. Após o fade de 300 ms, a lente persistente volta no mesmo alinhamento e com a mesma mola; assim não há duas passagens de vidro sobrepostas.
- A mola é amortecida em 280 ms, sem overshoot, com jelly reduzido e sem a passagem extra de warp da lente nativa.
- `AppIconButton` usa `GlassButton(useOwnLayer: true)` para dar vidro real e persistente aos controles flutuantes de voltar, fechar e pausar. Tooltip, label semântico, alvo de 48 dp e ação continuam compartilhados pelo mesmo componente.
- Arenas, estatísticas, histórico, Modo Brutal e jornada continuam na camada de conteúdo, sem refração premium aninhada; botões primários mantêm o preenchimento azul e não viram vidro.

## Qualidade e desempenho

| Ambiente | Comportamento |
| --- | --- |
| Android/iOS com Impeller | Qualidade premium, incluindo refração e óptica completa da biblioteca |
| Skia/Web | Fallback standard da biblioteca; não representa toda a refração premium |
| Redução de movimento/transparência | Delegada à infraestrutura de acessibilidade da biblioteca e ao `MediaQuery` |

A refração fica restrita à navegação flutuante e aos poucos controles secundários de ícone. Não há lentes premium dentro de cards ou em cada item de lista. A lente persistente e os botões resolvem sua qualidade pela infraestrutura da biblioteca, inclusive o limite adaptativo de desempenho. `groupBackdrop` e `enableBlend` permanecem ativos na barra para compartilhar a leitura do fundo entre seus elementos. A revisão completa de movimento e fluxos está em [Revisão de interações](interaction-review.md).

## Limites da validação

Análise, testes de widget, build Android e capturas golden são verificações automatizadas. As capturas usam o backend de teste e seu fallback, não uma prova da refração premium em hardware. A avaliação de FPS, drivers Vulkan/GLES, resposta tátil e fidelidade final ainda exige aparelhos físicos representativos.

## Referências

- [Documentação do pacote e matriz de qualidade](https://pub.dev/packages/liquid_glass_widgets)
- [`GlassScaffold`](https://pub.dev/documentation/liquid_glass_widgets/latest/widgets_surfaces_glass_scaffold/GlassScaffold-class.html)
- [`GlassTabBar.bottom`](https://pub.dev/documentation/liquid_glass_widgets/latest/widgets_surfaces_glass_tab_bar/GlassTabBar/GlassTabBar.bottom.html)
- [Apple — Adoção do Liquid Glass](https://developer.apple.com/br/documentation/technologyoverviews/adopting-liquid-glass)
