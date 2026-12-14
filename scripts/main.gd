extends Control
## Hub do dia: HUD, local atual, atividades disponíveis e transição para as cenas.

const CenaTrabalho := preload("res://scripts/cenas/cena_trabalho.gd")
const CenaTreino := preload("res://scripts/cenas/cena_treino.gd")
const MINIGAMES := {"sparring": preload("res://scripts/minigames/sparring.gd")}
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

var _cenario := preload("res://scripts/arte/cenario.gd").new()
var _hub: VBoxContainer
var _menu: VBoxContainer
var _treino: Control
var _hud: Label
var _quadro: Label
var _hud_padaria: Label
var _resumo: VBoxContainer
var _pendentes: Array[String] = []
var _eventos: Dictionary
var _atributos: Label
var _local: Label
var _botoes: VBoxContainer
var _mensagem: Label
var _trabalho: CenaTrabalho
var _periodo: String = ""


func _ready() -> void:
	_eventos = GameState.carregar_json("res://data/dialogos/eventos_padaria.json").eventos
	_montar_ui()
	_periodo = GameState.p.periodo_atual()
	GameState.estado_mudou.connect(_atualizar)
	_atualizar()


func _process(delta: float) -> void:
	if _treino != null or _trabalho != null or _resumo != null:
		return  # O relógio para durante as cenas; a atividade soma seu tempo ao terminar.
	if GameState.p.avancar_tempo(delta):
		_verificar_periodo()
	if GameState.p.dia_acabou():
		_fim_do_dia("Meia-noite. Davi capota na cama.")
		return
	_atualizar_hud()


func _montar_ui() -> void:
	_cenario.z_index = -10
	_cenario.modulate = Color(0.38, 0.38, 0.42)
	add_child(_cenario)

	var painel := ScrollContainer.new()
	painel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	painel.offset_left = 16
	painel.offset_top = 12
	painel.offset_right = -16
	painel.offset_bottom = -12
	painel.follow_focus = true
	painel.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	add_child(painel)
	_hub = VBoxContainer.new()
	_hub.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	painel.add_child(_hub)

	_hud = _novo_label(12)
	_hud_padaria = _novo_label(12)
	_hud_padaria.modulate = Color("#ffcf80")
	_atributos = _novo_label(12)
	_local = _novo_label(20)
	_botoes = VBoxContainer.new()
	_mensagem = _novo_label(12)
	_mensagem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_hub.add_child(_hud)
	# Irmão do menu e da cena de treino, visível nos dois.
	_quadro = _novo_label(12)
	_quadro.modulate = Color("#ffcf80")
	_hub.add_child(_quadro)
	_menu = VBoxContainer.new()
	_hub.add_child(_menu)
	_menu.add_child(_atributos)
	_menu.add_child(_hud_padaria)
	_menu.add_child(HSeparator.new())
	_menu.add_child(_local)
	_menu.add_child(_botoes)
	_menu.add_child(HSeparator.new())
	_menu.add_child(_mensagem)


func _novo_label(tamanho: int) -> Label:
	var label := Label.new()
	label.add_theme_font_size_override("font_size", tamanho)
	return label


func _atualizar() -> void:
	_atualizar_hud()
	var p := GameState.p
	_cenario.configurar("hub_" + p.periodo_atual())
	_quadro.visible = p.periodo_atual() == Progressao.PERIODO_ACADEMIA
	_hud_padaria.visible = not _quadro.visible
	if _quadro.visible:
		var itens: Array[String] = []
		for id in p.plano.treinos:
			var marca := "[x]" if p.plano.feitos.has(id) else "[ ]"
			itens.append(marca + " " + id.capitalize())
		_quadro.text = "Dona Cida   %s   |   Constância %d (+%d%%)   |   Afinidade %d" % [
			"   ".join(itens), p.plano.constancia, roundi(p.plano.bonus() * 100), p.plano.afinidade]
	_local.text = TITULOS_LOCAL.get(p.periodo_atual(), "")
	for filho in _botoes.get_children():
		filho.hide()
		filho.queue_free()
	for id in p.atividades_disponiveis():
		var ativ: Dictionary = GameState.balance["atividades"][id]
		var botao := Button.new()
		botao.text = "%s  (%d min)" % [ativ["nome"], int(ativ["minutos"])]
		if ativ.has("limite_dia"):
			botao.text += "  (%d/%d hoje)" % [p.trabalhos_hoje.get(id, 0), ativ.limite_dia]
			botao.disabled = p.limite_atingido(id)
		botao.pressed.connect(_iniciar_atividade.bind(id))
		_botoes.add_child(botao)
	var pular := Button.new()
	pular.text = TEXTO_PULAR.get(p.periodo_atual(), "Seguir")
	pular.pressed.connect(_pular_periodo)
	_botoes.add_child(pular)
	if _hub.visible:
		_focar_atividade.call_deferred()


func _focar_atividade() -> void:
	if not _menu.is_visible_in_tree():
		return
	for botao in _botoes.get_children():
		if not botao.is_queued_for_deletion() and not botao.disabled:
			botao.grab_focus()
			if _quadro.visible:
				(_hub.get_parent() as ScrollContainer).scroll_vertical = 0
			return


