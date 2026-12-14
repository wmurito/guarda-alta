# Guia de sprites do Guarda Alta

A tela do jogo mede **640 × 360 px**. Desenhe em resolução nativa, com fundo transparente e bordas de pixel nítidas. O jogo amplia os sprites em **2×** com filtro `nearest`. Cada arquivo PNG RGBA contém uma única fileira de quadros, da esquerda para a direita, sem margens entre eles.

## Trocar uma animação

1. Abra a tira em `assets/sprites/` e guarde uma cópia fora do projeto. Use os quadros provisórios como referência para o chão, as mãos e os objetos.
2. Configure a grade do editor com a medida da coluna **Quadro**. Mantenha a área transparente de cada célula. Desative o recorte automático de pixels transparentes.
3. Desenhe as poses e exporte a fileira completa com o nome original, em minúsculas. A largura total é a largura de um quadro multiplicada pela quantidade. Por exemplo, os sete quadros de jab ocupam 840 × 96 px.
4. Volte ao Godot 4.4 e aguarde a reimportação. Mantenha compressão sem perdas e mipmaps desativados. Reinicie a cena para ver o resultado.
5. Confira pés, mãos e sobreposições em movimento. Se aparecer um retângulo rosa, procure no console o caminho e o tamanho esperado. Corrija o arquivo e reimporte. As outras animações continuam funcionando.

Com o mesmo nome e as mesmas dimensões basta substituir o PNG. Versione a imagem e o respectivo `.png.import`. A pasta `.godot/` é local.

## Arquivos

Caminhos relativos a `assets/sprites/`. Todas as dimensões estão em pixels, antes da escala de tela.

| Arquivo | Quadro | Quadros | Tira completa | FPS | Repete |
| --- | --- | ---: | --- | ---: | --- |
| `davi/parado.png` | 120 × 96 | 4 | 480 × 96 | 4 | Sim |
| `davi/sovar.png` | 120 × 96 | 8 | 960 × 96 | 8 | Sim |
| `davi/pedalar.png` | 120 × 96 | 8 | 960 × 96 | 12 | Sim |
| `davi/atender.png` | 120 × 96 | 6 | 720 × 96 | 6 | Sim |
| `davi/jab.png` | 120 × 96 | 7 | 840 × 96 | 20 | Não |
| `davi/direto.png` | 120 × 96 | 7 | 840 × 96 | 20 | Não |
| `davi/gancho.png` | 120 × 96 | 7 | 840 × 96 | 20 | Não |
| `davi/pular_corda.png` | 120 × 96 | 7 | 840 × 96 | 20 | Não |
| `davi/guarda.png` | 120 × 96 | 4 | 480 × 96 | 4 | Sim |
| `davi/esquiva.png` | 120 × 96 | 7 | 840 × 96 | 12 | Não |
| `davi/levar_golpe.png` | 120 × 96 | 5 | 600 × 96 | 20 | Não |
| `bia/parada.png` | 120 × 96 | 4 | 480 × 96 | 4 | Sim |
| `bia/guarda.png` | 120 × 96 | 4 | 480 × 96 | 4 | Sim |
| `bia/jab.png` | 120 × 96 | 7 | 840 × 96 | 14 | Não |
| `bia/levar_golpe.png` | 120 × 96 | 5 | 600 × 96 | 20 | Não |
| `dona_cida/parada.png` | 96 × 88 | 4 | 384 × 88 | 4 | Sim |
| `dona_cida/manopla_segurar.png` | 96 × 88 | 9 | 864 × 88 | 4 | Sim |
| `dona_cida/manopla_impacto.png` | 96 × 88 | 7 | 672 × 88 | 20 | Não |
| `vo_zilda/parada.png` | 64 × 80 | 4 | 256 × 80 | 4 | Sim |
| `vo_zilda/atender.png` | 64 × 80 | 6 | 384 × 80 | 6 | Sim |
| `cliente/andar.png` | 48 × 72 | 8 | 384 × 72 | 10 | Sim |
| `cliente/parado.png` | 48 × 72 | 4 | 192 × 72 | 4 | Sim |

## Poses e sincronia

- O ponto de apoio fica no centro da borda inferior do quadro. Davi e Vó Zilda olham para a direita. Bia, Dona Cida e os clientes olham para a esquerda.
- No sparring, o 4º quadro do jab da Bia marca o contato e o 4º da esquiva mostra o Davi mais baixo. Em `levar_golpe`, desenhe o recuo máximo no 3º quadro. A guarda se repete enquanto estiver ativa.
- A bicicleta acompanha Davi em `pedalar`. Inclua a massa em `sovar` e o pacote de pão em `atender`. Deixe o balcão e as prateleiras para a cena.
- Nos golpes, use a guarda de `parado` nas pontas da tira. O **4º quadro de 7** é a extensão máxima. A luva fica aproximadamente em (108, 45) no jab e no direto, e (108, 52) no gancho, a partir do canto superior esquerdo.
- Em `pular_corda`, o primeiro quadro é a pose de espera. O 4º mostra o ápice do salto. A cena desenha a corda. Alinhe as mãos em (26, 58) e (94, 58) em repouso e suba ambas 17 px no ápice.
- Em `manopla_segurar`, o alvo avança até (10, 37) no **5º quadro de 9** e retorna. Em `manopla_impacto`, parta do contato e mostre o recuo no quadro central. A cena desenha o sinal verde e o brilho de acerto.
- Os ciclos livres usam os FPS da tabela. Nos golpes, no salto e nas manoplas, o relógio do treino seleciona os quadros. Mudar os FPS dessas tiras não altera a janela de acerto.

