extends Control

signal finished(score: float)

const Treino := preload("res://scripts/core/treino_manopla.gd")
const Fase := Treino.Fase
const TECLAS := {KEY_LEFT: "jab", KEY_UP: "direto", KEY_RIGHT: "gancho"}
const SETAS := ["←", "↑", "→"]
const FUNDO := Color("#1e1b2a")
const OURO := Color("#ffca61")
const VERDE := Color("#65e0bd")
const VERMELHO := Color("#ff847a")

var treino: Treino
var _falas: Dictionary
var _fala: String
var _titulo: String
var _nota: String = ""


func configurar(config: Dictionary, titulo: String) -> void:
	treino = Treino.new(config)
	_titulo = titulo
	_falas = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos/manopla.json"))
	_fala = _falas.inicio.pick_random()


func _unhandled_input(evento: InputEvent) -> void:
	if treino.fase != Fase.CHAMADA or not evento is InputEventKey:
		return
	if not evento.pressed or evento.echo or not TECLAS.has(evento.keycode):
		return
	get_viewport().set_input_as_handled()
	treino.responder(TECLAS[evento.keycode])
	_atualizar_fala()


func _process(delta: float) -> void:
	var anterior := treino.fase
	if anterior == Fase.ENCERRADO:
		return
	treino.avancar(delta)
	if treino.fase == Fase.ENCERRADO:
		set_process_unhandled_input(false)
		set_process(false)
		finished.emit(treino.pontuacao())
		return
	if anterior != treino.fase:
		_atualizar_fala()
	elif treino.fase == Fase.CHAMADA:
		queue_redraw()


func _atualizar_fala() -> void:
	match treino.fase:
		Fase.CHAMADA:
			_fala = _falas.chamadas[treino.golpe].pick_random()
		Fase.RESPOSTA:
			_fala = _falas[treino.resultado].pick_random()
		Fase.FIM:
			_nota = GameState.p.nota(treino.pontuacao())
			_fala = _falas.fim[_nota]
	queue_redraw()


func _texto(texto: String, y: int, tamanho: int, cor: Color = Color.WHITE, x: int = 0, largura: int = 640) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), FUNDO)
	_texto(_titulo, 30, 18, OURO)
	_texto("Acertos  %d   •   Golpes concluídos  %d/%d" % [
		treino.acertos, treino.tentativas, treino.total], 58, 14)
	draw_rect(Rect2(32, 78, 576, 62), Color("#393348"))
	_texto(_fala, 116, 18)
	if treino.fase == Fase.FIM:
		_texto("Nota " + _nota, 242, 48, OURO)
		return

	var cor := OURO
	var aviso := "Prepare-se"
	if treino.fase == Fase.CHAMADA:
		aviso = "Tempo restante   %.2f s" % treino.restante
		draw_rect(Rect2(32, 154, 576 * treino.restante / treino.janela, 6), OURO)
	elif treino.fase == Fase.RESPOSTA:
		var acertou := treino.resultado.begins_with("acerto")
		cor = VERDE if acertou else VERMELHO
		aviso = "Acerto" if acertou else "Tempo esgotado" if treino.resultado == "lento" else "Erro"
	_texto(aviso, 188, 16, cor)
	for i in Treino.GOLPES.size():
		var x := 132 + i * 188
		var golpe: String = Treino.GOLPES[i]
		var destaque := cor if golpe == treino.golpe else Color("#655e78")
		draw_circle(Vector2(x, 248), 43, destaque)
		draw_circle(Vector2(x, 248), 38, FUNDO)
		_texto(SETAS[i], 259, 36, Color.WHITE, x - 45, 90)
		_texto(golpe.capitalize(), 320, 18, Color.WHITE, x - 80, 160)
