class_name Fazenda
extends Node3D
## A fazenda a leste do terreno: os animais, as plantações, o lago, o açougue, o moinho e a distribuição.
## O jogador anda pelo caminho do meio e alcança cada lugar por cima da cerca.

## A cerca que separa a fazenda do terreno, com a porteira no fim do parque.
const CERCA := 21.55
const PORTEIRA := 2.5
const VAO := 1.8
const LIMITE := 52.4
const CAMINHO := Rect2(21.6, 1.0, 30.8, 3.0)
## Para onde a pessoa se vira ao colher, e onde fica o balão.
const LUGARES := {
	"ovos": Vector3(24.1, 0, 0.2), "leite": Vector3(28.9, 0, 0.2), "la": Vector3(33.3, 0, 0.2),
	"colheita": Vector3(24.5, 0, 4.9), "trufas": Vector3(30.0, 0, 4.9),
	"carne_boi": Vector3(37.1, 0, 0.2), "frango": Vector3(38.75, 0, 0.2), "carne_porco": Vector3(40.4, 0, 0.2),
	"peixe": Vector3(38.8, 0, 4.9), "milho": Vector3(44.4, 0, 0.2), "trigo": Vector3(44.6, 0, 4.9),
}
## Onde se mói o trigo e onde se entrega a carga.
const TRABALHOS := {"moer": Vector3(49.9, 0, 0.2), "entregar": Vector3(49.9, 0, 4.9)}
## Quantas caixas cabem na plataforma da distribuição.
const CAIXAS := 10
const CORES_CAIXAS := [Color("fff3df"), Color("ef7d2d"), Color("8cc26a"), Color("d9534a"), Color("f2c14e"), Color("7fb8d0")]
const ALCANCE := 2.3
## Por onde cada bicho passeia, a que velocidade, quantos são, a que distância ficam
## uns dos outros e quanto a cabeça desce para comer, em graus.
const BICHOS := {
	"galinha": {"area": Rect2(22.5, -2.0, 3.4, 2.0), "passo": 0.7, "quantos": 4, "folga": 0.6, "come": 55.0},
	"vaca": {"area": Rect2(27.9, -5.4, 2.0, 5.0), "passo": 0.35, "quantos": 2, "folga": 1.6, "come": 42.0},
	"ovelha": {"area": Rect2(32.2, -5.6, 2.2, 5.2), "passo": 0.45, "quantos": 3, "folga": 1.15, "come": 45.0},
	"porco": {"area": Rect2(28.8, 5.0, 2.8, 1.4), "passo": 0.5, "quantos": 2, "folga": 1.2, "come": 25.0},
	"peixe": {"area": Rect2(37.0, 5.6, 3.6, 0.9), "passo": 0.6, "quantos": 4, "folga": 0.5, "come": 0.0},
}
const MADEIRA := Color("9a7358")
const BRANCO := Color("fbf7ee")
const PRETO := Color("2b2523")
const ROSA := Color("f0a6a0")
const VERMELHO := Color("c23b2c")
const METAL := Color("b9c2c7")
const FOLHA := Color("4d9a58")
const PALHA := Color("e6c25a")

## Os lugares em que se colhe, se mói ou se entrega: id -> nó.
var lugares := {}
var dormindo := false
## Com o moinho trabalhando, as pás giram mais depressa.
var moendo := false
## O que some de cada lugar depois da colheita: id -> nós.
var _prontos := {}
## {no, cabeca, pernas, area, passo, folga, come, alvo, espera, tempo}
var _bichos: Array[Dictionary] = []
var _pas: Node3D
var _entregas: Array[Node3D] = []
var _carrinho: Node3D
var _volumes: Array[Node3D] = []
## O fim da fazenda até a fábrica ser comprada: a cerca, as árvores e a placa de venda.
var _beira: Node3D
## Um sorteio à parte, para os animais não mudarem os outros sorteios do jogo.
var _sorteio := RandomNumberGenerator.new()


func _ready() -> void:
	_sorteio.seed = 21
	for id: String in LUGARES:
		var n := Node3D.new()
		n.position = LUGARES[id]
		add_child(n)
		lugares[id] = n
		_prontos[id] = []
	for id: String in TRABALHOS:
		var n := Node3D.new()
		n.position = TRABALHOS[id]
		add_child(n)
		lugares[id] = n
	var cenario := Node3D.new()
	add_child(cenario)
	_beira = Node3D.new()
	add_child(_beira)
	_montar_beira()
	_montar_chao(cenario)
	_montar_celeiro(cenario)
	_montar_cercados(cenario)
	_montar_horta(cenario)
	_montar_trator(cenario)
	_montar_acougue(cenario)
	_montar_lago(cenario)
	_montar_plantacoes(cenario)
	_montar_moinho(cenario)
	_montar_distribuicao(cenario)
	_montar_carrinho()
	Formas.fundir(cenario)
	_montar_produtos()
	for tipo: String in BICHOS:
		for i in BICHOS[tipo].quantos:
			_criar_bicho(tipo, i)


## Mostra o que ainda está pronto: o que já foi colhido só volta no dia seguinte.
func mostrar(colhidos: Array) -> void:
	for id: String in _prontos:
		for n: Node3D in _prontos[id]:
			n.visible = not id in colhidos


## Quantas caixas já estão na plataforma. A última carga pode não caber, mas foi entregue.
func mostrar_entregues(quantos: int) -> void:
	for i in _entregas.size():
		_entregas[i].visible = i < quantos


## O carrinho vai na frente de quem o empurra, só dentro da fazenda.
func levar(quem: Node3D, volumes: int) -> void:
	_carrinho.visible = volumes > 0 and quem.position.x > CERCA
	if not _carrinho.visible:
		return
	_carrinho.rotation.y = quem.rotation.y
	_carrinho.position = quem.position + Vector3(0, 0, 0.95).rotated(Vector3.UP, quem.rotation.y)
	for i in _volumes.size():
		_volumes[i].visible = i < ceili(volumes / 2.0)


## Os animais passeiam, param para comer e dormem de noite; as pás do moinho não param.
func mover(dt: float) -> void:
	_pas.rotate_object_local(Vector3.BACK, dt * (4.0 if moendo else 0.7))
	for b in _bichos:
		b.tempo += dt
		var no: Node3D = b.no
		var falta := Vector2(b.alvo.x - no.position.x, b.alvo.y - no.position.z)
		var anda: bool = not dormindo and b.espera <= 0.0 and falta.length() > 0.08
		if anda:
			var vai: Vector2 = falta.normalized() * b.passo * dt
			no.position += Vector3(vai.x, 0, vai.y)
			no.rotation.y = lerp_angle(no.rotation.y, atan2(falta.x, falta.y), minf(1.0, dt * 3.0))
		elif b.espera > 0.0:
			b.espera -= dt
		else:
			b.espera = _sorteio.randf_range(2.0, 7.0)
			b.alvo = _ponto_livre(b)
		_afastar(b, dt)
		var balanco := sin(b.tempo * 8.0) * 24.0 if anda else 0.0
		b.pernas[0].rotation_degrees.x = balanco
		b.pernas[1].rotation_degrees.x = -balanco
		var desce: float = 0.0 if anda else b.come * (0.85 + 0.15 * sin(b.tempo * 5.0))
		if dormindo:
			desce = b.come * 0.5
		b.cabeca.rotation_degrees.x = lerpf(b.cabeca.rotation_degrees.x, desce, minf(1.0, dt * 3.0))


