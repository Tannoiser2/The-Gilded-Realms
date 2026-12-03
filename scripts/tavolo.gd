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
## Dadi in 3D: restano sul tavolo fino al tiro seguente.
var dadi_nodo: Node3D
var dadi_anim := []
var tiri_visti := {}
var tiri_pronti := false
## Gioco sul tavolo: punti di aggancio degli elementi, zone illuminate e segnali verso l'interfaccia.
signal zona_premuta(indice: int, punto: Vector2)
signal zona_sopra(indice: int, punto: Vector2)
signal rilascio(dati: Dictionary, indice: int, punto: Vector2)
var ancore := {}
var zone := []
var luci: Node3D
var zona_hover := -1
var zona_drop := -1
var premuto_in := Vector2(-999, -999)
var tempo := 0.0
var mat_luce: StandardMaterial3D
var mat_luce_forte: StandardMaterial3D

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
	pm.size = Vector2(80, 64)
	piano.mesh = pm
	piano.material_override = _colore(Color(0.2, 0.15, 0.11))
	piano.position = Vector3(0, -0.02, 3)
	mondo.add_child(piano)
	pezzi = Node3D.new()
	mondo.add_child(pezzi)
	dadi_nodo = Node3D.new()
	mondo.add_child(dadi_nodo)
	luci = Node3D.new()
	mondo.add_child(luci)
	mat_luce = StandardMaterial3D.new()
	mat_luce.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat_luce.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat_luce.albedo_color = Color(1.0, 0.82, 0.35, 0.9)
	mat_luce.no_depth_test = false
	mat_luce_forte = mat_luce.duplicate()
	mat_luce_forte.albedo_color = Color(1.0, 0.95, 0.7, 1.0)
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
	bersaglio.x = clamp(bersaglio.x, -14.0, 19.0)
	bersaglio.z = clamp(bersaglio.z, -10.0, 20.0)
	var d := Vector3(sin(imbardata) * cos(inclinazione), sin(inclinazione), cos(imbardata) * cos(inclinazione))
	cam.position = bersaglio + d * dist
	cam.look_at(bersaglio, Vector3(-sin(imbardata), 0.001, -cos(imbardata)) if inclinazione > 1.5 else Vector3.UP)

func centro_regno(g: int, n: int) -> Vector3:
	return Vector3(0, 0, 0.6) if n == 1 else Vector3(-6.6 + (g % 2) * 13.2, 0, 0.6 + (g / 2) * 10.2)

func inquadra(g: int, n: int) -> void:
	## Porta la camera sul Regno g; con g < 0 inquadra tutto il tavolo.
	if g < 0:
		bersaglio = Vector3(0, 0, 1.6 if n <= 2 else 6.4)
		dist = 22.0 if n == 1 else (29.0 if n == 2 else 40.0)
	else:
		bersaglio = centro_regno(g, n) + Vector3(0, 0, 3.6)
		dist = 19.0
	_camera()

func _sposta(rel: Vector2) -> void:
	var k := dist * 0.0011
	var dx := Vector3(cos(imbardata), 0, -sin(imbardata))
	var dz := Vector3(sin(imbardata), 0, cos(imbardata))
	bersaglio -= (dx * rel.x + dz * rel.y) * k
	_camera()

func _gui_input(ev: InputEvent) -> void:
	if (ev is InputEventMouseButton and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.index == 0):
		if ev.pressed:
			premuto_in = ev.position
		elif ev.position.distance_to(premuto_in) < 8.0 and not zone.is_empty():
			var i := zona_in(ev.position)
			if i >= 0:
				zona_premuta.emit(i, ev.position)
	if ev is InputEventMouseMotion and ev.button_mask == 0 and not zone.is_empty():
		_hover(zona_in(ev.position), ev.position)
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

func _disco(r: float, lati := 40) -> ArrayMesh:
	## Faccia superiore rotonda di un segnalino, con l'immagine centrata (UV circolari).
	var k := "disco%.3f" % r
	if mesh_cache.has(k):
		return mesh_cache[k]
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in lati:
		var a0 := TAU * i / lati
		var a1 := TAU * (i + 1) / lati
		for v in [Vector2.ZERO, Vector2(cos(a0), sin(a0)), Vector2(cos(a1), sin(a1))]:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(0.5, 0.5) + v * 0.5)
			st.add_vertex(Vector3(v.x * r, 0, v.y * r))
	var mesh := st.commit()
	mesh_cache[k] = mesh
	return mesh

func _gettone(img: String, pos: Vector3, diam: float, spess := 0.12, bordo := Color(0.16, 0.13, 0.1), girato := false) -> Node3D:
	## Un segnalino di cartone spesso: il bordo colorato e l'immagine originale sopra.
	var n := MeshInstance3D.new()
	n.mesh = _cilindro(diam * 0.5, spess, 32)
	n.material_override = _colore(bordo, 0.7)
	n.position = pos + Vector3(0, spess * 0.5, 0)
	var f := MeshInstance3D.new()
	f.mesh = _disco(diam * 0.5 * 0.96)
	f.material_override = _foto(img, girato)
	f.position.y = spess * 0.5 + 0.003
	n.add_child(f)
	pezzi.add_child(n)
	return n

