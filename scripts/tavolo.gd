class_name Tavolo
extends SubViewportContainer
## Il tavolo in 3D: tabellone centrale con gli Eventi dell'Anno, i Regni dei giocatori con Province, carte,
## miniature estruse dalle sagome originali, monete, materiali, provviste e gemme.
## Trascina per spostare, rotella o pizzico per lo zoom, tasto destro o due dita per ruotare.

var vp: SubViewport
var mondo: Node3D
var pezzi: Node3D
var cam: Camera3D
var bersaglio := Vector3(0, 0, 3.2)
var dist := 21.0
var imbardata := 0.0
var inclinazione := 1.02
var tocchi := {}
var sagome := {}
var mesh_cache := {}
var mat_cache := {}
var piatta := false

func _ready() -> void:
	stretch = true
	vp = SubViewport.new()
	vp.own_world_3d = true
	vp.msaa_3d = Viewport.MSAA_4X
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	add_child(vp)
	mondo = Node3D.new()
	vp.add_child(mondo)
	var amb := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.085, 0.08, 0.075)
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(1.0, 0.97, 0.92)
	e.ambient_light_energy = 0.5
	e.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	amb.environment = e
	mondo.add_child(amb)
	var sole := DirectionalLight3D.new()
	sole.rotation_degrees = Vector3(-58, 28, 0)
	sole.light_energy = 0.42
	sole.shadow_enabled = true
	sole.shadow_opacity = 0.45
	mondo.add_child(sole)
	cam = Camera3D.new()
	cam.fov = 42
	mondo.add_child(cam)
	var piano := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(60, 44)
	piano.mesh = pm
	piano.material_override = _colore(Color(0.2, 0.15, 0.11))
	piano.position = Vector3(0, -0.02, 3)
	mondo.add_child(piano)
	pezzi = Node3D.new()
	mondo.add_child(pezzi)
	var j = JSON.parse_string(FileAccess.get_file_as_string("res://assets/sagome.json"))
	if j is Dictionary:
		sagome = j
	_camera()

func vista_piatta(si: bool) -> void:
	## Vista dall'alto, per la TV.
	piatta = si
	inclinazione = 1.55 if si else 1.02
	imbardata = 0.0
	_camera()

func _camera() -> void:
	inclinazione = clamp(inclinazione, 0.35, 1.56)
	dist = clamp(dist, 5.0, 44.0)
	bersaglio.x = clamp(bersaglio.x, -13.0, 13.0)
	bersaglio.z = clamp(bersaglio.z, -5.0, 12.0)
	var d := Vector3(sin(imbardata) * cos(inclinazione), sin(inclinazione), cos(imbardata) * cos(inclinazione))
	cam.position = bersaglio + d * dist
	cam.look_at(bersaglio, Vector3(-sin(imbardata), 0.001, -cos(imbardata)) if inclinazione > 1.5 else Vector3.UP)

func centro_regno(g: int, n: int) -> Vector3:
	return Vector3(0, 0, 1.2) if n == 1 else Vector3(-6.6 + (g % 2) * 13.2, 0, 0.6 + (g / 2) * 7.4)

func inquadra(g: int, n: int) -> void:
	## Porta la camera sul Regno g; con g < 0 inquadra tutto il tavolo.
	if g < 0:
		bersaglio = Vector3(0, 0, 1.6 if n <= 2 else 4.6)
		dist = 20.0 if n == 1 else (27.0 if n == 2 else 35.0)
	else:
		bersaglio = centro_regno(g, n) + Vector3(0, 0, 1.3)
		dist = 17.5
	_camera()

func _sposta(rel: Vector2) -> void:
	var k := dist * 0.0011
	var dx := Vector3(cos(imbardata), 0, -sin(imbardata))
	var dz := Vector3(sin(imbardata), 0, cos(imbardata))
	bersaglio -= (dx * rel.x + dz * rel.y) * k
	_camera()

