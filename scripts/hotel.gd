class_name Hotel
extends Node3D
## Cena principal: conduz o dia e aplica as regras dos cuidados.

signal aviso(texto: String)
signal flutuou(onde: Vector3, texto: String, bom: bool)
signal fase_mudou
## Para as partículas: coracao, briga, limpo, estrela ou festa.
signal brilhou(tipo: String, onde: Vector3)

enum Fase { TITULO, PREPARAR, DIA, RESUMO, NOITE }

const PASSO_MAXIMO := 1.0 / 30.0
const VELOCIDADE_RONDA := 2.3

var fase := Fase.TITULO
var pausado := false
var partida: Partida
var relogio := 0.0
## Quantos graus faz dentro do hotel, e o ar: -1 esfria, 0 está desligado e 1 aquece.
## Cada dia começa agradável e com o ar desligado, então nada disso vai para o jogo salvo.
var temperatura := Regras.TEMPERATURA_INICIAL
var ar := 0
var pets: Array[Pet] = []
var sujeiras: Array[Node3D] = []
var equipe: Array[Funcionario] = []
var aspirador: Aspirador
var taxi: Taxi
var resumo := {}
var mapa: Mapa
var som: Som
var efeitos: Efeitos
var jogador: Jogador
var camera: Camera3D
## Segundos passados da noite, até Regras.DURACAO_NOITE.
var hora_da_noite := 0.0
var _chegadas: Array[Dictionary] = []
## Quantos chegam hoje, sem contar quem dormiu no hotel.
var _total_chegadas := 0
## Quantos já chegaram hoje, com o tutor ou de táxi: cada um tem o seu lugar na recepção.
var _recebidos := 0
## O que o táxi rendeu hoje, já sem a gasolina, e quantos pets ele trouxe.
var _corrida := 0
var _de_taxi := 0
var _intervalo := Regras.INTERVALO_CHEGADA
## Diante de quem a ronda da noite ainda passa, em x, e há quanto tempo ela está parada.
## Vazia, é o jogador que anda.
var _ronda: Array[float] = []
var _pausa_ronda := 0.0
## Os chamados que ainda virão nesta noite, os que esperam o jogador e quantos ele já atendeu.
var _chamados: Array[Dictionary] = []
var abertos: Array[Dictionary] = []
var atendidos := 0
## Objetivos cumpridos e níveis alcançados hoje, para o resumo.
var _cumpridos: Array[Dictionary] = []
var _niveis: Array[int] = []
## Serviços da clínica e da sala de castração feitos hoje: tipo -> quantos.
var _servicos := {}
## Aulas dadas hoje na escola, e quem se formou nelas.
var _aulas := 0
var _formados: Array[String] = []
## As colheitas feitas hoje na fazenda.
var colhidos: Array[String] = []
## O que está no carrinho da fazenda e o que já chegou à distribuição.
var carga: Array[String] = []
var entregues: Array[String] = []
## Os ingredientes já gastos na fábrica e as receitas feitas hoje.
var usados: Array[String] = []
var fabricados: Array[String] = []
var _desafio_perdido := false


func _ready() -> void:
	_registrar_teclas()
	som = Som.new()
	add_child(som)
	mapa = Mapa.new()
	add_child(mapa)
	efeitos = Efeitos.new()
	efeitos.hotel = self
	add_child(efeitos)
	jogador = Jogador.new()
	jogador.hotel = self
	jogador.position = Vector3(-4, 0, 0)
	add_child(jogador)
	aspirador = Aspirador.new()
	aspirador.hotel = self
	add_child(aspirador)
	taxi = Taxi.new()
	taxi.hotel = self
	add_child(taxi)
	camera = Camera3D.new()
	camera.fov = 45
	add_child(camera)
	_seguir_jogador(1.0)
	partida = Partida.nova()
	mapa.atualizar(partida)
	add_child(Interface.criar(self))
	if OS.has_feature("teste") and ResourceLoader.exists("res://testes/robo.gd"):
		add_child(load("res://testes/robo.gd").new(self))


func _registrar_teclas() -> void:
	var teclas := {
		"esquerda": [KEY_A, KEY_LEFT], "direita": [KEY_D, KEY_RIGHT],
		"cima": [KEY_W, KEY_UP], "baixo": [KEY_S, KEY_DOWN],
		"cuidar": [KEY_E, KEY_SPACE], "guiar": [KEY_Q], "petisco": [KEY_R], "sache": [KEY_T], "som": [KEY_M], "encerrar": [KEY_F], "pausar": [KEY_ESCAPE, KEY_P],
		"esfriar": [KEY_1, KEY_KP_1], "desligar_ar": [KEY_2, KEY_KP_2], "aquecer": [KEY_3, KEY_KP_3],
	}
	for acao in teclas:
		if InputMap.has_action(acao):
			continue
		InputMap.add_action(acao)
		for tecla in teclas[acao]:
			var evento := InputEventKey.new()
			evento.physical_keycode = tecla
			InputMap.action_add_event(acao, evento)


func _unhandled_input(evento: InputEvent) -> void:
	if evento.is_action_pressed("som"):
		som.alternar_tudo()
	if not fase in [Fase.DIA, Fase.NOITE]:
		return
	if evento.is_action_pressed("pausar"):
		pausado = not pausado
		fase_mudou.emit()
	elif pausado:
		return
	elif evento.is_action_pressed("cuidar"):
		jogador.apertar_cuidar()
	elif fase == Fase.NOITE:
		return
	elif evento.is_action_pressed("guiar"):
		jogador.apertar_guia()
	elif evento.is_action_pressed("petisco"):
		jogador.apertar_petisco()
	elif evento.is_action_pressed("sache"):
		jogador.apertar_sache()
	elif evento.is_action_pressed("esfriar"):
		ligar_ar(-1)
	elif evento.is_action_pressed("desligar_ar"):
		ligar_ar(0)
	elif evento.is_action_pressed("aquecer"):
		ligar_ar(1)
	elif evento.is_action_pressed("encerrar") and pode_encerrar():
		encerrar_dia()


func _process(delta: float) -> void:
	if fase == Fase.DIA and not pausado and not OS.has_feature("teste"):
		jogador.comando = Input.get_vector("esquerda", "direita", "cima", "baixo")
		avancar(delta)
	elif fase == Fase.NOITE and not pausado:
		if not OS.has_feature("teste"):
			jogador.comando = Input.get_vector("esquerda", "direita", "cima", "baixo")
		passar_noite(delta)
	elif fase == Fase.PREPARAR:
		_mover_hospedados(delta)
	_iluminar()
	_seguir_jogador(1.0 - exp(-8.0 * delta))


