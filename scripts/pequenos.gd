class_name Pequenos
extends RefCounted
## Pássaros e hamsters, montados em código no mesmo estilo facetado e com as mesmas animações
## dos cães e gatos. Medidas em metros, com o bicho de frente para +Z e os pés no chão.

const LADOS := 9
const PRETO := Color("1b1615")
const ROSA := Color("e99a9a")
const ANIMACOES := ["idle", "walk", "run", "eat", "sleep", "positive", "scared", "shake"]
## Posição de cada parte móvel parada.
const REPOUSO := {
	"passaro": {"Corpo": Vector3(0, 0.23, 0), "Corpo/Cabeca": Vector3(0, 0.14, 0.1), "Corpo/AsaE": Vector3(0.115, 0.06, 0.08),
		"Corpo/AsaD": Vector3(-0.115, 0.06, 0.08), "Corpo/Cauda": Vector3(0, -0.07, -0.15)},
	"hamster": {"Corpo": Vector3(0, 0.17, 0), "Corpo/Cabeca": Vector3(0, 0.05, 0.15), "Corpo/PataE": Vector3(0.09, -0.11, 0.12),
		"Corpo/PataD": Vector3(-0.09, -0.11, 0.12), "Corpo/PeE": Vector3(0.11, -0.12, -0.11), "Corpo/PeD": Vector3(-0.11, -0.12, -0.11)},
}

static var _malhas := {}
static var _bibliotecas := {}


static func montar(pai: Node3D, especie: String, cores: Dictionary) -> AnimationPlayer:
	var cena := Node3D.new()
	cena.name = "Pequeno"
	pai.add_child(cena)
	var partes := {}
	for caminho: String in REPOUSO[especie]:
		var n := Node3D.new()
		n.name = caminho.get_file()
		n.position = REPOUSO[especie][caminho]
		(cena if caminho == "Corpo" else partes.Corpo).add_child(n)
		partes[n.name] = n
	if especie == "passaro":
		_passaro(partes, cores)
	else:
		_hamster(partes, cores)
	var animacoes := AnimationPlayer.new()
	cena.add_child(animacoes)
	animacoes.root_node = NodePath("..")
	if not _bibliotecas.has(especie):
		_bibliotecas[especie] = _animar_passaro() if especie == "passaro" else _animar_hamster()
	animacoes.add_animation_library("", _bibliotecas[especie])
	return animacoes


static func fechar_olhos(pai: Node3D, fechados: bool) -> void:
	pai.get_node("Pequeno/Corpo/Cabeca/Abertos").visible = not fechados
	pai.get_node("Pequeno/Corpo/Cabeca/Fechados").visible = fechados


## Lenço na cor do temperamento e, para os hóspedes VIP, uma coroa.
static func enfeitar(pai: Node3D, especie: String, cor: Color, vip: bool) -> void:
	var passaro := especie == "passaro"
	var corpo: Node3D = pai.get_node("Pequeno/Corpo")
	var anel := TorusMesh.new()
	anel.inner_radius = 0.085
	anel.outer_radius = 0.13
	anel.rings = 9
	anel.ring_segments = 4
	var lenco := Formas.peca(corpo, anel, Vector3(0, 0.115, 0.085) if passaro else Vector3(0, 0.02, 0.12), cor)
	lenco.rotation_degrees.x = 28 if passaro else 68
	lenco.scale = Vector3(1.02, 1.2, 1.02) if passaro else Vector3(1.42, 1.3, 1.38)
	Formas.esfera(corpo, 0.03, Vector3(0, 0.05, 0.2) if passaro else Vector3(0, -0.1, 0.24), Personagens.OURO)
	if not vip:
		return
	var cabeca: Node3D = corpo.get_node("Cabeca")
	var alto := 0.2 if passaro else 0.15
	Formas.cilindro(cabeca, 0.06, 0.075, 0.05, Vector3(0, alto, 0), Personagens.OURO)
	for i in 5:
		Formas.cilindro(cabeca, 0.022, 0.0, 0.06, Vector3(0.062, alto + 0.05, 0).rotated(Vector3.UP, TAU * i / 5.0), Personagens.OURO)


# --- Corpos ---

