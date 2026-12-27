class_name Personagens
extends RefCounted
## Monta os hóspedes e as pessoas em estilo facetado, já com as animações que o jogo chama:
## `idle, walk, run, eat, sleep, positive, scared, shake` nos pets e
## `idle, walk, sprint, interact-right, emote-yes` nas pessoas.

const PADRAO := {"lisa": 0, "rajada": 1, "manto": 2, "pintas": 3, "siames": 4, "manchas": 5, "mascara": 6}
## Cada pelagem: modelo, desenho e cores (base, clara, escura e olhos). Sem modelo, quem monta é `Pequenos`.
## A ordem é a dos jogos salvos.
const PELAGENS := {
	"cao": [
		{"modelo": "shiba", "padrao": "lisa", "base": "c08040", "clara": "e6bd85", "escura": "5a3a20"},
		{"modelo": "husky", "padrao": "mascara", "base": "4b4f57", "clara": "f2f0ec", "escura": "15161a", "olhos": "6fb6e6"},
		{"modelo": "shiba", "padrao": "mascara", "base": "c9793a", "clara": "f6e6cf", "escura": "5a3a20"},
		{"modelo": "shiba", "padrao": "manto", "base": "a9622f", "clara": "f7f1e6", "escura": "1d1614", "orelha_caida": true},
		{"modelo": "husky", "padrao": "pintas", "base": "f4f1ea", "clara": "ffffff", "escura": "17130f", "orelha_caida": true}],
	"gato": [
		{"modelo": "gato", "padrao": "rajada", "base": "8d7b66", "clara": "e9dfd0", "escura": "2c231b", "olhos": "b9c23c"},
		{"modelo": "gato", "padrao": "rajada", "base": "de8f45", "clara": "fbe6c9", "escura": "a8521c", "olhos": "d9a02c"},
		{"modelo": "gato", "padrao": "lisa", "base": "2b272a", "clara": "3a3538", "escura": "0c0b0c", "olhos": "e8c22c"},
		{"modelo": "gato", "padrao": "siames", "base": "e9d9c0", "clara": "f8efe0", "escura": "3b2820", "olhos": "4aa3e0"},
		{"modelo": "gato", "padrao": "manchas", "base": "d9843c", "clara": "faf6ee", "escura": "231c1a", "olhos": "9fbf4a"}],
	"passaro": [
		{"base": "a9adb3", "clara": "c9ccd0", "escura": "6d7178", "rosto": "f6dc62", "bico": "b9a99a", "bochecha": "ee8237", "crista": true},
		{"base": "5fae3c", "clara": "9ad54f", "escura": "39453a", "rosto": "f5e05a", "bico": "e3b04a", "riscos": true},
		{"base": "4d94d6", "clara": "8cc3ee", "escura": "33415a", "rosto": "f5f4ee", "bico": "d9b56a", "riscos": true},
		{"base": "f6c62c", "clara": "fbdd6b", "escura": "d99a1c", "bico": "f0a08a"},
		{"base": "4da34a", "clara": "a5cf5c", "escura": "2c6f8f", "rosto": "f08a52", "bico": "f3e3c8"}],
	"hamster": [
		{"base": "d99a4e", "clara": "fbeeda", "escura": "a86c36"},
		{"base": "9b9693", "clara": "f1eeea", "escura": "6f6a69", "faixa": "4b4645"},
		{"base": "f0dcb8", "clara": "fff8ea", "escura": "d6b98a"},
		{"base": "f4f1ec", "clara": "ffffff", "escura": "d8cfc6"},
		{"base": "f6f1e8", "clara": "fffaf2", "escura": "2c2625", "traseira": "2f2928"}],
}
const ESCALA_PET := {"cao": 0.36, "gato": 0.24}
const ESCALA_PESSOA := 1.12
## Acima desta velocidade, em metros por segundo, a pessoa corre.
const VELOCIDADE_CORRIDA := 2.5
const ANGULO_ORELHA := 125.0
const OURO := Color("ffc928")

