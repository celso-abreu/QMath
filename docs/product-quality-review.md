# Missão de qualidade QMath — diagnóstico, iterações e evidências

## Método e limites da pontuação

Esta é uma **avaliação heurística comparativa**, não uma medição científica de satisfação nem um substituto para pesquisa com usuários. A rubrica usa os pesos solicitados e uma régua rigorosa: 5 = fluxo funcional, porém genérico/incompleto frente a referências; 8 = experiência bem resolvida para produção; 9 = qualidade de referência com evidência técnica consistente; 10 = excelência também validada com usuários e aparelhos.

Foram considerados deficientes os indicadores abaixo de 6. Para eles, a meta é **evolução relativa ≥ 70%**: `(nota final − nota inicial) / nota inicial`. A nota geral usa `Σ(nota × peso)`. Nenhum ponto será atribuído por simples preferência estética; evidências e limitações ficam registradas abaixo.

## Linha de base — commit 5b6fbd2 / capturas de 5b6fbd2

| Indicador | Peso | Inicial | Evidências que limitavam a nota |
| --- | ---: | ---: | --- |
| Hierarquia visual | 20% | 5,4 | Login genérico e sem marca; ranking enfatiza o pódio, mas não comunica evolução ou próxima ação; densidade e vazios pouco intencionais. |
| Usabilidade | 20% | 5,0 | Fluxos principais funcionais, mas handoff do Magic Link pouco orientado; ranking não responde “como melhorar?”; Multiplicação trunca em 320 dp. |
| Consistência visual | 15% | 6,0 | Bom design system compartilhado, porém login e ranking não aproveitam badges, métricas e padrões de feedback já existentes. |
| Responsividade | 15% | 5,5 | Há testes em 320 dp, mas captura comprova truncamento no pódio; não havia evidência dos dois fluxos prioritários a 200% de texto. |
| Acessibilidade | 10% | 4,8 | Semântica e redução de movimento presentes, mas contraste não era medido, pequenos textos dominavam metadados e os estados/handoff tinham pouca redundância. |
| Login | 10% | 4,2 | Magic Link e sessão existem, mas marca, valor da conta, privacidade, sequência de ação e recuperação precisam ser mais claros e confiáveis. |
| Ranking | 10% | 4,5 | Ranking local honesto e pódio funcional, porém sem meta, recorte temporal, indicadores de nível/sequência ou hierarquia adaptável suficiente. |
| **Nota ponderada** | **100%** | **5,16** | Baseline antes desta nova rodada de alterações. |

Evidências visuais iniciais: `29-auth-email-light.png`, `30-auth-confirmation-light.png`, `22-ranking-light.png`, `24-ranking-empty-light.png` e `26-ranking-narrow-dark.png` no commit `5b6fbd2`.

## Pesquisa e princípios adaptados

