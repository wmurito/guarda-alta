extends Control
## Hub do bairro. O relógio só avança enquanto Davi está explorando.

signal dialogo_encerrado(id: String)

const ResumoPadaria := preload("res://scripts/cenas/resumo_padaria.gd")
const CenaDialogo := preload("res://scripts/cenas/cena_dialogo.gd")
const CenaTrabalho := preload("res://scripts/cenas/cena_trabalho.gd")
const CenaTreino := preload("res://scripts/cenas/cena_treino.gd")
const MINIGAMES := {"sparring": preload("res://scripts/minigames/sparring.gd")}
const Local := preload("res://scripts/cenas/local.gd")
const Mapa := preload("res://scripts/core/mapa.gd")
const MapaBairro := preload("res://scripts/cenas/mapa_bairro.gd")

var _conversas := preload("res://scripts/core/conversas.gd").new()
var _blocos: Dictionary
var _local := Local.new()
var _rotas: Mapa
var _mapa: MapaBairro
var _treino: Control
var _trabalho: CenaTrabalho
var _dialogo: CenaDialogo
var _resumo: ResumoPadaria
var _eventos: Dictionary
var _periodo: String
var _textos: Dictionary


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	# No Godot 4.4, ui_accept pode vir só com teclado. Serve também para diálogos e treinos.
	var confirmar := InputEventJoypadButton.new()
	confirmar.device = -1
	confirmar.button_index = JOY_BUTTON_A
	if not InputMap.action_has_event("ui_accept", confirmar):
		InputMap.action_add_event("ui_accept", confirmar)
	_eventos = GameState.carregar_json("res://data/dialogos/eventos_padaria.json").eventos
	_textos = GameState.carregar_json("res://data/interface_locais.json")
	_periodo = GameState.p.periodo_atual()
	_blocos = GameState.carregar_json("res://data/dialogos/conversas.json").conversas
	add_child(_local)
	_local.hud.loja = GameState.padaria
	_local.configurar(GameState.p, GameState.carregar_json("res://data/locais.json"), _textos)
	_rotas = Mapa.new(GameState.carregar_json("res://data/mapa.json"), _local.locais,
		GameState.carregar_json("res://data/dialogos/arco1.json").cenas)
	_local.hud.texto_mapa = _rotas.dados.textos.botao
	_local.abrir_mapa.connect(_abrir_mapa)
	_local.porta.connect(_viajar)
	_local.atividade.connect(_iniciar_atividade)
	_local.conversa.connect(_conversar)
	_local.pular_periodo.connect(_pular_periodo)


func _process(delta: float) -> void:
	if _treino != null and _local.academia:
		_local.academia.atualizar(delta, true)
		_local.hud.queue_redraw()
	if _ocupado():
		return
	if GameState.p.avancar_tempo(delta):
		_verificar_periodo()
	if GameState.p.dia_acabou():
		_fim_do_dia(_textos.meia_noite)
		return
	_local.atualizar(delta)


func _ocupado() -> bool:
	return _mapa != null or _dialogo != null or _treino != null or _trabalho != null \
		or _resumo != null or _local.hud.painel.visible


func _unhandled_input(evento: InputEvent) -> void:
	var alternar: bool = evento.is_pressed() and not evento.is_echo() and (
		(evento is InputEventKey and evento.keycode == KEY_M) or
		(evento is InputEventJoypadButton and evento.button_index == JOY_BUTTON_LEFT_SHOULDER))
	if _mapa != null:
		if alternar:
			_fechar_mapa()
		else:
			_mapa.entrada(evento)
		get_viewport().set_input_as_handled()
		return
	if _ocupado() and not _local.hud.painel.visible:
		if _treino != null and evento is InputEventMouseMotion:
			_local.hud.mouse = evento.position
			_local.hud.queue_redraw()
		return
	if alternar and _local.hud.painel.visible:
		_local.hud.alternar_painel()
	if _local.entrada_painel(evento):
		get_viewport().set_input_as_handled()
		return
	if alternar:
		_abrir_mapa()
		get_viewport().set_input_as_handled()
		return
	if OS.has_feature("editor") and evento is InputEventKey and evento.pressed and not evento.echo:
		if evento.keycode == KEY_F3 and tocar_dialogo("c4_a_proposta"):
			get_viewport().set_input_as_handled()
			return
		if evento.keycode == KEY_F4:
			var ids := _local.locais.keys()
			_local.abrir(ids[(ids.find(_local.id_local) + 1) % ids.size()], true)
			get_viewport().set_input_as_handled()
			return
	if _local.entrada(evento):
		get_viewport().set_input_as_handled()


func _abrir_mapa() -> void:
	_local.suspender()
	_local.hide()
	_mapa = MapaBairro.new()
	_mapa.configurar(_rotas, GameState.p, _local.id_local, _textos.motivos)
	_mapa.destino_escolhido.connect(_viajar)
	_mapa.voltar.connect(_fechar_mapa)
	add_child(_mapa)


func _fechar_mapa() -> void:
	_mapa.queue_free()
	_mapa = null
	_local.hud.mouse = Vector2(-1, -1)
	_local.show()


