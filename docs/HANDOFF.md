# HANDOFF — estado atual do projeto

Atualize este arquivo ao fim de cada sessão de qualquer agente. Mais recente no topo.

## 2026-12-13 — Claude (orquestração automática)

- T-008 (lore) escrita na branch `claude/T-008-lore`: abrir o PR depois de ligar a automação,
  para o Gemini revisar. Itens [PROPOSTA] na lore esperam o OK do Murito.
- Orquestração pelo GitHub criada: issues + labels + workflows (ver `docs/agentes/ORQUESTRACAO.md`).
- Pendente do Murito: cadastrar secrets (`CLAUDE_CODE_OAUTH_TOKEN`, `GEMINI_API_KEY`, `AGENTES_PAT`),
  variáveis (`GEMINI_MODEL`, `ORQUESTRACAO_ATIVA=true`), configurar o ambiente do Codex e rodar
  "Configurar agentes (rodar uma vez)".

## 2026-12-13 — Claude (sessão inicial)

**Estado:** protótipo graybox do dia funcionando (T-001 em REVISAR). Validação verde em Godot 4.4.1.

**Como o código está organizado**
- `scripts/core/progressao.gd` — todas as regras (relógio, períodos, notas, ganhos, virada do dia).
- `scripts/autoload/game_state.gd` — carrega `data/balance.json`, guarda a Progressao, salva o jogo.
- `scripts/main.gd` — hub do dia; para adicionar minigame, registre em `MINIGAMES`.
- `scripts/minigames/` — `ritmo.gd` (ESPAÇO na zona) e `combo.gd` (setas).

**Decisões**
- Papéis: Claude = história, lore e orquestração; GPT-6 Astra = desenvolvimento; Gemini 4 Neon = testes e validação.
- UI construída em código (sem cenas complexas) para facilitar edição por agentes. A arte entra depois.
- Relógio: 2 minutos de jogo por segundo real; para durante minigames.
- Coração não decai; só cresce com relações e história.

**Próximos passos**
- Revisar T-001 (Gemini 4 Neon).
- Sprint 1 no `docs/tarefas/BOARD.md`: código (T-002, T-004, T-005, T-006) com GPT-6 Astra; balanceamento (T-003) com Gemini 4 Neon; diálogos e lore (T-007, T-008) com Claude.
- Repositório: https://github.com/wmurito/guarda-alta (branch `master`).

**Pendências para o Murito**
- Definir quem é a personagem que "não sai de casa para trabalhar" (questão aberta no GDD).
