class_name Regras
## Números e regras puras do jogo. Para ajustar o equilíbrio, mexa aqui.

const DURACAO_DIA := 360.0
const INTERVALO_CHEGADA := 16.0
## Até quando o último hóspede chega. Com a casa cheia, eles vêm mais juntos para o dia não estourar.
const ULTIMA_CHEGADA := 112.0
## O primeiro dia recebe 2 pets, e cada dia seguinte mais um, até encher os espaços.
const HOSPEDES_NO_PRIMEIRO_DIA := 2
const DIA_ESPECIAIS := 3

## Estadias: com essa chance, um pet de qualquer espécie fica de 2 dias até ESTADIA_MAXIMA
## e dorme no hotel. Os outros passam só um dia.
const DIA_ESTADIAS := 2
const CHANCE_ESTADIA := 0.4
const ESTADIA_MAXIMA := 4
## Parte dos espaços que as estadias longas podem ocupar, para sempre chegar gente nova.
const PARTE_ESTADIAS := 0.5
## Quanto a noite de sono aproxima a satisfação do hóspede da inicial.
const DESCANSO_NOITE := 0.5
## Segundos que a noite dura na tela.
const DURACAO_NOITE := 60.0
## Segundos que a ronda para diante de cada hóspede que dorme.
const PAUSA_RONDA := 4.0
## Chamados da noite. Os de `pet` acordam um hóspede e, atendidos, aumentam a satisfação com que ele
## amanhece; os outros são pela casa e rendem moedas. Quem não é atendido volta a dormir, sem perda.
const CHAMADOS := {
	"pesadelo": {"pet": true, "acao": "Acalmar %s", "aviso": "%s teve um pesadelo"},
	"sede": {"pet": true, "acao": "Dar água para %s", "aviso": "%s acordou com sede"},
	"frio": {"pet": true, "acao": "Cobrir %s", "aviso": "%s está com frio"},
	"telefone": {"pet": false, "acao": "Atender o telefone", "aviso": "O telefone da recepção está tocando"},
	"torneira": {"pet": false, "acao": "Fechar a torneira", "aviso": "A torneira do banho está pingando"},
}
const CHAMADOS_DE_PETS := 5
const CHAMADOS_DA_CASA := 2
const TEMPO_CHAMADO := 14.0
const GANHO_CHAMADO := 8.0
const MOEDAS_CHAMADO := 15

const MOEDAS_INICIAIS := 200
const ESPACOS_INICIAIS := 4
## Os espaços do prédio, e o total com os da ala oeste.
const ESPACOS_PREDIO := 8
const ESPACOS_MAXIMO := 12
const FUNCIONARIOS_MAXIMO := 2
const LIMITE_AREA := 3

const PRECO_SUPRIMENTO := {"racao": 5, "racao_especial": 10, "xampu": 5, "petisco": 6, "sementes": 5, "vacina": 15, "kit": 25}
const PRECO_DIVISORIA := 80
const PRECO_COMEDOURO := 200
const PRECO_ESPACO := 250

const DIARIA := {"cao": 60, "gato": 50, "passaro": 70, "hamster": 60}
const ADICIONAL_ESPECIAL := 15
const FATOR_VIP := 2.0
const CHANCE_VIP := 0.2

const SATISFACAO_INICIAL := 70.0
const GANHO := {"comida": 8.0, "agua": 5.0, "banho": 10.0, "brincar": 10.0, "remedio": 5.0, "petisco": 12.0, "biscoito": 20.0, "carinho": 4.0,
	"vacina": 3.0, "tratamento": 10.0, "castracao": 6.0, "emergencia": 15.0, "aula": 8.0}
const GANHO_BRINCAR_BRINCALHAO := 18.0
const TOLERANCIA_PEDIDO := 35.0
const PERDA_PEDIDO := 0.12
const PERDA_SUJEIRA := 0.1
const PERDA_VIZINHO := 0.1
const FATOR_CALMO := 0.7
const PERDA_CONFLITO := 20.0
const PERDA_ESPECIAL := 30.0
const RAIO_SUJEIRA := 3.2

## Segundos que o pet passa no pote e no banheiro do seu espaço.
const TEMPO_COMER := 2.5
const TEMPO_BEBER := 2.0
const TEMPO_BANHEIRO := 2.0
## A sede vem uma vez por dia, entre as duas refeições: segundos contados da chegada ou do amanhecer.
const SEDE_DE := 60.0
const SEDE_ATE := 140.0
## Quanto ele segura a vontade se for tirado do espaço a caminho do banheiro.
const TEMPO_SEGURAR := 6.0

const AVISO_CONFLITO := 6.0
const AVISO_CONFLITO_MUSICA := 10.0
const PAUSA_CONFLITO := 12.0
const TEMPO_BRINCAR := 12.0
## Segundos de cada carinho da máquina, que dá em seguida todos os que faltam para o limite do dia.
const TEMPO_MAQUINA := 1.2

const DURACAO := {"comida": 1.5, "agua": 1.2, "banho": 4.5, "remedio": 1.5, "limpar": 1.0, "separar": 0.4, "carinho": 1.2,
	"vacina": 2.5, "tratamento": 5.0, "castracao": 6.0, "emergencia": 5.0, "aula": 7.0,
	"pesadelo": 1.5, "sede": 1.2, "frio": 1.2, "telefone": 1.5, "torneira": 1.2,
	"ovos": 2.0, "leite": 3.0, "la": 3.0, "colheita": 2.5, "trufas": 2.5,
	"carne_boi": 1.5, "frango": 1.5, "carne_porco": 1.5, "peixe": 4.0, "milho": 3.0, "trigo": 3.0, "moer": 5.0, "entregar": 2.5,
	"fazer_racao": 5.0, "fazer_biscoito": 5.0, "fazer_sache": 5.0}
