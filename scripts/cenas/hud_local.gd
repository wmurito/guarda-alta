extends Control
## Desenha a interface por cima dos sprites, sem interceptar o mouse.

const Exploracao := preload("res://scripts/core/exploracao.gd")
const Padaria := preload("res://scripts/core/padaria.gd")
const Necessidades := preload("res://scripts/core/necessidades.gd")
const Painel := preload("res://scripts/cenas/painel_atributos.gd")
const FUNDO := Color("#19162af5")
const OURO := Color("#ffcf80")
const CLARO := Color("#fff4df")
const VERDE := Color("#79edca")
const PULAR := Rect2(478, 319, 155, 34)
const MAPA := Rect2(558, 3, 77, 23)
const ATRIBUTOS := Rect2(370, 319, 102, 34)
const CORES := [Color("#ffbc6a"), VERDE, Color("#c4a2ff")]
const ALERTA := Color("#ff7167")
const ICONES := [
	["00000330","00003000","01110110","12111111","12111111","11111111","01111110","00100100"],
	["00001110","00011100","00111000","01111110","00011100","00111000","00110000","01100000"],
	["00111100","01111110","11011011","11111111","10111101","11000011","01111110","00111100"],
]
const Rotinas := preload("res://scripts/core/rotinas.gd")
var rotinas: Rotinas
var painel: Painel
var mouse := Vector2(-1, -1)
var texto_mapa: String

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
var _anteriores: Dictionary = {}
var _mudancas: Dictionary = {}
var _tempo_mudancas := 0.0


func _ready() -> void:
	painel = Painel.new()
	painel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	painel.hide()
	add_child(painel)
	_anteriores = {"energia": p.energia, "fome": p.fome}


func alternar_painel() -> void:
	painel.p = p
	painel.textos = textos.hud
	painel.loja = loja
	painel.mouse = mouse
	painel.visible = not painel.visible
	painel.queue_redraw()
	queue_redraw()


func mostrar_resultado(r: Dictionary, nome: String) -> String:
	_mudancas = r.variacoes
	_tempo_mudancas = p.balance.hud.duracao_variacoes
	var texto := String(r.nome) if nome.is_empty() else nome
	if r.qualidade != "":
		texto += textos.qualidade % ("média" if r.qualidade == "media" else String(r.qualidade))
	elif r.nota != "-":
		texto += textos.nota % [r.nota, r.multiplicador]
	if r.afinidade_cida > 0:
		texto += textos.afinidade % r.afinidade_cida
	return texto


func falar(texto: String) -> void:
	balao = texto
	_tempo_fala = p.balance.locais.duracao_balao
	selecionado = {}


func informar(texto: String) -> void:
	resultado = texto
	_tempo_resultado = p.balance.locais.duracao_resultado


func atualizar(delta: float) -> void:
	_tempo_mudancas -= delta
	var atuais := {"energia": p.energia, "fome": p.fome}
	var aviso := Necessidades.avisos(_anteriores if not _anteriores.is_empty() else atuais,
		atuais, p.balance, textos.hud.avisos)
	_anteriores = atuais
	if not aviso.is_empty():
		falar(aviso)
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


func botao_atributos() -> Rect2:
	return Rect2(552, 319, 36, 34) if rotinas else ATRIBUTOS


func botao_pular() -> Rect2:
	return Rect2(594, 319, 39, 34) if rotinas else PULAR


