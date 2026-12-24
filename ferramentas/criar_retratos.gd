extends SceneTree
## Fotografa cada pelagem para o álbum, em arte/retratos.
## Rode com: godot --rendering-driver opengl3 --resolution 256x256 -s res://ferramentas/criar_retratos.gd


func _initialize() -> void:
	_fotografar.call_deferred()


func _fotografar() -> void:
	DirAccess.make_dir_recursive_absolute("res://arte/retratos")
	var estudio := SubViewport.new()
	estudio.size = Vector2i(256, 256)
	estudio.transparent_bg = true
	estudio.own_world_3d = true
	estudio.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(estudio)
	var luz := DirectionalLight3D.new()
	luz.rotation_degrees = Vector3(-45, -30, 0)
	luz.light_energy = 0.45
	estudio.add_child(luz)
	var ambiente := WorldEnvironment.new()
	ambiente.environment = Environment.new()
	ambiente.environment.background_mode = Environment.BG_COLOR
	ambiente.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	ambiente.environment.ambient_light_color = Color.WHITE
	ambiente.environment.ambient_light_energy = 0.35
	estudio.add_child(ambiente)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = 1.35
	camera.position = Vector3(0.9, 1.0, 3.0)
	estudio.add_child(camera)
	camera.look_at(Vector3(0, 0.5, 0))
	for especie in Pet.ARQUIVO:
		for pelo in 5:
			var pet := Node3D.new()
			estudio.add_child(pet)
			var animacoes := Formas.personagem(pet, Pet.ARQUIVO[especie], Pet.ESCALA, "pets/pelo_%s_%d" % [especie, pelo])
			Formas.animar(animacoes, "idle")
			for i in 4:
				await process_frame
			await RenderingServer.frame_post_draw
			var foto := estudio.get_texture().get_image()
			foto.resize(96, 96, Image.INTERPOLATE_LANCZOS)
			foto.save_png("res://arte/retratos/%s_%d.png" % [especie, pelo])
			pet.free()
	quit()