func _gui_input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if ev.pressed:
			tocchi[ev.index] = ev.position
		else:
			tocchi.erase(ev.index)
	elif ev is InputEventScreenDrag:
		if tocchi.size() >= 2 and tocchi.has(ev.index):
			var altro := Vector2.ZERO
			for k in tocchi:
				if k != ev.index:
					altro = tocchi[k]
			var prima: Vector2 = tocchi[ev.index] - altro
			var dopo: Vector2 = ev.position - altro
			if prima.length() > 4.0 and dopo.length() > 4.0:
				dist *= prima.length() / dopo.length()
				if not piatta:
					imbardata -= prima.angle_to(dopo)
			tocchi[ev.index] = ev.position
			_camera()
		elif tocchi.size() == 1:
			tocchi[ev.index] = ev.position
			_sposta(ev.relative)
	elif ev is InputEventMouseButton:
		if ev.button_index == MOUSE_BUTTON_WHEEL_UP:
			dist *= 0.92
			_camera()
		elif ev.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			dist *= 1.08
			_camera()
	elif ev is InputEventMouseMotion and tocchi.is_empty():
		if ev.button_mask & MOUSE_BUTTON_MASK_RIGHT or (ev.button_mask & MOUSE_BUTTON_MASK_LEFT and ev.ctrl_pressed):
			if not piatta:
				imbardata -= ev.relative.x * 0.006
				inclinazione += ev.relative.y * 0.005
			_camera()
		elif ev.button_mask & MOUSE_BUTTON_MASK_LEFT:
			_sposta(ev.relative)
	elif ev is InputEventMagnifyGesture:
		dist /= ev.factor
		_camera()

# ---------------------------------------------------------------- materiali e forme

func _colore(c: Color, ruvido := 0.85) -> StandardMaterial3D:
	var k := "%s%.2f" % [c.to_html(), ruvido]
	if not mat_cache.has(k):
		var mt := StandardMaterial3D.new()
		mt.albedo_color = c
		mt.roughness = ruvido
		mat_cache[k] = mt
	return mat_cache[k]

func _foto(percorso: String, velato := false) -> StandardMaterial3D:
	var k := percorso + ("v" if velato else "")
	if not mat_cache.has(k):
		var mt := StandardMaterial3D.new()
		mt.albedo_texture = UI.img(Dati.img(percorso))
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.albedo_color = Color(0.9, 0.9, 0.9)
		mt.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
		if velato:
			mt.albedo_color = Color(0.5, 0.5, 0.62)
		mat_cache[k] = mt
	return mat_cache[k]

func _carta(percorso: String, pos: Vector3, larg: float, alt: float, gira := 0.0, velata := false, spess := 0.03) -> MeshInstance3D:
	## Una carta o una tessera stesa sul tavolo, con la sua immagine sopra.
	var n := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = Vector3(larg, spess, alt)
	n.mesh = b
	n.material_override = _colore(Color(0.12, 0.1, 0.09))
	n.position = pos + Vector3(0, spess * 0.5, 0)
	n.rotation.y = gira
	var f := MeshInstance3D.new()
	var q := PlaneMesh.new()
	q.size = Vector2(larg, alt)
	f.mesh = q
	f.material_override = _foto(percorso, velata)
	f.position.y = spess * 0.5 + 0.002
	n.add_child(f)
	pezzi.add_child(n)
	return n

func _solido(mesh: Mesh, col: Color, pos: Vector3, ruvido := 0.6) -> MeshInstance3D:
	var n := MeshInstance3D.new()
	n.mesh = mesh
	n.material_override = _colore(col, ruvido)
	n.position = pos
	pezzi.add_child(n)
	return n

func _cilindro(r: float, h: float, lati := 20) -> CylinderMesh:
	var k := "cil%.2f%.2f%d" % [r, h, lati]
	if not mesh_cache.has(k):
		var c := CylinderMesh.new()
		c.top_radius = r
		c.bottom_radius = r
		c.height = h
		c.radial_segments = lati
		c.rings = 1
		mesh_cache[k] = c
	return mesh_cache[k]

func _cubo(v: Vector3) -> BoxMesh:
	var k := "cubo%s" % v
	if not mesh_cache.has(k):
		var c := BoxMesh.new()
		c.size = v
		mesh_cache[k] = c
	return mesh_cache[k]

func _gemma() -> Mesh:
	if not mesh_cache.has("gemma"):
		var c := CylinderMesh.new()
		c.top_radius = 0.02
		c.bottom_radius = 0.13
		c.height = 0.2
		c.radial_segments = 6
		c.rings = 1
		mesh_cache["gemma"] = c
	return mesh_cache["gemma"]

