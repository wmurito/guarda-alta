extends Control
## Cena automática. Pular só antecipa o fim da apresentação.

signal finished

const TINTA := Color("#201e34")
const OURO := Color("#ffca61")
const Personagem := preload("res://scripts/arte/personagem.gd")

var _davi: Personagem
var _fila: Array[Personagem] = []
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
	_montar_personagens()


func _criar(id: String, animacao: String, posicao: Vector2) -> Personagem:
	var ator := Personagem.new()
	ator.configurar(id)
	ator.position = posicao
	ator.repetir(animacao)
	add_child(ator)
	return ator


func _montar_personagens() -> void:
	if _id == "entregas":
		_davi = _criar("davi", "pedalar", Vector2(246, 235))
		return
	if _id == "sovar_massa":
		_criar("vo_zilda", "parada", Vector2(142, 230))
		_davi = _criar("davi", "sovar", Vector2(278, 230))
	else:
		_criar("vo_zilda", "atender", Vector2(61, 227))
		_davi = _criar("davi", "atender", Vector2(140, 227))
	var balcao := Node2D.new()
	add_child(balcao)
	var massa := _id == "sovar_massa"
	var area := Rect2(0, 202, 640, 64) if massa else Rect2(0, 178, 236, 88)
	_rect_balcao(balcao, area, Color("#523142"))
	_rect_balcao(balcao, Rect2(area.position, Vector2(area.size.x, 12)), OURO)
	if not massa:
		for i in 5:
			_fila.append(_criar("cliente", "andar", Vector2.ZERO))
		_atualizar_personagens()


func _rect_balcao(pai: Node, area: Rect2, cor: Color) -> void:
	var bloco := ColorRect.new()
	bloco.position = area.position
	bloco.size = area.size
	bloco.color = cor
	bloco.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pai.add_child(bloco)


func _atualizar_personagens() -> void:
	if _id == "entregas":
		_davi.position = Vector2(246 + sin(_tempo * 2) * 24, 235 + sin(_tempo * 9) * 2).round()
	elif _id == "balcao":
		var passo := _tempo / 1.5
		var avanco := smoothstep(0.4, 1.0, fposmod(passo, 1.0))
		for i in _fila.size():
			var lugar := posmod(i - floori(passo), _fila.size())
			_fila[i].position = Vector2(roundf(262 + (lugar - avanco) * 104), 263)
			_fila[i].repetir("parado" if avanco == 0.0 else "andar")


func _unhandled_input(evento: InputEvent) -> void:
	if not _encerrada and evento.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		_terminar()


func _process(delta: float) -> void:
	_tempo += delta
	_atualizar_personagens()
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


func _padaria() -> void:
	draw_rect(Rect2(0, 42, 640, 224), Color("#84556a"))
	for y in [90, 142]:
		draw_rect(Rect2(0, y, 640, 8), Color("#503449"))
		for x in range(26, 640, 54):
			draw_rect(Rect2(x - 18, y - 15, 36, 15), OURO)
			draw_rect(Rect2(x - 12, y - 19, 24, 5), Color("#ffdf9d"))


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
