extends SceneTree
## Partite automatiche: controlla che il motore arrivi sempre in fondo, con l'IA e con scelte a caso.
## Uso: godot --headless --path . -s tests/sim.gd -- [partite]

func _init() -> void:
	var n := 20
	var arg := OS.get_cmdline_user_args()
	if arg.size() > 0:
		n = int(arg[0])
	var errori := 0
	var fz: Array = Dati.FAZIONI.keys()
	var somma := {}
	var conta := {}
	var vinte := 0
	var solitari := 0
	for conf in [["solitario", 1], ["locale", 2], ["locale", 3], ["locale", 4]]:
		for p in n:
			var gioc := []
			for k in conf[1]:
				gioc.append({"nome": "G%d" % (k + 1), "fazione": fz[(p + k * 5) % fz.size()], "ia": true})
			var m := Motore.nuova({"modo": conf[0], "giocatori": gioc, "epica": p % 3 == 2, "seme": 100 + p * 13 + conf[1], "difficolta": ["normale", "difficile", "incubo"][p % 3]})
			var rng := RandomNumberGenerator.new()
			rng.seed = p * 31 + conf[1]
			var a_caso: bool = p % 4 == 3
			var passi := 0
			while not m.finita() and passi < 20000:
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
				print("ERRORE partita non finita: %s giocatori=%d p=%d passi=%d round=%d attesa=%s" % [conf[0], conf[1], p, passi, m.S["round"], m.S["attesa"]["tipo"] if m.S["attesa"] != null else "nulla"])
				errori += 1
				continue
			for G in m.S["G"]:
				for k in ["arg", "mat", "cibo", "gemme", "det", "forti", "pop", "aut", "fortuna"]:
					if G[k] < 0 or (k == "pop" and G[k] > 6):
						print("ERRORE valore fuori scala: %s=%d (%s, p=%d, %s)" % [k, G[k], conf[0], p, G["fazione"]])
						errori += 1
			if not a_caso:
				for c in m.S["punti"]:
					var f: String = m.S["G"][c["g"]]["fazione"]
					var chiave := "%s %s" % ["epica" if m.S["epica"] else "normale", f]
					somma[chiave] = somma.get(chiave, 0) + c["pv"]
					conta[chiave] = conta.get(chiave, 0) + 1
				if conf[0] == "solitario":
					solitari += 1
					if m.S["attesa"]["vinta"]:
						vinte += 1
	var chiavi := somma.keys()
	chiavi.sort()
	for k in chiavi:
		print("%s: media %.1f PV (%d)" % [k, float(somma[k]) / conta[k], conta[k]])
	print("solitari vinti dall'IA: %d su %d" % [vinte, solitari])
	print("ERRORI: %d" % errori)
	quit(1 if errori > 0 else 0)
