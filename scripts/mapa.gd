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
## A clínica ocupa o vão entre o banho e a área comum, depois de comprada.
const MESA := Vector3(2.45, 0, 5.6)
const PONTO_CLINICA := Vector3(2.45, 0, 4.3)
const BALCAO := Rect2(-10.5, 5.6, 3.0, 0.8)
## Por onde os hóspedes entram, no vão do portal.
const PORTA := Vector3(-6.3, 0, 6.4)
const MARROM := Color("8a5a34")
const PAREDE := Color("f4efe6")
const RODAPE := Color("7fa08a")
const CREME := Color("ffffff")
## Meias-paredes entre ambientes. Todas ficam abaixo de PASSAGEM, para sobrar caminho livre.
const PASSAGEM := 3.2
const MEIAS_PAREDES: Array[Rect2] = [
	Rect2(-3.3, 4.6, 0.2, 2.4), Rect2(1.1, 4.6, 0.2, 2.4), Rect2(3.6, 4.2, 0.2, 2.8),
]
const PAREDE_AREA := 3.7
const MANHA := Color("ffe2b0")
const MEIO_DIA := Color("fff1d6")
const TARDE := Color("ffc598")
const CORES_ESPACOS := ["f2b8a8", "a9cfe0", "b8d9b4", "f3dc9c"]

var _bloqueios: Array[Node3D] = []
var _divisorias: Array[Node3D] = []
var _comedouros: Array[Node3D] = []
## Cenário de cada item comprado.
var _itens := {}
## Enfeites que o álbum libera, e as bandeiras dos dias de festa.
var _enfeites := {}
var _festa: Node3D
var _sol: DirectionalLight3D
var _ambiente: Environment
var _espacos := 0
var _tem_clinica := false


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
	if _tem_clinica:
		lista.append(Rect2(MESA.x - 0.75, MESA.z - 0.4, 1.5, 0.8))
	for i in range(1, _espacos + 1):
		lista.append(Rect2(LIMITE.position.x + i * LARGURA_ESPACO - 0.08, -7, 0.16, 2.9))
	if _espacos < Regras.ESPACOS_MAXIMO:
		var x := LIMITE.position.x + _espacos * LARGURA_ESPACO
		lista.append(Rect2(x, -7, LIMITE.end.x - x, 3.0))
	return lista


func atualizar(partida: Partida) -> void:
	_espacos = partida.espacos
	_tem_clinica = "clinica" in partida.itens
	for i in Regras.ESPACOS_MAXIMO:
		_bloqueios[i].visible = i >= partida.espacos
		_comedouros[i].visible = i in partida.comedouros
		if i < _divisorias.size():
			_divisorias[i].visible = i in partida.divisorias
	for id in _itens:
		_itens[id].visible = id in partida.itens
	var ganhos := partida.enfeites()
	for id in _enfeites:
		_enfeites[id].visible = id in ganhos
	_festa.visible = partida.evento() == "festa"


