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
	await _testar_jogos_salvos()
	await _testar_codigo()
	await _testar_consequencias()
	await _testar_funcionarios()
	await _testar_caminhos()
	await _testar_corpo_acompanha()
	await _testar_espacos()
	await _testar_agua()
	_testar_eventos_e_amizade()
	await _testar_novidades_do_dia()
	await _testar_clinica()
	await _testar_castracao()
	await _testar_estadias()
	await _testar_expansao()
	await _testar_fazenda()
	await _testar_fabrica()
	await _testar_ala()
	await _testar_maquina_de_carinho()
	await _testar_aspirador()
	await _testar_temperatura()
	await _testar_taxi()
	_testar_desafios()
	await _testar_especies_novas()
	await _testar_partes_juntas()
	await _testar_chamados()
	await _testar_tres_dias()
	await _testar_progressao_longa()
	await _testar_depois_do_nivel_10()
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


func _testar_jogos_salvos() -> void:
	var pasta := DirAccess.open("user://")
	var guardados := {}
	for n in range(1, Partida.JOGOS + 1):
		var arquivo := Partida.arquivo_do_jogo(n)
		if FileAccess.file_exists(arquivo):
			# Quem roda os testes no próprio computador não perde os jogos salvos.
			guardados[arquivo] = FileAccess.get_file_as_string(arquivo)
			pasta.remove(arquivo.get_file())
	_confere(Partida.ultimo_jogo() == 1 and Partida.carregar_jogo(1) == null, "sem jogo salvo, começa pelo primeiro")

	# O jogo de quem já jogava quando só havia um lugar para salvar.
	var antigo := FileAccess.open("user://partida.json", FileAccess.WRITE)
	antigo.store_string(JSON.stringify({"versao": 2, "semente": 9, "dia": 12, "moedas": 777, "estoque": {"racao": 3},
		"espacos": 5, "divisorias": [], "comedouros": [], "itens": [], "funcionarios": [], "nivel": 4, "reputacao": 1}))
	antigo.close()
	_confere(Partida.carregar_jogo(1).dia == 12 and Partida.carregar_jogo(1).moedas == 777, "o jogo salvo antigo vira o jogo 1")

	var h := _hotel()
	for n in range(2, Partida.JOGOS + 1):
		h.novo_jogo(n)
		h.partida.moedas = n * 1000
		h.trocar_de_jogo()
		_confere(h.fase == Hotel.Fase.TITULO and h.pets.is_empty(), "trocar de jogo volta ao título")
	for n in range(2, Partida.JOGOS + 1):
		_confere(Partida.carregar_jogo(n).moedas == n * 1000, "o jogo %d guarda o próprio progresso" % n)
	_confere(Partida.carregar_jogo(1).moedas == 777, "os jogos novos não mexem no jogo 1")

	h.continuar_jogo(3)
	h.partida.moedas = 5
	h.amanhecer()
	_confere(Partida.carregar_jogo(3).moedas == 5 and Partida.carregar_jogo(2).moedas == 2000 and Partida.carregar_jogo(4).moedas == 4000, "continuar grava só no jogo escolhido")

	h.partida.nivel = Regras.NIVEL_FINAL
	h.partida.moedas = 9000
	h.partida.funcionarios.clear()
	h.partida.dia = 30
	h.partida.semente = 7
	h.partida.espacos = 8  # Um dos desafios só vale com 5 pets ou mais.
	_confere(h.partida.aceitar_desafio() and h.partida.moedas < 9000, "o desafio cobra a aposta")
	h.trocar_de_jogo()
	_confere(Partida.carregar_jogo(3).moedas == 9000, "trocar de jogo devolve a aposta")
	h.free()
	await process_frame

	for n in range(1, Partida.JOGOS + 1):
		pasta.remove(Partida.arquivo_do_jogo(n).get_file())
	for arquivo in guardados:
		var f := FileAccess.open(arquivo, FileAccess.WRITE)
		f.store_string(guardados[arquivo])
		f.close()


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
	for especie: String in Personagens.PELAGENS:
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
		if funcao == "veterinario":
			h.partida.itens.assign(["clinica", "tratamento"])
			h.partida.estoque.merge({"vacina": 1, "kit": 1})
		if funcao == "adestrador":
			h.partida.itens.assign(["terreno", "adestramento"])
		var a := _hospede("cao")
		var b := _hospede("cao", "brincalhao")
		a.sujeiras = [5.0, 60.0]
		if funcao == "veterinario":
			a.pedidos.append(Regras._pedido("vacina", 10.0))
			b.pedidos.append(Regras._pedido("tratamento", 10.0))
		elif funcao == "adestrador":
			a.pedidos.append(Regras._pedido("aula", 10.0))
			b.pedidos.append(Regras._pedido("aula", 10.0))
		_abrir(h, [a, b])
		h.jogador.position = Vector3(0, 0, 0)
		h.avancar(280)
		var ok := false
		match funcao:
			"tratador": ok = h.pets.all(func(p: Pet) -> bool: return not p.pendente("comida")) and h.partida.estoque.racao == 16
			"banhista": ok = h.partida.estoque.xampu == 18
			"monitor": ok = h.pets.all(func(p: Pet) -> bool: return not p.pendente("brincar"))
			"limpeza": ok = h.sujeiras.is_empty()
			"veterinario": ok = h.partida.estoque.vacina == 0 and h.partida.estoque.kit == 0
			"adestrador": ok = h.pets.all(func(p: Pet) -> bool: return p.aulas() == 1)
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


## O corpo desenhado precisa ficar onde a pessoa está, sem se adiantar e voltar durante o movimento.
func _testar_corpo_acompanha() -> void:
	var h := _hotel()
	h.partida.funcionarios.append("limpeza")
	_abrir(h, [_hospede("cao")])
	for p: Pessoa in [h.jogador, h.equipe[0]]:
		var esqueleto: Skeleton3D = p.find_children("*", "Skeleton3D", true, false)[0]
		var quadril := esqueleto.find_bone("Bip01")
		for velocidade in [1.5, Regras.VELOCIDADE_FUNCIONARIO, Regras.VELOCIDADE_JOGADOR, Regras.VELOCIDADE_JOGADOR * Regras.FATOR_TENIS]:
			var maior := 0.0
			for i in 60:
				p.andar(Vector3.RIGHT if i < 30 else Vector3.LEFT, velocidade, 1.0 / 30.0)
				p._animacoes.advance(1.0 / 30.0)
				var corpo := esqueleto.global_transform * esqueleto.get_bone_global_pose(quadril).origin
				maior = maxf(maior, Vector2(corpo.x - p.position.x, corpo.z - p.position.z).length())
			_confere(maior < 0.3, "o corpo acompanha a pessoa a %.1f m/s (distância %.2f)" % [velocidade, maior])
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


## Durante a noite, pets acordam e a casa chama; atender rende algo, e ignorar não custa nada.
## Uma vez por dia, cada pet fica com sede e bebe no próprio espaço, sem gastar suprimentos.
func _testar_agua() -> void:
	var p := Partida.nova()
	p.itens.assign(["viveiro", "toca"])
	p.espacos = 8
	for dia in range(1, 20):
		p.dia = dia
		for q in p.hospedes():
			var sedes: Array = q.pedidos.filter(func(x: Dictionary) -> bool: return x.tipo == "agua")
			_confere(sedes.size() == 1 and sedes[0].hora >= Regras.SEDE_DE and sedes[0].hora <= Regras.SEDE_ATE, "%s tem sede uma vez por dia" % q.especie)
	# Um jogo salvo de antes da água, com um pet que dormiu no hotel.
	p = Partida.de_dados({"versao": 2, "semente": 9, "dia": 6, "moedas": 50, "estoque": {"racao": 3}, "espacos": 5, "divisorias": [],
		"comedouros": [], "itens": [], "funcionarios": [], "hospedados": [{"nome": "Thor", "especie": "cao", "temperamento": "calmo",
		"especial": "", "pelo": 1, "vip": false, "dias": 3, "dia_da_estadia": 2, "espaco": 0, "satisfacao": 80}]})
	_confere(p.hospedes().size() == 5 and p.hospedes().all(func(q: Dictionary) -> bool: return Regras.pede(q, "agua")), "jogo salvo antes da água continua valendo")

	var h := _hotel()
	_abrir(h, [_com_sede("cao"), _com_sede("cao")])
	h.partida.estoque.racao = 0
	h.avancar(4.0)
	var pet := h.pets[0]
	_confere(pet.pendente("agua") and not h.mapa._aguas[0].visible and h.mapa._aguas[2].visible, "com sede, o pote do pet fica vazio")
	h.jogador.position = Mapa.centro_espaco(0) + Vector3(0, 0, 2.6)
	_confere(h.jogador.opcao_cuidar().get("tipo") == "agua", "E enche o pote de água")
	var antes := pet.satisfacao
	h.jogador.apertar_cuidar()
	h.avancar(Regras.DURACAO.agua + 0.1)
	_confere(not pet.pendente("agua") and pet.satisfacao > antes and h.mapa._aguas[0].visible, "a água agrada e enche o pote")
	var bebeu := false
	for i in 120:
		h.avancar(1.0 / 30.0)
		bebeu = bebeu or (pet._canto() == "beber" and pet._chegou() and pet._animacoes.current_animation == "eat")
	_confere(bebeu and pet._canto() == "cama", "o pet vai até o pote, bebe e volta")
	h.guiar(h.jogador, h.pets[1])
	_confere(h.impedimento("agua", h.pets[1], h.jogador).contains("só bebe no próprio espaço"), "fora do espaço não bebe")
	_confere("faltou água" in h.pets[1].fechar_conta(), "o resumo mostra quem ficou com sede")
	h.free()

	for ajuda in ["tratador", "comedouro"]:
		h = _hotel()
		if ajuda == "tratador":
			h.partida.funcionarios.append("tratador")
		else:
			h.partida.comedouros.append(0)
		_abrir(h, [_com_sede("gato")])
		h.jogador.position = Vector3.ZERO
		h.avancar(30.0)
		_confere(not h.pets[0].pendente("agua"), "%s serve água" % ajuda)
		h.free()
	await process_frame


func _com_sede(especie: String) -> Dictionary:
	var h := _hospede(especie)
	h.pedidos.assign([Regras._pedido("agua", 0.0)])
	h.sujeiras.clear()
	return h


func _testar_chamados() -> void:
	for nomes in [[], ["Thor"], ["Thor", "Mel", "Piu", "Bolota"]]:
		for semente in 20:
			var lista := Regras.chamados_da_noite(nomes, semente, 5)
			_confere(str(lista) == str(Regras.chamados_da_noite(nomes, semente, 5)), "os chamados não mudam ao recarregar")
			_confere(lista.size() == Regras.CHAMADOS_DA_CASA + (0 if nomes.is_empty() else Regras.CHAMADOS_DE_PETS), "a noite tem chamados, com ou sem hóspedes")
			_confere(lista.all(func(c: Dictionary) -> bool: return c.hora > 0.0 and c.hora + Regras.TEMPO_CHAMADO <= Regras.DURACAO_NOITE), "dá tempo de atender todos")
	for atender in [true, false]:
		var h := _hotel()
		h.partida.dia = 5
		var fica := _paciente("")
		fica.merge({"nome": "Thor", "dias": 3}, true)
		_abrir(h, [fica])
		h.pets[0].satisfacao = 60.0
		h.encerrar_dia()
		var moedas := h.partida.moedas
		h.anoitecer()
		var vistos := {}
		var guarda := 0
		while h.fase == Hotel.Fase.NOITE and guarda < 3000:
			guarda += 1
			for c in h.abertos:
				vistos[c.tipo] = true
			if atender and not h.abertos.is_empty() and not h.jogador.ocupada():
				var alvo: Node3D = h.abertos[0].alvo
				h.jogador.position = Vector3(alvo.position.x, 0, Mapa.CORREDOR if alvo is Pet else alvo.position.z - 1.2)
				_confere(h.jogador.opcao_cuidar().get("tipo") == h.abertos[0].tipo, "E atende o chamado " + h.abertos[0].tipo)
				h.jogador.apertar_cuidar()
			h.passar_noite(1.0 / 30.0)
		_confere(h.fase == Hotel.Fase.PREPARAR and h.abertos.is_empty() and vistos.size() == Regras.CHAMADOS.size(), "todos os chamados aparecem, e a noite acaba (%s)" % [vistos.keys()])
		if atender:
			_confere(h.atendidos == 7 and h.partida.moedas == moedas + 2 * Regras.MOEDAS_CHAMADO and h.partida.hospedados[0].satisfacao == 100, "atender rende moedas e satisfação")
			_confere(Partida.carregar_jogo(1).moedas == h.partida.moedas and h.pets[0].satisfacao == 100.0, "o que a noite rendeu é salvo")
		else:
			_confere(h.partida.moedas == moedas and h.partida.hospedados[0].satisfacao == 65, "ignorar os chamados não custa nada")
		h.free()
	await process_frame


