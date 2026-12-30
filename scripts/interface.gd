class_name Interface
extends CanvasLayer
## Todas as telas: título, preparação, dia, pausa e resumo.

const TINTA := Color("5b3a21")
const SUAVE := Color("8c6b4f")
const CREME := Color("fff6e6")
const DESTAQUE := Color("c4562f")
const NOME_SUPRIMENTO := {"racao": "Ração", "racao_especial": "Ração especial", "xampu": "Xampu", "petisco": "Petisco",
	"sementes": "Sementes",
	"vacina": "Vacina", "kit": "Kit de tratamento", "biscoito": "Biscoito", "sache": "Sachê"}
## O que só a fábrica faz, e para que serve.
const DA_FABRICA := {"biscoito": "da fábrica, agrada mais que o petisco", "sache": "da fábrica, deixa a felicidade no máximo"}
const NOME_SERVICO := {"vacina": "Vacinas", "tratamento": "Tratamentos", "castracao": "Castrações", "emergencia": "Emergências"}
## Altura das três colunas da preparação: com o desafio do dia, a tela ainda cabe em 720.
const ALTURA_LISTAS := 470.0
const COR_FRIO := Color("2f7fa3")
const TRANCADO := Color("a8967f")

var hotel: Hotel
var _raiz: Control
var _tela: Control
var _hud: Control
var _relogio: Label
## Quantidades no alto da tela: tipo -> Label, e o ícone ao lado de cada uma.
var _quantias := {}
var _icones := {}
var _evento: Label
var _dentro: Label
var _sensacao: Label
var _fora: Label
## Os botões do ar, na ordem esfriar, desligar e aquecer, e o estilo de cada um ligado e desligado.
var _botoes_ar: Array[Button] = []
var _ar_mostrado := 99
var _taxi: Label
var _dica: Label
var _ficha: PanelContainer
var _ficha_texto: Label
var _avisos: VBoxContainer
## Linhas dos objetivos: {texto, barra}.
var _objetivos: Array[Dictionary] = []
var _relogio_noite: Label
var _atendidos_noite: Label
var _dica_noite: Label
var _nivel: Label
var _reputacao: ProgressBar
## Onde cada lista da loja estava: nome -> posição.
var _rolagens := {}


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
	hotel.som.mudou.connect(func() -> void:
		_mostrar_aviso("Som ligado" if hotel.som.musica_ligada or hotel.som.efeitos_ligados else "Som desligado"))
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
	t.set_stylebox("normal", "LineEdit", _caixa(Color("f6e3bd"), 10, 8))
	t.set_stylebox("focus", "LineEdit", foco)
	t.set_color("font_color", "LineEdit", TINTA)
	t.set_color("caret_color", "LineEdit", DESTAQUE)
	t.set_color("font_placeholder_color", "LineEdit", TRANCADO)
	return t


# --- Durante o dia ---

func _montar_hud() -> void:
	_hud = Control.new()
	_hud.set_anchors_preset(Control.PRESET_FULL_RECT)
	_hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(_hud)
	_relogio = _painel_fixo(Control.PRESET_TOP_LEFT, 24)
	var alto: PanelContainer = _painel_fixo(Control.PRESET_TOP_RIGHT, 18).get_parent()
	alto.get_child(0).queue_free()
	var quantias := _linha(alto, 6)
	for tipo in Icone.CORES:
		_icones[tipo] = Icone.criar(tipo)
		quantias.add_child(_icones[tipo])
		_quantias[tipo] = _rotulo(quantias, "", 20)
		_quantias[tipo].custom_minimum_size.x = 34
	var esquerda := _empilhar(_relogio)
	_nivel = _rotulo(esquerda, "", 16, DESTAQUE)
	_reputacao = _barra_reputacao(esquerda)
	_evento = _rotulo(esquerda, "", 15, SUAVE)
	_taxi = _rotulo(esquerda, "", 15, DESTAQUE)
	_montar_temperatura(esquerda)
	var canto: PanelContainer = _painel_fixo(Control.PRESET_BOTTOM_RIGHT, 15).get_parent()
	canto.get_child(0).queue_free()
	var metas := _coluna(canto, 3)
	metas.custom_minimum_size.x = 270
	for i in Objetivos.ATIVOS:
		var texto := _rotulo(metas, "", 15)
		var barra := _barra(metas, Color("4f9d69"))
		barra.custom_minimum_size.y = 6
		_objetivos.append({"texto": texto, "barra": barra})
	_dica = _painel_fixo(Control.PRESET_CENTER_BOTTOM, 20)
	_ficha_texto = _painel_fixo(Control.PRESET_BOTTOM_LEFT, 17)
	_ficha = _ficha_texto.get_parent()
	_avisos = VBoxContainer.new()
	_avisos.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# Embaixo, acima das dicas, para não cobrir os pets nos espaços.
	_avisos.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM, Control.PRESET_MODE_MINSIZE, 130)
	_avisos.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_avisos.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_hud.add_child(_avisos)


## Quantos graus faz e os botões do ar, que também atendem pelas teclas 1, 2 e 3.
func _montar_temperatura(pai: Control) -> void:
	var graus := _linha(pai, 10)
	graus.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_dentro = _rotulo(graus, "", 22)
	_sensacao = _rotulo(graus, "", 15, SUAVE)
	_sensacao.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	_fora = _rotulo(pai, "", 15, SUAVE)
	var botoes := _linha(pai, 4)
	botoes.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for i in 3:
		var b := Button.new()
		b.text = str(i + 1)
		b.tooltip_text = ["Esfriar", "Desligar o ar", "Aquecer"][i]
		b.alignment = HORIZONTAL_ALIGNMENT_RIGHT
		b.custom_minimum_size = Vector2(52, 32)
		b.add_theme_font_size_override("font_size", 16)
		b.draw.connect(func() -> void:
			var c := Vector2(18, b.size.y / 2.0)
			b.draw_circle(c, 11.5, [COR_FRIO, SUAVE, Baloes.COR_CALOR][i], true, -1, true)
			b.draw_set_transform(c, 0.0, Vector2.ONE * 0.85)
			Baloes.icone(b, ["frio", "desligar", "calor"][i], Vector2.ZERO))
		b.focus_mode = Control.FOCUS_NONE  # Espaço e Enter continuam a ser do jogo.
		b.pressed.connect(hotel.ligar_ar.bind(i - 1))
		botoes.add_child(b)
		_botoes_ar.append(b)


