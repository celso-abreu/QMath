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

A ser preenchido somente após implementação, inspeção das capturas e validação. Nenhuma melhoria de 70% é declarada nesta linha de base.
