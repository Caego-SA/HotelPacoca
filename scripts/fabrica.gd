class_name Fabrica
extends Node3D
## A fábrica, no fim do caminho da fazenda: três máquinas que fazem ração, biscoito e sachê com o que
## vem no carrinho. O jogador fica no caminho do meio, na ponta de cada esteira.

const COMECO := 52.6
const LIMITE := 63.4
## Onde se trabalha em cada máquina, e onde fica o balão.
const LUGARES := {"fazer_racao": Vector3(55.0, 0, 0.2), "fazer_biscoito": Vector3(58.1, 0, 0.2), "fazer_sache": Vector3(61.2, 0, 0.2)}
const CORES := {"fazer_racao": Color("e58a2b"), "fazer_biscoito": Color("c98f3c"), "fazer_sache": Color("d9548c")}
const NOMES := {"fazer_racao": "Ração", "fazer_biscoito": "Biscoito", "fazer_sache": "Sachê"}
## A esteira, em z: sai da máquina e termina perto do caminho.
const ESTEIRA_DE := -1.9
const ESTEIRA_ATE := 0.35
const NA_ESTEIRA := 4
const PAREDE := Color("e9e4da")
const TIJOLO := Color("b5624a")
const METAL := Color("b9c2c7")
const ESCURO := Color("4a4f55")
const MADEIRA := Color("b98d6b")

var lugares := {}
## A máquina que está trabalhando agora, ou "".
var fazendo := ""
## Em cada máquina, o que se move: {engrenagem, tampa, itens}.
var _maquinas := {}
## O que já ficou pronto hoje, nos paletes do outro lado do caminho: id -> nó.
var _prontos := {}
var _tempo := 0.0


func _ready() -> void:
	for id: String in LUGARES:
		var n := Node3D.new()
		n.position = LUGARES[id]
		add_child(n)
		lugares[id] = n
	var cenario := Node3D.new()
	add_child(cenario)
	_montar_chao(cenario)
	_montar_galpao(cenario)
	for id: String in LUGARES:
		_montar_maquina(cenario, id)
		_montar_palete(cenario, id)
	Formas.fundir(cenario)


## O que já foi feito hoje fica nos paletes.
func mostrar(feitos: Array) -> void:
	for id: String in _prontos:
		_prontos[id].visible = id in feitos


## Só a máquina em uso gira a engrenagem, bate a tampa e leva os produtos pela esteira.
func mover(dt: float) -> void:
	_tempo += dt
	for id: String in _maquinas:
		var m: Dictionary = _maquinas[id]
		var ligada := id == fazendo
		if ligada:
			m.engrenagem.rotate_object_local(Vector3.UP, dt * 3.5)
		m.tampa.position.y = 0.09 * absf(sin(_tempo * 9.0)) if ligada else 0.0
		for i in NA_ESTEIRA:
			var item: Node3D = m.itens[i]
			item.visible = ligada
			item.position.z = lerpf(ESTEIRA_DE, ESTEIRA_ATE - 0.15, fposmod(_tempo * 0.45 + float(i) / NA_ESTEIRA, 1.0))


# --- Cenário ---

func _montar_chao(pai: Node3D) -> void:
	var meio := (COMECO + LIMITE) / 2.0
	var largura := LIMITE - COMECO
	Formas.caixa(pai, Vector3(9.0, 0.1, 14.2), Vector3(59.6, -0.06, 0), Color("b9a68a"))
	Formas.piso(pai, "grama", Rect2(COMECO, -7.0, largura + 0.2, 14.0), 0.0, 4.0)
	Formas.caixa(pai, Vector3(largura, 0.03, 2.3), Vector3(meio, 0.012, Fazenda.PORTEIRA), Color("a9a7a2"))
	for i in 6:
		Formas.caixa(pai, Vector3(0.9, 0.03, 0.1), Vector3(53.6 + i * 1.8, 0.02, Fazenda.PORTEIRA), Color("ffc928"))
	Mapa.cerca(pai, Vector3(COMECO, 0, -7.1), Vector3(63.6, 0, -7.1))
	Mapa.cerca(pai, Vector3(COMECO, 0, 7.1), Vector3(63.6, 0, 7.1))
	Mapa.cerca(pai, Vector3(63.6, 0, -7.1), Vector3(63.6, 0, 7.1))
	Mapa.cerca(pai, Vector3(57, 0, 13.5), Vector3(68, 0, 13.5))
	Mapa.cerca(pai, Vector3(68, 0, -9), Vector3(68, 0, 13.5))
	for p: Vector3 in [Vector3(66.0, 0, -5.5), Vector3(65.8, 0, 1.0), Vector3(66.2, 0, 7.4), Vector3(59.0, 0, 10.6)]:
		Fazenda.macieira(pai, p)


