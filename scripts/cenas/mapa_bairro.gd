extends Control
## Marcadores na escala nativa da ilustração. A rota só é cobrada pelo hub.

signal destino_escolhido(id: String)
signal voltar

const Mapa := preload("res://scripts/core/mapa.gd")
const IMAGEM := preload("res://assets/mapa/vila_estrela.png")
const VOLTAR := Rect2(536, 5, 96, 26)
const VIAJAR := Rect2(500, 319, 130, 32)
const FUNDO := Color("#191629")
const CREME := Color("#fff4df")
const OURO := Color("#ffcf80")
const VERDE := Color("#79edca")
const APAGADO := Color("#c1b9cd")

var _mapa: Mapa
var _p: Progressao
var _origem: String
var _textos: Dictionary
var _motivos: Dictionary
var _ids: Array[String] = []
var _selecionado: String
var _mouse := Vector2.ZERO
var _fonte := ThemeDB.fallback_font


func configurar(mapa: Mapa, p: Progressao, origem: String, motivos: Dictionary) -> void:
	_mapa = mapa
	_p = p
	_origem = origem
	_textos = mapa.dados.textos
	_motivos = motivos
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	for id in mapa.dados.marcadores:
		if mapa.visivel(id, p.dia):
			_ids.append(id)
	_selecionado = origem if origem in _ids else _ids[0]


func _centro(id: String) -> Vector2:
	var ponto: Array = _mapa.dados.marcadores[id]
	return Vector2(ponto[0], ponto[1])


func _placa(id: String) -> Rect2:
	var centro := _centro(id)
	if _mapa.dados.placas_laterais.get(id) == "esquerda":
		return Rect2(centro.x - 161, centro.y - 20, 146, 41)
	var y := centro.y + 13 if centro.y < 255 else centro.y - 54
	return Rect2(clampf(centro.x - 73, 5, 489), y, 146, 41)


func _sob_mouse() -> String:
	for id in _ids:
		if _centro(id).distance_to(_mouse) <= 15 or _placa(id).has_point(_mouse):
			return id
	return ""


func _confirmar() -> void:
	if _selecionado == _origem:
		voltar.emit()
	elif _mapa.impedimento(_p, _origem, _selecionado).is_empty():
		destino_escolhido.emit(_selecionado)


func entrada(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion or evento is InputEventMouseButton:
		_mouse = evento.position
		var alvo := _sob_mouse()
		if alvo != "":
			_selecionado = alvo
		if evento is InputEventMouseButton and evento.pressed:
			if evento.button_index == MOUSE_BUTTON_RIGHT or VOLTAR.has_point(_mouse):
				voltar.emit()
			elif evento.button_index == MOUSE_BUTTON_LEFT and (alvo != "" or (
					_selecionado != _origem and VIAJAR.has_point(_mouse))):
				_confirmar()
	elif evento.is_action_pressed("ui_cancel"):
		voltar.emit()
	elif evento.is_action_pressed("ui_accept"):
		_confirmar()
	else:
		var passo := 0
		if evento.is_action_pressed("ui_left") or evento.is_action_pressed("ui_up") or evento.is_action_pressed("ui_focus_prev"):
			passo = -1
		if evento.is_action_pressed("ui_right") or evento.is_action_pressed("ui_down") or evento.is_action_pressed("ui_focus_next"):
			passo = 1
		_selecionado = _ids[posmod(_ids.find(_selecionado) + passo, _ids.size())]
	queue_redraw()


func _linha(x: float, y: float, largura: float, texto: String, cor: Color, tamanho: int = 13) -> void:
	draw_string(_fonte, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)


func _marcador(id: String) -> void:
	var centro := _centro(id)
	var placa := _placa(id)
	var motivo := _mapa.impedimento(_p, _origem, id)
	var cor := VERDE if motivo.is_empty() else APAGADO
	var estado: String = _textos.aberto
	if motivo == "hora":
		estado = _mapa.aviso(id, motivo, _motivos)
	elif motivo != "":
		estado = _textos.bloqueado
	if id == _origem:
		cor = OURO
		estado = _textos.atual % (_textos.aberto if motivo.is_empty() else _textos.fechado)
	else:
		estado += " · " + (_textos.tempo % _mapa.minutos(_origem, id))
	var foco := id == _selecionado
	draw_circle(centro, 11 if foco else 9, FUNDO)
	draw_circle(centro, 8 if foco else 6, cor)
	draw_circle(centro, 3, FUNDO)
	draw_rect(placa, FUNDO if cor != APAGADO else Color("#302a40eb"))
	draw_rect(placa, OURO if foco else cor.darkened(0.45), false, 2 if foco else 1)
	_linha(placa.position.x, placa.position.y + 16, placa.size.x, _mapa.locais[id].nome,
		APAGADO if cor == APAGADO else CREME)
	_linha(placa.position.x, placa.position.y + 33, placa.size.x, estado, cor, 11)


func _draw() -> void:
	draw_texture(IMAGEM, Vector2.ZERO)
	draw_rect(Rect2(0, 0, 640, 36), FUNDO)
	_linha(0, 24, 150, _textos.titulo, OURO, 18)
	_linha(150, 23, 370, _textos.relogio % [_p.dia, _p.hora_texto(), _p.energia], CREME)
	draw_rect(VOLTAR, OURO if VOLTAR.has_point(_mouse) else Color("#383148"))
	_linha(VOLTAR.position.x, 23, VOLTAR.size.x, _textos.fechar, FUNDO if VOLTAR.has_point(_mouse) else CREME)
	for id in _ids:
		_marcador(id)
	draw_rect(Rect2(0, 310, 640, 50), FUNDO)
	var motivo := _mapa.impedimento(_p, _origem, _selecionado)
	var atual := _selecionado == _origem
	var detalhe: String = _textos.ajuda
	if not motivo.is_empty():
		detalhe = _mapa.aviso(_selecionado, motivo, _motivos)
	elif not atual:
		var minuto := int(_p.minuto) + _mapa.minutos(_origem, _selecionado)
		var hora := "%02d:%02d" % [minuto / 60, minuto % 60]
		detalhe = _textos.viagem % [hora, _p.balance.locais.energia_viagem]
	draw_string(_fonte, Vector2(15, 330), _mapa.locais[_selecionado].nome, HORIZONTAL_ALIGNMENT_LEFT, 475, 14, OURO)
	draw_string(_fonte, Vector2(15, 347), detalhe, HORIZONTAL_ALIGNMENT_LEFT, 475, 12, CREME)
	if atual:
		return
	var ativo := motivo.is_empty()
	draw_rect(VIAJAR, VERDE if ativo else Color("#393148"))
	_linha(VIAJAR.position.x, 340, VIAJAR.size.x, _textos.viajar if ativo else _textos.bloqueado,
		FUNDO if ativo else APAGADO)