func _atualizar_temperatura() -> void:
	var graus := Regras.graus_de_incomodo(hotel.temperatura)
	_dentro.text = "%d °C" % roundi(hotel.temperatura)
	_dentro.add_theme_color_override("font_color", TINTA if graus == 0.0 else (Baloes.COR_CALOR if graus > 0.0 else COR_FRIO))
	_sensacao.text = "agradável" if graus == 0.0 else ("calor" if graus > 0.0 else "frio")
	_fora.text = "Lá fora: %d °C" % roundi(hotel.temperatura_fora())
	if _ar_mostrado == hotel.ar:
		return
	_ar_mostrado = hotel.ar
	for i in _botoes_ar.size():
		var ligado := i - 1 == hotel.ar
		var cor: Color = [COR_FRIO, SUAVE, Baloes.COR_CALOR][i] if ligado else Color("f3d9ae")
		for estado in ["normal", "hover", "pressed"]:
			var s := _caixa(cor if ligado or estado == "normal" else Color("efc98c"), 4, 8)
			s.content_margin_left = 8
			s.content_margin_right = 8
			_botoes_ar[i].add_theme_stylebox_override(estado, s)
		for estado in ["font_color", "font_hover_color", "font_pressed_color"]:
			_botoes_ar[i].add_theme_color_override(estado, Color.WHITE if ligado else TINTA)


func _empilhar(rotulo: Label) -> VBoxContainer:
	var painel := rotulo.get_parent()
	painel.remove_child(rotulo)
	var v := _coluna(painel, 4)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(rotulo)
	return v


func _painel_fixo(lugar: Control.LayoutPreset, tamanho: int) -> Label:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", _caixa(Color(CREME, 0.94), 10))
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_hud.add_child(p)
	p.set_anchors_and_offsets_preset(lugar, Control.PRESET_MODE_MINSIZE, 16)
	if lugar in [Control.PRESET_TOP_RIGHT, Control.PRESET_BOTTOM_RIGHT]:
		p.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	elif lugar == Control.PRESET_CENTER_BOTTOM:
		p.grow_horizontal = Control.GROW_DIRECTION_BOTH
	if lugar in [Control.PRESET_CENTER_BOTTOM, Control.PRESET_BOTTOM_LEFT, Control.PRESET_BOTTOM_RIGHT]:
		p.grow_vertical = Control.GROW_DIRECTION_BEGIN
	return _rotulo(p, "", tamanho)


func _process(_delta: float) -> void:
	if hotel.fase == Hotel.Fase.NOITE and not hotel.pausado:
		_atualizar_noite()
	if hotel.fase != Hotel.Fase.DIA:
		return
	var minutos := int(hotel.relogio / Regras.DURACAO_DIA * 600.0)
	@warning_ignore("integer_division")
	_relogio.text = "Dia %d   %02d:%02d" % [hotel.partida.dia, 8 + minutos / 60, minutos % 60 / 10 * 10]
	_relogio.add_theme_color_override("font_color", DESTAQUE if hotel.relogio > Regras.DURACAO_DIA - 45.0 else TINTA)
	var e := hotel.partida.estoque
	for tipo in _quantias:
		if Regras.SUPRIMENTO_EXIGE.has(tipo):
			_quantias[tipo].visible = hotel.partida.conhece(tipo)
			_icones[tipo].visible = _quantias[tipo].visible
		var n: int = hotel.partida.moedas if tipo == "moeda" else e[tipo]
		_quantias[tipo].text = Regras.com_pontos(n)
		_quantias[tipo].add_theme_color_override("font_color", TINTA if n > 0 else TRANCADO)
	_atualizar_temperatura()
	var acontece := hotel.partida.evento()
	_evento.visible = acontece != "calmo"
	_evento.text = Regras.EVENTOS[acontece].nome
	if acontece == "fiscal":
		_evento.text += "\nSujeiras no hotel: %d" % hotel.sujeiras.size()
	if hotel.partida.desafio_aceito:
		_evento.text = _evento.text + "\n" if _evento.visible else ""
		_evento.text += _andamento_desafio()
		_evento.visible = true
	var no_taxi := hotel.taxi.a_bordo.size()
	_taxi.visible = no_taxi > 0
	_taxi.text = "Táxi: %d a bordo, chega em %d s" % [no_taxi, ceili(hotel.taxi.falta)] if hotel.taxi.falta > 0.0 else "Táxi: os pets estão descendo"
	_nivel.text = "Nível %d" % hotel.partida.nivel
	_reputacao.max_value = Regras.reputacao_do_nivel(hotel.partida.nivel)
	_reputacao.value = hotel.partida.reputacao
	for i in _objetivos.size():
		var o := hotel.partida.objetivos[i]
		_objetivos[i].texto.text = "%s   %d/%d" % [Objetivos.texto(o), mini(o.feito, o.meta), o.meta]
		_objetivos[i].barra.max_value = o.meta
		_objetivos[i].barra.value = o.feito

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
	if hotel.jogador.opcao_petisco() != null and not hotel.jogador.ocupada():
		linhas.append("[R] Dar %s para %s" % [hotel.qual_petisco(), hotel.jogador.opcao_petisco().hospede.nome])
	if hotel.jogador.opcao_sache() != null and not hotel.jogador.ocupada():
		linhas.append("[T] Dar sachê para " + hotel.jogador.opcao_sache().hospede.nome)
	if hotel.pode_encerrar():
		var falta: Array[String] = []
		if hotel.colheitas_prontas() > 0:
			falta.append("%d para colher" % hotel.colheitas_prontas())
		if not hotel.carga.is_empty():
			falta.append("%d para entregar" % hotel.carga.size())
		linhas.append("[F] Tudo pronto: encerrar o dia" + (" (na fazenda: %s)" % " e ".join(falta) if not falta.is_empty() else ""))
	if not hotel.carga.is_empty() and hotel.jogador.position.x > Fazenda.CERCA:
		linhas.append("No carrinho: %d%s" % [hotel.carga.size(), ", com trigo para moer" if "trigo" in hotel.carga else ""])
	_dica.text = "\n".join(linhas)
	_dica.get_parent().visible = not linhas.is_empty()

	var p := hotel.jogador.pet_perto()
	_ficha.visible = p != null
	if p != null:
		_ficha_texto.text = _descrever(p)


func _andamento_desafio() -> String:
	var texto: String = "Desafio do dia:\n" + Regras.DESAFIOS[hotel.partida.desafio()].nome
	if hotel.desafio_perdido():
		return texto + "\n(perdido)"
	if hotel.partida.desafio() == "carinhoso":
		return texto + "\n(%d de %d)" % [hotel.pets_com_carinho(), Regras.PETS_CARINHOSO]
	return texto