static var _pelos := {}
static var _movimentos := {}
static var _pele: StandardMaterial3D
static var _plastico: StandardMaterial3D


static func pet(pai: Node3D, especie: String, pelo: int) -> AnimationPlayer:
	var pelagem: Dictionary = PELAGENS[especie][pelo]
	if not pelagem.has("modelo"):
		return Pequenos.montar(pai, especie, pelagem)
	var cena: Node3D = load("res://arte/pets/%s.glb" % pelagem.modelo).instantiate()
	cena.scale = Vector3.ONE * ESCALA_PET[especie]
	# O gato original olha para o lado; aqui todos olham para a frente (+Z).
	cena.rotation.y = -PI / 2 if especie == "gato" else 0.0
	pai.add_child(cena)
	_malha(cena).material_override = _material_do_pelo(especie, pelo, false)
	var animacoes: AnimationPlayer = cena.find_children("*", "AnimationPlayer", true, false)[0]
	_repetir(animacoes)
	if especie == "gato" and not animacoes.has_animation("run"):
		animacoes.get_animation_library("").add_animation("run", animacoes.get_animation("walk"))
	if pelagem.get("orelha_caida", false):
		_baixar_orelhas(animacoes, _esqueleto(cena))
	return animacoes


static func fechar_olhos(pai: Node3D, especie: String, pelo: int, fechados: bool) -> void:
	if especie in Pequenos.REPOUSO:
		Pequenos.fechar_olhos(pai, fechados)
		return
	_malha(pai).material_override = _material_do_pelo(especie, pelo, fechados)


## Coleira na cor do temperamento e, para os hóspedes VIP, uma coroa.
static func enfeitar(pai: Node3D, especie: String, cor: Color, vip: bool) -> void:
	if especie in Pequenos.REPOUSO:
		Pequenos.enfeitar(pai, especie, cor, vip)
		return
	var esqueleto := _esqueleto(pai)
	var gato := especie == "gato"
	var pescoco := _prender(esqueleto, "Bone.002" if gato else "Neck2", gato)
	var anel := TorusMesh.new()
	anel.inner_radius = 0.36
	anel.outer_radius = 0.5
	anel.rings = 10
	anel.ring_segments = 5
	var coleira := Formas.peca(pescoco, anel, Vector3(0, 0.3, 0.42) if gato else Vector3(0, 0.1, 0.02), cor)
	coleira.scale = Vector3(1.38, 1.4, 1.42) if gato else Vector3(0.98, 1.3, 1.02)
	coleira.rotation_degrees.x = 38 if gato else 28
	Formas.esfera(pescoco, 0.13, Vector3(0, -0.16, 0.92) if gato else Vector3(0, -0.16, 0.47), OURO)
	if not vip:
		return
	var coroa := _prender(esqueleto, "Bone.003" if gato else "Head", gato)
	Formas.cilindro(coroa, 0.26, 0.32, 0.2, Vector3(0, 0.52, 0), OURO)
	for i in 5:
		var volta := Vector3(0.27, 0.68, 0).rotated(Vector3.UP, TAU * i / 5.0)
		Formas.cilindro(coroa, 0.08, 0.0, 0.2, volta, OURO)


## Colar de proteção de quem foi castrado: um cone transparente em volta da cabeça do cão ou do gato.
static func por_colar(pai: Node3D, especie: String) -> void:
	var gato := especie == "gato"
	var pescoco := _prender(_esqueleto(pai), "Bone.002" if gato else "Neck2", gato)
	var cone := CylinderMesh.new()
	cone.bottom_radius = 0.55
	cone.top_radius = 1.0
	cone.height = 0.85
	cone.radial_segments = 14
	cone.cap_top = false
	cone.cap_bottom = false
	var colar := Formas.peca(pescoco, cone, Vector3(0, 0.55, 0.75) if gato else Vector3(0, 0.4, 0.3), Color.WHITE)
	colar.rotation_degrees.x = 38 if gato else 28
	colar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if _plastico == null:
		_plastico = StandardMaterial3D.new()
		_plastico.albedo_color = Color(0.86, 0.95, 1.0, 0.55)
		_plastico.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_plastico.cull_mode = BaseMaterial3D.CULL_DISABLED
	colar.material_override = _plastico
	# A borda clara deixa o colar visível de longe.
	var borda := TorusMesh.new()
	borda.inner_radius = 0.95
	borda.outer_radius = 1.07
	borda.rings = 14
	borda.ring_segments = 4
	Formas.peca(colar, borda, Vector3(0, 0.425, 0), Color("f7fbff"))


