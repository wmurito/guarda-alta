# Como rodar o Guarda Alta no Orca

O Orca roda o Claude Code e o Codex lado a lado, cada um na sua worktree do mesmo repositório, com a
assinatura de cada um. O Murito não aprova PR por PR: valida no fim de cada etapa (`docs/PLANO.md`).

## Preparação (uma vez)

1. No Orca, adicione o repositório `wmurito/guarda-alta`.
2. Confirme que `gh auth status` está logado na máquina (o Claude faz o merge dos PRs aprovados com o `gh`).
3. Godot 4.4 instalado e `GODOT` apontando para ele (ver `tools/validate.sh`), Python 3 com
   `pip install -r tools/arte/requirements.txt`, e `ffmpeg` (vídeos de etapa).
4. Para o Murito não precisar aprovar comandos: no Claude Code, rodar em modo de aceitar edições e permitir
   `git`, `gh`, `./tools/validate.sh`, `python3` e o Godot; no Codex, modo de aprovação automática dentro da
   worktree. Nunca liberar comandos fora da pasta do projeto.

## Duas sessões

| Sessão | Agente | Worktree | Papel |
| --- | --- | --- | --- |
| Lore e revisão | Claude Code | `claude/etapa-N` | Lore, diálogos, fichas, revisão e merge dos PRs, relatório da etapa |
| Desenvolvimento | Codex (GPT-6 Astra) | uma por tarefa `gpt/T-XXX-...` | Implementa as tarefas da etapa em ordem |

## Prompt de início — Claude Code

```
Leia AGENTS.md, CLAUDE.md, docs/PLANO.md, docs/HANDOFF.md e docs/tarefas/BOARD.md.
Estamos na Etapa N do plano. Trabalhe em ciclo até a etapa acabar, sem esperar o Murito:
1) Faça as tarefas de lore/diálogo da etapa que são suas (branch claude/..., PR, merge).
2) A cada 10 minutos, verifique PRs abertos do GPT (gh pr list). Para cada um: rode ./tools/validate.sh,
   revise contra AGENTS.md, GDD e a ficha, confira a captura, escreva a Revisão na ficha.
   Aprovado: gh pr merge --merge e marque FEITO. Reprovado: comente no PR com apontamentos objetivos.
3) Quando todas as tarefas da etapa estiverem FEITO, escreva docs/etapas/ETAPA-N.md, gere o vídeo da etapa
   e pare. Mudanças de enredo ou de design vão para o relatório, não para o código.
```

## Prompt de início — Codex (GPT-6 Astra)

```
Leia AGENTS.md, docs/PLANO.md, docs/HANDOFF.md e docs/tarefas/BOARD.md. Você tem o papel gpt.
Estamos na Etapa N. Faça as tarefas gpt da etapa, na ordem do plano, sem esperar o Murito:
para cada uma, siga o "Fluxo por etapas" do AGENTS.md (branch, validação, git merge origin/master,
PR com captura da tela). Não faça merge: o Claude revisa e faz o merge.
Se o Claude comentar apontamentos num PR, corrija na mesma branch antes de seguir.
Quando não houver mais tarefas gpt A FAZER na etapa, pare e diga isso.
```
