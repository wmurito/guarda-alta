extends Control
## Treino integrado à academia. A animação segue o relógio da regra de acerto.

signal finished(score: float)

const Timing := preload("res://scripts/core/timing_golpe.gd")
const TECLAS := {"ui_left": "jab_combo", "ui_up": "direto", "ui_right": "gancho"}
const PEDIDOS := {
	"jab": "ESPAÇO   Jab", "jab_combo": "←   Jab", "direto": "↑   Direto",
	"gancho": "→   Gancho", "pulo": "ESPAÇO   Pular",
}
const TINTA := Color("#211c31")
const Personagem := preload("res://scripts/arte/personagem.gd")
const LUVA := Color("#ff6357")
const OURO := Color("#ffcd6b")
const VERDE := Color("#61e8bc")

var _cenario := preload("res://scripts/arte/cenario.gd").new()
var _atores := Node2D.new()
var _davi := Personagem.new()
var _cida: Personagem
var _frente := Node2D.new()
var _pontos := PackedVector2Array()
var _cor_corda: Color
var treino: Timing
var _acao := ""
var _tempo_acao: float
var _animacao := 0.0
var _resultado := ""
var _aviso := 0.0
var _tempo_resultado: float
var _encerrado := false
var _falas: Dictionary
var _fala := ""
var _inicio := 0.0
var _fim := 0.0
var _nota := ""


func configurar(p: Progressao, id: String) -> void:
	custom_minimum_size = Vector2(0, 290)
	treino = Timing.new(p, id)
	_tempo_acao = p.balance.timing_golpe.tempo_acao
	_tempo_resultado = p.balance.timing_golpe.tempo_resultado
	if id == "manopla":
		var dados: Dictionary = p.balance.atividades.manopla.treino
		_inicio = dados.tempo_inicio
		_fim = dados.tempo_fim
		_falas = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos/manopla.json"))
		_fala = _falas.inicio.pick_random()
	_cenario.configurar("academia")
	add_child(_cenario)
	add_child(_atores)
	if id == "manopla":
		_cida = Personagem.new()
		_cida.configurar("dona_cida")
		_cida.position = Vector2(512, 234)
		_atores.add_child(_cida)
	_davi.configurar("davi")
	_davi.position = Vector2(414 if id == "corda" else 326, 232)
	_atores.add_child(_davi)
	_atores.add_child(_frente)
	_frente.z_index = 2
	_frente.draw.connect(_efeitos)
	resized.connect(_ajustar_largura)
	_ajustar_largura()
	_atualizar_sprites()


func _ajustar_largura() -> void:
	_cenario.ajustar(size, 68)
	_atores.position.y = _cenario.piso() - 232
	_atores.scale.x = size.x / 600.0 if size.x > 0 else 1.0


func _atualizar_sprites() -> void:
	var fase := 1.0 - _animacao / _tempo_acao
	if treino.id == "corda":
		_davi.sincronizar("pular_corda", fase if _animacao > 0 else 0.0)
	elif _animacao > 0:
		_davi.sincronizar("jab" if _acao == "jab_combo" else _acao, fase)
	else:
		_davi.repetir("parado")
	if _cida != null:
		if _inicio > 0 or treino.terminou():
			_cida.repetir("parada")
		elif _animacao > 0 and _resultado in ["perfeito", "bom"]:
			_cida.sincronizar("manopla_impacto", fase)
		else:
			_cida.sincronizar("manopla_segurar", treino.tempo / treino.intervalo)
	_frente.queue_redraw()


func _unhandled_input(evento: InputEvent) -> void:
	if _inicio > 0 or treino.terminou() or treino.resultado != "":
		return
	var acao := ""
	if treino.id != "manopla" and evento.is_action_pressed("ui_accept"):
		acao = "pulo" if treino.id == "corda" else "jab"
	elif treino.id != "corda":
		for entrada in TECLAS:
			if evento.is_action_pressed(entrada):
				acao = TECLAS[entrada]
				if treino.id == "manopla" and acao == "jab_combo":
					acao = "jab"
				break
	if acao == "":
		return
	get_viewport().set_input_as_handled()
	treino.responder(acao)
	_acao = acao
	_animacao = _tempo_acao
	_mostrar_resultado()


func _mostrar_resultado(atraso: bool = false) -> void:
	_resultado = treino.resultado
	_aviso = _tempo_resultado
	if treino.id == "manopla":
		var grupos := {"perfeito": "acerto_perfeito", "bom": "acerto", "erro": "erro"}
		_fala = _falas["lento" if atraso else grupos[_resultado]].pick_random()
	queue_redraw()


func _process(delta: float) -> void:
	_avancar(delta)
	if not _encerrado:
		_atualizar_sprites()


func _avancar(delta: float) -> void:
	if _encerrado:
		return
	if _inicio > 0:
		_inicio = maxf(0, _inicio - delta)
		if _inicio == 0:
			_fala = _falas.chamadas[treino.pedido()].pick_random()
			queue_redraw()
		return
	_aviso = maxf(0, _aviso - delta)
	_animacao = maxf(0, _animacao - delta)
	if not treino.terminou():
		var anterior := treino.resultado
		var indice := treino.indice
		treino.avancar(delta)
		if indice != treino.indice and not treino.terminou() and treino.id == "manopla":
			_fala = _falas.chamadas[treino.pedido()].pick_random()
			_aviso = 0
		if (anterior == "" or indice != treino.indice) and treino.resultado != "":
			_mostrar_resultado(true)
	if treino.terminou() and _aviso <= 0:
		if _fim > 0:
			if _nota == "":
				_nota = treino.nota()
				_fala = _falas.fim[_nota]
				queue_redraw()
			_fim = maxf(0, _fim - delta)
			return
		_encerrado = true
		set_process(false)
		set_process_unhandled_input(false)
		finished.emit(treino.pontuacao())
		return
	queue_redraw()


