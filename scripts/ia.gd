class_name IA
extends RefCounted
## Giocatore artificiale: sceglie una delle opzioni offerte dal motore, come farebbe un giocatore prudente.
## Ragiona sugli stessi dati che vede un umano (Eventi Previsti compresi) e non bara.

static func scegli(m: Motore) -> int:
	var at: Dictionary = m.S["attesa"]
	var op: Array = at["op"]
	if op.size() <= 1:
		return 0
	var g: int = at["g"]
	var G: Dictionary = m.S["G"][g]
	match at["tipo"]:
		"bozza":
			return _migliore(op, func(o): return _valore_carta(m, g, m.S["attesa"]["p"]["pila"][o["a"]["i"]]))
		"bozza_solo":
			return _migliore(op, func(o): return -_valore_carta(m, g, G["mano"][o["a"]["i"]]))
		"entroterra":
			return _migliore(op, func(o): return -_valore_carta(m, g, G["entro"][o["a"]["i"]]))
		"costruisci":
			return _costruzione(m, g, op)
		"azioni":
			return _azioni(m, g, op)
		"postura":
			return _postura(m, g, op)
		"campagne":
			return _campagne(m, g, op)
		"tiro":
			var p: Dictionary = at["p"]
			if p.has("serve") and G["det"] > 0 and p["det"] < 2:
				return _trova(op, "det")
			if G["det"] > 2 and p["det"] < 1:
				return _trova(op, "det")
			return 0
		"difesa":
			var p: Dictionary = at["p"]
			var manca: int = p["min"] - p["dif"]
			var i := _trova(op, "forte")
			if i >= 0:
				return i
			if manca >= 2:
				i = _trova(op, "unita")
				if i >= 0:
					return i
			return op.size() - 1
		"danni":
			for r in ["arg", "mat", "cibo"]:
				var scelta := -1
				for i in op.size():
					if op[i]["a"].get("r", "") == r and op[i]["a"]["v"] <= at["p"]["n"] + 1:
						scelta = i
				if scelta >= 0:
					return scelta
			for r in ["arg", "mat", "cibo", "gemme", "pop"]:
				for i in op.size():
					if op[i]["a"].get("r", "") == r:
						return i
			return 0
		"rotta":
			for r in ["forte", "vista", "oro"]:
				for i in op.size():
					if op[i]["a"]["r"] == r:
						return i
			return op.size() - 1
		"festa":
			return 0 if G["pop"] >= 5 else 1
		"decreto":
			return 0 if G["pop"] < 5 else op.size() - 1
		"premio":
			return 2 if G["pop"] <= 3 else 0
		"consigliere":
			return m._caso(op.size())
		"bottino":
			return 0
		"bottino_coop":
			return 1 if op.size() > 1 and G["pop"] >= 4 else 0
		"scegli_unita":
			return _scegli_unita(m, g, at["p"], op)
		"therosid":
			return 0 if m.unita(g) < 2 else 1
		"premi":
			return _premi(m, op)
		"vendi_premi":
			return op.size() - 1
		"riordina":
			return _riordina(m, op)
		"kassim":
			return op.size() - 1
		"prod_scelta":
			return 0
		"tributo":
			return 0 if G["gemme"] < 3 and m.S["round"] >= 4 else 1
		"carovana":
			var i := -1
			for j in op.size():
				if op[j]["a"]["k"] == "affare":
					i = j
			if i >= 0:
				return i
			return _trova(op, "domanda") if _trova(op, "domanda") >= 0 else op.size() - 1
		"assegna":
			return _migliore(op, func(o): return m.unita(o["a"]["g"]) * 10 + m.S["G"][o["a"]["g"]]["det"])
		"bersaglio_balista", "potenzia", "dono_gemma":
			return 0
		"dono_risorsa":
			return _migliore(op, func(o): return -m.S["G"][o["a"]["g"]]["arg"])
		"alleanza_scelta":
			return 1 if op.size() > 1 and m.S["sparse"] > 0 else 0
		"integrita":
			return 0
		"accetta":
			return 0 if m._ia_accetta(g, at["p"]) else 1
		"negozia":
			return op.size() - 1
		"scarta_carte":
			return _migliore(op, func(o): return -_valore_carta(m, g, G[o["a"]["da"]][o["a"]["i"]]))
		"caserma_f":
			return 0 if G["pop"] >= 4 else 1
		"pirro":
			return 0
	return 0

