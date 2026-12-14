extends Node
## Autoload GameState: carrega o balance.json, guarda a Progressao e salva/carrega o jogo.

signal estado_mudou

const CAMINHO_BALANCE := "res://data/balance.json"
const CAMINHO_SAVE := "user://save.json"

var balance: Dictionary = {}
var p: Progressao


func _ready() -> void:
	balance = carregar_json(CAMINHO_BALANCE)
	p = Progressao.new(balance)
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
	estado_mudou.emit()
	return resumo


func virar_dia() -> void:
	p.virar_dia()
	salvar_jogo()
	estado_mudou.emit()


func salvar_jogo() -> void:
	var arquivo := FileAccess.open(CAMINHO_SAVE, FileAccess.WRITE)
	if arquivo:
		arquivo.store_string(JSON.stringify(p.para_dicionario(), "  "))


func carregar_jogo() -> void:
	if not FileAccess.file_exists(CAMINHO_SAVE):
		return
	var dados := carregar_json(CAMINHO_SAVE)
	if not dados.is_empty():
		p.carregar_dicionario(dados)


func novo_jogo() -> void:
	p.reiniciar()
	salvar_jogo()
	estado_mudou.emit()