const FATOR_FUNCIONARIO := 1.6
const VELOCIDADE_JOGADOR := 4.5
const FATOR_TENIS := 1.25
const VELOCIDADE_FUNCIONARIO := 3.0
## O aspirador robô não cobra salário, mas é mais lento que o auxiliar de limpeza.
const VELOCIDADE_ASPIRADOR := 1.8
const FATOR_ASPIRADOR := 3.0

## Acontecimentos: do dia 2 em diante, cada ciclo passa por todos, em ordem sorteada.
const EVENTOS := {
	"calmo": {"nome": "Dia tranquilo", "faz": "Tudo como de costume."},
	"sol": {"nome": "Dia de sol", "faz": "Brincar agrada muito mais."},
	"chuva": {"nome": "Dia de chuva", "faz": "Os pets sujam mais, e o banho agrada muito mais."},
	"festa": {"nome": "Festa na área comum", "faz": "Cabem 5 pets, e cada brincadeira rende 10 moedas."},
	"feira": {"nome": "Dia de feira", "faz": "Suprimentos pela metade do preço."},
	"fiscal": {"nome": "Visita do fiscal", "faz": "Termine o dia sem sujeira e ganhe 80 moedas."},
}
const GANHO_EVENTO := {"sol": {"brincar": 10.0}, "chuva": {"banho": 10.0}}
const LIMITE_AREA_FESTA := 5
const MOEDAS_FESTA := 10
const MOEDAS_FISCAL := 80
const REPUTACAO_FISCAL := 3
## Segundos depois da chegada em que cada pet suja de novo nos dias de chuva.
const SUJEIRA_CHUVA := 220.0

## Temperatura, em graus. A de dentro começa agradável e vai ficando igual à de fora, a não ser que
## o jogador ligue o ar: -1 esfria, 0 desliga e 1 aquece. O ar é forte e, esquecido ligado, passa do ponto.
const TEMPERATURA_INICIAL := 22.0
const CONFORTO_DE := 19.0
const CONFORTO_ATE := 25.0
## Segundos que o hotel demora para acompanhar a temperatura de fora.
const DEMORA_CLIMA := 130.0
## Graus por segundo que o ar soma ou tira.
const FORCA_DO_AR := 0.24
## Satisfação perdida por segundo a cada grau fora do conforto, e o limite dela.
const PERDA_POR_GRAU := 0.05
const PERDA_TEMPERATURA_MAXIMA := 0.3
## Quanto faz lá fora no meio do dia. O primeiro dia é ameno, para aprender sem pressa;
## sol e chuva têm a sua temperatura, e os outros dias sorteiam uma da lista.
const FORA_NO_PRIMEIRO_DIA := 27.0
const FORA_NO_EVENTO := {"sol": 35.0, "chuva": 11.0}
const FORA_SORTEADA := [7.0, 12.0, 23.0, 30.0, 34.0]
## De quanto a manhã e o fim da tarde são mais frescos do que o meio do dia.
const QUEDA_DO_DIA := 4.0

## Amizade: um coração por dia muito satisfeito, e outro para quem ganhou todos os carinhos.
const CORACOES_MAXIMO := 5
const CARINHOS_POR_DIA := 3
const PAUSA_CARINHO := 30.0
const GORJETA_POR_CORACAO := 0.04
const PRESENTE_MELHOR_AMIGO := 50
const CHANCE_VOLTAR := 0.35
## Enfeites que o álbum libera pela soma de corações.
const PREMIOS_ALBUM := {
	"bandeirinhas": {"nome": "Bandeirinhas no jardim", "coracoes": 5},
	"canteiro": {"nome": "Canteiro de girassóis", "coracoes": 15},
	"lampioes": {"nome": "Lampiões na entrada", "coracoes": 30},
	"arco": {"nome": "Arco de flores no portão", "coracoes": 60},
	"coreto": {"nome": "Casinha dourada no jardim", "coracoes": 100},
}

## Cada serviço gasta um suprimento, é pago à parte da diária e acontece na mesa da sua sala.
const SERVICOS := {
	"vacina": {"sala": "clinica", "suprimento": "vacina", "valor": 45, "reputacao": 1, "acao": "Vacinar %s"},
	"tratamento": {"sala": "clinica", "suprimento": "kit", "valor": 90, "reputacao": 1, "acao": "Tratar %s"},
	"emergencia": {"sala": "clinica", "suprimento": "kit", "valor": 160, "reputacao": 2, "acao": "Socorrer %s"},
	"castracao": {"sala": "castracao", "suprimento": "kit", "valor": 130, "reputacao": 2, "acao": "Castrar %s"},
}
const NOME_SALA := {"clinica": "a clínica", "castracao": "a sala de castração"}
## Suprimentos que dependem de uma compra: qualquer uma da lista os traz ao jogo. Os que não têm preço
## em PRECO_SUPRIMENTO não estão à venda: só a fábrica os faz.
const SUPRIMENTO_EXIGE := {"vacina": ["clinica"], "kit": ["tratamento", "castracao"], "sementes": ["viveiro", "toca"],
	"biscoito": ["fabrica"], "sache": ["fabrica"]}
## Dias até a vacina vencer. Quem está em dia adoece menos e não pega doença dos outros.
const VALIDADE_VACINA := 10
const VACINAS_POR_DIA := 3
const DOENTES_POR_DIA := 2
const CHANCE_DOENTE := 0.3
const CHANCE_DOENTE_VACINADO := 0.08
const CHANCE_EMERGENCIA := 0.6
const PRAZO_EMERGENCIA := 60.0
const PERDA_EMERGENCIA := 25.0
## Segundos com um doente na área comum até o outro pet adoecer.
const TEMPO_CONTAGIO := 10.0
## Castração: acontece uma vez na vida de cada cão ou gato. Depois dela, o territorial não disputa mais
## território e o pet suja no máximo uma vez por dia.
const ESPECIES_CASTRADAS := ["cao", "gato"]
const CASTRACOES_POR_DIA := 2
const CHANCE_CASTRACAO := 0.35
## Dias, depois do da cirurgia, em que quem continua no hotel ainda usa o colar e fica de repouso.
const DIAS_DE_REPOUSO := 1
## O que o pet deixa de pedir enquanto está de repouso.
const PARADO_NO_REPOUSO := ["banho", "brincar", "aula"]

