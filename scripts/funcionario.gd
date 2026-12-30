class_name Funcionario
extends Pessoa
## Segue uma lista de passos para a sua função e, sem trabalho, volta ao posto.

const MODELOS := {"adestrador": "male_adult_01", "veterinario": "medical_female_01", "tratador": "male_adult_04", "banhista": "gardener_male_01", "monitor": "female_adult_03", "limpeza": "construction_male_02"}
const POSTOS := {
	"tratador": Vector3(-4, 0, -1.5), "banhista": Vector3(-3, 0, 3.6),
	"monitor": Vector3(3.2, 0, 2.5), "limpeza": Vector3(1.0, 0, -1.0),
	"veterinario": Vector3(2.45, 0, 3.6), "adestrador": Vector3(14.9, 0, -3.6),
}

var funcao := ""
## Pet ou sujeira que este funcionário escolheu, para outro não repetir.
var alvo: Node3D = null
var _plano: Array[Dictionary] = []


func _ready() -> void:
	vestir(MODELOS[funcao])
	if funcao == "adestrador":
		Personagens.bone(self, Color("2f6fb5"))
	fator_tempo = Regras.FATOR_FUNCIONARIO
	position = POSTOS[funcao]


func passo(dt: float) -> void:
	if ocupada():
		continuar_cuidado(dt)
		return
	if _plano.is_empty():
		alvo = null
		_plano = _devolver() if guiando != null else _planejar()
		if _plano.is_empty():
			_ir(POSTOS[funcao], 0.2, dt)
			return
	if not is_instance_valid(alvo):
		_desistir()
		return
	var p := _plano[0]
	match p.faz:
		"ir":
			if _ir(p.ponto, 0.25, dt):
				_plano.pop_front()
		"ir_alvo":
			if alvo is Pet and alvo.guia != null:
				_desistir()
			elif _ir(alvo.position, 1.3, dt):
				_plano.pop_front()
		"guiar":
			if hotel.guiar(self, alvo):
				_plano.pop_front()
			else:
				_desistir()
		"cuidar":
			if hotel.pode_cuidar(p.tipo, alvo, self):
				comecar(p.tipo, alvo)
				_plano.pop_front()
			elif hotel.so_falta_a_vez(p.tipo, alvo, self):
				andar(Vector3.ZERO, 0.0, dt)  # Banheira ou mesa ocupada: espera.
			else:
				_desistir()
		"espaco":
			if guiando == null or not hotel.deixar_no_espaco(self, guiando.espaco):
				_desistir()
			else:
				_plano.pop_front()
		"area":
			if guiando == null or not hotel.soltar_na_area(self, p.area):
				_desistir()
			else:
				_plano.pop_front()


func _desistir() -> void:
	_plano.clear()
	alvo = null


func _ir(ponto: Vector3, perto: float, dt: float) -> bool:
	var falta := Vector3(ponto.x - position.x, 0, ponto.z - position.z)
	if falta.length() <= perto:
		andar(Vector3.ZERO, 0.0, dt)
		return true
	var mira := Mapa.desvio(position, ponto) - position
	mira.y = 0
	andar(mira.normalized() * minf(1.0, mira.length() / (Regras.VELOCIDADE_FUNCIONARIO * dt)), Regras.VELOCIDADE_FUNCIONARIO, dt)
	return false


func _livre(n: Node3D) -> bool:
	for f in hotel.equipe:
		if f != self and f.alvo == n:
			return false
	if hotel.aspirador.limpando(n):
		return false
	return not (n is Pet) or n.guia == null


func _devolver() -> Array[Dictionary]:
	alvo = guiando
	return [{"faz": "ir", "ponto": _entrada(guiando)}, {"faz": "espaco"}]


func _entrada(p: Pet) -> Vector3:
	return Vector3(Mapa.centro_espaco(p.espaco).x, 0, Mapa.CORREDOR - 0.3)


