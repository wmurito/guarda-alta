extends SceneTree
## Testes automatizados. Rodar com:
##   godot --headless --path . --script res://tests/run_tests.gd
## Sai com código 0 se tudo passar e 1 se algum teste falhar.

const ProgressaoScript := preload("res://scripts/core/progressao.gd")
const RitmoScript := preload("res://scripts/minigames/ritmo.gd")
const ComboScript := preload("res://scripts/minigames/combo.gd")

var _falhas: int = 0
var _total: int = 0
var _balance: Dictionary = {}


func _init() -> void:
	_balance = _ler_balance()
	var testes: Array[Callable] = [
		_teste_balance_valido,
		_teste_padaria,
		_teste_entregas,
		_teste_manopla,
		_teste_notas,
		_teste_periodos_e_relogio,
		_teste_atividade_aplica_ganhos,
		_teste_sequencia_aumenta_ganho,
		_teste_cansaco_reduz_ganho,
		_teste_dormir_encerra_dia,
		_teste_virar_dia_decai_nao_treinados,
		_teste_pular_periodo,
		_teste_salvar_e_carregar,
		_teste_minigame_ritmo_perfeito,
		_teste_minigame_combo_score,
	]
	for teste in testes:
		teste.call()
	print("\n%d/%d verificações passaram." % [_total - _falhas, _total])
	quit(1 if _falhas > 0 else 0)


func _ler_balance() -> Dictionary:
	var arquivo := FileAccess.open("res://data/balance.json", FileAccess.READ)
	var dados: Variant = JSON.parse_string(arquivo.get_as_text()) if arquivo else null
	return dados if typeof(dados) == TYPE_DICTIONARY else {}


func _checar(condicao: bool, descricao: String) -> void:
	_total += 1
	if condicao:
		print("  ok   ", descricao)
	else:
		_falhas += 1
		printerr("  FALHOU  ", descricao)


func _nova() -> Progressao:
	return ProgressaoScript.new(_balance)


func _teste_balance_valido() -> void:
	_checar(not _balance.is_empty(), "balance.json carrega como dicionário")
	for id in _balance.get("atividades", {}).keys():
		var ativ: Dictionary = _balance["atividades"][id]
		for campo in ["nome", "lugar", "minigame", "minutos", "atributos"]:
			_checar(ativ.has(campo), "atividade '%s' tem o campo '%s'" % [id, campo])


func _teste_notas() -> void:
	var p := _nova()
	_checar(p.nota(1.0) == "S", "score 1.0 vira nota S")
	_checar(p.nota(0.8) == "A", "score 0.8 vira nota A")
	_checar(p.nota(0.6) == "B", "score 0.6 vira nota B")
	_checar(p.nota(0.1) == "C", "score 0.1 vira nota C")
	_checar(p.nota(-5.0) == "C" and p.nota(9.0) == "S", "score fora de 0..1 é limitado")


func _teste_periodos_e_relogio() -> void:
	var p := _nova()
	_checar(p.periodo_atual() == "padaria", "dia começa na padaria")
	_checar(p.hora_texto() == "04:00", "dia começa às 04:00")
	p.minuto = float(_balance["dia"]["academia_minuto"]) - 1.0
	var mudou := p.avancar_tempo(1.0)
	_checar(mudou and p.periodo_atual() == "academia", "às 18h o período vira academia")
	_checar(p.atividades_disponiveis().has("saco"), "saco disponível na academia")
	_checar(not p.atividades_disponiveis().has("sovar_massa"), "sovar massa indisponível na academia")


func _teste_atividade_aplica_ganhos() -> void:
	var p := _nova()
	var forca_antes := float(p.atributos["forca"])
	var dinheiro_antes := p.dinheiro
	var minuto_antes := p.minuto
	var r := p.aplicar_atividade("sovar_massa", 0.6)
	_checar(r["nota"] == "B", "score 0.6 em sovar massa dá nota B")
	_checar(float(p.atributos["forca"]) > forca_antes, "sovar massa aumenta força")
	_checar(p.dinheiro > dinheiro_antes, "sovar massa paga")
	_checar(p.minuto == minuto_antes + 120.0, "sovar massa consome 120 minutos")
	_checar(p.energia < 100.0, "sovar massa gasta energia")


