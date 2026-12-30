class_name Mapa
extends Node3D
## O prédio: posições, obstáculos e cenário.

const LIMITE := Rect2(-12, -7, 24, 14)
const LARGURA_ESPACO := 3.0
const FRENTE_ESPACOS := -4.0
const CORREDOR := -3.0
## A grade da frente de cada espaço, com um portão no meio.
const GRADE := -4.1
const ALTURA_GRADE := 0.65
const VAO_PORTAO := 1.3
## Dentro de cada espaço, a partir do centro: a cama ao fundo, a comida e o banheiro nos cantos da frente.
const CAMA := Vector3(0, 0, -0.35)
const POTES := Vector3(1.0, 0, 0.95)
const BANHEIRO := Vector3(-1.0, 0, 0.92)
## Onde o pet para: ao lado dos potes, virado para eles, e em cima do banheiro.
const PARADA := {"cama": Vector3(0, 0.1, -0.4), "comer": Vector3(0.5, 0, 0.45), "beber": Vector3(0.45, 0, 0.95), "banheiro": Vector3(-0.85, 0.06, 0.9)}
const OLHAR := {"cama": Vector3(-0.2, 0, 1), "comer": Vector3(0.75, 0, 0.6), "beber": Vector3(0.75, 0, 0.3), "banheiro": Vector3(1, 0, 0.25)}
const AREA := Rect2(4.0, 1.0, 7.5, 5.5)
## O terreno ao lado: a passagem na parede leste, a escola ao fundo e o parque na frente.
const LIMITE_LESTE := 21.3
const PAREDE_LESTE := 12.15
const PASSAGEM_LESTE := -2.2
const VAO_LESTE := 1.8
## A ala oeste: quatro espaços que continuam a fileira do prédio, com um corredor na frente.
const LIMITE_OESTE := -24.3
const PAREDE_OESTE := -12.15
const PASSAGEM_OESTE := -3.0
const VAO_OESTE := 1.8
const FRENTE_ALA := -0.7
const ESCOLA := Rect2(14.4, -6.8, 6.8, 6.4)
const PARQUE := Rect2(14.4, 0.4, 6.8, 6.4)
const PONTO_AULA := Vector3(15.0, 0, -2.5)
const RAMPA := Vector3(18.3, 0.8, -5.5)
const COMPRIMENTO_RAMPA := 2.6
const SALTOS := [17.4, 19.0]
const LINHA_SALTOS := -1.4
const BALIZAS := [-4.5, -3.7, -2.9]
const LINHA_BALIZAS := 16.2
## A volta que o pet dá na aula: os dois saltos, a rampa e as balizas.
const PERCURSO: Array[Vector3] = [
	Vector3(16.2, 0, -1.4), Vector3(17.0, 0, -1.4), Vector3(17.4, 0.6, -1.4), Vector3(17.8, 0, -1.4),
	Vector3(18.6, 0, -1.4), Vector3(19.0, 0.6, -1.4), Vector3(19.4, 0, -1.4), Vector3(20.4, 0, -1.8),
	Vector3(20.7, 0, -4.6), Vector3(19.7, 0, -5.5), Vector3(18.3, 0.86, -5.5), Vector3(16.9, 0, -5.5),
	Vector3(16.3, 0, -5.2), Vector3(16.6, 0, -4.5), Vector3(15.8, 0, -3.7), Vector3(16.6, 0, -2.9), Vector3(16.0, 0, -2.1),
]
## Onde os pets brincam, e por onde se chega a cada lugar.
const AREAS: Array[Rect2] = [AREA, Rect2(14.7, 0.7, 6.3, 5.9)]
const ENTRADA_AREA: Array[Vector3] = [Vector3(5.25, 0, 3.75), Vector3(15.7, 0, 3.6)]
## A máquina de carinho, entre o túnel e a bola, para onde o pet fica virado nela e a altura da almofada.
const MAQUINA := Vector3(9.0, 0, 6.3)
const GIRO_MAQUINA := 1.2
const ALTURA_ALMOFADA := 0.2
## A altura da mão parada e a das costas de cada pet na almofada.
const MAO_PARADA := 1.35
const COSTAS := {"cao": 1.0, "gato": 0.95, "passaro": 0.7, "hamster": 0.6}
## A base do aspirador robô, encostada na meia-parede do banho, e para onde ele fica virado nela.
const BASE_ASPIRADOR := Vector3(-3.75, 0, 5.2)
const GIRO_BASE := -PI / 2.0
const BANHEIRA := Vector3(-1, 0, 5.2)
const PONTO_BANHO := Vector3(-1, 0, 3.8)
## A clínica ocupa o vão entre o banho e a área comum, depois de comprada.
const MESA := Vector3(2.45, 0, 5.6)
const PONTO_CLINICA := Vector3(2.45, 0, 4.3)
## A sala de castração fica junto da parede oeste, entre a recepção e os espaços.
const MESA_CASTRACAO := Vector3(-11.45, 0, -0.65)
const PONTO_CASTRACAO := Vector3(-10.35, 0, -0.65)
const CONTORNO_MESA := -10.5
## Onde o pet é atendido em cada sala, e de onde a pessoa o atende.
const SALAS := {
	"clinica": {"mesa": MESA, "ponto": PONTO_CLINICA},
	"castracao": {"mesa": MESA_CASTRACAO, "ponto": PONTO_CASTRACAO},
}
## De onde vêm os chamados da noite que não são de um pet.
const ONDE_CHAMA := {"telefone": Vector3(-9.0, 0, 6.0), "torneira": BANHEIRA}
const BALCAO := Rect2(-10.5, 5.6, 3.0, 0.8)
## Por onde os hóspedes entram, no vão do portal.
const PORTA := Vector3(-6.3, 0, 6.4)
## Altura do poleiro, onde o pássaro descansa em cima da cama dos outros.
const POLEIRO := 0.72
const ALTURA_VIVEIRO := 1.5
const ALTURA_TABUA := 0.3
const COR_TABUA := Color("8ccfe0")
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
## Por onde o aspirador contorna as meias-paredes, em z.
const PONTA := 3.7
const MANHA := Color("ffe2b0")
const MEIO_DIA := Color("fff1d6")
const TARDE := Color("ffc598")
const LUAR := Color("7f9be0")
const SOMBRA_NOITE := Color("5a6cab")
const CEU := Color("9cc48f")
const CEU_NOITE := Color("1f2b45")
const CORES_ESPACOS := ["f2b8a8", "a9cfe0", "b8d9b4", "f3dc9c"]

var _bloqueios: Array[Node3D] = []
var _divisorias: Array[Node3D] = []
var _comedouros: Array[Node3D] = []
var _grades: Array[Node3D] = []
## As duas folhas do portão de cada espaço, e quanto ele está aberto, de 0 a 1.
var _portoes: Array[Array] = []
var _abertura: Array[float] = []
var _racoes: Array[Node3D] = []
## A água de cada pote, que some quando o pet pede mais.
var _aguas: Array[Node3D] = []
## Em cada espaço, a mobília de cada tipo de hóspede. "cama" serve a cães, gatos e ao espaço vazio.
var _mobilias: Array[Dictionary] = []
var _macias: Array[Node3D] = []
## Em cada espaço, o banheiro de cada espécie: aparece o do hóspede.
var _banheiros: Array[Dictionary] = []
## Cenário de cada item comprado.
var _itens := {}
## Enfeites que o álbum libera, e as bandeiras dos dias de festa.
var _enfeites := {}
var _festa: Node3D
var _sol: DirectionalLight3D
var _ambiente: Environment
## Luzes que só acendem de noite: a lanterna da ronda e a luminária da recepção.
var _lanterna: OmniLight3D
var _luminaria: OmniLight3D
var _espacos := 0
var _tem_clinica := false
## É de todos os mapas porque `desvio` não depende de um: sem a sala, os caminhos ficam como eram.
static var _tem_castracao := false
var _tem_terreno := false
var _tem_ala := false
var _tem_maquina := false
var _tem_escola := false
var _tem_fazenda := false
var _tem_fabrica := false
var fazenda: Fazenda
var fabrica: Fabrica
## O que há a leste do terreno até a fazenda ser comprada: a cerca, as árvores e a placa de venda.
var _beira_leste: Node3D
## O jardim do lado leste, que dá lugar ao terreno, e o que mostra cada lote ainda vazio.
var _jardim_leste: Node3D
## O jardim do lado oeste, que dá lugar à ala das caminhas.
var _jardim_oeste: Node3D
var _lotes := {}
## O banco que fica no lugar da sala de castração até ela ser comprada.
var _banco: Node3D
## O braço da máquina de carinho, com a mão, e há quantos segundos ele afaga alguém.
var _braco: Node3D
var _afago := 0.0
## A luz acesa nos aparelhos de ar, para cada modo ligado: -1 frio e 1 quente.
var _luzes_do_ar := {}


## Os do prédio vão da esquerda para a direita; os da ala, da passagem para o fundo.
static func centro_espaco(i: int) -> Vector3:
	if i >= Regras.ESPACOS_PREDIO:
		return Vector3(PAREDE_OESTE - 0.15 - LARGURA_ESPACO * (i - Regras.ESPACOS_PREDIO + 0.5), 0, -5.7)
	return Vector3(LIMITE.position.x + LARGURA_ESPACO * (i + 0.5), 0, -5.7)


