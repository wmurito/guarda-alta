extends Node2D
## Atores e cordas compartilham a profundidade dos pés em pixels do cenário.

const Rotinas := preload("res://scripts/core/rotinas.gd")
const Exploracao := preload("res://scripts/core/exploracao.gd")
const Personagem := preload("res://scripts/arte/personagem.gd")

const Pendulo := preload("res://scripts/core/pendulo.gd")
var _sacos: Array[Sprite2D] = []
var _pendulos: Array[Pendulo] = []
var _atingido: Sprite2D
var _piscar := false
var som := preload("res://scripts/cenas/som_academia.gd").new()
var rotinas: Rotinas
var atores: Dictionary
var frente := Sprite2D.new()
var _modelo: Exploracao
var _cfg: Dictionary
var _velocidade: float
var _tempo := 0.0
var _impacto := 0.0
var _efeitos := Node2D.new()
var _destinos := {}
var _ultimas := {}
var _transicoes := {}
var _tuta := Node2D.new()


func configurar(p: Progressao, modelo: Exploracao, elenco: Dictionary) -> void:
	_modelo = modelo
	_velocidade = p.balance.locais.velocidade_andar
	_cfg = p.balance.locais.academia
	atores = elenco
	var dados_sacos: Dictionary = modelo.local.sacos
	for x in dados_sacos.centros:
		var saco := Sprite2D.new()
		saco.texture = load("res://assets/cenarios/academia_34/saco_%d.png" % x)
		saco.centered = false
		saco.offset.x = dados_sacos.deslocamento
		saco.position = Vector2(x, dados_sacos.altura_corrente)
		saco.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(saco)
		_sacos.append(saco)
		_pendulos.append(Pendulo.new(_cfg.pendulo))
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/rotinas.json"))
	var falas: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos/ambiente.json"))
	rotinas = Rotinas.new(p, dados, falas.academia)
	var camada: Dictionary = modelo.local.frente
	frente.texture = load("res://assets/cenarios/%s/%s" % [modelo.local.cenario, camada.arquivo])
	frente.centered = false
	frente.z_index = camada.y
	add_child(frente)
	for id in dados.keys() + ["davi"]:
		var ator := Personagem.new()
		ator.configurar(id)
		add_child(ator)
		atores[id] = ator
		var sombra := Node2D.new()
		sombra.show_behind_parent = true
		ator.add_child(sombra)
		sombra.draw.connect(_sombra.bind(sombra))
	add_child(som)
	som.configurar(_cfg.som, atores)
	atores.tuta.add_child(_tuta)
	_tuta.draw.connect(_acessorios)
	_efeitos.z_index = 370
	add_child(_efeitos)
	_efeitos.draw.connect(_ambiente)
	atualizar(0, true)


func _sombra(no: Node2D) -> void:
	no.draw_set_transform(Vector2.ZERO, 0, Vector2(1, 0.24))
	no.draw_circle(Vector2.ZERO, 19, Color("#21142a88"))


func repouso() -> void:
	atores.davi.repetir("parado_34")


func treinar(id: String) -> void:
	som.treinar(id)
	rotinas.treino = id
	rotinas.reservado = ""
	_impacto = 0
	position = Vector2.ZERO
	repouso()
	atualizar(0, true)


func efeito(nome: String) -> void:
	if nome == "fraco" and rotinas.treino == "saco":
		_pendulos[_indice_saco()].golpear(nome)
	som.tocar(nome)


func _indice_saco() -> int:
	return int(atores.davi.position.x > _sacos[0].position.x)


func acerto(nota: String = "bom") -> void:
	_impacto = _cfg.tempo_impacto
	_atingido = null
	if rotinas.treino == "saco":
		var indice := _indice_saco()
		_atingido = _sacos[indice]
		som.tocar(nota)
		_pendulos[indice].golpear(nota)
		_piscar = _cfg.impacto.ativo and _cfg.impacto.piscar
	elif rotinas.treino in ["sparring", "manopla"]:
		som.tocar("luva")
	_efeitos.queue_redraw()


func atualizar(delta: float, pode_falar: bool) -> void:
	var anterior := sin(_tempo * 9)
	_tempo += delta
	if _tuta.visible and anterior > 0 and sin(_tempo * 9) <= 0:
		som.tocar("corda")
	rotinas.atualizar(_modelo)
	rotinas.conversar(delta, pode_falar)
	for id: String in atores:
		var ator: Personagem = atores[id]
		ator.visible = rotinas.posicoes.has(id)
		if not ator.visible:
			continue
		var alvo: Vector2 = rotinas.posicoes[id]
		if id == "davi":
			ator.position = alvo.round()
			ator.flip_h = _modelo.esquerda
			if rotinas.treino == "":
				if _modelo.andando:
					ator.repetir("andar_luvas")
				else:
					repouso()
		else:
			_animar(id, ator, alvo, delta)
			if ator.animation == &"andar":
				for ponto in _modelo.pontos:
					if ponto.id == id:
						ponto.ret = [ator.position.x - 18, ator.position.y - 70, 36, 71]
		ator.z_index = Rotinas.ordem(ator.position)
	_impacto = maxf(0, _impacto - delta)
	for i in _sacos.size():
		_pendulos[i].avancar(delta)
		_sacos[i].rotation = _pendulos[i].angulo
		_sacos[i].modulate = Color(2, 2, 2) if _piscar and _sacos[i] == _atingido else Color.WHITE
	_piscar = false
	var efeito: Dictionary = _cfg.impacto
	var tremer: bool = efeito.ativo and _impacto > _cfg.tempo_impacto * (1 - efeito.fracao_tremida)
	position.x = roundf(_cfg.tremida * sin(_impacto * efeito.frequencia_tremida)) if tremer else 0
	_efeitos.queue_redraw()
	_tuta.queue_redraw()


