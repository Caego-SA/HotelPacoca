class_name Pessoa
extends Node3D
## O que jogador e funcionários têm em comum: andar, guiar um pet e cuidar.

const RAIO := 0.35

var hotel: Hotel
var guiando: Pet = null
## Cuidado em andamento: {tipo, alvo, resta, total}, ou vazio.
var cuidado := {}
var fator_tempo := 1.0
var _corpo: Node3D
var _passos := 0.0


func ocupada() -> bool:
	return not cuidado.is_empty()


func andar(direcao: Vector3, velocidade: float, dt: float) -> void:
	if direcao.length_squared() < 0.0001:
		_corpo.position.y = 0.0
		return
	direcao = direcao.limit_length(1.0)
	position = hotel.mapa.corrigir(position + direcao * velocidade * dt, RAIO)
	rotation.y = lerp_angle(rotation.y, atan2(direcao.x, direcao.z), minf(1.0, dt * 14.0))
	_passos += dt * velocidade * 2.4
	_corpo.position.y = absf(sin(_passos)) * 0.07


func comecar(tipo: String, alvo: Node3D) -> void:
	var total := hotel.duracao(tipo) * fator_tempo
	cuidado = {"tipo": tipo, "alvo": alvo, "resta": total, "total": total}
	if tipo == "banho":
		alvo.tomando_banho = true


func cancelar() -> void:
	if cuidado.get("tipo", "") == "banho" and is_instance_valid(cuidado.alvo):
		cuidado.alvo.tomando_banho = false
	cuidado = {}


## Avança o cuidado em andamento. Outra pessoa pode ter resolvido antes: aí ele é cancelado.
func continuar_cuidado(dt: float) -> void:
	if not ocupada():
		return
	if not is_instance_valid(cuidado.alvo) or not hotel.pode_cuidar(cuidado.tipo, cuidado.alvo, self):
		cancelar()
		return
	cuidado.resta -= dt
	if cuidado.resta <= 0.0:
		var feito := cuidado
		cancelar()
		hotel.concluir_cuidado(feito.tipo, feito.alvo, self)


func vestir(roupa: Color, chapeu: Color) -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	for x in [-0.13, 0.13]:
		Formas.cilindro(_corpo, 0.09, 0.1, 0.5, Vector3(x, 0.25, 0), Color("4a4e69"))
	Formas.cilindro(_corpo, 0.3, 0.22, 0.65, Vector3(0, 0.8, 0), roupa)
	for x in [-0.32, 0.32]:
		var braco := Formas.cilindro(_corpo, 0.07, 0.08, 0.5, Vector3(x, 0.85, 0.02), roupa.darkened(0.12))
		braco.rotation_degrees.z = 14 * signf(x)
	Formas.esfera(_corpo, 0.25, Vector3(0, 1.35, 0), Color("d9a27a"))
	Formas.cilindro(_corpo, 0.27, 0.22, 0.16, Vector3(0, 1.52, 0), chapeu)
	Formas.caixa(_corpo, Vector3(0.36, 0.04, 0.25), Vector3(0, 1.47, 0.28), chapeu)
