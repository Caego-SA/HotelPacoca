class_name Mapa
extends Node3D
## O prédio: posições, obstáculos e cenário.

const LIMITE := Rect2(-12, -7, 24, 14)
const LARGURA_ESPACO := 3.0
const FRENTE_ESPACOS := -4.0
const CORREDOR := -3.0
const AREA := Rect2(4.0, 1.0, 7.5, 5.5)
const BANHEIRA := Vector3(-1, 0, 5.2)
const PONTO_BANHO := Vector3(-1, 0, 3.8)
const BALCAO := Rect2(-10.5, 5.6, 3.0, 0.8)
const MARROM := Color("8a5a34")
const PAREDE := Color("f7e7cb")
const RODAPE := Color("c98f5a")
const CREME := Color("fff6e6")
## Meias-paredes entre ambientes. Todas ficam abaixo de PASSAGEM, para sobrar caminho livre.
const PASSAGEM := 3.2
const MEIAS_PAREDES: Array[Rect2] = [
	Rect2(-3.3, 4.6, 0.2, 2.4), Rect2(1.1, 4.6, 0.2, 2.4), Rect2(3.6, 4.2, 0.2, 2.8),
]
const PAREDE_AREA := 3.7
const CORES_ESPACOS := ["f3c9b5", "bfdce6", "cfe3bf", "f6dfa6"]

var _bloqueios: Array[Node3D] = []
var _divisorias: Array[Node3D] = []
var _comedouros: Array[Node3D] = []
## Cenário de cada item comprado.
var _itens := {}
var _espacos := 0


static func centro_espaco(i: int) -> Vector3:
	return Vector3(LIMITE.position.x + LARGURA_ESPACO * (i + 0.5), 0, -5.7)


## Índice do espaço que contém o ponto, ou -1. Inclui a entrada, logo à frente.
static func espaco_em(p: Vector3) -> int:
	if p.z > CORREDOR + 0.2:
		return -1
	return clampi(int((p.x - LIMITE.position.x) / LARGURA_ESPACO), 0, Regras.ESPACOS_MAXIMO - 1)


static func na_area(p: Vector3) -> bool:
	return AREA.has_point(Vector2(p.x, p.z))


static func vaga_recepcao(i: int) -> Vector3:
	return Vector3(-11.0 + 1.5 * (i % 4), 0, 1.6 + 1.6 * floorf(i / 4.0))


## Próximo ponto a mirar para ir de um lugar a outro sem atravessar os espaços.
static func desvio(de: Vector3, para: Vector3) -> Vector3:
	# Para entrar ou sair do fundo da área comum, dá a volta na meia-parede.
	if (de.x < PAREDE_AREA) != (para.x < PAREDE_AREA) and maxf(de.z, para.z) > PASSAGEM + 0.5:
		if de.z > PASSAGEM + 0.2:
			return Vector3(de.x, 0, PASSAGEM)
		return Vector3(para.x, 0, PASSAGEM)
	var dentro := de.z < FRENTE_ESPACOS + 0.3
	var destino_dentro := para.z < FRENTE_ESPACOS + 0.3
	var outra_coluna := absf(de.x - para.x) > 0.5
	if dentro and outra_coluna and not (destino_dentro and espaco_em(de) == espaco_em(para)):
		return Vector3(de.x, 0, CORREDOR)
	if destino_dentro and outra_coluna and not dentro:
		return Vector3(para.x, 0, CORREDOR)
	return para