## O galpão aparece sem teto, como o hotel, para as máquinas ficarem à vista.
func _montar_galpao(pai: Node3D) -> void:
	Formas.caixa(pai, Vector3(10.0, 0.04, 7.3), Vector3(58.1, 0.02, -2.95), Color("d3d0c8"))
	Formas.caixa(pai, Vector3(10.2, 2.5, 0.25), Vector3(58.1, 1.25, -6.7), PAREDE)
	Formas.caixa(pai, Vector3(10.4, 0.16, 0.4), Vector3(58.1, 2.56, -6.7), TIJOLO)
	Formas.caixa(pai, Vector3(10.0, 0.5, 0.06), Vector3(58.1, 0.27, -6.55), TIJOLO)
	for x: float in [53.0, 63.2]:
		Formas.caixa(pai, Vector3(0.2, 1.3, 7.0), Vector3(x, 0.65, -3.1), PAREDE)
		Formas.caixa(pai, Vector3(0.32, 0.12, 7.1), Vector3(x, 1.34, -3.1), TIJOLO)
	for x: float in [54.2, 62.0]:
		Formas.caixa(pai, Vector3(1.4, 0.8, 0.06), Vector3(x, 1.6, -6.55), Color("a8dcec"))
		Formas.caixa(pai, Vector3(0.07, 0.8, 0.08), Vector3(x, 1.6, -6.54), Color.WHITE)
		Formas.caixa(pai, Vector3(1.4, 0.07, 0.08), Vector3(x, 1.6, -6.54), Color.WHITE)
	_letreiro("Fábrica do Hotel Paçoca", Vector3(58.1, 1.65, -6.55))
	# O alto da parede costuma ficar atrás do painel de suprimentos, então o nome também vai no chão.
	_no_chao("Fábrica", Vector3(58.1, 0.05, 3.98), 72)
	# As chaminés, atrás da parede.
	for x: float in [56.4, 59.8]:
		Formas.cilindro(pai, 0.4, 0.3, 3.8, Vector3(x, 1.9, -7.3), TIJOLO)
		Formas.cilindro(pai, 0.36, 0.36, 0.2, Vector3(x, 3.7, -7.3), PAREDE)


func _letreiro(texto: String, posicao: Vector3) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 72
	l.pixel_size = 0.0055
	l.modulate = Mapa.MARROM
	l.outline_size = 0
	l.position = posicao
	add_child(l)


## O funil dos ingredientes, o corpo com a engrenagem e a esteira que traz o produto até o caminho.
func _montar_maquina(pai: Node3D, id: String) -> void:
	var x: float = LUGARES[id].x
	var cor: Color = CORES[id]
	Formas.caixa(pai, Vector3(2.0, 0.16, 1.9), Vector3(x, 0.1, -3.0), ESCURO)
	Formas.caixa(pai, Vector3(1.8, 1.15, 1.7), Vector3(x, 0.72, -3.0), cor)
	Formas.caixa(pai, Vector3(1.9, 0.12, 1.8), Vector3(x, 1.33, -3.0), PAREDE)
	Formas.caixa(pai, Vector3(0.9, 0.55, 0.1), Vector3(x, 0.72, -2.12), ESCURO)
	for i in 3:
		Formas.esfera(pai, 0.07, Vector3(x + 0.62, 1.05 - i * 0.2, -2.13), [Color("d6392f"), Color("ffc928"), Color("4f9d69")][i])
	# A esteira.
	var meio := (ESTEIRA_DE + ESTEIRA_ATE) / 2.0
	var longa := ESTEIRA_ATE - ESTEIRA_DE + 0.3
	Formas.caixa(pai, Vector3(0.8, 0.1, longa), Vector3(x, 0.45, meio), ESCURO)
	for lado: float in [-1.0, 1.0]:
		Formas.caixa(pai, Vector3(0.08, 0.16, longa), Vector3(x + lado * 0.43, 0.48, meio), METAL)
		for z: float in [-1.4, 0.25]:
			Formas.caixa(pai, Vector3(0.09, 0.42, 0.09), Vector3(x + lado * 0.38, 0.21, z), METAL)

	# O funil sobe e desce, com os ingredientes à mostra.
	var tampa := Node3D.new()
	add_child(tampa)
	Formas.cilindro(tampa, 0.3, 0.68, 0.6, Vector3(x - 0.3, 1.68, -3.1), METAL)
	Formas.cilindro(tampa, 0.6, 0.6, 0.05, Vector3(x - 0.3, 1.97, -3.1), cor.lightened(0.35))
	var ingredientes: Array = {"fazer_racao": [Color("ffcf3a"), Color("e9a765")], "fazer_biscoito": [Color("fbf7ee"), Color("fff3df")],
		"fazer_sache": [Color("b8322a"), Color("7fa3b8")]}[id]
	for i in 7:
		var g := TAU * i / 7.0
		Formas.esfera(tampa, 0.14, Vector3(x - 0.3 + cos(g) * 0.33, 2.03, -3.1 + sin(g) * 0.33), ingredientes[i % 2])
	Formas.fundir(tampa)

	# A engrenagem fica deitada em cima, de onde a câmera a vê.
	var engrenagem := Node3D.new()
	engrenagem.position = Vector3(x + 0.6, 1.44, -2.75)
	add_child(engrenagem)
	Formas.cilindro(engrenagem, 0.26, 0.26, 0.1, Vector3.ZERO, ESCURO)
	for i in 8:
		var dente := Formas.caixa(engrenagem, Vector3(0.1, 0.1, 0.12), Vector3(0, 0, 0.29).rotated(Vector3.UP, TAU * i / 8.0), ESCURO)
		dente.rotation.y = TAU * i / 8.0
	Formas.cilindro(engrenagem, 0.09, 0.09, 0.14, Vector3.ZERO, Color("ffc928"))
	Formas.fundir(engrenagem)

	var itens: Array[Node3D] = []
	for i in NA_ESTEIRA:
		var item := Node3D.new()
		item.position = Vector3(x, 0.5, ESTEIRA_DE)
		item.visible = false
		add_child(item)
		_produto(item, id, Vector3.ZERO)
		Formas.fundir(item)
		itens.append(item)
	_maquinas[id] = {"engrenagem": engrenagem, "tampa": tampa, "itens": itens}
	_no_chao(NOMES[id], Vector3(x, 0.05, 1.05), 56)


