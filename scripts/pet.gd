class_name Pet
extends Node3D
## Um hóspede: seus pedidos, sua satisfação e seu corpo.

enum Lugar { RECEPCAO, ESPACO, GUIADO, AREA }

const PELOS := {
	"cao": ["c98a4b", "8a5a34", "f0e2c8", "4b4240", "d9b36c"],
	"gato": ["e89a4f", "8d8d95", "f5efe6", "3d3a3f", "b79a7c"],
}
const COLEIRAS := {"calmo": "3f8fd2", "brincalhao": "f2c14e", "territorial": "d6392f"}

var hospede: Dictionary
var satisfacao := Regras.SATISFACAO_INICIAL
var lugar := Lugar.RECEPCAO
## Espaço reservado para este pet, ou -1.
var espaco := -1
var guia: Pessoa = null
var tempo := 0.0
var tomando_banho := false
var brincando := 0.0
## Segundos restantes do aviso de conflito; 0 quando está em paz.
var conflito := 0.0
var rival: Pet = null
var pausa_conflito := 0.0
var brigas := 0
var comeu_especial := false
var ganhou_petisco := false
## Multiplica as perdas; as caminhas macias o reduzem.
var conforto := 1.0
var _sujeiras: Array = []
var _destino := Vector3.ZERO
var _corpo: Node3D


static func criar(dados: Dictionary) -> Pet:
	var p := Pet.new()
	p.hospede = dados
	p._sujeiras = dados.sujeiras.duplicate()
	return p


func pendente(tipo: String) -> bool:
	for p in hospede.pedidos:
		if p.tipo == tipo and p.estado == "pendente":
			return true
	return false


func pendentes() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for p in hospede.pedidos:
		if p.estado == "pendente":
			lista.append(p)
	return lista


func tudo_feito() -> bool:
	return hospede.pedidos.all(func(p: Dictionary) -> bool: return p.estado == "feito")


## Devolve quanta satisfação o cuidado rendeu.
func atender(tipo: String) -> float:
	for p in hospede.pedidos:
		if p.tipo == tipo and p.estado == "pendente":
			p.estado = "feito"
			var ganho: float = Regras.GANHO[tipo]
			if tipo == "brincar" and hospede.temperamento == "brincalhao":
				ganho = Regras.GANHO_BRINCAR_BRINCALHAO
			mudar_satisfacao(ganho)
			return ganho
	return 0.0


func mudar_satisfacao(valor: float) -> void:
	satisfacao = clampf(satisfacao + valor, 0.0, 100.0)


## Avança os pedidos. `incomodos` soma as perdas por segundo que vêm do ambiente.
func passar_tempo(dt: float, incomodos: float) -> void:
	tempo += dt
	pausa_conflito = maxf(0.0, pausa_conflito - dt)
	var perda := incomodos
	if lugar == Lugar.RECEPCAO and tempo > Regras.TOLERANCIA_PEDIDO:
		perda += Regras.PERDA_PEDIDO
	for p in hospede.pedidos:
		if p.estado == "futuro" and tempo >= p.hora:
			p.estado = "pendente"
		elif p.estado == "pendente":
			p.espera += dt
			if p.espera > Regras.TOLERANCIA_PEDIDO:
				perda += Regras.PERDA_PEDIDO
	if hospede.temperamento == "calmo":
		perda *= Regras.FATOR_CALMO
	mudar_satisfacao(-perda * conforto * dt)


func vai_sujar() -> bool:
	if tomando_banho or _sujeiras.is_empty() or tempo < _sujeiras[0]:
		return false
	_sujeiras.pop_front()
	return true


## O que faltou na estadia, para o resumo do dia. Aplica a perda da necessidade especial.
func fechar_conta() -> Array[String]:
	var faltas: Array[String] = []
	if espaco < 0:
		faltas.append("ficou sem espaço")
	var vistos := {}
	for p in hospede.pedidos:
		if p.estado != "feito" and not vistos.has(p.tipo):
			vistos[p.tipo] = true
			faltas.append("faltou " + Regras.NOME_PEDIDO[p.tipo])
	if vistos.has("remedio") or (hospede.especial == "dieta" and not comeu_especial):
		mudar_satisfacao(-Regras.PERDA_ESPECIAL)
	if brigas > 0:
		faltas.append("se estranhou com outro pet")
	return faltas