## Empurra um círculo para fora das paredes e móveis.
func corrigir(p: Vector3, raio: float) -> Vector3:
	var q := Vector2(p.x, p.z)
	for r in _obstaculos():
		var perto := Vector2(clampf(q.x, r.position.x, r.end.x), clampf(q.y, r.position.y, r.end.y))
		var d := q - perto
		if d == Vector2.ZERO:
			# O centro entrou no móvel: sai pela borda mais próxima.
			var saidas := [q.x - r.position.x, r.end.x - q.x, q.y - r.position.y, r.end.y - q.y]
			match saidas.find(saidas.min()):
				0: q.x = r.position.x - raio
				1: q.x = r.end.x + raio
				2: q.y = r.position.y - raio
				3: q.y = r.end.y + raio
		elif d.length() < raio:
			q = perto + d.normalized() * raio
	q.x = clampf(q.x, LIMITE.position.x + raio, LIMITE.end.x - raio)
	q.y = clampf(q.y, LIMITE.position.y + raio, LIMITE.end.y - raio)
	return Vector3(q.x, 0, q.y)


func _obstaculos() -> Array[Rect2]:
	var lista: Array[Rect2] = [BALCAO, Rect2(BANHEIRA.x - 1.0, BANHEIRA.z - 0.6, 2.0, 1.2)]
	lista.append_array(MEIAS_PAREDES)
	for i in range(1, _espacos + 1):
		lista.append(Rect2(LIMITE.position.x + i * LARGURA_ESPACO - 0.08, -7, 0.16, 2.9))
	if _espacos < Regras.ESPACOS_MAXIMO:
		var x := LIMITE.position.x + _espacos * LARGURA_ESPACO
		lista.append(Rect2(x, -7, LIMITE.end.x - x, 3.0))
	return lista


func atualizar(partida: Partida) -> void:
	_espacos = partida.espacos
	for i in Regras.ESPACOS_MAXIMO:
		_bloqueios[i].visible = i >= partida.espacos
		_comedouros[i].visible = i in partida.comedouros
		if i < _divisorias.size():
			_divisorias[i].visible = i in partida.divisorias
	for id in _itens:
		_itens[id].visible = id in partida.itens