func _foto_png(percorso: String) -> StandardMaterial3D:
	var k := "png" + percorso
	if not mat_cache.has(k):
		var mt := StandardMaterial3D.new()
		mt.albedo_texture = load(percorso) if ResourceLoader.exists(percorso) else null
		mt.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
		mt.alpha_scissor_threshold = 0.4
		mt.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mt.albedo_color = Color(0.92, 0.92, 0.92)
		mt.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat_cache[k] = mt
	return mat_cache[k]

const GRIGIO_PLASTICA := Color(0.33, 0.35, 0.36)

func _torre(fazione: String, col: Color, pos: Vector3, scala := 1.0, segnalino := "") -> void:
	## La torre della Postura, come la miniatura del gioco: base, corpo colorato con lo stemma, merli in cima.
	var r := 0.36 * scala
	_solido(_cilindro(r * 1.18, 0.1 * scala, 32), GRIGIO_PLASTICA, pos + Vector3(0, 0.05 * scala, 0), 0.75)
	_solido(_cilindro(r, 0.62 * scala, 32), col.darkened(0.25), pos + Vector3(0, 0.41 * scala, 0), 0.6)
	_solido(_cilindro(r * 1.02, 0.06 * scala, 32), Color(0.78, 0.66, 0.38), pos + Vector3(0, 0.16 * scala, 0), 0.4)
	_solido(_cilindro(r * 1.02, 0.05 * scala, 32), Color(0.78, 0.66, 0.38), pos + Vector3(0, 0.7 * scala, 0), 0.4)
	_solido(_cilindro(r * 1.16, 0.1 * scala, 32), GRIGIO_PLASTICA, pos + Vector3(0, 0.77 * scala, 0), 0.75)
	for i in 10:
		var a := TAU * i / 10.0
		var mb := _solido(_cubo(Vector3(0.13, 0.13, 0.1) * scala), GRIGIO_PLASTICA, pos + Vector3(cos(a) * r * 1.06, 0.88 * scala, sin(a) * r * 1.06), 0.75)
		mb.rotation.y = -a
	for v in [Vector3(0, 0, 1), Vector3(1, 0, 0), Vector3(-1, 0, 0)]:
		var st := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.3, 0.37) * scala
		st.mesh = q
		st.material_override = _foto_png("res://assets/img/t/stemma_%s.png" % fazione)
		st.position = pos + Vector3(0, 0.43 * scala, 0) + v * (r + 0.006)
		st.rotation.y = atan2(v.x, v.z)
		pezzi.add_child(st)
	if segnalino != "":
		_gettone(segnalino, pos + Vector3(0, 0.83 * scala, 0), r * 1.6, 0.06)

