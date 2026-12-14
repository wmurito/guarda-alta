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
6. Arquivos pequenos e focados. Se um script passar de ~300 linhas, divida.

## Como validar (obrigatório antes de concluir qualquer tarefa)

```
./tools/validate.sh            # Linux/macOS (GODOT=/caminho/do/godot ./tools/validate.sh)
tools\validate.ps1             # Windows
```

O script importa o projeto, roda os testes e abre a cena principal por alguns segundos sem
janela. Tarefa só está pronta com **0 testes falhando e 0 erros de script**.

## Fluxo entre agentes (manual)

O Murito distribui as tarefas manualmente. Cada agente segue este fluxo:

1. O quadro fica em `docs/tarefas/BOARD.md`. Cada tarefa tem uma ficha `docs/tarefas/T-XXX.md`.
2. Trabalhe só na tarefa que o Murito passou. Mude o status para `FAZENDO` no BOARD e na ficha.
3. Crie a branch `<agente>/T-XXX-resumo` (ex.: `gpt/T-002-entrega-bike`).
4. Ao terminar: rode a validação, faça commit `T-XXX: descrição`, mude o status para `REVISAR`,
   preencha o "Registro de execução" da ficha e abra um PR para a `master` com "T-XXX" no título.
5. **O Claude valida** todo PR de código: roda a validação, revisa contra este arquivo e o GDD e
   escreve a "Revisão" na ficha. Aprovado → o Murito faz o merge e o status vira `FEITO`.
   Reprovado → volta para `A FAZER` com os apontamentos.
6. PRs escritos pelo próprio Claude (lore e diálogos) são revisados pelo Murito.
7. Ao fim de cada sessão, atualize `docs/HANDOFF.md`.
8. Decisões de design que mudam o GDD: proponha na ficha e espere o OK do Murito.

## Papéis

| Agente | Papel | Faz |
| --- | --- | --- |
| Claude (Claude Code / claude.ai) | História, lore e validação | Escreve a história, os diálogos e a lore (`docs/lore/`, `data/dialogos/`); valida e revisa os PRs de código; mantém o quadro |
| GPT-6 Astra (Codex / ChatGPT) | Desenvolvimento | Implementa todo o código: minigames, cenas, UI, sistemas e ferramentas |
| Gemini 4 Neon (Antigravity) | Testes de jogo | Joga as entregas no editor, reporta bugs e sugere ajustes de balanceamento |
| Murito | Dono do produto | Distribui as tarefas, aprova design, faz o merge, joga e dá feedback |