## Para a T-018. A história pode ignorar os bloqueios, mas o trajeto ainda custa tempo.
func levar_para_evento(destino: String) -> bool:
	if _ocupado() and _mapa == null:
		return false
	return _viajar(destino, true)


func _viajar(destino: String, obrigatoria: bool = false) -> bool:
	var p := GameState.p
	if not _rotas.locais.has(destino):
		return false
	if destino == _local.id_local:
		if _mapa != null:
			_fechar_mapa()
		_local.suspender()
		return true
	if not _rotas.viajar(p, _local.id_local, destino, obrigatoria):
		var motivo := _rotas.impedimento(p, _local.id_local, destino)
		_local.hud.falar(_rotas.aviso(destino, motivo, _textos.motivos))
		return false
	if _mapa != null:
		_fechar_mapa()
	if p.dia_acabou():
		_fim_do_dia(_textos.meia_noite)
		return false
	_periodo = p.periodo_atual()
	_local.abrir(destino, obrigatoria)
	GameState.salvar_jogo()
	return true


func _conversar(ponto: Dictionary) -> void:
	var id := _conversas.escolher(ponto.id, _blocos.get(ponto.id, []), GameState.p.marcas)
	if not tocar_dialogo(ponto.dialogo if id.is_empty() else id):
		_local.hud.falar(ponto.get("pensamento", _textos.motivos.ocupado))


func tocar_dialogo(id: String) -> bool:
	if _ocupado():
		return false
	var cena := CenaDialogo.new()
	if not cena.configurar(id, GameState.p.marcas, GameState.balance.dialogo.caracteres_por_segundo):
		cena.free()
		return false
	_dialogo = cena
	_local.suspender()
	_local.hud.hide()
	_local.visible = cena.usar_local(_local.modelo.local.cenario, _local.atores)
	cena.salvar.connect(GameState.salvar_jogo)
	cena.terminou.connect(_encerrar_dialogo.bind(id))
	add_child(cena)
	return true


func _encerrar_dialogo(id: String) -> void:
	_dialogo.queue_free()
	_dialogo = null
	_local.show()
	_local.hud.show()
	dialogo_encerrado.emit(id)


func _verificar_periodo() -> void:
	var atual := GameState.p.periodo_atual()
	if atual != _periodo:
		_periodo = atual
		_local.suspender()


func _iniciar_atividade(id: String, nome: String = "") -> void:
	if _ocupado():
		return
	_local.suspender()
	var ativ: Dictionary = GameState.balance.atividades[id]
	if ativ.has("treino"):
		_local.pano_de_fundo(true)
		var cena: Variant = MINIGAMES.get(ativ.get("minigame", ""), CenaTreino).new()
		_local.academia.treinar(id)
		cena.configurar(GameState.p, id, _local.atores)
		cena.efeito.connect(_local.academia.efeito)
		cena.acerto.connect(_local.academia.acerto)
		cena.finished.connect(_encerrar_treino.bind(id))
		_treino = cena
		add_child(_treino)
		_treino.z_index = 401
		_treino.size = Vector2(600, 78)
		_treino.position = Vector2(20, 274)
		return
	if ativ.has("atributo_trabalho"):
		_local.hide()
		_trabalho = CenaTrabalho.new()
		_trabalho.configurar(id, GameState.p.qualidade_trabalho(id), GameState.balance.trabalho)
		_trabalho.finished.connect(_encerrar_trabalho.bind(id))
		_trabalho.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		add_child(_trabalho)
		return
	_concluir_atividade(id, 0.5, nome)


func _encerrar_treino(score: float, id: String) -> void:
	_treino.hide()
	_treino.queue_free()
	_treino = null
	_local.pano_de_fundo(false)
	_concluir_atividade(id, score)


func _encerrar_trabalho(id: String) -> void:
	_trabalho.queue_free()
	_trabalho = null
	_local.show()
	_concluir_atividade(id, 0.5)


func _concluir_atividade(id: String, score: float, nome: String = "") -> void:
	var r := GameState.aplicar_atividade(id, score)
	if r.is_empty():
		return
	var texto := _local.hud.mostrar_resultado(r, nome)
	if GameState.p.dia_acabou():
		_fim_do_dia(texto)
		return
	_verificar_periodo()
	_local.hud.informar(texto)


func _pular_periodo() -> void:
	GameState.p.pular_para_proximo_periodo()
	if GameState.p.dia_acabou():
		_fim_do_dia(_textos.dormir)
		return
	_verificar_periodo()


func _fim_do_dia(texto: String) -> void:
	var pendentes := GameState.virar_dia()
	_local.hud.loja = GameState.padaria
	_periodo = GameState.p.periodo_atual()
	_local.abrir_periodo()
	_local.pano_de_fundo(true)
	_local.hud.hide()
	_local.hud.informar(texto)
	_resumo = ResumoPadaria.new()
	_resumo.terminou.connect(_fechar_resumo)
	add_child(_resumo)
	_resumo.configurar(pendentes, _eventos)


func _fechar_resumo() -> void:
	_resumo.queue_free()
	_resumo = null
	_local.pano_de_fundo(false)
	_local.hud.show()
