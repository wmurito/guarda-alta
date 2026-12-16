extends Control
## A cena cuida da apresentação e do input. O roteiro guarda as decisões.

signal terminou
signal salvar

const Dialogo := preload("res://scripts/core/dialogo.gd")
const Personagem := preload("res://scripts/arte/personagem.gd")
const Cenario := preload("res://scripts/arte/cenario.gd")
const PASTA := "res://data/dialogos/"
const OURO := Color("#ffcf80")
const CLARO := Color("#faf1e4")
const FUNDO := Color("#191629")

var _cenario: Cenario
var _ator: Personagem
var _caixa: Control
var _personagens: Dictionary
var _roteiro: Dialogo
var _nome: Label
var _texto: Label
var _dica: Label
var _italico := FontVariation.new()
var _opcoes: Array[Label] = []
var _selecao := 0
var _velocidade: float
var _letras := 0.0
var _presentes: Dictionary = {}


func usar_local(cenario: String, atores: Dictionary) -> bool:
	if cenario.trim_suffix("_34") != _cenario.cena.trim_suffix("_34"):
		return false
	_cenario.hide()
	_presentes = atores
	z_index = 500
	return true


func configurar(id: String, marcas: Dictionary, velocidade: float) -> bool:
	for arquivo in DirAccess.get_files_at(PASTA):
		if arquivo.get_extension() != "json":
			continue
		var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PASTA + arquivo))
		var cenas: Dictionary = dados.get("cenas", {})
		if not cenas.has(id):
			continue
		var cena: Dictionary = cenas[id]
		_personagens = dados.personagens
		_velocidade = velocidade
		_roteiro = Dialogo.new(cena, marcas)
		_montar(cena)
		return true
	return false


func _ready() -> void:
	if _roteiro.terminou():
		_encerrar.call_deferred()
	else:
		_exibir()


func _montar(cena: Dictionary) -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	_cenario = Cenario.new()
	add_child(_cenario)
	_cenario.configurar(cena.cenario)
	_ator = Personagem.new()
	add_child(_ator)
	_faixa(0, 32, Color("#191629e8"))
	var titulo := _rotulo(20, 5, 600, 15)
	titulo.text = cena.titulo
	titulo.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_caixa = Control.new()
	add_child(_caixa)
	_faixa(245, 220, FUNDO)
	_faixa(245, 2, OURO)
	_nome = _rotulo(24, 254, 320, 16)
	_dica = _rotulo(350, 257, 266, 12)
	_dica.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_dica.modulate = Color("#bcb5d7")
	_texto = _rotulo(24, 282, 592, 17)
	_texto.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_texto.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	_italico.base_font = _texto.get_theme_font("font")
	_italico.variation_transform = Transform2D(Vector2.RIGHT, Vector2(-0.2, 1), Vector2.ZERO)
	for i in 3:
		var linha := _rotulo(24, 278, 592, 16)
		linha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_opcoes.append(linha)


func _faixa(y: int, altura: int, cor: Color) -> void:
	var faixa := ColorRect.new()
	faixa.position = Vector2(0, y)
	faixa.size = Vector2(640, altura)
	faixa.color = cor
	(_caixa if _caixa != null else self).add_child(faixa)


func _rotulo(x: int, y: int, largura: int, tamanho: int) -> Label:
	var rotulo := Label.new()
	rotulo.position = Vector2(x, y)
	rotulo.size.x = largura
	rotulo.add_theme_font_size_override("font_size", tamanho)
	rotulo.modulate = CLARO
	(_caixa if _caixa != null else self).add_child(rotulo)
	return rotulo


func _exibir() -> void:
	var fala := _roteiro.atual()
	var pessoa: Dictionary = _personagens.get(fala.quem, {})
	_nome.text = pessoa.get("nome", "")
	_nome.modulate = _cor_nome(fala.get("expressao", ""))
	_ator.hide()
	var presente: Personagem = _presentes.get(pessoa.get("sprite", ""))
	for ator in _presentes.values():
		ator.modulate = Color.WHITE if ator == presente else Color(0.7, 0.7, 0.78)
	if pessoa.get("sprite") != null and (presente == null or not presente.visible):
		_ator.configurar(pessoa.sprite)
		_ator.show()
		var lista := _ator.sprite_frames
		if lista.has_animation("parado") or lista.has_animation("parada"):
			_ator.repetir("parado" if lista.has_animation("parado") else "parada")
		else:
			# Jaguar ainda não tem uma tira de repouso.
			_ator.sincronizar("provocar" if lista.has_animation("provocar") else lista.get_animation_names()[0], 0.0)
	if fala.quem == "narrador":
		_texto.add_theme_font_override("font", _italico)
	else:
		_texto.remove_theme_font_override("font")
	_selecao = 0
	_letras = 0
	_texto.text = fala.get("texto", "")
	_texto.visible_characters = 0
	_texto.visible = not fala.has("escolhas")
	_dica.text = "ESPAÇO / ENTER   ·   Completar"
	_opcoes_visiveis(fala.get("escolhas", []))


func _cor_nome(expressao: String) -> Color:
	match expressao:
		"brava", "bravo", "provocando", "debochado": return Color("#ff8879")
		"animado", "rindo", "aprovando", "sorrindo": return Color("#72ebc3")
		"cansado", "preocupada", "sem_graca": return Color("#c5b1ff")
		"seria", "determinado": return Color("#89ccff")
		_: return OURO


func _opcoes_visiveis(escolhas: Array) -> void:
	if not escolhas.is_empty():
		_dica.text = "↑ ↓   Escolher     ENTER   Confirmar"
	var y := 278.0
	for i in _opcoes.size():
		var linha := _opcoes[i]
		linha.visible = i < escolhas.size()
		if linha.visible:
			linha.position.y = y
			linha.text = ("▶  " if i == _selecao else "     ") + escolhas[i].texto
			linha.modulate = OURO if i == _selecao else CLARO
			y += linha.get_minimum_size().y + 3
	_caixa.position.y = minf(0, 355 - y)
	_ator.position = Vector2(320, minf(245 + _caixa.position.y, _cenario.piso()))


func _process(delta: float) -> void:
	if _texto.visible and _texto.visible_characters < _texto.text.length():
		_letras += delta * _velocidade
		_texto.visible_characters = mini(int(_letras), _texto.text.length())
		if _texto.visible_characters == _texto.text.length():
			_dica.text = "ESPAÇO / ENTER   ·   Avançar"


func _unhandled_input(evento: InputEvent) -> void:
	if _roteiro.terminou() or evento.is_echo():
		return
	var escolhas: Array = _roteiro.atual().get("escolhas", [])
	if evento.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		if _texto.visible_characters < _texto.text.length():
			_letras = _texto.text.length()
			_process(0.0)
			return
		_roteiro.avancar(-1 if escolhas.is_empty() else _selecao)
		if _roteiro.terminou():
			_encerrar()
		else:
			if not escolhas.is_empty():
				salvar.emit()
			_exibir()
	elif not escolhas.is_empty():
		var sentido := 0
		if evento.is_action_pressed("ui_up") or evento.is_action_pressed("ui_left"):
			sentido = -1
		elif evento.is_action_pressed("ui_down") or evento.is_action_pressed("ui_right"):
			sentido = 1
		if sentido != 0:
			get_viewport().set_input_as_handled()
			_selecao = posmod(_selecao + sentido, escolhas.size())
			_opcoes_visiveis(escolhas)


func _encerrar() -> void:
	for ator in _presentes.values():
		ator.modulate = Color.WHITE
	salvar.emit()
	terminou.emit()