## A luz acompanha o relógio: manhã dourada, meio-dia claro e fim de tarde laranja.
## `parte` vai de 0, na abertura, a 1, no fim do dia.
func iluminar(parte: float, evento: String) -> void:
	_sol.rotation_degrees = Vector3(-46 - 14 * sin(parte * PI), lerpf(-55, 40, parte), 0)
	var cor := MANHA.lerp(MEIO_DIA, minf(1.0, parte * 3.0)) if parte < 0.6 else MEIO_DIA.lerp(TARDE, (parte - 0.6) / 0.4)
	var forca := 0.38 - 0.05 * maxf(0.0, (parte - 0.6) / 0.4)
	var sombra := Color("dfe6f2").lerp(Color("d9c7dc"), maxf(0.0, (parte - 0.6) / 0.4))
	if evento == "chuva":
		cor = cor.lerp(Color("b9cbe0"), 0.75)
		forca *= 0.55
		sombra = sombra.lerp(Color("aebfd6"), 0.6)
	elif evento == "sol":
		forca *= 1.08
	# As cores pastel pedem uma luz um pouco mais neutra e mais forte.
	_sol.light_color = cor.lerp(Color.WHITE, 0.3)
	_sol.light_energy = forca * 1.05
	_ambiente.ambient_light_color = sombra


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
	_montar_enfeites()
	_montar_festa()

	# Só o que aparece e some fica separado; cada grupo desses também vira uma malha.
	var variaveis: Array[Node3D] = []
	variaveis.append_array(_bloqueios)
	variaveis.append_array(_divisorias)
	variaveis.append_array(_comedouros)
	for id: String in _itens:
		variaveis.append(_itens[id])
	for id: String in _enfeites:
		variaveis.append(_enfeites[id])
	variaveis.append(_festa)
	Formas.fundir(self, variaveis)
	for n in variaveis:
		if n != _itens["estatua"]:
			Formas.fundir(n)

	var sol := DirectionalLight3D.new()
	_sol = sol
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
	_ambiente = ambiente.environment
	iluminar(0.0, "calmo")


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
	var folhas := [Color("7fb58a"), Color("a5c77f"), Color("e9b872")]
	var arvores := [Vector3(-15.0, 0, -5), Vector3(-16, 0, 1), Vector3(-14.8, 0, 6), Vector3(15.0, 0, -5), Vector3(16, 0, 1.5),
			Vector3(14.8, 0, 7), Vector3(3.2, 0, 10.8), Vector3(8, 0, 10.4)]
	for i in arvores.size():
		var p: Vector3 = arvores[i]
		Formas.cilindro(self, 0.2, 0.13, 1.4, p + Vector3(0, 0.6, 0), Color("9a7358"))
		for copa: Vector4 in [Vector4(0, 2.0, 0, 1.0), Vector4(0.6, 1.6, 0.3, 0.62), Vector4(-0.5, 1.7, 0.35, 0.62)]:
			Formas.esfera(self, copa.w, p + Vector3(copa.x, copa.y, copa.z), folhas[i % 3])
	# Arbustos, pedras e flores soltas, sempre nos mesmos lugares.
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 11
	for i in 60:
		var p := Vector3(sorteio.randf_range(-19, 19), -0.1, sorteio.randf_range(-8, 14))
		if absf(p.x) < 13.6 and p.z < 8.6 or absf(p.x + 6.3) < 1.8 or Rect2(-11.5, 7.5, 11, 4).has_point(Vector2(p.x, p.z)):
			continue
		if i % 6 == 0:
			Formas.esfera(self, 0.55, p + Vector3(0, 0.25, 0), Color("4d9a58"), Vector3(1, 0.8, 1))
			Formas.esfera(self, 0.4, p + Vector3(0.45, 0.2, 0.15), Color("5fae67"), Vector3(1, 0.8, 1))
		elif i % 6 == 1:
			Formas.esfera(self, 0.28, p + Vector3(0, 0.08, 0), Color("bdb7ab"), Vector3(1.2, 0.6, 1))
		else:
			for j in 3:
				var q := p + Vector3(sorteio.randf_range(-0.35, 0.35), 0, sorteio.randf_range(-0.35, 0.35))
				Formas.caixa(self, Vector3(0.05, 0.3, 0.05), q + Vector3(0, 0.15, 0), Color("4d9a58"))
				Formas.caixa(self, Vector3(0.17, 0.1, 0.17), q + Vector3(0, 0.33, 0), Color(["fff6e6", "ffd45c", "f28fb0", "b79ae0"][i % 4]))
	_montar_cerca()


## Cerca branca em volta do jardim, com um vão no caminho.
func _montar_cerca() -> void:
	for trecho in [[Vector3(-19, 0, 13.5), Vector3(-7.8, 0, 13.5)], [Vector3(-4.8, 0, 13.5), Vector3(19, 0, 13.5)],
			[Vector3(-19, 0, -9), Vector3(-19, 0, 13.5)], [Vector3(19, 0, -9), Vector3(19, 0, 13.5)]]:
		var vai: Vector3 = trecho[1] - trecho[0]
		var meio: Vector3 = (trecho[0] + trecho[1]) / 2.0
		var deitada := Vector3(vai.length(), 0.08, 0.06) if vai.x != 0.0 else Vector3(0.06, 0.08, vai.length())
		for y in [0.2, 0.45]:
			Formas.caixa(self, deitada, meio + Vector3(0, y, 0), CREME)
		var quantas := int(vai.length() / 0.8)
		for i in quantas + 1:
			Formas.caixa(self, Vector3(0.14, 0.75, 0.14), trecho[0] + vai * i / quantas + Vector3(0, 0.27, 0), CREME)


func _enfeite(id: String) -> Node3D:
	var n := Node3D.new()
	add_child(n)
	_enfeites[id] = n
	return n


## Bandeirinhas coloridas em um varal entre dois postes.
func _varal(pai: Node3D, de: Vector3, ate: Vector3, quantas: int) -> void:
	for p in [de, ate]:
		Formas.cilindro(pai, 0.07, 0.07, p.y, Vector3(p.x, p.y / 2.0, p.z), RODAPE)
	var giro := -rad_to_deg(atan2(ate.z - de.z, ate.x - de.x))
	for i in quantas:
		var t := (i + 0.5) / quantas
		var cair := 0.5 * 4.0 * t * (1.0 - t)
		var ponta := PrismMesh.new()
		ponta.size = Vector3(0.34, 0.4, 0.03)
		var b := Formas.peca(pai, ponta, de.lerp(ate, t) - Vector3(0, cair + 0.2, 0), Color(["e4572e", "ffc928", "4f9d69", "3f8fd2", "f28fb0"][i % 5]))
		b.rotation_degrees = Vector3(0, giro, 180)


