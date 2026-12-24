class_name Regras
## Números e regras puras do jogo. Para ajustar o equilíbrio, mexa aqui.

const DURACAO_DIA := 300.0
const INTERVALO_CHEGADA := 10.0

const MOEDAS_INICIAIS := 200
const ESPACOS_INICIAIS := 4
const ESPACOS_MAXIMO := 8
const FUNCIONARIOS_MAXIMO := 2
const LIMITE_AREA := 3

const PRECO_SUPRIMENTO := {"racao": 5, "racao_especial": 10, "xampu": 5}
const PRECO_DIVISORIA := 80
const PRECO_BANHEIRA := 150
const PRECO_COMEDOURO := 200
const PRECO_ESPACO := 250

const DIARIA := {"cao": 60, "gato": 50}
const ADICIONAL_ESPECIAL := 15

const SATISFACAO_INICIAL := 70.0
const GANHO := {"comida": 8.0, "banho": 10.0, "brincar": 10.0, "remedio": 5.0}
const GANHO_BRINCAR_BRINCALHAO := 18.0
const TOLERANCIA_PEDIDO := 20.0
const PERDA_PEDIDO := 0.15
const PERDA_SUJEIRA := 0.1
const PERDA_VIZINHO := 0.1
const FATOR_CALMO := 0.7
const PERDA_CONFLITO := 20.0
const PERDA_ESPECIAL := 30.0
const RAIO_SUJEIRA := 3.2

const AVISO_CONFLITO := 5.0
const PAUSA_CONFLITO := 12.0
const TEMPO_BRINCAR := 12.0

const DURACAO := {"comida": 2.0, "banho": 6.0, "remedio": 2.0, "limpar": 1.5, "separar": 0.4}
const FATOR_FUNCIONARIO := 1.6
const VELOCIDADE_JOGADOR := 5.5
const VELOCIDADE_FUNCIONARIO := 3.0

const FUNCIONARIOS := {
	"tratador": {"nome": "Tratador", "salario": 40, "faz": "serve comida"},
	"banhista": {"nome": "Banhista", "salario": 40, "faz": "dá banho"},
	"monitor": {"nome": "Monitor", "salario": 50, "faz": "leva para brincar e separa"},
	"limpeza": {"nome": "Auxiliar de limpeza", "salario": 40, "faz": "limpa xixi e cocô"},
}

const NOME_ESPECIE := {"cao": "cão", "gato": "gato"}
const NOME_TEMPERAMENTO := {"calmo": "calmo", "brincalhao": "brincalhão", "territorial": "territorial"}
const NOME_ESPECIAL := {"": "", "remedio": "remédio", "dieta": "dieta especial"}
const NOME_PEDIDO := {"comida": "comida", "banho": "banho", "brincar": "brincar", "remedio": "remédio"}

const NOMES := [
	"Thor", "Mel", "Luna", "Bidu", "Nina", "Fred", "Amora", "Simba", "Pipoca", "Tobias",
	"Jade", "Farofa", "Cacau", "Romeu", "Pingo", "Lola", "Biscoito", "Frida", "Tapioca", "Chico",
]


## Os hóspedes dependem só da semente e do dia: recarregar a página não os troca.
static func gerar_hospedes(semente: int, dia: int, quantidade: int) -> Array[Dictionary]:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([semente, dia])
	var nomes := NOMES.duplicate()
	var lista: Array[Dictionary] = []
	for i in quantidade:
		var nome: String = nomes.pop_at(sorteio.randi_range(0, nomes.size() - 1))
		var t := sorteio.randf()
		var temperamento := "calmo" if t < 0.5 else ("brincalhao" if t < 0.8 else "territorial")
		var especial := ""
		if dia > 1 and sorteio.randf() < 0.25:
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
		lista.append({
			"nome": nome,
			"especie": "cao" if sorteio.randf() < 0.5 else "gato",
			"temperamento": temperamento,
			"especial": especial,
			"pelo": sorteio.randi_range(0, 4),
			"pedidos": pedidos,
			"sujeiras": sujeiras,
		})
	return lista


static func _pedido(tipo: String, hora: float) -> Dictionary:
	return {"tipo": tipo, "hora": hora, "estado": "futuro", "espera": 0.0}


static func se_estranham(a: Dictionary, b: Dictionary) -> bool:
	return a.especie != b.especie or a.temperamento == "territorial" or b.temperamento == "territorial"


static func diaria(hospede: Dictionary) -> int:
	return DIARIA[hospede.especie] + (ADICIONAL_ESPECIAL if hospede.especial != "" else 0)


static func pagamento(hospede: Dictionary, satisfacao: float) -> int:
	var base := diaria(hospede)
	if satisfacao >= 80.0:
		return roundi(base * 1.2)
	if satisfacao >= 50.0:
		return base
	return roundi(base * 0.5)
