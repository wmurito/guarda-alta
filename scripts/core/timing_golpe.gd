extends RefCounted
## Um ciclo por golpe. A volta ao centro ou a passagem pelos pés ocorre na metade.

var id: String
var intervalo: float
var total: int
var indice: int = 0
var tempo: float = 0.0
var resultado: String = ""
var acertos: int = 0
var _pontos: float = 0.0
var _config: Dictionary
var _sequencia: Array
var _p: Progressao


func _init(progresso: Progressao, treino: String) -> void:
	_p = progresso
	id = treino
	_config = _p.balance.timing_golpe
	var dados: Dictionary = _p.balance.atividades[id].treino
	intervalo = float(dados.intervalo)
	total = int(dados.repeticoes)
	_sequencia = dados.sequencia
	if dados.get("embaralhar", false):
		var bloco := _sequencia.duplicate()
		_sequencia = []
		while _sequencia.size() < total:
			bloco.shuffle()
			_sequencia.append_array(bloco)


func nota() -> String:
	return _p.nota(pontuacao())


func janela() -> float:
	var segundos := float(_config.janela_inicial)
	segundos += _p.experiencia[id] * _config.por_experiencia
	segundos += _p.atributos.tecnica * _config.por_tecnica
	segundos += _p.atributos.velocidade * _config.por_velocidade
	return minf(segundos, _config.janela_maxima)


func avaliar(ideal: float, instante: float) -> String:
	var diferenca := absf(instante - ideal)
	var limite := janela()
	if diferenca <= limite * _config.fracao_perfeito:
		return "perfeito"
	return "bom" if diferenca <= limite else "erro"


func pedido() -> String:
	return _sequencia[indice % _sequencia.size()]


func terminou() -> bool:
	return indice >= total


func pontuacao() -> float:
	return _pontos / total


func responder(acao: String) -> void:
	if terminou() or not resultado.is_empty():
		return
	resultado = avaliar(intervalo / 2.0, tempo) if acao == pedido() else "erro"
	if resultado != "erro":
		acertos += 1
		_pontos += 1.0 if resultado == "perfeito" else float(_config.peso_bom)
		_p.experiencia[id] += int(_config.experiencia_por_acerto)


func avancar(delta: float) -> void:
	if terminou():
		return
	tempo += delta
	while tempo >= intervalo and not terminou():
		tempo -= intervalo
		indice += 1
		resultado = ""
	if not terminou() and resultado.is_empty() and tempo > intervalo / 2.0 + janela():
		resultado = "erro"