func _descrever(p: Pet) -> String:
	var h := p.hospede
	var t := "%s\n%s %s\nSatisfação %d" % [h.nome, Regras.NOME_ESPECIE[h.especie].capitalize(), Regras.NOME_TEMPERAMENTO[h.temperamento], roundi(p.satisfacao)]
	if h.dias > 1:
		t += "\nEstadia: dia %d de %d%s" % [h.dia_da_estadia, h.dias, "" if Regras.dorme_no_hotel(h) else ", vai embora hoje"]
	if h.coracoes > 0:
		t += "\nAmizade %d de %d" % [h.coracoes, Regras.CORACOES_MAXIMO]
	t += "\nCarinhos hoje: %d de %d" % [p.carinhos, Regras.CARINHOS_POR_DIA]
	if h.vip:
		t += "\nHóspede VIP: paga em dobro"
	if h.especial != "":
		t += "\nPrecisa de " + Regras.NOME_ESPECIAL[h.especial]
	var quer: Array[String] = []
	for pedido in p.pendentes():
		quer.append(Regras.NOME_PEDIDO[pedido.tipo])
	if not quer.is_empty():
		t += "\nQuer " + ", ".join(quer)
	if p.doente():
		t += "\nDoente: pode passar para outros\nquando brincam juntos"
	elif p.vacinado_hoje or h.get("imune", false):
		t += "\nVacina em dia"
	if p.repousando():
		t += "\nDe repouso: sem banho nem brincadeira"
	elif h.get("castrado", false):
		t += "\nCastrado: suja menos" + (" e não disputa\nterritório" if h.temperamento == "territorial" else "")
	if p.servico() != "":
		t += "\nLeve pela guia até " + Regras.NOME_SALA[Regras.SERVICOS[p.servico()].sala]
	if p.aulas() == Regras.TRUQUES.size():
		t += "\nFormado: não se estranha com ninguém"
	elif p.aulas() > 0:
		t += "\nJá sabe " + " e ".join(Regras.TRUQUES.slice(0, p.aulas()))
	if p.pendente("aula"):
		t += "\nLeve pela guia até a escola"
	var graus := hotel.incomodo_da_temperatura(p)
	if graus != 0.0:
		t += "\nCom calor" if graus > 0.0 else "\nCom frio"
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
	b.pressed.connect(func() -> void: hotel.som.tocar("clique"))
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
		Hotel.Fase.NOITE:
			if hotel.pausado:
				_tela_pausa()
			else:
				_tela_noite()


func _tela_titulo() -> void:
	var v := _janela(1080)
	_rotulo(v, "Hotel Paçoca", 52, DESTAQUE).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_rotulo(v, "Cuide dos hóspedes, mantenha a paz e faça o hotel crescer.", 20).horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var meio := _linha(v, 24)
	_ajuda(_esticar(_coluna(meio)))
	_botoes_som(_coluna(meio))
	var jogos := _linha(v, 12)
	var ultimo := Partida.ultimo_jogo()
	for n in range(1, Partida.JOGOS + 1):
		_cartao_do_jogo(jogos, n, n == ultimo)


## Um dos jogos salvos. O último jogado fica em destaque, pronto para o Enter.
func _cartao_do_jogo(pai: Control, n: int, destaque: bool) -> void:
	var cartao := PanelContainer.new()
	cartao.add_theme_stylebox_override("panel", _caixa(Color("f6e3bd"), 12))
	# Todos com a mesma largura, seja qual for o texto.
	cartao.custom_minimum_size.x = 249
	_esticar(cartao)
	pai.add_child(cartao)
	var v := _coluna(cartao, 6)
	var alto := _linha(v)
	_esticar(_rotulo(alto, "Jogo %d" % n, 20, DESTAQUE))
	var salva := Partida.carregar_jogo(n)
	var b: Button
	if salva != null:
		_rotulo(v, "Dia %d, hotel nível %d" % [salva.dia, salva.nivel], 16)
		_esticar_altura(v)
		_rotulo(alto, "%s moedas" % Regras.com_pontos(salva.moedas), 15, SUAVE)
		b = _botao(v, "Continuar", hotel.continuar_jogo.bind(n))
		_botao(v, "Recomeçar", _confirmar_novo.bind(n, salva.dia))
	else:
		_rotulo(v, "Vazio", 16, SUAVE)
		_esticar_altura(v)
		b = _botao(v, "Começar", hotel.novo_jogo.bind(n))
	if destaque:
		_principal(b)
		b.grab_focus.call_deferred()


## Um vão que empurra para baixo o que vem depois dele.
func _esticar_altura(pai: Control) -> void:
	var vao := Control.new()
	vao.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pai.add_child(vao)


func _confirmar_novo(n: int, dia: int) -> void:
	_tela.queue_free()
	var v := _janela(480)
	_rotulo(v, "Começar do zero?", 28)
	_rotulo(v, "O jogo %d, que está no dia %d, será substituído.\nOs outros jogos não mudam." % [n, dia])
	var h := _linha(v)
	_botao(h, "Voltar", _trocar_tela).grab_focus.call_deferred()
	_botao(h, "Começar do zero", hotel.novo_jogo.bind(n))


func _ajuda(pai: Control) -> void:
	var g := GridContainer.new()
	g.columns = 2
	g.add_theme_constant_override("h_separation", 20)
	pai.add_child(g)
	for par in [
		["WASD ou setas", "Andar"],
		["E ou espaço", "Cuidar: comida, água, banho, remédio, limpeza, separar, carinho"],
		["Q", "Pegar o pet pela guia, ou deixá-lo no lugar"],
		["R", "Dar um petisco ou biscoito, quando tiver"],
		["T", "Dar um sachê da fábrica, que deixa a felicidade no máximo"],
		["1, 2 e 3", "Ar do hotel: esfriar, desligar e aquecer"],
		["Esc ou P", "Pausar"],
		["M", "Ligar ou desligar o som"],
	]:
		_rotulo(g, par[0], 17, DESTAQUE)
		_rotulo(g, par[1], 17)
	_rotulo(pai, "Coleira azul: calmo. Amarela: brincalhão. Vermelha: territorial.\nEspécies diferentes se estranham, e um territorial se estranha com qualquer um.\nPássaros e hamsters, que chegam mais tarde, convivem entre si.\nPets muito satisfeitos viram amigos, voltam outros dias e dão gorjetas maiores.\nAlguns pets ficam até %d dias: dormem no hotel e pagam uma diária por dia." % Regras.ESTADIA_MAXIMA, 16, SUAVE)