static func _passaro(p: Dictionary, c: Dictionary) -> void:
	var base := Color(c.base)
	var clara := Color(c.clara)
	var escura := Color(c.escura)
	var rosto := Color(c.get("rosto", c.base))
	# Anéis: z, y, meia largura, meia altura, cor de cima e cor de baixo.
	_tubo(p.Corpo, [
		[-0.2, -0.08, 0.035, 0.03, base, clara], [-0.13, -0.05, 0.09, 0.085, base, clara],
		[-0.03, -0.01, 0.125, 0.13, base, clara], [0.07, 0.04, 0.125, 0.135, base, clara],
		[0.14, 0.09, 0.09, 0.095, base, clara]])
	_tubo(p.Cabeca, [
		[-0.09, 0.06, 0.05, 0.05, rosto, rosto], [-0.05, 0.07, 0.095, 0.09, rosto, rosto],
		[0.02, 0.08, 0.108, 0.105, rosto, rosto], [0.08, 0.075, 0.08, 0.08, rosto, rosto],
		[0.105, 0.07, 0.045, 0.045, rosto, rosto]])
	# Bico curvo, com a ponta para baixo.
	var bico := Color(c.bico)
	_tubo(p.Cabeca, [[0.09, 0.07, 0.036, 0.04, bico, bico], [0.13, 0.055, 0.026, 0.03, bico, bico], [0.155, 0.02, 0.008, 0.012, bico, bico]], 6)
	_olhos(p.Cabeca, Vector3(0.082, 0.1, 0.06), 0.022)
	if c.has("bochecha"):
		for lado in [-1, 1]:
			Formas.esfera(p.Cabeca, 0.035, Vector3(lado * 0.088, 0.045, 0.045), Color(c.bochecha), Vector3(0.45, 1, 1))
	if c.get("crista", false):
		for i in 3:
			var pena := Formas.cilindro(p.Cabeca, 0.022, 0.0, 0.17 - i * 0.03, Vector3(0, 0.2 - i * 0.015, -0.02 - i * 0.035), rosto)
			pena.rotation_degrees.x = -28 - i * 18
	for lado in [-1, 1]:
		var asa: Node3D = p["AsaE" if lado == 1 else "AsaD"]
		_placa(asa, [Vector2(0.05, 0.03), Vector2(0.065, -0.08), Vector2(0.04, -0.2), Vector2(-0.01, -0.29), Vector2(-0.06, -0.18), Vector2(-0.075, -0.05), Vector2(-0.03, 0.03)], lado, base.darkened(0.08))
		_placa(asa, [Vector2(0.02, -0.17), Vector2(0.0, -0.31), Vector2(-0.045, -0.25), Vector2(-0.07, -0.14)], lado, escura, 0.034)
		if c.get("riscos", false):
			for i in 3:
				_placa(asa, [Vector2(0.05, -0.02 - i * 0.055), Vector2(0.04, -0.04 - i * 0.055), Vector2(-0.06, -0.05 - i * 0.05), Vector2(-0.05, -0.03 - i * 0.05)], lado, escura, 0.036)
		var perna := Vector3(lado * 0.05, -0.17, 0.0)
		Formas.caixa(p.Corpo, Vector3(0.018, 0.1, 0.018), perna, bico.darkened(0.15))
		Formas.caixa(p.Corpo, Vector3(0.05, 0.015, 0.08), perna + Vector3(0, -0.052, 0.015), bico.darkened(0.15))
	for lado in [-1, 1]:
		_placa(p.Cauda, [Vector2(0.03, 0.03), Vector2(0.045, -0.2), Vector2(0.015, -0.26), Vector2(-0.005, 0.02)], lado, escura)


