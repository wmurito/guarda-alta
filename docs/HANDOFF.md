# HANDOFF — estado atual do projeto

Atualize este arquivo ao fim de cada sessão de qualquer agente. Mais recente no topo.

## 2026-12-13 — Claude (sessão inicial)

**Estado:** protótipo graybox do dia funcionando (T-001 em REVISAR). Validação verde em Godot 4.4.1.

**Como o código está organizado**
- `scripts/core/progressao.gd` — todas as regras (relógio, períodos, notas, ganhos, virada do dia).
- `scripts/autoload/game_state.gd` — carrega `data/balance.json`, guarda a Progressao, salva o jogo.
- `scripts/main.gd` — hub do dia; para adicionar minigame, registre em `MINIGAMES`.
- `scripts/minigames/` — `ritmo.gd` (ESPAÇO na zona) e `combo.gd` (setas).

**Decisões**
- UI construída em código (sem cenas complexas) para facilitar edição por agentes. A arte entra depois.
- Relógio: 2 minutos de jogo por segundo real; para durante minigames.
- Coração não decai; só cresce com relações e história.

**Próximos passos**
- Revisar T-001 (gemini).
- Sprint 1 no `docs/tarefas/BOARD.md`: T-002, T-004, T-006 e T-007 (gpt-6 astra), T-003 (gemini), T-005 (claude).
- Repositório: https://github.com/wmurito/guarda-alta (branch `master`).

**Pendências para o Murito**
- Definir quem é a personagem que "não sai de casa para trabalhar" (questão aberta no GDD).