## Estadias, aulas, espécies novas e noite no mesmo hotel.
func _testar_partes_juntas() -> void:
	var h := _hotel()
	h.partida.dia = 20
	h.partida.nivel = 15
	h.partida.espacos = 6
	h.partida.itens.assign(["terreno", "adestramento", "parque", "viveiro", "toca"])
	var aluno := _paciente("aula")
	aluno.merge({"nome": "Thor", "dias": 3}, true)
	var passaro := _paciente("")
	passaro.merge({"nome": "Piu", "especie": "passaro"}, true)
	_abrir(h, [aluno, passaro])
	h.avancar(0.1)
	h.guiar(h.jogador, h.pets[0])
	h.jogador.position = Mapa.PONTO_AULA
	h.jogador.apertar_cuidar()
	h.avancar(Regras.DURACAO.aula + 0.2)
	_confere(h.pets[0].tudo_feito(), "o hóspede de estadia longa faz aula")
	h.encerrar_dia()
	h.anoitecer()
	_confere(h.pets.size() == 1 and h.pets[0].espaco == 0 and h.pets[0].hospede.aulas == 1, "dorme no espaço e lembra a aula")
	h.passar_noite(0.1)
	_confere(h.mapa._mobilias[1].cama.visible and not h.mapa._mobilias[1].passaro.visible, "o espaço do pássaro que saiu volta ao comum")
	h.free()

	var p := Partida.new()
	p.semente = 4
	p.espacos = 8
	p.nivel = 20
	p.itens.assign(["terreno", "adestramento", "viveiro", "toca"])
	var alunos := 0
	var dormem := {}
	for dia in range(20, 60):
		p.dia = dia
		var hoje := p.hospedes()
		p.hospedados.clear()
		var nomes := {}
		for i in hoje.size():
			var x := hoje[i]
			nomes[x.nome] = true
			if Regras.dorme_no_hotel(x):
				dormem[x.especie] = true
			_confere(Regras.pede(x, "banho") == (x.especie != "hamster"), "só o hamster dispensa o banho, todos os dias")
			alunos += int(x.dia_da_estadia > 1 and Regras.pede(x, "aula"))
			p.anotar_visita(x, 0)
			if Regras.dorme_no_hotel(x):
				p.hospedar(x, i, 80.0)
		_confere(nomes.size() == hoje.size() and hoje.size() == p.quantos_hospedes(), "a lotação continua certa com todas as espécies")
	_confere(dormem.size() == 4, "todas as espécies dormem no hotel (%s)" % [dormem.keys()])
	_confere(alunos > 5, "quem dorme no hotel também pede aulas (%d)" % alunos)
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


## Um pet que só tem o pedido dado, já pendente.
func _paciente(tipo: String) -> Dictionary:
	var h := _hospede("cao")
	h.pedidos.clear()
	if tipo != "":
		h.pedidos.append(Regras._pedido(tipo, 0.0))
	return h


## Leva pela guia até a mesa e aperta E, como o jogador faria.
func _atender(h: Hotel, p: Pet) -> void:
	h.guiar(h.jogador, p)
	h.jogador.position = Mapa.PONTO_CLINICA
	h.jogador.apertar_cuidar()
	h.avancar(Regras.DURACAO.tratamento + 0.2)


func _testar_clinica() -> void:
	var p := Partida.new()
	p.semente = 5
	p.dia = 20
	p.espacos = 8
	p.nivel = 20
	p.moedas = 40000
	var sem_clinica := p.hospedes()
	_confere(sem_clinica.all(func(h: Dictionary) -> bool: return not Regras.pede(h, "vacina")), "sem a clínica ninguém pede vacina")
	_confere(not p.comprar_suprimento("vacina", 1) and not p.contratar("veterinario") and not p.comprar_item("tratamento"), "a clínica vem antes do resto")
	_confere(p.comprar_item("clinica") and p.comprar_item("tratamento") and p.comprar_item("pronto_socorro") and p.contratar("veterinario"), "com a clínica, o resto fica à venda")
	p.contratar("limpeza")
	_confere(not p.contratar("monitor") and p.comprar_item("sala_equipe") and p.contratar("monitor"), "a sala da equipe dá lugar ao terceiro funcionário")
	var com_clinica := p.hospedes()
	_confere(str(com_clinica) == str(p.hospedes()), "os casos da clínica não mudam ao recarregar")
	for i in com_clinica.size():
		_confere(com_clinica[i].nome == sem_clinica[i].nome and str(com_clinica[i].pedidos.slice(0, sem_clinica[i].pedidos.size())) == str(sem_clinica[i].pedidos), "comprar a clínica não troca hóspedes nem pedidos")
	var visto := {"vacina": 0, "tratamento": 0, "emergencia": 0}
	for dia in range(20, 60):
		p.dia = dia
		var hoje := p.hospedes()
		for tipo in visto:
			visto[tipo] += hoje.filter(func(h: Dictionary) -> bool: return Regras.pede(h, tipo)).size()
		_confere(p.necessidade().vacina <= Regras.VACINAS_POR_DIA, "há um limite de vacinas por dia")
	_confere(visto.values().all(func(n: int) -> bool: return n > 10), "os três serviços aparecem (%s)" % visto)
	var nome: String = p.hospedes()[0].nome
	p.anotar_visita(p.hospedes()[0], 0, true)
	_confere(p.hospedes()[0].imune and not Regras.pede(p.hospedes()[0], "vacina"), "vacinado não pede vacina de novo")
	p.completar_objetivos()
	p.salvar("user://clinica.json")
	var lida := Partida.carregar("user://clinica.json")
	_confere(JSON.stringify(lida.para_dados()) == JSON.stringify(p.para_dados()) and lida.clientes[nome].vacinado == p.dia, "a carteirinha de vacinas é salva")

	# Um jogo salvo antes da clínica: nível acima de 10, sem os campos novos.
	var antiga := p.para_dados().duplicate(true)
	antiga.nivel = 14
	antiga.itens = ["estatua"]
	antiga.funcionarios = ["tratador"]
	antiga.estoque = {"racao": 3, "racao_especial": 1, "xampu": 2, "petisco": 4}
	antiga.clientes[nome].erase("vacinado")
	var q := Partida.de_dados(JSON.parse_string(JSON.stringify(antiga)))
	_confere(q.estoque.petisco == 4 and q.estoque.vacina == 0 and q.clientes[nome].vacinado == 0 and q.itens == ["estatua"], "jogo salvo antes da clínica continua valendo")
	_confere(q.comprar_item("clinica") and q.comprar_suprimento("vacina", 2), "quem já passou do nível 10 pode comprar a clínica")

	var h := _hotel()
	h.partida.itens.assign(["clinica", "tratamento", "pronto_socorro"])
	h.partida.objetivos.clear()
	_abrir(h, [_paciente("vacina"), _paciente("tratamento"), _paciente("emergencia")])
	h.mapa.atualizar(h.partida)
	h.avancar(0.1)
	_atender(h, h.pets[0])
	_confere(h.pets[0].pendente("vacina"), "sem vacina no estoque não atende")
	h.deixar_no_espaco(h.jogador, 0)
	h.partida.estoque.merge({"vacina": 1, "kit": 2}, true)
	for i in 3:
		_atender(h, h.pets[i])
		_confere(h.pets[i].tudo_feito() and not h.pets[i].na_mesa, "a clínica atende o pet %d" % i)
		h.deixar_no_espaco(h.jogador, i)
	_confere(h.partida.estoque.vacina == 0 and h.partida.estoque.kit == 0, "cada serviço gasta um suprimento")
	h.encerrar_dia()
	_confere(h.resumo.clinica == 45 + 90 + 160 and h.partida.moedas == Regras.MOEDAS_INICIAIS + h.resumo.recebido + h.resumo.clinica, "a clínica paga à parte")
	_confere(h.partida.clientes["cao"].vacinado == 1, "a vacina vai para o álbum")
	h.free()

	h = _hotel()
	h.partida.itens.assign(["clinica", "tratamento", "pronto_socorro"])
	h.partida.estoque.kit = 1
	_abrir(h, [_paciente("emergencia"), _paciente("vacina")])
	h.avancar(0.1)
	h.guiar(h.jogador, h.pets[0])
	h.jogador.position = Mapa.PONTO_CLINICA
	h.jogador.apertar_cuidar()
	_confere(h.pets[0].na_mesa, "o pet sobe na mesa")
	h.jogador.cancelar()
	_confere(not h.pets[0].na_mesa, "andar cancela o atendimento")
	var antes := h.pets[0].satisfacao
	h.avancar(Regras.PRAZO_EMERGENCIA + 0.5)
	_confere(h.pets[0].doente() and not h.pets[0].pendente("emergencia") and h.pets[0].satisfacao < antes - Regras.PERDA_EMERGENCIA, "sem socorro a tempo, vira tratamento e o pet se chateia")
	h.free()

	for caso in ["comum", "vacinado", "purificador"]:
		h = _hotel()
		h.partida.itens.assign(["clinica", "tratamento"])
		if caso == "purificador":
			h.partida.itens.append("purificador")
		var sadio := _paciente("")
		sadio.imune = caso == "vacinado"
		_abrir(h, [_paciente("tratamento"), sadio])
		for x in h.pets:
			h.guiar(h.jogador, x)
			h.soltar_na_area(h.jogador)
		h.avancar(Regras.TEMPO_CONTAGIO + 1.0)
		_confere(h.pets[1].doente() == (caso == "comum"), "contágio na área comum: " + caso)
		h.free()
	await process_frame


