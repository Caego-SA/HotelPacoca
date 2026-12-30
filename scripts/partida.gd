class_name Partida
extends RefCounted
## O que o jogador possui, as compras e o salvamento.

## Quantos jogos salvos cabem, numerados a partir de 1.
const JOGOS := 4

## Em qual dos jogos salvos esta partida é gravada. Não vai para o arquivo: o nome dele já diz.
var jogo := 1

var semente := 0
var dia := 1
var moedas := Regras.MOEDAS_INICIAIS
var estoque := {"racao": 0, "racao_especial": 0, "xampu": 0, "petisco": 0, "sementes": 0, "vacina": 0, "kit": 0, "biscoito": 0, "sache": 0}
var espacos := Regras.ESPACOS_INICIAIS
## Cada divisória fica entre o espaço deste índice e o seguinte.
var divisorias: Array[int] = []
var comedouros: Array[int] = []
var itens: Array[String] = []
var funcionarios: Array[String] = []
var nivel := 1
var reputacao := 0
var objetivos: Array[Dictionary] = []
## O álbum: nome -> {especie, temperamento, especial, pelo, visitas, coracoes, ultimo, vacinado, castrado, aulas}.
## `vacinado` e `castrado` guardam o dia, ou 0.
var clientes := {}
## Quem dormiu no hotel e continua hoje: {nome, especie, temperamento, especial, pelo, vip,
## dias, dia_da_estadia, espaco, satisfacao}.
var hospedados: Array[Dictionary] = []
## Se o código já foi usado: os enfeites do álbum deixam de depender dos corações.
var tudo_liberado := false
## Se o desafio de hoje foi aceito. Não vai para o jogo salvo, que só é gravado no fim do dia.
var desafio_aceito := false
## A rota do táxi para hoje. Também não vai para o jogo salvo.
var _rota: Rota


static func nova(no_jogo := 1) -> Partida:
	var p := Partida.new()
	p.jogo = no_jogo
	p.semente = randi()
	p.completar_objetivos()
	return p


## Quantos pets o hotel cuida hoje, somando quem dormiu nele e quem chega.
func quantos_hospedes() -> int:
	return mini(espacos, Regras.HOSPEDES_NO_PRIMEIRO_DIA + dia - 1)


## Primeiro quem dormiu no hotel, com `espaco` e `satisfacao`; depois quem chega.
func hospedes() -> Array[Dictionary]:
	var lista: Array[Dictionary] = []
	for h in hospedados:
		lista.append(Regras.acordar(h, semente, dia, clientes))
	var no_hotel := hospedados.map(func(h: Dictionary) -> String: return h.nome)
	var chegam := Regras.gerar_hospedes(semente, dia, maxi(0, quantos_hospedes() - lista.size()), liberado("vip"), clientes, no_hotel)
	var vagas := floori(espacos * Regras.PARTE_ESTADIAS) - lista.size()
	for h in chegam:
		if h.dias > 1:
			vagas -= 1
			if vagas < 0:
				h.dias = 1
	Regras.trazer_especies_novas(chegam, semente, dia, itens, clientes, no_hotel)
	lista.append_array(chegam)
	Regras.casos_da_clinica(lista, semente, dia, itens, clientes)
	Regras.aulas_do_dia(lista, semente, dia, itens, clientes)
	Regras.castracoes_do_dia(lista, semente, dia, itens, clientes)
	return lista


## A rota do táxi de hoje, vazia até o jogador traçar, ou null sem o táxi.
func rota() -> Rota:
	if not "taxi" in itens:
		return null
	var nomes := hospedes().filter(func(h: Dictionary) -> bool: return h.dia_da_estadia == 1).map(func(h: Dictionary) -> String: return h.nome)
	if _rota == null or _rota.dia != dia or _rota.casas.keys() != nomes:
		var nova_rota := Rota.criar(semente, dia, nomes)
		if _rota != null:
			nova_rota.aproveitar(_rota)
		_rota = nova_rota
	return _rota


func evento() -> String:
	return Regras.evento(semente, dia)


## Guarda para amanhã um hóspede que dorme no hotel.
func hospedar(hospede: Dictionary, espaco: int, satisfacao: float) -> void:
	hospedados.append({
		"nome": hospede.nome, "especie": hospede.especie, "temperamento": hospede.temperamento, "especial": hospede.especial,
		"pelo": hospede.pelo, "vip": hospede.vip, "dias": hospede.dias, "dia_da_estadia": hospede.dia_da_estadia + 1,
		"espaco": espaco, "satisfacao": Regras.satisfacao_ao_acordar(satisfacao),
	})


# --- Amizade ---

