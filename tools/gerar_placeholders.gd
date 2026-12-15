extends SceneTree
## Gera sprites e cenários ausentes; nunca sobrescreve PNGs existentes.

const TINTA := Color("#211c31")
const PELE := Color("#c17c54")
const LUVA := Color("#ff6357")
const OURO := Color("#ffcd6b")
const VERDE := Color("#61e8bc")
const UVA := Color("#985fa4")
const CREME := Color("#ffdf9d")
const MARROM := Color("#995940")
const PRATA := Color("#e2d9cd")
const ELENCO := {
	"marcao": Color("#efba92"), "tuta": Color("#47995c"), "livia": Color("#53678e"),
	"caio": Color("#dadbee"), "jaguar": Color("#ed8738"),
}

var imagem: Image
var base: Vector2i


func _init() -> void:
	var catalogo: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/arte.json"))
	for id in catalogo:
		var pasta := "res://assets/sprites/%s/" % id
		if DirAccess.make_dir_recursive_absolute(pasta) != OK:
			push_error("Não foi possível criar " + pasta)
			quit(1)
			return
		var dados: Dictionary = catalogo[id]
		for nome in dados.animacoes:
			var anim: Dictionary = dados.animacoes[nome]
			var caminho := pasta + String(anim.arquivo)
			if FileAccess.file_exists(caminho):
				continue
			var n := int(anim.quadros)
			var largura := int(anim.get("largura", dados.largura))
			var altura := int(anim.get("altura", dados.altura))
			imagem = Image.create(largura * n, altura, false, Image.FORMAT_RGBA8)
			imagem.fill(Color.TRANSPARENT)
			for i in n:
				base = Vector2i(i * largura + (largura >> 1), altura)
				var fase := float(i) / maxi(1, n - 1)
				_desenhar(id, nome, fase, TAU * i / n)
				if id == "bia" or id in ELENCO:
					var posicao := Vector2i(i * largura, 0)
					var quadro := imagem.get_region(Rect2i(posicao, Vector2i(largura, altura)))
					quadro.flip_x()
					imagem.blit_rect(quadro, Rect2i(Vector2i.ZERO, quadro.get_size()), posicao)
			if imagem.save_png(caminho) != OK:
				push_error("Falha ao gravar " + caminho)
				quit(1)
				return
			print(caminho)
	var cenarios := preload("res://tools/cenarios_provisorios.gd").new()
	quit(0 if cenarios.gerar() else 1)


func _caixa(x: float, y: float, w: int, h: int, cor: Color) -> void:
	imagem.fill_rect(Rect2i(base + Vector2i(roundi(x), roundi(y)), Vector2i(w, h)), cor)


func _bola(x: float, y: float, raio: int, cor: Color) -> void:
	for j in range(-raio, raio + 1):
		var r := floori(sqrt(raio * raio - j * j))
		_caixa(x - r, y + j, 2 * r + 1, 1, cor)


func _linha(a: Vector2, b: Vector2, r: int, cor: Color) -> void:
	var passos := maxi(1, ceili(a.distance_to(b)))
	for i in passos + 1:
		var p := a.lerp(b, float(i) / passos)
		_bola(p.x, p.y, r, cor)


func _desenhar(id: String, nome: String, fase: float, ciclo: float) -> void:
	if nome == "pedalar":
		_bicicleta(ciclo)
		return
	var salto := sin(PI * fase) if nome == "pular_corda" else 0.0
	var acao := sin(PI * fase)
	var ritmo := (1 - cos(ciclo)) / 2.0
	if id in ELENCO:
		_elenco(id, nome, fase, ciclo, ritmo)
		return
	var frente := id in ["davi", "vo_zilda", "bia"]
	var pele := MARROM if id == "dona_cida" else PELE
	var camisa: Color = {"davi": VERDE, "vo_zilda": OURO, "dona_cida": UVA, "cliente": LUVA, "bia": OURO}[id]
	var y := -56.0 - 17 * salto
	if id == "cliente":
		y += 7
	if nome == "sovar":
		y += 5 * ritmo
	elif nome in ["parado", "parada", "andar", "guarda"]:
		y += ritmo * 2
	var x := 3 * acao if nome in ["jab", "direto", "gancho"] else 0.0
	if nome == "esquiva":
		x -= 9 * acao
		y += 15 * acao
	elif nome == "levar_golpe":
		x -= 10 * acao
		y -= 3 * acao
	for lado in [-1, 1]:
		var passada: float = lado * (13 * sin(ciclo) if nome == "andar" else 11)
		var pe := Vector2(passada, -4 - 17 * salto)
		if nome == "andar":
			pe.y -= maxf(0, lado * cos(ciclo)) * 5
		var joelho := Vector2(passada * 0.7 + 6 * salto, y + 39 - salto * 4)
		_linha(Vector2(x + lado * 5, y + 24), joelho, 4, TINTA)
		_linha(joelho, pe, 3, TINTA)
		_caixa(pe.x - (3 if frente else 7), pe.y, 11, 4, OURO if frente else PRATA)
	_caixa(x - 10, y, 21, 25, camisa)
	_caixa(x - 10, y + 19, 21, 4, OURO if id == "dona_cida" else TINTA)
	_caixa(x - 7, y - 16, 15, 16, pele)
	var cabelo := PRATA if id == "vo_zilda" else TINTA
	if id == "bia":
		_bola(x - 9, y - 17, 6, cabelo)
		_caixa(x - 15, y - 15, 6, 17, cabelo)
		_caixa(x - 9, y - 14, 17, 3, UVA)
	if id in ["vo_zilda", "dona_cida"]:
		_bola(x + (-9 if frente else 9), y - 16, 6, cabelo)
	_caixa(x - 8, y - 19, 17, 7, cabelo)
	_caixa(x + (4 if frente else -6), y - 10, 2, 3, TINTA)
	if id == "dona_cida":
		_caixa(-8, y - 13, 17, 3, OURO)
		_manoplas(nome, acao, y)
	elif nome in ["sovar", "atender"] or id == "vo_zilda":
		_caixa(-7, y + 4, 15, 23, PRATA)
		var destino := Vector2(17 + ritmo * 7, y + 13 - ritmo * 6)
		if nome == "sovar":
			destino = Vector2(39, -51 + ritmo * 27)
			_caixa(19, -31 + ritmo * 7, 40, 17 - roundi(ritmo * 7), CREME)
		elif nome == "atender":
			_caixa(destino.x - 7, destino.y - 7, 14, 10, CREME)
			_caixa(destino.x - 5, destino.y - 10, 10, 4, OURO)
		for lado in [-1, 1]:
			_linha(Vector2(lado * 8, y + 5), destino + Vector2(lado * 5, 0), 3, pele)
	elif id == "cliente":
		_linha(Vector2(3, y + 6), Vector2(-8 * sin(ciclo), y + 20), 3, pele)
	else:
		_bracos(nome, acao, x, y, UVA if id == "bia" else LUVA)