## Cada cão ou gato é castrado uma vez, descansa com o colar e depois fica mais tranquilo.
func _testar_castracao() -> void:
	var p := Partida.new()
	p.semente = 5
	p.dia = 20
	p.espacos = 8
	p.nivel = 20
	p.moedas = 40000
	_confere(not p.comprar_suprimento("kit", 1), "o kit depende de uma compra")
	p.itens.assign(["clinica", "tratamento", "pronto_socorro", "terreno", "adestramento", "viveiro", "toca"])
	var antes := p.hospedes()
	_confere(p.comprar_item("castracao"), "a castração fica à venda")
	var depois := p.hospedes()
	for i in antes.size():
		_confere(antes[i].nome == depois[i].nome and str(depois[i].pedidos.slice(0, antes[i].pedidos.size())) == str(antes[i].pedidos), "comprar a castração não troca hóspedes nem pedidos")
	p.itens.assign(["castracao", "viveiro", "toca"])
	_confere(p.comprar_suprimento("kit", 1), "a castração também põe o kit à venda")
	var total := 0
	var paciente := {}
	for dia in range(20, 60):
		p.dia = dia
		var hoje := p.hospedes().filter(func(h: Dictionary) -> bool: return Regras.pede(h, "castracao"))
		total += hoje.size()
		_confere(hoje.size() <= Regras.CASTRACOES_POR_DIA and p.necessidade().kit == hoje.size(), "há um limite de castrações, e cada uma gasta um kit")
		_confere(hoje.all(func(h: Dictionary) -> bool: return h.especie in ["cao", "gato"]), "só cães e gatos são castrados")
		if paciente.is_empty() and not hoje.is_empty():
			paciente = hoje[0]
			p.anotar_visita(paciente, 0, false, 0, true)
			var de_novo: Dictionary = p.hospedes().filter(func(h: Dictionary) -> bool: return h.nome == paciente.nome)[0]
			_confere(de_novo.castrado and not Regras.pede(de_novo, "castracao") and de_novo.sujeiras.size() == 1, "quem é castrado não pede de novo e suja menos")
	_confere(total > 10, "a castração aparece (%d em 40 dias)" % total)

	# Quem continua no hotel passa o dia seguinte de repouso; depois volta à rotina.
	p.dia = p.clientes[paciente.nome].castrado + 1
	paciente.dias = 4
	p.hospedar(paciente, 0, 80.0)
	var seguinte := p.hospedes()[0]
	_confere(seguinte.repouso and Regras.pede(seguinte, "comida") and not Regras.pede(seguinte, "banho") and not Regras.pede(seguinte, "brincar"), "no dia seguinte ainda há repouso")
	p.dia += 1
	_confere(not p.hospedes()[0].repouso and Regras.pede(p.hospedes()[0], "brincar"), "o repouso acaba")

	p.completar_objetivos()
	p.salvar("user://castracao.json")
	var lida := Partida.carregar("user://castracao.json")
	_confere(JSON.stringify(lida.para_dados()) == JSON.stringify(p.para_dados()) and lida.clientes[paciente.nome].castrado > 0, "a castração é salva")
	var antiga := p.para_dados().duplicate(true)
	antiga.clientes[paciente.nome].erase("castrado")
	antiga.itens = ["estatua"]
	var q := Partida.de_dados(JSON.parse_string(JSON.stringify(antiga)))
	_confere(q.clientes[paciente.nome].castrado == 0 and q.itens == ["estatua"] and q.comprar_item("castracao"), "jogo salvo antes da castração continua valendo")

	_confere("castracoes" in Objetivos.disponiveis(p), "a castração vira objetivo")
	for nome in Regras.NOMES:
		p.clientes[nome] = {"castrado": 1}
	_confere(p.quantos_por_castrar() == 0 and not "castracoes" in Objetivos.disponiveis(p), "sem ninguém por castrar, não há objetivo impossível")

	var bravo := _hospede("cao", "territorial")
	_confere(Regras.se_estranham(bravo, _hospede("cao")), "o territorial se estranha com os da mesma espécie")
	bravo.castrado = true
	_confere(not Regras.se_estranham(bravo, _hospede("cao")) and Regras.se_estranham(bravo, _hospede("gato")), "castrado, só se estranha com outra espécie")

	var h := _hotel()
	h.partida.itens.assign(["castracao"])
	h.partida.estoque.kit = 1
	h.partida.objetivos.clear()
	var c := _paciente("castracao")
	c.pedidos.append(Regras._pedido("brincar", 0.0))
	c.pedidos.append(Regras._pedido("banho", 300.0))
	c.pedidos.append(Regras._pedido("comida", 300.0))
	_abrir(h, [c])
	h.avancar(0.1)
	h.guiar(h.jogador, h.pets[0])
	h.jogador.position = Mapa.PONTO_CLINICA
	_confere(h.jogador.opcao_cuidar().get("tipo", "") != "castracao", "a castração não é feita na clínica")
	h.jogador.position = Mapa.PONTO_CASTRACAO
	h.jogador.apertar_cuidar()
	h.avancar(1.0)
	var pet := h.pets[0]
	_confere(pet.na_mesa and pet.position.distance_to(Mapa.MESA_CASTRACAO) < 1.0, "o pet sobe na mesa da sala de castração")
	h.avancar(Regras.DURACAO.castracao)
	_confere(pet.castrado_hoje and pet.repousando() and not pet.na_mesa and h.partida.estoque.kit == 0, "o jogador castra o pet")
	_confere(pet.hospede.pedidos.filter(func(x: Dictionary) -> bool: return x.estado != "feito").map(func(x: Dictionary) -> String: return x.tipo) == ["comida"], "o repouso dispensa o banho e a brincadeira, mas não a comida")
	h.jogador.position = Mapa.ENTRADA_AREA[0] + Vector3(1.5, 0, 0)
	h.jogador.apertar_guia()
	_confere(pet.guia == h.jogador and not h.soltar_na_area(h.jogador), "de repouso, não vai para a área comum")
	_confere(h.deixar_no_espaco(h.jogador, 0), "e descansa no espaço")
	h.encerrar_dia()
	_confere(h.resumo.castracao == 130 and h.resumo.clinica == 0 and h.partida.clientes["cao"].castrado == 1, "a castração é paga à parte e vai para o álbum")
	h.free()

	h = _hotel()
	h.partida.itens.assign(["clinica", "castracao"])
	h.partida.estoque.kit = 1
	h.partida.funcionarios.append("veterinario")
	_abrir(h, [_paciente("castracao")])
	h.avancar(0.1)
	h.guiar(h.jogador, h.pets[0])
	h.deixar_no_espaco(h.jogador, 0)
	h.avancar(40.0)
	# Quem chega à recepção vai a qualquer canto sem ficar preso na mesa encostada na parede.
	for ida: Array in [[Vector3(-11.0, 0, 1.6), Vector3(-11.25, 0, -3.0)], [Vector3(-11.3, 0, -3.0), Vector3(-11.0, 0, 3.2)], [Vector3(-9.5, 0, 1.6), Mapa.PARADA.cama + Mapa.centro_espaco(0)]]:
		var onde: Vector3 = ida[0]
		for i in 240:
			onde = h.mapa.corrigir(onde.move_toward(Mapa.desvio(onde, ida[1]), 0.12), Pessoa.RAIO)
		_confere(onde.distance_to(ida[1]) < 0.4, "a mesa de castração não prende quem vai de %s a %s" % ida)
	_confere(h.pets[0].castrado_hoje and h.pets[0].lugar == Pet.Lugar.ESPACO, "o veterinário castra e devolve o pet ao espaço")
	h.free()
	await process_frame


## Alguns pets ficam por mais dias: dormem no hotel e continuam no mesmo espaço no dia seguinte.
func _testar_estadias() -> void:
	var p := Partida.new()
	p.semente = 5
	p.espacos = 8
	_confere(p.hospedes().all(func(h: Dictionary) -> bool: return h.dias == 1), "no primeiro dia ninguém dorme no hotel")
	var duracoes := {}
	for dia in range(2, 60):
		p.dia = dia
		var hoje := p.hospedes()
		var nomes := {}
		var dormiram := p.hospedados.duplicate()
		p.hospedados.clear()
		for i in hoje.size():
			var h := hoje[i]
			nomes[h.nome] = true
			duracoes[h.dias] = true
			_confere((h.dia_da_estadia > 1) == (i < dormiram.size()) and h.dia_da_estadia <= h.dias, "quem dormiu vem primeiro na lista")
			_confere(Regras.pede(h, "comida") and Regras.pede(h, "remedio") == (h.especial == "remedio"), "todo dia tem uma rotina nova")
			p.anotar_visita(h, 0)
			if Regras.dorme_no_hotel(h):
				p.hospedar(h, i, 90.0)
		_confere(nomes.size() == hoje.size() and hoje.size() == p.quantos_hospedes(), "o hotel não passa da lotação nem repete hóspede")
		_confere(p.hospedados.size() <= 4, "metade dos espaços recebe gente nova")
	_confere(duracoes.size() == Regras.ESTADIA_MAXIMA, "há estadias de todas as durações (%s)" % [duracoes.keys()])

	while p.hospedados.is_empty():
		p.dia += 1
		for h in p.hospedes():
			if Regras.dorme_no_hotel(h):
				p.hospedar(h, 2, 90.0)
	p.completar_objetivos()
	p.salvar("user://estadias.json")
	var lida := Partida.carregar("user://estadias.json")
	_confere(JSON.stringify(lida.para_dados()) == JSON.stringify(p.para_dados()) and str(lida.hospedes()) == str(p.hospedes()), "quem dorme no hotel é salvo")
	var antiga: Dictionary = JSON.parse_string(JSON.stringify(p.para_dados()))
	antiga.erase("hospedados")
	var q := Partida.de_dados(antiga)
	_confere(q.hospedados.is_empty() and q.hospedes().size() == q.quantos_hospedes(), "jogo salvo antes das estadias continua valendo")

	var h := _hotel()
	h.partida.dia = 5
	h.partida.espacos = 6
	var fica := _paciente("")
	fica.merge({"nome": "Thor", "dias": 3}, true)
	var sem_espaco := _paciente("")
	sem_espaco.merge({"nome": "Bidu", "dias": 2}, true)
	var vai := _paciente("")
	vai.nome = "Mel"
	_abrir(h, [vai, fica, sem_espaco])
	h.pets[2].espaco = -1
	h.pets[1].satisfacao = 100.0
	h.encerrar_dia()
	_confere(h.resumo.dormem == ["Thor", "Bidu"] and h.resumo.contas.size() == 3 and h.resumo.contas[1].valor > 0, "quem fica paga a diária e dorme no hotel")
	h.anoitecer()
	_confere(h.fase == Hotel.Fase.NOITE and h.pets.size() == 2 and h.sujeiras.is_empty(), "de noite só ficam os hóspedes que dormem")
	_confere(h.pets[0].espaco == 1 and h.pets[1].espaco == 0, "cada um dorme em um espaço, mesmo quem não tinha")
	for i in 40:
		h.passar_noite(0.1)
	_confere(h.fase == Hotel.Fase.NOITE and h.pets.all(func(q: Pet) -> bool: return q._chegou() and q._animacoes.current_animation == ("sleep" if q.chamado == "" else ("scared" if q.chamado == "pesadelo" else "idle"))), "os hóspedes dormem na cama")
	h.jogador.comando = Vector2(1, 0)
	var x := h.jogador.position.x
	h.passar_noite(0.5)
	_confere(h.jogador.position.x > x + 1.0 and h.fase == Hotel.Fase.NOITE, "de noite o jogador pode andar")
	h.jogador.comando = Vector2.ZERO
	for i in 540:
		h.passar_noite(0.1)
	_confere(h.fase == Hotel.Fase.NOITE, "a noite dura um minuto")
	for i in 20:
		h.passar_noite(0.1)
	_confere(h.fase == Hotel.Fase.PREPARAR and h.partida.dia == 6, "depois da noite vem o dia seguinte")
	h.abrir_hotel()
	_confere(h.pets.size() == 2 and h.pets[0].hospede.nome == "Thor" and h.pets[0].hospede.dia_da_estadia == 2 and h.pets[0].satisfacao == 85.0, "de manhã continuam no espaço, descansados")
	_confere(h.pets.size() + h._chegadas.size() == h.partida.quantos_hospedes(), "o resto da lotação chega durante o dia")
	h.partida.estoque.racao = 9
	h.avancar(26)
	_confere(h.pets[0].pendente("comida") and h.impedimento("comida", h.pets[0], h.jogador) == "", "quem dormiu pede comida de novo")
	h._chegadas.clear()
	h.encerrar_dia()
	_confere("Thor" in h.resumo.dormem and not "Bidu" in h.resumo.dormem, "no último dia da estadia, vai embora")
	_confere(h.partida.clientes["Thor"].visitas == 1, "a estadia longa conta como uma visita")
	h.free()
	await process_frame


