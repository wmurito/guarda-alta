# Etapa 1 — Academia completa e viva

**Status:** pronta para o Murito validar · 16/12/2026
**Vídeo:** [etapa1.mp4](etapa1.mp4) (35 s, 1280×720, com som, gravado do jogo de verdade, 3,7 MB)

## 1. O que entrou

| Tarefa | PR | O que muda na tela |
| --- | --- | --- |
| T-024 | #28 | Conversas curtas do elenco por momento da história (`data/dialogos/conversas.json`) |
| T-027 | #29 | Davi parado respirando e socando o saco com a pose nova; Dona Cida, Bia, Tuta e Marcão **andando** entre os pontos da rotina (sem sumir e reaparecer); Tuta sentado no banco; elenco sobe e desce a escadinha do ringue |
| T-028 | #30 | Clicar na Bia, no Tuta ou no Marcão faz o Davi ir até eles e abre a conversa certa, sem repetir; sacos balançam como pêndulo a cada golpe (mais no "Perfeito"); poeira, piscada e tremida no impacto |
| T-029 | #31 → #32 | Som: soco fraco/bom/perfeito, corda, marreta, passos, luva, sino, "uff", clique; ventilador e rua que diminuem com a distância; trilha em loop que ganha uma segunda camada durante o treino |

Validação na master: **1373/1373 verificações, VALIDAÇÃO OK** (Godot 4.4.1).

| Elenco andando | Conversa | Saco no impacto |
| --- | --- | --- |
| ![](etapa1/elenco.png) | ![](etapa1/conversa.png) | ![](etapa1/saco.png) |

## 2. Vídeo

[etapa1.mp4](etapa1.mp4), sem cortes:

- 0–8 s: academia às 19h com o elenco na rotina. Dona Cida andando, Bia e Tuta no sparring, Marcão na marreta,
  ventilador e rua ao fundo.
- 8–17 s: clique no Marcão. O Davi anda até ele e a conversa abre (`conversa_marcao_1`).
- 17–35 s: clique no saco vermelho. O Davi vai até lá e faz os 10 golpes do treino com "Perfeito", "+1 Técnica",
  balanço, poeira, som do soco e a segunda camada da trilha. Em volta, o Tuta pula corda, a Bia e a Cida andam.

## 3. Como testar

- **Ver a cena roteirizada:** `godot --path . res://tools/video/gravar_etapa1.tscn` (ou abra a cena no editor e F6).
- **Jogar a academia nesse ponto da história:** abra `tools/video/gravar_etapa1.tscn` no editor, desligue
  `roteiro` no Inspetor e rode com F6. O jogo começa às 19h, com o convite da Cida aceito e `viu_c5`
  (elenco completo, Marcão incluído). Clique nas pessoas, nos sacos, na corda e no ringue.
- **Pelo jogo normal:** a academia abre das 18h às 21h depois de aceitar o convite (F3 no editor). O elenco
  completo depende de `viu_c5`, que só o calendário da Etapa 2 vai marcar.
- Regravar o vídeo: `tools/video/LEIAME.md`.

## 4. Decisões tomadas sem o Murito (confirmar ou desfazer)

1. **Soco fora do tempo no saco** (T-029, GPT): agora o Davi soca do mesmo jeito, o saco balança pouco e toca o
   som "fraco", mas não pontua. Antes, errar não mostrava golpe nenhum.
2. **Conversas alternam por sessão**: a "última conversa" de cada personagem não vai para o save. Ao reabrir o
   jogo, pode repetir a primeira.
3. **Todos os sons foram sintetizados por script** (`tools/gerar_sons.py`), sem pacote CC0. São 100% originais;
   a trilha é um loop de 8 s. Se quiser uma trilha mais rica, dá para trocar por um pacote CC0 depois.
4. **Cabelo do Davi recolorido pela ferramenta**: a limpeza troca o tom castanho por preto-azulado em todas
   as tiras 3/4 do Davi (corda, sombra, andar e saco também mudaram um pouco).
5. **Tuta sentado com 48 px** (em pé ele tem 62 px), para caber no banco com as pernas dobradas.
6. **Caminho pela escadinha do ringue**: exigi na revisão que ninguém atravesse as cordas; o elenco usa a mesma
   rota do Davi.
7. **Vídeo de etapa gravado do jogo** com um roteiro em `tools/video/` e o gravador do Godot. O ffmpeg veio do
   pacote Python `imageio-ffmpeg` (só ferramenta, não entra no jogo).

## 5. Pendências conhecidas (pequenas)

- Atrás dos sacos sobram dois pixels escuros dos ganchos; ficam escondidos pelo topo do saco.
- Se um NPC mudar de destino no meio do caminho, ele termina a rota antiga antes. Não acontece nas rotinas atuais.
- Volume só pelo `balance.json`; o menu de opções é da Etapa 4.
- Não há ffmpeg instalado no Windows; para os próximos vídeos, `winget install Gyan.FFmpeg` deixa tudo mais simples.
- **T-040 (GPT, início da Etapa 2):** fechar o jogo dentro da academia deixa os canais de som presos, e o Godot
  acusa "resources still in use". O jogador não vê nada, mas o `validate.sh` falha se o save estiver na academia.
- **Fluxo:** o GPT parou depois da revisão da T-029 (o pedido era só tirar um AVI de 21 MB do commit). Integrei o
  trabalho dele num PR meu (#32), com o mesmo código e o vídeo em MP4.

## 6. Próxima etapa e arte

**Etapa 2 — Arco 1 jogável do começo ao fim** (T-040 som ao sair, T-018 calendário, T-019 lutas, T-030 revisão de
texto, T-031 diálogos encenados). A ficha da T-040 já existe; abro as outras assim que o Murito der o OK.

**Arte para gerar agora (lote único da Etapa 2):** prompts prontos em
[`docs/arte/prompts-34.md`](../arte/prompts-34.md#etapa-2--lote-único):

- `jaguar_parado_34.png` (4), `jaguar_andar_34.png` (8), `jaguar_golpes_34.png` (3 linhas × 4),
  `jaguar_apanhando_34.png` (2 linhas), `jaguar_provocar_34.png` (4)
- `apresentador_34.png` (2 linhas)

**Já adiantado para a Etapa 3** (mesmo arquivo): os 6 cenários 3/4 (padaria, casa, praça, escadaria, oficina,
quadra) e as animações da Vó (4), da Lívia (3) e de 2 clientes. Não precisa gerar agora.

Como gerar: anexe `docs/arte/brutos/referencia_cena_academia.png` e `docs/arte/brutos/cida_andar_34.png`, cole
o bloco de estilo e o bloco do item, e salve em `docs/arte/brutos/` com o nome indicado.