## Anota o dia do pet no álbum; uma estadia longa conta como uma visita só. Devolve quantos corações o pet ganhou.
func anotar_visita(hospede: Dictionary, novos: int, vacinado := false, aulas := 0, castrado := false) -> int:
	var c: Dictionary = clientes.get_or_add(hospede.nome, {
		"especie": hospede.especie, "temperamento": hospede.temperamento, "especial": hospede.especial,
		"pelo": hospede.pelo, "visitas": 0, "coracoes": 0, "ultimo": 0, "vacinado": 0, "castrado": 0, "aulas": 0,
	})
	var antes: int = c.coracoes
	c.coracoes = mini(Regras.CORACOES_MAXIMO, antes + novos)
	if hospede.dia_da_estadia == 1:
		c.visitas += 1
	c.ultimo = dia
	if vacinado:
		c.vacinado = dia
	if castrado:
		c.castrado = dia
	c.aulas = mini(Regras.TRUQUES.size(), c.aulas + aulas)
	if c.coracoes == Regras.CORACOES_MAXIMO and antes < Regras.CORACOES_MAXIMO:
		moedas += Regras.PRESENTE_MELHOR_AMIGO
	return c.coracoes - antes


func total_coracoes() -> int:
	return clientes.values().reduce(func(soma: int, c: Dictionary) -> int: return soma + c.coracoes, 0)


## Cães e gatos do álbum, já conhecidos ou não, que ainda não foram castrados.
func quantos_por_castrar() -> int:
	return Regras.NOMES.size() - clientes.values().filter(func(c: Dictionary) -> bool: return c.castrado > 0).size()


func enfeites() -> Array[String]:
	var lista: Array[String] = []
	for id in Regras.PREMIOS_ALBUM:
		if tudo_liberado or total_coracoes() >= Regras.PREMIOS_ALBUM[id].coracoes:
			lista.append(id)
	return lista


func liberado(o_que: String) -> bool:
	return nivel >= Regras.nivel_de(o_que)


# --- Progresso ---

func completar_objetivos() -> void:
	while objetivos.size() < Objetivos.ATIVOS:
		objetivos.append(Objetivos.sortear(self, objetivos.map(func(o: Dictionary) -> String: return o.tipo)))


## Conta um feito nos objetivos ativos. Devolve os cumpridos, já premiados e trocados por novos.
func registrar(tipo: String, quantidade := 1) -> Array[Dictionary]:
	var cumpridos: Array[Dictionary] = []
	for o in objetivos:
		if o.tipo != tipo:
			continue
		# "Receba em um só dia" não soma dias diferentes.
		o.feito = maxi(o.feito, quantidade) if tipo == "recebido" else o.feito + quantidade
		if o.feito >= o.meta:
			cumpridos.append(o)
	for o in cumpridos:
		moedas += o.moedas
		objetivos[objetivos.find(o)] = Objetivos.sortear(self, objetivos.map(func(a: Dictionary) -> String: return a.tipo))
	return cumpridos


## Devolve os níveis alcançados.
func ganhar_reputacao(quantidade: int) -> Array[int]:
	var novos: Array[int] = []
	reputacao += quantidade
	while reputacao >= Regras.reputacao_do_nivel(nivel):
		reputacao -= Regras.reputacao_do_nivel(nivel)
		nivel += 1
		novos.append(nivel)
		if nivel > Regras.NIVEL_FINAL:
			moedas += Regras.PREMIO_NIVEL
	return novos


## Com o código certo, dá de graça as compras únicas, os espaços, as divisórias, os comedouros, os enfeites
## e o que falta de suprimentos para hoje. As moedas, os clientes e o dia não mudam, e quem cobra
## salário continua a ser escolhido pelo jogador.
func usar_codigo(codigo: String) -> bool:
	if codigo.strip_edges().to_lower() != Regras.CODIGO:
		return false
	tudo_liberado = true
	if nivel < Regras.NIVEL_CODIGO:
		nivel = Regras.NIVEL_CODIGO
		reputacao = 0
	for id: String in Regras.ITENS:
		if not id in itens:
			itens.append(id)
	espacos = Regras.ESPACOS_MAXIMO
	for i in espacos:
		if not i in comedouros:
			comedouros.append(i)
		if i + 1 < espacos and Regras.sao_vizinhos(i, i + 1) and not i in divisorias:
			divisorias.append(i)
	var precisa := necessidade()
	for tipo in estoque:
		estoque[tipo] = maxi(estoque[tipo], precisa[tipo])
	return true


