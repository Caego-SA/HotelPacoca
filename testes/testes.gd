extends SceneTree
## Rode com: godot --headless -s res://testes/testes.gd

var _falhas := 0
var _feitos := 0


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	_testar_regras()
	_testar_personagens()
	_testar_partida()
	_testar_progresso()
	await _testar_consequencias()
	await _testar_funcionarios()
	await _testar_caminhos()
	await _testar_espacos()
	_testar_eventos_e_amizade()
	await _testar_novidades_do_dia()
	await _testar_tres_dias()
	await _testar_progressao_longa()
	print("%d verificações, %d falhas" % [_feitos, _falhas])
	quit(1 if _falhas > 0 else 0)


func _testar_progresso() -> void:
	var p := Partida.new()
	_confere(p.quantos_hospedes() == 2, "o primeiro dia recebe 2 pets")
	p.moedas = 5000
	_confere(not p.comprar_espaco() and not p.comprar_item("tenis") and not p.contratar("monitor") and p.moedas == 5000, "nada trancado pode ser comprado")
	p.objetivos = [
		{"tipo": "banhos", "meta": 2, "feito": 0, "moedas": 30, "reputacao": 4},
		{"tipo": "recebido", "meta": 200, "feito": 0, "moedas": 30, "reputacao": 4},
	]
	p.completar_objetivos()
	_confere(p.registrar("banhos").is_empty() and p.registrar("banhos").size() == 1 and p.moedas == 5030, "objetivo cumprido paga uma vez")
	p.registrar("recebido", 150)
	_confere(p.registrar("recebido", 150).is_empty(), "receber em um só dia não soma dias")
	var tipos := {}
	for o in p.objetivos:
		tipos[o.tipo] = true
	_confere(p.objetivos.size() == 3 and tipos.size() == 3, "sempre há 3 objetivos diferentes")
	_confere(p.ganhar_reputacao(Regras.reputacao_do_nivel(1) + Regras.reputacao_do_nivel(2)) == [2, 3], "pode subir dois níveis de uma vez")
	_confere(p.comprar_espaco() and p.comprar_item("tenis") and not p.comprar_item("tenis"), "o nível libera a compra, uma vez")
	for nivel in range(2, Regras.NIVEL_FINAL + 1):
		_confere(not Regras.liberados_no_nivel(nivel).is_empty(), "o nível %d libera algo" % nivel)

	var antiga := {"versao": 1, "semente": 9, "dia": 6, "moedas": 321, "estoque": {"racao": 3, "racao_especial": 1, "xampu": 2},
		"espacos": 5, "divisorias": [0], "comedouros": [2], "banheira_melhor": true, "funcionarios": ["monitor"]}
	var f := FileAccess.open("user://antiga.json", FileAccess.WRITE)
	f.store_string(JSON.stringify(antiga))
	f.close()
	var q := Partida.carregar("user://antiga.json")
	_confere(q.dia == 6 and q.moedas == 321 and q.itens == ["banheira"] and q.funcionarios == ["monitor"] and q.espacos == 5 and q.objetivos.size() == 3, "jogo salvo na versão anterior continua valendo")


func _confere(certo: bool, texto: String) -> void:
	_feitos += 1
	if not certo:
		_falhas += 1
		printerr("FALHOU: ", texto)


func _hospede(especie: String, temperamento := "calmo", especial := "") -> Dictionary:
	var h := Regras.gerar_hospedes(1, 1, 1)[0]
	h.merge({"especie": especie, "temperamento": temperamento, "especial": especial, "sujeiras": [], "vip": false, "nome": especie}, true)
	return h


func _hotel(semente := 7) -> Hotel:
	var h: Hotel = load("res://cenas/hotel.tscn").instantiate()
	root.add_child(h)
	h.set_process(false)
	h.partida = Partida.new()
	h.partida.semente = semente
	h.partida.completar_objetivos()
	return h


