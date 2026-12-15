extends Control
## Desenha a interface por cima dos sprites, sem interceptar o mouse.

const Exploracao := preload("res://scripts/core/exploracao.gd")
const Padaria := preload("res://scripts/core/padaria.gd")
const FUNDO := Color("#19162af5")
const OURO := Color("#ffcf80")
const CLARO := Color("#fff4df")
const VERDE := Color("#79edca")
const PULAR := Rect2(478, 319, 155, 34)
const MAPA := Rect2(390, 319, 80, 34)
var texto_mapa: String
var sobre_mapa := false

var textos: Dictionary
var modelo: Exploracao
var p: Progressao
var loja: Padaria
var selecionado: Dictionary = {}
var sobre_pular := false
var em_treino := false
var balao := ""
var resultado := ""
var chao: float
var _tempo_fala := 0.0
var _tempo_resultado := 0.0
var _fonte := ThemeDB.fallback_font


func falar(texto: String) -> void:
	balao = texto
	_tempo_fala = p.balance.locais.duracao_balao
	selecionado = {}


func informar(texto: String) -> void:
	resultado = texto
	_tempo_resultado = p.balance.locais.duracao_resultado


func atualizar(delta: float) -> void:
	_tempo_fala -= delta
	_tempo_resultado -= delta
	if _tempo_fala <= 0:
		balao = ""
	if _tempo_resultado <= 0:
		resultado = ""
	queue_redraw()


func plano() -> String:
	var lista: Array[String] = []
	for id in p.plano.treinos:
		var feito: String = textos.feito if p.plano.feitos.has(id) else ""
		lista.append(feito + p.balance.atividades[id].nome)
	return textos.plano % " + ".join(lista)


func rotulo(ponto: Dictionary) -> String:
	var titulo: String = ponto.rotulo
	if ponto.has("atividade"):
		var a: Dictionary = p.balance.atividades[ponto.atividade]
		var nome: String = ponto.get("acao", a.nome)
		if nome != titulo:
			titulo += " · " + nome
		if a.minutos > 0:
			var tempo: String = textos.duracao_min % a.minutos
			if int(a.minutos) % 60 == 0:
				tempo = textos.duracao_h % (a.minutos / 60)
			titulo += " · " + tempo
		if a.has("limite_dia"):
			titulo += "   %d/%d" % [p.trabalhos_hoje.get(ponto.atividade, 0), a.limite_dia]
	return titulo


func _linha(x: float, y: float, texto: String, largura: float, cor: Color, tamanho: int = 13) -> void:
	draw_string(_fonte, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_CENTER, largura, tamanho, cor)


func _etiqueta(texto: String, centro: float, base: float, fala: bool) -> void:
	var largura := minf(624, _fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, 14).x + 24)
	var x := clampf(centro - largura / 2, 8, 632 - largura)
	var caixa := Rect2(roundf(x), maxf(35, base - 30), ceilf(largura), 28)
	draw_rect(caixa, CLARO if fala else FUNDO)
	if fala:
		var ponta := Vector2(clampf(centro, caixa.position.x + 10, caixa.end.x - 10), caixa.end.y)
		draw_colored_polygon(PackedVector2Array([ponta + Vector2(-7, 0), ponta + Vector2(7, 0),
			ponta + Vector2(0, 8)]), CLARO)
	else:
		draw_rect(caixa, OURO, false, 1)
	_linha(caixa.position.x, caixa.position.y + 19, texto, caixa.size.x, FUNDO if fala else OURO, 14)


func _draw() -> void:
	if modelo == null:
		return
	draw_rect(Rect2(0, 0, 640, 31), FUNDO)
	_linha(0, 21, textos.hora % [p.dia, p.hora_texto()], 110, OURO)
	_linha(110, 21, modelo.local.nome, 189, CLARO, 14)
	_linha(299, 21, textos.status % [p.dinheiro, p.energia, p.fome, p.moral], 341, VERDE)
	if em_treino:
		_linha(0, 48, plano(), 640, OURO)
		return
	draw_rect(Rect2(0, 312, 640, 48), FUNDO)
	draw_rect(MAPA, VERDE if sobre_mapa else Color("#244349"))
	_linha(MAPA.position.x, 341, texto_mapa, MAPA.size.x, FUNDO if sobre_mapa else VERDE)
	draw_rect(PULAR, OURO if sobre_pular else Color("#373047"))
	_linha(PULAR.position.x, 341, textos.pular_tecla % textos.pular[p.periodo_atual()],
		PULAR.size.x, FUNDO if sobre_pular else OURO, 12)
	if resultado.is_empty():
		var detalhe := ""
		if modelo.local.cenario == "padaria" and loja != null:
			detalhe = textos.loja % [loja.caixa, loja.clientela, loja.paes, loja.estoque_massa]
		elif modelo.local.cenario == "academia":
			detalhe = textos.academia % [p.sequencia, p.plano.constancia, roundi(p.plano.bonus() * 100), p.plano.afinidade]
		_linha(0, 341 if detalhe.is_empty() else 331, textos.ajuda, 390, CLARO, 12)
		_linha(0, 350, detalhe, 390, OURO, 12)
	else:
		draw_multiline_string(_fonte, Vector2(8, 331), resultado, HORIZONTAL_ALIGNMENT_LEFT, 378, 12, 2, VERDE)
	if not selecionado.is_empty():
		var ret := Exploracao.area(selecionado)
		draw_rect(ret, Color("#ffe8a625"))
		draw_rect(ret, CLARO, false, 2)
		if balao.is_empty():
			_etiqueta(rotulo(selecionado), ret.get_center().x, ret.position.y - 4, false)
	if not balao.is_empty():
		_etiqueta(balao, modelo.x, chao - p.balance.locais.altura_npc - 16, true)
