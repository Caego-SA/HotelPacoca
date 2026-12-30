extends Node
## Joga sozinho, usando os mesmos comandos do jogador. Só entra na exportação de teste.

var hotel: Hotel
var descuidado := false
## Segundos parado antes de cada decisão, como uma pessoa.
var hesitacao := 0.0
var _pensando := 0.0
## Sem isto, ele nunca mexe no ar, para comparar.
var cuida_do_ar := true
var dias := 3
var _plano: Array[Dictionary] = []
var _parado := 0.0
var _ultimo := Vector3.ZERO


func _init(do_hotel: Hotel) -> void:
	hotel = do_hotel


func _ready() -> void:
	var salva := Partida.carregar_jogo(1)
	print("ROBO jogo salvo: %s" % ("nenhum" if salva == null else "dia %d, %d moedas" % [salva.dia, salva.moedas]))


func _process(_delta: float) -> void:
	match hotel.fase:
		Hotel.Fase.TITULO:
			hotel.novo_jogo()
		Hotel.Fase.PREPARAR:
			comprar()
			print("ROBO dia %d abre: %s" % [hotel.partida.dia, JSON.stringify(hotel.partida.para_dados())])
			hotel.abrir_hotel()
		Hotel.Fase.DIA:
			# Um segundo de jogo por quadro, decidindo a cada passo da simulação.
			for i in 30:
				if hotel.fase == Hotel.Fase.DIA:
					decidir(Hotel.PASSO_MAXIMO)
					hotel.avancar(Hotel.PASSO_MAXIMO)
		Hotel.Fase.RESUMO:
			print("ROBO dia %d fim: recebido=%d caixa=%d salvo=%s" % [hotel.resumo.dia, hotel.resumo.recebido, hotel.partida.moedas, hotel.resumo.salvo])
			if hotel.resumo.dia >= dias:
				print("ROBO terminou")
				set_process(false)
			else:
				hotel.anoitecer()
		Hotel.Fase.NOITE:
			hotel.passar_noite(5.0)


func comprar() -> void:
	var j := hotel.partida
	var n := j.necessidade()
	for tipo in n:
		j.comprar_suprimento(tipo, maxi(0, n[tipo] - j.estoque[tipo]))
	j.comprar_suprimento("petisco", maxi(0, j.quantos_hospedes() - j.estoque.petisco))
	j.aceitar_desafio()
	if j.espacos >= 6:
		j.contratar("veterinario")
		j.contratar("tratador")
		j.contratar("limpeza")
		j.contratar("adestrador")
	# Guarda uma reserva para os suprimentos do dia seguinte.
	for id in Regras.ITENS:
		if j.moedas > Regras.ITENS[id].preco + 80:
			j.comprar_item(id)
	if j.moedas > Regras.PRECO_ESPACO + 80:
		j.comprar_espaco()
	tracar_rota()


## Vai à casa mais longe do hotel e, na volta, busca quem estiver mais perto do táxi.
func tracar_rota() -> void:
	var rota := hotel.partida.rota()
	if rota == null:
		return
	rota.limpar()
	var hotel_na_cidade := Regras.HOTEL_NA_CIDADE
	var faltam := rota.casas.values()
	faltam.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Rota._distancia(a, hotel_na_cidade) > Rota._distancia(b, hotel_na_cidade))
	while not faltam.is_empty() and rota.quantos() < Regras.LUGARES_TAXI:
		rota.seguir(faltam.pop_front())
		var aqui := rota.ida()[-1]
		faltam.sort_custom(func(a: Vector2i, b: Vector2i) -> bool: return Rota._distancia(a, aqui) < Rota._distancia(b, aqui))


func decidir(dt: float) -> void:
	var eu := hotel.jogador
	eu.comando = Vector2.ZERO
	if cuida_do_ar and not descuidado:
		_cuidar_do_ar()
	if eu.ocupada():
		return
	if hotel.pode_encerrar():
		hotel.encerrar_dia()
		return
	if eu.opcao_petisco() != null:
		eu.apertar_petisco()
	if _plano.is_empty():
		_pensando += dt
		if _pensando < hesitacao:
			return
		_pensando = 0.0
		_planejar()
	if _plano.is_empty():
		return
	var p := _plano[0]
	if p.has("alvo") and (not is_instance_valid(p.alvo) or p.alvo.guia not in [null, eu] if p.get("alvo") is Pet else not is_instance_valid(p.get("alvo"))):
		_plano.clear()
		return
	var ponto: Vector3 = p.alvo.position if p.has("alvo") else p.ponto
	var falta := Vector2(ponto.x - eu.position.x, ponto.z - eu.position.z)
	if falta.length() > (1.4 if p.has("alvo") else 0.35):
		var mira := Mapa.desvio(eu.position, ponto) - eu.position
		eu.comando = Vector2(mira.x, mira.z).normalized()
		_parado = _parado + dt if eu.position.distance_to(_ultimo) < 0.001 else 0.0
		_ultimo = eu.position
		if _parado > 3.0:
			push_error("ROBO preso em %s indo para %s" % [eu.position, ponto])
			_plano.clear()
			_parado = 0.0
		return
	_plano.pop_front()
	if p.tecla == "E":
		eu.apertar_cuidar()
	else:
		eu.apertar_guia()


