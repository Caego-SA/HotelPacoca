class_name Interface
extends CanvasLayer
## Todas as telas: título, preparação, dia, pausa e resumo.

const TINTA := Color("5b3a21")
const SUAVE := Color("8c6b4f")
const CREME := Color("fff6e6")
const DESTAQUE := Color("c4562f")
const NOME_SUPRIMENTO := {"racao": "Ração", "racao_especial": "Ração especial", "xampu": "Xampu"}

var hotel: Hotel
var _raiz: Control
var _tela: Control
var _hud: Control
var _relogio: Label
var _estado: Label
var _dica: Label
var _ficha: PanelContainer
var _ficha_texto: Label
var _avisos: VBoxContainer


static func criar(do_hotel: Hotel) -> Interface:
	var i := Interface.new()
	i.hotel = do_hotel
	return i


func _ready() -> void:
	var baloes := Baloes.new()
	baloes.hotel = hotel
	baloes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	baloes.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(baloes)
	_raiz = Control.new()
	_raiz.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.theme = _tema()
	add_child(_raiz)
	_montar_hud()
	hotel.fase_mudou.connect(_trocar_tela)
	hotel.aviso.connect(_mostrar_aviso)
	_trocar_tela()


func _caixa(cor: Color, margem: float, raio := 12) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = cor
	s.set_corner_radius_all(raio)
	s.set_content_margin_all(margem)
	return s


func _tema() -> Theme:
	var t := Theme.new()
	t.default_font_size = 18
	t.set_color("font_color", "Label", TINTA)
	t.set_stylebox("panel", "PanelContainer", _caixa(CREME, 16))
	var cores := {"normal": Color("f3d9ae"), "hover": Color("efc98c"), "pressed": Color("e0b26d"), "disabled": Color("efe6d6")}
	for estado in cores:
		var s := _caixa(cores[estado], 6, 8)
		s.content_margin_left = 12
		s.content_margin_right = 12
		t.set_stylebox(estado, "Button", s)
	var foco := _caixa(Color.TRANSPARENT, 0, 8)
	foco.set_border_width_all(2)
	foco.border_color = DESTAQUE
	t.set_stylebox("focus", "Button", foco)
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		t.set_color(estado, "Button", TINTA)
	t.set_color("font_disabled_color", "Button", Color("a8967f"))
	return t


# --- Durante o dia ---

func _montar_hud() -> void:
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_hud)
	_relogio = _painel_fixo(Control.PRESET_TOP_LEFT, 24)
	_estado = _painel_fixo(Control.PRESET_TOP_RIGHT, 18)
	_dica = _painel_fixo(Control.PRESET_CENTER_BOTTOM, 20)
	_ficha_texto = _painel_fixo(Control.PRESET_BOTTOM_LEFT, 17)
	_ficha = _ficha_texto.get_parent()
	_avisos = VBoxContainer.new()
	_avisos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_avisos.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP, Control.PRESET_MODE_MINSIZE, 16)
	_avisos.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hud.add_child(_avisos)


func _painel_fixo(lugar: Control.LayoutPreset, tamanho: int) -> Label:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _caixa(Color(CREME, 0.94), 10))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(p)
	p.set_anchors_and_offsets_preset(lugar, Control.PRESET_MODE_MINSIZE, 16)
	if lugar == Control.PRESET_TOP_RIGHT:
		p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	elif lugar == Control.PRESET_CENTER_BOTTOM:
		p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	if lugar in [Control.PRESET_CENTER_BOTTOM, Control.PRESET_BOTTOM_LEFT]:
		p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	return _rotulo(p, "", tamanho)


func _process(_delta: float) -> void:
	if hotel.fase != Hotel.Fase.DIA:
		return
	var minutos := int(hotel.relogio / Regras.DURACAO_DIA * 600.0)
	@warning_ignore("integer_division")
	_relogio.text = "Dia %d   %02d:%02d" % [hotel.partida.dia, 8 + minutos / 60, minutos % 60 / 10 * 10]
	_relogio.add_theme_color_override("font_color", DESTAQUE if hotel.relogio > Regras.DURACAO_DIA - 45.0 else TINTA)
	var e := hotel.partida.estoque
	_estado.text = "%d moedas   Ração %d   Especial %d   Xampu %d" % [hotel.partida.moedas, e.racao, e.racao_especial, e.xampu]

	var linhas: Array[String] = []
	var cuidar := hotel.jogador.opcao_cuidar()
	var guia := hotel.jogador.opcao_guia()
	if hotel.jogador.ocupada():
		linhas.append("Cuidando... andar cancela")
	else:
		if not cuidar.is_empty():
			linhas.append(cuidar.texto if cuidar.has("impedido") else "[E] " + cuidar.texto)
		if not guia.is_empty():
			linhas.append(guia.texto if guia.has("impedido") else "[Q] " + guia.texto)
	if hotel.pode_encerrar():
		linhas.append("[F] Tudo pronto: encerrar o dia")
	_dica.text = "\n".join(linhas)
	_dica.get_parent().visible = not linhas.is_empty()

	var p := hotel.jogador.pet_perto()
	_ficha.visible = p != null
	if p != null:
		_ficha_texto.text = _descrever(p)