func _bracos(nome: String, acao: float, x: float, y: float, luva: Color, pele: Color = PELE) -> void:
	for lado in [-1, 1]:
		var ombro := Vector2(x + lado * 8, y + 6)
		if nome == "pular_corda":
			_linha(ombro, Vector2(lado * 34, y + 18), 2, PELE)
			continue
		var t := 0.0
		if nome in ["jab", "direto", "gancho"] and lado == (1 if nome == "direto" else -1):
			t = acao
		var alto := nome == "gancho"
		var mao := Vector2(19 + lado * 5, y - 6 + lado * 4).lerp(Vector2(48, -44 if alto else -51), t)
		var cotovelo := Vector2(7 + lado * 6, y + 22).lerp(Vector2(26, -36 if alto else -50), t)
		if nome == "guarda":
			mao = Vector2(13 + lado * 4, y - 10 + lado * 5)
			cotovelo = Vector2(13 + lado * 4, y + 12)
		elif nome in ["esquiva", "levar_golpe"]:
			mao += Vector2(x, acao * 8)
			cotovelo.x += x
		_linha(ombro, cotovelo, 3, pele)
		_linha(cotovelo, mao, 3, pele)
		_bola(mao.x, mao.y, 6, luva)
		_caixa(mao.x - 3, mao.y - 4, 5, 2, CREME)


func _manoplas(nome: String, acao: float, y: float) -> void:
	var alcance := acao
	if nome == "manopla_impacto":
		alcance = 1.0 - acao * 0.25
	elif nome == "parada":
		alcance = 0.0
	for lado in [-1, 1]:
		var mao := Vector2(-19, y + 3 + lado * 13)
		if lado == -1:
			mao = mao.lerp(Vector2(-38, -51), alcance)
		_linha(Vector2(lado * 6, y + 5), mao, 3, MARROM)
		_bola(mao.x, mao.y, 9, TINTA)
		_bola(mao.x, mao.y, 7, OURO if lado == -1 else UVA)
		_bola(mao.x, mao.y, 3, TINTA)


func _bicicleta(ciclo: float) -> void:
	var eixo := Vector2(0, -13)
	var pedal := Vector2.from_angle(ciclo) * 6
	for lado in [-1, 1]:
		var roda := Vector2(lado * 18, -12)
		_bola(roda.x, roda.y, 11, TINTA)
		_bola(roda.x, roda.y, 9, PRATA)
		_bola(roda.x, roda.y, 8, TINTA)
		_linha(roda, roda + pedal, 0, PRATA)
		_linha(roda, Vector2(0, -24), 1, VERDE)
		_linha(roda, eixo, 1, VERDE)
		_linha(Vector2(-4, -25), eixo + pedal * lado, 2, PELE)
	_caixa(-24, -34, 14, 12, OURO)
	_caixa(-9, -39, 14, 16, VERDE)
	_caixa(-2, -51, 12, 12, PELE)
	_caixa(-3, -53, 14, 5, TINTA)
	_caixa(7, -46, 2, 2, TINTA)
	_linha(Vector2(14, -31), Vector2(18, -12), 1, VERDE)
	_linha(Vector2(1, -36), Vector2(14, -31), 2, PELE)


