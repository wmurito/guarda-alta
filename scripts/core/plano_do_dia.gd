extends RefCounted
## Plano da Dona Cida. A constância é independente da sequência de notas.

var treinos: Array[String] = []
var feitos: Dictionary = {}
var constancia: int = 0
var afinidade: int = 0
var _cfg: Dictionary


func _init(cfg: Dictionary, dia: int, salvo: Dictionary = {}) -> void:
	_cfg = cfg
	iniciar_dia(dia)
	constancia = int(salvo.get("constancia", 0))
	afinidade = int(salvo.get("afinidade", 0))
	for id in treinos:
		if salvo.get("feitos", {}).get(id, false):
			feitos[id] = true


func iniciar_dia(dia: int) -> void:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([int(_cfg.semente), dia])
	var opcoes: Array = _cfg.treinos.duplicate()
	treinos.clear()
	feitos.clear()
	for i in range(int(_cfg.quantidade)):
		treinos.append(opcoes.pop_at(sorteio.randi_range(0, opcoes.size() - 1)))


func completo() -> bool:
	return feitos.size() == treinos.size()


## Retorna a afinidade ganha apenas no treino que fecha o plano.
func registrar(id: String) -> int:
	if id not in treinos or feitos.has(id):
		return 0
	feitos[id] = true
	if not completo():
		return 0
	constancia += 1
	var ganho := int(_cfg.afinidade_por_plano)
	afinidade += ganho
	return ganho


func encerrar() -> void:
	if not completo():
		constancia = 0


func bonus() -> float:
	return minf(constancia * float(_cfg.bonus_por_dia), float(_cfg.bonus_maximo))


func para_dicionario() -> Dictionary:
	return {"constancia": constancia, "afinidade": afinidade, "feitos": feitos.duplicate()}