func _carretto(pos: Vector3, mat: int, cibo: int, gira := 0.0, scala := 1.0) -> void:
	## Il carretto della Carovana in plastica grigia, con il carico di Materiali e Provviste.
	var radice := Node3D.new()
	radice.position = pos
	radice.rotation.y = gira
	radice.scale = Vector3.ONE * scala
	pezzi.add_child(radice)
	var parti := [
		[_cubo(Vector3(0.95, 0.08, 0.62)), Vector3(0, 0.22, 0)],
		[_cubo(Vector3(0.95, 0.16, 0.05)), Vector3(0, 0.33, 0.29)],
		[_cubo(Vector3(0.95, 0.16, 0.05)), Vector3(0, 0.33, -0.29)],
		[_cubo(Vector3(0.05, 0.16, 0.62)), Vector3(0.45, 0.33, 0)],
		[_cubo(Vector3(0.05, 0.16, 0.62)), Vector3(-0.45, 0.33, 0)],
		[_cubo(Vector3(0.22, 0.1, 0.5)), Vector3(0.58, 0.27, 0)],
		[_cilindro(0.04, 0.7, 8), Vector3(0, 0.13, 0)],
	]
	for pt in parti:
		var n := MeshInstance3D.new()
		n.mesh = pt[0]
		n.material_override = _colore(GRIGIO_PLASTICA, 0.75)
		n.position = pt[1]
		if pt[0] is CylinderMesh:
			n.rotation.x = PI * 0.5
		radice.add_child(n)
	for w in [Vector3(0.28, 0.16, 0.34), Vector3(0.28, 0.16, -0.34), Vector3(-0.28, 0.16, 0.34), Vector3(-0.28, 0.16, -0.34)]:
		var ruota := MeshInstance3D.new()
		ruota.mesh = _cilindro(0.16, 0.05, 20)
		ruota.material_override = _colore(GRIGIO_PLASTICA.darkened(0.1), 0.75)
		ruota.position = w
		ruota.rotation.x = PI * 0.5
		radice.add_child(ruota)
		for k in 4:
			var raggio := MeshInstance3D.new()
			raggio.mesh = _cubo(Vector3(0.28, 0.025, 0.02))
			raggio.material_override = _colore(GRIGIO_PLASTICA.darkened(0.25), 0.75)
			raggio.position = w + Vector3(0, 0, 0.03 * sign(w.z))
			raggio.rotation = Vector3(0, 0, k * PI / 4.0)
			radice.add_child(raggio)
	var carico := []
	for i in mat:
		carico.append("mat")
	for i in cibo:
		carico.append("cibo")
	for i in carico.size():
		var n := MeshInstance3D.new()
		var x := Vector3(-0.2 + (i % 2) * 0.38, 0.32 + (i / 4) * 0.16, -0.13 + ((i / 2) % 2) * 0.26)
		if carico[i] == "mat":
			n.mesh = _cubo(Vector3(0.24, 0.16, 0.2))
			n.material_override = _colore(Color(0.6, 0.66, 0.66), 0.85)
		else:
			n.mesh = _cilindro(0.13, 0.15, 12)
			n.material_override = _colore(Color(0.9, 0.79, 0.52), 0.85)
		n.position = x
		radice.add_child(n)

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
	ancore = {}
	var S: Dictionary = m.S
	_nuovi_tiri(S["tiri"])
	# tabellone centrale
	var tb := _carta("co/centro" if m.var_coop() else "t/t17", Vector3(0, 0, -4.6), 3.75, 22.0, PI * 0.5, false, 0.05)
	for r in range(1, S["ultimo"] + 1):
		var e: Dictionary = S["eventi"][r - 1]
		var pos := _posto_evento(r)
		var id := m.evento_visibile(vista, r)
		if r < S["round"] or (r == S["round"] and not e["coperto"]):
			if Dati.ev(e["id"])["tipo"] != "minaccia":
				continue
		if id != "":
			_carta(Dati.ev(id)["img"], pos, 0.74, 1.13, PI * 0.5, e["coperto"])
			_anc("minaccia/%s" % e["id"], pos + Vector3(0, 0.1, 0), 1.13, 0.74)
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
	for t in S["rotte"]:
		for i in S["rotte"][t]:
			_carta("t/t%02d" % Dati.ROTTE[t]["t"], Vector3(-10.4 + i * 0.5, 0.06 + i * 0.01, -5.9 + k * 0.62), 0.5, 0.5, 0, false, 0.05)
		k += 1
	# Fronte di Guerra (solitario): la plancia originale del Fronte
	if S["solo"]:
		_fronte(m)
	# la Fortezza (cooperativo): la plancia originale con corsie, Mura e Rocche
	if m.var_coop():
		_fortezza(m)
	if m.opp_attiva("gemme"):
		_carta("plance/mercato_gemme", Vector3(9.0, 0.0, -8.3), 3.0, 1.53, 0, false, 0.04)
	# i Regni
	var n: int = S["G"].size()
	for g in n:
		_regno(m, g, centro_regno(g, n), g == vista, mostra_posture)

func _su(o: Vector3, x0: float, z0: float, larg: float, alt: float, u: float, v: float, y := 0.06) -> Vector3:
	## Un punto della plancia (u, v da 0 a 1) che ha l'angolo in alto a sinistra in (x0, z0).
	return o + Vector3(x0 + u * larg, y, z0 + v * alt)

func _fronte(m: Motore) -> void:
	var S: Dictionary = m.S
	var L := 9.6
	var A := L * 683.0 / 2048.0
	var x0 := -L * 0.5
	var z0 := -11.0
	_carta("plance/fronte", Vector3(0, 0, z0 + A * 0.5), L, A, 0, false, 0.05)
	_anc("fronte", Vector3(L * 0.25, 0.1, z0 + A * 0.5), L * 0.5, A)
	var o := Vector3.ZERO
	var pos: int = min(S["fronte"]["pos"], 13)
	_gettone("t/t65", _su(o, x0, z0, L, A, 0.519 + pos * 0.0336, 0.83), 0.3, 0.1, Color(0.55, 0.12, 0.1))
	# Alleati nelle tre nicchie con il calice
	var al := []
	for c in S["G"][0]["cons"]:
		if Dati.ALLEATI.has(c) or _alleato_fazione(c):
			al.append(c)
	for k in min(al.size(), 3):
		_carta(Dati.CONSIGLIERI[al[k]]["img"], _su(o, x0, z0, L, A, 0.07 + k * 0.118, 0.24, 0.05), 0.66, 1.0)
	# Entroterra del Fronte sulla mensola di legno
	for i in S["fronte"]["entro"].size():
		_carta(Dati.img_carta(S["fronte"]["entro"][i]), _su(o, x0, z0, L, A, 0.56 + i * 0.14, 0.67, 0.05), 0.62, 0.95, PI * 0.5)
		_anc("fronte/entro/%d" % i, _su(o, x0, z0, L, A, 0.56 + i * 0.14, 0.67, 0.12), 0.95, 0.62)

