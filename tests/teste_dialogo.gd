extends RefCounted

const Dialogo := preload("res://scripts/core/dialogo.gd")
const Cena := preload("res://scripts/cenas/cena_dialogo.gd")


func executar(balance: Dictionary, checar: Callable) -> void:
	var arco: Dictionary = _ler(Cena.PASTA + "arco1.json")
	var cenarios := _ler("res://data/cenarios.json")
	var arte := _ler("res://data/arte.json")
	for arquivo in DirAccess.get_files_at(Cena.PASTA):
		if arquivo.get_extension() != "json":
			continue
		var dados := _ler(Cena.PASTA + arquivo)
		checar.call(not dados.is_empty(), "arquivo de diálogo válido " + arquivo)
		_conferir_textos(dados, arquivo, checar)
		var cenas: Dictionary = dados.get("cenas", {})
		for id in cenas:
			var cena: Dictionary = cenas[id]
			checar.call(cenarios.has(cena.cenario) and not cena.falas.is_empty(), "cenário e falas de " + id)
			for fala in cena.falas:
				if fala.quem != "narrador":
					var pessoa: Dictionary = dados.personagens.get(fala.quem, {})
					checar.call(pessoa.has("nome") and (pessoa.sprite == null or arte.has(pessoa.sprite)),
						"personagem de %s em %s" % [fala.quem, id])
				if fala.has("escolhas"):
					checar.call(fala.escolhas.size() in [1, 2, 3], "quantidade de escolhas em " + id)
			var painel := Cena.new()
			checar.call(painel.configurar(id, {}, balance.dialogo.caracteres_por_segundo), "abrir " + id)
			painel.free()
			var marcas := {}
			var roteiro := Dialogo.new(cena, marcas)
			for i in cena.falas.size():
				if roteiro.terminou():
					break
				roteiro.avancar(0 if roteiro.atual().has("escolhas") else -1)
			checar.call(roteiro.terminou() and marcas.get(cena.fim.marca) == cena.fim.valor,
				"fim da cena " + id)
	_testar_proposta(arco.cenas, checar)
	_testar_marcas(arco.cenas, balance, checar)


func _ler(caminho: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string(caminho))


# Inclui falas em listas de textos (manopla e trabalho), opções e eventos da padaria.
func _conferir_textos(valor: Variant, caminho: String, checar: Callable) -> void:
	if valor is Dictionary:
		for chave in valor:
			if chave not in ["descricao", "personagens", "personagem", "quem", "expressao",
					"titulo", "cenario", "marca", "valor", "gatilho", "se", "extras"]:
				_conferir_textos(valor[chave], caminho + "/" + chave, checar)
	elif valor is Array:
		for i in valor.size():
			_conferir_textos(valor[i], caminho + "/" + str(i), checar)
	elif valor is String:
		checar.call(valor.length() <= 90, "limite de 90 caracteres em " + caminho)


func _testar_proposta(cenas: Dictionary, checar: Callable) -> void:
	for resposta in [0, 1]:
		var marcas := {}
		var roteiro := Dialogo.new(cenas.c4_a_proposta, marcas)
		for i in cenas.c4_a_proposta.falas.size():
			if roteiro.terminou() or roteiro.atual().has("escolhas"):
				break
			roteiro.avancar()
		checar.call(not roteiro.avancar() and not roteiro.avancar(2) and marcas.is_empty(),
			"aguarda opção válida antes de gravar")
		checar.call(roteiro.avancar(resposta) and marcas.get("aceitou_cida") == (resposta == 0),
			"grava a resposta sem perder o valor falso")
		var respostas := []
		for i in cenas.c4_a_proposta.falas.size():
			if roteiro.terminou():
				break
			if roteiro.atual().has("se"):
				respostas.append(roteiro.atual().se.valor)
			roteiro.avancar()
		checar.call(respostas == [resposta == 0], "apenas a fala correspondente aparece")
		checar.call(marcas.get("viu_c4") and not roteiro.avancar(), "fim gravado uma vez")


func _testar_marcas(cenas: Dictionary, balance: Dictionary, checar: Callable) -> void:
	var p := Progressao.new(balance)
	var condicional := {"se": {"marca": "decisao", "valor": false}, "texto": "A"}
	var escolha := {"escolhas": [{}, {}, {"marca": "decisao", "valor": false}]}
	var roteiro := Dialogo.new({"falas": [condicional, escolha, condicional]}, p.marcas)
	checar.call(roteiro.atual() == escolha, "marca ausente não equivale a falso")
	checar.call(roteiro.avancar(2) and roteiro.atual() == condicional, "terceira opção e condição")
	var visita := Dialogo.new(cenas.c4b_a_vo_convence, p.marcas)
	checar.call(not p.marcas.has("aceitou_cida"), "não antecipa o fim")
	for i in cenas.c4b_a_vo_convence.falas.size():
		visita.avancar()
	var salvo: Dictionary = JSON.parse_string(JSON.stringify(p.para_dicionario()))
	p.reiniciar()
	checar.call(p.marcas.is_empty(), "novo jogo limpa marcas")
	p.carregar_dicionario(salvo)
	checar.call(p.marcas == {"decisao": false, "aceitou_cida": true, "castigo_corrida": true},
		"save preserva escolhas, fim e extras")
	p.carregar_dicionario({})
	checar.call(p.marcas.is_empty(), "save antigo sem marcas")
