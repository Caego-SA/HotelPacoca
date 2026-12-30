class_name Efeitos
extends Node3D
## O que só enfeita a cena: partículas, chuva, o anel sob o pet escolhido e os tutores.

const TIPOS := {
	"coracao": {"figura": "coracao", "cor": "f0567a", "quantas": 6, "vida": 1.3, "tamanho": 0.34, "sobe": 1.6, "abre": 35.0, "peso": 0.0},
	"limpo": {"figura": "estrela", "cor": "8fd8ee", "quantas": 8, "vida": 0.8, "tamanho": 0.26, "sobe": 1.8, "abre": 60.0, "peso": -1.5},
	"estrela": {"figura": "estrela", "cor": "ffc928", "quantas": 12, "vida": 1.2, "tamanho": 0.32, "sobe": 3.2, "abre": 50.0, "peso": -3.0},
	"briga": {"figura": "nuvem", "cor": "d8c7b0", "quantas": 12, "vida": 0.9, "tamanho": 0.7, "sobe": 1.4, "abre": 90.0, "peso": 0.0},
	"festa": {"figura": "", "cor": "ffffff", "quantas": 60, "vida": 2.2, "tamanho": 0.16, "sobe": 6.5, "abre": 45.0, "peso": -6.0},
}
## Quantos do mesmo tipo podem aparecer ao mesmo tempo.
const REPETICOES := 3

var hotel: Hotel
var _prontas := {}
var _vez := {}
var _bolhas: CPUParticles3D
var _chuva: Array[CPUParticles3D] = []
var _chuva_da_ala: Array[CPUParticles3D] = []
var _chuva_da_fazenda: CPUParticles3D
var _chuva_da_fabrica: CPUParticles3D
var _anel: MeshInstance3D
var _tutores: Array[Tutor] = []
var _trazidos := 0


func _ready() -> void:
	for tipo in TIPOS:
		var lista: Array[CPUParticles3D] = []
		for i in REPETICOES:
			lista.append(_explosao(TIPOS[tipo]))
		_prontas[tipo] = lista
		_vez[tipo] = 0
	hotel.brilhou.connect(_soltar)

	_bolhas = _particulas("bolha", Color.WHITE, 0.24)
	_bolhas.amount = 14
	_bolhas.lifetime = 1.6
	_bolhas.position = Mapa.BANHEIRA + Vector3(0, 0.8, 0)
	_bolhas.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	_bolhas.emission_box_extents = Vector3(0.8, 0.1, 0.35)
	_bolhas.direction = Vector3.UP
	_bolhas.spread = 20.0
	_bolhas.gravity = Vector3.ZERO
	_bolhas.initial_velocity_min = 0.5
	_bolhas.initial_velocity_max = 1.1

	# Chove só no jardim: o hotel aparece sem teto, mas tem telhado.
	for faixa in [Rect2(-22, -8, 9.4, 22), Rect2(12.6, -8, 9.4, 22), Rect2(-12.5, 7.6, 25, 6)]:
		# Na frente ela nasce mais baixa, para não passar diante do salão.
		_chuva.append(_faixa_de_chuva(faixa, 7.0 if faixa.position.y < 0.0 else 2.6))
	# Com a ala oeste, a primeira faixa dá lugar a estas duas, em volta dela.
	for faixa in [Rect2(-22, 0.2, 9.4, 13.8), Rect2(-31, -8, 6.2, 22)]:
		_chuva_da_ala.append(_faixa_de_chuva(faixa, 2.6 if faixa.position.y > 0.0 else 7.0))

	_chuva_da_fazenda = _faixa_de_chuva(Rect2(22, -8, 33, 22), 7.0)
	_chuva_da_fabrica = _faixa_de_chuva(Rect2(55, 1, 12, 13), 7.0)

	var aro := TorusMesh.new()
	aro.inner_radius = 0.58
	aro.outer_radius = 0.68
	aro.rings = 32
	aro.ring_segments = 4
	_anel = Formas.peca(self, aro, Vector3.ZERO, Color("fff6e6"))
	_anel.scale.y = 0.15
	_anel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_anel.visible = false


