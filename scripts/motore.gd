class_name Motore
extends RefCounted
## Le regole di The Gilded Realms: gioco base, Emerald Glades, cooperativo Allied Stronghold e solitario con la Saga.
## Lo stato S è un dizionario che si salva in JSON. Il motore avanza da solo finché serve una decisione:
## allora S["attesa"] = {g, tipo, titolo, op:[{t, a, img}]} e si riparte con fai(indice dell'opzione).
## Interfaccia, IA, telefoni e rete usano tutti questa stessa lista di opzioni.

var S := {}

# ================================================================ creazione e salvataggio

static func nuova(cfg: Dictionary) -> Motore:
	var m := Motore.new()
	m._crea(cfg)
	return m

static func da_json(j: String) -> Motore:
	var d = JSON.parse_string(j)
	if not (d is Dictionary):
		return null
	var m := Motore.new()
	m.S = _interi(d)
	return m

func in_json() -> String:
	return JSON.stringify(S)

static func _interi(v):
	## Il JSON restituisce tutti i numeri come decimali: qui tornano interi.
	if v is float and v == floor(v):
		return int(v)
	if v is Array:
		for i in v.size():
			v[i] = _interi(v[i])
	elif v is Dictionary:
		for k in v.keys():
			v[k] = _interi(v[k])
	return v

func _caso(n: int) -> int:
	S["seme"] = (int(S["seme"]) * 1103515245 + 12345) & 0x7fffffff
	return (int(S["seme"]) >> 8) % max(n, 1)

func _mescola(a: Array) -> void:
	for i in range(a.size() - 1, 0, -1):
		var j := _caso(i + 1)
		var t = a[i]
		a[i] = a[j]
		a[j] = t

func _log(t: String) -> void:
	S["log"].append(t)
	if S["log"].size() > 80:
		S["log"].pop_front()

func var_eg() -> bool:
	return S["var"] == "eg"

func var_coop() -> bool:
	return S["var"] == "coop"

func _pesca_eventi(mazzo: String, n: int, fonte: Dictionary) -> Array:
	var l := []
	for id in fonte:
		var e: Dictionary = fonte[id]
		if e.get("m", "") == mazzo and (S["epica"] or not e.get("ep", false)):
			l.append(id)
	_mescola(l)
	return l.slice(0, n)

func _crea(cfg: Dictionary) -> void:
	var epica: bool = cfg.get("epica", false)
	var solo: bool = cfg.get("modo", "locale") == "solitario"
	var variante: String = cfg.get("variante", "base")
	S = {"cfg": cfg, "seme": int(cfg.get("seme", 1)) * 7919 + 13, "round": 0, "ultimo": 12 if epica else 9, "epica": epica, "solo": solo, "var": variante,
		"G": [], "mazzo": [], "scarti": [], "eventi": [], "minacce": [], "rotte": {}, "coda": [], "attesa": null, "log": [], "n": 0,
		"fase": "", "inv": {}, "tiri": [], "punti": [], "sconfitta": false, "sparse": 0, "opp": [], "forza": -2, "terremoto": false, "inv_era2": 0}
	for i in Dati.CARTE.size():
		if not Dati.CARTE[i][3]:
			for k in Dati.CARTE[i][2]:
				S["mazzo"].append(i)
	_mescola(S["mazzo"])
	for r in Dati.ROTTE:
		if not Dati.ROTTE[r].get("coop", false):
			S["rotte"][r] = 2
	_prepara_eventi()
	var missioni := range(Dati.MISSIONI.size())
	_mescola(missioni)
	var gi := 0
	for gc in cfg.get("giocatori", []):
		var f: String = gc.get("fazione", "apex")
		var mi: int = gc.get("missione", -1)
		if mi < 0:
			mi = Dati.MISSIONE_NOVIZI.get(f, missioni[gi]) if cfg.get("novizi", false) else missioni[gi]
		var g := {"nome": gc.get("nome", "Giocatore %d" % (gi + 1)), "fazione": f, "ia": gc.get("ia", false), "arg": 0, "mat": 0, "cibo": 0, "gemme": 0, "det": 0,
			"forti": 0, "pop": 6, "popmax": 6, "prov": {"inf": 0, "agr": 0, "cit": 0, "ris": 0, "mil": 0}, "con": [], "mano": [], "entro": [], "coda": [],
			"terr": [], "eser": [], "cons": [Dati.FAZIONI[f]["base"][0]], "missione": mi, "missione_fatta": false, "postura": "", "dove": "",
			"car": {"stato": "casa", "round": 0, "mat": 0, "cibo": 0, "dann": false, "skariff": false},
			"rotte": [], "visti": [], "campagne": 0, "max_campagne": 0, "extra": 0, "max_extra": 0, "gratis": 0, "usi": {}, "aut": 0, "fortuna": 0, "mercato": [],
			"ceria": 0, "silvana": {"mat": 0, "cibo": 0, "presa": false}, "sacco": false, "inv": {}, "esenti": [], "vinte": [], "esaltati": [],
			"premi": [], "rp_tok": {}, "cibo_car": 0, "tributo": false, "cultura": false, "forza": false}
		S["G"].append(g)
		gi += 1
	if solo:
		var tab: Dictionary = Dati.DIFFICOLTA_EG if var_eg() else Dati.DIFFICOLTA
		var dif: Dictionary = tab[cfg.get("difficolta", "normale")]
		var fm := range(Dati.FRONTE.size())
		_mescola(fm)
		var saga: Dictionary = cfg.get("saga", {})
		var pv_obiettivo: int = dif["pv"][1 if epica else 0]
		var pos: int = dif["fronte"]
		if not saga.is_empty():
			var tsaga: Dictionary = Dati.SAGA_PV_EG if var_eg() else Dati.SAGA_PV
			pv_obiettivo = tsaga[cfg.get("difficolta", "normale")][int(saga.get("n", 1)) - 1]
			if int(saga.get("n", 1)) > 1:
				pos = int(saga.get("fronte", pos))
		S["fronte"] = {"pos": pos, "mazzo": fm, "scarti": [], "entro": [], "ciclo": false, "pv": pv_obiettivo, "sfida": false, "ultima": -1}
		S["pp"] = dif["pp"] + int(saga.get("pp", 0))
		S["G"][0]["premi"] = saga.get("premi", []).duplicate()
	if var_coop():
		_crea_coop(cfg)
	S["mercato"] = Dati.MERCATO.keys()
	_mescola(S["mercato"])
	S["mercato_scarti"] = []
	for i in S["G"].size():
		var g: Dictionary = S["G"][i]
		var ms: Dictionary = Dati.MISSIONI[g["missione"]]
		g["coda"].append({"c": Dati.JOLLY, "l": "cav_serpens" if ms.get("cavaliere", false) else "artigiano", "pos": 4})
		if ms.get("cav_coda", false):
			g["coda"].append({"c": Dati.JOLLY, "l": "cav_serpens", "pos": 3})
		var dote: Dictionary = ms["dote"]
		_dai(i, dote, false)
		if dote.has("stenti"):
			g["pop"] -= dote["stenti"]
		if dote.has("con"):
			g["con"].append(dote["con"])
		if dote.has("rotta"):
			g["rotte"].append("forte")
			S["rotte"]["forte"] -= 1
		for p in ms["prov"]:
			g["prov"][p] = 1
			if p == "inf":
				g["cons"][0] = Dati.FAZIONI[g["fazione"]]["base"][1]
		if var_coop():
			g["rotte"].append("pr")
			for p in Dati.PROV_PR:
				g["rp_tok"][p] = "su"
	_log("Comincia la partita: %d Anni." % S["ultimo"])
	var passi := []
	if solo:
		if S["G"][0]["premi"].size() > 0 and int(cfg.get("saga", {}).get("n", 1)) > 1:
			passi.append({"f": "vendi_premi"})
		passi.append({"f": "premi"})
	for i in S["G"].size():
		if S["G"][i]["cons"][0] != Dati.FAZIONI[S["G"][i]["fazione"]]["base"][0]:
			passi.append({"f": "arrivo", "g": i, "c": Dati.FAZIONI[S["G"][i]["fazione"]]["base"][0], "inizio": true})
		passi.append({"f": "arrivo", "g": i, "c": S["G"][i]["cons"][0], "inizio": true})
	passi.append({"f": "inizio_round"})
	S["coda"] = passi
	_avanti()

func _prepara_eventi() -> void:
	var fonte: Dictionary = Dati.EVENTI
	var n2: int = S["ultimo"] - 6
	if var_eg():
		var y1 := _pesca_eventi("ye1", 6, Dati.EG)
		var o1 := _pesca_eventi("op1", 6, Dati.EG)
		var y2 := _pesca_eventi("ye2", n2 - 1, Dati.EG)
		var o2 := _pesca_eventi("op2", n2 - 1, Dati.EG)
		var fin := _pesca_eventi("fin", 3, Dati.EG)
		S["finali"] = fin.slice(1)
		for i in 6:
			S["eventi"].append({"id": y1[i], "coperto": true, "velo": null, "opp": o1[i]})
		for i in n2 - 1:
			S["eventi"].append({"id": y2[i], "coperto": true, "velo": null, "opp": o2[i]})
		S["eventi"].append({"id": fin[0], "coperto": true, "velo": null, "opp": "", "fin": true})
		return
	if var_coop():
		var y1 := _pesca_eventi("ye1", 6, Dati.COOP)
		var y2 := _pesca_eventi("ye2", n2 - 1, Dati.COOP)
		var fin := _pesca_eventi("fin", 3, Dati.COOP)
		S["finali"] = fin.slice(1)
		for i in 6:
			S["eventi"].append({"id": y1[i], "coperto": true, "velo": null, "opp": ""})
		for i in n2 - 1:
			S["eventi"].append({"id": y2[i], "coperto": true, "velo": null, "opp": ""})
		S["eventi"].append({"id": fin[0], "coperto": true, "velo": null, "opp": "", "fin": true})
		return
	var e1 := []
	var e2 := []
	for id in fonte:
		var e: Dictionary = fonte[id]
		if e["eta"] == 1:
			e1.append(id)
		elif S["epica"] or not e.get("ep", false):
			e2.append(id)
	_mescola(e1)
	_mescola(e2)
	for i in 6:
		S["eventi"].append({"id": e1[i], "coperto": true, "velo": null, "opp": ""})
	for i in n2:
		S["eventi"].append({"id": e2[i], "coperto": true, "velo": null, "opp": ""})

func _crea_coop(cfg: Dictionary) -> void:
	var n: int = S["G"].size()
	var dif: Dictionary = Dati.DIFF_COOP[cfg.get("difficolta", "normale")]
	var usate := [2, 3] if n <= 2 else ([1, 2, 3] if n == 3 else [1, 2, 3, 4])
	var bes := Dati.BES_SACCHETTO.duplicate()
	_mescola(bes)
	var corsie := []
	for l in range(1, 5):
		var u: bool = usate.has(l)
		var b := ""
		if u and dif["bes"]:
			b = bes.pop_back()
		corsie.append({"usata": u, "sar": 1 if u else -1, "bes": b, "cat": 0, "muro": 2 if u else 0, "rocca": 2 if u else 0, "add": ""})
	corsie[1]["cat"] = 1
	if dif["cat"] >= 2:
		corsie[2]["cat"] = 1
	var req := range(Dati.REQUISIZIONI.size())
	_mescola(req)
	S["coop"] = {"pr": dif["pr"] * n, "dif": cfg.get("difficolta", "normale"), "corsie": corsie, "bes_sacco": bes, "req": req.slice(0, 3), "req_mazzo": req.slice(3),
		"req_scarti": [], "ciclo": false, "pr_usi": 0, "balista": false, "migliora": false, "caricato": false, "enigma": false, "esito": ""}

# ================================================================ consultazione

func nome(g: int) -> String:
	return S["G"][g]["nome"]

func finita() -> bool:
	return S["attesa"] != null and S["attesa"]["tipo"] == "fine"

func azioni() -> Array:
	return S["attesa"]["op"] if S["attesa"] != null else []

func ha_premio(g: int, id: String) -> bool:
	return S["G"][g]["premi"].has(id)

func reputazione(g: int) -> int:
	if S["G"][g]["cons"].has("malveren"):
		return 99
	return Dati.FAZIONI[S["G"][g]["fazione"]]["rep"]

func ordine_rango() -> Array:
	var o := range(S["G"].size())
	o.sort_custom(func(a, b):
		var ra: int = 9 if S["G"][a]["cons"].has("malveren") else S["G"][a]["prov"]["inf"]
		var rb: int = 9 if S["G"][b]["cons"].has("malveren") else S["G"][b]["prov"]["inf"]
		if ra != rb:
			return ra > rb
		return reputazione(a) > reputazione(b))
	return o

func capo() -> int:
	## Chi decide per l'Alleanza (cooperativo): il primo umano in ordine di Rango.
	for g in ordine_rango():
		if not S["G"][g]["ia"]:
			return g
	return ordine_rango()[0]

func stenti(g: int) -> int:
	return S["G"][g]["popmax"] - S["G"][g]["pop"]

func livello_base(g: int) -> int:
	return min(S["G"][g]["prov"]["inf"], 2)

func opp_attiva(o: String) -> bool:
	for id in S["opp"]:
		if Dati.ev(id).get("opp", "") == o:
			return true
	return false

func posti_entroterra(g: int) -> int:
	var G: Dictionary = S["G"][g]
	var n := 3
	if G["con"].has("entroterra"):
		n += 3 if opp_attiva("espansione") else 1
	for t in G["terr"]:
		if t["l"] == "pionieri":
			n += 1
	for c in G["cons"]:
		if c in ["abigail", "dhaidos", "eadwulf", "maximilian"]:
			n += 2
		elif c == "madred":
			n += 3
	return n

func forti_max(g: int) -> int:
	var G: Dictionary = S["G"][g]
	return Dati.FORTI_MAX[G["prov"]["mil"]] + (2 if G["con"].has("torri") else 0)

func unita(g: int) -> int:
	return S["G"][g]["eser"].size()

func minaccia_fissa(g: int) -> Dictionary:
	## Le voci di Minaccia che un giocatore affronta in un'Invasione, dadi esclusi.
	var G: Dictionary = S["G"][g]
	var v := {"Anno": S["round"]}
	var m := 0
	for x in S["minacce"]:
		if not G["esenti"].has(x["id"]):
			m += Dati.ev(x["id"])["min"]
	if m > 0:
		v["Minacce Incombenti"] = m
	if S["sparse"] > 0:
		v["Forze Sparse"] = S["sparse"] * 2
	if stenti(g) > 0:
		v["Stenti"] = stenti(g) * (2 if opp_attiva("carestia") else 1)
	var r := 0
	for t in G["rotte"]:
		r += Dati.ROTTE[t]["min"]
	for t in G["terr"]:
		r += Dati.LATI[t["l"]].get("min", 0)
	if r > 0:
		v["Rotte Commerciali"] = r
	var k := 0
	for c in G["entro"]:
		if Dati.LATI[Dati.lati_carta(c)[0]].get("chiave", false):
			k += 2
	if k > 0:
		v["Chiavi di Volta"] = k
	if G["fazione"] == "lorian" and G["fortuna"] > 0:
		v["Caveau"] = Dati.CAVEAU[G["fortuna"]]["min"]
	return v

func minaccia(g: int) -> int:
	var t := 0
	var v := minaccia_fissa(g)
	for k in v:
		t += v[k]
	return t

func difesa_fissa(g: int) -> int:
	var G: Dictionary = S["G"][g]
	var d: int = Dati.DIFESA_MIL[G["prov"]["mil"]]
	if G["postura"] == "difesa":
		d += 10 if G["prov"]["mil"] >= 4 else 5
	elif G["postura"] == "attacco":
		d += 2
	if G["con"].has("milizia"):
		d += G["pop"]
	d += 2 * G["vinte"].size()
	return d

func gemme_finali(g: int) -> int:
	var G: Dictionary = S["G"][g]
	var n: int = G["gemme"] + (G["arg"] / 2) / 5
	for c in G["con"]:
		if Dati.CONOSCENZE[c]["l"] == 3:
			n += 1
	for t in G["terr"]:
		if Dati.LATI[t["l"]].get("pro", false):
			n += 1
	return n

func punteggio(g: int) -> Dictionary:
	var G: Dictionary = S["G"][g]
	var d := {"Province": 0, "Esercito": unita(g) / 2, "Gemme": gemme_finali(g) / 2, "Stenti": -stenti(g)}
	for p in Dati.PROV:
		d["Province"] += Dati.PV_PROV[p][G["prov"][p]]
	var k := 0
	for c in G["entro"]:
		if Dati.LATI[Dati.lati_carta(c)[0]].get("chiave", false):
			k += 1
	if k > 0:
		d["Chiavi di Volta"] = min(k, 2)
	if G["fazione"] == "lorian":
		d["Caveau"] = Dati.CAVEAU[G["fortuna"]]["pv"]
	if G["cons"].has("tahirah"):
		d["Tahirah"] = -1
	if G["forza"]:
		d["Prova di Forza"] = 1
	if G["esaltati"].has("esa_con"):
		var n := 0
		for c in G["con"]:
			if Dati.CONOSCENZE[c]["l"] == 3:
				n += 2
		d["Esaltati"] = n
	if G["esaltati"].has("esa_pro"):
		var n := 0
		for t in G["terr"]:
			if Dati.LATI[t["l"]].get("pro", false):
				n += 1
		d["Esaltati"] = d.get("Esaltati", 0) + n
	if S["solo"] and S["fronte"]["pos"] <= 6:
		d["Fronte di Guerra"] = Dati.PV_FRONTE[S["fronte"]["pos"]]
	var t := 0
	for x in d:
		t += d[x]
	d["Totale"] = t
	return d

func punti_fortezza() -> Dictionary:
	var d := {"Muri": 0, "Rocche": 0, "Aggiunte": 0}
	for c in S["coop"]["corsie"]:
		if c["usata"]:
			d["Muri"] += Dati.MURO["pv"][c["muro"]]
			d["Rocche"] += Dati.ROCCA["pv"][c["rocca"]]
			if c["add"] != "":
				d["Aggiunte"] += Dati.ADDON[c["add"]]["pv"]
	return d

func evento_visibile(g: int, r: int) -> String:
	## L'id dell'Evento del Round r (da 1) se scoperto o Previsto dal giocatore g; altrimenti "".
	var e: Dictionary = S["eventi"][r - 1]
	if not e["coperto"] or (g >= 0 and S["G"][g]["visti"].has(r)):
		return e["id"]
	return ""

func previsto_da_alleanza(r: int) -> bool:
	for G in S["G"]:
		if G["visti"].has(r):
			return true
	return false

# ================================================================ risorse

func _recupera(g: int, n: int) -> void:
	var G: Dictionary = S["G"][g]
	G["pop"] = min(G["popmax"], G["pop"] + n)

func _dai(g: int, d: Dictionary, parla := true) -> void:
	var G: Dictionary = S["G"][g]
	for k in d:
		var v: int = d[k] if d[k] is int else 0
		match k:
			"arg", "mat", "cibo", "gemme", "det":
				G[k] += v
			"forti":
				G["forti"] = min(G["forti"] + v, max(forti_max(g), G["forti"]))
			"forti_oltre":
				G["forti"] += v
			"pop":
				_recupera(g, v)
			"carte":
				for i in v:
					_pesca(g)
			"vista":
				_prevedi(g, v)
			"aut":
				G["aut"] = min(6, G["aut"] + v)
			"pr":
				_pr(v)
	if parla:
		_log("%s ottiene: %s." % [G["nome"], Dati.risorse(d)])

func _pr(n: int) -> void:
	if not var_coop() or n == 0:
		return
	S["coop"]["pr"] = max(0, S["coop"]["pr"] + n)
	_log("L'Alleanza %s %d Punti Regno (ora %d)." % ["ottiene" if n > 0 else "perde", abs(n), S["coop"]["pr"]])

func _puo(g: int, c: Dictionary) -> bool:
	var G: Dictionary = S["G"][g]
	for k in c:
		if G.get(k, 0) < c[k]:
			return false
	return true

func _paga(g: int, c: Dictionary) -> void:
	var G: Dictionary = S["G"][g]
	for k in c:
		G[k] -= c[k]

func _pesca_carta() -> int:
	if S["mazzo"].is_empty():
		S["mazzo"] = S["scarti"]
		S["scarti"] = []
		_mescola(S["mazzo"])
	if S["mazzo"].is_empty():
		return 0
	return S["mazzo"].pop_back()

func _pesca(g: int) -> void:
	var c := _pesca_carta()
	S["G"][g]["mano"].append(c)
	if Dati.LATI[Dati.lati_carta(c)[0]].get("chiave", false):
		_pesca(g)

func _scarta_carta(c: int) -> void:
	if c >= 0 and c != Dati.JOLLY and c < Dati.CARTE.size():
		S["scarti"].append(c)

func _prevedi(g: int, n: int, da := -1) -> void:
	var G: Dictionary = S["G"][g]
	var r: int = da if da > 0 else S["round"]
	if r < 1:
		r = 1
	while n > 0 and r <= S["ultimo"]:
		var e: Dictionary = S["eventi"][r - 1]
		var enigma: bool = e["velo"] != null and e["velo"]["tipo"] == "enigma" and e["velo"]["g"] != g
		if e["coperto"] and not G["visti"].has(r) and not enigma and not e.get("fin", false):
			G["visti"].append(r)
			n -= 1
		r += 1