## Alterar o formato

Edite `data/arte.json` se precisar mudar o formato. Cada personagem compartilha `largura`, `altura` e `escala` entre suas animações. Ao mudar uma dimensão do quadro, reexporte todas as tiras daquele personagem. Cada entrada de `animacoes` define `arquivo`, `quadros`, `fps` e `loop`. Preserve os identificadores. Prefira quantidades ímpares para poses com um quadro central. Confira o alinhamento dos efeitos antes de alterar a escala.

## Recuperar os provisórios

Na raiz do projeto, com Godot 4.4 no PATH, rode:

```sh
godot --headless --path . --script res://tools/gerar_placeholders.gd
godot --headless --path . --import
```

O gerador cria apenas os sprites e as camadas de cenário ausentes. A opção antiga `--substituir` foi desativada para proteger a arte entregue. Para refazer uma camada provisória, mova apenas o PNG correspondente para uma cópia de segurança e execute os comandos acima.

## Paleta provisória

| Uso | Hexadecimal |
| --- | --- |
| Contorno, cabelo e calça | `#211C31` |
| Camisa do Davi | `#61E8BC` |
| Luvas e camisa do cliente | `#FF6357` |
| Pele | `#C17C54`, `#995940` |
| Manoplas, tênis e camisetas da Vó e da Bia | `#FFCD6B` |
| Roupa da Dona Cida e luvas da Bia | `#985FA4` |
| Massa, pão e reflexos | `#FFDF9D` |
| Avental, aros e cabelo da Vó | `#E2D9CD` |

## Cenários entregues (arte do Murito, convertida pelo Claude)

Os fundos vieram dos prompts do guia visual e foram reduzidos para a resolução do jogo com paleta limitada.
As quatro camadas adicionais são provisórias. Exporte cada camada separadamente em
`assets/cenarios/<cena>/<camada>.png`, sem aparar bordas transparentes.

| Cena | Uso | Tamanho de cada PNG | Camadas de trás para frente |
| --- | --- | --- | --- |
| `padaria` | Sovar e atender | 640 × 360 | fundo, frente (balcão) |
| `rua` | Entregas | 1280 × 360 | fundo, meio (vasos), frente (faixas e cones) |
| `academia` | Saco, corda, manopla e sparring | 640 × 360 | fundo, frente (ringue) |
| `hub_padaria` | Menu da manhã | 640 × 360 | fundo |
| `hub_academia` | Menu de treino | 640 × 360 | fundo |
| `hub_noite` | Menu da noite | 640 × 360 | fundo |
| `quadra` | Reserva para a noite de lutas | 640 × 360 | fundo |

- Mantenha `fundo.png` opaco. Use transparência em `meio.png` e `frente.png`. O jogo aplica filtro
  `nearest` e escurece os menus para facilitar a leitura.
- Em `data/cenarios.json`, cada entrada de `camadas` define `arquivo`, `ordem` e `velocidade`.
  Fundo (−2) e meio (−1) ficam atrás dos personagens (0). A frente (+1) pode cobrir os pés.
  Para acrescentar uma camada opcional, inclua também a entrada correspondente no JSON.
- Alinhe os pés em `chao` = 300 na imagem original. A academia recorta o cenário para encaixar o HUD.
  Deixe espaço para as legendas nos 50 pixels inferiores das cenas de trabalho.
- Na rua, confira a emenda juntando duas cópias de cada camada lado a lado. Fundo, meio e frente
  passam para a esquerda a 105, 144 e 180 px/s. Evite dividir o mesmo objeto entre planos com
  velocidades diferentes. As outras cenas usam velocidade zero.
- Se faltar um PNG ou as dimensões estiverem erradas, confira o aviso no console. O jogo usa a
  `cor` do cenário no lugar da camada, com transparência nas sobreposições. Corrija o PNG e reimporte.

Escala dos personagens nos cenários: 2× (o Davi fica com cerca de 150 px de altura na tela).
Fichas de referência dos personagens e variações dos cenários: `docs/arte/referencias/`.

Pendências de arte: quarto do Davi e oficina do Marcão; Dona Cida e Jaguar; finalizar `meio` e `frente`;
retocar a emenda da rua (o carro fica semitransparente no ponto de junção).
