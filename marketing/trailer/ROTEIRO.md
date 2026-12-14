# Guarda Alta — Mini trailer (30 s)

Trailer de divulgação montado só com a arte do jogo: sprites parados (respiração em 4 quadros), cenários
640×360 e textos em pixel. Vídeo final em 1920×1080, 30 fps, com trilha chiptune gerada pelo próprio script.

**Tagline:** Bate. Levanta. Cresce.

## Roteiro

| Tempo | Cena | Personagens (sprite) | Na tela | Som |
| --- | --- | --- | --- | --- |
| 0,0–2,5 | Tela preta | — | Relógio **04:00** piscando. "Vila Estrela, Pedra Alta" | Despertador |
| 2,5–7,0 | Padaria | Davi, Vó Zilda | Caixa de fala da Vó: "Esse pão aqui tem quarenta anos de bairro, Davi." Câmera aproxima devagar | Baixo e arpejo suaves, bipes da digitação |
| 7,0–9,5 | Rua (panorâmica) | Davi | Letreiro **De dia, padeiro.** | Mesma música |
| 9,5–13,5 | Quadra, noite | Davi, Jaguar | Jaguar: "Até o menino do pão tem mais coragem que vocês." Câmera fecha no Jaguar | Zumbido grave, coração, subida de ruído |
| 13,5–16,0 | Impacto | Davi (close), Jaguar, Lívia em silhueta | Clarão, tela tremendo, linhas de velocidade. **Não caiu.** Flash da câmera da Lívia | Pancada, obturador, a batida entra |
| 16,0–23,0 | Montagem (1 s por corte) | Dona Cida, Marcão, Bia, Tuta, Lívia, Davi, Caio em silhueta | Faixa com nome e frase de cada um (ver abaixo) | Batida cheia, "vupt" em cada corte |
| 23,0–26,5 | Knockdown | Davi caído, depois de pé | Contagem **8**, **9**, vozes do bairro ("Levanta, meu filho!", "Levanta, Davi!", "Guarda alta. De pé."). Clarão e **Levanta.** | Só coração e tambor; explosão no "Levanta" |
| 26,5–30,0 | Logo | — | **GUARDA ALTA**, "Bate. Levanta. Cresce.", **EM BREVE** | Pancada final e acorde |

### Cortes da montagem

| Cenário | Quem | Faixa | Frase |
| --- | --- | --- | --- |
| Academia | Dona Cida (e Davi) | A treinadora que ninguém aplaudiu | "Guarda alta." |
| Escadaria | Marcão (e Davi) | Mecânico de dia, pesado de madrugada | 212 degraus. 5h. |
| Academia | Bia | Língua afiada. Jab, mais ainda | "Garoto do pão." |
| Oficina | Tuta | O primeiro a cair. E a levantar | "Relaxa, parceiro!" |
| Praça | Lívia | Fotografa o que o bairro esquece | "Não parece medo." |
| Quarto | Davi | Entregador. Padeiro. Lutador? | 25 dias. |
| Quadra | Caio (silhueta e relâmpago) | ??? Caio "Relâmpago". Invicto. | — |

## Como gerar

```
pip install pillow numpy opencv-python   # e ffmpeg instalado
python3 marketing/trailer/gerar_trailer.py
```

O vídeo sai em `saida/guarda_alta_trailer.mp4` (a pasta `saida/` não vai para o git).
Para conferir só alguns momentos: `python3 marketing/trailer/gerar_trailer.py --quadros 5.5,14.0,29.0`.

- Textos, tempos e cortes ficam nas funções `cena_*`, na lista `MONTAGEM` e na lista `ROTEIRO` do script.
- Os sprites e cenários desta pasta são cópias de `assets/`. Quando a arte do jogo mudar, copie de novo.
- Fonte: Press Start 2P (licença OFL, em `fontes/`).

## Versões para redes

- **YouTube e Steam:** o arquivo como está (16:9).
- **Reels, TikTok e Shorts:** recorte 9:16 centralizado, com o impacto (13,5 s), a contagem e o logo.
  Exemplo com 15 s: `ffmpeg -ss 13.5 -t 2.5 ...` + `-ss 23 -t 7` e `crop=608:1080`.
- Antes de publicar, troque "EM BREVE" pela loja e pelo convite para a lista de desejos.