func _alleato_fazione(c: String) -> bool:
	for f in Dati.ALLEATI_FAZIONE:
		if Dati.ALLEATI_FAZIONE[f].has(c):
			return true
	return false

func _fortezza(m: Motore) -> void:
	var co: Dictionary = m.S["coop"]
	var L := 4.8
	var A := L * 2.0
	var x0 := 14.0
	var z0 := -1.6
	var o := Vector3.ZERO
	_carta("co/fortezza", Vector3(x0 + L * 0.5, 0, z0 + A * 0.5), L, A, 0, false, 0.05)
	var vs := [0.05, 0.14, 0.26, 0.43]
	for l in range(1, 5):
		var C: Dictionary = co["corsie"][l - 1]
		var u := 0.125 + (l - 1) * 0.25
		if C["usata"]:
			_anc("corsia/%d" % l, _su(o, x0, z0, L, A, u, 0.25, 0.12), L * 0.24, A * 0.5)
		if not C["usata"]:
			_solido(_cubo(Vector3(L * 0.24, 0.02, A * 0.42)), Color(0.08, 0.07, 0.07), _su(o, x0, z0, L, A, u, 0.24, 0.06), 0.9)
			continue
		_carta("co/muro_%d" % C["muro"], _su(o, x0, z0, L, A, u, 0.345, 0.05), L * 0.24, L * 0.24 * 306.0 / 480.0, 0, false, 0.04)
		_carta("co/rocca_%d" % C["rocca"], _su(o, x0, z0, L, A, u, 0.43, 0.05), L * 0.24, L * 0.24 * 306.0 / 480.0, 0, false, 0.04)
		if C["sar"] >= 0:
			_carta("co/sarrukar", _su(o, x0, z0, L, A, u, vs[C["sar"]], 0.07), 0.8, 0.67, 0, false, 0.08)
		if C["cat"] > 0:
			_carta("co/catapulta" if C["cat"] == 1 else "co/catapulta_r", _su(o, x0, z0, L, A, u + 0.06, 0.05, 0.16), 0.62, 0.52, 0, false, 0.08)
		if C["bes"] != "":
			_carta(Dati.BES[C["bes"]]["img"], _su(o, x0, z0, L, A, u - 0.06, 0.15, 0.16), 0.62, 0.52, 0, false, 0.08)
		if C["add"] != "":
			_carta(Dati.ADDON[C["add"]]["img"], _su(o, x0, z0, L, A, u, 0.5, 0.05), 0.75, 0.7, 0, false, 0.05)
	# le tre Requisizioni di Guerra
	for i in co["req"].size():
		_carta(Dati.REQUISIZIONI[co["req"][i]]["img"], _su(o, x0, z0, L, A, 0.17 + i * 0.333, 0.69, 0.05), 1.3, 1.98)
		_anc("req/%d" % i, _su(o, x0, z0, L, A, 0.17 + i * 0.333, 0.69, 0.1), 1.3, 1.98)
	# Punti Regno sul tracciato da 0 a 10: oltre il 10 un gettone d'oro segna la decina
	var pr: int = co["pr"]
	if pr > 10:
		_solido(_cilindro(0.16, 0.05), UI.ORO, _su(o, x0, z0, L, A, 0.07 + 10 * 0.0862, 0.9, 0.09), 0.3)
	_carta("co/pr_segnalino", _su(o, x0, z0, L, A, 0.07 + (pr % 11 if pr <= 10 else pr - 10) * 0.0862, 0.92, 0.1), 0.32, 0.46, 0, false, 0.05)

const PANNELLO_FAZ := {"lorian": "plance/faz_lorian", "kihleed": "plance/faz_kihleed", "ender": "plance/faz_ender", "gnorvic": "plance/faz_gnorvic"}