## Índice do espaço que contém o ponto, ou -1. Inclui a entrada, logo à frente.
static func espaco_em(p: Vector3) -> int:
	if p.z > CORREDOR + 0.2 or p.x > PAREDE_LESTE:
		return -1
	if p.x < PAREDE_OESTE:
		return clampi(Regras.ESPACOS_PREDIO + int((PAREDE_OESTE - 0.15 - p.x) / LARGURA_ESPACO), Regras.ESPACOS_PREDIO, Regras.ESPACOS_MAXIMO - 1)
	return clampi(int((p.x - LIMITE.position.x) / LARGURA_ESPACO), 0, Regras.ESPACOS_PREDIO - 1)


## Índice em AREAS do lugar de brincar que contém o ponto, ou -1.
static func area_em(p: Vector3) -> int:
	for i in AREAS.size():
		if AREAS[i].has_point(Vector2(p.x, p.z)):
			return i
	return -1


## Onde o pet está depois de fazer a parte dada do percurso, de 0 a 1.
static func no_percurso(parte: float) -> Vector3:
	var total := 0.0
	for i in PERCURSO.size() - 1:
		total += PERCURSO[i].distance_to(PERCURSO[i + 1])
	var falta := total * parte
	for i in PERCURSO.size() - 1:
		var trecho := PERCURSO[i].distance_to(PERCURSO[i + 1])
		if falta <= trecho:
			return PERCURSO[i].lerp(PERCURSO[i + 1], falta / trecho)
		falta -= trecho
	return PERCURSO[-1]


static func vaga_recepcao(i: int) -> Vector3:
	return Vector3(-11.0 + 1.5 * (i % 4), 0, 1.6 + 1.6 * floorf(i / 4.0))


static func ponto_do_espaco(i: int, onde: Vector3) -> Vector3:
	return centro_espaco(i) + onde


## Entrar e sair de um espaço, só pelo portão. Devolve o próximo ponto a mirar.
static func pelo_portao(de: Vector3, para: Vector3) -> Vector3:
	var saindo := de.z < GRADE + 0.2 and de.x < PAREDE_LESTE
	var entrando := para.z < GRADE and para.x < PAREDE_LESTE
	if saindo and not (entrando and espaco_em(de) == espaco_em(para)):
		var x := centro_espaco(espaco_em(de)).x
		return Vector3(x, 0, CORREDOR if absf(de.x - x) < 0.25 else minf(de.z, GRADE - 0.65))
	if entrando and de.z > GRADE - 0.4:
		var x := centro_espaco(espaco_em(para)).x
		return Vector3(x, 0, GRADE - 0.5 if absf(de.x - x) < 0.25 else CORREDOR)
	return para


## Entre o prédio e o que fica a leste ou a oeste, só pelas passagens. Devolve o próximo ponto a mirar.
static func pela_passagem(de: Vector3, para: Vector3) -> Vector3:
	if maxf(de.x, para.x) > Fazenda.CERCA:
		para = _pela_parede(de, para, 1.0, Vector2(Fazenda.CERCA, Fazenda.PORTEIRA), Fazenda.VAO)
	para = _pela_parede(de, para, 1.0, Vector2(PAREDE_LESTE, PASSAGEM_LESTE), VAO_LESTE)
	return _pela_parede(de, para, -1.0, Vector2(PAREDE_OESTE, PASSAGEM_OESTE), VAO_OESTE)


## `lado` diz para onde fica o lado de fora, e `passagem` é o meio do vão, em x e z.
static func _pela_parede(de: Vector3, para: Vector3, lado: float, passagem: Vector2, vao: float) -> Vector3:
	var fora := (para.x - passagem.x) * lado > 0.0
	var no_vao := absf(de.z - passagem.y) < 0.3 and absf(de.x - passagem.x) < 1.2
	if ((de.x - passagem.x) * lado > 0.0) == fora:
		# Quem ainda está no meio do vão termina de sair antes de virar.
		no_vao = absf(de.z - passagem.y) < vao / 2.0 and absf(de.x - passagem.x) < 0.6
		if not no_vao:
			return para
	elif not no_vao:
		fora = not fora
	return Vector3(passagem.x + lado * (0.9 if fora else -0.9), 0, passagem.y)


## Próximo ponto a mirar para ir de um lugar a outro sem atravessar paredes nem grades.
static func desvio(de: Vector3, para: Vector3) -> Vector3:
	para = pela_passagem(de, para)
	if de.x > PAREDE_LESTE:
		# Uma cerca separa a escola do parque: passa-se pelo caminho de pedra.
		if para.x > PAREDE_LESTE and (de.z < 0.0) != (para.z < 0.0):
			return Vector3(13.4, 0, de.z if de.x > 14.0 else para.z)
		return para
	var mira := pelo_portao(de, para)
	if de.z < GRADE + 0.2 and mira != para:
		return mira
	# Para entrar ou sair do fundo da área comum, dá a volta na meia-parede.
	if (de.x < PAREDE_AREA) != (para.x < PAREDE_AREA) and maxf(de.z, para.z) > PASSAGEM + 0.5:
		if de.z > PASSAGEM + 0.2:
			return Vector3(de.x, 0, PASSAGEM)
		return Vector3(para.x, 0, PASSAGEM)
	return _em_volta_da_mesa(de, mira)


## O aspirador para bem perto das meias-paredes do banho e da clínica: se uma delas está
## no caminho, ele passa pela ponta. Devolve o próximo ponto a mirar.
static func pela_ponta(de: Vector3, para: Vector3) -> Vector3:
	for parede in MEIAS_PAREDES:
		var x := parede.get_center().x
		if (de.x < x) != (para.x < x) and lerpf(de.z, para.z, (x - de.x) / (para.x - de.x)) > PONTA + 0.2:
			return Vector3(de.x if de.z > PONTA + 0.1 else para.x, 0, PONTA)
	return para


## A mesa de castração encosta na parede: quem passaria por cima dela dá a volta pelo lado de dentro.
static func _em_volta_da_mesa(de: Vector3, para: Vector3) -> Vector3:
	var z := MESA_CASTRACAO.z
	if not _tem_castracao or (de.z > z) == (para.z > z):
		return para
	if lerpf(de.x, para.x, (z - de.z) / (para.z - de.z)) > CONTORNO_MESA - 0.05:
		return para
	return Vector3(CONTORNO_MESA, 0, de.z if de.x < CONTORNO_MESA - 0.1 else para.z)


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
	var leste := LIMITE.end.x
	if _tem_fazenda:
		leste = Fabrica.LIMITE if _tem_fabrica else Fazenda.LIMITE
	elif _tem_terreno:
		leste = LIMITE_LESTE
	q.x = clampf(q.x, (LIMITE_OESTE if _tem_ala else LIMITE.position.x) + raio, leste - raio)
	q.y = clampf(q.y, LIMITE.position.y + raio, LIMITE.end.y - raio)
	return Vector3(q.x, 0, q.y)


func _obstaculos() -> Array[Rect2]:
	var lista: Array[Rect2] = [BALCAO, Rect2(BANHEIRA.x - 1.0, BANHEIRA.z - 0.6, 2.0, 1.2)]
	lista.append_array(MEIAS_PAREDES)
	if _tem_clinica:
		lista.append(Rect2(MESA.x - 0.75, MESA.z - 0.4, 1.5, 0.8))
	if _tem_castracao:
		lista.append(Rect2(-12, MESA_CASTRACAO.z - 0.7, 1.0, 1.4))
	if _tem_maquina:
		lista.append(Rect2(MAQUINA.x - 0.8, 5.85, 1.6, 1.15))  # Até a parede: atrás não cabe ninguém.
	if _tem_terreno:
		var vao := PASSAGEM_LESTE - VAO_LESTE / 2.0
		lista.append(Rect2(12.0, -7, 0.3, vao + 7.0))
		lista.append(Rect2(12.0, vao + VAO_LESTE, 0.3, 7.0 - vao - VAO_LESTE))
		lista.append(Rect2(14.4, -0.08, 7.0, 0.16))
	if _tem_fazenda:
		# Só se anda no caminho do meio; os cercados ficam dos dois lados.
		var caminho := Fazenda.CAMINHO
		if _tem_fabrica:
			caminho.end.x = Fabrica.LIMITE
		var vao := Fazenda.PORTEIRA - Fazenda.VAO / 2.0
		lista.append(Rect2(Fazenda.CERCA - 0.08, -7, 0.16, vao + 7.0))
		lista.append(Rect2(Fazenda.CERCA - 0.08, vao + Fazenda.VAO, 0.16, 7.0 - vao - Fazenda.VAO))
		lista.append(Rect2(caminho.position.x, -7, caminho.size.x, caminho.position.y + 7.0))
		lista.append(Rect2(caminho.position.x, caminho.end.y, caminho.size.x, 7.0 - caminho.end.y))
	if _tem_escola:
		lista.append(Rect2(RAMPA.x - COMPRIMENTO_RAMPA / 2.0, RAMPA.z - 0.5, COMPRIMENTO_RAMPA, 1.0))
	if _tem_ala:
		var vao := PASSAGEM_OESTE - VAO_OESTE / 2.0
		lista.append(Rect2(-12.3, -7, 0.3, vao + 7.0))
		lista.append(Rect2(-12.3, vao + VAO_OESTE, 0.3, 7.0 - vao - VAO_OESTE))
		lista.append(Rect2(LIMITE_OESTE, FRENTE_ALA, -12.3 - LIMITE_OESTE, 7.0 - FRENTE_ALA))
	var lado := (LARGURA_ESPACO - VAO_PORTAO) / 2.0
	for i in _espacos:
		var x := centro_espaco(i).x - LARGURA_ESPACO / 2.0
		# A divisa com o próximo espaço: à direita no prédio, à esquerda na ala.
		lista.append(Rect2(x - 0.08 + (LARGURA_ESPACO if i < Regras.ESPACOS_PREDIO else 0.0), -7, 0.16, 2.9))
		lista.append(Rect2(x, GRADE - 0.05, lado, 0.1))
		lista.append(Rect2(x + LARGURA_ESPACO - lado, GRADE - 0.05, lado, 0.1))
	if _espacos < Regras.ESPACOS_PREDIO:
		var x := LIMITE.position.x + _espacos * LARGURA_ESPACO
		lista.append(Rect2(x, -7, LIMITE.end.x - x, 3.0))
	if _tem_ala and _espacos < Regras.ESPACOS_MAXIMO:
		lista.append(Rect2(LIMITE_OESTE, -7, centro_espaco(_espacos).x + LARGURA_ESPACO / 2.0 - LIMITE_OESTE, 3.0))
	return lista