func _ready() -> void:
	_montar_predio()

	for i in Regras.ESPACOS_MAXIMO:
		var c := centro_espaco(i)
		var cor := Color(CORES_ESPACOS[i % CORES_ESPACOS.size()])
		Formas.caixa(self, Vector3(2.8, 0.03, 2.8), Vector3(c.x, 0.01, -5.5), cor.lightened(0.45))
		_montar_quarto(c.x, cor)
		Formas.modelo(self, "moveis/rugRound", Vector3(c.x + 0.4, 0.03, -5.8), 1.7)
		Formas.cilindro(self, 0.22, 0.28, 0.14, Vector3(c.x - 1.0, 0.08, -4.8), Color("6c8fb3"))
		if i > 0:
			Formas.caixa(self, Vector3(0.14, 0.7, 2.8), Vector3(c.x - 1.5, 0.35, -5.6), PAREDE)
			Formas.caixa(self, Vector3(0.2, 0.08, 2.86), Vector3(c.x - 1.5, 0.73, -5.6), RODAPE)
			Formas.caixa(self, Vector3(0.24, 0.95, 0.24), Vector3(c.x - 1.5, 0.47, -4.2), RODAPE)
		var numero := Label3D.new()
		numero.text = str(i + 1)
		numero.font_size = 80
		numero.pixel_size = 0.006
		numero.modulate = MARROM
		numero.outline_size = 0
		numero.position = Vector3(c.x + 0.75, 1.55, -6.88)
		add_child(numero)

		var comedouro := Node3D.new()
		comedouro.position = Vector3(c.x - 1.0, 0, -5.4)
		add_child(comedouro)
		Formas.caixa(comedouro, Vector3(0.5, 0.9, 0.5), Vector3(0, 0.45, 0), Color("4f7ea8"))
		Formas.cilindro(comedouro, 0.2, 0.26, 0.3, Vector3(0, 1.05, 0), Color("f2c14e"))
		_comedouros.append(comedouro)

		var bloqueio := Node3D.new()
		bloqueio.position = Vector3(c.x, 0, -5.5)
		add_child(bloqueio)
		# Ainda em obras: caixas de mudança atrás de uma faixa.
		Formas.caixa(bloqueio, Vector3(2.9, 0.05, 2.9), Vector3(0, 0.02, 0), Color("cbb89b"))
		Formas.modelo(bloqueio, "moveis/cardboardBoxClosed", Vector3(-0.6, 0.04, -0.6), 3.2, 12)
		Formas.modelo(bloqueio, "moveis/cardboardBoxClosed", Vector3(0.6, 0.04, -0.8), 2.6, -20)
		Formas.modelo(bloqueio, "moveis/cardboardBoxOpen", Vector3(0.4, 0.04, 0.5), 2.8, 35)
		for x in [-1.4, 1.4]:
			Formas.cilindro(bloqueio, 0.07, 0.07, 0.8, Vector3(x, 0.4, 1.45), Color("fff3df"))
		Formas.caixa(bloqueio, Vector3(2.8, 0.16, 0.05), Vector3(0, 0.62, 1.45), Color("d9603b"))
		_bloqueios.append(bloqueio)

		if i < Regras.ESPACOS_MAXIMO - 1:
			var divisoria := Node3D.new()
			divisoria.position = Vector3(c.x + 1.5, 0, -5.6)
			add_child(divisoria)
			Formas.caixa(divisoria, Vector3(0.18, 1.6, 2.8), Vector3(0, 0.8, 0), Color("7a9e7e"))
			_divisorias.append(divisoria)

	# Recepção
	Formas.modelo(self, "moveis/rugRectangle", Vector3(-8.8, 0.01, 2.5), 3.9)
	for i in 3:
		Formas.modelo(self, "moveis/kitchenBar", Vector3(-9.99 + i * 0.99, 0, 6), 2.3, 180)
	Formas.modelo(self, "moveis/computerScreen", Vector3(-9.7, 0.96, 6), 1.6)
	Formas.modelo(self, "moveis/plantSmall1", Vector3(-8.1, 0.96, 6), 1.9)
	Formas.modelo(self, "moveis/bench", Vector3(-11.6, 0, -1.4), 2.2, 90)
	Formas.modelo(self, "moveis/lampRoundFloor", Vector3(-11.6, 0, 4.9), 2.1)
	Formas.modelo(self, "moveis/bookcaseOpenLow", Vector3(11.6, 0, -0.6), 2.2, -90)
	_placa("Recepção", Vector3(-8.8, 0.04, 4.75))

	# Banho
	Formas.piso(self, "azulejo", Rect2(-3.1, 2.7, 4.2, 4.3), 0.02, 1.4)
	Formas.modelo(self, "moveis/bathtub", BANHEIRA, 2.0)
	Formas.caixa(self, Vector3(1.9, 0.05, 0.75), BANHEIRA + Vector3(0, 0.62, 0), Color("6fc3dd"))
	var torneira := _item("banheira")
	torneira.position = BANHEIRA + Vector3(1.0, 0, 0)
	Formas.cilindro(torneira, 0.06, 0.06, 1.7, Vector3(0.1, 0.85, 0), Color("e0a526"))
	Formas.cilindro(torneira, 0.3, 0.12, 0.15, Vector3(-0.3, 1.7, 0), Color("e0a526"))
	_placa("Banho", Vector3(-1, 0.04, 3.25))

	# Área comum
	var meio := AREA.get_center()
	Formas.piso(self, "grama", Rect2(3.8, 1.0, 8.2, 6.0), 0.03, 4.0)
	Formas.caixa(self, Vector3(8.2, 0.1, 0.12), Vector3(7.9, 0.05, 1.0), RODAPE)
	Formas.esfera(self, 0.28, Vector3(10.6, 0.28, 5.7), Color("e4572e"))
	Formas.caixa(self, Vector3(0.9, 0.5, 0.9), Vector3(10.7, 0.25, 1.8), Color("f2c14e"))
	Formas.cilindro(self, 0.18, 0.18, 1.2, Vector3(10.7, 1.1, 1.8), Color("d9a86c"))
	_placa("Área comum", Vector3(meio.x, 0.05, AREA.position.y + 0.5))

	_montar_jardim()
	_montar_itens()

	# Só o que aparece e some fica separado; cada grupo desses também vira uma malha.
	var variaveis: Array[Node3D] = []
	variaveis.append_array(_bloqueios)
	variaveis.append_array(_divisorias)
	variaveis.append_array(_comedouros)
	for id: String in _itens:
		variaveis.append(_itens[id])
	Formas.fundir(self, variaveis)
	for n in variaveis:
		if n != _itens["estatua"]:
			Formas.fundir(n)

	var sol := DirectionalLight3D.new()
	sol.rotation_degrees = Vector3(-58, -35, 0)
	sol.light_energy = 0.38
	sol.light_color = Color("fff1d6")
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sol.directional_shadow_max_distance = 32.0
	add_child(sol)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = Color("9cc48f")
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color("dfe6f2")
	ambiente.environment.ambient_light_energy = 0.28
	add_child(ambiente)