func _sagoma(nome: String, alt: float, spess: float) -> ArrayMesh:
	## Estrude il contorno originale della sagoma: una pedina di legno in piedi.
	var k := "sag%s%.2f%.2f" % [nome, alt, spess]
	if mesh_cache.has(k):
		return mesh_cache[k]
	var punti := PackedVector2Array()
	for p in sagome.get(nome, [[-0.3, 0], [0.3, 0], [0.3, 1], [-0.3, 1]]):
		punti.append(Vector2(p[0], p[1]) * alt)
	var tri := Geometry2D.triangulate_polygon(punti)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var z := spess * 0.5
	for i in range(0, tri.size(), 3):
		for s in [1, -1]:
			var ord := [tri[i], tri[i + 1], tri[i + 2]] if s == -1 else [tri[i + 2], tri[i + 1], tri[i]]
			st.set_normal(Vector3(0, 0, s))
			for j in ord:
				st.add_vertex(Vector3(punti[j].x, punti[j].y, z * s))
	var area := 0.0
	for i in punti.size():
		var a := punti[i]
		var b := punti[(i + 1) % punti.size()]
		area += a.x * b.y - b.x * a.y
	for i in punti.size():
		var a := punti[i]
		var b := punti[(i + 1) % punti.size()]
		var nrm := Vector3(b.y - a.y, a.x - b.x, 0).normalized() * (1.0 if area > 0 else -1.0)
		var q := [Vector3(a.x, a.y, z), Vector3(b.x, b.y, z), Vector3(b.x, b.y, -z), Vector3(a.x, a.y, -z)]
		st.set_normal(nrm)
		var giro := [0, 1, 2, 0, 2, 3] if area > 0 else [0, 2, 1, 0, 3, 2]
		for j in giro:
			st.add_vertex(q[j])
	var mesh := st.commit()
	mesh_cache[k] = mesh
	return mesh

func _pedina(nome: String, col: Color, pos: Vector3, alt := 0.62, sdraiata := false, gira := 0.0) -> void:
	var n := _solido(_sagoma(nome, alt, alt * 0.22), col, pos, 0.7)
	if sdraiata or piatta:
		n.rotation.x = -PI * 0.5
		n.position.y += alt * 0.11
	n.rotation.y = gira

func _pila(mesh: Mesh, col: Color, pos: Vector3, n: int, passo: float, per_colonna := 5, largo := 0.3, ruvido := 0.35) -> void:
	for i in n:
		var c := i / per_colonna
		_solido(mesh, col, pos + Vector3((c % 4) * largo, passo * 0.5 + (i % per_colonna) * passo, (c / 4) * largo), ruvido)

# ---------------------------------------------------------------- disegno dello stato

const SLOT_X := [750, 925, 1085, 1250, 1425, 1595]

func _posto_evento(r: int) -> Vector3:
	var i := (r - 1) % 6
	return Vector3((SLOT_X[i] / 2000.0 - 0.5) * 22.0, 0.05, -4.6 + (0.62 if r <= 6 else -0.62))

