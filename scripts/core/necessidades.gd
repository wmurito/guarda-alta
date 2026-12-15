extends RefCounted
## As barras, os avisos e os multiplicadores usam os mesmos limites.

const BARRAS := ["fome", "energia", "moral"]


static func alerta(id: String, valor: float, balance: Dictionary) -> bool:
	match id:
		"fome": return valor > balance.hud.fome_alta
		"energia": return valor < balance.cansaco.energia_baixa
		"moral": return valor < balance.hud.animo_baixo
	return false


static func avisos(antes: Dictionary, depois: Dictionary, balance: Dictionary, falas: Dictionary) -> String:
	var mensagens: Array[String] = []
	for id in falas:
		if alerta(id, depois[id], balance) and not alerta(id, antes[id], balance):
			mensagens.append(falas[id])
	return " ".join(mensagens)


## Calcula o que de fato mudou, inclusive quando a barra bate em zero ou cem.
static func variacoes(antes: Dictionary, depois: Dictionary) -> Dictionary:
	var mudancas := {}
	for id in depois:
		var diferenca := float(depois[id]) - float(antes[id])
		if not is_zero_approx(diferenca):
			mudancas[id] = diferenca
	return mudancas