## Escola de adestramento: cada aula ensina um truque e é paga à parte. No último, o pet se forma
## e não se estranha com mais ninguém. Depois disso ele só treina de vez em quando.
const TRUQUES := ["sentar", "dar a pata", "rolar"]
const ESPECIES_NA_ESCOLA := ["cao", "gato"]
const VALOR_AULA := 45
const REPUTACAO_AULA := 1
const PREMIO_FORMATURA := 120
const AULAS_POR_DIA := 3
const CHANCE_AULA := 0.6
const CHANCE_AULA_FORMADO := 0.2

## A fazenda: cada lugar dá uma colheita por dia, que vai para o carrinho.
const COLHEITAS := {
	"ovos": {"acao": "Recolher os ovos", "feito": "Ovos recolhidos"},
	"leite": {"acao": "Buscar o leite", "feito": "Leite recolhido"},
	"la": {"acao": "Tosquiar as ovelhas", "feito": "Ovelhas tosquiadas"},
	"colheita": {"acao": "Colher a horta", "feito": "Horta colhida"},
	"trufas": {"acao": "Juntar as trufas dos porcos", "feito": "Trufas recolhidas"},
	"carne_boi": {"acao": "Pegar a carne de boi", "feito": "Carne de boi no carrinho"},
	"frango": {"acao": "Pegar a carne de frango", "feito": "Carne de frango no carrinho"},
	"carne_porco": {"acao": "Pegar a carne de porco", "feito": "Carne de porco no carrinho"},
	"peixe": {"acao": "Pescar os peixes", "feito": "Peixes pescados"},
	"milho": {"acao": "Colher o milho", "feito": "Milho colhido"},
	"trigo": {"acao": "Colher o trigo", "feito": "Trigo colhido"},
}
## O que a distribuição paga por produto, no fim do dia: todos juntos rendem 500 moedas.
## O trigo não está aqui porque só é vendido como farinha, depois de passar pelo moinho.
const PRODUTOS := {
	"ovos": 30, "leite": 50, "la": 60, "colheita": 70, "trufas": 90,
	"carne_boi": 40, "frango": 20, "carne_porco": 30, "peixe": 30, "milho": 30, "farinha": 50,
}
const TRABALHOS := {"moer": "Moer o trigo no moinho", "entregar": "Entregar a carga na distribuição"}
const NOME_PRODUTO := {
	"ovos": "ovos", "leite": "leite", "la": "lã", "colheita": "verduras", "trufas": "trufas",
	"carne_boi": "carne de boi", "frango": "frango", "carne_porco": "carne de porco", "peixe": "peixe", "milho": "milho", "farinha": "farinha",
}
## A fábrica troca o que iria para a distribuição por comida para os pets. Cada receita sai uma vez por dia,
## vai direto para o estoque e não divide ingredientes com as outras.
## O biscoito é um petisco melhor; o sachê deixa a satisfação do pet no máximo.
const RECEITAS := {
	"fazer_racao": {"usa": ["milho", "frango"], "da": "racao", "quantos": 12, "acao": "Fazer ração", "nome": "ração", "unidades": "porções de ração", "feito": "A ração de hoje já foi feita"},
	"fazer_biscoito": {"usa": ["farinha", "ovos"], "da": "biscoito", "quantos": 6, "acao": "Fazer biscoitos", "nome": "biscoitos", "unidades": "biscoitos", "feito": "Os biscoitos de hoje já foram feitos"},
	"fazer_sache": {"usa": ["carne_boi", "peixe"], "da": "sache", "quantos": 6, "acao": "Fazer sachês", "nome": "sachês", "unidades": "sachês", "feito": "Os sachês de hoje já foram feitos"},
}
const SATISFACAO_MAXIMA := 100.0

## O táxi busca os pets em casa, pela rota que o jogador traça na preparação. A cidade é uma grade de
## esquinas, com o hotel embaixo, no meio. Quem passa pouco tempo a bordo chega contente; quem dá
## a volta toda chega cansado.
const CIDADE := Vector2i(9, 5)
const HOTEL_NA_CIDADE := Vector2i(4, 4)
## Quantas ruas separam do hotel a casa mais próxima.
const CASA_MAIS_PERTO := 2
const RUAS_COM_TRANSITO := 14
const MINUTOS_RUA := 1
const MINUTOS_TRANSITO := 3
const LUGARES_TAXI := 4
## Quantos minutos a rota pode ter, com a volta.
const TANQUE_TAXI := 30
const TARIFA_TAXI := 20
const GASOLINA_POR_MINUTO := 1
const PASSEIO_CURTO := 10
const GANHO_PASSEIO := 8.0
const PERDA_PASSEIO := 5.0
## Segundos do dia que cada minuto de rota demora: com o tanque todo, o táxi volta antes do último tutor.
const SEGUNDOS_POR_MINUTO := 3.0

