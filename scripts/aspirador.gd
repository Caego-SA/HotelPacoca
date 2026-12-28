class_name Aspirador
extends Node3D
## O aspirador robô: vai sozinho até a sujeira mais próxima e, sem trabalho, volta à base.

const RAIO := 0.3
## A que distância ele para: em cima da sujeira do chão e ao lado do banheiro do pet.
const PERTO := 0.35
const PERTO_DO_BANHEIRO := 0.75
## Se um móvel impede de chegar mais perto, daqui ele ainda alcança.
const ALCANCE := 1.4
## Segundos parado no caminho até tentar limpar de onde está, ou escolher outra sujeira.
const PARADO := 1.0

var hotel: Hotel
var alvo: Node3D = null
## Segundos que faltam para a sujeira sumir; 0 quando não está limpando.
var resta := 0.0
## As sujeiras a que não conseguiu chegar hoje.
var _desistiu: Array[Node3D] = []
var _parado := 0.0
var _tamanho := Vector3.ONE
var _corpo: Node3D
var _escovas: Array[Node3D] = []


func _ready() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	var claro := Color("fbf6ec")
	var verde := Color("4aa79a")
	var escuro := Color("4a4038")
	Formas.cilindro(_corpo, 0.38, 0.38, 0.1, Vector3(0, 0.1, 0), verde)
	Formas.cilindro(_corpo, 0.36, 0.32, 0.06, Vector3(0, 0.18, 0), claro)
	Formas.cilindro(_corpo, 0.11, 0.11, 0.05, Vector3(0, 0.22, -0.06), Color("ffc928"))
	for lado: float in [-1.0, 1.0]:
		# Orelhas e olhos, para combinar com os hóspedes.
		Formas.cilindro(_corpo, 0.1, 0.0, 0.17, Vector3(lado * 0.2, 0.28, -0.02), verde)
		Formas.esfera(_corpo, 0.045, Vector3(lado * 0.11, 0.22, 0.23), escuro)
		var escova := Node3D.new()
		escova.position = Vector3(lado * 0.26, 0.04, 0.26)
		add_child(escova)
		for giro in [0.0, 60.0, 120.0]:
			Formas.caixa(escova, Vector3(0.3, 0.02, 0.03), Vector3.ZERO, escuro).rotation_degrees.y = giro
		_escovas.append(escova)
		Formas.fundir(escova)
	Formas.fundir(_corpo)
	recolher()


func _process(_delta: float) -> void:
	visible = comprado()


func comprado() -> bool:
	return "aspirador" in hotel.partida.itens


## De volta à base, para começar outro dia.
func recolher() -> void:
	_soltar()
	_desistiu.clear()
	position = Mapa.BASE_ASPIRADOR
	rotation.y = Mapa.GIRO_BASE


func limpando(s: Node3D) -> bool:
	return resta > 0.0 and alvo == s


func passo(dt: float) -> void:
	if not comprado():
		return
	# Alguém pode ter limpado antes, ou estar a caminho.
	if alvo != null and (not is_instance_valid(alvo) or not alvo in hotel.sujeiras or (resta <= 0.0 and _de_outro(alvo))):
		_soltar()
	if resta > 0.0:
		_limpar(dt)
		return
	if alvo == null:
		alvo = _mais_perto()
	if alvo == null:
		if _ir(Mapa.BASE_ASPIRADOR, 0.08, dt):
			rotation.y = lerp_angle(rotation.y, Mapa.GIRO_BASE, minf(1.0, dt * 6.0))
		return
	var antes := position
	var chegou := _ir(alvo.position, PERTO_DO_BANHEIRO if alvo.has_meta("banheiro") else PERTO, dt)
	_parado = _parado + dt if position.distance_to(antes) < dt * 0.2 else 0.0
	if chegou or (_parado > PARADO and _distancia(alvo.position) < ALCANCE):
		resta = hotel.duracao("limpar") * Regras.FATOR_ASPIRADOR
		_tamanho = alvo.scale
		_parado = 0.0
	elif _parado > PARADO:
		_desistiu.append(alvo)
		_soltar()


func _soltar() -> void:
	if resta > 0.0 and is_instance_valid(alvo):
		alvo.scale = _tamanho
	alvo = null
	resta = 0.0
	_parado = 0.0


## A sujeira encolhe até sumir, enquanto o corpo balança e as escovas giram.
func _limpar(dt: float) -> void:
	var total := hotel.duracao("limpar") * Regras.FATOR_ASPIRADOR
	resta -= dt
	_virar(alvo.position - position, dt)
	_corpo.rotation.y = 0.25 * sin(resta * 9.0)
	_girar_escovas(dt)
	alvo.scale = _tamanho * clampf(resta / total, 0.05, 1.0)
	if resta <= 0.0:
		var feita := alvo
		_corpo.rotation.y = 0.0
		_soltar()
		hotel.concluir_cuidado("limpar", feita, null)


func _girar_escovas(dt: float) -> void:
	for i in _escovas.size():
		_escovas[i].rotation.y += dt * (14.0 if i == 0 else -14.0)


func _de_outro(s: Node3D) -> bool:
	return hotel.equipe.any(func(f: Funcionario) -> bool: return f.alvo == s)


func _mais_perto() -> Node3D:
	var melhor: Node3D = null
	for s in hotel.sujeiras:
		if not s in _desistiu and not _de_outro(s) and (melhor == null or _distancia(s.position) < _distancia(melhor.position)):
			melhor = s
	return melhor


func _distancia(ponto: Vector3) -> float:
	return Vector2(ponto.x - position.x, ponto.z - position.z).length()


func _ir(ponto: Vector3, perto: float, dt: float) -> bool:
	if _distancia(ponto) <= perto:
		return true
	var falta := Mapa.pela_ponta(position, Mapa.desvio(position, ponto)) - position
	falta.y = 0
	position = hotel.mapa.corrigir(position + falta.limit_length(Regras.VELOCIDADE_ASPIRADOR * dt), RAIO)
	_virar(falta, dt)
	_girar_escovas(dt)
	return false


func _virar(para: Vector3, dt: float) -> void:
	if Vector2(para.x, para.z).length() > 0.01:
		rotation.y = lerp_angle(rotation.y, atan2(para.x, para.z), minf(1.0, dt * 8.0))