func _draw() -> void:
	if modelo == null:
		return
	_faixa()
	if rotinas and rotinas.fala != "" and balao == "" and not painel.visible and selecionado.is_empty():
		var pes: Vector2 = rotinas.posicoes[rotinas.falante]
		_etiqueta(rotinas.fala, pes.x, pes.y - 85, true)
	if em_treino:
		if not rotinas:
			_linha(0, 48, plano(), 640, OURO)
		return
	if not rotinas or resultado != "":
		draw_rect(Rect2(0, 312, 640, 48), FUNDO)
	var atributos := botao_atributos()
	var pular := botao_pular()
	var foco := atributos.has_point(mouse) or painel.visible
	draw_rect(atributos, VERDE if foco else Color("#244349"))
	var avancar: String = textos.pular_tecla % textos.pular[p.periodo_atual()]
	_linha(atributos.position.x, 341, "A" if rotinas else textos.hud.atributos,
		atributos.size.x, FUNDO if foco else VERDE, 12)
	draw_rect(pular, OURO if sobre_pular else Color("#373047"))
	_linha(pular.position.x, 341, "P" if rotinas else avancar, pular.size.x, FUNDO if sobre_pular else OURO, 12)
	if rotinas and not painel.visible and (foco or sobre_pular):
		_etiqueta(textos.hud.atributos if foco else avancar, mouse.x, 315, false)
	if resultado.is_empty() and rotinas == null:
		var detalhe := ""
		if modelo.local.cenario == "padaria" and loja != null:
			detalhe = textos.loja % [loja.caixa, loja.clientela, loja.paes, loja.estoque_massa]
		elif modelo.local.cenario == "academia":
			detalhe = textos.academia % [p.sequencia, p.plano.constancia, roundi(p.plano.bonus() * 100), p.plano.afinidade]
		_linha(0, 341 if detalhe.is_empty() else 331, textos.ajuda, 370, CLARO, 12)
		_linha(0, 350, detalhe, 370, OURO, 12)
	elif resultado != "":
		draw_multiline_string(_fonte, Vector2(8, 331), resultado, HORIZONTAL_ALIGNMENT_LEFT, 354, 12, 2, VERDE)
	if painel.visible:
		return
	if not selecionado.is_empty():
		var ret := Exploracao.area(selecionado)
		draw_rect(ret, Color("#ffe8a625"))
		draw_rect(ret, CLARO, false, 2)
		if balao.is_empty():
			_etiqueta(rotulo(selecionado), ret.get_center().x, ret.position.y - 4, false)
	if not balao.is_empty():
		_etiqueta(balao, modelo.posicao.x, modelo.posicao.y - 85 if rotinas else chao - p.balance.locais.altura_npc - 16, true)
	if _tempo_mudancas > 0:
		_variacoes()


func _faixa() -> void:
	draw_rect(Rect2(0, 0, 640, 29), FUNDO)
	_linha(0, 19, textos.hora % [p.dia, p.hora_texto()], 94, OURO, 12)
	_linha(94, 19, modelo.local.nome, 143, CLARO, 12)
	_linha(485, 19, textos.hud.dinheiro % p.dinheiro, 72, OURO, 12)
	if not em_treino:
		var foco := MAPA.has_point(mouse)
		draw_rect(MAPA, VERDE if foco else Color("#244349"))
		_linha(MAPA.position.x, 19, texto_mapa, MAPA.size.x, FUNDO if foco else VERDE, 12)
	for i in Necessidades.BARRAS.size():
		var id: String = Necessidades.BARRAS[i]
		var valor: float = p.get(id)
		var ruim := Necessidades.alerta(id, valor, p.balance)
		var cor: Color = ALERTA if ruim else CORES[i]
		var x := 240 + i * 82
		for y in 8:
			for coluna in 8:
				var pixel: String = ICONES[i][y][coluna]
				if pixel != "0":
					var tinta := VERDE if pixel == "3" else (CLARO if pixel == "2" else cor)
					draw_rect(Rect2(x + coluna * 2, 6 + y * 2, 2, 2), tinta)
		draw_rect(Rect2(x + 20, 10, 55, 9), Color("#4a4058"))
		draw_rect(Rect2(x + 20, 10, roundf(55 * valor / 100), 9), cor)
		for marca in [14, 28, 42]:
			draw_rect(Rect2(x + 20 + marca, 10, 1, 9), FUNDO)
		if Rect2(x, 0, 80, 29).has_point(mouse) and not painel.visible:
			_etiqueta(textos.hud.valor % [textos.hud.nomes[id], valor], x + 37, 65, false)


func _variacoes() -> void:
	var fase: float = 1.0 - _tempo_mudancas / p.balance.hud.duracao_variacoes
	var alfa := clampf((1.0 - fase) * 4, 0, 1)
	var x := 466.0 if modelo.posicao.x < 320 else 22.0
	var y := chao - 6 - _mudancas.size() * 21 - roundf(fase * p.balance.hud.distancia_variacoes)
	for id in _mudancas:
		var valor: float = _mudancas[id]
		var bom := valor < 0 if id == "fome" else valor > 0
		var numero := "%+d" % roundi(valor) if is_equal_approx(valor, roundf(valor)) else "%+.1f" % valor
		var texto := numero + " " + String(textos.hud.nomes[id])
		var cor := VERDE if bom else ALERTA
		draw_rect(Rect2(roundf(x), y, 152, 20), Color(FUNDO, alfa * 0.95))
		_linha(roundf(x), y + 15, texto, 152, Color(cor, alfa))
		y += 21
