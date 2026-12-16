extends RefCounted

const Personagem := preload("res://scripts/arte/personagem.gd")
const Cena := preload("res://scripts/cenas/cena_treino.gd")


func executar(balance: Dictionary, checar: Callable) -> void:
	var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(Personagem.CATALOGO))
	var elenco := {
		"marcao": ["parado", "rir", "treinar_pneu", "guarda", "jab", "levar_golpe"],
		"tuta": ["parado", "falar", "cair", "guarda", "jab", "levar_golpe"],
		"livia": ["parada", "fotografar", "andar", "sentar_banco"],
		"caio": ["parado", "guarda", "jab_rapido", "esquiva", "levar_golpe"],
		"jaguar": ["provocar", "avancar", "golpe_largo", "cansado", "levar_golpe"],
	}
	for id in elenco:
		var animacoes: Dictionary = catalogo.get(id, {}).get("animacoes", {})
		checar.call(animacoes.has_all(elenco[id]), "animações obrigatórias de " + id)
	for id in catalogo:
		var dados: Dictionary = catalogo[id]
		var ator := Personagem.new()
		var avisos: Array[String] = []
		ator.aviso.connect(func(texto: String) -> void: avisos.append(texto))
		ator.configurar(id)
		var lista := ator.sprite_frames
		checar.call(avisos.is_empty() and ator.texture_filter == CanvasItem.TEXTURE_FILTER_NEAREST,
			"tiras válidas e filtro nearest em " + id)
		for nome in dados.animacoes:
			var anim: Dictionary = dados.animacoes[nome]
			var n := int(anim.quadros)
			checar.call(lista.get_frame_count(nome) == n and lista.get_animation_speed(nome) == anim.fps
				and lista.get_animation_loop(nome) == anim.loop, "configuração de %s/%s" % [id, nome])
			var ultimo := lista.get_frame_texture(nome, n - 1) as AtlasTexture
			if id in elenco:
				var caminho := "%s%s/%s.png" % [Personagem.RAIZ, id, nome]
				checar.call(ultimo.atlas.resource_path == caminho, "tira carregada de " + caminho)
			var largura := int(anim.get("largura", dados.largura))
			var altura := int(anim.get("altura", dados.altura))
			ator.animation = nome
			checar.call(ator.scale == Vector2.ONE * float(anim.get("escala", dados.escala))
				and ator.offset.y == -altura * 0.5, "escala e base de %s/%s" % [id, nome])
			checar.call(ultimo.region == Rect2((n - 1) * largura, 0, largura, altura),
				"último recorte de %s/%s" % [id, nome])
		ator.free()
	_testar_falha(catalogo.davi, "ausente_teste.png", "imagem ausente", checar)
	_testar_falha(catalogo.davi, catalogo.davi.animacoes.jab.arquivo, "tamanho incorreto", checar)
	_testar_sincronia(balance, checar)


func _testar_falha(davi: Dictionary, arquivo: String, motivo: String, checar: Callable) -> void:
	var dados := davi.duplicate(true)
	dados.animacoes.jab.arquivo = arquivo
	dados.animacoes.jab.quadros += 1
	var ator := Personagem.new()
	var avisos: Array[String] = []
	ator.aviso.connect(func(texto: String) -> void: avisos.append(texto))
	ator.configurar("davi", dados)
	checar.call(avisos.size() == 1 and arquivo in avisos[0] and motivo in avisos[0], "aviso de " + motivo)
	ator.sincronizar("jab", 0.5)
	var quadro := ator.sprite_frames.get_frame_texture("jab", ator.frame) as AtlasTexture
	checar.call(quadro.atlas is ImageTexture and quadro.get_size() == Vector2(dados.largura, dados.altura),
		"retângulo provisório mantém o recorte com " + motivo)
	checar.call(ator.sprite_frames.get_frame_texture("direto", 0).atlas.resource_path.ends_with("direto.png"),
		"outras animações continuam disponíveis")
	ator.free()


func _testar_sincronia(balance: Dictionary, checar: Callable) -> void:
	for id in ["saco", "corda", "manopla"]:
		var cena := Cena.new()
		var atores := {}
		for nome in ["davi", "dona_cida"]:
			var ator := Personagem.new()
			ator.configurar(nome)
			atores[nome] = ator
		cena.configurar(Progressao.new(balance), id, atores)
		if id == "manopla":
			cena._process(cena._inicio)
		cena._process(cena.treino.intervalo / 2.0)
		if id == "manopla":
			checar.call(cena._cida.animation == &"instrucoes" and _no_meio(cena._cida),
				"manopla estendida no centro da janela")
		cena.treino.responder(cena.treino.pedido())
		cena._animacao = cena._tempo_acao
		cena._mostrar_resultado()
		if id == "saco":
			checar.call(cena._davi.animation == &"saco" and cena._davi.frame == 2,
				"contato no terceiro quadro junto do acerto")
		cena._process(cena._tempo_acao / 2.0)
		var nome: String = "corda" if id == "corda" else "sombra"
		if id == "saco":
			checar.call(cena._davi.frame == 1, "luva retorna após o contato")
		else:
			checar.call(cena._davi.animation == nome and _no_meio(cena._davi),
				"pico da ação acompanha o relógio em " + id)
		cena.free()
		for ator in atores.values():
			ator.free()


func _no_meio(ator: Personagem) -> bool:
	return ator.frame == roundi((ator.sprite_frames.get_frame_count(ator.animation) - 1) * 0.5)