func _montar_predio() -> void:
	Formas.piso(self, "grama", Rect2(-30, -25, 60, 50), -0.11, 5.0)
	Formas.caixa(self, Vector3(24.8, 0.12, 14.8), Vector3(0, -0.07, 0), Color("b9a68a"))
	Formas.piso(self, "madeira", Rect2(-12, -7, 24, 14), 0.0, 3.0)

	# Fundo: parede alta com rodapé, viga e telhado.
	Formas.caixa(self, Vector3(24.6, 2.5, 0.3), Vector3(0, 1.25, -7.15), PAREDE)
	Formas.caixa(self, Vector3(24.6, 0.16, 0.36), Vector3(0, 2.5, -7.12), RODAPE)
	Formas.telhado(self, Vector2(26.0, 1.9), Vector3(0, 3.0, -7.9), 34)
	Formas.caixa(self, Vector3(26.1, 0.16, 0.22), Vector3(0, 3.55, -8.68), Color("93402a"))
	Formas.caixa(self, Vector3(0.9, 1.5, 0.9), Vector3(8.6, 3.7, -8.2), Color("b5654a"))
	Formas.caixa(self, Vector3(1.1, 0.18, 1.1), Vector3(8.6, 4.5, -8.2), Color("93402a"))

	# Laterais mais baixas, para não tapar a câmera, com jardineiras do lado de fora.
	for lado in [-1, 1]:
		Formas.caixa(self, Vector3(0.3, 1.0, 14.3), Vector3(lado * 12.15, 0.5, 0), PAREDE)
		Formas.caixa(self, Vector3(0.42, 0.12, 14.5), Vector3(lado * 12.15, 1.05, 0), RODAPE)
		for z in [-7.1, 7.1]:
			Formas.caixa(self, Vector3(0.55, 1.35, 0.55), Vector3(lado * 12.15, 0.67, z), CREME)
			Formas.caixa(self, Vector3(0.7, 0.14, 0.7), Vector3(lado * 12.15, 1.4, z), RODAPE)
		for z in [-3.5, 3.5]:
			_jardineira(Vector3(lado * 12.75, 0, z), 90)

	# Frente: muro baixo com um vão para a porta.
	for trecho in [Vector2(-12, -7.75), Vector2(-4.85, 12)]:
		var largura: float = trecho.y - trecho.x
		var x: float = (trecho.x + trecho.y) / 2.0
		Formas.caixa(self, Vector3(largura, 0.45, 0.3), Vector3(x, 0.22, 7.15), PAREDE)
		Formas.caixa(self, Vector3(largura, 0.1, 0.42), Vector3(x, 0.48, 7.15), RODAPE)
	for x in [-10.0, 1.2, 5.2, 9.2]:
		_jardineira(Vector3(x, 0, 7.75), 0)
	_montar_portal()

	for m in MEIAS_PAREDES:
		var meio := m.get_center()
		Formas.caixa(self, Vector3(m.size.x, 0.75, m.size.y), Vector3(meio.x, 0.37, meio.y), PAREDE)
		Formas.caixa(self, Vector3(m.size.x + 0.1, 0.08, m.size.y + 0.06), Vector3(meio.x, 0.78, meio.y), RODAPE)
		Formas.caixa(self, Vector3(0.32, 1.0, 0.32), Vector3(meio.x, 0.5, m.position.y), RODAPE)


