extends AnimatedSprite2D
## Pivô no centro da base. Uma tira inválida afeta apenas a animação correspondente.

signal aviso(mensagem: String)

const CATALOGO := "res://data/arte.json"
const RAIZ := "res://assets/sprites/"


func configurar(id: String, dados: Dictionary = {}) -> void:
	if dados.is_empty():
		var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(CATALOGO))
		dados = catalogo[id]
	var tamanho := Vector2i(dados.largura, dados.altura)
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	scale = Vector2.ONE * float(dados.escala)
	offset = Vector2(0, -tamanho.y * 0.5)
	var lista := SpriteFrames.new()
	lista.remove_animation("default")
	for nome in dados.animacoes:
		var anim: Dictionary = dados.animacoes[nome]
		lista.add_animation(nome)
		lista.set_animation_speed(nome, anim.fps)
		lista.set_animation_loop(nome, anim.loop)
		var caminho := RAIZ + id + "/" + String(anim.arquivo)
		var tira := _carregar(caminho, Vector2i(tamanho.x * int(anim.quadros), tamanho.y))
		for i in int(anim.quadros):
			var quadro := AtlasTexture.new()
			quadro.atlas = tira
			quadro.region = Rect2(Vector2(i * tamanho.x, 0), Vector2(tamanho))
			quadro.filter_clip = true
			lista.add_frame(nome, quadro)
	sprite_frames = lista


func _carregar(caminho: String, esperado: Vector2i) -> Texture2D:
	var textura: Texture2D
	# No pacote exportado, o Godot pode manter apenas a textura importada.
	if ResourceLoader.exists(caminho) and (not OS.has_feature("editor") or FileAccess.file_exists(caminho)):
		textura = load(caminho) as Texture2D
	if textura != null and Vector2i(textura.get_size()) == esperado:
		return textura
	var motivo := "imagem ausente" if textura == null else "tamanho incorreto"
	var mensagem := "%s: %s, esperado %s. Usando retângulo provisório." % [caminho, motivo, esperado]
	push_warning(mensagem)
	aviso.emit(mensagem)
	var imagem := Image.create(esperado.x, esperado.y, false, Image.FORMAT_RGBA8)
	imagem.fill(Color("#da5784"))
	return ImageTexture.create_from_image(imagem)


func repetir(nome: StringName) -> void:
	if animation != nome or not is_playing():
		play(nome)


## A fase vem da cena. O FPS da tira não pode adiantar ou atrasar o contato.
func sincronizar(nome: StringName, fase: float) -> void:
	pause()
	animation = nome
	var ultimo := sprite_frames.get_frame_count(nome) - 1
	frame = roundi(clampf(fase, 0.0, 1.0) * ultimo)
