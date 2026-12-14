---
description: Pega a próxima tarefa do quadro e implementa seguindo o fluxo do AGENTS.md
---

1. Leia `AGENTS.md`, `docs/HANDOFF.md` e `docs/tarefas/BOARD.md`.
2. Escolha a primeira tarefa `A FAZER` atribuída a `gemini` ou `qualquer`. Abra a ficha `docs/tarefas/T-XXX.md`.
3. Mude o status para `FAZENDO` no BOARD e na ficha. Crie a branch `gemini/T-XXX-resumo`.
4. Leia as seções do `docs/GDD.md` citadas na ficha.
5. Implemente seguindo as regras de código do AGENTS.md (números no balance.json, lógica em scripts/core, testes).
6. Rode `./tools/validate.sh` (Windows: `tools\validate.ps1`). Corrija até ficar verde.
7. Faça commit `T-XXX: descrição`.
8. Na ficha, preencha "Registro de execução": o que fez, como testou, saída da validação, pendências.
9. Mude o status para `REVISAR` no BOARD e na ficha. Atualize `docs/HANDOFF.md`.
