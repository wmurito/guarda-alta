extends RefCounted

var _ultima := {}


func escolher(id: String, blocos: Array, marcas: Dictionary) -> String:
	for i in range(blocos.size() - 1, -1, -1):
		var bloco: Dictionary = blocos[i]
		if bloco.has("requer") and not marcas.get(bloco.requer, false):
			continue
		var cenas: Array = bloco.cenas
		if cenas.is_empty():
			continue
		var indice := cenas.find(_ultima.get(id, ""))
		_ultima[id] = cenas[(indice + 1) % cenas.size()]
		return _ultima[id]
	return ""