func _iluminar() -> void:
	var parte := 0.0
	var noite := 0.0
	# O dia já virou no resumo, então o tempo de amanhã só aparece depois da meia-noite.
	var amanha := fase == Fase.PREPARAR
	match fase:
		Fase.DIA:
			parte = relogio / Regras.DURACAO_DIA
		Fase.RESUMO:
			parte = 1.0
		Fase.NOITE:
			var hora := hora_da_noite / Regras.DURACAO_NOITE
			amanha = hora > 0.5
			# As sombras atravessam o hotel devagar, enquanto só há luar.
			parte = 1.0 - smoothstep(0.2, 0.8, hora)
			noite = smoothstep(0.0, 0.15, hora) * (1.0 - smoothstep(0.85, 1.0, hora))
	mapa.iluminar(parte, partida.evento() if amanha or fase == Fase.DIA else "calmo")
	mapa.escurecer(noite, jogador.position)


func _seguir_jogador(peso: float) -> void:
	var alvo := Vector3(clampf(jogador.position.x, mapa.camera_de(), mapa.camera_ate()), 0, clampf(jogador.position.z, -4.5, mapa.camera_frente()))
	camera.position = camera.position.lerp(alvo + Vector3(0, 12.5, 9.5), peso)
	camera.rotation_degrees = Vector3(-53, 0, 0)


## Avança a simulação em passos curtos, para um quadro lento não mudar o resultado.
func avancar(delta: float) -> void:
	while delta > 0.0 and fase == Fase.DIA:
		_passo(minf(delta, PASSO_MAXIMO))
		delta -= PASSO_MAXIMO


# --- Fases ---

func novo_jogo(n := 1) -> void:
	partida = Partida.nova(n)
	preparar()


func continuar_jogo(n: int) -> void:
	var salva := Partida.carregar_jogo(n)
	partida = salva if salva != null else Partida.nova(n)
	preparar()


## Da preparação, volta ao título para escolher outro jogo. As compras da manhã ficam salvas,
## e a aposta do desafio, que não é gravada, é devolvida. Sem conseguir salvar, não sai.
func trocar_de_jogo() -> void:
	partida.desistir_do_desafio()
	if not partida.salvar():
		aviso.emit("Não foi possível salvar o jogo")
		fase_mudou.emit()
		return
	_limpar_dia()
	_mudar_fase(Fase.TITULO)


func preparar() -> void:
	_limpar_dia()
	_renovar_fazenda()
	mapa.atualizar(partida)
	_acomodar(partida.hospedes())
	_mudar_fase(Fase.PREPARAR)


## Depois do resumo: quem fica dorme no seu espaço, e a ronda com a lanterna passa por eles.
func anoitecer() -> void:
	_limpar_dia()
	_acomodar(partida.hospedes())
	_ronda.clear()
	for p in pets:
		p.dormindo = true
		_ronda.append(Mapa.centro_espaco(p.espaco).x)
	_ronda.sort()
	_pausa_ronda = 0.0
	# Começa um espaço antes do primeiro hóspede, sem sair da ala em que ele está.
	var comeco := Mapa.LIMITE.position.x
	if not _ronda.is_empty():
		comeco = maxf(_ronda[0] - Mapa.LARGURA_ESPACO * 1.5, Mapa.LIMITE_OESTE if _ronda[0] < comeco else comeco)
	jogador.position = Vector3(comeco + Mapa.LARGURA_ESPACO / 2.0, 0, Mapa.CORREDOR + 0.4)
	hora_da_noite = 0.0
	atendidos = 0
	_chamados = Regras.chamados_da_noite(pets.map(func(p: Pet) -> String: return p.hospede.nome), partida.semente, partida.dia)
	_mudar_fase(Fase.NOITE)


func passar_noite(delta: float) -> void:
	while delta > 0.0 and fase == Fase.NOITE:
		_passo_da_noite(minf(delta, PASSO_MAXIMO))
		delta -= PASSO_MAXIMO


func _passo_da_noite(dt: float) -> void:
	hora_da_noite += dt
	if jogador.comando != Vector2.ZERO or jogador.ocupada():
		_ronda.clear()  # Quem anda ou cuida por conta própria assume a ronda.
	if _ronda.is_empty():
		jogador.passo(dt)
	else:
		_rondar(dt)
	_avancar_chamados(dt)
	_mover_hospedados(dt)
	if hora_da_noite >= Regras.DURACAO_NOITE:
		amanhecer()


## Guarda o que a noite rendeu. Vale também para quem pula o resto dela.
func amanhecer() -> void:
	partida.salvar()
	preparar()


func _avancar_chamados(dt: float) -> void:
	for c: Dictionary in _chamados.duplicate():
		if hora_da_noite < c.hora:
			break
		if Regras.CHAMADOS[c.tipo].pet:
			var p: Pet = pets.filter(func(q: Pet) -> bool: return q.hospede.nome == c.nome)[0]
			if p.chamado != "":
				continue  # Ainda não voltou a dormir do anterior.
			p.chamado = c.tipo
			c.alvo = p
			som.voz_do_pet(p)
		else:
			c.alvo = Node3D.new()
			c.alvo.position = Mapa.ONDE_CHAMA[c.tipo]
			add_child(c.alvo)
			som.tocar("sino")
		c.resta = Regras.TEMPO_CHAMADO
		abertos.append(c)
		_chamados.erase(c)
	for c: Dictionary in abertos.duplicate():
		# Quem já está sendo atendido espera o cuidado terminar.
		if jogador.cuidado.get("alvo") == c.alvo:
			continue
		c.resta -= dt
		if c.resta <= 0.0:
			_fechar_chamado(c)


func _fechar_chamado(c: Dictionary) -> void:
	abertos.erase(c)
	if c.alvo is Pet:
		c.alvo.chamado = ""
	else:
		c.alvo.queue_free()


func chamado_de(alvo: Node3D) -> Dictionary:
	for c in abertos:
		if c.alvo == alvo:
			return c
	return {}


func _atender_chamado(c: Dictionary) -> void:
	atendidos += 1
	_fechar_chamado(c)
	if c.alvo is Pet:
		for h in partida.hospedados:
			if h.nome == c.nome:
				h.satisfacao = mini(100, h.satisfacao + roundi(Regras.GANHO_CHAMADO))
		som.tocar("feliz")
		brilhou.emit("coracao", c.alvo.position)
		flutuou.emit(c.alvo.position, "+%d" % roundi(Regras.GANHO_CHAMADO), true)
	else:
		partida.moedas += Regras.MOEDAS_CHAMADO
		som.tocar("moeda")
		brilhou.emit("estrela", c.alvo.position)
		flutuou.emit(c.alvo.position, "+%d" % Regras.MOEDAS_CHAMADO, true)


## Vai até cada hóspede, espera um pouco e segue para o próximo, sem parar de dar a volta.
func _rondar(delta: float) -> void:
	var falta := _ronda[0] - jogador.position.x
	if absf(falta) > 0.1:
		jogador.andar(Vector3(signf(falta), 0, 0), minf(VELOCIDADE_RONDA, absf(falta) / maxf(delta, 0.001)), delta)
		return
	jogador.andar(Vector3.ZERO, 0.0, delta)
	jogador.rotation.y = lerp_angle(jogador.rotation.y, PI, minf(1.0, delta * 6.0))
	_pausa_ronda += delta
	if _pausa_ronda >= Regras.PAUSA_RONDA:
		_pausa_ronda = 0.0
		_ronda.append(_ronda.pop_front())


