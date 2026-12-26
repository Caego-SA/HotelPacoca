class_name Som
extends Node
## Música e efeitos. A preferência de silêncio fica guardada no navegador.

const ARQUIVO := "user://som.json"
const VOZES := 8
const VOLUME_MUSICA := -15.0
## Efeitos que se repetem muito não tocam de novo antes deste intervalo.
const INTERVALO := 0.12
## Voz do pet, e como ela fica quando ele está bravo.
const VOZ_DO_PET := {
	"cao": ["latido", "rosnado"], "gato": ["miado", "bufo"],
	"passaro": ["piado", "piado_bravo"], "hamster": ["guincho", "guincho_bravo"],
}

signal mudou

var musica_ligada := true
var efeitos_ligados := true
var _musica: AudioStreamPlayer
var _agua: AudioStreamPlayer
var _vozes: Array[AudioStreamPlayer] = []
var _sons := {}
var _ultimo := {}


func _ready() -> void:
	var guardado: Variant = JSON.parse_string(FileAccess.get_file_as_string(ARQUIVO)) if FileAccess.file_exists(ARQUIVO) else null
	if guardado is Dictionary:
		musica_ligada = bool(guardado.get("musica", true))
		efeitos_ligados = bool(guardado.get("efeitos", true))
	for i in VOZES:
		_vozes.append(_voz())
	_agua = _voz()
	_agua.stream = _som("agua")
	_musica = _voz()
	_musica.stream = load("res://arte/sons/musica.ogg")
	_musica.volume_db = VOLUME_MUSICA
	# A música termina em silêncio e recomeça, sem depender de repetição no navegador.
	_musica.finished.connect(_tocar_musica)
	_tocar_musica()


func _voz() -> AudioStreamPlayer:
	var v := AudioStreamPlayer.new()
	add_child(v)
	return v


func _som(nome: String) -> AudioStream:
	if not _sons.has(nome):
		_sons[nome] = load("res://arte/sons/%s.wav" % nome)
	return _sons[nome]


func _tocar_musica() -> void:
	if musica_ligada:
		_musica.play()


## `tom` muda a altura: cada pet tem a sua voz.
func tocar(nome: String, tom := 1.0, volume := -6.0) -> void:
	var agora := Time.get_ticks_msec() / 1000.0
	if not efeitos_ligados or agora - _ultimo.get(nome, -1.0) < INTERVALO:
		return
	_ultimo[nome] = agora
	for v in _vozes:
		if not v.playing:
			v.stream = _som(nome)
			v.pitch_scale = tom
			v.volume_db = volume
			v.play()
			return


func voz_do_pet(p: Pet, bravo := false) -> void:
	tocar(VOZ_DO_PET[p.hospede.especie][1 if bravo else 0], 0.85 + 0.08 * p.hospede.pelo)


func agua(correndo: bool) -> void:
	if correndo and efeitos_ligados:
		if not _agua.playing:
			_agua.volume_db = -8.0
			_agua.play()
	elif _agua.playing:
		_agua.stop()


func alternar_musica() -> void:
	musica_ligada = not musica_ligada
	_aplicar()


func alternar_efeitos() -> void:
	efeitos_ligados = not efeitos_ligados
	_aplicar()


## Tecla M: silencia tudo, ou religa tudo.
func alternar_tudo() -> void:
	var ligar := not (musica_ligada or efeitos_ligados)
	musica_ligada = ligar
	efeitos_ligados = ligar
	_aplicar()


func _aplicar() -> void:
	if not musica_ligada:
		_musica.stop()
	elif not _musica.playing:
		_musica.play()
	if not efeitos_ligados:
		for v in _vozes:
			v.stop()
		_agua.stop()
	var f := FileAccess.open(ARQUIVO, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify({"musica": musica_ligada, "efeitos": efeitos_ligados}))
		f.close()
	mudou.emit()