## Até onde a câmera segue o jogador para a esquerda.
func camera_de() -> float:
	return -18.0 if _tem_ala else -7.0


## Até onde a câmera segue o jogador para a frente: com o táxi, a vaga dele aparece.
func camera_frente() -> float:
	return 4.9 if _itens["taxi"].visible else 3.5


## Até onde a câmera segue o jogador para a direita.
func camera_ate() -> float:
	if _tem_fazenda:
		return 57.0 if _tem_fabrica else 45.0
	return 14.0 if _tem_terreno else 7.0


func atualizar(partida: Partida) -> void:
	_espacos = partida.espacos
	_tem_clinica = "clinica" in partida.itens
	_tem_castracao = "castracao" in partida.itens
	_tem_maquina = "carinho" in partida.itens
	_banco.visible = not _tem_castracao
	_tem_terreno = "terreno" in partida.itens
	_tem_escola = "adestramento" in partida.itens
	_tem_ala = "ala" in partida.itens
	_tem_fazenda = "fazenda" in partida.itens
	_tem_fabrica = "fabrica" in partida.itens
	fazenda.mostrar_beira(not _tem_fabrica)
	_beira_leste.visible = _tem_terreno and not _tem_fazenda
	_jardim_leste.visible = not _tem_terreno
	_jardim_oeste.visible = not _tem_ala
	for id in _lotes:
		_lotes[id].visible = _tem_terreno and not id in partida.itens
	for i in Regras.ESPACOS_MAXIMO:
		_bloqueios[i].visible = i >= partida.espacos
		_comedouros[i].visible = i in partida.comedouros
		_grades[i].visible = i < partida.espacos
		_macias[i].visible = i < partida.espacos
		if i < _divisorias.size():
			_divisorias[i].visible = i in partida.divisorias
	for id in _itens:
		_itens[id].visible = id in partida.itens
	var ganhos := partida.enfeites()
	for id in _enfeites:
		_enfeites[id].visible = id in ganhos
	_festa.visible = partida.evento() == "festa"


## O que muda nos espaços ao longo do dia: portões, ração e água nos potes e o banheiro de cada hóspede.
func arrumar_espacos(pets: Array[Pet], outros: Array[Node3D], dt: float) -> void:
	if _tem_fazenda:
		fazenda.mover(dt)
	if _tem_fabrica:
		fabrica.mover(dt)
	_mover_braco(pets, dt)
	var andando: Array[Node3D] = []
	andando.append_array(pets)
	andando.append_array(outros)
	for i in _espacos:
		var x := centro_espaco(i).x
		var alguem := andando.any(func(n: Node3D) -> bool:
			return absf(n.position.x - x) < 0.6 and n.position.z > GRADE - 0.9 and n.position.z < GRADE + 0.7)
		_abertura[i] = move_toward(_abertura[i], 1.0 if alguem else 0.0, dt * 5.0)
		_portoes[i][0].rotation.y = _abertura[i] * PI / 2.0
		_portoes[i][1].rotation.y = -_abertura[i] * PI / 2.0
		var dono: Pet = null
		for p in pets:
			if p.espaco == i:
				dono = p
		_racoes[i].visible = dono != null and dono.tem_racao()
		_aguas[i].visible = dono == null or not dono.pendente("agua")
		for especie: String in _banheiros[i]:
			_banheiros[i][especie].visible = dono != null and dono.hospede.especie == especie
		_mobiliar(i, dono.hospede.especie if dono != null else "")


## A mão desce até as costas do pet e vai e volta. Sem ninguém, sobe e para no meio.
func _mover_braco(pets: Array[Pet], dt: float) -> void:
	var altura := MAO_PARADA
	for p in pets:
		if p.na_almofada:
			altura = COSTAS[p.hospede.especie]
	_afago = _afago + dt if altura < MAO_PARADA else 0.0
	_braco.position.y = move_toward(_braco.position.y, altura, dt * 2.0)
	_braco.rotation.y = lerpf(_braco.rotation.y, 0.45 * sin(_afago * 5.0), minf(1.0, dt * 10.0))


func _mobiliar(i: int, especie: String) -> void:
	var qual := especie if _mobilias[i].has(especie) else "cama"
	for tipo: String in _mobilias[i]:
		_mobilias[i][tipo].visible = tipo == qual
	_macias[i].visible = qual == "cama"
	for folha: Node3D in _portoes[i]:
		folha.get_node("Tabua").visible = qual == "hamster"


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


## Põe a noite por cima da luz que `iluminar` deixou. `noite` vai de 0 a 1.
func escurecer(noite: float, ronda: Vector3) -> void:
	_sol.light_color = _sol.light_color.lerp(LUAR, noite)
	_sol.light_energy = lerpf(_sol.light_energy, 0.16, noite)
	_ambiente.ambient_light_color = _ambiente.ambient_light_color.lerp(SOMBRA_NOITE, noite)
	fazenda.dormindo = noite > 0.5
	_ambiente.background_color = CEU.lerp(CEU_NOITE, noite)
	for luz: OmniLight3D in [_lanterna, _luminaria]:
		luz.visible = noite > 0.0
		luz.light_energy = noite
	_lanterna.position = ronda + Vector3(0.4, 1.5, 0.3)


func _luz_da_noite(onde: Vector3, alcance: float) -> OmniLight3D:
	var l := OmniLight3D.new()
	l.light_color = Color("ffc36b")
	l.omni_range = alcance
	l.position = onde
	l.visible = false
	add_child(l)
	return l


func _ready() -> void:
	_jardim_leste = Node3D.new()
	add_child(_jardim_leste)
	_jardim_oeste = Node3D.new()
	add_child(_jardim_oeste)
	_montar_predio()
	_montar_ala()

	for i in Regras.ESPACOS_MAXIMO:
		var c := centro_espaco(i)
		var dono: Node3D = self if i < Regras.ESPACOS_PREDIO else _itens["ala"]
		var cor := Color(CORES_ESPACOS[i % CORES_ESPACOS.size()])
		Formas.caixa(dono, Vector3(2.8, 0.03, 2.8), Vector3(c.x, 0.01, -5.5), cor.lightened(0.45))
		_montar_quarto(dono, c.x, cor)
		Formas.modelo(dono, "moveis/rugRound", c + CAMA + Vector3(0, 0.03, 0), 1.7)
		# A cama simples, que as caminhas macias cobrem quando compradas.
		var cama := Node3D.new()
		cama.position = c
		dono.add_child(cama)
		Formas.cilindro(cama, 0.78, 0.7, 0.12, CAMA + Vector3(0, 0.08, 0), Color("9c7a5b"))
		Formas.cilindro(cama, 0.56, 0.56, 0.03, CAMA + Vector3(0, 0.14, 0), Color("f6ead6"))
		_mobilias.append({"cama": cama, "passaro": _montar_viveiro(dono, c), "hamster": _montar_toca(dono, c)})
		# A grade entre este espaço e o vizinho da esquerda, no prédio, ou da direita, na ala.
		if i > 0 and i != Regras.ESPACOS_PREDIO:
			var divisa := c.x - 1.5 if i < Regras.ESPACOS_PREDIO else c.x + 1.5
			_grade(dono, Vector3(divisa, 0, -6.9), Vector3(divisa, 0, GRADE))
			Formas.caixa(dono, Vector3(0.2, 0.8, 0.2), Vector3(divisa, 0.4, GRADE), RODAPE)
		_montar_frente(dono, c.x)
		_montar_potes(_grades[i], c + POTES)
		_montar_banheiros(dono, c + BANHEIRO)
		var numero := Label3D.new()
		numero.text = str(i + 1)
		numero.font_size = 80
		numero.pixel_size = 0.006
		numero.modulate = MARROM
		numero.outline_size = 0
		numero.position = Vector3(c.x + 0.75, 1.55, -6.88)
		dono.add_child(numero)

		var comedouro := Node3D.new()
		comedouro.position = Vector3(c.x + 1.17, 0, -5.4)
		dono.add_child(comedouro)
		Formas.caixa(comedouro, Vector3(0.42, 0.8, 0.42), Vector3(0, 0.4, 0), Color("4f7ea8"))
		Formas.cilindro(comedouro, 0.16, 0.22, 0.3, Vector3(0, 0.95, 0), Color("f2c14e"))
		_comedouros.append(comedouro)

		var bloqueio := Node3D.new()
		bloqueio.position = Vector3(c.x, 0, -5.5)
		dono.add_child(bloqueio)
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
			divisoria.position = Vector3(c.x + (1.5 if i < Regras.ESPACOS_PREDIO else -1.5), 0, -5.6)
			dono.add_child(divisoria)
			Formas.caixa(divisoria, Vector3(0.18, 1.6, 2.8), Vector3(0, 0.8, 0), Color("7a9e7e"))
			_divisorias.append(divisoria)

	# Recepção
	Formas.modelo(self, "moveis/rugRectangle", Vector3(-8.8, 0.01, 2.5), 3.9)
	for i in 3:
		Formas.modelo(self, "moveis/kitchenBar", Vector3(-9.99 + i * 0.99, 0, 6), 2.3, 180)
	Formas.modelo(self, "moveis/computerScreen", Vector3(-9.7, 0.96, 6), 1.6)
	Formas.modelo(self, "moveis/plantSmall1", Vector3(-8.1, 0.96, 6), 1.9)
	_banco = Formas.modelo(self, "moveis/bench", Vector3(-11.6, 0, -1.4), 2.2, 90)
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
	_montar_ar()

	# Só o que aparece e some fica separado; cada grupo desses também vira uma malha.
	var variaveis: Array[Node3D] = []
	variaveis.append_array(_bloqueios)
	variaveis.append_array(_divisorias)
	variaveis.append_array(_comedouros)
	variaveis.append_array(_grades)
	variaveis.append_array(_racoes)
	variaveis.append_array(_aguas)
	variaveis.append_array(_macias)
	for i in Regras.ESPACOS_MAXIMO:
		variaveis.append_array(_portoes[i])
		variaveis.append_array(_banheiros[i].values())
		variaveis.append_array(_mobilias[i].values())
		for folha: Node3D in _portoes[i]:
			variaveis.append(folha.get_node("Tabua"))
	for id: String in _itens:
		variaveis.append(_itens[id])
	for id: String in _enfeites:
		variaveis.append(_enfeites[id])
	variaveis.append(_banco)
	variaveis.append(_braco)
	variaveis.append(_festa)
	variaveis.append_array(_luzes_do_ar.values())
	variaveis.append(_jardim_leste)
	variaveis.append(_beira_leste)
	variaveis.append(_jardim_oeste)
	variaveis.append_array(_lotes.values())
	Formas.fundir(self, variaveis)
	for n in variaveis:
		if n != _itens["estatua"] and n != fazenda and n != fabrica:
			Formas.fundir(n, variaveis)

	var sol := DirectionalLight3D.new()
	_sol = sol
	sol.shadow_enabled = true
	sol.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL
	sol.directional_shadow_max_distance = 32.0
	add_child(sol)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.background_color = CEU
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color("dfe6f2")
	ambiente.environment.ambient_light_energy = 0.28
	add_child(ambiente)
	_ambiente = ambiente.environment
	_lanterna = _luz_da_noite(Vector3.ZERO, 6.0)
	_luminaria = _luz_da_noite(Vector3(-11.2, 1.7, 4.9), 5.0)
	iluminar(0.0, "calmo")


