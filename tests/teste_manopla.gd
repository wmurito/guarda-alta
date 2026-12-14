extends RefCounted

const Timing := preload("res://scripts/core/timing_golpe.gd")
const Cena := preload("res://scripts/cenas/cena_treino.gd")


func executar(balance: Dictionary, checar: Callable) -> void:
	var p := Progressao.new(balance)
	p.carregar_dicionario({"experiencia": {"saco": 8, "corda": 3}})
	checar.call(p.experiencia == {"saco": 8, "corda": 3, "manopla": 0}, "migra experiência da T-011")
	var treino := Timing.new(p, "manopla")
	var inicial := treino.janela()
	var golpes := {}
	for i in treino.total:
		treino.avancar(treino.intervalo / 2)
		golpes[treino.pedido()] = true
		treino.responder(treino.pedido())
		treino.responder(treino.pedido())
		treino.avancar(treino.intervalo / 2)
	checar.call(golpes.has_all(["jab", "direto", "gancho"]), "chama os três golpes")
	checar.call(treino.nota() == "S" and treino.pontuacao() == 1.0, "manopla perfeita vale S")
	checar.call(treino.janela() > inicial, "experiência de manopla amplia a janela")
	checar.call(p.experiencia.manopla == treino.total * balance.timing_golpe.experiencia_por_acerto,
		"um ganho por golpe na manopla")
	checar.call(p.experiencia.saco == 8 and p.experiencia.corda == 3, "manopla não treina saco nem corda")
	var copia := Progressao.new(balance)
	copia.carregar_dicionario(JSON.parse_string(JSON.stringify(p.para_dicionario())))
	checar.call(copia.experiencia == p.experiencia, "save preserva manopla")
	copia.reiniciar()
	checar.call(copia.experiencia.manopla == 0, "novo jogo zera manopla")
	_testar_falas(balance, checar)


func _testar_falas(balance: Dictionary, checar: Callable) -> void:
	var cena := Cena.new()
	var dados := balance.duplicate(true)
	dados.atividades.manopla.treino.repeticoes = 4
	cena.configurar(Progressao.new(dados), "manopla")
	var treino := cena.treino
	var falas := cena._falas
	var notas: Array[float] = []
	cena.finished.connect(func(valor: float) -> void: notas.append(valor))
	checar.call(cena._fala in falas.inicio, "fala de início")
	cena._process(cena._inicio)
	for grupo in ["acerto_perfeito", "acerto", "erro", "lento"]:
		checar.call(cena._fala in falas.chamadas[treino.pedido()], "fala corresponde ao golpe")
		cena._process(treino.intervalo / 2)
		if grupo == "lento":
			cena._process(treino.janela() + 0.01)
		else:
			if grupo == "acerto":
				cena._process(treino.janela() * 0.8)
			treino.responder("invalido" if grupo == "erro" else treino.pedido())
			cena._mostrar_resultado()
		checar.call(cena._fala in falas[grupo], "fala de " + grupo)
		cena._process(treino.intervalo - treino.tempo)
	cena._process(dados.timing_golpe.tempo_resultado)
	checar.call(cena._fala == falas.fim[treino.nota()] and notas.is_empty(), "fala da nota antes do fim")
	cena._process(dados.atividades.manopla.treino.tempo_fim)
	cena._process(0.1)
	cena._process(0.1)
	checar.call(notas.size() == 1 and notas[0] == treino.pontuacao(), "manopla emite resultado uma vez")
	cena.free()
