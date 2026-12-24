class_name Formas
## Peças simples feitas em código e modelos prontos da pasta arte.

static var _materiais := {}


static func material(cor: Color) -> StandardMaterial3D:
	if not _materiais.has(cor):
		var m := StandardMaterial3D.new()
		m.albedo_color = cor
		m.roughness = 0.9
		if cor.a < 1.0:
			m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_materiais[cor] = m
	return _materiais[cor]


static func peca(pai: Node3D, malha: Mesh, posicao: Vector3, cor: Color) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = malha
	n.material_override = material(cor)
	n.position = posicao
	pai.add_child(n)
	return n


static func caixa(pai: Node3D, tamanho: Vector3, posicao: Vector3, cor: Color) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = tamanho
	return peca(pai, m, posicao, cor)


static func esfera(pai: Node3D, raio: float, posicao: Vector3, cor: Color, escala := Vector3.ONE) -> MeshInstance3D:
	var m := SphereMesh.new()
	m.radius = raio
	m.height = raio * 2.0
	m.radial_segments = 16
	m.rings = 8
	var n := peca(pai, m, posicao, cor)
	n.scale = escala
	return n


static func cilindro(pai: Node3D, base: float, topo: float, altura: float, posicao: Vector3, cor: Color) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.bottom_radius = base
	m.top_radius = topo
	m.height = altura
	m.radial_segments = 16
	return peca(pai, m, posicao, cor)


## Coloca um modelo com o centro da base em `posicao`, no tamanho dado por `escala`.
static func modelo(pai: Node3D, arquivo: String, posicao: Vector3, escala := 1.0, giro := 0.0) -> Node3D:
	var cena: Node3D = load("res://arte/%s.glb" % arquivo).instantiate()
	var caixa_total := AABB()
	var primeira := true
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		var t := Transform3D.IDENTITY
		var n: Node3D = m
		while n != cena:
			t = n.transform * t
			n = n.get_parent()
		var c := t * m.get_aabb()
		caixa_total = c if primeira else caixa_total.merge(c)
		primeira = false
		_fosco(m)
	var suporte := Node3D.new()
	suporte.position = posicao
	suporte.rotation_degrees.y = giro
	suporte.scale = Vector3.ONE * escala
	pai.add_child(suporte)
	suporte.add_child(cena)
	var meio := caixa_total.get_center()
	cena.transform = Transform3D(Basis.IDENTITY, Vector3(-meio.x, -caixa_total.position.y, -meio.z))
	return suporte


## Sem reflexos no cenário, um material metálico ficaria preto.
static func _fosco(m: MeshInstance3D) -> void:
	for i in m.mesh.get_surface_count():
		var material_atual := m.mesh.surface_get_material(i)
		if material_atual is StandardMaterial3D:
			material_atual.metallic = 0.0
			material_atual.roughness = 0.9


## Personagem animado: o pivô do modelo é mantido, porque as animações dependem dele.
static func personagem(pai: Node3D, arquivo: String, escala: float, textura := "") -> AnimationPlayer:
	var cena: Node3D = load("res://arte/%s.glb" % arquivo).instantiate()
	cena.scale = Vector3.ONE * escala
	pai.add_child(cena)
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		_fosco(m)
		if textura != "":
			m.material_override = _com_textura(m.mesh.surface_get_material(0), textura)
	var animacoes: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
	for nome in animacoes.get_animation_list():
		animacoes.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	return animacoes


static func _com_textura(original: Material, textura: String) -> Material:
	if not _materiais.has(textura):
		var m: StandardMaterial3D = original.duplicate()
		m.albedo_texture = load("res://arte/%s.png" % textura)
		_materiais[textura] = m
	return _materiais[textura]


static func animar(animacoes: AnimationPlayer, nome: String, velocidade := 1.0) -> void:
	animacoes.speed_scale = velocidade
	if animacoes.current_animation != nome:
		animacoes.play(nome, 0.15)


## Chão com textura que se repete a cada `ladrilho` metros.
static func piso(pai: Node3D, textura: String, area: Rect2, altura: float, ladrilho: float) -> MeshInstance3D:
	var m := PlaneMesh.new()
	m.size = area.size
	var meio := area.get_center()
	var n := peca(pai, m, Vector3(meio.x, altura, meio.y), Color.WHITE)
	n.material_override = _revestimento(textura, area.size / ladrilho)
	return n