## Põe nos seus espaços os hóspedes que dormiram no hotel. Devolve os que ainda vão chegar.
func _acomodar(hospedes: Array[Dictionary]) -> Array[Dictionary]:
	for p in pets:
		p.queue_free()
	pets.clear()
	var chegam: Array[Dictionary] = []
	for h in hospedes:
		if h.dia_da_estadia == 1:
			chegam.append(h)
			continue
		var p := Pet.criar(h)
		p.satisfacao = h.satisfacao
		p.espaco = h.espaco
		p.lugar = Pet.Lugar.ESPACO
		p.position = Mapa.ponto_do_espaco(h.espaco, Mapa.PARADA.cama)
		# Acordam um de cada vez, no mesmo ritmo das chegadas.
		p.tempo = -Regras.intervalo_chegada(hospedes.size()) * pets.size()
		pets.append(p)
		add_child(p)
	return chegam


func _mover_hospedados(delta: float) -> void:
	for p in pets:
		p.mover(delta)
	mapa.arrumar_espacos(pets, [jogador] as Array[Node3D], delta)


func _renovar_fazenda() -> void:
	colhidos.clear()
	carga.clear()
	entregues.clear()
	usados.clear()
	fabricados.clear()
	mapa.fabrica.mostrar(fabricados)
	mapa.fazenda.mostrar(colhidos)
	mapa.fazenda.mostrar_entregues(0)
	mapa.fazenda.levar(jogador, 0)


func abrir_hotel() -> void:
	_renovar_fazenda()
	mapa.atualizar(partida)
	relogio = 0.0
	temperatura = Regras.TEMPERATURA_INICIAL
	ar = 0
	mapa.mostrar_ar(ar)
	_cumpridos.clear()
	_niveis.clear()
	_servicos.clear()
	_aulas = 0
	_formados.clear()
	_desafio_perdido = false
	_chegadas = _acomodar(partida.hospedes())
	if partida.evento() == "chuva":
		for p in pets:
			p._sujeiras.append(Regras.SUJEIRA_CHUVA)
	_intervalo = Regras.intervalo_chegada(_chegadas.size())
	_recebidos = 0
	_mandar_taxi()
	_total_chegadas = _chegadas.size()
	for funcao in partida.funcionarios:
		var f := Funcionario.new()
		f.funcao = funcao
		f.hotel = self
		add_child(f)
		equipe.append(f)
	_mudar_fase(Fase.DIA)


## O táxi sai para buscar quem está na rota: eles deixam de vir com o tutor.
func _mandar_taxi() -> void:
	_corrida = 0
	_de_taxi = 0
	var rota := partida.rota()
	if rota == null or rota.quantos() == 0:
		return
	var passageiros: Array[Dictionary] = []
	for p in rota.passageiros():
		for h in _chegadas:
			if h.nome == p.nome:
				passageiros.append({"hospede": h, "contente": p.contente})
	for p in passageiros:
		_chegadas.erase(p.hospede)
	_corrida = rota.ganho()
	_de_taxi = passageiros.size()
	taxi.sair(passageiros, rota.minutos())


func pode_encerrar() -> bool:
	return _chegadas.is_empty() and taxi.a_bordo.is_empty() and pets.all(func(p: Pet) -> bool: return p.tudo_feito())


func encerrar_dia() -> void:
	var contas: Array[Dictionary] = []
	var recebido := 0
	var reputacao := 0
	var enfeites := partida.enfeites()
	var amigos: Array[String] = []
	for p in pets:
		var faltas := p.fechar_conta()
		var valor := Regras.pagamento(p.hospede, p.satisfacao, partida.itens)
		recebido += valor
		reputacao += Regras.reputacao(p.satisfacao)
		if p.satisfacao >= 80.0:
			registrar("contentes")
			if p.hospede.especial != "":
				registrar("especiais")
			if p.hospede.vip:
				registrar("vips")
		var coracoes := 0
		if p.satisfacao >= 80.0:
			coracoes = 2 if p.carinhos >= Regras.CARINHOS_POR_DIA else 1
		coracoes = partida.anotar_visita(p.hospede, coracoes, p.vacinado_hoje, p.aulas_hoje, p.castrado_hoje)
		var amizade: int = partida.clientes[p.hospede.nome].coracoes
		if coracoes > 0:
			registrar("coracoes", coracoes)
			if amizade == Regras.CORACOES_MAXIMO:
				amigos.append(p.hospede.nome)
		contas.append({"hospede": p.hospede, "satisfacao": p.satisfacao, "valor": valor, "faltas": faltas,
			"coracoes": coracoes, "amizade": amizade})
	partida.moedas += recebido
	var das_salas := {"clinica": 0, "castracao": 0}
	for tipo in _servicos:
		das_salas[Regras.SERVICOS[tipo].sala] += Regras.SERVICOS[tipo].valor * _servicos[tipo]
		reputacao += Regras.SERVICOS[tipo].reputacao * _servicos[tipo]
	partida.moedas += das_salas.clinica + das_salas.castracao
	var da_escola := Regras.VALOR_AULA * _aulas + Regras.PREMIO_FORMATURA * _formados.size()
	partida.moedas += da_escola
	reputacao += Regras.REPUTACAO_AULA * _aulas
	var da_fazenda := 0
	for id in entregues:
		da_fazenda += Regras.PRODUTOS[id]
	partida.moedas += da_fazenda
	partida.moedas += _corrida
	registrar("recebido", recebido + das_salas.clinica + das_salas.castracao + da_escola + da_fazenda + _corrida)
	if pets.all(func(p: Pet) -> bool: return p.brigas == 0):
		registrar("paz")
	var fiscal := ""
	if partida.evento() == "fiscal":
		fiscal = "aprovado" if sujeiras.is_empty() else "reprovado"
		if fiscal == "aprovado":
			partida.moedas += Regras.MOEDAS_FISCAL
			reputacao += Regras.REPUTACAO_FISCAL
	var desafio := ""
	if partida.desafio_aceito:
		desafio = "vencido" if desafio_cumprido() else "perdido"
		if desafio == "vencido":
			partida.moedas += Regras.DESAFIOS[partida.desafio()].premio
			reputacao += Regras.DESAFIOS[partida.desafio()].reputacao
			registrar("desafios")
	_ganhar_reputacao(reputacao)
	var salarios := partida.pagar_salarios()
	var custo := 0
	for f in salarios.pagos:
		custo += Regras.FUNCIONARIOS[f].salario
	resumo = {"dia": partida.dia, "contas": contas, "recebido": recebido, "salarios": custo, "sairam": salarios.sairam,
		"cumpridos": _cumpridos.duplicate(), "niveis": _niveis.duplicate(), "fiscal": fiscal, "amigos": amigos,
		"servicos": _servicos.duplicate(), "clinica": das_salas.clinica, "castracao": das_salas.castracao, "aulas": _aulas, "escola": da_escola, "entregues": entregues.size(), "sobrou": carga.size(), "fazenda": da_fazenda, "fabricados": fabricados.duplicate(), "taxi": _corrida, "de_taxi": _de_taxi, "formados": _formados.duplicate(), "desafio": desafio, "qual_desafio": partida.desafio(),
		"enfeites": partida.enfeites().filter(func(e: String) -> bool: return not e in enfeites)}
	carga.clear()
	mapa.fazenda.levar(jogador, 0)
	_hospedar_quem_fica()
	resumo.dormem = partida.hospedados.map(func(h: Dictionary) -> String: return h.nome)
	partida.dia += 1
	partida.desafio_aceito = false
	resumo.salvo = partida.salvar()
	som.agua(false)
	som.tocar("fim" if _niveis.is_empty() else "nivel")
	_mudar_fase(Fase.RESUMO)