func _regno(m: Motore, g: int, o: Vector3, mio: bool, mostra_posture: bool) -> void:
	## Il Regno come nelle foto dell'autore: in alto la striscia (Entroterra nel paesaggio, Carovana,
	## nicchie di Consiglieri e Missione); le Province appoggiate sulla mensola sotto la striscia;
	## a destra la plancia del Regno con Popolazione, Tesoro, Esercito e la Coda sul bordo destro.
	var S: Dictionary = m.S
	var G: Dictionary = S["G"][g]
	var F: Dictionary = Dati.FAZIONI[G["fazione"]]
	var col: Color = F["col"]
	# striscia superiore
	var SL := 8.0
	var SA := SL * 567.0 / 2048.0
	var sx := -6.4
	var sz := -1.1
	_carta("plance/regno_striscia", o + Vector3(sx + SL * 0.5, 0, sz + SA * 0.5), SL, SA, 0, false, 0.05)
	_solido(_cubo(Vector3(SL, 0.05, 0.1)), col, o + Vector3(sx + SL * 0.5, 0.0, sz - 0.08), 0.6)
	# Entroterra nei tre spazi del paesaggio (scoperto solo per chi guarda il proprio Regno)
	var slot := [0.088, 0.215, 0.344]
	for k in G["entro"].size():
		var img: String = Dati.img_carta(G["entro"][k]) if mio else "c/retro_impresa"
		var u: float = slot[k] if k < 3 else 0.344 + (k - 2) * 0.04
		_carta(img, _su(o, sx, sz, SL, SA, u, 0.37, 0.05 + max(0, k - 2) * 0.03), 0.9, 1.37)
		_anc("g%d/entro/%d" % [g, k], _su(o, sx, sz, SL, SA, u, 0.37, 0.1), 0.9, 1.37)
	_anc("g%d/entroterra" % g, _su(o, sx, sz, SL, SA, 0.215, 0.37, 0.1), SL * 0.4, SA * 0.7)
	# il carretto della Carovana: a casa nel suo scaffale, in viaggio sull'Evento dell'Anno del ritorno
	if G["car"]["stato"] == "casa":
		_carretto(_su(o, sx, sz, SL, SA, 0.49, 0.62, 0.05), 0, 0, 0.0, 0.85)
		_anc("g%d/car" % g, _su(o, sx, sz, SL, SA, 0.49, 0.55, 0.3), SL * 0.16, SA * 0.85)
	else:
		var pe := _posto_evento(min(G["car"]["round"], S["ultimo"]))
		_carretto(pe + Vector3(-0.25 + g * 0.15, 0.06, 0.2), G["car"]["mat"], G["car"]["cibo"], PI * 0.5, 0.55)
	for k in G["rotte"].size():
		var r: String = G["rotte"][k]
		_carta("co/rotta_pr" if r == "pr" else "t/t%02d" % Dati.ROTTE[r]["t"], _su(o, sx, sz, SL, SA, 0.455 + (k % 2) * 0.075, 0.2 + (k / 2) * 0.2), 0.42, 0.42, 0, false, 0.1)
	# Consiglieri nelle prime due nicchie, la Missione nella terza
	var nic := [0.635, 0.765]
	var resto := []
	for k in G["cons"].size():
		var c: String = G["cons"][k]
		if S["solo"] and (Dati.ALLEATI.has(c) or _alleato_fazione(c)):
			continue
		if k < 2:
			_carta(Dati.CONSIGLIERI[c]["img"], _su(o, sx, sz, SL, SA, nic[k], 0.4), 0.8, 1.22)
		else:
			resto.append(c)
	if G["missione"] >= 0:
		_carta("c/d74_%02d" % G["missione"], _su(o, sx, sz, SL, SA, 0.895, 0.4), 0.8, 1.22, 0, G["missione_fatta"])
	# Province sulla mensola sotto la striscia
	var PL := SL / 5.0 - 0.04
	var PA := PL * 686.0 / 400.0
	var pz := sz + SA * 0.8
	var i := 0
	for p in Dati.PROV:
		var pp := o + Vector3(sx + 0.02 + PL * 0.5 + i * (PL + 0.04), 0.07, pz + PA * 0.5)
		_carta("prov/%s_%d" % [p, G["prov"][p]], pp, PL, PA)
		_anc("g%d/prov/%s" % [g, p], pp, PL, PA)
		if G["postura"] == "lavoro" and G["dove"] == p and mostra_posture:
			_gettone("t/t66", pp + Vector3(0, 0.03, 0.55), 0.62, 0.1, col.darkened(0.3))
		if p == "mil":
			for f in G["forti"]:
				_solido(_cubo(Vector3(0.18, 0.18, 0.18)), Color(0.62, 0.66, 0.66), pp + Vector3(-0.5 + (f % 5) * 0.24, 0.14 + (f / 5) * 0.19, 0.9), 0.8)
		i += 1
	# Conoscenze davanti alla loro Provincia
	var cz := pz + PA + 0.15
	for c in G["con"].size():
		var K: Dictionary = Dati.CONOSCENZE[G["con"][c]]
		var q := 0
		for d in c:
			if Dati.CONOSCENZE[G["con"][d]]["p"] == K["p"]:
				q += 1
		var ci: int = Dati.PROV.find(K["p"])
		_carta("t/t%02d" % K["t"], o + Vector3(sx + 0.02 + PL * 0.5 + ci * (PL + 0.04), 0.03 + q * 0.09, cz + 0.45 + q * 0.32), 1.4, 0.84, 0, false, 0.08)
	# Territorio davanti alle Province, con il pannello di fazione a destra
	var tz := cz + 1.35 + (0.32 * 2 if G["con"].size() > 5 else 0.0)
	var per_riga := 7
	for k in G["terr"].size():
		var tp := o + Vector3(sx + 0.45 + (k % per_riga) * 0.96, 0.03 + (k / per_riga) * 0.04, tz + 0.65 + (k / per_riga) * 0.6)
		_carta(Dati.img_pezzo(G["terr"][k]["c"], G["terr"][k]["l"]), tp, 0.86, 1.31, PI if Dati.capovolta(G["terr"][k]["c"], G["terr"][k]["l"]) else 0.0)
		_anc("g%d/terr/%d" % [g, k], tp, 0.86, 1.31 if k / per_riga == (G["terr"].size() - 1) / per_riga else 0.6)
	if PANNELLO_FAZ.has(G["fazione"]):
		_carta(PANNELLO_FAZ[G["fazione"]], o + Vector3(sx + SL - 0.5, 0, cz + 1.75), 0.85, 3.4, 0, false, 0.05)
	for k in resto.size():
		_carta(Dati.CONSIGLIERI[resto[k]]["img"], o + Vector3(sx + SL - 1.5 - k * 0.2, 0.05 + k * 0.03, cz + 1.1 + k * 0.15), 0.8, 1.22)
	# plancia del Regno, a destra delle Province
	var RL := SL * 0.49
	var RA := RL * 2048.0 / 1045.0
	var rx := sx + SL
	var rz := sz + SA * 0.55
	var kk := RL / 3.26
	_carta("plance/regno", o + Vector3(rx + RL * 0.5, 0, rz + RA * 0.5), RL, RA, 0, false, 0.05)
	_anc("g%d/pop" % g, _su(o, rx, rz, RL, RA, 0.23, 0.16, 0.1), RL * 0.42, RA * 0.3)
	_anc("g%d/coda" % g, _su(o, rx, rz, RL, RA, 1.0, 0.5, 0.1) + Vector3(0.4, 0, 0), 1.1, RA)
	# Popolazione nei sei cerchi: in piedi se disponibile, stesa se esaurita
	for k in G["popmax"]:
		var c2 := _su(o, rx, rz, RL, RA, [0.135, 0.32][k % 2], [0.0625, 0.156, 0.253][k / 2])
		_gettone("t/t%02d" % F["pop"], c2 + Vector3(0, -0.02, 0), 0.62, 0.12, col.darkened(0.35) if k < G["pop"] else Color(0.2, 0.19, 0.18), k >= G["pop"])
	# Tesoro nella cassa
	var t := _su(o, rx, rz, RL, RA, 0.53, 0.05, 0.04)
	_anc("g%d/oro" % g, t + Vector3(0.45 * kk, 0.1, 0.05), 1.3 * kk, 0.5 * kk)
	_anc("g%d/mat" % g, t + Vector3(0.3 * kk, 0.1, 0.62 * kk), 0.75 * kk, 0.45 * kk)
	_anc("g%d/cibo" % g, t + Vector3(0.3 * kk, 0.1, 1.15 * kk), 0.75 * kk, 0.45 * kk)
	_anc("g%d/gemme" % g, t + Vector3(1.2 * kk, 0.1, 0.7 * kk), 0.65 * kk, 0.55 * kk)
	_anc("g%d/det" % g, t + Vector3(1.2 * kk, 0.1, 1.3 * kk), 0.65 * kk, 0.55 * kk)
	_pila(_cilindro(0.13, 0.06), UI.ORO, t, G["arg"] / 2, 0.062, 6, 0.29)
	_pila(_cilindro(0.11, 0.05), Color(0.75, 0.77, 0.8), t + Vector3(1.1 * kk, 0, 0), G["arg"] % 2, 0.052)
	_pila(_cubo(Vector3(0.21, 0.16, 0.18)), Color(0.6, 0.66, 0.66), t + Vector3(0, 0, 0.62 * kk), G["mat"], 0.162, 4, 0.27, 0.85)
	_pila(_cilindro(0.12, 0.08, 10), Color(0.87, 0.76, 0.56), t + Vector3(0, 0, 1.15 * kk), G["cibo"], 0.083, 4, 0.27, 0.85)
	for k in G["gemme"]:
		_gettone("t/t12", t + Vector3((1.05 + (k % 2) * 0.3) * kk, (k / 4) * 0.1, (0.55 + ((k / 2) % 2) * 0.3) * kk), 0.28, 0.1, Color(0.35, 0.2, 0.5))
	for k in G["det"]:
		_gettone("t/t13", t + Vector3((1.05 + (k % 2) * 0.3) * kk, (k / 4) * 0.1, (1.15 + ((k / 2) % 2) * 0.3) * kk), 0.28, 0.1, Color(0.5, 0.15, 0.12))
	# Esercito: le carte delle Unità coricate e sovrapposte nella colonna
	var ne: int = G["eser"].size()
	var passo: float = min(0.063 * RA, 3.9 / max(ne, 1))
	for k in ne:
		var x: Dictionary = G["eser"][k]
		var pz2 := _su(o, rx, rz, RL, RA, 0.235, 0.44, 0.05 + k * 0.025) + Vector3(0, 0, k * passo)
		_carta(Dati.img_pezzo(x["c"], x["l"]), pz2, 1.27, 0.83, PI * 0.5 + (PI if Dati.capovolta(x["c"], x["l"]) else 0.0), false, 0.03)
		var vis: float = 1.27 if k == ne - 1 else passo
		_anc("g%d/eser/%d" % [g, k], pz2 + Vector3(0, 0.05, -0.635 + vis * 0.5), 0.83, vis)
	# la torre della Postura, all'angolo della carta Esercito; la Postura scoperta sta in cima
	var segno := ""
	if mostra_posture and G["postura"] != "":
		segno = {"lavoro": "t/t66", "difesa": "t/t64", "attacco": "t/t65"}.get(G["postura"], "")
	_torre(G["fazione"], col, o + Vector3(rx - 0.55, 0.0, pz + PA - 0.35), 1.0, segno)
	_anc("g%d/torre" % g, o + Vector3(rx - 0.55, 0.5, pz + PA - 0.35), 0.9, 0.9)
	# Coda di Costruzione: carte coricate sotto le linguette 4, 3, 2, 1 del bordo destro
	var conta := {}
	for x in G["coda"]:
		var c: int = conta.get(x["pos"], 0)
		conta[x["pos"]] = c + 1
		var v: float = [0.87, 0.62, 0.37, 0.12][min(x["pos"], 4) - 1]
		var cp := _su(o, rx, rz, RL, RA, 1.0, v, 0.04 + c * 0.035) + Vector3(0.5 + c * 0.1, 0, -0.2 + c * 0.28)
		_carta(Dati.img_pezzo(x["c"], x["l"]), cp, 1.27, 0.83, PI * 0.5 + (PI if Dati.capovolta(x["c"], x["l"]) else 0.0))
		_anc("g%d/coda/%d" % [g, G["coda"].find(x)], cp + Vector3(0, 0.05, 0.1), 0.83, 1.0)

