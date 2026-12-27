class_name Pessoa
extends Node3D
## O que jogador e funcionários têm em comum: andar, guiar um pet e cuidar.

const RAIO := 0.35

var hotel: Hotel
var guiando: Pet = null
## Cuidado em andamento: {tipo, alvo, resta, total}, ou vazio.
var cuidado := {}
var fator_tempo := 1.0
var _animacoes: AnimationPlayer


func ocupada() -> bool:
	return not cuidado.is_empty()


func andar(direcao: Vector3, velocidade: float, dt: float) -> void:
	if direcao.length_squared() < 0.0001:
		Formas.animar(_animacoes, _pose_do_cuidado() if ocupada() else "idle")
		return
	direcao = direcao.limit_length(1.0)
	position = hotel.mapa.corrigir(position + direcao * velocidade * dt, RAIO)
	rotation.y = lerp_angle(rotation.y, atan2(direcao.x, direcao.z), minf(1.0, dt * 14.0))
	Personagens.andar(_animacoes, velocidade)


## Na aula a pessoa dá os comandos em pé; nos outros cuidados, ela se abaixa.
func _pose_do_cuidado() -> String:
	return "emote-yes" if cuidado.tipo == "aula" else "interact-right"


func comecar(tipo: String, alvo: Node3D) -> void:
	var total := hotel.duracao(tipo) * fator_tempo
	cuidado = {"tipo": tipo, "alvo": alvo, "resta": total, "total": total}
	Formas.animar(_animacoes, _pose_do_cuidado())
	rotation.y = atan2(alvo.position.x - position.x, alvo.position.z - position.z)
	if tipo == "banho":
		alvo.tomando_banho = true
	elif tipo == "aula":
		alvo.treino = 0.0
	elif Regras.SERVICOS.has(tipo):
		alvo.sala = Regras.SERVICOS[tipo].sala
		alvo.na_mesa = true


func cancelar() -> void:
	if ocupada() and is_instance_valid(cuidado.alvo):
		if cuidado.tipo == "banho":
			cuidado.alvo.tomando_banho = false
		elif cuidado.tipo == "aula":
			cuidado.alvo.treino = -1.0
		elif Regras.SERVICOS.has(cuidado.tipo):
			cuidado.alvo.na_mesa = false
	cuidado = {}


## Avança o cuidado em andamento. Outra pessoa pode ter resolvido antes: aí ele é cancelado.
func continuar_cuidado(dt: float) -> void:
	if not ocupada():
		return
	if not is_instance_valid(cuidado.alvo) or not hotel.pode_cuidar(cuidado.tipo, cuidado.alvo, self):
		cancelar()
		return
	cuidado.resta -= dt
	if cuidado.tipo == "aula":
		cuidado.alvo.treino = clampf(1.0 - cuidado.resta / cuidado.total, 0.0, 1.0)
		var ate: Vector3 = cuidado.alvo.position - position
		rotation.y = lerp_angle(rotation.y, atan2(ate.x, ate.z), minf(1.0, dt * 6.0))
	if cuidado.resta <= 0.0:
		var feito := cuidado
		cancelar()
		hotel.concluir_cuidado(feito.tipo, feito.alvo, self)


func vestir(modelo: String) -> void:
	_animacoes = Personagens.pessoa(self, modelo)
	Formas.animar(_animacoes, "idle")
