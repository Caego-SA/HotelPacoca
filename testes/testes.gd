extends SceneTree
## Rode com: godot --headless -s res://testes/testes.gd

var _falhas := 0
var _feitos := 0


func _initialize() -> void:
	_rodar.call_deferred()


func _rodar() -> void:
	_testar_regras()
	_testar_partida()
	await _testar_consequencias()
	await _testar_funcionarios()
	await _testar_tres_dias()
	print("%d verificações, %d falhas" % [_feitos, _falhas])
	quit(1 if _falhas > 0 else 0)


func _confere(certo: bool, texto: String) -> void:
	_feitos += 1
	if not certo:
		_falhas += 1
		printerr("FALHOU: ", texto)


func _hospede(especie: String, temperamento := "calmo", especial := "") -> Dictionary:
	var h := Regras.gerar_hospedes(1, 1, 1)[0]
	h.merge({"especie": especie, "temperamento": temperamento, "especial": especial, "sujeiras": [], "nome": especie}, true)
	return h


func _hotel(semente := 7) -> Hotel:
	var h: Hotel = load("res://cenas/hotel.tscn").instantiate()
	root.add_child(h)
	h.set_process(false)
	h.partida = Partida.new()
	h.partida.semente = semente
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


func _testar_partida() -> void:
	var p := Partida.new()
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
	h.avancar(6)
	_confere(h.pets[0].brigas == 0 and h.pets[1].rival == null, "separar a tempo evita a briga")
	h.soltar_na_area(h.jogador)
	h.avancar(5.5)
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


func _testar_tres_dias() -> void:
	for semente in range(1, 13):
		var cuidadoso := _jogar(semente, false)
		var descuidado := _jogar(semente, true)
		_confere(cuidadoso.dias == 3 and cuidadoso.moedas > Regras.MOEDAS_INICIAIS, "semente %d: jogar bem dá lucro (%s)" % [semente, cuidadoso])
		_confere(cuidadoso.recebido > descuidado.recebido, "semente %d: descuido rende menos" % semente)
		if semente <= 4:
			print("semente %d: cuidando %s, descuidando %s" % [semente, cuidadoso, descuidado])
	await process_frame


func _jogar(semente: int, descuidado: bool) -> Dictionary:
	seed(semente)
	var h := _hotel(semente)
	var robo: Node = load("res://testes/robo.gd").new(h)
	robo.descuidado = descuidado
	var total := {"dias": 0, "recebido": 0, "satisfacao": []}
	for dia in 3:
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
		total.satisfacao.append(roundi(soma / h.resumo.contas.size()))
	total.moedas = h.partida.moedas
	robo.free()
	h.free()
	return total