## O terreno ao lado, a escola de adestramento e o parque.
func _testar_expansao() -> void:
	var p := Partida.new()
	p.semente = 5
	p.dia = 20
	p.espacos = 8
	p.nivel = 20
	p.moedas = 40000
	var antes := p.hospedes()
	_confere(not p.comprar_item("adestramento") and not p.comprar_item("parque") and not p.contratar("adestrador"), "o terreno vem antes dos anexos")
	_confere(antes.all(func(h: Dictionary) -> bool: return not Regras.pede(h, "aula")), "sem a escola ninguém pede aula")
	var vagas := p.limite_funcionarios()
	_confere(p.comprar_item("terreno") and p.limite_funcionarios() == vagas + 1, "o terreno dá mais uma vaga de funcionário")
	_confere(p.comprar_item("adestramento") and p.comprar_item("parque") and p.contratar("adestrador"), "com o terreno, os anexos ficam à venda")
	var depois := p.hospedes()
	_confere(str(depois) == str(p.hospedes()), "as aulas não mudam ao recarregar")
	for i in depois.size():
		_confere(depois[i].nome == antes[i].nome and str(depois[i].pedidos.slice(0, antes[i].pedidos.size())) == str(antes[i].pedidos), "comprar a escola não troca hóspedes nem pedidos")
	var aulas := 0
	for dia in range(20, 40):
		p.dia = dia
		var hoje := p.hospedes().filter(func(h: Dictionary) -> bool: return Regras.pede(h, "aula")).size()
		aulas += hoje
		_confere(hoje <= Regras.AULAS_POR_DIA, "há um limite de aulas por dia")
	_confere(aulas > 30, "os pets pedem aulas (%d em 20 dias)" % aulas)

	# As aulas ficam no álbum, e um jogo salvo sem elas continua valendo.
	var aluno := p.hospedes()[0]
	p.anotar_visita(aluno, 0, false, 1)
	p.anotar_visita(aluno, 0, false, 2)
	_confere(p.hospedes()[0].formado, "três aulas formam o pet")
	p.completar_objetivos()
	p.salvar("user://escola.json")
	var lida := Partida.carregar("user://escola.json")
	_confere(JSON.stringify(lida.para_dados()) == JSON.stringify(p.para_dados()) and lida.clientes[aluno.nome].aulas == 3, "as aulas são salvas")
	var antiga: Dictionary = JSON.parse_string(JSON.stringify(p.para_dados()))
	antiga.itens = ["estatua", "clinica"]
	antiga.funcionarios = ["veterinario", "limpeza"]
	antiga.clientes[aluno.nome].erase("aulas")
	var q := Partida.de_dados(antiga)
	_confere(q.clientes[aluno.nome].aulas == 0 and q.itens == ["estatua", "clinica"] and q.funcionarios.size() == 2 and not q.hospedes()[0].formado, "jogo salvo antes da escola continua valendo")
	_confere(q.comprar_item("terreno") and q.comprar_item("adestramento") and q.contratar("adestrador"), "quem já tinha um hotel pode expandir")

	# Uma aula de cada vez, com o jogador.
	var h := _hotel()
	h.partida.itens.assign(["terreno", "adestramento"])
	h.partida.objetivos.clear()
	var veterano := _paciente("aula")
	veterano.merge({"nome": "veterano", "aulas": 2}, true)
	h.partida.anotar_visita(veterano, 0, false, 2)
	_abrir(h, [veterano, _paciente("aula")])
	h.avancar(0.1)
	for i in 2:
		h.guiar(h.jogador, h.pets[i])
		h.jogador.position = Mapa.PONTO_AULA
		_confere(h.jogador.opcao_cuidar().get("tipo") == "aula", "na escola, E dá aula")
		h.jogador.apertar_cuidar()
		h.avancar(1.0)
		if i == 0:
			_confere(h.pets[0].treinando() and h.impedimento("aula", h.pets[1], h.jogador) != "", "o pet corre o percurso, um de cada vez")
			h.jogador.cancelar()
			_confere(not h.pets[0].treinando() and h.pets[0].pendente("aula"), "andar cancela a aula")
			h.jogador.apertar_cuidar()
		h.avancar(Regras.DURACAO.aula + 0.1)
		_confere(h.pets[i].tudo_feito() and not h.pets[i].treinando(), "a aula termina")
		h.deixar_no_espaco(h.jogador, i)
	_confere(h.pets[0].hospede.formado and h.pets[0].aulas() == 3 and h.pets[1].aulas() == 1, "a terceira aula forma o pet")
	_confere(not Regras.se_estranham(h.pets[0].hospede, _hospede("gato", "territorial")), "formado não se estranha com ninguém")
	h.encerrar_dia()
	_confere(h.resumo.escola == 2 * Regras.VALOR_AULA + Regras.PREMIO_FORMATURA and h.partida.moedas == Regras.MOEDAS_INICIAIS + h.resumo.recebido + h.resumo.escola, "a escola paga à parte")
	_confere(h.partida.clientes["veterano"].aulas == 3 and h.partida.clientes["cao"].aulas == 1, "as aulas vão para o álbum")
	h.free()

	# Cães no parque e gatos na área comum brincam ao mesmo tempo sem brigar.
	h = _hotel()
	_abrir(h, [_hospede("cao"), _hospede("gato")])
	h.guiar(h.jogador, h.pets[0])
	_confere(not h.soltar_na_area(h.jogador, 1), "sem comprar, não há parque")
	h.partida.itens.assign(["terreno", "parque"])
	_confere(h.soltar_na_area(h.jogador, 1), "o parque recebe pets")
	h.guiar(h.jogador, h.pets[1])
	h.soltar_na_area(h.jogador)
	for x in h.pets:
		x.position = Mapa.ENTRADA_AREA[x.area]
	h.avancar(20.0)
	_confere(h.pets.all(func(x: Pet) -> bool: return x.brigas == 0 and Mapa.area_em(x.position) == x.area), "quem brinca em lugares diferentes não se estranha")
	h.free()

	# Do fundo da escola ao hotel, e de volta, só pela passagem da parede leste.
	h = _hotel()
	h.partida.itens.assign(["terreno", "adestramento", "parque"])
	h.partida.funcionarios.assign(["limpeza"])
	_abrir(h, [])
	var pontos := [Vector3(20.6, 0, -6), Vector3(4.6, 0, 6), Vector3(20.5, 0, 6), Vector3(17, 0, -3), Vector3(-9, 0, -3.3), Vector3(16, 0, 1), Vector3(11.4, 0, 3), Vector3(14, 0, -6.4), Mapa.centro_espaco(3)]
	for ponto: Vector3 in pontos:
		var chegou := false
		var furou := false
		for passo in 1200:
			var de := h.equipe[0].position
			chegou = h.equipe[0]._ir(ponto, 0.4, 1.0 / 30.0)
			var ate := h.equipe[0].position
			if (de.x > Mapa.PAREDE_LESTE) != (ate.x > Mapa.PAREDE_LESTE):
				furou = furou or absf(ate.z - Mapa.PASSAGEM_LESTE) > Mapa.VAO_LESTE / 2.0
			if chegou:
				break
		_confere(chegou and not furou, "há caminho até %s (parou em %s)" % [ponto, h.equipe[0].position])
	h.free()
	h = _hotel()
	_abrir(h, [])
	h.jogador.position = Vector3(11, 0, Mapa.PASSAGEM_LESTE)
	h.jogador.comando = Vector2(1, 0)
	h.avancar(2.0)
	_confere(h.jogador.position.x < 12.0, "sem o terreno, a parede leste é fechada")
	h.free()
	await process_frame


## A fazenda: a compra, o caminho até ela, as colheitas do dia e o jogo salvo.
func _testar_fazenda() -> void:
	_confere(Regras.com_pontos(10000000) == "10.000.000" and Regras.com_pontos(999) == "999" and Regras.com_pontos(1000) == "1.000" and Regras.com_pontos(0) == "0", "números grandes ganham pontos")
	_confere(Regras.COLHEITAS.keys() == Fazenda.LUGARES.keys() and Regras.TRABALHOS.keys() == Fazenda.TRABALHOS.keys(), "cada colheita tem o seu lugar")
	var p := Partida.new()
	p.nivel = 20
	p.moedas = 3799
	p.completar_objetivos()
	_confere(not p.comprar_item("fazenda"), "a fazenda precisa do terreno")
	_confere(p.comprar_item("terreno") and not p.comprar_item("fazenda") and p.moedas == 2999, "faltando uma moeda, não dá para comprar")
	p.moedas += 1
	p.nivel = 19
	_confere(not p.comprar_item("fazenda"), "a fazenda só é liberada no nível 20")
	p.nivel = 20
	_confere(p.comprar_item("fazenda") and p.moedas == 0, "a fazenda custa 3.000")
	_confere("fazenda" in Partida.de_dados(JSON.parse_string(JSON.stringify(p.para_dados()))).itens, "a fazenda é salva")
	# Quem já tinha usado o código antes de haver fazenda pode usá-lo de novo.
	var antiga: Dictionary = JSON.parse_string(JSON.stringify(p.para_dados()))
	antiga.itens = ["terreno", "adestramento", "parque"]
	antiga.nivel = 100
	antiga.moedas = 500
	antiga.tudo_liberado = true
	var q := Partida.de_dados(antiga)
	_confere(not "fazenda" in q.itens and q.usar_codigo("hotel") and "fazenda" in q.itens and q.moedas == 500, "jogo salvo antes da fazenda continua valendo, e o código a libera")

	var h := _hotel()
	h.partida.itens.assign(["terreno"])
	_abrir(h, [])
	h.jogador.position = Vector3(20.5, 0, Fazenda.PORTEIRA)
	h.jogador.comando = Vector2(1, 0)
	h.avancar(2.0)
	_confere(h.jogador.position.x < Mapa.LIMITE_LESTE and h.colheitas_prontas() == 0, "sem a fazenda, a cerca do terreno é fechada")
	h.partida.itens.assign(["terreno", "adestramento", "parque", "fazenda"])
	h.mapa.atualizar(h.partida)
	h.avancar(4.0)
	_confere(h.jogador.position.x > 30.0, "a porteira dá na fazenda")
	h.jogador.comando = Vector2.ZERO
	# Do hotel a cada lugar e de volta, pelas passagens, e colhendo.
	h.jogador.position = Vector3(-4, 0, 0)
	var recebia := h.partida.moedas
	for id: String in Fazenda.LUGARES:
		_fazer_na_fazenda(h, id, Fazenda.LUGARES[id])
		_confere(id in h.colhidos and id in h.carga and h.jogador.opcao_cuidar().get("tipo") != id, "%s só uma vez por dia" % id)
	_confere(h.mapa.fazenda._carrinho.visible and h.carga.size() == 11, "a carga vai no carrinho")
	# Sem passar pelo moinho, o trigo não é aceito na distribuição.
	_fazer_na_fazenda(h, "entregar", Fazenda.TRABALHOS.entregar)
	_confere(h.entregues.size() == 10 and h.carga == ["trigo"] and h.impedimento("entregar", h.mapa.fazenda.lugares.entregar, h.jogador) != "", "o trigo em grão não é entregue")
	_fazer_na_fazenda(h, "moer", Fazenda.TRABALHOS.moer)
	_confere(h.carga == ["farinha"] and h.impedimento("moer", h.mapa.fazenda.lugares.moer, h.jogador) != "", "o moinho faz a farinha, uma vez")
	_fazer_na_fazenda(h, "entregar", Fazenda.TRABALHOS.entregar)
	_confere(h.carga.is_empty() and h.entregues.size() == Regras.PRODUTOS.size(), "tudo foi entregue")
	h.avancar(0.1)
	_confere(not h.mapa.fazenda._carrinho.visible, "sem carga, não há carrinho")
	_confere(_andar_ate(h, Vector3(17, 0, -3)) and _andar_ate(h, Vector3(30, 0, 2.5)) and _andar_ate(h, Vector3(-9, 0, -2.5)), "há caminho de volta")
	_confere(h.fase == Hotel.Fase.DIA and h.partida.moedas == recebia, "a entrega é paga no fim do dia")
	h.partida.objetivos.clear()
	h.partida.semente = 7
	h.encerrar_dia()
	_confere(h.resumo.entregues == 11 and h.resumo.sobrou == 0 and h.resumo.fazenda == 500 and h.partida.moedas >= recebia + 500, "a fazenda rende 500 moedas por dia")
	# No dia seguinte tudo recomeça, e o que não é entregue não rende.
	h.preparar()
	h.abrir_hotel()
	_confere(h.colheitas_prontas() == 11 and h.entregues.is_empty(), "no dia seguinte há o que colher de novo")
	h._colher("peixe")
	h._colher("milho")
	h._entregar()
	h._colher("frango")
	h.encerrar_dia()
	_confere(h.resumo.entregues == 2 and h.resumo.sobrou == 1 and h.resumo.fazenda == Regras.PRODUTOS.peixe + Regras.PRODUTOS.milho and h.carga.is_empty(), "só rende o que foi entregue")
	# Os animais não saem dos cercados.
	for i in 3000:
		h.mapa.fazenda.mover(1.0 / 15.0)
	_confere(h.mapa.fazenda._bichos.all(func(b: Dictionary) -> bool: return b.area.grow(0.1).has_point(Vector2(b.no.position.x, b.no.position.z))), "os animais ficam nos cercados")
	h.free()
	await process_frame