func _botoes_som(pai: Control) -> void:
	var som := hotel.som
	var l := _linha(pai)
	var musica := _botao(l, "", som.alternar_musica)
	var efeitos := _botao(l, "", som.alternar_efeitos)
	for b: Button in [musica, efeitos]:
		_esticar(b)
		# Sem isto, o Enter depois do clique mexeria no som em vez de começar o jogo.
		b.focus_mode = Control.FOCUS_NONE
	var escrever := func() -> void:
		if is_instance_valid(musica) and is_instance_valid(efeitos):
			musica.text = "Música: " + ("ligada" if som.musica_ligada else "desligada")
			efeitos.text = "Efeitos: " + ("ligados" if som.efeitos_ligados else "desligados")
	escrever.call()
	som.mudou.connect(escrever)
	l.tree_exiting.connect(func() -> void: som.mudou.disconnect(escrever))


func _tela_pausa() -> void:
	var v := _janela(620)
	_rotulo(v, "Pausa", 32)
	_ajuda(v)
	_botoes_som(v)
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


func _previsao() -> String:
	var graus := Regras.previsao(hotel.partida.semente, hotel.partida.dia)
	var incomodo := Regras.graus_de_incomodo(graus)
	return "Lá fora: até %d °C, %s" % [roundi(graus), "agradável" if incomodo == 0.0 else ("vai esquentar" if incomodo > 0.0 else "vai esfriar")]


func _tela_preparar() -> void:
	var j := hotel.partida
	var v := _janela(1180)
	var topo := _linha(v, 16)
	_esticar(_rotulo(topo, "Dia %d: preparar o hotel" % j.dia, 30))
	_botao(topo, "Álbum de hóspedes: %d de %d" % [j.clientes.size(), Regras.nomes_do_album(j.itens).size()], _abrir_album)
	_botao(topo, "Código", _abrir_codigo)
	_botao(topo, "Trocar de jogo", hotel.trocar_de_jogo)
	_rotulo(topo, "%s moedas" % Regras.com_pontos(j.moedas), 30, DESTAQUE)
	var hoje: Dictionary = Regras.EVENTOS[j.evento()]
	var faixa := PanelContainer.new()
	faixa.add_theme_stylebox_override("panel", _caixa(Color("f6e3bd"), 8, 10))
	v.add_child(faixa)
	var frase := _linha(faixa, 12)
	_rotulo(frase, hoje.nome, 20, DESTAQUE)
	_esticar(_rotulo(frase, hoje.faz, 17))
	_rotulo(frase, _previsao(), 17)
	if j.liberado("desafio"):
		_faixa_desafio(v)

	var colunas := _linha(v, 28)
	var esquerda := _rolo(colunas, "chegam", ALTURA_LISTAS, 6)
	esquerda.custom_minimum_size.x = 310
	_rotulo(esquerda, "Hotel nível %d" % j.nivel, 20, DESTAQUE)
	_barra_reputacao(esquerda)
	_rotulo(esquerda, _proximo_nivel(), 14, SUAVE).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_rotulo(esquerda, "Objetivos (prêmio em moedas)", 20, DESTAQUE)
	for o in j.objetivos:
		var meta := _linha(esquerda, 6)
		_esticar(_rotulo(meta, Objetivos.texto(o), 15)).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_rotulo(meta, "%d de %d, +%d" % [mini(o.feito, o.meta), o.meta, o.moedas], 14, SUAVE)
	var ficaram: Control = null
	if not j.hospedados.is_empty():
		_rotulo(esquerda, "Dormiram no hotel", 20, DESTAQUE)
		ficaram = _coluna(esquerda, 0)
	_rotulo(esquerda, "Chegam hoje", 20, DESTAQUE)
	var chegam := _coluna(esquerda, 0)
	for h in j.hospedes():
		var extra: String = "" if h.especial == "" else ", " + Regras.NOME_ESPECIAL[h.especial]
		var pede := {"vacina": ", vacina", "tratamento": ", doente", "castracao": ", castração", "aula": ", aula"}
		for tipo in pede:
			if Regras.pede(h, tipo):
				extra += pede[tipo]
		if h.dia_da_estadia > 1:
			extra += ", dia %d de %d" % [h.dia_da_estadia, h.dias]
		elif h.dias > 1:
			extra += ", fica %d dias" % h.dias
		var linha := _linha(chegam if h.dia_da_estadia == 1 else ficaram, 6)
		var quem := _rotulo(linha, "%s (%s%s%s)" % [h.nome, Regras.NOME_ESPECIE[h.especie], ", VIP" if h.vip else "", extra], 15)
		# Com muitos pedidos, a linha quebra em vez de alargar a tela.
		quem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_esticar(quem)
		if h.coracoes > 0:
			_coracoes(linha, h.coracoes, 14)

	var meio := _rolo(colunas, "suprimentos", ALTURA_LISTAS, 6)
	_esticar(meio.get_parent())
	_rotulo(meio, "Suprimentos", 20, DESTAQUE)
	var precisa := j.necessidade()
	for tipo in Regras.PRECO_SUPRIMENTO:
		if Regras.SUPRIMENTO_EXIGE.has(tipo) and not j.vende(tipo):
			continue
		if not j.liberado(tipo):
			_bloqueado(meio, NOME_SUPRIMENTO[tipo], Regras.nivel_de(tipo))
			continue
		var preco := j.preco_suprimento(tipo)
		var l := _linha(meio)
		l.add_child(Icone.criar(tipo))
		var nome := _coluna(l, 0)
		_esticar(nome)
		_rotulo(nome, "%s: %d" % [NOME_SUPRIMENTO[tipo], j.estoque[tipo]])
		var uso := "1 por pet ao dia, agrada na hora" if tipo == "petisco" else "usa até %d hoje" % precisa[tipo]
		_rotulo(nome, "%s, %d moedas" % [uso, preco], 14, DESTAQUE if j.estoque[tipo] < precisa[tipo] else SUAVE)
		for n in [1, 5]:
			_botao(l, "+%d" % n, _comprar.bind(j.comprar_suprimento.bind(tipo, n)), j.moedas >= preco * n)

	for tipo: String in DA_FABRICA:
		if not j.conhece(tipo):
			continue
		var l := _linha(meio)
		l.add_child(Icone.criar(tipo))
		var nome := _coluna(l, 0)
		_esticar(nome)
		_rotulo(nome, "%s: %d" % [NOME_SUPRIMENTO[tipo], j.estoque[tipo]])
		_rotulo(nome, DA_FABRICA[tipo], 14, SUAVE)

	_rotulo(meio, "Funcionários (até %d)" % j.limite_funcionarios(), 20, DESTAQUE)
	for f in Regras.FUNCIONARIOS:
		var dados: Dictionary = Regras.FUNCIONARIOS[f]
		if not j.liberado(f) and not f in j.funcionarios:
			if _anuncia(f):
				_bloqueado(meio, dados.nome, Regras.nivel_de(f))
			continue
		var l := _linha(meio)
		var nome := _coluna(l, 0)
		_esticar(nome)
		_rotulo(nome, dados.nome)
		_rotulo(nome, "%s, %d por dia" % [dados.faz, dados.salario] if j.falta_antes(dados) == "" else "precisa de: " + j.falta_antes(dados), 14, SUAVE)
		if f in j.funcionarios:
			_botao(l, "Dispensar", _comprar.bind(j.dispensar.bind(f)))
		else:
			_botao(l, "Contratar", _comprar.bind(j.contratar.bind(f)), j.pode_contratar(f))

	var direita := _coluna(colunas, 6)
	_esticar(direita)
	var loja := _rolo(direita, "melhorias", ALTURA_LISTAS - 70, 8)
	# Quem está começando vê primeiro o que já pode comprar.
	if j.liberado("ala"):
		_expansao(loja)
	_rotulo(loja, "Melhorias", 20, DESTAQUE)
	_melhorias(loja)
	if not j.liberado("ala"):
		_expansao(loja)
	var fim := _linha(direita, 12)
	fim.alignment = BoxContainer.ALIGNMENT_END
	var rota := j.rota()
	if rota != null:
		var taxi := _botao(fim, "Montar a rota do táxi" if rota.quantos() == 0 else "Rota do táxi: %d de %d" % [rota.quantos(), Regras.LUGARES_TAXI], _abrir_rota)
		if rota.quantos() == 0 and not rota.casas.is_empty():
			taxi.add_theme_stylebox_override("normal", _caixa(Color("ffc928"), 10, 10))
	_principal(_botao(fim, "Abrir o hotel", hotel.abrir_hotel))