## Abre um dia só com os hóspedes dados, já acomodados em espaços seguidos.
func _abrir(h: Hotel, hospedes: Array[Dictionary]) -> void:
	h.preparar()
	h.abrir_hotel()
	h._chegadas.clear()
	for i in hospedes.size():
		h._receber(hospedes[i])
		h.guiar(h.jogador, h.pets[i])
		h.deixar_no_espaco(h.jogador, i)


func _testar_regras() -> void:
	var cao := _hospede("cao")
	_confere(Regras.pagamento(cao, 80) == 72, "80 paga diária + 20%")
	_confere(Regras.pagamento(cao, 79.9) == 60, "79 paga a diária")
	_confere(Regras.pagamento(cao, 49.9) == 30, "abaixo de 50 paga metade")
	_confere(Regras.pagamento(_hospede("gato", "calmo", "dieta"), 60) == 65, "especial soma 15")
	_confere(not Regras.se_estranham(cao, _hospede("cao")), "dois cães calmos convivem")
	_confere(Regras.se_estranham(cao, _hospede("gato")), "cão e gato se estranham")
	_confere(Regras.se_estranham(cao, _hospede("cao", "territorial")), "territorial se estranha")
	_confere(str(Regras.gerar_hospedes(5, 2, 8)) == str(Regras.gerar_hospedes(5, 2, 8)), "hóspedes não mudam ao recarregar")


## O jogo chama as animações pelo nome, e o jogo salvo guarda o número da pelagem.
func _testar_personagens() -> void:
	var em_pet := ["idle", "walk", "run", "eat", "sleep", "positive", "scared", "shake"]
	for especie in ["cao", "gato"]:
		_confere(Personagens.PELAGENS[especie].size() == 5, "cinco pelagens de " + especie)
		for pelo in 5:
			var corpo := Node3D.new()
			var animacoes := Personagens.pet(corpo, especie, pelo)
			Personagens.enfeitar(corpo, especie, Color.RED, true)
			Personagens.fechar_olhos(corpo, especie, pelo, true)
			_confere(em_pet.all(animacoes.has_animation), "animações do pet %s %d" % [especie, pelo])
			corpo.free()
	var modelos: Array = Tutor.MODELOS + Funcionario.MODELOS.values()
	for modelo in modelos:
		var corpo := Node3D.new()
		var animacoes := Personagens.pessoa(corpo, modelo)
		_confere(["idle", "walk", "sprint", "interact-right", "emote-yes"].all(animacoes.has_animation), "animações de " + modelo)
		corpo.free()


func _testar_partida() -> void:
	var p := Partida.new()
	p.nivel = 10
	p.completar_objetivos()
	_confere(p.comprar_suprimento("racao", 10) and p.moedas == 150 and p.estoque.racao == 10, "compra suprimento")
	_confere(not p.comprar_espaco() and p.moedas == 150, "sem dinheiro não compra")
	_confere(p.comprar_divisoria(0) and not p.comprar_divisoria(0), "divisória só uma vez")
	_confere(not p.comprar_divisoria(3), "divisória precisa de dois espaços")
	p.contratar("limpeza")
	p.contratar("tratador")
	_confere(not p.contratar("monitor"), "no máximo 2 funcionários")
	var s := p.pagar_salarios()
	_confere(s.pagos == ["limpeza"] and s.sairam == ["tratador"] and p.moedas == 30, "sem salário, vai embora")
	p.salvar("user://teste.json")
	_confere(str(Partida.carregar("user://teste.json").para_dados()) == str(p.para_dados()), "salvar e carregar")


