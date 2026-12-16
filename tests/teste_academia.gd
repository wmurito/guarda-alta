extends RefCounted

const Exploracao := preload("res://scripts/core/exploracao.gd")
const Rotinas := preload("res://scripts/core/rotinas.gd")
const Local := preload("res://scripts/cenas/local.gd")

var checar: Callable


func _ler(nome: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/" + nome + ".json"))


func executar(balance: Dictionary, verificar: Callable) -> void:
	checar = verificar
	var dados := balance.duplicate(true)
	dados.locais.academia.chance_figurante = 1
	var p := Progressao.new(dados)
	p.minuto = dados.dia.academia_minuto
	p.marcas.aceitou_cida = true
	p.local_atual = "academia"
	var locais := _ler("locais")
	var modelo := Exploracao.new(locais.academia, p, 300)
	_movimento(modelo, p)
	_elenco(modelo, p)
	_cena(locais, p)


func _movimento(m: Exploracao, p: Progressao) -> void:
	var inicio := m.posicao
	var dentro := Exploracao.vetor(m.local.adversaria)
	var subida := m.rota_elenco(inicio, dentro)
	var descida := m.rota_elenco(dentro, inicio)
	for i in m.local.escada.size():
		var degrau := Exploracao.vetor(m.local.escada[i])
		checar.call(subida[i] == degrau and descida[-2 - i] == degrau, "escada do elenco " + str(i))
	for i in 8:
		m.posicao = inicio
		var eixo := Vector2.from_angle(i * PI / 4)
		m.avancar(0.1, eixo)
		var esperado: Vector2 = inicio + eixo * p.balance.locais.velocidade_andar * 0.1
		checar.call(m.posicao.is_equal_approx(esperado), "velocidade uniforme na direção %d" % i)
	m.ir(Vector2(220, 0))
	m.avancar(10)
	checar.call(m.livre(m.posicao) and m.posicao.y < 174, "para na borda superior")
	m.posicao = inicio
	m.obstaculos.append(Rect2(250, 180, 5, 55))
	m.ir(Vector2(400, 206))
	m.avancar(5)
	checar.call(m.posicao.x < 250 and m.posicao.x >= 249, "passo longo não atravessa obstáculo")
	m.obstaculos.pop_back()
	for ponto in m.pontos:
		if not ponto.has("parada"):
			continue
		m.interagir(ponto)
		var chegou := m.avancar(10)
		checar.call(chegou == ponto and m.posicao == Exploracao.vetor(ponto.parada),
			"chega e interage em " + ponto.id)
		checar.call(m.esquerda == (ponto.olhar == "esq"), "orientação em " + ponto.id)
	checar.call(Rotinas.ordem(m.posicao) < m.local.frente.y, "dentro fica atrás da corda")
	m.ir(Vector2(510, 280))
	m.avancar(10)
	checar.call(m.posicao == Vector2(510, 280) and Rotinas.ordem(m.posicao) > m.local.frente.y,
		"desce a escada e fica na frente da corda")
	m.posicao = inicio
	m.ir(Vector2(585, 255))
	m.avancar(10)
	checar.call(m.posicao.x <= 462 and m.livre(m.posicao), "não atravessa a reentrância do ringue")


func _elenco(m: Exploracao, p: Progressao) -> void:
	var dados := _ler("rotinas")
	var falas: Dictionary = _ler("dialogos/ambiente").academia
	var r := Rotinas.new(p, dados, falas)
	m.posicao = Vector2(292, 212)
	r.atualizar(m)
	checar.call(r.posicoes.dona_cida != m.posicao, "Dona Cida cede o lugar")
	checar.call(not r.posicoes.has("marcao"), "sem Marcão antes da cena 5")
	m.posicao = Exploracao.vetor(m.local.inicio)
	p.marcas.viu_c5 = true
	p.minuto += 21
	r.atualizar(m)
	checar.call(not r.posicoes.has("marcao") and Exploracao.vetor(r.atividades.bia.posicao) == Vector2(262, 206),
		"Bia troca de ponto por minutos de jogo e Marcão espera as 19h")
	p.minuto = 1140
	r.atualizar(m)
	checar.call(r.posicoes.has("marcao"), "Marcão chega às 19h")
	checar.call(r.atividades.tuta.animacao == "sentado" and r.posicoes.bia.x == 262,
		"Bia fica no saco durante a pausa de Tuta")
	p.minuto += 10
	r.atualizar(m)
	checar.call(r.posicoes.bia.y < m.local.frente.y and r.posicoes.tuta.y < m.local.frente.y,
		"dupla retorna junta ao ringue")
	checar.call(r.posicoes.has("figurante") != r.posicoes.has("figurante_f"), "apenas um figurante")
	var ocupados := []
	for pos in r.posicoes.values():
		checar.call(not ocupados.has(pos), "posições exclusivas")
		ocupados.append(pos)
	r.conversar(7.9, true)
	checar.call(r.fala == "", "intervalo mínimo de silêncio")
	r.conversar(7.1, true)
	checar.call(r.fala in falas[r.falante], "fala vem do personagem visível")
	var frase := r.fala
	r.conversar(2.4, true)
	checar.call(r.fala == frase, "um balão ativo")
	r.conversar(0.2, true)
	checar.call(r.fala == "", "balão some após 2,5 s")
	p.balance.locais.academia.chance_figurante = 0
	r = Rotinas.new(p, dados, falas)
	r.atualizar(m)
	checar.call(not r.posicoes.has("figurante") and not r.posicoes.has("figurante_f"), "sem figurante")


func _cena(locais: Dictionary, p: Progressao) -> void:
	var cena := Local.new()
	cena.configurar(p, locais, _ler("interface_locais"))
	var atores := cena.atores
	var frente := cena.academia.frente
	var som := cena.academia.som
	for barra in ["Musica", "Ambiente", "Efeitos"]:
		checar.call(AudioServer.get_bus_index(barra) >= 0, "barramento " + barra)
	for canal: AudioStreamPlayer in som.get_children():
		var onda := canal.stream as AudioStreamWAV
		checar.call(onda != null and onda.get_length() > 0 and
			(onda.loop_mode == AudioStreamWAV.LOOP_FORWARD) == (canal.bus != &"Efeitos"),
			"áudio e repetição " + canal.stream.resource_path)
	var pos: Vector2 = atores.davi.position
	atores.davi.position = Vector2(48, 158)
	som._atenuar()
	var perto: float = som._fontes.rua.volume_db
	atores.davi.position = pos
	som._atenuar()
	checar.call(som._fontes.rua.volume_db < perto, "rua diminui longe da entrada")
	checar.call(frente.texture != null and atores.bia.z_index < frente.z_index
		and atores.davi.z_index > frente.z_index, "ordem real das camadas no ringue")
	var conversas := []
	cena.conversa.connect(func(ponto: Dictionary) -> void: conversas.append(ponto.id))
	for id in ["bia", "tuta", "marcao"]:
		var ponto := cena.modelo.escolher(atores[id].position - Vector2(0, 30))
		cena._destino(ponto)
		cena.atualizar(5)
		checar.call(not conversas.is_empty() and conversas.back() == id, "clique e conversa com " + id)
	var ids := []
	cena.atividade.connect(func(id: String, _nome: String) -> void: ids.append(id))
	for ponto in cena.modelo.pontos:
		if ponto.has("atividade"):
			cena.modelo.interagir(ponto)
			cena.atualizar(10)
			checar.call(ids.back() == ponto.atividade, "treino no destino " + ponto.id)
	var pes: Vector2 = atores.davi.position
	cena.academia.treinar("manopla")
	var painel := preload("res://scripts/cenas/cena_treino.gd").new()
	painel.configurar(p, "manopla", atores)
	painel.acerto.connect(cena.academia.acerto)
	painel._process(painel._inicio)
	painel._process(painel.treino.intervalo / 2)
	painel.treino.responder(painel.treino.pedido())
	painel._mostrar_resultado()
	cena.academia.atualizar(0.1, true)
	checar.call(cena.academia._impacto > 0 and atores.davi.visible and atores.dona_cida.visible,
		"acerto dispara a reação sem ocultar os atores")
	painel.free()
	cena.pano_de_fundo(false)
	checar.call(atores.davi.position == pes and atores.davi.frame == 0, "repouso no mesmo lugar")
	cena.abrir("padaria", true)
	checar.call(cena.academia == null and atores.davi.animation == &"parado", "volta à vista lateral")
	cena.free()