static func _hamster(p: Dictionary, c: Dictionary) -> void:
	var base := Color(c.base)
	var clara := Color(c.clara)
	var traseira := Color(c.get("traseira", c.base))
	var rosto := Color(c.get("rosto", c.base))
	_tubo(p.Corpo, [
		[-0.24, -0.01, 0.06, 0.06, traseira, clara], [-0.19, 0.0, 0.135, 0.125, traseira, clara],
		[-0.08, 0.015, 0.18, 0.16, traseira, clara], [0.04, 0.015, 0.175, 0.155, base, clara],
		[0.14, 0.02, 0.14, 0.13, base, clara], [0.2, 0.03, 0.08, 0.08, base, clara]])
	_tubo(p.Cabeca, [
		[-0.07, 0.02, 0.08, 0.08, rosto, clara], [-0.01, 0.02, 0.135, 0.115, rosto, clara],
		[0.06, 0.005, 0.13, 0.1, rosto, clara], [0.12, -0.01, 0.08, 0.07, rosto, clara],
		[0.155, -0.015, 0.035, 0.035, clara, clara]])
	Formas.esfera(p.Cabeca, 0.02, Vector3(0, 0.005, 0.165), ROSA)
	_olhos(p.Cabeca, Vector3(0.088, 0.055, 0.085), 0.026)
	Formas.esfera(p.Corpo, 0.03, Vector3(0, 0.0, -0.26), ROSA)
	if c.has("faixa"):
		_tubo(p.Corpo, [[-0.21, 0.108, 0.018, 0.02, Color(c.faixa), Color(c.faixa)], [-0.08, 0.166, 0.028, 0.02, Color(c.faixa), Color(c.faixa)],
			[0.05, 0.162, 0.026, 0.02, Color(c.faixa), Color(c.faixa)], [0.14, 0.135, 0.018, 0.02, Color(c.faixa), Color(c.faixa)]], 6)
	for lado in [-1, 1]:
		var orelha := Formas.esfera(p.Cabeca, 0.055, Vector3(lado * 0.09, 0.125, -0.01), Color(c.escura), Vector3(1, 1.1, 0.45))
		orelha.rotation_degrees.z = -lado * 25
		var dentro := Formas.esfera(p.Cabeca, 0.036, Vector3(lado * 0.09, 0.122, 0.012), ROSA, Vector3(1, 1.1, 0.4))
		dentro.rotation_degrees.z = -lado * 25
		Formas.esfera(p["PataE" if lado == 1 else "PataD"], 0.036, Vector3(0, -0.03, 0.02), ROSA, Vector3(0.9, 0.7, 1.3))
		Formas.esfera(p["PeE" if lado == 1 else "PeD"], 0.045, Vector3(0, -0.02, 0.02), ROSA, Vector3(0.9, 0.6, 1.5))


static func _olhos(cabeca: Node3D, onde: Vector3, raio: float) -> void:
	for nome in ["Abertos", "Fechados"]:
		var olhos := Node3D.new()
		olhos.name = nome
		olhos.visible = nome == "Abertos"
		cabeca.add_child(olhos)
		for lado in [-1, 1]:
			var p := Vector3(onde.x * lado, onde.y, onde.z)
			if nome == "Abertos":
				Formas.esfera(olhos, raio, p, PRETO)
				Formas.esfera(olhos, raio * 0.35, p + Vector3(lado * raio * 0.5, raio * 0.6, raio * 0.55), Color.WHITE)
			else:
				var risco := Formas.caixa(olhos, Vector3(raio * 0.7, raio * 0.4, raio * 2.2), p, PRETO)
				risco.rotation_degrees.y = -lado * 25


# --- Malhas de faces planas ---

## Um corpo feito de anéis ao longo de Z, com as pontas fechadas.
static func _tubo(pai: Node3D, aneis: Array, lados := LADOS) -> void:
	var chave := str(aneis)
	if not _malhas.has(chave):
		var t := _comecar()
		var pontos := func(a: Array) -> Array:
			return range(lados).map(func(i: int) -> Vector3:
				var g := TAU * (i + 0.5) / lados
				return Vector3(cos(g) * a[2], a[1] + sin(g) * a[3], a[0]))
		var cor := func(a: Array, i: int) -> Color:
			return a[5] if sin(TAU * (i + 1.0) / lados) < -0.3 else a[4]
		for k in aneis.size() - 1:
			var de: Array = pontos.call(aneis[k])
			var ate: Array = pontos.call(aneis[k + 1])
			for i in lados:
				var j := (i + 1) % lados
				var tinta: Color = cor.call(aneis[k + 1] if k < aneis.size() / 2.0 else aneis[k], i)
				_face(t, [de[i], de[j], ate[j], ate[i]], tinta)
		for ponta in [0, -1]:
			var borda: Array = pontos.call(aneis[ponta])
			if ponta == 0:
				borda.reverse()
			_face(t, borda, aneis[ponta][4])
		_malhas[chave] = t.commit()
	_por(pai, _malhas[chave])


## Uma placa fina no plano XZ, espelhada em X para o lado direito: asas e cauda.
static func _placa(pai: Node3D, contorno: Array, lado: int, cor: Color, grossura := 0.026) -> void:
	var chave := str([contorno, lado, cor, grossura])
	if not _malhas.has(chave):
		var t := _comecar()
		var cima := contorno.map(func(v: Vector2) -> Vector3: return Vector3(v.x * lado, grossura / 2.0, v.y))
		if lado == -1:
			cima.reverse()
		var baixo := cima.map(func(v: Vector3) -> Vector3: return v - Vector3(0, grossura, 0))
		for i in cima.size():
			var j := (i + 1) % cima.size()
			_face(t, [cima[i], baixo[i], baixo[j], cima[j]], cor)
		_face(t, cima, cor)
		baixo.reverse()
		_face(t, baixo, cor)
		_malhas[chave] = t.commit()
	_por(pai, _malhas[chave])


