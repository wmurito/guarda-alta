class_name Progressao
extends RefCounted
## Regras puras da rotina do Davi: relógio, períodos, notas, ganhos, cansaço e virada do dia.
## Não depende de nós de cena, então pode ser testada em headless (tests/run_tests.gd).

const Plano := preload("res://scripts/core/plano_do_dia.gd")
const Necessidades := preload("res://scripts/core/necessidades.gd")
const PERIODO_PADARIA := "padaria"
const PERIODO_ACADEMIA := "academia"
const PERIODO_NOITE := "noite"
const ORDEM_NOTAS: Array[String] = ["S", "A", "B", "C"]

var plano: Plano
var balance: Dictionary
var dia: int = 1
var minuto: float = 0.0
var dinheiro: int = 0
var energia: float = 100.0
var fome: float = 0.0
var moral: float = 70.0
var atributos: Dictionary = {}
var sequencia: int = 0
var treinados_hoje: Dictionary = {}
var trabalhos_hoje: Dictionary = {}
var experiencia: Dictionary = {}
var marcas: Dictionary = {}
var local_atual := ""
var energia_amanha: float = 80.0


func _init(dados_balance: Dictionary) -> void:
	balance = dados_balance
	reiniciar()


func reiniciar() -> void:
	local_atual = ""
	marcas = {}
	var inicio: Dictionary = balance["inicio"]
	dia = 1
	plano = Plano.new(balance.plano, dia)
	minuto = float(balance["dia"]["inicio_minuto"])
	dinheiro = int(inicio["dinheiro"])
	energia = float(inicio["energia"])
	fome = float(inicio["fome"])
	moral = float(inicio["moral"])
	atributos = (inicio["atributos"] as Dictionary).duplicate()
	for chave in atributos.keys():
		atributos[chave] = float(atributos[chave])
	sequencia = 0
	trabalhos_hoje = {}
	experiencia = {"saco": 0, "corda": 0, "manopla": 0}
	treinados_hoje = {}
	energia_amanha = float(balance["energia_dia_seguinte_padrao"])


## Período atual do dia, conforme o relógio.
func periodo_atual() -> String:
	var cfg: Dictionary = balance["dia"]
	if minuto < float(cfg["academia_minuto"]):
		return PERIODO_PADARIA
	if minuto < float(cfg["noite_minuto"]):
		return PERIODO_ACADEMIA
	return PERIODO_NOITE


## Texto HH:MM do relógio.
func hora_texto() -> String:
	var total := int(minuto) % 1440
	return "%02d:%02d" % [total / 60, total % 60]


## Avança o relógio em tempo real. Retorna true se o período mudou.
func avancar_tempo(segundos_reais: float) -> bool:
	return avancar_minutos(segundos_reais * float(balance.dia.minutos_por_segundo_real))


func avancar_minutos(minutos: float) -> bool:
	var antes := periodo_atual()
	var limite := float(balance["dia"]["fim_minuto"])
	minuto = minf(minuto + minutos, limite)
	if periodo_atual() == PERIODO_NOITE and antes != PERIODO_NOITE:
		plano.encerrar()
	return periodo_atual() != antes


## Encerra o período atual (fim do expediente, saída da academia, ir dormir tarde).
func pular_para_proximo_periodo() -> void:
	var cfg: Dictionary = balance["dia"]
	match periodo_atual():
		PERIODO_PADARIA:
			minuto = float(cfg["academia_minuto"])
		PERIODO_ACADEMIA:
			plano.encerrar()
			minuto = float(cfg["noite_minuto"])
		_:
			minuto = float(cfg["fim_minuto"])


func dia_acabou() -> bool:
	return minuto >= float(balance["dia"]["fim_minuto"])


## Converte um score de treino (0 a 1) em nota S/A/B/C.
func nota(score: float) -> String:
	var s := clampf(score, 0.0, 1.0)
	for n in ORDEM_NOTAS:
		if s >= float(balance["notas"][n]["minimo"]):
			return n
	return "C"