## Dois bichos não ficam um dentro do outro: quem está perto demais escorrega para o lado.
func _afastar(b: Dictionary, dt: float) -> void:
	var no: Node3D = b.no
	for c in _bichos:
		if c.no == no or c.area != b.area:
			continue
		var d: Vector3 = no.position - c.no.position
		if d.length() >= b.folga:
			continue
		var vai := d.normalized() if d.length() > 0.01 else Vector3.RIGHT
		no.position += vai * minf(0.6 * dt, b.folga - d.length())
		no.position.x = clampf(no.position.x, b.area.position.x, b.area.end.x)
		no.position.z = clampf(no.position.z, b.area.position.y, b.area.end.y)


## Um ponto do cercado longe dos outros da mesma espécie.
func _ponto_livre(b: Dictionary) -> Vector2:
	var melhor := Vector2.ZERO
	var longe := -1.0
	for i in 6:
		var p: Vector2 = b.area.position + b.area.size * Vector2(_sorteio.randf(), _sorteio.randf())
		var perto := 99.0
		for c in _bichos:
			if c.no != b.no and c.area == b.area:
				perto = minf(perto, minf(p.distance_to(c.alvo), p.distance_to(Vector2(c.no.position.x, c.no.position.z))))
		if perto > longe:
			longe = perto
			melhor = p
	return melhor


# --- Cenário ---

func _montar_chao(pai: Node3D) -> void:
	Formas.piso(pai, "grama", Rect2(CERCA, -7.0, 31.0, 14.0), 0.0, 4.0)
	Formas.caixa(pai, Vector3(31.0, 0.1, 14.2), Vector3(37.0, -0.06, 0), Color("b9a68a"))
	var terra := Color("d3ab78")
	Formas.caixa(pai, Vector3(CAMINHO.size.x + 0.4, 0.03, 2.3), Vector3(36.8, 0.01, PORTEIRA), terra)
	for x in range(22, 52, 2):
		Formas.caixa(pai, Vector3(0.8, 0.03, 0.1), Vector3(x + 0.3, 0.02, PORTEIRA - 0.6 + 0.4 * (x % 4)), terra.darkened(0.1))
	# A cerca em volta, com a porteira no lado do parque, e a do jardim, que cresce junto.
	Mapa.cerca(pai, Vector3(CERCA, 0, -7.1), Vector3(CERCA, 0, PORTEIRA - VAO / 2.0))
	Mapa.cerca(pai, Vector3(CERCA, 0, PORTEIRA + VAO / 2.0), Vector3(CERCA, 0, 7.1))
	Mapa.cerca(pai, Vector3(CERCA, 0, -7.1), Vector3(52.6, 0, -7.1))
	Mapa.cerca(pai, Vector3(CERCA, 0, 7.1), Vector3(52.6, 0, 7.1))
	Mapa.cerca(pai, Vector3(26, 0, 13.5), Vector3(57, 0, 13.5))
	# A porteira: dois mourões e a placa.
	for lado: float in [-1.0, 1.0]:
		Formas.caixa(pai, Vector3(0.26, 1.5, 0.26), Vector3(CERCA, 0.75, PORTEIRA + lado * (VAO / 2.0 + 0.1)), MADEIRA)
		Formas.caixa(pai, Vector3(0.36, 0.1, 0.36), Vector3(CERCA, 1.53, PORTEIRA + lado * (VAO / 2.0 + 0.1)), MADEIRA.darkened(0.2))
	for p: Vector3 in [Vector3(41.5, 0, 10.6), Vector3(49.0, 0, 10.8), Vector3(24.0, 0, 10.6), Vector3(33.0, 0, 10.8)]:
		macieira(pai, p)


static func macieira(pai: Node3D, p: Vector3) -> void:
	Formas.cilindro(pai, 0.2, 0.13, 1.4, p + Vector3(0, 0.6, 0), MADEIRA)
	Formas.esfera(pai, 1.0, p + Vector3(0, 2.0, 0), Color("7fb58a"))
	Formas.esfera(pai, 0.62, p + Vector3(0.6, 1.6, 0.3), Color("a5c77f"))
	# Maçãs, porque é um pomar.
	for i in 4:
		Formas.esfera(pai, 0.11, p + Vector3(-0.6 + i * 0.4, 2.1 + 0.25 * (i % 2), 0.82), VERMELHO)


func _montar_beira() -> void:
	Mapa.cerca(_beira, Vector3(52.6, 0, -7.1), Vector3(52.6, 0, 7.1))
	Mapa.cerca(_beira, Vector3(57, 0, -9), Vector3(57, 0, 13.5))
	for p: Vector3 in [Vector3(55.0, 0, -6.0), Vector3(55.4, 0, -0.6), Vector3(54.8, 0, 6.6)]:
		macieira(_beira, p)
	for x: float in [53.6, 55.2]:
		Formas.caixa(_beira, Vector3(0.12, 1.1, 0.12), Vector3(x, 0.45, 3.0), MADEIRA)
	Mapa.quadro("Fábrica\nà venda", Vector3(54.4, 1.25, 3.0), Vector2(2.2, 1.1), Color("d9548c"), _beira)
	Formas.fundir(_beira)


func mostrar_beira(visivel: bool) -> void:
	_beira.visible = visivel


## O celeiro vermelho, com a porta para o caminho, e o silo ao lado.
func _montar_celeiro(pai: Node3D) -> void:
	var c := Vector3(23.7, 0, -5.5)
	Formas.caixa(pai, Vector3(3.2, 1.9, 2.4), c + Vector3(0, 0.95, 0), VERMELHO)
	var empena := PrismMesh.new()
	empena.size = Vector3(3.2, 1.0, 2.4)
	Formas.peca(pai, empena, c + Vector3(0, 2.4, 0), VERMELHO)
	for lado: float in [-1.0, 1.0]:
		var agua := Formas.caixa(pai, Vector3(2.15, 0.12, 2.8), c + Vector3(lado * 0.88, 2.42, 0), Color("6e4a3c"))
		agua.rotation_degrees.z = -lado * 32
		Formas.caixa(pai, Vector3(0.12, 1.9, 0.12), c + Vector3(lado * 1.58, 0.95, 1.2), BRANCO)
	# A porta dupla, com o X branco, e a janela do palheiro.
	for lado: float in [-1.0, 1.0]:
		var folha := c + Vector3(lado * 0.46, 0.75, 1.23)
		Formas.caixa(pai, Vector3(0.88, 1.5, 0.06), folha, Color("a22f22"))
		for y: float in [-0.7, 0.7]:
			Formas.caixa(pai, Vector3(0.88, 0.09, 0.1), folha + Vector3(0, y, 0), BRANCO)
		for giro: float in [-33.0, 33.0]:
			Formas.caixa(pai, Vector3(0.08, 1.55, 0.09), folha, BRANCO).rotation_degrees.z = giro
	Formas.caixa(pai, Vector3(0.7, 0.6, 0.08), c + Vector3(0, 2.25, 1.2), BRANCO)
	Formas.caixa(pai, Vector3(0.52, 0.42, 0.1), c + Vector3(0, 2.25, 1.22), PALHA)
	Formas.cilindro(pai, 0.62, 0.62, 2.9, Vector3(26.0, 1.45, -5.7), METAL)
	for y: float in [0.7, 1.4, 2.1]:
		Formas.cilindro(pai, 0.65, 0.65, 0.07, Vector3(26.0, y, -5.7), METAL.darkened(0.2))
	Formas.esfera(pai, 0.64, Vector3(26.0, 2.9, -5.7), Color("7f93a0"), Vector3(1, 0.7, 1))


