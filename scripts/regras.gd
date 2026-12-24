class_name Regras
## Números e regras puras do jogo. Para ajustar o equilíbrio, mexa aqui.

const DURACAO_DIA := 360.0
const INTERVALO_CHEGADA := 16.0
## O primeiro dia recebe 2 pets, e cada dia seguinte mais um, até encher os espaços.
const HOSPEDES_NO_PRIMEIRO_DIA := 2
const DIA_ESPECIAIS := 3

const MOEDAS_INICIAIS := 200
const ESPACOS_INICIAIS := 4
const ESPACOS_MAXIMO := 8
const FUNCIONARIOS_MAXIMO := 2
const LIMITE_AREA := 3

const PRECO_SUPRIMENTO := {"racao": 5, "racao_especial": 10, "xampu": 5, "petisco": 6}
const PRECO_DIVISORIA := 80
const PRECO_COMEDOURO := 200
const PRECO_ESPACO := 250

const DIARIA := {"cao": 60, "gato": 50}
const ADICIONAL_ESPECIAL := 15
const FATOR_VIP := 2.0
const CHANCE_VIP := 0.2

const SATISFACAO_INICIAL := 70.0
const GANHO := {"comida": 8.0, "banho": 10.0, "brincar": 10.0, "remedio": 5.0, "petisco": 12.0}
const GANHO_BRINCAR_BRINCALHAO := 18.0
const TOLERANCIA_PEDIDO := 35.0
const PERDA_PEDIDO := 0.12
const PERDA_SUJEIRA := 0.1
const PERDA_VIZINHO := 0.1
const FATOR_CALMO := 0.7
const PERDA_CONFLITO := 20.0
const PERDA_ESPECIAL := 30.0
const RAIO_SUJEIRA := 3.2

const AVISO_CONFLITO := 6.0
const AVISO_CONFLITO_MUSICA := 10.0
const PAUSA_CONFLITO := 12.0
const TEMPO_BRINCAR := 12.0

const DURACAO := {"comida": 1.5, "banho": 4.5, "remedio": 1.5, "limpar": 1.0, "separar": 0.4}
const FATOR_FUNCIONARIO := 1.6
const VELOCIDADE_JOGADOR := 6.0
const FATOR_TENIS := 1.25
const VELOCIDADE_FUNCIONARIO := 3.0

const FUNCIONARIOS := {
	"tratador": {"nome": "Tratador", "salario": 40, "faz": "serve comida"},
	"banhista": {"nome": "Banhista", "salario": 40, "faz": "dá banho"},
	"monitor": {"nome": "Monitor", "salario": 50, "faz": "leva para brincar e separa"},
	"limpeza": {"nome": "Auxiliar de limpeza", "salario": 40, "faz": "limpa xixi e cocô"},
}

## Compras únicas. Cada uma aparece na loja quando o hotel chega ao nível.
const ITENS := {
	"tenis": {"nome": "Tênis confortável", "faz": "você anda 25% mais rápido", "preco": 100, "nivel": 3},
	"banheira": {"nome": "Banheira melhor", "faz": "banho na metade do tempo", "preco": 150, "nivel": 4},
	"caminhas": {"nome": "Caminhas macias", "faz": "nos espaços, a satisfação cai mais devagar", "preco": 180, "nivel": 5},
	"tunel": {"nome": "Túnel de brincar", "faz": "brincadeira na metade do tempo", "preco": 200, "nivel": 7},
	"vasos": {"nome": "Vasos de plantas", "faz": "a gorjeta sobe de 20% para 30%", "preco": 220, "nivel": 7},
	"musica": {"nome": "Música calma", "faz": "mais tempo para separar os pets", "preco": 200, "nivel": 8},
	"fonte": {"nome": "Fonte de água", "faz": "os pets já chegam mais felizes", "preco": 350, "nivel": 9},
	"estatua": {"nome": "Estátua dourada", "faz": "todas as diárias sobem 10%", "preco": 700, "nivel": 10},
}

## Nível em que o resto é liberado. O que não está aqui nem em ITENS vale desde o começo.
const NIVEL_DE := {
	"petisco": 2, "limpeza": 2, "espaco": 3, "tratador": 4, "vip": 5,
	"comedouro": 6, "banhista": 6, "monitor": 8,
}
const NOME_LIBERADO := {
	"petisco": "Petiscos", "espaco": "Novos espaços", "vip": "Hóspedes VIP", "comedouro": "Comedouro automático",
}
const NIVEL_FINAL := 10
## Depois do último desbloqueio, cada nível novo dá este prêmio.
const PREMIO_NIVEL := 100
const REPUTACAO_CONTENTE := 2
const REPUTACAO_SATISFEITO := 1

