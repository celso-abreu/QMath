# Revisão de interações, UX e movimento

Esta revisão trata o app como um fluxo contínuo, e não como telas independentes. O objetivo é reduzir esperas, transições concorrentes, estados ambíguos e animações que disputam atenção com a tarefa.

## Navegação e material

- A barra continua usando `liquid_glass_widgets` 1.23.0 dentro do `GlassScaffold`.
- O construtor `GlassTabBar.inline` expõe a mola de seleção e, nessa versão, usa o mesmo `TabBarBottomLayout` do construtor `bottom`. A posição flutuante e a safe area continuam pertencendo ao `GlassScaffold`.
- A mola de seleção é criticamente amortecida, com 280 ms e sem overshoot. A deformação jelly e o pinch foram reduzidos.
- A passagem adicional de warp da lente nativa foi desativada para evitar dupla deformação e reduzir trabalho de renderização. A refração shader da biblioteca permanece ativa.
- O track tem refração, rim e blur próprios em repouso. A seleção mantém permanentemente a lente refrativa forte, com o mesmo material usado durante o toque; não depende mais de `innerBlur` ou de um preenchimento opaco para continuar visível.
- Um handoff de 300 ms alterna entre a lente de gesto da biblioteca e a lente persistente. O estado de toque, cancelamento e descarte do timer são controlados para evitar vidro duplicado ou callbacks após a remoção da barra.
- Voltar, fechar e pausar usam `GlassButton` com camada própria e óptica persistente; ações primárias continuam visualmente distintas.
- Início e Progresso usam uma única transição de 220 ms. As entradas escalonadas duplicadas das duas telas foram removidas.
- As posições de rolagem são preservadas ao alternar as abas pelas `PageStorageKey` existentes.

## Fluxos revisados

| Interação | Problema encontrado | Comportamento revisado |
| --- | --- | --- |
| Pressionar botões, ícones, arenas e alternativas | Resposta visual inconsistente | `AppPressable` fornece resposta imediata e discreta, sem assumir o gesto nem duplicar semântica |
| Alternar abas | Lente elástica e conteúdo instantâneo pareciam animações separadas | Mola amortecida e fade curto do conteúdo coordenados |
| Selecionar Desafio/Treino | Toques repetidos podiam reconstruir o mesmo estado | Mudança e feedback tátil somente quando a opção realmente muda |
| Iniciar partida pelo modal | Pop e push podiam competir; toques duplos não eram protegidos | Início protegido contra duplicação e push somente após o fechamento do modal |
| Ler feedback de acerto | Avanço fixo em 900 ms | Avanço em 1,1 s, com opção “Próxima” |
| Ler correção ou timeout | 900 ms era pouco para ler a resposta | Permanece por 1,8 s, com avanço manual |
| Gestos verticais na partida | `AlwaysScrollableScrollPhysics` permitia bounce mesmo sem necessidade de rolagem, com resposta irregular conforme a altura | Tela fixa, sem `Scrollable`; toolbar fora da área adaptável e conteúdo reduzido somente quando a altura exige |
| Posição de X e pause | Os controles acompanhavam o overscroll | X permanece à esquerda e pause à direita, fixos no topo |
| Bordas das listas | Bounce iOS e `AlwaysScrollableScrollPhysics` eram forçados no Android | Física nativa da plataforma, sem deslocamento residual nos limites superior e inferior |
| Responder às questões | Só havia alternativas | Seletor Alternativas/Teclado na partida; campo numérico aceita vírgula ou ponto e usa a mesma correção, pontuação e vidas |
| Avançar questões | Pergunta e alternativas mudavam abruptamente | Transição curta e sincronizada; desativada com redução de movimento |
| Pausar durante feedback | O botão parecia disponível, mas a ação era ignorada | Estado visual desabilitado enquanto a resposta está bloqueada |
| Sair do app durante feedback | O timer de avanço podia criar questão e cronômetro em segundo plano | Desafios comuns pausam feedback e cronômetro; retomada usa uma única rotina |
| Sair do app no Brutal | Regra diferente dos demais modos | Mantém a regra essencial: o cronômetro não pausa |
| Encerrar treino | Texto genérico de desafio | Título, explicação e ação primária contextualizados para treino |
| Encerrar partida | Ação destrutiva tinha o mesmo peso de metadados | Ação secundária usa cor de erro; continuar permanece como ação principal |
| Repetir partida | Nova chamada assíncrona/recursiva após o resultado | Um único controlador executa partida → resultado → repetir/início |
| Toques duplos no resultado | Podiam disparar ações concorrentes | Somente a primeira ação é aceita |
| Falha ao salvar progresso | Podia impedir a apresentação do resultado | Resultado continua disponível e uma mensagem informa a falha de persistência |
| Nova conquista | “Sobrevivente” podia ser anunciada em toda partida elegível | Regras centralizadas e comparação antes/depois; somente desbloqueios novos aparecem |
| Tema do sistema | Contraste dos ícones do sistema podia não acompanhar o tema | `AnnotatedRegion` atualiza os ícones conforme claro/escuro |

## Hierarquia de movimento

- **70–180 ms:** pressão e resposta direta ao toque.
- **180–220 ms:** feedback de conteúdo, questões e troca de aba.
- **280–300 ms:** seleção da navegação e entrada de rotas.
- **Sem movimento:** `MediaQuery.disableAnimations` zera as transições do app; a biblioteca mantém sua própria infraestrutura de acessibilidade.

O movimento comunica causa e estado. Não foram adicionados loops decorativos, partículas, parallax ou novos cards.

## Cobertura de regressão

- Navegação pelos três destinos, lente persistente em repouso e handoff durante pressão/solta.
- Ranking ordenado por resultados reais, filtro por arena, estado vazio e retorno ao Início.
- Skeleton durante o carregamento do progresso e respeito à redução de movimento.
- `GlassButton` com camada própria, óptica ativa, dimensões e ação preservadas nos controles de ícone.
- Fechamento do seletor de modo pelo novo controle de vidro e reabertura sem alterar o fluxo.
- Preservação da rolagem do Início após alternar abas.
- Abertura do modal, seleção de Treino livre e início somente após o fechamento.
- Partida sem `Scrollable`, com X/pause imóveis após arrastar para cima e para baixo.
- Alternativas visíveis em 320 × 700 dp, inclusive com texto a 140%.
- Teclado em 320 dp, entrada inválida sem consumir resposta, acerto, avanço com preferência mantida e retorno às alternativas.
- Limites superior e inferior das listas sem posição residual após o gesto.
- Correção legível em viewport de 320 × 700 dp e avanço manual.
- Saída e retorno do app durante o feedback, sem questão bloqueada.
- Cálculo de conquistas inéditas e ausência de anúncios repetidos.
- Ações do resultado visíveis em telas estreitas.
- Regras de questões, pontuação, persistência e formatação existentes.

## Limites da validação

Golden tests verificam composição, legibilidade e overflow; testes de widget verificam lógica e sequência de estados. Eles não medem fluidez em hardware nem comprovam FPS, estabilidade térmica ou comportamento de todos os drivers. A avaliação final da mola e do custo dos shaders deve ser feita em aparelhos físicos representativos com Impeller.
