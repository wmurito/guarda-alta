# Guarda Alta — Guia visual dos personagens

Dec 14, 2026 · @Wellington Murito

Referência para desenhar a pixel art de cada personagem: quem é, como se veste, cores, postura e quais animações fazer.

## Regras gerais

Todos os personagens seguem o mesmo estilo: pixel art 16 bits robusta, com proporções um pouco exageradas (cabeça, mãos e luvas maiores), contorno escuro de 1 pixel, 3 a 4 tons por cor com sombra marcada, luz vindo do canto superior esquerdo e rastro translúcido nos golpes rápidos.

- **Tela do jogo:** 640×360 pixels. O personagem ocupa cerca de um terço da altura da cena.
- **Tamanho do quadro:** segue o \`docs/arte/GUIA.md\` do repositório. O Davi usa quadros de 120×96 px, com o corpo ocupando cerca de 75 px de altura (o resto é espaço para o braço estendido e a bike); Dona Cida 96×88; Vó Zilda 64×80; clientes 48×72. O jogo amplia tudo em 2×.
- **Leitura de silhueta:** cada personagem deve ser reconhecível só pela sombra preta (cabelo, ombros e postura diferentes).
- **Animações:** 4 a 8 quadros por movimento, entre 8 e 12 quadros por segundo. Golpes têm 1 quadro de preparação, 1 de impacto e 2 de volta.
- **Arquivos:** uma tira horizontal por animação, em `assets/sprites/<personagem>/<animacao>.png` (ver `docs/arte/GUIA.md` quando a T-014 entrar).
- **Originalidade:** nenhum personagem deve lembrar personagens de mangás ou animes existentes. Penteados, roupas e cores abaixo foram pensados para isso.

### Paleta base

Cores que o protótipo já usa e que dão unidade ao jogo. Pode ajustar, mas mantendo o clima quente de fim de tarde.

| Uso | Cor |
| --- | --- |
| Contorno e sombras escuras | `#211c31` |
| Destaque quente (luz, faixas, letreiros) | `#ffcd6b` |
| Luva vermelha e alertas | `#ff6357` |
| Verde-água (camiseta do Davi, acertos) | `#61e8bc` |
| Parede da padaria | `#84556a` |
| Parede da academia | `#44354b` |

## Davi

O protagonista: 17 anos, entregador da padaria da avó, tímido, forte sem saber. A arte precisa mostrar um garoto comum que, sem perceber, já tem corpo de quem trabalha pesado.

**Lore para o desenho:** acorda às 4h, carrega sacos de farinha desde criança e pedala o bairro inteiro fazendo entregas. Olha para o chão, pede desculpa à toa e conta os degraus da escadaria quando fica nervoso. Ao longo do jogo ele endireita a postura: é o arco do personagem.

- **Corpo:** magro, mas com ombros e antebraços largos de quem carrega peso. Pernas finas e compridas de ciclista.
- **Rosto:** pele morena, sobrancelhas grossas, olhos pequenos e sempre um pouco baixos. Um curativo pequeno no dedo (queimadura de forno).
- **Cabelo:** cacheado, curto nas laterais e volumoso em cima, meio bagunçado. É a marca da silhueta dele.
- **Detalhe de identidade:** um elástico de cabelo da avó no pulso esquerdo, que ele nunca tira.

### Roupas

| Situação | Roupa |
| --- | --- |
| Padaria | Camiseta verde-água, avental branco com marcas de farinha, bermuda jeans, tênis surrado |
| Entregas | Mesma camiseta, sem avental, boné virado para trás, cesta de pão na bike |
| Academia | Regata cinza larga, calção preto com "Padaria Zilda" bordado atrás (presente da avó), luvas vermelhas velhas e remendadas |
| Noite | Moletom azul-escuro com capuz, calça jeans |

### Paleta

