# Guarda Alta — Trailer v2 (30 s)

Trailer com a academia em vista 3/4 e o elenco animado (animações limpas da T-025). Lê a arte direto do jogo
(`assets/`, `data/arte.json`), então melhora sozinho quando a arte melhorar. Vídeo em 1920×1080, 30 fps, com
trilha chiptune gerada pelo script.

| Tempo | Bloco | Na tela | Som |
| --- | --- | --- | --- |
| 0,0–2,5 | Relógio | **04:00** piscando. "Davi acorda antes do sol." | Despertador |
| 2,5–6,5 | Mapa da Vila Estrela | **VILA ESTRELA**, os lugares aparecendo, "Um bairro. Uma padaria. Um sonho." A câmera mergulha na academia | Baixo suave e arpejo |
| 6,5–13,0 | Academia (plano geral) | Davi entra pelo portão e começa a sombra; Bia e Tuta no ringue, Marcão no pneu, aluno na corda. "Guarda alta!", "Ai!". **ACADEMIA ESTRELA** | Batida leve |
| 13,0–20,0 | Montagem (6 cortes em close) | Dona Cida, Bia, Tuta, Marcão, Davi na corda, Davi na sombra, com faixa de nome e frase | Batida cheia, "vupt" a cada corte |
| 20,0–24,5 | Tensão | Academia em vermelho: **25 dias.** / **Primeira luta.** Clarão e Davi em close com linhas de velocidade: **Guarda alta.** | Coração, subida, pancada e batida rápida |
| 24,5–30,0 | Logo | **GUARDA ALTA**, "Bate. Levanta. Cresce.", **EM BREVE** | Pancada final e acorde |

## Como gerar

```
pip install pillow numpy opencv-python   # e ffmpeg
python3 marketing/trailer_v2/gerar_trailer_v2.py
python3 marketing/trailer_v2/gerar_trailer_v2.py --quadros 8.0,15.9,27.5   # conferir momentos
```

Saída em `marketing/trailer_v2/saida/` (fora do git). Textos e tempos ficam nos blocos `b_*`, na lista `CORTES`
e na lista `ROTEIRO` do script.

## Quando houver mais arte

- Davi socando o saco (prompt 1): trocar o close final da montagem por ele, com o saco balançando.
- Locais em 3/4 (padaria, praça): um corte de cada no bloco do mapa.
- Jaguar em 3/4: entra no bloco de tensão, no lugar do "Primeira luta."