## Quanto cada suprimento será usado hoje se todos os pedidos forem atendidos.
func necessidade() -> Dictionary:
	var n := {}
	for tipo in estoque:
		n[tipo] = 0
	for h in hospedes():
		n[Regras.racao_de(h)] += 2
		n.xampu += 1 if Regras.pede(h, "banho") else 0
		for servico in Regras.SERVICOS:
			if Regras.pede(h, servico):
				n[Regras.SERVICOS[servico].suprimento] += 1
	return n


# --- Compras ---

func _pagar(preco: int) -> bool:
	if moedas < preco:
		return false
	moedas -= preco
	return true


func preco_suprimento(tipo: String) -> int:
	var preco: int = Regras.PRECO_SUPRIMENTO[tipo]
	return ceili(preco / 2.0) if evento() == "feira" else preco


## Alguns suprimentos só aparecem depois da compra que os usa ou os faz.
func conhece(tipo: String) -> bool:
	return liberado(tipo) and (not Regras.SUPRIMENTO_EXIGE.has(tipo) or Regras.SUPRIMENTO_EXIGE[tipo].any(func(id: String) -> bool: return id in itens))


func vende(tipo: String) -> bool:
	return Regras.PRECO_SUPRIMENTO.has(tipo) and conhece(tipo)


func comprar_suprimento(tipo: String, quantidade: int) -> bool:
	if not vende(tipo) or not _pagar(preco_suprimento(tipo) * quantidade):
		return false
	estoque[tipo] += quantidade
	return true


func comprar_divisoria(entre: int) -> bool:
	if entre < 0 or entre + 1 >= espacos or not Regras.sao_vizinhos(entre, entre + 1) or entre in divisorias or not _pagar(Regras.PRECO_DIVISORIA):
		return false
	divisorias.append(entre)
	return true


func comprar_comedouro(espaco: int) -> bool:
	if not liberado("comedouro") or espaco < 0 or espaco >= espacos or espaco in comedouros or not _pagar(Regras.PRECO_COMEDOURO):
		return false
	comedouros.append(espaco)
	return true


## O nome do que falta comprar antes deste item ou funcionário, ou "".
func falta_antes(dados: Dictionary) -> String:
	if espacos < dados.get("espacos", 0):
		return "%d espaços abertos" % dados.espacos
	var antes: String = dados.get("exige", "")
	return "" if antes == "" or antes in itens else Regras.ITENS[antes].nome


func comprar_item(id: String) -> bool:
	if id in itens or not liberado(id) or falta_antes(Regras.ITENS[id]) != "" or not _pagar(Regras.ITENS[id].preco):
		return false
	itens.append(id)
	return true


## Quantos espaços cabem hoje: os do prédio e, depois de comprada, os da ala oeste.
func limite_espacos() -> int:
	return Regras.ESPACOS_MAXIMO if "ala" in itens else Regras.ESPACOS_PREDIO


func comprar_espaco() -> bool:
	if not liberado("espaco") or espacos >= limite_espacos() or not _pagar(Regras.PRECO_ESPACO):
		return false
	espacos += 1
	return true


func limite_funcionarios() -> int:
	return Regras.FUNCIONARIOS_MAXIMO + int("sala_equipe" in itens) + int("terreno" in itens)


func pode_contratar(funcao: String) -> bool:
	return liberado(funcao) and not funcao in funcionarios and funcionarios.size() < limite_funcionarios() \
			and falta_antes(Regras.FUNCIONARIOS[funcao]) == "" and not (desafio_aceito and desafio() == "sozinho")


func contratar(funcao: String) -> bool:
	if not pode_contratar(funcao):
		return false
	funcionarios.append(funcao)
	return true


func dispensar(funcao: String) -> void:
	funcionarios.erase(funcao)


# --- Desafio do dia ---

func desafio() -> String:
	return Regras.desafio(semente, dia)


## Por que o desafio de hoje não pode ser aceito, ou "" se pode.
func impedimento_desafio() -> String:
	if desafio() == "sozinho" and not funcionarios.is_empty():
		return "Dispense os funcionários para aceitar"
	if desafio() == "carinhoso" and quantos_hospedes() < Regras.PETS_CARINHOSO:
		return "Hoje chegam poucos pets"
	return "" if moedas >= Regras.DESAFIOS[desafio()].aposta else "Faltam moedas para a aposta"


func aceitar_desafio() -> bool:
	if desafio_aceito or not liberado("desafio") or impedimento_desafio() != "":
		return false
	desafio_aceito = _pagar(Regras.DESAFIOS[desafio()].aposta)
	return desafio_aceito


## Antes de abrir o hotel dá para voltar atrás e receber a aposta de volta.
func desistir_do_desafio() -> void:
	if desafio_aceito:
		desafio_aceito = false
		moedas += Regras.DESAFIOS[desafio()].aposta