## Uma lista que rola quando passa da altura. A loja é refeita a cada compra, então
## a lista volta para onde estava.
func _rolo(pai: Control, nome: String, altura: float, espaco: int) -> VBoxContainer:
	var rolo := ScrollContainer.new()
	rolo.custom_minimum_size.y = altura
	rolo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	pai.add_child(rolo)
	var onde: float = _rolagens.get(nome, 0.0)
	rolo.get_v_scroll_bar().value_changed.connect(func(valor: float) -> void: _rolagens[nome] = valor)
	(func() -> void:
		await get_tree().process_frame
		if is_instance_valid(rolo):
			rolo.scroll_vertical = int(onde)).call()
	var lista := _coluna(rolo, espaco)
	_esticar(lista)
	return lista


## O desafio que o dia oferece: apostar antes de abrir, e receber o prêmio no fim se cumprir.
func _faixa_desafio(pai: Control) -> void:
	var j := hotel.partida
	var d: Dictionary = Regras.DESAFIOS[j.desafio()]
	var faixa := PanelContainer.new()
	faixa.add_theme_stylebox_override("panel", _caixa(Color("d9ead3") if j.desafio_aceito else Color("f6e3bd"), 6, 10))
	pai.add_child(faixa)
	var l := _linha(faixa, 12)
	_rotulo(l, "Desafio do dia", 20, DESTAQUE)
	_esticar(_rotulo(l, "%s. Aposta de %d, prêmio de %d moedas e %d de reputação." % [d.nome, d.aposta, d.premio, d.reputacao], 17))
	if j.desafio_aceito:
		_botao(l, "Desistir", _comprar.bind(j.desistir_do_desafio))
		return
	var motivo := j.impedimento_desafio()
	if motivo != "":
		_rotulo(l, motivo, 15, SUAVE)
		return
	_botao(l, "Aceitar", _comprar.bind(j.aceitar_desafio))


## Corações cheios e vazios de uma amizade.
func _coracoes(pai: Control, cheios: int, tamanho: float) -> void:
	var l := _linha(pai, 1)
	for i in Regras.CORACOES_MAXIMO:
		var c := TextureRect.new()
		c.texture = load("res://arte/particulas/coracao.png")
		c.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		c.custom_minimum_size = Vector2.ONE * tamanho
		c.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		c.modulate = Color("e8476c") if i < cheios else Color("e3d3b8")
		l.add_child(c)


## O mapa em que se traça a rota do táxi. Ele sai quando o hotel abre.
func _abrir_rota() -> void:
	_tela.queue_free()
	var rota := hotel.partida.rota()
	var v := _janela(1180)
	var topo := _linha(v, 16)
	_esticar(_rotulo(topo, "Rota do táxi", 30))
	_rotulo(topo, "Clique nas casas para buscar os pets. Para escolher as ruas, clique nas esquinas.", 16, SUAVE).size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var meio := _linha(v, 20)
	var cidade := Cidade.criar(rota, hotel.partida.hospedes().filter(func(h: Dictionary) -> bool: return h.dia_da_estadia == 1))
	meio.add_child(cidade)
	var lado := _coluna(meio, 6)
	_esticar(lado)
	var contas := _coluna(lado, 6)
	_esticar_altura(lado)
	_rotulo(lado, "Cada pet paga %d moedas, e cada minuto gasta %d de gasolina. Rua laranja tem trânsito: demora %d minutos em vez de %d. Até %d minutos a bordo, o pet chega contente (+%d); mais que isso, cansado (-%d)." \
			% [Regras.TARIFA_TAXI, Regras.GASOLINA_POR_MINUTO, Regras.MINUTOS_TRANSITO, Regras.MINUTOS_RUA, Regras.PASSEIO_CURTO, Regras.GANHO_PASSEIO, Regras.PERDA_PASSEIO], 14, SUAVE).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	var botoes := _linha(v)
	var recado := _rotulo(botoes, "", 17, DESTAQUE)
	_esticar(recado)
	var escrever := func() -> void:
		recado.text = ""
		for c in contas.get_children():
			c.free()
		_contas_da_rota(contas, rota)
		cidade.queue_redraw()
	cidade.tracou.connect(func() -> void:
		hotel.som.tocar("clique")
		escrever.call())
	cidade.recusou.connect(func(motivo: String) -> void: recado.text = motivo)
	_botao(botoes, "Desfazer", func() -> void:
		rota.desfazer()
		escrever.call())
	_botao(botoes, "Limpar", func() -> void:
		rota.limpar()
		escrever.call())
	_principal(_botao(botoes, "Pronto", _trocar_tela))
	escrever.call()


