class_name MinigameRitmo
extends Control
## Minigame de ritmo (sovar massa, pular corda): aperte ESPAÇO quando o marcador passar na zona.

signal finished(score: float)

var batidas: int = 8
var velocidade: float = 1.4
var zona: float = 0.18
var titulo: String = "Ritmo"

var _pos: float = 0.0
var _dir: float = 1.0
var _feitas: int = 0
var _pontos: float = 0.0
var _aviso: String = "Aperte ESPAÇO na zona verde"
var _ativo: bool = true


func configurar(cfg: Dictionary, nome: String) -> void:
	batidas = int(cfg.get("batidas", batidas))
	velocidade = float(cfg.get("velocidade", velocidade))
	zona = float(cfg.get("zona", zona))
	titulo = nome


func _process(delta: float) -> void:
	if not _ativo:
		return
	_pos += _dir * velocidade * delta
	if _pos >= 1.0:
		_pos = 1.0
		_dir = -1.0
	elif _pos <= 0.0:
		_pos = 0.0
		_dir = 1.0
	queue_redraw()


func _unhandled_input(event: InputEvent) -> void:
	if _ativo and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		bater()


## Registra uma batida na posição atual. Público para permitir testes.
func bater() -> void:
	var distancia := absf(_pos - 0.5)
	var meia_zona := zona / 2.0
	var acerto := 0.0
	if distancia <= meia_zona:
		acerto = 1.0 - (distancia / meia_zona) * 0.5
		_aviso = "Perfeito!" if acerto >= 0.85 else "Boa!"
	else:
		_aviso = "Errou!"
	_pontos += acerto
	_feitas += 1
	if _feitas >= batidas:
		_ativo = false
		finished.emit(_pontos / float(batidas))


func _draw() -> void:
	var fonte := ThemeDB.fallback_font
	var largura := size.x * 0.7
	var x0 := (size.x - largura) / 2.0
	var y := size.y * 0.5
	draw_string(fonte, Vector2(x0, y - 60), titulo, HORIZONTAL_ALIGNMENT_LEFT, -1, 20)
	draw_string(fonte, Vector2(x0, y - 35), "%s   (%d/%d)" % [_aviso, _feitas, batidas], HORIZONTAL_ALIGNMENT_LEFT, -1, 14)
	draw_rect(Rect2(x0, y, largura, 20), Color(0.25, 0.22, 0.2))
	var zona_px := largura * zona
	draw_rect(Rect2(x0 + largura * 0.5 - zona_px / 2.0, y, zona_px, 20), Color(0.3, 0.7, 0.35))
	draw_rect(Rect2(x0 + largura * _pos - 3, y - 6, 6, 32), Color(0.95, 0.85, 0.4))