func _fronte(d: int) -> void:
	if not S["solo"] or d == 0:
		return
	S["fronte"]["pos"] = max(0, S["fronte"]["pos"] + d)
	_log("Il Fronte di Guerra %s di %d: ora è a %d." % ["avanza" if d > 0 else "arretra", abs(d), S["fronte"]["pos"]])
	if S["fronte"]["pos"] > 12 and not _in_coda("ultima"):
		_metti([{"f": "ultima"}])

func _in_coda(f: String) -> bool:
	for p in S["coda"]:
		if p["f"] == f:
			return true
	return false

# ================================================================ avanzamento

func _metti(passi: Array) -> void:
	for i in range(passi.size() - 1, -1, -1):
		S["coda"].push_front(passi[i])

func _chiedi(g: int, tipo: String, titolo: String, op: Array, extra := {}) -> void:
	var a := {"g": g, "tipo": tipo, "titolo": titolo, "op": op}
	a.merge(extra)
	S["attesa"] = a
	S["n"] += 1

func _avanti() -> void:
	var guardia := 0
	while S["attesa"] == null and guardia < 6000:
		guardia += 1
		if S["coda"].is_empty():
			_fine()
			return
		var p: Dictionary = S["coda"].pop_front()
		call("_p_" + p["f"], p)

func fai(i: int) -> bool:
	var at = S["attesa"]
	if at == null or at["tipo"] == "fine" or i < 0 or i >= at["op"].size():
		return false
	var a: Dictionary = at["op"][i]["a"]
	S["attesa"] = null
	call("_d_" + at["tipo"], at, a)
	_avanti()
	return true

func _fine() -> void:
	var cl := []
	for i in S["G"].size():
		var p := punteggio(i)
		cl.append({"g": i, "nome": nome(i), "pv": p["Totale"], "voci": p})
	var ord := ordine_rango()
	cl.sort_custom(func(a, b):
		if a["pv"] != b["pv"]:
			return a["pv"] > b["pv"]
		return ord.find(a["g"]) < ord.find(b["g"]))
	S["punti"] = cl
	var vinta := true
	var extra := {}
	if S["solo"]:
		vinta = not S["sconfitta"] and cl[0]["pv"] >= S["fronte"]["pv"]
		var saga: Dictionary = S["cfg"].get("saga", {})
		if not saga.is_empty():
			var pp := 0
			if vinta:
				pp = 2 + max(0, cl[0]["pv"] - S["fronte"]["pv"])
			var faz: Array = saga.get("fazioni", []).duplicate()
			faz.append(S["G"][0]["fazione"])
			extra["saga"] = {"n": int(saga.get("n", 1)) + 1, "fronte": min(S["fronte"]["pos"], 12), "pp": pp, "premi": S["G"][0]["premi"].duplicate(), "fazioni": faz, "vinta": vinta}
	if var_coop():
		var tot := 0
		for c in cl:
			tot += c["pv"]
		var pf := punti_fortezza()
		for k in pf:
			tot += pf[k]
		extra["totale"] = tot
		extra["fortezza"] = pf
		if S["sconfitta"]:
			vinta = false
			extra["esito"] = {"n": "La Fortezza è caduta", "e": "Sconfitta", "d": "Una Rocca è stata distrutta: i Sarrukar dilagano oltre il passo."}
		else:
			var n: int = S["G"].size()
			var col: int = 1 if S["epica"] else 0
			var es: Dictionary = Dati.ESITI_COOP[Dati.ESITI_COOP.size() - 1]
			for e in Dati.ESITI_COOP:
				if tot >= int(e["s"][n][col]) and int(e["s"][n][col]) > 0:
					es = e
					break
			extra["esito"] = es
			vinta = es["e"].begins_with("Vittoria")
	S["fase"] = "fine"
	var a := {"g": -1, "tipo": "fine", "titolo": "Fine della partita", "op": [], "classifica": cl, "vinta": vinta}
	a.merge(extra)
	S["attesa"] = a
	S["n"] += 1

# ================================================================ solitario: Ricompense dei Serpens

func _p_vendi_premi(_p: Dictionary) -> void:
	var G: Dictionary = S["G"][0]
	var op := []
	for id in G["premi"]:
		var P: Dictionary = Dati.PREMI[id]
		op.append({"t": "Vendi %s (+%d Punti Prosperità)" % [P["n"], ceili(P["c"] / 2.0)], "a": {"id": id}, "img": P["img"]})
	if op.is_empty():
		return
	op.append({"t": "Tieni le Ricompense", "a": {"id": ""}})
	_chiedi(0, "vendi_premi", "Saga: vuoi vendere qualche Ricompensa? (Punti Prosperità: %d)" % S["pp"], op)

func _d_vendi_premi(_at: Dictionary, a: Dictionary) -> void:
	if a["id"] == "":
		return
	S["G"][0]["premi"].erase(a["id"])
	S["pp"] += ceili(Dati.PREMI[a["id"]]["c"] / 2.0)
	_metti([{"f": "vendi_premi"}])

func _p_premi(_p: Dictionary) -> void:
	var G: Dictionary = S["G"][0]
	var op := []
	if G["premi"].size() < 3:
		for id in Dati.PREMI:
			var P: Dictionary = Dati.PREMI[id]
			if not G["premi"].has(id) and P["c"] <= S["pp"]:
				op.append({"t": "%s (%d) - %s" % [P["n"], P["c"], P["d"]], "a": {"id": id}, "img": P["img"]})
	if op.is_empty():
		_fine_premi()
		return
	op.append({"t": "Basta così: %d Punti Prosperità diventano %d Oro" % [S["pp"], S["pp"]], "a": {"id": ""}})
	_chiedi(0, "premi", "Ricompense dei Serpens: hai %d Punti Prosperità (massimo 3 Ricompense)" % S["pp"], op)

func _d_premi(_at: Dictionary, a: Dictionary) -> void:
	if a["id"] == "":
		_fine_premi()
		return
	S["G"][0]["premi"].append(a["id"])
	S["pp"] -= Dati.PREMI[a["id"]]["c"]
	_log("Ricompensa dei Serpens: %s." % Dati.PREMI[a["id"]]["n"])
	_metti([{"f": "premi"}])

func _fine_premi() -> void:
	var G: Dictionary = S["G"][0]
	G["arg"] += S["pp"] * 2
	S["pp"] = 0
	var passi := []
	for id in G["premi"]:
		match id:
			"rinforzi": G["coda"].append({"c": Dati.JOLLY, "l": "cav_serpens", "pos": 3})
			"volume1": passi.append({"f": "conoscenza_gratis", "g": 0, "min": 1, "max": 1})
			"volume2": passi.append({"f": "conoscenza_gratis", "g": 0, "min": 2, "max": 2})
			"volume3": passi.append({"f": "conoscenza_gratis", "g": 0, "min": 3, "max": 3})
			"tesoro": G["arg"] += 4
			"avamposti": G["forti"] += 2
			"scorte": _dai(0, {"arg": 2, "cibo": 1, "mat": 1}, false)
			"campi": G["det"] += 3
			"visione":
				for r in [6, S["ultimo"]]:
					if not G["visti"].has(r) and not S["eventi"][r - 1].get("fin", false):
						G["visti"].append(r)
			"decreto":
				for r in [1, 2, 3]:
					if not G["visti"].has(r):
						G["visti"].append(r)
				passi.append({"f": "riordina", "scelti": []})
	_metti(passi)

func _p_riordina(p: Dictionary) -> void:
	var resti := []
	for r in [1, 2, 3]:
		if not p["scelti"].has(r):
			resti.append(r)
	if resti.size() <= 1:
		var nuovi := []
		for r in p["scelti"] + resti:
			nuovi.append(S["eventi"][r - 1])
		for i in 3:
			S["eventi"][i] = nuovi[i]
		return
	var op := []
	for r in resti:
		var E: Dictionary = Dati.ev(S["eventi"][r - 1]["id"])
		op.append({"t": E["n"], "a": {"r": r}, "img": E["img"]})
	_chiedi(0, "riordina", "Decreto del Sovrano: quale Evento nell'Anno %d?" % (p["scelti"].size() + 1), op, {"p": p})

func _d_riordina(at: Dictionary, a: Dictionary) -> void:
	at["p"]["scelti"].append(a["r"])
	_metti([at["p"]])

# ================================================================ round

func _p_inizio_round(_p: Dictionary) -> void:
	S["round"] += 1
	S["fase"] = "costruzione"
	_log("--- Anno %d (Era %s) ---" % [S["round"], "I" if S["round"] <= 6 else "II"])
	for G in S["G"]:
		G["postura"] = ""
		G["dove"] = ""
		G["campagne"] = 0
		G["extra"] = 0
		G["gratis"] = 2
		G["sacco"] = false
		G["tributo"] = false
		for k in ["round", "jolly", "abigail_r", "innova"]:
			G["usi"].erase(k)
	if S["solo"]:
		S["fronte"]["ciclo"] = false
	if var_coop():
		S["coop"]["ciclo"] = false
		S["coop"]["caricato"] = false
		S["coop"]["enigma"] = false
	var ord := ordine_rango()
	var passi := []
	for g in ord:
		for i in 3:
			_pesca(g)
	if S["round"] == 1:
		if S["solo"]:
			for i in 3:
				_pesca(0)
			passi.append({"f": "bozza_solo", "n": 3})
		else:
			var pila := []
			for g in ord:
				pila.append_array(S["G"][g]["mano"])
				S["G"][g]["mano"] = []
			var turni := ord.duplicate()
			var inv := ord.duplicate()
			inv.reverse()
			turni.append_array(inv)
			turni.append_array(ord)
			passi.append({"f": "bozza", "pila": pila, "turni": turni, "titolo": "Scelta iniziale: prendi un'Impresa"})
	for g in ord:
		passi.append({"f": "costruisci", "g": g})
		passi.append({"f": "progresso", "g": g})
	passi.append({"f": "fase", "fase": "azione"})
	for g in ord:
		passi.append({"f": "azioni", "g": g})
		passi.append({"f": "entroterra", "g": g})
		passi.append({"f": "postura", "g": g})
	passi.append({"f": "rivela"})
	_metti(passi)

func _p_fase(p: Dictionary) -> void:
	S["fase"] = p["fase"]

func _op_carta(c: int, testo: String, a: Dictionary) -> Dictionary:
	return {"t": testo, "a": a, "img": Dati.img_carta(c)}

func _p_bozza(p: Dictionary) -> void:
	if p["turni"].is_empty() or p["pila"].is_empty():
		for c in p["pila"]:
			_scarta_carta(c)
		return
	var g: int = p["turni"][0]
	var op := []
	for i in p["pila"].size():
		var c: int = p["pila"][i]
		op.append(_op_carta(c, _nome_carta(c), {"i": i}))
	_chiedi(g, "bozza", p.get("titolo", "Prendi un'Impresa"), op, {"p": p})