## Quem continua amanhã dorme no próprio espaço; quem ficou sem um ganha o primeiro que vagar.
func _hospedar_quem_fica() -> void:
	partida.hospedados.clear()
	var ficam := pets.filter(func(p: Pet) -> bool: return Regras.dorme_no_hotel(p.hospede))
	var usados := ficam.map(func(p: Pet) -> int: return p.espaco)
	for p: Pet in ficam:
		var espaco := p.espaco
		if espaco < 0:
			espaco = range(partida.espacos).filter(func(i: int) -> bool: return not i in usados)[0]
			usados.append(espaco)
		partida.hospedar(p.hospede, espaco, p.satisfacao)


## Se o desafio já não pode mais ser cumprido hoje. "Contentes" e "carinhoso" só se decidem no fim.
func desafio_perdido() -> bool:
	match partida.desafio():
		"paz":
			return pets.any(func(p: Pet) -> bool: return p.brigas > 0)
		"pontual":
			return pets.any(func(p: Pet) -> bool: return p.hospede.pedidos.any(func(q: Dictionary) -> bool: return q.espera > Regras.ESPERA_PONTUAL))
	return false


func desafio_cumprido() -> bool:
	match partida.desafio():
		"contentes":
			return pets.all(func(p: Pet) -> bool: return p.satisfacao >= 80.0)
		"carinhoso":
			return pets_com_carinho() >= Regras.PETS_CARINHOSO
		"sozinho":
			return equipe.is_empty()
	return not desafio_perdido()


func pets_com_carinho() -> int:
	return pets.filter(func(p: Pet) -> bool: return p.carinhos >= Regras.CARINHOS_POR_DIA).size()


func registrar(tipo: String, quantidade := 1) -> void:
	for o in partida.registrar(tipo, quantidade):
		_cumpridos.append(o)
		som.tocar("moeda")
		brilhou.emit("estrela", jogador.position)
		avisar("Objetivo cumprido: %s (+%d moedas)" % [Objetivos.texto(o), o.moedas])
		_ganhar_reputacao(o.reputacao)


func _ganhar_reputacao(quantidade: int) -> void:
	for n in partida.ganhar_reputacao(quantidade):
		_niveis.append(n)
		som.tocar("nivel")
		brilhou.emit("festa", jogador.position)
		avisar("O hotel chegou ao nível %d!" % n)


func _mudar_fase(nova: Fase) -> void:
	fase = nova
	pausado = false
	jogador.comando = Vector2.ZERO
	fase_mudou.emit()


func _limpar_dia() -> void:
	jogador.cancelar()
	mapa.fabrica.fazendo = ""
	for c in abertos.duplicate():
		_fechar_chamado(c)
	_chamados.clear()
	jogador.guiando = null
	jogador.position = Vector3(-4, 0, 0)
	for p in pets:
		p.queue_free()
	for s in sujeiras:
		s.queue_free()
	aspirador.recolher()
	taxi.recolher()
	ar = 0
	mapa.mostrar_ar(ar)
	efeitos.limpar()
	for f in equipe:
		f.queue_free()
	pets.clear()
	sujeiras.clear()
	equipe.clear()


# --- Simulação ---

func _passo(dt: float) -> void:
	relogio += dt
	while not _chegadas.is_empty() and relogio >= 1.0 + _intervalo * (_total_chegadas - _chegadas.size()):
		_receber(_chegadas.pop_front())
	_mudar_temperatura(dt)
	jogador.passo(dt)
	efeitos.passo(dt)
	for f in equipe:
		f.passo(dt)
	aspirador.passo(dt)
	taxi.passo(dt)
	for p in pets:
		p.conforto = 0.6 if "caminhas" in partida.itens and p.lugar == Pet.Lugar.ESPACO else 1.0
		p.passar_tempo(dt, _incomodos(p))
		_vigiar_emergencia(p)
		p.mover(dt)
		if p.vai_sujar():
			if p.lugar == Pet.Lugar.ESPACO and sujeira_no_banheiro(p.espaco) == null:
				p.ir_ao_banheiro()
			else:
				_sujar(p)
		if p.passar_afazeres(dt) == "banheiro":
			_usar_banheiro(p)
		if p.lugar == Pet.Lugar.ESPACO and p.espaco in partida.comedouros:
			for tipo: String in ["comida", "agua"]:
				if impedimento(tipo, p, null) == "":
					concluir_cuidado(tipo, p, null)
	for area in areas():
		_atualizar_area(area, dt)
		_espalhar_doenca(area, dt)
	_cuidar_da_maquina(dt)
	if partida.desafio_aceito and not _desafio_perdido and desafio_perdido():
		_desafio_perdido = true
		avisar("O desafio de hoje foi perdido")
	var outros: Array[Node3D] = [jogador, aspirador]
	outros.append_array(equipe)
	mapa.arrumar_espacos(pets, outros, dt)
	mapa.fazenda.levar(jogador, carga.size())
	mapa.fazenda.moendo = jogador.cuidado.get("tipo") == "moer"
	mapa.fabrica.fazendo = jogador.cuidado.get("tipo", "")
	som.agua(jogador.cuidado.get("tipo") == "agua" or pets.any(func(p: Pet) -> bool: return p.tomando_banho))
	if relogio >= Regras.DURACAO_DIA:
		encerrar_dia()


## Quem desce do táxi vem sem o tutor, e o passeio muda o humor com que chega.
func receber_do_taxi(passageiro: Dictionary) -> void:
	var p := _hospedar(passageiro.hospede)
	p.position = Vector3(Taxi.ESQUINA.x + 0.9, 0, Taxi.ESQUINA.z - 0.9)
	var humor: float = Regras.GANHO_PASSEIO if passageiro.contente else -Regras.PERDA_PASSEIO
	p.mudar_satisfacao(humor)
	flutuou.emit(p.position, "%+d" % roundi(humor), humor > 0.0)
	if passageiro.contente:
		brilhou.emit("coracao", p.position)
	avisar("%s chegou de táxi%s" % [p.hospede.nome, " e gostou do passeio" if passageiro.contente else ", cansado do passeio"])
	registrar("taxi")