func _contas_da_rota(pai: Control, rota: Rota) -> void:
	_rotulo(pai, "A bordo: %d de %d" % [rota.quantos(), Regras.LUGARES_TAXI], 20, DESTAQUE)
	var ordem := 0
	for p in rota.passageiros():
		ordem += 1
		_rotulo(pai, "%d. %s: %d min, %s" % [ordem, p.nome, p.passeio, "contente" if p.contente else "cansado"], 16, Color("2f7d4a") if p.contente else Color("c4301f"))
	if ordem == 0:
		_rotulo(pai, "Sem rota, o táxi fica parado\ne os tutores trazem os pets.", 16, SUAVE)
	_rotulo(pai, "Rota: %d de %d min" % [rota.minutos(), Regras.TANQUE_TAXI], 17)
	_rotulo(pai, "Rende: %d moedas" % rota.ganho(), 17)


## Onde se digita o código que libera tudo.
func _abrir_codigo() -> void:
	_tela.queue_free()
	var v := _janela(520)
	_rotulo(v, "Digite o código", 28)
	var campo := LineEdit.new()
	campo.placeholder_text = "código"
	campo.max_length = 20
	campo.keep_editing_on_text_submit = true
	campo.add_theme_font_size_override("font_size", 24)
	v.add_child(campo)
	var resposta := _rotulo(v, "", 17, DESTAQUE)
	var usar := func() -> void:
		if hotel.partida.usar_codigo(campo.text):
			hotel.mapa.atualizar(hotel.partida)
			hotel.som.tocar("nivel")
			_codigo_aceito()
		else:
			resposta.text = "Esse código não existe."
			campo.edit()
			campo.select_all()
	campo.text_submitted.connect(func(_texto: String) -> void: usar.call())
	var h := _linha(v)
	_botao(h, "Voltar", _trocar_tela)
	_botao(h, "Usar", usar)
	campo.grab_focus.call_deferred()


func _codigo_aceito() -> void:
	_tela.queue_free()
	var v := _janela(520)
	_rotulo(v, "Tudo liberado!", 32, DESTAQUE)
	_rotulo(v, "O hotel chegou ao nível %d, com todas as melhorias,\nsalas, espaços e enfeites, sem gastar nada." % hotel.partida.nivel)
	var b := _botao(v, "Continuar", _trocar_tela)
	_principal(b)
	b.grab_focus.call_deferred()


## O álbum fica por cima da preparação; fechar volta para ela.
func _abrir_album() -> void:
	_tela.queue_free()
	var j := hotel.partida
	var v := _janela(1180)
	var topo := _linha(v, 24)
	_esticar(_rotulo(topo, "Álbum de hóspedes", 30))
	_rotulo(topo, "%d corações" % j.total_coracoes(), 24, DESTAQUE)
	_rotulo(v, "Termine o dia com o pet acima de 80 de satisfação para ganhar um coração, ou dois se ele ganhou %d carinhos.\nCada coração aumenta a gorjeta, e um melhor amigo deixa um presente de %d moedas." % [Regras.CARINHOS_POR_DIA, Regras.PRESENTE_MELHOR_AMIGO], 15, SUAVE)
	var g := GridContainer.new()
	g.columns = 6
	g.add_theme_constant_override("h_separation", 8)
	g.add_theme_constant_override("v_separation", 8)
	var nomes := Regras.nomes_do_album(j.itens)
	if nomes.size() > Regras.NOMES.size():
		_rolo(v, "album", 380, 0).add_child(g)
	else:
		v.add_child(g)
	for nome: String in nomes:
		var c: Dictionary = j.clientes.get(nome, {})
		var cartao := PanelContainer.new()
		cartao.custom_minimum_size = Vector2(182, 66)
		cartao.add_theme_stylebox_override("panel", _caixa(Color("f6e3bd") if not c.is_empty() else Color("f4ead8"), 6, 10))
		g.add_child(cartao)
		var l := _linha(cartao, 8)
		if c.is_empty():
			var falta := _rotulo(l, "Ainda não veio", 14, TRANCADO)
			_esticar(falta).size_flags_vertical = Control.SIZE_EXPAND_FILL
			falta.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			falta.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			continue
		var retrato := TextureRect.new()
		retrato.texture = load("res://arte/retratos/%s_%d.png" % [c.especie, c.pelo])
		retrato.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		retrato.custom_minimum_size = Vector2(54, 54)
		l.add_child(retrato)
		var textos := _coluna(l, 1)
		var titulo := _linha(textos, 6)
		_rotulo(titulo, nome, 17)
		if c.aulas == Regras.TRUQUES.size():
			_rotulo(titulo, "formado", 12, DESTAQUE)
		_coracoes(textos, c.coracoes, 17)
	_rotulo(v, _proximo_enfeite(), 17, DESTAQUE)
	var b := _botao(v, "Voltar", _trocar_tela)
	_principal(b)
	b.grab_focus.call_deferred()


func _proximo_enfeite() -> String:
	var total := hotel.partida.total_coracoes()
	var ganhos := hotel.partida.enfeites()
	for id in Regras.PREMIOS_ALBUM:
		var premio: Dictionary = Regras.PREMIOS_ALBUM[id]
		if not id in ganhos:
			return "Próximo enfeite: %s, com %d corações (faltam %d)" % [premio.nome, premio.coracoes, premio.coracoes - total]
	return "Todos os enfeites do álbum já estão no hotel."


func _melhorias(pai: Control) -> void:
	var j := hotel.partida
	_rotulo(pai, "Divisória entre espaços, %d moedas" % Regras.PRECO_DIVISORIA)
	var d := HFlowContainer.new()
	pai.add_child(d)
	for i in j.espacos - 1:
		if not Regras.sao_vizinhos(i, i + 1):
			continue
		_botao(d, "%d e %d" % [i + 1, i + 2], _comprar.bind(j.comprar_divisoria.bind(i)), j.moedas >= Regras.PRECO_DIVISORIA and not i in j.divisorias)
	if j.liberado("espaco"):
		var quantos := "%d de %d" % [j.espacos, j.limite_espacos()]
		if j.espacos == Regras.ESPACOS_PREDIO and not "ala" in j.itens:
			quantos += ". A ala das caminhas abre lugar para mais %d" % (Regras.ESPACOS_MAXIMO - Regras.ESPACOS_PREDIO)
		_melhoria(pai, "Novo espaço", quantos, Regras.PRECO_ESPACO, j.comprar_espaco, j.espacos < j.limite_espacos())
	if j.liberado("comedouro"):
		_rotulo(pai, "Comedouro automático, com água, %d moedas" % Regras.PRECO_COMEDOURO)
		var c := HFlowContainer.new()
		pai.add_child(c)
		for i in j.espacos:
			_botao(c, "%d" % (i + 1), _comprar.bind(j.comprar_comedouro.bind(i)), j.moedas >= Regras.PRECO_COMEDOURO and not i in j.comedouros)
	for id in Regras.ITENS:
		if j.liberado(id) and not id in j.itens and not Regras.ITENS[id].has("anexo"):
			_item_a_venda(pai, id)

	var trancados := {}
	for id in ["espaco", "comedouro"] + Regras.ITENS.keys():
		if Regras.ITENS.get(id, {}).has("anexo"):
			continue
		if not j.liberado(id) and not id in j.itens and _anuncia(id):
			trancados[id] = Regras.nivel_de(id)
	var ordem := trancados.keys()
	ordem.sort_custom(func(a: String, b: String) -> bool: return trancados[a] < trancados[b])
	for id in ordem:
		_bloqueado(pai, Regras.NOME_LIBERADO[id] if Regras.NOME_LIBERADO.has(id) else Regras.ITENS[id].nome, trancados[id])
	for id in j.itens:
		_melhoria(pai, Regras.ITENS[id].nome, Regras.ITENS[id].faz, 0, Callable(), false)