| Parte | Cor |
| --- | --- |
| Pele | `#c17c54` (base), `#9a5a3a` (sombra), `#dd9a70` (luz) |
| Cabelo | `#211c31` com brilho `#3d3550` |
| Camiseta | `#61e8bc` (base), `#3fb894` (sombra) |
| Avental | `#f3ead8` com farinha `#ffffff` |
| Luvas | `#ff6357` com remendo `#b8423a` |

### Postura e expressões

- **Parado (início do jogo):** ombros curvados, cabeça um pouco baixa, mãos juntas na frente.
- **Guarda de boxe:** cotovelos fechados, queixo para baixo, peso nas pontas dos pés. A guarda fica mais firme nos sprites de arcos posteriores (opcional).
- **Expressões para retratos de diálogo:** neutro, sem graça (sorriso torto, olhar de lado), concentrado, cansado, determinado.

### Animações

| Animação | Quadros sugeridos | Observação |
| --- | --- | --- |
| parado | 4 | Respiração leve, piscada no último quadro |
| sovar | 6 | Braços empurram e dobram a massa |
| pedalar | 6 | Na bike, com a cesta de pão |
| atender | 4 | Entrega o saco de pão por cima do balcão |
| jab | 4 | Braço da frente, rápido |
| direto | 4 | Braço de trás, gira o quadril |
| gancho | 5 | Cotovelo dobrado, gira o pé da frente |
| pular\_corda | 6 | Pulo curto, corda passando pelos pés |

## Vó Zilda

72 anos, dona da padaria há 40 anos e quem criou o Davi. Baixinha, firme e bem-humorada: a arte deve passar carinho e autoridade ao mesmo tempo.

**Lore para o desenho:** conhece o fiado de cada família do bairro, solta ditados e broncas carinhosas, e tem medo de ver o neto se machucar. Segredo: emprestou o dinheiro para a Dona Cida comprar o primeiro saco da academia.

- **Corpo:** baixa (quadro de 32×44 px) e um pouco curvada, braços fortes de quem sovou massa a vida toda.
- **Rosto:** pele parda clara, rugas nos cantos dos olhos, óculos de armação grossa pendurados numa cordinha.
- **Cabelo:** grisalho, preso num coque baixo com um lápis espetado (anota o fiado).
- **Roupa:** vestido florido simples, avental vermelho com bolso cheio de papel, chinelo de dedo.
- **Paleta:** pele `#d6a07a`, cabelo `#cfc8d6`, vestido `#5d7fb8` com flores `#ffcd6b`, avental `#c8463e`.
- **Postura e expressões:** mãos na cintura ou limpando no avental. Retratos: sorrindo, brava (sobrancelha franzida), preocupada (mão no rosto), orgulhosa (olhos marejados).

| Animação | Quadros | Observação |
| --- | --- | --- |
| parada | 4 | Ajeita os óculos no último quadro |
| atender | 4 | Embrulha o pão e entrega no balcão |

## Dona Cida

Cerca de 48 anos, ex-boxeadora e treinadora da Academia Estrela. Decisão do Murito: a Dona Cida é a treinadora (a opção B, Mestre Brito, fica só como registro). A silhueta deve ser seca e firme, de quem ainda treina todo dia.

**Lore para o desenho:** lutou nos anos 2000, quando o boxe feminino não tinha espaço, patrocínio nem título de verdade, e nunca foi reconhecida. Fala pouco, dá ordens curtas e quase não elogia. Segredo revelado no Arco 4: parou de lutar escondendo uma lesão no olho esquerdo, por isso desvia de flashes e é rígida com descanso.

