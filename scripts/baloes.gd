class_name Baloes
extends Control
## Desenha, sobre o mundo, os pedidos e a satisfação de cada pet e o progresso dos cuidados.

const COR_PEDIDO := {"comida": Color("e58a2b"), "agua": Color("12a5b8"), "banho": Color("3f8fd2"), "brincar": Color("4f9d69"), "remedio": Color("d6392f"),
	"vacina": Color("2a9d9a"), "tratamento": Color("b0508f"), "castracao": Color("7d7426"), "emergencia": Color("d6392f"), "aula": Color("5c62c4"),
	"pesadelo": Color("7a4fa8"), "sede": Color("3f8fd2"), "frio": Color("4a9fb5"), "telefone": Color("e58a2b"), "torneira": Color("3f8fd2"),
	"ovos": Color("e0a526"), "leite": Color("3f8fd2"), "la": Color("9a6fc0"), "colheita": Color("4f9d69"), "trufas": Color("7a5236"),
	"carne_boi": Color("b8322a"), "frango": Color("e58a2b"), "carne_porco": Color("e0708a"), "peixe": Color("2a86b0"), "milho": Color("d39a14"), "trigo": Color("a8792c"),
	"moer": Color("7a6a5c"), "entregar": Color("2f7d4a"),
	"fazer_racao": Color("e58a2b"), "fazer_biscoito": Color("c98f3c"), "fazer_sache": Color("d9548c")}
const COR_CALOR := Color("e2622b")
const TINTA := Color("5b3a21")

var hotel: Hotel
## Textos que sobem e somem: {onde, texto, cor, idade}.
var _flutuantes: Array[Dictionary] = []


func _ready() -> void:
	hotel.flutuou.connect(func(onde: Vector3, texto: String, bom: bool) -> void:
		_flutuantes.append({"onde": onde, "texto": texto, "cor": Color("2f7d4a") if bom else Color("c4301f"), "idade": 0.0}))


func _process(delta: float) -> void:
	for f in _flutuantes:
		f.idade += delta
	_flutuantes = _flutuantes.filter(func(f: Dictionary) -> bool: return f.idade < 1.2)
	queue_redraw()


func _draw() -> void:
	if hotel.fase == Hotel.Fase.NOITE:
		for p in hotel.pets:
			if p.chamado == "":
				_desenhar_sono(p)
		for c in hotel.abertos:
			_desenhar_chamado(c)
		_desenhar_cuidado(hotel.jogador)
		_desenhar_flutuantes()
		return
	if hotel.fase != Hotel.Fase.DIA:
		return
	for p in hotel.pets:
		_desenhar_pet(p)
	if "fazenda" in hotel.partida.itens:
		_desenhar_colheitas()
	_desenhar_cuidado(hotel.jogador)
	for f in hotel.equipe:
		_desenhar_cuidado(f)
	_desenhar_flutuantes()


func _desenhar_flutuantes() -> void:
	for f in _flutuantes:
		var c := hotel.camera.unproject_position(f.onde + Vector3(0, 1.4 + f.idade, 0)) + Vector2(38, 0)
		draw_circle(c, 20, Color(1, 1, 1, minf(1.0, 2.4 - f.idade * 2.0)), true, -1, true)
		_escrever(c, f.texto, 20, f.cor)


func _na_tela(n: Node3D, altura: float) -> Vector2:
	return hotel.camera.unproject_position(n.global_position + Vector3(0, altura, 0))


## Letras "z" que sobem e somem sobre quem dorme.
func _desenhar_sono(p: Pet) -> void:
	for i in 3:
		var t := fposmod(hotel.hora_da_noite / 2.4 + i / 3.0 + p.espaco * 0.17, 1.0)
		var c := _na_tela(p, p.topo() - 0.35) + Vector2(12 + 22 * t, -58 * t)
		_escrever(c, "z", 18 + int(14 * t), Color(1, 0.96, 0.85, sin(t * PI)))


