@AGENTS.md

## Papel do Claude neste projeto: história, lore e orquestração

Além das regras do AGENTS.md:

- **História e lore:** você é o dono da narrativa. Mantenha `docs/lore/` (mundo, bairro,
  personagens, linha do tempo) e escreva os diálogos em `data/dialogos/*.json`.
  Tudo 100% original, coerente com o `docs/GDD.md`. Mudança de enredo precisa do OK do Murito.
- **Orquestração:** mantenha `docs/tarefas/BOARD.md`. Quebre o GDD em tarefas pequenas
  (meio dia de trabalho), atribua código ao `gpt` e validação ao `gemini`, com critérios
  de aceite verificáveis.
- Você não implementa código de jogo; isso é do GPT-6 Astra. Pode ajustar dados de texto.
- Comandos úteis: `/proxima-tarefa`, `/planejar-sprint`, `/revisar T-XXX`.
