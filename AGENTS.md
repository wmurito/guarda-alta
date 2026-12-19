# AGENTS.md — Regras do projeto Guarda Alta

Este arquivo é a fonte única de regras para TODOS os agentes de IA deste projeto
(Claude, Codex/ChatGPT com GPT-6 Astra e Antigravity com Gemini 4 Neon). Leia inteiro antes de qualquer tarefa.

## O jogo

Guarda Alta é um simulador de carreira de boxe em pixel art 2D, organizado em cenas.
O jogador vive a rotina do Davi (padaria → academia às 18h → noite livre) e cada ação
é um minigame cuja nota (S, A, B, C) multiplica os ganhos.
Documento de design completo: `docs/GDD.md`. Na dúvida sobre regra de jogo, o GDD manda.

## Stack

- **Godot 4.4** com **GDScript tipado**. NUNCA use sintaxe do Godot 3
  (`onready var`, `export var`, `yield`, `KinematicBody2D`, `connect("sinal", self, "metodo")`).
  Use `@onready`, `@export`, `await`, `CharacterBody2D`, `sinal.connect(metodo)`.
- Resolução base 640x360, pixel art, filtro `nearest`.
- Idioma do jogo e dos comentários: português do Brasil. Nomes de código: português sem acento
  (`sovar_massa`, `forca`), em snake_case para funções/variáveis e PascalCase para classes.

## Estrutura

```
data/balance.json        Todos os números de balanceamento (ganhos, tempos, notas)
scripts/core/            Lógica pura, sem nós de cena (testável em headless)
scripts/autoload/        GameState: ponte entre a lógica pura e as cenas
scripts/minigames/       Um script por minigame; todos emitem `finished(score: float)`
scripts/main.gd          Hub do dia (HUD, períodos, lista de atividades)
data/dialogos/           Diálogos do jogo em JSON (escritos pelo Claude)
docs/lore/               Bíblia da lore: mundo, personagens, linha do tempo (Claude)
scenes/                  Cenas .tscn
tests/run_tests.gd       Testes automatizados (rodam sem janela)
docs/tarefas/            Quadro e fichas de tarefas (fluxo entre agentes)
docs/HANDOFF.md          Estado atual do projeto para o próximo agente
```

## Regras de código

1. **Números de jogo ficam em `data/balance.json`**, nunca fixos no código.
2. **Lógica de regras vai em `scripts/core/`** (classes `RefCounted`, sem depender de nós).
   Cenas só desenham e leem input.
3. Todo minigame novo: script em `scripts/minigames/`, `extends Control`, emite
   `signal finished(score: float)` com score de 0.0 a 1.0, e é registrado em `scripts/main.gd`.
4. Toda regra nova em `scripts/core/` ganha pelo menos um teste em `tests/run_tests.gd`.
5. Sem dependências externas nem plugins sem aprovação registrada no `docs/HANDOFF.md`.
   Nada que gere custo (GitHub Actions, LFS, Codespaces, serviços pagos): ver `docs/CUSTOS.md`.
   Não existe CI: a validação local é obrigatória e o resultado vai colado no PR.
6. Arquivos pequenos e focados. Se um script passar de ~300 linhas, divida.

## Como validar (obrigatório antes de concluir qualquer tarefa)

```
./tools/validate.sh            # Linux/macOS (GODOT=/caminho/do/godot ./tools/validate.sh)
tools\validate.ps1             # Windows
```

O script importa o projeto, roda os testes e abre a cena principal por alguns segundos sem
janela. Tarefa só está pronta com **0 testes falhando e 0 erros de script**.

## Fluxo por etapas (Orca)

O trabalho segue `docs/PLANO.md`, em etapas grandes. O Claude e o GPT rodam juntos no Orca, cada um na sua
worktree. **Dentro de uma etapa não se espera o Murito**: ele valida no fim de cada etapa.

1. O quadro fica em `docs/tarefas/BOARD.md`; cada tarefa tem uma ficha `docs/tarefas/T-XXX.md`.
   O Claude abre as fichas da etapa antes de ela começar.
2. **GPT:** pega a próxima tarefa `A FAZER` da etapa atual (na ordem do plano), muda para `FAZENDO`, cria a
   branch `gpt/T-XXX-resumo`, implementa, roda a validação, faz `git fetch` + `git merge origin/master`,
   commit `T-XXX: descrição`, status `REVISAR`, preenche o "Registro de execução" e abre o PR com "T-XXX" no
   título. Em seguida já pode começar a próxima tarefa da etapa que não dependa da anterior.
3. **Claude:** revisa cada PR do GPT (validação, este arquivo, o GDD, critérios de aceite, captura da tela)
   e escreve a "Revisão" na ficha.
   - Aprovado → o Claude faz o merge (`gh pr merge --merge`) e marca `FEITO`.
   - Reprovado → comenta no PR com apontamentos objetivos; o GPT corrige na mesma branch.
4. **Lore e diálogos:** o Claude escreve e faz o merge do que é dele, desde que siga o enredo aprovado no GDD.
   Mudança de enredo, de personagem ou de regra de jogo vai para o relatório de fim de etapa e espera o Murito.
5. **Fim de etapa:** o Claude escreve `docs/etapas/ETAPA-N.md` com o relatório (formato em `docs/PLANO.md`),
   gera o vídeo da etapa e avisa o Murito. A etapa seguinte só começa com o OK do Murito.
6. **Arte:** o Claude manda ao Murito, no começo da etapa, um lote único de prompts. As folhas geradas vão para
   `docs/arte/brutos/` e o GPT as limpa com `tools/arte/limpar_sprites.py`.
7. Ao fim de cada sessão, atualize `docs/HANDOFF.md`.
8. Ninguém faz push direto na `master`; tudo passa por PR, mesmo os do Claude.

## Papéis

| Agente | Papel | Faz |
| --- | --- | --- |
| Claude (Claude Code no Orca / claude.ai) | História, lore, validação e plano | Escreve a história, os diálogos e a lore (`docs/lore/`, `data/dialogos/`); revisa e faz o merge dos PRs aprovados; mantém o plano, o quadro e os relatórios de etapa |
| GPT-6 Astra (Codex / ChatGPT) | Desenvolvimento | Implementa todo o código: minigames, cenas, UI, sistemas e ferramentas |
| Gemini 4 Neon (Antigravity) | Testes de jogo | Joga as entregas no editor, reporta bugs e sugere ajustes de balanceamento |
| Murito | Dono do produto | Aprova o plano e cada etapa no fim, gera a arte em lote, aprova mudanças de enredo e de design |