## Desafio do dia: o jogador aposta antes de abrir e recebe o prêmio se cumprir.
const DESAFIOS := {
	"paz": {"nome": "Nenhuma briga hoje", "aposta": 100, "premio": 250, "reputacao": 4},
	"pontual": {"nome": "Nenhum pedido espera mais de 1 minuto", "aposta": 200, "premio": 600, "reputacao": 8},
	"contentes": {"nome": "Todos os pets terminam o dia com 80 ou mais", "aposta": 150, "premio": 400, "reputacao": 6},
	"sozinho": {"nome": "Um dia sem funcionários", "aposta": 200, "premio": 600, "reputacao": 8},
	"carinhoso": {"nome": "Todos os carinhos em 5 pets", "aposta": 150, "premio": 400, "reputacao": 6},
}
const ESPERA_PONTUAL := 60.0
const PETS_CARINHOSO := 5

## Bichos que só chegam depois da compra que prepara os espaços para eles.
## Os nomes são à parte, para caberem no álbum mesmo de quem já conheceu todos os cães e gatos.
const ESPECIES_NOVAS := {
	"passaro": {"item": "viveiro", "nomes": ["Piu", "Kiwi", "Tico", "Canela", "Assobio", "Manga", "Pitico", "Céu", "Girassol", "Pena"]},
	"hamster": {"item": "toca", "nomes": ["Bolota", "Amendoim", "Pompom", "Faísca", "Rolinho", "Migalha", "Pitoco", "Avelã", "Cookie", "Noz"]},
}
## Chance de cada hóspede do dia ser de uma espécie nova, e quantos dela podem vir no mesmo dia.
const CHANCE_ESPECIE_NOVA := 0.2
const ESPECIE_NOVA_POR_DIA := 2

const FUNCIONARIOS := {
	"tratador": {"nome": "Tratador", "salario": 40, "faz": "serve comida e água"},
	"banhista": {"nome": "Banhista", "salario": 40, "faz": "dá banho"},
	"monitor": {"nome": "Monitor", "salario": 50, "faz": "leva para brincar e separa"},
	"limpeza": {"nome": "Auxiliar de limpeza", "salario": 40, "faz": "limpa xixi e cocô"},
	"veterinario": {"nome": "Veterinário", "salario": 90, "faz": "atende na clínica e castra", "exige": "clinica"},
	"adestrador": {"nome": "Adestrador", "salario": 80, "faz": "dá aulas na escola", "exige": "adestramento"},
}

## Compras únicas. Cada uma aparece na loja quando o hotel chega ao nível.
## `exige` é o item que precisa ser comprado antes, e `espacos`, quantos já devem estar abertos. `anexo` põe o item na parte de expansão da loja.
const ITENS := {
	"tenis": {"nome": "Tênis confortável", "faz": "você anda 25% mais rápido", "preco": 100, "nivel": 3},
	"banheira": {"nome": "Banheira melhor", "faz": "banho na metade do tempo", "preco": 150, "nivel": 4},
	"taxi": {"nome": "Táxi do hotel", "faz": "busca até 4 pets em casa, pela rota que você traça", "preco": 300, "nivel": 4},
	"caminhas": {"nome": "Caminhas macias", "faz": "nos espaços, a satisfação cai mais devagar", "preco": 180, "nivel": 5},
	"aspirador": {"nome": "Aspirador robô", "faz": "limpa sozinho xixi e cocô, sem salário, mas devagar", "preco": 350, "nivel": 5},
	"viveiro": {"nome": "Viveiro para pássaros", "faz": "chegam pássaros, com diária de 70 moedas", "preco": 300, "nivel": 6},
	"carinho": {"nome": "Máquina de carinho", "faz": "na área comum, dá 3 carinhos seguidos em um pet por vez", "preco": 250, "nivel": 6},
	"tunel": {"nome": "Túnel de brincar", "faz": "brincadeira na metade do tempo", "preco": 200, "nivel": 7},
	"vasos": {"nome": "Vasos de plantas", "faz": "a gorjeta sobe de 20% para 30%", "preco": 220, "nivel": 7},
	"musica": {"nome": "Música calma", "faz": "mais tempo para separar os pets", "preco": 200, "nivel": 8},
	"ala": {"nome": "Ala das caminhas", "faz": "abre lugar para mais 4 espaços, com cama para mais 4 pets", "preco": 900, "nivel": 7, "espacos": 8, "anexo": true},
	"terreno": {"nome": "Terreno ao lado", "faz": "abre espaço para os anexos e dá mais 1 vaga de funcionário", "preco": 800, "nivel": 8, "anexo": true},
	"adestramento": {"nome": "Escola de adestramento", "faz": "pets pedem aulas de 45 moedas, e quem se forma não briga mais", "preco": 1000, "nivel": 9, "exige": "terreno", "anexo": true},
	"fonte": {"nome": "Fonte de água", "faz": "os pets já chegam mais felizes", "preco": 350, "nivel": 9},
	"toca": {"nome": "Toca para hamsters", "faz": "chegam hamsters, que não precisam de banho", "preco": 400, "nivel": 9},
	"estatua": {"nome": "Estátua dourada", "faz": "todas as diárias sobem 10%", "preco": 700, "nivel": 10},
	"clinica": {"nome": "Clínica veterinária", "faz": "pets pedem vacina, e cada uma rende 45 moedas", "preco": 1000, "nivel": 11},
	"parque": {"nome": "Parque dos pets", "faz": "um segundo lugar para brincar, longe da área comum", "preco": 2000, "nivel": 12, "exige": "terreno", "anexo": true},
	"tratamento": {"nome": "Sala de tratamento", "faz": "chegam pets doentes, e cada cura rende 90 moedas", "preco": 1800, "nivel": 13, "exige": "clinica"},
	"castracao": {"nome": "Sala de castração", "faz": "cães e gatos pedem castração, e cada uma rende 130 moedas", "preco": 2000, "nivel": 14},
	"sala_equipe": {"nome": "Sala da equipe", "faz": "mais 1 vaga de funcionário", "preco": 2500, "nivel": 15},
	"pronto_socorro": {"nome": "Pronto-socorro", "faz": "emergências com tempo contado, 160 moedas cada", "preco": 3000, "nivel": 16, "exige": "tratamento"},
	"equipamento": {"nome": "Equipamento moderno", "faz": "atendimento na clínica na metade do tempo", "preco": 3000, "nivel": 17, "exige": "clinica"},
	"purificador": {"nome": "Purificador de ar", "faz": "doença não passa mais na área comum", "preco": 3500, "nivel": 18, "exige": "tratamento"},
	"recuperacao": {"nome": "Cantinho da recuperação", "faz": "ser atendido na clínica agrada o dobro", "preco": 4000, "nivel": 19, "exige": "clinica"},
	"estrelas": {"nome": "Placa de cinco estrelas", "faz": "todas as diárias sobem mais 15%", "preco": 8000, "nivel": 20},
	"fazenda": {"nome": "Fazenda", "faz": "carnes, peixe, plantações e moinho, com até 500 moedas por dia", "preco": 3000, "nivel": 20, "exige": "terreno", "anexo": true},
	"fabrica": {"nome": "Fábrica", "faz": "transforma a colheita em ração, biscoito e sachê, que deixa a felicidade no máximo", "preco": 3500, "nivel": 20, "exige": "fazenda", "anexo": true},
}

