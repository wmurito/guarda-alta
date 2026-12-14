extends RefCounted

const Padaria := preload("res://scripts/core/padaria.gd")


func executar(config: Dictionary, checar: Callable) -> void:
	var loja := Padaria.new(config)
	loja.registrar("balcao", "A")
	loja.registrar("entregas", "B")
	loja.registrar("sovar_massa", "S")
	loja.registrar("lanche", "A")
	loja.registrar("manopla", "S")
	var dados: Dictionary = JSON.parse_string(JSON.stringify(loja.para_dicionario()))
	var copia := Padaria.new(config, dados)
	checar.call(copia.estoque_massa == 1, "salva massa para amanhã")
	var eventos := copia.fechar_dia()
	checar.call(eventos.is_empty(), "balcão e entregas persistem no save")
	checar.call(copia.vendas == 110, "demanda de hoje usa clientela antes dos bônus")
	checar.call(copia.caixa == 175, "caixa recebe vendas e paga custo diário")
	checar.call(copia.clientela == 57, "só tarefas boas da padaria atraem clientes")
	checar.call(copia.paes == 100 and copia.estoque_massa == 0, "massa vira pão no dia seguinte")
	var reaberta := Padaria.new(config, copia.para_dicionario())
	checar.call(reaberta.para_dicionario() == copia.para_dicionario(), "preserva o fechamento")
	reaberta.registrar("balcao", "B")
	reaberta.registrar("entregas", "C")
	eventos = reaberta.fechar_dia()
	checar.call(reaberta.vendas == 100, "pão limita as vendas")
	checar.call("pouco_pao" not in eventos, "uma sova cobre mais de metade da demanda")
	checar.call(reaberta.clientela == 57, "não repete bônus de ontem")
	reaberta.fechar_dia()
	checar.call(reaberta.vendas == 0, "sem sovar não há pão amanhã")

	var ausente := Padaria.new(config)
	eventos = ausente.fechar_dia()
	checar.call(ausente.vendas == 77 and "fila_balcao" in eventos, "balcão vazio reduz vendas")
	checar.call(ausente.clientela == 49 and "entregas_perdidas" in eventos, "perde clientes sem entregas")
	var crise := Padaria.new(config, {"caixa": 0, "paes": 0, "clientela": 1})
	eventos = crise.fechar_dia()
	checar.call(crise.clientela == 0, "clientela não fica negativa")
	checar.call(eventos == ["vo_preocupada_caixa", "pouco_pao"], "prioriza caixa e pão, no máximo dois")
	var baixa := Padaria.new(config, {"clientela": 41})
	baixa.registrar("balcao", "B")
	checar.call("cliente_supermax" in baixa.fechar_dia(), "SuperMax no limite de clientela baixa")
	var alta := Padaria.new(config, {"clientela": 100})
	alta.registrar("balcao", "S")
	alta.registrar("entregas", "S")
	eventos = alta.fechar_dia()
	checar.call(alta.clientela == 100, "clientela respeita teto")
	checar.call("dia_bom_vendas" in eventos and "padaria_em_alta" in eventos, "boas vendas e clientela alta")
	var ajuste := config.duplicate(true)
	# Com demanda de 110 pães, o limite inicial é 55.
	var abaixo := Padaria.new(config, {"paes": 54})
	var limite := Padaria.new(config, {"paes": 55})
	checar.call("pouco_pao" in abaixo.fechar_dia(), "54 de 110 dispara pouco_pao")
	checar.call("pouco_pao" not in limite.fechar_dia(), "55 de 110 não dispara pouco_pao")
	ajuste.pouco_pao_fracao = 0.75
	var personalizado := Padaria.new(ajuste, {"paes": 55})
	checar.call("pouco_pao" in personalizado.fechar_dia(), "fração configurada altera o gatilho")
	ajuste.preco_pao = 1.5
	ajuste.fator_demanda = 1.0
	ajuste.prioridade = ["entregas_perdidas", "fila_balcao"]
	ajuste.max_eventos = 1
	var especial := Padaria.new(ajuste, {"clientela": 40})
	checar.call(especial.fechar_dia() == ["entregas_perdidas"], "respeita ordem e limite configurados")
	checar.call(especial.vendas == 42, "preço e demanda configuráveis")
	var dialogos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos/eventos_padaria.json"))
	for id in config.prioridade:
		checar.call(not dialogos.eventos[id].falas.is_empty(), "evento com falas: " + id)