func aggiorna(m: Motore, vista: int, mostra_posture: bool) -> void:
	UI.svuota(pezzi)
	var S: Dictionary = m.S
	# tabellone centrale
	var tb := _carta("t/t17", Vector3(0, 0, -4.6), 3.75, 22.0, PI * 0.5, false, 0.05)
	for r in range(1, S["ultimo"] + 1):
		var e: Dictionary = S["eventi"][r - 1]
		var pos := _posto_evento(r)
		var id := m.evento_visibile(vista, r)
		if r < S["round"] or (r == S["round"] and not e["coperto"]):
			if Dati.EVENTI[e["id"]]["tipo"] != "minaccia":
				continue
		if id != "":
			_carta(Dati.EVENTI[id]["img"], pos, 0.74, 1.13, PI * 0.5, e["coperto"])
		else:
			_carta("c/retro_evento", pos, 0.74, 1.13, PI * 0.5, false)
		if e["velo"] != null and e["coperto"]:
			_solido(_cilindro(0.2, 0.05, 8), Color(0.25, 0.08, 0.1) if not e["velo"]["pot"] else Color(0.8, 0.2, 0.25), pos + Vector3(0.4, 0.08, 0.25))
		if r == 3 and S["round"] <= 3:
			_solido(_cilindro(0.14, 0.04), UI.ORO, pos + Vector3(-0.42, 0.08, -0.22), 0.3)
		if r == 6 and S["round"] <= 6:
			_solido(_cilindro(0.14, 0.04), Color(0.7, 0.72, 0.78), pos + Vector3(-0.42, 0.08, -0.22), 0.3)
	# gettoni Rotta ancora disponibili
	var k := 0
	for t in Dati.ROTTE:
		for i in S["rotte"][t]:
			_carta("t/t%02d" % Dati.ROTTE[t]["t"], Vector3(-10.4 + i * 0.5, 0.06 + i * 0.01, -5.9 + k * 0.62), 0.5, 0.5, 0, false, 0.05)
		k += 1
	# Fronte di Guerra (solitario)
	if S["solo"]:
		for i in 14:
			var c := Color(0.25, 0.4, 0.3) if i <= 6 else (Color(0.5, 0.42, 0.2) if i <= 12 else Color(0.6, 0.15, 0.12))
			_solido(_cubo(Vector3(0.62, 0.06, 0.62)), c, Vector3(-4.2 + i * 0.66, 0.03, -7.2), 0.9)
		_pedina("attacco", Color(0.75, 0.16, 0.14), Vector3(-4.2 + min(S["fronte"]["pos"], 13) * 0.66, 0.06, -7.2), 0.7)
		for i in S["fronte"]["entro"].size():
			_carta(Dati.img_carta(S["fronte"]["entro"][i]), Vector3(6.4 + i * 1.0, 0.02, -7.4), 0.9, 1.37)
	# i Regni
	var n: int = S["G"].size()
	for g in n:
		_regno(m, g, centro_regno(g, n), g == vista, mostra_posture)

