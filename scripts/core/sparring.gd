extends RefCounted
## Round por pontos. O relógio usa passos fixos para que um quadro longo não pule contatos.

var restante: float
var stamina: float
var capacidade: float
var guarda := false
var exausto := false
var acao := ""
var duracao_acao := 0.0
var tempo_acao := 0.0
var dano_davi := 0.0  # Pontos feitos por Davi.
var dano_bia := 0.0
var impacto_davi := 0.0
var impacto_bia := 0.0
var aviso := ""
var tempo_aviso := 0.0

var _cfg: Dictionary
var _forca: float
var _velocidade: float
var _defesa: float
var _recuperacao: float
var _dano_golpe := 0.0
var _ataques_bia := 0
var _indice := 0
var _passos_bia := 0
var _passos := 0
var _acumulado := 0.0
var _hz: int


func _init(config: Dictionary, atributos: Dictionary) -> void:
	_cfg = config
	_hz = int(config.passos_por_segundo)
	restante = config.duracao
	capacidade = config.stamina + atributos.resistencia * config.por_resistencia
	stamina = capacidade
	_recuperacao = config.recuperacao + atributos.resistencia * config.recuperacao_por_resistencia
	_forca = 1.0 + atributos.forca * config.por_forca
	_velocidade = 1.0 + atributos.velocidade * config.por_velocidade
	_defesa = 1.0 + atributos.defesa * config.por_defesa


func terminou() -> bool:
	return restante <= 0.0


func vencedor() -> String:
	if roundi(dano_davi) == roundi(dano_bia):
		return "empate"
	return "davi" if dano_davi > dano_bia else "bia"


func fase_bia() -> String:
	return _cfg.bia.padrao[_indice].fase


func _duracao_bia() -> int:
	return roundi(_cfg.bia.padrao[_indice].tempo * _hz)


func progresso_bia() -> float:
	return float(_passos_bia) / _duracao_bia()


func iniciar(entrada: String) -> bool:
	if terminou() or acao != "" or impacto_davi > 0 or not _cfg.acoes.has(entrada):
		return false
	var dados: Dictionary = _cfg.acoes[entrada]
	var cansado := stamina < float(dados.custo)
	if entrada == "esquiva" and cansado:
		_informar("Sem fôlego")
		return false
	guarda = false
	acao = entrada
	tempo_acao = 0.0
	duracao_acao = dados.duracao / _velocidade
	_dano_golpe = dados.get("dano", 0.0) * _forca
	if cansado:
		duracao_acao *= _cfg.lentidao
		_dano_golpe *= _cfg.dano_exausto
		_informar("Sem fôlego")
	_gastar(dados.custo)
	return true


func _gastar(custo: float) -> void:
	stamina = maxf(0.0, stamina - custo)
	if stamina <= 0:
		exausto = true
		guarda = false


func _informar(texto: String) -> void:
	aviso = texto
	tempo_aviso = _cfg.tempo_aviso


func _golpe_davi() -> void:
	if fase_bia() == "guarda":
		_informar("Bia bloqueou")
		return
	dano_davi += _dano_golpe
	impacto_bia = _cfg.tempo_impacto
	_informar("Acertou!")


func _golpe_bia() -> void:
	_ataques_bia += 1
	if acao == "esquiva":
		_informar("Esquivou!")
		return
	var dano: float = _cfg.bia.dano / _defesa
	if guarda:
		dano *= _cfg.dano_guardado
		_gastar(_cfg.custo_bloqueio)
		_informar("Bloqueio")
	else:
		impacto_davi = _cfg.tempo_impacto
		acao = ""
		_informar("Bia acertou")
	dano_bia += dano


func avancar(delta: float, segurando: bool) -> void:
	if terminou():
		return
	_acumulado += delta * _hz
	var passos := floori(_acumulado)
	_acumulado -= passos
	for i in passos:
		_passo(1.0 / _hz, segurando)
		if terminou():
			break


func _passo(dt: float, segurando: bool) -> void:
	_passos += 1
	restante = maxf(0.0, _cfg.duracao - float(_passos) / _hz)
	tempo_aviso = maxf(0, tempo_aviso - dt)
	impacto_davi = maxf(0, impacto_davi - dt)
	impacto_bia = maxf(0, impacto_bia - dt)
	guarda = segurando and not exausto and acao == "" and impacto_davi <= 0
	if guarda:
		_gastar(dt * _cfg.custo_guarda)
	elif acao == "":
		stamina = minf(capacidade, stamina + dt * _recuperacao)
		if stamina >= _cfg.retomar_guarda:
			exausto = false
	else:
		var anterior := tempo_acao
		tempo_acao += dt
		var contato := duracao_acao / 2.0
		if acao != "esquiva" and anterior < contato and tempo_acao >= contato:
			_golpe_davi()
		if tempo_acao >= duracao_acao:
			acao = ""

	_passos_bia += 1
	var duracao := _duracao_bia()
	if fase_bia() == "jab" and _passos_bia == ceili(duracao / 2.0):
		_golpe_bia()
	if _passos_bia >= duracao:
		_indice = (_indice + 1) % _cfg.bia.padrao.size()
		_passos_bia = 0


func pontuacao() -> float:
	var ataque := minf(1.0, dano_davi / _cfg.meta_dano)
	var defesa := 0.0
	if _ataques_bia > 0:
		defesa = 1.0 - dano_bia / (_ataques_bia * _cfg.bia.dano)
	return clampf(lerpf(defesa, ataque, _cfg.peso_ataque), 0.0, 1.0)
