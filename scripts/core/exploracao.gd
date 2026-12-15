extends RefCounted
## Coordenadas em pixels do cenário. Só entrega uma ação ao chegar ao destino.

var local: Dictionary
var pontos: Array[Dictionary] = []
var x: float
var destino: float
var esquerda := false
var andando := false
var _pendente: Dictionary = {}
var _p: Progressao
var _cfg: Dictionary


func _init(dados: Dictionary, p: Progressao, chao: float) -> void:
	local = dados
	_p = p
	_cfg = p.balance.locais
	x = local.x_inicio
	destino = x
	for ponto in local.pontos:
		pontos.append(ponto)
	for npc in local.get("npcs", []):
		var ponto: Dictionary = npc.duplicate()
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
	return restricao(ponto.get("quando", {}), _p).is_empty()


static func area(ponto: Dictionary) -> Rect2:
	var r: Array = ponto.ret
	return Rect2(r[0], r[1], r[2], r[3])


func escolher(posicao: Vector2) -> Dictionary:
	# A pessoa está na frente do objeto quando os retângulos se sobrepõem.
	for i in range(pontos.size() - 1, -1, -1):
		var ponto := pontos[i]
		if area(ponto).has_point(posicao) and visivel(ponto):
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
		return local.cenario if motivo == "hora" else motivo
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


func ir(para: float, ponto: Dictionary = {}) -> void:
	destino = clampf(para, local.x_min, local.x_max)
	_pendente = ponto
	andando = destino != x


func parar() -> void:
	ir(x)


func avancar(delta: float, eixo: float = 0.0) -> Dictionary:
	if eixo != 0:
		ir(local.x_min if eixo < 0 else local.x_max)
	if destino != x:
		esquerda = destino < x
		x = move_toward(x, destino, _cfg.velocidade_andar * delta)
	andando = destino != x
	if eixo != 0:
		destino = x
	if x != destino or _pendente.is_empty():
		return {}
	var ponto := _pendente
	_pendente = {}
	if not visivel(ponto):
		return {}
	esquerda = area(ponto).get_center().x < x
	return ponto
