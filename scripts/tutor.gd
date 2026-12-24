class_name Tutor
extends Node3D
## Quem traz o pet: entra com ele, espera um instante na recepção e vai embora. Só enfeita.

const MODELOS := ["male_adult_04", "female_adult_02", "male_adult_01", "female_adult_05", "business_male_01", "female_adult_08"]
const FORA := Vector3(-6.3, 0, 13)
const DENTRO := Vector3(-6.3, 0, 4.6)
const VELOCIDADE := 3.0

var _espera := 1.6
var _saindo := false
var _animacoes: AnimationPlayer


static func criar(modelo: int) -> Tutor:
	var t := Tutor.new()
	t._animacoes = Personagens.pessoa(t, MODELOS[modelo % MODELOS.size()])
	t.position = Mapa.PORTA + Vector3(0, 0, 1.4)
	return t


## Devolve verdadeiro quando já foi embora.
func passo(dt: float) -> bool:
	var alvo := FORA if _saindo else DENTRO
	var falta := alvo - position
	if falta.length() > 0.1:
		position = position.move_toward(alvo, VELOCIDADE * dt)
		rotation.y = lerp_angle(rotation.y, atan2(falta.x, falta.z), minf(1.0, dt * 10.0))
		Personagens.andar(_animacoes, VELOCIDADE)
		return false
	if _saindo:
		return true
	_espera -= dt
	Formas.animar(_animacoes, "emote-yes")
	_saindo = _espera <= 0.0
	return false
