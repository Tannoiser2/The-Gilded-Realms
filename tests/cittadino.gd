extends SceneTree
## Trascinamenti veri (mouse, o tocco con "-- tocco"): un'Impresa dalla mano sulla Coda, la torre su una Provincia.
var tocco := OS.get_cmdline_user_args().has("tocco")
var main
func _init() -> void:
	root.size = Vector2i(1920, 1080)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_g()
func att(n := 3):
	for i in n: await process_frame
func mouse(tipo, p: Vector2, premuto := true):
	if tocco:
		var t
		if tipo == "giu" or tipo == "su":
			t = InputEventScreenTouch.new(); t.index = 0; t.pressed = tipo == "giu"
		else:
			t = InputEventScreenDrag.new(); t.index = 0; t.relative = Vector2(4, 4)
		t.position = p
		Input.parse_input_event(t)
		return
	var e
	if tipo == "giu" or tipo == "su":
		e = InputEventMouseButton.new(); e.button_index = MOUSE_BUTTON_LEFT; e.pressed = tipo == "giu"
		e.button_mask = MOUSE_BUTTON_MASK_LEFT if tipo == "giu" else 0
	else:
		e = InputEventMouseMotion.new(); e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = p; e.global_position = p
	root.push_input(e)
func trascina(da: Vector2, a: Vector2):
	mouse("giu", da); await att(2)
	for k in range(1, 13):
		mouse("muovi", da.lerp(a, k / 12.0)); await att(1)
	await att(2)
	mouse("su", a); await att(8)
func schermo(k: String) -> Vector2:
	var an = main.tavolo.ancore[k]
	var c: Vector2 = an["r"].get_center()
	return main.tavolo.cam.unproject_position(Vector3(c.x, an["y"], c.y)) + main.tavolo.get_global_rect().position
func _g():
	await process_frame
	main.m = Motore.nuova({"modo": "locale", "seme": 7, "giocatori": [{"nome": "Tu", "fazione": "apex", "ia": false}, {"nome": "B", "fazione": "gnorvic", "ia": true}]})
	main._entra_in_gioco()
	# il cittadino portato sulla Coda per una Costruzione Extra
	var k := 0
	while k < 4000:
		var at = main.m.S["attesa"]
		if at["g"] == 0 and at["tipo"] == "costruisci" and at["op"].any(func(o): return o["a"].get("extra", false)):
			break
		main.m.fai(IA.scegli(main.m)); k += 1
	main.tavolo.inquadra(0, 2)
	main._ridisegna()
	await att(6)
	var pop0: int = main.m.S["G"][0]["pop"]
	await trascina(schermo("g0/pop"), schermo("g0/coda"))
	var menu: Node = main.strato_tavolo.get_child(main.strato_tavolo.get_child_count() - 1)
	var b = menu.get_child(0).get_child(0).get_child(0)
	print("menu: ", b.text)
	b.pressed.emit()
	await att(3)
	print("ESITO cittadino: ", "giusto" if main.m.S["G"][0]["pop"] == pop0 - 1 else "SBAGLIATO")
	quit()