static func _revestimento(textura: String, vezes: Vector2) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_texture = load("res://arte/pisos/%s.png" % textura)
	m.uv1_scale = Vector3(vezes.x, vezes.y, 1)
	m.roughness = 0.95
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	return m


## Água de telhado: um plano inclinado, com a beirada mais baixa virada para +z.
static func telhado(pai: Node3D, tamanho: Vector2, posicao: Vector3, inclinacao: float) -> MeshInstance3D:
	var m := BoxMesh.new()
	m.size = Vector3(tamanho.x, 0.12, tamanho.y)
	var n := peca(pai, m, posicao, Color("c9603f"))
	var face := PlaneMesh.new()
	face.size = tamanho
	var telhas := peca(n, face, Vector3(0, 0.065, 0), Color.WHITE)
	telhas.material_override = _revestimento("telha", tamanho / 1.2)
	n.rotation_degrees.x = inclinacao
	return n


## Junta as peças paradas em uma malha só (mais uma por textura), para a placa de vídeo
## receber poucos comandos por quadro. `fora` lista os nós que ainda mudam.
static func fundir(raiz: Node3D, fora: Array[Node3D] = []) -> void:
	var grupos := {}
	var pilha: Array[Node] = raiz.get_children()
	var usados: Array[Node] = []
	while not pilha.is_empty():
		var n: Node = pilha.pop_back()
		if n in fora or n is Label3D or n is AnimationPlayer:
			continue
		pilha.append_array(n.get_children())
		if not (n is MeshInstance3D):
			continue
		var t := Transform3D.IDENTITY
		var p: Node3D = n
		while p != raiz:
			t = p.transform * t
			p = p.get_parent()
		for i in n.mesh.get_surface_count():
			var m: StandardMaterial3D = n.material_override if n.material_override != null else n.mesh.surface_get_material(i)
			var chave: Variant = m if m.albedo_texture != null else null
			if not grupos.has(chave):
				grupos[chave] = {"v": PackedVector3Array(), "n": PackedVector3Array(), "c": PackedColorArray(), "u": PackedVector2Array(), "i": PackedInt32Array()}
			_somar(grupos[chave], n.mesh.surface_get_arrays(i), t, m.albedo_color)
		usados.append(n)
	for n: MeshInstance3D in usados:
		n.mesh = null
	for chave: Variant in grupos:
		var g: Dictionary = grupos[chave]
		var a := []
		a.resize(Mesh.ARRAY_MAX)
		a[Mesh.ARRAY_VERTEX] = g.v
		a[Mesh.ARRAY_NORMAL] = g.n
		a[Mesh.ARRAY_COLOR] = g.c
		a[Mesh.ARRAY_INDEX] = g.i
		if chave != null:
			a[Mesh.ARRAY_TEX_UV] = g.u
		var malha := ArrayMesh.new()
		malha.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
		var junto := MeshInstance3D.new()
		junto.mesh = malha
		junto.material_override = chave if chave != null else _material_por_vertice()
		raiz.add_child(junto)


static func _somar(g: Dictionary, a: Array, t: Transform3D, cor: Color) -> void:
	var inicio: int = g.v.size()
	var vertices: PackedVector3Array = a[Mesh.ARRAY_VERTEX]
	var cores := PackedColorArray()
	cores.resize(vertices.size())
	cores.fill(cor)
	g.v.append_array(t * vertices)
	g.n.append_array(Transform3D(t.basis.inverse().transposed(), Vector3.ZERO) * (a[Mesh.ARRAY_NORMAL] as PackedVector3Array))
	g.c.append_array(cores)
	var uvs := PackedVector2Array()
	if a[Mesh.ARRAY_TEX_UV] != null:
		uvs = a[Mesh.ARRAY_TEX_UV]
	uvs.resize(vertices.size())
	g.u.append_array(uvs)
	var indices := PackedInt32Array()
	if a[Mesh.ARRAY_INDEX] != null:
		indices = a[Mesh.ARRAY_INDEX]
	else:
		indices = PackedInt32Array(range(vertices.size()))
	for i in indices.size():
		indices[i] += inicio
	g.i.append_array(indices)


static func _material_por_vertice() -> StandardMaterial3D:
	if not _materiais.has("vertice"):
		var m := StandardMaterial3D.new()
		m.vertex_color_use_as_albedo = true
		m.vertex_color_is_srgb = true
		m.roughness = 0.9
		_materiais["vertice"] = m
	return _materiais["vertice"]
