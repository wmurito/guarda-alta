extends VBoxContainer
## Mostra os eventos da padaria, um por página, antes de liberar o novo dia.

signal terminou

var _pendentes: Array[String]
var _eventos: Dictionary


func configurar(pendentes: Array[String], eventos: Dictionary) -> void:
	_pendentes = pendentes
	_eventos = eventos
	position = Vector2(20, 12)
	size = Vector2(600, 336)
	alignment = BoxContainer.ALIGNMENT_CENTER
	_mostrar_resumo()


func _mostrar_resumo() -> void:
	for filho in get_children():
		filho.hide()
		filho.queue_free()
	var loja := GameState.padaria
	_linha("Dia %d  •  Padaria da Vó Zilda" % GameState.p.dia, 16)
	_linha("Vendas de ontem R$ %d     •     Caixa R$ %d     •     Clientela %d" % [
		loja.vendas, loja.caixa, loja.clientela], 13)
	if not _pendentes.is_empty():
		var evento: Dictionary = _eventos[_pendentes.pop_front()]
		add_child(HSeparator.new())
		_linha(evento.titulo, 16)
		for fala in evento.falas:
			var nome := "Vó Zilda" if fala.quem == "vo_zilda" else String(fala.quem).capitalize()
			_linha("%s — %s" % [nome, fala.texto], 12)
	var continuar := Button.new()
	continuar.add_theme_font_size_override("font_size", 13)
	continuar.text = "Começar o dia" if _pendentes.is_empty() else "Próximo evento"
	continuar.pressed.connect(terminou.emit if _pendentes.is_empty() else _mostrar_resumo)
	add_child(continuar)
	continuar.grab_focus()


func _linha(texto: String, tamanho: int) -> void:
	var linha := Label.new()
	linha.add_theme_font_size_override("font_size", tamanho)
	linha.text = texto
	linha.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	if tamanho >= 16:
		linha.modulate = Color("#ffcf80")
	add_child(linha)