func _item_a_venda(pai: Control, id: String) -> void:
	var item: Dictionary = Regras.ITENS[id]
	var antes := hotel.partida.falta_antes(item)
	_melhoria(pai, item.nome, item.faz if antes == "" else "precisa de: " + antes, item.preco, hotel.partida.comprar_item.bind(id), true, antes == "")


## O que falta comprar da ala oeste, do terreno ao lado e do que se constrói nele.
func _expansao(pai: Control) -> void:
	var j := hotel.partida
	var faltam := Regras.ITENS.keys().filter(func(id: String) -> bool:
		return Regras.ITENS[id].has("anexo") and not id in j.itens and (j.liberado(id) or _anuncia(id)))
	if not faltam.is_empty():
		_rotulo(pai, "Expansão do hotel", 20, DESTAQUE)
	for id: String in faltam:
		if j.liberado(id):
			_item_a_venda(pai, id)
		else:
			_bloqueado(pai, Regras.ITENS[id].nome, Regras.nivel_de(id))


## Não mostra de uma vez, a quem está começando, tudo o que vem depois do nível 10.
func _anuncia(o_que: String) -> bool:
	return Regras.nivel_de(o_que) <= maxi(Regras.NIVEL_AVANCADO, hotel.partida.nivel + 3)


func _bloqueado(pai: Control, nome: String, nivel: int) -> void:
	var l := _linha(pai)
	_esticar(_rotulo(l, nome, 17, TRANCADO))
	_rotulo(l, "nível %d" % nivel, 15, TRANCADO)


func _barra_reputacao(pai: Control) -> ProgressBar:
	var b := _barra(pai, Color("e0a526"))
	b.max_value = Regras.reputacao_do_nivel(hotel.partida.nivel)
	b.value = hotel.partida.reputacao
	return b


func _barra(pai: Control, cor: Color) -> ProgressBar:
	var b := ProgressBar.new()
	b.show_percentage = false
	b.custom_minimum_size.y = 12
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_theme_stylebox_override("background", _caixa(Color("ead9bb"), 0, 6))
	b.add_theme_stylebox_override("fill", _caixa(cor, 0, 6))
	b.step = 0.01
	pai.add_child(b)
	return b


func _proximo_nivel() -> String:
	var j := hotel.partida
	var falta := Regras.reputacao_do_nivel(j.nivel) - j.reputacao
	var libera := Regras.liberados_no_nivel(j.nivel + 1)
	var premio := ", ".join(libera) if not libera.is_empty() else "%d moedas" % Regras.PREMIO_NIVEL
	return "Faltam %d pontos para o nível %d: %s" % [falta, j.nivel + 1, premio]


func _melhoria(pai: Control, nome: String, detalhe: String, preco: int, compra: Callable, disponivel: bool, ativo := true) -> void:
	var l := _linha(pai)
	var textos := _coluna(l, 0)
	_esticar(textos)
	_rotulo(textos, nome)
	_rotulo(textos, detalhe, 14, SUAVE).autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_botao(l, "%s moedas" % Regras.com_pontos(preco) if disponivel else "Completo", _comprar.bind(compra), disponivel and ativo and hotel.partida.moedas >= preco)


