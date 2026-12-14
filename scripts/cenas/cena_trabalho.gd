extends Control
## Cena automática. Pular só antecipa o fim da apresentação.

signal finished

const TINTA := Color("#201e34")
const OURO := Color("#ffca61")
const PELE := Color("#bd724f")
const CAMISA := Color("#54d5bf")

var _id: String
var _tempo: float = 0.0
var _duracao: float
var _legendas: Array[String] = []
var _encerrada: bool = false


func configurar(id: String, qualidade: String, config: Dictionary) -> void:
	_id = id
	_duracao = float(config.cena_duracao)
	var falas: Dictionary = GameState.carregar_json("res://data/dialogos/cenas_trabalho.json")[id]
	_legendas.append(falas.inicio.pick_random())
	_legendas.append(falas[qualidade].pick_random())
	if randf() < config.chance_vo_zilda:
		_legendas.append("Vó Zilda — " + String(falas.vo_zilda.pick_random()))


func _unhandled_input(evento: InputEvent) -> void:
	if _encerrada or not evento is InputEventKey or not evento.pressed or evento.echo:
		return
	if evento.keycode in [KEY_SPACE, KEY_ENTER, KEY_KP_ENTER]:
		get_viewport().set_input_as_handled()
		_terminar()


func _process(delta: float) -> void:
	_tempo += delta
	if _tempo >= _duracao:
		_terminar()
	else:
		queue_redraw()


func _terminar() -> void:
	if _encerrada:
		return
	_encerrada = true
	set_process(false)
	set_process_unhandled_input(false)
	finished.emit()


func _texto(texto: String, y: int, tamanho: int, cor: Color) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(0, y), texto, HORIZONTAL_ALIGNMENT_CENTER, 640, tamanho, cor)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 640, 360), TINTA)
	if _id == "entregas":
		_rua()
	else:
		_padaria()
	_texto(GameState.balance.atividades[_id].nome, 28, 18, OURO)
	var progresso := clampf(_tempo / _duracao, 0.0, 1.0)
	draw_rect(Rect2(0, 266, 640 * progresso, 3), OURO)
	var indice := mini(int(progresso * _legendas.size()), _legendas.size() - 1)
	_texto(_legendas[indice], 305, 17, Color.WHITE)
	_texto("ESPAÇO ou ENTER para pular", 341, 12, OURO)


func _pessoa(x: float, y: float, cor: Color) -> void:
	draw_rect(Rect2(x - 24, y, 48, 68), cor)
	draw_rect(Rect2(x - 17, y - 38, 34, 38), PELE)
	draw_rect(Rect2(x - 19, y - 42, 38, 13), TINTA)
	draw_rect(Rect2(x + 8, y - 22, 4, 5), TINTA)


func _padaria() -> void:
	draw_rect(Rect2(0, 42, 640, 224), Color("#84556a"))
	for y in [90, 142]:
		draw_rect(Rect2(0, y, 640, 8), Color("#503449"))
		for x in range(26, 640, 54):
			draw_rect(Rect2(x - 18, y - 15, 36, 15), OURO)
			draw_rect(Rect2(x - 12, y - 19, 24, 5), Color("#ffdf9d"))
	var ciclo := (1.0 - cos(_tempo * TAU)) / 2.0
	if _id == "sovar_massa":
		_personagem_sovando(ciclo)
	else:
		_pessoa(140, 126, CAMISA)
		draw_rect(Rect2(0, 178, 236, 88), Color("#523142"))
		draw_rect(Rect2(0, 178, 236, 12), OURO)
		draw_rect(Rect2(185, 143, 32, 35), Color.WHEAT)
		var cores := [Color.CORAL, Color.SKY_BLUE, Color.PLUM, Color.OLIVE_DRAB]
		var passo := _tempo / 1.5
		for i in range(floori(passo), floori(passo) + 5):
			var x := 320 + (i - passo) * 104
			var marcha := sin(_tempo * 12 + i)
			for lado in [-1, 1]:
				draw_line(Vector2(x, 200), Vector2(x + lado * 16 * marcha, 257), TINTA, 12)
			_pessoa(x, 140 + absf(marcha) * 4, cores[i % cores.size()])


func _personagem_sovando(ciclo: float) -> void:
	_pessoa(278 + ciclo * 10, 117 + ciclo * 12, CAMISA)
	draw_rect(Rect2(0, 202, 640, 64), Color("#523142"))
	draw_rect(Rect2(0, 202, 640, 12), OURO)
	var altura := 33 - ciclo * 16
	draw_rect(Rect2(320 - ciclo * 12, 202 - altura, 80 + ciclo * 24, altura), Color.WHEAT)
	for lado in [-1, 1]:
		var ombro := Vector2(278 + lado * 20, 128 + ciclo * 12)
		var mao := Vector2(356 + lado * 18, 130 + ciclo * 56)
		draw_line(ombro, mao, PELE, 12)
		draw_circle(mao, 9, PELE)


func _rua() -> void:
	var deslocamento := int(_tempo * 180)
	draw_rect(Rect2(0, 42, 640, 124), Color("#ffae80"))
	for i in range(10):
		var x := i * 80 - int(deslocamento / 3.0) % 80
		var y := 60 + (i + int(deslocamento / 240.0)) % 3 * 12
		draw_rect(Rect2(x, y, 76, 166 - y), Color("#77516b"))
		for j in range(3):
			draw_rect(Rect2(x + 10 + j * 21, y + 8, 12, 16), OURO)
	draw_rect(Rect2(0, 166, 640, 100), Color("#42435c"))
	for x in range(-deslocamento % 64, 640, 64):
		draw_rect(Rect2(x, 248, 32, 3), Color("#9794ac"))
	_bike(Vector2(246 + sin(_tempo * 2) * 24, 192 + sin(_tempo * 9) * 2))


func _bike(centro: Vector2) -> void:
	draw_set_transform(centro, 0, Vector2(2, 2))
	for x in [-15, 15]:
		var roda := Vector2(x, 8)
		draw_circle(roda, 10, TINTA)
		draw_arc(roda, 9, 0, TAU, 16, Color.WHITE, 2)
		draw_line(roda, roda + Vector2.from_angle(_tempo * 8) * 8, Color.WHITE)
		draw_line(roda, Vector2(0, -5), Color.TURQUOISE, 3)
	draw_rect(Rect2(-22, -16, 13, 13), OURO)
	draw_rect(Rect2(-8, -17, 14, 15), Color.TURQUOISE)
	draw_rect(Rect2(-4, -28, 11, 11), Color("#bd724f"))
	draw_rect(Rect2(-5, -30, 13, 5), TINTA)
	draw_line(Vector2(3, -13), Vector2(14, -8), Color("#bd724f"), 4)
	draw_line(Vector2(14, -9), Vector2(15, 8), Color.TURQUOISE, 2)
	draw_set_transform(Vector2.ZERO)