## Atividades disponíveis no período atual.
func atividades_disponiveis() -> Array[String]:
	var lista: Array[String] = []
	var periodo := periodo_atual()
	var atividades: Dictionary = balance["atividades"]
	for id in atividades.keys():
		if atividades[id]["lugar"] == periodo:
			lista.append(id)
	return lista


func limite_atingido(id: String) -> bool:
	var ativ: Dictionary = balance.atividades[id]
	return ativ.has("limite_dia") and int(trabalhos_hoje.get(id, 0)) >= int(ativ.limite_dia)


## A mesma tentativa dá a mesma legenda e nota, mesmo após recarregar ou pular.
func qualidade_trabalho(id: String) -> String:
	var cfg: Dictionary = balance.trabalho
	var atributo := float(atributos[balance.atividades[id].atributo_trabalho])
	var valor := minf(atributo * cfg.escala_atributo, cfg.teto_atributo)
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([int(cfg.semente), dia, id, int(trabalhos_hoje.get(id, 0))])
	var pontos: float = energia * cfg.peso_energia + moral * cfg.peso_moral + valor * cfg.peso_atributo
	pontos += sorteio.randf_range(-cfg.variacao, cfg.variacao)
	if pontos >= cfg.minimo_boa:
		return "boa"
	return "media" if pontos >= cfg.minimo_media else "ruim"


## Multiplicador total de ganho para uma nota, considerando sequência, cansaço e moral.
func multiplicador(nota_obtida: String, eh_treino: bool) -> float:
	var mult := 1.0
	if nota_obtida != "-":
		mult = float(balance["notas"][nota_obtida]["multiplicador"])
	if eh_treino:
		var cfg_seq: Dictionary = balance["sequencia"]
		var bonus_seq := minf(sequencia * float(cfg_seq["bonus_por_passo"]), float(cfg_seq["bonus_maximo"]))
		mult *= (1.0 + bonus_seq) * (1.0 + plano.bonus())
	var cfg_cansaco: Dictionary = balance["cansaco"]
	if Necessidades.alerta("energia", energia, balance):
		mult *= float(cfg_cansaco["multiplicador_energia_baixa"])
	if Necessidades.alerta("fome", fome, balance):
		mult *= balance.hud.multiplicador_fome_alta
	var cfg_moral: Dictionary = balance["moral"]
	mult *= lerpf(float(cfg_moral["multiplicador_minimo"]), float(cfg_moral["multiplicador_maximo"]), clampf(moral / 100.0, 0.0, 1.0))
	return mult


func valores_hud() -> Dictionary:
	var valores := {"energia": energia, "fome": fome, "moral": moral, "dinheiro": dinheiro}
	valores.merge(atributos)
	return valores


