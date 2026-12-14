extends Control
## Cena automática. Pular só antecipa o fim da apresentação.

signal finished

const TINTA := Color("#201e34")
const OURO := Color("#ffca61")
const Personagem := preload("res://scripts/arte/personagem.gd")

var _cenario := preload("res://scripts/arte/cenario.gd").new()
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
	add_child(_cenario)
	_cenario.configurar("rua" if id == "entregas" else "padaria")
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
		_davi = _criar("davi", "pedalar", Vector2(246, _cenario.piso()))
		return
	if _id == "sovar_massa":
		_criar("vo_zilda", "parada", Vector2(142, _cenario.piso()))
		_davi = _criar("davi", "sovar", Vector2(278, _cenario.piso()))
	else:
		_criar("vo_zilda", "atender", Vector2(61, _cenario.piso()))
		_davi = _criar("davi", "atender", Vector2(140, _cenario.piso()))
		for i in 5:
			var cliente := _criar("cliente", "andar", Vector2.ZERO)
			cliente.z_index = 2
			_fila.append(cliente)
		_atualizar_personagens()


func _atualizar_personagens() -> void:
	if _id == "entregas":
		_cenario.rolar(_tempo)
		_davi.position = Vector2(246 + sin(_tempo * 2) * 24, _cenario.piso() + sin(_tempo * 9) * 2).round()
	elif _id == "balcao":
		var passo := _tempo / 1.5
		var avanco := smoothstep(0.4, 1.0, fposmod(passo, 1.0))
		for i in _fila.size():
			var lugar := posmod(i - floori(passo), _fila.size())
			_fila[i].position = Vector2(roundf(262 + (lugar - avanco) * 104), _cenario.piso())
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
	draw_rect(Rect2(0, 0, 640, 42), Color("#201e3499"))
	draw_rect(Rect2(0, 310, 640, 50), TINTA)
	_texto(GameState.balance.atividades[_id].nome, 28, 18, OURO)
	var progresso := clampf(_tempo / _duracao, 0.0, 1.0)
	draw_rect(Rect2(0, 310, 640 * progresso, 3), OURO)
	var indice := mini(int(progresso * _legendas.size()), _legendas.size() - 1)
	_texto(_legendas[indice], 333, 16, Color.WHITE)
	_texto("ESPAÇO ou ENTER para pular", 352, 12, OURO)
