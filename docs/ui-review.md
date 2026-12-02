# Revisão visual do QMath

São **41 capturas reais da interface Flutter**, além da folha de contato, renderizadas por golden tests em um viewport Android de referência com **390 × 844 dp, densidade 2×**. O projeto também registra uma tela estreita de 320 × 700 dp, texto a 200% e um tablet de 1024 × 768 dp. Não são mockups; são imagens dos próprios widgets do app, sem substituir uma futura revisão em aparelho físico.

Os dados de progresso são fictícios e servem apenas para avaliar os componentes preenchidos. Nenhum dado do jogador é utilizado. As mudanças de comportamento e movimento estão descritas em [Revisão de interações, UX e movimento](interaction-review.md).

As capturas carregam **Roboto** (a fonte usada pelo app no Android) e a fonte de ícones incluída no próprio SDK do Flutter, compatível com todas as variantes arredondadas e outline. Sem essa preparação, o Flutter usaria a fonte de teste Ahem e substituiria letras e ícones por blocos, impedindo uma avaliação visual válida. As fontes são preparadas apenas para os testes e não alteram os recursos do APK.

## Visão geral

![Visão geral das telas do QMath](screenshots/00-contact-sheet.png)

## Como avaliar

Ao revisar, observe principalmente:

- hierarquia e legibilidade dos textos;
- contraste nos temas claro e escuro;
- equilíbrio do efeito vidro, sem prejudicar a leitura;
- espaçamento e área de toque dos botões;
- estados de acerto, seleção de treino e diálogos;
- consistência entre início, ranking, partida, resultado e progresso;
- estados vazios e carregamento por skeleton, sem dados fictícios apresentados como reais;
- comportamento em tela estreita e tablet;
- entrada por e-mail, espera pela confirmação do link e conta conectada, sem sugerir sincronização de progresso.

O nome do arquivo identifica cada estado para facilitar comentários no Pull Request.

## Ajustes feitos nesta revisão

