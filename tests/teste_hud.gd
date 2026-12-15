extends RefCounted

const Necessidades := preload("res://scripts/core/necessidades.gd")


func executar(balance: Dictionary, checar: Callable) -> void:
	var textos: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/interface_locais.json"))
	var falas: Dictionary = textos.hud.avisos
	var p := Progressao.new(balance)
	p.energia = balance.cansaco.energia_baixa
	p.fome = balance.hud.fome_alta
	p.moral = balance.hud.animo_baixo
	var limite := p.valores_hud()
	for id in Necessidades.BARRAS:
		checar.call(not Necessidades.alerta(id, limite[id], balance), "sem alerta no limite de " + id)
	var normal := p.multiplicador("A", true)
	p.fome += 1
	var faminto := p.valores_hud()
	checar.call(Necessidades.avisos(limite, faminto, balance, falas) == falas.fome, "alerta de fome alta")
	checar.call(is_equal_approx(p.multiplicador("A", true), normal * balance.hud.multiplicador_fome_alta),
		"fome reduz o ganho acima do limite")
	p.energia -= 1
	p.moral -= 1
	var cansado := p.valores_hud()
	checar.call(Necessidades.alerta("moral", p.moral, balance), "ânimo baixo muda a cor")
	checar.call(Necessidades.avisos(faminto, cansado, balance, falas) == falas.energia, "só avisa a nova condição")
	var ambas := Necessidades.avisos(limite, cansado, balance, falas)
	checar.call(falas.fome in ambas and falas.energia in ambas, "dois limites na mesma atividade")
	checar.call(Necessidades.avisos(cansado, cansado, balance, falas).is_empty(), "não repete o balão a cada quadro")
	checar.call(Necessidades.avisos(cansado, limite, balance, falas).is_empty(), "sem alerta na recuperação")
	p.reiniciar()
	p.energia = 99
	p.fome = 8
	var lanche := p.aplicar_atividade("lanche")
	checar.call(lanche.variacoes.energia == 1 and lanche.variacoes.fome == -8,
		"números mostram a mudança real nos extremos das barras")
	checar.call(not lanche.variacoes.has("forca") and lanche.variacoes.dinheiro == balance.atividades.lanche.dinheiro,
		"omite valores estáveis e mostra gasto do lanche")
	var outro := Progressao.new(balance)
	p.reiniciar()
	outro.fome = balance.hud.fome_alta + 1
	var base := p.aplicar_atividade("sovar_massa")
	var reduzido := outro.aplicar_atividade("sovar_massa")
	checar.call(is_equal_approx(reduzido.variacoes.forca, base.ganhos.forca * balance.hud.multiplicador_fome_alta)
		and reduzido.dinheiro < base.dinheiro, "fome reduz atributos e remuneração do trabalho")
	checar.call(outro.aplicar_atividade("lanche").dinheiro == balance.atividades.lanche.dinheiro,
		"fome não dá desconto no lanche")