## Itens que saíram do jogo e o que ganhou, no lugar, quem já os tinha comprado.
const ITENS_TROCADOS := {"carrinho": "carinho"}

## Nível em que o resto é liberado. O que não está aqui nem em ITENS vale desde o começo.
const NIVEL_DE := {
	"petisco": 2, "limpeza": 2, "espaco": 3, "tratador": 4, "vip": 5,
	"comedouro": 6, "banhista": 6, "monitor": 8, "adestrador": 10, "desafio": 12, "veterinario": 14,
}
const NOME_LIBERADO := {
	"petisco": "Petiscos", "espaco": "Novos espaços", "vip": "Hóspedes VIP", "comedouro": "Comedouro automático",
	"desafio": "Desafio do dia",
}
const NIVEL_FINAL := 20
## Daqui em diante, a loja só anuncia o que está a até 3 níveis de distância.
const NIVEL_AVANCADO := 10
## Depois do último desbloqueio, cada nível novo dá este prêmio.
const PREMIO_NIVEL := 100
## Daqui em diante, as metas e os prêmios dos objetivos param de crescer: no nível 100, seriam 204 refeições.
const NIVEL_OBJETIVOS := 30
## O código que libera de graça tudo o que se compra uma vez só e leva o hotel a este nível.
const CODIGO := "hotel"
const NIVEL_CODIGO := 100
const REPUTACAO_CONTENTE := 2
const REPUTACAO_SATISFEITO := 1

const NOME_ESPECIE := {"cao": "cão", "gato": "gato", "passaro": "pássaro", "hamster": "hamster"}
const NOME_TEMPERAMENTO := {"calmo": "calmo", "brincalhao": "brincalhão", "territorial": "territorial"}
const NOME_ESPECIAL := {"": "", "remedio": "remédio", "dieta": "dieta especial"}
const NOME_PEDIDO := {"comida": "comida", "agua": "água", "banho": "banho", "brincar": "brincar", "remedio": "remédio",
	"vacina": "vacina", "tratamento": "tratamento", "castracao": "castração", "emergencia": "socorro urgente", "aula": "aula"}

const NOMES := [
	"Thor", "Mel", "Luna", "Bidu", "Nina", "Fred", "Amora", "Simba", "Pipoca", "Tobias",
	"Jade", "Farofa", "Cacau", "Romeu", "Pingo", "Lola", "Biscoito", "Frida", "Tapioca", "Chico",
	"Jujuba", "Bento", "Pudim", "Kiara", "Floco", "Dengo", "Mingau", "Zeca", "Belinha", "Quindim",
]


## O número com um ponto a cada três algarismos, como 10.000.000.
static func com_pontos(n: int) -> String:
	var texto := str(absi(n))
	for i in range(texto.length() - 3, 0, -3):
		texto = texto.insert(i, ".")
	return "-" + texto if n < 0 else texto


static func evento(semente: int, dia: int) -> String:
	if dia < 2:
		return "calmo"
	var tamanho := EVENTOS.size()
	@warning_ignore("integer_division")
	var ciclo := (dia - 2) / tamanho
	var ordem := _ordem_eventos(semente, ciclo)
	# O mesmo acontecimento não cai em dois dias seguidos na troca de ciclo.
	# Trocar só os dois primeiros mantém o último, que o ciclo seguinte consulta.
	if ciclo > 0 and ordem[0] == _ordem_eventos(semente, ciclo - 1)[-1]:
		ordem.insert(1, ordem.pop_front())
	return ordem[(dia - 2) % tamanho]


## A temperatura de fora no meio do dia. Depende só da semente e do dia, como o acontecimento.
static func previsao(semente: int, dia: int) -> float:
	if dia < 2:
		return FORA_NO_PRIMEIRO_DIA
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash(["temperatura", semente, dia])
	return FORA_NO_EVENTO.get(evento(semente, dia), FORA_SORTEADA[sorteio.randi_range(0, FORA_SORTEADA.size() - 1)])


## A temperatura de fora na parte dada do dia, de 0 a 1.
static func temperatura_fora(semente: int, dia: int, parte: float) -> float:
	return previsao(semente, dia) - QUEDA_DO_DIA * (1.0 - sin(PI * clampf(parte, 0.0, 1.0)))


## A temperatura de dentro depois de `dt` segundos com o ar no modo dado.
static func temperatura_dentro(dentro: float, fora: float, ar: int, dt: float) -> float:
	return dentro + ((fora - dentro) / DEMORA_CLIMA + ar * FORCA_DO_AR) * dt


