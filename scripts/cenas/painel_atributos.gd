extends Control
## Painel de consulta. Os atributos podem crescer além da escala inicial da barra.

const Padaria := preload("res://scripts/core/padaria.gd")
const FECHAR := Rect2(476, 52, 108, 26)
const FUNDO := Color("#191629")
const PLACA := Color("#2c2742")
const OURO := Color("#ffcf80")
const CLARO := Color("#fff4df")
const VERDE := Color("#79edca")
const LILAS := Color("#b9a3ff")

var p: Progressao
var loja: Padaria
var textos: Dictionary
var mouse := Vector2.ZERO
var _fonte := ThemeDB.fallback_font


func _texto(x: float, y: float, texto: String, cor: Color, tamanho: int = 13) -> void:
	draw_string(_fonte, Vector2(x, y), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)


func _direita(x: float, y: float, texto: String, cor: Color) -> void:
	draw_string(_fonte, Vector2(x - 66, y), texto, HORIZONTAL_ALIGNMENT_RIGHT, 66, 13, cor)


func _draw() -> void:
	draw_rect(Rect2(0, 29, 640, 283), Color("#0e0c1cbb"))
	draw_rect(Rect2(44, 47, 560, 257), Color("#0d0c1a"))
	draw_rect(Rect2(40, 43, 560, 257), FUNDO)
	draw_rect(Rect2(40, 43, 560, 3), OURO)
	_texto(57, 72, textos.titulo, OURO, 20)
	_texto(117, 71, textos.luta, CLARO)
	var foco := FECHAR.has_point(mouse)
	draw_rect(FECHAR, OURO if foco else PLACA)
	_texto(496, 70, textos.fechar, FUNDO if foco else OURO)
	draw_rect(Rect2(55, 85, 260, 167), PLACA)
	draw_rect(Rect2(324, 85, 261, 167), PLACA)
	_atributos()
	_treinos()
	draw_rect(Rect2(55, 260, 530, 29), Color("#393043"))
	_texto(67, 279, textos.caixa, CLARO, 14)
	_direita(570, 279, textos.dinheiro % loja.caixa, OURO)


func _atributos() -> void:
	var escala := float(p.balance.hud.escala_atributos)
	for valor in p.atributos.values():
		escala = maxf(escala, ceilf(valor / p.balance.hud.escala_atributos) * p.balance.hud.escala_atributos)
	var y := 105
	for id in p.atributos:
		var valor: float = p.atributos[id]
		var cor := Color("#ff8988") if id == "coracao" else VERDE
		_texto(67, y, textos.nomes[id], CLARO)
		draw_rect(Rect2(156, y - 9, 103, 8), FUNDO)
		draw_rect(Rect2(156, y - 9, roundf(103 * valor / escala), 8), cor)
		_direita(303, y, "%.1f" % valor, cor)
		y += 26


func _treinos() -> void:
	_texto(337, 103, textos.experiencia, LILAS, 12)
	var y := 124
	for id in p.experiencia:
		_texto(337, y, p.balance.atividades[id].nome, CLARO)
		_direita(572, y, textos.xp % p.experiencia[id], LILAS)
		y += 20
	draw_line(Vector2(337, 175), Vector2(572, 175), Color("#544967"))
	_texto(337, 192, textos.plano, OURO, 12)
	y = 213
	for id in p.plano.treinos:
		var feito := p.plano.feitos.has(id)
		draw_rect(Rect2(338, y - 10, 11, 11), VERDE if feito else OURO, false, 1)
		if feito:
			draw_rect(Rect2(341, y - 7, 5, 5), VERDE)
		_texto(357, y, p.balance.atividades[id].nome, VERDE if feito else CLARO)
		y += 21
