class_name Partida
extends RefCounted
## O que o jogador possui, as compras e o salvamento.

const ARQUIVO := "user://partida.json"

var semente := 0
var dia := 1
var moedas := Regras.MOEDAS_INICIAIS
var estoque := {"racao": 0, "racao_especial": 0, "xampu": 0, "petisco": 0}
var espacos := Regras.ESPACOS_INICIAIS
## Índice do espaço à esquerda de cada divisória.
var divisorias: Array[int] = []
var comedouros: Array[int] = []
var itens: Array[String] = []
var funcionarios: Array[String] = []
var nivel := 1
var reputacao := 0
var objetivos: Array[Dictionary] = []
## O álbum: nome -> {especie, temperamento, especial, pelo, visitas, coracoes, ultimo}.
var clientes := {}


static func nova() -> Partida:
	var p := Partida.new()
	p.semente = randi()
	p.completar_objetivos()
	return p


func quantos_hospedes() -> int:
	return mini(espacos, Regras.HOSPEDES_NO_PRIMEIRO_DIA + dia - 1)


func hospedes() -> Array[Dictionary]:
	return Regras.gerar_hospedes(semente, dia, quantos_hospedes(), liberado("vip"), clientes)


func evento() -> String:
	return Regras.evento(semente, dia)


# --- Amizade ---

## Anota a estadia no álbum. Devolve quantos corações o pet ganhou.
func anotar_visita(hospede: Dictionary, novos: int) -> int:
	var c: Dictionary = clientes.get_or_add(hospede.nome, {
		"especie": hospede.especie, "temperamento": hospede.temperamento, "especial": hospede.especial,
		"pelo": hospede.pelo, "visitas": 0, "coracoes": 0, "ultimo": 0,
	})
	var antes: int = c.coracoes
	c.coracoes = mini(Regras.CORACOES_MAXIMO, antes + novos)
	c.visitas += 1
	c.ultimo = dia
	if c.coracoes == Regras.CORACOES_MAXIMO and antes < Regras.CORACOES_MAXIMO:
		moedas += Regras.PRESENTE_MELHOR_AMIGO
	return c.coracoes - antes


func total_coracoes() -> int:
	return clientes.values().reduce(func(soma: int, c: Dictionary) -> int: return soma + c.coracoes, 0)


func enfeites() -> Array[String]:
	var lista: Array[String] = []
	for id in Regras.PREMIOS_ALBUM:
		if total_coracoes() >= Regras.PREMIOS_ALBUM[id].coracoes:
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


## Quanto cada suprimento será usado hoje se todos os pedidos forem atendidos.
func necessidade() -> Dictionary:
	var n := {"racao": 0, "racao_especial": 0, "xampu": 0, "petisco": 0}
	for h in hospedes():
		n["racao_especial" if h.especial == "dieta" else "racao"] += 2
		n.xampu += 1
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


func comprar_suprimento(tipo: String, quantidade: int) -> bool:
	if not liberado(tipo) or not _pagar(preco_suprimento(tipo) * quantidade):
		return false
	estoque[tipo] += quantidade
	return true


func comprar_divisoria(esquerda: int) -> bool:
	if esquerda < 0 or esquerda + 1 >= espacos or esquerda in divisorias or not _pagar(Regras.PRECO_DIVISORIA):
		return false
	divisorias.append(esquerda)
	return true


func comprar_comedouro(espaco: int) -> bool:
	if not liberado("comedouro") or espaco < 0 or espaco >= espacos or espaco in comedouros or not _pagar(Regras.PRECO_COMEDOURO):
		return false
	comedouros.append(espaco)
	return true


func comprar_item(id: String) -> bool:
	if id in itens or not liberado(id) or not _pagar(Regras.ITENS[id].preco):
		return false
	itens.append(id)
	return true


func comprar_espaco() -> bool:
	if not liberado("espaco") or espacos >= Regras.ESPACOS_MAXIMO or not _pagar(Regras.PRECO_ESPACO):
		return false
	espacos += 1
	return true


func contratar(funcao: String) -> bool:
	if not liberado(funcao) or funcao in funcionarios or funcionarios.size() >= Regras.FUNCIONARIOS_MAXIMO:
		return false
	funcionarios.append(funcao)
	return true


func dispensar(funcao: String) -> void:
	funcionarios.erase(funcao)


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
		p.itens.append(str(id))
	p.nivel = int(d.get("nivel", 1))
	p.reputacao = int(d.get("reputacao", 0))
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
		}
	for f in d.funcionarios:
		p.funcionarios.append(str(f))
	p.completar_objetivos()
	return p


func salvar(arquivo := ARQUIVO) -> bool:
	var f := FileAccess.open(arquivo, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(para_dados()))
	f.close()
	return true


## Lê também a versão 1, de antes dos níveis: tudo o que foi comprado continua valendo.
static func carregar(arquivo := ARQUIVO) -> Partida:
	if not FileAccess.file_exists(arquivo):
		return null
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(arquivo))
	if not (d is Dictionary) or not int(d.get("versao", 0)) in [1, 2]:
		return null
	return de_dados(d)