func _montar_cercados(pai: Node3D) -> void:
	# As galinhas, com o galinheiro no fundo e uma rampa.
	_cercado(pai, Rect2(22.0, -3.5, 4.4, 4.3))
	Formas.caixa(pai, Vector3(4.2, 0.02, 4.1), Vector3(24.2, 0.02, -1.35), Color("dcc08d"))
	var casa := Vector3(24.8, 0, -2.85)
	for x: float in [-0.6, 0.6]:
		for z: float in [-0.35, 0.35]:
			Formas.caixa(pai, Vector3(0.1, 0.4, 0.1), casa + Vector3(x, 0.2, z), MADEIRA)
	Formas.caixa(pai, Vector3(1.5, 0.8, 0.95), casa + Vector3(0, 0.75, 0), Color("e9b872"))
	Formas.caixa(pai, Vector3(0.36, 0.45, 0.05), casa + Vector3(-0.35, 0.62, 0.48), PRETO)
	Formas.caixa(pai, Vector3(0.4, 0.3, 0.05), casa + Vector3(0.35, 0.8, 0.48), Color("a8dcec"))
	Formas.caixa(pai, Vector3(1.8, 0.1, 1.3), casa + Vector3(0, 1.22, 0), Color("4f7ea8")).rotation_degrees.x = 14
	Formas.caixa(pai, Vector3(0.34, 0.05, 0.75), casa + Vector3(-0.35, 0.2, 0.8), MADEIRA).rotation_degrees.x = 32
	for i in 9:
		Formas.esfera(pai, 0.03, Vector3(23.0 + 0.23 * i, 0.04, -0.9 + 0.35 * (i % 3)), Color("f2c14e"))

	# As vacas e as ovelhas, cada pasto com o seu cocho.
	for pasto: Array in [[Rect2(27.0, -6.8, 3.9, 7.6), Color("3f8fd2")], [Rect2(31.4, -6.8, 3.9, 7.6), Color("9a6fc0")]]:
		var r: Rect2 = pasto[0]
		_cercado(pai, r)
		var cocho := Vector3(r.get_center().x, 0, r.position.y + 0.5)
		Formas.caixa(pai, Vector3(1.6, 0.34, 0.5), cocho + Vector3(0, 0.2, 0), pasto[1])
		Formas.caixa(pai, Vector3(1.4, 0.06, 0.34), cocho + Vector3(0, 0.36, 0), Color("a8dcec"))
		for i in 7:
			var p := Vector3(r.position.x + 0.5 + _sorteio.randf() * 2.9, 0, r.position.y + 1.2 + _sorteio.randf() * 5.4)
			for j in 3:
				Formas.caixa(pai, Vector3(0.05, 0.2, 0.05), p + Vector3(j * 0.08, 0.08, 0.04 * (j % 2)), FOLHA)

	# Os porcos, com a poça de lama.
	_cercado(pai, Rect2(27.8, 4.15, 4.4, 2.8))
	Formas.caixa(pai, Vector3(4.2, 0.02, 2.6), Vector3(30.0, 0.02, 5.55), Color("b98d5f"))
	var lama := Formas.cilindro(pai, 0.95, 0.95, 0.03, Vector3(30.4, 0.04, 5.8), Color("7a5236"))
	lama.scale = Vector3(1.4, 1, 0.8)
	Formas.caixa(pai, Vector3(0.42, 0.26, 1.1), Vector3(28.15, 0.15, 5.9), MADEIRA)
	Formas.caixa(pai, Vector3(0.3, 0.05, 0.95), Vector3(28.15, 0.28, 5.9), Color("e9b872"))

	for texto: Array in [["Galinheiro", 24.2, 1.45], ["Vacas", 28.9, 1.45], ["Ovelhas", 33.3, 1.45], ["Horta", 24.5, 3.55], ["Porcos", 30.0, 3.55],
			["Açougue", 38.75, 1.45], ["Milho", 44.4, 1.45], ["Moinho", 49.9, 1.45], ["Peixes", 38.8, 3.55], ["Trigo", 44.6, 3.55], ["Distribuição", 49.9, 3.55]]:
		var l := Label3D.new()
		l.text = texto[0]
		l.font_size = 56
		l.pixel_size = 0.007
		l.modulate = Mapa.MARROM
		l.outline_size = 0
		l.rotation_degrees.x = -90
		l.position = Vector3(texto[1], 0.05, texto[2])
		add_child(l)


## Cerca rústica de duas tábuas.
func _cercado(pai: Node3D, r: Rect2) -> void:
	var cantos := [Vector3(r.position.x, 0, r.position.y), Vector3(r.end.x, 0, r.position.y), Vector3(r.end.x, 0, r.end.y), Vector3(r.position.x, 0, r.end.y)]
	for i in 4:
		var de: Vector3 = cantos[i]
		var vai: Vector3 = cantos[(i + 1) % 4] - de
		for y: float in [0.24, 0.5]:
			Formas.caixa(pai, vai.abs() + Vector3(0.05, 0.09, 0.05), de + vai / 2.0 + Vector3(0, y, 0), MADEIRA.lightened(0.12))
		var quantos := roundi(vai.length() / 1.1)
		for j in quantos:
			Formas.caixa(pai, Vector3(0.12, 0.68, 0.12), de + vai * j / quantos + Vector3(0, 0.34, 0), MADEIRA)


## Os canteiros da horta e o espantalho. O que cresce neles fica em `_montar_produtos`.
func _montar_horta(pai: Node3D) -> void:
	_cercado(pai, Rect2(22.0, 4.15, 5.2, 2.8))
	Formas.caixa(pai, Vector3(5.0, 0.02, 2.6), Vector3(24.6, 0.02, 5.55), Color("a87b50"))
	for i in 3:
		Formas.caixa(pai, Vector3(4.6, 0.14, 0.5), Vector3(24.6, 0.06, 4.75 + i * 0.8), Color("7a5236"))
	var e := Vector3(26.75, 0, 5.2)
	Formas.caixa(pai, Vector3(0.08, 1.3, 0.08), e + Vector3(0, 0.65, 0), MADEIRA)
	Formas.caixa(pai, Vector3(1.0, 0.1, 0.1), e + Vector3(0, 1.0, 0), MADEIRA)
	Formas.caixa(pai, Vector3(0.44, 0.5, 0.24), e + Vector3(0, 0.88, 0), Color("3f8fd2"))
	for lado: float in [-1.0, 1.0]:
		Formas.caixa(pai, Vector3(0.28, 0.18, 0.2), e + Vector3(lado * 0.34, 1.0, 0), Color("3f8fd2"))
		Formas.esfera(pai, 0.09, e + Vector3(lado * 0.52, 1.0, 0), PALHA)
	Formas.esfera(pai, 0.19, e + Vector3(0, 1.32, 0), Color("f3dc9c"))
	Formas.cilindro(pai, 0.36, 0.34, 0.05, e + Vector3(0, 1.45, 0), PALHA)
	Formas.cilindro(pai, 0.2, 0.13, 0.22, e + Vector3(0, 1.56, 0), PALHA)


