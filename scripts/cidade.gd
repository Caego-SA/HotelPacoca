class_name Cidade
extends Control
## O mapa da cidade, em que o jogador clica nas casas e nas esquinas para traçar a rota do táxi.

signal tracou
signal recusou(motivo: String)

const PASSO := 92.0
const MARGEM := Vector2(52, 44)
const ROTA := Color("c4562f")
const TRANSITO := Color("e9a23b")
const TINTA := Color("5b3a21")

var rota: Rota
## O retrato de cada hóspede que chega hoje, pelo nome.
var _retratos := {}
var _sob_o_mouse := Vector2i(-1, -1)


static func criar(da_rota: Rota, que_chegam: Array[Dictionary]) -> Cidade:
	var c := Cidade.new()
	c.rota = da_rota
	for h in que_chegam:
		# Guardados aqui, porque o desenho não segura a textura.
		c._retratos[h.nome] = load("res://arte/retratos/%s_%d.png" % [h.especie, h.pelo])
	c.custom_minimum_size = Vector2(Regras.CIDADE - Vector2i.ONE) * PASSO + MARGEM * 2.0
	c.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	c.mouse_exited.connect(func() -> void:
		c._sob_o_mouse = Vector2i(-1, -1)
		c.queue_redraw())
	return c


static func ponto(esquina: Vector2i) -> Vector2:
	return MARGEM + Vector2(esquina) * PASSO


## A esquina mais próxima do ponto, ou (-1, -1) se ele fica longe de todas.
static func esquina_em(p: Vector2) -> Vector2i:
	var e := Vector2i(((p - MARGEM) / PASSO).round())
	return e if Rect2i(Vector2i.ZERO, Regras.CIDADE).has_point(e) and ponto(e).distance_to(p) < PASSO * 0.42 else Vector2i(-1, -1)


func _gui_input(evento: InputEvent) -> void:
	if evento is InputEventMouseMotion:
		var e := esquina_em(evento.position)
		if e != _sob_o_mouse:
			_sob_o_mouse = e
			mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND if e.x >= 0 else Control.CURSOR_ARROW
			queue_redraw()
	elif evento is InputEventMouseButton and evento.pressed and evento.button_index == MOUSE_BUTTON_LEFT:
		var e := esquina_em(evento.position)
		if e.x < 0:
			return
		var motivo := rota.impedimento(e)
		if rota.seguir(e):
			queue_redraw()
			tracou.emit()
		else:
			recusou.emit(motivo)


func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, size), Color("b9d9a6"))
	_desenhar_quadras()
	for rua in Rota.todas_as_ruas():
		draw_line(ponto(Vector2i(rua.x, rua.y)), ponto(Vector2i(rua.z, rua.w)), Color("f4efe6"), 20)
	for x in Regras.CIDADE.x:
		for y in Regras.CIDADE.y:
			draw_circle(ponto(Vector2i(x, y)), 10, Color("f4efe6"))
	for rua: Vector4i in rota.transito:
		_desenhar_transito(ponto(Vector2i(rua.x, rua.y)), ponto(Vector2i(rua.z, rua.w)))
	_desenhar_rota()
	_desenhar_hotel()
	var ordem := rota.passageiros().map(func(p: Dictionary) -> String: return p.nome)
	for nome: String in rota.casas:
		_desenhar_casa(nome, ordem.find(nome))
	var aqui := ponto(rota.ida()[-1])
	if not rota.passos.is_empty():
		_desenhar_taxi(aqui + Vector2(0, -31 if rota.casas.values().has(rota.ida()[-1]) else 0))


## Prédios e praças, sempre os mesmos.
func _desenhar_quadras() -> void:
	var cores := [Color("f2b8a8"), Color("a9cfe0"), Color("f3dc9c"), Color("d9c7dc")]
	for x in Regras.CIDADE.x - 1:
		for y in Regras.CIDADE.y - 1:
			var canto := ponto(Vector2i(x, y)) + Vector2.ONE * 17
			var lado := PASSO - 34
			var tipo := (x * 7 + y * 5) % 6
			if tipo == 0:
				draw_circle(canto + Vector2(lado * 0.3, lado * 0.4), 11, Color("6fae72"), true, -1, true)
				draw_circle(canto + Vector2(lado * 0.7, lado * 0.62), 14, Color("5a9c63"), true, -1, true)
				continue
			for i in 2:
				var predio := Rect2(canto + Vector2(4 + i * lado * 0.5, 8 + 8 * ((x + i) % 2)), Vector2(lado * 0.4, lado - 22))
				draw_rect(predio, Color(cores[(x + y * 3 + i) % 4], 0.75))
				draw_rect(Rect2(predio.position, Vector2(predio.size.x, 7)), Color(cores[(x + y * 3 + i) % 4]).darkened(0.2))


