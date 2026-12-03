class_name Trascinabile
extends TextureRect
## Una carta o un segnalino in mano, da trascinare sul tavolo o da toccare.

signal toccato
var dati := {}
const TONDO := "shader_type canvas_item;\nvoid fragment() {\n\tvec4 c = texture(TEXTURE, UV);\n\tfloat d = distance(UV, vec2(0.5));\n\tc.a *= 1.0 - smoothstep(0.47, 0.5, d);\n\tc.rgb = mix(c.rgb, vec3(0.78, 0.62, 0.3), smoothstep(0.43, 0.46, d));\n\tCOLOR = c;\n}"

func tondo() -> void:
	## Segnalino rotondo con un bordo dorato, come i gettoni di cartone.
	var sh := Shader.new()
	sh.code = TONDO
	var mt := ShaderMaterial.new()
	mt.shader = sh
	material = mt
var trascinato := false

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	mouse_entered.connect(func(): modulate = Color(1.15, 1.1, 0.95))
	mouse_exited.connect(func(): modulate = Color.WHITE)

func _get_drag_data(_pos: Vector2):
	if dati.is_empty() or dati.get("drop", "") == "":
		return null
	trascinato = true
	var anteprima := TextureRect.new()
	anteprima.texture = texture
	anteprima.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	anteprima.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	anteprima.size = size * 0.8
	anteprima.position = -anteprima.size * 0.5
	anteprima.modulate = Color(1, 1, 1, 0.85)
	var c := Control.new()
	c.add_child(anteprima)
	set_drag_preview(c)
	return dati

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT:
		if ev.pressed:
			trascinato = false
		elif not trascinato:
			toccato.emit()

func _notification(what: int) -> void:
	if what == NOTIFICATION_DRAG_END:
		trascinato = false
		var t := get_tree().get_first_node_in_group("tavolo")
		if t != null:
			t.fine_trascinamento()
