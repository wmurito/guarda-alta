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
docs/tarefas/            Quadro e fichas de tarefas (orquestração entre agentes)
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
6. Arquivos pequenos e focados. Se um script passar de ~300 linhas, divida.

## Como validar (obrigatório antes de concluir qualquer tarefa)

```
./tools/validate.sh            # Linux/macOS (GODOT=/caminho/do/godot ./tools/validate.sh)
tools\validate.ps1             # Windows
```

O script importa o projeto, roda os testes e abre a cena principal por alguns segundos sem
janela. Tarefa só está pronta com **0 testes falhando e 0 erros de script**.

## Fluxo entre agentes (orquestração)

O fluxo é **automático**, pelo GitHub (detalhes em `docs/agentes/ORQUESTRACAO.md`):

1. O quadro oficial são as **issues** com labels `agente:*` e `status:*`. O `docs/tarefas/BOARD.md`
   é um espelho mantido pelo orquestrador.
2. O Claude (orquestrador) despacha uma tarefa por agente com o label `despachar:<agente>`.
3. Cada agente trabalha numa branch `<agente>/issue-N` e abre um PR para a `master` com
   `Closes #N` na descrição, explicando o que fez, como testou e o que ficou pendente.
4. Todo PR passa por `tools/validate.sh` e pela revisão do Gemini 4 Neon. Aprovado → merge automático.
   Reprovado → o autor corrige na mesma branch (até 3 rodadas; depois, label `precisa-murito`).
5. **Quem revisa é sempre um agente diferente de quem fez.** PRs do próprio Gemini esperam o Murito.
6. O orquestrador atualiza `docs/HANDOFF.md` a cada ciclo.
7. Nunca dois agentes na mesma tarefa ou nos mesmos arquivos ao mesmo tempo.
8. Decisões de design que mudam o GDD: proponha no PR ou na issue, com label `precisa-murito`.
9. Nunca mexa em issues ou PRs com `precisa-murito` sem instrução do Murito.

Trabalho manual (fora da automação) segue as mesmas regras: issue, branch, validação, PR.

## Papéis

| Agente | Papel | Faz |
| --- | --- | --- |
| Claude (Claude Code / claude.ai) | História, lore e orquestração | Escreve a história, os diálogos e a lore (`docs/lore/`, `data/dialogos/`); quebra o GDD em tarefas e mantém o quadro |
| GPT-6 Astra (Codex / ChatGPT) | Desenvolvimento | Implementa todo o código: minigames, cenas, UI, sistemas e ferramentas |
| Gemini 4 Neon (Antigravity) | Testes e validação | Joga e testa no editor, roda a validação, revisa e aprova as entregas, aponta bugs e problemas de balanceamento |
| Murito | Dono do produto | Prioriza o quadro, aprova design, joga e dá feedback |

### Fluxo padrão de uma tarefa

1. **Claude** cria a ficha (e, se houver texto, entrega os diálogos/lore em `data/dialogos/` ou `docs/lore/`).
2. **GPT-6 Astra** implementa na branch `gpt/T-XXX-resumo` e marca `REVISAR`.
3. **Gemini 4 Neon** testa, valida e aprova (merge na `master`) ou devolve com apontamentos.
4. Tarefas de texto do Claude também são validadas pelo Gemini (JSON válido, falas cabem na caixa, coerência com o GDD).