## Um trator verde e os fardos de feno, no canto da frente.
func _montar_trator(pai: Node3D) -> void:
	var t := Node3D.new()
	t.position = Vector3(33.7, 0, 5.3)
	t.rotation_degrees.y = -65
	pai.add_child(t)
	var verde := Color("3f8a4c")
	Formas.caixa(t, Vector3(0.6, 0.5, 1.1), Vector3(0, 0.68, 0.5), verde)
	Formas.caixa(t, Vector3(0.9, 0.3, 0.8), Vector3(0, 0.6, -0.4), verde)
	Formas.caixa(t, Vector3(0.62, 0.3, 0.05), Vector3(0, 0.7, 1.07), PALHA)
	Formas.caixa(t, Vector3(0.45, 0.12, 0.4), Vector3(0, 0.82, -0.45), PRETO)
	for x: float in [-0.4, 0.4]:
		for z: float in [-0.72, 0.02]:
			Formas.caixa(t, Vector3(0.06, 0.9, 0.06), Vector3(x, 1.2, z), PRETO)
	Formas.caixa(t, Vector3(1.0, 0.09, 1.0), Vector3(0, 1.68, -0.35), verde)
	Formas.cilindro(t, 0.05, 0.05, 0.6, Vector3(0.18, 1.2, 0.75), PRETO)
	for roda: Array in [[0.55, -0.45, 0.48, 0.24], [0.42, 0.75, 0.3, 0.18]]:
		for lado: float in [-1.0, 1.0]:
			var p := Vector3(lado * roda[0], roda[2], roda[1])
			Formas.cilindro(t, roda[2], roda[2], roda[3], p, PRETO).rotation_degrees.z = 90
			Formas.cilindro(t, roda[2] * 0.5, roda[2] * 0.5, roda[3] + 0.03, p, PALHA).rotation_degrees.z = 90
	for f: Array in [[Vector3(32.75, 0.4, 6.4), 90.0], [Vector3(35.0, 0.4, 4.7), 0.0], [Vector3(35.0, 0.4, 6.4), 0.0]]:
		var fardo := Formas.cilindro(pai, 0.4, 0.4, 0.7, f[0], PALHA)
		fardo.rotation_degrees = Vector3(90, f[1], 0)
		var miolo := Formas.cilindro(pai, 0.22, 0.22, 0.73, f[0], PALHA.darkened(0.15))
		miolo.rotation_degrees = Vector3(90, f[1], 0)


## O moinho da farinha, com as pás para o caminho.
func _montar_moinho(pai: Node3D) -> void:
	_cercado(pai, Rect2(47.4, -6.8, 4.9, 7.6))
	Formas.caixa(pai, Vector3(4.7, 0.02, 7.4), Vector3(49.85, 0.02, -3.0), Color("cdb48a"))
	var m := Vector3(49.9, 0, -3.4)
	Formas.cilindro(pai, 1.15, 0.72, 3.0, m + Vector3(0, 1.5, 0), BRANCO)
	Formas.cilindro(pai, 1.2, 1.15, 0.3, m + Vector3(0, 0.15, 0), METAL.darkened(0.15))
	Formas.cilindro(pai, 0.9, 0.05, 0.85, m + Vector3(0, 3.4, 0), Color("c4562f"))
	Formas.caixa(pai, Vector3(0.62, 1.05, 0.1), m + Vector3(0, 0.55, 1.1), MADEIRA)
	_pas = Node3D.new()
	_pas.position = m + Vector3(0, 2.7, 1.05)
	_pas.rotation_degrees.x = -12
	add_child(_pas)
	for i in 4:
		var pa := Node3D.new()
		pa.rotation_degrees.z = i * 90 + 20
		_pas.add_child(pa)
		Formas.caixa(pa, Vector3(0.08, 1.7, 0.06), Vector3(0, 0.85, 0), MADEIRA)
		Formas.caixa(pa, Vector3(0.42, 1.2, 0.03), Vector3(0.2, 1.05, 0.02), Color("f3dc9c"))
	Formas.esfera(_pas, 0.16, Vector3(0, 0, 0.05), MADEIRA)
	Formas.fundir(_pas)
	# As pedras de moer e os sacos de farinha, perto da cerca.
	Formas.cilindro(pai, 0.55, 0.55, 0.24, Vector3(49.9, 0.14, -0.35), METAL)
	Formas.cilindro(pai, 0.46, 0.46, 0.18, Vector3(49.9, 0.35, -0.35), METAL.darkened(0.12))
	Formas.cilindro(pai, 0.12, 0.12, 0.03, Vector3(49.9, 0.45, -0.35), PALHA)
	for p: Vector3 in [Vector3(51.2, 0, -0.5), Vector3(51.75, 0, -0.35), Vector3(51.45, 0, -1.0), Vector3(48.3, 0, -0.6)]:
		_saco(pai, p, BRANCO)


func _saco(pai: Node3D, p: Vector3, cor: Color) -> void:
	Formas.esfera(pai, 0.27, p + Vector3(0, 0.24, 0), cor, Vector3(1, 1.05, 0.85))
	Formas.cilindro(pai, 0.07, 0.13, 0.12, p + Vector3(0, 0.55, 0), cor.darkened(0.08))


## Um engradado de madeira com o que houver dentro na cor dada.
func _engradado(pai: Node3D, p: Vector3, cor: Color, tamanho := Vector3(0.5, 0.3, 0.42)) -> void:
	Formas.caixa(pai, tamanho, p + Vector3(0, tamanho.y / 2.0, 0), MADEIRA.lightened(0.2))
	Formas.caixa(pai, Vector3(tamanho.x - 0.08, 0.06, tamanho.z - 0.08), p + Vector3(0, tamanho.y, 0), cor)


## O açougue: as carnes já vêm prontas, em uma bancada para cada uma. Os animais da fazenda não saem dos cercados.
func _montar_acougue(pai: Node3D) -> void:
	Formas.caixa(pai, Vector3(5.2, 0.03, 7.6), Vector3(38.75, 0.015, -3.0), Color("dfe5e8"))
	var c := Vector3(38.75, 0, -4.4)
	Formas.caixa(pai, Vector3(4.6, 1.9, 3.2), c + Vector3(0, 0.95, 0), BRANCO)
	Formas.caixa(pai, Vector3(4.9, 0.16, 3.5), c + Vector3(0, 1.96, 0), Color("4f7ea8"))
	Formas.caixa(pai, Vector3(1.0, 1.4, 0.08), c + Vector3(-1.3, 0.7, 1.62), METAL)
	Formas.caixa(pai, Vector3(0.08, 0.4, 0.12), c + Vector3(-0.95, 0.75, 1.66), PRETO)
	Formas.caixa(pai, Vector3(1.9, 0.8, 0.08), c + Vector3(0.95, 1.05, 1.62), Color("a8dcec"))
	for i in 8:
		Formas.caixa(pai, Vector3(0.58, 0.07, 1.0), c + Vector3(-2.03 + i * 0.58, 1.62, 2.05), VERMELHO if i % 2 == 0 else BRANCO).rotation_degrees.x = 20
	for x: float in [37.1, 38.75, 40.4]:
		Formas.caixa(pai, Vector3(1.3, 0.62, 0.7), Vector3(x, 0.31, 0.0), Color("8fb6cc"))
		Formas.caixa(pai, Vector3(1.4, 0.07, 0.8), Vector3(x, 0.65, 0.0), BRANCO)


