class_name Rota
extends RefCounted
## A rota do táxi no mapa da cidade: as casas dos pets, as ruas com trânsito e o caminho que o jogador traça.
## Os lugares são esquinas de uma grade, e cada passo do táxi vai de uma esquina à vizinha.

var dia := 0
## Nome do pet -> esquina em que ele mora.
var casas := {}
## As ruas com trânsito hoje, na forma que `_rua` devolve.
var transito := {}
## O que o jogador escolheu, em ordem: {caminho: as esquinas percorridas, pega: nome do pet ou ""}.
var passos: Array[Dictionary] = []


## Cada pet mora sempre no mesmo lugar, a não ser que outro do dia já more ali. O trânsito muda todo dia.
static func criar(semente: int, no_dia: int, nomes: Array) -> Rota:
	var r := Rota.new()
	r.dia = no_dia
	for nome: String in nomes:
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = hash(["casa", semente, nome])
		var casa := Regras.HOTEL_NA_CIDADE
		while _distancia(casa, Regras.HOTEL_NA_CIDADE) < Regras.CASA_MAIS_PERTO or casa in r.casas.values():
			casa = Vector2i(sorteio.randi_range(0, Regras.CIDADE.x - 1), sorteio.randi_range(0, Regras.CIDADE.y - 1))
		r.casas[nome] = casa
	var ruas := todas_as_ruas()
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash(["transito", semente, no_dia])
	for i in Regras.RUAS_COM_TRANSITO:
		r.transito[ruas.pop_at(sorteio.randi_range(0, ruas.size() - 1))] = true
	return r


static func todas_as_ruas() -> Array[Vector4i]:
	var ruas: Array[Vector4i] = []
	for x in Regras.CIDADE.x:
		for y in Regras.CIDADE.y:
			if x + 1 < Regras.CIDADE.x:
				ruas.append(Vector4i(x, y, x + 1, y))
			if y + 1 < Regras.CIDADE.y:
				ruas.append(Vector4i(x, y, x, y + 1))
	return ruas


## A mesma rua, seja qual for o sentido.
static func _rua(a: Vector2i, b: Vector2i) -> Vector4i:
	return Vector4i(a.x, a.y, b.x, b.y) if a < b else Vector4i(b.x, b.y, a.x, a.y)


static func _distancia(a: Vector2i, b: Vector2i) -> int:
	return absi(a.x - b.x) + absi(a.y - b.y)


## As esquinas de `de` até `para`, sem a primeira: segue pela rua em que está e vira uma vez.
## Não desvia do trânsito, porque isso é com o jogador.
static func trecho(de: Vector2i, para: Vector2i) -> Array[Vector2i]:
	var lista: Array[Vector2i] = []
	while de != para:
		if de.x != para.x:
			de.x += signi(para.x - de.x)
		else:
			de.y += signi(para.y - de.y)
		lista.append(de)
	return lista


## Minutos para percorrer as esquinas dadas, na ordem.
func minutos_de(esquinas: Array[Vector2i]) -> int:
	var total := 0
	for i in esquinas.size() - 1:
		total += Regras.MINUTOS_TRANSITO if transito.has(_rua(esquinas[i], esquinas[i + 1])) else Regras.MINUTOS_RUA
	return total


## Do hotel até onde o jogador já levou o táxi.
func ida() -> Array[Vector2i]:
	var lista: Array[Vector2i] = [Regras.HOTEL_NA_CIDADE]
	for p in passos:
		lista.append_array(p.caminho)
	return lista


## De onde o táxi está até o hotel. A rota sempre termina nele.
func volta() -> Array[Vector2i]:
	var lista: Array[Vector2i] = [ida()[-1]]
	lista.append_array(trecho(lista[0], Regras.HOTEL_NA_CIDADE))
	return lista


func minutos() -> int:
	return minutos_de(ida()) + minutos_de(volta())


func quantos() -> int:
	return passos.filter(func(p: Dictionary) -> bool: return p.pega != "").size()


## Quem vem no táxi, na ordem em que embarca: {nome, passeio, contente}. `passeio` são os minutos a bordo.
func passageiros() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	var total := minutos()
	var andado: Array[Vector2i] = [Regras.HOTEL_NA_CIDADE]
	for p in passos:
		andado.append_array(p.caminho)
		if p.pega != "":
			var passeio := total - minutos_de(andado)
			lista.append({"nome": p.pega, "passeio": passeio, "contente": passeio <= Regras.PASSEIO_CURTO})
	return lista


## Quem mora na esquina e ainda não foi buscado, ou "".
func espera_em(esquina: Vector2i) -> String:
	for nome: String in casas:
		if casas[nome] == esquina and not passos.any(func(p: Dictionary) -> bool: return p.pega == nome):
			return nome
	return ""


## Por que o táxi não pode seguir até a esquina, ou "" se pode.
func impedimento(ate: Vector2i) -> String:
	if ate == ida()[-1]:
		return "O táxi já está aqui"
	if espera_em(ate) != "" and quantos() >= Regras.LUGARES_TAXI:
		return "O táxi está cheio"
	var depois := ida()
	depois.append_array(trecho(depois[-1], ate))
	depois.append_array(trecho(ate, Regras.HOTEL_NA_CIDADE))
	return "Falta gasolina para ir até lá e voltar" if minutos_de(depois) > Regras.TANQUE_TAXI else ""


## Leva o táxi até a esquina e, se um pet espera nela, ele embarca. Quem mora no caminho não embarca.
func seguir(ate: Vector2i) -> bool:
	if impedimento(ate) != "":
		return false
	passos.append({"caminho": trecho(ida()[-1], ate), "pega": espera_em(ate)})
	return true


func desfazer() -> void:
	passos.pop_back()


func limpar() -> void:
	passos.clear()


## O que a corrida rende: a tarifa de cada pet menos a gasolina.
func ganho() -> int:
	return Regras.TARIFA_TAXI * quantos() - Regras.GASOLINA_POR_MINUTO * minutos() if quantos() > 0 else 0


## Uma compra pode mudar quem chega hoje. Aproveita a rota de antes se todos os que ela busca ainda vêm.
func aproveitar(antes: Rota) -> void:
	if antes.dia == dia and antes.passos.all(func(p: Dictionary) -> bool: return p.pega == "" or casas.get(p.pega) == antes.casas[p.pega]):
		passos = antes.passos