## A fábrica: a compra, o caminho, as receitas, o biscoito, o sachê e o jogo salvo.
func _testar_fabrica() -> void:
	_confere(Regras.RECEITAS.keys() == Fabrica.LUGARES.keys(), "cada receita tem a sua máquina")
	var ingredientes := []
	for id: String in Regras.RECEITAS:
		ingredientes.append_array(Regras.RECEITAS[id].usa)
	_confere(ingredientes.all(func(i: String) -> bool: return Regras.PRODUTOS.has(i) and ingredientes.count(i) == 1), "as receitas usam produtos da fazenda, sem disputar nenhum")
	_confere(Regras.PRODUTOS.keys() == Regras.NOME_PRODUTO.keys(), "todo produto tem nome")
	var p := Partida.new()
	p.nivel = 20
	p.moedas = 20000
	p.completar_objetivos()
	_confere(not p.comprar_item("fabrica"), "a fábrica precisa da fazenda")
	_confere(not p.conhece("sache") and p.comprar_item("terreno") and p.comprar_item("fazenda") and p.comprar_item("fabrica") and p.conhece("sache"), "a fábrica traz o sachê ao jogo")
	var caixa := p.moedas
	_confere(not p.comprar_suprimento("sache", 1) and not p.comprar_suprimento("biscoito", 0) and p.moedas == caixa, "sachê e biscoito não se compram")
	p.estoque.sache = 4
	p.estoque.biscoito = 3
	var antiga: Dictionary = JSON.parse_string(JSON.stringify(p.para_dados()))
	var q := Partida.de_dados(antiga)
	_confere(q.estoque.sache == 4 and q.estoque.biscoito == 3 and "fabrica" in q.itens, "o que a fábrica fez é salvo")
	# Um jogo salvo de antes da fábrica, em que o código já tinha sido usado.
	antiga.itens = ["terreno", "fazenda"]
	antiga.estoque.erase("sache")
	antiga.estoque.erase("biscoito")
	antiga.tudo_liberado = true
	q = Partida.de_dados(antiga)
	_confere(q.estoque.sache == 0 and q.estoque.biscoito == 0 and q.moedas == p.moedas, "jogo salvo antes da fábrica continua valendo")
	_confere(q.usar_codigo("hotel") and "fabrica" in q.itens, "o código libera a fábrica")

	var h := _hotel()
	h.partida.itens.assign(["terreno", "fazenda"])
	_abrir(h, [_hospede("cao"), _hospede("gato")])
	h.jogador.position = Vector3(50.0, 0, Fazenda.PORTEIRA)
	h.jogador.comando = Vector2(1, 0)
	h.avancar(3.0)
	_confere(h.jogador.position.x < Fazenda.LIMITE and h.mapa.fazenda._beira.visible and not h.mapa.fabrica.visible, "sem a fábrica, a fazenda termina na cerca")
	h.partida.itens.append("fabrica")
	h.mapa.atualizar(h.partida)
	h.avancar(3.0)
	_confere(h.jogador.position.x > Fabrica.COMECO + 1.0 and h.mapa.fabrica.visible and not h.mapa.fazenda._beira.visible, "comprada, o caminho continua até ela")
	h.jogador.comando = Vector2.ZERO
	var sache: Node3D = h.mapa.fabrica.lugares.fazer_sache
	_confere("carne de boi e peixe" in h.impedimento("fazer_sache", sache, h.jogador), "a máquina diz o que falta")
	h.partida.estoque.racao = 0
	h._colher("trigo")
	h._colher("ovos")
	_confere("moinho" in h.impedimento("fazer_biscoito", h.mapa.fabrica.lugares.fazer_biscoito, h.jogador), "o biscoito precisa da farinha")
	h._moer()
	for id: String in ["milho", "frango", "carne_boi", "peixe", "leite"]:
		h._colher(id)
	_confere(h.carga_da_fabrica(), "a distribuição avisa que há ingredientes no carrinho")
	for id: String in Fabrica.LUGARES:
		_fazer_na_fazenda(h, id, Fabrica.LUGARES[id])
		_confere(id in h.fabricados and h.jogador.opcao_cuidar().get("tipo") != id, "%s só uma vez por dia" % id)
	_confere(h.partida.estoque.racao == 12 and h.partida.estoque.biscoito == 6 and h.partida.estoque.sache == 6, "a produção vai para o estoque")
	_confere(h.carga == ["leite"] and h.usados.size() == 6 and not h.carga_da_fabrica(), "a fábrica gasta só os ingredientes")
	_confere(h.mapa.fabrica._prontos.values().all(func(n: Node3D) -> bool: return n.visible), "os paletes enchem")
	_confere(_andar_ate(h, Vector3(-9, 0, -2.5)), "há caminho de volta da fábrica")

	# O sachê leva ao máximo, uma vez por dia, e não é gasto à toa.
	var pet := h.pets[0]
	h.jogador.position = pet.position
	pet.satisfacao = 3.0
	_confere(h.jogador.opcao_sache() == pet, "o pet perto pode ganhar sachê")
	h.jogador.apertar_sache()
	_confere(pet.satisfacao == 100.0 and h.partida.estoque.sache == 5, "o sachê deixa a felicidade no máximo")
	pet.satisfacao = 40.0
	h.jogador.apertar_sache()
	_confere(pet.satisfacao == 40.0 and h.partida.estoque.sache == 5, "um sachê por pet ao dia")
	pet.ganhou_sache = false
	pet.satisfacao = 100.0
	h.jogador.apertar_sache()
	_confere(h.partida.estoque.sache == 5, "quem está no máximo não gasta sachê")
	# O biscoito vem antes do petisco e agrada mais.
	h.partida.estoque.petisco = 2
	pet.satisfacao = 40.0
	h.jogador.apertar_petisco()
	_confere(pet.satisfacao == 60.0 and h.partida.estoque.biscoito == 5 and h.partida.estoque.petisco == 2, "o biscoito é um petisco melhor")
	h.jogador.apertar_petisco()
	_confere(h.partida.estoque.biscoito == 5 and h.partida.estoque.petisco == 2, "um petisco ou biscoito por pet ao dia")

	h._entregar()
	h.encerrar_dia()
	_confere(h.resumo.fabricados.size() == 3 and h.resumo.fazenda == Regras.PRODUTOS.leite, "o que virou comida não é vendido")
	h.preparar()
	h.abrir_hotel()
	_confere(h.fabricados.is_empty() and h.usados.is_empty() and h.partida.estoque.sache == 5, "no dia seguinte a fábrica recomeça, e o estoque fica")
	h._colher("peixe")
	h._entregar()
	h._colher("carne_boi")
	_confere("distribuição: peixe" in h.impedimento("fazer_sache", sache, h.jogador), "ingrediente vendido só volta amanhã")
	h.free()
	await process_frame


## Anda pelo caminho até a frente do lugar e aperta E.
func _fazer_na_fazenda(h: Hotel, tipo: String, lugar: Vector3) -> void:
	_confere(_andar_ate(h, Vector3(lugar.x, 0, 1.5 if lugar.z < 2.0 else 3.5)), "há caminho até %s (parou em %s)" % [tipo, h.jogador.position])
	_confere(h.jogador.opcao_cuidar().get("tipo") == tipo, "E faz: %s" % tipo)
	h.jogador.apertar_cuidar()
	h.avancar(Regras.DURACAO[tipo] + 0.1)


func _andar_ate(h: Hotel, ponto: Vector3) -> bool:
	for passo in 1500:
		var falta := ponto - h.jogador.position
		if Vector2(falta.x, falta.z).length() < 0.3:
			h.jogador.comando = Vector2.ZERO
			return true
		var mira := Mapa.desvio(h.jogador.position, ponto) - h.jogador.position
		h.jogador.comando = Vector2(mira.x, mira.z).normalized()
		h.avancar(1.0 / 30.0)
	h.jogador.comando = Vector2.ZERO
	return false


## O código que libera tudo, usado em um jogo salvo de antes dele.
func _testar_codigo() -> void:
	var p := Partida.new()
	p.semente = 5
	p.dia = 9
	p.nivel = 4
	p.reputacao = 7
	p.moedas = 33
	p.itens.assign(["tenis"])
	p.divisorias.assign([2])
	p.clientes = {"Thor": {"especie": "cao", "temperamento": "calmo", "especial": "", "pelo": 0, "visitas": 2, "coracoes": 3, "ultimo": 8, "vacinado": 0, "castrado": 0, "aulas": 0}}
	p.completar_objetivos()
	var antiga: Dictionary = JSON.parse_string(JSON.stringify(p.para_dados()))
	antiga.erase("tudo_liberado")
	p = Partida.de_dados(antiga)
	_confere(not p.tudo_liberado and p.nivel == 4 and p.enfeites().is_empty(), "jogo salvo antes do código continua valendo")
	var antes := JSON.stringify(p.para_dados())
	_confere(not p.usar_codigo("") and not p.usar_codigo("hotel1") and JSON.stringify(p.para_dados()) == antes, "código errado não muda nada")
	_confere(p.usar_codigo(" Hotel "), "o código aceita maiúsculas e espaços em volta")
	_confere(p.nivel == 100 and p.moedas == 33 and p.dia == 9 and p.clientes.Thor.coracoes == 3, "o código leva ao nível 100 sem mexer em moedas, dia e clientes")
	_confere(p.itens.size() == Regras.ITENS.size() and p.espacos == 12 and p.comedouros.size() == 12 and p.divisorias.size() == 10 and not 7 in p.divisorias, "o código libera tudo, sem repetir o que já havia")
	_confere(p.enfeites().size() == Regras.PREMIOS_ALBUM.size() and Regras.FUNCIONARIOS.keys().all(p.pode_contratar), "enfeites e funcionários liberados")
	var precisa := p.necessidade()
	_confere(precisa.keys().all(func(t: String) -> bool: return p.estoque[t] >= precisa[t]), "há suprimentos para o dia")
	_confere(JSON.stringify(Partida.de_dados(JSON.parse_string(JSON.stringify(p.para_dados()))).para_dados()) == JSON.stringify(p.para_dados()), "o que o código liberou é salvo")
	_confere(Objetivos.criar("refeicoes", p).meta == 64, "as metas param de crescer no nível 30")
	p.nivel = 120
	p.usar_codigo("hotel")
	_confere(p.nivel == 120, "o código não baixa o nível")
	p.nivel = 100
	var r := _jogar(5, false, 3, 0.0, p)
	print("3 dias com o código: ", r)
	_confere(r.dias == 3 and r.satisfacao.min() >= 60, "dá para jogar com tudo liberado")
	await process_frame


