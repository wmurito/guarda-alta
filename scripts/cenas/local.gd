extends Control
## Um local reúne o cenário, os atores e os pontos de interação do bairro.

signal atividade(id: String, nome: String)
signal conversa(ponto: Dictionary)
signal pular_periodo
signal abrir_mapa
signal porta(destino: String)

const Exploracao := preload("res://scripts/core/exploracao.gd")
const Personagem := preload("res://scripts/arte/personagem.gd")
const Hud := preload("res://scripts/cenas/hud_local.gd")

var locais: Dictionary
var id_local: String
var modelo: Exploracao
var atores := {}
var hud := Hud.new()
var _cenario := preload("res://scripts/arte/cenario.gd").new()
var _p: Progressao
var _davi: Personagem
var _mouse := false
var _tempo_a := -1.0


func configurar(p: Progressao, dados: Dictionary, textos: Dictionary) -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	_p = p
	locais = dados
	hud.p = p
	hud.textos = textos
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(_cenario)
	add_child(hud)
	hud.z_index = 3
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _p.local_atual.is_empty() or not abrir(_p.local_atual, true):
		abrir_periodo()


func abrir_periodo() -> void:
	var destino: String = hud.textos.destinos[_p.periodo_atual()]
	if not abrir(destino):
		abrir(hud.textos.destinos.noite)


func abrir(id: String, depuracao: bool = false) -> bool:
	if not locais.has(id):
		return false
	var dados: Dictionary = locais[id]
	var motivo := Exploracao.restricao(dados.get("quando", {}), _p)
	if not depuracao and not motivo.is_empty():
		_avisar(motivo)
		return false
	for ator in atores.values():
		ator.free()
	atores.clear()
	id_local = id
	if not depuracao:
		_p.local_atual = id
	_cenario.configurar(dados.cenario)
	modelo = Exploracao.new(dados, _p, _cenario.piso())
	hud.modelo = modelo
	hud.chao = _cenario.piso()
	hud.selecionado = {}
	hud.balao = ""
	hud.resultado = ""
	hud.sobre_pular = false
	hud.mouse = Vector2(-1, -1)
	_mouse = false
	for npc in dados.get("npcs", []):
		var ator := _criar_ator(npc.id, npc.x)
		ator.flip_h = npc.olhar != npc.get("orientacao_sprite", "esq")
		ator.visible = modelo.visivel(npc)
	_davi = _criar_ator("davi", modelo.x)
	_davi.z_index = 2
	hud.queue_redraw()
	return true


func _criar_ator(id: String, x: float) -> Personagem:
	var ator := Personagem.new()
	ator.configurar(id)
	ator.position = Vector2(x, _cenario.piso())
	ator.repetir("parado" if ator.sprite_frames.has_animation("parado") else "parada")
	add_child(ator)
	atores[id] = ator
	return ator


func pano_de_fundo(ativo: bool) -> void:
	_davi.visible = not ativo
	for npc in modelo.local.get("npcs", []):
		atores[npc.id].visible = not ativo and modelo.visivel(npc)
	_cenario.modulate = Color(0.25, 0.25, 0.32) if ativo else Color.WHITE
	hud.em_treino = ativo
	hud.queue_redraw()


func suspender() -> void:
	_tempo_a = -1.0
	modelo.parar()
	_davi.repetir("parado")
	hud.selecionado = {}
	hud.balao = ""
	hud.sobre_pular = false
	_mouse = false


func atualizar(delta: float) -> void:
	for npc in modelo.local.get("npcs", []):
		atores[npc.id].visible = modelo.visivel(npc)
	if not hud.selecionado.is_empty() and not modelo.visivel(hud.selecionado):
		hud.selecionado = {}
	var eixo := Input.get_axis("ui_left", "ui_right")
	if _tempo_a >= 0:
		_tempo_a += delta
	var esquerda: bool = Input.is_key_pressed(KEY_A) and _tempo_a >= _p.balance.hud.tempo_segurando_a
	if esquerda or Input.is_key_pressed(KEY_D):
		eixo = float(Input.is_key_pressed(KEY_D)) - float(esquerda)
	if eixo != 0:
		_mouse = false
		hud.selecionado = {}
		hud.balao = ""
	var alvo := modelo.avancar(delta, eixo)
	_davi.position.x = roundf(modelo.x)
	_davi.flip_h = modelo.esquerda
	var andar := modelo.andando and _davi.sprite_frames.has_animation("andar")
	_davi.repetir("andar" if andar else "parado")
	hud.atualizar(delta)
	if not alvo.is_empty():
		_interagir(alvo)


