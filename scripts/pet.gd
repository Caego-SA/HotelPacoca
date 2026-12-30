class_name Pet
extends Node3D
## Um hóspede: seus pedidos, sua satisfação e seu corpo.

enum Lugar { RECEPCAO, ESPACO, GUIADO, AREA }

const COLEIRAS := {"calmo": "3f8fd2", "brincalhao": "f2c14e", "territorial": "d6392f"}
const ALTURA_VOO := 0.75
const RAIO_BOLA := 0.36

var hospede: Dictionary
var satisfacao := Regras.SATISFACAO_INICIAL
var lugar := Lugar.RECEPCAO
## Espaço reservado para este pet, ou -1.
var espaco := -1
var guia: Pessoa = null
var tempo := 0.0
var tomando_banho := false
var na_mesa := false
## A sala da mesa em que está sendo atendido, em Mapa.SALAS.
var sala := "clinica"
## Parte do percurso da escola já feita, de 0 a 1, ou -1 fora da aula.
var treino := -1.0
var aulas_hoje := 0
## Onde está brincando, em Mapa.AREAS.
var area := 0
## Segundos passados na área comum com um pet doente.
var exposicao := 0.0
var vacinado_hoje := false
var castrado_hoje := false
var brincando := 0.0
## Se está usando a máquina de carinho, se já chegou à almofada e quantos segundos faltam para o próximo carinho.
var na_maquina := false
var na_almofada := false
var resta_maquina := 0.0
## Segundos restantes do aviso de conflito; 0 quando está em paz.
var conflito := 0.0
var rival: Pet = null
var pausa_conflito := 0.0
var brigas := 0
var comeu_especial := false
var ganhou_petisco := false
var ganhou_sache := false
var carinhos := 0
var pausa_carinho := 0.0
## Lugar na recepção para onde caminha ao chegar.
var vaga := Vector3.ZERO
## De noite, dorme mesmo se o dia não foi bom.
var dormindo := false
## O chamado que o acordou durante a noite, ou "".
var chamado := ""
## Multiplica as perdas; as caminhas macias o reduzem.
var conforto := 1.0
## O que vai fazer no próprio espaço, em ordem: {tipo: "comer", "beber" ou "banheiro", resta}.
var afazeres: Array[Dictionary] = []
var _sujeiras: Array = []
var _destino := Vector3.ZERO
var _corpo: Node3D
## A bolinha em que o hamster passeia fora do espaço, ou null.
var _bola: Node3D
var _animacoes: AnimationPlayer
## Animação curta que passa na frente das outras, e quanto falta dela.
var _gesto := ""
var _resta_gesto := 0.0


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


func doente() -> bool:
	return pendente("tratamento")


## Vacina em dia, ou já tratado hoje: não pega a doença dos outros.
func imune() -> bool:
	return vacinado_hoje or hospede.get("imune", false) or Regras.pede(hospede, "tratamento")


## O serviço mais urgente que este pet espera, em qualquer sala ou só na dada, ou "".
func servico(em_sala := "") -> String:
	for tipo in ["emergencia", "tratamento", "castracao", "vacina"]:
		if pendente(tipo) and em_sala in ["", Regras.SERVICOS[tipo].sala]:
			return tipo
	return ""


## Depois da castração, o pet usa o colar de proteção e não toma banho nem brinca.
func repousando() -> bool:
	return hospede.get("repouso", false)


## Os pedidos que o repouso dispensa contam como feitos, com a espera que já tinham.
func castrar() -> void:
	castrado_hoje = true
	hospede.castrado = true
	hospede.repouso = true
	for p in hospede.pedidos:
		if p.tipo in Regras.PARADO_NO_REPOUSO:
			p.estado = "feito"
	Personagens.por_colar(_corpo, hospede.especie)


## A máquina não espera a pausa entre os carinhos do jogador.
func quer_maquina() -> bool:
	return carinhos < Regras.CARINHOS_POR_DIA and rival == null


func usar_maquina() -> void:
	na_maquina = true
	resta_maquina = Regras.TEMPO_MAQUINA


func sair_da_maquina() -> void:
	na_maquina = false
	na_almofada = false


func treinando() -> bool:
	return treino >= 0.0


## Aulas já feitas, contando as de hoje.
func aulas() -> int:
	return mini(Regras.TRUQUES.size(), hospede.get("aulas", 0) + aulas_hoje)


func tudo_feito() -> bool:
	return hospede.pedidos.all(func(p: Dictionary) -> bool: return p.estado == "feito")


## Devolve quanta satisfação o cuidado rendeu.
func atender(tipo: String, extra := 0.0) -> float:
	for p in hospede.pedidos:
		if p.tipo == tipo and p.estado == "pendente":
			p.estado = "feito"
			var ganho: float = Regras.GANHO[tipo]
			if tipo == "brincar" and hospede.temperamento == "brincalhao":
				ganho = Regras.GANHO_BRINCAR_BRINCALHAO
			ganho += extra
			mudar_satisfacao(ganho)
			return ganho
	return 0.0