- **Corpo:** magra e musculosa, ombros retos, nariz levemente torto de luta antiga.
- **Rosto:** pele negra, rosto anguloso, olhar duro. O olho esquerdo sempre um pouco semicerrado (pista do segredo).
- **Cabelo:** curto, raspado nas laterais, com fios grisalhos nas têmporas.
- **Roupa:** agasalho roxo antigo com faixa dourada (o mesmo dos anos 80, desbotado), toalha no ombro, apito no pescoço, tênis de cano alto.
- **Detalhe de identidade:** fita adesiva enrolada nos dedos e um giz no bolso para escrever o plano do dia.
- **Paleta:** pele `#7a4a33`, cabelo `#bdb6c4`, agasalho `#985fa4` com faixa `#ffcd6b`, manoplas `#211c31` com centro `#806982`.
- **Postura e expressões:** braços cruzados ou segurando as manoplas na altura do rosto. Retratos: séria, aprovando (meio sorriso de canto), gritando ordem, pensativa (olhando longe).

| Animação | Quadros | Observação |
| --- | --- | --- |
| parada | 4 | Braços cruzados, batendo o pé |
| manopla\_segurar | 4 | Manoplas levantadas, esperando o golpe |
| manopla\_impacto | 3 | Recua levemente com o impacto |

## Colegas da academia

Três silhuetas bem diferentes lado a lado: o grandão (Marcão), a atleta afiada (Bia) e o magrelo agitado (Tuta).

### Marcão

38 anos, peso-pesado e mecânico do fim da rua, na última chance da carreira. O irmão mais velho do grupo.

- **Lore para o desenho:** ri alto, chama todo mundo de "moleque" e fica sério quando fala do filho pequeno, que quer vê-lo vencer.
- **Corpo:** grande e pesado (quadro de 40×52 px), barriga e braços grossos, mãos enormes.
- **Rosto:** pele negra retinta, barba cheia aparada, careca brilhando, orelha de couve-flor (de luta).
- **Roupa:** macacão de mecânico azul amarrado na cintura, camiseta branca manchada de graxa, pano vermelho no bolso de trás.
- **Detalhe de identidade:** um pingente com a foto do filho no pescoço.
- **Paleta:** pele `#5a3726`, macacão `#3b5c8f`, camiseta `#e8e4dc` com graxa `#3a3440`, pano `#c8463e`.

### Bia

18 anos, a promessa da academia, competitiva e provocadora. Chama o Davi de "garoto do pão".

- **Lore para o desenho:** treina mais que todo mundo e quer entrar na seleção. Vê na Dona Cida a história que quer terminar.
- **Corpo:** atlética e compacta, postura sempre em movimento, saltitando na ponta dos pés.
- **Rosto:** pele parda, olhar afiado, sobrancelha cortada (marca de treino).
- **Cabelo:** tranças nagô presas num rabo alto, com uma mecha pintada de laranja.
- **Roupa:** top esportivo preto, calção de boxe laranja com faixa branca, bandagens brancas nas mãos, tênis de boxe de cano alto.
- **Paleta:** pele `#a8684a`, cabelo `#2a2233` com mecha `#ff8a3d`, calção `#ff8a3d`, bandagens `#f3ead8`.

### Tuta

17 anos, colega de escola do Davi. Perde quase sempre, nunca desiste e é o alívio cômico do grupo.

- **Lore para o desenho:** fala demais, inventa apelidos e faz piada até apanhando. A primeira vitória dele é um momento marcante do jogo.
- **Corpo:** magrelo e desengonçado, braços compridos demais, sempre gesticulando.
- **Rosto:** pele clara e sardenta, aparelho nos dentes, orelhas de abano.
- **Cabelo:** loiro escuro, espetado com gel, sempre caindo para um lado.
- **Roupa:** camiseta de time de várzea dois números maior (número 10), bermuda de tactel colorida, luvas grandes demais.
- **Paleta:** pele `#e8b896`, cabelo `#b08a4a`, camiseta `#2f9e5b` com número `#ffffff`, bermuda `#ff6fb5`.

### Animações dos colegas

| Personagem | Animações | Observação |
| --- | --- | --- |
| Marcão | parado, rir, treinar\_pneu | Pneu pendurado na oficina como saco |
| Bia | parada (saltitando), sombra, provocar | Sombra = golpes no ar, rápidos |
| Tuta | parado, falar, cair | Cair de forma cômica, levanta fazendo joinha |
| Todos | guarda, jab, levar\_golpe | Necessárias para o sparring (T-006) |