func _teste_sequencia_aumenta_ganho() -> void:
	var p := _nova()
	var primeira := p.aplicar_atividade("sovar_massa", 1.0)
	p.energia = 100.0
	var segunda := p.aplicar_atividade("sovar_massa", 1.0)
	_checar(p.sequencia == 2, "duas notas S seguidas formam sequência 2")
	_checar(float(segunda["multiplicador"]) > float(primeira["multiplicador"]), "sequência aumenta o multiplicador")
	p.aplicar_atividade("sovar_massa", 0.0)
	_checar(p.sequencia == 0, "nota C zera a sequência")


func _teste_cansaco_reduz_ganho() -> void:
	var descansado := _nova()
	var cansado := _nova()
	cansado.energia = 10.0
	var m1 := descansado.multiplicador("A", true)
	var m2 := cansado.multiplicador("A", true)
	_checar(m2 < m1, "energia baixa reduz o ganho")


func _teste_dormir_encerra_dia() -> void:
	var p := _nova()
	p.minuto = float(_balance["dia"]["noite_minuto"])
	p.aplicar_atividade("dormir")
	_checar(p.dia_acabou(), "dormir cedo encerra o dia")
	p.virar_dia()
	_checar(p.dia == 2 and p.energia == 100.0, "dormir cedo garante energia cheia no dia seguinte")


func _teste_virar_dia_decai_nao_treinados() -> void:
	var p := _nova()
	p.aplicar_atividade("saco", 0.8)
	var forca := float(p.atributos["forca"])
	var velocidade := float(p.atributos["velocidade"])
	var coracao := float(p.atributos["coracao"])
	p.virar_dia()
	_checar(float(p.atributos["forca"]) == forca, "atributo treinado no dia não decai")
	_checar(float(p.atributos["velocidade"]) < velocidade, "atributo não treinado decai")
	_checar(float(p.atributos["coracao"]) == coracao, "coração nunca decai")
	_checar(p.energia == float(_balance["energia_dia_seguinte_padrao"]), "sem dormir cedo, energia padrão no dia seguinte")


func _teste_pular_periodo() -> void:
	var p := _nova()
	p.pular_para_proximo_periodo()
	_checar(p.periodo_atual() == "academia", "encerrar expediente leva à academia")
	p.pular_para_proximo_periodo()
	_checar(p.periodo_atual() == "noite", "sair da academia leva à noite")
	p.pular_para_proximo_periodo()
	_checar(p.dia_acabou(), "ir dormir tarde encerra o dia")


func _teste_salvar_e_carregar() -> void:
	var p := _nova()
	p.aplicar_atividade("sovar_massa", 0.9)
	var copia := _nova()
	copia.carregar_dicionario(JSON.parse_string(JSON.stringify(p.para_dicionario())))
	_checar(copia.dinheiro == p.dinheiro and copia.minuto == p.minuto, "save preserva dinheiro e relógio")
	_checar(is_equal_approx(float(copia.atributos["forca"]), float(p.atributos["forca"])), "save preserva atributos")


func _teste_minigame_ritmo_perfeito() -> void:
	var jogo = RitmoScript.new()
	jogo.configurar({"batidas": 3, "velocidade": 1.0, "zona": 0.2}, "Teste")
	var resultado := [-1.0]
	jogo.finished.connect(func(s: float) -> void: resultado[0] = s)
	for i in 3:
		jogo._pos = 0.5
		jogo.bater()
	_checar(is_equal_approx(resultado[0], 1.0), "ritmo: três batidas no centro dão score 1.0")
	jogo.free()


func _teste_minigame_combo_score() -> void:
	var jogo = ComboScript.new()
	jogo.configurar({"golpes": 2, "janela": 1.0}, "Teste")
	var resultado := [-1.0]
	jogo.finished.connect(func(s: float) -> void: resultado[0] = s)
	jogo.registrar(1.0, "Boa!")
	jogo.registrar(0.0, "Errou!")
	_checar(is_equal_approx(resultado[0], 0.5), "combo: um acerto e um erro dão score 0.5")
	jogo.free()


