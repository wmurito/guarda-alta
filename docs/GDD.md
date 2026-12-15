# Guarda Alta — Documento de Game Design

Dec 12, 2026 · @Wellington Murito

## Conceito

*Guarda Alta* é um simulador de carreira de boxe em pixel art 2D, organizado em cenas jogáveis, em que o jogador monta o próprio dia e vive a jornada de um entregador de padaria até o cinturão brasileiro.

- **Pitch:** Punch Club com alma de mangá de esporte e cheiro de pão quente.
- **Gênero:** simulação de rotina + luta ativa + história com relações.
- **Visual:** pixel art em visão lateral, animações caprichadas, paleta quente de fim de tarde na periferia.
- **Plataformas:** PC (Steam) primeiro; celular depois.
- **Engine:** Godot 4 (gratuita, ótima para 2D, linguagem parecida com Python).
- **Inspiração:** o espírito dos mangás de esporte (crescimento do zero, academia como família, treinadora exigente, rival, romance tímido, superação). História, personagens e acontecimentos são 100% originais.

### Pilares de design

1. **Liberdade dentro da rotina:** o relógio corre e o jogador decide o que fazer, em que ordem e o que deixar de fazer.
2. **Trabalho é decisão, treino é execução:** o trabalho na padaria é uma cena curta que o jogador escolhe fazer ou não, com consequências; no treino, o jogador acerta o tempo de cada golpe.
3. **Tudo aparece no ringue:** o que você treinou, com quem conviveu e como trabalhou decide a luta.
4. **Coração antes de força:** relações e história pesam tanto quanto atributos.

## Estrutura do dia e locais

O jogo segue o formato do Punch Club: o bairro é dividido em locais vistos de cima em ângulo (vista 3/4), cada um numa tela, com o chão ocupando a maior parte da cena. O Davi anda pelo chão em todas as direções, e quem está mais embaixo na tela aparece na frente. Cada local é vivo: o elenco faz sua rotina (treina, trabalha, conversa) e solta falas curtas, sem multidão de figurantes. O jogador clica e o Davi anda até lá. Clicar no forno, no saco de pancada ou numa pessoa faz ele caminhar até lá e começar a ação. Trabalho e treino abrem os minigames curtos de tecla no tempo certo, cuja nota multiplica os ganhos. Para trocar de local, o jogador abre o mapa da Vila Estrela, e a viagem gasta tempo do relógio. Não há mundo aberto: a liberdade está em escolher para onde ir e o que fazer com as horas do dia.

A rotina continua a mesma, agora como horários dos locais:

1. **Das 4h às 18h — Padaria:** o jogador escolhe as tarefas (sovar massa no forno, entregas pela cesta, balcão), cada uma com limite de vezes por dia. Tarefas não feitas têm consequência: sem massa sovada, a padaria vende menos pão no dia seguinte.
2. **Das 18h às 21h — Academia Estrela:** Dona Cida escreve o plano do dia no quadro. Seguir o plano dá bônus; trocar é permitido, mas ela nota.
3. **Noite — tempo livre:** pelo mapa, o jogador vai à praça (Lívia, pipoqueiro), à casa (lutas antigas na TV, dormir) ou a outro lugar aberto.

**Na tela o tempo todo:** fome, energia e ânimo em barras, dinheiro, relógio com o dia e o nome do local. Os atributos de luta ficam num painel que o jogador abre quando quiser.

O dia dura cerca de 15 a 20 minutos reais. Dias de luta seguem o calendário do capítulo e levam o jogador ao local da luta.

### Locais

| Local | Pontos clicáveis | Pessoas | Desbloqueio |
| --- | --- | --- | --- |
| Padaria da Vó Zilda | Forno (sovar), balcão, vitrine (lanche), cesta de entregas | Vó Zilda | Início |
| Escadaria do Morro | Entrada da padaria, 212 degraus (corrida) | Marcão, de madrugada | Início; Marcão depois da cena 5 |
| Academia Estrela | Saco, corda, ringue (sparring), quadro do treino, portão | Dona Cida (manopla), Bia, Tuta | Arco 1, cena 4 |
| Praça da Matriz | Banco, barra fixa, pipoqueiro | Lívia, à noite | Arco 1, cena 3 |
| Casa do Davi | Cama (dormir), TV (lutas antigas), pôster | — | Início |
| Oficina do Marcão | Pneu pendurado, carro | Marcão, de dia | Arco 1, cena 5 |
| Quadra / ginásios | Ringue | Adversários, plateia | Só em dia de luta |

## Mecânicas: trabalho, treino, atributos e bônus

O trabalho é decisão e o treino é execução: na padaria o jogador escolhe o que fazer e assiste a uma cena curta; na academia ele acerta o tempo de cada golpe, e a nota do treino (S, A, B ou C) multiplica os ganhos.