## Quantos graus passa do conforto: positivo no calor, negativo no frio e 0 quando está agradável.
static func graus_de_incomodo(temperatura: float) -> float:
	return maxf(0.0, temperatura - CONFORTO_ATE) + minf(0.0, temperatura - CONFORTO_DE)


static func perda_temperatura(temperatura: float) -> float:
	return minf(PERDA_TEMPERATURA_MAXIMA, absf(graus_de_incomodo(temperatura)) * PERDA_POR_GRAU)


static func _ordem_eventos(semente: int, ciclo: int) -> Array:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash(["evento", semente, ciclo])
	var restam := EVENTOS.keys()
	var ordem := []
	while not restam.is_empty():
		ordem.append(restam.pop_at(sorteio.randi_range(0, restam.size() - 1)))
	return ordem


## Os hóspedes dependem só da semente, do dia e dos clientes: recarregar a página não os troca.
## `clientes` guarda quem já veio, pelo nome: o mesmo nome é sempre o mesmo pet.
## `no_hotel` traz os nomes de quem dormiu no hotel e por isso não pode chegar de novo.
static func gerar_hospedes(semente: int, dia: int, quantidade: int, com_vip := false, clientes := {}, no_hotel := []) -> Array[Dictionary]:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([semente, dia])
	var nomes := NOMES.filter(func(n: String) -> bool: return not n in no_hotel)
	var lista: Array[Dictionary] = []
	for i in quantidade:
		var nome: String = nomes.pop_at(sorteio.randi_range(0, nomes.size() - 1))
		# Um sorteio à parte, para os clientes não mudarem o resto da estadia.
		var volta := RandomNumberGenerator.new()
		volta.seed = hash([semente, dia, i, "volta"])
		if volta.randf() < CHANCE_VOLTAR and not clientes.has(nome):
			var amigos := clientes.keys().filter(func(c: String) -> bool:
				return c in nomes and clientes[c].coracoes > 0 and clientes[c].ultimo < dia - 1)
			amigos.sort()  # O jogo salvo não guarda a ordem de chegada.
			if not amigos.is_empty():
				nomes.append(nome)
				nome = amigos[volta.randi_range(0, amigos.size() - 1)]
				nomes.erase(nome)
		var t := sorteio.randf()
		var temperamento := "calmo" if t < 0.5 else ("brincalhao" if t < 0.8 else "territorial")
		var especial := ""
		if dia >= DIA_ESPECIAIS and sorteio.randf() < 0.25:
			especial = "remedio" if sorteio.randf() < 0.5 else "dieta"
		var cliente: Dictionary = clientes.get(nome, {})
		temperamento = cliente.get("temperamento", temperamento)
		especial = cliente.get("especial", especial)
		var rotina := _rotina(sorteio, especial)
		var especie := "cao" if sorteio.randf() < 0.5 else "gato"
		var pelo := sorteio.randi_range(0, 4)
		especie = cliente.get("especie", especie)
		lista.append({
			"nome": nome,
			"visitas": cliente.get("visitas", 0),
			"coracoes": cliente.get("coracoes", 0),
			"especie": especie,
			"temperamento": temperamento,
			"especial": especial,
			"pelo": cliente.get("pelo", pelo),
			"vip": sorteio.randf() < CHANCE_VIP and com_vip,
			"pedidos": rotina.pedidos,
			"sujeiras": rotina.sujeiras,
			"dias": _dias_de_estadia(semente, dia, i),
			"dia_da_estadia": 1,
		})
	return lista


## O que um pet pede e suja em um dia, com as horas contadas da chegada ou do amanhecer.
static func _rotina(sorteio: RandomNumberGenerator, especial: String) -> Dictionary:
	# Um sorteio à parte, para a sede não mudar quem chega nem a hora do resto.
	var sede := RandomNumberGenerator.new()
	sede.seed = hash([sorteio.state, "agua"])
	var pedidos: Array[Dictionary] = [
		_pedido("comida", sorteio.randf_range(10, 25)),
		_pedido("banho", sorteio.randf_range(40, 130)),
		_pedido("brincar", sorteio.randf_range(40, 130)),
		_pedido("comida", sorteio.randf_range(150, 200)),
	]
	if especial == "remedio":
		pedidos.append(_pedido("remedio", sorteio.randf_range(30, 150)))
	pedidos.append(_pedido("agua", sede.randf_range(SEDE_DE, SEDE_ATE)))
	var sujeiras: Array[float] = [sorteio.randf_range(30, 120)]
	if sorteio.randf() < 0.5:
		sujeiras.append(sorteio.randf_range(130, 210))
	return {"pedidos": pedidos, "sujeiras": sujeiras}


## Um sorteio à parte, para as estadias não mudarem quem chega nem o que pede.
static func _dias_de_estadia(semente: int, dia: int, i: int) -> int:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([semente, dia, i, "estadia"])
	if dia < DIA_ESTADIAS or sorteio.randf() >= CHANCE_ESTADIA:
		return 1
	return sorteio.randi_range(2, ESTADIA_MAXIMA)


## O hóspede que dormiu no hotel, com a rotina de um novo dia.
static func acordar(hospedado: Dictionary, semente: int, dia: int, clientes := {}) -> Dictionary:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([semente, dia, hospedado.nome, "acordar"])
	var h := hospedado.duplicate()
	h.merge(_rotina(sorteio, h.especial))
	_dispensar_banho(h)
	var cliente: Dictionary = clientes.get(h.nome, {})
	h.visitas = cliente.get("visitas", 0)
	h.coracoes = cliente.get("coracoes", 0)
	return h


