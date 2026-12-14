extends RefCounted


func executar(balance: Dictionary, checar: Callable) -> void:
	_testar_padaria(balance, checar)
	var limites := {"sovar_massa": 2, "entregas": 2, "balcao": 1}
	var p := Progressao.new(balance)
	for id in limites:
		for vez in int(limites[id]):
			checar.call(not p.limite_atingido(id), "permite %s dentro do limite" % id)
			var qualidade := p.qualidade_trabalho(id)
			var resultado := p.aplicar_atividade(id)
			checar.call(resultado.nota == balance.trabalho.notas[qualidade], "nota da cena de " + id)
		var antes := p.para_dicionario()
		checar.call(p.limite_atingido(id) and p.aplicar_atividade(id).is_empty(), "bloqueia excesso de " + id)
		checar.call(antes == p.para_dicionario(), "excesso não muda ganhos nem relógio")
	checar.call(p.sequencia == 0 and not p.limite_atingido("lanche"), "trabalho sem sequência e lanche livre")
	var copia := Progressao.new(balance)
	copia.carregar_dicionario(JSON.parse_string(JSON.stringify(p.para_dicionario())))
	for id in limites:
		checar.call(copia.limite_atingido(id), "save mantém limite de " + id)
	copia.virar_dia()
	checar.call(copia.trabalhos_hoje.is_empty(), "virada libera todas as tarefas")
	copia.aplicar_atividade("balcao")
	copia.reiniciar()
	checar.call(not copia.limite_atingido("balcao"), "novo jogo libera balcão")

	var dados := balance.duplicate(true)
	dados.trabalho.variacao = 0.0
	var teste := Progressao.new(dados)
	teste.energia = 0
	checar.call(teste.qualidade_trabalho("sovar_massa") == "ruim", "exaustão prejudica a massa")
	teste.energia = 80
	checar.call(teste.qualidade_trabalho("sovar_massa") == "media", "qualidade média")
	teste.moral = 100
	checar.call(teste.qualidade_trabalho("sovar_massa") == "boa", "moral melhora a qualidade")
	teste.moral = 70
	for id in limites:
		var atributo: String = dados.atividades[id].atributo_trabalho
		teste.atributos[atributo] = 10
		checar.call(teste.qualidade_trabalho(id) == "boa", "atributo da tarefa melhora " + id)
		teste.atributos[atributo] = 5
	dados.trabalho.variacao = balance.trabalho.variacao
	dados.trabalho.minimo_boa = 71
	var primeira := teste.qualidade_trabalho("entregas")
	checar.call(primeira == teste.qualidade_trabalho("entregas"), "mesma semente mantém a qualidade")
	var resultados := {}
	for semente in range(32):
		dados.trabalho.semente = semente
		resultados[teste.qualidade_trabalho("entregas")] = true
	checar.call(resultados.has("boa") and resultados.has("media"), "semente varia o resultado perto do limite")


func _testar_padaria(balance: Dictionary, checar: Callable) -> void:
	var estado := preload("res://scripts/autoload/game_state.gd").new()
	estado.balance = balance
	estado.p = Progressao.new(balance)
	estado.padaria = estado.Padaria.new(balance.padaria)
	var inicio: int = estado.padaria.clientela
	for id in ["sovar_massa", "sovar_massa", "balcao", "entregas"]:
		estado.p.energia = 100
		estado.p.moral = 100
		var resultado := estado.aplicar_atividade(id, 0.0)
		checar.call(resultado.nota == "A", "qualidade boa independe do score manual de " + id)
	checar.call(estado.aplicar_atividade("sovar_massa").is_empty(), "GameState rejeita a terceira sova")
	checar.call(estado.padaria.estoque_massa == 2, "registra apenas as duas sovas permitidas")
	var eventos := estado.padaria.fechar_dia()
	checar.call("fila_balcao" not in eventos and "entregas_perdidas" not in eventos, "registra balcão e entregas")
	checar.call(estado.padaria.clientela == inicio + 4 * balance.padaria.ganho_por_tarefa_boa,
		"cada tarefa boa aumenta a clientela uma única vez")
	estado.free()