func _testar_consequencias() -> void:
	var h := _hotel()
	_abrir(h, [_hospede("cao"), _hospede("gato")])
	h.avancar(20)
	_confere(h.pets[0].satisfacao < 70, "vizinho de outra espécie incomoda")
	h.partida.divisorias.append(0)
	var antes := h.pets[0].satisfacao
	_confere(not h.vizinho_incomoda(h.pets[0]), "divisória resolve")
	h.avancar(10)
	_confere(h.pets[0].pendente("comida") and h.jogador.opcao_guia() != null, "pede comida")
	_confere(h.impedimento("comida", h.pets[0], h.jogador) == "Acabou a ração", "sem ração não come")
	h.partida.estoque.racao = 1
	h.jogador.position = Mapa.centro_espaco(0) + Vector3(0, 0, 2.6)
	_confere(h.jogador.opcao_cuidar().get("alvo") == h.pets[0], "da entrada do espaço alcança o pet")
	h.jogador.apertar_cuidar()
	h.avancar(2.1)
	_confere(h.pets[0].satisfacao > antes and h.partida.estoque.racao == 0, "comer gasta ração e agrada")

	for p in h.pets:
		h.guiar(h.jogador, p)
		h.soltar_na_area(h.jogador)
	h.avancar(0.1)
	_confere(h.pets[0].rival == h.pets[1], "cão e gato se estranham na área comum")
	antes = h.pets[0].satisfacao
	h.guiar(h.jogador, h.pets[0])
	h.avancar(Regras.AVISO_CONFLITO + 1)
	_confere(h.pets[0].brigas == 0 and h.pets[1].rival == null, "separar a tempo evita a briga")
	h.soltar_na_area(h.jogador)
	h.avancar(Regras.AVISO_CONFLITO + 0.5)
	_confere(h.pets[0].brigas == 1 and h.pets[1].brigas == 1 and h.pets[0].satisfacao < antes - 19, "sem separar, os dois perdem 20")
	h.free()

	h = _hotel()
	_abrir(h, [_hospede("cao", "calmo", "dieta"), _hospede("cao")])
	h.partida.comedouros.append(1)
	h.partida.estoque.racao = 9
	h.avancar(40)
	_confere(h.partida.estoque.racao == 8 and h.pets[0].pendente("comida"), "comedouro serve só o seu espaço; dieta não come ração comum")
	antes = h.pets[0].satisfacao
	h.pets[0].fechar_conta()
	_confere(is_equal_approx(h.pets[0].satisfacao, antes - 30), "dieta não atendida custa 30")
	h.free()
	await process_frame


func _testar_funcionarios() -> void:
	for funcao in Regras.FUNCIONARIOS:
		var h := _hotel()
		h.partida.estoque = {"racao": 20, "racao_especial": 0, "xampu": 20}
		h.partida.funcionarios.append(funcao)
		var a := _hospede("cao")
		var b := _hospede("cao", "brincalhao")
		a.sujeiras = [5.0, 60.0]
		_abrir(h, [a, b])
		h.jogador.position = Vector3(0, 0, 0)
		h.avancar(280)
		var ok := false
		match funcao:
			"tratador": ok = h.pets.all(func(p: Pet) -> bool: return not p.pendente("comida")) and h.partida.estoque.racao == 16
			"banhista": ok = h.partida.estoque.xampu == 18
			"monitor": ok = h.pets.all(func(p: Pet) -> bool: return not p.pendente("brincar"))
			"limpeza": ok = h.sujeiras.is_empty()
		_confere(ok, funcao + " cumpre a função")
		_confere(h.pets.all(func(p: Pet) -> bool: return p.lugar == Pet.Lugar.ESPACO), funcao + " devolve os pets aos espaços")
		h.free()
	await process_frame


## As meias-paredes não podem prender ninguém no fundo da área comum.
func _testar_caminhos() -> void:
	var h := _hotel()
	h.partida.funcionarios.append("limpeza")
	h.partida.funcionarios.append("monitor")
	_abrir(h, [_hospede("cao")])
	h.pets[0].hospede.pedidos.clear()
	h._sujar(h.pets[0])
	h.sujeiras[0].position = Vector3(4.3, 0, 6.5)
	h.guiar(h.jogador, h.pets[0])
	h.soltar_na_area(h.jogador)
	h.pets[0].position = Vector3(4.8, 0, 5.7)
	h.avancar(40)
	_confere(h.sujeiras.is_empty(), "limpeza chega ao canto da área comum")
	_confere(h.pets[0].lugar == Pet.Lugar.ESPACO, "monitor traz o pet do fundo da área comum")
	h.free()
	await process_frame


