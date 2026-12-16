extends Control

signal efeito(nome: String)
signal acerto
signal finished(score: float)

const Round := preload("res://scripts/core/sparring.gd")
const Personagem := preload("res://scripts/arte/personagem.gd")
const ACOES := {"ui_left": "jab", "ui_up": "direto", "ui_right": "gancho", "ui_down": "esquiva"}
const FUNDO := Color("#211c31")
const OURO := Color("#ffcd6b")
const VERDE := Color("#61e8bc")
const VERMELHO := Color("#ff7667")

var luta: Round
var _davi: Personagem
var _bia: Personagem
var _cfg: Dictionary
var _exausto := false
var _fim: float
var _encerrado := false


func configurar(p: Progressao, id: String, atores: Dictionary = {}) -> void:
	_davi = atores.get("davi")
	_bia = atores.get("bia")
	_cfg = p.balance.atividades[id].treino
	luta = Round.new(_cfg, p.atributos)
	_fim = _cfg.tempo_resultado
	_animar()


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
	var recebido := luta.dano_bia
	var pontos := luta.dano_davi
	luta.avancar(delta, Input.is_action_pressed("ui_accept"))
	if luta.terminou():
		efeito.emit("sino")
	if luta.exausto and not _exausto:
		efeito.emit("uff")
	_exausto = luta.exausto
	if luta.dano_bia > recebido:
		efeito.emit("luva")
	if luta.dano_davi > pontos:
		acerto.emit()
	_animar()
	queue_redraw()


func _animar() -> void:
	if not _davi or luta.terminou():
		return
	var fase := 0.0
	if luta.impacto_davi > 0:
		fase = 0.6
	elif luta.acao == "esquiva":
		fase = 0.6
	elif luta.acao != "":
		fase = luta.tempo_acao / luta.duracao_acao
	elif luta.guarda:
		fase = 0.2
	_davi.sincronizar("sombra", fase)
	var golpe := luta.progresso_bia() if luta.fase_bia() == "jab" else 0.0
	_bia.sincronizar("sparring", 0.6 if luta.impacto_bia > 0 else golpe)


func _texto(x: int, y: int, largura: int, texto: String, tamanho: int, cor: Color = Color.WHITE) -> void:
	draw_string(ThemeDB.fallback_font, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)


func _draw() -> void:
	draw_rect(Rect2(0, 0, 600, 78), FUNDO)
	draw_rect(Rect2(0, 0, 600, 2), OURO)
	if luta.terminou():
		var titulos := {"empate": "Empate", "davi": "Davi venceu", "bia": "Bia venceu"}
		_texto(0, 30, 600, titulos[luta.vencedor()], 20, OURO)
		_texto(0, 58, 600, "Davi  %d   ×   %d  Bia      ·      %d%%" % [
			roundi(luta.dano_davi), roundi(luta.dano_bia), roundi(100 * luta.pontuacao())], 16)
		return
	_texto(0, 22, 180, "DAVI   %d pts" % roundi(luta.dano_davi), 14, VERDE)
	_texto(420, 22, 180, "BIA   %d pts" % roundi(luta.dano_bia), 14, OURO)
	_texto(180, 22, 240, "ROUND 1   ·   %02d s" % ceili(luta.restante), 15)
	draw_rect(Rect2(20, 34, 140, 7), Color("#514261"))
	draw_rect(Rect2(20, 34, 140 * luta.stamina / luta.capacidade, 7), VERMELHO if luta.exausto else VERDE)
	var aviso := "Guarda" if luta.guarda else "Recuperando" if luta.exausto else "Fôlego %d" % roundi(luta.stamina)
	_texto(180, 44, 240, luta.aviso if luta.tempo_aviso > 0 else aviso, 13, OURO)
	var sinais := {"guarda": "Guarda", "preparo": "Preparando…", "jab": "Jab!", "aberta": "Aberta"}
	var fase := luta.fase_bia()
	_texto(420, 44, 180, sinais[fase], 14, VERDE if fase == "aberta" else VERMELHO)
	if fase == "preparo":
		draw_rect(Rect2(447, 48, 126 * luta.progresso_bia(), 3), VERMELHO)
	_texto(0, 69, 600, "← Jab     ↑ Direto     → Gancho     ↓ Esquiva     Segure ESPAÇO para guarda", 13)
