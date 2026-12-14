extends RefCounted

const Timing := preload("res://scripts/core/timing_golpe.gd")


func executar(balance: Dictionary, checar: Callable) -> void:
	_testar_encerramento(balance, checar)
	var p := Progressao.new(balance)
	var cfg: Dictionary = balance.timing_golpe
	var saco := Timing.new(p, "saco")
	var corda := Timing.new(p, "corda")
	var inicial := saco.janela()
	var perfeito: float = inicial * cfg.fracao_perfeito
	checar.call(saco.avaliar(0, -perfeito) == "perfeito", "limite antecipado do perfeito")
	checar.call(saco.avaliar(0, inicial) == "bom", "limite final do bom")
	checar.call(saco.avaliar(0, inicial + 0.001) == "erro", "atraso fora da janela")
	checar.call(saco.avaliar(0, -inicial - 0.001) == "erro", "antecipação fora da janela")

	saco.avancar(saco.intervalo / 2)
	saco.responder("jab")
	saco.responder("jab")
	checar.call(saco.acertos == 1 and p.experiencia.saco == cfg.experiencia_por_acerto, "um acerto por ciclo")
	checar.call(saco.janela() > inicial and corda.janela() == inicial, "experiência específica do saco")
	saco.avancar(saco.intervalo + inicial * 0.8)
	saco.responder(saco.pedido())
	checar.call(saco.resultado == "bom" and saco.acertos == 2, "bom também dá experiência")
	saco.avancar(saco.intervalo - inicial * 0.8)
	saco.responder("gancho")
	checar.call(saco.resultado == "erro" and saco.acertos == 2, "golpe errado no centro não pontua")
	saco.avancar(saco.total * saco.intervalo)
	saco.responder("jab")
	checar.call(saco.terminou() and is_equal_approx(saco.pontuacao(), (1.0 + cfg.peso_bom) / saco.total),
		"score ponderado inclui ciclos sem resposta e ignora entradas após o fim")
	corda.avancar(corda.intervalo / 2 + inicial + 0.01)
	corda.responder("pulo")
	checar.call(corda.resultado == "erro" and p.experiencia.corda == 0, "pulo atrasado não dá experiência")

	p.atributos.tecnica += 1
	var com_tecnica := corda.janela()
	p.atributos.velocidade += 1
	checar.call(com_tecnica > inicial and corda.janela() > com_tecnica, "técnica e velocidade ampliam janela")
	for id in ["saco", "corda"]:
		var serie := Timing.new(p, id)
		for i in serie.total:
			serie.avancar(serie.intervalo / 2)
			serie.responder(serie.pedido())
			serie.avancar(serie.intervalo / 2)
		checar.call(serie.terminou() and serie.pontuacao() == 1.0, "série perfeita de " + id)
		checar.call(p.aplicar_atividade(id, serie.pontuacao()).nota == "S", "nota S em " + id)

	var copia := Progressao.new(balance)
	p.virar_dia()
	copia.carregar_dicionario(JSON.parse_string(JSON.stringify(p.para_dicionario())))
	checar.call(copia.experiencia == p.experiencia and copia.experiencia.saco > copia.experiencia.corda,
		"experiência de cada treino persiste na virada e no save")
	copia.carregar_dicionario({"dia": 3})
	checar.call(copia.experiencia == {"saco": 0, "corda": 0, "manopla": 0}, "save antigo começa sem experiência")
	p.experiencia.corda = 100000
	checar.call(corda.janela() == cfg.janela_maxima, "janela respeita o teto")
	p.reiniciar()
	checar.call(p.experiencia == copia.experiencia, "novo jogo zera experiência")


func _testar_encerramento(balance: Dictionary, checar: Callable) -> void:
	for id in ["saco", "corda"]:
		var cena := preload("res://scripts/cenas/cena_treino.gd").new()
		cena.configurar(Progressao.new(balance), id)
		var notas: Array[float] = []
		cena.finished.connect(func(score: float) -> void: notas.append(score))
		var duracao := cena.treino.intervalo * cena.treino.total
		cena._process(duracao + 1.0)
		cena._process(1.0)
		checar.call(notas.size() == 1 and notas[0] == 0.0, "sem entrada, encerra uma vez com zero em " + id)
		cena.free()