## Cama, comida e banheiro ficam em cantos diferentes, e só se passa pela grade no portão.
func _testar_espacos() -> void:
	var h := _hotel()
	_abrir(h, [_hospede("cao"), _hospede("gato")])
	h.jogador.position = Vector3(0, 0, 0)
	h.partida.estoque.racao = 9
	var furou := false
	var usou := {}
	for p in h.pets:
		p.position = Vector3(3, 0, -2)
		p.hospede.pedidos.clear()
	for passo in 300:
		var antes := h.pets.map(func(p: Pet) -> Vector3: return p.position)
		h.avancar(1.0 / 30.0)
		for i in 2:
			var p := h.pets[i]
			if (antes[i].z > Mapa.GRADE) != (p.position.z > Mapa.GRADE):
				furou = furou or absf(p.position.x - Mapa.centro_espaco(i).x) > Mapa.VAO_PORTAO / 2.0
	_confere(not furou and h.pets.all(func(p: Pet) -> bool: return p._chegou()), "os pets chegam à cama passando pelo portão")

	for p in h.pets:
		p._sujeiras = [0.0]
		p.comer()
	for passo in 600:
		h.avancar(1.0 / 30.0)
		for p in h.pets:
			if p._chegou():
				usou[p._canto()] = p.position
	_confere(usou.size() == 3 and usou.cama.distance_to(usou.comer) > 0.8 and usou.comer.distance_to(usou.banheiro) > 0.8, "o pet dorme, come e vai ao banheiro em cantos diferentes")
	_confere(h.sujeiras.size() == 2 and h.sujeira_no_banheiro(0) != null and h.sujeira_no_banheiro(1) != null, "no espaço, a sujeira fica no banheiro")
	_confere(h.mapa._banheiros[0].cao.visible and not h.mapa._banheiros[0].gato.visible, "cão tem tapete higiênico")
	_confere(h.mapa._banheiros[1].gato.visible and not h.mapa._banheiros[1].cao.visible, "gato tem caixinha de areia")
	_confere(not h.mapa._banheiros[2].gato.visible and not h.mapa._banheiros[2].cao.visible, "espaço vazio não tem banheiro")

	h.pets[0]._sujeiras = [0.0]
	h.avancar(0.1)
	_confere(h.sujeiras.size() == 3 and not h.sujeiras[2].has_meta("banheiro"), "com o banheiro sujo, vai no chão")
	h.jogador.position = Vector3(Mapa.centro_espaco(1).x, 0, -3.3)
	h.partida.estoque.racao = 0
	_confere(h.jogador.opcao_cuidar().get("texto") == "Limpar a caixinha de areia", "da entrada do espaço alcança o banheiro")
	h.jogador.apertar_cuidar()
	h.avancar(Regras.DURACAO.limpar + 0.1)
	_confere(h.sujeira_no_banheiro(1) == null, "o banheiro fica limpo")

	h.pets[1]._sujeiras = [0.0]
	h.avancar(0.2)
	h.guiar(h.jogador, h.pets[1])
	h.avancar(1.0)
	_confere(h.pets[1].afazeres.is_empty() and h.pets[1]._sujeiras.size() == 1, "tirado do espaço, o pet segura a vontade")
	h.free()

	# Andar contra a grade não a atravessa; pelo portão, passa.
	h = _hotel()
	_abrir(h, [])
	for x: float in [Mapa.centro_espaco(1).x - 1.0, Mapa.centro_espaco(1).x]:
		h.jogador.position = Vector3(x, 0, -3)
		h.jogador.comando = Vector2(0, -1)
		h.avancar(1.0)
		_confere((h.jogador.position.z < Mapa.GRADE) == is_equal_approx(x, Mapa.centro_espaco(1).x), "só o portão deixa passar")
	h.free()
	await process_frame


func _dia_de(evento: String, semente: int) -> int:
	for dia in range(2, 20):
		if Regras.evento(semente, dia) == evento:
			return dia
	return -1