func _atualizar_hud() -> void:
	var p := GameState.p
	var loja := GameState.padaria
	_hud_padaria.text = "Padaria · Caixa R$ %d · Clientela %d · Pães %d · Fornadas amanhã %d" % [
		loja.caixa, loja.clientela, loja.paes, loja.estoque_massa]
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
	if not _menu.is_visible_in_tree() or GameState.p.limite_atingido(id):
		return
	var ativ: Dictionary = GameState.balance["atividades"][id]
	if ativ.has("treino"):
		_menu.hide()
		var cena: Variant = MINIGAMES.get(ativ.get("minigame", ""), CenaTreino).new()
		cena.configurar(GameState.p, id)
		cena.finished.connect(_encerrar_treino.bind(id))
		_treino = cena
		# Com fontes altas, priorize o quadro e a área de jogo após o layout.
		var painel := _hub.get_parent() as ScrollContainer
		_treino.resized.connect(painel.ensure_control_visible.bind(_treino), CONNECT_DEFERRED)
		_hub.add_child(_treino)
		return
	if ativ.has("atributo_trabalho"):
		_trabalho = CenaTrabalho.new()
		_trabalho.configurar(id, GameState.p.qualidade_trabalho(id), GameState.balance.trabalho)
		_trabalho.finished.connect(_encerrar_trabalho.bind(id))
		_trabalho.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		_hub.hide()
		add_child(_trabalho)
		return
	_concluir_atividade(id, 0.5)


func _encerrar_treino(score: float, id: String) -> void:
	_treino.queue_free()
	_treino = null
	_menu.show()
	_concluir_atividade(id, score)


func _encerrar_trabalho(id: String) -> void:
	_trabalho.queue_free()
	_trabalho = null
	_hub.show()
	_concluir_atividade(id, 0.5)


func _concluir_atividade(id: String, score: float) -> void:
	var r := GameState.aplicar_atividade(id, score)
	if r.is_empty():
		return
	var texto := String(r["nome"])
	if r.qualidade != "":
		texto += "  —  qualidade " + ("média" if r.qualidade == "media" else String(r.qualidade))
	elif r["nota"] != "-":
		texto += "  —  nota %s (x%.2f)" % [r["nota"], float(r["multiplicador"])]
	if r.afinidade_cida > 0:
		texto += "  Plano cumprido! +%d afinidade com Dona Cida" % r.afinidade_cida
	var ganhos: Dictionary = r["ganhos"]
	for attr in ganhos.keys():
		texto += "  +%.1f %s" % [float(ganhos[attr]), attr]
	if int(r["dinheiro"]) != 0:
		texto += "  %+d R$" % int(r["dinheiro"])
	if GameState.p.dia_acabou():
		_fim_do_dia(texto + "\nDavi vai dormir.")
		return
	var antes := _periodo
	_verificar_periodo()
	_mensagem.text = texto if antes == _periodo else texto + "\n" + _mensagem.text
	_atualizar()


func _pular_periodo() -> void:
	GameState.p.pular_para_proximo_periodo()
	if GameState.p.dia_acabou():
		_fim_do_dia("Davi foi dormir tarde.")
		return
	_verificar_periodo()


func _fim_do_dia(texto: String) -> void:
	_hub.hide()
	_pendentes = GameState.virar_dia()
	_periodo = GameState.p.periodo_atual()
	_mensagem.text = "%s\nComeça o dia %d. Quatro da manhã na padaria." % [texto, GameState.p.dia]
	_mostrar_resumo()


func _mostrar_resumo() -> void:
	if _resumo != null:
		_resumo.queue_free()
	_resumo = VBoxContainer.new()
	_resumo.position = Vector2(20, 12)
	_resumo.size = Vector2(600, 336)
	_resumo.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(_resumo)
	var loja := GameState.padaria
	_linha("Dia %d  •  Padaria da Vó Zilda" % GameState.p.dia, 16)
	_linha("Vendas de ontem R$ %d     •     Caixa R$ %d     •     Clientela %d" % [
		loja.vendas, loja.caixa, loja.clientela], 13)
	if not _pendentes.is_empty():
		var evento: Dictionary = _eventos[_pendentes.pop_front()]
		_resumo.add_child(HSeparator.new())
		_linha(evento.titulo, 16)
		for fala in evento.falas:
			var nome := "Vó Zilda" if fala.quem == "vo_zilda" else String(fala.quem).capitalize()
			_linha("%s — %s" % [nome, fala.texto], 12)
	var continuar := Button.new()
	continuar.add_theme_font_size_override("font_size", 13)
	continuar.text = "Começar o dia" if _pendentes.is_empty() else "Próximo evento"
	continuar.pressed.connect(_fechar_resumo if _pendentes.is_empty() else _mostrar_resumo)
	_resumo.add_child(continuar)
	continuar.grab_focus()


func _linha(texto: String, tamanho: int) -> void:
	var linha := _novo_label(tamanho)
	linha.text = texto
	linha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if tamanho >= 16:
		linha.modulate = Color("#ffcf80")
	_resumo.add_child(linha)


func _fechar_resumo() -> void:
	_resumo.queue_free()
	_resumo = null
	_hub.show()
	_focar_atividade()
