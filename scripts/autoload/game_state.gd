extends Node
## Autoload GameState: carrega o balance.json, guarda a Progressao e salva/carrega o jogo.

signal estado_mudou

const CAMINHO_BALANCE := "res://data/balance.json"
const CAMINHO_SAVE := "user://save.json"
const Padaria := preload("res://scripts/core/padaria.gd")

var balance: Dictionary = {}
var p: Progressao
var padaria: Padaria


func _ready() -> void:
	balance = carregar_json(CAMINHO_BALANCE)
	p = Progressao.new(balance)
	padaria = Padaria.new(balance.padaria)
	carregar_jogo()


static func carregar_json(caminho: String) -> Dictionary:
	var arquivo := FileAccess.open(caminho, FileAccess.READ)
	if arquivo == null:
		push_error("Não foi possível abrir %s" % caminho)
		return {}
	var dados: Variant = JSON.parse_string(arquivo.get_as_text())
	if typeof(dados) != TYPE_DICTIONARY:
		push_error("JSON inválido em %s" % caminho)
		return {}
	return dados


func aplicar_atividade(id: String, score: float = 0.5) -> Dictionary:
	var resumo := p.aplicar_atividade(id, score)
	if resumo.is_empty():
		return {}
	padaria.registrar(id, resumo.nota)
	estado_mudou.emit()
	return resumo


func virar_dia() -> Array[String]:
	var eventos := padaria.fechar_dia()
	p.virar_dia()
	salvar_jogo()
	estado_mudou.emit()
	return eventos


func salvar_jogo() -> void:
	var arquivo := FileAccess.open(CAMINHO_SAVE, FileAccess.WRITE)
	if arquivo:
		var dados := p.para_dicionario()
		dados.padaria = padaria.para_dicionario()
		arquivo.store_string(JSON.stringify(dados, "  "))


func carregar_jogo() -> void:
	if not FileAccess.file_exists(CAMINHO_SAVE):
		return
	var dados := carregar_json(CAMINHO_SAVE)
	if not dados.is_empty():
		p.carregar_dicionario(dados)
		padaria = Padaria.new(balance.padaria, dados.get("padaria", {}))


func novo_jogo() -> void:
	p.reiniciar()
	padaria = Padaria.new(balance.padaria)
	salvar_jogo()
	estado_mudou.emit()
