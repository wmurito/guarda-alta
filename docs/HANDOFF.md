# HANDOFF — estado atual do projeto

Atualize este arquivo ao fim de cada sessão de qualquer agente. Mais recente no topo.

## 2026-12-19 — Claude (sem GitHub Actions)

A pedido do Murito, o GitHub Actions foi removido (`.github/workflows/`) e toda ação passa a ser manual:
validação local com `./tools/validate.sh` (resultado colado no PR), merge e builds feitos à mão. Regras em
`docs/CUSTOS.md`. Não criar workflows, LFS, Codespaces ou qualquer serviço pago.

## 2026-12-16 — Claude (fim da Etapa 1)

Etapa 1 concluída e aguardando o Murito: relatório em `docs/etapas/ETAPA-1.md`, vídeo em `docs/etapas/etapa1.mp4`.
T-027 (#29), T-028 (#30) e T-029 (#32) na master, com a Revisão nas fichas. O #31 do GPT foi fechado: o GPT não
voltou para tirar o AVI de 21 MB do commit, então integrei o mesmo código num PR meu, com o vídeo em MP4.

- Validação na master: 1373/1373. Atenção: se `user://save.json` estiver na academia, o teste de fumaça falha
  com "resources still in use" (sons tocando na saída). Ficha **T-040** para o GPT, primeira da Etapa 2.
- Vídeo de etapa: `tools/video/gravar_etapa1.tscn` grava o jogo real com roteiro (ver `tools/video/LEIAME.md`).
  Com `roteiro` desligado, a cena abre a academia às 19h com `viu_c5` para jogar. O ffmpeg vem de
  `pip install imageio-ffmpeg`, porque não há ffmpeg no PATH desta máquina.
- Prompts 3/4 das Etapas 2 e 3 em `docs/arte/prompts-34.md`.
- Worktree do Claude: `../krill-claude`. A worktree `krill` é do GPT.

Próximo: o Murito valida a Etapa 1 e gera o lote de arte da Etapa 2. Depois do OK, abro as fichas T-018,
T-019, T-030 e T-031.

## 2026-12-15 — GPT (Etapa 1)

T-027 aprovada pelo Claude no PR #29 após corrigir a escada. T-028 aprovada pelo Claude no PR #30 inclui a mesma correção e os dados dos sacos em locais.json. T-029 integrada pelo Claude (PR sem o AVI; vídeo em MP4). O vídeo [Academia com som](arte/previas/e1_som.mp4) tem 10 segundos a 30 fps. O gerador tools/gerar_sons.py usa a biblioteca padrão. Ajustes em locais.academia.som no balance.json. Um comando de soco fora da janela produz contato fraco sem pontos. A ausência de comando não produz som de soco.

Godot 4.4.1 passou em 1.373 verificações. Sem tarefas GPT a fazer nesta etapa. Claude conclui a revisão e prepara o relatório e o vídeo de fim de etapa.

## 2026-12-15 — Claude (plano por etapas)

O Murito instalou o Orca para rodar o Claude Code e o Codex juntos e decidiu validar só no fim de cada etapa.
Novo plano em `docs/PLANO.md` (5 etapas). Fluxo novo em `AGENTS.md`, na seção "Fluxo por etapas": o Claude
revisa e faz o merge dos PRs aprovados dentro da etapa, e o Murito valida o relatório e o vídeo no fim. Guia
do Orca com os prompts iniciais em `docs/agentes/ORCA.md`.

Etapa 1 aberta: T-024 feita (`data/dialogos/conversas.json`); T-027, T-028 e T-029 para o GPT. As folhas
novas (Davi parado e no saco, elenco andando, Tuta sentado) estão em `docs/arte/brutos/`. Sons gerados por
script ou CC0 aprovados pelo Murito (registrar em `assets/sons/CREDITOS.md`).

## 2026-12-15 — GPT (T-026)

Academia 3/4 em REVISAR na branch `gpt/T-026-academia-3-4`. A entrada continua exigindo `aceitou_cida` e o horário da academia. Para conferir o elenco completo, use `viu_c5` depois das 19h. Dados em `data/locais.json`, `data/rotinas.json` e `balance.locais.academia`. A cena compartilha os atores com os painéis de treino. Nas animações futuras, priorizar descanso e corda do Tuta e golpes individuais em 3/4. Capturas na ficha. Godot 4.4.1 com 1.121 verificações e quatro testes Python verdes.

## 2026-12-15 — GPT (T-025)

T-025 em REVISAR na branch `gpt/T-025-limpeza-sprites`. As nove tiras 3/4 estão no catálogo em 1×. Para a T-026, use `davi/andar_luvas`, `davi/corda`, `davi/sombra`, `dona_cida/instrucoes`, `bia/sparring`, `tuta/sparring`, `marcao/pneu`, `figurante/corda` e `figurante_f/peso`. Todas olham para a direita. Instruções em `docs/arte/GUIA.md` e prévias em `docs/arte/previas/`. Validação com 4 testes Python e 1.079 verificações do Godot.

## 2026-12-15 — GPT (T-022)

HUD em REVISAR na branch `gpt/T-022-hud`. Toque em A para consultar os atributos ou segure para andar à esquerda. O painel pausa o relógio. As regras de alerta e variação ficam em `scripts/core/necessidades.gd`. Fome acima de 70 reduz os ganhos em 20%, configurável em `balance.hud`. O mapa tem um único Voltar [M].

Godot 4.4.1 validado com 972/972 verificações. Conferi as telas e os controles com save isolado em 640×360.
## 2026-12-15 — Claude (vista 3/4)

O Murito aprovou a vista 3/4 de cima, no estilo do Punch Club, começando pela academia (referência:
`docs/arte/brutos/referencia_cena_academia.png`). Academia de bairro: só o elenco fixo e no máximo 1 figurante.
Folhas brutas em `docs/arte/brutos/` (ignorado pelo Godot). Novo cenário `academia_34` com camada da frente
do ringue. Falas soltas em `data/dialogos/ambiente.json`.

**Dependências aprovadas pelo Murito (15/12/2026):** Python 3 com Pillow, NumPy e SciPy em `tools/arte/`, só
para a ferramenta de arte (não entram no jogo). Aseprite/LibreSprite e um servidor MCP de Aseprite são
opcionais para retoque manual.

Próximo: T-022 → T-025 → T-026.

## 2026-12-15 — GPT (T-021)

Mapa em REVISAR na branch `gpt/T-021-mapa`. O botão do HUD e M abrem a Vila Estrela. Os períodos já não transportam Davi automaticamente. Portas e mapa usam `scripts/core/mapa.gd`, com tempos em `data/mapa.json` e energia em `balance.locais.energia_viagem`. O save inclui `local_atual`. A quadra segue os gatilhos com dia do Arco 1.

Para a T-018, o hub expõe `levar_para_evento(destino)`. Retorna falso durante atividade, diálogo ou resumo. O calendário deve coordenar o encerramento dessas cenas antes da viagem obrigatória. Validação com 958/958 verificações no Godot 4.4.1.

## 2026-12-15 — GPT (T-020)

Locais exploráveis em REVISAR na branch `gpt/T-020-locais`. O hub usa `scripts/cenas/local.gd`, `hud_local.gd` e `scripts/core/exploracao.gd`. Para a T-021, consulte `Exploracao.restricao(quando, p)` e use `_local.abrir(id)`. A passagem de período continua automática enquanto o mapa não entra. F4 no editor alterna os seis locais. F3 permite aceitar o convite da Dona Cida antes de ir à academia. Os demais desbloqueios de história dependem da T-018.

Validação com 919/919 verificações no Godot 4.4.1. Conferi a caminhada da T-023, as interações e o relógio com save isolado.

## 2026-12-15 — Claude (validação geral e arrumação)

Master validada no Godot 4.4.1 com 858/858 verificações; CI verde. Não há PR aberto.
Entraram desde a T-017: diálogos do Arco 1 (T-007), arte final da Dona Cida, do Jaguar, da oficina e do quarto
(o quarto real substituiu o provisório), trailer em `marketing/trailer/` (ignorado pelo Godot), Sprint 3 com o
formato Punch Club no GDD e as fichas T-020 a T-023, e a T-023 (Davi andando e mapa da Vila Estrela).
T-001, T-007 e T-023 marcadas como FEITO.

Próximo: T-020 (GPT). Ordem do GPT: T-020 → T-021 → T-022 → T-018 → T-019. O Gemini pode fazer a T-003
depois da T-022, quando o jogo já estiver no formato novo. Pendente do Claude: conversas curtas dos NPCs
(`conversa_vo`, `conversa_bia`, `conversa_tuta`, `conversa_marcao`) usadas pelos locais da T-020.

## 2026-12-14 — GPT (T-017)

Sistema de diálogo em REVISAR na branch `gpt/T-017-dialogo`. Para a T-018, use `tocar_dialogo(id)` no hub, escute `dialogo_encerrado(id)` e consulte `GameState.p.marcas`. F3 abre a proposta da Dona Cida no editor e grava as escolhas no save atual. O quarto tem fundo provisório e o Jaguar usa uma pose estática de `provocar`.

Godot 4.4.1 passou em 856/856 verificações. As 14 cenas do Arco 1 também foram percorridas com save isolado.

## 2026-12-14 — GPT (T-016)

Em REVISAR na branch `gpt/T-016-vagas-elenco`. As 26 tiras de Marcão, Tuta, Lívia, Caio e Jaguar estão disponíveis para cenas futuras. Todas olham à esquerda e seguem a tabela técnica de `docs/arte/personagens.md`. O gerador preserva todos os PNGs existentes. Godot 4.4.1 passou em 470/470 verificações.

## 2026-12-14 — GPT (T-015, correção 1)

PR #13 em REVISAR. Padaria, rua e academia usam apenas os fundos reais. A rua rola a 180 px/s. O gerador ignora cenários que já tenham qualquer PNG. O parallax segue disponível para arte dividida em planos. Validação com 414/414 verificações e conferência visual do balcão, das entregas e do sparring.

## 2026-12-14 — GPT (T-015)

Cenários em REVISAR na branch `gpt/T-015-cenarios`. O hub, os trabalhos e os treinos com sparring usam `scripts/arte/cenario.gd` e `data/cenarios.json`. Os fundos da master foram mantidos. Balcão, ringue e duas camadas da rua são provisórios. O gerador agora preserva todos os PNGs existentes. Consulte `docs/arte/GUIA.md` para trocas e pendências de arte.

Godot 4.4.1 passou em 413/413 verificações. Conferi visualmente os três menus e sete atividades. Aguardando revisão do Claude.

## 2026-12-14 — GPT (T-006)

Sparring com Bia em REVISAR na branch `gpt/T-006-sparring`. Um round por pontos de 60 segundos com fôlego do Davi, padrão da Bia e nota integrada à academia. O sparring é um treino extra e não muda o sorteio do plano. Os ajustes ficam em `atividades.sparring.treino` no balance.json. O guia de arte inclui sete tiras novas.

Validação de 377/377 no Godot 4.4.1 e simulação sem janela pelo hub com nota S. Claude revisa antes do merge. Falta testar a dificuldade em janela.

## 2026-12-14 — GPT (T-014)

Sprites animados em REVISAR na branch `gpt/T-014-arte-sprites`. As cenas usam as 15 tiras de `assets/sprites/` e o catálogo `data/arte.json`. O artista pode substituir PNGs seguindo [o guia](arte/GUIA.md). O gerador só cria arquivos ausentes por padrão.

Validação de 315/315 no Godot 4.4.1. Os dois avisos de PNG são intencionais na suíte. Conferi as seis atividades sem janela. Claude revisa o PR antes do merge.

## 2026-12-14 — GPT (T-005)

Plano do dia em REVISAR na branch `gpt/T-005-plano-do-dia`. O quadro acompanha hub e treino. Constância e afinidade persistem separadas da sequência de notas. Ajustes em `balance.plano`. Validação verde (266/266) e fluxo do quadro conferido sem janela. Claude revisa antes do merge. Conferir legibilidade em janela.

## 2026-12-14 — Claude

- Murito confirmou: a janela de acerto do treino começa curta e aumenta com a experiência (GDD corrigido).
- T-013 feita (PR #7). Criada a T-014: preparar o jogo para receber a arte (sprites animados, imagens
  provisórias geradas por script, guia para artista).
- Ordem sugerida para o GPT: T-005 → T-014 → T-006.

## 2026-12-13 — GPT-6 Astra (T-013)

Manopla em REVISAR na branch `gpt/T-013-manopla-timing`. Saco, corda e manopla agora compartilham CenaTreino e TimingGolpe. A experiência da manopla persiste no save. Mantive o JSON de falas e removi a tela e as regras antigas da manopla.

Godot 4.4.1 com 181/181 verificações e teste adicional sem janela dos quatro finais pelo hub. Claude revisa o PR antes do merge. Falta avaliar a sincronia visual em janela.

## 2026-12-13 — GPT-6 Astra (T-011)

Saco e corda em REVISAR na branch `gpt/T-011-treino-timing`. A cena de treino ocupa o lugar do menu da academia. A Progressao salva experiência por treino e aceita saves antigos. Removi ritmo e combo. O trabalho exibe a qualidade e usa ui_accept para pular.

Godot 4.4.1 com 179/179 verificações e teste adicional pelo hub sem janela. Claude revisa o PR. Falta avaliar a leitura do movimento do saco e da corda em janela.

## 2026-12-13 — GPT-6 Astra (T-010)

Cenas de trabalho em REVISAR na branch `gpt/T-010-cenas-trabalho`. A Progressao calcula qualidade com semente e controla os limites diários. A nota chega à Padaria por GameState. As cenas duram 7,5 s e podem ser puladas com Espaço ou Enter. O antigo minigame de bike foi removido.

Godot 4.4.1 com 160/160 verificações e teste adicional do hub sem janela. Claude revisa o PR. Falta avaliar o ritmo visual das animações no editor.

## 2026-12-13 — GPT-6 Astra (correção da T-009)

PR #4 de volta a REVISAR. O evento `pouco_pao` dispara abaixo da fração configurada em `padaria.pouco_pao_fracao` (0,5). O cálculo das vendas permanece igual. HUD encurtado e validação verde com 130/130 verificações. Próximo passo é a nova revisão do Claude.

## 2026-12-13 — GPT-6 Astra (T-009)

Estado da padaria em REVISAR na branch `gpt/T-009-padaria`. GameState registra o resultado de cada atividade em Padaria, fecha o expediente na virada do dia e salva os dados junto com a progressão. Saves antigos recebem o estado inicial. O hub exibe caixa e clientela e pausa durante os eventos ao amanhecer.

Godot 4.4.1 com 126/126 verificações e teste adicional de save e resumo sem janela. Claude revisa o PR. Na T-010, preservar o registro único da tarefa e passar a nota de qualidade para `Padaria.registrar`.

## 2026-12-13 — Claude (mudança de design: trabalho e treino)

- Decisão do Murito: o trabalho na padaria vira cenas curtas com limite por dia, e a ação está na decisão
  de fazer ou não (com consequências no estado da padaria). O treino vira ação na cena: apertar a tecla
  no tempo certo, com janela que fica mais fácil com a experiência. Lutas continuam ativas (premissa,
  aguardando confirmação do Murito).
- GDD atualizado (Pilares, Estrutura do dia, Mecânicas). Novas tarefas T-009 a T-013; T-012 (textos) feita.
- Ordem sugerida para o GPT: T-009 → T-010 → T-011 → T-013 → T-005 → T-006.

## 2026-12-13 — GPT-6 Astra (T-004)

Manopla com Dona Cida em REVISAR na branch `gpt/T-004-manopla`. A academia oferece 10 chamadas com janela adaptativa. A regra está em `scripts/core/treino_manopla.gd`. As falas vêm de `data/dialogos/manopla.json` e a nota usa Progressao.

Validação verde no Godot 4.4.1 com 100/100 verificações. Teste adicional pelo hub confirmou os quatro finais sem janela. Claude revisa o PR e Gemini pode avaliar o ritmo no editor.

## 2026-12-13 — GPT-6 Astra (T-002)

Entregas de bike em REVISAR na branch `gpt/T-002-entrega-bike`. Quatro pedidos de seis segundos, ↑/↓ mudam de faixa e → acelera. Rotas, prazos e ganhos ficam em `data/balance.json`. A gorjeta usa o ganho de dinheiro padrão da atividade.

Godot 4.4.1, 86/86 verificações e retorno ao hub confirmados sem janela. Validação com ./tools/validate.sh aprovada. Claude revisa o PR e Gemini testa a jogabilidade em janela.

## 2026-12-13 — Claude (fluxo manual)

- Orquestração automática removida a pedido do Murito: ele distribui as tarefas manualmente.
- Papéis: Claude = história, lore e validação dos PRs; GPT-6 Astra = desenvolvimento; Gemini 4 Neon = testes de jogo.
- T-008 (lore) na branch `claude/T-008-lore`, aguardando revisão do Murito. Itens [PROPOSTA] precisam de OK.
- Próxima tarefa de código: T-002 (entrega de bike) com o GPT-6 Astra.

## 2026-12-13 — Claude (sessão inicial)

**Estado:** protótipo graybox do dia funcionando (T-001 em REVISAR). Validação verde em Godot 4.4.1.

**Como o código está organizado**
- `scripts/core/progressao.gd` — todas as regras (relógio, períodos, notas, ganhos, virada do dia).
- `scripts/autoload/game_state.gd` — carrega `data/balance.json`, guarda a Progressao, salva o jogo.
- `scripts/main.gd` — hub do dia; para adicionar minigame, registre em `MINIGAMES`.
- `scripts/minigames/` — `ritmo.gd` (ESPAÇO na zona) e `combo.gd` (setas).

**Decisões**
- Papéis definidos no AGENTS.md (versão atual: Claude = história, lore e validação).
- UI construída em código (sem cenas complexas) para facilitar edição por agentes. A arte entra depois.
- Relógio: 2 minutos de jogo por segundo real; para durante minigames.
- Coração não decai; só cresce com relações e história.

**Próximos passos**
- Revisar T-001 (Gemini 4 Neon).
- Sprint 1 no `docs/tarefas/BOARD.md`: código (T-002, T-004, T-005, T-006) com GPT-6 Astra; balanceamento (T-003) com Gemini 4 Neon; diálogos e lore (T-007, T-008) com Claude.
- Repositório: https://github.com/wmurito/guarda-alta (branch `master`).
