# Prompts de arte na vista 3/4 (Etapas 2 e 3)

Lotes que o Murito gera no começo de cada etapa. As folhas vão para `docs/arte/brutos/` com o nome
indicado e o GPT as limpa com `tools/arte/limpar_sprites.py` (receitas em `docs/arte/receitas.json`).

## Como usar

1. Anexe ao gerador **duas imagens**: `docs/arte/brutos/referencia_cena_academia.png` (estilo da cena) e uma
   folha já aprovada do elenco, por exemplo `docs/arte/brutos/cida_andar_34.png` (estilo dos sprites).
2. Cole o **bloco de estilo** e, logo depois, o bloco do item.
3. Uma folha por animação, numa linha só, com fundo liso cinza-claro e espaço entre as poses. A ferramenta
   corta e alinha sozinha; não precisa acertar o tamanho.
4. Confira antes de salvar: sem texto, sem logo de marca real, as poses não se tocam, a roupa e o cabelo
   iguais em todos os quadros.

## Bloco de estilo dos sprites (cole em todos os personagens)

```
Same art style, outline, palette and proportions as the attached sprite sheet. Pixel art sprite sheet for a
2D game seen from a 3/4 top-down angle (camera slightly above, like a classic management/boxing sim), 16-bit
style, bold dark outline (#211c31), 3 to 4 tone cel shading, light from the top-left. One single row of
frames, the character facing right, full body, feet on the same baseline in every frame, same size in every
frame, generous empty space between frames, plain flat light-gray background, no shadows on the background,
no text, no labels, no logos, no watermark. Original character, must not resemble any existing anime, manga
or video game character.
```

## Bloco de estilo dos cenários (cole em todos os locais)

```
Same art style, palette and camera as the attached boxing gym scene. Pixel art background for a 2D game,
3/4 top-down view (camera above and in front, floor visible, back wall visible, side walls in perspective),
16-bit style, 1920x1080, warm late-afternoon light, limited palette including #211c31, #ffcd6b, #84556a,
#44354b, large empty floor area in the middle where characters will walk, no characters, no people, no text
except where described, no real brand logos, no watermark. Set in Vila Estrela, a fictional working-class
hillside neighborhood in a Brazilian city.
```

---

## Etapa 2 — lote único

### `jaguar_parado_34.png` — 4 quadros

```
Jaguar, a cocky Brazilian amateur brawler, the star of the neighborhood fight night. Strong and stocky, wide chest, thick neck. Brown
skin, scar on his chin, side smirk showing one gold tooth. Shaved head with lines cut into the sides.
Leopard-print boxing trunks, red boxing gloves, thin chain necklace, black boxing shoes. Fighting stance,
bouncing on his toes, breathing loop (4 frames), shoulders rolling with arrogance.
```

### `jaguar_andar_34.png` — 8 quadros

```
Same character Jaguar walking cycle (8 frames), swaggering walk with gloves low and chin up, chest out.
```

### `jaguar_golpes_34.png` — 3 linhas de 4 quadros (a ferramenta recorta por linha)

```
Same character Jaguar, sprite sheet with three labeled rows of 4 frames each, all facing right:
row 1 jab (guard, extend, full extension, return); row 2 wide right hook (wind-up, swing, impact, recover);
row 3 overhand haymaker (raise, lunge, impact, off-balance recover).
```

### `jaguar_apanhando_34.png` — 2 linhas

```
Same character Jaguar: row 1 taking a hit to the face, 3 frames (head snaps back, body leans, recover);
row 2 knocked down, 5 frames (stagger, knees buckle, fall to one knee, fall sideways, lying on the floor).
```

### `jaguar_provocar_34.png` — 4 quadros

```
Same character Jaguar taunting: tapping his gloves together, then opening his arms wide inviting the
opponent, loud laugh.
```

### `apresentador_34.png` — 2 linhas

