class_name Jogador
extends Pessoa
## Quem o jogador controla. E cuida; Q pega ou solta a guia; R dá petisco; T dá sachê.

const ALCANCE_PET := 1.9
const ALCANCE_SUJEIRA := 1.5

## Direção pedida pelo teclado (ou pelo robô de teste).
var comando := Vector2.ZERO


func _ready() -> void:
	vestir("female_adult_01")


func passo(dt: float) -> void:
	if comando != Vector2.ZERO:
		if ocupada():
			cancelar()
		andar(Vector3(comando.x, 0, comando.y), Regras.VELOCIDADE_JOGADOR * (Regras.FATOR_TENIS if "tenis" in hotel.partida.itens else 1.0), dt)
	else:
		andar(Vector3.ZERO, 0.0, dt)
	continuar_cuidado(dt)


func pet_perto() -> Pet:
	if guiando != null:
		return guiando
	var melhor: Pet = null
	var distancia := ALCANCE_PET
	for p in hotel.pets:
		var d := _ate(p)
		if d < distancia:
			distancia = d
			melhor = p
	return melhor


## Da entrada de um espaço já se alcançam o pet que está nele e o banheiro.
func _ate(n: Node3D) -> float:
	if n is Pet and n.lugar == Pet.Lugar.ESPACO and Mapa.espaco_em(position) == n.espaco:
		return 1.0
	if n.has_meta("banheiro") and Mapa.espaco_em(position) == n.get_meta("banheiro"):
		return 1.2
	return Vector2(position.x - n.position.x, position.z - n.position.z).length()


## O que E faz agora: {tipo, alvo, texto}, {texto, impedido} ou vazio.
func opcao_cuidar() -> Dictionary:
	if hotel.fase == Hotel.Fase.NOITE:
		return _opcao_da_noite()
	if position.x > Fazenda.CERCA:
		var colheita := _opcao_da_fazenda()
		if not colheita.is_empty():
			return colheita
	if guiando != null:
		for sala: String in Mapa.SALAS:
			if guiando.servico(sala) != "" and position.distance_to(Mapa.SALAS[sala].ponto) < 1.6:
				return _opcao(guiando.servico(sala), guiando)
		if guiando.pendente("aula") and position.distance_to(Mapa.PONTO_AULA) < 2.0:
			return _opcao("aula", guiando)
		if guiando.pendente("banho") and position.distance_to(Mapa.PONTO_BANHO) < 2.0:
			return _opcao("banho", guiando)
		if guiando.pendente("remedio"):
			return _opcao("remedio", guiando)
		return _opcao("carinho", guiando) if guiando.aceita_carinho() else {}
	for p in hotel.pets:
		if p.rival != null and _ate(p) < ALCANCE_PET + 0.4:
			return _opcao("separar", p)
	var melhor := {}
	var distancia := 99.0
	for s in hotel.sujeiras:
		if _ate(s) < minf(ALCANCE_SUJEIRA, distancia):
			distancia = _ate(s)
			melhor = _opcao("limpar", s)
	for p in hotel.pets:
		if _ate(p) >= minf(ALCANCE_PET, distancia):
			continue
		for tipo in ["remedio", "comida", "agua"]:
			if p.pendente(tipo) and p.guia == null and (tipo == "remedio" or p.lugar == Pet.Lugar.ESPACO):
				distancia = _ate(p)
				melhor = _opcao(tipo, p)
				break
	if melhor.is_empty():
		var p := pet_perto()
		if p != null and p.guia == null and p.aceita_carinho():
			return _opcao("carinho", p)
	return melhor


## De noite, E atende o chamado mais perto.
func _opcao_da_noite() -> Dictionary:
	var melhor := {}
	var distancia := ALCANCE_PET
	for c in hotel.abertos:
		if _ate(c.alvo) < distancia:
			distancia = _ate(c.alvo)
			melhor = _opcao(c.tipo, c.alvo)
	return melhor


## Na fazenda e na fábrica, E trabalha no lugar mais perto. O que ainda dá para fazer vem antes do que já foi feito.
func _opcao_da_fazenda() -> Dictionary:
	var melhor := {}
	var distancia := 99.0
	var lugares := hotel.lugares_de_trabalho()
	for id: String in lugares:
		var lugar: Node3D = lugares[id]
		var d := position.distance_to(lugar.position)
		if d >= Fazenda.ALCANCE:
			continue
		var opcao := _opcao(id, lugar)
		if opcao.has("impedido"):
			d += Fazenda.ALCANCE
		if d < distancia:
			distancia = d
			melhor = opcao
	return melhor