## Lívia

18 anos, estudante de fotografia que mantém o blog de bairro "Olho da Vila". A arte deve mostrar alguém observadora e criativa, que sonha em sair de Pedra Alta.

**Lore para o desenho:** fotografou a primeira luta do Davi e publicou "O entregador que não caiu". Fala pouco, pergunta muito e fica sem jeito com elogios. O conflito com o Davi: ela quer fotografar o mundo, ele está preso entre a padaria e o ringue.

- **Corpo:** estatura média, postura relaxada, quase sempre com a câmera na altura do peito.
- **Rosto:** pele morena clara, pintas no rosto, olhos grandes e atentos.
- **Cabelo:** liso, castanho-escuro, na altura do ombro, com uma franja reta e uma presilha amarela.
- **Roupa:** jaqueta jeans grande com bottons, camiseta listrada, saia de tecido escuro sobre legging, tênis branco de cano baixo, bolsa transversal com rolos de filme.
- **Detalhe de identidade:** câmera analógica antiga com alça de tecido colorida, herança do avô.
- **Paleta:** pele `#c99070`, cabelo `#3a2a2a` com presilha `#ffcd6b`, jaqueta `#5a7fae`, camiseta listrada `#f3ead8` e `#c8463e`, alça da câmera `#61e8bc`.
- **Postura e expressões:** girando a lente, olhando pelo visor, rindo com a mão na boca. Retratos: curiosa, sorrindo tímida, séria, emocionada.

| Animação | Quadros | Observação |
| --- | --- | --- |
| parada | 4 | Ajusta a alça da câmera |
| fotografar | 4 | Levanta a câmera, flash no último quadro |
| andar | 6 | Passos leves, bolsa balançando |
| sentar\_banco | 3 | Para os encontros na praça e no beira-rio |

## Rival e adversário

O Caio deve parecer o oposto do Davi: impecável, caro e frio. O Jaguar é o oposto do Caio: barulhento, exibido e bagunçado.

### Caio "Relâmpago" Duarte

18 anos, prodígio da Academia Apex, campeão juvenil nacional e invicto.

- **Lore para o desenho:** educado e frio, com desprezo calculado, nunca grita. A arrogância é uma armadura: o pai, ex-lutador, só elogia vitória.
- **Corpo:** alto e esguio, ombros retos, postura perfeita, queixo sempre erguido.
- **Rosto:** pele clara, rosto anguloso e limpo, sem nenhuma marca de luta.
- **Cabelo:** loiro-acinzentado, curto e penteado para trás, sem um fio fora do lugar.
- **Roupa:** conjunto esportivo branco e azul-marinho com o logo da Apex (um raio estilizado original, não de marca real), luvas brancas novas, tênis de boxe branco.
- **Detalhe de identidade:** fone de ouvido sem fio no pescoço e uma faixa de campeão juvenil na bolsa.
- **Paleta:** pele `#f0c8a8`, cabelo `#d8cba8`, conjunto `#f4f4f8` e `#1f2a4a`, raio da Apex `#4fc3ff`.

| Animação | Quadros | Observação |
| --- | --- | --- |
| parado | 4 | Pulando leve, como quem não se cansa |
| guarda | 4 | Guarda baixa e confiante |
| jab\_rapido | 3 | Mais rápido que o do Davi |
| esquiva | 4 | Passo lateral elegante |
| levar\_golpe | 3 | Rosto surpreso (raro) |

### Jaguar

Lutador amador local, estrela da Noite de Lutas da Vila e primeiro adversário do Davi.

