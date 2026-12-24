class_name Partida
extends RefCounted
## O que o jogador possui, as compras e o salvamento.

const ARQUIVO := "user://partida.json"

var semente := 0
var dia := 1
var moedas := Regras.MOEDAS_INICIAIS
var estoque := {"racao": 0, "racao_especial": 0, "xampu": 0}
var espacos := Regras.ESPACOS_INICIAIS
## Índice do espaço à esquerda de cada divisória.
var divisorias: Array[int] = []
var comedouros: Array[int] = []
var banheira_melhor := false
var funcionarios: Array[String] = []


static func nova() -> Partida:
	var p := Partida.new()
	p.semente = randi()
	return p


func hospedes() -> Array[Dictionary]:
	return Regras.gerar_hospedes(semente, dia, espacos)


## Quanto cada suprimento será usado hoje se todos os pedidos forem atendidos.
func necessidade() -> Dictionary:
	var n := {"racao": 0, "racao_especial": 0, "xampu": 0}
	for h in hospedes():
		n["racao_especial" if h.especial == "dieta" else "racao"] += 2
		n.xampu += 1
	return n


func _pagar(preco: int) -> bool:
	if moedas < preco:
		return false
	moedas -= preco
	return true


func comprar_suprimento(tipo: String, quantidade: int) -> bool:
	if not _pagar(Regras.PRECO_SUPRIMENTO[tipo] * quantidade):
		return false
	estoque[tipo] += quantidade
	return true


func comprar_divisoria(esquerda: int) -> bool:
	if esquerda < 0 or esquerda + 1 >= espacos or esquerda in divisorias or not _pagar(Regras.PRECO_DIVISORIA):
		return false
	divisorias.append(esquerda)
	return true


func comprar_comedouro(espaco: int) -> bool:
	if espaco < 0 or espaco >= espacos or espaco in comedouros or not _pagar(Regras.PRECO_COMEDOURO):
		return false
	comedouros.append(espaco)
	return true


func comprar_banheira() -> bool:
	if banheira_melhor or not _pagar(Regras.PRECO_BANHEIRA):
		return false
	banheira_melhor = true
	return true


func comprar_espaco() -> bool:
	if espacos >= Regras.ESPACOS_MAXIMO or not _pagar(Regras.PRECO_ESPACO):
		return false
	espacos += 1
	return true


func contratar(funcao: String) -> bool:
	if funcao in funcionarios or funcionarios.size() >= Regras.FUNCIONARIOS_MAXIMO:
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
		"versao": 1, "semente": semente, "dia": dia, "moedas": moedas, "estoque": estoque,
		"espacos": espacos, "divisorias": divisorias, "comedouros": comedouros,
		"banheira_melhor": banheira_melhor, "funcionarios": funcionarios,
	}


static func de_dados(d: Dictionary) -> Partida:
	var p := Partida.new()
	p.semente = int(d.semente)
	p.dia = int(d.dia)
	p.moedas = int(d.moedas)
	for tipo in p.estoque:
		p.estoque[tipo] = int(d.estoque[tipo])
	p.espacos = int(d.espacos)
	for i in d.divisorias:
		p.divisorias.append(int(i))
	for i in d.comedouros:
		p.comedouros.append(int(i))
	p.banheira_melhor = bool(d.banheira_melhor)
	for f in d.funcionarios:
		p.funcionarios.append(str(f))
	return p


func salvar(arquivo := ARQUIVO) -> bool:
	var f := FileAccess.open(arquivo, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(para_dados()))
	f.close()
	return true


static func carregar(arquivo := ARQUIVO) -> Partida:
	if not FileAccess.file_exists(arquivo):
		return null
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(arquivo))
	if not (d is Dictionary) or int(d.get("versao", 0)) != 1:
		return null
	return de_dados(d)