# ---------------------------------------------------------------- dadi in 3D

const NORMALI_DADO := [Vector3.UP, Vector3.DOWN, Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD]

func azzera_tiri() -> void:
	## Una partita nuova o ripresa: i tiri già fatti non si rilanciano.
	tiri_visti = {}
	tiri_pronti = false
	UI.svuota(dadi_nodo)
	dadi_anim = []

func _firma(t: Dictionary) -> String:
	var f := []
	for x in t["facce"]:
		f.append("%s%d" % [x["d"], x["v"]])
	return "%d|%s|%s" % [t["n"], t["chi"], ",".join(f)]

func _nuovi_tiri(tiri: Array) -> void:
	var nuovi := []
	for t in tiri:
		var k := _firma(t)
		if not tiri_visti.has(k):
			tiri_visti[k] = true
			nuovi.append(t)
	if not tiri_pronti:
		tiri_pronti = true
		return
	if nuovi.is_empty():
		return
	UI.svuota(dadi_nodo)
	dadi_anim = []
	var gruppi: Array = nuovi.slice(max(0, nuovi.size() - 3))
	for gi in gruppi.size():
		var t: Dictionary = gruppi[gi]
		var n: int = t["facce"].size()
		for i in n:
			var f: Dictionary = t["facce"][i]
			var base := bersaglio + Vector3(-1.2 + gi * 1.6, 0, 1.6)
			var fine := base + Vector3((i - (n - 1) * 0.5) * 0.48 + randf_range(-0.08, 0.08), 0, randf_range(-0.12, 0.12))
			var inizio := base + Vector3(-3.0 + randf_range(-0.4, 0.4), 0, 2.4 + randf_range(-0.4, 0.4))
			_lancia_dado(f["d"], _faccia(f["d"], f["v"]), inizio, fine, 1.25 + randf() * 0.35 + gi * 0.25)