func _descrever(p: Pet) -> String:
	var h := p.hospede
	var t := "%s\n%s %s\nSatisfação %d" % [h.nome, Regras.NOME_ESPECIE[h.especie].capitalize(), Regras.NOME_TEMPERAMENTO[h.temperamento], roundi(p.satisfacao)]
	if h.especial != "":
		t += "\nPrecisa de " + Regras.NOME_ESPECIAL[h.especial]
	var quer: Array[String] = []
	for pedido in p.pendentes():
		quer.append(Regras.NOME_PEDIDO[pedido.tipo])
	if not quer.is_empty():
		t += "\nQuer " + ", ".join(quer)
	if hotel.vizinho_incomoda(p):
		t += "\nIncomodado com o vizinho"
	return t


func _mostrar_aviso(texto: String) -> void:
	for antigo in _avisos.get_children():
		if antigo.get_meta("texto") == texto:
			return
	while _avisos.get_child_count() >= 3:
		var primeiro := _avisos.get_child(0)
		_avisos.remove_child(primeiro)
		primeiro.queue_free()
	var p := PanelContainer.new()
	p.set_meta("texto", texto)
	p.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	p.add_theme_stylebox_override("panel", _caixa(Color(TINTA, 0.9), 8))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_avisos.add_child(p)
	_rotulo(p, texto, 17, CREME)
	var t := p.create_tween()
	t.tween_interval(3.0)
	t.tween_property(p, "modulate:a", 0.0, 0.4)
	t.tween_callback(p.queue_free)


# --- Peças ---

func _rotulo(pai: Control, texto: String, tamanho := 18, cor := TINTA) -> Label:
	var l := Label.new()
	l.text = texto
	l.add_theme_font_size_override("font_size", tamanho)
	l.add_theme_color_override("font_color", cor)
	pai.add_child(l)
	return l


func _botao(pai: Control, texto: String, acao: Callable, ativo := true) -> Button:
	var b := Button.new()
	b.text = texto
	b.disabled = not ativo
	b.pressed.connect(acao)
	pai.add_child(b)
	return b


func _principal(b: Button) -> void:
	for estado in ["normal", "hover", "pressed"]:
		var s := _caixa(DESTAQUE if estado == "normal" else DESTAQUE.darkened(0.12), 10, 10)
		s.content_margin_left = 24
		s.content_margin_right = 24
		b.add_theme_stylebox_override(estado, s)
	for estado in ["font_color", "font_hover_color", "font_pressed_color", "font_focus_color"]:
		b.add_theme_color_override(estado, Color.WHITE)
	b.add_theme_font_size_override("font_size", 22)


func _linha(pai: Control, espaco := 8) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", espaco)
	pai.add_child(h)
	return h


func _coluna(pai: Control, espaco := 8) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", espaco)
	pai.add_child(v)
	return v


func _esticar(c: Control) -> Control:
	c.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return c


## Fundo escurecido com um painel no centro.
func _janela(largura: float) -> VBoxContainer:
	var fundo := ColorRect.new()
	fundo.color = Color(0.25, 0.15, 0.08, 0.45)
	fundo.set_anchors_preset(Control.PRESET_FULL_RECT)
	_raiz.add_child(fundo)
	_tela = fundo
	var centro := CenterContainer.new()
	centro.set_anchors_preset(Control.PRESET_FULL_RECT)
	fundo.add_child(centro)
	var p := PanelContainer.new()
	p.custom_minimum_size.x = largura
	p.add_theme_stylebox_override("panel", _caixa(CREME, 24, 18))
	centro.add_child(p)
	return _coluna(p, 12)


# --- Telas ---