static func _premi(m: Motore, op: Array) -> int:
	## Ricompense dei Serpens: le preferite, finché i Punti Prosperità bastano.
	for id in ["acciaio", "tattiche", "volume2", "fertili", "rinforzi", "decreto", "campi", "tesoro"]:
		for i in op.size():
			if op[i]["a"]["id"] == id:
				return i
	return op.size() - 1

static func _riordina(m: Motore, op: Array) -> int:
	## Decreto del Sovrano: prima gli Eventi favorevoli, le Invasioni il più tardi possibile.
	return _migliore(op, func(o):
		var E: Dictionary = Dati.ev(m.S["eventi"][o["a"]["r"] - 1]["id"])
		return -5.0 if E["tipo"] == "inv" else (1.0 if E["tipo"] == "prod" else 0.0))

static func _trova(op: Array, k: String) -> int:
	for i in op.size():
		if op[i]["a"].get("k", "") == k:
			return i
	return -1

static func _migliore(op: Array, f: Callable) -> int:
	var best := 0
	var bv := -1e9
	for i in op.size():
		var v: float = f.call(op[i])
		if v > bv:
			bv = v
			best = i
	return best

static func _bisogni(m: Motore, g: int) -> Dictionary:
	## Per ogni icona: quanto è urgente costruirla. Conta di più la Provincia più vicina al prossimo livello.
	var G: Dictionary = m.S["G"][g]
	var ho := {}
	for da in ["terr", "coda"]:
		for x in G[da]:
			var ic: String = Dati.LATI[x["l"]].get("ic", "")
			ho[ic] = ho.get(ic, 0) + 1
	var b := {}
	for p in Dati.PROV:
		if G["prov"][p] >= 5:
			continue
		var R: Dictionary = Dati.REQUISITI[p][G["prov"][p]]
		if R.get("epica", false) and not m.S["epica"]:
			continue
		if R.has("unita") and m.unita(g) + _in_coda(G, "un") < R["unita"]:
			b["unita"] = 3.0
		var manca := 0
		for ic in R["scarta"]:
			manca += max(0, R["scarta"][ic] - ho.get(ic, 0))
		for ic in R["scarta"]:
			var m1: int = R["scarta"][ic] - ho.get(ic, 0)
			if m1 > 0:
				var v: float = 6.0 - manca + Dati.PV_PROV[p][G["prov"][p] + 1] * 0.1
				if R.has("con"):
					v -= 1.0
				b[ic] = max(b.get(ic, 0.0), v)
	return b

static func _valore_lato(m: Motore, g: int, l: String, b: Dictionary) -> float:
	if l == "":
		return -5.0
	var L: Dictionary = Dati.LATI[l]
	var G: Dictionary = m.S["G"][g]
	var v := 0.0
	if L["k"] == "un":
		var voglio: int = 2 + (1 if m.S["solo"] else 0)
		v = 2.6 + L.get("dif", 0) * 0.4 if m.unita(g) + _in_coda(G, "un") < voglio else 0.6
		v = max(v, b.get("unita", 0.0))
	elif L.get("pro", false):
		v = 4.2
	elif L.get("chiave", false):
		v = 2.5
	else:
		var ic: String = L.get("ic", "")
		v = b.get(ic, 0.4)
		if ic == "jolly":
			v = 3.5
	return v - L["t"] * 0.15

static func _in_coda(G: Dictionary, k: String) -> int:
	var n := 0
	for x in G["coda"]:
		if Dati.LATI[x["l"]]["k"] == k:
			n += 1
	return n

