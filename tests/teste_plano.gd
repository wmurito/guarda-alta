extends RefCounted

const Rotina := preload("res://scripts/core/progressao.gd")


func executar(balance: Dictionary, checar: Callable) -> void:
	var p := Rotina.new(balance)
	var cfg: Dictionary = balance.plano
	var pares := {}
	for dia in range(1, 21):
		var lista := p.plano.treinos
		var copia := Rotina.Plano.new(cfg, dia)
		checar.call(lista == copia.treinos and lista.size() == 2 and lista[0] != lista[1],
			"Plano reproduzível e sem repetição no dia %d" % dia)
		var par := lista.duplicate()
		par.sort()
		pares[str(par)] = true
		p.pular_para_proximo_periodo()
		var antes := p.plano.constancia
		for id in cfg.treinos:
			if id not in lista:
				p.aplicar_atividade(id, 0.0)
		p.aplicar_atividade(lista[1], 0.0)
		p.aplicar_atividade(lista[1], 0.0)
		checar.call(p.plano.constancia == antes and p.plano.feitos.size() == 1,
			"Treino extra e repetição não fecham o plano")
		var salvo: Dictionary = JSON.parse_string(JSON.stringify(p.para_dicionario()))
		p = Rotina.new(balance)
		p.carregar_dicionario(salvo)
		var base := p.multiplicador("C", false)
		var r := p.aplicar_atividade(lista[0], 0.0)
		var bonus := minf(dia * float(cfg.bonus_por_dia), float(cfg.bonus_maximo))
		checar.call(is_equal_approx(r.multiplicador, base * (1.0 + bonus)),
			"Bônus crescente com teto no treino que fecha o plano")
		salvo = JSON.parse_string(JSON.stringify(p.para_dicionario()))
		p.carregar_dicionario(salvo)
		p.aplicar_atividade(lista[0], 0.0)
		checar.call(p.plano.constancia == dia and p.plano.afinidade == dia * cfg.afinidade_por_plano,
			"Uma recompensa por dia mesmo após carregar")
		p.virar_dia()
	checar.call(pares.size() == 3, "Sorteio contempla os três pares")
	var completo := p.para_dicionario()
	p.pular_para_proximo_periodo()
	p.aplicar_atividade(p.plano.treinos[0])
	p.pular_para_proximo_periodo()
	checar.call(p.plano.constancia == 0 and p.plano.afinidade > 0, "Saída antecipada preserva só afinidade")
	p.carregar_dicionario(completo)
	p.avancar_tempo(10000.0)
	checar.call(p.plano.constancia == 0, "Passagem do tempo quebra constância")
	p.carregar_dicionario(completo)
	p.virar_dia()
	checar.call(p.plano.constancia == 0 and p.plano.feitos.is_empty(), "Dia perdido zera progresso")
	completo.erase("plano")
	p.carregar_dicionario(completo)
	checar.call(p.plano.afinidade == 0 and p.plano.bonus() == 0, "Save antigo começa sem bônus")
