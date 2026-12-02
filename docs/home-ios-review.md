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
- Física nativa de rolagem, navegação por abas, gestos, regras de partida e armazenamento local inalterados.

## Validação

A preencher após análise estática, testes de comportamento, capturas claras/escuras, 320 dp, texto a 200%, tablet e inspeção crítica. Nenhuma equivalência com apps Apple ou validação em dispositivo físico será presumida.