## O lago dos peixes, com um deque.
func _montar_lago(pai: Node3D) -> void:
	_cercado(pai, Rect2(36.2, 4.15, 5.2, 2.8))
	Formas.caixa(pai, Vector3(5.0, 0.04, 2.6), Vector3(38.8, 0.02, 5.55), Color("e0cc96"))
	Formas.caixa(pai, Vector3(4.6, 0.03, 2.1), Vector3(38.8, 0.04, 5.65), Color("5fb7d6"))
	Formas.caixa(pai, Vector3(3.9, 0.03, 1.5), Vector3(38.8, 0.045, 5.7), Color("469fc4"))
	Formas.caixa(pai, Vector3(0.9, 0.1, 1.3), Vector3(38.8, 0.16, 4.8), MADEIRA.lightened(0.15))
	for x: float in [38.42, 39.18]:
		Formas.caixa(pai, Vector3(0.1, 0.32, 0.1), Vector3(x, 0.16, 5.4), MADEIRA)
	for p: Vector4 in [Vector4(36.6, 4.6, 0.24, 0), Vector4(41.0, 4.7, 0.2, 0), Vector4(41.0, 6.6, 0.26, 0), Vector4(36.6, 6.6, 0.2, 0)]:
		Formas.esfera(pai, p.z, Vector3(p.x, 0.08, p.y), Color("bdb7ab"), Vector3(1.2, 0.7, 1))
	for p: Vector2 in [Vector2(37.3, 6.3), Vector2(40.3, 5.2), Vector2(40.5, 6.2)]:
		Formas.cilindro(pai, 0.2, 0.2, 0.02, Vector3(p.x, 0.075, p.y), FOLHA)
		Formas.esfera(pai, 0.06, Vector3(p.x + 0.04, 0.11, p.y), Color("f28fb0"))


## A terra arada e o que sobra dela depois da colheita.
func _montar_plantacoes(pai: Node3D) -> void:
	var terra := Color("8d623f")
	_cercado(pai, Rect2(41.9, -6.8, 5.0, 7.6))
	Formas.caixa(pai, Vector3(4.8, 0.03, 7.4), Vector3(44.4, 0.02, -3.0), terra.lightened(0.12))
	for i in 6:
		Formas.caixa(pai, Vector3(4.5, 0.12, 0.5), Vector3(44.4, 0.06, -6.1 + i * 1.05), terra)
	_cercado(pai, Rect2(42.0, 4.15, 5.2, 2.8))
	Formas.caixa(pai, Vector3(5.0, 0.03, 2.6), Vector3(44.6, 0.02, 5.55), terra.lightened(0.12))
	for i in 5:
		Formas.caixa(pai, Vector3(4.8, 0.08, 0.3), Vector3(44.6, 0.05, 4.55 + i * 0.5), terra)
		for j in 16:
			Formas.caixa(pai, Vector3(0.05, 0.12, 0.05), Vector3(42.35 + j * 0.3, 0.13, 4.55 + i * 0.5), PALHA.darkened(0.1))


## A distribuição: a plataforma onde se deixa a carga e o caminhão que a leva.
func _montar_distribuicao(pai: Node3D) -> void:
	Formas.caixa(pai, Vector3(4.6, 0.04, 2.8), Vector3(49.9, 0.02, 5.55), Color("a9a7a2"))
	Formas.caixa(pai, Vector3(3.4, 0.16, 0.85), Vector3(49.9, 0.1, 4.6), MADEIRA.lightened(0.1))
	for i in 7:
		Formas.caixa(pai, Vector3(0.24, 0.17, 0.08), Vector3(48.46 + i * 0.48, 0.1, 4.17), Color("ffc928") if i % 2 == 0 else PRETO)
	var t := Vector3(49.6, 0, 6.1)
	var verde := Color("2f7d4a")
	Formas.caixa(pai, Vector3(2.7, 1.15, 1.15), t + Vector3(-0.35, 1.0, 0), BRANCO)
	Formas.caixa(pai, Vector3(2.72, 0.22, 1.17), t + Vector3(-0.35, 0.72, 0), verde)
	Formas.caixa(pai, Vector3(3.9, 0.16, 1.0), t + Vector3(0.2, 0.36, 0), PRETO)
	Formas.caixa(pai, Vector3(0.95, 0.55, 1.1), t + Vector3(1.6, 0.62, 0), verde)
	Formas.caixa(pai, Vector3(0.65, 0.5, 1.02), t + Vector3(1.45, 1.1, 0), Color("a8dcec"))
	Formas.caixa(pai, Vector3(0.7, 0.08, 1.1), t + Vector3(1.45, 1.38, 0), verde)
	for x: float in [-1.2, 1.5]:
		for z: float in [-0.5, 0.5]:
			Formas.cilindro(pai, 0.29, 0.29, 0.2, t + Vector3(x, 0.29, z), PRETO).rotation_degrees.x = 90
			Formas.cilindro(pai, 0.14, 0.14, 0.23, t + Vector3(x, 0.29, z), METAL).rotation_degrees.x = 90
	# O desenho de uma folha no teto do baú, que é o que se vê de cima.
	Formas.cilindro(pai, 0.4, 0.4, 0.03, t + Vector3(-0.35, 1.59, 0), verde)
	Formas.esfera(pai, 0.2, t + Vector3(-0.35, 1.6, 0), Color("a5c77f"), Vector3(1.3, 0.3, 0.8))
	# Cada entrega enche a plataforma.
	for i in CAIXAS:
		var n := Node3D.new()
		n.visible = false
		add_child(n)
		_engradado(n, Vector3(48.6 + (i % 5) * 0.65, 0.18 + 0.33 * floorf(i / 5.0), 4.6), CORES_CAIXAS[i % CORES_CAIXAS.size()])
		Formas.fundir(n)
		_entregas.append(n)