- **Lore para o desenho:** debochado e brigador, avança sem parar, bate forte e cansa rápido. Depois do Arco 1 passa a respeitar o Davi e vira torcedor.
- **Corpo:** forte e atarracado, peito largo, pescoço grosso.
- **Rosto:** pele morena, cicatriz no queixo, sorriso de canto com um dente de ouro.
- **Cabelo:** raspado com listras desenhadas na lateral.
- **Roupa:** calção com estampa de onça, roupão de cetim amarelo com "JAGUAR" nas costas, corrente fina no pescoço.
- **Paleta:** pele `#9a6040`, estampa `#e0a030` com manchas `#3a2a1a`, roupão `#ffcd6b`.

| Animação | Quadros | Observação |
| --- | --- | --- |
| provocar | 4 | Bate as luvas e chama com a mão |
| avançar | 6 | Passos pesados para a frente |
| golpe\_largo | 5 | Gancho largo, fácil de ler |
| cansado | 4 | Respirando pela boca, guarda caída |
| levar\_golpe | 3 |  |

## Figurantes: clientes do bairro

Uma base única de cliente com peças trocadas por cor e acessório dá variedade na fila do balcão sem desenhar dezenas de pessoas.

- **Base:** corpo de 32×48 px, sem detalhes no rosto, em três alturas (baixo, médio, alto).
- **Variações:** 4 tons de pele, 4 cores de roupa e 1 acessório por vez (boné, bengala, sacola, criança no colo, lenço).
- **Clientes com nome, citados nas falas:** Dona Neide (senhora de lenço e sacola de feira) e Seu Jorge (aposentado de boné e bengala). Vale desenhá-los como versões fixas da base, porque aparecem nos eventos da padaria.
- **Paleta:** roupas em tons apagados (`#8a7a9a`, `#6a8a7a`, `#b08a6a`, `#7a6a5a`) para não competir com o Davi.

| Animação | Quadros | Observação |
| --- | --- | --- |
| andar | 6 | Entrando na fila |
| parado | 2 | Esperando, olhando o relógio |

## Prompts para gerar com IA

Cada prompt = o **bloco de estilo** abaixo + o **bloco do personagem**. Os prompts estão em inglês porque os geradores de imagem (Nano Banana e outros) respondem melhor assim.

### Como usar

1. Gere o Davi primeiro e escolha a melhor versão. Ele define o estilo do jogo. Referência aprovada: folha do Davi em três vistas (frente, lado e costas), de 14/12/2026.
2. Para os outros personagens, anexe a imagem aprovada do Davi e acrescente no começo do prompt: `Same art style, outline and shading as the attached character.` Isso mantém todos iguais.
3. Peça primeiro uma folha de referência (frente, lado e costas). Os sprites do jogo são em visão lateral, olhando para a direita.
4. A imagem da IA é um conceito, não o sprite final: ela parece pixel art, mas não está na grade de pixels. No Aseprite, reduza para o tamanho do `docs/arte/GUIA.md` com redimensionamento "vizinho mais próximo", limpe o contorno e reduza a paleta.
5. IA costuma errar na consistência entre quadros de animação. Use a IA para a pose-chave e desenhe os quadros intermediários por cima.
6. Confira sempre: sem logos de marcas reais, sem texto e sem semelhança com personagens de anime, mangá ou jogos existentes.

### Bloco de estilo (cole em todos)

```
Pixel art character, 16-bit SNES-era fighting game style, bold dark 1-pixel outline (#211c31), 3 to 4 tone cel shading with strong shadows, light from the top-left, slightly exaggerated proportions (bigger head, hands and boxing gloves), full body, standing on the ground, plain flat background (#44354b), no text, no logos, no watermark. Original character design, must not resemble any existing anime, manga or video game character.
```

### Davi

```
Character reference sheet (front, side facing right, back) of Davi, a 17-year-old Brazilian teenage boy. Slim body but broad shoulders and thick forearms from carrying flour sacks, long thin cyclist legs. Medium-brown skin, thick eyebrows, small eyes looking slightly down, shy posture with hunched shoulders and hands together in front. Curly black hair, short on the sides and voluminous and messy on top. A small hair tie on his left wrist and a tiny bandage on one finger. Outfit: mint-green t-shirt (#61e8bc), white baker's apron with flour stains, denim shorts, worn-out sneakers.
```