func _montar_predio() -> void:
	Formas.piso(self, "grama", Rect2(-36, -25, 112, 50), -0.11, 5.0)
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
		var dono := _jardim_oeste if lado < 0 else _jardim_leste
		_lateral(dono, lado * 12.15, -7.15, 7.15)
		for z in [-7.1, 7.1]:
			Formas.caixa(self, Vector3(0.55, 1.35, 0.55), Vector3(lado * 12.15, 0.67, z), CREME)
			Formas.caixa(self, Vector3(0.7, 0.14, 0.7), Vector3(lado * 12.15, 1.4, z), RODAPE)
		for z in [-3.5, 3.5]:
			_jardineira(Vector3(lado * 12.75, 0, z), 90, dono)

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


## Um trecho da parede lateral, com o seu acabamento.
func _lateral(pai: Node3D, x: float, de: float, ate: float) -> void:
	Formas.caixa(pai, Vector3(0.3, 1.0, ate - de), Vector3(x, 0.5, (de + ate) / 2.0), PAREDE)
	Formas.caixa(pai, Vector3(0.42, 0.12, ate - de + 0.1), Vector3(x, 1.05, (de + ate) / 2.0), RODAPE)


## Fundo colorido, janela e plaquinha de cada espaço.
func _montar_quarto(pai: Node3D, x: float, cor: Color) -> void:
	Formas.caixa(pai, Vector3(2.86, 1.05, 0.06), Vector3(x, 0.52, -6.97), cor)
	Formas.caixa(pai, Vector3(2.86, 0.07, 0.1), Vector3(x, 1.07, -6.96), CREME)
	Formas.caixa(pai, Vector3(1.15, 1.0, 0.1), Vector3(x - 0.55, 1.75, -6.98), CREME)
	Formas.caixa(pai, Vector3(0.95, 0.8, 0.06), Vector3(x - 0.55, 1.75, -6.94), Color("a8dcec"))
	Formas.caixa(pai, Vector3(0.07, 0.8, 0.08), Vector3(x - 0.55, 1.75, -6.92), CREME)
	Formas.caixa(pai, Vector3(0.95, 0.07, 0.08), Vector3(x - 0.55, 1.75, -6.92), CREME)
	for lado in [-1, 1]:
		Formas.caixa(pai, Vector3(0.2, 1.0, 0.1), Vector3(x - 0.55 + lado * 0.68, 1.75, -6.93), cor.darkened(0.15))
	Formas.caixa(pai, Vector3(0.7, 0.62, 0.08), Vector3(x + 0.75, 1.55, -6.95), CREME)


## Grade baixa entre dois pontos do chão.
func _grade(pai: Node3D, de: Vector3, ate: Vector3) -> void:
	var vai := ate - de
	var meio := (de + ate) / 2.0
	var deitada := vai.abs() + Vector3(0.07, 0.07, 0.07)
	for y in [0.1, ALTURA_GRADE]:
		Formas.caixa(pai, deitada, meio + Vector3(0, y, 0), RODAPE)
	var quantas := roundi(vai.length() / 0.2)
	for i in range(1, quantas):
		Formas.caixa(pai, Vector3(0.04, ALTURA_GRADE - 0.1, 0.04), de + vai * i / quantas + Vector3(0, ALTURA_GRADE / 2.0 + 0.05, 0), CREME)


## A grade da frente, com um portão de duas folhas que abre para dentro.
func _montar_frente(pai: Node3D, x: float) -> void:
	var frente := Node3D.new()
	pai.add_child(frente)
	_grades.append(frente)
	var folhas: Array[Node3D] = []
	for lado: float in [-1.0, 1.0]:
		var batente := x + lado * VAO_PORTAO / 2.0
		_grade(frente, Vector3(minf(batente, x + lado * 1.5), 0, GRADE), Vector3(maxf(batente, x + lado * 1.5), 0, GRADE))
		Formas.caixa(frente, Vector3(0.12, 0.8, 0.12), Vector3(batente, 0.4, GRADE), RODAPE)
		var folha := Node3D.new()
		folha.position = Vector3(batente, 0, GRADE)
		frente.add_child(folha)
		var ponta := -lado * (VAO_PORTAO / 2.0 - 0.05)
		_grade(folha, Vector3(minf(0.0, ponta), 0, 0), Vector3(maxf(0.0, ponta), 0, 0))
		# Com um hamster no espaço, a parte de baixo do portão fica fechada.
		var tabua := Node3D.new()
		tabua.name = "Tabua"
		tabua.visible = false
		folha.add_child(tabua)
		Formas.caixa(tabua, Vector3(absf(ponta), ALTURA_TABUA, 0.05), Vector3(ponta / 2.0, 0.05 + ALTURA_TABUA / 2.0, 0), COR_TABUA)
		folhas.append(folha)
	_portoes.append(folhas)
	_abertura.append(0.0)


## Para o pássaro: grade alta até a parede do fundo, poleiro, galho e balanço.
func _montar_viveiro(pai: Node3D, c: Vector3) -> Node3D:
	var n := _mobilia(pai, c)
	var frente := GRADE - c.z
	var fundo := -1.15
	var madeira := Color("a8734a")
	for x: float in [-1.42, 1.42]:
		Formas.caixa(n, Vector3(0.07, 0.07, frente - fundo), Vector3(x, ALTURA_VIVEIRO, (frente + fundo) / 2.0), RODAPE)
		for i in 5:
			Formas.caixa(n, Vector3(0.025, ALTURA_VIVEIRO, 0.025), Vector3(x, ALTURA_VIVEIRO / 2.0, fundo + (frente - fundo) * i / 5.0), CREME)
	Formas.caixa(n, Vector3(2.9, 0.07, 0.07), Vector3(0, ALTURA_VIVEIRO, frente), RODAPE)
	for i in 11:
		var x := -1.4 + i * 0.28
		# No portão, as barras começam acima da cabeça de quem entra.
		if absf(x) > VAO_PORTAO / 2.0:
			Formas.caixa(n, Vector3(0.025, ALTURA_VIVEIRO - ALTURA_GRADE, 0.025), Vector3(x, (ALTURA_VIVEIRO + ALTURA_GRADE) / 2.0, frente), CREME)
	for i in 4:
		Formas.caixa(n, Vector3(0.02, 0.02, frente - fundo), Vector3(-0.84 + i * 0.56, ALTURA_VIVEIRO, (frente + fundo) / 2.0), CREME)
	# O poleiro, com base larga para aparar as cascas.
	Formas.cilindro(n, 0.55, 0.5, 0.08, CAMA + Vector3(0, 0.07, 0), Color("cbb27f"))
	Formas.cilindro(n, 0.06, 0.05, POLEIRO, CAMA + Vector3(0, POLEIRO / 2.0, -0.05), madeira)
	Formas.caixa(n, Vector3(1.0, 0.06, 0.06), CAMA + Vector3(0, POLEIRO + 0.05, -0.05), madeira)
	# Um galho com folhas em um canto e um balanço no outro.
	Formas.cilindro(n, 0.07, 0.05, 1.1, Vector3(1.05, 0.55, -0.95), madeira)
	for f: Vector3 in [Vector3(1.05, 1.15, -0.95), Vector3(0.82, 0.95, -0.85), Vector3(1.22, 0.85, -0.8)]:
		Formas.esfera(n, 0.21, f, Color("5aa860"), Vector3(1.1, 0.7, 1))
	for x: float in [-1.2, -0.8]:
		Formas.caixa(n, Vector3(0.02, 0.75, 0.02), Vector3(x, 1.1, -0.85), Color("d9603b"))
	Formas.caixa(n, Vector3(0.5, 0.05, 0.05), Vector3(-1.0, 0.74, -0.85), Color("f2c14e"))
	return n