func _opcao(tipo: String, alvo: Node3D) -> Dictionary:
	var impedido := hotel.impedimento(tipo, alvo, self)
	if impedido != "":
		return {"texto": impedido, "impedido": true}
	var texto := "Limpar"
	match tipo:
		"limpar":
			if alvo.has_meta("banheiro"):
				texto = {"gato": "Limpar a caixinha de areia", "cao": "Trocar o tapete higiênico",
					"passaro": "Trocar a areia da bandeja", "hamster": "Trocar a serragem"}[alvo.get_meta("especie")]
		"comida": texto = "Dar comida para " + alvo.hospede.nome
		"agua": texto = "Encher o pote de água de " + alvo.hospede.nome
		"remedio": texto = "Dar remédio para " + alvo.hospede.nome
		"banho": texto = "Dar banho em " + alvo.hospede.nome
		"aula": texto = "Dar aula para " + alvo.hospede.nome
		"separar": texto = "Separar os pets"
		"carinho": texto = "Fazer carinho em " + alvo.hospede.nome
	if Regras.CHAMADOS.has(tipo):
		texto = Regras.CHAMADOS[tipo].acao
		if alvo is Pet:
			texto = texto % alvo.hospede.nome
	if Regras.COLHEITAS.has(tipo):
		texto = Regras.COLHEITAS[tipo].acao
	if Regras.TRABALHOS.has(tipo):
		texto = Regras.TRABALHOS[tipo]
		if tipo == "entregar" and hotel.carga_da_fabrica():
			texto = "Vender toda a carga, com os ingredientes da fábrica"
	if Regras.RECEITAS.has(tipo):
		texto = Regras.RECEITAS[tipo].acao
	if Regras.SERVICOS.has(tipo):
		texto = Regras.SERVICOS[tipo].acao % alvo.hospede.nome
	return {"tipo": tipo, "alvo": alvo, "texto": texto}


## O que Q faz agora: {acao, texto} ou vazio.
func opcao_guia() -> Dictionary:
	if guiando != null:
		var i := Mapa.espaco_em(position)
		if i >= 0 and hotel.espaco_livre(i, guiando):
			return {"acao": "espaco", "espaco": i, "texto": "Deixar no espaço %d" % (i + 1)}
		var area := Mapa.area_em(position)
		if area in hotel.areas():
			if guiando.repousando():
				return {"texto": "%s está de repouso e não pode brincar" % guiando.hospede.nome, "impedido": true}
			if hotel.pets_na_area(area).size() >= hotel.limite_area():
				return {"texto": "%s (máximo %d)" % ["Área comum cheia" if area == 0 else "Parque cheio", hotel.limite_area()], "impedido": true}
			return {"acao": "area", "area": area, "texto": "Soltar para brincar"}
		var onde := "Leve a um espaço livre ou à área comum"
		if guiando.servico() != "":
			onde = "Leve %s até %s" % [guiando.hospede.nome, Regras.NOME_SALA[Regras.SERVICOS[guiando.servico()].sala]]
		elif guiando.repousando():
			onde = "Leve %s a um espaço livre para descansar" % guiando.hospede.nome
		elif guiando.pendente("aula"):
			onde = "Leve %s à escola de adestramento" % guiando.hospede.nome
		return {"texto": onde, "impedido": true}
	var p := pet_perto()
	if p != null and p.guia == null:
		return {"acao": "guiar", "pet": p, "texto": "Guiar " + p.hospede.nome}
	return {}


func apertar_cuidar() -> void:
	if ocupada():
		return
	var o := opcao_cuidar()
	if o.has("tipo"):
		comecar(o.tipo, o.alvo)
	elif o.has("impedido"):
		hotel.avisar(o.texto)


func apertar_guia() -> void:
	if ocupada():
		return
	var o := opcao_guia()
	match o.get("acao", ""):
		"espaco": hotel.deixar_no_espaco(self, o.espaco)
		"area": hotel.soltar_na_area(self, o.area)
		"guiar": hotel.guiar(self, o.pet)


## O pet perto que pode ganhar um petisco ou um biscoito, ou null.
func opcao_petisco() -> Pet:
	var p := pet_perto()
	if p == null or p.ganhou_petisco or hotel.partida.estoque.petisco + hotel.partida.estoque.biscoito <= 0:
		return null
	return p


func apertar_petisco() -> void:
	var p := opcao_petisco()
	if p != null and not ocupada():
		hotel.dar_petisco(p)


## O pet perto que pode ganhar um sachê, ou null. Quem já está no máximo não o gasta.
func opcao_sache() -> Pet:
	var p := pet_perto()
	if p == null or p.ganhou_sache or p.satisfacao >= Regras.SATISFACAO_MAXIMA - 0.5 or hotel.partida.estoque.sache <= 0:
		return null
	return p


func apertar_sache() -> void:
	var p := opcao_sache()
	if p != null and not ocupada():
		hotel.dar_sache(p)