Versão de treino (troque a roupa):

```
Same character Davi in boxing training clothes: loose gray tank top, black boxing trunks with the words PADARIA ZILDA embroidered small on the back, old patched red boxing gloves, cheap boxing shoes. Side view facing right, in an orthodox boxing guard with elbows tucked and chin down, standing on the balls of his feet.
```

### Vó Zilda

```
Character reference sheet of Vo Zilda, a 72-year-old Brazilian grandmother who has run a neighborhood bakery for 40 years. Short and slightly hunched, strong arms. Light brown skin, wrinkles at the corners of her eyes, thick-framed glasses hanging from a cord around her neck. Gray hair in a low bun with a pencil stuck in it. Simple blue floral dress (#5d7fb8 with #ffcd6b flowers), red apron with a pocket full of paper notes, flip-flops. Warm but firm expression, hands on her hips.
```

### Treinador: opção A, Dona Cida (mais nova)

```
Character reference sheet of Dona Cida, a 48-year-old Black Brazilian female boxing coach and former boxer who was never recognized. Lean and muscular, straight shoulders, slightly crooked nose from old fights, angular face, hard stare, her left eye always slightly narrowed. Short hair shaved on the sides with a few gray strands at the temples. Faded vintage purple tracksuit (#985fa4) with a gold stripe, towel over one shoulder, whistle around her neck, athletic tape around her fingers, high-top sneakers, a piece of chalk in her pocket. Arms crossed, serious and proud.
```

### Treinador: opção B, Mestre Brito

Proposta de treinador homem: ex-campeão brasileiro dos anos 90 cujo cinturão foi anulado numa decisão comprada. Nunca foi reconhecido e hoje treina garotos na garagem. Mantém o mesmo papel na história e o segredo da lesão no olho.

```
Character reference sheet of Mestre Brito, a 55-year-old Brazilian former boxing champion turned coach, never recognized for his title. Stocky and strong, slightly heavy belly, thick neck, cauliflower ear, flattened nose. Dark brown skin, short white beard, bald head with a faded flat cap. His left eye always slightly narrowed from an old injury. Old navy-blue tracksuit jacket with a faded gold stripe, gray sweatpants, worn boxing shoes, a stopwatch on a string around his neck, focus mitts tucked under one arm. Stern face with a hint of kindness.
```

### Marcão

```
Character reference sheet of Marcao, a 38-year-old Black Brazilian heavyweight boxer and car mechanic on his last chance. Big and heavy build, thick arms, huge hands, belly. Dark skin, full trimmed beard, shiny bald head, cauliflower ear. Blue mechanic coveralls tied around his waist, white t-shirt with grease stains, red rag in his back pocket, a small pendant with his son's photo around his neck. Loud friendly grin, big-brother vibe.
```

### Bia

```
Character reference sheet of Bia, an 18-year-old Brazilian female amateur boxer, the gym's rising star. Athletic and compact, always bouncing on her toes. Brown skin, sharp confident eyes, a small scar cutting one eyebrow. Black box braids tied in a high ponytail with one orange strand. Black sports top, orange boxing trunks with a white stripe (#ff8a3d), white hand wraps, high-top boxing shoes. Teasing smirk.
```

### Tuta

```
Character reference sheet of Tuta, a 17-year-old Brazilian boy, skinny and clumsy with arms too long for his body, always gesturing. Fair freckled skin, braces on his teeth, big ears. Dark blond hair spiked with gel, falling to one side. Plain green amateur soccer jersey two sizes too big with a white number 10 and no brand logos or crests, colorful pink nylon shorts, oversized red boxing gloves. Goofy optimistic expression.
```

### Lívia

