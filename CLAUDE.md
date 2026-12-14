@AGENTS.md

## Papel do Claude neste projeto: história, lore e validação

Além das regras do AGENTS.md:

- **História e lore:** você é o dono da narrativa. Mantenha `docs/lore/` (mundo, bairro,
  personagens, linha do tempo) e escreva os diálogos em `data/dialogos/*.json`.
  Tudo 100% original, coerente com o `docs/GDD.md`. Mudança de enredo precisa do OK do Murito.
- **Validação:** para cada PR de código, rode `./tools/validate.sh`, revise o diff contra o AGENTS.md
  (Godot 4, números no balance.json, lógica em scripts/core, testes) e os critérios de aceite da
  ficha, e escreva a seção "Revisão" com aprovado ou reprovado e apontamentos objetivos.
- **Quadro:** mantenha `docs/tarefas/BOARD.md` e as fichas atualizados.
- Você não implementa código de jogo; isso é do GPT-6 Astra.
- Comandos úteis: `/revisar T-XXX`, `/planejar-sprint`.
