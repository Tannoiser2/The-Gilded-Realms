class_name UI
## Stile dell'interfaccia: pietra scura, pergamena e oro come le plance del gioco. Almendra per i titoli, Alegreya Sans per i testi.

static var font_titoli: Font
static var font_testo: Font
static var font_grassetto: Font
static var cache := {}

const ORO := Color(0.88, 0.71, 0.33)
const SABBIA := Color(0.93, 0.88, 0.76)
const SCURO := Color(0.085, 0.08, 0.075)
const PANNELLO := Color(0.15, 0.14, 0.13, 0.97)
const ROSSO := Color(0.85, 0.36, 0.3)
const GRIGIO := Color(0.62, 0.58, 0.52)

static func prepara() -> void:
	if font_titoli == null:
		font_titoli = load("res://assets/font/Almendra-Bold.ttf")
		font_testo = load("res://assets/font/AlegreyaSans-Medium.ttf")
		font_grassetto = load("res://assets/font/AlegreyaSans-Bold.ttf")

static func tema() -> Theme:
	prepara()
	var t := Theme.new()
	t.default_font = font_testo
	t.default_font_size = 24
	return t

static func img(percorso: String) -> Texture2D:
	if not cache.has(percorso):
		cache[percorso] = load(percorso) if ResourceLoader.exists(percorso) else null
	return cache[percorso]

static func riquadro(col: Color, bordo := Color(0, 0, 0, 0), spess := 0, raggio := 10, margine := 10) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = col
	s.border_color = bordo
	s.set_border_width_all(spess)
	s.set_corner_radius_all(raggio)
	s.set_content_margin_all(margine)
	return s

static func testo(t: String, px := 24, col := SABBIA, titolo := false) -> Label:
	prepara()
	var l := Label.new()
	l.text = t
	l.add_theme_font_override("font", font_titoli if titolo else font_testo)
	l.add_theme_font_size_override("font_size", px)
	l.add_theme_color_override("font_color", col)
	return l

## Testo che va a capo: ha sempre una larghezza minima, così non si schiaccia in colonna
static func paragrafo(t: String, larghezza: float, px := 22, col := SABBIA) -> Label:
	var l := testo(t, px, col)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = larghezza
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func bottone(t: String, azione: Callable, larg := 220.0, px := 26, col := ORO) -> Button:
	prepara()
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(larg, px * 2.3)
	b.add_theme_font_override("font", font_grassetto)
	b.add_theme_font_size_override("font_size", px)
	b.add_theme_color_override("font_color", SCURO)
	b.add_theme_color_override("font_hover_color", SCURO)
	b.add_theme_color_override("font_pressed_color", SCURO)
	b.add_theme_color_override("font_disabled_color", Color(0.25, 0.22, 0.2))
	b.add_theme_stylebox_override("normal", riquadro(col, col.darkened(0.45), 2, 10, 12))
	b.add_theme_stylebox_override("hover", riquadro(col.lightened(0.18), col.darkened(0.3), 2, 10, 12))
	b.add_theme_stylebox_override("pressed", riquadro(col.darkened(0.2), col.darkened(0.5), 2, 10, 12))
	b.add_theme_stylebox_override("disabled", riquadro(Color(0.33, 0.3, 0.27), Color(0.2, 0.18, 0.16), 2, 10, 12))
	b.add_theme_stylebox_override("focus", StyleBoxEmpty.new())
	b.focus_mode = Control.FOCUS_NONE
	if azione.is_valid():
		b.pressed.connect(azione)
	return b

static func pannello(col := PANNELLO, bordo := Color(0.45, 0.35, 0.18), margine := 14) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel", riquadro(col, bordo, 2, 12, margine))
	return p

## Carta come pulsante con l'immagine originale
static func carta(percorso: String, alt: float, azione := Callable(), capovolta := false) -> TextureButton:
	var b := TextureButton.new()
	b.flip_h = capovolta
	b.flip_v = capovolta
	var t := img(percorso)
	b.texture_normal = t
	b.ignore_texture_size = true
	b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
	var prop := 0.72
	if t != null:
		prop = float(t.get_width()) / float(t.get_height())
	b.custom_minimum_size = Vector2(alt * prop, alt)
	b.focus_mode = Control.FOCUS_NONE
	if azione.is_valid():
		b.pressed.connect(azione)
	return b

static func icona(percorso: String, lato := 30.0) -> TextureRect:
	var r := TextureRect.new()
	r.texture = img(percorso)
	r.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	r.custom_minimum_size = Vector2(lato, lato)
	r.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return r

static func svuota(n: Node) -> void:
	for c in n.get_children():
		n.remove_child(c)
		c.queue_free()