func _teste_entregas() -> void:
	var p := _nova()
	_checar("entregas" in p.atividades_disponiveis(), "entregas na padaria")
	var ganhos := p.aplicar_atividade("entregas", 1.0)
	_checar(ganhos.dinheiro > 0 and ganhos.ganhos.resistencia > 0, "gorjeta e resistência")
	var jogo := preload("res://scripts/minigames/entrega_bike.gd").new()
	var config: Dictionary = _balance.atividades.entregas.minigame_config.duplicate(true)
	jogo.configurar(config, "Entregas")
	for rota in config.rotas:
		for i in config.obstaculos.size():
			if jogo.percurso.faixa == int(rota[i]):
				jogo.percurso.mudar_faixa(-1 if jogo.percurso.faixa > 0 else 1)
			var trecho := float(config.obstaculos[i].posicao) + 1.0 - jogo.percurso.distancia
			jogo.percurso.avancar(trecho / config.velocidade_maxima, true)
		jogo.percurso.avancar((config.distancia - jogo.percurso.distancia) / config.velocidade_maxima, true)
	_checar(jogo.percurso.pontuacao() == 1.0, "todas as rotas do balance permitem entrega perfeita")

	config.rotas = [[1], [1], [1], [1]]
	config.obstaculos = [{"posicao": 400, "tipo": "carro"}]
	config.velocidade = 100
	config.velocidade_maxima = 200
	config.distancia = 1000
	config.prazo = 5
	jogo.configurar(config, "Entregas")
	var notas: Array[float] = []
	jogo.finished.connect(func(nota: float) -> void: notas.append(nota))
	var percurso := jogo.percurso
	percurso.avancar(5, true)
	_checar(percurso.acertos == 0 and percurso.bateu == false, "batida invalida só a rota atual")
	percurso.mudar_faixa(-1)
	percurso.mudar_faixa(-1)
	_checar(percurso.faixa == 0, "bike fica na pista")
	percurso.avancar(5, true)
	_checar(percurso.acertos == 1, "chegada no limite conta")
	percurso.avancar(5, false)
	_checar(percurso.acertos == 1 and percurso.rota == 3, "atraso sem batida não conta")
	jogo._process(6)
	jogo._process(1)
	_checar(notas.size() == 1 and notas[0] == 0.25, "finished emite a fração válida uma vez")
	jogo.free()


func _teste_manopla() -> void:
	const Treino := preload("res://scripts/core/treino_manopla.gd")
	var p := _nova()
	p.pular_para_proximo_periodo()
	_checar("manopla" in p.atividades_disponiveis(), "manopla na academia")
	var ganhos: Dictionary = p.aplicar_atividade("manopla", 1.0).ganhos
	_checar(ganhos.tecnica > 0 and ganhos.velocidade > 0, "manopla treina técnica e velocidade")

	var config: Dictionary = _balance.atividades.manopla.minigame_config.duplicate(true)
	config.golpes = 4
	config.janela_inicial = 1.0
	config.reducao_por_acerto = 0.3
	config.janela_minima = 0.5
	var treino := Treino.new(config)
	treino.responder("jab")
	_checar(treino.tentativas == 0, "ignora golpe antes da chamada")
	treino.avancar(treino.restante)
	treino.avancar(0.99)
	treino.responder(treino.golpe)
	treino.responder(treino.golpe)
	_checar(treino.acertos == 1 and is_equal_approx(treino.janela, 0.7), "acerto reduz janela uma vez")
	treino.avancar(treino.restante)
	treino.responder("direto" if treino.golpe == "jab" else "jab")
	_checar(treino.resultado == "erro" and treino.janela == 1.0, "erro restaura janela")
	treino.avancar(treino.restante)
	treino.responder(treino.golpe)
	treino.avancar(treino.restante)
	treino.avancar(treino.janela)
	treino.responder(treino.golpe)
	_checar(treino.resultado == "lento" and treino.janela == 1.0, "prazo esgotado restaura janela")
	treino.avancar(treino.restante)
	treino.responder(treino.golpe)
	treino.avancar(treino.restante)
	treino.responder(treino.golpe)
	_checar(treino.tentativas == 4 and treino.pontuacao() == 0.5, "placar final imutável")

	var perfeito := Treino.new(config)
	for i in perfeito.total:
		perfeito.avancar(perfeito.restante)
		perfeito.responder(perfeito.golpe)
	_checar(perfeito.janela == 0.5 and perfeito.pontuacao() == 1.0, "janela mínima e nota máxima")
	_checar(perfeito.resultado == "acerto_perfeito", "acerto na janela mínima usa fala especial")


func _teste_padaria() -> void:
	preload("res://tests/teste_padaria.gd").new().executar(_balance.padaria, _checar)
