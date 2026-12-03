extends SceneTree
## Ogni mossa di ogni decisione deve essere raggiungibile giocando sul tavolo:
## da una zona, da una carta o segnalino in mano, da un pulsante o dalle carte da scegliere.
func _init() -> void:
	var conf := [
		{"modo": "locale", "seme": 7, "giocatori": [{"nome": "A", "fazione": "apex", "ia": true}, {"nome": "B", "fazione": "gnorvic", "ia": true}, {"nome": "C", "fazione": "lorian", "ia": true}]},
		{"modo": "solitario", "seme": 3, "difficolta": "normale", "giocatori": [{"nome": "Tu", "fazione": "kihleed", "ia": true}]},
		{"modo": "locale", "variante": "coop", "seme": 5, "difficolta": "difficile", "giocatori": [{"nome": "A", "fazione": "ender", "ia": true}, {"nome": "B", "fazione": "lorian", "ia": true}, {"nome": "C", "fazione": "emberfall", "ia": true}]},
		{"modo": "locale", "variante": "eg", "seme": 9, "giocatori": [{"nome": "A", "fazione": "gnorvic", "ia": true}, {"nome": "B", "fazione": "apex", "ia": true}]},
	]
	var errori := 0
	var tipi := {}
	var zone_mancanti := {}
	for semi in 4:
		for c in conf:
			var cc: Dictionary = c.duplicate(true)
			cc["seme"] = c["seme"] + semi * 101
			var m := Motore.nuova(cc)
			var passi := 0
			while not m.finita() and passi < 40000:
				var at = m.S["attesa"]
				var mp := Interazione.mappa(m, at)
				var visti := {}
				for z in mp["zone"]:
					for i in mp["zone"][z]: visti[i] = true
				for x in mp["mano"]:
					for i in x["ops"]: visti[i] = true
					for b in x["bersagli"]:
						for i in x["bersagli"][b]: if not x["ops"].has(i): errori += 1
				for i in mp["pulsanti"] + mp["scelta"]: visti[i] = true
				for i in at["op"].size():
					if not visti.has(i):
						errori += 1
						if errori < 15: print("irraggiungibile: ", at["tipo"], " ", at["op"][i]["t"])
				tipi[at["tipo"]] = tipi.get(at["tipo"], 0) + 1
				m.fai(IA.scegli(m))
				passi += 1
	print("tipi di decisione: ", tipi)
	print("errori: ", errori)
	quit()
