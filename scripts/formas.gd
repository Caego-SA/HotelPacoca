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