## Para o hamster: serragem, casinha, roda, túnel e tábuas que fecham os vãos da grade.
func _montar_toca(pai: Node3D, c: Vector3) -> Node3D:
	var n := _mobilia(pai, c)
	var frente := GRADE - c.z
	var serragem := Color("ecd3a0")
	Formas.cilindro(n, 0.98, 0.94, 0.05, CAMA + Vector3(0, 0.05, 0), serragem)
	Formas.cilindro(n, 0.42, 0.36, 0.1, CAMA + Vector3(0, 0.08, 0), Color("d8b878"))
	Formas.cilindro(n, 0.28, 0.28, 0.02, CAMA + Vector3(0, 0.13, 0), Color("fbf3e2"))
	# A casinha, com telhado de duas águas e uma porta redonda.
	var casa := Vector3(-0.95, 0, -0.8)
	Formas.caixa(n, Vector3(0.62, 0.42, 0.52), casa + Vector3(0, 0.23, 0), Color("f2b8a8"))
	for lado: float in [-1.0, 1.0]:
		var agua := Formas.caixa(n, Vector3(0.48, 0.06, 0.64), casa + Vector3(lado * 0.18, 0.54, 0), Color("c4562f"))
		agua.rotation_degrees.z = -lado * 35
	var porta := Formas.cilindro(n, 0.14, 0.14, 0.03, casa + Vector3(0, 0.2, 0.26), Color("5b3a21"))
	porta.rotation_degrees.x = 90
	# A roda de exercício.
	var roda := Vector3(0.85, 0.46, -0.85)
	for z: float in [-0.11, 0.11]:
		var aro := TorusMesh.new()
		aro.inner_radius = 0.34
		aro.outer_radius = 0.4
		aro.rings = 16
		aro.ring_segments = 4
		Formas.peca(n, aro, roda + Vector3(0, 0, z), Color("f2c14e")).rotation_degrees.x = 90
	for i in 12:
		var a := TAU * i / 12.0
		var ripa := Formas.caixa(n, Vector3(0.04, 0.1, 0.22), roda + Vector3(cos(a), sin(a), 0) * 0.37, Color("fff3df"))
		ripa.rotation.z = a
	for i in 3:
		var raio := Formas.caixa(n, Vector3(0.74, 0.03, 0.03), roda + Vector3(0, 0, -0.12), Color("d9603b"))
		raio.rotation.z = PI * i / 3.0
	for x: float in [-0.25, 0.25]:
		var pe := Formas.caixa(n, Vector3(0.05, 0.56, 0.05), roda + Vector3(x * 0.55, -0.22, -0.16), Color("d9603b"))
		pe.rotation_degrees.z = x * 100
	# Um túnel ao lado do ninho.
	for i in 4:
		var anel := TorusMesh.new()
		anel.inner_radius = 0.14
		anel.outer_radius = 0.21
		anel.rings = 10
		anel.ring_segments = 4
		Formas.peca(n, anel, Vector3(-1.1, 0.2, -0.3 + i * 0.13), Color("5fb3b0") if i % 2 == 0 else Color("8fd0c8")).rotation_degrees.x = 90
	var lado_fixo := (LARGURA_ESPACO - VAO_PORTAO) / 2.0 - 0.1
	for lado: float in [-1.0, 1.0]:
		Formas.caixa(n, Vector3(lado_fixo, ALTURA_TABUA, 0.05), Vector3(lado * (VAO_PORTAO + lado_fixo) / 2.0, 0.05 + ALTURA_TABUA / 2.0, frente), COR_TABUA)
		Formas.caixa(n, Vector3(0.05, ALTURA_TABUA, 2.7), Vector3(lado * 1.4, 0.05 + ALTURA_TABUA / 2.0, 0.2), COR_TABUA)
	return n


func _mobilia(pai: Node3D, c: Vector3) -> Node3D:
	var n := Node3D.new()
	n.position = c
	n.visible = false
	pai.add_child(n)
	return n


## Um tapetinho com o pote de ração e o de água, longe da cama.
func _montar_potes(pai: Node3D, p: Vector3) -> void:
	Formas.caixa(pai, Vector3(0.62, 0.03, 0.95), p + Vector3(0.05, 0.03, -0.02), Color("e58a2b").lightened(0.35))
	for pote: Array in [[-0.22, "d9603b"], [0.24, "3f8fd2"]]:
		Formas.cilindro(pai, 0.23, 0.19, 0.13, p + Vector3(0.05, 0.1, pote[0]), Color(pote[1]))
	Formas.cilindro(pai, 0.15, 0.15, 0.02, p + Vector3(0.05, 0.165, -0.22), Color("8f3a22"))
	Formas.cilindro(pai, 0.15, 0.15, 0.02, p + Vector3(0.05, 0.165, 0.24), Color("1f4f7d"))
	var racao := Node3D.new()
	racao.position = p + Vector3(0.05, 0.17, -0.22)
	racao.visible = false
	add_child(racao)
	Formas.esfera(racao, 0.15, Vector3.ZERO, Color("a8683a"), Vector3(1, 0.6, 1))
	_racoes.append(racao)
	var agua := Node3D.new()
	agua.position = p + Vector3(0.05, 0.175, 0.24)
	pai.add_child(agua)
	Formas.cilindro(agua, 0.17, 0.17, 0.03, Vector3.ZERO, Color("a8dcec"))
	_aguas.append(agua)


## Cada espécie tem o seu, no mesmo canto: caixinha de areia para gatos, tapete higiênico para cães,
## bandeja de areia para pássaros e um cantinho de serragem para hamsters.
func _montar_banheiros(pai: Node3D, p: Vector3) -> void:
	var caixinha := Node3D.new()
	var tapete := Node3D.new()
	var bandeja := Node3D.new()
	var cantinho := Node3D.new()
	for n: Node3D in [caixinha, tapete, bandeja, cantinho]:
		n.position = p
		n.visible = false
		pai.add_child(n)
	var azul := Color("5b8fb0")
	Formas.caixa(caixinha, Vector3(0.74, 0.1, 0.96), Vector3(0, 0.07, 0), Color("e6d3a3"))
	for lado in [-1, 1]:
		Formas.caixa(caixinha, Vector3(0.06, 0.2, 1.0), Vector3(lado * 0.37, 0.12, 0), azul)
		Formas.caixa(caixinha, Vector3(0.8, 0.2, 0.06), Vector3(0, 0.12, lado * 0.48), azul)
	for g: Vector2 in [Vector2(-0.2, -0.25), Vector2(0.15, -0.1), Vector2(-0.1, 0.2), Vector2(0.2, 0.3)]:
		Formas.esfera(caixinha, 0.09, Vector3(g.x, 0.12, g.y), Color("d3bb84"), Vector3(1, 0.4, 1))
	Formas.caixa(tapete, Vector3(0.76, 0.03, 1.0), Vector3(0, 0.035, 0), Color("6fa8dc"))
	Formas.caixa(tapete, Vector3(0.62, 0.03, 0.86), Vector3(0, 0.045, 0), Color("ffffff"))
	for x in [-0.15, 0.15]:
		Formas.caixa(tapete, Vector3(0.015, 0.03, 0.86), Vector3(x, 0.048, 0), Color("cfe2f3"))
	Formas.caixa(bandeja, Vector3(0.72, 0.06, 0.92), Vector3(0, 0.05, 0), Color("a8734a"))
	Formas.caixa(bandeja, Vector3(0.62, 0.03, 0.82), Vector3(0, 0.08, 0), Color("f0e2bd"))
	for g: Vector2 in [Vector2(-0.2, 0.3), Vector2(0.22, -0.3), Vector2(0.2, 0.32)]:
		Formas.esfera(bandeja, 0.035, Vector3(g.x, 0.1, g.y), Color("c9b68a"), Vector3(1, 0.5, 1))
	Formas.cilindro(cantinho, 0.36, 0.42, 0.14, Vector3(0, 0.09, 0), Color("b79ae0"))
	Formas.cilindro(cantinho, 0.35, 0.35, 0.03, Vector3(0, 0.155, 0), Color("ecd3a0"))
	for g: Vector2 in [Vector2(-0.2, 0.05), Vector2(0.2, -0.1), Vector2(0.0, -0.25)]:
		Formas.caixa(cantinho, Vector3(0.1, 0.02, 0.03), Vector3(g.x, 0.175, g.y), Color("cfa968"))
	_banheiros.append({"gato": caixinha, "cao": tapete, "passaro": bandeja, "hamster": cantinho})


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