func _montar_festa() -> void:
	_festa = Node3D.new()
	add_child(_festa)
	_varal(_festa, Vector3(4.1, 2.1, 1.1), Vector3(11.8, 2.1, 1.1), 16)
	_varal(_festa, Vector3(11.8, 2.1, 1.1), Vector3(11.8, 2.1, 6.8), 12)
	for x in [4.2, 11.6]:
		for i in 3:
			var p := Vector3(x + (i - 1) * 0.28, 2.0 + 0.3 * (i % 2), 6.7)
			Formas.caixa(_festa, Vector3(0.02, p.y, 0.02), Vector3(p.x, p.y / 2.0, p.z), CREME)
			Formas.esfera(_festa, 0.26, p, Color(["e4572e", "ffc928", "3f8fd2"][i]), Vector3(1, 1.2, 1))


func _montar_enfeites() -> void:
	var bandeirinhas := _enfeite("bandeirinhas")
	_varal(bandeirinhas, Vector3(-4.6, 1.9, 9.8), Vector3(1.6, 1.9, 9.8), 14)

	var canteiro := _enfeite("canteiro")
	Formas.caixa(canteiro, Vector3(3.4, 0.2, 1.0), Vector3(6.0, 0, 9.4), Color("8a5a34"))
	for i in 7:
		var p := Vector3(4.6 + i * 0.47, 0, 9.4 + 0.25 * (i % 2))
		var alto := 0.8 + 0.2 * (i % 3)
		Formas.caixa(canteiro, Vector3(0.06, alto, 0.06), p + Vector3(0, alto / 2.0, 0), Color("4d9a58"))
		var flor := Formas.cilindro(canteiro, 0.24, 0.24, 0.05, p + Vector3(0, alto, 0.05), Color("ffc928"))
		flor.rotation_degrees.x = 50
		var miolo := Formas.cilindro(canteiro, 0.11, 0.11, 0.08, p + Vector3(0, alto + 0.02, 0.07), Color("6b4226"))
		miolo.rotation_degrees.x = 50

	var lampioes := _enfeite("lampioes")
	for p in [Vector3(-7.9, 0, 9.0), Vector3(-4.7, 0, 9.0), Vector3(-7.9, 0, 12.0), Vector3(-4.7, 0, 12.0)]:
		Formas.cilindro(lampioes, 0.07, 0.06, 1.5, p + Vector3(0, 0.75, 0), Color("4a4038"))
		Formas.caixa(lampioes, Vector3(0.44, 0.4, 0.44), p + Vector3(0, 1.62, 0), Color("ffe08a"))
		Formas.cilindro(lampioes, 0.17, 0.04, 0.16, p + Vector3(0, 1.88, 0), Color("4a4038"))

	var arco := _enfeite("arco")
	for i in 15:
		var a := PI * i / 14.0
		var p := Vector3(-6.3 + 1.7 * cos(a), 0.3 + 2.2 * sin(a), 13.5)
		Formas.esfera(arco, 0.3, p, Color("5aa860"))
		Formas.esfera(arco, 0.14, p + Vector3(0.08, 0.12, 0.22), Color(["f28fb0", "fff6e6", "ffd45c"][i % 3]))

	var casinha := _enfeite("coreto")
	var c := Vector3(10.4, 0, 9.6)
	Formas.caixa(casinha, Vector3(1.4, 1.0, 1.3), c + Vector3(0, 0.5, 0), Color("ffc928"))
	Formas.caixa(casinha, Vector3(0.6, 0.7, 0.05), c + Vector3(0, 0.35, 0.66), Color("6b4226"))
	for lado in [-1, 1]:
		var agua := Formas.caixa(casinha, Vector3(1.1, 0.1, 1.6), c + Vector3(lado * 0.42, 1.25, 0), Color("c4562f"))
		agua.rotation_degrees.z = -lado * 38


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
	for p in [Vector3(-11.6, 0, 0.2), Vector3(11.6, 0, -2.0), Vector3(-11.5, 0, 6.5), Vector3(-3.8, 0, 6.4)]:
		Formas.modelo(vasos, "moveis/pottedPlant", p, 2.8)

	var musica := _item("musica")
	for x in [4.6, 11.4]:
		Formas.modelo(musica, "moveis/speaker", Vector3(x, 0, 0.6), 2.0)

	_montar_clinica()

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
	Formas.animar(Personagens.pet(cao, "cao", 0), "idle")
	for m: MeshInstance3D in cao.find_children("*", "MeshInstance3D", true, false):
		m.material_override = Formas.material(ouro)


