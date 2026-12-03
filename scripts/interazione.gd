class_name Interazione
## Gioco sul tavolo: per la decisione corrente, dice quali elementi del tavolo si possono toccare,
## quali carte o segnalini si trascinano e dove, e quali scelte restano come pulsanti o come carte da scegliere.

const SUGGERIMENTI := {
	"costruisci": "Trascina un'Impresa dalla mano sulla Coda per costruirla. Per una Costruzione Extra puoi anche portare un cittadino sulla Coda. Tocca ciò che è illuminato per le altre mosse.",
	"azioni": "Tocca ciò che è illuminato: Province, Popolazione, Coda, Carovana, Tesoro. Trascina una Conoscenza sulla sua Provincia.",
	"postura": "Trascina la torre: su una Provincia illuminata per il Lavoro, sull'Esercito per la Difesa, sul tabellone degli Eventi per l'Attacco. Oppure trascina un segnalino.",
	"difesa": "Aggiungi Difesa: tocca un'Unità dell'Esercito, o la carta Esercito per usare una Fortificazione.",
	"danni": "Paga i Danni toccando le risorse o le carte illuminate.",
	"accelera": "Tocca l'Impresa della Coda da far avanzare.",
	"entroterra": "Tocca l'Impresa dell'Entroterra da scartare.",
	"scarta_carte": "Tocca le Imprese da scartare.",
	"campagne": "Tocca il bersaglio della Campagna.",
	"scegli_unita": "Tocca le Unità che tirano i dadi.",
	"tiro": "Tocca la Determinazione per aggiungerla al tiro, poi tira i dadi.",
	"bersaglio_balista": "Tocca la corsia colpita dalla Balista.",
}

