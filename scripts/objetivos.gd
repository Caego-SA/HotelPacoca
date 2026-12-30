class_name Objetivos
## Objetivos curtos que se renovam: cumprir um sorteia outro na hora.

const ATIVOS := 3

const TEXTOS := {
	"refeicoes": "Sirva %d refeições",
	"banhos": "Dê %d banhos",
	"brincadeiras": "Leve %d pets para brincar",
	"limpezas": "Limpe %d sujeiras",
	"petiscos": "Dê %d petiscos",
	"contentes": "Deixe %d pets muito satisfeitos",
	"paz": "Dias sem nenhuma briga: %d",
	"recebido": "Receba %d moedas em um só dia",
	"especiais": "Agrade %d pets com necessidade especial",
	"carinhos": "Faça carinho %d vezes",
	"coracoes": "Ganhe %d corações de amizade",
	"vips": "Agrade %d hóspedes VIP",
	"vacinas": "Aplique %d vacinas",
	"tratamentos": "Cure %d pets doentes",
	"castracoes": "Castre %d pets",
	"emergencias": "Atenda %d emergências a tempo",
	"aulas": "Dê %d aulas de adestramento",
	"taxi": "Busque %d pets de táxi",
	"desafios": "Vença %d desafios do dia",
}


static func texto(o: Dictionary) -> String:
	return TEXTOS[o.tipo] % int(o.meta)


static func disponiveis(partida: Partida) -> Array[String]:
	var tipos: Array[String] = ["refeicoes", "banhos", "brincadeiras", "limpezas", "contentes", "paz", "recebido", "carinhos", "coracoes"]
	if partida.liberado("petisco"):
		tipos.append("petiscos")
	if partida.dia >= Regras.DIA_ESPECIAIS:
		tipos.append("especiais")
	if partida.liberado("vip"):
		tipos.append("vips")
	if "clinica" in partida.itens:
		tipos.append("vacinas")
	if "tratamento" in partida.itens:
		tipos.append("tratamentos")
	# Cada pet só é castrado uma vez: sem ninguém por castrar, o objetivo não teria fim.
	if "castracao" in partida.itens and partida.quantos_por_castrar() >= criar("castracoes", partida).meta:
		tipos.append("castracoes")
	if "pronto_socorro" in partida.itens:
		tipos.append("emergencias")
	if "adestramento" in partida.itens:
		tipos.append("aulas")
	if "taxi" in partida.itens:
		tipos.append("taxi")
	if partida.liberado("desafio"):
		tipos.append("desafios")
	return tipos


static func sortear(partida: Partida, evitar: Array) -> Dictionary:
	var tipos := disponiveis(partida).filter(func(t: String) -> bool: return not t in evitar)
	return criar(tipos.pick_random(), partida)


static func criar(tipo: String, partida: Partida) -> Dictionary:
	var nivel := mini(partida.nivel, Regras.NIVEL_OBJETIVOS)
	var meta := 1
	match tipo:
		"refeicoes": meta = 4 + nivel * 2
		"banhos", "brincadeiras": meta = 2 + nivel
		"limpezas": meta = 2 + nivel
		"carinhos": meta = 3 + nivel
		"coracoes": meta = 2 + nivel
		"taxi": meta = 3 + floori(nivel / 3.0)
		"petiscos": meta = 1 + nivel
		"contentes": meta = 2 + nivel
		"paz": meta = 1 + floori(nivel / 4.0)
		"recebido": meta = partida.quantos_hospedes() * 60
		"especiais": meta = 1 + floori(nivel / 4.0)
		"vips": meta = 1 + floori(nivel / 6.0)
		"vacinas", "aulas": meta = 1 + floori(nivel / 4.0)
		"tratamentos", "castracoes": meta = 1 + floori(nivel / 6.0)
		"emergencias", "desafios": meta = 1 + floori(nivel / 15.0)
	return {"tipo": tipo, "meta": meta, "feito": 0, "moedas": 20 + 5 * nivel, "reputacao": 4}
