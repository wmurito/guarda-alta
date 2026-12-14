extends Control

signal finished(score: float)

const Round := preload("res://scripts/core/sparring.gd")
const Personagem := preload("res://scripts/arte/personagem.gd")
const ACOES := {"ui_left": "jab", "ui_up": "direto", "ui_right": "gancho", "ui_down": "esquiva"}
const FUNDO := Color("#211c31")
const OURO := Color("#ffcd6b")
const VERDE := Color("#61e8bc")
const VERMELHO := Color("#ff7667")

var luta: Round
var _cenario := preload("res://scripts/arte/cenario.gd").new()
var _davi := Personagem.new()
var _bia := Personagem.new()
var _cfg: Dictionary
var _fim: float
var _encerrado := false


func configurar(p: Progressao, id: String) -> void:
	custom_minimum_size = Vector2(0, 260)
	_cfg = p.balance.atividades[id].treino
	luta = Round.new(_cfg, p.atributos)
	_fim = _cfg.tempo_resultado
	_cenario.configurar("academia")
	add_child(_cenario)
	_davi.configurar("davi")
	_bia.configurar("bia")
	add_child(_davi)
	add_child(_bia)
	resized.connect(_posicionar)
	_posicionar()
	_animar()


func _posicionar() -> void:
	_cenario.ajustar(size, 82)
	_davi.position = Vector2(roundf(size.x / 2) - 60, _cenario.piso())
	_bia.position = Vector2(roundf(size.x / 2) + 60, _cenario.piso())


func _unhandled_input(evento: InputEvent) -> void:
	if luta.terminou():
		return
	for entrada in ACOES:
		if evento.is_action_pressed(entrada):
			luta.iniciar(ACOES[entrada])
			get_viewport().set_input_as_handled()
			return


func _process(delta: float) -> void:
	if _encerrado:
		return
	if luta.terminou():
		_fim -= delta
		if _fim <= 0:
			_encerrado = true
			set_process(false)
			set_process_unhandled_input(false)
			finished.emit(luta.pontuacao())
		return
	luta.avancar(delta, Input.is_action_pressed("ui_accept"))
	_animar()
	queue_redraw()


func _animar() -> void:
	if luta.terminou():
		_cenario.hide()
		_davi.hide()
		_bia.hide()
		return
	if luta.impacto_davi > 0:
		_davi.sincronizar("levar_golpe", 1.0 - luta.impacto_davi / _cfg.tempo_impacto)
	elif luta.acao != "":
		_davi.sincronizar(luta.acao, luta.tempo_acao / luta.duracao_acao)
	else:
		_davi.repetir("guarda" if luta.guarda else "parado")

	if luta.fase_bia() == "jab":
		_bia.sincronizar("jab", luta.progresso_bia())
	elif luta.impacto_bia > 0:
		_bia.sincronizar("levar_golpe", 1.0 - luta.impacto_bia / _cfg.tempo_impacto)
	else:
		_bia.repetir("guarda" if luta.fase_bia() == "guarda" else "parada")
	_bia.position.x = roundf(size.x / 2) + 60
	if luta.fase_bia() == "preparo":
		_bia.position.x += roundf(9 * sin(PI * luta.progresso_bia()))


func _texto(x: int, y: int, largura: int, texto: String, tamanho: int, cor: Color = Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)


func _draw() -> void:
	draw_set_transform(Vector2(roundf(size.x / 2) - 300, 0))
	if luta.terminou():
		draw_rect(Rect2(0, 0, 600, 260), FUNDO)
		_resultado()
		return
	draw_rect(Rect2(0, 0, 600, 48), FUNDO)
	draw_rect(Rect2(0, 224, 600, 36), FUNDO)
	draw_rect(Rect2(0, 48, 177, 57), Color("#211c31cc"))
	draw_rect(Rect2(423, 48, 177, 46), Color("#211c31cc"))
	for x in [240, 360]:
		draw_rect(Rect2(x - 39, _cenario.piso() - 5, 78, 7), FUNDO)
	_texto(0, 23, 200, "DAVI   %d pts" % roundi(luta.dano_davi), 16, VERDE)
	_texto(400, 23, 200, "BIA   %d pts" % roundi(luta.dano_bia), 16, OURO)
	_texto(200, 21, 200, "ROUND  1 / 1", 12)
	_texto(200, 45, 200, "%02d s" % ceili(luta.restante), 19)
	draw_rect(Rect2(20, 31, 160, 8), Color("#514261"))
	draw_rect(Rect2(20, 31, 160 * luta.stamina / luta.capacidade, 8), VERMELHO if luta.exausto else VERDE)
	_texto(10, 72, 170, "Fôlego  %d" % roundi(luta.stamina), 14)
	if luta.tempo_aviso > 0:
		_texto(14, 98, 164, luta.aviso, 15, OURO)
	if luta.guarda:
		_texto(14, 191, 164, "Guarda", 14, VERDE)
	elif luta.exausto:
		_texto(14, 191, 164, "Recuperando", 14, VERMELHO)
	var sinais := {"guarda": "Guarda", "preparo": "Preparando…", "jab": "Jab!", "aberta": "Aberta"}
	var fase := luta.fase_bia()
	var cor := VERDE if fase == "aberta" else OURO if fase == "guarda" else VERMELHO
	_texto(420, 72, 170, sinais[fase], 15, cor)
	if fase == "preparo":
		draw_rect(Rect2(442, 82, 126 * luta.progresso_bia(), 5), cor)
	_texto(0, 248, 600, "← Jab     ↑ Direto     → Gancho     ↓ Esquiva     Segure ESPAÇO para guarda", 14)


func _resultado() -> void:
	var titulos := {"empate": "Empate", "davi": "Davi venceu", "bia": "Bia venceu"}
	_texto(0, 63, 600, "FIM DO ROUND", 16, OURO)
	_texto(0, 110, 600, titulos[luta.vencedor()], 28)
	_texto(0, 155, 600, "Davi  %d   ×   %d  Bia" % [roundi(luta.dano_davi), roundi(luta.dano_bia)], 21, VERDE)
	_texto(0, 204, 600, "Desempenho no treino  %d%%" % roundi(100 * luta.pontuacao()), 16)