## A máquina de carinho: comprada no nível 6, afaga um pet por vez, como o jogador faria.
func _testar_maquina_de_carinho() -> void:
	var p := Partida.new()
	p.nivel = 5
	p.moedas = 1000
	_confere(not p.comprar_item("carinho") and p.moedas == 1000, "a máquina de carinho espera o nível 6")
	p.nivel = 6
	_confere(p.comprar_item("carinho") and p.moedas == 1000 - Regras.ITENS.carinho.preco, "o nível 6 libera a máquina de carinho")
	_confere("carinho" in Partida.de_dados(JSON.parse_string(JSON.stringify(p.para_dados()))).itens, "a máquina de carinho fica salva")

	# Um jogo salvo com a máquina de carrinho, que saiu do jogo.
	var antiga: Dictionary = JSON.parse_string(JSON.stringify(p.para_dados()))
	antiga.itens = ["tenis", "carrinho", "tunel"]
	p = Partida.de_dados(antiga)
	_confere(p.itens == ["tenis", "carinho", "tunel"] and p.moedas == 750, "quem tinha a máquina de carrinho fica com a de carinho")
	antiga.itens = ["carinho", "carrinho"]
	_confere(Partida.de_dados(antiga).itens == ["carinho"], "a troca não repete a máquina")
	_confere(p.itens.all(func(id: String) -> bool: return Regras.ITENS.has(id)), "todo item salvo existe na loja")

	for especie: String in Regras.NOME_ESPECIE:
		var h := _na_area([_brincalhao(especie), _brincalhao(especie)], ["carinho"])
		var a := h.pets[0]
		var b := h.pets[1]
		h.partida.objetivos = [{"tipo": "carinhos", "meta": 9, "feito": 0, "moedas": 0, "reputacao": 0}]
		h.avancar(0.1)
		_confere(a.na_maquina and not b.na_maquina, "só um pet por vez usa a máquina (%s)" % especie)
		h.avancar(2.5)
		_confere(a.na_almofada and a.carinhos == 0, "o pet chega à almofada (%s)" % especie)
		h.avancar(3 * Regras.TEMPO_MAQUINA)
		_confere(a.carinhos == 3 and h.partida.objetivos[0].feito == 3 and is_equal_approx(a.satisfacao, b.satisfacao + 3 * Regras.GANHO.carinho), "a máquina dá 3 carinhos, e cada um vale como o do jogador (%s)" % especie)
		_confere(not a.na_maquina and b.na_maquina, "depois é a vez do outro (%s)" % especie)
		h.avancar(1.0)
		_confere(a.position.y < 0.05, "o pet volta ao chão (%s)" % especie)
		h.avancar(Regras.TEMPO_BRINCAR - 6.0)
		_confere(not a.pendente("brincar") and not b.pendente("brincar") and b.carinhos == 3, "a máquina não atrasa a brincadeira (%s)" % especie)
		h.avancar(60.0)
		_confere(a.carinhos == Regras.CARINHOS_POR_DIA and b.carinhos == Regras.CARINHOS_POR_DIA and h.maquina_livre(), "a máquina respeita o limite do dia (%s)" % especie)
		h.free()

	# Com o túnel, ainda dá tempo de ganhar os carinhos perto do fim da brincadeira.
	var h := _na_area([_brincalhao("cao")], ["carinho", "tunel"])
	h.pets[0].position = Vector3(4.8, 0, 1.8)
	h.avancar(6.5)
	_confere(h.pets[0].carinhos == 3, "com o túnel, o pet ainda ganha os 3 carinhos")
	h.free()

	# Quem sai pela guia libera a máquina, e quem já ganhou carinho do jogador só recebe os que faltam.
	h = _na_area([_brincalhao("cao")], ["carinho"])
	h.avancar(2.5)
	h.guiar(h.jogador, h.pets[0])
	h.avancar(0.1)
	_confere(h.maquina_livre() and h.pets[0].position.y == 0.0 and h.pets[0].carinhos == 0, "a guia tira o pet da máquina")
	h.soltar_na_area(h.jogador)
	h.avancar(0.1)
	h.concluir_cuidado("carinho", h.pets[0], h.jogador)
	h.avancar(8.0)
	_confere(h.maquina_livre() and h.pets[0].carinhos == 3, "a máquina completa os 3 carinhos do dia sem esperar a pausa")
	h.free()

	h = _na_area([_brincalhao("cao"), _brincalhao("gato")], ["carinho"])
	h.avancar(0.1)
	_confere(h.pets[0].rival != null and h.maquina_livre(), "quem se estranha não usa a máquina")
	h.free()

	h = _na_area([_brincalhao("cao")], [])
	h.avancar(8.0)
	_confere(not h.pets[0].na_maquina and h.pets[0].carinhos == 0, "sem comprar, não há máquina de carinho")
	h.free()

	# Ninguém atravessa a máquina, e dá para chegar perto de quem está nela.
	h = _na_area([], ["carinho"])
	_confere(h.mapa.corrigir(Mapa.MAQUINA, Pessoa.RAIO).distance_to(Mapa.MAQUINA) < Jogador.ALCANCE_PET, "o jogador alcança a máquina")
	_confere(_andar_ate(h, Vector3(7.5, 0, 5.4)) and _andar_ate(h, Vector3(11.0, 0, 5.4)), "dá para passar na frente da máquina")
	h.free()
	await process_frame


## O aspirador robô: comprado no nível 5, limpa sozinho o chão e os banheiros, sem salário.
func _testar_aspirador() -> void:
	# Um jogo salvo de antes do aspirador, já depois do nível dele.
	var antiga: Dictionary = JSON.parse_string(JSON.stringify(Partida.new().para_dados()))
	antiga.nivel = 7
	antiga.moedas = 1000
	antiga.itens = ["tenis", "caminhas", "carrinho"]
	var p := Partida.de_dados(antiga)
	_confere(p.itens == ["tenis", "caminhas", "carinho"] and p.moedas == 1000, "jogo salvo antes do aspirador continua valendo")
	p.nivel = 4
	_confere(not p.comprar_item("aspirador") and p.moedas == 1000, "o aspirador espera o nível 5")
	p.nivel = 5
	_confere(p.comprar_item("aspirador") and p.moedas == 1000 - Regras.ITENS.aspirador.preco, "o nível 5 libera o aspirador")
	_confere("aspirador" in Partida.de_dados(JSON.parse_string(JSON.stringify(p.para_dados()))).itens, "o aspirador fica salvo")

	# Limpa o banheiro do pet e o chão, conta nos objetivos e volta à base.
	var h := _com_sujeira([])
	h.avancar(40)
	_confere(h.sujeiras.size() == 2 and h.aspirador.position == Mapa.BASE_ASPIRADOR, "sem comprar, ninguém limpa")
	h.free()
	h = _com_sujeira(["aspirador"])
	h.partida.objetivos.assign([{"tipo": "limpezas", "meta": 9, "feito": 0, "moedas": 1, "reputacao": 1}])
	var moedas := h.partida.moedas
	h.avancar(40)
	_confere(h.sujeiras.is_empty(), "o aspirador limpa o banheiro e o chão")
	_confere(h.partida.objetivos[0].feito == 2 and h.partida.moedas == moedas, "a limpeza do aspirador conta nos objetivos e não custa nada")
	h.avancar(20)
	_confere(h.aspirador.position.distance_to(Mapa.BASE_ASPIRADOR) < 0.1, "sem sujeira, o aspirador volta à base")
	h.partida.funcionarios.clear()
	h.encerrar_dia()
	_confere(h.resumo.salarios == 0, "o aspirador não cobra salário")
	h.free()

	# O jogador pode limpar antes, e o auxiliar não repete o que o aspirador já está limpando.
	h = _com_sujeira(["aspirador"])
	for i in 300:
		if h.aspirador.resta <= 0.0:
			h.avancar(0.1)
	var limpa := h.aspirador.alvo
	h.partida.funcionarios.append("limpeza")
	var f := Funcionario.new()
	f.funcao = "limpeza"
	f.hotel = h
	h.add_child(f)
	h.equipe.append(f)
	h.avancar(0.1)
	_confere(f.alvo != null and f.alvo != limpa, "o auxiliar vai a outra sujeira")
	h.concluir_cuidado("limpar", limpa, h.jogador)
	h.avancar(0.1)
	_confere(h.aspirador.alvo == null and h.aspirador.resta == 0.0, "se alguém limpa antes, o aspirador larga")
	h.preparar()
	_confere(h.aspirador.position == Mapa.BASE_ASPIRADOR, "o dia seguinte começa com o aspirador na base")
	h.free()

	# Com tudo comprado, ele alcança a sujeira em qualquer canto em que um pet anda.
	h = _hotel()
	h.partida.usar_codigo(Regras.CODIGO)
	_abrir(h, [])
	var pontos: Array[Vector3] = []
	for i in h.partida.espacos:
		pontos.append(Mapa.ponto_do_espaco(i, Vector3(0, 0, -1.1)))
		pontos.append(Mapa.centro_espaco(i) + Vector3(1, 0, 3.0))
	for area in Mapa.AREAS:
		for x in [area.position.x, area.get_center().x, area.end.x]:
			for z in [area.position.y, area.get_center().y, area.end.y]:
				pontos.append(Vector3(x, 0, z))
	pontos.append_array([Vector3(9.0, 0, 6.9), Mapa.PORTA, Vector3(-11.6, 0, 3), Vector3(-11, 0, -2), Vector3(17, 0, -3), Vector3(20.8, 0, -6), Vector3(0, 0, 4)])
	for ponto in pontos:
		var s := Node3D.new()
		s.position = h.mapa.corrigir(ponto, 0.3)
		h.add_child(s)
		h.sujeiras.append(s)
		var tempo := 0.0
		while not h.sujeiras.is_empty() and tempo < 60.0:
			h._passo(1.0 / 30.0)
			h.relogio = 0.0
			tempo += 1.0 / 30.0
		_confere(h.sujeiras.is_empty(), "o aspirador chega a %s (parou em %s)" % [ponto, h.aspirador.position])
		h.sujeiras.clear()
	for ponto: Vector3 in [Vector3(11, 0, 6.6), Vector3(0.8, 0, 6), Vector3(-2.7, 0, 5.5), Vector3(18, 0, 3), Vector3(-20, 0, -5)]:
		h.aspirador.position = h.mapa.corrigir(ponto, 0.3)
		for i in 1000:
			h._passo(1.0 / 30.0)
			h.relogio = 0.0
		_confere(h.aspirador.position.distance_to(Mapa.BASE_ASPIRADOR) < 0.1, "o aspirador volta à base de %s (parou em %s)" % [ponto, h.aspirador.position])
	h.free()
	await process_frame


## Um cão no espaço 0, com o banheiro sujo e uma sujeira no chão da recepção.
func _testar_temperatura() -> void:
	_confere(Regras.previsao(7, 1) == Regras.FORA_NO_PRIMEIRO_DIA, "o primeiro dia é ameno")
	for semente in 20:
		for dia in range(1, 30):
			var graus := Regras.previsao(semente, dia)
			_confere(graus == Regras.previsao(semente, dia), "a previsão não muda ao recarregar")
			# No pior momento de cada dia, o ar ainda precisa vencer a temperatura de fora.
			for lado: int in [-1, 1]:
				var limite := Regras.CONFORTO_ATE if lado < 0 else Regras.CONFORTO_DE
				_confere((Regras.temperatura_dentro(limite, graus, lado, 1.0) - limite) * lado > 0.0, "o ar dá conta de %d graus" % graus)

	var h := _hotel()
	h.partida.dia = _dia_de("sol", 7)
	_abrir(h, [_hospede("cao"), _hospede("cao")])
	for p in h.pets:
		p.hospede.pedidos.clear()
	var avisos: Array[String] = []
	h.aviso.connect(func(texto: String) -> void: avisos.append(texto))
	var antes := h.pets[0].satisfacao
	h.avancar(20)
	_confere(h.temperatura > Regras.TEMPERATURA_INICIAL and h.pets[0].satisfacao == antes, "o hotel esquenta, mas no conforto ninguém perde nada")
	h.avancar(100)
	_confere(Regras.graus_de_incomodo(h.temperatura) > 0.0 and h.pets[0].satisfacao < antes, "o calor incomoda os pets")
	_confere(avisos.filter(func(t: String) -> bool: return "1 para esfriar" in t).size() == 1, "um só aviso, com a tecla certa")
	h.pets[1].lugar = Pet.Lugar.AREA
	h.pets[1].area = 1
	_confere(h.incomodo_da_temperatura(h.pets[1]) == 0.0 and h.incomodo_da_temperatura(h.pets[0]) > 0.0, "no parque, ao ar livre, a temperatura do hotel não conta")
	h.pets[1].area = 0
	h.pets[1].lugar = Pet.Lugar.ESPACO

	var tecla := InputEventKey.new()
	tecla.physical_keycode = KEY_1
	tecla.pressed = true
	h._unhandled_input(tecla)
	_confere(h.ar == -1, "a tecla 1 liga o ar frio")
	h.avancar(40)
	_confere(Regras.graus_de_incomodo(h.temperatura) == 0.0, "o ar frio traz o conforto de volta")
	antes = h.pets[0].satisfacao
	h.avancar(5)
	_confere(h.pets[0].satisfacao == antes, "de volta ao conforto, a satisfação para de cair")
	h.avancar(120)
	_confere(Regras.graus_de_incomodo(h.temperatura) < 0.0, "esquecido ligado, o ar passa do ponto")
	_confere(avisos.any(func(t: String) -> bool: return "2 para desligar" in t), "e o aviso manda desligar")
	h.encerrar_dia()
	h.ligar_ar(1)
	_confere(h.ar == -1, "fora do dia, o ar não muda")
	h.preparar()
	_confere(h.ar == 0, "o ar desliga de um dia para o outro")
	h.abrir_hotel()
	_confere(h.temperatura == Regras.TEMPERATURA_INICIAL, "e o dia começa agradável")
	h.free()

	# Um dia frio pede o ar quente, também no hotel com tudo liberado pelo código.
	h = _hotel()
	h.partida.usar_codigo("hotel")
	h.partida.dia = _dia_de("chuva", 7)
	h.preparar()
	h.abrir_hotel()
	h.avancar(120)
	_confere(Regras.graus_de_incomodo(h.temperatura) < 0.0, "com o código, a temperatura continua a ser do jogador")
	h.ligar_ar(1)
	h.avancar(60)
	_confere(Regras.graus_de_incomodo(h.temperatura) == 0.0, "o ar quente resolve o frio")
	h.free()
	await process_frame


