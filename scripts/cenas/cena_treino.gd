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
const PELE := Color("#c17c54")
const LUVA := Color("#ff6357")
const OURO := Color("#ffcd6b")
const VERDE := Color("#61e8bc")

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
	draw_rect(Rect2(0, 0, 600, 290), Color("#44354b"))
	for x in range(0, 600, 100):
		draw_rect(Rect2(x, 0, 4, 222), Color("#382d43"))
	draw_rect(Rect2(0, 222, 600, 68), Color("#30283e"))
	for y in [115, 145, 175]:
		draw_rect(Rect2(0, y, 600, 4), Color("#92525b"))
	draw_rect(Rect2(24, 18, 218, 82), TINTA)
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
		_manopla(fase, movimento, sinal)
		if _inicio > 0:
			_texto(250, 40, 340, "Use as setas quando a manopla ficar verde", 14, VERDE)
		_texto(0, 251, 600, "Dona Cida", 12, OURO)
		_texto(0, 275, 600, _fala, 16, Color.WHITE)
		return
	if treino.id == "saco":
		_saco(fase, movimento, sinal)
	else:
		_corda(fase, movimento, sinal)
	var dica := "Golpeie quando o saco voltar ao centro" if treino.id == "saco" else "Pule quando a corda chegar aos pés"
	_texto(0, 275, 600, dica, 16, sinal)


func _davi(x: float, y: float, salto: float) -> void:
	for lado in [-1, 1]:
		var quadril := Vector2(x + lado * 9, y + 54)
		var joelho := Vector2(x + lado * 18 + salto * 12, y + 78 - salto * 8)
		var pe := Vector2(x + lado * 24, y + 104)
		draw_polyline(PackedVector2Array([quadril, joelho, pe]), TINTA, 13)
		draw_rect(Rect2(pe.x - 6, pe.y, 21, 8), OURO)
	draw_rect(Rect2(x - 20, y, 40, 51), VERDE)
	draw_rect(Rect2(x - 21, y + 41, 42, 19), TINTA)
	draw_rect(Rect2(x - 15, y - 34, 30, 34), PELE)
	draw_rect(Rect2(x - 17, y - 39, 34, 13), TINTA)
	draw_rect(Rect2(x + 7, y - 20, 5, 5), TINTA)


func _saco(fase: float, movimento: float, sinal: Color) -> void:
	var angulo := (1.0 + cos(TAU * fase)) * 0.23
	var centro := Vector2(448, 0) + Vector2(sin(angulo), cos(angulo)) * 134
	draw_line(Vector2(448, 0), Vector2(448, 230), sinal, 3)
	draw_line(Vector2(448, 0), centro, TINTA, 6)
	draw_set_transform(centro * Vector2(size.x / 600.0, 1), -angulo, Vector2(size.x / 600.0, 1))
	draw_rect(Rect2(-29, -64, 58, 128), Color("#a83e4e"))
	for y in [-56, 42]:
		draw_rect(Rect2(-29, y, 58, 14), TINTA)
	draw_circle(Vector2.ZERO, 15, sinal)
	draw_circle(Vector2.ZERO, 9, TINTA)
	draw_set_transform(Vector2.ZERO, 0, Vector2(size.x / 600.0, 1))
	_golpear(movimento)


func _golpear(movimento: float) -> void:
	_davi(326 + movimento * 7, 120, 0)
	for lado in [-1, 1]:
		var ativo: bool = lado == (1 if _acao == "direto" else -1)
		var t := movimento if ativo else 0.0
		var ombro := Vector2(326 + lado * 15, 132)
		var mao := Vector2(364 + lado * 10, 108 + lado * 8).lerp(Vector2(423, 131), t)
		var cotovelo := Vector2(341 + lado * 13, 164).lerp(Vector2(378, 132), t)
		if _acao == "gancho":
			mao.y += t * 14
			cotovelo.y += t * 28
		draw_polyline(PackedVector2Array([ombro, cotovelo, mao]), PELE, 11)
		draw_circle(mao, 13, LUVA)
	_brilho(Vector2(426, 145 if _acao == "gancho" else 132))


func _manopla(fase: float, movimento: float, sinal: Color) -> void:
	var esperando := _inicio > 0 or treino.terminou()
	var alcance := 0.0 if esperando else sin(PI * fase)
	var impacto := movimento if _resultado in ["perfeito", "bom"] else 0.0
	var x := 512 + impacto * 5
	for lado in [-1, 1]:
		var pe := Vector2(x + lado * 25, 229)
		draw_line(Vector2(x + lado * 10, 163), pe, TINTA, 16)
		draw_rect(Rect2(pe.x - 16, 226, 24, 8), Color.WHITE)
	draw_rect(Rect2(x - 22, 115, 44, 58), Color("#985fa4"))
	draw_rect(Rect2(x - 22, 154, 44, 6), OURO)
	draw_circle(Vector2(x + 19, 82), 13, TINTA)
	draw_rect(Rect2(x - 16, 82, 32, 33), Color("#995940"))
	draw_rect(Rect2(x - 17, 74, 36, 16), TINTA)
	draw_rect(Rect2(x - 17, 87, 36, 5), OURO)
	draw_rect(Rect2(x - 12, 97, 5, 4), TINTA)
	for lado in [-1, 1]:
		var ativa: bool = lado == (1 if treino.pedido() == "direto" else -1)
		var mao := Vector2(474, 129 + lado * 28)
		var alvo := Vector2(436 + impacto * 9, 145 if treino.pedido() == "gancho" else 131)
		if ativa:
			mao = mao.lerp(alvo, alcance)
		draw_line(Vector2(x + lado * 13, 127), mao, Color("#995940"), 12)
		draw_circle(mao, 19, TINTA)
		draw_circle(mao, 15, sinal if ativa and not esperando else Color("#806982"))
		draw_circle(mao, 7, TINTA)
	_golpear(movimento)


func _corda(fase: float, movimento: float, sinal: Color) -> void:
	var y := 120 - 34 * movimento
	var arco := -cos(TAU * fase)
	var alcance := 83 + movimento * 34 * maxf(arco, 0)
	var pontos := PackedVector2Array()
	for i in range(33):
		var a := PI * i / 32.0
		pontos.append(Vector2(414 + cos(a) * 68, y + 36 + sin(a) * arco * alcance))
	if fase < 0.5:
		draw_polyline(pontos, sinal, 4)
	_davi(414, y, movimento)
	for lado in [-1, 1]:
		draw_line(Vector2(414 + lado * 16, y + 9), Vector2(414 + lado * 68, y + 36), PELE, 10)
	if fase >= 0.5:
		draw_polyline(pontos, sinal, 4)
	draw_line(Vector2(370, 239), Vector2(463, 239), sinal, 3)
	_brilho(Vector2(452, 221))


func _brilho(centro: Vector2) -> void:
	if _resultado != "perfeito" or _animacao <= 0:
		return
	for i in 8:
		var raio := Vector2.from_angle(i * TAU / 8)
		draw_line(centro + raio * 15, centro + raio * (45 - 25 * _animacao / _tempo_acao), OURO, 3)
