class_name Icone
extends Control
## Bolinha colorida com a figura de uma moeda, um suprimento ou um cuidado.

const CORES := {
	"moeda": Color("e0a526"), "racao": Color("e58a2b"), "racao_especial": Color("9a6fc0"),
	"xampu": Color("3f8fd2"), "petisco": Color("b0713f"),
	"sementes": Color("7f9c3a"),
	"vacina": Color("2a9d9a"), "kit": Color("b0508f"),
	"biscoito": Color("c98f3c"), "sache": Color("d9548c"),
}
const FIGURAS := {"racao": "comida", "racao_especial": "comida", "xampu": "banho", "vacina": "vacina", "kit": "tratamento",
	"biscoito": "fazer_biscoito", "sache": "fazer_sache"}

var tipo := ""


static func criar(qual: String) -> Icone:
	var i := Icone.new()
	i.tipo = qual
	i.custom_minimum_size = Vector2(28, 28)
	i.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	i.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return i


func _draw() -> void:
	var c := size / 2.0
	draw_circle(c, 13, CORES[tipo], true, -1, true)
	match tipo:
		"moeda":
			draw_circle(c, 8.5, Color("fff0b8"), true, -1, true)
			draw_circle(c, 5.5, CORES.moeda, true, -1, true)
		"petisco":
			draw_line(c + Vector2(-4, 3), c + Vector2(4, -3), Color.WHITE, 4.0, true)
			for p in [Vector2(-6, 2), Vector2(-4, 5.5), Vector2(6, -2), Vector2(4, -5.5)]:
				draw_circle(c + p, 2.8, Color.WHITE, true, -1, true)
		"sementes":
			for p in [Vector2(-4.5, 3), Vector2(4.5, 3), Vector2(0, -4)]:
				draw_colored_polygon(PackedVector2Array([c + p + Vector2(0, -5), c + p + Vector2(3, 0.5), c + p + Vector2(0, 4), c + p + Vector2(-3, 0.5)]), Color.WHITE)
		_:
			Baloes.icone(self, FIGURAS[tipo], c)
