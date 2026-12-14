extends Control
## Hub do dia: HUD, local atual, atividades disponíveis e transição para os minigames.

const MINIGAMES := {
	"manopla": preload("res://scripts/minigames/manopla.gd"),
	"entrega_bike": preload("res://scripts/minigames/entrega_bike.gd"),
	"ritmo": preload("res://scripts/minigames/ritmo.gd"),
	"combo": preload("res://scripts/minigames/combo.gd"),
}
const TITULOS_LOCAL := {
	"padaria": "Padaria da Vó Zilda",
	"academia": "Academia Estrela",
	"noite": "Noite livre no bairro",
}
const TEXTO_PULAR := {
	"padaria": "Encerrar expediente",
	"academia": "Sair da academia",
	"noite": "Ir dormir tarde",
}
const AVISO_PERIODO := {
	"academia": "Deu 18h! Hora da Academia Estrela.",
	"noite": "Treino encerrado. A noite é sua.",
}

var _hub: VBoxContainer
var _hud: Label
var _atributos: Label
var _local: Label
var _botoes: VBoxContainer
var _mensagem: Label
var _minigame: Control = null
var _atividade_atual: String = ""
var _periodo: String = ""


func _ready() -> void:
	_montar_ui()
	_periodo = GameState.p.periodo_atual()
	GameState.estado_mudou.connect(_atualizar)
	_atualizar()


func _process(delta: float) -> void:
	if _minigame != null:
		return  # O relógio para durante os minigames; a atividade soma seu tempo ao terminar.
	if GameState.p.avancar_tempo(delta):
		_verificar_periodo()
	if GameState.p.dia_acabou():
		_fim_do_dia("Meia-noite. Davi capota na cama.")
		return
	_atualizar_hud()


func _montar_ui() -> void:
	var fundo := ColorRect.new()
	fundo.color = Color(0.13, 0.11, 0.14)
	fundo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(fundo)

	_hub = VBoxContainer.new()
	_hub.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_hub.offset_left = 16
	_hub.offset_top = 12
	_hub.offset_right = -16
	_hub.offset_bottom = -12
	add_child(_hub)

	_hud = _novo_label(12)
	_atributos = _novo_label(12)
	_local = _novo_label(20)
	_botoes = VBoxContainer.new()
	_mensagem = _novo_label(12)
	_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hub.add_child(_hud)
	_hub.add_child(_atributos)
	_hub.add_child(HSeparator.new())
	_hub.add_child(_local)
	_hub.add_child(_botoes)
	_hub.add_child(HSeparator.new())
	_hub.add_child(_mensagem)


func _novo_label(tamanho: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", tamanho)
	return label


func _atualizar() -> void:
	_atualizar_hud()
	var p := GameState.p
	_local.text = TITULOS_LOCAL.get(p.periodo_atual(), "")
	for filho in _botoes.get_children():
		filho.queue_free()
	for id in p.atividades_disponiveis():
		var ativ: Dictionary = GameState.balance["atividades"][id]
		var botao := Button.new()
		botao.text = "%s  (%d min)" % [ativ["nome"], int(ativ["minutos"])]
		botao.pressed.connect(_iniciar_atividade.bind(id))
		_botoes.add_child(botao)
	var pular := Button.new()
	pular.text = TEXTO_PULAR.get(p.periodo_atual(), "Seguir")
	pular.pressed.connect(_pular_periodo)
	_botoes.add_child(pular)
	if _botoes.get_child_count() > 0:
		(_botoes.get_child(0) as Button).call_deferred("grab_focus")


func _atualizar_hud() -> void:
	var p := GameState.p
	_hud.text = "Dia %d  |  %s  |  R$ %d  |  Energia %d  |  Fome %d  |  Moral %d  |  Sequência %d" % [
		p.dia, p.hora_texto(), p.dinheiro, int(p.energia), int(p.fome), int(p.moral), p.sequencia]
	var partes: Array[String] = []
	for attr in p.atributos.keys():
		partes.append("%s %.1f" % [String(attr).capitalize(), float(p.atributos[attr])])
	_atributos.text = "  ".join(partes)


func _verificar_periodo() -> void:
	var atual := GameState.p.periodo_atual()
	if atual != _periodo:
		_periodo = atual
		if AVISO_PERIODO.has(atual):
			_mensagem.text = AVISO_PERIODO[atual]
		_atualizar()


func _iniciar_atividade(id: String) -> void:
	var ativ: Dictionary = GameState.balance["atividades"][id]
	var tipo := String(ativ.get("minigame", ""))
	if tipo == "" or not MINIGAMES.has(tipo):
		_concluir_atividade(id, 0.5)
		return
	var jogo = MINIGAMES[tipo].new()  # Sem tipo estático: cada minigame tem configurar() e finished.
	jogo.configurar(ativ.get("minigame_config", {}), String(ativ["nome"]))
	jogo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_atividade_atual = id
	_minigame = jogo
	_hub.visible = false
	add_child(jogo)
	jogo.finished.connect(_ao_terminar_minigame)


func _ao_terminar_minigame(score: float) -> void:
	_minigame.queue_free()
	_minigame = null
	_hub.visible = true
	_concluir_atividade(_atividade_atual, score)


func _concluir_atividade(id: String, score: float) -> void:
	var r := GameState.aplicar_atividade(id, score)
	var texto := String(r["nome"])
	if r["nota"] != "-":
		texto += "  —  nota %s (x%.2f)" % [r["nota"], float(r["multiplicador"])]
	var ganhos: Dictionary = r["ganhos"]
	for attr in ganhos.keys():
		texto += "  +%.1f %s" % [float(ganhos[attr]), attr]
	if int(r["dinheiro"]) != 0:
		texto += "  %+d R$" % int(r["dinheiro"])
	_mensagem.text = texto
	if GameState.p.dia_acabou():
		_fim_do_dia(texto + "\nDavi vai dormir.")
		return
	_verificar_periodo()
	_atualizar()


func _pular_periodo() -> void:
	GameState.p.pular_para_proximo_periodo()
	if GameState.p.dia_acabou():
		_fim_do_dia("Davi foi dormir tarde.")
		return
	_verificar_periodo()


func _fim_do_dia(texto: String) -> void:
	GameState.virar_dia()
	_periodo = GameState.p.periodo_atual()
	_mensagem.text = "%s\nComeça o dia %d. Quatro da manhã na padaria." % [texto, GameState.p.dia]
	_atualizar()
