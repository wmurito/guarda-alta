extends RefCounted

const Exploracao := preload("res://scripts/core/exploracao.gd")


func executar(balance: Dictionary, checar: Callable) -> void:
	var locais: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/locais.json"))
	var cenarios: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/cenarios.json"))
	var p := Progressao.new(balance)
	_testar_caminhada(locais, p, checar)
	for id in locais:
		var local: Dictionary = locais[id]
		var mapa := Exploracao.new(local, p, cenarios[local.cenario].chao)
		if local.has("area_chao"):
			continue
		checar.call(mapa.livre(mapa.posicao), "início dentro de " + id)
		for ponto in mapa.pontos:
			var valido: bool = ponto.x_parada >= local.x_min and ponto.x_parada <= local.x_max
			if ponto.has("atividade"):
				valido = valido and balance.atividades.has(ponto.atividade)
			if ponto.has("local"):
				valido = valido and locais.has(ponto.local)
			checar.call(valido, "destino de %s/%s" % [id, ponto.id])
	var padaria := Exploracao.new(locais.padaria, p, cenarios.padaria.chao)
	var forno := padaria.escolher(Vector2(500, 120))
	checar.call(forno.get("atividade") == "sovar_massa", "clique no forno")
	checar.call(padaria.escolher(Vector2(310, 308)).is_empty(), "chão sem ponto")
	checar.call(padaria.proximo({}, -1).id == "vo_zilda", "seleção reversa começa no último ponto")
	padaria.interagir(forno)
	checar.call(padaria.avancar(0.1).is_empty() and padaria.andando and
		is_equal_approx(padaria.posicao.x, locais.padaria.x_inicio + 0.1 * balance.locais.velocidade_andar),
		"anda na velocidade configurada sem iniciar antes da chegada")
	checar.call(padaria.avancar(10) == forno and not padaria.esquerda and padaria.avancar(1).is_empty(),
		"vira para o alvo e dispara apenas uma vez")
	padaria.ir(Vector2(-100, 0))
	padaria.avancar(10)
	checar.call(padaria.posicao.x == locais.padaria.x_min and padaria.esquerda, "limite esquerdo")
	padaria.interagir(forno)
	checar.call(padaria.avancar(10, Vector2.RIGHT).is_empty() and padaria.posicao.x == locais.padaria.x_max,
		"controle manual cancela o ponto e respeita o limite direito")
	checar.call(padaria.bloqueio(forno).is_empty(), "forno disponível")
	p.energia = 0
	checar.call(padaria.bloqueio(forno) == "energia", "sem energia")
	p.energia = 100
	p.dinheiro = 0
	checar.call(padaria.bloqueio(padaria.escolher(Vector2(245, 160))) == "dinheiro", "lanche sem dinheiro")
	p.trabalhos_hoje.sovar_massa = balance.atividades.sovar_massa.limite_dia
	checar.call(padaria.bloqueio(forno) == "limite", "limite diário")
	var vo := padaria.escolher(Vector2(380, 220))
	padaria.interagir(vo)
	var academia := Exploracao.new(locais.academia, p, cenarios.academia.chao)
	var saco := academia.escolher(Vector2(240, 90))
	checar.call(academia.bloqueio(saco) == "academia", "academia antes da abertura")
	p.minuto = balance.dia.academia_minuto
	checar.call(not padaria.visivel(vo) and padaria.avancar(10).is_empty(), "NPC foi embora durante a caminhada")
	checar.call(padaria.bloqueio(forno) == "padaria", "expediente encerrado")
	checar.call(academia.bloqueio(saco) == "aceitou_cida", "academia exige convite")
	p.marcas.aceitou_cida = true
	checar.call(academia.bloqueio(saco).is_empty(), "academia aberta na hora exata")
	checar.call(academia.escolher(Vector2(540, 180)).id == "ringue", "Bia ausente antes da cena 5")
	p.marcas.viu_c5 = true
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/rotinas.json"))
	preload("res://scripts/core/rotinas.gd").new(p, dados, {}).atualizar(academia)
	checar.call(academia.escolher(Vector2(540, 180)).id == "bia", "NPC tem prioridade sobre o ringue")
	var escada := Exploracao.new(locais.escadaria, p, cenarios.hub_padaria.chao)
	var marcao := escada.pontos.back() as Dictionary
	p.minuto = 5 * 60
	checar.call(escada.visivel(marcao), "Marcão aparece com horário e marca")
	p.minuto = 7 * 60
	checar.call(not escada.visivel(marcao), "fim do horário de Marcão é exclusivo")
	p.minuto = balance.dia.noite_minuto
	checar.call(academia.bloqueio(saco) == "academia", "academia fechada à noite")
	var casa := Exploracao.new(locais.casa, p, cenarios.quarto.chao)
	checar.call(casa.escolher(Vector2(580, 105)).atividade == "lutas_antigas", "TV em casa")
	checar.call(casa.bloqueio(casa.escolher(Vector2(80, 185))).is_empty(), "cama liberada à noite")


func _testar_caminhada(locais: Dictionary, p: Progressao, checar: Callable) -> void:
	var cena := preload("res://scripts/cenas/local.gd").new()
	var textos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/interface_locais.json"))
	cena.configurar(p, locais, textos)
	var davi := cena.atores.davi as AnimatedSprite2D
	var piso := davi.position.y
	checar.call(davi.animation == &"parado", "Davi começa em repouso")
	cena.modelo.ir(Vector2(locais.padaria.x_min, piso))
	cena.atualizar(0.1)
	checar.call(davi.animation == &"andar" and davi.flip_h and davi.position.y == piso,
		"usa a tira de caminhada para a esquerda no chão")
	cena.modelo.ir(Vector2(locais.padaria.x_max, piso))
	cena.atualizar(0.1)
	checar.call(davi.animation == &"andar" and not davi.flip_h, "vira para a direita ao mudar o destino")
	cena.atualizar(10)
	checar.call(davi.animation == &"parado" and davi.position == Vector2(locais.padaria.x_max, piso),
		"retorna à pose parada ao chegar")
	cena.free()
