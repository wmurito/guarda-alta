extends SceneTree
## Testes automatizados. Rodar com:
##   godot --headless --path . --script res://tests/run_tests.gd
## Sai com código 0 se tudo passar e 1 se algum teste falhar.

const ProgressaoScript := preload("res://scripts/core/progressao.gd")

var _falhas: int = 0
var _total: int = 0
var _balance: Dictionary = {}


func _init() -> void:
	_balance = _ler_balance()
	var testes: Array[Callable] = [
		_teste_balance_valido,
		_teste_arte,
		_teste_cenarios,
		_teste_dialogo,
		_teste_locais,
		_teste_academia,
		_teste_interacoes,
		_teste_mapa,
		_teste_hud,
		_teste_padaria,
		_teste_trabalho,
		_teste_plano,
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
		_teste_timing,
		_teste_sparring,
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
		for campo in ["nome", "lugar", "minutos", "atributos"]:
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
	var r := p.aplicar_atividade("sovar_massa")
	_checar(r["nota"] == "A", "sova de boa qualidade dá nota A")
	_checar(float(p.atributos["forca"]) > forca_antes, "sovar massa aumenta força")
	_checar(p.dinheiro > dinheiro_antes, "sovar massa paga")
	_checar(p.minuto == minuto_antes + 120.0, "sovar massa consome 120 minutos")
	_checar(p.energia < 100.0, "sovar massa gasta energia")


func _teste_sequencia_aumenta_ganho() -> void:
	var p := _nova()
	var primeira := p.aplicar_atividade("saco", 1.0)
	p.energia = 100.0
	var segunda := p.aplicar_atividade("saco", 1.0)
	_checar(p.sequencia == 2, "duas notas S seguidas formam sequência 2")
	_checar(float(segunda["multiplicador"]) > float(primeira["multiplicador"]), "sequência aumenta o multiplicador")
	p.aplicar_atividade("saco", 0.0)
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
	p.aplicar_atividade("sovar_massa")
	var copia := _nova()
	copia.carregar_dicionario(JSON.parse_string(JSON.stringify(p.para_dicionario())))
	_checar(copia.dinheiro == p.dinheiro and copia.minuto == p.minuto, "save preserva dinheiro e relógio")
	_checar(is_equal_approx(float(copia.atributos["forca"]), float(p.atributos["forca"])), "save preserva atributos")


func _teste_plano() -> void:
	preload("res://tests/teste_plano.gd").new().executar(_balance, _checar)


func _teste_manopla() -> void:
	preload("res://tests/teste_manopla.gd").new().executar(_balance, _checar)
	var p := _nova()
	p.pular_para_proximo_periodo()
	_checar("manopla" in p.atividades_disponiveis(), "manopla na academia")
	var ganhos: Dictionary = p.aplicar_atividade("manopla", 1.0).ganhos
	_checar(ganhos.tecnica > 0 and ganhos.velocidade > 0, "manopla treina técnica e velocidade")

func _teste_padaria() -> void:
	preload("res://tests/teste_padaria.gd").new().executar(_balance.padaria, _checar)


func _teste_trabalho() -> void:
	preload("res://tests/teste_trabalho.gd").new().executar(_balance, _checar)


func _teste_timing() -> void:
	preload("res://tests/teste_timing.gd").new().executar(_balance, _checar)


func _teste_sparring() -> void:
	preload("res://tests/teste_sparring.gd").new().executar(_balance, _checar)


func _teste_hud() -> void:
	preload("res://tests/teste_hud.gd").new().executar(_balance, _checar)


func _teste_mapa() -> void:
	preload("res://tests/teste_mapa.gd").new().executar(_balance, _checar)


func _teste_academia() -> void:
	preload("res://tests/teste_academia.gd").new().executar(_balance, _checar)


func _teste_locais() -> void:
	preload("res://tests/teste_locais.gd").new().executar(_balance, _checar)


func _teste_dialogo() -> void:
	preload("res://tests/teste_dialogo.gd").new().executar(_balance, _checar)


func _teste_arte() -> void:
	preload("res://tests/teste_arte.gd").new().executar(_balance, _checar)


func _teste_cenarios() -> void:
	preload("res://tests/teste_cenarios.gd").new().executar(_checar)


func _teste_interacoes() -> void:
	var conversas := preload("res://scripts/core/conversas.gd").new()
	var dados: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/dialogos/conversas.json"))
	for id: String in dados.conversas:
		var blocos: Array = dados.conversas[id]
		var inicial := conversas.escolher(id, blocos, {})
		_checar(inicial.is_empty() == (id != "vo_zilda"), "acesso inicial de " + id)
		var marcas := {"viu_c5": true}
		var primeira := conversas.escolher(id, blocos, marcas)
		_checar(primeira != conversas.escolher(id, blocos, marcas), "alternância de " + id)
		marcas.fim_luta_jaguar = true
		_checar(conversas.escolher(id, blocos, marcas) in blocos.back().cenas, "epílogo de " + id)
	var anterior := 0.0
	for nota in ["fraco", "bom", "perfeito"]:
		var saco := preload("res://scripts/core/pendulo.gd").new(_balance.locais.academia.pendulo)
		saco.golpear(nota)
		saco.avancar(0.12)
		_checar(-saco.angulo > anterior, "intensidade " + nota)
		anterior = -saco.angulo
		saco.avancar(5)
		_checar(absf(saco.angulo) < 0.001, "saco em repouso")
