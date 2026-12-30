class_name Taxi
extends Node3D
## O táxi do hotel: sai quando o dia abre, some pela rua durante a rota e volta com os pets.

const VAGA := Vector3(-2.7, 0, 9.9)
const ESQUINA := Vector3(-6.3, 0, 9.9)
const RUA := Vector3(-6.3, 0, 17.0)
const VELOCIDADE := 4.5
## Segundos entre um pet e outro ao descer.
const PAUSA_DESCIDA := 1.2

var hotel: Hotel
## Quem ele traz hoje: {hospede, contente}.
var a_bordo: Array[Dictionary] = []
## Segundos até estar de volta à vaga.
var falta := 0.0
var _caminho: Array[Vector3] = []
var _voltando := false
var _pausa := 0.0
var _corpo: Node3D


func _ready() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	var amarelo := Color("ffc928")
	var escuro := Color("4a4038")
	var vidro := Color("a9dbe8")
	var claro := Color("fff6e6")
	# De frente para +z.
	Formas.caixa(_corpo, Vector3(1.25, 0.42, 2.5), Vector3(0, 0.5, 0), amarelo)
	Formas.caixa(_corpo, Vector3(1.29, 0.1, 2.56), Vector3(0, 0.33, 0), escuro)
	Formas.caixa(_corpo, Vector3(1.1, 0.42, 1.3), Vector3(0, 0.9, -0.2), vidro)
	Formas.caixa(_corpo, Vector3(1.16, 0.1, 1.36), Vector3(0, 1.14, -0.2), amarelo)
	for lado: float in [-1.0, 1.0]:
		for z: float in [-0.86, -0.2, 0.46]:
			Formas.caixa(_corpo, Vector3(0.07, 0.44, 0.08), Vector3(lado * 0.54, 0.9, z), amarelo)
		# A faixa xadrez.
		for i in 10:
			Formas.caixa(_corpo, Vector3(0.02, 0.09, 0.12), Vector3(lado * 0.63, 0.55 + 0.09 * (i % 2), -0.54 + i * 0.12), escuro)
		for z: float in [-0.78, 0.78]:
			var roda := Formas.cilindro(_corpo, 0.27, 0.27, 0.2, Vector3(lado * 0.56, 0.27, z), escuro)
			roda.rotation_degrees.z = 90
			var calota := Formas.cilindro(_corpo, 0.13, 0.13, 0.22, Vector3(lado * 0.57, 0.27, z), claro)
			calota.rotation_degrees.z = 90
		Formas.esfera(_corpo, 0.11, Vector3(lado * 0.42, 0.55, 1.24), claro)
		Formas.caixa(_corpo, Vector3(0.2, 0.1, 0.05), Vector3(lado * 0.45, 0.56, -1.25), Color("d6392f"))
		# Orelhas, para combinar com os hóspedes.
		Formas.cilindro(_corpo, 0.17, 0.0, 0.32, Vector3(lado * 0.42, 1.33, 0.3), amarelo)
	Formas.esfera(_corpo, 0.1, Vector3(0, 0.62, 1.27), escuro)
	Formas.caixa(_corpo, Vector3(0.42, 0.24, 0.85), Vector3(0, 1.3, -0.25), claro)
	Formas.fundir(_corpo)
	# Deitado no alto, para a câmera ler com o táxi de volta à vaga.
	var letreiro := Label3D.new()
	letreiro.text = "TÁXI"
	letreiro.font_size = 64
	letreiro.pixel_size = 0.0052
	letreiro.modulate = Color("5b3a21")
	letreiro.outline_size = 0
	letreiro.position = Vector3(0, 1.43, -0.25)
	letreiro.rotation_degrees = Vector3(-90, -90, 0)
	_corpo.add_child(letreiro)
	recolher()


func _process(_delta: float) -> void:
	visible = "taxi" in hotel.partida.itens


## Na vaga e vazio, virado para a saída.
func recolher() -> void:
	a_bordo.clear()
	_caminho.clear()
	_voltando = false
	falta = 0.0
	position = VAGA
	rotation.y = -PI / 2.0


func sair(passageiros: Array[Dictionary], minutos: int) -> void:
	a_bordo = passageiros
	falta = minutos * Regras.SEGUNDOS_POR_MINUTO
	_caminho = [ESQUINA, RUA]
	_voltando = false
	_pausa = 0.0


func passo(dt: float) -> void:
	falta = maxf(0.0, falta - dt)
	if not a_bordo.is_empty() and not _voltando and falta <= (RUA.distance_to(ESQUINA) + ESQUINA.distance_to(VAGA)) / VELOCIDADE:
		_voltando = true
		position = RUA
		rotation.y = PI
		_caminho = [ESQUINA, VAGA]
	if not _caminho.is_empty():
		var mira := _caminho[0] - position
		position = position.move_toward(_caminho[0], VELOCIDADE * dt)
		rotation.y = lerp_angle(rotation.y, atan2(mira.x, mira.z), minf(1.0, dt * 9.0))
		_corpo.position.y = 0.03 * absf(sin(falta * 14.0))
		if position == _caminho[0]:
			_caminho.pop_front()
		return
	_corpo.position.y = 0.0
	if _voltando and not a_bordo.is_empty():
		_pausa -= dt
		if _pausa <= 0.0:
			_pausa = PAUSA_DESCIDA
			hotel.receber_do_taxi(a_bordo.pop_front())
