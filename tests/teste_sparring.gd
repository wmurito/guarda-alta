extends RefCounted

const Round := preload("res://scripts/core/sparring.gd")
const Cena := preload("res://scripts/minigames/sparring.gd")

var _cfg: Dictionary
var _base: Dictionary
var _checar: Callable


func executar(balance: Dictionary, checar: Callable) -> void:
	_cfg = balance.atividades.sparring.treino
	_base = balance.inicio.atributos
	_checar = checar
	_testar_ataques()
	_testar_defesas()
	_testar_folego()
	_testar_round()
	_testar_round_ativo()
	_testar_hub(balance)


func _novo(atributo: String = "") -> Round:
	var atributos := _base.duplicate()
	if atributo != "":
		atributos[atributo] += 10
	return Round.new(_cfg, atributos)


func _testar_ataques() -> void:
	var bloqueado := _novo()
	bloqueado.iniciar("jab")
	bloqueado.avancar(0.6, false)
	_checar.call(bloqueado.dano_davi == 0, "Bia começa de guarda e bloqueia")
	for golpe in ["jab", "direto", "gancho"]:
		var luta := _novo()
		luta.avancar(2.5, false)
		_checar.call(luta.fase_bia() == "aberta" and luta.iniciar(golpe), "aceita " + golpe)
		_checar.call(not luta.iniciar(golpe) and luta.stamina < luta.capacidade, "ação única com custo")
		luta.avancar(luta.duracao_acao * 0.4, false)
		_checar.call(luta.dano_davi == 0, "sem dano antes do contato")
		luta.avancar(luta.duracao_acao * 0.2, false)
		var dano := luta.dano_davi
		luta.avancar(luta.duracao_acao, false)
		_checar.call(dano > 0 and dano == luta.dano_davi, "um contato por " + golpe)
		var forte := _novo("forca")
		forte.avancar(2.5, false)
		forte.iniciar(golpe)
		forte.avancar(1, false)
		_checar.call(forte.dano_davi > dano, "força aumenta dano")
		var rapido := _novo("velocidade")
		rapido.iniciar(golpe)
		_checar.call(rapido.duracao_acao < luta.duracao_acao, "velocidade encurta ação")


func _testar_defesas() -> void:
	var normal := _novo()
	normal.avancar(1.5, false)
	_checar.call(normal.fase_bia() == "preparo", "Bia avisa antes do jab")
	normal.avancar(0.7, false)
	_checar.call(normal.dano_bia > 0 and normal.impacto_davi > 0, "jab da Bia pontua")
	var defesa := _novo("defesa")
	defesa.avancar(2.2, false)
	_checar.call(defesa.dano_bia < normal.dano_bia, "defesa reduz dano")
	var guarda := _novo()
	guarda.avancar(2.2, true)
	_checar.call(guarda.guarda and guarda.dano_bia < normal.dano_bia, "guarda segurada amortece o jab")
	guarda.avancar(0.1, false)
	_checar.call(not guarda.guarda, "soltar a ação baixa a guarda")
	var esquiva := _novo()
	esquiva.avancar(1.9, false)
	esquiva.iniciar("esquiva")
	esquiva.avancar(0.4, false)
	_checar.call(esquiva.dano_bia == 0 and esquiva.stamina < esquiva.capacidade, "esquiva custa fôlego e evita dano")
	_checar.call(esquiva.pontuacao() > guarda.pontuacao(), "esquiva completa supera bloqueio parcial")


func _testar_folego() -> void:
	var luta := _novo()
	var resistente := _novo("resistencia")
	_checar.call(resistente.capacidade > luta.capacidade, "resistência aumenta o fôlego")
	luta.stamina = 1
	luta.avancar(0.2, true)
	_checar.call(luta.exausto and not luta.guarda, "sem fôlego a guarda cai")
	_checar.call(not luta.iniciar("esquiva"), "sem fôlego não esquiva")
	luta.iniciar("jab")
	resistente.iniciar("jab")
	_checar.call(luta.duracao_acao > resistente.duracao_acao, "jab exausto é lento")
	luta.avancar(3, false)
	_checar.call(not luta.exausto and luta.stamina >= _cfg.retomar_guarda, "descanso recupera fôlego")


func _testar_round() -> void:
	var inteiro := _novo()
	var partes := _novo()
	inteiro.avancar(60, false)
	for i in 600:
		partes.avancar(0.1, false)
	_checar.call(inteiro.terminou() and partes.terminou(), "round dura 60 segundos")
	_checar.call(inteiro.dano_bia == partes.dano_bia and inteiro.vencedor() == "bia", "padrão independe do tamanho do quadro")
	var dano := inteiro.dano_bia
	inteiro.avancar(5, true)
	_checar.call(not inteiro.iniciar("jab") and dano == inteiro.dano_bia, "placar congelado no fim")
	_checar.call(inteiro.pontuacao() >= 0 and inteiro.pontuacao() < 0.5, "inatividade dá nota C")
	inteiro.dano_davi = inteiro.dano_bia
	_checar.call(inteiro.vencedor() == "empate", "empate por pontos")
	inteiro.dano_davi = 999
	inteiro.dano_bia = 0
	_checar.call(inteiro.vencedor() == "davi" and inteiro.pontuacao() == 1, "pontuação limitada a um")


func _testar_round_ativo() -> void:
	var luta := _novo()
	for i in 1200:
		if luta.fase_bia() == "jab" and luta.progresso_bia() < 0.1:
			luta.iniciar("esquiva")
		elif luta.fase_bia() == "aberta" and luta.stamina >= _cfg.acoes.direto.custo:
			luta.iniciar("direto")
		luta.avancar(0.05, false)
	_checar.call(luta.terminou() and luta.vencedor() == "davi", "é possível vencer lendo o padrão")
	_checar.call(luta.pontuacao() >= 0.75 and luta.pontuacao() <= 1, "round ativo rende A ou S")


func _testar_hub(balance: Dictionary) -> void:
	var p := Progressao.new(balance)
	p.pular_para_proximo_periodo()
	_checar.call("sparring" in p.atividades_disponiveis(), "sparring na academia")
	var cena := Cena.new()
	cena.configurar(p, "sparring")
	var notas: Array[float] = []
	cena.finished.connect(func(score: float) -> void: notas.append(score))
	cena._process(60)
	cena._process(_cfg.tempo_resultado)
	cena._process(1)
	_checar.call(notas.size() == 1 and notas[0] == cena.luta.pontuacao(), "finished uma vez com o placar")
	var r := p.aplicar_atividade("sparring", notas[0])
	_checar.call(r.nota == "C" and r.ganhos.defesa > 0, "sparring aplica nota e ganhos")
	cena.free()