func mover(dt: float) -> void:
	var antes := position
	if tomando_banho:
		position = Mapa.BANHEIRA + Vector3(0, 0.45, 0)
	elif guia != null:
		var d := guia.position - position
		d.y = 0
		if d.length() > 1.0:
			position += d.normalized() * (d.length() - 1.0) * minf(1.0, dt * 10.0)
		position.y = 0
	elif lugar == Lugar.ESPACO:
		position = position.move_toward(Mapa.centro_espaco(espaco) + Vector3(0.4, 0.1, -0.1), dt * 3.0)
	elif lugar == Lugar.AREA:
		if rival != null:
			var ate := rival.position - position
			if ate.length() > 1.1:
				position = position.move_toward(rival.position, dt * 2.0)
			_virar(ate)
		else:
			if position.distance_to(_destino) < 0.2 or not Mapa.na_area(_destino):
				var a := Mapa.AREA.grow(-0.8)
				_destino = Vector3(randf_range(a.position.x, a.end.x), 0, randf_range(a.position.y, a.end.y))
			position = position.move_toward(_destino, dt * (2.4 if brincando > 0.0 else 0.8))
	var andou := position - antes
	andou.y = 0
	if andou.length() > dt * 0.3:
		_virar(andou)
		_corpo.position.y = absf(sin(tempo * 11.0)) * 0.08
	else:
		_corpo.position.y = 0.0
	_corpo.rotation.z = sin(tempo * 40.0) * 0.06 if rival != null else 0.0


func _virar(direcao: Vector3) -> void:
	rotation.y = lerp_angle(rotation.y, atan2(direcao.x, direcao.z), 0.25)


func _ready() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	var cor := Color(PELOS[hospede.especie][hospede.pelo])
	var escuro := cor.darkened(0.3)
	var cao: bool = hospede.especie == "cao"
	var barriga := 0.27 if cao else 0.22
	Formas.esfera(_corpo, barriga, Vector3(0, 0.4, -0.05), cor, Vector3(1, 0.95, 1.6))
	for x in [-0.14, 0.14]:
		for z in [-0.28, 0.2]:
			Formas.cilindro(_corpo, 0.06, 0.07, 0.3, Vector3(x, 0.15, z), escuro)
	var cabeca := Vector3(0, 0.7, 0.38)
	Formas.esfera(_corpo, 0.24, cabeca, cor)
	Formas.cilindro(_corpo, 0.19, 0.17, 0.07, Vector3(0, 0.53, 0.3), Color(COLEIRAS[hospede.temperamento]))
	for x in [-0.09, 0.09]:
		Formas.esfera(_corpo, 0.035, cabeca + Vector3(x, 0.06, 0.21), Color("1d1a1a"))
	if cao:
		Formas.esfera(_corpo, 0.12, cabeca + Vector3(0, -0.06, 0.2), cor.lightened(0.25))
		Formas.esfera(_corpo, 0.045, cabeca + Vector3(0, -0.01, 0.31), Color("1d1a1a"))
		for x in [-0.22, 0.22]:
			Formas.esfera(_corpo, 0.12, cabeca + Vector3(x, 0.02, 0), escuro, Vector3(0.5, 1.5, 0.9))
		var rabo := Formas.cilindro(_corpo, 0.05, 0.03, 0.35, Vector3(0, 0.6, -0.5), cor)
		rabo.rotation_degrees.x = -35
	else:
		Formas.esfera(_corpo, 0.03, cabeca + Vector3(0, -0.03, 0.23), Color("e58a92"))
		for x in [-0.13, 0.13]:
			Formas.cilindro(_corpo, 0.09, 0.0, 0.2, cabeca + Vector3(x, 0.25, 0), escuro)
		var rabo := Formas.cilindro(_corpo, 0.04, 0.035, 0.6, Vector3(0, 0.7, -0.45), escuro)
		rabo.rotation_degrees.x = -12
	if hospede.vip:
		Formas.cilindro(_corpo, 0.13, 0.17, 0.12, cabeca + Vector3(0, 0.27, 0), Color("ffc928"))
		for i in 5:
			var volta := Vector3(0.15, 0.36, 0).rotated(Vector3.UP, TAU * i / 5.0)
			Formas.cilindro(_corpo, 0.04, 0.0, 0.1, cabeca + volta, Color("ffc928"))