## Fundo colorido, janela e plaquinha de cada espaço.
func _montar_quarto(x: float, cor: Color) -> void:
	Formas.caixa(self, Vector3(2.86, 1.05, 0.06), Vector3(x, 0.52, -6.97), cor)
	Formas.caixa(self, Vector3(2.86, 0.07, 0.1), Vector3(x, 1.07, -6.96), CREME)
	Formas.caixa(self, Vector3(1.15, 1.0, 0.1), Vector3(x - 0.55, 1.75, -6.98), CREME)
	Formas.caixa(self, Vector3(0.95, 0.8, 0.06), Vector3(x - 0.55, 1.75, -6.94), Color("a8dcec"))
	Formas.caixa(self, Vector3(0.07, 0.8, 0.08), Vector3(x - 0.55, 1.75, -6.92), CREME)
	Formas.caixa(self, Vector3(0.95, 0.07, 0.08), Vector3(x - 0.55, 1.75, -6.92), CREME)
	for lado in [-1, 1]:
		Formas.caixa(self, Vector3(0.2, 1.0, 0.1), Vector3(x - 0.55 + lado * 0.68, 1.75, -6.93), cor.darkened(0.15))
	Formas.caixa(self, Vector3(0.7, 0.62, 0.08), Vector3(x + 0.75, 1.55, -6.95), CREME)


## A entrada: dois pilares e a placa do hotel.
func _montar_portal() -> void:
	for x in [-7.65, -4.95]:
		Formas.caixa(self, Vector3(0.36, 2.2, 0.36), Vector3(x, 1.1, 7.2), CREME)
		Formas.caixa(self, Vector3(0.5, 0.3, 0.5), Vector3(x, 0.15, 7.2), RODAPE)
	Formas.caixa(self, Vector3(3.3, 0.2, 0.3), Vector3(-6.3, 2.2, 7.2), RODAPE)
	# A placa fica deitada para trás, de frente para a câmera.
	var placa := Node3D.new()
	placa.position = Vector3(-6.3, 2.55, 7.1)
	placa.rotation_degrees.x = -45
	add_child(placa)
	Formas.caixa(placa, Vector3(3.9, 1.0, 0.12), Vector3.ZERO, CREME)
	Formas.caixa(placa, Vector3(3.7, 0.82, 0.12), Vector3(0, 0, 0.02), Color("c4562f"))
	var nome := Label3D.new()
	nome.text = "Hotel Paçoca"
	nome.font_size = 96
	nome.pixel_size = 0.0057
	nome.modulate = CREME
	nome.outline_size = 0
	nome.position.z = 0.1
	placa.add_child(nome)
	Formas.piso(self, "pedra", Rect2(-7.4, 7.0, 2.2, 12.0), -0.02, 2.2)
	Formas.caixa(self, Vector3(1.9, 0.05, 1.0), Vector3(-6.3, 0.0, 7.95), Color("b5533c"))


func _jardineira(posicao: Vector3, giro: float) -> void:
	var n := Node3D.new()
	n.position = posicao
	n.rotation_degrees.y = giro
	add_child(n)
	Formas.caixa(n, Vector3(2.2, 0.35, 0.5), Vector3(0, 0.12, 0), Color("a86b41"))
	for i in 5:
		var x := -0.88 + i * 0.44
		Formas.esfera(n, 0.24, Vector3(x, 0.38, 0), Color("5aa860"))
		Formas.esfera(n, 0.1, Vector3(x, 0.6, 0.1), Color(["f28fb0", "ffd45c", "fff6e6"][i % 3]))