func _jardineira(posicao: Vector3, giro: float, pai: Node3D = self) -> void:
	var n := Node3D.new()
	n.position = posicao
	n.rotation_degrees.y = giro
	pai.add_child(n)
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
		var dono := _dono_do_jardim(p)
		Formas.cilindro(dono, 0.2, 0.13, 1.4, p + Vector3(0, 0.6, 0), Color("9a7358"))
		for copa: Vector4 in [Vector4(0, 2.0, 0, 1.0), Vector4(0.6, 1.6, 0.3, 0.62), Vector4(-0.5, 1.7, 0.35, 0.62)]:
			Formas.esfera(dono, copa.w, p + Vector3(copa.x, copa.y, copa.z), folhas[i % 3])
	# Arbustos, pedras e flores soltas, sempre nos mesmos lugares.
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = 11
	for i in 60:
		var p := Vector3(sorteio.randf_range(-19, 19), -0.1, sorteio.randf_range(-8, 14))
		if absf(p.x) < 13.6 and p.z < 8.6 or absf(p.x + 6.3) < 1.8 or Rect2(-11.5, 7.5, 11, 4).has_point(Vector2(p.x, p.z)):
			continue
		var dono := _dono_do_jardim(p)
		if i % 6 == 0:
			Formas.esfera(dono, 0.55, p + Vector3(0, 0.25, 0), Color("4d9a58"), Vector3(1, 0.8, 1))
			Formas.esfera(dono, 0.4, p + Vector3(0.45, 0.2, 0.15), Color("5fae67"), Vector3(1, 0.8, 1))
		elif i % 6 == 1:
			Formas.esfera(dono, 0.28, p + Vector3(0, 0.08, 0), Color("bdb7ab"), Vector3(1.2, 0.6, 1))
		else:
			for j in 3:
				var q := p + Vector3(sorteio.randf_range(-0.35, 0.35), 0, sorteio.randf_range(-0.35, 0.35))
				Formas.caixa(dono, Vector3(0.05, 0.3, 0.05), q + Vector3(0, 0.15, 0), Color("4d9a58"))
				Formas.caixa(dono, Vector3(0.17, 0.1, 0.17), q + Vector3(0, 0.33, 0), Color(["fff6e6", "ffd45c", "f28fb0", "b79ae0"][i % 4]))
	_montar_cerca()


## Cerca branca em volta do jardim, com um vão no caminho.
func _montar_cerca() -> void:
	for trecho in [[Vector3(-19, 0, 13.5), Vector3(-7.8, 0, 13.5)], [Vector3(-4.8, 0, 13.5), Vector3(19, 0, 13.5)]]:
		cerca(self, trecho[0], trecho[1])
	cerca(_jardim_oeste, Vector3(-19, 0, -9), Vector3(-19, 0, 13.5))
	cerca(_jardim_leste, Vector3(19, 0, -9), Vector3(19, 0, 13.5))


static func cerca(pai: Node3D, de: Vector3, ate: Vector3) -> void:
	var vai := ate - de
	var deitada := Vector3(vai.length(), 0.08, 0.06) if vai.x != 0.0 else Vector3(0.06, 0.08, vai.length())
	for y in [0.2, 0.45]:
		Formas.caixa(pai, deitada, (de + ate) / 2.0 + Vector3(0, y, 0), CREME)
	var quantas := int(vai.length() / 0.8)
	for i in quantas + 1:
		Formas.caixa(pai, Vector3(0.14, 0.75, 0.14), de + vai * i / quantas + Vector3(0, 0.27, 0), CREME)


## O que cresce onde ficarão o terreno ao lado e a ala oeste some quando eles são comprados.
func _dono_do_jardim(p: Vector3) -> Node3D:
	if p.x < -12.5 and p.z < 1.5:
		return _jardim_oeste
	return _jardim_leste if p.x > 12.5 and p.z < 8.6 else self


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


## Os aparelhos de ar, na parede do fundo, acima dos números de metade dos espaços.
func _montar_ar() -> void:
	var cores := {-1: Color(0.35, 0.72, 0.95), 1: Color(0.95, 0.45, 0.2)}
	for modo: int in cores:
		_luzes_do_ar[modo] = Node3D.new()
		_luzes_do_ar[modo].visible = false
		add_child(_luzes_do_ar[modo])
	for i in range(1, Regras.ESPACOS_PREDIO, 2):
		var c := Vector3(centro_espaco(i).x + 0.75, 2.17, -6.84)
		Formas.caixa(self, Vector3(1.0, 0.34, 0.3), c, CREME)
		Formas.caixa(self, Vector3(0.86, 0.06, 0.32), c + Vector3(0, -0.1, 0), Color("9aa5ab"))
		for modo: int in cores:
			Formas.caixa(_luzes_do_ar[modo], Vector3(0.94, 0.16, 0.36), c + Vector3(0, -0.12, 0), cores[modo])


func mostrar_ar(modo: int) -> void:
	for m: int in _luzes_do_ar:
		_luzes_do_ar[m].visible = m == modo


func _montar_enfeites() -> void:
	var bandeirinhas := _enfeite("bandeirinhas")
	_varal(bandeirinhas, Vector3(-4.4, 1.9, 8.4), Vector3(1.6, 1.9, 8.4), 14)  # Atrás da vaga do táxi.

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
	var ponto_de_taxi := _item("taxi")
	Formas.caixa(ponto_de_taxi, Vector3(4.3, 0.04, 1.9), Vector3(-3.1, -0.02, Taxi.VAGA.z), Color("8f8a86"))
	for x in [-4.5, -0.98]:
		Formas.caixa(ponto_de_taxi, Vector3(0.08, 0.02, 1.7), Vector3(x, 0.01, Taxi.VAGA.z), CREME)
	Formas.caixa(ponto_de_taxi, Vector3(0.08, 1.5, 0.08), Vector3(-0.6, 0.75, 9.1), Color("4a4038"))
	quadro("Táxi", Vector3(-0.6, 1.6, 9.1), Vector2(1.1, 0.5), Color("e0a526"), ponto_de_taxi)

	var caminhas := _item("caminhas")
	for i in Regras.ESPACOS_MAXIMO:
		var macia := Node3D.new()
		macia.position = ponto_do_espaco(i, CAMA)
		caminhas.add_child(macia)
		Formas.cilindro(macia, 0.95, 0.85, 0.16, Vector3(0, 0.09, 0), Color("b06fc4"))
		Formas.cilindro(macia, 0.65, 0.65, 0.04, Vector3(0, 0.18, 0), Color("f3e3f7"))
		_macias.append(macia)

	var tunel := _item("tunel")
	for i in 5:
		var arco := TorusMesh.new()
		arco.inner_radius = 0.42
		arco.outer_radius = 0.6
		var peca := Formas.peca(tunel, arco, Vector3(6.2 + i * 0.32, 0.45, 6.0), Color("e4572e") if i % 2 == 0 else Color("f2c14e"))
		peca.rotation_degrees.z = 90

	var vasos := _item("vasos")
	for p in [Vector3(-11.6, 0, 1.2), Vector3(11.5, 0, -3.65), Vector3(-11.5, 0, 6.5), Vector3(-3.8, 0, 6.4)]:
		Formas.modelo(vasos, "moveis/pottedPlant", p, 2.8)

	var musica := _item("musica")
	for x in [4.6, 11.4]:
		Formas.modelo(musica, "moveis/speaker", Vector3(x, 0, 0.6), 2.0)

	# A base do aspirador. O robô anda por conta própria, em aspirador.gd.
	var base := _item("aspirador")
	base.position = BASE_ASPIRADOR
	Formas.caixa(base, Vector3(0.8, 0.04, 0.8), Vector3(0, 0.02, 0), Color("4a4038"))
	Formas.caixa(base, Vector3(0.12, 0.5, 0.6), Vector3(0.37, 0.25, 0), CREME)
	Formas.caixa(base, Vector3(0.14, 0.08, 0.3), Vector3(0.36, 0.38, 0), Color("4aa79a"))

	_montar_maquina()
	_montar_clinica()
	_montar_castracao()
	_montar_terreno()
	_montar_escola()
	_montar_parque()
	fazenda = Fazenda.new()
	add_child(fazenda)
	_itens["fazenda"] = fazenda
	fabrica = Fabrica.new()
	add_child(fabrica)
	_itens["fabrica"] = fabrica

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