func _trocar_tela() -> void:
	if _tela != null:
		_tela.queue_free()
		_tela = null
	_hud.visible = hotel.fase == Hotel.Fase.DIA
	match hotel.fase:
		Hotel.Fase.TITULO:
			_tela_titulo()
		Hotel.Fase.PREPARAR:
			for a in _avisos.get_children():
				a.queue_free()
			_tela_preparar()
		Hotel.Fase.DIA:
			if hotel.pausado:
				_tela_pausa()
		Hotel.Fase.RESUMO:
			_tela_resumo()


func _tela_titulo() -> void:
	var v := _janela(620)
	_rotulo(v, "Hotel Paçoca", 52, DESTAQUE).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo(v, "Cuide de cães e gatos, mantenha a paz\ne faça o hotel crescer.", 20).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_ajuda(v)
	var salva := Partida.carregar()
	var b: Button
	if salva != null:
		b = _botao(v, "Continuar no dia %d" % salva.dia, hotel.continuar_jogo)
		_botao(v, "Começar um novo jogo", _confirmar_novo)
	else:
		b = _botao(v, "Começar", hotel.novo_jogo)
	_principal(b)
	b.grab_focus.call_deferred()


func _confirmar_novo() -> void:
	_tela.queue_free()
	var v := _janela(480)
	_rotulo(v, "Começar do zero?", 28)
	_rotulo(v, "O jogo salvo será substituído quando\no primeiro dia terminar.")
	var h := _linha(v)
	_botao(h, "Voltar", _trocar_tela).grab_focus.call_deferred()
	_botao(h, "Começar do zero", hotel.novo_jogo)


func _ajuda(pai: Control) -> void:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 20)
	pai.add_child(g)
	for par in [
		["WASD ou setas", "Andar"],
		["E ou espaço", "Cuidar: comida, banho, remédio, limpeza, separar"],
		["Q", "Pegar o pet pela guia, ou deixá-lo no lugar"],
		["Esc ou P", "Pausar"],
	]:
		_rotulo(g, par[0], 17, DESTAQUE)
		_rotulo(g, par[1], 17)
	_rotulo(pai, "Coleira azul: calmo. Amarela: brincalhão. Vermelha: territorial.\nCães e gatos se estranham, e um territorial se estranha com qualquer um.", 16, SUAVE)


func _tela_pausa() -> void:
	var v := _janela(620)
	_rotulo(v, "Pausa", 32)
	_ajuda(v)
	var b := _botao(v, "Voltar ao jogo", func() -> void:
		hotel.pausado = false
		_trocar_tela())
	_principal(b)
	b.grab_focus.call_deferred()


## Refaz a tela depois de cada compra, para preços e limites ficarem em dia.
func _comprar(compra: Callable) -> void:
	compra.call()
	hotel.mapa.atualizar(hotel.partida)
	_trocar_tela()