static func _valore_carta(m: Motore, g: int, c: int) -> float:
	var b := _bisogni(m, g)
	var l := Dati.lati_carta(c)
	return max(_valore_lato(m, g, l[0], b), _valore_lato(m, g, l[1], b))

static func _costruzione(m: Motore, g: int, op: Array) -> int:
	var G: Dictionary = m.S["G"][g]
	var i := _trova(op, "migliora")
	if i >= 0:
		return i
	var b := _bisogni(m, g)
	var best := -1
	var bv := 1.0
	for j in op.size():
		var a: Dictionary = op[j]["a"]
		match a.get("k", ""):
			"costruisci":
				var v := _valore_lato(m, g, a["l"], b)
				if a["extra"]:
					v -= 2.6 if G["pop"] >= 5 and G["mat"] >= 4 else 9.0
				if v > bv:
					bv = v
					best = j
			"servi":
				if G["pop"] >= 5 and bv < 2.0:
					best = j
					bv = 2.0
			"mercato":
				if bv < 1.5:
					best = j
					bv = 1.5
			"scarbrik", "madred", "silvicoltura":
				if bv < 1.4:
					best = j
					bv = 1.4
			"atto":
				if a["x"] != "s" and bv < 1.3:
					best = j
					bv = 1.3
	if best >= 0:
		return best
	return op.size() - 1

static func _invasione_in_vista(m: Motore, g: int) -> bool:
	var id := m.evento_visibile(g, m.S["round"])
	return id != "" and Dati.ev(id)["tipo"] == "inv"

static func _azioni(m: Motore, g: int, op: Array) -> int:
	var G: Dictionary = m.S["G"][g]
	var i := _trova(op, "migliora")
	if i >= 0:
		return i
	i = _trova(op, "converti")
	if i >= 0:
		return i
	var riserva := 4 if m.S["round"] < m.S["ultimo"] else 0
	var best := -1
	var bv := 0.0
	for j in op.size():
		var a: Dictionary = op[j]["a"]
		var v := 0.0
		match a.get("k", ""):
			"conoscenza":
				var K: Dictionary = Dati.CONOSCENZE[a["id"]]
				if G["arg"] - K["c"] * 2 >= riserva:
					v = 3.0 + K["l"]
					var stessi := 0
					for c in G["con"]:
						if Dati.CONOSCENZE[c]["p"] == K["p"]:
							stessi += 1
					if stessi < 2 and G["prov"][K["p"]] == 2:
						v += 2.5
					if a["id"] in ["assedio", "torri", "tiro_dif", "milizia", "forti"]:
						v += 1.0
			"fortifica":
				var noto: bool = m.evento_visibile(g, m.S["round"]) != ""
				if _invasione_in_vista(m, g) or (not noto and (G["mat"] >= 3 or G["forti"] < 2)):
					v = 2.8 if m.minaccia(g) + 2 > m.difesa_fissa(g) + G["forti"] * 2 else 0.0
			"sfama":
				v = 3.5 if G["pop"] <= 4 else 2.1
			"accelera":
				if (a["tipo"] == "ed" and G["mat"] >= 3) or (a["tipo"] == "un" and G["cibo"] >= 3):
					v = 2.0
			"carovana":
				if a["mat"] < 0:
					v = 3.0
				elif G["mat"] - a["mat"] + G["cibo"] - (4 - a["mat"]) >= 2:
					v = 2.4 + (4 - a["mat"]) * 0.1
			"deposito", "favore", "grendil", "malveren", "mallor", "maximilian", "banchetto", "silvana", "servi", "abigail":
				v = 2.6 if not (a["k"] == "servi" and G["pop"] < 5) else 0.0
			"mercato":
				v = 1.5
			"silvicoltura":
				v = 1.2 if G["aut"] >= 4 else 0.0
			"reclute":
				v = 2.0 if G["pop"] >= 5 else 0.0
			"mercenari":
				if m.S["fronte"]["pos"] >= 7 and a["n"] == 2:
					v = 4.0
				elif m.S["fronte"]["pos"] >= 9:
					v = 3.0
			"coscrizione":
				if m.S["fronte"]["pos"] >= 11 and G["pop"] >= 4:
					v = 3.0
			"al_tok":
				v = 2.7
			"al_req":
				v = 3.2 if m.S["coop"]["pr"] >= 4 else 0.0
			"al_ricostruisci":
				v = 5.0
			"al_balista":
				v = 3.4
			"al_su":
				v = 3.0 if m.S["coop"]["pr"] >= 7 else 0.0
				if a["x"] == "rocca" and m.corsia(a["l"])["rocca"] <= 2:
					v = 4.2
			"al_gemma":
				v = 1.6 if G["gemme"] >= 3 else 0.0
			"esaltati":
				v = 2.9 if G["pop"] >= 5 else 0.0
			"mercato_gemme":
				v = 3.6
			"scarta_tipo":
				v = 0.5
			"merci":
				if G["arg"] >= 12 and a["r"] == "mat" and G["mat"] < 2:
					v = 1.0
				elif G["arg"] >= 12 and a["r"] == "cibo" and G["cibo"] < 2 and G["pop"] < 6:
					v = 1.1
		if v > bv:
			bv = v
			best = j
	if best >= 0:
		return best
	return op.size() - 1

