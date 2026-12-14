extends RefCounted

enum Fase { INICIO, CHAMADA, RESPOSTA, FIM, ENCERRADO }
const GOLPES := ["jab", "direto", "gancho"]

var fase := Fase.INICIO
var golpe: String = ""
var resultado: String = ""
var tentativas: int = 0
var acertos: int = 0
var total: int
var janela: float
var restante: float
var _config: Dictionary


func _init(config: Dictionary) -> void:
	_config = config
	total = int(config.golpes)
	janela = float(config.janela_inicial)
	restante = float(config.tempo_inicio)


func pontuacao() -> float:
	return float(acertos) / total


func avancar(delta: float) -> void:
	if fase == Fase.ENCERRADO:
		return
	restante = maxf(0.0, restante - delta)
	if restante > 0.0:
		return
	# Cada nova chamada precisa aparecer na tela antes de consumir a janela.
	match fase:
		Fase.INICIO, Fase.RESPOSTA:
			if tentativas == total:
				fase = Fase.FIM
				restante = float(_config.tempo_fim)
			else:
				fase = Fase.CHAMADA
				golpe = GOLPES.pick_random()
				restante = janela
		Fase.CHAMADA:
			_registrar("lento")
		Fase.FIM:
			fase = Fase.ENCERRADO


func responder(escolha: String) -> void:
	if fase == Fase.CHAMADA and escolha in GOLPES:
		_registrar("acerto" if escolha == golpe else "erro")


func _registrar(tipo: String) -> void:
	tentativas += 1
	resultado = tipo
	if tipo == "acerto":
		acertos += 1
		if janela == float(_config.janela_minima):
			resultado = "acerto_perfeito"
		janela = maxf(_config.janela_minima, janela - _config.reducao_por_acerto)
	else:
		janela = float(_config.janela_inicial)
	fase = Fase.RESPOSTA
	restante = float(_config.tempo_resposta)