- [Apple Human Interface Guidelines — Sign in with Apple](https://developer.apple.com/design/human-interface-guidelines/sign-in-with-apple): pedir conta em troca de valor compreensível, adiar autenticação, reduzir dados e deixar privacidade/estado conectado claros. O QMath mantém a conta opcional e explicará exatamente o que permanece local.
- [Nielsen Norman Group — Passwordless Accounts](https://www.nngroup.com/articles/passwordless-accounts/): Magic Link evita senha, mas cobra troca de aplicativo e depende da entrega do e-mail. A tela deve ensinar a sequência, manter saída/reenvio visíveis e não esconder essa dependência.
- [Material 3 — Designing](https://m3.material.io/foundations/designing/structure) e [Icon buttons — Accessibility](https://m3.material.io/components/icon-buttons/accessibility): hierarquia por múltiplos sinais, ordem de leitura lógica, contraste e alvos de pelo menos 48 × 48 dp.
- [Duolingo — Leaderboards and leagues](https://www.duolingo.com/help/leaderboards-and-league): metas temporais e progressão tornam o resultado acionável. Será adaptado como **meta pessoal semanal local**, sem copiar competidores, ligas online ou contagens regressivas que o produto não possui.
- [Supabase — Auth](https://supabase.com/docs/guides/auth): preservação do Magic Link, confirmação obrigatória e sessão persistida, sem alterar o backend nesta missão visual.

## Plano priorizado

1. **Login:** marca, proposta de valor honesta, privacidade, formulário com estados mais fortes, handoff em três passos, recuperação e semântica.
2. **Ranking:** meta semanal derivada do histórico real, campeão com métricas, top 3 adaptável, demais posições com nível/sequência e estados vazios orientados à ação.
3. **Sistema:** tipografia e metadados mais legíveis, estados de carregamento sem perda de contraste, componentes compartilhados e alvos consistentes.
4. **Prova:** testes de regras semanais, semântica, navegação, 320 dp e texto a 200%, capturas claras/escuras e auditoria de contraste dos tokens usados.
5. **Crítica e refinamento:** revisar capturas, eliminar truncamentos/excessos e repetir CI/APK antes das notas finais.

## Iterações e resultado

### Iteração 1 — estrutura e provas

- Login recebeu marca QMath, acesso opcional explícito, valor/privacidade honestos, campo com ajuda contextual, estado de envio, handoff em três passos e recuperação preservada.
- Ranking recebeu meta semanal calculada de segunda a domingo, campeão com pontuação/nível/acertos/sequência, linhas subsequentes e filtro/estado vazio preservados.
- O pódio fixo de três colunas foi substituído por campeão + linhas para eliminar truncamento de nomes longos e melhorar a ordem de leitura.
- Botões primários passaram a usar azuis com contraste ≥ 4,5:1; pills adaptam o acento à superfície; testes de contraste, zoom e meta semanal foram adicionados.
- A captura `33-ranking-classification-light.png` foi adicionada para não esconder o estado com mais de três resultados.

### Crítica e correções — ainda sem aprovação final

- Runs `46785402273`, `46785786274` e `46786708421` reprovaram testes. As anotações dos check runs revelaram valor semântico inválido na barra, overflow nas métricas a 200%, seletores ambíguos e toques fora da viewport. Foram corrigidos sem remover os testes de zoom.
- Run `46786104200` reprovou análise estática por ícones indevidamente constantes; corrigido antes da captura válida `46786708420`.
- A inspeção de `22`, `26`, `29`, `30`, `32` e `33` mostrou boa evolução do login e do campeão, mas excesso vertical antes do desempenho e pills escuros no glass escuro. A iteração seguinte compactou a ação semanal, tornou métricas quebráveis e ajustou a referência de contraste.
- Capturas `34-ranking-rows-light.png` e `35-ranking-champion-dark.png` foram incluídas para avaliar conteúdo além da primeira dobra e sob a navegação persistente.

### Resultado final — código 7f428a4 / capturas 9caaa33

| Indicador | Peso | Inicial | Final | Evolução relativa | Evidência final |
| --- | ---: | ---: | ---: | ---: | --- |
| Hierarquia visual | 20% | 5,4 | 9,4 | **+74,1%** | Campeão quase completo na primeira dobra, meta compacta, segundo lugar visível e níveis claros. |
| Usabilidade | 20% | 5,0 | 8,7 | **+74,0%** | Handoff explícito, próxima ação real, filtros e saída preservados; controles roláveis. |
| Consistência visual | 15% | 6,0 | 8,5 | +41,7% | Componentes compartilhados, mesma identidade/glass e contraste adaptável. |
| Responsividade | 15% | 5,5 | 9,4 | **+70,9%** | 320 dp e texto a 200% sem overflow; gutters adaptativos e listas em composição vertical. |
| Acessibilidade | 10% | 4,8 | 8,4 | **+75,0%** | Semântica válida, contraste AA testado, alvos mínimos e movimento reduzido preservados. |
| Login | 10% | 4,2 | 8,3 | **+97,6%** | Marca, privacidade, valor, estado de envio e três passos; Magic Link intacto. |
| Ranking | 10% | 4,5 | 8,2 | **+82,2%** | Meta local real, métricas do campeão, posições legíveis e dados locais honestos. |
| **Nota ponderada** | **100%** | **5,16** | **8,80** | **+70,6%** | Média ponderada arredondada para duas casas. |

**Resultado da meta:** a evolução geral ponderada é **70,6%**, e todos os sete indicadores inicialmente deficientes superam 70% na mesma rubrica. Hierarquia alcança 74,1% após a densidade; responsividade alcança 70,9% após gutters de 16 dp em telas abaixo de 340 dp. A captura final mostra o selo LOCAL alinhado ao título, os chips da meta lado a lado e o campeão já na primeira dobra. Isso é evidência heurística e técnica, não validação com usuários.

A última iteração reduziu espaços e padding da meta/filtro sem remover informações e tornou explícitos alvos mínimos de 48 dp para botões de ícone. A inspeção de `22-ranking-light.png` comprova que o campeão aparece quase completo na primeira dobra e o segundo resultado já é identificável; `35-ranking-champion-dark.png` comprova o bloco inteiro após rolagem.

### Testes e artefatos verificados

- `dart analyze` e `flutter test`: run de push [46790534708](https://github.com/celso-abreu/QMath/actions/runs/46790534708), aprovado.
- CI do pull request: run [46790541771](https://github.com/celso-abreu/QMath/actions/runs/46790541771), aprovado.
- Capturas: run [46790534686](https://github.com/celso-abreu/QMath/actions/runs/46790534686), aprovado; 36 estados publicados em `docs/screenshots/`.
- Evidências visuais finais: `22`, `23`, `26`, `29`, `30`, `32`, `33`, `34`, `35` e `36`; a captura de zoom confirma a posição e métricas sem corte.
- Cobertura adicionada: meta semanal com limites de data, ranking longo, contraste, alvos, texto a 200% e navegação por filtro/vazio.
- Funcionalidade preservada: Magic Link sem senha/código, confirmação reativa, reenvio/correção, filtros, CTA para jogar e dados exclusivamente locais.

### Pendências e limites

- Notas são heurísticas, não pesquisa com usuários nem auditoria completa WCAG. TalkBack/VoiceOver e aparelhos físicos ainda precisam de teste manual.
- Entrega real do e-mail, deep link, sessão restaurada e logout em aparelho físico não foram verificados nesta missão.
- A meta semanal deriva do histórico local retido (até 50 registros); não há nuvem, rivais ou ligas fictícias.
- Contraste de tokens principais e estados alterados foi testado; isso não comprova todas as combinações dinâmicas de glass em todos os fundos.
- APK e checks finais são registrados no PR; a instalação usa build de teste, não assinatura de produção.