## A máquina de carinho: a almofada, o poste com um coração e o braço com a mão de luva, que se move.
func _montar_maquina() -> void:
	var rosa := Color("f28fb0")
	var lilas := Color("9a6fc0")
	var maquina := _item("carinho")
	var base := Node3D.new()
	base.position = MAQUINA
	base.rotation.y = GIRO_MAQUINA
	maquina.add_child(base)
	Formas.cilindro(base, 0.68, 0.64, 0.1, Vector3(0, 0.07, 0), lilas)
	Formas.cilindro(base, 0.6, 0.54, 0.1, Vector3(0, 0.15, 0), Color("fff1f5"))
	Formas.cilindro(base, 0.46, 0.46, 0.02, Vector3(0, 0.2, 0), rosa)
	var poste := Vector3(0.55, 0, 0)
	Formas.cilindro(base, 0.2, 0.16, 0.24, poste + Vector3(0, 0.14, 0), lilas)
	Formas.cilindro(base, 0.07, 0.07, 1.6, poste + Vector3(0, 0.8, 0), CREME)
	# O coração, virado para a câmera.
	var coracao := Node3D.new()
	coracao.position = poste + Vector3(0, 1.75, 0)
	coracao.rotation = Vector3(-0.6, -GIRO_MAQUINA, 0)
	coracao.rotation_order = EULER_ORDER_XYZ
	base.add_child(coracao)
	var vermelho := Color("e4405f")
	Formas.caixa(coracao, Vector3(0.24, 0.24, 0.12), Vector3.ZERO, vermelho).rotation_degrees.z = 45
	for lado: float in [-1.0, 1.0]:
		Formas.cilindro(coracao, 0.12, 0.12, 0.12, Vector3(lado * 0.085, 0.085, 0), vermelho).rotation_degrees.x = 90

	_braco = Node3D.new()
	_braco.position = poste + Vector3(0, MAO_PARADA, 0)
	base.add_child(_braco)
	Formas.cilindro(_braco, 0.12, 0.12, 0.16, Vector3(0, 0.08, 0), lilas)
	Formas.caixa(_braco, Vector3(0.36, 0.08, 0.08), Vector3(-0.2, 0.1, 0), lilas)
	Formas.caixa(_braco, Vector3(0.09, 0.13, 0.24), Vector3(-0.36, 0.08, 0), rosa)
	Formas.caixa(_braco, Vector3(0.24, 0.1, 0.28), Vector3(-0.51, 0.06, 0), CREME)
	for i in 4:
		Formas.caixa(_braco, Vector3(0.2, 0.08, 0.06), Vector3(-0.71, 0.03, -0.11 + i * 0.073), CREME).rotation_degrees.z = 18
	Formas.caixa(_braco, Vector3(0.16, 0.08, 0.07), Vector3(-0.5, 0.05, 0.18), CREME).rotation_degrees.y = 35


## A mesa junto da parede, com a luminária, e o carrinho com os instrumentos e os colares de proteção.
func _montar_castracao() -> void:
	var verde := Color("8fae4a")
	var metal := Color("9aa5ab")
	var sala := _item("castracao")
	Formas.piso(sala, "azulejo", Rect2(-12, -1.9, 3.2, 2.5), 0.025, 1.4)
	Formas.caixa(sala, Vector3(0.6, 0.7, 1.0), MESA_CASTRACAO + Vector3(0, 0.35, 0), CREME)
	Formas.caixa(sala, Vector3(0.85, 0.1, 1.35), MESA_CASTRACAO + Vector3(0, 0.75, 0), verde)
	Formas.cilindro(sala, 0.05, 0.05, 2.0, Vector3(-11.8, 1.0, -1.55), metal)
	Formas.caixa(sala, Vector3(0.05, 0.05, 0.5), Vector3(-11.8, 1.98, -1.32), metal)
	Formas.cilindro(sala, 0.26, 0.15, 0.13, Vector3(-11.8, 1.94, -1.05), Color("ffe9a8"))
	for x in [-11.85, -11.45]:
		for z in [0.2, 0.6]:
			Formas.cilindro(sala, 0.025, 0.025, 0.72, Vector3(x, 0.36, z), metal)
	for y in [0.25, 0.74]:
		Formas.caixa(sala, Vector3(0.52, 0.05, 0.5), Vector3(-11.65, y, 0.4), verde)
	for i in 3:
		Formas.caixa(sala, Vector3(0.03, 0.02, 0.3), Vector3(-11.5 + i * 0.05, 0.78, 0.4), Color("dfe5e8"))
		Formas.cilindro(sala, 0.11, 0.19, 0.16, Vector3(-11.72, 0.85 + i * 0.07, 0.4), Color("eef7fb"))
	_placa("Castração", Vector3(-10.0, 0.05, 0.2), sala)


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


## A ala oeste: a passagem, o piso, as paredes e o telhado. Os espaços entram nela em `_ready`.
func _montar_ala() -> void:
	# Antes da compra, uma placa de obra no jardim.
	for x in [-15.3, -13.7]:
		Formas.caixa(_jardim_oeste, Vector3(0.12, 1.1, 0.12), Vector3(x, 0.45, -1.6), MARROM)
	quadro("Lugar para\nmais caminhas", Vector3(-14.5, 1.25, -1.6), Vector2(3.0, 1.1), Color("9a6fc0"), _jardim_oeste)

	var ala := _item("ala")
	var vao := PASSAGEM_OESTE - VAO_OESTE / 2.0
	_lateral(ala, PAREDE_OESTE, -7.15, vao)
	_lateral(ala, PAREDE_OESTE, vao + VAO_OESTE, 7.15)
	for z in [vao, vao + VAO_OESTE]:
		Formas.caixa(ala, Vector3(0.45, 1.4, 0.3), Vector3(PAREDE_OESTE, 0.7, z), CREME)
		Formas.caixa(ala, Vector3(0.58, 0.14, 0.42), Vector3(PAREDE_OESTE, 1.45, z), RODAPE)
	_jardineira(Vector3(-12.75, 0, 3.5), 90, ala)

	var fundo := -7.15
	var largura := PAREDE_OESTE - LIMITE_OESTE
	var meio := (PAREDE_OESTE + LIMITE_OESTE) / 2.0
	Formas.caixa(ala, Vector3(largura + 0.4, 0.12, FRENTE_ALA - fundo + 0.5), Vector3(meio - 0.2, -0.07, (FRENTE_ALA + fundo) / 2.0), Color("b9a68a"))
	Formas.piso(ala, "madeira", Rect2(LIMITE_OESTE, -7, 12.3, FRENTE_ALA + 7.0), 0.004, 3.0)
	Formas.caixa(ala, Vector3(largura + 0.15, 2.5, 0.3), Vector3(meio - 0.225, 1.25, fundo), PAREDE)
	Formas.caixa(ala, Vector3(largura + 0.15, 0.16, 0.36), Vector3(meio - 0.225, 2.5, -7.12), RODAPE)
	Formas.telhado(ala, Vector2(12.3, 1.9), Vector3(-19.15, 3.0, -7.9), 34)
	Formas.caixa(ala, Vector3(12.3, 0.16, 0.22), Vector3(-19.2, 3.55, -8.68), Color("93402a"))
	_lateral(ala, LIMITE_OESTE - 0.15, fundo, FRENTE_ALA + 0.15)
	Formas.caixa(ala, Vector3(largura, 0.45, 0.3), Vector3(meio, 0.22, FRENTE_ALA + 0.15), PAREDE)
	Formas.caixa(ala, Vector3(largura, 0.1, 0.42), Vector3(meio, 0.48, FRENTE_ALA + 0.15), RODAPE)
	for z in [-7.1, FRENTE_ALA + 0.15]:
		Formas.caixa(ala, Vector3(0.55, 1.35, 0.55), Vector3(LIMITE_OESTE - 0.15, 0.67, z), CREME)
		Formas.caixa(ala, Vector3(0.7, 0.14, 0.7), Vector3(LIMITE_OESTE - 0.15, 1.4, z), RODAPE)
	for x in [-21.5, -18.2, -14.9]:
		_jardineira(Vector3(x, 0, FRENTE_ALA + 0.75), 0, ala)
	Formas.modelo(ala, "moveis/lampRoundFloor", Vector3(-23.8, 0, -1.3), 2.1)
	_placa("Ala das caminhas", Vector3(meio, 0.04, -1.5), ala)

	# O jardim cresce junto.
	cerca(ala, Vector3(-26, 0, 13.5), Vector3(-19, 0, 13.5))
	cerca(ala, Vector3(-26, 0, -9), Vector3(-26, 0, 13.5))
	for p in [Vector3(-23.4, 0, 6.5), Vector3(-19.0, 0, 3.6)]:
		Formas.cilindro(ala, 0.2, 0.13, 1.4, p + Vector3(0, 0.6, 0), Color("9a7358"))
		Formas.esfera(ala, 1.0, p + Vector3(0, 2.0, 0), Color("7fb58a"))
		Formas.esfera(ala, 0.62, p + Vector3(0.6, 1.6, 0.3), Color("a5c77f"))


