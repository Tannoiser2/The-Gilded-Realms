extends SceneTree
## Fotografie del tiro dei dadi in 3D durante la partita guidata (Invasione dell'Anno 3).
var main
func _init() -> void:
	root.size = Vector2i(1920, 1080)
	main = load("res://scenes/main.tscn").instantiate()
	root.add_child(main)
	_giro()

func scatta(nome: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png("/tmp/foto_dadi/%s.png" % nome)

func _giro() -> void:
	DirAccess.make_dir_recursive_absolute("/tmp/foto_dadi")
	await process_frame
	await process_frame
	main._avvia(Tutorial.cfg())
	main.guida_aperta = false
	while int(main.m.S.get("tut", 0)) < 40:
		await process_frame
		if main.tut_guidato:
			if int(main.m.S["tut"]) == 39:
				main._fai(main.tut_rec)
				break
			main._fai(main.tut_rec)
	for k in [5, 20, 40, 90]:
		for i in k:
			await process_frame
		await scatta("dadi_%03d" % k)
	quit()