## A mesa de atendimento e o que cada compra da clínica acrescenta em volta dela.
func _montar_clinica() -> void:
	var azul := Color("5fb3b0")
	var vermelho := Color("d6392f")
	var clinica := _item("clinica")
	Formas.piso(clinica, "azulejo", Rect2(1.3, 3.4, 2.3, 3.6), 0.025, 1.4)
	Formas.caixa(clinica, Vector3(1.1, 0.7, 0.55), MESA + Vector3(0, 0.35, 0), CREME)
	Formas.caixa(clinica, Vector3(1.5, 0.1, 0.8), MESA + Vector3(0, 0.75, 0), azul)
	Formas.caixa(clinica, Vector3(0.55, 0.55, 0.06), Vector3(1.75, 1.3, 6.93), CREME)
	Formas.cilindro(clinica, 0.05, 0.05, 1.1, Vector3(1.75, 0.55, 6.93), RODAPE)
	# A cruz fica deitada no alto da placa, virada para a câmera.
	for medida in [Vector3(0.62, 0.05, 0.2), Vector3(0.2, 0.05, 0.62)]:
		Formas.caixa(clinica, medida, Vector3(1.75, 1.62, 6.9), vermelho)
	_placa("Clínica", Vector3(2.45, 0.05, 3.7), clinica)

	var tratamento := _item("tratamento")
	Formas.caixa(tratamento, Vector3(0.5, 0.95, 0.9), Vector3(3.3, 0.47, 6.4), CREME)
	Formas.caixa(tratamento, Vector3(0.56, 0.06, 0.96), Vector3(3.3, 0.97, 6.4), azul)
	for i in 3:
		Formas.cilindro(tratamento, 0.08, 0.08, 0.24, Vector3(3.3, 1.12, 6.12 + i * 0.27), [Color("e58a2b"), Color("9a6fc0"), Color("4f9d69")][i])

	# O giroflex das emergências, na ponta da meia-parede.
	var pronto := _item("pronto_socorro")
	Formas.cilindro(pronto, 0.2, 0.2, 0.08, Vector3(1.2, 1.04, 4.6), Color("4a4038"))
	Formas.esfera(pronto, 0.18, Vector3(1.2, 1.18, 4.6), vermelho)

	# Luminária de atendimento sobre a mesa.
	var equipamento := _item("equipamento")
	Formas.cilindro(equipamento, 0.05, 0.05, 1.9, Vector3(1.55, 0.95, 5.95), Color("9aa5ab"))
	Formas.caixa(equipamento, Vector3(0.5, 0.05, 0.05), Vector3(1.78, 1.88, 5.95), Color("9aa5ab"))
	Formas.cilindro(equipamento, 0.24, 0.14, 0.12, Vector3(2.0, 1.85, 5.95), Color("ffe9a8"))

	var purificador := _item("purificador")
	Formas.caixa(purificador, Vector3(0.55, 1.1, 0.45), Vector3(11.6, 0.55, 3.8), CREME)
	for i in 4:
		Formas.caixa(purificador, Vector3(0.06, 0.06, 0.34), Vector3(11.32, 0.35 + i * 0.17, 3.8), azul)
	Formas.caixa(purificador, Vector3(0.4, 0.04, 0.3), Vector3(11.6, 1.12, 3.8), azul)

	var recuperacao := _item("recuperacao")
	Formas.cilindro(recuperacao, 0.5, 0.45, 0.16, Vector3(2.45, 0.08, 6.5), Color("f28fb0"))
	Formas.cilindro(recuperacao, 0.33, 0.33, 0.04, Vector3(2.45, 0.17, 6.5), Color("fff1f5"))

	# Armários dos funcionários, na parede da recepção.
	var armarios := _item("sala_equipe")
	for i in 3:
		Formas.caixa(armarios, Vector3(0.4, 1.5, 0.6), Vector3(-11.8, 0.75, 2.0 + i * 0.64), Color(["3f8fd2", "4f9d69", "e0a526"][i]))
		Formas.caixa(armarios, Vector3(0.05, 0.16, 0.06), Vector3(-11.58, 0.8, 2.2 + i * 0.64), CREME)

	# Cinco estrelas douradas na beira do telhado.
	var estrelas := _item("estrelas")
	for i in 5:
		for giro in [0, 36, 72, 108, 144]:
			var raio := Formas.caixa(estrelas, Vector3(0.2, 0.62, 0.1), Vector3(-1.8 + i * 0.9, 3.15, -6.7), Color("ffc928"))
			raio.rotation_degrees = Vector3(-35, 0, 0)
			raio.rotate_object_local(Vector3.BACK, deg_to_rad(giro))


func _placa(texto: String, posicao: Vector3, pai: Node3D = self) -> void:
	var l := Label3D.new()
	l.text = texto
	l.font_size = 72
	l.pixel_size = 0.007
	l.modulate = MARROM
	l.outline_size = 0
	l.rotation_degrees.x = -90
	l.position = posicao
	pai.add_child(l)