## Toque em A consulta os atributos. Segurar A preserva a caminhada da T-020.
func entrada_painel(evento: InputEvent) -> bool:
	var aberto := hud.painel.visible
	var alternar := false
	if evento is InputEventKey and evento.keycode == KEY_A and not evento.echo:
		if evento.pressed:
			_tempo_a = 0.0
		else:
			alternar = _tempo_a >= 0 and _tempo_a < _p.balance.hud.tempo_segurando_a
			_tempo_a = -1.0
	elif evento is InputEventJoypadButton and evento.button_index == JOY_BUTTON_Y and evento.pressed:
		alternar = true
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		if aberto and Hud.MAPA.has_point(evento.position):
			hud.alternar_painel()
			abrir_mapa.emit()
			return true
		alternar = Hud.ATRIBUTOS.has_point(evento.position) or (aberto and Hud.Painel.FECHAR.has_point(evento.position))
	elif aberto and evento.is_action_pressed("ui_cancel"):
		alternar = true
	elif aberto and evento is InputEventMouseMotion:
		hud.mouse = evento.position
		hud.queue_redraw()
		hud.painel.mouse = evento.position
		hud.painel.queue_redraw()
	if alternar:
		suspender()
		hud.alternar_painel()
	return aberto or alternar


func entrada(evento: InputEvent) -> bool:
	if evento is InputEventMouseMotion:
		_mouse = true
		hud.mouse = evento.position
		hud.sobre_pular = Hud.PULAR.has_point(evento.position)
		hud.selecionado = modelo.escolher(evento.position)
		return false
	if evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		if Hud.MAPA.has_point(evento.position):
			abrir_mapa.emit()
		elif Hud.PULAR.has_point(evento.position):
			pular_periodo.emit()
		elif evento.position.y < 29:
			return true
		else:
			var ponto := modelo.escolher(evento.position)
			if ponto.is_empty():
				hud.balao = ""
				modelo.ir(evento.position.x)
			else:
				_destino(ponto)
		return true
	if not evento.is_pressed() or evento.is_echo():
		return false
	if (evento is InputEventKey and evento.keycode == KEY_P) or (
			evento is InputEventJoypadButton and evento.button_index == JOY_BUTTON_RIGHT_SHOULDER):
		pular_periodo.emit()
	elif evento.is_action_pressed("ui_focus_next") or evento.is_action_pressed("ui_down"):
		_selecionar(1)
	elif evento.is_action_pressed("ui_focus_prev") or evento.is_action_pressed("ui_up"):
		_selecionar(-1)
	elif evento.is_action_pressed("ui_accept"):
		var ponto := hud.selecionado
		if ponto.is_empty():
			ponto = modelo.escolher(Vector2(modelo.x, hud.chao - _p.balance.locais.altura_npc / 2))
		if ponto.is_empty():
			_selecionar(1)
		else:
			_destino(ponto)
	else:
		return false
	return true


func _selecionar(sentido: int) -> void:
	hud.balao = ""
	hud.sobre_pular = false
	hud.selecionado = modelo.proximo({} if _mouse else hud.selecionado, sentido)
	_mouse = false


func _destino(ponto: Dictionary) -> void:
	hud.balao = ""
	hud.selecionado = ponto
	modelo.ir(ponto.x_parada, ponto)


func _avisar(motivo: String) -> void:
	hud.falar(hud.textos.motivos.get(motivo, hud.textos.motivos.marca))


func _interagir(ponto: Dictionary) -> void:
	var motivo := modelo.bloqueio(ponto)
	if not motivo.is_empty():
		_avisar(motivo)
	elif ponto.has("atividade"):
		atividade.emit(ponto.atividade, ponto.get("acao", ""))
	elif ponto.has("local"):
		porta.emit(ponto.local)
	elif ponto.has("dialogo"):
		conversa.emit(ponto)
	elif ponto.get("plano", false):
		hud.falar(hud.plano())
	else:
		hud.falar(ponto.pensamento)