func _faccia(d: String, v: int) -> int:
	var facce: Array = Dati.DADI[d]
	for j in facce.size():
		if facce[j] == v:
			return j
	if v == 1 and facce.has(-2):
		return facce.find(-2)
	return max(0, facce.find(-1))

func _dado(d: String) -> Node3D:
	var n := Node3D.new()
	var corpo := MeshInstance3D.new()
	corpo.mesh = _cubo(Vector3(0.33, 0.33, 0.33))
	corpo.material_override = _colore(Dati.COL_DADO[d].darkened(0.15), 0.5)
	n.add_child(corpo)
	for j in 6:
		var q := MeshInstance3D.new()
		var qm := QuadMesh.new()
		qm.size = Vector2(0.32, 0.32)
		q.mesh = qm
		q.material_override = _foto("dadi/%s_%d" % [d, j])
		var nr: Vector3 = NORMALI_DADO[j]
		var su := Vector3.FORWARD if abs(nr.y) > 0.9 else Vector3.UP
		q.basis = Basis.looking_at(-nr, su)
		q.position = nr * 0.168
		n.add_child(q)
	return n

func _lancia_dado(d: String, faccia: int, inizio: Vector3, fine: Vector3, durata: float) -> void:
	var n := _dado(d)
	dadi_nodo.add_child(n)
	n.position = inizio + Vector3(0, 1.2, 0)
	var q_fine := Quaternion(Vector3.UP, randf() * TAU) * Quaternion(NORMALI_DADO[faccia], Vector3.UP)
	var asse := Vector3(randf_range(-1, 1), randf_range(-0.3, 0.3), randf_range(-1, 1)).normalized()
	dadi_anim.append({"n": n, "da": inizio, "a": fine, "t": 0.0, "dur": durata, "asse": asse, "giri": randf_range(3.0, 5.0) * TAU, "q": q_fine})
	set_process(true)