## O táxi: comprado no nível 4, busca os pets pela rota que o jogador traça.
func _testar_taxi() -> void:
	var p := Partida.new()
	p.semente = 7
	p.dia = 6
	p.espacos = 6
	p.moedas = 1000
	p.nivel = 3
	_confere(p.rota() == null and not p.comprar_item("taxi"), "o táxi vem no nível 4")
	p.nivel = 4
	_confere(p.comprar_item("taxi") and p.moedas == 700 and p.rota().quantos() == 0, "sem traçar, a rota fica vazia")

	for semente in range(1, 30):
		var r := Rota.criar(semente, 9, Regras.NOMES.slice(0, 12))
		var lugares := {}
		for nome in r.casas:
			lugares[r.casas[nome]] = true
		_confere(lugares.size() == 12 and not lugares.has(Regras.HOTEL_NA_CIDADE) and r.transito.size() == Regras.RUAS_COM_TRANSITO, "cada pet tem a sua casa na cidade")
		_confere(str(r.casas) == str(Rota.criar(semente, 10, Regras.NOMES.slice(0, 12)).casas), "os pets não mudam de casa de um dia para o outro")
		# Mesmo com trânsito, dá para buscar quem mora mais longe.
		_confere(r.casas.values().all(func(c: Vector2i) -> bool: return r.impedimento(c) == ""), "o tanque chega a qualquer casa")

	# Uma cidade montada à mão, para conferir as contas.
	var rota := Rota.new()
	rota.casas = {"A": Vector2i(8, 4), "B": Vector2i(6, 4), "C": Vector2i(4, 2), "D": Vector2i(2, 4), "E": Vector2i(1, 4)}
	_confere(rota.seguir(Vector2i(8, 4)) and rota.passageiros() == [{"nome": "A", "passeio": 4, "contente": true}], "quem mora no caminho não embarca sem ser escolhido")
	_confere(rota.minutos() == 8 and rota.ganho() == 12, "a corrida paga 20 por pet, menos a gasolina da ida e da volta")
	rota.transito = {Vector4i(4, 4, 5, 4): true}
	_confere(rota.minutos() == 12 and rota.passageiros()[0].passeio == 6, "o trânsito atrasa a ida e a volta")
	rota.limpar()
	_confere(rota.seguir(Vector2i(4, 3)) and rota.seguir(Vector2i(6, 3)) and rota.seguir(Vector2i(6, 4)) and rota.minutos() == 8 and rota.quantos() == 1, "as esquinas servem para escolher as ruas")
	rota.desfazer()
	_confere(rota.quantos() == 0 and rota.ida()[-1] == Vector2i(6, 3) and rota.ganho() == 0, "desfazer volta um passo")
	rota.limpar()
	rota.transito = {}
	for nome in ["B", "A", "C", "D"]:
		rota.seguir(rota.casas[nome])
	_confere(rota.quantos() == 4 and not rota.passageiros()[0].contente and rota.passageiros()[3].contente, "quem dá a volta toda chega cansado")
	_confere(rota.impedimento(rota.casas.E) == "O táxi está cheio" and not rota.seguir(rota.casas.E), "cabem 4 pets")
	rota.limpar()
	for i in 20:
		rota.seguir(Vector2i(0, 0) if i % 2 == 0 else Vector2i(8, 0))
	_confere(rota.minutos() <= Regras.TANQUE_TAXI and rota.impedimento(Vector2i(8, 0)) != "", "a rota não passa do tanque")

	# Comprar um espaço depois de traçar traz mais gente e não apaga a rota.
	p.espacos = 5
	var primeiro: String = p.rota().casas.keys()[0]
	p.rota().seguir(p.rota().casas[primeiro])
	p.espacos = 6
	_confere(p.rota().casas.size() == p.hospedes().size() and p.rota().quantos() == 1, "a rota continua depois de uma compra")
	_confere(not p.para_dados().has("rota"), "a rota do dia não vai para o jogo salvo")
	p.dia = 7
	_confere(p.rota().quantos() == 0, "cada dia tem uma rota nova")
	p.dia = 6

	var h := _hotel()
	h.partida = p
	h.preparar()
	p.rota().limpar()
	p.rota().seguir(p.rota().casas[primeiro])
	var contente: bool = p.rota().passageiros()[0].contente
	var ganho := p.rota().ganho()
	var minutos := p.rota().minutos()
	h.abrir_hotel()
	_confere(h.taxi.a_bordo.size() == 1 and h._chegadas.size() == 5, "quem vem de táxi não vem com o tutor")
	h._chegadas.clear()
	_confere(not h.pode_encerrar(), "o dia não acaba com um pet no táxi")
	h.avancar(minutos * Regras.SEGUNDOS_POR_MINUTO - 1.0)
	_confere(h.pets.is_empty(), "o táxi demora o tempo da rota")
	h.avancar(1.5)
	_confere(h.pets.size() == 1 and h.pets[0].hospede.nome == primeiro and h.taxi.position == Taxi.VAGA, "o pet desce do táxi na vaga")
	_confere(absf(h.pets[0].satisfacao - Regras.SATISFACAO_INICIAL - (Regras.GANHO_PASSEIO if contente else -Regras.PERDA_PASSEIO)) < 0.5, "o passeio muda o humor")
	h.avancar(6)
	_confere(h.pets[0].position.distance_to(h.pets[0].vaga) < 0.1, "o pet entra e vai para o seu lugar na recepção")
	var antes := p.moedas
	h.encerrar_dia()
	var premios := 0
	for o in h.resumo.cumpridos:
		premios += o.moedas
	_confere(h.resumo.taxi == ganho and h.resumo.de_taxi == 1 and p.moedas == antes + h.resumo.recebido + ganho + premios, "a corrida entra no caixa")
	h.free()

	# Com a casa cheia e o táxi cheio, todos chegam, cada um no seu lugar.
	h = _hotel()
	p = h.partida
	p.dia = 30
	p.espacos = 12
	p.itens.assign(["ala", "taxi"])
	h.preparar()
	var robo: Node = load("res://testes/robo.gd").new(h)
	robo.tracar_rota()
	_confere(p.rota().quantos() == Regras.LUGARES_TAXI, "dá para encher o táxi")
	h.abrir_hotel()
	h.avancar(130)
	var vagas := {}
	for q in h.pets:
		vagas[q.vaga] = true
	_confere(h.pets.size() == 12 and vagas.size() == 12 and h._chegadas.is_empty() and h.taxi.a_bordo.is_empty(), "todos chegam, uns de táxi e outros com o tutor")
	robo.free()
	h.free()

	# Um jogo salvo de antes do táxi.
	p = Partida.de_dados({"versao": 2, "semente": 9, "dia": 12, "moedas": 777, "estoque": {"racao": 3}, "espacos": 5, "divisorias": [],
		"comedouros": [], "itens": ["tenis"], "funcionarios": [], "nivel": 9, "reputacao": 1})
	_confere(p.rota() == null and p.comprar_item("taxi") and Partida.de_dados(JSON.parse_string(JSON.stringify(p.para_dados()))).rota() != null, "jogo salvo antes do táxi continua valendo e pode comprá-lo")
	await process_frame


func _com_sujeira(itens: Array) -> Hotel:
	var h := _hotel()
	h.partida.itens.assign(itens)
	var hospede := _hospede("cao")
	hospede.pedidos.clear()
	_abrir(h, [hospede])
	h._usar_banheiro(h.pets[0])
	h._sujar(h.pets[0])
	h.sujeiras[1].position = Vector3(-8, 0, 2)
	return h


func _brincalhao(especie: String) -> Dictionary:
	var h := _hospede(especie)
	h.pedidos.assign([{"tipo": "brincar", "hora": 0.0, "estado": "pendente", "espera": 0.0}])
	return h


## Um dia com os hóspedes dados já soltos na área comum.
func _na_area(hospedes: Array[Dictionary], itens: Array) -> Hotel:
	var h := _hotel()
	h.partida.itens.assign(itens)
	_abrir(h, hospedes)
	for p in h.pets:
		h.guiar(h.jogador, p)
		p.position = Vector3(6.5, 0, 3.5)
		h.soltar_na_area(h.jogador)
	return h


## A ala oeste, com mais quatro espaços.
func _testar_ala() -> void:
	# Um jogo salvo antes da ala, com o prédio cheio.
	var p := Partida.new()
	p.semente = 5
	p.dia = 20
	p.espacos = 8
	p.nivel = 7
	p.moedas = 5000
	p.divisorias.assign([6])
	p.comedouros.assign([7])
	p.completar_objetivos()
	var antiga: Dictionary = JSON.parse_string(JSON.stringify(p.para_dados()))
	p = Partida.de_dados(antiga)
	_confere(p.espacos == 8 and p.itens.is_empty() and p.divisorias == [6] and p.comedouros == [7], "jogo salvo antes da ala continua valendo")
	_confere(p.quantos_hospedes() == 8 and not p.comprar_espaco(), "sem a ala, o prédio para em 8 espaços")
	p.espacos = 7
	_confere(not p.comprar_item("ala"), "a ala só vem com o prédio cheio")
	p.espacos = 8
	_confere(p.comprar_item("ala") and p.quantos_hospedes() == 8, "a ala abre lugar, mas cada espaço é comprado")
	for i in 4:
		_confere(p.comprar_espaco(), "a ala recebe o espaço %d" % (9 + i))
	_confere(not p.comprar_espaco() and p.espacos == 12 and p.quantos_hospedes() == 12, "com a ala, cabem 12 pets")
	_confere(not p.comprar_divisoria(7) and p.comprar_divisoria(8) and p.comprar_comedouro(11), "a parede já separa os espaços 8 e 9")
	_confere(JSON.stringify(Partida.de_dados(JSON.parse_string(JSON.stringify(p.para_dados()))).para_dados()) == JSON.stringify(p.para_dados()), "a ala é salva")
	for dia in range(20, 60):
		p.dia = dia
		var nomes := {}
		for h in p.hospedes():
			nomes[h.nome] = true
		_confere(nomes.size() == 12, "12 pets diferentes no dia %d" % dia)
	_confere(Regras.intervalo_chegada(8) == Regras.INTERVALO_CHEGADA and Regras.intervalo_chegada(12) * 11 <= Regras.ULTIMA_CHEGADA + 0.01, "com 12 pets, o último não chega mais tarde")
	for i in Regras.ESPACOS_MAXIMO:
		_confere(Mapa.espaco_em(Mapa.centro_espaco(i)) == i and Mapa.espaco_em(Mapa.centro_espaco(i) + Vector3(1.4, 0, 2.6)) == i, "o espaço %d está onde deveria" % (i + 1))

	var h := _hotel()
	h.partida.itens.assign(["ala", "terreno"])
	h.partida.espacos = 12
	_abrir(h, [_hospede("cao"), _hospede("gato"), _hospede("gato").merged({"nome": "outro"}, true)])
	for i in 3:
		h.guiar(h.jogador, h.pets[i])
		h.deixar_no_espaco(h.jogador, [7, 8, 0][i])
	_confere(not h.vizinho_incomoda(h.pets[0]) and not h.vizinho_incomoda(h.pets[1]), "os espaços 8 e 9 não são vizinhos")
	h.guiar(h.jogador, h.pets[0])
	h.deixar_no_espaco(h.jogador, 9)
	_confere(h.vizinho_incomoda(h.pets[1]), "na ala, os vizinhos também incomodam")
	h.partida.divisorias.append(8)
	_confere(not h.vizinho_incomoda(h.pets[1]), "a divisória funciona na ala")
	h.partida.funcionarios.assign(["limpeza"])
	h.partida.hospedados.clear()
	_abrir(h, [_hospede("cao")])

	# Do fundo da ala ao resto do hotel, com um pet na guia, só pela passagem da parede oeste.
	var quem := h.equipe[0]
	h.guiar(quem, h.pets[0])
	for ponto: Vector3 in [Mapa.centro_espaco(11), Vector3(20.5, 0, 6), Vector3(-23.8, 0, -1.4), Mapa.PONTO_BANHO, Mapa.centro_espaco(8), Mapa.centro_espaco(0), Mapa.centro_espaco(10), Vector3(-11, 0, 4.5), Vector3(-13, 0, -1.4), Vector3(4.6, 0, 6)]:
		var chegou := false
		var furou := false
		for passo in 1800:
			var antes: Array[Vector3] = [quem.position, h.pets[0].position]
			chegou = quem._ir(ponto, 0.4, 1.0 / 30.0)
			h.pets[0].mover(1.0 / 30.0)
			var depois: Array[Vector3] = [quem.position, h.pets[0].position]
			for i in 2:
				if (antes[i].x > Mapa.PAREDE_OESTE) != (depois[i].x > Mapa.PAREDE_OESTE):
					furou = furou or absf(depois[i].z - Mapa.PASSAGEM_OESTE) > Mapa.VAO_OESTE / 2.0
			if chegou:
				break
		_confere(chegou and not furou, "há caminho pela ala até %s (parou em %s)" % [ponto, quem.position])
	h.free()

	# Um dia cheio cabe no relógio e, à noite, a ronda passa pelos dois lados.
	h = _hotel()
	h.partida = Partida.de_dados(JSON.parse_string(JSON.stringify(p.para_dados())))
	h.preparar()
	h.abrir_hotel()
	h.avancar(120.0)
	_confere(h.pets.size() == 12 and h.pets.all(func(q: Pet) -> bool: return q.hospede.pedidos.all(func(d: Dictionary) -> bool: return d.hora + 1.0 + Regras.ULTIMA_CHEGADA < Regras.DURACAO_DIA)), "os 12 pets chegam a tempo")
	h.partida.hospedados.clear()
	h.partida.hospedar(_hospede("cao"), 11, 80.0)
	h.partida.hospedar(_hospede("gato"), 2, 80.0)
	h.resumo = {"dia": h.partida.dia}
	h.anoitecer()
	_confere(Mapa.espaco_em(Vector3(h.jogador.position.x, 0, -5)) == 11, "a ronda começa na ala")
	var viu := {}
	for passo in 40:
		h.passar_noite(1.0)
		viu[Mapa.espaco_em(Vector3(h.jogador.position.x, 0, -5))] = true
	_confere(viu.has(11) and viu.has(2), "a ronda atravessa a passagem")
	h.free()
	h = _hotel()
	_abrir(h, [])
	h.jogador.position = Vector3(-11, 0, Mapa.PASSAGEM_OESTE)
	h.jogador.comando = Vector2(-1, 0)
	h.avancar(2.0)
	_confere(h.jogador.position.x > -12.0, "sem a ala, a parede oeste é fechada")
	h.free()
	await process_frame


