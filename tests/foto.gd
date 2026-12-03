extends SceneTree
## Fotografie dell'interfaccia a varie risoluzioni: menu, partita, finestre.
## Uso: xvfb-run godot --path . -s tests/foto.gd -- LARGxALT cartella

var main
var cart := "/tmp/foto"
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

func _avanza(passi: int, fino_a := "") -> void:
	## Fa giocare l'IA al posto di tutti per un po', per avere un tavolo pieno.
	var k := 0
	while k < passi and not main.m.finita():
		if fino_a != "" and main.m.S["attesa"]["tipo"] == fino_a and not main.m.S["G"][main.m.S["attesa"]["g"]]["ia"]:
			break
		main.m.fai(IA.scegli(main.m))
		k += 1

func _giro() -> void:
	await scatta("01_menu")
	main._menu_solitario()
	await scatta("02_solitario")
	main._menu_locale()
	await scatta("03_locale")
	main.scelte["variante"] = "coop"
	main._menu_locale()
	await scatta("03b_coop_menu")
	main.scelte["variante"] = "base"
	main.scelte["saga"] = true
	main._menu_solitario()
	await scatta("02b_saga")
	main.scelte["saga"] = false
	main._aiuto()
	await scatta("04_aiuto")
	main.m = Motore.nuova({"modo": "locale", "seme": 7, "giocatori": [{"nome": "Regno 1", "fazione": "apex", "ia": false}, {"nome": "IA Clan Gnorvic", "fazione": "gnorvic", "ia": true}, {"nome": "IA Casa Lorian", "fazione": "lorian", "ia": true}]})
	main._entra_in_gioco()
	_avanza(400, "costruisci")
	main._ridisegna()
	await scatta("05_costruzione")
	_avanza(150)
	_avanza(400, "azioni")
	main.vista = 0
	main._ridisegna()
	await scatta("06_azioni")
	main._finestra_regno(0)
	await scatta("07_regno")
	main._finestra_eventi()
	await scatta("08_eventi")
	main._finestra_diario()
	await scatta("09_diario")
	main._chiudi_finestra()
	_avanza(60, "postura")
	main._ridisegna()
	await scatta("10_postura")
	_avanza(250, "difesa")
	main._ridisegna()
	await scatta("11_difesa")
	main.tavolo.vista_piatta(true)
	main.tavolo.inquadra(-1, 3)
	main._ridisegna()
	await scatta("12_tv")
	main.tavolo.vista_piatta(false)
	main.tavolo.dist = 8.0
	main.tavolo.bersaglio = Vector3(-8.6, 0, 1.5)
	main.tavolo._camera()
	await scatta("13_vicino")
	_avanza(30000)
	main._ridisegna()
	await scatta("14_fine")
	main._chiudi_finestra()
	main.m = Motore.nuova({"modo": "solitario", "seme": 3, "difficolta": "normale", "giocatori": [{"nome": "Tu", "fazione": "kihleed", "ia": false}]})
	main._entra_in_gioco()
	_avanza(120)
	_avanza(300, "azioni")
	main._ridisegna()
	await scatta("15_solitario")
	main.tavolo.inquadra(-1, 1)
	main._ridisegna()
	await scatta("16_solitario_tavolo")
	main.m = Motore.nuova({"modo": "locale", "variante": "coop", "seme": 5, "difficolta": "difficile", "giocatori": [{"nome": "Tu", "fazione": "ender", "ia": false}, {"nome": "IA Casa Lorian", "fazione": "lorian", "ia": true}, {"nome": "IA Emberfall", "fazione": "emberfall", "ia": true}]})
	main._entra_in_gioco()
	_avanza(700)
	_avanza(400, "azioni")
	main._ridisegna()
	await scatta("17_coop")
	main.tavolo.dist = 13.0
	main.tavolo.bersaglio = Vector3(16.4, 0, 3.4)
	main.tavolo._camera()
	await scatta("18_fortezza")
	main.m = Motore.nuova({"modo": "locale", "variante": "eg", "seme": 9, "giocatori": [{"nome": "Tu", "fazione": "gnorvic", "ia": false}, {"nome": "IA Apex", "fazione": "apex", "ia": true}]})
	main._entra_in_gioco()
	_avanza(900)
	_avanza(400, "azioni")
	main._ridisegna()
	await scatta("19_eg")
	quit()