func _testar_eventos_e_amizade() -> void:
	_confere(Regras.evento(3, 1) == "calmo", "o primeiro dia é tranquilo")
	var repetiu := false
	for semente in 30:
		var vistos := {}
		for dia in range(2, 2 + Regras.EVENTOS.size()):
			vistos[Regras.evento(semente, dia)] = true
		_confere(vistos.size() == Regras.EVENTOS.size(), "cada ciclo passa por todos os acontecimentos")
		for dia in range(2, 40):
			repetiu = repetiu or Regras.evento(semente, dia) == Regras.evento(semente, dia + 1)
	_confere(not repetiu, "um acontecimento não cai em dois dias seguidos")

	var p := Partida.new()
	p.semente = 5
	p.dia = _dia_de("feira", 5)
	_confere(p.preco_suprimento("racao") == 3 and p.preco_suprimento("racao_especial") == 5, "a feira corta os preços pela metade")

	p = Partida.new()
	p.semente = 5
	p.espacos = 8
	var voltaram := 0
	for dia in range(1, 25):
		p.dia = dia
		var hoje := p.hospedes()
		_confere(str(hoje) == str(p.hospedes()), "hóspedes não mudam ao recarregar, com clientes")
		var nomes := {}
		for h in hoje:
			nomes[h.nome] = true
			if h.coracoes > 0:
				voltaram += 1
				var c: Dictionary = p.clientes[h.nome]
				_confere(c.especie == h.especie and c.pelo == h.pelo and c.temperamento == h.temperamento and c.especial == h.especial, "quem volta é o mesmo pet")
			_confere((h.especial == "remedio") == h.pedidos.any(func(x: Dictionary) -> bool: return x.tipo == "remedio"), "só pede remédio quem precisa")
		_confere(nomes.size() == hoje.size(), "ninguém chega duas vezes no mesmo dia")
		for h in hoje:
			p.anotar_visita(h, 1)
	_confere(voltaram > 10, "amigos voltam ao hotel")
	_confere(p.clientes.values().all(func(c: Dictionary) -> bool: return c.coracoes <= Regras.CORACOES_MAXIMO), "a amizade tem limite")
	p.completar_objetivos()
	p.salvar("user://amigos.json")
	var lida := Partida.carregar("user://amigos.json")
	_confere(lida.clientes.size() == p.clientes.size() and JSON.stringify(lida.para_dados()) == JSON.stringify(p.para_dados()), "o álbum é salvo")
	for dia in range(25, 45):
		p.dia = dia
		lida.dia = dia
		_confere(str(lida.hospedes()) == str(p.hospedes()), "carregar o jogo não troca quem volta")

	var amigo := _hospede("cao")
	amigo.coracoes = 5
	_confere(Regras.pagamento(amigo, 90) == 84 and Regras.pagamento(amigo, 60) == 60, "amigo dá gorjeta maior, só se sair satisfeito")
	var caixa := p.moedas
	p.clientes.clear()
	p.anotar_visita(amigo, 2)
	p.anotar_visita(amigo, 2)
	_confere(p.moedas == caixa and p.anotar_visita(amigo, 2) == 1 and p.moedas == caixa + Regras.PRESENTE_MELHOR_AMIGO, "o presente vem uma vez, no quinto coração")
	p.anotar_visita(amigo, 2)
	_confere(p.moedas == caixa + Regras.PRESENTE_MELHOR_AMIGO and p.enfeites() == ["bandeirinhas"], "5 corações liberam o primeiro enfeite")

	var sem_album := Partida.new().para_dados()
	sem_album.erase("clientes")
	_confere(Partida.de_dados(sem_album).clientes.is_empty(), "jogo salvo antes do álbum continua valendo")


