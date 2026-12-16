extends RefCounted
## Coordenadas em pixels do cenário. Só entrega uma ação ao chegar ao destino.

var local: Dictionary
var pontos: Array[Dictionary] = []
var posicao: Vector2
var destino: Vector2
var poligono := PackedVector2Array()
var obstaculos: Array[Rect2] = []
var _rota: Array[Vector2] = []
var _escada: Array[Vector2] = []
var _degrau := 0
var _subindo := false
var esquerda := false
var andando := false
var _pendente: Dictionary = {}
var _p: Progressao
var _cfg: Dictionary


func _init(dados: Dictionary, p: Progressao, chao: float) -> void:
	local = dados
	_p = p
	_cfg = p.balance.locais
	for v in local.get("area_chao", []):
		poligono.append(vetor(v))
	for r in local.get("obstaculos", []):
		obstaculos.append(Rect2(r[0], r[1], r[2], r[3]))
	for v in local.get("escada", []):
		_escada.append(vetor(v))
	posicao = vetor(local.inicio) if local.has("inicio") else Vector2(local.x_inicio, chao)
	destino = posicao
	for ponto in local.pontos:
		pontos.append(ponto)
	for npc in local.get("npcs", []):
		var ponto: Dictionary = npc.duplicate()
		if not poligono.is_empty():
			ponto.ret = [0, 0, 0, 0]
			pontos.append(ponto)
			continue
		var lado := 1 if npc.olhar == "dir" else -1
		ponto.x_parada = clampf(npc.x + lado * _cfg.distancia_npc, local.x_min, local.x_max)
		ponto.ret = [npc.x - _cfg.largura_npc / 2.0, chao - _cfg.altura_npc,
			_cfg.largura_npc, _cfg.altura_npc]
		pontos.append(ponto)


static func _minuto(hora: String) -> int:
	var partes := hora.split(":")
	return int(partes[0]) * 60 + int(partes[1])


## Intervalo fechado na abertura e aberto no fechamento.
static func restricao(quando: Dictionary, p: Progressao, minuto: float = -1) -> String:
	if minuto < 0:
		minuto = p.minuto
	var de := _minuto(quando.get("de", "00:00"))
	var ate := _minuto(quando.get("ate", "24:00"))
	var dentro := minuto >= de and minuto < ate
	if ate < de:
		dentro = minuto >= de or minuto < ate
	if not dentro:
		return "hora"
	if quando.has("marca") and p.marcas.get(quando.marca) != quando.get("valor", true):
		return quando.marca
	return ""


func visivel(ponto: Dictionary) -> bool:
	return ponto.get("presente", true) and restricao(ponto.get("quando", {}), _p).is_empty()


static func area(ponto: Dictionary) -> Rect2:
	var r: Array = ponto.ret
	return Rect2(r[0], r[1], r[2], r[3])


func escolher(clique: Vector2) -> Dictionary:
	# A pessoa está na frente do objeto quando os retângulos se sobrepõem.
	for i in range(pontos.size() - 1, -1, -1):
		var ponto := pontos[i]
		if area(ponto).has_point(clique) and visivel(ponto):
			return ponto
	return {}


func proximo(atual: Dictionary, sentido: int) -> Dictionary:
	var indice := pontos.find(atual)
	if indice < 0 and sentido < 0:
		indice = 0
	for i in pontos.size():
		indice = posmod(indice + sentido, pontos.size())
		if visivel(pontos[indice]):
			return pontos[indice]
	return {}


func bloqueio(ponto: Dictionary) -> String:
	var motivo := restricao(local.get("quando", {}), _p)
	if not motivo.is_empty() and not ponto.has("local"):
		return local.cenario.trim_suffix("_34") if motivo == "hora" else motivo
	if not visivel(ponto):
		return "ocupado"
	if not ponto.has("atividade"):
		return ""
	var ativ: Dictionary = _p.balance.atividades[ponto.atividade]
	var periodo: String = ponto.get("periodo", ativ.lugar)
	if periodo != _p.periodo_atual():
		return periodo
	if _p.limite_atingido(ponto.atividade):
		return "limite"
	if _p.energia + ativ.get("energia", 0) < 0:
		return "energia"
	if _p.dinheiro + ativ.get("dinheiro", 0) < 0:
		return "dinheiro"
	return ""


