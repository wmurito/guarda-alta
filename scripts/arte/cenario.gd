extends Node2D
## O plano dos personagens é zero. O cenário usa coordenadas em pixels da imagem original.

signal aviso(mensagem: String)

const CATALOGO := "res://data/cenarios.json"
const RAIZ := "res://assets/cenarios/"

var cena: String
var chao: float
var _tamanho: Vector2
var _origem: Vector2
var _camadas: Array[Sprite2D] = []
var _velocidades: Array[float] = []


func configurar(id: String, dados: Dictionary = {}) -> void:
	if id == cena and dados.is_empty():
		return
	for camada in _camadas:
		camada.free()
	_camadas.clear()
	_velocidades.clear()
	if dados.is_empty():
		var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CATALOGO))
		dados = catalogo[id]
	cena = id
	_tamanho = Vector2(dados.largura, dados.altura)
	chao = dados.chao
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	for item in dados.camadas:
		var camada := Sprite2D.new()
		camada.centered = false
		camada.z_index = item.ordem
		camada.texture_repeat = CanvasItem.TEXTURE_REPEAT_ENABLED
		camada.region_enabled = true
		var cor := Color(dados.cor)
		if item.arquivo != "fundo.png":
			cor.a = 0.15
		camada.texture = _carregar(RAIZ + id + "/" + item.arquivo, cor)
		add_child(camada)
		_camadas.append(camada)
		_velocidades.append(item.velocidade)
	ajustar(Vector2(640, 360))


func _carregar(caminho: String, cor: Color) -> Texture2D:
	var textura: Texture2D
	if ResourceLoader.exists(caminho) and (not OS.has_feature("editor") or FileAccess.file_exists(caminho)):
		textura = load(caminho) as Texture2D
	if textura != null and textura.get_size() == _tamanho:
		return textura
	var motivo := "imagem ausente" if textura == null else "tamanho incorreto"
	var mensagem := "%s: %s, esperado %s. Usando cor lisa." % [caminho, motivo, _tamanho]
	push_warning(mensagem)
	aviso.emit(mensagem)
	var imagem := Image.create(1, 1, false, Image.FORMAT_RGBA8)
	imagem.fill(cor)
	return ImageTexture.create_from_image(imagem)


func ajustar(area: Vector2, topo: float = 0) -> void:
	# Recorte em pixels nativos, sem deformar os objetos do fundo.
	_origem = Vector2(roundf((640 - area.x) / 2.0), topo)
	for camada in _camadas:
		camada.region_rect = Rect2(_origem, area)


func piso() -> float:
	return chao - _origem.y


func rolar(segundos: float) -> void:
	for i in _camadas.size():
		var recorte := _camadas[i].region_rect
		recorte.position.x = _origem.x + fposmod(floorf(segundos * _velocidades[i]), _tamanho.x)
		_camadas[i].region_rect = recorte
