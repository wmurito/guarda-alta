extends RefCounted
## O relógio do bairro determina as trocas. As falas usam segundos reais.

const Exploracao := preload("res://scripts/core/exploracao.gd")

var posicoes := {}
var atividades := {}
var treino := ""
var reservado := ""
var falante := ""
var fala := ""
var _indices := {}
var _proxima := {}
var _dados: Dictionary
var _cfg: Dictionary
var _p: Progressao
var _falas: Dictionary
var _intervalo: float
var _duracao := 0.0
var _figurante := ""


func _init(p: Progressao, dados: Dictionary, falas: Dictionary) -> void:
	_dados = dados
	_p = p
	_cfg = p.balance.locais.academia
	_falas = falas
	_intervalo = _sortear(_cfg.intervalo_fala)
	if randf() < _cfg.chance_figurante:
		_figurante = ["figurante", "figurante_f"].pick_random()


static func _sortear(limites: Array) -> float:
	return randf_range(limites[0], limites[1])


static func ordem(pes: Vector2) -> int:
	return roundi(pes.y)


func _escolher(id: String) -> void:
	var lista: Array = _dados[id]
	var indice := (int(_indices.get(id, -1)) + 1) % lista.size()
	_indices[id] = indice
	atividades[id] = lista[indice]
	_proxima[id] = _p.minuto + _sortear(lista[indice].duracao_min)


func _vaga(alvo: Vector2, modelo: Exploracao) -> Vector2:
	for deslocamento in [Vector2.ZERO, Vector2.LEFT, Vector2.RIGHT, Vector2.DOWN, Vector2.UP,
			Vector2(-1, 1), Vector2(1, 1), Vector2(-2, 0)]:
		var vaga: Vector2 = alvo + deslocamento * _cfg.distancia_minima
		var ocupada := false
		for outra: Vector2 in posicoes.values():
			if vaga.distance_to(outra) < _cfg.distancia_minima:
				ocupada = true
				break
		if not ocupada and (deslocamento == Vector2.ZERO or modelo.livre(vaga)):
			return vaga
	return alvo


func _avancar_dupla() -> void:
	# Os dois começam e encerram o sparring juntos. Bia continua no saco
	# enquanto Tuta faz a pausa no banco.
	if not atividades.has("bia"):
		_escolher("bia")
		_escolher("tuta")
		_proxima.tuta = _proxima.bia
	elif reservado not in ["bia", "tuta"] and _p.minuto >= _proxima.tuta:
		_escolher("tuta")
		if atividades.tuta.animacao == "sentado":
			var pausa: Array = atividades.tuta.duracao_min
			_proxima.tuta = clampf(_proxima.bia, _p.minuto + pausa[0], _p.minuto + pausa[1])
		else:
			_escolher("bia")
			if atividades.tuta.animacao == "sparring":
				_proxima.tuta = _proxima.bia


func atualizar(modelo: Exploracao) -> void:
	_avancar_dupla()
	posicoes = {"davi": modelo.posicao}
	for id: String in _dados:
		if id.begins_with("figurante") and id != _figurante:
			continue
		if id not in ["bia", "tuta"] and (not atividades.has(id) or (_p.minuto >= _proxima[id] and reservado != id)):
			_escolher(id)
		var tarefa: Dictionary = atividades[id]
		if not Exploracao.restricao(tarefa.get("quando", {}), _p).is_empty():
			continue
		var alvo := Exploracao.vetor(tarefa.posicao)
		if treino == "sparring" or modelo.no_ringue():
			if id == "bia":
				alvo = Exploracao.vetor(modelo.local.adversaria)
			elif id == "tuta" and tarefa.animacao == "sparring":
				alvo = Exploracao.vetor(_dados.tuta[1].posicao)
		posicoes[id] = _vaga(alvo, modelo)
	for ponto in modelo.pontos:
		var id: String = ponto.id
		if not _dados.has(id):
			continue
		ponto.presente = posicoes.has(id)
		if not ponto.presente:
			continue
		var pes: Vector2 = posicoes[id]
		ponto.ret = [pes.x - 18, pes.y - 70, 36, 71]
		if not modelo.livre(pes) and pes.y < modelo.local.frente.y:
			ponto.parada = modelo.local.espera_ringue
		else:
			var parada := pes - Vector2(_cfg.distancia_conversa, 0)
			if not modelo.livre(parada):
				parada = pes + Vector2(0, _cfg.distancia_conversa)
			ponto.parada = [parada.x, parada.y]
		ponto.olhar = "dir"


func conversar(delta: float, livre: bool) -> void:
	_duracao -= delta
	_intervalo -= delta
	if not livre or _duracao <= 0 or not posicoes.has(falante):
		fala = ""
	if not livre or _intervalo > 0 or not fala.is_empty():
		return
	var opcoes: Array[String] = []
	for id: String in posicoes:
		if not _falas.has(id):
			continue
		var peso := int(_cfg.peso_cida_treino) if id == "dona_cida" and treino != "" else 1
		for i in peso:
			opcoes.append(id)
	if opcoes.is_empty():
		return
	falante = opcoes.pick_random()
	fala = _falas[falante].pick_random()
	_intervalo = _sortear(_cfg.intervalo_fala)
	_duracao = _cfg.tempo_fala