## O carrinho de mão que o jogador empurra quando há carga.
func _montar_carrinho() -> void:
	_carrinho = Node3D.new()
	_carrinho.visible = false
	add_child(_carrinho)
	var corpo := Node3D.new()
	_carrinho.add_child(corpo)
	Formas.caixa(corpo, Vector3(0.7, 0.08, 0.85), Vector3(0, 0.4, 0.1), VERMELHO)
	for lado: float in [-1.0, 1.0]:
		Formas.caixa(corpo, Vector3(0.05, 0.22, 0.85), Vector3(lado * 0.35, 0.5, 0.1), VERMELHO)
		Formas.caixa(corpo, Vector3(0.05, 0.05, 0.6), Vector3(lado * 0.28, 0.5, -0.55), MADEIRA)
		Formas.caixa(corpo, Vector3(0.05, 0.36, 0.05), Vector3(lado * 0.28, 0.18, -0.2), METAL)
	Formas.caixa(corpo, Vector3(0.7, 0.22, 0.05), Vector3(0, 0.5, 0.52), VERMELHO)
	Formas.cilindro(corpo, 0.2, 0.2, 0.1, Vector3(0, 0.2, 0.5), PRETO).rotation_degrees.z = 90
	Formas.fundir(corpo)
	for i in 6:
		var n := Node3D.new()
		_carrinho.add_child(n)
		_engradado(n, Vector3(-0.16 + 0.32 * (i % 2), 0.45 + 0.23 * floorf(i / 4.0), -0.12 + 0.42 * (floori(i / 2.0) % 2)), CORES_CAIXAS[i], Vector3(0.29, 0.21, 0.38))
		Formas.fundir(n)
		_volumes.append(n)


## O que aparece pronto de manhã e some depois de colhido. A lã fica nas ovelhas.
func _montar_produtos() -> void:
	var cesto := _pronto("ovos")
	Formas.cilindro(cesto, 0.26, 0.34, 0.24, Vector3(24.1, 0.14, 0.35), MADEIRA)
	Formas.cilindro(cesto, 0.3, 0.3, 0.03, Vector3(24.1, 0.25, 0.35), PALHA)
	for p: Vector2 in [Vector2(-0.14, -0.05), Vector2(0.02, -0.14), Vector2(0.15, 0.0), Vector2(0.0, 0.05), Vector2(-0.09, 0.15), Vector2(0.1, 0.17)]:
		Formas.esfera(cesto, 0.085, Vector3(24.1 + p.x, 0.32, 0.35 + p.y), Color("fff3df"), Vector3(1, 1.25, 1))
	var latoes := _pronto("leite")
	for x: float in [28.55, 29.2]:
		Formas.cilindro(latoes, 0.2, 0.2, 0.42, Vector3(x, 0.23, 0.35), METAL)
		Formas.cilindro(latoes, 0.2, 0.12, 0.13, Vector3(x, 0.5, 0.35), METAL)
		Formas.cilindro(latoes, 0.15, 0.15, 0.07, Vector3(x, 0.6, 0.35), Color("3f8fd2"))
	var trufas := _pronto("trufas")
	for p: Vector2 in [Vector2(29.3, 4.55), Vector2(29.7, 4.75), Vector2(30.2, 4.5), Vector2(30.7, 4.7)]:
		Formas.esfera(trufas, 0.17, Vector3(p.x, 0.04, p.y), Color("8a6242"), Vector3(1.3, 0.5, 1.3))
		Formas.esfera(trufas, 0.12, Vector3(p.x, 0.15, p.y), Color("3a2a26"))
	var horta := _pronto("colheita")
	for i in 9:
		var x := 22.6 + i * 0.44
		for j in 3:
			var folha := Formas.cilindro(horta, 0.045, 0.0, 0.34, Vector3(x + (j - 1) * 0.06, 0.32, 4.75), FOLHA)
			folha.rotation_degrees.z = -(j - 1) * 28
		Formas.cilindro(horta, 0.07, 0.09, 0.12, Vector3(x, 0.16, 4.75), Color("ef7d2d"))
		Formas.esfera(horta, 0.2, Vector3(x, 0.24, 5.55), Color("8cc26a"), Vector3(1, 0.8, 1))
		Formas.esfera(horta, 0.13, Vector3(x, 0.34, 5.58), Color("c3e09a"), Vector3(1, 0.8, 1))
		if i % 2 == 0:
			Formas.esfera(horta, 0.25, Vector3(x, 0.28, 6.35), Color("e8862e"), Vector3(1.15, 0.8, 1.15))
			Formas.cilindro(horta, 0.04, 0.03, 0.14, Vector3(x, 0.52, 6.35), FOLHA)
	_montar_carnes()
	var peixes := _pronto("peixe")
	Formas.caixa(peixes, Vector3(0.62, 0.24, 0.46), Vector3(38.6, 0.33, 4.55), Color("4f7ea8"))
	Formas.caixa(peixes, Vector3(0.54, 0.05, 0.38), Vector3(38.6, 0.45, 4.55), Color("e6f3f8"))
	for i in 3:
		Formas.esfera(peixes, 0.09, Vector3(38.42 + i * 0.18, 0.5, 4.55), Color("e8862e") if i == 1 else Color("8fa9b8"), Vector3(0.7, 0.6, 1.9))
	Formas.caixa(peixes, Vector3(0.04, 0.04, 1.7), Vector3(39.1, 0.6, 5.2), MADEIRA).rotation_degrees.x = -24
	var milho := _pronto("milho")
	for i in 6:
		for j in 9:
			_pe_de_milho(milho, Vector3(42.4 + j * 0.5, 0.1, -6.1 + i * 1.05), (i * 5 + j * 3) % 7)
	var trigo := _pronto("trigo")
	for i in 5:
		for j in 16:
			var p := Vector3(42.35 + j * 0.3, 0.09, 4.55 + i * 0.5)
			for k: float in [-1.0, 1.0]:
				var talo := Formas.caixa(trigo, Vector3(0.035, 0.5, 0.035), p + Vector3(k * 0.06, 0.25, k * 0.05), PALHA.darkened(0.08))
				talo.rotation_degrees.z = -k * 7
				var espiga := Formas.caixa(trigo, Vector3(0.09, 0.2, 0.09), p + Vector3(k * 0.1, 0.56, k * 0.05), Color("f0c85a"))
				espiga.rotation_degrees = Vector3(0, 45, -k * 14)
	for id: String in _prontos:
		for n: Node3D in _prontos[id]:
			Formas.fundir(n)


func _montar_carnes() -> void:
	var alto := 0.69
	var boi := _pronto("carne_boi")
	for x: float in [36.8, 37.4]:
		Formas.caixa(boi, Vector3(0.5, 0.03, 0.56), Vector3(x, alto, 0.0), Color("fff3df"))
		Formas.cilindro(boi, 0.2, 0.2, 0.1, Vector3(x, alto + 0.07, -0.03), Color("f6e3dc")).scale = Vector3(1, 1, 1.2)
		Formas.cilindro(boi, 0.17, 0.17, 0.12, Vector3(x, alto + 0.07, -0.03), Color("b8322a")).scale = Vector3(1, 1, 1.2)
		Formas.caixa(boi, Vector3(0.05, 0.13, 0.26), Vector3(x, alto + 0.07, -0.02), Color("fdf3e4"))
	var frango := _pronto("frango")
	for x: float in [38.4, 38.75, 39.1]:
		Formas.esfera(frango, 0.15, Vector3(x, alto + 0.1, -0.08), Color("e9a765"), Vector3(1, 0.85, 1.2))
		Formas.cilindro(frango, 0.035, 0.035, 0.22, Vector3(x, alto + 0.08, 0.16), Color("fdf3e4")).rotation_degrees.x = 90
		Formas.esfera(frango, 0.055, Vector3(x, alto + 0.08, 0.28), Color("fdf3e4"))
	var porco := _pronto("carne_porco")
	for x: float in [40.1, 40.7]:
		Formas.cilindro(porco, 0.2, 0.15, 0.4, Vector3(x, alto + 0.17, -0.06), Color("e88a93")).rotation_degrees.x = 90
		Formas.cilindro(porco, 0.205, 0.205, 0.05, Vector3(x, alto + 0.17, 0.16), Color("fbe4dc")).rotation_degrees.x = 90
		Formas.cilindro(porco, 0.05, 0.05, 0.09, Vector3(x, alto + 0.17, 0.17), Color("fdf3e4")).rotation_degrees.x = 90


