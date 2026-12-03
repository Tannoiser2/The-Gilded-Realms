extends SceneTree
## Fotografie della partita guidata: pagine introduttive e alcuni passi del copione, poi il gioco libero.
## Uso: xvfb-run godot --path . -s tests/foto_tutorial.gd -- LARGxALT cartella

var main
var cart := "/tmp/foto_tut"
var pref := ""

func _init() -> void:
	var arg := OS.get_cmdline_user_args()
	var dim := Vector2i(1920, 1080)
	if arg.size() > 0:
		var p := arg[0].split("x")
		dim = Vector2i(int(p[0]), int(p[1]))
	if arg.size() > 1:
		cart = arg[1]
	pref = "%dx%d" % [dim.x, dim.y]
	DirAccess.make_dir_recursive_absolute(cart)
	root.size = dim
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_giro()

func scatta(nome: String) -> void:
	for i in 6:
		await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("%s/%s_%s.png" % [cart, pref, nome])

func _giro() -> void:
	await scatta("t00_menu")
	for n in Tutorial.INTRO.size():
		main._tutorial_intro(n)
		await scatta("t01_intro_%02d" % n)
	main._avvia(Tutorial.cfg())
	var foto := [0, 1, 4, 7, 15, 16, 22, 27, 38, 40]
	var passo := 0
	var errori := 0
	while not main.m.finita() and passo < 60:
		await process_frame
		if main.ia_in_corso:
			continue
		var at = main.m.S["attesa"]
		if at == null or main.m.S["G"][at["g"]]["ia"]:
			continue
		var n := int(main.m.S.get("tut", 0))
		if foto.has(n) and not main.tut_contenuto.is_empty():
			await scatta("t02_passo_%02d" % n)
			foto.erase(n)
		if n >= Tutorial.COPIONE.size():
			await scatta("t03_congedo")
			main.guida_pag = 2
			main._disegna_guida()
			await scatta("t03_congedo_3")
			main._fai(main.tut_rec)
			for k in 200:
				await process_frame
				if main.m.S["attesa"] != null and not main.tut_contenuto.is_empty():
					break
				if main.m.S["attesa"] != null and not main.ia_in_corso and main.tut_rec >= 0:
					main._fai(main.tut_rec)
			await scatta("t04_aiuto")
			break
		if not main.tut_guidato:
			print("ERRORE: passo %d non guidato (%s)" % [n, at["tipo"]])
			errori += 1
			break
		main._fai(main.tut_rec)
		passo += 1
	print("passi guidati: ", main.m.S.get("tut", 0), " errori: ", errori)
	quit()