static func _postura(m: Motore, g: int, op: Array) -> int:
	var G: Dictionary = m.S["G"][g]
	var inv := _invasione_in_vista(m, g)
	var noto := m.evento_visibile(g, m.S["round"]) != ""
	var scoperto: int = m.minaccia(g) + (3 if inv else 0) - m.difesa_fissa(g) - G["forti"] * 2
	var s := "lavoro"
	if inv and scoperto > 1:
		s = "difesa"
	elif m.var_coop() and m.unita(g) >= 2 and not inv:
		for l in m.corsie_usate():
			if m.corsia(l)["sar"] >= 1:
				s = "attacco"
	elif not noto and scoperto > 3 and m._caso(4) > 0:
		s = "difesa"
	elif m.unita(g) >= 2 and not inv:
		var bersagli: bool = (G["con"].has("assedio") and not m.S["minacce"].is_empty()) or (m.S["solo"] and m.S["fronte"]["pos"] >= 4)
		if m.var_coop():
			for l in m.corsie_usate():
				if m.corsia(l)["sar"] >= 2:
					bersagli = true
		if bersagli or (not m.S["solo"] and m.unita(g) >= 4 and m._caso(3) == 0):
			s = "attacco"
	if s == "lavoro":
		var dove := "ris"
		if G["cibo"] < 2:
			dove = "agr"
		elif G["arg"] < 6 or G["mano"].size() + G["entro"].size() < 2:
			dove = "cit"
		for i in op.size():
			if op[i]["a"]["s"] == "lavoro" and op[i]["a"]["dove"] == dove:
				return i
	for i in op.size():
		if op[i]["a"]["s"] == s:
			return i
	return 0

static func _campagne(m: Motore, g: int, op: Array) -> int:
	for k in ["carta", "predoni", "fronte", "fronte_coop", "entro"]:
		var i := _trova(op, k)
		if i >= 0:
			return i
	return op.size() - 1

const VAL_DADO := {"grigio": 1.33, "verde": 1.33, "blu": 2.0, "rosso": 2.33}

static func _scegli_unita(m: Motore, g: int, p: Dictionary, op: Array) -> int:
	## Difesa della Fortezza: se i dadi del Muro valgono più delle Unità, usa il Muro.
	var im := -1
	for i in op.size():
		if op[i]["a"].get("muro", false):
			im = i
	if im < 0:
		return 0
	var G: Dictionary = m.S["G"][g]
	var tot := 0.0
	for i in m._migliori(g, 2, true):
		tot += VAL_DADO[m._dado_unita(g, G["eser"][i]["l"], true)]
	tot += (2 - min(2, G["eser"].size())) * VAL_DADO["grigio"]
	var dm: String = Dati.MURO["dado"][p["muro"]]
	return im if VAL_DADO[dm] * 2 > tot else 0