## Aplica o resultado de uma atividade. Retorna um resumo para a UI.
func aplicar_atividade(id: String, score: float = 0.5) -> Dictionary:
	if limite_atingido(id):
		return {}
	var antes := valores_hud()
	var ativ: Dictionary = balance["atividades"][id]
	var eh_treino := ativ.has("treino")
	var nota_obtida := nota(score) if eh_treino else "-"
	var qualidade := ""
	if ativ.has("atributo_trabalho"):
		qualidade = qualidade_trabalho(id)
		nota_obtida = balance.trabalho.notas[qualidade]
		trabalhos_hoje[id] = int(trabalhos_hoje.get(id, 0)) + 1
	# O treino que completa o plano já recebe o novo bônus.
	var afinidade := plano.registrar(id) if eh_treino and periodo_atual() == PERIODO_ACADEMIA else 0
	var mult := multiplicador(nota_obtida, eh_treino)

	if eh_treino:
		if nota_obtida == "S" or nota_obtida == "A":
			sequencia += 1
		else:
			sequencia = 0

	var ganhos := {}
	var ativ_atributos: Dictionary = ativ.get("atributos", {})
	for attr in ativ_atributos.keys():
		var valor := float(ativ_atributos[attr]) * mult
		atributos[attr] = float(atributos.get(attr, 0.0)) + valor
		ganhos[attr] = valor
		treinados_hoje[attr] = true

	var base_dinheiro := int(ativ.get("dinheiro", 0))
	var ganho_dinheiro := int(round(base_dinheiro * mult)) if base_dinheiro > 0 else base_dinheiro
	dinheiro += ganho_dinheiro
	energia = clampf(energia + float(ativ.get("energia", 0)), 0.0, 100.0)
	fome = clampf(fome + float(ativ.get("fome", 0)), 0.0, 100.0)
	moral = clampf(moral + float(ativ.get("moral", 0)), 0.0, 100.0)
	minuto = minf(minuto + float(ativ.get("minutos", 0)), float(balance["dia"]["fim_minuto"]))

	if periodo_atual() == PERIODO_NOITE:
		plano.encerrar()

	if ativ.get("encerra_dia", false):
		energia_amanha = float(ativ.get("energia_dia_seguinte", energia_amanha))
		minuto = float(balance["dia"]["fim_minuto"])

	return {
		"afinidade_cida": afinidade,
		"id": id,
		"nome": ativ["nome"],
		"nota": nota_obtida,
		"qualidade": qualidade,
		"multiplicador": mult,
		"ganhos": ganhos,
		"variacoes": Necessidades.variacoes(antes, valores_hud()),
		"dinheiro": ganho_dinheiro,
	}


## Vira o dia: decaimento dos atributos não treinados, recuperação de energia e fome.
func virar_dia() -> void:
	var decai := float(balance["decaimento_por_dia"])
	for attr in atributos.keys():
		if attr == "coracao":
			continue  # Coração não decai: só cresce com relações e história.
		if not treinados_hoje.has(attr):
			atributos[attr] = maxf(1.0, float(atributos[attr]) - decai)
	plano.encerrar()
	dia += 1
	local_atual = ""
	plano.iniciar_dia(dia)
	minuto = float(balance["dia"]["inicio_minuto"])
	energia = energia_amanha
	energia_amanha = float(balance["energia_dia_seguinte_padrao"])
	fome = clampf(fome + 20.0, 0.0, 100.0)
	trabalhos_hoje = {}
	treinados_hoje = {}


func para_dicionario() -> Dictionary:
	return {
		"plano": plano.para_dicionario(),
		"dia": dia, "minuto": minuto, "dinheiro": dinheiro, "energia": energia,
		"fome": fome, "moral": moral, "atributos": atributos.duplicate(),
		"sequencia": sequencia, "treinados_hoje": treinados_hoje.duplicate(),
		"energia_amanha": energia_amanha,
		"trabalhos_hoje": trabalhos_hoje.duplicate(),
		"experiencia": experiencia.duplicate(),
		"marcas": marcas.duplicate(),
		"local_atual": local_atual,
	}


func carregar_dicionario(d: Dictionary) -> void:
	local_atual = d.get("local_atual", "")
	marcas = (d.get("marcas", {}) as Dictionary).duplicate()
	var salva: Dictionary = d.get("experiencia", {})
	for id in experiencia:
		experiencia[id] = int(salva.get(id, 0))
	trabalhos_hoje = (d.get("trabalhos_hoje", {}) as Dictionary).duplicate()
	dia = int(d.get("dia", dia))
	plano = Plano.new(balance.plano, dia, d.get("plano", {}))
	minuto = float(d.get("minuto", minuto))
	dinheiro = int(d.get("dinheiro", dinheiro))
	energia = float(d.get("energia", energia))
	fome = float(d.get("fome", fome))
	moral = float(d.get("moral", moral))
	atributos = (d.get("atributos", atributos) as Dictionary).duplicate()
	sequencia = int(d.get("sequencia", sequencia))
	treinados_hoje = (d.get("treinados_hoje", {}) as Dictionary).duplicate()
	energia_amanha = float(d.get("energia_amanha", energia_amanha))