func _tela_resumo() -> void:
	var r := hotel.resumo
	var v := _janela(900)
	_rotulo(v, "Fim do dia %d" % r.dia, 32)
	var g := GridContainer.new()
	g.columns = 5
	g.add_theme_constant_override("h_separation", 24)
	# Com a ala cheia, as contas rolam para o botão do fim caber na tela.
	if r.contas.size() > Regras.ESPACOS_PREDIO:
		_rolo(v, "contas", 290, 0).add_child(g)
		_esticar(g)
	else:
		v.add_child(g)
	for titulo in ["Pet", "Satisfação", "Pagou", "Amizade", "O que faltou"]:
		_rotulo(g, titulo, 15, SUAVE)
	for conta in r.contas:
		var h: Dictionary = conta.hospede
		_rotulo(g, "%s (%s%s)" % [h.nome, Regras.NOME_ESPECIE[h.especie], ", dia %d de %d" % [h.dia_da_estadia, h.dias] if h.dias > 1 else ""])
		_rotulo(g, str(roundi(conta.satisfacao)), 18, Baloes.cor_satisfacao(conta.satisfacao).darkened(0.15))
		_rotulo(g, str(conta.valor))
		_coracoes(g, conta.amizade, 18)
		var faltas := _rotulo(g, ", ".join(conta.faltas) if not conta.faltas.is_empty() else "nada", 16)
		faltas.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		_esticar(faltas)
	var da_clinica := "     Clínica: %d" % r.clinica if r.clinica > 0 else ""
	if r.castracao > 0:
		da_clinica += "     Castração: %d" % r.castracao
	if r.escola > 0:
		da_clinica += "     Escola: %d" % r.escola
	if r.de_taxi > 0:
		da_clinica += "     Táxi: %d" % r.taxi
	_rotulo(v, "Recebido: %d%s     Salários: %d     Em caixa: %s moedas" % [r.recebido, da_clinica, r.salarios, Regras.com_pontos(hotel.partida.moedas)], 20, DESTAQUE)
	# Em um dia cheio de conquistas, a lista rola em vez de passar da tela.
	var quantas: int = int(not r.dormem.is_empty()) + int(r.fiscal != "") + int(r.desafio != "") + int(not r.servicos.is_empty()) + int(r.aulas > 0) + int(r.entregues + r.sobrou > 0) + int(not r.fabricados.is_empty()) + int(not r.amigos.is_empty()) + r.enfeites.size() + r.cumpridos.size()
	var rolo := ScrollContainer.new()
	rolo.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	rolo.custom_minimum_size.y = mini(quantas, 5) * 23
	rolo.visible = quantas > 0
	v.add_child(rolo)
	var cumpridos := _coluna(rolo, 0)
	if not r.dormem.is_empty():
		_rotulo(cumpridos, "Dormem no hotel: " + ", ".join(r.dormem), 16)
	if r.fiscal != "":
		_rotulo(cumpridos, "O fiscal aprovou o hotel (+%d moedas)" % Regras.MOEDAS_FISCAL if r.fiscal == "aprovado" else "O fiscal encontrou sujeira e não deu o prêmio", 16)
	if r.desafio != "":
		var d: Dictionary = Regras.DESAFIOS[r.qual_desafio]
		_rotulo(cumpridos, "Desafio vencido: %s (+%d moedas)" % [d.nome, d.premio] if r.desafio == "vencido" else "Desafio perdido: %s" % d.nome, 16)
	if not r.servicos.is_empty():
		var feitos: Array[String] = []
		for tipo in r.servicos:
			feitos.append("%s: %d" % [NOME_SERVICO[tipo], r.servicos[tipo]])
		_rotulo(cumpridos, "Atendimentos. " + ", ".join(feitos), 16)
	if r.aulas > 0:
		_rotulo(cumpridos, "Aulas de adestramento: %d" % r.aulas + (". Formados: %s (+%d moedas)" % [", ".join(r.formados), Regras.PREMIO_FORMATURA * r.formados.size()] if not r.formados.is_empty() else ""), 16)
	if r.entregues + r.sobrou > 0:
		_rotulo(cumpridos, "Fazenda: %d de %d produtos entregues (+%s moedas)%s" % [r.entregues, Regras.PRODUTOS.size(), Regras.com_pontos(r.fazenda), ". Ficaram no carrinho: %d" % r.sobrou if r.sobrou > 0 else ""], 16)
	if not r.fabricados.is_empty():
		_rotulo(cumpridos, "Fábrica, para o estoque: " + ", ".join(r.fabricados.map(func(id: String) -> String: return "%d %s" % [Regras.RECEITAS[id].quantos, Regras.RECEITAS[id].unidades])), 16)
	if not r.amigos.is_empty():
		_rotulo(cumpridos, "Presente de melhor amigo: %s (+%d moedas)" % [", ".join(r.amigos), Regras.PRESENTE_MELHOR_AMIGO * r.amigos.size()], 16)
	for id in r.enfeites:
		_rotulo(cumpridos, "Enfeite novo pelo álbum: %s" % Regras.PREMIOS_ALBUM[id].nome, 16)
	for o in r.cumpridos:
		_rotulo(cumpridos, "Objetivo cumprido: %s (+%d moedas)" % [Objetivos.texto(o), o.moedas], 16)
	for n in r.niveis:
		var libera := Regras.liberados_no_nivel(n)
		_rotulo(v, "Nível %d! %s" % [n, "Liberou: " + ", ".join(libera) if not libera.is_empty() else "Prêmio de %d moedas" % Regras.PREMIO_NIVEL], 22, Color("2f7d4a"))
	if r.niveis.is_empty():
		_rotulo(v, _proximo_nivel(), 16, SUAVE)
	for f in r.sairam:
		_rotulo(v, "%s foi embora: faltou dinheiro para o salário." % Regras.FUNCIONARIOS[f].nome)
	if not r.salvo:
		_rotulo(v, "Não foi possível salvar o progresso neste navegador.")
	var b := _botao(v, "Passar a noite", hotel.anoitecer)
	_principal(b)
	b.grab_focus.call_deferred()


## De noite, o relógio fica no canto e a ajuda embaixo: o hotel escuro fica à mostra.
func _tela_noite() -> void:
	var tela := Control.new()
	tela.set_anchors_preset(Control.PRESET_FULL_RECT)
	tela.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_raiz.add_child(tela)
	_tela = tela
	var v := _coluna(_faixa_da_noite(tela, Control.PRESET_TOP_LEFT), 2)
	_relogio_noite = _rotulo(v, "20:00", 32, Color("ffe08a"))
	_rotulo(v, "Noite do dia %d" % hotel.resumo.dia, 19, CREME)
	var dormem: Array[String] = []
	for h in hotel.partida.hospedados:
		dormem.append(h.nome)
	var quem := _rotulo(v, "Dormem no hotel: " + ", ".join(dormem) if not dormem.is_empty() else "Nenhum hóspede dorme no hotel hoje", 15, CREME)
	quem.custom_minimum_size.x = 210
	quem.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_atendidos_noite = _rotulo(v, "", 15, Color("b9c4e6"))
	# Só o botão adianta a noite, e ele não recebe o foco: uma tecla sem querer não a encerra.
	var b := _botao(v, "Pular para a manhã", hotel.amanhecer)
	b.focus_mode = Control.FOCUS_NONE
	b.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	b.add_theme_font_size_override("font_size", 15)
	var embaixo := _faixa_da_noite(tela, Control.PRESET_CENTER_BOTTOM)
	embaixo.grow_vertical = Control.GROW_DIRECTION_BEGIN
	embaixo.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_dica_noite = _rotulo(embaixo, "", 19, CREME)
	_dica_noite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER


func _faixa_da_noite(tela: Control, lugar: Control.LayoutPreset) -> PanelContainer:
	var faixa := PanelContainer.new()
	faixa.mouse_filter = Control.MOUSE_FILTER_IGNORE
	faixa.add_theme_stylebox_override("panel", _caixa(Color(0.1, 0.13, 0.25, 0.85), 14, 14))
	tela.add_child(faixa)
	faixa.set_anchors_and_offsets_preset(lugar, Control.PRESET_MODE_MINSIZE, 16)
	return faixa


func _atualizar_noite() -> void:
	# Das 20h às 7h, de dez em dez minutos.
	var dezenas := int(minf(1.0, hotel.hora_da_noite / Regras.DURACAO_NOITE) * 66.0)
	@warning_ignore("integer_division")
	_relogio_noite.text = "%02d:%02d" % [(20 + dezenas / 6) % 24, dezenas % 6 * 10]
	_atendidos_noite.text = "Chamados atendidos: %d" % hotel.atendidos
	var linhas: Array[String] = []
	for c in hotel.abertos:
		var aviso: String = Regras.CHAMADOS[c.tipo].aviso
		linhas.append(aviso % c.nome if c.nome != "" else aviso)
	var opcao := hotel.jogador.opcao_cuidar()
	if hotel.jogador.ocupada():
		linhas.append("Cuidando... andar cancela")
	elif not opcao.is_empty():
		linhas.append("[E] " + opcao.texto)
	elif linhas.is_empty():
		linhas.append("Tudo calmo. Ande com WASD ou setas e atenda quem chamar com E")
	_dica_noite.text = "\n".join(linhas)