```
Character reference sheet of Livia, an 18-year-old Brazilian photography student who runs a neighborhood blog. Average height, relaxed posture. Light brown skin, freckles, big attentive eyes. Straight dark brown shoulder-length hair with straight bangs and a yellow hair clip. Oversized denim jacket with pins, red and cream striped t-shirt, dark skirt over leggings, white low-top sneakers, crossbody bag with film rolls. An old analog film camera with a colorful mint-green strap held at chest height. Curious, shy smile.
```

### Caio "Relâmpago" Duarte

```
Character reference sheet of Caio Duarte, an 18-year-old rich Brazilian boxing prodigy, undefeated junior champion. Tall and slender, perfect straight posture, chin always raised. Fair skin, clean angular face with no fight marks. Ash-blond short hair neatly combed back. White and navy-blue premium tracksuit with an original stylized lightning-bolt gym logo in light blue (not a real brand), brand-new white boxing gloves, white boxing shoes, wireless headphones around his neck. Cold, polite, arrogant expression.
```

### Jaguar

```
Character reference sheet of Jaguar, a cocky Brazilian amateur brawler and neighborhood fight-night star. Strong and stocky, wide chest, thick neck. Brown skin, scar on his chin, side smirk showing one gold tooth. Shaved head with lines cut into the sides. Leopard-print boxing trunks, shiny yellow satin robe with JAGUAR written on the back, thin chain necklace. Taunting pose, tapping his gloves together.
```

### Figurantes

```
Sprite sheet of 6 generic Brazilian neighborhood bakery customers for a pixel art game: varied ages, heights and skin tones, muted clothing colors (#8a7a9a, #6a8a7a, #b08a6a, #7a6a5a), simple faces, one accessory each (cap, cane, shopping bag, child in arms, headscarf). Include Dona Neide, an older woman with a headscarf and a market bag, and Seu Jorge, a retired man with a cap and a cane. All in side view facing left, standing in line.
```

## Prompts de ambientação (cenários)

Os cenários têm 640×360 px (a rua das entregas, 1280×360) e são separados em camadas: `fundo` (céu e prédios), `meio` (paredes e objetos) e `frente` (o que passa na frente do personagem). Peça à IA a cena completa primeiro e depois separe as camadas no Aseprite. Tamanhos e nomes de arquivo ficam no `docs/arte/GUIA.md` quando a T-015 entrar.

### Bloco de estilo de cenário (cole em todos)

```
Pixel art background for a 2D side-view game, 16-bit SNES-era style, 640x360 resolution, 16:9, flat side view with no perspective distortion, warm late-afternoon light (orange and purple sky), limited palette including #211c31, #ffcd6b, #84556a, #44354b, clear empty floor area in the lower third where characters will stand, no characters, no people, no text except where described, no real brand logos, no watermark. Set in a fictional working-class neighborhood on a hillside in a Brazilian city.
```

### Padaria da Vó Zilda (interior)

```
Interior of a small old family bakery: worn wooden counter on the left, glass display case with bread rolls, wooden shelves full of baguettes and Brazilian bread rolls on the back wall (#84556a), an old wood-fired oven glowing on the right, flour sacks stacked in a corner, a radio on a shelf, a hand-painted sign reading PADARIA ZILDA, a calendar and a notebook of IOUs by the cash register. Cozy, warm, slightly worn.
```

### Rua das entregas (rolagem lateral)

```
Seamless horizontally tileable street scene, 1280x360: narrow hillside street with colorful small houses and shops, exposed brick, graffiti murals (original art, no text), tangled electric wires and poles, steep stairs going up the hill in the distance, potholes and a curb in the foreground, parked old cars. The left and right edges must connect seamlessly.
```

### Academia Estrela (garagem)

```
A home garage turned into a humble boxing gym: two patched heavy bags hanging from a ceiling beam, an improvised ring made with clothesline rope, old tires, a chalkboard on the wall with a daily training plan written in chalk and the words GUARDA ALTA at the top, faded posters of amateur fights (no real names), a fan, concrete floor with tape marks, the garage door half open showing the street at sunset. Walls in #44354b.
```