static func mappa(m, at: Dictionary) -> Dictionary:
	## Risultato: zone {ancora: [opzioni]}, mano [{img, titolo, drop, bersagli {ancora: [opzioni]}, ops}],
	## pulsanti [opzioni], scelta [opzioni] (da presentare come carte al centro del tavolo).
	var g: int = at["g"]
	var pre := "g%d/" % g
	var G: Dictionary = m.S["G"][g]
	var r := {"zone": {}, "mano": [], "pulsanti": [], "scelta": [], "sorgenti": []}
	var carte := {}
	var posture := {}
	var tipo: String = at["tipo"]
	var gestiti := ["costruisci", "azioni", "postura", "accelera", "difesa", "danni", "entroterra", "scarta_carte", "campagne", "scegli_unita", "tiro", "bersaglio_balista"]
	var torre := {"drop": "torre", "bersagli": {}, "ops": []}
	# la Costruzione Extra si paga con un cittadino: lo si porta sulla Coda, o lo si tocca
	var cittadino := {"drop": "pop", "bersagli": {pre + "coda": []}, "ops": []}
	if not gestiti.has(tipo):
		r["scelta"] = range(at["op"].size())
		return r
	for i in at["op"].size():
		var a: Dictionary = at["op"][i]["a"]
		var k: String = a.get("k", "")
		var z := ""
		match tipo:
			"costruisci", "azioni":
				match k:
					"costruisci":
						var c: int = G[a["da"]][a["i"]]
						var chiave := "%s%d" % [a["da"], a["i"]]
						if not carte.has(chiave):
							carte[chiave] = {"img": Dati.img_carta(c), "titolo": m._nome_carta(c), "drop": "impresa", "bersagli": {pre + "coda": []}, "ops": [], "da": a["da"]}
						carte[chiave]["bersagli"][pre + "coda"].append(i)
						carte[chiave]["ops"].append(i)
						if a.get("extra", false):
							cittadino["bersagli"][pre + "coda"].append(i)
							cittadino["ops"].append(i)
							r["zone"].get_or_add(pre + "pop", []).append(i)
						continue
					"conoscenza":
						var K: Dictionary = Dati.CONOSCENZE[a["id"]]
						r["mano"].append({"img": "t/t%02d" % K["t"], "titolo": K["n"], "drop": "conoscenza", "bersagli": {pre + "prov/" + K["p"]: [i]}, "ops": [i], "tessera": true})
						continue
					"migliora", "al_tok": z = pre + "prov/" + a["p"]
					"fortifica": z = pre + "prov/mil"
					"sfama": z = pre + "pop"
					"accelera": z = pre + "coda"
					"carovana": z = pre + "car"
					"merci": z = pre + "oro"
					"jolly", "al_gemma": z = pre + "gemme"
					"mercenari", "coscrizione": z = "fronte"
					"fronte_compra", "fronte_ciclo": z = "fronte/entro/%d" % a["i"]
					"al_req", "al_ciclo": z = "req/%d" % a["i"]
					"al_ricostruisci", "al_balista", "al_su": z = "corsia/%d" % a["l"]
			"postura":
				var s: String = a.get("s", "")
				if s == "lavoro" and a["dove"] in ["agr", "cit", "ris"]:
					z = pre + "prov/" + a["dove"]
					torre["bersagli"][z] = [i]
					torre["ops"].append(i)
					posture.get_or_add("lavoro", {"img": "t/t66", "titolo": "Lavoro", "drop": "postura", "bersagli": {}, "ops": [], "gettone": true})
					posture["lavoro"]["bersagli"][z] = [i]
					posture["lavoro"]["ops"].append(i)
				elif s == "difesa" or s == "attacco":
					z = pre + "torre"
					var dove: String = pre + "esercito" if s == "difesa" else "tabellone"
					torre["bersagli"][dove] = [i]
					torre["ops"].append(i)
					posture[s] = {"img": "t/t64" if s == "difesa" else "t/t65", "titolo": "Difesa" if s == "difesa" else "Attacco", "drop": "postura", "bersagli": {z: [i]}, "ops": [i], "gettone": true}
			"accelera":
				if a["i"] >= 0:
					z = pre + "coda/%d" % a["i"]
			"difesa":
				if k == "unita":
					z = pre + "eser/%d" % a["i"]
				elif k == "forte":
					z = pre + "prov/mil"
			"danni":
				if k == "r":
					z = pre + {"arg": "oro", "mat": "mat", "cibo": "cibo", "pop": "pop", "gemme": "gemme"}.get(a["r"], "oro")
				elif k == "c":
					z = pre + "%s/%d" % [a["da"], a["i"]]
			"entroterra":
				z = pre + "entro/%d" % a["i"]
			"scarta_carte":
				if a["da"] == "entro":
					z = pre + "entro/%d" % a["i"]
				else:
					var c: int = G["mano"][a["i"]]
					r["mano"].append({"img": Dati.img_carta(c), "titolo": m._nome_carta(c), "drop": "", "bersagli": {}, "ops": [i]})
					continue
			"scegli_unita":
				if a.has("i") and a["i"] >= 0:
					z = pre + "eser/%d" % a["i"]
			"campagne":
				match k:
					"carta": z = "minaccia/" + a["id"]
					"fronte": z = "fronte"
					"fronte_coop": z = "corsia/%d" % a["l"]
					"entro": z = "g%d/entroterra" % a["j"]
			"tiro":
				if k == "det":
					z = pre + "det"
			"bersaglio_balista":
				z = "corsia/%d" % a["l"]
		if z != "":
			r["zone"].get_or_add(z, []).append(i)
		else:
			r["pulsanti"].append(i)
	for c in carte.values():
		r["mano"].append(c)
	if not torre["ops"].is_empty():
		r["sorgenti"].append({"k": pre + "torre", "dati": torre})
	if not cittadino["ops"].is_empty():
		r["sorgenti"].append({"k": pre + "pop", "dati": cittadino})
	for s in ["lavoro", "difesa", "attacco"]:
		if posture.has(s):
			r["mano"].append(posture[s])
	# le Imprese della mano che non si possono costruire restano visibili, ferme
	if tipo in ["costruisci", "azioni", "postura"]:
		for i in G["mano"].size():
			if not carte.has("mano%d" % i):
				r["mano"].append({"img": Dati.img_carta(G["mano"][i]), "titolo": m._nome_carta(G["mano"][i]), "drop": "", "bersagli": {}, "ops": [], "ferma": true})
	return r

static func filtra(r: Dictionary, solo: int) -> Dictionary:
	## Tiene soltanto l'opzione indicata (la mossa guidata della partita guidata).
	var f := {"zone": {}, "mano": [], "pulsanti": [], "scelta": [], "sorgenti": []}
	for x in r.get("sorgenti", []):
		if x["dati"]["ops"].has(solo):
			var y: Dictionary = x.duplicate(true)
			y["dati"]["ops"] = [solo]
			for b in y["dati"]["bersagli"].keys():
				if not y["dati"]["bersagli"][b].has(solo):
					y["dati"]["bersagli"].erase(b)
			f["sorgenti"].append(y)
	for z in r["zone"]:
		if r["zone"][z].has(solo):
			f["zone"][z] = [solo]
	for x in r["mano"]:
		if x["ops"].has(solo):
			var y: Dictionary = x.duplicate(true)
			y["ops"] = [solo]
			for b in y["bersagli"].keys():
				if not y["bersagli"][b].has(solo):
					y["bersagli"].erase(b)
				else:
					y["bersagli"][b] = [solo]
			f["mano"].append(y)
		elif x.get("ferma", false) or not x["ops"].is_empty():
			var y: Dictionary = x.duplicate(true)
			y["ops"] = []
			y["bersagli"] = {}
			y["ferma"] = true
			f["mano"].append(y)
	if r["pulsanti"].has(solo):
		f["pulsanti"] = [solo]
	if r["scelta"].has(solo):
		f["scelta"] = r["scelta"]
	return f
