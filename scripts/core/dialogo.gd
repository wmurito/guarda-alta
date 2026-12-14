extends RefCounted
## Percorre uma cena usando as marcas compartilhadas com a progressão.

var _falas: Array
var _fim: Dictionary
var _marcas: Dictionary
var _indice := 0


func _init(cena: Dictionary, marcas: Dictionary) -> void:
	_falas = cena.falas
	_fim = cena.get("fim", {})
	_marcas = marcas
	_procurar_fala()


func terminou() -> bool:
	return _indice >= _falas.size()


func atual() -> Dictionary:
	return {} if terminou() else _falas[_indice]


func avancar(opcao: int = -1) -> bool:
	if terminou():
		return false
	var escolhas: Array = atual().get("escolhas", [])
	if not escolhas.is_empty():
		if opcao < 0 or opcao >= escolhas.size():
			return false
		_gravar(escolhas[opcao])
	elif opcao != -1:
		return false
	_indice += 1
	_procurar_fala()
	return true


func _procurar_fala() -> void:
	while not terminou():
		var condicao: Dictionary = atual().get("se", {})
		if condicao.is_empty():
			return
		if _marcas.has(condicao.marca) and _marcas[condicao.marca] == condicao.valor:
			return
		_indice += 1
	_gravar(_fim)


func _gravar(dados: Dictionary) -> void:
	if dados.has("marca"):
		_marcas[dados.marca] = dados.valor
	_marcas.merge(dados.get("extras", {}), true)
