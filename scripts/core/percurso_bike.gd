extends RefCounted
## Cada rota indica a faixa de cada obstáculo, na ordem do percurso.

var config: Dictionary
var rota: int = 0
var acertos: int = 0
var faixa: int
var distancia: float = 0.0
var restante: float
var bateu: bool = false
var resultado: String = ""


func _init(dados: Dictionary) -> void:
	config = dados
	faixa = int(config.faixa_inicial)
	restante = float(config.prazo)


func mudar_faixa(sentido: int) -> void:
	faixa = clampi(faixa + sentido, 0, int(config.faixas) - 1)


func terminou() -> bool:
	return rota >= config.rotas.size()


func pontuacao() -> float:
	return float(acertos) / config.rotas.size()


func avancar(delta: float, acelerando: bool) -> void:
	var velocidade := float(config.velocidade_maxima if acelerando else config.velocidade)
	while delta > 0.0 and not terminou():
		var ate_destino := (float(config.distancia) - distancia) / velocidade
		var passo := minf(delta, minf(restante, ate_destino))
		var anterior := distancia
		distancia += passo * velocidade
		restante -= passo
		delta -= passo
		# Verifica o trecho inteiro mesmo quando um quadro demora.
		for i in config.obstaculos.size():
			var posicao := float(config.obstaculos[i].posicao)
			if anterior < posicao and distancia >= posicao and faixa == int(config.rotas[rota][i]):
				bateu = true
		var chegou := is_equal_approx(distancia, float(config.distancia))
		if not chegou and not is_zero_approx(restante):
			return
		if chegou and not bateu:
			acertos += 1
			resultado = "No prazo!"
		else:
			resultado = "Batida!" if bateu else "Atraso!"
		rota += 1
		distancia = 0.0
		restante = float(config.prazo)
		bateu = false
