# Guarda Alta

Simulador de carreira de boxe em pixel art: a rotina do Davi entre a padaria da avó,
a Academia Estrela e as noites no bairro, rumo ao cinturão.

## Rodar o jogo

1. Instale o [Godot 4.4](https://godotengine.org/download) (versão padrão, não a .NET).
2. Abra o Godot, clique em **Importar** e escolha o `project.godot` desta pasta.
3. Aperte **F5**.

Controles do protótipo: mouse ou setas + Enter nos menus; **ESPAÇO** nos minigames de ritmo;
**setas** nos minigames de combo.

## Validar

```
./tools/validate.sh        # Linux/macOS
tools\validate.ps1         # Windows (defina $env:GODOT com o caminho do Godot *_console.exe)
```

## Trabalhando com agentes de IA

Os agentes trabalham sozinhos via GitHub Actions: veja [`docs/agentes/ORQUESTRACAO.md`](docs/agentes/ORQUESTRACAO.md).


- Regras para todos os agentes: [`AGENTS.md`](AGENTS.md) (lido por Codex e Antigravity).
- Claude (história, lore e orquestração): [`CLAUDE.md`](CLAUDE.md) + comandos em `.claude/commands/`.
- Gemini 4 Neon no Antigravity (testes e validação): [`GEMINI.md`](GEMINI.md) + workflows em `.agents/workflows/`.
- GPT-6 Astra (desenvolvimento): [`docs/agentes/GPT.md`](docs/agentes/GPT.md).
- Quadro de tarefas: [`docs/tarefas/BOARD.md`](docs/tarefas/BOARD.md).
- Estado atual: [`docs/HANDOFF.md`](docs/HANDOFF.md).
- Design do jogo: [`docs/GDD.md`](docs/GDD.md).