func _particulas(figura: String, cor: Color, tamanho: float) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.emitting = false
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var quadro := QuadMesh.new()
	quadro.size = Vector2.ONE * tamanho
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true
	m.vertex_color_use_as_albedo = true
	m.albedo_color = cor
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if figura != "":
		m.albedo_texture = load("res://arte/particulas/%s.png" % figura)
	quadro.material = m
	p.mesh = quadro
	var some := Gradient.new()
	some.offsets = [0.0, 0.7, 1.0]
	some.colors = [Color.WHITE, Color.WHITE, Color(1, 1, 1, 0)]
	p.color_ramp = some
	add_child(p)
	return p


func _explosao(t: Dictionary) -> CPUParticles3D:
	var p := _particulas(t.figura, Color(t.cor), t.tamanho)
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = t.quantas
	p.lifetime = t.vida
	p.direction = Vector3.UP
	p.spread = t.abre
	p.initial_velocity_min = t.sobe * 0.6
	p.initial_velocity_max = t.sobe
	p.gravity = Vector3(0, t.peso, 0)
	p.scale_amount_min = 0.7
	p.scale_amount_max = 1.2
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.35
	if t.figura == "":
		# Confete: papéis coloridos que giram.
		var cores := Gradient.new()
		cores.interpolation_mode = Gradient.GRADIENT_INTERPOLATE_CONSTANT
		cores.offsets = [0.0, 0.25, 0.5, 0.75]
		cores.colors = [Color("e4572e"), Color("ffc928"), Color("4f9d69"), Color("3f8fd2")]
		p.color_initial_ramp = cores
		p.angle_max = 360.0
		p.angular_velocity_min = -300.0
		p.angular_velocity_max = 300.0
	return p


func _faixa_de_chuva(faixa: Rect2, altura: float) -> CPUParticles3D:
	var p := _particulas("", Color(0.75, 0.87, 1.0, 0.6), 1.0)
	p.mesh.size = Vector2(0.035, 0.75)
	p.mesh.material.billboard_mode = BaseMaterial3D.BILLBOARD_FIXED_Y
	p.amount = int(faixa.get_area() * altura * 0.09)
	p.lifetime = altura / 12.0
	p.preprocess = p.lifetime
	p.position = Vector3(faixa.get_center().x, altura, faixa.get_center().y)
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = Vector3(faixa.size.x / 2.0, 0.5, faixa.size.y / 2.0)
	p.direction = Vector3.DOWN
	p.spread = 0.0
	p.gravity = Vector3.ZERO
	p.initial_velocity_min = 11.0
	p.initial_velocity_max = 13.0
	return p


func _soltar(tipo: String, onde: Vector3) -> void:
	var p: CPUParticles3D = _prontas[tipo][_vez[tipo]]
	_vez[tipo] = (_vez[tipo] + 1) % REPETICOES
	p.position = Vector3(onde.x, 1.1 if tipo != "limpo" else 0.3, onde.z)
	p.restart()


## O tutor entra logo atrás do pet que acabou de chegar.
func trazer(p: Pet) -> void:
	var t := Tutor.criar(_trazidos + p.hospede.pelo)
	_trazidos += 1
	_tutores.append(t)
	add_child(t)


func limpar() -> void:
	for t in _tutores:
		t.queue_free()
	_tutores.clear()


func passo(dt: float) -> void:
	for i in range(_tutores.size() - 1, -1, -1):
		if _tutores[i].passo(dt):
			_tutores[i].queue_free()
			_tutores.remove_at(i)


func _process(_delta: float) -> void:
	var no_dia := hotel.fase == Hotel.Fase.DIA
	_bolhas.emitting = no_dia and hotel.pets.any(func(p: Pet) -> bool: return p.tomando_banho)
	var chovendo := hotel.fase in [Hotel.Fase.DIA, Hotel.Fase.PREPARAR] and hotel.partida.evento() == "chuva"
	var com_ala := "ala" in hotel.partida.itens
	for c in _chuva + _chuva_da_ala:
		var cai := chovendo and (not com_ala if c == _chuva[0] else com_ala or not c in _chuva_da_ala)
		c.emitting = cai
		c.visible = cai
	_chuva_da_fazenda.emitting = chovendo and "fazenda" in hotel.partida.itens
	_chuva_da_fazenda.visible = _chuva_da_fazenda.emitting
	_chuva_da_fabrica.emitting = chovendo and "fabrica" in hotel.partida.itens
	_chuva_da_fabrica.visible = _chuva_da_fabrica.emitting
	var perto := hotel.jogador.pet_perto() if no_dia else null
	_anel.visible = perto != null and not perto.tomando_banho
	if perto != null:
		_anel.position = perto.position + Vector3(0, 0.05, 0)