func mudar_satisfacao(valor: float) -> void:
	satisfacao = clampf(satisfacao + valor, 0.0, Regras.SATISFACAO_MAXIMA)


## Avança os pedidos. `incomodos` soma as perdas por segundo que vêm do ambiente.
func passar_tempo(dt: float, incomodos: float) -> void:
	tempo += dt
	pausa_conflito = maxf(0.0, pausa_conflito - dt)
	pausa_carinho = maxf(0.0, pausa_carinho - dt)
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


func aceita_carinho() -> bool:
	return carinhos < Regras.CARINHOS_POR_DIA and pausa_carinho <= 0.0 and rival == null and not tomando_banho and not na_mesa and not treinando()


func vai_sujar() -> bool:
	if tomando_banho or na_mesa or treinando() or na_maquina or not afazeres.is_empty() or _sujeiras.is_empty() or tempo < _sujeiras[0]:
		return false
	_sujeiras.pop_front()
	return true


func comer() -> void:
	afazeres.append({"tipo": "comer", "resta": Regras.TEMPO_COMER})


func beber() -> void:
	afazeres.append({"tipo": "beber", "resta": Regras.TEMPO_BEBER})


func ir_ao_banheiro() -> void:
	afazeres.append({"tipo": "banheiro", "resta": Regras.TEMPO_BANHEIRO})


## Ao sair do espaço, quem ia ao banheiro fica com vontade.
func interromper() -> void:
	if afazeres.any(func(a: Dictionary) -> bool: return a.tipo == "banheiro"):
		_sujeiras.push_front(tempo + Regras.TEMPO_SEGURAR)
	afazeres.clear()


func tem_racao() -> bool:
	return afazeres.any(func(a: Dictionary) -> bool: return a.tipo == "comer")


## Avança o que o pet faz no espaço. Devolve o que ele acabou de terminar, ou "".
func passar_afazeres(dt: float) -> String:
	if afazeres.is_empty() or not _chegou():
		return ""
	afazeres[0].resta -= dt
	return afazeres.pop_front().tipo if afazeres[0].resta <= 0.0 else ""


func _canto() -> String:
	return "cama" if afazeres.is_empty() else afazeres[0].tipo


func _parada() -> Vector3:
	return Mapa.ponto_do_espaco(espaco, Mapa.PARADA[_canto()])


func _chegou() -> bool:
	return lugar == Lugar.ESPACO and position.distance_to(_parada()) < 0.05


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
	if vistos.has("remedio") or vistos.has("tratamento") or vistos.has("emergencia") or (hospede.especial == "dieta" and not comeu_especial):
		mudar_satisfacao(-Regras.PERDA_ESPECIAL)
	if brigas > 0:
		faltas.append("se estranhou com outro pet")
	return faltas


## Altura do corpo acima do lugar do pet: o pássaro voa ao andar e descansa no poleiro.
func _altura(andando: bool) -> float:
	match hospede.especie:
		"passaro":
			if tomando_banho or na_mesa or na_almofada:
				return 0.0
			if lugar == Lugar.ESPACO and _canto() == "cama" and _chegou():
				return Mapa.POLEIRO
			return ALTURA_VOO if andando else 0.0
		"hamster":
			return 0.05 if _bola.visible else 0.0
	return 0.0


## Onde fica a barra de satisfação, acima da cabeça.
func topo() -> float:
	return 1.25 if _corpo == null or not Regras.ESPECIES_NOVAS.has(hospede.especie) else 0.95 + _corpo.position.y


func _rolar_bola(andou: Vector3) -> void:
	_bola.visible = not na_mesa and not tomando_banho and not na_almofada and (lugar != Lugar.ESPACO or position.z > Mapa.GRADE)
	if andou.length() > 0.0001:
		_bola.global_rotate(Vector3.UP.cross(andou).normalized(), andou.length() / RAIO_BOLA)


