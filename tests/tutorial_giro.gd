extends SceneTree
## Elenca le decisioni della partita del tutorial (seme fisso), scegliendo con l'IA o con il copione.
## Uso: godot --headless --path . -s tests/tutorial_giro.gd -- [seme] [anni]

func _init() -> void:
	var arg := OS.get_cmdline_user_args()
	var seme := int(arg[0]) if arg.size() > 0 else 2026
	var anni := int(arg[1]) if arg.size() > 1 else 3
	var m := Motore.nuova(Tutorial.cfg(seme))
	var visti := 0
	print("Missione: ", Dati.MISSIONI[m.S["G"][0]["missione"]]["n"], " - ", Dati.MISSIONI[m.S["G"][0]["missione"]]["d"], " dote ", Dati.MISSIONI[m.S["G"][0]["missione"]]["dote"])
	var ev := []
	for e in m.S["eventi"]:
		ev.append(Dati.ev(e["id"])["n"])
	print("Eventi: ", ev)
	var passo := 0
	while not m.finita() and m.S["round"] <= anni:
		var at: Dictionary = m.S["attesa"]
		var log: Array = m.S["log"]
		for k in range(visti, log.size()):
			print("    | ", log[k])
		visti = log.size()
		var i := -1
		if not m.S["G"][at["g"]]["ia"]:
			var c := Tutorial.passo_copione(passo, m)
			var tipo_ok: bool = c.is_empty() or c.get("tipo", "") == at["tipo"]
			if not c.is_empty() and tipo_ok and c.get("indice", -1) >= 0:
				i = c["indice"]
			var G: Dictionary = m.S["G"][0]
			var nm := func(arr): return ", ".join(arr.map(func(x): return Dati.LATI[x["l"]]["n"] + ("@%d" % x["pos"] if x.has("pos") else "")))
			var carte := func(arr): return ", ".join(arr.map(func(c): return m._nome_carta(c)))
			print("\n   [stato] %s Mat %d Cibo %d Gemme %d Pop %d Forti %d Det %d | prov %s | con %s | mano %s | entro %s | coda %s | terr %s | eser %s | fronte %d entroF %s | minaccia %d difesa %d | PV %d" % [Dati.oro(G["arg"]), G["mat"], G["cibo"], G["gemme"], G["pop"], G["forti"], G["det"], G["prov"], G["con"], carte.call(G["mano"]), carte.call(G["entro"]), nm.call(G["coda"]), nm.call(G["terr"]), nm.call(G["eser"]), m.S["fronte"]["pos"], carte.call(m.S["fronte"]["entro"]), m.minaccia(0), m.difesa_fissa(0), m.punteggio(0)["Totale"]])
			print("\n#%d Anno %d fase %s tipo %s%s  titolo: %s" % [passo, m.S["round"], m.S["fase"], at["tipo"], "" if tipo_ok else " (COPIONE DISALLINEATO: atteso %s)" % c.get("tipo", ""), at["titolo"]])
			for k in at["op"].size():
				print("   %s%d. %s   %s" % ["*" if k == i else " ", k, at["op"][k]["t"], JSON.stringify(at["op"][k]["a"])])
			passo += 1
		if i < 0:
			i = IA.scegli(m)
		m.fai(i)
		if m.S["log"].size() < visti:
			visti = 0
	quit()