func _testar_novidades_do_dia() -> void:
	var h := _hotel()
	_abrir(h, [_hospede("cao")])
	var p := h.pets[0]
	h.jogador.position = Mapa.centro_espaco(0) + Vector3(0, 0, 2.6)
	h.partida.estoque.racao = 5
	for i in Regras.CARINHOS_POR_DIA:
		_confere(h.jogador.opcao_cuidar().get("tipo") == "carinho", "E faz carinho quando não há outro cuidado")
		h.jogador.apertar_cuidar()
		h.avancar(Regras.DURACAO.carinho + 0.1)
		_confere(p.carinhos == i + 1 and not p.aceita_carinho(), "o carinho conta e pede uma pausa")
		p.hospede.pedidos.clear()
		h.avancar(Regras.PAUSA_CARINHO)
	_confere(not p.aceita_carinho(), "há um limite de carinhos por dia")
	h.encerrar_dia()
	_confere(h.partida.clientes["cao"].coracoes == 2, "todos os carinhos valem um coração a mais")
	h.free()

	for limpo in [true, false]:
		h = _hotel()
		h.partida.dia = _dia_de("fiscal", 7)
		h.partida.objetivos.clear()
		_abrir(h, [_hospede("cao")])
		if not limpo:
			h._sujar(h.pets[0])
		h.encerrar_dia()
		_confere(h.resumo.fiscal == ("aprovado" if limpo else "reprovado"), "o fiscal olha as sujeiras")
		_confere(h.partida.moedas == Regras.MOEDAS_INICIAIS + h.resumo.recebido + (Regras.MOEDAS_FISCAL if limpo else 0), "o prêmio do fiscal só vem com o hotel limpo")
		h.free()

	h = _hotel()
	h.partida.dia = _dia_de("festa", 7)
	_abrir(h, [_hospede("cao"), _hospede("cao"), _hospede("cao"), _hospede("cao")])
	for q in h.pets:
		h.guiar(h.jogador, q)
		h.soltar_na_area(h.jogador)
	_confere(h.pets_na_area().size() == 4, "na festa cabem mais pets na área comum")
	h.free()
	await process_frame


func _testar_tres_dias() -> void:
	for semente in range(1, 9):
		var cuidadoso := _jogar(semente, false)
		var descuidado := _jogar(semente, true)
		_confere(cuidadoso.dias == 3 and cuidadoso.moedas > Regras.MOEDAS_INICIAIS, "semente %d: jogar bem dá lucro (%s)" % [semente, cuidadoso])
		_confere(cuidadoso.recebido > descuidado.recebido and cuidadoso.nivel > descuidado.nivel, "semente %d: descuido rende menos" % semente)
		if semente <= 4:
			print("semente %d: cuidando %s, descuidando %s" % [semente, cuidadoso, descuidado])
	await process_frame


## Um jogador que hesita: mostra a curva de níveis e garante que há o que fazer por muitos dias.
func _testar_progressao_longa() -> void:
	var r := _jogar(3, false, 14, 0.8)
	print("14 dias, hesitando 0,8 s por decisão: ", r)
	_confere(r.nivel_por_dia[1] >= 2, "sobe de nível até o dia 2")
	_confere(r.nivel_por_dia[13] >= 8, "chega ao nível 8 em 14 dias")
	await process_frame


func _jogar(semente: int, descuidado: bool, dias := 3, hesitacao := 0.0) -> Dictionary:
	seed(semente)
	var h := _hotel(semente)
	var robo: Node = load("res://testes/robo.gd").new(h)
	robo.descuidado = descuidado
	robo.hesitacao = hesitacao
	var total := {"dias": 0, "recebido": 0, "satisfacao": [], "nivel_por_dia": []}
	for dia in dias:
		h.preparar()
		if descuidado:
			robo._plano.clear()
		else:
			robo.comprar()
		h.abrir_hotel()
		while h.fase == Hotel.Fase.DIA:
			robo.decidir(1.0 / 30.0)
			h.avancar(1.0 / 30.0)
		total.dias += 1
		total.recebido += h.resumo.recebido
		var soma := 0.0
		for c in h.resumo.contas:
			soma += c.satisfacao
		total.nivel_por_dia.append(h.partida.nivel)
		_confere(h.partida.objetivos.size() == 3 or descuidado, "há objetivos no dia seguinte")
		total.satisfacao.append(roundi(soma / h.resumo.contas.size()))
	total.moedas = h.partida.moedas
	total.nivel = h.partida.nivel
	robo.free()
	h.free()
	return total