### Trabalho na padaria: cenas e decisões

Cada tarefa é uma cena curta (5 a 10 segundos, pulável) do Davi trabalhando, sem botões durante a cena. O resultado depende de energia, moral e atributos, e alimenta o estado da padaria.

| Tarefa | Limite por dia | Ganho do Davi | Efeito na padaria | Se não fizer |
| --- | --- | --- | --- | --- |
| Sovar massa | 2 | Força | Massa pronta para os pães do dia seguinte | Pouco pão amanhã: vendas caem |
| Entregas de bike | 2 | Resistência, gorjeta | Clientes de entrega satisfeitos | Clientes perdidos, menos pedidos |
| Balcão | 1 | Dinheiro, moral | Vendas do dia atendidas | Fila e reclamação; Vó cansa |

### Estado da padaria

A padaria tem estoque de massa, vendas do dia, caixa e clientela. Os números mudam com as decisões do jogador e disparam eventos: a Vó preocupada com o caixa, clientes migrando para o SuperMax, ou um dia bom de vendas que melhora a moral da casa. O destino da padaria no fim do jogo sai desse estado.

### Treino na academia: golpes no tempo certo

O treino acontece na própria cena: o Davi aparece no saco, na corda ou na manopla, e o jogador aperta a tecla do golpe no momento certo para ele sair perfeito. A janela de acerto começa curta e aumenta conforme o Davi ganha experiência naquele treino e sobe Técnica e Velocidade, até um limite: treinar fica mais fácil com o tempo.

| Treino | Ação do jogador | Ganho principal |
| --- | --- | --- |
| Saco | Jab, direto e gancho no tempo do saco | Força, técnica |
| Corda | Pular no tempo da corda | Velocidade, resistência |
| Manopla com Dona Cida | Responder ao golpe que ela chama, no tempo | Técnica, velocidade |
| Corrida | Escolher o ritmo (cena) | Resistência |
| Sparring | Luta curta e ativa com um colega | Todos, um pouco; afinidade |

### Atributos

- **Força, Velocidade, Resistência, Defesa, Técnica:** sobem com execução e caem aos poucos sem treino.
- **Coração:** só cresce com relações e momentos de história; decide se Davi levanta após um knockdown.
- **Barras do dia:** energia, fome e moral. Moral baixa reduz ganhos; cansaço extremo aumenta o risco de lesão.

### Bônus

- **Sequência perfeita:** encadear treinos com nota alta multiplica o bônus do dia.
- **Constância:** seguir o plano da Dona Cida vários dias seguidos dá bônus crescente; quebrar zera.
- **Missões:** diárias e semanais ("3 entregas sem atraso", "escadaria 3 vezes").
- **Desafios dos colegas:** Bia no saco, Marcão na corrida de madrugada.
- **Cansaço conta:** chegar exausto ao treino reduz o ganho, então o jeito de trabalhar afeta o treino.

### Golpe assinatura

Combinações de treino liberam golpes únicos. Muita corrida e esquiva gera um golpe de deslocamento lateral; muito trabalho de força na padaria gera um gancho pesado. Cada jogador termina com um Davi diferente.

### Economia e lesões

- Dinheiro vem do trabalho e das bolsas das lutas e vai para luvas, suplementos, fisioterapia e a padaria.
- Lesões tiram Davi de ação por alguns dias; voltar cedo demais aumenta o risco de piorar.

## Sistema de luta

As lutas são ativas, em pixel art e visão lateral: o jogador controla o Davi no ringue, e tudo o que treinou define a força, o fôlego e os golpes disponíveis.

- **Controles:** jab, direto, gancho, upper, esquiva, guarda e golpe assinatura (quando liberado).
- **Stamina:** cada golpe e esquiva gasta fôlego; sem fôlego, os golpes ficam lentos e a guarda cai.
- **Dano:** acumulado por zona (cabeça e corpo). Ataque ao corpo reduz a stamina do adversário; cortes podem encerrar a luta.
- **Rounds:** amadores com 3 rounds; profissionais com 4 a 12, conforme o capítulo.
- **Corner:** entre rounds, Dona Cida lê a luta e o jogador escolhe uma instrução em 10 segundos ("fecha a guarda", "vai no corpo", "segura até o fim do round", "arrisca tudo"). A instrução dá um bônus no round seguinte.
- **Knockdown:** contagem com minijogo de timing. O Coração facilita o timing; com afinidade alta, vozes da Lívia, da Vó Zilda ou dos colegas aparecem e ajudam.
- **Resultado:** nocaute, nocaute técnico ou pontos. Perder não trava a história: muda cenas e diálogos seguintes.
- **Adversários:** cada um tem estilo e história próprios (brigador, técnico, contra-atacador) e um padrão que o jogador aprende a ler.