func _receber(hospede: Dictionary) -> void:
	var p := _hospedar(hospede)
	p.position = Mapa.PORTA
	efeitos.trazer(p)
	var chegou := "voltou para ver você!" if hospede.coracoes > 0 else "chegou à recepção"
	if hospede.dias > 1:
		chegou = "%s para ficar %d dias" % ["voltou" if hospede.coracoes > 0 else "chegou", hospede.dias]
	avisar("%s%s %s" % [hospede.nome, " (VIP)" if hospede.vip else "", chegou])


## Põe no hotel um hóspede que acaba de chegar.
func _hospedar(hospede: Dictionary) -> Pet:
	var p := Pet.criar(hospede)
	if "fonte" in partida.itens:
		p.satisfacao += 7.0
	if partida.evento() == "chuva":
		p._sujeiras.append(Regras.SUJEIRA_CHUVA)
	p.vaga = Mapa.vaga_recepcao(_recebidos)
	_recebidos += 1
	pets.append(p)
	add_child(p)
	som.tocar("sino")
	som.voz_do_pet(p)
	return p


func temperatura_fora() -> float:
	return Regras.temperatura_fora(partida.semente, partida.dia, relogio / Regras.DURACAO_DIA)


func ligar_ar(modo: int) -> void:
	if fase != Fase.DIA or modo == ar:
		return
	ar = modo
	som.tocar("clique")
	mapa.mostrar_ar(ar)


## Avisa na hora em que o hotel deixa de estar agradável, e diz o que apertar.
func _mudar_temperatura(dt: float) -> void:
	var antes := Regras.graus_de_incomodo(temperatura)
	temperatura = Regras.temperatura_dentro(temperatura, temperatura_fora(), ar, dt)
	var agora := Regras.graus_de_incomodo(temperatura)
	if antes != 0.0 or agora == 0.0:
		return
	som.tocar("sino")
	if agora > 0.0:
		avisar("Os pets estão com calor: aperte %s" % ("2 para desligar o ar" if ar == 1 else "1 para esfriar"))
	else:
		avisar("Os pets estão com frio: aperte %s" % ("2 para desligar o ar" if ar == -1 else "3 para aquecer"))


## Graus que incomodam este pet. O parque é ao ar livre, e lá a temperatura do hotel não conta.
func incomodo_da_temperatura(p: Pet) -> float:
	return 0.0 if p.lugar == Pet.Lugar.AREA and p.area == 1 else Regras.graus_de_incomodo(temperatura)


func _incomodos(p: Pet) -> float:
	var perda := 0.0
	if incomodo_da_temperatura(p) != 0.0:
		perda += Regras.perda_temperatura(temperatura)
	for s in sujeiras:
		# No banheiro, a sujeira só incomoda o dono do espaço.
		var incomoda: bool = p.lugar == Pet.Lugar.ESPACO and p.espaco == s.get_meta("banheiro") if s.has_meta("banheiro") \
				else s.position.distance_to(p.position) < Regras.RAIO_SUJEIRA
		if incomoda:
			perda += Regras.PERDA_SUJEIRA
	if vizinho_incomoda(p):
		perda += Regras.PERDA_VIZINHO
	return perda


func vizinho_incomoda(p: Pet) -> bool:
	if p.lugar != Pet.Lugar.ESPACO or p.hospede.get("formado", false):
		return false
	for q in pets:
		if q.lugar == Pet.Lugar.ESPACO and Regras.sao_vizinhos(q.espaco, p.espaco) \
				and Regras.especies_se_estranham(p.hospede.especie, q.hospede.especie) \
				and not mini(p.espaco, q.espaco) in partida.divisorias:
			return true
	return false


## A sujeira que está no banheiro do espaço, ou null se ele está limpo.
func sujeira_no_banheiro(i: int) -> Node3D:
	for s in sujeiras:
		if s.get_meta("banheiro", -1) == i:
			return s
	return null


func _usar_banheiro(p: Pet) -> void:
	var s := Node3D.new()
	s.set_meta("banheiro", p.espaco)
	s.set_meta("especie", p.hospede.especie)
	s.position = Mapa.ponto_do_espaco(p.espaco, Mapa.BANHEIRO)
	if Regras.ESPECIES_NOVAS.has(p.hospede.especie):
		for g: Vector2 in [Vector2(-0.14, -0.1), Vector2(0.1, -0.16), Vector2(0.04, 0.08), Vector2(-0.08, 0.18), Vector2(0.17, 0.14)]:
			Formas.esfera(s, 0.05, Vector3(g.x, 0.12, g.y), Color("f7f3ea") if p.hospede.especie == "passaro" else Color("4d3324"), Vector3(1, 0.7, 1))
	elif p.hospede.especie == "gato":
		for g: Vector2 in [Vector2(-0.12, -0.15), Vector2(0.12, 0.05), Vector2(-0.05, 0.25)]:
			Formas.esfera(s, 0.11, Vector3(g.x, 0.15, g.y), Color("6b4226"), Vector3(1, 0.7, 1))
	else:
		Formas.cilindro(s, 0.24, 0.24, 0.02, Vector3(0, 0.07, -0.12), Color("e8d44d"))
		Formas.cilindro(s, 0.13, 0.13, 0.02, Vector3(0.1, 0.07, 0.18), Color("e8d44d"))
	sujeiras.append(s)
	add_child(s)


## Fora do espaço, ou com o banheiro ainda sujo, vai no chão mesmo.
func _sujar(p: Pet) -> void:
	var s := Node3D.new()
	var lado := Vector3(randf_range(-0.6, 0.6), 0, randf_range(0.6, 1.0))
	var lugar := Vector3(p.position.x, 0, p.position.z) + lado
	if lugar.x < Mapa.PAREDE_AREA:
		lugar.z = minf(lugar.z, 4.0)  # Nunca atrás da banheira, da mesa da clínica ou do balcão.
	s.position = mapa.corrigir(lugar, 0.3)
	if randf() < 0.5:
		Formas.cilindro(s, 0.38, 0.38, 0.02, Vector3(0, 0.05, 0), Color("e8d44d"))
		Formas.cilindro(s, 0.2, 0.2, 0.02, Vector3(0.32, 0.05, 0.15), Color("e8d44d"))
	else:
		Formas.esfera(s, 0.17, Vector3(0, 0.1, 0), Color("6b4226"), Vector3(1, 0.7, 1))
		Formas.esfera(s, 0.12, Vector3(0, 0.23, 0), Color("6b4226"), Vector3(1, 0.7, 1))
		Formas.esfera(s, 0.06, Vector3(0, 0.32, 0), Color("6b4226"))
	if Regras.ESPECIES_NOVAS.has(p.hospede.especie):
		s.scale = Vector3(0.6, 0.8, 0.6)
	sujeiras.append(s)
	add_child(s)


