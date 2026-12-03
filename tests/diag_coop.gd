extends SceneTree
func _init():
	var fz: Array = Dati.FAZIONI.keys()
	for p in 8:
		var gioc := []
		for k in 3:
			gioc.append({"nome": "G%d" % k, "fazione": fz[(p + k * 5) % fz.size()], "ia": true})
		var m := Motore.nuova({"modo": "locale", "variante": "coop", "giocatori": gioc, "seme": 50 + p, "difficolta": ["normale", "difficile"][p % 2]})
		var n := 0
		var usi := {}
		while not m.finita() and n < 30000:
			var at = m.S["attesa"]
			var i := IA.scegli(m)
			var a: Dictionary = at["op"][i]["a"]
			if a.has("k") and str(a["k"]).begins_with("al_"):
				usi[a["k"]] = usi.get(a["k"], 0) + 1
			m.fai(i)
			n += 1
		var cs := []
		for c in m.S["coop"]["corsie"]:
			cs.append("%d/%d s%d c%d" % [c["muro"], c["rocca"], c["sar"], c["cat"]])
		print(p, " round ", m.S["round"], " sconfitta ", m.S["sconfitta"], " pr ", m.S["coop"]["pr"], " ", cs, " ", usi, " ", m.S["attesa"].get("esito", {}).get("n", ""))
	quit()
