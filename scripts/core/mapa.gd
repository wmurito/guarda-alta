extends RefCounted
## Regras comuns ao mapa, às portas e aos deslocamentos de história.

const Exploracao := preload("res://scripts/core/exploracao.gd")

var dados: Dictionary
var locais: Dictionary
var _eventos: Dictionary = {}


func _init(config: Dictionary, lugares: Dictionary, cenas: Dictionary) -> void:
	dados = config
	locais = lugares
	for cena in cenas.values():
		var gatilho: Dictionary = cena.get("gatilho", {})
		if gatilho.has("dia"):
			var dia := int(gatilho.dia)
			if not _eventos.has(dia):
				_eventos[dia] = []
			_eventos[dia].append(gatilho.get("local", cena.cenario))


func visivel(id: String, dia: int) -> bool:
	if not locais.has(id) or not dados.marcadores.has(id):
		return false
	return not locais[id].get("somente_evento", false) or id in _eventos.get(dia, [])


func minutos(origem: String, destino: String) -> int:
	if origem == destino:
		return 0
	var cfg: Dictionary = dados.viagem
	var volta: int = cfg.pares.get(destino + "-" + origem, cfg.padrao)
	return int(cfg.pares.get(origem + "-" + destino, volta))


func impedimento(p: Progressao, origem: String, destino: String) -> String:
	if not visivel(destino, p.dia):
		return "evento"
	var quando: Dictionary = locais[destino].get("quando", {})
	var motivo := Exploracao.restricao(quando, p)
	if not motivo.is_empty() or origem == destino:
		return motivo
	var chegada := p.minuto + minutos(origem, destino)
	if chegada >= p.balance.dia.fim_minuto:
		return "fim"
	if not Exploracao.restricao(quando, p, chegada).is_empty():
		return "chegada"
	if p.energia < p.balance.locais.energia_viagem:
		return "energia"
	return ""


func aviso(id: String, chave: String, motivos: Dictionary) -> String:
	if chave == "hora":
		return dados.textos.hora % locais[id].quando.de
	return dados.textos.get(chave, motivos.get(chave, motivos.marca))


## A T-018 pode convocar Davi mesmo sem desbloqueio, mantendo os custos da viagem.
func viajar(p: Progressao, origem: String, destino: String, obrigatoria: bool = false) -> bool:
	if not locais.has(destino) or origem == destino:
		return false
	if not obrigatoria and not impedimento(p, origem, destino).is_empty():
		return false
	p.avancar_minutos(minutos(origem, destino))
	p.energia = maxf(0, p.energia - p.balance.locais.energia_viagem)
	p.local_atual = destino
	return true