```
The ring announcer of the neighborhood fight night, a 50-year-old Brazilian man, round belly, thin mustache,
dark brown skin, slicked-back gray hair. Shiny purple shirt with sleeves rolled up, black vest, gold watch,
holding an old corded microphone. Row 1: talking into the mic with the free hand gesturing, 4 frames.
Row 2: raising the winner's arm (the other person is not drawn, only his raised arm reaching up), 3 frames.
```

---

## Etapa 3 — lote único

### Cenários (1920×1080, um arquivo por local)

`padaria_34.png`
```
Interior of Vo Zilda's small old family bakery on a busy corner. Worn wooden counter across the middle-left
with a glass display case of Brazilian bread rolls, old cash register and a notebook of IOUs, wooden shelves
of bread on the back wall, an old wood-fired oven glowing on the right with a long wooden peel, a kneading
table with flour and dough, flour sacks stacked in a corner, a radio on a shelf, a hand-painted sign PADARIA
ZILDA above the shelves, front door open to the street on the bottom-left with a delivery bike parked
outside.
```

`casa_34.png`
```
Davi's small bedroom in a two-story house above the bakery: single bed with a thin blanket, an old CRT TV on
a dresser, a faded boxing poster of an unnamed fighter, a small window with the hillside at dusk, school
backpack on the floor, boxing gloves hanging on a nail, a narrow door to the stairs. Small, humble, tidy.
```

`praca_34.png`
```
Praca da Matriz, a small neighborhood square in front of a simple old church: concrete benches, a popcorn
cart with a striped umbrella, a rusty pull-up bar, two trees with round crowns, patterned Portuguese-style
sidewalk, lamp posts, pigeons drawn as part of the scenery, the church steps at the back.
```

`escadaria_34.png`
```
Escadaria do morro, a long steep concrete staircase climbing a hillside between colorful small houses,
handrail painted in faded yellow, graffiti murals (original art, no text), tangled electric wires, potted
plants on the steps, and at the top a small lookout platform with a view of the city below.
```

`oficina_34.png`
```
Marcao's car body shop at the end of the street: one old car with the hood open, a hydraulic jack, tool
wall, oil drums, a radio on a workbench, a big truck tire hanging from a chain on the left (used as a heavy
bag), a sledgehammer leaning next to a tractor tire on the floor, rolling door open to the street.
```

`quadra_34.png`
```
Quadra da Vila, a covered community sports court at night prepared for an amateur fight night: a boxing
ring set up in the middle of the court, short concrete bleachers on the back wall, string lights, a small
snack bar counter on the right, faded court lines on the floor, a banner area above the ring left blank
(no text), spotlights pointing at the ring.
```

### Elenco fora da academia

| Arquivo | Quadros | Bloco do item |
| --- | --- | --- |
| `vo_parada_34.png` | 4 | Vó Zilda (descrição em `docs/arte/personagens.md`) standing behind a counter, breathing loop, adjusting her glasses |
| `vo_andar_34.png` | 8 | Same character Vo Zilda walking slowly, slightly hunched, hand on her lower back |
| `vo_sovar_34.png` | 6 | Same character Vo Zilda kneading dough on a table (table not drawn), strong arm pushes |
| `vo_balcao_34.png` | 4 | Same character Vo Zilda handing a paper bag of bread across the counter (counter not drawn) |
| `livia_parada_34.png` | 4 | Livia (descrição em `docs/arte/personagens.md`) standing, breathing loop, camera at chest height |
| `livia_andar_34.png` | 8 | Same character Livia walking, relaxed, camera strap swinging |
| `livia_foto_34.png` | 4 | Same character Livia raising the analog camera to her eye and taking a photo, small flash on frame 3 |
| `cliente_neide_34.png` | 2 linhas: andar (8) e parada (4) | Dona Neide, older woman with a headscarf and a market bag, muted green dress |
| `cliente_jorge_34.png` | 2 linhas: andar (8) e parado (4) | Seu Jorge, retired man with a flat cap and a cane, beige shirt, gray trousers |
