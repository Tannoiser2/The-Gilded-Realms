class_name Trascinabile
extends TextureRect
## Una carta o un segnalino in mano, da trascinare sul tavolo o da toccare.
## Il trascinamento è fatto qui e non con il drag and drop di Godot, che col tocco sul web non sempre
## arriva al rilascio: il controllo che riceve la pressione riceve anche i movimenti e il rilascio.

signal toccato
var dati := {}
var premuto := false
var trascinando := false
var inizio := Vector2.ZERO
var ombra: TextureRect
const TONDO := "shader_type canvas_item;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tfloat d = distance(UV, vec2(0.5));\n\tc.a *= 1.0 - smoothstep(0.47, 0.5, d);\n\tc.rgb = mix(c.rgb, vec3(0.78, 0.62, 0.3), smoothstep(0.43, 0.46, d));\n\tCOLOR = c;\n}"

func tondo() -> void:
	## Segnalino rotondo con un bordo dorato, come i gettoni di cartone.
	var sh := Shader.new()
	sh.code = TONDO
	var mt := ShaderMaterial.new()
	mt.shader = sh
	material = mt

func _init() -> void:
	# chi crea il segnalino può cambiarlo dopo (i gettoni rotondi riempiono il quadrato)
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	mouse_entered.connect(func(): modulate = Color(1.15, 1.1, 0.95))
	mouse_exited.connect(func(): modulate = Color.WHITE)

func _tavolo() -> Node:
	return get_tree().get_first_node_in_group("tavolo")

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		accept_event()
		if ev.pressed:
			premuto = true
			trascinando = false
			inizio = ev.global_position
		elif premuto:
			premuto = false
			if trascinando:
				_fine(ev.global_position)
			else:
				toccato.emit()
	elif ev is InputEventMouseMotion and premuto:
		accept_event()
		if not trascinando and ev.global_position.distance_to(inizio) > 10.0 and dati.get("drop", "") != "":
			trascinando = true
			_crea_ombra()
		if trascinando:
			ombra.global_position = ev.global_position - ombra.size * 0.5
			var t := _tavolo()
			if t != null:
				t.trascina_sopra(ev.global_position, dati)

func _crea_ombra() -> void:
	ombra = TextureRect.new()
	ombra.texture = texture
	ombra.material = material
	ombra.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ombra.stretch_mode = stretch_mode
	ombra.size = size * 0.85
	ombra.modulate = Color(1, 1, 1, 0.85)
	ombra.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ombra.top_level = true
	ombra.z_index = 100
	add_child(ombra)
	self_modulate = Color(1, 1, 1, 0.35)

func _fine(punto: Vector2) -> void:
	trascinando = false
	if is_instance_valid(ombra):
		ombra.queue_free()
	self_modulate = Color.WHITE
	var t := _tavolo()
	if t != null:
		t.rilascia_trascinamento(punto, dati)