static func vetor(par: Array) -> Vector2:
	return Vector2(par[0], par[1])


func livre(alvo: Vector2) -> bool:
	if poligono.is_empty():
		return alvo.x >= local.x_min and alvo.x <= local.x_max
	for ret in obstaculos:
		if ret.has_point(alvo):
			return false
	return Geometry2D.is_point_in_polygon(alvo, poligono)


func _limitar(de: Vector2, ate: Vector2) -> Vector2:
	if poligono.is_empty():
		return Vector2(clampf(ate.x, local.x_min, local.x_max), de.y)
	# Varre o segmento inteiro, inclusive em quadros longos e polígonos côncavos.
	var passos := ceili(de.distance_to(ate))
	var ultimo := de
	for i in range(1, passos + 1):
		var amostra := de.lerp(ate, float(i) / passos)
		if not livre(amostra):
			return ultimo
		ultimo = amostra
	return ate


func interagir(ponto: Dictionary) -> void:
	var alvo := vetor(ponto.parada) if ponto.has("parada") else Vector2(ponto.x_parada, posicao.y)
	ir(alvo, ponto)


func ir(para: Vector2, ponto: Dictionary = {}) -> void:
	if poligono.is_empty():
		para = _limitar(posicao, para)
	_pendente = ponto
	_rota.clear()
	_subindo = ponto.get("id") == "ringue" and not _escada.is_empty()
	if _degrau > 0:
		if _subindo:
			_rota.append_array(_escada.slice(_degrau))
		else:
			for i in range(_degrau - 1, -1, -1):
				_rota.append(_escada[i])
	var origem: Vector2 = posicao if _rota.is_empty() else _rota.back()
	if _subindo:
		if _degrau == 0:
			_rota.append_array(_escada)
	else:
		if not ponto.is_empty() and local.has("acesso") and _limitar(origem, para) != para:
			_rota.append(vetor(local.acesso))
		_rota.append(para)
	destino = para
	andando = destino != posicao


func rota_elenco(origem: Vector2, alvo: Vector2) -> Array[Vector2]:
	var rota: Array[Vector2] = []
	for ponto in pontos:
		if ponto.id != "ringue":
			continue
		var ringue := area(ponto)
		if ringue.has_point(origem) != ringue.has_point(alvo):
			rota.append_array(_escada)
			if ringue.has_point(origem):
				rota.reverse()
		break
	rota.append(alvo)
	return rota


func no_ringue() -> bool:
	return not _escada.is_empty() and _degrau == _escada.size()


func parar() -> void:
	_rota.clear()
	_pendente = {}
	destino = posicao
	andando = false


func avancar(delta: float, eixo := Vector2.ZERO) -> Dictionary:
	var distancia: float = _cfg.velocidade_andar * delta
	if eixo != Vector2.ZERO:
		if _degrau > 0:
			if _subindo or _rota.is_empty():
				ir(_escada[0])
		else:
			ir(posicao + eixo.normalized() * distancia)
	var antes := posicao
	while not _rota.is_empty():
		var alvo := _rota[0]
		var passo := posicao.move_toward(alvo, distancia)
		# Apenas o trajeto marcado da escada pode atravessar o limite do ringue.
		if _degrau == 0:
			var permitido := _limitar(posicao, passo)
			if permitido != passo:
				posicao = permitido
				parar()
				break
		distancia = maxf(0, distancia - posicao.distance_to(passo))
		posicao = passo
		if posicao != alvo:
			break
		_rota.pop_front()
		if _subindo:
			_degrau += 1
		elif _degrau > 0:
			_degrau -= 1
	if posicao.x != antes.x:
		esquerda = posicao.x < antes.x
	andando = not _rota.is_empty() or (eixo != Vector2.ZERO and posicao != antes)
	if not _rota.is_empty() or _pendente.is_empty():
		return {}
	var ponto := _pendente
	_pendente = {}
	if not visivel(ponto):
		return {}
	esquerda = ponto.olhar == "esq" if ponto.has("olhar") else area(ponto).get_center().x < posicao.x
	return ponto