func _pe_de_milho(pai: Node3D, p: Vector3, jeito: int) -> void:
	var alto := 1.15 + 0.05 * jeito
	Formas.caixa(pai, Vector3(0.06, alto, 0.06), p + Vector3(0, alto / 2.0, 0), FOLHA)
	for i in 4:
		var giro := i * 90.0 + jeito * 25.0
		var folha := Formas.caixa(pai, Vector3(0.09, 0.42, 0.02), p + Vector3(0, 0.35 + i * 0.18, 0) + Vector3(0, 0.1, 0.13).rotated(Vector3.UP, deg_to_rad(giro)), FOLHA.lightened(0.06 * (i % 3)))
		folha.rotation_degrees = Vector3(42, giro, 0)
	var espiga := Formas.cilindro(pai, 0.075, 0.045, 0.28, p + Vector3(0.07, alto * 0.72, 0.09), Color("ffcf3a"))
	espiga.rotation_degrees = Vector3(14, 0, -12)
	Formas.caixa(pai, Vector3(0.1, 0.16, 0.1), p + Vector3(0.055, alto * 0.62, 0.075), Color("a5c77f"))
	Formas.caixa(pai, Vector3(0.05, 0.18, 0.05), p + Vector3(0, alto + 0.06, 0), Color("e6c25a"))


func _pronto(id: String) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	_prontos[id].append(n)
	return n


# --- Animais ---

func _criar_bicho(tipo: String, i: int) -> void:
	var dados: Dictionary = BICHOS[tipo]
	var no := Node3D.new()
	add_child(no)
	var partes := {}
	for nome: String in ["corpo", "cabeca", "pernas_a", "pernas_b"]:
		partes[nome] = Node3D.new()
		no.add_child(partes[nome])
	match tipo:
		"vaca": _vaca(partes, i)
		"ovelha": _ovelha(partes)
		"porco": _porco(partes)
		"galinha": _galinha(partes, i)
		"peixe": _peixe(partes, i)
	for nome: String in partes:
		Formas.fundir(partes[nome])
	var b := {"no": no, "cabeca": partes.cabeca, "pernas": [partes.pernas_a, partes.pernas_b], "area": dados.area,
		"passo": dados.passo, "folga": dados.folga, "come": dados.come, "alvo": Vector2.ZERO, "espera": _sorteio.randf_range(0.0, 4.0), "tempo": _sorteio.randf() * 9.0}
	b.alvo = _ponto_livre(b)
	no.position = Vector3(b.alvo.x, 0, b.alvo.y)
	no.rotation.y = _sorteio.randf_range(-1.2, 1.2)
	_bichos.append(b)


## Quatro pernas, em dois pares cruzados que balançam a partir do quadril.
func _pernas(p: Dictionary, x: float, z: float, alto: float, grossa: float, cor: Color, casco: Color) -> void:
	for lado: float in [-1.0, 1.0]:
		for ponta: float in [-1.0, 1.0]:
			var par: Node3D = p.pernas_a if lado == ponta else p.pernas_b
			par.position.y = alto
			Formas.caixa(par, Vector3(grossa, alto, grossa), Vector3(lado * x, -alto / 2.0, ponta * z), cor)
			Formas.caixa(par, Vector3(grossa * 1.1, alto * 0.22, grossa * 1.1), Vector3(lado * x, -alto * 0.89, ponta * z), casco)


func _olhos(cabeca: Node3D, x: float, y: float, z: float, raio: float) -> void:
	for lado: float in [-1.0, 1.0]:
		Formas.esfera(cabeca, raio, Vector3(lado * x, y, z), PRETO)
		Formas.esfera(cabeca, raio * 0.4, Vector3(lado * (x + raio * 0.5), y + raio * 0.6, z + raio * 0.5), Color.WHITE)


func _vaca(p: Dictionary, i: int) -> void:
	var mancha := PRETO if i == 0 else Color("9a5a34")
	Pequenos.tubo(p.corpo, [
		[-0.72, 0.84, 0.14, 0.16, BRANCO, BRANCO], [-0.62, 0.82, 0.29, 0.29, BRANCO, BRANCO], [-0.2, 0.79, 0.35, 0.33, mancha, BRANCO],
		[0.25, 0.8, 0.34, 0.33, BRANCO, BRANCO], [0.55, 0.86, 0.23, 0.26, mancha, BRANCO], [0.68, 0.92, 0.14, 0.17, mancha, BRANCO]])
	for m: Array in [[Vector3(0.27, 0.92, -0.42), 0.17], [Vector3(-0.28, 0.9, 0.2), 0.2], [Vector3(-0.2, 1.02, -0.45), 0.15]]:
		Formas.esfera(p.corpo, m[1], m[0], mancha)
	Formas.esfera(p.corpo, 0.17, Vector3(0, 0.5, -0.32), ROSA, Vector3(1, 0.7, 1.1))
	Formas.caixa(p.corpo, Vector3(0.05, 0.55, 0.05), Vector3(0, 0.66, -0.76), BRANCO).rotation_degrees.x = 10
	Formas.esfera(p.corpo, 0.08, Vector3(0, 0.38, -0.82), mancha)
	_pernas(p, 0.2, 0.46, 0.55, 0.14, BRANCO, PRETO)
	p.cabeca.position = Vector3(0, 1.02, 0.68)
	Pequenos.tubo(p.cabeca, [
		[-0.1, 0.0, 0.12, 0.14, mancha, BRANCO], [0.06, 0.02, 0.17, 0.17, mancha, BRANCO], [0.22, -0.04, 0.13, 0.13, BRANCO, BRANCO],
		[0.27, -0.06, 0.14, 0.12, ROSA, ROSA], [0.38, -0.07, 0.11, 0.09, ROSA, ROSA]])
	_olhos(p.cabeca, 0.14, 0.06, 0.13, 0.035)
	for lado: float in [-1.0, 1.0]:
		Formas.esfera(p.cabeca, 0.09, Vector3(lado * 0.24, 0.08, 0.0), mancha, Vector3(1.3, 0.6, 0.5))
		Formas.cilindro(p.cabeca, 0.035, 0.01, 0.16, Vector3(lado * 0.1, 0.24, 0.02), Color("efe2c0")).rotation_degrees.z = -lado * 20
		Formas.esfera(p.cabeca, 0.022, Vector3(lado * 0.05, -0.04, 0.38), PRETO)