static func _comecar() -> SurfaceTool:
	var t := SurfaceTool.new()
	t.begin(Mesh.PRIMITIVE_TRIANGLES)
	return t


## Vértices em sentido anti-horário, vistos de fora. O Godot espera o contrário.
static func _face(t: SurfaceTool, pontos: Array, cor: Color) -> void:
	for i in range(1, pontos.size() - 1):
		var normal: Vector3 = (pontos[i] - pontos[0]).cross(pontos[i + 1] - pontos[0]).normalized()
		for v: Vector3 in [pontos[0], pontos[i + 1], pontos[i]]:
			t.set_color(cor)
			t.set_normal(normal)
			t.add_vertex(v)


static func _por(pai: Node3D, malha: Mesh) -> void:
	var n := MeshInstance3D.new()
	n.mesh = malha
	n.material_override = Formas.material_por_vertice()
	pai.add_child(n)


# --- Animações ---

## `quadros` guarda, por parte e propriedade, os valores igualmente espaçados de uma volta.
## O que não aparece fica em repouso, para uma animação não herdar a pose da anterior.
static func _animacao(biblioteca: AnimationLibrary, especie: String, nome: String, duracao: float, quadros: Dictionary, repouso: Dictionary) -> void:
	var a := Animation.new()
	a.length = duracao
	a.loop_mode = Animation.LOOP_LINEAR
	for caminho: String in REPOUSO[especie]:
		var posicao: Vector3 = REPOUSO[especie][caminho]
		for propriedade: String in ["position", "rotation"]:
			var chave := caminho.get_file() + ":" + propriedade
			var valores: Array = quadros.get(chave, [repouso.get(chave, Vector3.ZERO)])
			var t := a.add_track(Animation.TYPE_VALUE)
			a.track_set_path(t, NodePath(caminho + ":" + propriedade))
			for i in valores.size() + 1:
				var v: Vector3 = valores[i % valores.size()]
				a.track_insert_key(t, duracao * i / valores.size(), posicao + v if propriedade == "position" else v * PI / 180.0)
	biblioteca.add_animation(nome, a)


static func _animar_passaro() -> AnimationLibrary:
	var b := AnimationLibrary.new()
	# Asa fechada: em pé, encostada no corpo. Aberta: deitada e virada para o lado.
	var fechadas := {"AsaE:rotation": Vector3(-14, -4, -80), "AsaD:rotation": Vector3(-14, 4, 80), "Cauda:rotation": Vector3(-24, 0, 0), "Corpo:rotation": Vector3(-14, 0, 0), "Cabeca:rotation": Vector3(12, 0, 0)}
	var bater := func(alto: float, baixo: float) -> Dictionary:
		return {"AsaE:rotation": [Vector3(alto, -85, 0), Vector3(baixo, -85, 0)], "AsaD:rotation": [Vector3(alto, 85, 0), Vector3(baixo, 85, 0)],
			"Corpo:position": [Vector3.ZERO, Vector3(0, 0.035, 0)], "Corpo:rotation": [Vector3(8, 0, 0)], "Cabeca:rotation": [Vector3(-8, 0, 0)], "Cauda:rotation": [Vector3(0, 0, 0)]}
	var por := func(nome: String, duracao: float, quadros: Dictionary) -> void:
		_animacao(b, "passaro", nome, duracao, quadros, fechadas)
	por.call("idle", 2.8, {"Cabeca:rotation": [Vector3(12, 0, 0), Vector3(12, 28, 0), Vector3(8, 28, 12), Vector3(12, 0, 0), Vector3(12, -28, 0), Vector3(12, 0, 0)],
		"Cauda:rotation": [Vector3(-24, 0, 0), Vector3(-18, 0, 0)]})
	por.call("walk", 0.34, bater.call(48.0, -28.0))
	por.call("run", 0.24, bater.call(58.0, -36.0))
	por.call("eat", 0.7, {"Corpo:rotation": [Vector3(4, 0, 0), Vector3(30, 0, 0)], "Cabeca:rotation": [Vector3(10, 0, 0), Vector3(48, 0, 0)]})
	por.call("sleep", 2.6, {"Corpo:position": [Vector3(0, -0.055, 0), Vector3(0, -0.045, 0)], "Cabeca:rotation": [Vector3(30, 40, 0)], "Cabeca:position": [Vector3(0, -0.03, -0.02)]})
	por.call("positive", 0.6, {"Corpo:position": [Vector3.ZERO, Vector3(0, 0.1, 0)], "AsaE:rotation": [Vector3(10, -40, -40), Vector3(50, -85, 0)], "AsaD:rotation": [Vector3(10, 40, 40), Vector3(50, 85, 0)]})
	por.call("scared", 0.2, {"Corpo:position": [Vector3(0.008, -0.03, 0), Vector3(-0.008, -0.03, 0)], "AsaE:rotation": [Vector3(25, -50, -20)], "AsaD:rotation": [Vector3(25, 50, 20)], "Cabeca:rotation": [Vector3(-6, 0, 0)]})
	por.call("shake", 0.3, {"Corpo:rotation": [Vector3(-10, 0, 14), Vector3(-10, 0, -14)], "AsaE:rotation": [Vector3(20, -60, -10), Vector3(-10, -60, -10)], "AsaD:rotation": [Vector3(-10, 60, 10), Vector3(20, 60, 10)]})
	return b