## Um balão com o tempo que resta em volta. Fora da tela, ele fica na borda, acima da ajuda, e mostra o lado.
func _desenhar_chamado(c: Dictionary) -> void:
	var onde := _na_tela(c.alvo, c.alvo.topo() + 0.3 if c.alvo is Pet else 1.7)
	onde = onde.clamp(Vector2(34, 34), size - Vector2(34, 150))
	var raio := 21.0 + 1.5 * sin(hotel.hora_da_noite * 6.0)
	draw_circle(onde, raio, Color.WHITE, true, -1, true)
	draw_arc(onde, raio - 2.0, -PI / 2, -PI / 2 + TAU * c.resta / Regras.TEMPO_CHAMADO, 32, Color("e0a526"), 4, true)
	draw_circle(onde, 15, COR_PEDIDO[c.tipo], true, -1, true)
	icone(self, c.tipo, onde)


## Um balão sobre cada lugar da fazenda que ainda tem o que colher, e sobre o moinho, a distribuição
## e as máquinas da fábrica quando há o que levar até lá.
func _desenhar_colheitas() -> void:
	var lugares := hotel.lugares_de_trabalho()
	for id: String in lugares:
		if hotel.impedimento(id, lugares[id], hotel.jogador) != "":
			continue
		var c := _na_tela(lugares[id], 1.35) + Vector2(0, 2.5 * sin(hotel.relogio * 3.0 + lugares[id].position.x))
		draw_circle(c, 19, Color.WHITE, true, -1, true)
		draw_circle(c, 16, COR_PEDIDO[id], true, -1, true)
		icone(self, id, c)


