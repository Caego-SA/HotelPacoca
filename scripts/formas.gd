class_name Formas
## Peças simples que fazem o papel da arte no protótipo.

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