## O terreno ao lado: a passagem, o caminho de pedra, a cerca em volta e os dois lotes.
func _montar_terreno() -> void:
	# Antes da compra, uma placa de venda no jardim.
	for x in [13.7, 15.3]:
		Formas.caixa(_jardim_leste, Vector3(0.12, 1.1, 0.12), Vector3(x, 0.45, -1.6), MARROM)
	quadro("Terreno\nà venda", Vector3(14.5, 1.25, -1.6), Vector2(2.2, 1.1), Color("4f9d69"), _jardim_leste)

	var terreno := _item("terreno")
	var vao := PASSAGEM_LESTE - VAO_LESTE / 2.0
	_lateral(terreno, PAREDE_LESTE, -7.15, vao)
	_lateral(terreno, PAREDE_LESTE, vao + VAO_LESTE, 7.15)
	for z in [vao, vao + VAO_LESTE]:
		Formas.caixa(terreno, Vector3(0.45, 1.4, 0.3), Vector3(PAREDE_LESTE, 0.7, z), CREME)
		Formas.caixa(terreno, Vector3(0.58, 0.14, 0.42), Vector3(PAREDE_LESTE, 1.45, z), RODAPE)
	_jardineira(Vector3(12.75, 0, 3.5), 90, terreno)
	Formas.piso(terreno, "pedra", Rect2(12.0, vao, 0.6, VAO_LESTE), 0.012, 2.2)
	Formas.piso(terreno, "pedra", Rect2(12.4, -7, 2.0, 14), 0.0, 2.2)
	Formas.caixa(terreno, Vector3(9.2, 0.1, 14.2), Vector3(17.0, -0.06, 0), Color("b9a68a"))
	cerca(terreno, Vector3(12.4, 0, -7.1), Vector3(21.5, 0, -7.1))
	cerca(terreno, Vector3(12.4, 0, 7.1), Vector3(21.5, 0, 7.1))
	cerca(terreno, Vector3(14.4, 0, 0), Vector3(21.5, 0, 0))
	# O jardim cresce junto.
	cerca(terreno, Vector3(19, 0, 13.5), Vector3(26, 0, 13.5))
	_beira_leste = Node3D.new()
	add_child(_beira_leste)
	cerca(_beira_leste, Vector3(21.5, 0, -7.1), Vector3(21.5, 0, 7.1))
	cerca(_beira_leste, Vector3(26, 0, -9), Vector3(26, 0, 13.5))
	for x in [22.6, 24.2]:
		Formas.caixa(_beira_leste, Vector3(0.12, 1.1, 0.12), Vector3(x, 0.45, 3.0), MARROM)
	quadro("Fazenda\nà venda", Vector3(23.4, 1.25, 3.0), Vector2(2.2, 1.1), Color("c23b2c"), _beira_leste)
	for p in [Vector3(23.6, 0, -5.5), Vector3(24.2, 0, 0.5), Vector3(23.4, 0, 6.2)]:
		Formas.cilindro(_beira_leste, 0.2, 0.13, 1.4, p + Vector3(0, 0.6, 0), Color("9a7358"))
		Formas.esfera(_beira_leste, 1.0, p + Vector3(0, 2.0, 0), Color("7fb58a"))
		Formas.esfera(_beira_leste, 0.62, p + Vector3(0.6, 1.6, 0.3), Color("a5c77f"))

	for id: String in ["adestramento", "parque"]:
		var lote := Node3D.new()
		add_child(lote)
		_lotes[id] = lote
		var area := ESCOLA if id == "adestramento" else PARQUE
		var meio := area.get_center()
		Formas.caixa(lote, Vector3(area.size.x, 0.04, area.size.y), Vector3(meio.x, 0.0, meio.y), Color("cbb89b"))
		Formas.modelo(lote, "moveis/cardboardBoxClosed", Vector3(meio.x + 1.6, 0.02, meio.y - 1.2), 3.2, 15)
		Formas.modelo(lote, "moveis/cardboardBoxOpen", Vector3(meio.x + 2.4, 0.02, meio.y + 0.2), 2.8, -25)
		_placa("Espaço para\n" + ("a escola" if id == "adestramento" else "o parque"), Vector3(meio.x - 0.6, 0.04, meio.y), lote)


## Uma placa em pé, inclinada para a câmera.
static func quadro(texto: String, posicao: Vector3, tamanho: Vector2, cor: Color, pai: Node3D) -> void:
	var placa := Node3D.new()
	placa.position = posicao
	placa.rotation_degrees.x = -40
	pai.add_child(placa)
	Formas.caixa(placa, Vector3(tamanho.x, tamanho.y, 0.08), Vector3.ZERO, CREME)
	Formas.caixa(placa, Vector3(tamanho.x - 0.14, tamanho.y - 0.14, 0.08), Vector3(0, 0, 0.02), cor)
	var l := Label3D.new()
	l.text = texto
	l.font_size = 64
	l.pixel_size = 0.0055
	l.modulate = CREME
	l.outline_size = 0
	l.position.z = 0.08
	placa.add_child(l)


## O percurso de obstáculos, na ordem de Mapa.PERCURSO.
func _montar_escola() -> void:
	var escola := _item("adestramento")
	var azul := Color("3f8fd2")
	var amarelo := Color("ffc928")
	var vermelho := Color("e4572e")
	Formas.piso(escola, "grama", ESCOLA, 0.02, 4.0)
	# A pista de areia por onde o pet corre.
	for faixa: Rect2 in [Rect2(15.5, -2.0, 5.6, 1.2), Rect2(20.0, -6.1, 1.1, 5.3), Rect2(15.5, -6.1, 5.6, 1.2), Rect2(15.5, -6.1, 1.4, 5.3)]:
		var meio := faixa.get_center()
		Formas.caixa(escola, Vector3(faixa.size.x, 0.02, faixa.size.y), Vector3(meio.x, 0.025, meio.y), Color("e6cf9c"))
	for x: float in SALTOS:
		for z in [-0.6, 0.6]:
			Formas.caixa(escola, Vector3(0.1, 0.8, 0.1), Vector3(x, 0.4, LINHA_SALTOS + z), CREME)
			Formas.caixa(escola, Vector3(0.3, 0.06, 0.24), Vector3(x, 0.05, LINHA_SALTOS + z), azul)
		for i in 5:
			Formas.caixa(escola, Vector3(0.07, 0.07, 0.24), Vector3(x, 0.38, LINHA_SALTOS - 0.48 + i * 0.24), vermelho if i % 2 == 0 else CREME)
	# Rampa em A: metade azul e metade amarela, com a zona de contato nas pontas.
	var meia := COMPRIMENTO_RAMPA / 2.0
	var angulo := rad_to_deg(atan2(RAMPA.y, meia))
	for lado: float in [-1.0, 1.0]:
		var tabua := Node3D.new()
		tabua.position = Vector3(RAMPA.x + lado * meia / 2.0, RAMPA.y / 2.0, RAMPA.z)
		tabua.rotation_degrees.z = -lado * angulo
		escola.add_child(tabua)
		var comprida := Vector2(meia, RAMPA.y).length()
		Formas.caixa(tabua, Vector3(comprida, 0.07, 0.95), Vector3.ZERO, azul)
		Formas.caixa(tabua, Vector3(comprida * 0.3, 0.075, 0.96), Vector3(lado * comprida * 0.35, 0.003, 0), amarelo)
		for i in 3:
			Formas.caixa(tabua, Vector3(0.05, 0.03, 0.9), Vector3(lado * (i * 0.32 - 0.5), 0.045, 0), CREME)
	for i in BALIZAS.size():
		Formas.cilindro(escola, 0.05, 0.05, 1.0, Vector3(LINHA_BALIZAS, 0.5, BALIZAS[i]), vermelho if i % 2 == 0 else azul)
		Formas.cilindro(escola, 0.16, 0.16, 0.05, Vector3(LINHA_BALIZAS, 0.05, BALIZAS[i]), CREME)
	# O pódio dos formados, no meio da volta.
	for degrau: Array in [[0.0, 0.5, "ffc928"], [-0.72, 0.34, "cfd6dc"], [0.72, 0.22, "c98a4b"]]:
		Formas.caixa(escola, Vector3(0.7, degrau[1], 0.6), Vector3(18.4 + degrau[0], degrau[1] / 2.0, -4.0), Color(degrau[2]))
	_placa("Escola", Vector3(18.4, 0.04, -2.8), escola)


func _montar_parque() -> void:
	var parque := _item("parque")
	Formas.piso(parque, "grama", PARQUE, 0.02, 4.0)
	Formas.caixa(parque, Vector3(0.12, 0.1, 2.2), Vector3(14.45, 0.05, 1.5), RODAPE)
	Formas.caixa(parque, Vector3(0.12, 0.1, 2.0), Vector3(14.45, 0.05, 5.8), RODAPE)
	# Árvore com balanço de pneu, no canto do fundo.
	var arvore := Vector3(20.2, 0, 1.3)
	Formas.cilindro(parque, 0.24, 0.16, 1.7, arvore + Vector3(0, 0.85, 0), Color("9a7358"))
	for copa: Vector4 in [Vector4(0, 2.3, 0, 0.95), Vector4(0.5, 1.9, 0.3, 0.55), Vector4(-0.5, 2.0, 0.3, 0.55)]:
		Formas.esfera(parque, copa.w, arvore + Vector3(copa.x, copa.y, copa.z), Color("a5c77f"))
	Formas.caixa(parque, Vector3(1.5, 0.1, 0.1), arvore + Vector3(-0.8, 1.45, 0.1), Color("9a7358"))
	Formas.caixa(parque, Vector3(0.03, 0.75, 0.03), arvore + Vector3(-1.4, 1.05, 0.1), Color("d9c7a0"))
	var pneu := TorusMesh.new()
	pneu.inner_radius = 0.15
	pneu.outer_radius = 0.32
	pneu.rings = 12
	pneu.ring_segments = 6
	Formas.peca(parque, pneu, arvore + Vector3(-1.4, 0.5, 0.1), Color("4a4038")).rotation_degrees.x = 90
	# Laguinho raso, banco e brinquedos.
	Formas.cilindro(parque, 1.15, 1.15, 0.06, Vector3(19.4, 0.03, 5.2), Color("cfc8bd"))
	Formas.cilindro(parque, 1.0, 1.0, 0.03, Vector3(19.4, 0.07, 5.2), Color("6fc3dd"))
	Formas.modelo(parque, "moveis/bench", Vector3(17.2, 0, 0.6), 2.2, 0)
	Formas.esfera(parque, 0.24, Vector3(16.2, 0.24, 5.9), Color("ffc928"))
	Formas.caixa(parque, Vector3(0.55, 0.12, 0.12), Vector3(17.6, 0.08, 4.4), CREME)
	for x in [17.32, 17.88]:
		for z in [4.32, 4.48]:
			Formas.esfera(parque, 0.1, Vector3(x, 0.09, z), CREME)
	_placa("Parque", Vector3(17.4, 0.04, 2.3), parque)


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
