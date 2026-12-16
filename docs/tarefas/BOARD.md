# Quadro de tarefas — Sprint 1: "Um dia jogável"

Meta do sprint: um dia completo jogável em graybox (padaria → academia 18h → noite),
divertido o bastante para justificar a arte.

Papéis: `claude` = história, lore e validação · `gpt` = desenvolvimento (GPT-6 Astra) · `gemini` = testes de jogo (Gemini 4 Neon)

Status possíveis: `A FAZER` · `FAZENDO` · `REVISAR` · `FEITO`

| Tarefa | Título | Papel | Depende de | Status |
| --- | --- | --- | --- | --- |
| [T-001](T-001.md) | Protótipo graybox do dia (base) | claude | — | FEITO |
| [T-002](T-002.md) | Minigame de entrega de bike | gpt | T-001 | FEITO |
| [T-003](T-003.md) | Balanceamento inicial do balance.json | gemini | T-001 | A FAZER |
| [T-004](T-004.md) | Minigame de manopla com a Dona Cida | gpt | T-001 | FEITO |
| [T-005](T-005.md) | Plano do dia da Dona Cida e bônus de constância | gpt | T-001 | FEITO |
| [T-006](T-006.md) | Sparring simplificado | gpt | T-011 | FEITO |
| [T-007](T-007.md) | Diálogos do Arco 1 (movida para o Sprint 2) | claude | — | FEITO |
| [T-008](T-008.md) | Bíblia da lore: mundo, bairro, personagens e linha do tempo | claude | — | FEITO |
| [T-009](T-009.md) | Estado da padaria e consequências | gpt | — | FEITO |
| [T-010](T-010.md) | Trabalho na padaria vira cenas com limite por dia | gpt | T-009 | FEITO |
| [T-011](T-011.md) | Treino com golpes no tempo certo (saco e corda) | gpt | — | FEITO |
| [T-012](T-012.md) | Textos das cenas de trabalho e dos eventos da padaria | claude | — | FEITO |
| [T-013](T-013.md) | Manopla no formato de golpes no tempo certo | gpt | T-011 | FEITO |
| [T-014](T-014.md) | Preparar o jogo para receber a arte (sprites animados) | gpt | — | FEITO |
| [T-015](T-015.md) | Cenários como imagens (ambientação) | gpt | T-014 | FEITO |
| [T-016](T-016.md) | Vagas de sprite para o resto do elenco | gpt | T-014 | FEITO |


## Sprint 2 — "A história acontece"

| Tarefa | Título | Papel | Depende de | Status |
| --- | --- | --- | --- | --- |
| [T-007](T-007.md) | Diálogos do Arco 1 | claude | — | FEITO |
| [T-017](T-017.md) | Sistema de diálogo | gpt | T-007 | FEITO |
| [T-018](T-018.md) | Calendário da história | gpt | T-017 | A FAZER |
| [T-019](T-019.md) | Primeira luta oficial: Davi vs. Jaguar | gpt | T-006, T-017, T-018 | A FAZER |
| [T-003](T-003.md) | Balanceamento (jogar 21 dias e ajustar) | gemini | — | A FAZER |

Ordem sugerida para o GPT: T-017 → (Sprint 3) → T-018 → T-019.

## Sprint 3 — "Formato Punch Club"

Meta: o jogo deixa de ser um menu sobre uma imagem e vira locais do bairro vistos de lado. O Davi anda até
onde o jogador clica, usa os objetos (que abrem os minigames) e viaja pelo mapa da Vila Estrela.
Vem antes da T-018, porque o calendário passa a levar o jogador a locais.

| Tarefa | Título | Papel | Depende de | Status |
| --- | --- | --- | --- | --- |
| [T-020](T-020.md) | Locais exploráveis: o Davi anda até onde o jogador clica | gpt | T-015, T-017 | FEITO |
| [T-021](T-021.md) | Mapa da Vila Estrela | gpt | T-020 | FEITO |
| [T-022](T-022.md) | HUD no estilo Punch Club | gpt | T-020 | FEITO |
| [T-023](T-023.md) | Arte: Davi andando e mapa do bairro | claude + Murito | — | FEITO |
| [T-024](T-024.md) | Conversas curtas dos personagens nos locais | claude | T-017 | FEITO |

Ordem sugerida para o GPT: T-020 → T-021 → T-022 → T-018 → T-019.

## Sprint 4 — "Vista 3/4 e cena viva"

Meta: a academia vira o primeiro local na vista 3/4 de cima, com o elenco treinando e reagindo. Antes, uma
ferramenta que limpa as folhas geradas por IA (sem marca de recorte, mesma escala e paleta por personagem).

| Tarefa | Título | Papel | Depende de | Status |
| --- | --- | --- | --- | --- |
| [T-025](T-025.md) | Ferramenta de limpeza das folhas de sprite | gpt | — | FEITO |
| [T-026](T-026.md) | Academia em vista 3/4: chão, ordem de desenho e rotinas | gpt | T-020, T-025 | FEITO |

Ordem sugerida para o GPT: T-022 → T-025 → T-026 → T-018 → T-019.

## Etapa 1 — "Academia completa e viva" (plano em `docs/PLANO.md`)

Daqui em diante o trabalho segue as etapas do plano. Dentro de cada etapa, o Claude revisa e faz o merge,
e o Murito valida no fim.

| Tarefa | Título | Papel | Depende de | Status |
| --- | --- | --- | --- | --- |
| [T-024](T-024.md) | Conversas curtas do elenco | claude | T-017 | FEITO |
| [T-027](T-027.md) | Arte nova limpa e integrada (Davi parado e no saco, elenco andando, Tuta sentado) | gpt | T-025, T-026 | FEITO |
| [T-028](T-028.md) | Conversas do elenco, saco que reage e impacto | gpt | T-026, T-024 | FEITO |
| [T-029](T-029.md) | Som da academia: efeitos e trilha | gpt | T-027, T-028 | FEITO |

Ordem para o GPT: T-027 → T-028 → T-029. As tarefas T-018 e T-019 passam para a Etapa 2.
Etapa 1 concluída em 16/12/2026; relatório em `docs/etapas/ETAPA-1.md`, aguardando o Murito.

## Etapa 2 — "Arco 1 jogável do começo ao fim" (aguarda o OK do Murito na Etapa 1)

| Tarefa | Título | Papel | Depende de | Status |
| --- | --- | --- | --- | --- |
| [T-040](T-040.md) | Liberar os canais de som ao sair do jogo | gpt | T-029 | A FAZER |