- arenas, recordes, conquistas e histórico passaram a usar listas agrupadas com divisores, em vez de um card para cada item;
- estatísticas, metadados, precisão e avisos ficaram diretos no layout, sem fundos decorativos aninhados;
- o resultado removeu o card externo e o cartão interno de pontuação; a hierarquia agora vem de escala, peso e espaçamento;
- a seleção de treino virou um controle segmentado único, e o HUD da partida perdeu o painel decorativo;
- Modo Brutal, jornada, navegação e elementos interativos mantêm superfícies porque elas comunicam destaque, agrupamento ou ação;
- a navegação usa `liquid_glass_widgets` 1.23.0, com refração, lente de seleção, física de toque e backdrop compartilhado; o `GlassScaffold` gerencia a composição da camada funcional e seus efeitos de borda;
- Modo Brutal e jornada permanecem na camada de conteúdo, com gradientes sólidos; o material óptico fica reservado aos controles, seguindo a [referência da Apple](https://developer.apple.com/br/documentation/technologyoverviews/adopting-liquid-glass);
- os shaders são pré-carregados na inicialização; Impeller usa a qualidade premium e Skia/Web usa o fallback standard da biblioteca, portanto as capturas golden não demonstram toda a refração de um dispositivo compatível;
- a Início usa o título de seção “Início”, sem repetir o nome do produto, com transição para título compacto na rolagem, atalho de Progresso e resumo real de Partidas, Acertos e Sequência;
- os dez modos comuns aparecem em uma única lista, sem separação por dificuldade; o tablet mantém a mesma estrutura com largura de leitura controlada;
- a sheet de modo ficou opaca e rolável, com fechar no lado inicial, seletor textual e CTA principal preservado;
- o estudo das decisões e referências Apple está em [Tela inicial — estudo e redesenho inspirado no iOS](home-ios-review.md);
- a navegação inferior ficou compacta e responsiva, com Início, Ranking e Progresso;
- o ranking local apresenta pódio, classificação, filtro por arena e estados vazios sem inventar competidores;
- o carregamento inicial usa skeleton com a geometria do conteúdo e respeita redução de movimento;
- linhas e métricas compartilhadas aumentaram a legibilidade sem criar novos cards aninhados;
- `AppIconBadge` padroniza badges com gradiente, rim e símbolos matemáticos próprios para cada arena, substituindo ícones pequenos e soltos nas listas;
- `StatCardGroup` reúne métricas relacionadas em uma única superfície com divisores, badges e valores de maior hierarquia;
- Modo Brutal e jornada identificam desafio/meta com pills legíveis sobre seus gradientes;
- Ranking ganhou selo local, filtro identificado, bases no pódio e acertos por colocação; continua usando apenas resultados salvos no aparelho;
- Resultado concentra emblema e pontuação em um destaque suave, usa emblema dourado para novo recorde e agrupa precisão e conquistas com mais clareza;
- o botão de perfil do topo abre a aba Progresso sem criar um destino paralelo; a barra inferior continua sendo a navegação principal;
- a Início oferece apenas um resumo escaneável do progresso; recordes detalhados, histórico e conquistas continuam na aba Progresso;
- chamadas, instruções, seleção de modo, partida e resultados tiveram textos redundantes removidos ou encurtados;
- os rótulos da navegação inferior passaram a se adaptar ao espaço disponível, com reticências em vez de overflow durante mudanças de largura;
- a partida não possui mais rolagem ou overscroll vertical; X e pause ficam fixos no topo e o conteúdo se adapta à altura disponível;
- o jogador pode alternar entre quatro alternativas grandes e teclado numérico sem reiniciar a questão;
- as listas usam a física nativa da plataforma nos limites, sem bounce forçado pelo app;
- as ações do resultado agora ficam em um rodapé sempre visível, enquanto o resumo e os detalhes permanecem roláveis;
- telas com menos de 740 dp de altura reduzem o emblema e os espaçamentos para exibir a precisão sem sugerir sobreposição pelas ações;
- um teste em 320 × 700 dp verifica a visibilidade e o funcionamento das ações do resultado;
- as capturas usam textos e ícones reais, eliminando os blocos da fonte de teste que impediam a avaliação tipográfica.

## Capturas individuais

### Início e seleção de modo

| Tela | Arquivo |
| --- | --- |
| Início claro | [01-home-light.png](screenshots/01-home-light.png) |
| Modos em tema claro | [02-home-modes-light.png](screenshots/02-home-modes-light.png) |
| Glass da navegação sobre conteúdo rolado | [21-home-glass-light.png](screenshots/21-home-glass-light.png) |
| Seleção de modo | [03-mode-sheet-light.png](screenshots/03-mode-sheet-light.png) |
| Treino livre selecionado | [04-mode-sheet-practice-light.png](screenshots/04-mode-sheet-practice-light.png) |
| Início escuro | [13-home-dark.png](screenshots/13-home-dark.png) |
| Modos em tema escuro | [37-home-modes-dark.png](screenshots/37-home-modes-dark.png) |
| Estado inicial sem partidas | [40-home-empty-light.png](screenshots/40-home-empty-light.png) |

### Partida e diálogos

| Tela | Arquivo |
| --- | --- |
| Partida clara | [05-game-light.png](screenshots/05-game-light.png) |
| Resposta correta | [06-game-correct-light.png](screenshots/06-game-correct-light.png) |
| Resposta incorreta | [19-game-incorrect-light.png](screenshots/19-game-incorrect-light.png) |
| Diálogo de pausa | [07-game-dialog-light.png](screenshots/07-game-dialog-light.png) |
| Partida escura | [14-game-dark.png](screenshots/14-game-dark.png) |
| Partida fixa em celular estreito | [27-game-narrow-light.png](screenshots/27-game-narrow-light.png) |
| Resposta por teclado | [28-game-keyboard-light.png](screenshots/28-game-keyboard-light.png) |

### Resultado

| Tela | Arquivo |
| --- | --- |
| Novo recorde | [08-result-record-light.png](screenshots/08-result-record-light.png) |
| Treino concluído | [09-result-practice-light.png](screenshots/09-result-practice-light.png) |
| Resultado escuro | [15-result-dark.png](screenshots/15-result-dark.png) |
| Resultado em celular estreito | [20-result-narrow-light.png](screenshots/20-result-narrow-light.png) |

### Progresso

| Tela | Arquivo |
| --- | --- |
| Resumo claro | [10-profile-light.png](screenshots/10-profile-light.png) |
| Conquistas | [11-profile-achievements-light.png](screenshots/11-profile-achievements-light.png) |
| Histórico | [12-profile-history-light.png](screenshots/12-profile-history-light.png) |
| Resumo escuro | [16-profile-dark.png](screenshots/16-profile-dark.png) |

### Ranking e carregamento

| Tela | Arquivo |
| --- | --- |
| Ranking claro | [22-ranking-light.png](screenshots/22-ranking-light.png) |
| Ranking escuro | [23-ranking-dark.png](screenshots/23-ranking-dark.png) |
| Ranking vazio | [24-ranking-empty-light.png](screenshots/24-ranking-empty-light.png) |
| Skeleton de carregamento | [25-loading-skeleton-light.png](screenshots/25-loading-skeleton-light.png) |
| Ranking em celular estreito | [26-ranking-narrow-dark.png](screenshots/26-ranking-narrow-dark.png) |

### Conta por e-mail

| Tela | Arquivo |
| --- | --- |
| Entrada por e-mail | [29-auth-email-light.png](screenshots/29-auth-email-light.png) |
| Aguardando confirmação do link | [30-auth-confirmation-light.png](screenshots/30-auth-confirmation-light.png) |
| Conta conectada | [31-profile-account-dark.png](screenshots/31-profile-account-dark.png) |
| Acesso em celular estreito | [32-auth-email-narrow-dark.png](screenshots/32-auth-email-narrow-dark.png) |

As capturas de autenticação usam um backend falso e o endereço fictício `jogador@qmath.app`; nenhum e-mail real é disparado. O fluxo e a configuração estão descritos em [Autenticação](authentication.md).

### Responsividade

| Tela | Arquivo |
| --- | --- |
| Celular estreito em tema escuro | [17-home-narrow-dark.png](screenshots/17-home-narrow-dark.png) |
| Tablet em tema claro | [18-home-tablet-light.png](screenshots/18-home-tablet-light.png) |
| Início com texto a 200% | [38-home-zoom-light.png](screenshots/38-home-zoom-light.png) |
| Modos com texto a 200% | [39-home-modes-zoom-light.png](screenshots/39-home-modes-zoom-light.png) |
| Sheet rolável com texto a 200% | [41-mode-sheet-zoom-light.png](screenshots/41-mode-sheet-zoom-light.png) |

## Atualizar as capturas

Com o Flutter 3.47+ instalado:

```bash
flutter pub get
./tool/screenshots/prepare_fonts.sh
flutter test --update-goldens tool/screenshots/capture_test.dart
mkdir -p docs/screenshots
cp tool/screenshots/goldens/*.png docs/screenshots/
python3 -m pip install Pillow
python3 tool/create_contact_sheet.py
```

Também é possível usar **Actions → QMath UI Screenshots → Run workflow**. O workflow publica um artefato ZIP e, quando a opção de atualização estiver marcada, salva as imagens neste diretório.
