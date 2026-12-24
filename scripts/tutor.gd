class_name Tutor
extends Node3D
## Quem traz o pet: entra com ele, espera um instante na recepção e vai embora. Só enfeita.

const MODELOS := ["male-b", "female-a", "male-c", "female-d", "male-e", "female-f"]
const FORA := Vector3(-6.3, 0, 13)
const DENTRO := Vector3(-6.3, 0, 4.6)
const VELOCIDADE := 3.0

var _espera := 1.6
var _saindo := false
var _animacoes: AnimationPlayer


static func criar(modelo: int) -> Tutor:
	var t := Tutor.new()
	t._animacoes = Formas.personagem(t, "gente/character-" + MODELOS[modelo % MODELOS.size()], 2.1)
	t.position = Mapa.PORTA + Vector3(0, 0, 1.4)
	return t


## Devolve verdadeiro quando já foi embora.
func passo(dt: float) -> bool:
	var alvo := FORA if _saindo else DENTRO
	var falta := alvo - position
	if falta.length() > 0.1:
		position = position.move_toward(alvo, VELOCIDADE * dt)
		rotation.y = lerp_angle(rotation.y, atan2(falta.x, falta.z), minf(1.0, dt * 10.0))
		Formas.animar(_animacoes, "walk")
		return false
	if _saindo:
		return true
	_espera -= dt
	Formas.animar(_animacoes, "emote-yes")
	_saindo = _espera <= 0.0
	return false