func _testar_especies_novas() -> void:
	# Um jogo salvo antes dos pássaros e hamsters, com o álbum de cães e gatos completo.
	var p := Partida.new()
	p.semente = 5
	p.dia = 30
	p.espacos = 8
	p.nivel = 12
	p.moedas = 5000
	for nome: String in Regras.NOMES:
		p.anotar_visita(_hospede("cao").merged({"nome": nome}, true), 1)
	var antiga := p.para_dados().duplicate(true)
	antiga.estoque.erase("sementes")
	p = Partida.de_dados(JSON.parse_string(JSON.stringify(antiga)))
	_confere(p.estoque.sementes == 0 and p.clientes.size() == Regras.NOMES.size() and p.moedas == antiga.moedas, "jogo salvo antes dos pássaros continua valendo")
	var antes := p.hospedes()
	_confere(antes.all(func(h: Dictionary) -> bool: return h.especie in ["cao", "gato"]), "sem a compra só chegam cães e gatos")
	_confere(not p.comprar_suprimento("sementes", 1), "sementes só se vendem depois da compra")
	_confere(p.comprar_item("viveiro") and p.comprar_item("toca") and p.comprar_suprimento("sementes", 1), "o nível libera o viveiro e a toca")
	var depois := p.hospedes()
	for especie in Regras.ESPECIES_NOVAS:
		_confere(depois.any(func(h: Dictionary) -> bool: return h.especie == especie), "o primeiro %s vem logo depois da compra" % especie)
	for i in depois.size():
		_confere(depois[i].especie in Regras.ESPECIES_NOVAS or str(depois[i]) == str(antes[i]), "a compra não muda os cães e gatos do dia")

	var vindas := {"passaro": 0, "hamster": 0}
	for dia in range(30, 70):
		p.dia = dia
		var hoje := p.hospedes()
		_confere(str(hoje) == str(p.hospedes()), "pássaros e hamsters não mudam ao recarregar")
		var nomes := {}
		var banhos := 0
		for h in hoje:
			nomes[h.nome] = true
			banhos += int(Regras.pede(h, "banho"))
			_confere((h.especial == "remedio") == Regras.pede(h, "remedio"), "só pede remédio quem precisa, em todas as espécies")
			if h.especie in vindas:
				vindas[h.especie] += 1
				_confere(h.especie != "hamster" or not Regras.pede(h, "banho"), "hamster não pede banho")
				var c: Dictionary = p.clientes.get(h.nome, h)
				_confere(c.especie == h.especie and c.pelo == h.pelo and c.temperamento == h.temperamento, "o pequeno que volta é o mesmo")
		_confere(nomes.size() == hoje.size() and p.necessidade().xampu == banhos, "nomes e xampu do dia batem")
		for h in hoje:
			p.anotar_visita(h, 1)
	_confere(vindas.values().all(func(n: int) -> bool: return n > 15 and n <= 80), "as espécies novas aparecem com frequência (%s)" % vindas)
	_confere(p.clientes.keys().all(func(n: String) -> bool: return n in Regras.nomes_do_album(p.itens)), "todos cabem no álbum")
	_confere(JSON.stringify(Partida.de_dados(JSON.parse_string(JSON.stringify(p.para_dados()))).para_dados()) == JSON.stringify(p.para_dados()), "os pequenos são salvos")

	_confere(not Regras.se_estranham(_hospede("passaro"), _hospede("hamster")), "pássaro e hamster convivem")
	_confere(Regras.se_estranham(_hospede("passaro"), _hospede("gato")) and Regras.se_estranham(_hospede("hamster"), _hospede("cao")), "pequenos se estranham com cães e gatos")

	var h := _hotel()
	_abrir(h, [_hospede("passaro"), _hospede("hamster"), _hospede("gato")])
	h.jogador.position = Vector3(0, 0, 2)
	for q in h.pets:
		q.hospede.pedidos.clear()
	h.avancar(8)
	_confere(is_equal_approx(h.pets[0]._corpo.position.y, Mapa.POLEIRO) and not h.pets[1]._bola.visible, "o pássaro fica no poleiro e o hamster sai da bolinha")
	for i in 3:
		var especie: String = h.pets[i].hospede.especie
		_confere(h.mapa._banheiros[i].keys().all(func(e: String) -> bool: return h.mapa._banheiros[i][e].visible == (e == especie)), "banheiro próprio: " + especie)
		var mobilia := "cama" if especie == "gato" else especie
		_confere(h.mapa._mobilias[i].keys().all(func(e: String) -> bool: return h.mapa._mobilias[i][e].visible == (e == mobilia)), "espaço próprio: " + especie)
	_confere(not h.vizinho_incomoda(h.pets[0]) and h.vizinho_incomoda(h.pets[1]), "só o vizinho gato incomoda o hamster")
	h.pets[0].hospede.pedidos.append(Regras._pedido("comida", 0.0))
	h.avancar(0.1)
	h.partida.estoque.racao = 5
	_confere(h.impedimento("comida", h.pets[0], h.jogador) == "Acabaram as sementes", "pássaro não come ração")
	h.partida.estoque.sementes = 1
	h.concluir_cuidado("comida", h.pets[0], h.jogador)
	_confere(h.partida.estoque.sementes == 0 and h.partida.estoque.racao == 5, "pássaro come sementes")
	h.pets[0]._sujeiras = [0.0]
	h.avancar(12)
	_confere(h.sujeira_no_banheiro(0) != null, "o pássaro usa a bandeja")
	h.guiar(h.jogador, h.pets[1])
	h.avancar(4)
	_confere(h.pets[1]._bola.visible, "fora do espaço o hamster anda na bolinha")
	h.free()
	await process_frame


func _testar_desafios() -> void:
	for semente in 20:
		var vistos := {}
		for dia in range(12, 17):
			vistos[Regras.desafio(semente, dia)] = true
		_confere(vistos.size() == Regras.DESAFIOS.size(), "cinco dias passam pelos cinco desafios")

	for tipo in Regras.DESAFIOS:
		for cumprir in [true, false]:
			var h := _hotel()
			h.partida.nivel = 12
			h.partida.espacos = 5
			h.partida.dia = 20
			while h.partida.desafio() != tipo:
				h.partida.dia += 1
			h.partida.moedas = 1000
			if tipo == "sozinho":
				h.partida.funcionarios.append("tratador")
				_confere(not h.partida.aceitar_desafio(), "com funcionários não aceita o dia sozinho")
				h.partida.dispensar("tratador")
			var d: Dictionary = Regras.DESAFIOS[tipo]
			_confere(h.partida.aceitar_desafio() and not h.partida.aceitar_desafio() and h.partida.moedas == 1000 - d.aposta, "a aposta é paga uma vez")
			h.partida.desistir_do_desafio()
			_confere(h.partida.moedas == 1000 and h.partida.aceitar_desafio(), "desistir antes de abrir devolve a aposta")
			_confere(tipo != "sozinho" or not h.partida.contratar("tratador"), "no dia sozinho não contrata")
			h.partida.objetivos.clear()
			var hospedes: Array[Dictionary] = []
			for i in 5:
				hospedes.append(_paciente(""))
				hospedes[i].nome = "pet %d" % i
			_abrir(h, hospedes)
			for p in h.pets:
				p.satisfacao = 90.0
				p.carinhos = Regras.CARINHOS_POR_DIA
			if not cumprir:
				match tipo:
					"paz": h.pets[0].brigas = 1
					"pontual": h.pets[0].hospede.pedidos.append({"tipo": "banho", "hora": 0.0, "estado": "feito", "espera": 61.0})
					"contentes": h.pets[0].satisfacao = 60.0
					"carinhoso": h.pets[0].carinhos = 1
					"sozinho": h.equipe.append(null)
			var fiscal: bool = h.partida.evento() == "fiscal"
			h.encerrar_dia()
			h.equipe.erase(null)
			_confere(h.resumo.desafio == ("vencido" if cumprir else "perdido"), "desafio %s, cumprido: %s" % [tipo, cumprir])
			_confere(h.partida.moedas == 1000 - d.aposta + h.resumo.recebido + (d.premio if cumprir else 0) + (Regras.MOEDAS_FISCAL if fiscal else 0), "o prêmio do desafio só vem se cumprir")
			_confere(not h.partida.desafio_aceito, "cada dia pede uma nova aposta")
			h.free()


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


## De um hotel que acabou de chegar ao nível 10, com tudo comprado, até o nível 20.
func _testar_depois_do_nivel_10() -> void:
	var p := Partida.new()
	p.semente = 3
	p.dia = 15
	p.nivel = 10
	p.moedas = 3000
	p.espacos = 8
	for id in Regras.ITENS:
		if Regras.ITENS[id].nivel <= 10:
			p.itens.append(id)
	var r := _jogar(3, false, 25, 0.8, p)
	print("25 dias depois do nível 10: ", r)
	_confere(r.nivel_por_dia[24] >= 17, "a clínica e os desafios fazem o hotel crescer até perto do nível 20")
	_confere("adestramento" in p.itens and p.clientes.values().any(func(c: Dictionary) -> bool: return c.aulas > 0), "a escola entra em uso")
	_confere("clinica" in p.itens and "pronto_socorro" in p.itens, "o dinheiro volta a ter uso")
	await process_frame


func _jogar(semente: int, descuidado: bool, dias := 3, hesitacao := 0.0, de: Partida = null) -> Dictionary:
	seed(semente)
	var h := _hotel(semente)
	if de != null:
		h.partida = de
		de.completar_objetivos()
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
		h.anoitecer()
		h.passar_noite(Regras.DURACAO_NOITE)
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