func limite_area() -> int:
	return Regras.LIMITE_AREA_FESTA if partida.evento() == "festa" else Regras.LIMITE_AREA


func _na_clinica(tipo: String) -> bool:
	return Regras.SERVICOS.has(tipo) and Regras.SERVICOS[tipo].sala == "clinica"


## O que o acontecimento do dia soma a um cuidado.
func _extra(tipo: String) -> float:
	if _na_clinica(tipo):
		return Regras.GANHO[tipo] if "recuperacao" in partida.itens else 0.0
	return Regras.GANHO_EVENTO.get(partida.evento(), {}).get(tipo, 0.0)


## Onde os pets podem brincar: a área comum e, depois de comprado, o parque.
func areas() -> Array[int]:
	var lista: Array[int] = [0]
	if "parque" in partida.itens:
		lista.append(1)
	return lista


func pets_na_area(area := 0) -> Array[Pet]:
	return pets.filter(func(p: Pet) -> bool: return p.lugar == Pet.Lugar.AREA and p.area == area)


## A primeira área com vaga e sem ninguém que se estranhe com o pet, ou -1.
func area_para(p: Pet) -> int:
	for i in areas():
		var na_area := pets_na_area(i)
		if na_area.size() < limite_area() and na_area.all(func(q: Pet) -> bool: return not Regras.se_estranham(p.hospede, q.hospede)):
			return i
	return -1


func maquina_livre() -> bool:
	return "carinho" in partida.itens and not pets.any(func(p: Pet) -> bool: return p.na_maquina)


## A máquina de carinho chama um pet da área comum por vez e lhe dá, em seguida, os carinhos que faltam
## para o limite do dia. Cada um vale como o do jogador. A brincadeira do pet continua a contar enquanto isso.
func _cuidar_da_maquina(dt: float) -> void:
	for p in pets:
		if p.na_maquina and p.na_almofada:
			p.resta_maquina -= dt
			if p.resta_maquina <= 0.0:
				p.resta_maquina = Regras.TEMPO_MAQUINA
				concluir_cuidado("carinho", p, null)
		if p.na_maquina and not p.quer_maquina():
			p.sair_da_maquina()
	if maquina_livre():
		for p in pets_na_area():
			if p.quer_maquina():
				p.usar_maquina()
				return


func _atualizar_area(area: int, dt: float) -> void:
	var na_area := pets_na_area(area)
	for p in na_area:
		# Quem está se estranhando não brinca.
		if p.rival == null and p.pendente("brincar"):
			if p.brincando <= 0.0:
				p.brincando = Regras.TEMPO_BRINCAR * (0.5 if "tunel" in partida.itens else 1.0)
			p.brincando -= dt
			if p.brincando <= 0.0:
				_agradar(p, p.atender("brincar", _extra("brincar")))
				if partida.evento() == "festa":
					partida.moedas += Regras.MOEDAS_FESTA
				registrar("brincadeiras")
				avisar("%s já brincou e pode voltar" % p.hospede.nome)
	for i in na_area.size():
		var a := na_area[i]
		if a.rival != null:
			a.conflito -= dt
			if a.conflito <= 0.0 and a.rival.conflito <= dt:
				_brigar(a, a.rival)
			continue
		for j in range(i + 1, na_area.size()):
			var b := na_area[j]
			if a.rival == null and b.rival == null and a.pausa_conflito <= 0.0 and b.pausa_conflito <= 0.0 \
					and Regras.se_estranham(a.hospede, b.hospede):
				a.rival = b
				b.rival = a
				a.conflito = Regras.AVISO_CONFLITO_MUSICA if "musica" in partida.itens else Regras.AVISO_CONFLITO
				b.conflito = a.conflito
				som.voz_do_pet(a, true)
				som.voz_do_pet(b, true)
				avisar("%s e %s estão se estranhando!" % [a.hospede.nome, b.hospede.nome])


## Avisa quando a emergência começa e, se ninguém socorre a tempo, ela vira um tratamento comum.
func _vigiar_emergencia(p: Pet) -> void:
	for pedido in p.pendentes():
		if pedido.tipo != "emergencia":
			continue
		if pedido.espera == 0.0:
			som.tocar("sino")
			som.voz_do_pet(p)
			avisar("Emergência! Leve %s à clínica" % p.hospede.nome)
		elif pedido.espera >= Regras.PRAZO_EMERGENCIA and not p.na_mesa:
			pedido.tipo = "tratamento"
			p.mudar_satisfacao(-Regras.PERDA_EMERGENCIA)
			flutuou.emit(p.position, "-%d" % Regras.PERDA_EMERGENCIA, false)
			avisar("O socorro demorou, e %s agora precisa de tratamento" % p.hospede.nome)


## Onde os pets brincam, um doente passa a doença para quem não está vacinado.
func _espalhar_doenca(area: int, dt: float) -> void:
	if not "tratamento" in partida.itens or "purificador" in partida.itens:
		return
	var na_area := pets_na_area(area)
	if not na_area.any(func(p: Pet) -> bool: return p.doente()):
		return
	for p in na_area:
		if p.imune():
			continue
		p.exposicao += dt
		if p.exposicao >= Regras.TEMPO_CONTAGIO:
			p.hospede.pedidos.append({"tipo": "tratamento", "hora": p.tempo, "estado": "pendente", "espera": 0.0})
			avisar("%s pegou a doença %s" % [p.hospede.nome, "na área comum" if area == 0 else "no parque"])


func _brigar(a: Pet, b: Pet) -> void:
	for p: Pet in [a, b]:
		p.mudar_satisfacao(-Regras.PERDA_CONFLITO)
		p.brigas += 1
		flutuou.emit(p.position, "-%d" % Regras.PERDA_CONFLITO, false)
		p.pausa_conflito = Regras.PAUSA_CONFLITO
	brilhou.emit("briga", (a.position + b.position) / 2.0)
	_apaziguar(a)
	som.voz_do_pet(a)
	som.voz_do_pet(b)
	avisar("%s e %s ficaram chateados" % [a.hospede.nome, b.hospede.nome])


func _apaziguar(p: Pet) -> void:
	for q: Pet in [p.rival, p]:
		if q != null:
			q.rival = null
			q.conflito = 0.0


# --- Guia ---

func guiar(quem: Pessoa, p: Pet) -> bool:
	if quem.guiando != null or p.guia != null:
		return false
	_apaziguar(p)
	p.interromper()
	p.brincando = 0.0
	p.sair_da_maquina()
	p.lugar = Pet.Lugar.GUIADO
	p.guia = quem
	quem.guiando = p
	return true


func _soltar(quem: Pessoa) -> Pet:
	var p := quem.guiando
	quem.guiando = null
	p.guia = null
	return p


func espaco_livre(i: int, para: Pet) -> bool:
	return i >= 0 and i < partida.espacos and pets.all(func(p: Pet) -> bool: return p == para or p.espaco != i)


