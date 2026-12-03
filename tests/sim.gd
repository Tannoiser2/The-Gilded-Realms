extends SceneTree
## Partite automatiche: controlla che il motore arrivi sempre in fondo, con l'IA e con scelte a caso,
## in tutte le varianti (base, Emerald Glades, cooperativo, Saga in solitario).
## Uso: godot --headless --path . -s tests/sim.gd -- [partite] [variante]

func _init() -> void:
	var n := 20
	var arg := OS.get_cmdline_user_args()
	if arg.size() > 0:
		n = int(arg[0])
	var solo_var := arg[1] if arg.size() > 1 else ""
	var errori := 0
	var fz: Array = Dati.FAZIONI.keys()
	var somma := {}
	var conta := {}
	var esiti := {}
	var confs := []
	for v in ["base", "eg", "coop"]:
		if solo_var != "" and solo_var != v:
			continue
		if v != "coop":
			confs.append([v, "solitario", 1])
		for k in [2, 3, 4]:
			confs.append([v, "locale", k])
	if solo_var == "" or solo_var == "saga":
		confs.append(["saga", "solitario", 1])
	for conf in confs:
		for p in n:
			var gioc := []
			for k in conf[2]:
				gioc.append({"nome": "G%d" % (k + 1), "fazione": fz[(p + k * 5) % fz.size()], "ia": true})
			var difs: Array = ["normale", "difficile", "assediante"] if conf[0] == "coop" else ["normale", "difficile", "incubo"]
			var cfg := {"modo": conf[1], "variante": "base" if conf[0] == "saga" else conf[0], "giocatori": gioc, "epica": p % 3 == 2, "seme": 100 + p * 13 + conf[2], "difficolta": difs[p % 3]}
			if conf[0] == "saga":
				cfg["saga"] = {"n": 1 + p % 3, "pp": p % 5, "premi": ["tesoro", "acciaio"] if p % 3 > 0 else [], "fazioni": [fz[p % fz.size()]], "fronte": 3}
			var m := Motore.nuova(cfg)
			var rng := RandomNumberGenerator.new()
			rng.seed = p * 31 + conf[2]
			var a_caso: bool = p % 4 == 3
			var passi := 0
			while not m.finita() and passi < 30000:
				passi += 1
				var az := m.azioni()
				if az.is_empty():
					print("ERRORE nessuna azione: ", m.S["attesa"])
					errori += 1
					break
				var i := IA.scegli(m)
				if a_caso and rng.randf() < 0.5:
					i = rng.randi() % az.size()
					if az[i]["a"].get("k", "") != "fine" and rng.randf() < 0.3:
						i = az.size() - 1
				if passi % 211 == 0:
					m = Motore.da_json(m.in_json())
				if not m.fai(i):
					print("ERRORE azione rifiutata: ", i, " ", m.S["attesa"]["tipo"])
					errori += 1
					break
			if not m.finita():
				print("ERRORE partita non finita: %s %s giocatori=%d p=%d passi=%d round=%d attesa=%s" % [conf[0], conf[1], conf[2], p, passi, m.S["round"], m.S["attesa"]["tipo"] if m.S["attesa"] != null else "nulla"])
				errori += 1
				continue
			for G in m.S["G"]:
				for k in ["arg", "mat", "cibo", "gemme", "det", "forti", "pop", "aut", "fortuna"]:
					if G[k] < 0 or (k == "pop" and G[k] > G["popmax"]):
						print("ERRORE valore fuori scala: %s=%d (%s, p=%d, %s)" % [k, G[k], conf[0], p, G["fazione"]])
						errori += 1
			if m.var_coop() and m.S["coop"]["pr"] < 0:
				print("ERRORE PR negativi")
				errori += 1
			if not a_caso:
				for c in m.S["punti"]:
					var chiave := "%s %s" % [conf[0], "solo" if conf[1] == "solitario" else "%dg" % conf[2]]
					somma[chiave] = somma.get(chiave, 0) + c["pv"]
					conta[chiave] = conta.get(chiave, 0) + 1
				if conf[1] == "solitario" or conf[0] == "coop":
					var k2 := "%s %s" % [conf[0], conf[1]]
					if not esiti.has(k2):
						esiti[k2] = [0, 0]
					esiti[k2][1] += 1
					if m.S["attesa"]["vinta"]:
						esiti[k2][0] += 1
	var chiavi := somma.keys()
	chiavi.sort()
	for k in chiavi:
		print("%s: media %.1f PV (%d)" % [k, float(somma[k]) / conta[k], conta[k]])
	for k in esiti:
		print("vittorie %s: %d su %d" % [k, esiti[k][0], esiti[k][1]])
	print("ERRORI: %d" % errori)
	quit(1 if errori > 0 else 0)