## Personagens

| Personagem | Papel | Perfil |
| --- | --- | --- |
| Davi | Protagonista | 17 anos, tímido, entregador da padaria da avó. Resistente sem saber, por causa do trabalho pesado. |
| Vó Zilda | Família | Dona da padaria há 40 anos. Firme, bem-humorada, luta contra o SuperMax. |
| Dona Cida | Treinadora | 48 anos, ex-boxeadora dos anos 2000, quando o boxe feminino não tinha espaço nem título; nunca foi reconhecida. Treina na garagem que virou a Academia Estrela. Dura e econômica nos elogios. |
| Marcão | Colega | Peso-pesado de 38 anos, mecânico, na última chance da carreira. O irmão mais velho do grupo. |
| Bia | Colega | Promessa feminina da academia. Competitiva, provoca o Davi ("garoto do pão"), busca a seleção. |
| Tuta | Colega | Perde quase sempre e nunca desiste. Alívio cômico e coração do grupo. |
| Lívia | Romance | Estudante de fotografia que cobre esportes locais num blog do bairro. Tímida, sonha em fotografar o mundo. |
| Caio "Relâmpago" Duarte | Rival | Prodígio rico de academia de elite. Rápido, técnico, arrogante e invicto. |
| Jaguar | Primeiro adversário | Lutador local, debochado e brigador. Bate forte e cansa rápido. |

## Relações e romance

Cada personagem próximo tem um nível de afinidade que sobe com tempo passado junto e escolhas, e cada nível libera algo jogável.

| Personagem | Como sobe | O que libera |
| --- | --- | --- |
| Dona Cida | Seguir o plano do dia, pontualidade | Instruções melhores no corner, treinos avançados, seu passado |
| Marcão | Corridas de madrugada, ajudar na oficina | Treino de resistência especial, história da última chance |
| Bia | Aceitar e vencer desafios | Combos novos, história rumo à seleção |
| Tuta | Rolês noturnos, treinar junto | Bônus de moral, a primeira vitória dele |
| Lívia | Encontros nas noites livres | Coração, cenas de romance, vozes no knockdown |
| Vó Zilda | Trabalho bem feito, jantar em casa | Moral, cenas da família, destino da padaria |

### Romance com a Lívia

Os dois se conhecem quando ela fotografa a primeira luta do Davi. O romance avança por encontros nas noites livres (praça, beira-rio, lanchonete), sempre disputando tempo com treino e descanso. O conflito central: ela quer fotografar o mundo, e ele está preso entre a padaria e o ringue.

### Finais

O final muda conforme três eixos: resultado da carreira, nível das relações e destino da padaria.

## História: os 5 arcos

A história anda por cinco arcos, cada um com uma luta principal marcada no calendário; os dias até ela são do jogador.

1. **Massa e Suor:** o garoto da padaria que nunca brigou descobre o boxe e é aceito pela Dona Cida. Primeira luta amadora, contra o Jaguar.
2. **Copa da Quebrada:** primeiro torneio e encontro com o Caio. A derrota para ele vira o motor do Davi. O romance com a Lívia começa.
3. **Estreia:** vida profissional e adversários mais fortes. A padaria corre perigo por causa do SuperMax, e as bolsas passam a ter um motivo maior.
4. **Fratura:** uma lesão grave, a vontade de desistir e o passado da Dona Cida revelado. Colegas e Lívia trazem o Davi de volta.
5. **Cinturão:** revanche com o Caio pelo título brasileiro, com todos os fios da história se fechando.

### Como a história se encaixa na rotina

- **Calendário:** cada capítulo mostra a próxima luta ("Copa da Quebrada: 40 dias").
- **Eventos com data e lugar:** por exemplo, o Caio aparece na academia numa terça às 18h.
- **Cenas por afinidade:** só surgem quando a relação chega a certo nível.
- **Histórias paralelas:** Marcão, Bia e Tuta têm jornadas próprias acompanhadas por quem passa tempo com eles.

## Arco 1 detalhado: Massa e Suor

O Arco 1 dura cerca de 25 dias de jogo e transforma o entregador tímido num boxeador amador, terminando na luta contra o Jaguar.

### Cena 1 — Quatro da manhã (prólogo e tutorial)

Padaria ainda escura. O jogador aprende os controles sovando massa e tirando a primeira fornada. Na volta da primeira entrega, aparece uma faixa na esquina: "Em breve: SuperMax, o maior mercado do bairro".

> **Vó Zilda:** "Esse pão aqui tem quarenta anos de bairro, Davi. Mercado nenhum faz igual."\
**Davi:** (olhando a faixa) "...Eu sei, vó."

*Libera:* sovar massa, entregas de bike, balcão.

