extends RefCounted

var angulo := 0.0
var _velocidade := 0.0
var _cfg: Dictionary


func _init(cfg: Dictionary) -> void:
	_cfg = cfg


func golpear(nota: String) -> void:
	_velocidade += _cfg.impulso.get(nota, 0.0)


func avancar(delta: float) -> void:
	var w: float = _cfg.frequencia * TAU
	var k: float = _cfg.amortecimento
	var seno := sin(w * delta)
	var cosseno := cos(w * delta)
	var b := (_velocidade + k * angulo) / w
	var escala := exp(-k * delta)
	var derivada := w * (b * cosseno - angulo * seno)
	angulo = escala * (angulo * cosseno + b * seno)
	_velocidade = escala * derivada - k * angulo

