extends Node2D
## Atores e cordas compartilham a profundidade dos pés em pixels do cenário.

const Rotinas := preload("res://scripts/core/rotinas.gd")
const Exploracao := preload("res://scripts/core/exploracao.gd")
const Personagem := preload("res://scripts/arte/personagem.gd")

var rotinas: Rotinas
var atores: Dictionary
var frente := Sprite2D.new()
var _modelo: Exploracao
var _cfg: Dictionary
var _velocidade: float
var _tempo := 0.0
var _impacto := 0.0
var _efeitos := Node2D.new()
var _ultimas := {}
var _transicoes := {}
var _tuta := Node2D.new()


func configurar(p: Progressao, modelo: Exploracao, elenco: Dictionary) -> void:
	_modelo = modelo
	_velocidade = p.balance.locais.velocidade_andar
	_cfg = p.balance.locais.academia
	atores = elenco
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
	atores.davi.sincronizar("sombra", 0)


func treinar(id: String) -> void:
	rotinas.treino = id
	rotinas.reservado = ""
	_impacto = 0
	position = Vector2.ZERO
	repouso()
	atualizar(0, true)


func acerto() -> void:
	_impacto = _cfg.tempo_impacto


func atualizar(delta: float, pode_falar: bool) -> void:
	_tempo += delta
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
		ator.z_index = Rotinas.ordem(ator.position)
	_impacto = maxf(0, _impacto - delta)
	position.x = roundf(_cfg.tremida * sin(_impacto * 90)) if _impacto > _cfg.tempo_impacto * 0.8 else 0
	_efeitos.queue_redraw()
	_tuta.queue_redraw()


func _animar(id: String, ator: Personagem, alvo: Vector2, delta: float) -> void:
	var tarefa: Dictionary = rotinas.atividades[id]
	var anim: String = tarefa.animacao
	if id == "tuta" and anim == "sparring" and alvo.y > frente.z_index:
		anim = "corda"
	if id == "bia" and rotinas.treino == "sparring":
		ator.position = alvo
		ator.flip_h = true
		ator.modulate.a = 1
		return
	if _ultimas.has(id) and ator.sprite_frames.has_animation("andar") and ator.position != alvo:
		ator.flip_h = alvo.x < ator.position.x
		ator.repetir("andar")
		ator.position = ator.position.move_toward(alvo, delta * _velocidade)
		_ultimas[id] = alvo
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
		ator.self_modulate.a = 0 if anim == "sentado" else 1
		_tuta.visible = anim != "sparring"
		if anim == "corda":
			ator.sincronizar("sparring", 0)
			ator.position.y -= roundf(6 * maxf(0, sin(_tempo * 9)))
			return
		if anim == "sentado":
			ator.sincronizar("sparring", 0.6)
			return
	ator.repetir(anim)


func _acessorios() -> void:
	var ator: Personagem = atores.tuta
	if ator.position.y < frente.z_index:
		# A tira disponível é de sparring. Apoia o tronco no banco e dobra as pernas.
		var quadro := ator.sprite_frames.get_frame_texture("sparring", 0)
		_tuta.draw_set_transform(Vector2.ZERO, 0, Vector2(-1, 1))
		_tuta.draw_texture_rect_region(quadro, Rect2(-30, -68, 60, 42), Rect2(0, 0, 60, 42))
		for x in [-6, 5]:
			var perna := PackedVector2Array([Vector2(x, -29), Vector2(x + 5, -22), Vector2(x + 4, -9)])
			_tuta.draw_polyline(perna, Color("#211c31"), 9)
			_tuta.draw_polyline(perna, Color("#d28950"), 5)
			_tuta.draw_rect(Rect2(x + 1, -13, 7, 8), Color("#efdeb4"))
			_tuta.draw_rect(Rect2(x, -7, 12, 5), Color("#211c31"))
			_tuta.draw_rect(Rect2(x + 1, -6, 10, 3), Color("#efe2be"))
		return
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
	for i in 9:
		var poeira := Vector2((i - 4) * (2 + 4 * fase), -fase * (9 + i % 4 * 6))
		_efeitos.draw_rect(Rect2(pos + poeira, Vector2(2, 2)), Color(1, 0.85, 0.55, 1 - fase))
	var texto := "+1 Técnica"
	var ponto := pos + Vector2(-40, -76 - roundf(fase * 26))
	_efeitos.draw_string_outline(ThemeDB.fallback_font, ponto, texto, 1, 80, 13, 4, Color("#211c31"))
	_efeitos.draw_string(ThemeDB.fallback_font, ponto, texto, 1, 80, 13, Color("#ffde80"))
