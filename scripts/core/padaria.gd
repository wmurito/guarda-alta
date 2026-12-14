extends RefCounted
## Pão de hoje vem das fornadas de ontem. Vendas em reais do último dia fechado.

var paes: int
var estoque_massa: int
var clientela: int
var caixa: int
var vendas: int
var _balcao: bool
var _entregas: bool
var _boas: int
var _config: Dictionary


func _init(config: Dictionary, dados: Dictionary = {}) -> void:
	_config = config
	var inicio: Dictionary = config.inicio
	paes = int(dados.get("paes", inicio.fornadas * config.paes_por_fornada))
	estoque_massa = int(dados.get("estoque_massa", 0))
	clientela = int(dados.get("clientela", inicio.clientela))
	caixa = int(dados.get("caixa", inicio.caixa))
	vendas = int(dados.get("vendas", 0))
	_balcao = dados.get("balcao", false)
	_entregas = dados.get("entregas", false)
	_boas = int(dados.get("boas", 0))


func registrar(id: String, nota: String) -> void:
	match id:
		"sovar_massa":
			estoque_massa += int(_config.fornadas_por_sova)
		"balcao":
			_balcao = true
		"entregas":
			_entregas = true
		_:
			return
	if nota in _config.notas_boas:
		_boas += 1


func fechar_dia() -> Array[String]:
	var demanda := floori(clientela * _config.fator_demanda)
	var quantidade := mini(paes, demanda)
	if not _balcao:
		quantidade = roundi(quantidade * (1.0 - _config.perda_sem_balcao))
	vendas = roundi(quantidade * _config.preco_pao)
	caixa += vendas - int(_config.custo_diario)

	var variacao := _boas * int(_config.ganho_por_tarefa_boa)
	if not _entregas:
		variacao -= int(_config.perda_sem_entregas)
	clientela = clampi(clientela + variacao, _config.clientela_minima, _config.clientela_maxima)

	var eventos := _selecionar_eventos(demanda)
	paes = estoque_massa * int(_config.paes_por_fornada)
	estoque_massa = 0
	_balcao = false
	_entregas = false
	_boas = 0
	return eventos


func _selecionar_eventos(demanda: int) -> Array[String]:
	var gatilhos := {
		"pouco_pao": paes < demanda * _config.pouco_pao_fracao,
		"fila_balcao": not _balcao,
		"entregas_perdidas": not _entregas,
		"cliente_supermax": clientela <= _config.clientela_baixa,
		"vo_preocupada_caixa": caixa <= _config.caixa_baixo,
		"dia_bom_vendas": vendas >= _config.vendas_boas,
		"padaria_em_alta": clientela >= _config.clientela_alta,
	}
	var eventos: Array[String] = []
	for id in _config.prioridade:
		if eventos.size() >= _config.max_eventos:
			break
		if gatilhos[id]:
			eventos.append(id)
	return eventos


func para_dicionario() -> Dictionary:
	return {
		"paes": paes, "estoque_massa": estoque_massa, "clientela": clientela,
		"caixa": caixa, "vendas": vendas, "balcao": _balcao, "entregas": _entregas,
		"boas": _boas,
	}