func _tela_preparar() -> void:
	var j := hotel.partida
	var v := _janela(1130)
	var topo := _linha(v, 24)
	_esticar(_rotulo(topo, "Dia %d: preparar o hotel" % j.dia, 30))
	_rotulo(topo, "%d moedas" % j.moedas, 30, DESTAQUE)

	var colunas := _linha(v, 28)
	var chegam := _coluna(colunas, 4)
	chegam.custom_minimum_size.x = 250
	_rotulo(chegam, "Chegam hoje", 20, DESTAQUE)
	for h in j.hospedes():
		var extra: String = "" if h.especial == "" else ", " + Regras.NOME_ESPECIAL[h.especial]
		_rotulo(chegam, "%s (%s%s)" % [h.nome, Regras.NOME_ESPECIE[h.especie], extra], 17)

	var meio := _coluna(colunas, 8)
	_esticar(meio)
	_rotulo(meio, "Suprimentos", 20, DESTAQUE)
	var precisa := j.necessidade()
	for tipo in Regras.PRECO_SUPRIMENTO:
		var preco: int = Regras.PRECO_SUPRIMENTO[tipo]
		var l := _linha(meio)
		var nome := _coluna(l, 0)
		_esticar(nome)
		_rotulo(nome, "%s: %d" % [NOME_SUPRIMENTO[tipo], j.estoque[tipo]])
		_rotulo(nome, "usa até %d hoje, %d moedas cada" % [precisa[tipo], preco], 14, DESTAQUE if j.estoque[tipo] < precisa[tipo] else SUAVE)
		for n in [1, 5]:
			_botao(l, "+%d" % n, _comprar.bind(j.comprar_suprimento.bind(tipo, n)), j.moedas >= preco * n)

	_rotulo(meio, "Funcionários (até %d)" % Regras.FUNCIONARIOS_MAXIMO, 20, DESTAQUE)
	for f in Regras.FUNCIONARIOS:
		var dados: Dictionary = Regras.FUNCIONARIOS[f]
		var l := _linha(meio)
		var nome := _coluna(l, 0)
		_esticar(nome)
		_rotulo(nome, dados.nome)
		_rotulo(nome, "%s, %d por dia" % [dados.faz, dados.salario], 14, SUAVE)
		if f in j.funcionarios:
			_botao(l, "Dispensar", _comprar.bind(j.dispensar.bind(f)))
		else:
			_botao(l, "Contratar", _comprar.bind(j.contratar.bind(f)), j.funcionarios.size() < Regras.FUNCIONARIOS_MAXIMO)

	var direita := _coluna(colunas, 8)
	_esticar(direita)
	_rotulo(direita, "Melhorias", 20, DESTAQUE)
	_melhoria(direita, "Novo espaço", "%d de %d" % [j.espacos, Regras.ESPACOS_MAXIMO], Regras.PRECO_ESPACO, j.comprar_espaco, j.espacos < Regras.ESPACOS_MAXIMO)
	_melhoria(direita, "Banheira melhor", "banho na metade do tempo", Regras.PRECO_BANHEIRA, j.comprar_banheira, not j.banheira_melhor)
	_rotulo(direita, "Divisória entre espaços, %d moedas" % Regras.PRECO_DIVISORIA)
	var d := HFlowContainer.new()
	direita.add_child(d)
	for i in j.espacos - 1:
		_botao(d, "%d e %d" % [i + 1, i + 2], _comprar.bind(j.comprar_divisoria.bind(i)), j.moedas >= Regras.PRECO_DIVISORIA and not i in j.divisorias)
	_rotulo(direita, "Comedouro automático, %d moedas" % Regras.PRECO_COMEDOURO)
	var c := HFlowContainer.new()
	direita.add_child(c)
	for i in j.espacos:
		_botao(c, "%d" % (i + 1), _comprar.bind(j.comprar_comedouro.bind(i)), j.moedas >= Regras.PRECO_COMEDOURO and not i in j.comedouros)

	var abrir := _botao(v, "Abrir o hotel", hotel.abrir_hotel)
	abrir.size_flags_horizontal = Control.SIZE_SHRINK_END
	_principal(abrir)


func _melhoria(pai: Control, nome: String, detalhe: String, preco: int, compra: Callable, disponivel: bool) -> void:
	var l := _linha(pai)
	var textos := _coluna(l, 0)
	_esticar(textos)
	_rotulo(textos, nome)
	_rotulo(textos, detalhe, 14, SUAVE)
	_botao(l, "%d moedas" % preco if disponivel else "Completo", _comprar.bind(compra), disponivel and hotel.partida.moedas >= preco)


func _tela_resumo() -> void:
	var r := hotel.resumo
	var v := _janela(760)
	_rotulo(v, "Fim do dia %d" % r.dia, 32)
	var g := GridContainer.new()
	g.columns = 4
	g.add_theme_constant_override("h_separation", 24)
	v.add_child(g)
	for titulo in ["Pet", "Satisfação", "Pagou", "O que faltou"]:
		_rotulo(g, titulo, 15, SUAVE)
	for conta in r.contas:
		_rotulo(g, "%s (%s)" % [conta.hospede.nome, Regras.NOME_ESPECIE[conta.hospede.especie]])
		_rotulo(g, str(roundi(conta.satisfacao)), 18, Baloes.cor_satisfacao(conta.satisfacao).darkened(0.15))
		_rotulo(g, str(conta.valor))
		var faltas := _rotulo(g, ", ".join(conta.faltas) if not conta.faltas.is_empty() else "nada", 16)
		faltas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_esticar(faltas)
	_rotulo(v, "Recebido: %d     Salários: %d     Em caixa: %d moedas" % [r.recebido, r.salarios, hotel.partida.moedas], 20, DESTAQUE)
	for f in r.sairam:
		_rotulo(v, "%s foi embora: faltou dinheiro para o salário." % Regras.FUNCIONARIOS[f].nome)
	if not r.salvo:
		_rotulo(v, "Não foi possível salvar o progresso neste navegador.")
	var b := _botao(v, "Preparar o dia %d" % hotel.partida.dia, hotel.preparar)
	_principal(b)
	b.grab_focus.call_deferred()