## Boné de quem trabalha ao ar livre. Os eixos do ponto são os do mundo, com a pessoa de frente (+Z).
static func bone(pai: Node3D, cor: Color) -> void:
	var cabeca := _prender(_esqueleto(pai), "Bip01 Head")
	Formas.esfera(cabeca, 0.15, Vector3(0, 0.125, 0.015), cor, Vector3(1, 0.85, 1.08))
	Formas.caixa(cabeca, Vector3(0.17, 0.02, 0.13), Vector3(0, 0.125, 0.2), cor.darkened(0.2))


static func pessoa(pai: Node3D, modelo: String) -> AnimationPlayer:
	var cena: Node3D = load("res://arte/gente/%s.glb" % modelo).instantiate()
	cena.scale = Vector3.ONE * ESCALA_PESSOA
	pai.add_child(cena)
	if _pele == null:
		_pele = StandardMaterial3D.new()
		_pele.vertex_color_use_as_albedo = true
		_pele.vertex_color_is_srgb = true
		_pele.roughness = 1.0
	for m: MeshInstance3D in cena.find_children("*", "MeshInstance3D", true, false):
		m.material_override = _pele
	var animacoes := AnimationPlayer.new()
	cena.add_child(animacoes)
	animacoes.root_node = animacoes.get_path_to(cena)
	var tipo := "f" if "female" in modelo else "m"
	animacoes.add_animation_library("", _biblioteca(tipo, str(cena.get_path_to(_esqueleto(cena)))))
	return animacoes


## Caminhada ou corrida, no ritmo em que os pés acompanham o chão.
static func andar(animacoes: AnimationPlayer, velocidade: float) -> void:
	var nome := "sprint" if velocidade > VELOCIDADE_CORRIDA else "walk"
	Formas.animar(animacoes, nome, velocidade / animacoes.get_animation(nome).get_meta("ritmo"))


## As animações ficam em um arquivo por tipo de esqueleto e são divididas por todas as pessoas.
static func _biblioteca(tipo: String, caminho: String) -> AnimationLibrary:
	if not _movimentos.has(tipo):
		var fonte: Node = load("res://arte/gente/movimentos_%s.glb" % tipo).instantiate()
		var origem: AnimationPlayer = fonte.find_children("*", "AnimationPlayer", true, false)[0]
		_repetir(origem)
		var biblioteca: AnimationLibrary = origem.get_animation_library("").duplicate(true)
		for nome in biblioteca.get_animation_list():
			var a := biblioteca.get_animation(nome)
			for t in a.get_track_count():
				a.track_set_path(t, NodePath("%s:%s" % [caminho, str(a.track_get_path(t)).get_slice(":", 1)]))
			_andar_no_lugar(a)
		fonte.free()
		_movimentos[tipo] = biblioteca
	return _movimentos[tipo]


## A caminhada e a corrida originais levam o corpo para a frente e o devolvem ao início a cada volta.
## Quem move a pessoa é o jogo, então esse avanço sai e fica anotado como `ritmo`, em metros por segundo.
static func _andar_no_lugar(a: Animation) -> void:
	for t in range(a.get_track_count() - 1, -1, -1):
		if a.track_get_type(t) != Animation.TYPE_POSITION_3D or not str(a.track_get_path(t)).ends_with(":Root"):
			continue
		var avanco: Vector3 = a.track_get_key_value(t, a.track_get_key_count(t) - 1) - a.track_get_key_value(t, 0)
		if avanco.length() > 0.1:
			a.set_meta("ritmo", avanco.length() * ESCALA_PESSOA / a.length)
			a.remove_track(t)