func _animar(id: String, ator: Personagem, alvo: Vector2, delta: float) -> void:
	var tarefa: Dictionary = rotinas.atividades[id]
	var anim: String = tarefa.animacao
	if id == "tuta" and anim == "sparring" and alvo.y > frente.z_index:
		anim = "corda"
	if id == "tuta":
		_tuta.visible = false
	if id == "bia" and rotinas.treino == "sparring" and ator.position == alvo:
		ator.position = alvo
		ator.flip_h = true
		ator.modulate.a = 1
		return
	if _ultimas.has(id) and ator.sprite_frames.has_animation("andar") and _ultimas[id] != alvo:
		if not _destinos.has(id):
			_destinos[id] = _modelo.rota_elenco(ator.position, alvo)
	if _destinos.has(id):
		var rota: Array[Vector2] = _destinos[id]
		var distancia := delta * _velocidade
		ator.repetir("andar")
		while not rota.is_empty():
			var passo := rota[0]
			if passo.x != ator.position.x:
				ator.flip_h = passo.x < ator.position.x
			var antes := ator.position
			ator.position = antes.move_toward(passo, distancia)
			if ator.position != passo:
				return
			distancia = maxf(0, distancia - antes.distance_to(passo))
			rota.pop_front()
		_ultimas[id] = ator.position
		_destinos.erase(id)
		return
	if _ultimas.has(id) and _ultimas[id] != alvo and rotinas.treino == "":
		_transicoes[id] = 0.0
	_ultimas[id] = alvo
	if _transicoes.has(id) and rotinas.treino == "":
		var fase := minf(1, _transicoes[id] + delta / _cfg.tempo_transicao)
		_transicoes[id] = fase
		ator.modulate.a = absf(1 - 2 * fase)
		if fase < 0.5:
			return
		if fase >= 1:
			_transicoes.erase(id)
	else:
		ator.modulate.a = 1
	ator.position = alvo.round()
	ator.flip_h = tarefa.olhar == "esq"
	if id == "bia" and _modelo.no_ringue():
		ator.flip_h = true
	if id == "dona_cida":
		if rotinas.treino == "manopla":
			ator.flip_h = rotinas.posicoes.davi.x < alvo.x
			return
		var foco: Vector2 = rotinas.posicoes.davi
		if rotinas.treino == "" and alvo.x > _modelo.local.acesso[0]:
			foco = rotinas.posicoes.bia
		ator.flip_h = foco.x < alvo.x
	if id == "tuta":
		_tuta.visible = anim == "corda"
		if anim == "corda":
			ator.sincronizar("sparring", 0)
			ator.position.y -= roundf(6 * maxf(0, sin(_tempo * 9)))
			return
		if anim == "sentado":
			ator.flip_h = false
	ator.repetir(anim)


func _acessorios() -> void:
	var curva := PackedVector2Array()
	for i in 33:
		var a := PI * i / 32
		curva.append(Vector2(23 * cos(a), -34 + 41 * sin(a) * sin(_tempo * 9)))
	_tuta.draw_polyline(curva, Color("#211c31"), 1)


func _ambiente() -> void:
	if _cfg.ambiente:
		for x in [205, 425]:
			var brilho := 0.026 + 0.008 * sin(_tempo * 4 + x)
			for raio in [16, 28, 46]:
				_efeitos.draw_circle(Vector2(x, 38), raio, Color(1, 0.77, 0.35, brilho))
		for i in 52:
			var y := fposmod(i * 51 - _tempo * (3 + i % 5), 310)
			var x := fposmod(i * 197 + sin(_tempo + i) * 5, 640)
			_efeitos.draw_rect(Rect2(roundf(x), roundf(y), 1, 1), Color("#ffdea875"))
	if _impacto <= 0:
		return
	var fase: float = 1 - _impacto / _cfg.tempo_impacto
	var pos: Vector2 = atores.davi.position
	if _atingido and _cfg.impacto.ativo:
		var contato := _atingido.position + Exploracao.vetor(_modelo.local.sacos.contato)
		var total := int(_cfg.impacto.poeira)
		for i in total:
			var rumo := Vector2.LEFT.rotated(PI * (i + 1) / (total + 1))
			var poeira: Vector2 = contato + rumo * fase * _cfg.impacto.velocidade
			_efeitos.draw_rect(Rect2(poeira.round(), Vector2(2, 2)), Color(1, 0.85, 0.55, 1 - fase))
	var texto := "+1 Técnica"
	var ponto := pos + Vector2(-40, -76 - roundf(fase * 26))
	_efeitos.draw_string_outline(ThemeDB.fallback_font, ponto, texto, 1, 80, 13, 4, Color("#211c31"))
	_efeitos.draw_string(ThemeDB.fallback_font, ponto, texto, 1, 80, 13, Color("#ffde80"))