## Como uma pessoa: só mexe quando os pets reclamam, e desliga quando volta ao meio do conforto.
func _cuidar_do_ar() -> void:
	var graus := Regras.graus_de_incomodo(hotel.temperatura)
	if graus != 0.0:
		hotel.ligar_ar(-1 if graus > 0.0 else 1)
	elif (hotel.temperatura - Regras.TEMPERATURA_INICIAL) * hotel.ar > 0.0:
		hotel.ligar_ar(0)


func _planejar() -> void:
	var eu := hotel.jogador
	if eu.guiando != null:
		var g := eu.guiando
		if _pode_atender(g):
			_plano = [{"ponto": Mapa.SALAS[Regras.SERVICOS[g.servico()].sala].ponto, "tecla": "E"}]
		elif _pode_treinar(g):
			_plano = [{"ponto": Mapa.PONTO_AULA, "tecla": "E"}]
		elif g.pendente("banho") and hotel.partida.estoque.xampu > 0 and not hotel.pets.any(func(q: Pet) -> bool: return q.tomando_banho):
			_plano = [{"ponto": Mapa.PONTO_BANHO, "tecla": "E"}]
		elif g.pendente("brincar") and _cabe_na_area(g):
			_plano = [{"ponto": Mapa.ENTRADA_AREA[1] if hotel.area_para(g) == 1 else Vector3(6.5, 0, 3.5), "tecla": "Q"}]
		else:
			_plano = [{"ponto": _entrada(g.espaco if g.espaco >= 0 else _escolher_espaco(g)), "tecla": "Q"}]
		return
	if descuidado:
		# Junta todos na área comum e ignora o resto.
		for p in hotel.pets:
			if p.lugar == Pet.Lugar.RECEPCAO and hotel.pets_na_area().size() < hotel.limite_area():
				_plano = [{"alvo": p, "tecla": "Q"}, {"ponto": Vector3(6.5, 0, 3.5), "tecla": "Q"}]
				return
		return
	for p in hotel.pets:
		if p.lugar == Pet.Lugar.RECEPCAO and p.guia == null:
			_plano = [{"alvo": p, "tecla": "Q"}]
			return
	for p in hotel.pets:
		if p.guia == null and (p.rival != null or (p.lugar == Pet.Lugar.AREA and not p.pendente("brincar"))):
			_plano = [{"alvo": p, "tecla": "Q" if p.rival == null else "E"}]
			return
	for p in hotel.pets:
		if p.guia == null and p.pendente("emergencia") and _pode_atender(p):
			_plano = [{"alvo": p, "tecla": "Q"}]
			return
	for p in hotel.pets:
		if p.lugar != Pet.Lugar.ESPACO:
			continue
		if p.guia == null and (_pode_atender(p) or _pode_treinar(p)):
			_plano = [{"alvo": p, "tecla": "Q"}]
			return
		if hotel.pode_cuidar("comida", p, eu) or hotel.pode_cuidar("agua", p, eu) or hotel.pode_cuidar("remedio", p, eu):
			_plano = [{"alvo": p, "tecla": "E"}]
			return
		if (p.pendente("banho") and hotel.partida.estoque.xampu > 0) or (p.pendente("brincar") and _cabe_na_area(p)):
			_plano = [{"alvo": p, "tecla": "Q"}]
			return
	if not hotel.sujeiras.is_empty():
		_plano = [{"alvo": hotel.sujeiras[0], "tecla": "E"}]
		return
	for p in hotel.pets:
		if p.lugar == Pet.Lugar.ESPACO and p.guia == null and p.aceita_carinho():
			_plano = [{"alvo": p, "tecla": "E"}]
			return


func _pode_atender(p: Pet) -> bool:
	return p.servico() != "" and hotel.partida.estoque[Regras.SERVICOS[p.servico()].suprimento] > 0 \
			and not hotel.pets.any(func(q: Pet) -> bool: return q.na_mesa)


func _cabe_na_area(p: Pet) -> bool:
	return not p.doente() and hotel.area_para(p) >= 0


func _pode_treinar(p: Pet) -> bool:
	return p.pendente("aula") and not hotel.pets.any(func(q: Pet) -> bool: return q.treinando())


func _entrada(i: int) -> Vector3:
	return Vector3(Mapa.centro_espaco(i).x, 0, Mapa.CORREDOR - 0.3)


## Cães pela esquerda, gatos pela direita. Pássaros e hamsters, longe dos dois se der.
func _escolher_espaco(p: Pet) -> int:
	var ordem := range(hotel.partida.espacos)
	if p.hospede.especie == "gato":
		ordem.reverse()
	elif p.hospede.especie != "cao":
		for i in ordem:
			if hotel.espaco_livre(i, p) and hotel.pets.all(func(q: Pet) -> bool:
					return not Regras.sao_vizinhos(q.espaco, i) or q.espaco < 0 or not Regras.especies_se_estranham(q.hospede.especie, p.hospede.especie)):
				return i
	for i in ordem:
		if hotel.espaco_livre(i, p):
			return i
	return -1