## A lã é um nó à parte: some na tosquia e volta no dia seguinte.
func _ovelha(p: Dictionary) -> void:
	var pele := Color("f0d9c4")
	var cara := Color("4a3f3c")
	Pequenos.tubo(p.corpo, [
		[-0.42, 0.52, 0.1, 0.11, pele, pele], [-0.34, 0.52, 0.18, 0.17, pele, pele], [0.0, 0.51, 0.21, 0.19, pele, pele],
		[0.3, 0.53, 0.17, 0.17, pele, pele], [0.42, 0.58, 0.09, 0.1, pele, pele]])
	var la := Node3D.new()
	p.corpo.get_parent().add_child(la)
	for b: Array in [[Vector3(0, 0.62, 0), 0.34], [Vector3(0, 0.62, -0.28), 0.29], [Vector3(0, 0.66, 0.26), 0.28],
			[Vector3(0.17, 0.56, 0.05), 0.24], [Vector3(-0.17, 0.56, 0.05), 0.24], [Vector3(0.15, 0.55, -0.26), 0.22], [Vector3(-0.15, 0.55, -0.26), 0.22],
			[Vector3(0, 0.6, -0.5), 0.13]]:
		Formas.esfera(la, b[1], b[0], Color("fdf8ec"))
	Formas.fundir(la)
	_prontos.la.append(la)
	_pernas(p, 0.13, 0.25, 0.38, 0.09, cara, PRETO)
	p.cabeca.position = Vector3(0, 0.74, 0.44)
	Pequenos.tubo(p.cabeca, [
		[-0.08, 0.02, 0.09, 0.1, cara, cara], [0.05, 0.02, 0.115, 0.12, cara, cara], [0.18, -0.03, 0.085, 0.085, cara, cara], [0.25, -0.05, 0.05, 0.05, cara, cara]])
	Formas.esfera(p.cabeca, 0.12, Vector3(0, 0.13, -0.01), Color("fdf8ec"), Vector3(1.1, 0.7, 1))
	for lado: float in [-1.0, 1.0]:
		Formas.esfera(p.cabeca, 0.06, Vector3(lado * 0.16, 0.05, 0.0), cara, Vector3(1.5, 0.6, 0.7))
		Formas.esfera(p.cabeca, 0.032, Vector3(lado * 0.09, 0.05, 0.11), Color.WHITE)
		Formas.esfera(p.cabeca, 0.018, Vector3(lado * 0.105, 0.055, 0.132), PRETO)


func _porco(p: Dictionary) -> void:
	var claro := Color("f7bdb6")
	Pequenos.tubo(p.corpo, [
		[-0.48, 0.48, 0.1, 0.11, ROSA, claro], [-0.4, 0.47, 0.23, 0.22, ROSA, claro], [-0.1, 0.45, 0.28, 0.26, ROSA, claro],
		[0.22, 0.46, 0.26, 0.25, ROSA, claro], [0.4, 0.5, 0.18, 0.18, ROSA, claro]])
	var rabo := TorusMesh.new()
	rabo.inner_radius = 0.035
	rabo.outer_radius = 0.065
	rabo.rings = 8
	rabo.ring_segments = 4
	Formas.peca(p.corpo, rabo, Vector3(0, 0.56, -0.52), ROSA.darkened(0.1)).rotation_degrees.z = 90
	Formas.cilindro(p.corpo, 0.17, 0.15, 0.02, Vector3(0.1, 0.71, -0.12), Color("8a5f48"))
	_pernas(p, 0.15, 0.27, 0.28, 0.11, ROSA, Color("8a5f55"))
	p.cabeca.position = Vector3(0, 0.55, 0.42)
	Pequenos.tubo(p.cabeca, [
		[-0.1, 0.0, 0.14, 0.15, ROSA, claro], [0.05, 0.0, 0.17, 0.17, ROSA, claro], [0.17, -0.03, 0.12, 0.12, ROSA, claro], [0.2, -0.04, 0.08, 0.075, ROSA, claro]])
	Formas.cilindro(p.cabeca, 0.085, 0.08, 0.1, Vector3(0, -0.04, 0.23), Color("e58a86")).rotation_degrees.x = 90
	_olhos(p.cabeca, 0.11, 0.06, 0.13, 0.026)
	for lado: float in [-1.0, 1.0]:
		Formas.esfera(p.cabeca, 0.018, Vector3(lado * 0.03, -0.035, 0.28), Color("8a3f42"))
		var orelha := Formas.cilindro(p.cabeca, 0.075, 0.0, 0.16, Vector3(lado * 0.11, 0.19, 0.03), Color("e58a86"))
		orelha.scale.z = 0.4
		orelha.rotation_degrees = Vector3(28, 0, -lado * 22)


## Só o dorso aparece na superfície do lago.
func _peixe(p: Dictionary, i: int) -> void:
	var cor: Color = [Color("ef7d2d"), Color("fbf7ee"), Color("e0a526"), Color("d9534a")][i]
	Formas.esfera(p.corpo, 0.13, Vector3(0, 0.06, 0), cor, Vector3(0.7, 0.55, 1.9))
	Formas.caixa(p.corpo, Vector3(0.03, 0.09, 0.14), Vector3(0, 0.14, -0.02), cor.darkened(0.15))
	Formas.caixa(p.corpo, Vector3(0.2, 0.03, 0.14), Vector3(0, 0.08, -0.3), cor.darkened(0.15)).rotation_degrees.y = 45


func _galinha(p: Dictionary, i: int) -> void:
	var cor: Color = [BRANCO, Color("b5673a"), BRANCO, Color("e0a05a")][i]
	var asa := cor.darkened(0.12)
	Pequenos.tubo(p.corpo, [
		[-0.27, 0.42, 0.03, 0.05, asa, cor], [-0.17, 0.34, 0.1, 0.1, cor, cor], [-0.03, 0.28, 0.145, 0.135, cor, cor],
		[0.1, 0.3, 0.12, 0.13, cor, cor], [0.17, 0.35, 0.06, 0.08, cor, cor]])
	for lado: float in [-1.0, 1.0]:
		Formas.esfera(p.corpo, 0.11, Vector3(lado * 0.12, 0.3, -0.03), asa, Vector3(0.45, 0.8, 1.3))
		var perna: Node3D = p.pernas_a if lado < 0.0 else p.pernas_b
		perna.position.y = 0.18
		Formas.caixa(perna, Vector3(0.025, 0.18, 0.025), Vector3(lado * 0.06, -0.09, 0), Color("e8a52e"))
		Formas.caixa(perna, Vector3(0.08, 0.02, 0.11), Vector3(lado * 0.06, -0.17, 0.03), Color("e8a52e"))
	p.cabeca.position = Vector3(0, 0.38, 0.13)
	Pequenos.tubo(p.cabeca, [[-0.04, 0.0, 0.05, 0.07, cor, cor], [0.0, 0.08, 0.065, 0.08, cor, cor], [0.07, 0.1, 0.05, 0.055, cor, cor]])
	Formas.cilindro(p.cabeca, 0.03, 0.0, 0.08, Vector3(0, 0.09, 0.13), Color("e8a52e")).rotation_degrees.x = 90
	Formas.esfera(p.cabeca, 0.03, Vector3(0, 0.03, 0.09), VERMELHO)
	for j in 3:
		Formas.esfera(p.cabeca, 0.032, Vector3(0, 0.175 + 0.012 * (j % 2), -0.03 + j * 0.04), VERMELHO)
	_olhos(p.cabeca, 0.048, 0.115, 0.055, 0.013)
