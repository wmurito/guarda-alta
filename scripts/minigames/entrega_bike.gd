extends Control

signal finished(score: float)

const Percurso := preload("res://scripts/core/percurso_bike.gd")
const X_BIKE := 98
const TINTA := Color("#201e34")
const OURO := Color("#ffca61")

var percurso: Percurso
var _titulo: String


func configurar(config: Dictionary, titulo: String) -> void:
	percurso = Percurso.new(config)
	_titulo = titulo


func _input(evento: InputEvent) -> void:
	if evento.is_action_pressed("ui_up"):
		percurso.mudar_faixa(-1)
	elif evento.is_action_pressed("ui_down"):
		percurso.mudar_faixa(1)


func _process(delta: float) -> void:
	if percurso.terminou():
		return
	percurso.avancar(delta, Input.is_action_pressed("ui_right"))
	if percurso.terminou():
		finished.emit(percurso.pontuacao())
	else:
		queue_redraw()


func _altura(faixa: int) -> int:
	return 128 + int(186.0 * (faixa + 0.5) / percurso.config.faixas)


func _texto(x: int, y: int, texto: String, cor: Color = Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 15, cor)


func _draw() -> void:
	if percurso.terminou():
		return
	var c := percurso.config
	var deslocamento := int(percurso.distancia)
	draw_rect(Rect2(Vector2.ZERO, size), TINTA)
	_texto(14, 24, _titulo, OURO)
	_texto(178, 24, "Pedido %d/%d" % [percurso.rota + 1, c.rotas.size()])
	_texto(309, 24, "%.1f s" % percurso.restante)
	_texto(400, 24, "Válidas: %d" % percurso.acertos)
	_texto(520, 24, "Batida!" if percurso.bateu else percurso.resultado, OURO)
	draw_rect(Rect2(0, 34, 640 * percurso.distancia / c.distancia, 4), OURO)
	draw_rect(Rect2(0, 42, 640, 86), Color("#ffae80"))
	for i in range(10):
		var x := i * 80 - int(deslocamento / 3.0) % 80
		var y := 60 + (i + int(deslocamento / 240.0)) % 3 * 12
		draw_rect(Rect2(x, y, 76, 128 - y), Color("#77516b"))
		for j in range(3):
			draw_rect(Rect2(x + 10 + j * 21, y + 8, 12, 16), OURO)
	draw_rect(Rect2(0, 128, 640, 186), Color("#42435c"))
	for i in range(1, int(c.faixas)):
		var y := 128 + int(186.0 * i / c.faixas)
		for x in range(-deslocamento % 64, 640, 64):
			draw_rect(Rect2(x, y, 32, 2), Color("#9794ac"))
	var destino := X_BIKE + int(c.distancia) - deslocamento
	draw_rect(Rect2(destino, 128, 5, 186), OURO)
	for i in c.obstaculos.size():
		var obstaculo: Dictionary = c.obstaculos[i]
		var x := X_BIKE + int(obstaculo.posicao) - deslocamento
		var y := _altura(int(c.rotas[percurso.rota][i]))
		_obstaculo(obstaculo.tipo, Vector2(x, y))
	_bike(Vector2(X_BIKE, _altura(percurso.faixa)))
	_texto(16, 342, "↑ ↓  Mudar de faixa      Segure → para acelerar      Chegue no prazo sem bater", OURO)


func _obstaculo(tipo: String, centro: Vector2) -> void:
	draw_set_transform(centro)
	match tipo:
		"buraco":
			draw_rect(Rect2(-23, -7, 46, 14), Color("#b79182"))
			draw_rect(Rect2(-20, -5, 40, 10), TINTA)
		"cachorro":
			draw_rect(Rect2(-12, -10, 26, 12), OURO)
			draw_rect(Rect2(-19, -18, 14, 13), OURO)
			draw_rect(Rect2(-11, -20, 6, 10), Color.SADDLE_BROWN)
			draw_rect(Rect2(-17, -15, 3, 3), TINTA)
			draw_line(Vector2(12, -6), Vector2(20, -14), OURO, 4)
			for x in [-11, 8]:
				draw_rect(Rect2(x, 0, 5, 9), OURO)
		"carro":
			draw_rect(Rect2(-21, -24, 38, 16), Color.SKY_BLUE)
			draw_rect(Rect2(-34, -12, 68, 20), Color.TOMATO)
			draw_rect(Rect2(-34, -9, 9, 6), OURO)
			for x in [-20, 20]:
				draw_circle(Vector2(x, 8), 8, TINTA)
	draw_set_transform(Vector2.ZERO)


func _bike(centro: Vector2) -> void:
	draw_set_transform(centro)
	for x in [-15, 15]:
		var roda := Vector2(x, 8)
		draw_circle(roda, 10, TINTA)
		draw_arc(roda, 9, 0, TAU, 16, Color.WHITE, 2)
		draw_line(roda, Vector2(0, -5), Color.TURQUOISE, 3)
	draw_rect(Rect2(-22, -16, 13, 13), OURO)
	draw_rect(Rect2(-8, -17, 14, 15), Color.TURQUOISE)
	draw_rect(Rect2(-4, -28, 11, 11), Color("#bd724f"))
	draw_rect(Rect2(-5, -30, 13, 5), TINTA)
	draw_line(Vector2(3, -13), Vector2(14, -8), Color("#bd724f"), 4)
	draw_line(Vector2(14, -9), Vector2(15, 8), Color.TURQUOISE, 2)
	draw_set_transform(Vector2.ZERO)