static func _repetir(animacoes: AnimationPlayer) -> void:
	for nome in animacoes.get_animation_list():
		animacoes.get_animation(nome).loop_mode = Animation.LOOP_LINEAR


static func _malha(cena: Node) -> MeshInstance3D:
	return cena.find_children("*", "MeshInstance3D", true, false)[0]


static func _esqueleto(cena: Node) -> Skeleton3D:
	return cena.find_children("*", "Skeleton3D", true, false)[0]


## Um ponto que acompanha o osso, mas com os eixos do mundo e na medida do modelo (cerca de 3 de altura).
static func _prender(esqueleto: Skeleton3D, osso: String, modelo_de_lado := false) -> Node3D:
	var preso := BoneAttachment3D.new()
	preso.bone_name = esqueleto.get_bone_name(_osso(esqueleto, osso))
	esqueleto.add_child(preso)
	var ponto := Node3D.new()
	var repouso := esqueleto.get_bone_global_rest(_osso(esqueleto, osso))
	var para_o_modelo := esqueleto.transform
	var acima: Node = esqueleto.get_parent()
	while acima != null and acima is Node3D and acima.get_parent() != null and acima.scene_file_path == "":
		para_o_modelo = acima.transform * para_o_modelo
		acima = acima.get_parent()
	var no_modelo := para_o_modelo * repouso
	ponto.transform = no_modelo.affine_inverse() * Transform3D(Basis.IDENTITY, no_modelo.origin)
	preso.add_child(ponto)
	if modelo_de_lado:
		ponto.rotate_object_local(Vector3.UP, PI / 2)
	return ponto


## O Godot troca o ponto dos nomes por sublinhado.
static func _osso(esqueleto: Skeleton3D, nome: String) -> int:
	return maxi(esqueleto.find_bone(nome), esqueleto.find_bone(nome.replace(".", "_")))


static func _baixar_orelhas(animacoes: AnimationPlayer, esqueleto: Skeleton3D) -> void:
	for lado in ["L", "R"]:
		var osso := _osso(esqueleto, "Ear2." + lado)
		var final_do_caminho := ":" + esqueleto.get_bone_name(osso)
		for nome in animacoes.get_animation_list():
			var a := animacoes.get_animation(nome)
			for t in range(a.get_track_count() - 1, -1, -1):
				if a.track_get_type(t) == Animation.TYPE_ROTATION_3D and str(a.track_get_path(t)).ends_with(final_do_caminho):
					a.track_set_enabled(t, false)
		var base := esqueleto.get_bone_global_rest(esqueleto.get_bone_parent(osso)).basis.orthonormalized()
		var eixo := (base.inverse() * Vector3(0, 0, -1 if lado == "L" else 1)).normalized()
		var repouso := esqueleto.get_bone_rest(osso).basis.get_rotation_quaternion()
		esqueleto.set_bone_pose_rotation(osso, Quaternion(eixo, deg_to_rad(ANGULO_ORELHA)) * repouso)


static func _material_do_pelo(especie: String, pelo: int, dormindo: bool) -> ShaderMaterial:
	var chave := "%s_%d_%s" % [especie, pelo, dormindo]
	if not _pelos.has(chave):
		var p: Dictionary = PELAGENS[especie][pelo]
		var m := ShaderMaterial.new()
		m.shader = load("res://arte/pets/pelagem.gdshader")
		m.set_shader_parameter("dormindo", dormindo)
		m.set_shader_parameter("gato", especie == "gato")
		m.set_shader_parameter("padrao", PADRAO[p.padrao])
		m.set_shader_parameter("base", Color(p.base))
		m.set_shader_parameter("claro", Color(p.clara))
		m.set_shader_parameter("escuro", Color(p.escura))
		m.set_shader_parameter("iris", Color(p.get("olhos", "6b431f")))
		_pelos[chave] = m
	return _pelos[chave]