### Escadaria do morro

```
Long concrete staircase climbing a hillside favela-style neighborhood, 212 steps going up to a small lookout point, colorful houses on both sides, a view of the city skyline far below, early morning sunrise light instead of sunset.
```

### Praça da Matriz (noite)

```
Small neighborhood square at night: a simple old church in the background, concrete benches, a popcorn cart with a warm light, a rusty pull-up bar, street lamps, trees with string lights, a few parked bicycles. Night palette with deep purple sky and warm yellow lights.
```

### Quadra da Vila (noite de lutas)

```
Covered community sports court at night turned into an amateur boxing event: a boxing ring in the center, metal bleachers, hanging spotlights, a hand-painted banner reading NOITE DE LUTAS DA VILA, speakers, a scoreboard, crowd silhouettes in the dark (no detailed faces).
```

### Casa do Davi (quarto)

```
Small teenage bedroom above a bakery: single bed with a simple blanket, an old CRT TV on a dresser, a poster of a generic boxer silhouette on the wall (no real person), clothes on a chair, a small window showing the street lamp outside, night light.
```

### Oficina do Marcão

```
Small auto repair shop at the end of a street: a car with the hood open, tools on a pegboard, oil stains on the floor, a tire hanging from a chain used as a punching bag, a radio, a calendar, garage door open to the street at sunset.
```

## Tabela técnica do novo elenco (para a T-016)

Valores oficiais para o `data/arte.json`. Golpes seguem o padrão do `GUIA.md` (jab com 7 quadros a 20 FPS,
levar_golpe com 5 quadros a 20 FPS) para o contato e o recuo baterem com a lógica da luta.

| Personagem (pasta) | Quadro | Animação | Quadros | FPS | Repete |
| --- | --- | --- | ---: | ---: | --- |
| marcao | 140 × 104 | parado | 4 | 4 | Sim |
| marcao | 140 × 104 | rir | 4 | 8 | Sim |
| marcao | 140 × 104 | treinar_pneu | 6 | 10 | Sim |
| marcao | 140 × 104 | guarda | 4 | 4 | Sim |
| marcao | 140 × 104 | jab | 7 | 20 | Não |
| marcao | 140 × 104 | levar_golpe | 5 | 20 | Não |
| tuta | 120 × 96 | parado | 4 | 4 | Sim |
| tuta | 120 × 96 | falar | 4 | 8 | Sim |
| tuta | 120 × 96 | cair | 6 | 12 | Não |
| tuta | 120 × 96 | guarda | 4 | 4 | Sim |
| tuta | 120 × 96 | jab | 7 | 20 | Não |
| tuta | 120 × 96 | levar_golpe | 5 | 20 | Não |
| livia | 96 × 88 | parada | 4 | 4 | Sim |
| livia | 96 × 88 | fotografar | 4 | 8 | Não |
| livia | 96 × 88 | andar | 6 | 10 | Sim |
| livia | 96 × 88 | sentar_banco | 3 | 6 | Não |
| caio | 120 × 96 | parado | 4 | 6 | Sim |
| caio | 120 × 96 | guarda | 4 | 4 | Sim |
| caio | 120 × 96 | jab_rapido | 5 | 24 | Não |
| caio | 120 × 96 | esquiva | 5 | 16 | Não |
| caio | 120 × 96 | levar_golpe | 5 | 20 | Não |
| jaguar | 130 × 100 | provocar | 4 | 8 | Sim |
| jaguar | 130 × 100 | avancar | 6 | 10 | Sim |
| jaguar | 130 × 100 | golpe_largo | 6 | 14 | Não |
| jaguar | 130 × 100 | cansado | 4 | 6 | Sim |
| jaguar | 130 × 100 | levar_golpe | 5 | 20 | Não |

Todos olham para a esquerda (ficam à direita do Davi nas cenas).
