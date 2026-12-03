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
	# 1) trascinare un'Impresa dalla mano sulla Coda
	while not (main.m.S["attesa"]["tipo"] == "costruisci" and main.m.S["attesa"]["g"] == 0):
		main.m.fai(IA.scegli(main.m))
	main._ridisegna(); main.tavolo.inquadra(0, 2); main._ridisegna()
	await att(6)
	var carta: Control = null
	for c in main.strato_tavolo.get_children():
		if c is HBoxContainer:
			for x in c.get_children():
				if x is Trascinabile and not x.dati.is_empty(): carta = x; break
	var coda0: int = main.m.S["G"][0]["coda"].size()
	await trascina(carta.get_global_rect().get_center(), schermo("g0/coda"))
	var menu := false
	for c in main.strato_tavolo.get_children():
		if c.get_child_count() > 0 and c.get_child(0) is PanelContainer: menu = true
	print("carta trascinata sulla Coda: menu=", menu, " coda ", coda0, " -> ", main.m.S["G"][0]["coda"].size())
	# 2) trascinare la torre su una Provincia nella Postura
	while not (main.m.S["attesa"]["tipo"] == "postura" and main.m.S["attesa"]["g"] == 0):
		main.m.fai(IA.scegli(main.m))
	main._ridisegna()
	await att(6)
	print("sorgenti ", main.tavolo.sorgenti.size())
	var da := schermo("g0/torre")
	var a := schermo("g0/prov/agr")
	mouse("giu", da); await att(2)
	for k in range(1, 7):
		mouse("muovi", da.lerp(a, k / 12.0)); await att(1)
	for k in range(7, 13):
		mouse("muovi", da.lerp(a, k / 12.0)); await att(1)
	mouse("su", a); await att(4)
	print("ESITO: ", "giusto" if menu and main.m.S["G"][0]["postura"] == "lavoro" and main.m.S["G"][0]["dove"] == "agr" else "SBAGLIATO")
	print("dopo la torre: postura=", main.m.S["G"][0]["postura"], " dove=", main.m.S["G"][0]["dove"], " attesa=", main.m.S["attesa"]["tipo"], " g", main.m.S["attesa"]["g"])
	quit()