func deixar_no_espaco(quem: Pessoa, i: int) -> bool:
	if quem.guiando == null or not espaco_livre(i, quem.guiando):
		return false
	var p := _soltar(quem)
	p.espaco = i
	p.lugar = Pet.Lugar.ESPACO
	if quem == jogador and vizinho_incomoda(p):
		avisar("%s não gostou do vizinho" % p.hospede.nome)
	return true


func soltar_na_area(quem: Pessoa, area := 0) -> bool:
	if quem.guiando == null or quem.guiando.repousando() or not area in areas() or pets_na_area(area).size() >= limite_area():
		return false
	var p := _soltar(quem)
	p.lugar = Pet.Lugar.AREA
	p.area = area
	return true


# --- Cuidados ---

func duracao(tipo: String) -> float:
	var d: float = Regras.DURACAO[tipo]
	var ajuda := "banheira" if tipo == "banho" else ("equipamento" if _na_clinica(tipo) else "")
	return d * 0.5 if ajuda in partida.itens else d


## Por que o cuidado não pode acontecer agora, ou "" se pode.
func impedimento(tipo: String, alvo: Node3D, quem: Pessoa) -> String:
	if Regras.CHAMADOS.has(tipo):
		return "" if chamado_de(alvo).get("tipo") == tipo else "Já está tudo bem"
	if Regras.COLHEITAS.has(tipo):
		return "" if colheita_pronta(tipo) else "%s: amanhã tem mais" % Regras.COLHEITAS[tipo].feito
	if tipo == "moer":
		if "trigo" in carga:
			return ""
		return "O trigo de hoje já foi moído" if "trigo" in colhidos else "Colha o trigo para moer aqui"
	if tipo == "entregar":
		if not carga_pronta().is_empty():
			return ""
		if "trigo" in carga:
			return "Passe o trigo pelo moinho antes de entregar"
		return "Está tudo entregue por hoje" if entregues.size() + usados.size() == Regras.PRODUTOS.size() else "Traga para cá o que colher na fazenda"
	if Regras.RECEITAS.has(tipo):
		return _falta_na_receita(tipo)
	match tipo:
		"limpar":
			return "" if alvo in sujeiras else "Já está limpo"
		"separar":
			return "" if alvo.rival != null else "Já estão em paz"
		"carinho":
			return "" if alvo.aceita_carinho() else "%s já ganhou carinho" % alvo.hospede.nome
	if not alvo.pendente(tipo):
		return "%s não precisa disso agora" % alvo.hospede.nome
	match tipo:
		"comida":
			if alvo.lugar != Pet.Lugar.ESPACO:
				return "%s só come no próprio espaço" % alvo.hospede.nome
			var racao := Regras.racao_de(alvo.hospede)
			if partida.estoque[racao] <= 0:
				return {"racao": "Acabou a ração", "racao_especial": "Acabou a ração especial", "sementes": "Acabaram as sementes"}[racao]
		"agua":
			if alvo.lugar != Pet.Lugar.ESPACO:
				return "%s só bebe no próprio espaço" % alvo.hospede.nome
		"banho":
			if alvo.guia == null or alvo.guia != quem:
				return "Leve %s pela guia até a banheira" % alvo.hospede.nome
			if partida.estoque.xampu <= 0:
				return "Acabou o xampu"
			for p in pets:
				if p != alvo and p.tomando_banho:
					return "A banheira está ocupada"
		"vacina", "tratamento", "castracao", "emergencia":
			if alvo.guia == null or alvo.guia != quem:
				return "Leve %s pela guia até %s" % [alvo.hospede.nome, Regras.NOME_SALA[Regras.SERVICOS[tipo].sala]]
			if partida.estoque[Regras.SERVICOS[tipo].suprimento] <= 0:
				return "Acabaram as vacinas" if tipo == "vacina" else "Acabaram os kits de tratamento"
			for p in pets:
				if p != alvo and p.na_mesa and p.sala == Regras.SERVICOS[tipo].sala:
					return "A mesa está ocupada"
		"aula":
			if alvo.guia == null or alvo.guia != quem:
				return "Leve %s pela guia até a escola" % alvo.hospede.nome
			for p in pets:
				if p != alvo and p.treinando():
					return "O percurso está ocupado"
	return ""


## Se o cuidado só não começa porque outro pet está na banheira, na mesa ou no percurso.
func so_falta_a_vez(tipo: String, alvo: Node3D, quem: Pessoa) -> bool:
	return alvo is Pet and alvo.pendente(tipo) and impedimento(tipo, alvo, quem) in ["A banheira está ocupada", "A mesa está ocupada", "O percurso está ocupado"]


func pode_cuidar(tipo: String, alvo: Node3D, quem: Pessoa) -> bool:
	return impedimento(tipo, alvo, quem) == ""


func concluir_cuidado(tipo: String, alvo: Node3D, quem: Pessoa) -> void:
	if Regras.CHAMADOS.has(tipo):
		_atender_chamado(chamado_de(alvo))
		return
	if Regras.COLHEITAS.has(tipo):
		_colher(tipo)
		return
	if tipo == "moer":
		_moer()
		return
	if tipo == "entregar":
		_entregar()
		return
	if Regras.RECEITAS.has(tipo):
		_fabricar(tipo)
		return
	match tipo:
		"limpar":
			brilhou.emit("limpo", alvo.position)
			sujeiras.erase(alvo)
			alvo.queue_free()
			som.tocar("limpar")
			registrar("limpezas")
			return
		"separar":
			guiar(quem, alvo)
			return
		"carinho":
			alvo.carinhos += 1
			alvo.pausa_carinho = Regras.PAUSA_CARINHO
			alvo.mudar_satisfacao(Regras.GANHO.carinho)
			_agradar(alvo, Regras.GANHO.carinho)
			som.voz_do_pet(alvo)
			registrar("carinhos")
			if alvo.carinhos == Regras.CARINHOS_POR_DIA:
				avisar("%s adorou todo esse carinho" % alvo.hospede.nome)
			return
		"comida":
			partida.estoque[Regras.racao_de(alvo.hospede)] -= 1
			som.tocar("comer")
			alvo.comer()
			alvo.comeu_especial = alvo.comeu_especial or alvo.hospede.especial == "dieta"
			registrar("refeicoes")
		"agua":
			alvo.beber()
		"banho":
			partida.estoque.xampu -= 1
			registrar("banhos")
		"vacina", "tratamento", "castracao", "emergencia":
			partida.estoque[Regras.SERVICOS[tipo].suprimento] -= 1
			_servicos[tipo] = _servicos.get(tipo, 0) + 1
			alvo.vacinado_hoje = alvo.vacinado_hoje or tipo == "vacina"
			registrar({"vacina": "vacinas", "tratamento": "tratamentos", "castracao": "castracoes", "emergencia": "emergencias"}[tipo])
			if tipo == "castracao":
				alvo.castrar()
			som.tocar("moeda")
			var feito: String = {"vacina": "vacina em dia", "castracao": "castração feita, agora é repouso"}.get(tipo, "tudo bem agora")
			avisar("%s: %s, +%d moedas no fim do dia" % [alvo.hospede.nome, feito, Regras.SERVICOS[tipo].valor])
		"aula":
			_dar_aula(alvo)
	_agradar(alvo, alvo.atender(tipo, _extra(tipo)))


