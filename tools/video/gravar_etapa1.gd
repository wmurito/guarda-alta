extends Node
## Roteiro do vídeo da Etapa 1: academia às 19h, elenco andando, conversa com o Marcão e treino no saco.
## Uso: ver tools/video/LEIAME.md. Devolve o save do jogador como estava ao sair.
## Com `roteiro` desligado (Inspetor), só prepara a academia e deixa o jogador jogar.

@export var roteiro := true

var _main: Node
var _t := 0.0
var _passo := 0
var _ultimo_tempo := 0.0
var _save_original: Variant = null


func _ready() -> void:
	if roteiro:
		# A janela ignora o mouse e o teclado reais; só o roteiro joga.
		get_window().mouse_passthrough = true
		get_window().unfocusable = true
		# As conversas salvam o jogo; guarda o save do jogador para devolver no fim.
		if FileAccess.file_exists(GameState.CAMINHO_SAVE):
			_save_original = FileAccess.get_file_as_string(GameState.CAMINHO_SAVE)
	else:
		set_process(false)
		set_process_input(false)
	GameState.p.reiniciar()
	GameState.p.marcas = {"aceitou_cida": true, "viu_c5": true}
	GameState.p.minuto = 19 * 60 + 2
	GameState.p.local_atual = "academia"
	_main = load("res://scenes/main.tscn").instantiate()
	add_child(_main)


func _exit_tree() -> void:
	if not roteiro:
		return
	if _save_original == null:
		DirAccess.remove_absolute(ProjectSettings.globalize_path(GameState.CAMINHO_SAVE))
	else:
		FileAccess.open(GameState.CAMINHO_SAVE, FileAccess.WRITE).store_string(_save_original)


func _input(evento: InputEvent) -> void:
	# Controle ou mouse ligados no PC não podem interferir na gravação.
	if not evento is InputEventAction:
		get_viewport().set_input_as_handled()


func _ponto(id: String) -> Dictionary:
	for ponto in _main._local.modelo.pontos:
		if ponto.id == id:
			return ponto
	return {}


func _apertar(acao: String) -> void:
	for pressionado in [true, false]:
		var evento := InputEventAction.new()
		evento.action = acao
		evento.pressed = pressionado
		Input.parse_input_event(evento)


func _process(delta: float) -> void:
	_t += delta
	if _main._local.id_local != "academia":
		_main._local.abrir("academia", true)
	match _passo:
		0:
			if _t > 7.0:
				var marcao: Node2D = _main._local.atores.marcao
				_main._local._destino(_main._local.modelo.escolher(marcao.position - Vector2(0, 30)))
				_passo = 1
		1:
			if _main._dialogo != null:
				_ultimo_tempo = _t
				_passo = 2
		2:
			if _main._dialogo == null:
				_passo = 3
				_ultimo_tempo = _t
			elif _t - _ultimo_tempo > 2.4:
				_ultimo_tempo = _t
				_apertar("ui_accept")
		3:
			if _t - _ultimo_tempo > 1.0:
				_main._local._destino(_ponto("saco"))
				_passo = 4
		4:
			var cena: Control = _main._treino
			if cena == null or not ("treino" in cena):
				return
			var treino = cena.treino
			if treino.terminou() or treino.resultado != "":
				return
			var meio: float = treino.intervalo / 2.0
			if treino.tempo >= meio - 0.01 and treino.tempo < meio + delta:
				var pedido: String = treino.pedido()
				var acao := "ui_accept"
				for tecla in cena.TECLAS:
					if cena.TECLAS[tecla] == pedido:
						acao = tecla
				_apertar(acao)