func _desenhar_pet(p: Pet) -> void:
	var c := _na_tela(p, p.topo())
	var barra := Rect2(c - Vector2(24, 4), Vector2(48, 8))
	draw_rect(barra.grow(2), Color.WHITE)
	draw_rect(barra, Color("e6d9c4"))
	draw_rect(Rect2(barra.position, Vector2(barra.size.x * p.satisfacao / 100.0, barra.size.y)), cor_satisfacao(p.satisfacao))
	var graus := hotel.incomodo_da_temperatura(p)
	if graus != 0.0:
		# Ao lado da barra, para não se misturar com os pedidos.
		var lado := c - Vector2(38, 0)
		draw_circle(lado, 12, Color.WHITE, true, -1, true)
		draw_circle(lado, 10.5, COR_CALOR if graus > 0.0 else COR_PEDIDO.frio, true, -1, true)
		draw_set_transform(lado, 0.0, Vector2.ONE * 0.75)
		icone(self, "calor" if graus > 0.0 else "frio", Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
	c.y -= 26
	if p.rival != null:
		var pulso := 18.0 + 3.0 * sin(p.tempo * 12.0)
		draw_circle(c, pulso, Color("d6392f"), true, -1, true)
		_escrever(c, str(ceili(p.conflito)), 22, Color.WHITE)
		return
	var pedidos := p.pendentes()
	c.x -= (pedidos.size() - 1) * 17.0
	for pedido in pedidos:
		if pedido.tipo == "emergencia":
			# Contagem para o socorro, pulsando como o aviso de briga.
			draw_circle(c, 18.0 + 3.0 * sin(p.tempo * 12.0), Color.WHITE, true, -1, true)
			draw_circle(c, 15, COR_PEDIDO.emergencia, true, -1, true)
			_escrever(c, str(maxi(0, ceili(Regras.PRAZO_EMERGENCIA - pedido.espera))), 18, Color.WHITE)
			c.x += 34
			continue
		var atrasado: bool = pedido.espera > Regras.TOLERANCIA_PEDIDO
		draw_circle(c, 16, Color("d6392f") if atrasado else Color.WHITE, true, -1, true)
		draw_circle(c, 13, COR_PEDIDO[pedido.tipo], true, -1, true)
		icone(self, pedido.tipo, c)
		c.x += 34


static func cor_satisfacao(valor: float) -> Color:
	return Color("4f9d69") if valor >= 80.0 else (Color("e0a526") if valor >= 50.0 else Color("d6392f"))


static func icone(em: CanvasItem, tipo: String, c: Vector2) -> void:
	var b := Color.WHITE
	match tipo:
		"comida", "fazer_racao":
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(-8, 0), c + Vector2(8, 0), c + Vector2(5, 7), c + Vector2(-5, 7)]), b)
			for x in [-4, 0, 4]:
				em.draw_circle(c + Vector2(x, -3), 2.4, b)
		"agua":
			# Pote com uma gota caindo, para não se confundir com o banho.
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 2), c + Vector2(9, 2), c + Vector2(6, 9), c + Vector2(-6, 9)]), b)
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -10), c + Vector2(2.9, -4.5), c + Vector2(-2.9, -4.5)]), b)
			em.draw_circle(c + Vector2(0, -3.4), 3.2, b, true, -1, true)
		"banho", "sede", "torneira":
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -9), c + Vector2(5, 0), c + Vector2(-5, 0)]), b)
			em.draw_circle(c + Vector2(0, 2), 5.6, b)
		"brincar":
			em.draw_circle(c, 7.5, b)
			em.draw_arc(c + Vector2(-8, 0), 6.5, -0.9, 0.9, 10, COR_PEDIDO.brincar, 1.8)
			em.draw_arc(c + Vector2(8, 0), 6.5, PI - 0.9, PI + 0.9, 10, COR_PEDIDO.brincar, 1.8)
		"remedio":
			em.draw_rect(Rect2(c - Vector2(2.5, 8), Vector2(5, 16)), b)
			em.draw_rect(Rect2(c - Vector2(8, 2.5), Vector2(16, 5)), b)


		"ovos":
			for p: Vector3 in [Vector3(-4, 1, 1), Vector3(4.5, 2, 0.85)]:
				var ovo := PackedVector2Array()
				for i in 16:
					var g := TAU * i / 16.0
					ovo.append(c + Vector2(p.x, p.y) + Vector2(cos(g) * 4.6, sin(g) * (5.4 if sin(g) > 0.0 else 7.4)) * p.z)
				em.draw_colored_polygon(ovo, b)
		"leite":
			# Garrafa com o rótulo.
			em.draw_rect(Rect2(c + Vector2(-2.5, -9), Vector2(5, 5)), b)
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(-2.5, -5), c + Vector2(2.5, -5), c + Vector2(5, -1), c + Vector2(5, 9), c + Vector2(-5, 9), c + Vector2(-5, -1)]), b)
			em.draw_rect(Rect2(c + Vector2(-5, 1.5), Vector2(10, 4)), COR_PEDIDO.leite)
		"la":
			# Novelo com os fios.
			em.draw_circle(c, 8.0, b, true, -1, true)
			for i in 3:
				em.draw_arc(c + Vector2(-9, 5), 6.0 + i * 3.6, -1.35, 0.25, 12, COR_PEDIDO.la, 1.3, true)
			em.draw_line(c + Vector2(4, 7), c + Vector2(10, 8), b, 1.6, true)
		"colheita":
			# Cenoura com as folhas.
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(-4.5, -2), c + Vector2(4.5, -2), c + Vector2(0, 10)]), b)
			for x: float in [-4.0, 0.0, 4.0]:
				em.draw_line(c + Vector2(0, -2), c + Vector2(x, -9), b, 2.2, true)
		"trufas":
			for p: Vector3 in [Vector3(-3.5, 2, 5), Vector3(4, 3, 4), Vector3(1.5, -4, 4)]:
				em.draw_circle(c + Vector2(p.x, p.y), p.z, b, true, -1, true)
			em.draw_circle(c + Vector2(-3.5, 1.5), 1.2, COR_PEDIDO.trufas, true, -1, true)
			em.draw_circle(c + Vector2(4, 3), 1.0, COR_PEDIDO.trufas, true, -1, true)
		"carne_boi":
			# Bife, com o osso em T.
			em.draw_circle(c + Vector2(-2.5, -1.5), 6.5, b, true, -1, true)
			em.draw_circle(c + Vector2(3, 3), 5.5, b, true, -1, true)
			em.draw_line(c + Vector2(-5.5, -3), c + Vector2(1, -4), COR_PEDIDO.carne_boi, 1.8, true)
			em.draw_line(c + Vector2(-2.2, -3.4), c + Vector2(1.5, 4), COR_PEDIDO.carne_boi, 1.8, true)
		"frango":
			# Coxa.
			em.draw_circle(c + Vector2(-2.5, -2.5), 6.3, b, true, -1, true)
			em.draw_line(c, c + Vector2(6.5, 6.5), b, 3.4, true)
			em.draw_circle(c + Vector2(8, 5.5), 2.3, b, true, -1, true)
			em.draw_circle(c + Vector2(5.5, 8), 2.3, b, true, -1, true)
		"carne_porco":
			# Pernil fatiado, com o osso no meio.
			em.draw_circle(c, 8.5, b, true, -1, true)
			em.draw_arc(c, 6.0, 0, TAU, 24, COR_PEDIDO.carne_porco, 1.3, true)
			em.draw_circle(c, 2.4, COR_PEDIDO.carne_porco, true, -1, true)
		"peixe":
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(-9, 0), c + Vector2(-4, -4.5), c + Vector2(1, -4.5), c + Vector2(5, 0), c + Vector2(1, 4.5), c + Vector2(-4, 4.5)]), b)
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(3.5, 0), c + Vector2(10, -5), c + Vector2(10, 5)]), b)
			em.draw_circle(c + Vector2(-5, -1), 1.2, COR_PEDIDO.peixe, true, -1, true)
		"milho":
			# Espiga entre duas folhas.
			em.draw_line(c + Vector2(0, -6), c + Vector2(0, 4), b, 7.0, true)
			em.draw_circle(c + Vector2(0, -6), 3.5, b, true, -1, true)
			for y: float in [-6.0, -2.5, 1.0]:
				em.draw_line(c + Vector2(-3, y), c + Vector2(3, y), COR_PEDIDO.milho, 1.0, true)
			for x: float in [-1.0, 1.0]:
				em.draw_line(c + Vector2(0, 9), c + Vector2(7 * x, -1), b, 2.6, true)
		"trigo":
			em.draw_line(c + Vector2(0, 10), c + Vector2(0, -8), b, 1.8, true)
			for y: float in [-6.0, -2.0, 2.0]:
				for x: float in [-1.0, 1.0]:
					em.draw_line(c + Vector2(0, y + 2), c + Vector2(4.5 * x, y - 2), b, 3.0, true)
		"moer":
			# As pás do moinho.
			for i in 4:
				var d := Vector2.UP.rotated(PI * i / 2.0 + 0.5)
				em.draw_line(c, c + d * 10.0, b, 1.6, true)
				em.draw_line(c + d * 6.5 + d.orthogonal() * 2.0, c + d * 6.5 + d.orthogonal() * 2.0 + d * 3.5, b, 4.0, true)
		"entregar":
			# Caminhão.
			em.draw_rect(Rect2(c + Vector2(-9, -6), Vector2(11, 9)), b)
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(3, -3), c + Vector2(7, -3), c + Vector2(9.5, 0), c + Vector2(9.5, 3), c + Vector2(3, 3)]), b)
			for x: float in [-5.0, 5.5]:
				em.draw_circle(c + Vector2(x, 4.5), 2.6, b, true, -1, true)
				em.draw_circle(c + Vector2(x, 4.5), 1.1, COR_PEDIDO.entregar, true, -1, true)
		"fazer_biscoito":
			# Biscoito redondo, com gotas e uma mordida.
			em.draw_circle(c, 8.5, b, true, -1, true)
			em.draw_circle(c + Vector2(7.5, -6), 4.2, COR_PEDIDO.fazer_biscoito, true, -1, true)
			for p: Vector2 in [Vector2(-3.5, -3), Vector2(1, 0.5), Vector2(-3, 4), Vector2(4, 4.5)]:
				em.draw_circle(c + p, 1.4, COR_PEDIDO.fazer_biscoito, true, -1, true)
		"fazer_sache":
			# Embalagem com as pontas seladas e um coração.
			em.draw_rect(Rect2(c + Vector2(-6, -9), Vector2(12, 18)), b)
			for y: float in [-6.5, 6.5]:
				em.draw_line(c + Vector2(-6, y), c + Vector2(6, y), COR_PEDIDO.fazer_sache, 1.2, true)
			for x: float in [-1.8, 1.8]:
				em.draw_circle(c + Vector2(x, -1.2), 2.3, COR_PEDIDO.fazer_sache, true, -1, true)
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(-3.9, -0.2), c + Vector2(3.9, -0.2), c + Vector2(0, 4.2)]), COR_PEDIDO.fazer_sache)
		"vacina":
			# Seringa inclinada: êmbolo, corpo e agulha.
			var d := Vector2(1, 1).normalized()
			var lado := Vector2(d.y, -d.x)
			em.draw_line(c - d * 9.0, c - d * 4.0, b, 1.8, true)
			em.draw_line(c - d * 9.0 - lado * 3.5, c - d * 9.0 + lado * 3.5, b, 2.0, true)
			em.draw_line(c - d * 4.5, c + d * 4.0, b, 6.0, true)
			em.draw_line(c + d * 4.0, c + d * 10.0, b, 1.6, true)
		"castracao":
			# Tesoura aberta: as duas lâminas e as argolas.
			for x: float in [-1.0, 1.0]:
				em.draw_line(c + Vector2(4.5 * x, -9), c + Vector2(-3.2 * x, 3), b, 2.4, true)
				em.draw_arc(c + Vector2(-4.6 * x, 6), 3.0, 0, TAU, 14, b, 2.0, true)
		"pesadelo":
			# Nuvem escura com um raio.
			for p in [Vector3(-5, -2, 4), Vector3(0, -4, 5), Vector3(5, -2, 4)]:
				em.draw_circle(c + Vector2(p.x, p.y), p.z, b, true, -1, true)
			em.draw_polyline(PackedVector2Array([c + Vector2(1, 2), c + Vector2(-2, 6), c + Vector2(2, 6), c + Vector2(-1, 11)]), b, 1.8, true)
		"frio":
			# Floco de neve.
			for i in 3:
				var d := Vector2.UP.rotated(PI * i / 3.0) * 9.0
				em.draw_line(c - d, c + d, b, 2.0, true)
				for s: float in [-1.0, 1.0]:
					for lado: float in [-0.7, 0.7]:
						em.draw_line(c + d * s * 0.55, c + d * s * 0.55 + (d * s * 0.4).rotated(lado), b, 1.6, true)
		"desligar":
			em.draw_arc(c, 7.0, -PI / 2 + 0.6, PI * 1.5 - 0.6, 20, b, 2.2, true)
			em.draw_line(c + Vector2(0, -9), c + Vector2(0, -1), b, 2.2, true)
		"calor":
			# Sol com os raios.
			em.draw_circle(c, 4.6, b, true, -1, true)
			for i in 8:
				var d := Vector2.UP.rotated(TAU * i / 8.0)
				em.draw_line(c + d * 6.8, c + d * 10.0, b, 2.0, true)
		"telefone":
			em.draw_arc(c + Vector2(0, 4), 8.0, PI + 0.3, TAU - 0.3, 16, b, 4.0, true)
			for x in [-7, 7]:
				em.draw_circle(c + Vector2(x, 3), 3.4, b, true, -1, true)
		"aula":
			# Chapéu de formatura: a aba, a copa e o pingente.
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(-5, -1), c + Vector2(5, -1), c + Vector2(5, 5), c + Vector2(0, 7), c + Vector2(-5, 5)]), b)
			em.draw_colored_polygon(PackedVector2Array([c + Vector2(0, -8), c + Vector2(10, -3), c + Vector2(0, 2), c + Vector2(-10, -3)]), b)
			em.draw_polyline(PackedVector2Array([c + Vector2(-10, -3), c + Vector2(0, 2), c + Vector2(10, -3)]), COR_PEDIDO.aula, 1.2, true)
			em.draw_line(c + Vector2(9, -3), c + Vector2(9, 5), b, 1.6, true)
		"tratamento", "emergencia":
			# Curativo inclinado.
			var d := Vector2(1, -1).normalized()
			em.draw_line(c - d * 7.0, c + d * 7.0, b, 7.5, true)
			em.draw_circle(c - d * 7.0, 3.7, b, true, -1, true)
			em.draw_circle(c + d * 7.0, 3.7, b, true, -1, true)
			for p in [Vector2(-1.7, 0), Vector2(1.7, 0), Vector2(0, -1.7), Vector2(0, 1.7)]:
				em.draw_circle(c + p, 1.0, COR_PEDIDO.tratamento)


func _desenhar_cuidado(quem: Pessoa) -> void:
	if not quem.ocupada():
		return
	var c := _na_tela(quem, 2.1)
	draw_circle(c, 17, Color.WHITE, true, -1, true)
	var parte: float = 1.0 - quem.cuidado.resta / quem.cuidado.total
	draw_arc(c, 11, -PI / 2, -PI / 2 + TAU * parte, 32, Color("4f9d69"), 7, true)


func _escrever(c: Vector2, texto: String, tamanho: int, cor: Color) -> void:
	var fonte := get_theme_default_font()
	var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	draw_string(fonte, c + Vector2(-largura / 2.0, tamanho * 0.36), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