## O que acontece na noite, em ordem: {tipo, hora, nome}. `nome` é o do pet que acorda, ou "".
static func chamados_da_noite(nomes: Array, semente: int, dia: int) -> Array[Dictionary]:
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash([semente, dia, "chamados"])
	var lista: Array[Dictionary] = []
	var dos_pets := ["pesadelo", "sede", "frio"]
	var primeiro := sorteio.randi_range(0, 2)
	if not nomes.is_empty():
		for i in CHAMADOS_DE_PETS:
			lista.append({"tipo": dos_pets[(primeiro + i) % 3], "nome": nomes[i % nomes.size()]})
	var da_casa := ["telefone", "torneira"]
	for i in CHAMADOS_DA_CASA:
		lista.insert(sorteio.randi_range(0, lista.size()), {"tipo": da_casa[i], "nome": ""})
	# Divididos pela noite, com folga no começo e tempo de atender o último.
	var trecho := (DURACAO_NOITE - 6.0 - TEMPO_CHAMADO) / lista.size()
	for i in lista.size():
		lista[i].hora = 6.0 + trecho * (i + sorteio.randf_range(0.0, 0.6))
	return lista


static func dorme_no_hotel(hospede: Dictionary) -> bool:
	return hospede.dia_da_estadia < hospede.dias


static func satisfacao_ao_acordar(satisfacao: float) -> int:
	return roundi(lerpf(satisfacao, SATISFACAO_INICIAL, DESCANSO_NOITE))


## Troca alguns hóspedes do dia por pássaros e hamsters, se o hotel já os recebe.
## Usa um sorteio à parte: a compra não muda os outros hóspedes, a hora dos pedidos nem as estadias.
## `no_hotel` traz os nomes de quem dormiu no hotel e por isso não pode chegar de novo.
static func trazer_especies_novas(hospedes: Array[Dictionary], semente: int, dia: int, itens: Array, clientes := {}, no_hotel := []) -> void:
	var trocados := {}
	for especie: String in ESPECIES_NOVAS:
		var nova: Dictionary = ESPECIES_NOVAS[especie]
		if not nova.item in itens:
			continue
		var lugares: Array[int] = []
		for i in hospedes.size():
			var sorteio := RandomNumberGenerator.new()
			sorteio.seed = hash([semente, dia, i, especie])
			if sorteio.randf() < CHANCE_ESPECIE_NOVA and not trocados.has(i) and lugares.size() < ESPECIE_NOVA_POR_DIA:
				lugares.append(i)
		# Logo depois da compra, o primeiro vem com certeza.
		if lugares.is_empty() and not nova.nomes.any(func(n: String) -> bool: return clientes.has(n)):
			for i in range(hospedes.size() - 1, -1, -1):
				if not trocados.has(i):
					lugares.append(i)
					break
		var nomes: Array = nova.nomes.filter(func(n: String) -> bool: return not n in no_hotel)
		for i in lugares:
			trocados[i] = true
			var sorteio := RandomNumberGenerator.new()
			sorteio.seed = hash([semente, dia, i, especie, "quem"])
			_trocar_hospede(hospedes[i], especie, nomes.pop_at(sorteio.randi_range(0, nomes.size() - 1)), sorteio, clientes)


static func _trocar_hospede(h: Dictionary, especie: String, nome: String, sorteio: RandomNumberGenerator, clientes: Dictionary) -> void:
	var t := sorteio.randf()
	var pelo := sorteio.randi_range(0, 4)
	var hora_remedio := sorteio.randf_range(30, 150)
	var cliente: Dictionary = clientes.get(nome, {})
	h.nome = nome
	h.especie = especie
	h.temperamento = cliente.get("temperamento", "calmo" if t < 0.5 else ("brincalhao" if t < 0.8 else "territorial"))
	h.especial = cliente.get("especial", h.especial)
	h.pelo = cliente.get("pelo", pelo)
	h.visitas = cliente.get("visitas", 0)
	h.coracoes = cliente.get("coracoes", 0)
	h.pedidos.assign(h.pedidos.filter(func(p: Dictionary) -> bool: return p.tipo != "remedio"))
	_dispensar_banho(h)
	if h.especial == "remedio":
		h.pedidos.append(_pedido("remedio", hora_remedio))


## Hamster não pode ser molhado: ele se limpa sozinho.
static func _dispensar_banho(h: Dictionary) -> void:
	if h.especie == "hamster":
		h.pedidos.assign(h.pedidos.filter(func(p: Dictionary) -> bool: return p.tipo != "banho"))


## Quem pode aparecer no álbum: os cães e gatos, e as espécies que o hotel já recebe.
static func nomes_do_album(itens: Array) -> Array:
	var nomes: Array = NOMES.duplicate()
	for especie: String in ESPECIES_NOVAS:
		if ESPECIES_NOVAS[especie].item in itens:
			nomes.append_array(ESPECIES_NOVAS[especie].nomes)
	return nomes


## O suprimento que alimenta o hóspede.
static func racao_de(hospede: Dictionary) -> String:
	if hospede.especial == "dieta":
		return "racao_especial"
	return "sementes" if ESPECIES_NOVAS.has(hospede.especie) else "racao"


## Acrescenta aos hóspedes do dia o que eles precisam da clínica, conforme o que ela oferece.
## Usa um sorteio à parte: comprar a clínica não muda quem chega nem o resto dos pedidos.
static func casos_da_clinica(hospedes: Array[Dictionary], semente: int, dia: int, itens: Array, clientes := {}) -> void:
	if not "clinica" in itens:
		return
	var vacinas := 0
	var doentes := 0
	for i in hospedes.size():
		var h := hospedes[i]
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = hash([semente, dia, i, "clinica"])
		var ultima: int = clientes.get(h.nome, {}).get("vacinado", 0)
		h.imune = ultima > 0 and dia - ultima < VALIDADE_VACINA
		var adoeceu := sorteio.randf() < (CHANCE_DOENTE_VACINADO if h.imune else CHANCE_DOENTE)
		var hora := sorteio.randf_range(5, 90)
		if "tratamento" in itens and adoeceu and doentes < DOENTES_POR_DIA:
			doentes += 1
			h.pedidos.append(_pedido("tratamento", 2.0))
		elif not h.imune and vacinas < VACINAS_POR_DIA:
			vacinas += 1
			h.pedidos.append(_pedido("vacina", hora))
	if "pronto_socorro" in itens and not hospedes.is_empty():
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = hash([semente, dia, "emergencia"])
		if sorteio.randf() < CHANCE_EMERGENCIA:
			hospedes[sorteio.randi_range(0, hospedes.size() - 1)].pedidos.append(_pedido("emergencia", sorteio.randf_range(60, 150)))