func mover(dt: float) -> void:
	var antes := position
	if tomando_banho:
		position = Mapa.BANHEIRA + Vector3(0, 0.45, 0)
	elif na_mesa:
		position = Mapa.SALAS[sala].mesa + Vector3(0, 0.82, 0)
	elif treinando():
		position = Mapa.no_percurso(treino)
	elif guia != null:
		var d := guia.position - position
		d.y = 0
		if d.length() > 1.0:
			var mira := Mapa.pela_passagem(position, Mapa.pelo_portao(position, guia.position))
			position = position.move_toward(Vector3(mira.x, position.y, mira.z), (d.length() - 1.0) * minf(1.0, dt * 10.0))
		position.y = 0
	elif lugar == Lugar.RECEPCAO:
		# Quem desce do táxi, no jardim, passa antes pela porta.
		position = position.move_toward(Mapa.PORTA if position.z > Mapa.PORTA.z + 0.01 else vaga, dt * 3.0)
	elif lugar == Lugar.ESPACO:
		position = position.move_toward(Mapa.pelo_portao(position, _parada()), dt * 3.0)
	elif lugar == Lugar.AREA:
		if rival != null:
			var ate := rival.position - position
			if ate.length() > 1.1:
				position = position.move_toward(rival.position, dt * 2.0)
			_virar(ate)
		elif na_maquina:
			_ir_a_maquina(dt)
		else:
			if position.distance_to(_destino) < 0.2 or Mapa.area_em(_destino) != area:
				var a := Mapa.AREAS[area].grow(-0.8)
				_destino = Vector3(randf_range(a.position.x, a.end.x), 0, randf_range(a.position.y, a.end.y))
			position = position.move_toward(_destino, dt * (2.4 if brincando > 0.0 else 0.8))
	if lugar == Lugar.AREA and not na_maquina:
		position.y = move_toward(position.y, 0.0, dt * 2.0)  # Quem desceu da almofada volta ao chão.
	var andou := position - antes
	andou.y = 0
	var andando := andou.length() > dt * 0.3
	if andando and not tomando_banho and not na_mesa and not na_almofada:
		_virar(andou)
	elif lugar == Lugar.ESPACO:
		_virar(Mapa.OLHAR[_canto()])  # Na cama, descansa de frente para a câmera.
	# Nos saltos e na rampa, o corpo acompanha a subida e a descida.
	var inclina := -atan2(position.y - antes.y, andou.length()) if treinando() and andando else 0.0
	rotation.x = lerp_angle(rotation.x, inclina, 0.25)
	if _bola != null:
		_rolar_bola(andou)
	_corpo.position.y = move_toward(_corpo.position.y, _altura(andando), dt * 2.5)
	_resta_gesto -= dt
	_escolher_animacao(andando)


## Vai até a máquina, sobe na almofada e fica de lado para a mão.
func _ir_a_maquina(dt: float) -> void:
	var almofada := Mapa.MAQUINA + Vector3(0, Mapa.ALTURA_ALMOFADA, 0)
	if not na_almofada:
		var longe := Vector2(almofada.x - position.x, almofada.z - position.z).length() > 0.8
		position = position.move_toward(Vector3(almofada.x, 0.0 if longe else almofada.y, almofada.z), dt * 2.4)
		na_almofada = position.distance_to(almofada) < 0.05
	else:
		rotation.y = lerp_angle(rotation.y, Mapa.GIRO_MAQUINA, 0.25)


func gesto(nome: String, duracao: float) -> void:
	_gesto = nome
	_resta_gesto = duracao


func _escolher_animacao(andando: bool) -> void:
	var antes := _animacoes.current_animation
	if chamado != "":
		Formas.animar(_animacoes, "scared" if chamado == "pesadelo" else "idle")
	elif dormindo:
		Formas.animar(_animacoes, "sleep")
	elif rival != null:
		Formas.animar(_animacoes, "scared")
	elif tomando_banho:
		Formas.animar(_animacoes, "shake")
	elif not andando and _canto() in ["comer", "beber"]:
		Formas.animar(_animacoes, "eat")
	elif _resta_gesto > 0.0 and not (andando and lugar == Lugar.ESPACO):
		Formas.animar(_animacoes, _gesto)
	elif na_mesa:
		Formas.animar(_animacoes, "idle")
	elif andando:
		Formas.animar(_animacoes, "run" if treinando() or guia != null or brincando > 0.0 else "walk")
	elif lugar == Lugar.ESPACO and afazeres.is_empty() and satisfacao >= 80.0 and pendentes().is_empty():
		Formas.animar(_animacoes, "sleep")
	else:
		Formas.animar(_animacoes, "idle")
	if (antes == "sleep") != (_animacoes.current_animation == "sleep"):
		Personagens.fechar_olhos(_corpo, hospede.especie, hospede.pelo, antes != "sleep")


func _virar(direcao: Vector3) -> void:
	rotation.y = lerp_angle(rotation.y, atan2(direcao.x, direcao.z), 0.25)


func _ready() -> void:
	_corpo = Node3D.new()
	add_child(_corpo)
	_animacoes = Personagens.pet(_corpo, hospede.especie, hospede.pelo)
	Personagens.enfeitar(_corpo, hospede.especie, Color(COLEIRAS[hospede.temperamento]), hospede.vip)
	if repousando():
		Personagens.por_colar(_corpo, hospede.especie)
	if hospede.especie == "hamster":
		_montar_bola()


## Transparente, com duas faixas na cor do temperamento, que mostram o giro.
func _montar_bola() -> void:
	_bola = Node3D.new()
	_bola.position.y = RAIO_BOLA
	add_child(_bola)
	var vidro := Formas.esfera(_bola, RAIO_BOLA, Vector3.ZERO, Color(0.8, 0.93, 1.0, 0.28))
	vidro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for giro in [0, 90]:
		var aro := TorusMesh.new()
		aro.inner_radius = RAIO_BOLA - 0.02
		aro.outer_radius = RAIO_BOLA + 0.015
		aro.rings = 14
		aro.ring_segments = 4
		Formas.peca(_bola, aro, Vector3.ZERO, Color(COLEIRAS[hospede.temperamento])).rotation_degrees.x = giro
