extends RefCounted

const Mapa := preload("res://scripts/core/mapa.gd")


func executar(balance: Dictionary, checar: Callable) -> void:
	var dados := _ler("mapa")
	var locais := _ler("locais")
	var mapa := Mapa.new(dados, locais, _ler("dialogos/arco1").cenas)
	var p := Progressao.new(balance)
	_testar_placas(mapa, checar)
	var motivos: Dictionary = _ler("interface_locais").motivos
	checar.call("18:00" in mapa.aviso("academia", "hora", motivos), "mostra hora de abertura")
	checar.call(mapa.aviso("academia", "aceitou_cida", motivos) == motivos.aceitou_cida,
		"explica a marca que falta")
	var visiveis := 0
	for id in locais:
		checar.call(dados.marcadores.has(id) and dados.marcadores[id].size() == 2, "marcador de " + id)
		if mapa.visivel(id, p.dia):
			visiveis += 1
	checar.call(visiveis == 6 and not mapa.visivel("quadra", 1), "seis locais em dia comum")
	checar.call(mapa.visivel("quadra", 2) and mapa.visivel("quadra", 25), "eventos do Arco 1")
	checar.call(not mapa.viajar(p, "padaria", "quadra"), "não entra na quadra fora do evento")
	checar.call(mapa.minutos("padaria", "escadaria") == 5 and mapa.minutos("escadaria", "padaria") == 5,
		"tempo especial vale nos dois sentidos")
	checar.call(mapa.minutos("padaria", "casa") == dados.viagem.padrao, "viagem padrão")
	checar.call(mapa.minutos("padaria", "padaria") == 0 and not mapa.viajar(p, "padaria", "padaria"),
		"local atual não cobra viagem")
	checar.call(mapa.impedimento(p, "padaria", "academia") == "hora", "academia fechada de manhã")
	checar.call(mapa.impedimento(p, "padaria", "oficina") == "viu_c5", "oficina exige marca")
	checar.call(not mapa.viajar(p, "padaria", "praca"), "praça exige a noite de lutas")
	checar.call(p.energia == balance.inicio.energia and p.minuto == balance.dia.inicio_minuto,
		"destino bloqueado não consome recursos")
	checar.call(mapa.viajar(p, "padaria", "escadaria") and p.minuto == balance.dia.inicio_minuto + 5
		and p.energia == balance.inicio.energia - balance.locais.energia_viagem, "custo exato da viagem")
	var salvo := p.para_dicionario()
	p.reiniciar()
	p.carregar_dicionario(salvo)
	checar.call(p.local_atual == "escadaria", "save restaura destino")
	p.minuto = balance.dia.academia_minuto - 5
	checar.call(mapa.impedimento(p, "escadaria", "padaria") == "chegada", "fecha ao chegar")
	p.minuto = balance.dia.academia_minuto
	checar.call(mapa.impedimento(p, "escadaria", "padaria") == "hora", "expediente encerrado")
	checar.call(mapa.impedimento(p, "escadaria", "academia") == "aceitou_cida", "falta o convite")
	p.marcas.aceitou_cida = true
	checar.call(mapa.viajar(p, "escadaria", "academia") and p.local_atual == "academia",
		"academia aberta após aceitar")
	p.minuto = balance.dia.noite_minuto - 1
	checar.call(mapa.viajar(p, "academia", "casa") and p.periodo_atual() == Progressao.PERIODO_NOITE
		and p.local_atual == "casa", "cruza período sem mudar o destino")
	p.energia = 0
	checar.call(not mapa.viajar(p, "casa", "escadaria"), "sem energia para viajar")
	p.dia = 2
	var antes := p.minuto
	checar.call(mapa.viajar(p, "casa", "quadra", true) and p.energia == 0
		and p.minuto == antes + dados.viagem.padrao, "convocação gasta tempo sem energia negativa")
	p.minuto = balance.dia.fim_minuto - 1
	checar.call(mapa.impedimento(p, "quadra", "casa") == "fim", "não chega após meia-noite")
	p.virar_dia()
	checar.call(p.local_atual.is_empty(), "novo dia começa no local inicial")
	p.carregar_dicionario({})
	checar.call(p.local_atual.is_empty(), "compatibilidade com save antigo")


func _testar_placas(mapa: Mapa, checar: Callable) -> void:
	var tela := preload("res://scripts/cenas/mapa_bairro.gd").new()
	tela._mapa = mapa
	var area := Rect2(0, 36, 640, 274)
	for id in mapa.dados.marcadores:
		var placa := tela._placa(id)
		var livre := area.encloses(placa)
		for outro in mapa.dados.marcadores:
			if outro != id and placa.intersects(tela._placa(outro)):
				livre = false
			if placa.grow(11).has_point(tela._centro(outro)):
				livre = false
		checar.call(livre, "placa legível sem sobrepor outro marcador em " + id)
	tela.free()


func _ler(id: String) -> Dictionary:
	return JSON.parse_string(FileAccess.get_file_as_string("res://data/%s.json" % id))