func _montar_jardim() -> void:
	for p in [Vector3(-15.0, 0, -5), Vector3(-16, 0, 1), Vector3(-14.8, 0, 6), Vector3(15.0, 0, -5), Vector3(16, 0, 1.5),
			Vector3(14.8, 0, 7), Vector3(3.2, 0, 10.8), Vector3(8, 0, 10.4)]:
		Formas.cilindro(self, 0.22, 0.18, 0.9, p + Vector3(0, 0.35, 0), Color("8a5a34"))
		Formas.cilindro(self, 0.85, 0.35, 1.0, p + Vector3(0, 1.2, 0), Color("4f9d69"))
		Formas.cilindro(self, 0.6, 0.0, 1.0, p + Vector3(0, 2.0, 0), Color("5cb078"))


func _item(id: String) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	_itens[id] = n
	return n


## Tudo fica encostado nas paredes ou no alto, fora do caminho.
func _montar_itens() -> void:
	var caminhas := _item("caminhas")
	for i in Regras.ESPACOS_MAXIMO:
		Formas.cilindro(caminhas, 0.95, 0.85, 0.16, Vector3(centro_espaco(i).x + 0.4, 0.09, -5.9), Color("b06fc4"))
		Formas.cilindro(caminhas, 0.65, 0.65, 0.04, Vector3(centro_espaco(i).x + 0.4, 0.18, -5.9), Color("f3e3f7"))

	var tunel := _item("tunel")
	for i in 5:
		var arco := TorusMesh.new()
		arco.inner_radius = 0.42
		arco.outer_radius = 0.6
		var peca := Formas.peca(tunel, arco, Vector3(6.2 + i * 0.32, 0.45, 6.0), Color("e4572e") if i % 2 == 0 else Color("f2c14e"))
		peca.rotation_degrees.z = 90

	var vasos := _item("vasos")
	for p in [Vector3(-11.6, 0, 0.2), Vector3(11.6, 0, -2.0), Vector3(-11.5, 0, 6.5), Vector3(2.4, 0, 6.5)]:
		Formas.modelo(vasos, "moveis/pottedPlant", p, 2.8)

	var musica := _item("musica")
	for x in [4.6, 11.4]:
		Formas.modelo(musica, "moveis/speaker", Vector3(x, 0, 0.6), 2.0)

	# No jardim, em frente à porta.
	var fonte := _item("fonte")
	fonte.position = Vector3(-2.6, 0, 9.0)
	Formas.cilindro(fonte, 0.95, 1.05, 0.35, Vector3(0, 0.1, 0), Color("cfc8bd"))
	Formas.cilindro(fonte, 0.88, 0.88, 0.04, Vector3(0, 0.28, 0), Color("6fc3dd"))
	Formas.cilindro(fonte, 0.14, 0.1, 0.8, Vector3(0, 0.6, 0), Color("cfc8bd"))
	Formas.cilindro(fonte, 0.2, 0.45, 0.15, Vector3(0, 1.0, 0), Color("6fc3dd"))

	var estatua := _item("estatua")
	estatua.position = Vector3(-9.6, 0, 9.0)
	var ouro := Color("ffc928")
	Formas.caixa(estatua, Vector3(1.0, 0.5, 1.0), Vector3(0, 0.2, 0), Color("cfc8bd"))
	var cao := Node3D.new()
	cao.position.y = 0.45
	estatua.add_child(cao)
	Formas.personagem(cao, "pets/animal-dog", 0.75)
	for m: MeshInstance3D in cao.find_children("*", "MeshInstance3D", true, false):
		m.material_override = Formas.material(ouro)


func _placa(texto: String, posicao: Vector3) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 72
	l.pixel_size = 0.007
	l.modulate = MARROM
	l.outline_size = 0
	l.rotation_degrees.x = -90
	l.position = posicao
	add_child(l)