static func _animar_hamster() -> AnimationLibrary:
	var b := AnimationLibrary.new()
	var por := func(nome: String, duracao: float, quadros: Dictionary) -> void:
		_animacao(b, "hamster", nome, duracao, quadros, {})
	var correr := func(passo: float, sobe: float) -> Dictionary:
		var f := Vector3(0, 0.015, passo)
		var t := Vector3(0, 0, -passo)
		return {"PataE:position": [f, t], "PataD:position": [t, f], "PeE:position": [t, f], "PeD:position": [f, t],
			"Corpo:position": [Vector3.ZERO, Vector3(0, sobe, 0), Vector3.ZERO, Vector3(0, sobe, 0)], "Corpo:rotation": [Vector3(0, 3, 0), Vector3(0, -3, 0)]}
	var em_pe := {"Corpo:position": [Vector3(0, 0.05, -0.02)], "Corpo:rotation": [Vector3(-38, 0, 0)], "PeE:rotation": [Vector3(38, 0, 0)], "PeD:rotation": [Vector3(38, 0, 0)]}
	por.call("idle", 2.4, {"Cabeca:rotation": [Vector3.ZERO, Vector3(-8, 0, 0), Vector3(-4, 18, 0), Vector3(-8, 0, 0), Vector3(-4, -18, 0)], "Corpo:position": [Vector3.ZERO, Vector3(0, 0.006, 0)]})
	por.call("walk", 0.3, correr.call(0.035, 0.012))
	por.call("run", 0.2, correr.call(0.05, 0.02))
	var come := em_pe.duplicate()
	come.merge({"PataE:position": [Vector3(-0.05, 0.05, 0.1), Vector3(-0.05, 0.07, 0.1)], "PataD:position": [Vector3(0.05, 0.05, 0.1), Vector3(0.05, 0.07, 0.1)], "Cabeca:rotation": [Vector3(38, 0, 0), Vector3(30, 0, 0)]})
	por.call("eat", 0.3, come)
	por.call("sleep", 2.4, {"Corpo:position": [Vector3(0, -0.035, 0), Vector3(0, -0.025, 0)], "Cabeca:position": [Vector3(0.02, -0.05, -0.03)], "Cabeca:rotation": [Vector3(18, 28, 0)]})
	var feliz := em_pe.duplicate()
	feliz.merge({"Corpo:position": [Vector3(0, 0.05, -0.02), Vector3(0, 0.12, -0.02)], "PataE:position": [Vector3(0, 0.03, 0.05), Vector3(0.02, 0.07, 0.06)], "PataD:position": [Vector3(0, 0.03, 0.05), Vector3(-0.02, 0.07, 0.06)], "Cabeca:rotation": [Vector3(24, 0, 0)]}, true)
	por.call("positive", 0.5, feliz)
	por.call("scared", 0.16, {"Corpo:position": [Vector3(0.008, -0.03, 0), Vector3(-0.008, -0.03, 0)], "Cabeca:rotation": [Vector3(10, 0, 0)]})
	por.call("shake", 0.24, {"Corpo:rotation": [Vector3(0, 0, 13), Vector3(0, 0, -13)]})
	return b