const NOME_ESPECIE := {"cao": "cão", "gato": "gato"}
const NOME_TEMPERAMENTO := {"calmo": "calmo", "brincalhao": "brincalhão", "territorial": "territorial"}
const NOME_ESPECIAL := {"": "", "remedio": "remédio", "dieta": "dieta especial"}
const NOME_PEDIDO := {"comida": "comida", "banho": "banho", "brincar": "brincar", "remedio": "remédio"}

const NOMES := [
	"Thor", "Mel", "Luna", "Bidu", "Nina", "Fred", "Amora", "Simba", "Pipoca", "Tobias",
	"Jade", "Farofa", "Cacau", "Romeu", "Pingo", "Lola", "Biscoito", "Frida", "Tapioca", "Chico",
]


## Os hóspedes dependem só da semente e do dia: recarregar a página não os troca.
static func gerar_hospedes(semente: int, dia: int, quantidade: int, com_vip := false) -> Array[Dictionary]:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([semente, dia])
	var nomes := NOMES.duplicate()
	var lista: Array[Dictionary] = []
	for i in quantidade:
		var nome: String = nomes.pop_at(sorteio.randi_range(0, nomes.size() - 1))
		var t := sorteio.randf()
		var temperamento := "calmo" if t < 0.5 else ("brincalhao" if t < 0.8 else "territorial")
		var especial := ""
		if dia >= DIA_ESPECIAIS and sorteio.randf() < 0.25:
			especial = "remedio" if sorteio.randf() < 0.5 else "dieta"
		var pedidos: Array[Dictionary] = [
			_pedido("comida", sorteio.randf_range(10, 25)),
			_pedido("banho", sorteio.randf_range(40, 130)),
			_pedido("brincar", sorteio.randf_range(40, 130)),
			_pedido("comida", sorteio.randf_range(150, 200)),
		]
		if especial == "remedio":
			pedidos.append(_pedido("remedio", sorteio.randf_range(30, 150)))
		var sujeiras: Array[float] = [sorteio.randf_range(30, 120)]
		if sorteio.randf() < 0.5:
			sujeiras.append(sorteio.randf_range(130, 210))
		var especie := "cao" if sorteio.randf() < 0.5 else "gato"
		var pelo := sorteio.randi_range(0, 4)
		lista.append({
			"nome": nome,
			"especie": especie,
			"temperamento": temperamento,
			"especial": especial,
			"pelo": pelo,
			"vip": sorteio.randf() < CHANCE_VIP and com_vip,
			"pedidos": pedidos,
			"sujeiras": sujeiras,
		})
	return lista


static func _pedido(tipo: String, hora: float) -> Dictionary:
	return {"tipo": tipo, "hora": hora, "estado": "futuro", "espera": 0.0}


static func se_estranham(a: Dictionary, b: Dictionary) -> bool:
	return a.especie != b.especie or a.temperamento == "territorial" or b.temperamento == "territorial"


static func diaria(hospede: Dictionary, itens: Array = []) -> int:
	var valor: float = DIARIA[hospede.especie] + (ADICIONAL_ESPECIAL if hospede.especial != "" else 0)
	if hospede.vip:
		valor *= FATOR_VIP
	if "estatua" in itens:
		valor *= 1.1
	return roundi(valor)


static func pagamento(hospede: Dictionary, satisfacao: float, itens: Array = []) -> int:
	var base := diaria(hospede, itens)
	if satisfacao >= 80.0:
		return roundi(base * (1.3 if "vasos" in itens else 1.2))
	if satisfacao >= 50.0:
		return base
	return roundi(base * 0.5)


static func reputacao(satisfacao: float) -> int:
	return REPUTACAO_CONTENTE if satisfacao >= 80.0 else (REPUTACAO_SATISFEITO if satisfacao >= 50.0 else 0)


## Reputação necessária para passar do nível dado ao seguinte.
static func reputacao_do_nivel(nivel: int) -> int:
	return 8 + 6 * nivel


static func nivel_de(o_que: String) -> int:
	return ITENS[o_que].nivel if ITENS.has(o_que) else NIVEL_DE.get(o_que, 1)


## Nomes do que um nível libera, para anunciar.
static func liberados_no_nivel(nivel: int) -> Array[String]:
	var nomes: Array[String] = []
	for id in NIVEL_DE:
		if NIVEL_DE[id] == nivel:
			nomes.append(NOME_LIBERADO[id] if NOME_LIBERADO.has(id) else FUNCIONARIOS[id].nome)
	for id in ITENS:
		if ITENS[id].nivel == nivel:
			nomes.append(ITENS[id].nome)
	return nomes