func _desenhar_transito(a: Vector2, b: Vector2) -> void:
	draw_line(a, b, TRANSITO, 20)
	var rumo := (b - a).normalized()
	for i in 3:
		var c := a.lerp(b, 0.28 + 0.22 * i)
		var meio := rumo * 7.0 + rumo.orthogonal() * 4.5
		draw_rect(Rect2(c - meio.abs(), meio.abs() * 2.0), [Color("d6392f"), Color("3f8fd2"), Color("fff6e6")][i])


func _desenhar_rota() -> void:
	_traco(rota.ida(), ROTA, false)
	if not rota.passos.is_empty():
		_traco(rota.volta(), ROTA, true)
	if _sob_o_mouse.x >= 0 and rota.impedimento(_sob_o_mouse) == "":
		var previa: Array[Vector2i] = [rota.ida()[-1]]
		previa.append_array(Rota.trecho(previa[0], _sob_o_mouse))
		_traco(previa, Color("2f7fa3"), false)
		draw_arc(ponto(_sob_o_mouse), 15, 0, TAU, 24, Color("2f7fa3"), 3, true)


func _traco(esquinas: Array[Vector2i], cor: Color, tracejado: bool) -> void:
	for i in esquinas.size() - 1:
		var a := ponto(esquinas[i])
		var b := ponto(esquinas[i + 1])
		if tracejado:
			draw_dashed_line(a, b, cor, 5, 10)
		else:
			draw_line(a, b, cor, 7)
			draw_circle(b, 3.5, cor)


func _desenhar_hotel() -> void:
	var c := ponto(Regras.HOTEL_NA_CIDADE)
	draw_rect(Rect2(c + Vector2(-20, -10), Vector2(40, 26)), Color("fff6e6"))
	draw_rect(Rect2(c + Vector2(-6, 2), Vector2(12, 14)), TINTA)
	draw_colored_polygon(PackedVector2Array([c + Vector2(-27, -9), c + Vector2(0, -30), c + Vector2(27, -9)]), ROTA)
	_escrever(c + Vector2(0, 28), "Hotel", 14)


## O retrato de quem mora ali e o nome. `vez` é a ordem em que ele embarca, a partir de 0, ou -1.
func _desenhar_casa(nome: String, vez: int) -> void:
	var c := ponto(rota.casas[nome])
	draw_circle(c, 23, Color("4f9d69") if vez >= 0 else TINTA, true, -1, true)
	draw_circle(c, 20, Color("fff6e6"), true, -1, true)
	draw_texture_rect(_retratos[nome], Rect2(c - Vector2.ONE * 17, Vector2.ONE * 34), false)
	_escrever(c + Vector2(0, 32), nome, 14)
	if vez >= 0:
		draw_circle(c + Vector2(19, -17), 11, Color("4f9d69"), true, -1, true)
		_escrever(c + Vector2(19, -17), str(vez + 1), 15, Color.WHITE, false)


func _desenhar_taxi(c: Vector2) -> void:
	draw_rect(Rect2(c + Vector2(-8, -12), Vector2(16, 7)), Color("fff6e6"))
	draw_rect(Rect2(c + Vector2(-16, -6), Vector2(32, 12)), Color("ffc928"))
	for x in [-9, 9]:
		draw_circle(c + Vector2(x, 7), 4.5, TINTA, true, -1, true)


func _escrever(c: Vector2, texto: String, tamanho: int, cor := TINTA, com_fundo := true) -> void:
	var fonte := get_theme_default_font()
	var largura := fonte.get_string_size(texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho).x
	if com_fundo:
		draw_rect(Rect2(c + Vector2(-largura / 2.0 - 4, -tamanho * 0.6), Vector2(largura + 8, tamanho * 1.2)), Color(1, 0.98, 0.93, 0.9))
	draw_string(fonte, c + Vector2(-largura / 2.0, tamanho * 0.36), texto, HORIZONTAL_ALIGNMENT_LEFT, -1, tamanho, cor)
