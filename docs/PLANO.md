# Guarda Alta — Plano de criação por etapas

O jogo é feito em **etapas grandes**. Dentro de uma etapa, o Claude e o GPT trabalham sozinhos (no Orca), sem
esperar aprovação do Murito a cada PR. O Murito valida **no fim de cada etapa**, jogando a build e assistindo
ao vídeo da etapa. Fluxo detalhado em `AGENTS.md` ("Fluxo por etapas") e `docs/agentes/ORCA.md`.

| Etapa | Nome | Resultado que o Murito valida | Status |
| --- | --- | --- | --- |
| 1 | Academia completa e viva | A academia em 3/4 como na referência: todo mundo animado, andando, conversando, saco reagindo, som | VALIDAR ([relatório](etapas/ETAPA-1.md)) |
| 2 | Arco 1 jogável do começo ao fim | Do dia 1 às 4h até a luta contra o Jaguar e o epílogo, sem atalhos de depuração | A FAZER |
| 3 | O bairro inteiro em 3/4 | Padaria, casa, praça, escadaria, oficina e quadra na vista 3/4, vivos | A FAZER |
| 4 | Acabamento e demo pública | Menu, opções, saves, tutorial, música, balanceamento, build Windows e página de divulgação | A FAZER |
| 5 | Arco 2: Copa da Quebrada | História, lutas e personagens novos (Caio "Relâmpago") | A FAZER |

---

## Etapa 1 — Academia completa e viva

**Meta:** a academia é a vitrine do jogo. Tudo que se vê nela se mexe, reage e soa como uma academia de bairro.

| Tarefa | Quem | Entrega |
| --- | --- | --- |
| [T-024](tarefas/T-024.md) | Claude | Conversas curtas do elenco (`data/dialogos/conversas.json`) — **feita** |
| [T-027](tarefas/T-027.md) | GPT | Arte nova limpa e integrada: Davi parado e socando o saco, elenco andando, Tuta sentado — **feita** |
| [T-028](tarefas/T-028.md) | GPT | Conversas ao clicar no elenco, saco que reage ao soco, poeira e tremida — **feita** |
| [T-029](tarefas/T-029.md) | GPT | Som: efeitos (soco, corda, marreta, passos, sino) e trilha da academia — **feita** |
| E1-FIM | Claude | Relatório da etapa + vídeo de 30 s da academia + lista do que o Murito precisa gerar para a Etapa 3 — **feito** ([ETAPA-1](etapas/ETAPA-1.md)) |

**Pronto quando:** as 4 tarefas estão na `master`, a validação passa, e o vídeo da etapa mostra a academia
sem nenhum personagem "teleportando" ou parado o tempo todo.

## Etapa 2 — Arco 1 jogável do começo ao fim

**Meta:** jogar a história do Arco 1 inteira, na ordem, com as escolhas valendo.

| Tarefa | Quem | Entrega |
| --- | --- | --- |
| [T-040](tarefas/T-040.md) | GPT | Liberar os canais de som ao sair do jogo (achado da revisão da T-029) |
| T-018 | GPT | Calendário da história (gatilhos por dia, hora, local e marca; eventos obrigatórios pelo mapa) |
| T-019 | GPT | Luta-tutorial na Noite de Lutas e luta oficial contra o Jaguar |
| T-030 | Claude | Revisão de texto de todas as cenas jogando de verdade; ajustes de ritmo e falas |
| T-031 | GPT | Diálogos encenados nos locais em 3/4 (atores no lugar, câmera simples) |
| E2-FIM | Claude | Relatório + vídeo do Arco 1 inteiro acelerado + roteiro de teste para o Gemini |

**Arte pedida ao Murito no início da etapa (um lote só):** Jaguar em 3/4 (parado, andando, golpes, levando
golpe, caindo) e o apresentador. Prompts prontos em `docs/arte/prompts-34.md`.

## Etapa 3 — O bairro inteiro em 3/4

**Meta:** todos os locais com o mesmo nível de vida da academia.

| Tarefa | Quem | Entrega |
| --- | --- | --- |
| T-032 | Claude | Prompts dos 6 cenários e das animações do elenco fora da academia (Vó, Lívia, clientes) |
| T-033 | GPT | Padaria em 3/4 com as tarefas de trabalho na cena (sovar, balcão, entregas saindo pela porta) |
| T-034 | GPT | Casa, praça, escadaria, oficina e quadra em 3/4 com rotinas |
| T-035 | Claude | Falas de ambiente e conversas de cada local; ajuste da lore dos lugares |
| E3-FIM | Claude | Relatório + trailer v3 com o bairro inteiro |

**Arte pedida ao Murito no início da etapa (um lote só):** os 6 cenários e as animações da Vó, da Lívia e de
2 clientes.

## Etapa 4 — Acabamento e demo pública

| Tarefa | Quem | Entrega |
| --- | --- | --- |
| T-003 | Gemini | Balanceamento jogando 25 dias |
| T-036 | GPT | Menu inicial, opções (volume, tela cheia, idioma), 3 slots de save, pausa |
| T-037 | GPT | Tutorial leve dentro da história; textos de ajuda |
| T-038 | GPT | Script de exportação local da build Windows (Godot na máquina do Murito); ícone e nome do executável |
| T-039 | Claude | Textos da página da loja/itch.io, descrição, capturas e trailer final |
| E4-FIM | Claude | Relatório + build da demo |

## Etapa 5 — Arco 2: Copa da Quebrada

O Claude escreve o Arco 2 completo (cenas, diálogos, lutas, a história do Caio) no início da etapa; o Murito
aprova o enredo antes do desenvolvimento, porque é mudança de história. Depois segue o mesmo modelo.

---

## Relatório de fim de etapa (o que o Murito recebe)

1. O que entrou, em uma tela (lista curta + capturas).
2. Vídeo de 30 a 60 s jogando a etapa.
3. Como testar: comando ou build, e o caminho para chegar no que mudou.
4. Decisões que o Claude e o GPT tomaram sozinhos (para o Murito confirmar ou desfazer).
5. O que vem na próxima etapa e a arte que o Murito precisa gerar (prompts prontos).