## Paga os salários na ordem de contratação. Devolve quem ficou e quem foi embora.
func pagar_salarios() -> Dictionary:
	var pagos: Array[String] = []
	var sairam: Array[String] = []
	for f in funcionarios:
		if _pagar(Regras.FUNCIONARIOS[f].salario):
			pagos.append(f)
		else:
			sairam.append(f)
	funcionarios = pagos
	return {"pagos": pagos.duplicate(), "sairam": sairam}


func para_dados() -> Dictionary:
	return {
		"versao": 2, "semente": semente, "dia": dia, "moedas": moedas, "estoque": estoque,
		"espacos": espacos, "divisorias": divisorias, "comedouros": comedouros,
		"itens": itens, "funcionarios": funcionarios,
		"nivel": nivel, "reputacao": reputacao, "objetivos": objetivos, "clientes": clientes,
		"hospedados": hospedados, "tudo_liberado": tudo_liberado,
	}


static func de_dados(d: Dictionary) -> Partida:
	var p := Partida.new()
	p.semente = int(d.semente)
	p.dia = int(d.dia)
	p.moedas = int(d.moedas)
	for tipo in p.estoque:
		p.estoque[tipo] = int(d.estoque.get(tipo, 0))
	p.espacos = int(d.espacos)
	for i in d.divisorias:
		p.divisorias.append(int(i))
	for i in d.comedouros:
		p.comedouros.append(int(i))
	for id in d.get("itens", ["banheira"] if d.get("banheira_melhor", false) else []):
		var item: String = Regras.ITENS_TROCADOS.get(id, str(id))
		if not item in p.itens:
			p.itens.append(item)
	p.nivel = int(d.get("nivel", 1))
	p.reputacao = int(d.get("reputacao", 0))
	p.tudo_liberado = bool(d.get("tudo_liberado", false))
	for o in d.get("objetivos", []):
		p.objetivos.append({
			"tipo": str(o.tipo), "meta": int(o.meta), "feito": int(o.feito),
			"moedas": int(o.moedas), "reputacao": int(o.reputacao),
		})
	for nome in d.get("clientes", {}):
		var c: Dictionary = d.clientes[nome]
		p.clientes[str(nome)] = {
			"especie": str(c.especie), "temperamento": str(c.temperamento), "especial": str(c.especial),
			"pelo": int(c.pelo), "visitas": int(c.visitas), "coracoes": int(c.coracoes), "ultimo": int(c.ultimo),
			"vacinado": int(c.get("vacinado", 0)), "castrado": int(c.get("castrado", 0)), "aulas": int(c.get("aulas", 0)),
		}
	for h in d.get("hospedados", []):
		p.hospedados.append({
			"nome": str(h.nome), "especie": str(h.especie), "temperamento": str(h.temperamento), "especial": str(h.especial),
			"pelo": int(h.pelo), "vip": bool(h.vip), "dias": int(h.dias), "dia_da_estadia": int(h.dia_da_estadia),
			"espaco": int(h.espaco), "satisfacao": int(h.satisfacao),
		})
	for f in d.funcionarios:
		p.funcionarios.append(str(f))
	p.completar_objetivos()
	return p


## O jogo 1 usa o arquivo de quando só havia um, para quem já jogava continuar de onde parou.
static func arquivo_do_jogo(n: int) -> String:
	return "user://partida.json" if n == 1 else "user://partida_%d.json" % n


static func carregar_jogo(n: int) -> Partida:
	var p := carregar(arquivo_do_jogo(n))
	if p != null:
		p.jogo = n
	return p


## O jogo gravado por último, ou o primeiro se não houver nenhum.
static func ultimo_jogo() -> int:
	var ultimo := 1
	var quando := 0
	for n in range(1, JOGOS + 1):
		var arquivo := arquivo_do_jogo(n)
		if FileAccess.file_exists(arquivo) and FileAccess.get_modified_time(arquivo) > quando:
			ultimo = n
			quando = FileAccess.get_modified_time(arquivo)
	return ultimo


func salvar(arquivo := arquivo_do_jogo(jogo)) -> bool:
	var f := FileAccess.open(arquivo, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(para_dados()))
	f.close()
	return true


## Lê também a versão 1, de antes dos níveis: tudo o que foi comprado continua valendo.
static func carregar(arquivo: String) -> Partida:
	if not FileAccess.file_exists(arquivo):
		return null
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(arquivo))
	if not (d is Dictionary) or not int(d.get("versao", 0)) in [1, 2]:
		return null
	return de_dados(d)