func _process(delta: float) -> void:
	tempo += delta
	if not zone.is_empty():
		var a := 0.45 + 0.4 * (0.5 + 0.5 * sin(tempo * 4.0))
		mat_luce.albedo_color.a = a
	if dadi_anim.is_empty():
		return
	var resto := []
	for x in dadi_anim:
		x["t"] += delta
		var u: float = clamp(x["t"] / x["dur"], 0.0, 1.0)
		var e: float = 1.0 - pow(1.0 - u, 2.2)
		var p: Vector3 = x["da"].lerp(x["a"], e)
		var salto: float = abs(sin(u * PI * 3.2)) * pow(1.0 - u, 2.0) * 1.3
		p.y = 0.165 + salto
		var giro := Quaternion(x["asse"], x["giri"] * e)
		var q: Quaternion = giro * x["q"]
		if u > 0.55:
			q = q.slerp(x["q"], clamp((u - 0.55) / 0.4, 0.0, 1.0))
		x["n"].position = p
		x["n"].quaternion = q.normalized()
		if u < 1.0:
			resto.append(x)
		else:
			x["n"].quaternion = x["q"]
	dadi_anim = resto

# ---------------------------------------------------------------- gioco sul tavolo: zone, tocco, trascinamento

func _anc(k: String, c: Vector3, w: float, h: float) -> void:
	ancore[k] = {"r": Rect2(c.x - w * 0.5, c.z - h * 0.5, w, h), "y": c.y}

func imposta_zone(z: Array) -> void:
	## z: elenco di {"k": chiave di ancora, "drop": [chiavi trascinabili accettate], "forte": bool}.
	zone = []
	for x in z:
		if ancore.has(x["k"]):
			var d: Dictionary = x.duplicate()
			d["r"] = ancore[x["k"]]["r"]
			d["y"] = ancore[x["k"]]["y"]
			zone.append(d)
	zona_hover = -1
	zona_drop = -1
	_disegna_luci()

func _disegna_luci() -> void:
	UI.svuota(luci)
	for i in zones_count():
		var z: Dictionary = zone[i]
		var r: Rect2 = z["r"]
		var forte: bool = i == zona_hover or i == zona_drop or z.get("forte", false)
		var mt: StandardMaterial3D = mat_luce_forte if forte else mat_luce
		var sp := 0.07 if forte else 0.05
		var y: float = z["y"] + 0.06
		for lato in [[Vector3(r.size.x + sp, 0.03, sp), Vector3(r.get_center().x, y, r.position.y)],
				[Vector3(r.size.x + sp, 0.03, sp), Vector3(r.get_center().x, y, r.end.y)],
				[Vector3(sp, 0.03, r.size.y + sp), Vector3(r.position.x, y, r.get_center().y)],
				[Vector3(sp, 0.03, r.size.y + sp), Vector3(r.end.x, y, r.get_center().y)]]:
			var n := MeshInstance3D.new()
			n.mesh = _cubo(lato[0])
			n.material_override = mt
			n.position = lato[1]
			luci.add_child(n)
	set_process(true)

func zones_count() -> int:
	return zone.size()

func _punto_tavolo(pos: Vector2, y := 0.1) -> Vector3:
	var o := cam.project_ray_origin(pos)
	var d := cam.project_ray_normal(pos)
	if abs(d.y) < 0.0001:
		return Vector3(9999, 0, 9999)
	return o + d * ((y - o.y) / d.y)

func zona_in(pos: Vector2, chiave_drop := "") -> int:
	## La zona sotto il punto dello schermo (la più piccola, se più zone si sovrappongono).
	var meglio := -1
	var area := 1e9
	for i in zone.size():
		var z: Dictionary = zone[i]
		if chiave_drop != "" and not z.get("drop", []).has(chiave_drop):
			continue
		var p := _punto_tavolo(pos, z["y"])
		var r: Rect2 = z["r"]
		if r.grow(0.05).has_point(Vector2(p.x, p.z)) and r.get_area() < area:
			meglio = i
			area = r.get_area()
	return meglio

func _hover(i: int, pos: Vector2) -> void:
	if i != zona_hover:
		zona_hover = i
		_disegna_luci()
	zona_sopra.emit(i, pos)

func _can_drop_data(pos: Vector2, data) -> bool:
	if not (data is Dictionary and data.has("drop")):
		return false
	var i := zona_in(pos, data["drop"])
	if i != zona_drop:
		zona_drop = i
		_disegna_luci()
	return true

func _drop_data(pos: Vector2, data) -> void:
	var i := zona_in(pos, data["drop"])
	zona_drop = -1
	_disegna_luci()
	rilascio.emit(data, i, pos)

func fine_trascinamento() -> void:
	if zona_drop != -1:
		zona_drop = -1
		_disegna_luci()