func _planejar() -> Array[Dictionary]:
	match funcao:
		"tratador":
			for tipo: String in ["comida", "agua"]:
				alvo = _mais_urgente(tipo, func(p: Pet) -> bool: return hotel.impedimento(tipo, p, self) == "")
				if alvo != null:
					return [{"faz": "ir_alvo"}, {"faz": "cuidar", "tipo": tipo}]
		"banhista":
			if hotel.partida.estoque.xampu > 0:
				alvo = _mais_urgente("banho", func(_p: Pet) -> bool: return true)
			if alvo != null:
				return [
					{"faz": "ir_alvo"}, {"faz": "guiar"}, {"faz": "ir", "ponto": Mapa.PONTO_BANHO},
					{"faz": "cuidar", "tipo": "banho"}, {"faz": "ir", "ponto": _entrada(alvo)}, {"faz": "espaco"},
				]
		"veterinario":
			for tipo in ["emergencia", "tratamento", "castracao", "vacina"]:
				if hotel.partida.estoque[Regras.SERVICOS[tipo].suprimento] <= 0:
					continue
				alvo = _mais_urgente(tipo, func(_p: Pet) -> bool: return true)
				if alvo != null:
					return [
						{"faz": "ir_alvo"}, {"faz": "guiar"}, {"faz": "ir", "ponto": Mapa.SALAS[Regras.SERVICOS[tipo].sala].ponto},
						{"faz": "cuidar", "tipo": tipo}, {"faz": "ir", "ponto": _entrada(alvo)}, {"faz": "espaco"},
					]
		"adestrador":
			alvo = _mais_urgente("aula", func(_p: Pet) -> bool: return true)
			if alvo != null:
				return [
					{"faz": "ir_alvo"}, {"faz": "guiar"}, {"faz": "ir", "ponto": Mapa.PONTO_AULA},
					{"faz": "cuidar", "tipo": "aula"}, {"faz": "ir", "ponto": _entrada(alvo)}, {"faz": "espaco"},
				]
		"monitor":
			return _planejar_monitor()
		"limpeza":
			var distancia := INF
			for s in hotel.sujeiras:
				if _livre(s) and s.position.distance_to(position) < distancia:
					distancia = s.position.distance_to(position)
					alvo = s
			if alvo != null:
				return [{"faz": "ir_alvo"}, {"faz": "cuidar", "tipo": "limpar"}]
	return []


func _planejar_monitor() -> Array[Dictionary]:
	var na_area: Array[Pet] = []
	for i in hotel.areas():
		na_area.append_array(hotel.pets_na_area(i))
	# Primeiro os que se estranham; depois quem já brincou e pode voltar.
	for em_conflito in [true, false]:
		for p in na_area:
			if p.espaco >= 0 and _livre(p) and (p.rival != null if em_conflito else not p.pendente("brincar")):
				alvo = p
				return [{"faz": "ir_alvo"}, {"faz": "guiar"}, {"faz": "ir", "ponto": _entrada(p)}, {"faz": "espaco"}]
	alvo = _mais_urgente("brincar", func(p: Pet) -> bool: return not p.doente() and hotel.area_para(p) >= 0)
	if alvo == null:
		return []
	var area := hotel.area_para(alvo)
	return [{"faz": "ir_alvo"}, {"faz": "guiar"}, {"faz": "ir", "ponto": Mapa.ENTRADA_AREA[area]}, {"faz": "area", "area": area}]


func _mais_urgente(tipo: String, serve: Callable) -> Pet:
	var melhor: Pet = null
	var espera := -1.0
	for p in hotel.pets:
		if p.lugar != Pet.Lugar.ESPACO or not _livre(p) or not serve.call(p):
			continue
		for pedido in p.pendentes():
			if pedido.tipo == tipo and pedido.espera > espera:
				espera = pedido.espera
				melhor = p
	return melhor