func _regno(m: Motore, g: int, o: Vector3, mio: bool, mostra_posture: bool) -> void:
	var S: Dictionary = m.S
	var G: Dictionary = S["G"][g]
	var F: Dictionary = Dati.FAZIONI[G["fazione"]]
	var col: Color = F["col"]
	# tappeto del Regno con il colore della fazione
	_solido(_cubo(Vector3(12.6, 0.04, 7.0)), col.darkened(0.72), o + Vector3(0, 0.0, 2.4), 0.95)
	_solido(_cubo(Vector3(12.6, 0.05, 0.12)), col, o + Vector3(0, 0.01, -1.05), 0.6)
	# Province
	var i := 0
	for p in Dati.PROV:
		var pp := o + Vector3(-3.4 + i * 1.7, 0.03, 0.6)
		_carta("prov/%s_%d" % [p, G["prov"][p]], pp, 1.6, 2.74)
		if G["postura"] == "lavoro" and G["dove"] == p and mostra_posture:
			_pedina("lavoro", col.lightened(0.25), pp + Vector3(0, 0.06, 0.2), 0.8)
		if p == "mil":
			for f in G["forti"]:
				_solido(_cubo(Vector3(0.2, 0.2, 0.2)), Color(0.62, 0.66, 0.66), pp + Vector3(-0.5 + (f % 5) * 0.25, 0.16 + (f / 5) * 0.21, 0.75), 0.8)
			if mostra_posture and G["postura"] == "difesa":
				_pedina("difesa", col.lightened(0.25), pp + Vector3(0, 0.06, 0.1), 0.8)
		i += 1
	if mostra_posture and G["postura"] == "attacco":
		_pedina("attacco", col.lightened(0.25), o + Vector3(4.9, 0.06, 0.1), 0.8)
	# Conoscenze sopra le Province
	for c in G["con"].size():
		var K: Dictionary = Dati.CONOSCENZE[G["con"][c]]
		_carta("t/t%02d" % K["t"], o + Vector3(-3.4 + Dati.PROV.find(K["p"]) * 1.7, 0.03 + c * 0.012, -1.42 - 0.0 * c + (c % 2) * 0.0), 1.2, 0.72, 0, false, 0.04)
	# Popolazione: in piedi se disponibile, stesa se esaurita
	for k in 6:
		_pedina("lavoro", col if k < G["pop"] else Color(0.3, 0.29, 0.28), o + Vector3(-5.9 + (k % 3) * 0.55, 0.04, -0.4 + (k / 3) * 0.75), 0.6, k >= G["pop"])
	_carta("t/t%02d" % F["pop"], o + Vector3(-5.35, 0.03, 1.5), 1.3, 1.3, 0, false, 0.05)
	# Tesoro
	var t := o + Vector3(4.4, 0.04, 0.9)
	_pila(_cilindro(0.14, 0.045), UI.ORO, t, G["arg"] / 2, 0.047)
	_pila(_cilindro(0.12, 0.04), Color(0.75, 0.77, 0.8), t + Vector3(1.3, 0, 0), G["arg"] % 2, 0.042)
	_pila(_cubo(Vector3(0.24, 0.17, 0.2)), Color(0.6, 0.66, 0.66), t + Vector3(0, 0, 0.75), G["mat"], 0.175, 4, 0.3, 0.85)
	_pila(_cilindro(0.13, 0.09, 10), Color(0.87, 0.76, 0.56), t + Vector3(0, 0, 1.5), G["cibo"], 0.093, 4, 0.3, 0.85)
	for k in G["gemme"]:
		_solido(_gemma(), Color(0.55, 0.3, 0.8), t + Vector3(1.3 + (k % 2) * 0.3, 0.1, 0.7 + (k / 2) * 0.3), 0.15)
	for k in G["det"]:
		_solido(_cilindro(0.11, 0.04, 6), Color(0.72, 0.2, 0.18), t + Vector3(1.3 + (k % 2) * 0.28, 0.02 + 0, 1.6 + (k / 2) * 0.26), 0.5)
	# Carovana: a casa o in viaggio
	if G["car"]["stato"] == "casa":
		_carta("t/t%02d" % F["car"], o + Vector3(5.5, 0.03, -0.45), 1.1, 0.68, 0, false, 0.05)
	else:
		var pe := _posto_evento(min(G["car"]["round"], S["ultimo"]))
		_carta("t/t%02d" % F["car"], pe + Vector3(0, 0.06 + g * 0.03, 0), 0.9, 0.56, 0, false, 0.05)
	for k in G["rotte"].size():
		_carta("t/t%02d" % Dati.ROTTE[G["rotte"][k]]["t"], o + Vector3(4.2 + k * 0.52, 0.03, -0.45), 0.48, 0.48, 0, false, 0.05)
	# Esercito: una pedina per Unità
	for k in G["eser"].size():
		var l: String = G["eser"][k]["l"]
		var sag := "difesa" if Dati.LATI[l].get("dif", 0) >= 2 else "attacco"
		_pedina(sag, col.lightened(0.1) if not Dati.LATI[l].get("com", false) else UI.ORO, o + Vector3(-5.9 + k * 0.62, 0.04, 3.0), 0.66 if not Dati.LATI[l].get("com", false) else 0.8)
	# Coda di Costruzione: quattro colonne, la posizione 1 più vicina al Territorio
	var conta := {}
	for x in G["coda"]:
		var c: int = conta.get(x["pos"], 0)
		conta[x["pos"]] = c + 1
		_carta(Dati.img_lato(x["l"]), o + Vector3(-5.7 + (min(x["pos"], 4) - 1) * 1.0 + c * 0.1, 0.03 + c * 0.035, 4.6 + c * 0.16), 0.9, 1.37, PI if Dati.capovolta(x["c"], x["l"]) else 0.0)
	# Territorio
	for k in G["terr"].size():
		_carta(Dati.img_lato(G["terr"][k]["l"]), o + Vector3(-1.4 + (k % 9) * 0.82, 0.03 + (k / 9) * 0.04, 2.9 + (k / 9) * 0.5), 0.78, 1.19, PI if Dati.capovolta(G["terr"][k]["c"], G["terr"][k]["l"]) else 0.0)
	# Entroterra: scoperto solo per chi guarda il proprio Regno
	for k in G["entro"].size():
		if mio:
			_carta(Dati.img_carta(G["entro"][k]), o + Vector3(-1.4 + k * 0.95, 0.03, 4.75), 0.9, 1.37)
		else:
			_carta("c/retro_impresa", o + Vector3(-1.4 + k * 0.95, 0.03, 4.75), 0.9, 1.37)
	# Consiglieri
	for k in G["cons"].size():
		_carta(Dati.CONSIGLIERI[G["cons"][k]]["img"], o + Vector3(4.2 + (k % 3) * 0.95, 0.03, 3.6 + (k / 3) * 1.45), 0.9, 1.37)