func colheita_pronta(id: String) -> bool:
	return "fazenda" in partida.itens and not id in colhidos


func colheitas_prontas() -> int:
	return Regras.COLHEITAS.keys().filter(colheita_pronta).size()


func _colher(id: String) -> void:
	colhidos.append(id)
	mapa.fazenda.mostrar(colhidos)
	carga.append(id)
	som.tocar("feliz")
	brilhou.emit("estrela", Fazenda.LUGARES[id])
	avisar("%s: leve %s" % [Regras.COLHEITAS[id].feito, "ao moinho" if id == "trigo" else _para_onde(id)])


## O que já pode ser entregue: tudo o que está no carrinho, menos o trigo em grão.
func carga_pronta() -> Array[String]:
	return carga.filter(func(id: String) -> bool: return id in Regras.PRODUTOS)


func _moer() -> void:
	carga[carga.find("trigo")] = "farinha"
	som.tocar("feliz")
	brilhou.emit("limpo", Fazenda.TRABALHOS.moer)
	avisar("Farinha pronta: leve %s" % _para_onde("farinha"))


func _entregar() -> void:
	var vai := carga_pronta()
	var valor := 0
	for id in vai:
		valor += Regras.PRODUTOS[id]
		carga.erase(id)
	entregues.append_array(vai)
	mapa.fazenda.mostrar_entregues(entregues.size())
	som.tocar("moeda")
	brilhou.emit("estrela", Fazenda.TRABALHOS.entregar)
	avisar("%s: +%d moedas no fim do dia" % ["1 produto entregue" if vai.size() == 1 else "%d produtos entregues" % vai.size(), valor])
	if "trigo" in carga:
		avisar("O trigo ainda precisa passar pelo moinho")


# --- Fábrica ---

## Onde E trabalha fora do hotel: a fazenda e, depois de comprada, a fábrica.
func lugares_de_trabalho() -> Dictionary:
	return mapa.fazenda.lugares.merged(mapa.fabrica.lugares) if "fabrica" in partida.itens else mapa.fazenda.lugares


func _e_ingrediente(id: String) -> bool:
	return "fabrica" in partida.itens and Regras.RECEITAS.values().any(func(r: Dictionary) -> bool: return id in r.usa)


func _para_onde(id: String) -> String:
	return "à fábrica ou à distribuição" if _e_ingrediente(id) else "à distribuição"


## Se o carrinho leva algo que a fábrica usa, para o jogador não o vender sem querer.
func carga_da_fabrica() -> bool:
	return carga.any(_e_ingrediente)


## Por que a máquina não pode trabalhar agora, ou "" se pode.
func _falta_na_receita(tipo: String) -> String:
	var receita: Dictionary = Regras.RECEITAS[tipo]
	if not "fabrica" in partida.itens:
		return "Falta comprar a fábrica"
	if tipo in fabricados:
		return receita.feito
	var faltam: Array = receita.usa.filter(func(id: String) -> bool: return not id in carga)
	if faltam.is_empty():
		return ""
	var vendidos := faltam.filter(func(id: String) -> bool: return id in entregues)
	if not vendidos.is_empty():
		return "Já foi para a distribuição: %s. Amanhã tem mais" % _nomes(vendidos)
	if faltam == ["farinha"] and "trigo" in carga:
		return "Passe o trigo pelo moinho antes de fazer %s" % receita.nome
	return "Para fazer %s, traga da fazenda: %s" % [receita.nome, _nomes(faltam)]


func _nomes(produtos: Array) -> String:
	return " e ".join(produtos.map(func(id: String) -> String: return Regras.NOME_PRODUTO[id]))


## Gasta os ingredientes do carrinho e põe a comida no estoque do hotel.
func _fabricar(tipo: String) -> void:
	var receita: Dictionary = Regras.RECEITAS[tipo]
	for id: String in receita.usa:
		carga.erase(id)
		usados.append(id)
	fabricados.append(tipo)
	partida.estoque[receita.da] += receita.quantos
	mapa.fabrica.mostrar(fabricados)
	som.tocar("feliz")
	brilhou.emit("estrela", Fabrica.LUGARES[tipo])
	avisar("Fábrica: +%d %s no estoque" % [receita.quantos, receita.unidades])


## Cada aula ensina um truque. No último, o pet se forma.
func _dar_aula(p: Pet) -> void:
	_aulas += 1
	registrar("aulas")
	som.tocar("moeda")
	if p.hospede.get("formado", false):
		avisar("%s treinou bastante, +%d moedas no fim do dia" % [p.hospede.nome, Regras.VALOR_AULA])
		return
	p.aulas_hoje += 1
	var truque: String = Regras.TRUQUES[p.aulas() - 1]
	if p.aulas() < Regras.TRUQUES.size():
		avisar("%s aprendeu a %s, +%d moedas no fim do dia" % [p.hospede.nome, truque, Regras.VALOR_AULA])
		return
	p.hospede.formado = true
	_formados.append(p.hospede.nome)
	som.tocar("nivel")
	brilhou.emit("festa", p.position)
	avisar("%s aprendeu a %s e se formou! +%d moedas no fim do dia" % [p.hospede.nome, truque, Regras.VALOR_AULA + Regras.PREMIO_FORMATURA])


## O que R dá agora: o biscoito da fábrica, que agrada mais, vem antes do petisco comprado.
func qual_petisco() -> String:
	return "biscoito" if partida.estoque.biscoito > 0 else "petisco"


func dar_petisco(p: Pet) -> void:
	var qual := qual_petisco()
	partida.estoque[qual] -= 1
	p.ganhou_petisco = true
	p.mudar_satisfacao(Regras.GANHO[qual])
	_agradar(p, Regras.GANHO[qual])
	som.voz_do_pet(p)
	registrar("petiscos")


## O sachê leva a satisfação ao máximo, por mais baixa que esteja.
func dar_sache(p: Pet) -> void:
	var ganho := Regras.SATISFACAO_MAXIMA - p.satisfacao
	partida.estoque.sache -= 1
	p.ganhou_sache = true
	p.mudar_satisfacao(ganho)
	_agradar(p, ganho)
	som.voz_do_pet(p)
	avisar("%s adorou o sachê: felicidade no máximo!" % p.hospede.nome)


func _agradar(p: Pet, ganho: float) -> void:
	if p._resta_gesto <= 0.0:
		p.gesto("positive", 1.2)
	som.tocar("feliz")
	brilhou.emit("coracao", p.position)
	flutuou.emit(p.position, "+%d" % roundi(ganho), true)


func avisar(texto: String) -> void:
	aviso.emit(texto)