## Diz quem já é castrado ou ainda está de repouso e acrescenta os pedidos de castração.
## Também usa um sorteio à parte, e deixa para outro dia quem já tem tratamento, emergência ou aula.
static func castracoes_do_dia(hospedes: Array[Dictionary], semente: int, dia: int, itens: Array, clientes := {}) -> void:
	var castracoes := 0
	for i in hospedes.size():
		var h := hospedes[i]
		var quando: int = clientes.get(h.nome, {}).get("castrado", 0)
		h.castrado = quando > 0
		h.repouso = h.castrado and dia - quando <= DIAS_DE_REPOUSO
		if h.castrado:
			h.sujeiras = h.sujeiras.slice(0, 1)
			if h.repouso:
				h.pedidos.assign(h.pedidos.filter(func(p: Dictionary) -> bool: return not p.tipo in PARADO_NO_REPOUSO))
			continue
		if not "castracao" in itens or not h.especie in ESPECIES_CASTRADAS or castracoes >= CASTRACOES_POR_DIA \
				or pede(h, "tratamento") or pede(h, "emergencia") or pede(h, "aula"):
			continue
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = hash([semente, dia, i, "castracao"])
		if sorteio.randf() < CHANCE_CASTRACAO:
			castracoes += 1
			h.pedidos.append(_pedido("castracao", sorteio.randf_range(5, 90)))


## Diz quem já é formado e acrescenta os pedidos de aula. Também usa um sorteio à parte.
static func aulas_do_dia(hospedes: Array[Dictionary], semente: int, dia: int, itens: Array, clientes := {}) -> void:
	var aulas := 0
	for i in hospedes.size():
		var h := hospedes[i]
		h.aulas = clientes.get(h.nome, {}).get("aulas", 0)
		h.formado = h.aulas >= TRUQUES.size()
		if not "adestramento" in itens or not h.especie in ESPECIES_NA_ESCOLA or aulas >= AULAS_POR_DIA:
			continue
		var sorteio := RandomNumberGenerator.new()
		sorteio.seed = hash([semente, dia, i, "aula"])
		if sorteio.randf() < (CHANCE_AULA_FORMADO if h.formado else CHANCE_AULA):
			aulas += 1
			h.pedidos.append(_pedido("aula", sorteio.randf_range(30, 130)))


## Segundos entre dois hóspedes, conforme quantos o dia tem.
static func intervalo_chegada(quantos: int) -> float:
	return minf(INTERVALO_CHEGADA, ULTIMA_CHEGADA / maxi(1, quantos - 1))


## Se dois espaços ficam lado a lado. Entre o prédio e a ala oeste há uma parede.
static func sao_vizinhos(a: int, b: int) -> bool:
	return absi(a - b) == 1 and maxi(a, b) != ESPACOS_PREDIO


static func pede(hospede: Dictionary, tipo: String) -> bool:
	return hospede.pedidos.any(func(p: Dictionary) -> bool: return p.tipo == tipo)


## O desafio que o dia oferece. Não se repete em dias seguidos.
static func desafio(semente: int, dia: int) -> String:
	var tipos := DESAFIOS.keys()
	var sorteio := RandomNumberGenerator.new()
	sorteio.seed = hash(["desafio", semente])
	# São cinco, um número primo: qualquer passo fixo de 1 a 4 percorre todos.
	var passo := sorteio.randi_range(1, tipos.size() - 1)
	return tipos[(sorteio.randi_range(0, tipos.size() - 1) + dia * passo) % tipos.size()]


static func _pedido(tipo: String, hora: float) -> Dictionary:
	return {"tipo": tipo, "hora": hora, "estado": "futuro", "espera": 0.0}


## Espécies diferentes se incomodam, menos os pequenos entre si.
static func especies_se_estranham(a: String, b: String) -> bool:
	return a != b and not (ESPECIES_NOVAS.has(a) and ESPECIES_NOVAS.has(b))


static func se_estranham(a: Dictionary, b: Dictionary) -> bool:
	if a.get("formado", false) or b.get("formado", false):
		return false
	return especies_se_estranham(a.especie, b.especie) or _disputa_territorio(a) or _disputa_territorio(b)


static func _disputa_territorio(hospede: Dictionary) -> bool:
	return hospede.temperamento == "territorial" and not hospede.get("castrado", false)


static func diaria(hospede: Dictionary, itens: Array = []) -> int:
	var valor: float = DIARIA[hospede.especie] + (ADICIONAL_ESPECIAL if hospede.especial != "" else 0)
	if hospede.vip:
		valor *= FATOR_VIP
	if "estatua" in itens:
		valor *= 1.1
	if "estrelas" in itens:
		valor *= 1.15
	return roundi(valor)


static func pagamento(hospede: Dictionary, satisfacao: float, itens: Array = []) -> int:
	var base := diaria(hospede, itens)
	if satisfacao >= 80.0:
		var gorjeta: float = (0.3 if "vasos" in itens else 0.2) + GORJETA_POR_CORACAO * hospede.get("coracoes", 0)
		return roundi(base * (1.0 + gorjeta))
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
