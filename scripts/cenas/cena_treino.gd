extends Control
## Treino integrado à academia. A animação segue o relógio da regra de acerto.

signal efeito(nome: String)
signal acerto(nota: String)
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

var _davi: Personagem
var _cida: Personagem
var treino: Timing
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


func configurar(p: Progressao, id: String, atores: Dictionary = {}) -> void:
	_davi = atores.get("davi")
	_cida = atores.get("dona_cida") if id == "manopla" else null
	treino = Timing.new(p, id)
	_tempo_acao = p.balance.timing_golpe.tempo_acao
	_tempo_resultado = p.balance.timing_golpe.tempo_resultado
	if id == "manopla":
		var dados: Dictionary = p.balance.atividades.manopla.treino
		_inicio = dados.tempo_inicio
		_fim = dados.tempo_fim
		_falas = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos/manopla.json"))
		_fala = _falas.inicio.pick_random()
	_atualizar_sprites()


func _atualizar_sprites() -> void:
	if not _davi:
		return
	var fase := 1.0 - _animacao / _tempo_acao if _animacao > 0 else 0.0
	if treino.id == "saco":
		var inicio := 3 * (treino.indice % 2)
		var contato := _animacao > 0
		_davi.sincronizar("saco", (inicio + (roundi(2 * (1 - fase)) if contato else 0)) / 5.0)
		return
	_davi.sincronizar("corda" if treino.id == "corda" else "sombra", fase)
	if _cida:
		_cida.sincronizar("instrucoes", treino.tempo / treino.intervalo)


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
	_animacao = _tempo_acao
	_mostrar_resultado()


func _mostrar_resultado(atraso: bool = false) -> void:
	_resultado = treino.resultado
	if _resultado in ["bom", "perfeito"]:
		_atualizar_sprites()
		acerto.emit(_resultado)
	elif treino.id == "saco" and not atraso:
		_atualizar_sprites()
		efeito.emit("fraco")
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
	draw_rect(Rect2(0, 0, 600, 78), TINTA)
	var pedido: String = PEDIDOS[treino.pedido()]
	if treino.id == "manopla":
		if _inicio > 0:
			pedido = "Manopla"
		elif treino.terminou():
			pedido = "Nota " + treino.nota()
		elif treino.pedido() == "jab":
			pedido = PEDIDOS.jab_combo
	var fase := treino.tempo / treino.intervalo
	var largura := 244 * treino.janela() / treino.intervalo
	var na_janela := absf(fase - 0.5) * 244 <= largura and treino.resultado == ""
	var cor := VERDE if na_janela else OURO
	draw_rect(Rect2(0, 0, 600, 2), cor)
	_texto(0, 32, 170, pedido, 17, cor)
	_texto(0, 58, 170, "Repetição %d/%d" % [mini(treino.indice + 1, treino.total), treino.total], 13, Color.WHITE)
	draw_rect(Rect2(178, 19, 244, 12), Color("#514261"))
	draw_rect(Rect2(300 - largura, 19, 2 * largura, 12), VERDE)
	draw_rect(Rect2(176 + 244 * fase, 14, 4, 22), Color.WHITE)
	_texto(134, 59, 332, _fala if _fala != "" else "Acerte na faixa verde", 13, Color.WHITE)
	_texto(432, 32, 168, "Acertos  %d" % treino.acertos, 15, VERDE)
	if _aviso > 0:
		_texto(432, 58, 168, _resultado.capitalize(), 14, LUVA if _resultado == "erro" else OURO)