### Cena 2 — A garagem da Dona Cida

Entre as entregas fiadas está uma garagem com um saco de pancada. Bia treina sozinha, e Dona Cida observa o Davi descarregar dois sacos de farinha de uma vez.

> **Dona Cida:** "Ombro bom. Pena que anda olhando pro chão."

Ela não convida. Só observa.

### Cena 3 — Noite de lutas na quadra

Davi entrega sanduíches num evento amador. Tuta perde em segundos. O apresentador lança um desafio: quem aguentar três minutos de pé contra o Jaguar leva 100 reais. Jaguar provoca: "Até o menino do pão tem mais coragem que vocês." Davi pensa na faixa do SuperMax e sobe.

*Gameplay (tutorial de luta):* Davi só sabe defender e esquivar; o objetivo é sobreviver 3 minutos. No último segundo sai um direto de reflexo. Um flash dispara: é a Lívia. Dona Cida está no fundo da quadra.

### Cena 4 — A proposta

Dona Cida aparece na padaria com o blog da Lívia aberto: "O entregador que não caiu".

> **Dona Cida:** "Você não sabe dar um soco. Nem um. Mas não caiu."\
**Davi:** "Eu só queria os cem reais..."\
**Dona Cida:** "Academia, seis da tarde. Atrasou um minuto, nem precisa vir."

*Escolha:* ir ou não ir. Se não for, a Vó Zilda convence o Davi no dia seguinte, e Dona Cida o recebe com corrida extra como castigo.

### Cena 5 — A academia vira família (gameplay livre)

O quadro mostra "Torneio Amador do Bairro: 21 dias". O loop completo é liberado.

- **Teste da Dona Cida:** mil jabs certos no saco antes de aprender o segundo golpe.
- **Marcão:** convite para correr às 5h antes do trabalho (missão opcional).
- **Bia:** desafio de combos no saco em 60 segundos.
- **Tuta:** vira o primeiro amigo. "Pelo menos você durou mais que eu, né?"

### Cena 6 — Lívia

A matéria viraliza no bairro, e ela procura o Davi na praça para pedir desculpas por ter postado sem perguntar.

> **Lívia:** "Olha sua cara aqui. Você parecia... outra pessoa."\
**Davi:** "Eu tava com medo."\
**Lívia:** "Não parece medo."

*Libera:* encontros noturnos com a Lívia.

### Cena 7 — A véspera

Vó Zilda entrega um calção costurado por ela, com "Padaria Zilda" bordado atrás.

> **Vó Zilda:** "Se vai apanhar, que pelo menos faça propaganda."

### A luta: Davi vs. Jaguar (amador, 3 rounds)

> **Plano da Dona Cida:** "Guarda alta. Jab. Deixa ele se cansar. No terceiro, vai no corpo."

1. **Round 1:** Jaguar pressiona; o desafio é manter a guarda e pontuar com o jab.
2. **Round 2:** knockdown e minijogo do Coração, com vozes de quem tem afinidade alta.
3. **Corner:** "Ele tá respirando pela boca. Agora."
4. **Round 3:** Jaguar sem fôlego; o ataque ao corpo libera o primeiro gancho do Davi.

*Resultado:* vitória por nocaute ou pontos. Se perder: "Você levantou. É isso que eu treino."

### Epílogo

Dona Cida escreve no quadro: "Copa da Quebrada: 40 dias". Bia cola ao lado o cartaz do favorito, Caio "Relâmpago" Duarte, invicto.

> **Bia:** "Esse aí vai te desmontar, garoto do pão."

## Escopo, tecnologia e questões em aberto

O primeiro marco é um protótipo do Arco 1, para testar se o loop de rotina e luta é divertido antes de produzir a história inteira.

### Protótipo (MVP)

- Um dia completo jogável no formato Punch Club: locais com o Davi andando, mapa do bairro, padaria, academia às 18h e noite livre.
- Cenas de trabalho (sovar massa, entregas, balcão) com estado da padaria; treino com golpes no tempo certo (saco, corda, manopla) e sparring.
- Atributos, barras do dia e notas de execução.
- Uma luta completa (Davi vs. Jaguar) com corner e knockdown.
- Um colega com afinidade (Tuta) e o primeiro encontro com a Lívia.

### Tecnologia

- Godot 4, com GDScript.
- Sprites em pixel art (ferramenta sugerida: Aseprite).
- Dados de treinos, tarefas e diálogos em arquivos JSON ou recursos do Godot, para balancear sem mexer no código.

### Questões em aberto

- [ ] Época do jogo: atual ou anos 2000?
- [ ] Nome da cidade ou bairro fictício.
- [ ] Lutas em 2D lateral puro ou com leve profundidade?
- [ ] Duração alvo da campanha completa.
