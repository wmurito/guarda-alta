class_name MinigameCombo
extends Control
## Minigame de combo (saco de pancada, balcão): aperte a seta pedida antes do tempo acabar.

signal finished(score: float)

const ACOES: Array[String] = ["ui_left", "ui_up", "ui_right"]
const NOMES := {"ui_left": "<-  JAB", "ui_up": "^  DIRETO", "ui_right": "->  GANCHO"}

var golpes: int = 8
var janela: float = 1.4
var titulo: String = "Combo"

var _atual: String = ""
var _tempo: float = 0.0
var _feitos: int = 0
var _pontos: float = 0.0
var _aviso: String = "Use as setas"
var _ativo: bool = true
var _rng := RandomNumberGenerator.new()


func configurar(cfg: Dictionary, nome: String) -> void:
	golpes = int(cfg.get("golpes", golpes))
	janela = float(cfg.get("janela", janela))
	titulo = nome


func _ready() -> void:
	_rng.randomize()
	_proximo()


func _proximo() -> void:
	_atual = ACOES[_rng.randi_range(0, ACOES.size() - 1)]
	_tempo = janela


func _process(delta: float) -> void:
	if not _ativo:
		return
	_tempo -= delta
	if _tempo <= 0.0:
		registrar(0.0, "Lento!")
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if not _ativo:
		return
	for acao in ACOES:
		if event.is_action_pressed(acao):
			get_viewport().set_input_as_handled()
			if acao == _atual:
				registrar(0.5 + 0.5 * clampf(_tempo / janela, 0.0, 1.0), "Boa!")
			else:
				registrar(0.0, "Errou!")
			return


## Registra o resultado de um golpe. Público para permitir testes.
func registrar(valor: float, aviso: String) -> void:
	_pontos += valor
	_aviso = aviso
	_feitos += 1
	if _feitos >= golpes:
		_ativo = false
		finished.emit(_pontos / float(golpes))
	else:
		_proximo()


func _draw() -> void:
	var fonte := ThemeDB.fallback_font
	var x0 := size.x * 0.15
	var y := size.y * 0.5
	draw_string(fonte, Vector2(x0, y - 60), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	draw_string(fonte, Vector2(x0, y - 35), "%s   (%d/%d)" % [_aviso, _feitos, golpes], HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	if _ativo:
		draw_string(fonte, Vector2(x0, y + 10), NOMES[_atual], HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
		var largura := size.x * 0.7 * clampf(_tempo / janela, 0.0, 1.0)
		draw_rect(Rect2(x0, y + 30, largura, 8), Color(0.9, 0.45, 0.3))
