extends RefCounted

const Cenario := preload("res://scripts/arte/cenario.gd")
const Provisorios := preload("res://tools/cenarios_provisorios.gd")


func executar(checar: Callable) -> void:
	checar.call(not Provisorios.tem_arte(["fundo.png.import"]), "metadados não impedem a geração")
	checar.call(Provisorios.tem_arte(["fundo.png"]), "fundo protege a cena inteira")
	checar.call(Provisorios.tem_arte(["meio.PNG"]), "qualquer camada protege a cena inteira")
	var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Cenario.CATALOGO))
	var cenario := Cenario.new()
	var avisos: Array[String] = []
	cenario.aviso.connect(func(texto: String) -> void: avisos.append(texto))
	for id in ["padaria", "rua", "academia", "hub_padaria", "hub_academia", "hub_noite", "quadra"]:
		cenario.configurar(id)
		var dados: Dictionary = catalogo[id]
		var largura := 1280 if id == "rua" else 640
		if id in ["rua", "padaria", "academia"]:
			checar.call(dados.camadas.size() == 1 and dados.camadas[0].arquivo == "fundo.png",
				"arte completa sem sobreposições provisórias em " + id)
		checar.call(cenario.get_child_count() == dados.camadas.size(), "camadas de " + id)
		checar.call(cenario.piso() == dados.chao, "chão de " + id)
		for i in dados.camadas.size():
			var camada := cenario.get_child(i) as Sprite2D
			var item: Dictionary = dados.camadas[i]
			checar.call(camada.texture.get_size() == Vector2(largura, 360) and camada.z_index == item.ordem,
				"dimensão e ordem de %s/%s" % [id, item.arquivo])
	checar.call(avisos.is_empty() and cenario.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
		"cenários carregados sem avisos e sem suavização")
	cenario.configurar("academia")
	cenario.ajustar(Vector2(600, 290), 68)
	checar.call(cenario.piso() == catalogo.academia.chao - 68, "piso no recorte do treino")
	cenario.ajustar(Vector2(600, 260), 82)
	checar.call(cenario.piso() == catalogo.academia.chao - 82, "piso no recorte do sparring")
	cenario.configurar("rua")
	cenario.rolar(1.0)
	var fundo := cenario.get_child(0) as Sprite2D
	checar.call(fundo.region_rect.position.x == 180 and fundo.texture_repeat == CanvasItem.TEXTURE_REPEAT_ENABLED,
		"asfalto e calçada rolam juntos a 180 px/s")
	var volta: float = catalogo.rua.largura / catalogo.rua.camadas[0].velocidade
	cenario.rolar(volta)
	checar.call(cenario.get_child(0).region_rect.position.x == 0.0, "rua volta à origem após uma volta")
	cenario.rolar(volta + 1.0)
	checar.call(cenario.get_child(0).region_rect.position.x == catalogo.rua.camadas[0].velocidade, "rua continua após a emenda")

	# Simula planos independentes sem adicionar arte provisória ao catálogo.
	var planos: Dictionary = catalogo.rua.duplicate(true)
	planos.camadas.append({"arquivo": "fundo.png", "ordem": -1, "velocidade": 90})
	cenario.configurar("rua", planos)
	cenario.rolar(volta)
	checar.call(cenario.get_child(0).region_rect.position.x == 0.0
		and cenario.get_child(1).region_rect.position.x == planos.largura / 2.0,
		"parallax mantém o plano lento na metade ao completar a volta do rápido")

	var falha: Dictionary = catalogo.padaria.duplicate(true)
	falha.camadas.append({"arquivo": "ausente_teste.png", "ordem": 1, "velocidade": 0})
	cenario.configurar("padaria", falha)
	checar.call(avisos.size() == 1 and "imagem ausente" in avisos[0], "avisa sobre camada ausente")
	checar.call(cenario.get_child(1).texture.get_size() == Vector2.ONE
		and cenario.get_child(0).texture.get_width() == 640, "cor lisa só na camada ausente")
	falha = catalogo.hub_noite.duplicate(true)
	falha.largura += 1
	cenario.configurar("hub_noite", falha)
	checar.call(avisos.size() == 2 and "tamanho incorreto" in avisos[1]
		and cenario.get_child(0).texture.get_size() == Vector2.ONE, "tamanho inválido usa cor lisa")
	cenario.free()