func _d_bozza(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	S["G"][at["g"]]["mano"].append(p["pila"][a["i"]])
	p["pila"].remove_at(a["i"])
	p["turni"].pop_front()
	_metti([p])

func _p_bozza_solo(p: Dictionary) -> void:
	if p["n"] <= 0:
		return
	var op := []
	for i in S["G"][0]["mano"].size():
		var c: int = S["G"][0]["mano"][i]
		op.append(_op_carta(c, _nome_carta(c), {"i": i}))
	_chiedi(0, "bozza_solo", "Scelta iniziale: lascia %d Imprese all'Entroterra del Fronte" % p["n"], op, {"p": p})

func _d_bozza_solo(at: Dictionary, a: Dictionary) -> void:
	var G: Dictionary = S["G"][0]
	S["fronte"]["entro"].append(G["mano"][a["i"]])
	G["mano"].remove_at(a["i"])
	at["p"]["n"] -= 1
	_metti([at["p"]])

func _nome_carta(c: int) -> String:
	var l := Dati.lati_carta(c)
	if l[1] == "":
		return Dati.LATI[l[0]]["n"]
	return "%s / %s" % [Dati.LATI[l[0]]["n"], Dati.LATI[l[1]]["n"]]

func _ha_lato(c: int, k: String, ic := "") -> bool:
	for l in Dati.lati_carta(c):
		if l == "":
			continue
		var L: Dictionary = Dati.LATI[l]
		if (k == "" or L["k"] == k) and (ic == "" or L.get("ic", "") == ic):
			return true
	return false

# ================================================================ costruzione e azioni comuni

func _op_costruzioni(g: int, op: Array) -> void:
	var G: Dictionary = S["G"][g]
	var gratis: bool = G["gratis"] > 0
	if not gratis and not (G["pop"] > 0 and G["mat"] >= 2):
		return
	var visti := {}
	for da in ["mano", "entro"]:
		for i in G[da].size():
			var c: int = G[da][i]
			for l in Dati.lati_carta(c):
				if l == "" or visti.has("%d%s" % [c, l]):
					continue
				visti["%d%s" % [c, l]] = true
				var L: Dictionary = Dati.LATI[l]
				var t := "%s: %s (posizione %d)" % ["Costruisci" if gratis else "Costruzione Extra", L["n"], L["t"]]
				if not gratis:
					t += " - 1 Popolazione e 2 Materiali"
				op.append(_op_carta(c, t, {"k": "costruisci", "da": da, "i": i, "l": l, "extra": not gratis}))

func _op_comuni(g: int, op: Array) -> void:
	## Azioni permesse sia in Costruzione sia nella fase Azioni.
	var G: Dictionary = S["G"][g]
	for p in Dati.PROV:
		var piano = piano_miglioramento(g, p)
		var reiner := false
		if piano == null and p == "agr" and G["cons"].has("reiner") and not G["usi"].has("reiner"):
			piano = piano_miglioramento(g, p, true)
			reiner = true
		if piano != null:
			op.append({"t": "Migliora %s al livello %s (%s)" % [Dati.NOME_PROV[p], Dati.ROMANI[G["prov"][p] + 1], piano["testo"]], "a": {"k": "migliora", "p": p, "reiner": reiner}, "img": "prov/%s_%d" % [p, G["prov"][p] + 1]})
	var costo := 3 if G["con"].has("merci") else 4
	if G["arg"] >= costo:
		op.append({"t": "Compra 1 Materiale (%s)" % Dati.oro(costo), "a": {"k": "merci", "r": "mat", "c": costo}})
		op.append({"t": "Compra 1 Provvista (%s)" % Dati.oro(costo), "a": {"k": "merci", "r": "cibo", "c": costo}})
	var base: String = G["cons"][0]
	if base.begins_with("gnor") and not G["usi"].has("round") and G["pop"] > 0:
		var pr: Dictionary = [{"mat": 2, "arg": 2}, {"mat": 3, "arg": 2}, {"mat": 3, "arg": 2, "gemme": 1}][livello_base(g)]
		op.append({"t": "%s: esaurisci 1 Popolazione per %s" % [Dati.CONSIGLIERI[base]["n"], Dati.risorse(pr)], "a": {"k": "servi", "p": pr}, "img": Dati.CONSIGLIERI[base]["img"]})
	if G["fazione"] == "kihleed":
		for i in G["mercato"].size():
			var mc: Dictionary = Dati.MERCATO[G["mercato"][i]]
			for lv in range(livello_base(g), -1, -1):
				var e: Dictionary = mc["liv"][lv]
				if _mercato_ok(g, e):
					op.append({"t": "Mercato - %s (%s): %s" % [mc["n"], ["S", "I", "II"][lv], _testo_mercato(e)], "a": {"k": "mercato", "i": i, "lv": lv}, "img": mc["img"]})
			op.append({"t": "Mercato - %s: scartala per 1 Argento" % mc["n"], "a": {"k": "mercato", "i": i, "lv": -1}, "img": mc["img"]})
	if G["fazione"] == "ender":
		if G["aut"] >= 1:
			op.append({"t": "Silvicoltura: 1 Autorità per 1 Materiale e 1 Argento", "a": {"k": "silvicoltura"}})
		if G["aut"] >= 2 and G["pop"] > 0 and G["usi"].get("reclute", 0) < 3:
			op.append({"t": "Recluta Berserker dei Boschi (1 Popolazione, 2 Autorità)", "a": {"k": "reclute", "u": "berserker"}, "img": "c/d29_10"})
			op.append({"t": "Recluta Picchieri dei Boschi (1 Popolazione, 2 Autorità)", "a": {"k": "reclute", "u": "picchieri_b"}, "img": "c/d29_10"})
	if G["cons"].has("silvana") and not G["silvana"]["presa"] and G["silvana"]["mat"] > 0:
		op.append({"t": "Silvana: prendi %d Provviste e %d Materiali (poi non ne accumula più)" % [G["silvana"]["cibo"], G["silvana"]["mat"]], "a": {"k": "silvana"}, "img": "c/d42_07"})
	if G["esaltati"].has("esa_inn") and not G["usi"].has("innova") and G["mano"].size() + G["entro"].size() >= 3:
		op.append({"t": "Esaltati - Innovazione: scarta 3 Imprese per 1 Gemma e 2 Imprese", "a": {"k": "innova"}, "img": "c/d64_00"})
	if S["fase"] != "finale" and S["G"].size() > 1:
		for j in S["G"].size():
			if j != g:
				op.append({"t": "%s con %s" % ["Scambia 1 a 1" if var_coop() else "Negozia", nome(j)], "a": {"k": "negozia", "j": j}})

func _mercato_ok(g: int, e: Dictionary) -> bool:
	if not _puo(g, e.get("c", {})):
		return false
	if e.get("x", "") == "costruzione":
		return S["fase"] == "costruzione" and not (S["G"][g]["mano"].is_empty() and S["G"][g]["entro"].is_empty())
	if e.get("x", "") == "conoscenza":
		return not _conoscenze_libere(g, e["l"], e["l"]).is_empty()
	return true

func _testo_mercato(e: Dictionary) -> String:
	var t := ""
	if e.has("c"):
		t = "paghi %s, " % Dati.risorse(e["c"])
	match e.get("x", ""):
		"scommessa": return t + "tiri 2 dadi %s: con 4 o più Marchi vinci 5 Oro" % e["dado"]
		"costruzione": return t + "costruisci un'Impresa in più"
		"conoscenza": return "una Conoscenza di livello %s gratis" % Dati.ROMANI[e["l"]]
	return (t + "ottieni " + Dati.risorse(e["p"])).replace("ottieni Prevedi", "Prevedi").replace("ottieni recuperi", "recuperi")

func _p_costruisci(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var op := []
	_op_costruzioni(g, op)
	if not G["usi"].has("jolly") and G["gemme"] > 0:
		op.append({"t": "Compra un Jolly dei Serpens (1 Gemma)", "a": {"k": "jolly"}, "img": "c/d04_00"})
	if opp_attiva("opulenza") and G["pop"] > 0 and G["mat"] >= 3 and G["arg"] >= 2 and not (G["mano"].is_empty() and G["entro"].is_empty()):
		op.append({"t": "Costruzione Opulenta: 1 Popolazione, 3 Materiali e 1 Oro per 1 Gemma e una Costruzione", "a": {"k": "opulenza"}, "img": "c/d65_06"})
	_op_comuni(g, op)
	if G["fazione"] == "lorian":
		if G["fortuna"] >= 2 and not G["usi"].has("atto_s") and not (G["mano"].is_empty() and G["entro"].is_empty()):
			op.append({"t": "Atto S: -2 Fortuna per una Costruzione in più", "a": {"k": "atto", "x": "s"}})
		if livello_base(g) >= 1 and G["fortuna"] >= 2 and not G["usi"].has("atto_1"):
			op.append({"t": "Atto I: -2 Fortuna per il Cavaliere Dorato", "a": {"k": "atto", "x": "1"}, "img": "c/d34_10"})
		if livello_base(g) >= 2 and G["fortuna"] >= 4 and not G["usi"].has("atto_2"):
			op.append({"t": "Atto II: -4 Fortuna per il Grande Progetto", "a": {"k": "atto", "x": "2"}, "img": "c/d34_09"})
	if G["cons"].has("scarbrik") and not G["usi"].has("scarbrik") and G["cibo"] >= 2:
		op.append({"t": "Scarbrik: 2 Provviste per due Cinghiali nell'Esercito", "a": {"k": "scarbrik"}, "img": "c/d39_08"})
	if G["cons"].has("madred") and not G["usi"].has("madred"):
		op.append({"t": "Madred: pesca 3 Imprese e una Costruzione in più", "a": {"k": "madred"}, "img": "c/d25_06"})
	if S["solo"]:
		if G["arg"] >= 2:
			for i in S["fronte"]["entro"].size():
				var c: int = S["fronte"]["entro"][i]
				op.append(_op_carta(c, "Dal Fronte: compra %s (1 Oro)" % _nome_carta(c), {"k": "fronte_compra", "i": i}))
		_op_ciclo(op)
	op.append({"t": "Fine della Costruzione", "a": {"k": "fine"}})
	_chiedi(g, "costruisci", "Costruzione - %s (gratis: %d)" % [G["nome"], G["gratis"]], op, {"p": p})

func _op_ciclo(op: Array) -> void:
	if not S["fronte"]["ciclo"]:
		for i in S["fronte"]["entro"].size():
			var c: int = S["fronte"]["entro"][i]
			op.append(_op_carta(c, "Esploratori: sostituisci %s nell'Entroterra del Fronte" % _nome_carta(c), {"k": "fronte_ciclo", "i": i}))

func _costruisci(g: int, c: int, l: String) -> void:
	S["G"][g]["coda"].append({"c": c, "l": l, "pos": Dati.LATI[l]["t"]})
	_log("%s costruisce %s." % [nome(g), Dati.LATI[l]["n"]])

func _d_costruisci(at: Dictionary, a: Dictionary) -> void:
	var g: int = at["g"]
	var G: Dictionary = S["G"][g]
	if a["k"] == "fine":
		return
	_metti([at["p"]])
	match a["k"]:
		"costruisci":
			var c: int = G[a["da"]][a["i"]]
			G[a["da"]].remove_at(a["i"])
			if a["extra"]:
				G["pop"] -= 1
				G["mat"] -= 2
				G["extra"] += 1
				G["max_extra"] = max(G["max_extra"], G["extra"])
			else:
				G["gratis"] -= 1
			_costruisci(g, c, a["l"])
		"jolly":
			G["gemme"] -= 1
			G["usi"]["jolly"] = true
			G["mano"].append(Dati.JOLLY)
			_log("%s compra un Jolly dei Serpens." % G["nome"])
		"opulenza":
			G["pop"] -= 1
			G["mat"] -= 3
			G["arg"] -= 2
			G["gemme"] += 1
			G["gratis"] += 1
			_log("%s costruisce con opulenza." % G["nome"])
		"atto":
			if a["x"] == "s":
				G["fortuna"] -= 2
				G["usi"]["atto_s"] = true
				G["gratis"] += 1
			elif a["x"] == "1":
				G["fortuna"] -= 2
				G["usi"]["atto_1"] = true
				G["eser"].append({"c": -1, "l": "cav_dorato"})
			else:
				G["fortuna"] -= 4
				G["usi"]["atto_2"] = true
				G["coda"].append({"c": -1, "l": "progetto", "pos": 4})
			_log("%s usa un Atto del Caveau." % G["nome"])
		"scarbrik":
			G["cibo"] -= 2
			G["usi"]["scarbrik"] = true
			G["eser"].append({"c": -1, "l": "cinghiali"})
			G["eser"].append({"c": -1, "l": "cinghiali"})
			_log("%s chiama due branchi di Cinghiali." % G["nome"])
		"madred":
			G["usi"]["madred"] = true
			for i in 3:
				_pesca(g)
			G["gratis"] += 1
		"fronte_compra":
			G["arg"] -= 2
			G["mano"].append(S["fronte"]["entro"][a["i"]])
			S["fronte"]["entro"][a["i"]] = _pesca_carta()
		"fronte_ciclo":
			_ciclo(a["i"])
		_:
			_comune(g, a)

func _ciclo(i: int) -> void:
	_scarta_carta(S["fronte"]["entro"][i])
	S["fronte"]["entro"][i] = _pesca_carta()
	S["fronte"]["ciclo"] = true

func _comune(g: int, a: Dictionary) -> void:
	var G: Dictionary = S["G"][g]
	match a["k"]:
		"migliora":
			_migliora(g, a["p"], a.get("reiner", false))
		"merci":
			G["arg"] -= a["c"]
			G[a["r"]] += 1
		"servi":
			G["pop"] -= 1
			G["usi"]["round"] = true
			_dai(g, a["p"])
		"mercato":
			var id: String = G["mercato"][a["i"]]
			G["mercato"].remove_at(a["i"])
			S["mercato_scarti"].append(id)
			if a["lv"] < 0:
				G["arg"] += 1
				return
			var e: Dictionary = Dati.MERCATO[id]["liv"][a["lv"]]
			_paga(g, e.get("c", {}))
			match e.get("x", ""):
				"scommessa":
					var t := _tira([e["dado"], e["dado"]], "%s scommette" % G["nome"])
					if t >= 4:
						_dai(g, {"arg": 10})
				"costruzione":
					G["gratis"] += 1
				"conoscenza":
					_metti([{"f": "conoscenza_gratis", "g": g, "min": e["l"], "max": e["l"]}])
				_:
					_dai(g, e["p"])
		"silvicoltura":
			G["aut"] -= 1
			G["mat"] += 1
			G["arg"] += 1
			if G["cons"].has("thora"):
				G["det"] += 1
		"reclute":
			G["aut"] -= 2
			G["pop"] -= 1
			G["usi"]["reclute"] = G["usi"].get("reclute", 0) + 1
			G["eser"].append({"c": -1, "l": a["u"]})
			_log("%s recluta %s." % [G["nome"], Dati.LATI[a["u"]]["n"]])
		"silvana":
			G["cibo"] += G["silvana"]["cibo"]
			G["mat"] += G["silvana"]["mat"]
			G["silvana"] = {"mat": 0, "cibo": 0, "presa": true}
		"innova":
			G["usi"]["innova"] = true
			_metti([{"f": "scarta_carte", "g": g, "n": 3, "poi": "innova"}])
		"negozia":
			_metti([{"f": "negozia", "g": g, "j": a["j"], "dai": {}, "ricevi": {}}])

func _p_scarta_carte(p: Dictionary) -> void:
	var G: Dictionary = S["G"][p["g"]]
	if p["n"] <= 0 or G["mano"].size() + G["entro"].size() == 0:
		if p["poi"] == "innova":
			_dai(p["g"], {"gemme": 1, "carte": 2})
		return
	var op := []
	for da in ["mano", "entro"]:
		for i in G[da].size():
			op.append(_op_carta(G[da][i], "Scarta %s" % _nome_carta(G[da][i]), {"da": da, "i": i}))
	_chiedi(p["g"], "scarta_carte", "Scarta ancora %d Imprese" % p["n"], op, {"p": p})

func _d_scarta_carte(at: Dictionary, a: Dictionary) -> void:
	var G: Dictionary = S["G"][at["g"]]
	_scarta_carta(G[a["da"]][a["i"]])
	G[a["da"]].remove_at(a["i"])
	at["p"]["n"] -= 1
	_metti([at["p"]])

func _p_progresso(p: Dictionary) -> void:
	_avanza_tutto(p["g"], 1)

func _avanza_tutto(g: int, n: int) -> void:
	var G: Dictionary = S["G"][g]
	for x in G["coda"]:
		x["pos"] -= n
	_arrivi(g)

func _arrivi(g: int) -> void:
	var G: Dictionary = S["G"][g]
	var arr := []
	var i := 0
	while i < G["coda"].size():
		if G["coda"][i]["pos"] <= 0:
			arr.append(G["coda"][i])
			G["coda"].remove_at(i)
		else:
			i += 1
	for x in arr:
		_entra(g, x)

func _entra(g: int, x: Dictionary) -> void:
	var G: Dictionary = S["G"][g]
	var l: String = x["l"]
	var L: Dictionary = Dati.LATI[l]
	if L.has("fronte"):
		_log("%s: %s." % [L["n"], "il Fronte arretra" if L["fronte"] < 0 else "il Fronte avanza"])
		_fronte(L["fronte"])
		return
	if L["k"] == "un":
		G["eser"].append({"c": x["c"], "l": l})
		return
	G["terr"].append({"c": x["c"], "l": l})
	if x.get("rit", false):
		return
	match l:
		"min_oro": _dai(g, {"arg": 8})
		"min_gemme": _dai(g, {"arg": 4, "gemme": 1})
		"deposito": _dai(g, {"mat": 3})
		"profeta": _dai(g, {"vista": 2})
		"accademia": _dai(g, {"det": 2, "forti": 1})
		"cacciatore":
			var o := 0
			for c in G["entro"]:
				var L0: Dictionary = Dati.LATI[Dati.lati_carta(c)[0]]
				o += 4 if (L0.get("pro", false) or L0.get("chiave", false)) else 2
			if o > 0:
				_dai(g, {"arg": o})
		"tempio": _dai(g, {"pop": 1, "arg": 2})
		"biblioteca": _metti([{"f": "conoscenza_gratis", "g": g, "min": 1, "max": 2}])
		"pionieri":
			var n := 0
			for r in G["rotte"]:
				if n < 2:
					_premio_rotta(g, r)
					n += 1
		"costruttori", "razzia":
			var k := "ed" if l == "costruttori" else "un"
			var cand := []
			for y in G["coda"]:
				if Dati.LATI[y["l"]]["k"] == k and not Dati.LATI[y["l"]].has("fronte"):
					cand.append(y)
			cand.sort_custom(func(a, b): return a["pos"] > b["pos"])
			for j in min(3, cand.size()):
				cand[j]["pos"] = 0
			_arrivi(g)

func _p_azioni(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var finale: bool = p.get("finale", false)
	var op := []
	_op_comuni(g, op)
	for id in _conoscenze_libere(g, 1, 3):
		var K: Dictionary = Dati.CONOSCENZE[id]
		if G["prov"][K["p"]] >= K["l"] and G["arg"] >= K["c"] * 2:
			op.append({"t": "Conoscenza: %s (%d Oro) - %s" % [K["n"], K["c"], K["d"]], "a": {"k": "conoscenza", "id": id}, "img": "t/t%02d" % K["t"]})
	if G["mat"] > 0 and G["forti"] < forti_max(g):
		op.append({"t": "Fortifica: 1 Materiale diventa 1 Fortificazione (%d di %d)" % [G["forti"], forti_max(g)], "a": {"k": "fortifica"}})
	if G["pop"] < G["popmax"]:
		if G["cibo"] >= 2:
			op.append({"t": "Sfama la Popolazione: 2 Provviste, recuperi 1", "a": {"k": "sfama", "c": {"cibo": 2}, "n": 1}})
		if G["con"].has("coltivazione") and G["cibo"] >= 3:
			op.append({"t": "Coltivazione: 3 Provviste, recuperi 2 Popolazione", "a": {"k": "sfama", "c": {"cibo": 3}, "n": 2}})
		if G["con"].has("case") and G["cibo"] >= 1 and G["mat"] >= 1:
			op.append({"t": "Case a Schiera: 1 Provvista e 1 Materiale, recuperi 1 Popolazione", "a": {"k": "sfama", "c": {"cibo": 1, "mat": 1}, "n": 1}})
	var pronta: bool = G["car"]["stato"] == "casa" and S["round"] < S["ultimo"]
	if not finale:
		var ed := 0
		var un := 0
		for x in G["coda"]:
			if Dati.LATI[x["l"]]["k"] == "ed":
				ed += 1
			else:
				un += 1
		if ed > 0 and G["mat"] > 0:
			op.append({"t": "Accelera gli Edifici: 1 Materiale, %d Avanzamenti" % (3 if G["con"].has("muratura") else 2), "a": {"k": "accelera", "tipo": "ed"}})
		if un > 0 and (G["cibo"] > 0 or G["ceria"] > 0):
			op.append({"t": "Accelera le Unità: 1 Provvista%s, 2 Avanzamenti" % (" di Ceria" if G["ceria"] > 0 else ""), "a": {"k": "accelera", "tipo": "un"}})
		if pronta:
			var cibo_tot: int = G["cibo"] + G["cibo_car"]
			for m in range(4, -1, -1):
				if G["mat"] >= m and cibo_tot >= 4 - m:
					op.append({"t": "Carovana: invia %d Provviste e %d Materiali" % [4 - m, m], "a": {"k": "carovana", "mat": m}, "img": "t/t%02d" % Dati.FAZIONI[G["fazione"]]["car"]})
			if G["cons"].has("skariff") and not G["usi"].has("skariff"):
				op.append({"t": "Capo Skariff: Carovana con 4 Provviste della Banca", "a": {"k": "carovana", "mat": -1}, "img": "c/d39_06"})
			for t in G["terr"]:
				if t["l"] == "convoglio":
					op.append({"t": "Convoglio Mercantile: scartalo per una Carovana di 2 Materiali e 2 Provviste della Banca", "a": {"k": "carovana", "mat": -2}, "img": "co/d08_08"})
					break
			for t in G["terr"]:
				if t["l"] == "spezie" and not G["usi"].has("spezie"):
					op.append({"t": "Mercato delle Spezie: Carovana di 2 Materiali e 2 Provviste della Banca", "a": {"k": "carovana", "mat": -3}, "img": "co/d10_00"})
					break
	else:
		if G["mat"] + G["cibo"] > 0:
			if S["terremoto"]:
				op.append({"t": "Terremoto: converti %d Materiali e Provviste in Oro" % (G["mat"] + G["cibo"]), "a": {"k": "converti", "x": 2}})
			else:
				op.append({"t": "Converti %d Materiali e Provviste in Argento" % (G["mat"] + G["cibo"]), "a": {"k": "converti", "x": 1}})
		if S["terremoto"] and G["gemme"] > 0 and not G["coda"].is_empty():
			op.append({"t": "Terremoto: scarta 1 Gemma per 4 Avanzamenti nella Coda", "a": {"k": "terremoto"}})
	for t in G["terr"]:
		if t["l"] == "frutteti":
			for c in G["mano"] + G["entro"]:
				if _ha_lato(c, "", "campo"):
					op.append({"t": "Frutteti: scarta un Campo di Grano dalla mano o dall'Entroterra per 1 Provvista", "a": {"k": "scarta_tipo", "ic": "campo", "r": "cibo"}, "img": "co/d08_06"})
					break
		if t["l"] == "esattore":
			for c in G["mano"] + G["entro"]:
				if _ha_lato(c, "", "citta"):
					op.append({"t": "Esattore Reale: scarta una Città dalla mano o dall'Entroterra per 1 Oro", "a": {"k": "scarta_tipo", "ic": "citta", "r": "arg"}, "img": "co/d08_07"})
					break
	if G["fazione"] == "lorian":
		var dep := 8 if G["cons"].has("larkspur") else 10
		if G["arg"] >= dep and G["fortuna"] < 5:
			for pr in [["gemme", "1 Gemma"], ["pop", "recuperi 1 Popolazione"], ["forti", "2 Fortificazioni"]]:
				op.append({"t": "Deposito: %s per +1 Fortuna e %s" % [Dati.oro(dep), pr[1]], "a": {"k": "deposito", "c": dep, "p": pr[0]}})
		if G["fortuna"] >= 3 and G["gemme"] > 0 and not G["usi"].has("favore") and not _conoscenze_libere(g, 1, 2).is_empty():
			op.append({"t": "Favore dei Serpens: 1 Gemma per una Conoscenza I o II", "a": {"k": "favore"}})
		if G["cons"].has("maximilian") and not G["usi"].has("maximilian") and G["fortuna"] >= 1:
			op.append({"t": "Maximilian: -1 Fortuna per 5 Materiali", "a": {"k": "maximilian"}, "img": "c/d34_07"})
	if G["fazione"] == "ender" and G["aut"] >= 3 and G["pop"] < G["popmax"] and (G["usi"].has("banchetto_ok") or (G["cons"].has("roderick") and not G["usi"].has("roderick"))):
		op.append({"t": "Banchetto della Vittoria: 3 Autorità, recuperi 2 Popolazione", "a": {"k": "banchetto"}})
	if G["cons"].has("grendil"):
		if not G["usi"].has("grendil_a") and G["aut"] >= 1:
			op.append({"t": "Grendil: 1 Autorità per Prevedere 2 Eventi", "a": {"k": "grendil", "x": "a"}, "img": "c/d29_06"})
		if not G["usi"].has("grendil_b") and G["aut"] >= 2 and not _conoscenze_libere(g, 1, 2).is_empty():
			op.append({"t": "Grendil: 2 Autorità per una Conoscenza I o II", "a": {"k": "grendil", "x": "b"}, "img": "c/d29_06"})
	if G["cons"].has("abigail") and G["usi"].get("abigail", 0) < 3 and not G["usi"].has("abigail_r") and not G["visti"].has(S["round"]) and not finale and not S["eventi"][S["round"] - 1].get("fin", false):
		op.append({"t": "Abigail: Prevedi l'Evento di quest'anno", "a": {"k": "abigail"}, "img": "c/d58_00"})
	if G["cons"].has("malveren") and not G["usi"].has("malveren") and G["arg"] >= 6 and not _conoscenze_libere(g, 3, 3).is_empty():
		op.append({"t": "Malveren: 3 Oro per una Conoscenza di livello III", "a": {"k": "malveren"}, "img": "c/d42_06"})
	if G["cons"].has("mallor") and not G["usi"].has("mallor"):
		for x in S["minacce"]:
			op.append({"t": "Mirage Mallor: prendi il Pareggio di %s e ignorane la Minaccia" % Dati.ev(x["id"])["n"], "a": {"k": "mallor", "id": x["id"]}, "img": "c/d42_04"})
	# Emerald Glades: Esaltati e Mercato delle Gemme
	if not finale:
		for id in S["opp"]:
			var o: String = Dati.ev(id).get("opp", "")
			if o.begins_with("esa_") and not G["esaltati"].has(o) and G["pop"] > 0 and G["arg"] >= S["round"] * 2:
				var ok := true
				var t := "%s: %d Oro e 1 Popolazione" % [Dati.ev(id)["n"], S["round"]]
				if o == "esa_pro":
					ok = G["gemme"] > 0
					t += " e 1 Gemma"
				elif o == "esa_con":
					ok = _ha_prospere(g)
					t += " e una carta Prosperità dal Territorio"
				if ok:
					op.append({"t": t, "a": {"k": "esaltati", "o": o, "id": id}, "img": Dati.ev(id)["img"]})
		if opp_attiva("gemme") and not G["usi"].has("gemme") and S["round"] >= 7:
			var c: int = 7 if S["round"] == 7 else (10 if S["round"] <= 9 else 13)
			if G["arg"] >= c * 2:
				op.append({"t": "Mercato delle Gemme: %d Oro per 4 Gemme (una volta per partita)" % c, "a": {"k": "mercato_gemme", "c": c}, "img": "c/d65_03"})
	if S["solo"]:
		if G["arg"] >= 6:
			op.append({"t": "Mercenari: 3 Oro, il Fronte arretra di 1", "a": {"k": "mercenari", "c": 6, "n": 1}})
		if G["arg"] >= 10:
			op.append({"t": "Mercenari: 5 Oro, il Fronte arretra di 2", "a": {"k": "mercenari", "c": 10, "n": 2}})
		if G["pop"] > 0 and S["fronte"]["pos"] > 0:
			op.append({"t": "Coscrizione: esaurisci 1 Popolazione, il Fronte arretra di 1", "a": {"k": "coscrizione"}})
		if not finale:
			_op_ciclo(op)
	if var_coop():
		_op_alleanza(g, op, finale)
	op.append({"t": "Fine delle Azioni", "a": {"k": "fine"}})
	_chiedi(g, "azioni", "%s - %s" % ["Azioni finali" if finale else "Azioni", G["nome"]], op, {"p": p})

func _ha_prospere(g: int) -> bool:
	for t in S["G"][g]["terr"]:
		if Dati.LATI[t["l"]].get("pro", false):
			return true
	return false

func _conoscenze_libere(g: int, lmin: int, lmax: int) -> Array:
	var r := []
	if S["G"][g]["con"].size() >= 10:
		return r
	for id in Dati.CONOSCENZE:
		var l: int = Dati.CONOSCENZE[id]["l"]
		if l >= lmin and l <= lmax and not S["G"][g]["con"].has(id):
			r.append(id)
	return r

func _d_azioni(at: Dictionary, a: Dictionary) -> void:
	var g: int = at["g"]
	var G: Dictionary = S["G"][g]
	if a["k"] == "fine":
		return
	_metti([at["p"]])
	match a["k"]:
		"conoscenza":
			G["arg"] -= Dati.CONOSCENZE[a["id"]]["c"] * 2
			_impara(g, a["id"])
		"fortifica":
			G["mat"] -= 1
			G["forti"] += 1
		"sfama":
			_paga(g, a["c"])
			_recupera(g, a["n"])
		"accelera":
			var n := 2
			if a["tipo"] == "ed":
				G["mat"] -= 1
				if G["con"].has("muratura"):
					n = 3
			elif G["ceria"] > 0:
				G["ceria"] -= 1
			else:
				G["cibo"] -= 1
			_metti([{"f": "accelera", "g": g, "tipo": a["tipo"], "n": n}])
		"carovana":
			_parte_carovana(g, a["mat"])
		"converti":
			G["arg"] += (G["mat"] + G["cibo"]) * a["x"]
			G["mat"] = 0
			G["cibo"] = 0
		"terremoto":
			G["gemme"] -= 1
			_metti([{"f": "accelera", "g": g, "tipo": "", "n": 4}])
		"scarta_tipo":
			for da in ["mano", "entro"]:
				for i in G[da].size():
					if _ha_lato(G[da][i], "", a["ic"]):
						_scarta_carta(G[da][i])
						G[da].remove_at(i)
						G[a["r"]] += 1 if a["r"] == "cibo" else 2
						return
		"deposito":
			G["arg"] -= a["c"]
			G["fortuna"] += 1
			_dai(g, {a["p"]: 2 if a["p"] == "forti" else 1}, false)
			_log("%s deposita Oro nel Caveau: Fortuna %d." % [G["nome"], G["fortuna"]])
		"favore":
			G["gemme"] -= 1
			G["usi"]["favore"] = true
			_metti([{"f": "conoscenza_gratis", "g": g, "min": 1, "max": 2}])
		"maximilian":
			G["usi"]["maximilian"] = true
			G["fortuna"] -= 1
			G["mat"] += 5
		"banchetto":
			_banchetto(g)
		"grendil":
			G["usi"]["grendil_" + a["x"]] = true
			if a["x"] == "a":
				G["aut"] -= 1
				_prevedi(g, 2)
			else:
				G["aut"] -= 2
				_metti([{"f": "conoscenza_gratis", "g": g, "min": 1, "max": 2}])
		"abigail":
			G["usi"]["abigail"] = G["usi"].get("abigail", 0) + 1
			G["usi"]["abigail_r"] = true
			G["visti"].append(S["round"])
		"malveren":
			G["usi"]["malveren"] = true
			G["arg"] -= 6
			_metti([{"f": "conoscenza_gratis", "g": g, "min": 3, "max": 3}])
		"mallor":
			G["usi"]["mallor"] = true
			G["esenti"].append(a["id"])
			for x in S["minacce"]:
				if x["id"] == a["id"] and x["premio"]:
					x["premio"] = false
					_dai(g, Dati.ev(a["id"])["rp"])
		"esaltati":
			G["arg"] -= S["round"] * 2
			G["pop"] -= 1
			G["popmax"] -= 1
			G["esaltati"].append(a["o"])
			if a["o"] == "esa_pro":
				G["gemme"] -= 1
			elif a["o"] == "esa_con":
				for i in G["terr"].size():
					if Dati.LATI[G["terr"][i]["l"]].get("pro", false):
						_scarta_carta(G["terr"][i]["c"])
						G["terr"].remove_at(i)
						break
			_log("%s eleva una famiglia: %s." % [G["nome"], Dati.ev(a["id"])["n"]])
		"mercato_gemme":
			G["usi"]["gemme"] = true
			G["arg"] -= a["c"] * 2
			G["gemme"] += 4
			_log("%s compra 4 Gemme." % G["nome"])
		"mercenari":
			G["arg"] -= a["c"]
			_fronte(-a["n"])
		"coscrizione":
			G["pop"] -= 1
			_fronte(-1)
		"fronte_ciclo":
			_ciclo(a["i"])
		_:
			if a["k"].begins_with("al_"):
				_d_alleanza(g, a)
			else:
				_comune(g, a)

func _parte_carovana(g: int, m: int) -> void:
	var G: Dictionary = S["G"][g]
	var car: Dictionary = G["car"]
	car["stato"] = "viaggio"
	car["round"] = S["round"] + 1
	car["dann"] = false
	car["skariff"] = false
	if m == -1:
		car["mat"] = 0
		car["cibo"] = 4
		car["skariff"] = true
		G["usi"]["skariff"] = true
	elif m == -2 or m == -3:
		car["mat"] = 2
		car["cibo"] = 2
		if m == -2:
			for i in G["terr"].size():
				if G["terr"][i]["l"] == "convoglio":
					_scarta_carta(G["terr"][i]["c"])
					G["terr"].remove_at(i)
					break
		else:
			G["usi"]["spezie"] = true
	else:
		car["mat"] = m
		car["cibo"] = 4 - m
		G["mat"] -= m
		var da_vig: int = min(G["cibo_car"], 4 - m)
		G["cibo_car"] -= da_vig
		G["cibo"] -= 4 - m - da_vig
	_log("%s invia una Carovana." % G["nome"])

func _banchetto(g: int) -> void:
	var G: Dictionary = S["G"][g]
	if not G["usi"].has("banchetto_ok"):
		G["usi"]["roderick"] = true
	G["aut"] -= 3
	_recupera(g, 2)
	_log("%s tiene un Banchetto della Vittoria." % G["nome"])

func _impara(g: int, id: String) -> void:
	var G: Dictionary = S["G"][g]
	G["con"].append(id)
	_log("%s acquisisce la Conoscenza %s." % [G["nome"], Dati.CONOSCENZE[id]["n"]])
	match id:
		"prevedere": _prevedi(g, 3)
		"torri": G["forti"] += 2
		"assedio": G["det"] += 2
		"recluta": _metti([{"f": "consigliere", "g": g}])
		"jolly":
			G["mano"].append(Dati.JOLLY)
			_metti([{"f": "costruisci_jolly", "g": g}])
	if G["cons"].has("myrrha") and G["con"].size() % 2 == 0:
		_fronte(-1)
	if var_coop() and Dati.CONOSCENZE[id]["l"] == 3:
		_pr(2)

func _p_costruisci_jolly(p: Dictionary) -> void:
	var g: int = p["g"]
	var i: int = S["G"][g]["mano"].find(Dati.JOLLY)
	if i < 0:
		return
	_chiedi(g, "costruisci_jolly", "Costruisci il Jolly dei Serpens", [
		{"t": "Artigiano dei Serpens (posizione 4)", "a": {"l": "artigiano"}, "img": "c/d04_00"},
		{"t": "Cavalleria dei Serpens (posizione 3)", "a": {"l": "cav_serpens"}, "img": "c/d04_00"}])

func _d_costruisci_jolly(at: Dictionary, a: Dictionary) -> void:
	var G: Dictionary = S["G"][at["g"]]
	G["mano"].erase(Dati.JOLLY)
	_costruisci(at["g"], Dati.JOLLY, a["l"])

func _p_conoscenza_gratis(p: Dictionary) -> void:
	var op := []
	for id in _conoscenze_libere(p["g"], p["min"], p["max"]):
		var K: Dictionary = Dati.CONOSCENZE[id]
		op.append({"t": "%s - %s" % [K["n"], K["d"]], "a": {"id": id}, "img": "t/t%02d" % K["t"]})
	if op.is_empty():
		return
	_chiedi(p["g"], "conoscenza_gratis", "Scegli una Conoscenza gratis", op)

func _d_conoscenza_gratis(at: Dictionary, a: Dictionary) -> void:
	_impara(at["g"], a["id"])

func _p_accelera(p: Dictionary) -> void:
	var G: Dictionary = S["G"][p["g"]]
	var op := []
	for i in G["coda"].size():
		var x: Dictionary = G["coda"][i]
		if p["tipo"] == "" or Dati.LATI[x["l"]]["k"] == p["tipo"]:
			op.append({"t": "%s: da posizione %d a %d" % [Dati.LATI[x["l"]]["n"], x["pos"], x["pos"] - 1], "a": {"i": i}, "img": Dati.img_pezzo(x["c"], x["l"])})
	if op.is_empty() or p["n"] <= 0:
		return
	if op.size() == 1:
		_d_accelera({"g": p["g"], "p": p}, op[0]["a"])
		return
	op.append({"t": "Basta così", "a": {"i": -1}})
	_chiedi(p["g"], "accelera", "Fai avanzare la Coda: ancora %d Avanzamenti" % p["n"], op, {"p": p})

func _d_accelera(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	if a["i"] < 0:
		return
	S["G"][at["g"]]["coda"][a["i"]]["pos"] -= 1
	p["n"] -= 1
	_metti([p])
	_arrivi(at["g"])

# ================================================================ negoziazione

const MERCI := {"arg": "Oro", "mat": "Materiale", "cibo": "Provvista", "det": "Determinazione"}

func _p_negozia(p: Dictionary) -> void:
	## Prima scegli cosa dai, poi cosa chiedi; poi l'altro accetta o rifiuta.
	var g: int = p["g"]
	var j: int = p["j"]
	var G: Dictionary = S["G"][g]
	var J: Dictionary = S["G"][j]
	var op := []
	var coop := var_coop()
	if p["dai"].is_empty():
		for r in MERCI:
			if r == "det" and not coop:
				continue
			var q: int = G[r] / (2 if r == "arg" else 1)
			for n in ([1] if coop else [1, 2]):
				if q >= n:
					op.append({"t": "Dai %d %s" % [n, MERCI[r]], "a": {"dai": {"r": r, "n": n}}})
		for da in ["mano", "entro"]:
			for i in G[da].size():
				op.append(_op_carta(G[da][i], "Dai l'Impresa %s" % _nome_carta(G[da][i]), {"dai": {"carta": G[da][i], "da": da}}))
		if not coop:
			op.append({"t": "Non dare nulla", "a": {"dai": {"r": "", "n": 0}}})
		op.append({"t": "Annulla", "a": {"annulla": true}})
		_chiedi(g, "negozia", "Scambio con %s: cosa dai?" % J["nome"], op, {"p": p})
		return
	if p["ricevi"].is_empty():
		if p["dai"].has("carta"):
			for i in J["entro"].size():
				op.append(_op_carta(J["entro"][i], "Chiedi l'Impresa %s" % _nome_carta(J["entro"][i]), {"ricevi": {"carta": J["entro"][i], "da": "entro"}}))
		else:
			for r in MERCI:
				if r == "det" and not coop:
					continue
				var q: int = J[r] / (2 if r == "arg" else 1)
				for n in ([p["dai"]["n"]] if coop else [1, 2]):
					if q >= n and n > 0:
						op.append({"t": "Chiedi %d %s" % [n, MERCI[r]], "a": {"ricevi": {"r": r, "n": n}}})
			if not coop and p["dai"].get("n", 0) > 0:
				op.append({"t": "Non chiedere nulla in cambio", "a": {"ricevi": {"r": "", "n": 0}}})
		op.append({"t": "Annulla", "a": {"annulla": true}})
		_chiedi(g, "negozia", "Scambio con %s: cosa chiedi?" % J["nome"], op, {"p": p})
		return
	var testo := "%s propone a %s: dà %s, chiede %s." % [G["nome"], J["nome"], _testo_scambio(p["dai"]), _testo_scambio(p["ricevi"])]
	if J["ia"]:
		var ok := _ia_accetta(j, p)
		_log(testo + (" Accettato." if ok else " Rifiutato."))
		if ok:
			_scambia(g, j, p)
		return
	_chiedi(j, "accetta", testo + " Accetti?", [{"t": "Accetta lo scambio", "a": {"si": true}}, {"t": "Rifiuta", "a": {"si": false}}], {"p": p})

func _testo_scambio(x: Dictionary) -> String:
	if x.has("carta"):
		return "l'Impresa " + _nome_carta(x["carta"])
	if x.get("n", 0) == 0:
		return "nulla"
	return "%d %s" % [x["n"], MERCI[x["r"]]]

func _d_negozia(at: Dictionary, a: Dictionary) -> void:
	if a.has("annulla"):
		return
	var p: Dictionary = at["p"]
	if a.has("dai"):
		p["dai"] = a["dai"]
	else:
		p["ricevi"] = a["ricevi"]
	_metti([p])

func _d_accetta(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	if a["si"]:
		_scambia(p["g"], p["j"], p)
		_log("%s accetta lo scambio." % nome(p["j"]))
	else:
		_log("%s rifiuta lo scambio." % nome(p["j"]))

func _sposta(da: int, a: int, x: Dictionary) -> void:
	var D: Dictionary = S["G"][da]
	var A: Dictionary = S["G"][a]
	if x.has("carta"):
		var i: int = D[x["da"]].find(x["carta"])
		if i < 0:
			return
		D[x["da"]].remove_at(i)
		A["entro"].append(x["carta"])
	elif x.get("n", 0) > 0:
		var q: int = x["n"] * (2 if x["r"] == "arg" else 1)
		q = min(q, D[x["r"]])
		D[x["r"]] -= q
		A[x["r"]] += q

func _scambia(g: int, j: int, p: Dictionary) -> void:
	_sposta(g, j, p["dai"])
	_sposta(j, g, p["ricevi"])

func _ia_accetta(j: int, p: Dictionary) -> bool:
	var val := {"arg": 1.0, "mat": 1.3, "cibo": 1.2, "det": 1.1}
	var J: Dictionary = S["G"][j]
	if p["dai"].has("carta") or p["ricevi"].has("carta"):
		return var_coop()
	if var_coop():
		var r: String = p["ricevi"].get("r", "")
		return r == "" or J[r] >= (4 if r == "arg" else 2)
	var dare: float = val.get(p["ricevi"].get("r", ""), 0.0) * p["ricevi"].get("n", 0)
	var avere: float = val.get(p["dai"].get("r", ""), 0.0) * p["dai"].get("n", 0)
	return avere > dare + 0.05

# ================================================================ miglioramenti

func piano_miglioramento(g: int, p: String, reiner := false):
	## Come pagare il prossimo livello della Provincia p, oppure null se non si può.
	var G: Dictionary = S["G"][g]
	var lv: int = G["prov"][p]
	if lv >= 5:
		return null
	var R: Dictionary = Dati.REQUISITI[p][lv]
	if R.get("epica", false) and not S["epica"]:
		return null
	if R.has("con"):
		var n := 0
		for c in G["con"]:
			if Dati.CONOSCENZE[c]["p"] == p:
				n += 1
		if n < (1 if G["con"].has("universita") else R["con"]):
			return null
	if R.get("forti_o_gemma", false) and G["forti"] < 3 and G["gemme"] < 1:
		return null
	if R.has("unita") and unita(g) < R["unita"]:
		return null
	var usate := []
	var costo := {"mat": 0, "arg": 0, "gemme": 0, "pop": 0}
	var pop_gilda := 0
	var usa_reiner := false
	for ic in R["scarta"]:
		var serve: int = R["scarta"][ic]
		if ic == "campo" and lv <= 2 and S["solo"] and ha_premio(g, "fertili"):
			serve = 3
		if ic == "campo" and reiner and unita(g) >= 2:
			serve -= 4
			usa_reiner = true
		var semplici := 0
		for i in G["terr"].size():
			var L: Dictionary = Dati.LATI[G["terr"][i]["l"]]
			if serve > 0 and L.get("ic", "") == ic and not L.has("bonus") and not usate.has(i):
				usate.append(i)
				serve -= 1
				semplici += 1
				if G["terr"][i]["l"] == "gilda" and p == "cit":
					pop_gilda += 1
		for i in G["terr"].size():
			var L: Dictionary = Dati.LATI[G["terr"][i]["l"]]
			if serve > 0 and L.get("ic", "") == ic and L.has("bonus") and not usate.has(i):
				usate.append(i)
				serve -= 1
				var b: Dictionary = L["bonus"]
				var k: String = b.keys()[0]
				if serve > 0 and G[k] - costo[k] >= b[k]:
					costo[k] += b[k]
					serve -= 1
		for i in G["terr"].size():
			var t: Dictionary = G["terr"][i]
			if serve > 0 and t["l"] == "carta_trattato" and not usate.has(i) and Dati.ev(t.get("tr", "")).get("ic", []).has(ic):
				usate.append(i)
				serve -= 1
				if ic == "campo" and serve > 0 and G["mat"] - costo["mat"] >= 2:
					costo["mat"] += 2
					serve -= 1
		if ic == "campo" and serve > 0 and G["con"].has("contadini"):
			var doppi: int = min(serve, min(semplici, G["pop"] - costo["pop"]))
			costo["pop"] += doppi
			serve -= doppi
		if serve > 0 and (ic == "citta" or ic == "caserma"):
			for i in G["terr"].size():
				if serve > 0 and G["terr"][i]["l"] == "avamposto_c" and not usate.has(i):
					usate.append(i)
					serve -= 1
		if serve > 0 and not ic.begins_with("chiave"):
			for i in G["terr"].size():
				if serve > 0 and G["terr"][i]["l"] == "progetto" and not usate.has(i):
					usate.append(i)
					serve -= 2
		for i in G["terr"].size():
			if serve > 0 and G["terr"][i]["l"] == "artigiano" and not usate.has(i):
				if ic.begins_with("chiave"):
					if G["gemme"] - costo["gemme"] < 1:
						continue
					costo["gemme"] += 1
				usate.append(i)
				serve -= 1
		if serve > 0:
			return null
	var nomi := {}
	for i in usate:
		var n: String = Dati.LATI[G["terr"][i]["l"]]["n"]
		nomi[n] = nomi.get(n, 0) + 1
	var parti := []
	for n in nomi:
		parti.append("%d %s" % [nomi[n], n])
	if usa_reiner:
		parti.append("2 Unità con Reiner")
	for k in costo.keys():
		if costo[k] == 0:
			costo.erase(k)
	var testo := "scarti " + ", ".join(parti)
	if not costo.is_empty():
		testo += " e " + Dati.risorse(costo).replace("recuperi", "esaurisci")
	return {"usate": usate, "costo": costo, "testo": testo, "pop": pop_gilda, "reiner": usa_reiner}

func _migliora(g: int, p: String, reiner := false) -> void:
	var G: Dictionary = S["G"][g]
	var piano = piano_miglioramento(g, p, reiner)
	if piano == null:
		return
	_paga(g, piano["costo"])
	var u: Array = piano["usate"]
	u.sort()
	u.reverse()
	var usati := []
	for i in u:
		usati.append(G["terr"][i]["l"])
		_scarta_carta(G["terr"][i]["c"])
		G["terr"].remove_at(i)
	if piano["reiner"]:
		G["usi"]["reiner"] = true
		for k in 2:
			var x: Dictionary = G["eser"].pop_back()
			_scarta_carta(x["c"])
	_recupera(g, piano["pop"])
	G["prov"][p] += 1
	_log("%s migliora %s al livello %s." % [G["nome"], Dati.NOME_PROV[p], Dati.ROMANI[G["prov"][p]]])
	if usati.has("citta_f") and p == "cit":
		G["forti"] += 2
	if usati.has("vigneti") and p == "agr":
		G["cibo_car"] += 2
	if usati.has("caserma_f") and p == "mil" and G["pop"] > 0:
		_metti([{"f": "caserma_f", "g": g}])
	if p == "inf" and G["prov"][p] <= 2:
		var c: String = Dati.FAZIONI[G["fazione"]]["base"][G["prov"][p]]
		G["cons"][0] = c
		_metti([{"f": "arrivo", "g": g, "c": c}])

func _p_caserma_f(p: Dictionary) -> void:
	_chiedi(p["g"], "caserma_f", "Caserma Fortificata: esaurisci 1 Popolazione per 1 Fortificazione e 2 Determinazione?",
		[{"t": "Sì", "a": {"si": true}}, {"t": "No", "a": {"si": false}}])

func _d_caserma_f(at: Dictionary, a: Dictionary) -> void:
	if a["si"]:
		var G: Dictionary = S["G"][at["g"]]
		G["pop"] -= 1
		G["forti"] += 1
		G["det"] += 2

# ================================================================ consiglieri e alleati

func _p_arrivo(p: Dictionary) -> void:
	## Effetti immediati di un Consigliere appena ottenuto.
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var c: String = p["c"]
	if not p.get("inizio", false):
		_log("%s ottiene %s." % [G["nome"], Dati.CONSIGLIERI[c]["n"]])
	match c:
		"apex_s": _scelta_unita(g, ["arcieri", "saccheggiatori"])
		"apex_1": _scelta_unita(g, ["arcieri2", "inquisitori"])
		"apex_2": _scelta_unita(g, ["arcieri3", "balista"])
		"hadrian": G["forti"] += 5
		"ceria":
			_recupera(g, 1)
			G["ceria"] = 4
		"ember_s": _veli(g, "oscurita")
		"ember_1": _veli(g, "caos")
		"ember_2": _veli(g, "enigma")
		"calantha": G["eser"].append({"c": -1, "l": "cultisti"})
		"kih_s":
			if p.get("inizio", false):
				_carta_mercato(g)
		"valoria": _dai(g, {"gemme": 1, "arg": 2})
		"tahirah": _dai(g, {"arg": 4, "cibo": 2, "mat": 2, "gemme": 1})
		"ender_s": _scelta_dono(g, [{"aut": 2}, {"arg": 4, "aut": 1}])
		"ender_1": _scelta_dono(g, [{"aut": 2}, {"arg": 6, "gemme": 1}])
		"ender_2": _scelta_dono(g, [{"aut": 3}, {"arg": 6, "gemme": 1, "aut": 1}])
		"eadwulf": G["mat"] += 2
		"lor_s": G["fortuna"] = max(G["fortuna"], 1)
		"lor_1", "lor_2": _dai(g, {"arg": 10})
		"benedict": _dai(g, {"arg": 6})
		"serafina": _dai(g, {"cibo": 2})
		"kaelarian": G["forti"] += 2
		"rydian": _dai(g, {"cibo": 1, "mat": 1})
		"therosid":
			G["det"] += 2
			_fronte(-1)
		"myrrha": _fronte(-(G["con"].size() / 2))
	if Dati.CONSIGLIERI[c].get("com", false):
		G["eser"].append({"c": -1, "l": c})

func _scelta_unita(g: int, u: Array) -> void:
	var op := []
	for x in u:
		op.append({"t": "%s - %s" % [Dati.LATI[x]["n"], Dati.LATI[x]["d"]], "a": {"u": x}, "img": Dati.LATI[x]["img"]})
	_chiedi(g, "unita", "%s: scegli un'Unità per l'Esercito" % nome(g), op)

func _d_unita(at: Dictionary, a: Dictionary) -> void:
	S["G"][at["g"]]["eser"].append({"c": -1, "l": a["u"]})

func _scelta_dono(g: int, doni: Array) -> void:
	var op := []
	for d in doni:
		var t := Dati.risorse(d)
		if d.has("aut"):
			t = (t + ", " if t != "" else "") + "%d Autorità" % d["aut"]
		op.append({"t": t, "a": {"d": d}})
	_chiedi(g, "dono", "%s: scegli il dono del Clan" % nome(g), op)

func _d_dono(at: Dictionary, a: Dictionary) -> void:
	_dai(at["g"], a["d"], false)

func _veli(g: int, tipo: String) -> void:
	var n := 0
	var miei := []
	for r in range(max(S["round"], 1), S["ultimo"] + 1):
		var e: Dictionary = S["eventi"][r - 1]
		if e["coperto"] and e["velo"] == null and n < 2 and not e.get("fin", false):
			e["velo"] = {"g": g, "tipo": tipo, "pot": false}
			if not S["G"][g]["visti"].has(r):
				S["G"][g]["visti"].append(r)
			n += 1
	for e in S["eventi"]:
		if e["coperto"] and e["velo"] != null and e["velo"]["g"] == g and not e["velo"]["pot"]:
			miei.append(e)
	if not miei.is_empty():
		miei[0]["velo"]["pot"] = true
	_log("%s stende %d Veli sugli Eventi dell'Anno." % [nome(g), n])

func _carta_mercato(g: int) -> String:
	if S["mercato"].is_empty():
		S["mercato"] = S["mercato_scarti"]
		S["mercato_scarti"] = []
		_mescola(S["mercato"])
	if S["mercato"].is_empty():
		return ""
	var id: String = S["mercato"].pop_back()
	S["G"][g]["mercato"].append(id)
	return id

func _p_consigliere(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var F: Dictionary = Dati.FAZIONI[G["fazione"]]
	var op := []
	var lista: Array = F["consiglio"] + [F["com"]]
	var alleato: bool = p.get("alleato", false)
	if alleato:
		lista = Dati.ALLEATI.duplicate()
		if p.get("tutte", false):
			lista = []
			for f in Dati.ALLEATI_FAZIONE:
				lista.append_array(Dati.ALLEATI_FAZIONE[f])
		else:
			for f in S["cfg"].get("saga", {}).get("fazioni", []):
				if Dati.ALLEATI_FAZIONE.has(f):
					lista.append_array(Dati.ALLEATI_FAZIONE[f])
	var consiglio := 0
	for c in G["cons"]:
		if F["consiglio"].has(c):
			consiglio += 1
	for c in lista:
		if G["cons"].has(c):
			continue
		if not alleato and c != F["com"] and consiglio >= 2:
			continue
		var C: Dictionary = Dati.CONSIGLIERI[c]
		op.append({"t": "%s - %s" % [C["n"], C["d"]], "a": {"c": c}, "img": C["img"]})
	if op.is_empty():
		return
	_chiedi(g, "consigliere", "%s: scegli %s" % [G["nome"], "un Alleato" if alleato else "un Consigliere"], op)

func _d_consigliere(at: Dictionary, a: Dictionary) -> void:
	S["G"][at["g"]]["cons"].append(a["c"])
	_metti([{"f": "arrivo", "g": at["g"], "c": a["c"]}])

# ================================================================ entroterra e postura

func _p_entroterra(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var tutte: Array = G["entro"] + G["mano"]
	G["entro"] = tutte
	G["mano"] = []
	if tutte.size() <= posti_entroterra(g):
		return
	var op := []
	var visti := {}
	for i in tutte.size():
		if not visti.has(tutte[i]):
			visti[tutte[i]] = true
			op.append(_op_carta(tutte[i], "Scarta %s" % _nome_carta(tutte[i]), {"i": i}))
	var n: int = tutte.size() - posti_entroterra(g)
	_chiedi(g, "entroterra", "Entroterra pieno: scarta %d %s" % [n, "Impresa" if n == 1 else "Imprese"], op, {"p": p})

func _d_entroterra(at: Dictionary, a: Dictionary) -> void:
	var G: Dictionary = S["G"][at["g"]]
	_scarta_carta(G["entro"][a["i"]])
	G["entro"].remove_at(a["i"])
	_metti([at["p"]])

func _p_postura(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var op := []
	var bonus := {"agr": "Provviste", "cit": "Oro e un'Impresa", "ris": "Materiale e Argento"}
	for pr in ["agr", "cit", "ris"]:
		op.append({"t": "Lavoro su %s: più %s al Raccolto" % [Dati.NOME_PROV[pr], bonus[pr]], "a": {"s": "lavoro", "dove": pr}, "img": "t/t66"})
	if G["con"].has("caverne"):
		op.append({"t": "Lavoro sulle Caverne: 1 Gemma e 1 Oro al Raccolto", "a": {"s": "lavoro", "dove": "caverne"}, "img": "t/t45"})
	if G["cons"].has("roderick"):
		op.append({"t": "Lavoro su Roderick: 1 Autorità e 1 Argento al Raccolto", "a": {"s": "lavoro", "dove": "roderick"}, "img": "c/d29_05"})
	op.append({"t": "Difesa: +%d Difesa contro le Invasioni, +1 Marchio in difesa" % (10 if G["prov"]["mil"] >= 4 else 5), "a": {"s": "difesa", "dove": ""}, "img": "t/t64"})
	if unita(g) >= 2:
		op.append({"t": "Attacco: Campagne con le tue Unità (+2 Difesa)", "a": {"s": "attacco", "dove": ""}, "img": "t/t65"})
	_chiedi(g, "postura", "%s: scegli la Postura (segreta)" % G["nome"], op, {"segreta": true})

func _d_postura(at: Dictionary, a: Dictionary) -> void:
	var G: Dictionary = S["G"][at["g"]]
	G["postura"] = a["s"]
	G["dove"] = a["dove"]

# ================================================================ eventi: campagne

func _p_rivela(_p: Dictionary) -> void:
	S["fase"] = "eventi"
	var passi := []
	var ord := ordine_rango()
	var nomi := {"lavoro": "Lavoro", "difesa": "Difesa", "attacco": "Attacco"}
	for g in ord:
		_log("%s è in Postura di %s." % [nome(g), nomi[S["G"][g]["postura"]]])
		if S["G"][g]["postura"] == "attacco":
			passi.append({"f": "campagne", "g": g})
	for g in ord:
		passi.append({"f": "carovana", "g": g})
	passi.append({"f": "carte_evento"})
	passi.append({"f": "evento"})
	if var_eg():
		passi.append({"f": "opportunita"})
	if S["solo"]:
		passi.append({"f": "carta_fronte"})
	passi.append({"f": "raccolto"})
	_metti(passi)

func _dado_unita(g: int, l: String, difesa_campagna := false) -> String:
	if l == "":
		return "grigio"
	var d: String = Dati.LATI[l]["dado"]
	var G: Dictionary = S["G"][g]
	if (l == "cavalleria" or l == "cav_serpens" or l == "cav_leggera") and G["con"].has("cavalleria"):
		d = "rosso"
	if l == "spadaccini" and ha_premio(g, "acciaio"):
		d = "rosso"
	if l == "idris" and difesa_campagna:
		d = "rosso"
	return d

func _migliori(g: int, n: int, difesa := false) -> Array:
	## Indici delle n Unità con i dadi migliori.
	var G: Dictionary = S["G"][g]
	var val := {"rosso": 3, "blu": 2, "verde": 1, "grigio": 0}
	var idx := range(G["eser"].size())
	idx.sort_custom(func(a, b): return val[_dado_unita(g, G["eser"][a]["l"], difesa)] > val[_dado_unita(g, G["eser"][b]["l"], difesa)])
	return idx.slice(0, n)

func _p_campagne(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var op := []
	if unita(g) >= 2:
		if G["con"].has("assedio"):
			for x in S["minacce"]:
				var E: Dictionary = Dati.ev(x["id"])
				if unita(g) >= (4 if E["doppia"] else 2):
					var t := "Campagna%s contro %s (Vittoria con %d+, Pareggio con %d+" % [" Doppia" if E["doppia"] else "", E["n"], E["v"], E["p"]]
					if E.has("ok"):
						t += ", Strage con %d+" % E["ok"]
					op.append({"t": t + ")", "a": {"k": "carta", "id": x["id"]}, "img": E["img"]})
		if not var_coop():
			for j in S["G"].size():
				if j != g and (S["G"][j]["entro"].size() > 0 or (S["G"][j]["car"]["stato"] == "viaggio" and S["G"][j]["car"]["mat"] + S["G"][j]["car"]["cibo"] > 0)):
					op.append({"t": "Campagna contro l'Entroterra di %s" % nome(j), "a": {"k": "entro", "j": j}, "img": "t/t65"})
		if S["solo"]:
			op.append({"t": "Campagna sul Fronte (Vittoria con 5+)", "a": {"k": "fronte"}, "img": "t/t51"})
			for x in G["coda"]:
				if x["l"] == "predoni":
					op.append({"t": "Campagna contro i Predoni (Vittoria con 4+)", "a": {"k": "predoni"}, "img": "c/d23_06"})
					break
		if var_coop():
			var s: Array = [8, 5] if S["round"] <= 5 else [9, 6]
			for l in range(1, 5):
				var C: Dictionary = S["coop"]["corsie"][l - 1]
				if C["usata"]:
					op.append({"t": "Campagna sul Fronte, corsia %d (Vittoria con %d+, Strage con %d+)%s" % [l, s[1], s[0], " - Assediante: %s" % Dati.BES[C["bes"]]["n"] if C["bes"] != "" else ""], "a": {"k": "fronte_coop", "l": l}, "img": "co/sarrukar"})
	op.append({"t": "Fine delle Campagne", "a": {"k": "fine"}})
	_chiedi(g, "campagne", "%s: Campagne (Unità pronte: %d)" % [G["nome"], unita(g)], op, {"p": p})

func _d_campagne(at: Dictionary, a: Dictionary) -> void:
	var g: int = at["g"]
	if a["k"] == "fine":
		return
	_metti([at["p"]])
	var n := 2
	if a["k"] == "carta" and Dati.ev(a["id"])["doppia"]:
		n = 4
	_metti([{"f": "scegli_unita", "g": g, "n": n, "scelte": [], "poi": a, "att": true}])

func _p_scegli_unita(p: Dictionary) -> void:
	## Si scelgono una per una le Unità che vanno in Campagna (o che difendono).
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	if p["scelte"].size() >= p["n"]:
		_avvia_tiro(p)
		return
	var op := []
	if p["scelte"].is_empty():
		op.append({"t": "Le migliori (scelta automatica)", "a": {"tutte": true}})
	if p.get("muro", 0) > 0 and p["scelte"].is_empty():
		var d: String = Dati.MURO["dado"][p["muro"]]
		op.append({"t": "I dadi del Muro (2 dadi %s)" % d, "a": {"muro": true}})
	var visti := {}
	for i in G["eser"].size():
		if p["scelte"].has(i):
			continue
		var l: String = G["eser"][i]["l"]
		if visti.has(l):
			continue
		visti[l] = true
		op.append({"t": "%s (dado %s)" % [Dati.LATI[l]["n"], _dado_unita(g, l, not p["att"])], "a": {"i": i}, "img": Dati.img_pezzo(G["eser"][i]["c"], l)})
	if not p["att"]:
		op.append({"t": "Un dado grigio", "a": {"i": -1}})
	if op.size() <= 1 and p["att"]:
		_d_scegli_unita({"g": g, "p": p}, {"tutte": true})
		return
	var cosa := "la Campagna" if p["att"] else "la difesa"
	_chiedi(g, "scegli_unita", "%s: scegli le Unità per %s (%d di %d)" % [G["nome"], cosa, p["scelte"].size() + 1, p["n"]], op, {"p": p})

func _d_scegli_unita(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	var g: int = at["g"]
	if a.get("tutte", false):
		var best := _migliori(g, p["n"], not p["att"])
		for i in best:
			if not p["scelte"].has(i):
				p["scelte"].append(i)
		while p["scelte"].size() < p["n"]:
			p["scelte"].append(-1)
	elif a.get("muro", false):
		p["dadi_muro"] = true
		p["scelte"] = [-2, -2]
	else:
		p["scelte"].append(a["i"])
	_metti([p])

func _avvia_tiro(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var u := []
	var dadi := []
	var idx: Array = p["scelte"].duplicate()
	if p.get("dadi_muro", false):
		var d: String = Dati.MURO["dado"][p["muro"]]
		dadi = [d, d]
		u = ["", ""]
		idx = []
	for i in idx:
		if i >= 0:
			u.append(G["eser"][i]["l"])
			dadi.append(_dado_unita(g, G["eser"][i]["l"], not p["att"]))
		else:
			u.append("")
			dadi.append("grigio")
	var poi: Dictionary = p["poi"]
	if p["att"]:
		var ord := []
		for i in idx:
			if i >= 0:
				ord.append(i)
		ord.sort()
		ord.reverse()
		for i in ord:
			var x: Dictionary = G["eser"][i]
			var pos := 3
			if x["l"] == "cav_leggera" and G["con"].has("cavalleria"):
				pos = 2
			G["coda"].append({"c": x["c"], "l": x["l"], "pos": pos, "rit": true})
			G["eser"].remove_at(i)
		G["campagne"] += p["n"] / 2
		G["max_campagne"] = max(G["max_campagne"], G["campagne"])
		if u.has("saccheggiatori"):
			G["sacco"] = true
	var b := 0
	if p["att"]:
		b += 1 if G["con"].has("tiro_att") else 0
		if u.has("spettro") and S["eventi"][S["round"] - 1]["velo"] != null:
			b += 2
		if u.has("portabandiera") and u.has("spadaccini"):
			b += 1
		if poi["k"] == "fronte_coop" and S["coop"]["corsie"][poi["l"] - 1]["add"] == "armi":
			b += 1
	else:
		b += (1 if G["con"].has("tiro_dif") else 0) + (1 if G["postura"] == "difesa" else 0)
		if u.has("scudi") and (u.has("picchieri") or u.has("picchieri_b")):
			b += 1
		if u.has("gideon"):
			b += G["fortuna"] / 2
		if u.has("cultisti"):
			b += stenti(g) / 2
		b += p.get("bonus_extra", 0)
	_metti([{"f": "tiro", "g": g, "u": u, "dadi": dadi, "bonus": b, "det": 0, "birra": false, "horam": false, "mont": false, "poi": poi, "att": p["att"], "serve": p.get("serve", -1), "unita_idx": idx, "dadi_muro": p.get("dadi_muro", false)}])

func _bonus_unita(u: Array, dadi: Array) -> int:
	var b := 0
	if u.has("velor"):
		b -= 1
	var cing := u.count("cinghiali")
	if cing >= 2 or (cing >= 1 and u.has("horam")):
		b += cing
	if u.has("cav_dorato"):
		for i in dadi.size():
			if u[i] != "cav_dorato" and dadi[i] == "verde":
				dadi[i] = "blu"
				break
			if u[i] != "cav_dorato" and dadi[i] == "blu":
				dadi[i] = "rosso"
				break
	return b

func _p_tiro(p: Dictionary) -> void:
	## Preparazione di un tiro del giocatore: Determinazione, Birrificio, Horam, Montanari.
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var op := [{"t": "Tira i dadi (%s)%s" % [", ".join(p["dadi"]), (" con +%d" % (p["bonus"] + p["det"])) if p["bonus"] + p["det"] != 0 else ""], "a": {"k": "tira"}}]
	if G["det"] > 0:
		op.append({"t": "Usa 1 Determinazione: +1 Marchio (ne hai %d)" % G["det"], "a": {"k": "det"}})
	if G["con"].has("birrificio") and not p["birra"] and G["cibo"] > 0:
		op.append({"t": "Birrificio: 1 Provvista per +2 Marchi", "a": {"k": "birra"}})
	if p["u"].has("horam") and not p["horam"] and G["pop"] > 0:
		op.append({"t": "Horam: esaurisci 1 Popolazione per +2 Marchi", "a": {"k": "horam"}})
	if p["u"].has("montanari") and not p["mont"] and G["pop"] > 0:
		op.append({"t": "Montanari: esaurisci 1 Popolazione per tirare un dado rosso (la recuperi se vinci)", "a": {"k": "mont"}})
	var cosa := "attacco" if p["att"] else "difesa"
	var serve: int = p.get("serve", -1)
	_chiedi(g, "tiro", "%s: tiro di %s%s" % [G["nome"], cosa, (" - l'avversario ha %d" % serve) if serve >= 0 else ""], op, {"p": p})

func _d_tiro(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	var g: int = at["g"]
	var G: Dictionary = S["G"][g]
	match a["k"]:
		"det":
			G["det"] -= 1
			p["det"] += 1
			_metti([p])
			return
		"birra":
			G["cibo"] -= 1
			p["birra"] = true
			p["bonus"] += 2
			_metti([p])
			return
		"horam":
			G["pop"] -= 1
			p["horam"] = true
			p["bonus"] += 2
			_metti([p])
			return
		"mont":
			G["pop"] -= 1
			p["mont"] = true
			var i: int = p["u"].find("montanari")
			p["dadi"][i] = "rosso"
			_metti([p])
			return
	var dadi: Array = p["dadi"].duplicate()
	if p["det"] > 0:
		for i in p["u"].size():
			if p["u"][i] == "berserker" or p["u"][i] == "berserker_al":
				dadi[i] = "rosso"
	var b: int = p["bonus"] + p["det"] + _bonus_unita(p["u"], dadi)
	var tattiche: bool = S["solo"] and ha_premio(g, "tattiche")
	var tot: int = _tira(dadi, "%s tira" % G["nome"], p["u"].has("balista") or p["u"].has("balista_al"), tattiche) + b
	if b != 0:
		_log("Con i modificatori: %d Marchi." % tot)
	call("_r_" + p["poi"]["k"], g, tot, p)

func _restituisci_det(g: int, p: Dictionary) -> void:
	S["G"][g]["det"] += p["det"]

func _montanari(g: int, p: Dictionary, vinto: bool) -> void:
	if p.get("mont", false) and vinto:
		_recupera(g, 1)

func _tira(dadi: Array, chi: String, balista := false, tattiche := false) -> int:
	var tot := 0
	var facce := []
	for d in dadi:
		var f: int = Dati.DADI[d][_caso(6)]
		var rit := false
		if tattiche and f < 0:
			f = 2
		elif f < 0 or (balista and f <= 1):
			var f2: int = Dati.DADI[d][_caso(6)]
			if f2 == -2:
				f2 = 1
			elif f2 == -1:
				f2 = 0
			if f >= 0:
				f2 = max(f, f2)
			f = f2
			rit = true
		facce.append({"d": d, "v": f, "rit": rit})
		tot += f
	S["tiri"].append({"chi": chi, "facce": facce, "tot": tot, "n": S["n"]})
	if S["tiri"].size() > 8:
		S["tiri"].pop_front()
	_log("%s: %d Marchi." % [chi, tot])
	return tot

func _vittoria_attacco(g: int, j := -1) -> void:
	var G: Dictionary = S["G"][g]
	if G["fazione"] == "ender":
		G["usi"]["banchetto_ok"] = true
	if var_eg() and not S["solo"]:
		if S["forza"] == -1:
			S["forza"] = g
			G["forza"] = true
			_log("%s conquista la Prova di Forza." % G["nome"])
		elif S["forza"] >= 0 and S["forza"] == j and j != g:
			S["G"][j]["forza"] = false
			S["forza"] = g
			G["forza"] = true
			_log("%s strappa la Prova di Forza a %s." % [G["nome"], nome(j)])

func _r_carta(g: int, tot: int, p: Dictionary) -> void:
	var id: String = p["poi"]["id"]
	var E: Dictionary = Dati.ev(id)
	var G: Dictionary = S["G"][g]
	var x = null
	for m in S["minacce"]:
		if m["id"] == id:
			x = m
	if x == null:
		return
	var doppio: bool = p["u"].has("velor")
	if tot >= E["v"]:
		var strage: bool = E.has("ok") and tot >= E["ok"]
		_log("%s contro %s!" % ["Strage" if strage else "Vittoria", E["n"]])
		_dai(g, E["rv"])
		if x["premio"]:
			_dai(g, _raddoppia(E["rp"]) if doppio else E["rp"])
		S["minacce"].erase(x)
		_vittoria_attacco(g)
		_montanari(g, p, true)
		if var_eg() or var_coop():
			G["vinte"].append(id)
			if var_eg() or not strage:
				S["sparse"] += 1
				_log("Le forze Sarrukar si disperdono: +2 Minaccia per tutti.")
			if var_eg() and strage:
				_metti([{"f": "accelera", "g": g, "tipo": "un", "n": 4 if S["round"] > 6 else 2}])
			if var_eg() and S["solo"] and strage and S["forza"] == -1:
				S["forza"] = 0
				G["forza"] = true
		if p["u"].has("inquisitori"):
			_metti([{"f": "conoscenza_gratis", "g": g, "min": 1, "max": 1}])
		if G["cons"].has("thora") and not G["usi"].has("thora"):
			G["usi"]["thora"] = true
			G["terr"].append({"c": -1, "l": "avamposto_c"})
	elif tot >= E["p"]:
		_log("Pareggio contro %s." % E["n"])
		if x["premio"]:
			x["premio"] = false
			_dai(g, _raddoppia(E["rp"]) if doppio else E["rp"])
		else:
			_dai(g, E["rs"])
	else:
		_log("Sconfitta contro %s." % E["n"])
		_dai(g, _raddoppia(E["rs"]) if doppio else E["rs"])

func _raddoppia(d: Dictionary) -> Dictionary:
	var r := {}
	for k in d:
		r[k] = d[k] if (k == "gemme" or k == "pr") else d[k] * 2
	return r

func _r_fronte(g: int, tot: int, p: Dictionary) -> void:
	if tot >= 5:
		_log("Vittoria sul Fronte!")
		_montanari(g, p, true)
		_fronte(-2 if p["u"].has("drayth") else -1)
		_vittoria_attacco(g)
		_metti([{"f": "bottino", "g": g, "j": -1, "garrick": p["u"].has("garrick")}])
	else:
		_log("Sconfitta sul Fronte.")
		_dai(g, {"arg": 2, "det": 1})

func _r_predoni(g: int, tot: int, p: Dictionary) -> void:
	var G: Dictionary = S["G"][g]
	if tot >= 4:
		_montanari(g, p, true)
		for x in G["coda"]:
			if x["l"] == "predoni":
				G["coda"].erase(x)
				break
		_log("I Predoni sono scacciati.")
	else:
		_dai(g, {"arg": 2, "det": 1})

func _r_entro(g: int, tot: int, p: Dictionary) -> void:
	## L'attaccante ha tirato: ora tocca al difensore scegliere Unità e Determinazione.
	var j: int = p["poi"]["j"]
	var poi := {"k": "entro_dif", "a": g, "tot": tot, "garrick": p["u"].has("garrick"), "mont": p.get("mont", false)}
	_metti([{"f": "scegli_unita", "g": j, "n": 2, "scelte": [], "poi": poi, "att": false, "serve": tot}])

func _r_entro_dif(j: int, dif: int, p: Dictionary) -> void:
	var g: int = p["poi"]["a"]
	var tot: int = p["poi"]["tot"]
	var J: Dictionary = S["G"][j]
	if tot > dif:
		_log("%s vince la Campagna contro %s (%d a %d)." % [nome(g), J["nome"], tot, dif])
		_montanari(g, {"mont": p["poi"]["mont"]}, true)
		_vittoria_attacco(g, j)
		_metti([{"f": "bottino", "g": g, "j": j, "garrick": p["poi"]["garrick"]}])
	else:
		_log("%s respinge la Campagna di %s (%d a %d)." % [J["nome"], nome(g), dif, tot])
		_montanari(j, p, true)
		_dai(g, {"arg": 2, "det": 1})
		var t := _tira(["grigio", "grigio"], "Tributo dei mercanti a %s" % J["nome"])
		J["arg"] += t

func _p_bottino(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var j: int = p["j"]
	var op := []
	var carte: Array = S["fronte"]["entro"] if j < 0 else S["G"][j]["entro"]
	if j >= 0:
		var car: Dictionary = S["G"][j]["car"]
		if car["stato"] == "viaggio" and car["mat"] + car["cibo"] > 0:
			op.append({"t": "Saccheggia fino a 2 risorse dalla Carovana di %s" % nome(j), "a": {"k": "carovana"}})
	var gratis: bool = G["con"].has("conquistatore")
	for i in carte.size():
		var c: int = carte[i]
		op.append(_op_carta(c, "Prendi %s nel tuo Entroterra" % _nome_carta(c), {"k": "prendi", "i": i}))
		if gratis or G["pop"] > 0:
			for l in Dati.lati_carta(c):
				if l != "":
					op.append(_op_carta(c, "Prendi e costruisci %s%s" % [Dati.LATI[l]["n"], "" if gratis else " (1 Popolazione)"], {"k": "costruisci", "i": i, "l": l}))
	if j < 0:
		op.append({"t": "Non prendere nulla", "a": {"k": "niente"}})
	if op.is_empty():
		return
	_chiedi(g, "bottino", "%s: scegli il bottino" % G["nome"], op, {"p": p})

func _d_bottino(at: Dictionary, a: Dictionary) -> void:
	var g: int = at["g"]
	var G: Dictionary = S["G"][g]
	var j: int = at["p"]["j"]
	match a["k"]:
		"carovana":
			var car: Dictionary = S["G"][j]["car"]
			for i in 2:
				if car["cibo"] > 0:
					car["cibo"] -= 1
					G["cibo"] += 1
				elif car["mat"] > 0:
					car["mat"] -= 1
					G["mat"] += 1
			car["dann"] = true
			_log("%s saccheggia la Carovana di %s." % [G["nome"], nome(j)])
		"prendi", "costruisci":
			var carte: Array = S["fronte"]["entro"] if j < 0 else S["G"][j]["entro"]
			var c: int = carte[a["i"]]
			if j < 0:
				carte[a["i"]] = _pesca_carta()
			else:
				carte.remove_at(a["i"])
			_ottieni_carta(g, c, a.get("l", ""), at["p"]["garrick"])
			_log("%s conquista %s." % [G["nome"], _nome_carta(c)])

func _ottieni_carta(g: int, c: int, l: String, garrick: bool) -> void:
	var G: Dictionary = S["G"][g]
	if l == "":
		G["entro"].append(c)
		if G["entro"].size() > posti_entroterra(g):
			_scarta_carta(G["entro"][0])
			G["entro"].remove_at(0)
		return
	if not G["con"].has("conquistatore"):
		G["pop"] -= 1
	if garrick:
		_entra(g, {"c": c, "l": l})
	else:
		_costruisci(g, c, l)

# ================================================================ eventi: carovane

func _p_carovana(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var car: Dictionary = G["car"]
	if car["stato"] != "viaggio" or car["round"] != S["round"]:
		return
	if car["skariff"]:
		car["stato"] = "casa"
		G["cibo"] += car["cibo"]
		_recupera(g, 2)
		_log("La Carovana di Skariff torna: %d Provviste e 2 Popolazione." % car["cibo"])
		car["cibo"] = 0
		return
	var op := []
	if opp_attiva("domanda") and car["cibo"] >= 2:
		op.append({"t": "Domanda di Provviste: scarta 2 Provviste della Carovana per 2 Oro e 1 Argento", "a": {"k": "domanda"}, "img": "c/d64_06"})
	if not car["dann"] and not p.get("domanda", false):
		for id in S["opp"]:
			if Dati.ev(id).get("opp", "") == "trattato":
				op.append({"t": "Trattato Carovaniero, Accordo Commerciale: 3 Oro e 1 Gemma invece dei dadi", "a": {"k": "affare", "id": id}, "img": Dati.ev(id)["img"]})
				op.append({"t": "Trattato Carovaniero, Alleanza: la carta va nel Territorio come requisito", "a": {"k": "alleanza", "id": id}, "img": Dati.ev(id)["img"]})
	if op.is_empty():
		_tiro_carovana(g)
		return
	op.append({"t": "Tira i dadi della Carovana", "a": {"k": "tira"}})
	_chiedi(g, "carovana", "%s: la Carovana è tornata" % G["nome"], op, {"p": p})

func _d_carovana(at: Dictionary, a: Dictionary) -> void:
	var g: int = at["g"]
	var G: Dictionary = S["G"][g]
	var car: Dictionary = G["car"]
	var p: Dictionary = at["p"]
	match a["k"]:
		"domanda":
			car["cibo"] -= 2
			G["arg"] += 5
			p["domanda"] = true
			_metti([p])
		"affare", "alleanza":
			car["mat"] = 0
			car["cibo"] = 0
			S["opp"].erase(a["id"])
			if a["k"] == "affare":
				_dai(g, {"arg": 6, "gemme": 1})
			else:
				G["terr"].append({"c": -1, "l": "carta_trattato", "tr": a["id"]})
				_log("%s stringe un'Alleanza commerciale." % G["nome"])
			_fine_carovana(g, true)
		"tira":
			_tiro_carovana(g)

func _tiro_carovana(g: int) -> void:
	var G: Dictionary = S["G"][g]
	var car: Dictionary = G["car"]
	var dadi := []
	var b := 0
	for i in car["cibo"]:
		if G["cons"].has("serafina"):
			dadi.append("rosso")
			b += 1
		else:
			dadi.append("blu")
		if S["solo"] and ha_premio(g, "provviste"):
			b += 1
	for i in car["mat"]:
		dadi.append("verde")
		if S["solo"] and ha_premio(g, "materiali"):
			b += 1
	if car["dann"]:
		dadi.append("grigio")
		dadi.append("grigio")
	var t := (_tira(dadi, "Carovana di %s" % G["nome"]) + b) if not dadi.is_empty() else 0
	G["arg"] += t
	_log("La Carovana di %s rende %s." % [G["nome"], Dati.oro(t)])
	_fine_carovana(g, not car["dann"])

func _fine_carovana(g: int, integra: bool) -> void:
	var G: Dictionary = S["G"][g]
	var car: Dictionary = G["car"]
	car["stato"] = "casa"
	car["mat"] = 0
	car["cibo"] = 0
	car["dann"] = false
	var op := []
	if G["rotte"].size() < 4:
		for r in Dati.ROTTE:
			if S["rotte"].get(r, 0) > 0 and not (r == "gemma" and G["rotte"].has("gemma")):
				op.append({"t": "Nuova Rotta: %s" % Dati.ROTTE[r]["n"], "a": {"r": r}, "img": "t/t%02d" % Dati.ROTTE[r]["t"]})
	if op.is_empty():
		_carovana_completa(g, integra)
		return
	op.append({"t": "Nessuna nuova Rotta", "a": {"r": ""}})
	_chiedi(g, "rotta", "%s: scegli una Rotta Commerciale" % G["nome"], op, {"integra": integra})

func _d_rotta(at: Dictionary, a: Dictionary) -> void:
	if a["r"] != "":
		S["G"][at["g"]]["rotte"].append(a["r"])
		S["rotte"][a["r"]] -= 1
	_carovana_completa(at["g"], at["integra"])

func _premio_rotta(g: int, r: String) -> void:
	match r:
		"vista": _prevedi(g, 1, S["round"] + 1)
		"forte": _dai(g, {"forti": 1, "det": 1}, false)
		"oro": _dai(g, {"arg": 4}, false)
		"pop": _dai(g, {"pop": 1}, false)
		"gemma": _dai(g, {"gemme": 1}, false)
		"pr": _pr(1)

func _carovana_completa(g: int, integra: bool) -> void:
	var G: Dictionary = S["G"][g]
	for r in G["rotte"]:
		_premio_rotta(g, r)
	for t in G["terr"]:
		match t["l"]:
			"rotta_a": _dai(g, {"forti": 1, "det": 1}, false)
			"rotta_v": _prevedi(g, 1, S["round"] + 1)
			"rotta_e": G["arg"] += 4
			"rotta_u": _recupera(g, 1)
	if G["con"].has("gemme"):
		_dai(g, {"arg": 2, "gemme": 1}, false)
	if G["cons"].has("valoria"):
		G["arg"] += min(G["gemme"], 6)
	if G["cons"].has("eadwulf"):
		G["aut"] = min(6, G["aut"] + 1)
	if G["cons"].has("rydian"):
		G["arg"] += 2
		_fronte(-1)
	if G["fazione"] == "ender" and integra:
		G["usi"]["banchetto_ok"] = true

# ================================================================ eventi: carte e Evento dell'Anno

func _p_carte_evento(_p: Dictionary) -> void:
	var passi := []
	var ord := ordine_rango()
	if S["round"] == 3:
		_log("Avanzamento del Regno: ogni giocatore ottiene un Consigliere.")
		for g in ord:
			passi.append({"f": "consigliere", "g": g})
		if S["solo"]:
			passi.append({"f": "consigliere", "g": 0, "alleato": true})
			if ha_premio(0, "alleati"):
				passi.append({"f": "consigliere", "g": 0, "alleato": true, "tutte": true})
		if var_coop():
			_catapulte_arrivano()
	elif S["round"] == 6:
		_log("Fine dell'Era: Missioni e nuovi Consiglieri.")
		if var_coop() and S["coop"]["dif"] == "assediante":
			_assedianti()
		for g in ord:
			passi.append({"f": "missione", "g": g})
			passi.append({"f": "consigliere", "g": g})
		if S["epica"]:
			passi.append({"f": "era_due"})
	_metti(passi)

func _p_era_due(_p: Dictionary) -> void:
	for i in Dati.CARTE.size():
		if Dati.CARTE[i][3]:
			for k in Dati.CARTE[i][2]:
				S["mazzo"].append(i)
	S["mazzo"].append_array(S["scarti"])
	S["scarti"] = []
	_mescola(S["mazzo"])
	if S["solo"]:
		S["fronte"]["mazzo"].append_array(S["fronte"]["scarti"])
		S["fronte"]["scarti"] = []
		_mescola(S["fronte"]["mazzo"])
	_log("Era II: entrano nel mazzo Fondamenta, Nuclei e Chiavi di Volta.")

func missione_ok(g: int) -> bool:
	var G: Dictionary = S["G"][g]
	var R: Dictionary = Dati.MISSIONI[G["missione"]]["req"]
	for p in R.get("prov", {}):
		if G["prov"][p] < R["prov"][p]:
			return false
	for c in R.get("con", []):
		if not G["con"].has(c):
			return false
	if G["forti"] < R.get("forti", 0) or G["max_campagne"] < R.get("campagne", 0) or G["max_extra"] < R.get("extra", 0) or G["rotte"].size() < R.get("rotte", 0):
		return false
	if R.has("prospere"):
		var n := 0
		for t in G["terr"]:
			if Dati.LATI[t["l"]].get("pro", false):
				n += 1
		if n < R["prospere"]:
			return false
	if R.has("cavalli"):
		var n := 0
		for u in G["eser"]:
			if u["l"] == "cavalleria" or u["l"] == "cav_serpens" or u["l"] == "cav_leggera":
				n += 1
		if n < R["cavalli"]:
			return false
	return true

func _p_missione(p: Dictionary) -> void:
	var g: int = p["g"]
	if S["G"][g]["missione"] < 0:
		return
	var ok := missione_ok(g)
	var n: String = Dati.MISSIONI[S["G"][g]["missione"]]["n"]
	S["G"][g]["missione_fatta"] = ok
	if not ok:
		_log("%s non ha compiuto la Missione %s." % [nome(g), n])
		return
	_log("%s ha compiuto la Missione %s!" % [nome(g), n])
	if S["G"][g]["cultura"]:
		_dai(g, {"gemme": 1})
	_chiedi(g, "premio", "%s: premio della Missione" % nome(g), [
		{"t": "5 Oro", "a": {"d": {"arg": 10}}}, {"t": "2 Provviste e 2 Materiali", "a": {"d": {"cibo": 2, "mat": 2}}}, {"t": "Recupera 2 Popolazione", "a": {"d": {"pop": 2}}}])

func _d_premio(at: Dictionary, a: Dictionary) -> void:
	_dai(at["g"], a["d"])

func _p_evento(_p: Dictionary) -> void:
	var e: Dictionary = S["eventi"][S["round"] - 1]
	var E: Dictionary = Dati.ev(e["id"])
	if E.get("fin_inv", false) and not S["epica"] and S["inv_era2"] >= 2 and S.get("finali", []).size() > 0:
		var nuovo: String = S["finali"].pop_back()
		_log("Due Invasioni in quest'Era: il Finale %s è sostituito." % E["n"])
		e["id"] = nuovo
		E = Dati.ev(nuovo)
	e["coperto"] = false
	_log("Evento dell'Anno: %s." % E["n"])
	var ord := ordine_rango()
	var passi := []
	if e["velo"] != null:
		var v: Dictionary = e["velo"]
		if v["tipo"] == "caos":
			S["G"][v["g"]]["det"] += 1
		if v["tipo"] == "enigma" and var_coop():
			S["coop"]["enigma"] = true
		if v["pot"]:
			if E["tipo"] == "inv":
				S["G"][v["g"]]["inv"]["velo"] = 5 if S["round"] > 6 else 3
			elif E["tipo"] == "minaccia":
				_dai(v["g"], {"gemme": 1})
			else:
				_dai(v["g"], {"arg": S["round"]})
	match E["tipo"]:
		"inv":
			if S["round"] > 6:
				S["inv_era2"] += 1
			var d := []
			for i in E["dadi"]:
				d.append("rosso")
			S["inv"] = {"dadi": _tira(d, "I Sarrukar invadono") if not d.is_empty() else 0, "danneggiati": 0, "fin": E.get("fin_inv", false)}
			for g in ord:
				passi.append({"f": "difesa", "g": g})
			passi.append({"f": "dopo_invasione"})
		"prod":
			for g in ord:
				var G: Dictionary = S["G"][g]
				if var_eg() or var_coop():
					match G["postura"]:
						"lavoro": _dai(g, {"arg": 4})
						"difesa": _dai(g, {"forti": 1})
						"attacco": _dai(g, {"det": 1})
					if var_eg():
						passi.append({"f": "prod_scelta", "g": g})
				else:
					var entrambi: bool = S["solo"] and ha_premio(g, "abbondanza") and G["postura"] in ["lavoro", "difesa"]
					if G["postura"] == "lavoro" or entrambi:
						_dai(g, {"gemme": 1, "arg": 4})
					if G["postura"] == "difesa" or entrambi:
						_prevedi(g, 1, S["round"] + 1)
						_log("%s Prevede il prossimo Evento." % G["nome"])
			if var_coop():
				passi.append({"f": "alleanza_scelta", "x": "prod"})
		"decreto":
			for g in ord:
				passi.append({"f": "decreto", "g": g, "op": E["op"], "fatte": []})
			if var_coop():
				passi.append({"f": "alleanza_scelta", "x": "decreto"})
		"festa":
			for g in ord:
				passi.append({"f": "festa", "g": g})
		"minaccia":
			S["minacce"].append({"id": e["id"], "premio": true})
		"opp":
			_rivela_opp(e["id"])
		"ignote":
			for g in ord:
				if S["G"][g]["visti"].has(S["round"]):
					_dai(g, {"cibo": 2})
			if S["solo"]:
				for i in 4:
					_pesca(0)
				passi.append({"f": "scarta_carte", "g": 0, "n": 2, "poi": ""})
			else:
				var pila := []
				for i in ord.size() * 2:
					pila.append(_pesca_carta())
				var inv := ord.duplicate()
				inv.reverse()
				passi.append({"f": "bozza", "pila": pila, "turni": ord + inv, "titolo": "Terre Inesplorate: prendi un'Impresa"})
		"tributo", "tributo_f":
			for g in ord:
				passi.append({"f": "tributo", "g": g, "fin": E["tipo"] == "tributo_f"})
		"terremoto":
			S["terremoto"] = true
		"integrita":
			passi.append({"f": "integrita"})
	if var_coop() and E.has("sar"):
		passi.append({"f": "sarrukar", "sar": E["sar"]})
	_metti(passi)

func _p_prod_scelta(p: Dictionary) -> void:
	_chiedi(p["g"], "prod_scelta", "%s: Anno Produttivo, scegli" % nome(p["g"]), [{"t": "1 Gemma", "a": {"k": "gemma"}}, {"t": "Prevedi il prossimo Evento", "a": {"k": "vista"}}])

func _d_prod_scelta(at: Dictionary, a: Dictionary) -> void:
	if a["k"] == "gemma":
		_dai(at["g"], {"gemme": 1})
	else:
		_prevedi(at["g"], 1, S["round"] + 1)

func _p_tributo(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var t := ""
	if p["fin"]:
		if G["pop"] <= 0:
			return
		t = "Esaurisci 1 Popolazione per 4 Gemme e rinuncia alla rendita delle Province"
	else:
		t = "Prendi %d Gemme e rinuncia alla rendita delle Province" % (2 if S["round"] <= 8 else 3)
	_chiedi(g, "tributo", "%s: Tributo Imperiale" % G["nome"], [{"t": t, "a": {"si": true}}, {"t": "Tieni la rendita", "a": {"si": false}}], {"p": p})

func _d_tributo(at: Dictionary, a: Dictionary) -> void:
	if not a["si"]:
		return
	var G: Dictionary = S["G"][at["g"]]
	G["tributo"] = true
	if at["p"]["fin"]:
		G["pop"] -= 1
		G["gemme"] += 4
	else:
		G["gemme"] += 2 if S["round"] <= 8 else 3
	_log("%s accetta il Tributo Imperiale." % G["nome"])

const DECRETI := {
	"esplora": {"n": "Esplora: pesca 2 Imprese e ottieni 1 Provvista", "pop": 0},
	"raccogli": {"n": "Raccogli: esaurisci 1 Popolazione, ottieni 3 Materiali", "pop": 1},
	"tassa": {"n": "Tassa: esaurisci 1 Popolazione, ottieni 3 Oro", "pop": 1},
	"scruta": {"n": "Scruta: esaurisci 1 Popolazione, Prevedi il prossimo Evento e ottieni 1 Gemma", "pop": 1},
	"cultura": {"n": "Investi nella Cultura: la Missione compiuta dà anche 1 Gemma", "pop": 0},
	"economia": {"n": "Investi nell'Economia: 1 Popolazione e 1 Gemma per una Carovana di 4 Materiali della Banca, che torna fra due anni", "pop": 1},
	"difesa1": {"n": "Preparativi I: fai avanzare due volte le Unità nella Coda", "pop": 0},
	"difesa2": {"n": "Preparativi II: esaurisci 1 Popolazione per 3 Fortificazioni (anche oltre il massimo)", "pop": 1},
	"difesa3": {"n": "Preparativi III: esaurisci 1 Popolazione per 1 Fortificazione e quattro avanzamenti delle Unità", "pop": 1},
}

func _p_decreto(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var op := []
	for o in p["op"]:
		if p["fatte"].has(o):
			continue
		var D: Dictionary = DECRETI[o]
		if G["pop"] < D["pop"]:
			continue
		if o == "economia" and (G["car"]["stato"] != "casa" or G["gemme"] < 1 or S["round"] + 2 > S["ultimo"]):
			continue
		op.append({"t": D["n"], "a": {"o": o}})
	if op.is_empty():
		return
	if not p["fatte"].is_empty():
		op.append({"t": "Basta così", "a": {"o": ""}})
	_chiedi(g, "decreto", "%s: Decreto Civile" % G["nome"], op, {"p": p})

func _d_decreto(at: Dictionary, a: Dictionary) -> void:
	var g: int = at["g"]
	var G: Dictionary = S["G"][g]
	var p: Dictionary = at["p"]
	if a["o"] == "":
		return
	match a["o"]:
		"esplora": _dai(g, {"carte": 2, "cibo": 1})
		"raccogli":
			G["pop"] -= 1
			_dai(g, {"mat": 3})
		"tassa":
			G["pop"] -= 1
			_dai(g, {"arg": 6})
		"scruta":
			G["pop"] -= 1
			_prevedi(g, 1, S["round"] + 1)
			_dai(g, {"gemme": 1})
		"cultura":
			G["cultura"] = true
			if G["missione_fatta"]:
				_dai(g, {"gemme": 1})
		"economia":
			G["pop"] -= 1
			G["gemme"] -= 1
			G["car"] = {"stato": "viaggio", "round": S["round"] + 2, "mat": 4, "cibo": 0, "dann": false, "skariff": false}
			_log("%s investe in una Carovana straordinaria." % G["nome"])
		"difesa1": _metti([{"f": "accelera", "g": g, "tipo": "un", "n": 2}])
		"difesa2":
			G["pop"] -= 1
			G["forti"] += 3
		"difesa3":
			G["pop"] -= 1
			G["forti"] += 1
			_metti([{"f": "accelera", "g": g, "tipo": "un", "n": 4}])
	p["fatte"].append(a["o"])
	if S["solo"] and ha_premio(g, "editto") and p["fatte"].size() < 2:
		_metti([p])

func _p_festa(p: Dictionary) -> void:
	var g: int = p["g"]
	if S["G"][g]["pop"] <= 0:
		return
	_chiedi(g, "festa", "%s: Festa dei Serpens" % nome(g), [{"t": "Esaurisci 1 Popolazione: 1 Gemma e 1 Oro", "a": {"k": "si"}}, {"t": "Basta così", "a": {"k": "no"}}], {"p": p})

func _d_festa(at: Dictionary, a: Dictionary) -> void:
	if a["k"] == "si":
		S["G"][at["g"]]["pop"] -= 1
		_dai(at["g"], {"gemme": 1, "arg": 2})
		_metti([at["p"]])

func _difesa_unita(g: int, l: String) -> int:
	var G: Dictionary = S["G"][g]
	if (l == "picchieri" or l == "picchieri_b") and G["con"].has("picchieri"):
		return 4
	if l == "cultisti":
		return stenti(g)
	return Dati.LATI[l].get("dif", 0)

func _p_difesa(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	if not p.has("dif"):
		p["dif"] = difesa_fissa(g) + G["inv"].get("velo", 0)
		p["min"] = minaccia(g) + S["inv"]["dadi"]
		G["inv"] = {}
	var op := []
	if p["dif"] < p["min"]:
		var visti := {}
		for i in G["eser"].size():
			var l: String = G["eser"][i]["l"]
			if visti.has(l):
				continue
			visti[l] = true
			var arc: String = " + un dado verde" if l.begins_with("arcieri") else ""
			op.append({"t": "Difendi con %s: +%d Difesa%s (poi torna in Coda)" % [Dati.LATI[l]["n"], _difesa_unita(g, l), arc], "a": {"k": "unita", "i": i}, "img": Dati.img_pezzo(G["eser"][i]["c"], l)})
		if G["forti"] > 0:
			op.append({"t": "Usa 1 Fortificazione: +%d Difesa (ne hai %d)" % [3 if G["con"].has("forti") else 2, G["forti"]], "a": {"k": "forte"}})
		var merc := false
		for t in G["terr"]:
			if t["l"] == "signore_merc":
				merc = true
		if merc:
			for da in ["mano", "entro"]:
				for i in G[da].size():
					for l in Dati.lati_carta(G[da][i]):
						if l != "" and Dati.LATI[l]["k"] == "un":
							op.append(_op_carta(G[da][i], "Signore dei Mercenari: scarta %s per +%d Difesa" % [Dati.LATI[l]["n"], Dati.LATI[l].get("dif", 0)], {"k": "merc", "da": da, "i": i, "v": Dati.LATI[l].get("dif", 0)}))
	if op.is_empty():
		_dopo_difesa(g, p)
		return
	op.append({"t": "Basta così: subisci %d Danni" % max(0, p["min"] - p["dif"]), "a": {"k": "fine"}})
	_chiedi(g, "difesa", "%s - Invasione: Minaccia %d, Difesa %d" % [G["nome"], p["min"], p["dif"]], op, {"p": p})

func _d_difesa(at: Dictionary, a: Dictionary) -> void:
	var g: int = at["g"]
	var G: Dictionary = S["G"][g]
	var p: Dictionary = at["p"]
	match a["k"]:
		"fine":
			_dopo_difesa(g, p)
			return
		"forte":
			G["forti"] -= 1
			p["dif"] += 3 if G["con"].has("forti") else 2
		"merc":
			_scarta_carta(G[a["da"]][a["i"]])
			G[a["da"]].remove_at(a["i"])
			p["dif"] += a["v"]
		"unita":
			var x: Dictionary = G["eser"][a["i"]]
			p["dif"] += _difesa_unita(g, x["l"])
			if x["l"].begins_with("arcieri"):
				p["dif"] += _tira(["verde"], "Gli Arcieri di %s" % G["nome"])
			G["coda"].append({"c": x["c"], "l": x["l"], "pos": 3 if x["l"] == "cultisti" else 2, "rit": true})
			G["eser"].remove_at(a["i"])
	_metti([p])

func _dopo_difesa(g: int, p: Dictionary) -> void:
	var G: Dictionary = S["G"][g]
	var danni: int = max(0, p["min"] - p["dif"])
	if danni == 0:
		_log("%s respinge l'Invasione senza Danni." % G["nome"])
		if G["con"].has("parata"):
			_recupera(g, 1)
		if G["cons"].has("kaelarian"):
			_fronte(-2)
		if var_eg() or S["inv"].get("fin", false):
			_dai(g, {"gemme": 1})
		if var_coop() and not S["inv"].get("fin", false):
			_pr(1)
		return
	S["inv"]["danneggiati"] = S["inv"].get("danneggiati", 0) + 1
	_log("%s subisce %d Danni." % [G["nome"], danni])
	_metti([{"f": "danni", "g": g, "n": danni}])

func _p_dopo_invasione(_p: Dictionary) -> void:
	if not var_coop() or S["inv"].get("danneggiati", 0) > 0:
		return
	if S["inv"].get("fin", false):
		_chiedi(capo(), "dono_gemma", "Nessuno ha subito Danni: chi riceve la Gemma in più?", _op_giocatori())
	else:
		_pr(1)

func _op_giocatori() -> Array:
	var op := []
	for g in S["G"].size():
		op.append({"t": nome(g), "a": {"g": g}})
	return op

func _d_dono_gemma(_at: Dictionary, a: Dictionary) -> void:
	_dai(a["g"], {"gemme": 1})

func _p_danni(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	if p["n"] <= 0:
		return
	var op := []
	var per_oro := 4 if G["con"].has("diplomazia") else 1
	if G["arg"] >= 2:
		op.append({"t": "Scarta 1 Oro (%d %s)" % [per_oro, "Danno" if per_oro == 1 else "Danni"], "a": {"k": "r", "r": "arg", "q": 2, "v": per_oro}})
		var tutti: int = min(G["arg"] / 2, ceili(float(p["n"]) / per_oro))
		if tutti > 1:
			op.append({"t": "Scarta %d Oro (%d Danni)" % [tutti, tutti * per_oro], "a": {"k": "r", "r": "arg", "q": tutti * 2, "v": tutti * per_oro}})
	for r in [["mat", "Materiale"], ["cibo", "Provvista"]]:
		if G[r[0]] > 0:
			op.append({"t": "Scarta 1 %s (1 Danno)" % r[1], "a": {"k": "r", "r": r[0], "q": 1, "v": 1}})
			var tutti: int = min(G[r[0]], p["n"])
			if tutti > 1:
				op.append({"t": "Scarta %d %s (%d Danni)" % [tutti, "Materiali" if r[0] == "mat" else "Provviste", tutti], "a": {"k": "r", "r": r[0], "q": tutti, "v": tutti}})
	if G["pop"] > 0:
		op.append({"t": "Esaurisci 1 Popolazione (3 Danni)", "a": {"k": "r", "r": "pop", "q": 1, "v": 3}})
	if G["gemme"] > 0:
		op.append({"t": "Scarta 1 Gemma (4 Danni)", "a": {"k": "r", "r": "gemme", "q": 1, "v": 4}})
	var visti := {}
	for da in ["terr", "coda", "eser"]:
		for i in G[da].size():
			var l: String = G[da][i]["l"]
			if visti.has(da + l) or Dati.LATI[l].has("fronte"):
				continue
			visti[da + l] = true
			var dove: String = {"terr": "Territorio", "coda": "Coda", "eser": "Esercito"}[da]
			op.append({"t": "Scarta %s dal %s (5 Danni)" % [Dati.LATI[l]["n"], dove], "a": {"k": "c", "da": da, "i": i}, "img": Dati.img_pezzo(G[da][i]["c"], l)})
	if op.is_empty():
		_log("%s non ha altro da perdere." % G["nome"])
		return
	_chiedi(g, "danni", "%s: restano %d Danni da risolvere" % [G["nome"], p["n"]], op, {"p": p})

func _d_danni(at: Dictionary, a: Dictionary) -> void:
	var G: Dictionary = S["G"][at["g"]]
	var p: Dictionary = at["p"]
	if a["k"] == "r":
		G[a["r"]] -= a["q"]
		p["n"] -= a["v"]
	else:
		var x: Dictionary = G[a["da"]][a["i"]]
		_scarta_carta(x["c"])
		if G["cons"].has(x["l"]):
			G["cons"].erase(x["l"])
		G[a["da"]].remove_at(a["i"])
		p["n"] -= 5
	_metti([p])

# ================================================================ Emerald Glades: Opportunità

func _p_opportunita(_p: Dictionary) -> void:
	var e: Dictionary = S["eventi"][S["round"] - 1]
	if e["opp"] == "":
		return
	e["opp_vista"] = true
	_rivela_opp(e["opp"])

func _rivela_opp(id: String) -> void:
	var E: Dictionary = Dati.ev(id)
	_log("Opportunità: %s." % E["n"])
	if E["tipo"] == "minaccia":
		S["minacce"].append({"id": id, "premio": true})
		return
	S["opp"].append(id)
	if E.get("opp", "") == "forza" and S["forza"] == -2:
		S["forza"] = -1

# ================================================================ solitario: Fronte di Guerra

func _p_carta_fronte(_p: Dictionary) -> void:
	var F: Dictionary = S["fronte"]
	if F["mazzo"].is_empty():
		F["mazzo"] = F["scarti"]
		F["scarti"] = []
		_mescola(F["mazzo"])
	var c: int = F["mazzo"].pop_back()
	var C: Dictionary = Dati.FRONTE[c]
	F["scarti"].append(c)
	F["ultima"] = c
	_log("Fronte di Guerra: %s" % C["n"])
	F["sfida"] = C.get("x", "") == "sfida"
	var passi := []
	if C.has("ass"):
		var e: Dictionary = S["eventi"][S["round"] - 1]
		var enigma: bool = e["velo"] != null and e["velo"]["tipo"] == "enigma"
		if (S["cfg"].get("difficolta", "normale") == "normale" and S["round"] <= 2) or enigma:
			_log("L'Assalto Diretto è ignorato.")
		else:
			passi.append({"f": "assalto", "perdi": C["ass"]})
	match C.get("x", ""):
		"aiuto": S["G"][0]["coda"].append({"c": -1, "l": "aiuto", "pos": 3})
		"predoni": S["G"][0]["coda"].append({"c": -1, "l": "predoni", "pos": 4})
		"pirro":
			if not S["minacce"].is_empty():
				passi.append({"f": "pirro"})
	passi.append({"f": "fine_sfida"})
	_metti(passi)
	_fronte(C["mov"])

func _p_fine_sfida(_p: Dictionary) -> void:
	S["fronte"]["sfida"] = false

func _p_pirro(_p: Dictionary) -> void:
	var op := []
	for x in S["minacce"]:
		op.append({"t": "Rimuovi %s" % Dati.ev(x["id"])["n"], "a": {"id": x["id"]}, "img": Dati.ev(x["id"])["img"]})
	op.append({"t": "Non rimuovere nulla", "a": {"id": ""}})
	_chiedi(0, "pirro", "Vittoria di Pirro: puoi rimuovere una Minaccia Incombente", op)

func _d_pirro(_at: Dictionary, a: Dictionary) -> void:
	for x in S["minacce"]:
		if x["id"] == a["id"]:
			S["minacce"].erase(x)
			return

func _assalto(ultima: bool, perdi: int) -> void:
	var att := _tira(["rosso", "rosso"], "Assalto dei Sarrukar")
	var G: Dictionary = S["G"][0]
	var b := 0
	if ultima and S["fronte"]["sfida"]:
		b += 2
	var poi := {"k": "assalto", "att": att, "ultima": ultima, "perdi": perdi}
	var p2 := {"f": "scegli_unita", "g": 0, "n": 2, "scelte": [], "poi": poi, "att": false, "serve": att, "bonus_extra": b}
	if G["cons"].has("therosid"):
		_chiedi(0, "therosid", "Therosid: difendi con 2 dadi blu invece che con le Unità?", [{"t": "Due dadi blu", "a": {"si": true}}, {"t": "Le mie Unità", "a": {"si": false}}], {"p": p2})
		return
	_metti([p2])

func _d_therosid(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	if a["si"]:
		var G: Dictionary = S["G"][0]
		var b: int = (1 if G["con"].has("tiro_dif") else 0) + (1 if G["postura"] == "difesa" else 0) + p["bonus_extra"]
		_metti([{"f": "tiro", "g": 0, "u": ["", ""], "dadi": ["blu", "blu"], "bonus": b, "det": 0, "birra": false, "horam": false, "mont": false, "poi": p["poi"], "att": false, "serve": p["serve"], "unita_idx": []}])
	else:
		_metti([p])

func _p_assalto(p: Dictionary) -> void:
	_assalto(false, p["perdi"])

func _p_ultima(_p: Dictionary) -> void:
	if S["fronte"]["pos"] <= 12:
		return
	_log("ULTIMA RESISTENZA: il Fronte ha superato 12!")
	_assalto(true, 0)

func _r_assalto(g: int, tot: int, p: Dictionary) -> void:
	var a: Dictionary = p["poi"]
	if tot >= a["att"]:
		_log("L'Assalto è respinto (%d contro %d)." % [tot, a["att"]])
		_montanari(g, p, true)
		if a["ultima"]:
			S["fronte"]["pos"] = 12
	elif a["ultima"]:
		_log("Il Regno cade nell'Ultima Resistenza.")
		S["sconfitta"] = true
		S["coda"] = []
	else:
		_log("L'Assalto sfonda (%d contro %d)." % [a["att"], tot])
		_fronte(a["perdi"])

# ================================================================ cooperativo: la Fortezza

func corsia(l: int) -> Dictionary:
	return S["coop"]["corsie"][l - 1]

func muro_max() -> int:
	return 6 if S["epica"] else 5

func corsie_usate() -> Array:
	var r := []
	for l in range(1, 5):
		if corsia(l)["usata"]:
			r.append(l)
	return r

func vicino(l: int) -> bool:
	var C := corsia(l)
	return (C["muro"] > 0 and C["sar"] == 2) or (C["muro"] == 0 and C["sar"] == 3)

func _catapulta(l: int) -> void:
	var C := corsia(l)
	if not C["usata"] or C["sar"] == 0 or C["cat"] >= 2:
		return
	C["cat"] += 1
	_log("I Sarrukar %s una Catapulta nella corsia %d." % ["montano" if C["cat"] == 1 else "rinforzano", l])

func _catapulte_arrivano() -> void:
	_catapulta(2)
	if S["coop"]["dif"] != "normale":
		_catapulta(3)

func _assedianti() -> void:
	for l in corsie_usate():
		var C := corsia(l)
		if C["bes"] == "" and not S["coop"]["bes_sacco"].is_empty():
			C["bes"] = S["coop"]["bes_sacco"].pop_back()
			_log("Nella corsia %d arriva un Assediante: %s." % [l, Dati.BES[C["bes"]]["n"]])

func _respingi(l: int) -> void:
	var C := corsia(l)
	if C["sar"] <= 0:
		return
	C["sar"] -= 1
	_log("Il Sarrukar della corsia %d è respinto." % l)
	if C["sar"] == 0 and C["cat"] > 0:
		C["cat"] = 0
		_log("La Catapulta della corsia %d è distrutta." % l)

func _danneggia(l: int, n: int) -> void:
	var C := corsia(l)
	for i in n:
		if C["muro"] > 0:
			C["muro"] -= 1
		elif C["rocca"] > 0:
			C["rocca"] -= 1
	if C["rocca"] <= 0 and not S["sconfitta"]:
		_log("La Rocca della corsia %d è caduta!" % l)
		S["sconfitta"] = true
		S["coda"] = []

func _p_sarrukar(p: Dictionary) -> void:
	var sar: Dictionary = p["sar"]
	if sar.has("cat"):
		for l in sar["cat"]:
			_catapulta(l)
		return
	_metti([{"f": "balisti", "sar": sar}, {"f": "catapulte", "sar": sar}, {"f": "forza", "sar": sar}])

func _p_balisti(_p: Dictionary) -> void:
	var n := 0
	for l in corsie_usate():
		if corsia(l)["add"] == "balista":
			n += 1
	if n == 0:
		return
	var soglia := 2 if S["coop"]["caricato"] else 3
	var colpi := 0
	for i in n:
		if _tira(["rosso"], "La Balista") >= soglia:
			colpi += 1
	if colpi > 0:
		_metti([{"f": "bersaglio_balista", "n": colpi}])

func _p_bersaglio_balista(p: Dictionary) -> void:
	if p["n"] <= 0:
		return
	var op := []
	for l in corsie_usate():
		var C := corsia(l)
		if C["cat"] > 0:
			op.append({"t": "Distruggi la Catapulta della corsia %d" % l, "a": {"l": l, "k": "cat"}, "img": "co/catapulta"})
		if C["bes"] != "":
			op.append({"t": "Rendi Guerriero l'Assediante della corsia %d (%s)" % [l, Dati.BES[C["bes"]]["n"]], "a": {"l": l, "k": "bes"}, "img": Dati.BES[C["bes"]]["img"]})
	if op.is_empty():
		return
	_chiedi(capo(), "bersaglio_balista", "La Balista colpisce: scegli il bersaglio (%d colpi)" % p["n"], op, {"p": p})

func _d_bersaglio_balista(at: Dictionary, a: Dictionary) -> void:
	var C := corsia(a["l"])
	if a["k"] == "cat":
		C["cat"] = 0
		_log("La Balista distrugge la Catapulta della corsia %d." % a["l"])
	else:
		C["bes"] = ""
		_log("La Balista abbatte l'Assediante della corsia %d." % a["l"])
	at["p"]["n"] -= 1
	_metti([at["p"]])

func _p_catapulte(p: Dictionary) -> void:
	var sar: Dictionary = p["sar"]
	var bers: int = sar["bers"]
	if not corsia(bers)["usata"]:
		bers = sar["bers2"]
	if bers <= 0 or not corsia(bers)["usata"]:
		bers = corsie_usate()[0]
	var dadi := []
	for l in corsie_usate():
		var c: int = corsia(l)["cat"]
		if c > 0:
			dadi.append("grigio" if c == 1 else "rosso")
	if dadi.is_empty():
		return
	var colpi := 0
	for d in dadi:
		if _tira([d], "Catapulta") >= 3:
			colpi += 1
	if colpi > 0:
		_log("Le Catapulte colpiscono la corsia %d: %d %s." % [bers, colpi, "colpo" if colpi == 1 else "colpi"])
		_danneggia(bers, colpi)

func _p_forza(p: Dictionary) -> void:
	## Prove di Forza dei Sarrukar: dove superano Muro o Rocca serve un tiro per Difendere la Fortezza.
	var sar: Dictionary = p["sar"]
	var sete_on: bool = Dati.DIFF_COOP[S["coop"]["dif"]]["sete"]
	var da_difendere := []
	for l in corsie_usate():
		var C := corsia(l)
		var sete: bool = sete_on and sar["sete"].has(l)
		var v := vicino(l)
		if not (v or sete or C["bes"] == "torre"):
			continue
		var forza: int = S["round"]
		var d: String = sar["ass"][l - 1]
		if d != "" and not S["coop"]["enigma"]:
			forza += _tira(["rosso" if d == "r" else "grigio"], "Sarrukar della corsia %d" % l)
		var dif: int = Dati.MURO["forza"][C["muro"]] if C["muro"] > 0 else Dati.ROCCA["forza"][C["rocca"]]
		if C["bes"] == "torre" or forza > dif:
			_log("Corsia %d: forza dei Sarrukar %d contro %d, serve difendere." % [l, forza, dif])
			da_difendere.append({"l": l, "sete": sete and v})
		else:
			_log("Corsia %d: le difese reggono (%d contro %d)." % [l, forza, dif])
	var passi := []
	if not da_difendere.is_empty():
		passi.append({"f": "assegna", "corsie": da_difendere, "usati": []})
	passi.append({"f": "avanzano"})
	_metti(passi)

func _p_avanzano(_p: Dictionary) -> void:
	## Ogni Sarrukar avanza di una casella verso il Muro, o verso la Rocca se il Muro non c'è più.
	for l in corsie_usate():
		var C := corsia(l)
		C["sar"] = min(C["sar"] + 1, 2 if C["muro"] > 0 else 3)

func _p_assegna(p: Dictionary) -> void:
	if p["corsie"].is_empty() or S["sconfitta"]:
		return
	var x: Dictionary = p["corsie"][0]
	var op := []
	for g in S["G"].size():
		if not p["usati"].has(g):
			var best := []
			for i in _migliori(g, 2, true):
				best.append(_dado_unita(g, S["G"][g]["eser"][i]["l"], true))
			op.append({"t": "%s (dadi migliori: %s)" % [nome(g), ", ".join(best) if not best.is_empty() else "nessuna Unità"], "a": {"g": g}})
	if op.is_empty():
		p["usati"] = []
		_metti([p])
		return
	if op.size() == 1:
		_d_assegna({"p": p}, op[0]["a"])
		return
	_chiedi(capo(), "assegna", "Chi difende la corsia %d?" % x["l"], op, {"p": p})

func _d_assegna(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	var x: Dictionary = p["corsie"].pop_front()
	p["usati"].append(a["g"])
	var C := corsia(x["l"])
	var b: int = 1 if C["add"] == "armature" else 0
	var poi := {"k": "difendi_fortezza", "l": x["l"], "sete": x["sete"]}
	_metti([{"f": "scegli_unita", "g": a["g"], "n": 2, "scelte": [], "poi": poi, "att": false, "muro": C["muro"], "bonus_extra": b}, p])

func _r_difendi_fortezza(g: int, tot: int, p: Dictionary) -> void:
	var l: int = p["poi"]["l"]
	var C := corsia(l)
	var s: Array = [6, 4] if S["round"] <= 5 else [7, 5]
	if tot >= s[0]:
		_log("Corsia %d difesa! (%d Marchi): 1 Avanzamento in Coda." % [l, tot])
		_montanari(g, p, true)
		_metti([{"f": "accelera", "g": g, "tipo": "", "n": 1}])
		return
	var era_muro: bool = C["muro"] > 0
	if tot >= s[1]:
		_log("Corsia %d danneggiata (%d Marchi)." % [l, tot])
		_danneggia(l, 2 if p["poi"]["sete"] else 1)
		if era_muro and C["muro"] == 0:
			_restituisci_det(g, p)
	else:
		_log("Corsia %d distrutta (%d Marchi)!" % [l, tot])
		_restituisci_det(g, p)
		if C["muro"] > 0:
			C["muro"] = 0
		else:
			_danneggia(l, C["rocca"])
	if C["bes"] == "cinghiali":
		_pr(-1)
		for j in S["G"].size():
			var car: Dictionary = S["G"][j]["car"]
			if car["stato"] == "viaggio" and car["mat"] + car["cibo"] > 0:
				for k in 2:
					if car["cibo"] > 0:
						car["cibo"] -= 1
					elif car["mat"] > 0:
						car["mat"] -= 1
	if C["bes"] == "orda" and not p.get("dadi_muro", false):
		var G: Dictionary = S["G"][g]
		var idx: Array = p.get("unita_idx", []).duplicate()
		idx.sort()
		idx.reverse()
		for i in idx:
			if i >= 0 and i < G["eser"].size():
				var x: Dictionary = G["eser"][i]
				G["coda"].append({"c": x["c"], "l": x["l"], "pos": 3, "rit": true})
				G["eser"].remove_at(i)

func _r_fronte_coop(g: int, tot: int, p: Dictionary) -> void:
	var l: int = p["poi"]["l"]
	var C := corsia(l)
	var s: Array = [8, 5] if S["round"] <= 5 else [9, 6]
	if tot >= s[1]:
		if tot >= s[0]:
			_log("Strage sul Fronte, corsia %d: 1 Avanzamento in Coda." % l)
			_metti([{"f": "accelera", "g": g, "tipo": "", "n": 1}])
			if C["bes"] != "":
				C["bes"] = ""
		else:
			_log("Vittoria sul Fronte, corsia %d." % l)
		_montanari(g, p, true)
		_respingi(l)
		_vittoria_attacco(g)
		_metti([{"f": "bottino_coop", "g": g, "garrick": p["u"].has("garrick"), "c": _pesca_carta()}])
	else:
		_log("Sconfitta sul Fronte, corsia %d." % l)
		_restituisci_det(g, p)
		_dai(g, {"arg": 2, "det": 1})

func _p_bottino_coop(p: Dictionary) -> void:
	var g: int = p["g"]
	var G: Dictionary = S["G"][g]
	var c: int = p["c"]
	var op := [_op_carta(c, "Prendi %s in mano" % _nome_carta(c), {"l": ""})]
	if G["con"].has("conquistatore") or G["pop"] > 0:
		for l in Dati.lati_carta(c):
			if l != "":
				op.append(_op_carta(c, "Costruisci subito %s%s" % [Dati.LATI[l]["n"], "" if G["con"].has("conquistatore") else " (1 Popolazione)"], {"l": l}))
	_chiedi(g, "bottino_coop", "%s: Impresa conquistata sul Fronte" % G["nome"], op, {"p": p})

func _d_bottino_coop(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	if a["l"] == "":
		S["G"][at["g"]]["mano"].append(p["c"])
	else:
		_ottieni_carta(at["g"], p["c"], a["l"], p["garrick"])

func _p_alleanza_scelta(p: Dictionary) -> void:
	var op := [{"t": "L'Alleanza ottiene 2 Punti Regno", "a": {"k": "pr"}}]
	if p["x"] == "prod":
		op.append({"t": "Prevedi il prossimo Evento dell'Anno (per tutti)", "a": {"k": "vista"}})
	elif S["sparse"] > 0:
		op.append({"t": "Togli una carta Forze Sparse", "a": {"k": "sparse"}})
	_chiedi(capo(), "alleanza_scelta", "L'Alleanza sceglie", op)

func _d_alleanza_scelta(_at: Dictionary, a: Dictionary) -> void:
	match a["k"]:
		"pr": _pr(2)
		"vista":
			for g in S["G"].size():
				_prevedi(g, 1, S["round"] + 1)
		"sparse":
			S["sparse"] -= 1
			_log("Una carta Forze Sparse è tolta.")

func _p_integrita(_p: Dictionary) -> void:
	var op := []
	if previsto_da_alleanza(S["round"]):
		if S["coop"]["pr"] >= 2:
			for l in corsie_usate():
				if corsia(l)["muro"] > 0 and corsia(l)["muro"] < muro_max():
					op.append({"t": "Paga 2 PR per alzare il Muro della corsia %d" % l, "a": {"k": "su", "l": l}})
		if op.is_empty():
			return
		op.append({"t": "Non fare nulla", "a": {"k": "no"}})
		_chiedi(capo(), "integrita", "Integrità delle Mura: l'Alleanza l'aveva Prevista", op)
		return
	if S["coop"]["pr"] >= 2:
		op.append({"t": "Perdi 2 Punti Regno", "a": {"k": "pr"}})
	for l in corsie_usate():
		if corsia(l)["muro"] > 0:
			op.append({"t": "Abbassa di 1 il Muro della corsia %d" % l, "a": {"k": "giu", "l": l}})
	if op.is_empty():
		return
	_chiedi(capo(), "integrita", "Integrità delle Mura: l'Alleanza paga il prezzo", op)

func _d_integrita(_at: Dictionary, a: Dictionary) -> void:
	match a["k"]:
		"su":
			_pr(-2)
			corsia(a["l"])["muro"] += 1
		"pr": _pr(-2)
		"giu": corsia(a["l"])["muro"] -= 1

func _op_alleanza(g: int, op: Array, finale: bool) -> void:
	var G: Dictionary = S["G"][g]
	var co: Dictionary = S["coop"]
	for p in Dati.PROV_PR:
		var t: String = G["rp_tok"].get(p, "via")
		if t == "su" and G["prov"][p] > 0:
			op.append({"t": "Alleanza: gira il gettone di %s per %d PR" % [Dati.NOME_PROV[p], G["prov"][p]], "a": {"k": "al_tok", "p": p}, "img": "co/pr"})
		elif t == "giu" and G["prov"][p] >= 3:
			op.append({"t": "Alleanza: togli il gettone di %s per %d PR" % [Dati.NOME_PROV[p], 2 if G["prov"][p] >= 5 else 1], "a": {"k": "al_tok", "p": p}, "img": "co/pr"})
	if finale:
		return
	if G["gemme"] > 0:
		op.append({"t": "Alleanza: scambia 1 Gemma per 1 PR", "a": {"k": "al_gemma"}})
	for i in co["req"].size():
		var R: Dictionary = Dati.REQUISIZIONI[co["req"][i]]
		if _req_ok(R):
			op.append({"t": "Requisizione: %s (%s)" % [R["n"], _costo_req(R)], "a": {"k": "al_req", "i": i}, "img": R["img"]})
	if not co["ciclo"]:
		for i in co["req"].size():
			op.append({"t": "Alleanza: sostituisci la Requisizione %s" % Dati.REQUISIZIONI[co["req"][i]]["n"], "a": {"k": "al_ciclo", "i": i}, "img": Dati.REQUISIZIONI[co["req"][i]]["img"]})
	if co["pr_usi"] < 2:
		for l in corsie_usate():
			var C := corsia(l)
			var c: int = Dati.ROCCA["costo"][C["rocca"]]
			if C["muro"] == 0 and co["pr"] >= c:
				op.append({"t": "Alleanza: Respingi e Ricostruisci la corsia %d (%d PR)" % [l, c], "a": {"k": "al_ricostruisci", "l": l, "c": c}})
	if not co["balista"] and co["pr"] >= 4:
		for l in corsie_usate():
			if corsia(l)["add"] == "":
				op.append({"t": "Alleanza: Balista nella corsia %d (4 PR)" % l, "a": {"k": "al_balista", "l": l}, "img": "co/add_balista"})
	if not co["migliora"] and co["pr"] >= 5:
		for l in corsie_usate():
			var C := corsia(l)
			if C["muro"] > 0 and C["muro"] < muro_max():
				op.append({"t": "Alleanza: alza il Muro della corsia %d (5 PR)" % l, "a": {"k": "al_su", "x": "muro", "l": l}})
			if C["rocca"] < muro_max():
				op.append({"t": "Alleanza: alza la Rocca della corsia %d (5 PR)" % l, "a": {"k": "al_su", "x": "rocca", "l": l}})

func _costo_req(R: Dictionary) -> String:
	if R["x"] == "patronato":
		return "1 Gemma per giocatore"
	if R["x"] == "muro3":
		return "%d PR e 1 Popolazione per giocatore" % R["c"]
	return "%d PR" % R["c"]

func _req_ok(R: Dictionary) -> bool:
	if R["x"] == "patronato":
		for G in S["G"]:
			if G["gemme"] < 1:
				return false
		return true
	if S["coop"]["pr"] < R["c"]:
		return false
	if R["x"] == "muro3":
		for G in S["G"]:
			if G["pop"] < 1:
				return false
	return true

func _d_alleanza(g: int, a: Dictionary) -> void:
	var G: Dictionary = S["G"][g]
	var co: Dictionary = S["coop"]
	match a["k"]:
		"al_tok":
			var p: String = a["p"]
			if G["rp_tok"][p] == "su":
				G["rp_tok"][p] = "giu"
				_pr(G["prov"][p])
			else:
				G["rp_tok"][p] = "via"
				_pr(2 if G["prov"][p] >= 5 else 1)
		"al_gemma":
			G["gemme"] -= 1
			_pr(1)
		"al_ciclo":
			co["ciclo"] = true
			co["req_scarti"].append(co["req"][a["i"]])
			co["req"][a["i"]] = _pesca_req()
		"al_ricostruisci":
			co["pr_usi"] += 1
			_pr(-a["c"])
			_respingi(a["l"])
			corsia(a["l"])["muro"] = 1
			_log("Il Muro della corsia %d è ricostruito." % a["l"])
		"al_balista":
			co["balista"] = true
			_pr(-4)
			corsia(a["l"])["add"] = "balista"
		"al_su":
			co["migliora"] = true
			_pr(-5)
			corsia(a["l"])[a["x"]] += 1
		"al_req":
			var id: int = co["req"][a["i"]]
			var R: Dictionary = Dati.REQUISIZIONI[id]
			co["req"][a["i"]] = _pesca_req()
			co["req_scarti"].append(id)
			_log("L'Alleanza usa la Requisizione %s." % R["n"])
			_requisizione(g, R)

func _pesca_req() -> int:
	var co: Dictionary = S["coop"]
	if co["req_mazzo"].is_empty():
		co["req_mazzo"] = co["req_scarti"]
		co["req_scarti"] = []
		_mescola(co["req_mazzo"])
	return co["req_mazzo"].pop_back()

func _requisizione(_g: int, R: Dictionary) -> void:
	if R["x"] != "patronato":
		_pr(-R["c"])
	match R["x"]:
		"addon": _metti([{"f": "potenzia", "x": "addon", "a": R["a"], "n": 1}])
		"rocca_addon": _metti([{"f": "potenzia", "x": "rocca_addon", "a": R["a"], "n": 1}])
		"rocche": _metti([{"f": "potenzia", "x": "rocca", "n": 2, "diverse": true, "fatte": []}])
		"rocca": _metti([{"f": "potenzia", "x": "rocca", "n": R["n2"], "stessa": true}])
		"rocca_oro":
			_metti([{"f": "potenzia", "x": "rocca", "n": 1}, {"f": "dono_risorsa", "r": "arg", "n": 6, "t": "3 Oro"}])
		"respingi": _metti([{"f": "potenzia", "x": "respingi", "n": 1}])
		"respingi_muro": _metti([{"f": "potenzia", "x": "respingi_muro", "n": 1}])
		"caricato": S["coop"]["caricato"] = true
		"muri": _metti([{"f": "potenzia", "x": "muro", "n": 2, "diverse": true, "fatte": []}])
		"muro": _metti([{"f": "potenzia", "x": "muro", "n": R["n2"], "stessa": true}])
		"muro3":
			for G in S["G"]:
				G["pop"] -= 1
			_metti([{"f": "potenzia", "x": "muro", "n": 3}])
		"muro_forti": _metti([{"f": "potenzia", "x": "muro", "n": 1}, {"f": "dono_risorsa", "r": "forti", "n": 3, "t": "3 Fortificazioni"}])
		"patronato":
			for G in S["G"]:
				G["gemme"] -= 1
			_pr(2 * S["G"].size())

func _p_dono_risorsa(p: Dictionary) -> void:
	if p["n"] <= 0:
		return
	var op := []
	for g in S["G"].size():
		op.append({"t": "A %s" % nome(g), "a": {"g": g}})
	_chiedi(capo(), "dono_risorsa", "A chi va %s? (uno alla volta, ne restano %d)" % [p["t"], p["n"] / (2 if p["r"] == "arg" else 1)], op, {"p": p})

func _d_dono_risorsa(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	var q := 2 if p["r"] == "arg" else 1
	S["G"][a["g"]][p["r"]] += q
	p["n"] -= q
	_metti([p])

func _p_potenzia(p: Dictionary) -> void:
	if p["n"] <= 0:
		return
	var op := []
	for l in corsie_usate():
		if p.get("diverse", false) and p["fatte"].has(l):
			continue
		if p.has("l_fissa") and p["l_fissa"] != l:
			continue
		var C := corsia(l)
		match p["x"]:
			"muro":
				if C["muro"] > 0 and C["muro"] < muro_max():
					op.append({"t": "Alza il Muro della corsia %d (ora grado %d)" % [l, C["muro"]], "a": {"l": l}})
			"rocca", "rocca_addon":
				if C["rocca"] < muro_max() or (p["x"] == "rocca_addon" and C["add"] == ""):
					op.append({"t": "Alza la Rocca della corsia %d (ora grado %d)" % [l, C["rocca"]], "a": {"l": l}})
			"addon":
				if C["add"] == "":
					op.append({"t": "%s nella corsia %d" % [Dati.ADDON[p["a"]]["n"], l], "a": {"l": l}, "img": Dati.ADDON[p["a"]]["img"]})
			"respingi":
				if C["sar"] > 0:
					op.append({"t": "Respingi il Sarrukar della corsia %d" % l, "a": {"l": l}})
			"respingi_muro":
				if C["sar"] == 2 and C["muro"] > 0:
					op.append({"t": "Respingi il Sarrukar sotto il Muro della corsia %d" % l, "a": {"l": l}})
	if op.is_empty():
		return
	_chiedi(capo(), "potenzia", "La Fortezza: scegli la corsia", op, {"p": p})

func _d_potenzia(at: Dictionary, a: Dictionary) -> void:
	var p: Dictionary = at["p"]
	var l: int = a["l"]
	var C := corsia(l)
	match p["x"]:
		"muro": C["muro"] = min(muro_max(), C["muro"] + 1)
		"rocca": C["rocca"] = min(muro_max(), C["rocca"] + 1)
		"rocca_addon":
			C["rocca"] = min(muro_max(), C["rocca"] + 1)
			if C["add"] == "":
				C["add"] = p["a"]
		"addon": C["add"] = p["a"]
		"respingi", "respingi_muro":
			var b: String = C["bes"]
			_respingi(l)
			if b != "" and _tira(["rosso"], "Contro l'Assediante") >= 3:
				C["bes"] = ""
				_log("L'Assediante della corsia %d è abbattuto." % l)
	p["n"] -= 1
	if p.get("diverse", false):
		p["fatte"].append(l)
	if p.get("stessa", false):
		p["l_fissa"] = l
	_metti([p])

# ================================================================ raccolto e fine

func _p_raccolto(_p: Dictionary) -> void:
	S["fase"] = "raccolto"
	for g in S["G"].size():
		var G: Dictionary = S["G"][g]
		var r := {"arg": 0, "mat": 0, "cibo": 0, "gemme": 0}
		if not G["tributo"]:
			for pr in Dati.PROV:
				var d: Dictionary = Dati.RENDITA[pr][G["prov"][pr]]
				for k in d:
					r[k] += d[k]
		if G["fazione"] == "lorian":
			r["arg"] += Dati.CAVEAU[G["fortuna"]]["r"]["arg"]
		if G["postura"] == "lavoro":
			match G["dove"]:
				"agr":
					r["cibo"] += (2 if G["prov"]["agr"] >= 4 else 1) + (1 if G["cons"].has("dhaidos") else 0)
				"cit":
					r["arg"] += (4 if G["prov"]["cit"] >= 4 else 2) + (2 if G["cons"].has("benedict") else 0)
					_pesca(g)
				"ris":
					r["mat"] += (2 if G["prov"]["ris"] >= 4 else 1) + (1 if G["con"].has("gru") else 0)
					r["arg"] += 1
				"caverne":
					r["gemme"] += 1
					r["arg"] += 2
				"roderick":
					G["aut"] = min(6, G["aut"] + 1)
					r["arg"] += 1
		elif G["postura"] == "attacco":
			r["arg"] += G["campagne"] * 2
			if G["sacco"]:
				r["mat"] += 1
		for k in r.keys():
			if r[k] == 0:
				r.erase(k)
		if not r.is_empty():
			_dai(g, r, false)
			_log("Raccolto di %s: %s." % [G["nome"], Dati.risorse(r)])
		if G["fazione"] == "ender":
			G["aut"] = min(6, G["aut"] + 1)
		if G["cons"].has("silvana") and not G["silvana"]["presa"]:
			G["silvana"]["mat"] += 1
			G["silvana"]["cibo"] += 1
		if G["cons"].has("polrie"):
			for i in stenti(g):
				if Dati.DADI["verde"][_caso(6)] == 3:
					_recupera(g, 1)
					_log("Polrie Arbeit: %s recupera 1 Popolazione." % G["nome"])
	var passi := []
	for g in S["G"].size():
		if S["G"][g]["fazione"] == "kihleed":
			if S["G"][g]["cons"].has("kassim"):
				passi.append({"f": "kassim", "g": g})
			else:
				_carta_mercato(g)
	passi.append({"f": "finale"} if S["round"] >= S["ultimo"] else {"f": "inizio_round"})
	_metti(passi)

func _p_kassim(p: Dictionary) -> void:
	var g: int = p["g"]
	var a := _carta_mercato(g)
	var b := _carta_mercato(g)
	var G: Dictionary = S["G"][g]
	G["mercato"].erase(a)
	G["mercato"].erase(b)
	var op := []
	for id in [a, b]:
		if id != "":
			op.append({"t": "Tieni %s" % Dati.MERCATO[id]["n"], "a": {"tieni": [id]}, "img": Dati.MERCATO[id]["img"]})
	if not G["usi"].has("kassim") and a != "" and b != "":
		op.append({"t": "Tienile entrambe (una volta per partita)", "a": {"tieni": [a, b], "una": true}})
	if op.is_empty():
		return
	_chiedi(g, "kassim", "Kassim Hassan: quale carta Mercato tieni?", op, {"c": [a, b]})

func _d_kassim(at: Dictionary, a: Dictionary) -> void:
	var G: Dictionary = S["G"][at["g"]]
	for id in at["c"]:
		if id == "":
			continue
		if a["tieni"].has(id):
			G["mercato"].append(id)
		else:
			S["mercato_scarti"].append(id)
	if a.get("una", false):
		G["usi"]["kassim"] = true

func _p_finale(_p: Dictionary) -> void:
	S["fase"] = "finale"
	_log("Cerimonia dei Serpens.")
	var passi := []
	for g in ordine_rango():
		if not S["terremoto"]:
			_avanza_tutto(g, 9)
		passi.append({"f": "azioni", "g": g, "finale": true})
	S["coda"].append_array(passi)