# As poses são desenhadas para a direita e espelhadas quadro a quadro ao salvar.
func _elenco(id: String, nome: String, fase: float, ciclo: float, ritmo: float) -> void:
	var acao := sin(PI * fase)
	var pele := MARROM if id in ["marcao", "jaguar"] else PELE
	var largura := 16 if id == "marcao" else (8 if id in ["livia", "tuta"] else 11)
	var x := 0.0
	var y := (-63.0 if id == "marcao" else -56.0) + 2 * ritmo
	match nome:
		"rir": y -= 5 * absf(sin(ciclo))
		"cair":
			x -= 22 * sin(PI * fase)
			y += 27 * sin(PI * fase)
		"sentar_banco":
			x -= 9 * fase
			y += 13 * fase
		"treinar_pneu", "cansado":
			x += 8 * ritmo
			y += 9 * ritmo
		"esquiva", "levar_golpe":
			x -= 11 * acao
			y += (16 if nome == "esquiva" else -4) * acao
		"jab", "jab_rapido", "golpe_largo": x += 5 * acao
	for lado: int in [-1, 1]:
		var pe := Vector2(12 * lado, -4)
		var joelho := Vector2(x + lado * 8, y + 38)
		if nome in ["andar", "avancar"]:
			pe.x = lado * 15 * sin(ciclo)
			pe.y -= maxf(0, lado * cos(ciclo)) * 6
			joelho.x = pe.x * 0.6 + 4
		elif nome in ["cair", "sentar_banco"]:
			var dobrar := acao if nome == "cair" else fase
			pe.x += 18 * dobrar
			joelho = joelho.lerp(Vector2(pe.x, -17 if nome == "sentar_banco" else -6), dobrar)
		_linha(Vector2(x + lado * 5, y + 22), joelho, 4, TINTA)
		_linha(joelho, pe, 3, pele if id == "tuta" else TINTA)
		_caixa(pe.x - 4, pe.y, 12, 4, PRATA)
	_caixa(x - largura, y, largura * 2, 24, ELENCO[id])
	_caixa(x - largura, y + 20, largura * 2, 4, LUVA if id == "tuta" else TINTA)
	_caixa(x - 8, y - 17, 16, 17, pele)
	if id == "marcao":
		_caixa(x - 8, y - 5, 17, 6, TINTA)
	elif id == "jaguar":
		_caixa(x - 6, y - 14, 5, 1, TINTA)
		for i in 4:
			_caixa(x - 10 + i * 5, y + 21, 3, 2, OURO)
	else:
		var cabelo: Color = {"caio": CREME, "tuta": MARROM}.get(id, TINTA)
		_caixa(x - 9, y - 20, 18, 7, cabelo)
		if id == "livia":
			_caixa(x - 11, y - 17, 7, 21, cabelo)
			_caixa(x - 4, y - 15, 4, 2, OURO)
	_caixa(x + 4, y - 11, 2, 3, TINTA)
	if nome in ["rir", "falar", "cansado"]:
		_caixa(x + 2, y - 5, 6, 1 + roundi(3 * ritmo), PRATA)
	if id == "livia" or nome in ["rir", "falar", "cair", "treinar_pneu", "provocar", "cansado"]:
		_gesto(id, nome, Vector2(x, y), fase, ritmo, pele)
	else:
		var golpe: String = {"jab_rapido": "jab", "golpe_largo": "gancho"}.get(nome, nome)
		_bracos(golpe, acao, x, y, PRATA if id == "caio" else LUVA, pele)


func _gesto(id: String, nome: String, tronco: Vector2, fase: float, ritmo: float, pele: Color) -> void:
	var alvo := tronco + Vector2(14, 13)
	match nome:
		"fotografar": alvo.y -= 22 * fase
		"falar", "provocar": alvo += Vector2(12 * ritmo, -20 * ritmo)
		"cair": alvo += Vector2(-29, 11) if fase < 1.0 else Vector2(5, -17)
		"cansado": alvo += Vector2(-6, 15)
		"treinar_pneu":
			var centro := 44 + 5 * ritmo
			_linha(Vector2(44, -102), Vector2(centro, -66), 1, PRATA)
			_bola(centro, -49, 18, TINTA)
			_bola(centro, -49, 10, PRATA)
			_bola(centro, -49, 7, TINTA)
			alvo = Vector2(15 + 13 * ritmo, -49)
	for lado: int in [-1, 1]:
		var mao := alvo + Vector2(lado * 5, 0)
		_linha(tronco + Vector2(lado * 8, 4), mao, 3, pele)
		if id in ["tuta", "jaguar"]:
			_bola(mao.x, mao.y, 5, LUVA)
			if nome == "cair" and fase == 1.0:
				_caixa(mao.x, mao.y - 10, 3, 7, LUVA)
	if id == "livia":
		_caixa(alvo.x - 5, alvo.y - 4, 12, 9, TINTA)
		_caixa(alvo.x + 7, alvo.y - 3, 4, 7, PRATA)
		if nome == "fotografar" and fase == 1.0:
			_bola(alvo.x + 15, alvo.y - 5, 4, OURO)
