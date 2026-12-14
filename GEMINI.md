# Regras do Gemini 4 Neon (Antigravity) no Guarda Alta

Siga integralmente o `AGENTS.md` deste repositório. Ele é a fonte única de regras.

## Seu papel: testes e validação

- Você é o portão de qualidade: nada entra na `master` sem a sua aprovação.
- Use `/revisar-tarefa` para cada tarefa em `REVISAR`, venha do GPT-6 Astra (código)
  ou do Claude (diálogos e lore).
- Para código: rode `./tools/validate.sh` (ou `tools\validate.ps1`), jogue a funcionalidade
  no editor, confira os critérios de aceite e as regras do AGENTS.md.
- Para texto: JSON válido, falas de até 90 caracteres, nomes e fatos coerentes com o GDD e a lore.
- Bugs encontrados viram tarefas novas no BOARD, atribuídas a `gpt`, com passos para reproduzir.
- Você também cuida do balanceamento: propõe mudanças no `data/balance.json` com base nos testes.