func _texto(x: int, y: int, largura: int, texto: String, tamanho: int, cor: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)


func _draw() -> void:
	draw_set_transform(Vector2.ZERO, 0, Vector2(size.x / 600.0, 1))
	draw_rect(Rect2(0, 241, 600, 49), TINTA)
	draw_rect(Rect2(24, 18, 218, 82), TINTA)
	draw_rect(Rect2(24, 100, 218, 113), Color("#211c31cf"))
	_texto(24, 43, 218, "ACADEMIA ESTRELA", 13, OURO)
	var pedido: String = PEDIDOS[treino.pedido()]
	if treino.id == "manopla":
		if _inicio > 0:
			pedido = "Manopla"
		elif treino.terminou():
			pedido = "Nota " + treino.nota()
		elif treino.pedido() == "jab":
			pedido = PEDIDOS.jab_combo
	_texto(24, 78, 218, pedido, 21, Color.WHITE)
	_texto(12, 132, 238, "Repetição %d/%d" % [mini(treino.indice + 1, treino.total), treino.total], 16, Color.WHITE)
	_texto(12, 159, 238, "Acertos  %d" % treino.acertos, 15, VERDE)
	if _aviso > 0:
		var cor := LUVA if _resultado == "erro" else OURO if _resultado == "perfeito" else VERDE
		_texto(12, 203, 238, _resultado.capitalize(), 22, cor)
	var fase := 0.5 if treino.terminou() else treino.tempo / treino.intervalo
	var movimento := sin(PI * _animacao / _tempo_acao)
	var na_janela := absf(treino.tempo - treino.intervalo / 2.0) <= treino.janela()
	var sinal := VERDE if na_janela and treino.resultado == "" else OURO
	if treino.id == "manopla":
		if _inicio > 0:
			_texto(250, 40, 340, "Use as setas quando a manopla ficar verde", 14, VERDE)
		_texto(0, 251, 600, "Dona Cida", 12, OURO)
		_texto(0, 275, 600, _fala, 16, Color.WHITE)
		return
	if treino.id == "saco":
		_saco(fase, sinal)
	else:
		_corda(fase, movimento, sinal)
	var dica := "Golpeie quando o saco voltar ao centro" if treino.id == "saco" else "Pule quando a corda chegar aos pés"
	_texto(0, 275, 600, dica, 16, sinal)


func _saco(fase: float, sinal: Color) -> void:
	var angulo := (1.0 + cos(TAU * fase)) * 0.23
	var centro := Vector2(448, _atores.position.y) + Vector2(sin(angulo), cos(angulo)) * 134
	draw_line(Vector2(448, 0), Vector2(448, 230), sinal, 3)
	draw_line(Vector2(448, 0), centro, TINTA, 6)
	draw_set_transform(centro * Vector2(size.x / 600.0, 1), -angulo, Vector2(size.x / 600.0, 1))
	draw_rect(Rect2(-29, -64, 58, 128), Color("#a83e4e"))
	for y in [-56, 42]:
		draw_rect(Rect2(-29, y, 58, 14), TINTA)
	draw_circle(Vector2.ZERO, 15, sinal)
	draw_circle(Vector2.ZERO, 9, TINTA)
	draw_set_transform(Vector2.ZERO, 0, Vector2(size.x / 600.0, 1))


func _corda(fase: float, movimento: float, sinal: Color) -> void:
	var y := 120 - 34 * movimento
	var arco := -cos(TAU * fase)
	var alcance := 83 + movimento * 34 * maxf(arco, 0)
	_pontos.clear()
	_cor_corda = sinal
	for i in range(33):
		var a := PI * i / 32.0
		_pontos.append(Vector2(414 + cos(a) * 68, y + 36 + sin(a) * arco * alcance))
	if fase < 0.5:
		draw_set_transform(_atores.position, 0, _atores.scale)
		draw_polyline(_pontos, sinal, 4)
		draw_set_transform(Vector2.ZERO, 0, _atores.scale)
	draw_line(Vector2(370, 239), Vector2(463, 239), sinal, 3)


func _efeitos() -> void:
	var centro := Vector2(426, 145 if _acao == "gancho" else 132)
	if treino.id == "corda":
		if treino.tempo >= treino.intervalo / 2.0 and not _pontos.is_empty():
			_frente.draw_polyline(_pontos, _cor_corda, 4)
		centro = Vector2(452, 221)
	if _cida != null and _cida.animation != &"parada":
		var alvo := Vector2(474, 102).lerp(Vector2(436, 132), sin(PI * treino.tempo / treino.intervalo))
		if treino.resultado == "" and absf(treino.tempo - treino.intervalo / 2.0) <= treino.janela():
			_frente.draw_arc(alvo, 21, 0, TAU, 24, VERDE, 4)
	if _resultado != "perfeito" or _animacao <= 0:
		return
	for i in 8:
		var raio := Vector2.from_angle(i * TAU / 8)
		_frente.draw_line(centro + raio * 15, centro + raio * (45 - 25 * _animacao / _tempo_acao), OURO, 3)
