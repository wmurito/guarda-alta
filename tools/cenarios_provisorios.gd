extends RefCounted
## Gera o conjunto de camadas somente se a cena ainda não tiver arte.

var _imagem: Image


func gerar() -> bool:
	var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cenarios.json"))
	for id in catalogo:
		var pasta := "res://assets/cenarios/%s/" % id
		if DirAccess.make_dir_recursive_absolute(pasta) != OK:
			push_error("Não foi possível criar " + pasta)
			return false
		if tem_arte(DirAccess.get_files_at(pasta)):
			continue
		var dados: Dictionary = catalogo[id]
		for camada in dados.camadas:
			var caminho := pasta + String(camada.arquivo)
			if FileAccess.file_exists(caminho):
				continue
			_imagem = Image.create(dados.largura, dados.altura, false, Image.FORMAT_RGBA8)
			_imagem.fill(Color.TRANSPARENT)
			if id == "quarto" and camada.arquivo == "fundo.png":
				_quarto()
			elif camada.arquivo == "fundo.png":
				_fundo(dados)
			elif id == "rua":
				_rua(camada.arquivo)
			elif id == "padaria":
				_balcao()
			elif id == "academia":
				_ringue()
			if _imagem.save_png(caminho) != OK:
				push_error("Falha ao gravar " + caminho)
				return false
			print(caminho)
	return true


static func tem_arte(arquivos: PackedStringArray) -> bool:
	for arquivo in arquivos:
		if arquivo.get_extension().to_lower() == "png":
			return true
	return false


func _r(x: int, y: int, w: int, h: int, cor: String) -> void:
	_imagem.fill_rect(Rect2i(x, y, w, h), Color(cor))


func _fundo(dados: Dictionary) -> void:
	_imagem.fill(Color(dados.cor))
	for x in range(0, int(dados.largura), 80):
		_r(x, 90, 74, 158, "54384e")
		_r(x + 14, 114, 46, 54, "ffca61")
		_r(x + 34, 114, 6, 54, "77516b")
	_r(0, 248, dados.largura, 112, "42435c")


func _quarto() -> void:
	_imagem.fill(Color("#322943"))
	_r(0, 236, 640, 124, "201c35")
	_r(0, 229, 640, 7, "141629")
	# Janela sobre os telhados da Vila e cama junto à parede.
	_r(380, 23, 192, 157, "16152a")
	_r(387, 30, 178, 140, "56549a")
	_r(503, 45, 24, 24, "ffe4ad")
	for i in 8:
		var topo := 86 + (31 * i) % 52
		_r(388 + 22 * i, topo, 22, 170 - topo, "29274e")
		_r(393 + 22 * i, topo + 8, 6, 9, "f7b66e")
	_r(473, 30, 6, 142, "16152a")
	_r(375, 175, 202, 6, "89606a")
	_r(25, 136, 14, 117, "674556")
	_r(39, 195, 209, 57, "513954")
	_r(39, 182, 209, 31, "d6b7ad")
	_r(43, 164, 65, 19, "f9e1c0")
	_r(117, 180, 133, 53, "47688b")
	_r(117, 187, 133, 5, "6db6bc")


func _balcao() -> void:
	_r(0, 273, 435, 37, "402031")
	_r(0, 269, 440, 9, "672f32")
	_r(0, 269, 440, 2, "f4b373")
	_r(0, 272, 440, 3, "b4573e")
	for x in range(0, 430, 22):
		_r(x, 281, 20, 29, "743034")
		_r(x + 2, 281, 3, 29, "913d33")
		_r(x + 12, 286 + x % 7, 2, 12, "592737")


func _rua(arquivo: String) -> void:
	if arquivo == "meio.png":
		# Vasos no passeio, atrás da bicicleta.
		for x in range(48, 1280, 320):
			_r(x, 245, 40, 4, "492434")
			for i in range(6):
				var y := 212 + (i * 7) % 15
				_r(x + i * 6, y, 7, 232 - y, "2c3837")
				_r(x + i * 6, y, 5, 5, "66713c")
			_r(x + 6, 230, 26, 15, "843936")
			_r(x + 4, 229, 30, 5, "b15942")
			_r(x + 4, 229, 30, 2, "ef9e61")
	else:
		for x in range(8, 1280, 80):
			_r(x, 302, 40, 3, "d5a578")
			_r(x + 24, 302, 4, 1, "835466")
		for x in range(110, 1280, 640):
			_r(x, 304, 30, 5, "44293d")
			_r(x + 6, 295, 18, 9, "c04f39")
			_r(x + 9, 286, 12, 9, "ffce91")
			_r(x + 12, 276, 6, 10, "d46441")


func _ringue() -> void:
	for x in [24, 602]:
		_r(x, 163, 14, 143, "251f37")
		_r(x + 3, 164, 3, 140, "613445")
		_r(x - 2, 175, 18, 46, "934057")
		_r(x - 2, 185, 18, 5, "ffca61")
	_r(0, 277, 640, 5, "642839")
	_r(0, 277, 640, 2, "df8866")
