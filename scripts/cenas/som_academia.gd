extends Node
## As camadas começam juntas. Só o volume da segunda muda durante o treino.

const QUADROS := {
	"andar": [0, 4], "andar_luvas": [0, 4], "pneu": [4],
	"corda": [2], "sparring": [2, 4]
}
const EFEITOS := {
	"andar": "passo", "andar_luvas": "passo", "pneu": "marreta",
	"corda": "corda", "sparring": "luva"
}

var _cfg: Dictionary
var _atores: Dictionary
var _fontes := {}
var _sons := {}
var _camada: AudioStreamPlayer
var _treino := ""


func configurar(cfg: Dictionary, atores: Dictionary) -> void:
	_cfg = cfg
	_atores = atores
	for nome: String in cfg.barras:
		var indice := AudioServer.get_bus_index(nome)
		if indice < 0:
			AudioServer.add_bus()
			indice = AudioServer.bus_count - 1
			AudioServer.set_bus_name(indice, nome)
		AudioServer.set_bus_volume_db(indice, cfg.barras[nome])
	for nome in ["fraco", "bom", "perfeito", "luva", "sino", "marreta", "uff", "passo", "corda", "clique"]:
		_sons[nome] = _criar(nome, "Efeitos")
	_criar("estrela", "Musica")
	_camada = _criar("treino", "Musica")
	_camada.volume_db = _cfg.silencio
	for nome in cfg.fontes:
		_fontes[nome] = _criar(nome, "Ambiente")
	for id in atores:
		atores[id].frame_changed.connect(_quadro.bind(id))
	_atenuar()


func _criar(nome: String, barra: String) -> AudioStreamPlayer:
	var canal := AudioStreamPlayer.new()
	var onda := load("res://assets/sons/%s.wav" % nome) as AudioStreamWAV
	if barra != "Efeitos":
		onda.loop_mode = AudioStreamWAV.LOOP_FORWARD
		onda.loop_end = roundi(onda.get_length() * onda.mix_rate)
		canal.autoplay = true
	canal.stream = onda
	canal.bus = barra
	canal.max_polyphony = 4
	add_child(canal)
	return canal


func tocar(nome: String) -> void:
	if is_inside_tree() and get_parent().is_visible_in_tree():
		_sons[nome].play()


func treinar(id: String) -> void:
	if id == "sparring":
		tocar("sino")
	_treino = id


func _quadro(id: String) -> void:
	var ator: AnimatedSprite2D = _atores[id]
	var anim := String(ator.animation)
	if not ator.visible or not QUADROS.has(anim) or not ator.frame in QUADROS[anim]:
		return
	if anim == "sparring" and (_treino == "sparring" or ator.position.y > get_parent().frente.z_index):
		return
	tocar(EFEITOS[anim])


func _atenuar() -> void:
	var davi: Vector2 = _atores.davi.position
	for nome in _fontes:
		var dados: Array = _cfg.fontes[nome]
		var origem := Vector2(dados[0], dados[1])
		var distancia := origem.distance_to(davi) / float(_cfg.alcance)
		_fontes[nome].volume_db = linear_to_db(1 / (1 + distancia * distancia))


func _process(delta: float) -> void:
	var ativo: bool = get_parent().is_visible_in_tree()
	for canal: AudioStreamPlayer in get_children():
		if canal.stream_paused == ativo:
			canal.stream_paused = not ativo
	if not ativo:
		return
	_atenuar()
	var alvo := 0.0 if _treino != "" else float(_cfg.silencio)
	_camada.volume_db = move_toward(_camada.volume_db, alvo, delta * _cfg.rampa_db)