func _no_chao(texto: String, posicao: Vector3, tamanho: int) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = tamanho
	l.pixel_size = 0.007
	l.modulate = Mapa.MARROM
	l.outline_size = 0
	l.rotation_degrees.x = -90
	l.position = posicao
	add_child(l)


## Um saco de ração, um biscoito em forma de osso ou um sachê, deitado para ser visto de cima.
func _produto(pai: Node3D, id: String, p: Vector3) -> void:
	match id:
		"fazer_racao":
			Formas.caixa(pai, Vector3(0.42, 0.18, 0.34), p + Vector3(0, 0.09, 0), CORES[id])
			Formas.caixa(pai, Vector3(0.24, 0.02, 0.2), p + Vector3(0, 0.19, 0), Color("fff6e6"))
			Formas.caixa(pai, Vector3(0.44, 0.06, 0.06), p + Vector3(0, 0.09, -0.19), CORES[id].darkened(0.2))
		"fazer_biscoito":
			var massa := Color("e2ad62")
			Formas.caixa(pai, Vector3(0.3, 0.09, 0.13), p + Vector3(0, 0.05, 0), massa)
			for x: float in [-0.17, 0.17]:
				for z: float in [-0.07, 0.07]:
					Formas.cilindro(pai, 0.09, 0.09, 0.1, p + Vector3(x, 0.05, z), massa)
		"fazer_sache":
			Formas.caixa(pai, Vector3(0.3, 0.08, 0.4), p + Vector3(0, 0.05, 0), CORES[id])
			for z: float in [-0.21, 0.21]:
				Formas.caixa(pai, Vector3(0.32, 0.04, 0.05), p + Vector3(0, 0.05, z), METAL)
			Formas.cilindro(pai, 0.1, 0.1, 0.02, p + Vector3(0, 0.1, 0), Color("fff6e6"))


## O palete de cada produto, do outro lado do caminho, que enche quando a máquina termina.
func _montar_palete(pai: Node3D, id: String) -> void:
	var c := Vector3(LUGARES[id].x, 0, 5.1)
	for i in 5:
		Formas.caixa(pai, Vector3(2.1, 0.07, 0.24), c + Vector3(0, 0.15, -0.6 + i * 0.3), MADEIRA)
	for x: float in [-0.9, 0.0, 0.9]:
		Formas.caixa(pai, Vector3(0.14, 0.12, 1.45), c + Vector3(x, 0.06, 0), MADEIRA.darkened(0.15))
	var n := Node3D.new()
	n.visible = false
	add_child(n)
	for i in 6:
		_produto(n, id, c + Vector3(-0.65 + 0.65 * (i % 3), 0.19, -0.3 + 0.6 * floorf(i / 3.0)))
	for i in 2:
		_produto(n, id, c + Vector3(-0.33 + 0.65 * i, 0.19 + (0.18 if id == "fazer_racao" else 0.1), 0.0))
	Formas.fundir(n)
	_prontos[id] = n
