extends Control
## The Gilded Realms: menu, tavolo di gioco, decisioni, IA, salvataggi, telefoni e partita online.
## Ogni decisione arriva dal motore come lista di opzioni: qui diventa una colonna di pulsanti.

const CHIAVE := "tgr_partita"
const NOMI_FASE := {"costruzione": "Costruzione", "azione": "Azioni", "eventi": "Eventi", "raccolto": "Raccolto", "finale": "Cerimonia", "fine": "Fine"}

var m: Motore
var rete: Rete
var tavolo: Tavolo
var strato_gioco: Control
var strato_menu: Control
var strato_dialogo: Control
var barra: HBoxContainer
var col_giocatori: VBoxContainer
var col_scelte: VBoxContainer
var riga_diario: HBoxContainer
var anteprima: TextureRect
var vista := 0
var pagina := 0
var tv := false
var online := false
var ospite := false
var remoti := {}
var lobby := {}
var mio_uid := ""
var mio_posto := -1
var codice_stanza := ""
var url_stanza := ""
var qr_dati := ""
var ia_in_corso := false
## Partita guidata: pannello della Guida e stato della decisione mostrata.
var guida: PanelContainer
var guida_aperta := true
var guida_pag := 0
var guida_chiave := ""
var pag_chiave := -1
var tut_rec := -1
var tut_guidato := false
var tut_contenuto := {}
## Gioco sul tavolo (senza la colonna dei pulsanti), con l'interfaccia a pulsanti come alternativa.
const CHIAVE_UI := "tgr_ui"
var ui_tavolo := true
var pannello_destro: Control
var strato_tavolo: Control
var tav_mappa := {}
var suggerimento: Label
var scelte := {"n": 3, "posti": [], "epica": false, "difficolta": "normale", "fazione": "apex", "ia_tv": 1, "variante": "base", "dif_coop": "normale", "saga": false}
const CHIAVE_SAGA := "tgr_saga"

func _ready() -> void:
	UI.prepara()
	theme = UI.tema()
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var sfondo := ColorRect.new()
	sfondo.color = UI.SCURO
	sfondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	sfondo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(sfondo)
	rete = Rete.new()
	add_child(rete)
	rete.evento.connect(_evento_rete)
	ui_tavolo = rete.carica(CHIAVE_UI) != "pulsanti"
	var fz: Array = Dati.FAZIONI.keys()
	for i in 4:
		scelte["posti"].append({"tipo": "umano" if i == 0 else "ia", "fazione": fz[i]})
	_costruisci_gioco()
	strato_menu = Control.new()
	strato_menu.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(strato_menu)
	strato_dialogo = Control.new()
	strato_dialogo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_dialogo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(strato_dialogo)
	_menu()
	var entra_subito := str(rete.parametri().get("entra", ""))
	if entra_subito != "":
		_finestra_entra(entra_subito.to_upper())

# ================================================================== struttura dello schermo di gioco

func _costruisci_gioco() -> void:
	strato_gioco = Control.new()
	strato_gioco.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_gioco.visible = false
	add_child(strato_gioco)
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.add_theme_constant_override("separation", 0)
	strato_gioco.add_child(v)
	var pb := UI.pannello(UI.PANNELLO, Color(0.4, 0.32, 0.16), 8)
	v.add_child(pb)
	barra = HBoxContainer.new()
	barra.add_theme_constant_override("separation", 14)
	pb.add_child(barra)
	var h := HBoxContainer.new()
	h.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_theme_constant_override("separation", 0)
	v.add_child(h)
	var ps := UI.pannello(UI.PANNELLO, Color(0.3, 0.25, 0.14), 8)
	ps.custom_minimum_size.x = 330
	h.add_child(ps)
	col_giocatori = VBoxContainer.new()
	col_giocatori.add_theme_constant_override("separation", 8)
	ps.add_child(col_giocatori)
	tavolo = Tavolo.new()
	tavolo.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tavolo.size_flags_vertical = Control.SIZE_EXPAND_FILL
	h.add_child(tavolo)
	var pd := UI.pannello(UI.PANNELLO, Color(0.3, 0.25, 0.14), 10)
	pd.custom_minimum_size.x = 560
	h.add_child(pd)
	pannello_destro = pd
	tavolo.add_to_group("tavolo")
	tavolo.zona_premuta.connect(_zona_premuta)
	tavolo.zona_sopra.connect(_zona_sopra)
	tavolo.rilascio.connect(_rilascio)
	tavolo.resized.connect(func():
		if ui_tavolo and m != null and strato_gioco.visible and m.S.get("attesa") != null:
			_disegna_scelte.call_deferred())
	col_scelte = VBoxContainer.new()
	col_scelte.add_theme_constant_override("separation", 6)
	pd.add_child(col_scelte)
	var pl := UI.pannello(UI.PANNELLO, Color(0.4, 0.32, 0.16), 8)
	pl.custom_minimum_size.y = 96
	v.add_child(pl)
	riga_diario = HBoxContainer.new()
	riga_diario.add_theme_constant_override("separation", 18)
	pl.add_child(riga_diario)
	anteprima = TextureRect.new()
	anteprima.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	anteprima.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	anteprima.mouse_filter = Control.MOUSE_FILTER_IGNORE
	anteprima.visible = false
	anteprima.z_index = 5
	strato_gioco.add_child(anteprima)
	strato_tavolo = Control.new()
	strato_tavolo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_tavolo.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strato_gioco.add_child(strato_tavolo)
	guida = UI.pannello(Color(0.1, 0.09, 0.08, 0.95), UI.ORO, 18)
	guida.position = Vector2(342, 70)
	guida.custom_minimum_size = Vector2(660, 0)
	guida.size = Vector2(660, 0)
	guida.z_index = 4
	guida.visible = false
	strato_gioco.add_child(guida)

# ================================================================== menu

func _pagina_menu(titolo: String, sotto := "") -> VBoxContainer:
	UI.svuota(strato_menu)
	UI.svuota(strato_dialogo)
	strato_menu.visible = true
	strato_gioco.visible = false
	var fondo := TextureRect.new()
	fondo.texture = UI.img(Dati.img("prov/cit_5"))
	fondo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	fondo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	fondo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	fondo.modulate = Color(0.32, 0.3, 0.3)
	strato_menu.add_child(fondo)
	var c := CenterContainer.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_menu.add_child(c)
	var p := UI.pannello(Color(0.1, 0.09, 0.085, 0.93), UI.ORO.darkened(0.3), 30)
	c.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 12)
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(v)
	var t := UI.testo(titolo, 58, UI.ORO, true)
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	if sotto != "":
		var s := UI.testo(sotto, 24, UI.SABBIA)
		s.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.add_child(s)
	return v

func _menu() -> void:
	m = null
	tv = false
	online = false
	ospite = false
	remoti = {}
	lobby = {}
	var v := _pagina_menu("The Gilded Realms", "Costruisci il tuo Regno fra le Montagne Incontaminate")
	v.add_child(UI.bottone("Impara a giocare: partita guidata", func(): _tutorial_intro(0), 560))
	v.add_child(UI.bottone("Solitario: il Fronte di Guerra", _menu_solitario, 560))
	v.add_child(UI.bottone("Partita sullo stesso schermo", _menu_locale, 560))
	v.add_child(UI.bottone("Cooperativo: la Fortezza Alleata", func(): scelte["variante"] = "coop"; _menu_locale(), 560))
	v.add_child(UI.bottone("Tavolo sulla TV con i telefoni", _menu_tv, 560))
	v.add_child(UI.bottone("Partita online: apri una stanza", _menu_online, 560))
	v.add_child(UI.bottone("Partita online: entra con il codice", func(): _finestra_entra(""), 560))
	if rete.carica(CHIAVE) != "":
		v.add_child(UI.bottone("Riprendi la partita salvata", _riprendi, 560, 26, UI.SABBIA))
	v.add_child(UI.bottone("Interfaccia: %s" % ("gioco sul tavolo" if ui_tavolo else "pulsanti"), func(): _cambia_ui(); _menu(), 560, 22, UI.SABBIA))
	v.add_child(UI.bottone("Come si gioca", _aiuto, 560, 26, UI.SABBIA))

func _aiuto() -> void:
	var v := _pagina_menu("Come si gioca")
	var righe := [
		"Vince chi ha più Punti Vittoria dopo 9 Anni (12 nella partita Epica). I punti vengono dai livelli delle cinque Province, dalle Unità, dalle Gemme e si perdono con gli Stenti.",
		"COSTRUZIONE. Peschi 3 Imprese e ne costruisci 2 gratis: ogni carta ha due lati, scegli quale. L'Impresa entra nella Coda alla posizione indicata e scende di un posto a ogni Anno fino al Territorio (Edifici) o all'Esercito (Unità).",
		"AZIONI. Scarta dal Territorio gli Edifici richiesti per migliorare una Provincia; compra Conoscenze, fortifica, sfama la Popolazione, accelera la Coda, manda la Carovana. Le Imprese che non costruisci restano nell'Entroterra (3 posti).",
		"POSTURA. In segreto: Lavoro (più rendita), Difesa (+5 contro le Invasioni) o Attacco (Campagne con coppie di Unità contro Minacce Incombenti o Entroterra altrui).",
		"EVENTI. Si rivela l'Evento dell'Anno. Nelle Invasioni la Minaccia (Anno, Stenti, Rotte, Minacce Incombenti, dadi) meno la tua Difesa dà i Danni: ogni Danno costa una risorsa, 3 se esaurisci Popolazione, 4 una Gemma, 5 un'Impresa.",
		"RACCOLTO. Ogni Provincia dà la sua rendita. Nel solitario devi anche tenere a bada il Fronte di Guerra: se supera 12 scatta l'Ultima Resistenza.",
	]
	for r in righe:
		v.add_child(UI.paragrafo(r, 1180, 22))
	v.add_child(UI.bottone("Indietro", _menu, 260, 26, UI.SABBIA))

func _riga_scelta(titolo: String, voci: Array, attuale, quando: Callable) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	var t := UI.testo(titolo, 24, UI.SABBIA)
	t.custom_minimum_size.x = 230
	h.add_child(t)
	for vv in voci:
		var b := UI.bottone(str(vv[1]), func(): quando.call(vv[0]), 150, 20, UI.ORO if vv[0] == attuale else UI.GRIGIO)
		h.add_child(b)
	return h

func _voci_fazioni() -> Array:
	var r := []
	for f in Dati.FAZIONI:
		r.append([f, Dati.FAZIONI[f]["n"]])
	return r

func _menu_solitario() -> void:
	var v := _pagina_menu("Solitario", "Difendi l'Impero dai Sarrukar e raggiungi i Punti Vittoria richiesti")
	v.add_child(_riga_scelta("Fazione", _voci_fazioni(), scelte["fazione"], func(x): scelte["fazione"] = x; _menu_solitario()))
	v.add_child(UI.paragrafo(Dati.FAZIONI[scelte["fazione"]]["d"], 1100, 21, UI.GRIGIO))
	var dv := []
	for d in Dati.DIFFICOLTA:
		dv.append([d, Dati.DIFFICOLTA[d]["n"]])
	v.add_child(_riga_scelta("Difficoltà", dv, scelte["difficolta"], func(x): scelte["difficolta"] = x; _menu_solitario()))
	if scelte["variante"] == "coop":
		scelte["variante"] = "base"
	v.add_child(_riga_scelta("Gioco", [["base", "Base"], ["eg", "Emerald Glades"]], scelte["variante"], func(x): scelte["variante"] = x; _menu_solitario()))
	v.add_child(_riga_scelta("Durata", [[false, "9 Anni"], [true, "Epica: 12"]], scelte["epica"], func(x): scelte["epica"] = x; _menu_solitario()))
	var saga := _saga()
	var voci_saga := [[false, "Partita singola"], [true, "Saga" if saga.is_empty() else "Saga: partita %d di 3" % int(saga["n"])]]
	v.add_child(_riga_scelta("Modalità", voci_saga, scelte["saga"], func(x): scelte["saga"] = x; _menu_solitario()))
	var tab: Dictionary = Dati.DIFFICOLTA_EG if scelte["variante"] == "eg" else Dati.DIFFICOLTA
	var D: Dictionary = tab[scelte["difficolta"]]
	var obiettivo: int = D["pv"][1 if scelte["epica"] else 0]
	var nota := "Traguardo: %d Punti Vittoria. Il Fronte parte da %d. Punti Prosperità per le Ricompense dei Serpens: %d." % [obiettivo, D["fronte"], D["pp"]]
	if scelte["saga"]:
		var n: int = 1 if saga.is_empty() else int(saga["n"])
		var tsaga: Dictionary = Dati.SAGA_PV_EG if scelte["variante"] == "eg" else Dati.SAGA_PV
		nota = "Saga in tre partite: questa è la %d. Traguardo %d Punti Vittoria; il Fronte riparte da dove l'hai lasciato e le Ricompense restano tue." % [n, tsaga[scelte["difficolta"]][n - 1]]
		if not saga.is_empty():
			nota += " Punti Prosperità guadagnati: %d." % int(saga.get("pp", 0))
	v.add_child(UI.paragrafo(nota, 1100, 21, UI.GRIGIO))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
	h.add_child(UI.bottone("Comincia", _avvia_solitario, 260))
	if scelte["saga"] and not _saga().is_empty():
		h.add_child(UI.bottone("Ricomincia la Saga", func(): rete.salva(CHIAVE_SAGA, ""); _menu_solitario(), 300, 22, UI.SABBIA))
	v.add_child(h)

func _saga() -> Dictionary:
	var d = JSON.parse_string(rete.carica(CHIAVE_SAGA)) if rete.carica(CHIAVE_SAGA) != "" else null
	return d if d is Dictionary and int(d.get("n", 1)) <= 3 else {}

func _avvia_solitario() -> void:
	var cfg := {"modo": "solitario", "variante": scelte["variante"], "giocatori": [{"nome": "Tu", "fazione": scelte["fazione"], "ia": false}], "epica": scelte["epica"], "difficolta": scelte["difficolta"]}
	if scelte["saga"]:
		var saga := _saga()
		cfg["saga"] = saga if not saga.is_empty() else {"n": 1, "pp": 0, "premi": [], "fazioni": []}
	_avvia(cfg)

func _righe_variante(v: VBoxContainer, rifai: Callable) -> void:
	v.add_child(_riga_scelta("Gioco", [["base", "Base"], ["eg", "Emerald Glades"], ["coop", "Cooperativo"]], scelte["variante"], func(x): scelte["variante"] = x; rifai.call()))
	if scelte["variante"] == "coop":
		var dv := []
		for d in Dati.DIFF_COOP:
			dv.append([d, Dati.DIFF_COOP[d]["n"]])
		v.add_child(_riga_scelta("Difficoltà", dv, scelte["dif_coop"], func(x): scelte["dif_coop"] = x; rifai.call()))
		v.add_child(UI.paragrafo("Insieme difendete la Fortezza: se una Rocca cade, l'Alleanza perde. Alla fine si sommano i Punti Vittoria di tutti e quelli di Mura, Rocche e Aggiunte.", 1100, 20, UI.GRIGIO))
	elif scelte["variante"] == "eg":
		v.add_child(UI.paragrafo("Emerald Glades: a ogni Anno si rivela anche un'Opportunità; le Minacce sconfitte vanno nel Territorio (+2 Difesa) e lasciano Forze Sparse.", 1100, 20, UI.GRIGIO))

func _cfg_variante(cfg: Dictionary) -> Dictionary:
	cfg["variante"] = scelte["variante"]
	if scelte["variante"] == "coop":
		cfg["difficolta"] = scelte["dif_coop"]
	return cfg

func _menu_locale() -> void:
	var v := _pagina_menu("Stesso schermo", "Da 2 a 4 Regni, con giocatori umani e IA")
	_righe_variante(v, _menu_locale)
	v.add_child(_riga_scelta("Giocatori", [[2, "2"], [3, "3"], [4, "4"]], scelte["n"], func(x): scelte["n"] = x; _menu_locale()))
	for i in scelte["n"]:
		var P: Dictionary = scelte["posti"][i]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 10)
		var t := UI.testo("Regno %d" % (i + 1), 24, UI.SABBIA)
		t.custom_minimum_size.x = 230
		h.add_child(t)
		h.add_child(UI.bottone("Umano" if P["tipo"] == "umano" else "IA", func(): P["tipo"] = "ia" if P["tipo"] == "umano" else "umano"; _menu_locale(), 150, 20, UI.SABBIA))
		h.add_child(UI.bottone(Dati.FAZIONI[P["fazione"]]["n"], func(): _fazione_dopo(i); _menu_locale(), 260, 20, Dati.FAZIONI[P["fazione"]]["col"].lightened(0.35)))
		v.add_child(h)
	v.add_child(_riga_scelta("Durata", [[false, "9 Anni"], [true, "Epica: 12"]], scelte["epica"], func(x): scelte["epica"] = x; _menu_locale()))
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 14)
	h2.alignment = BoxContainer.ALIGNMENT_CENTER
	h2.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
	h2.add_child(UI.bottone("Comincia", _avvia_locale, 260))
	v.add_child(h2)

func _fazione_dopo(i: int) -> void:
	var fz: Array = Dati.FAZIONI.keys()
	var usate := []
	for j in scelte["n"]:
		if j != i:
			usate.append(scelte["posti"][j]["fazione"])
	var k: int = fz.find(scelte["posti"][i]["fazione"])
	for passo in fz.size():
		k = (k + 1) % fz.size()
		if not usate.has(fz[k]):
			break
	scelte["posti"][i]["fazione"] = fz[k]

func _avvia_locale() -> void:
	var gioc := []
	var usate := []
	for i in scelte["n"]:
		var P: Dictionary = scelte["posti"][i]
		if usate.has(P["fazione"]):
			_fazione_dopo(i)
		usate.append(P["fazione"])
		gioc.append({"nome": ("Regno %d" % (i + 1)) if P["tipo"] == "umano" else "IA %s" % Dati.FAZIONI[P["fazione"]]["n"], "fazione": P["fazione"], "ia": P["tipo"] == "ia"})
	_avvia(_cfg_variante({"modo": "locale", "giocatori": gioc, "epica": scelte["epica"]}))

# ================================================================== stanze: TV con i telefoni e partita online

func _menu_tv() -> void:
	tv = true
	online = false
	_apri_stanza()

func _menu_online() -> void:
	tv = false
	online = true
	_apri_stanza()

func _apri_stanza() -> void:
	var v := _pagina_menu("Tavolo sulla TV" if tv else "Partita online")
	if not rete.web:
		v.add_child(UI.paragrafo("Le stanze funzionano dalla versione web del gioco, aperta nel browser.", 900, 22))
		v.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
		return
	v.add_child(UI.testo("Apro la stanza...", 24))
	v.add_child(UI.bottone("Indietro", func(): rete.chiudi(); _menu(), 220, 26, UI.SABBIA))
	rete.avvia("")

func _lobby() -> void:
	var v := _pagina_menu("Stanza %s" % codice_stanza, "Inquadra il QR con il telefono" if tv else "Gli altri entrano dal menu con questo codice")
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 30)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(h)
	if tv:
		var q := QR.new()
		q.dati = qr_dati
		q.custom_minimum_size = Vector2(330, 330)
		h.add_child(q)
	var c := VBoxContainer.new()
	c.custom_minimum_size.x = 520
	h.add_child(c)
	c.add_child(UI.testo("Giocatori entrati: %d" % lobby.size(), 26, UI.ORO))
	for uid in lobby:
		var f: String = lobby[uid]["fazione"]
		c.add_child(UI.testo("%s - %s" % [lobby[uid]["nome"], Dati.FAZIONI[f]["n"] if f != "" else "fazione a caso"], 24))
	var massimo := 4 - lobby.size() - (0 if tv else 1)
	scelte["ia_tv"] = clamp(scelte["ia_tv"], 0, max(massimo, 0))
	var voci := []
	for i in range(0, max(massimo, 0) + 1):
		voci.append([i, str(i)])
	v.add_child(_riga_scelta("Regni dell'IA", voci, scelte["ia_tv"], func(x): scelte["ia_tv"] = x; _lobby()))
	if online:
		v.add_child(_riga_scelta("La tua fazione", _voci_fazioni(), scelte["fazione"], func(x): scelte["fazione"] = x; _lobby()))
	_righe_variante(v, _lobby)
	v.add_child(_riga_scelta("Durata", [[false, "9 Anni"], [true, "Epica: 12"]], scelte["epica"], func(x): scelte["epica"] = x; _lobby()))
	var h2 := HBoxContainer.new()
	h2.add_theme_constant_override("separation", 14)
	h2.alignment = BoxContainer.ALIGNMENT_CENTER
	h2.add_child(UI.bottone("Indietro", func(): rete.chiudi(); _menu(), 220, 26, UI.SABBIA))
	var tot: int = lobby.size() + scelte["ia_tv"] + (1 if online else 0)
	if tot >= 2 and lobby.size() >= 1:
		h2.add_child(UI.bottone("Comincia", _avvia_stanza, 260))
	v.add_child(h2)

func _avvia_stanza() -> void:
	var fz: Array = Dati.FAZIONI.keys()
	var usate := []
	var gioc := []
	var posti := {}
	if online:
		usate.append(scelte["fazione"])
		gioc.append({"nome": "Chi ospita", "fazione": scelte["fazione"], "ia": false})
	for uid in lobby:
		var f: String = lobby[uid]["fazione"]
		if f == "" or usate.has(f):
			for x in fz:
				if not usate.has(x):
					f = x
					break
		usate.append(f)
		posti[gioc.size()] = uid
		gioc.append({"nome": lobby[uid]["nome"], "fazione": f, "ia": false})
	for i in scelte["ia_tv"]:
		for x in fz:
			if not usate.has(x):
				usate.append(x)
				gioc.append({"nome": "IA %s" % Dati.FAZIONI[x]["n"], "fazione": x, "ia": true})
				break
	_avvia(_cfg_variante({"modo": "locale", "giocatori": gioc, "epica": scelte["epica"]}))
	remoti = posti
	_pubblica()
	_ridisegna()

func _finestra_entra(codice: String) -> void:
	var v := _pagina_menu("Entra in una stanza")
	if not rete.web:
		v.add_child(UI.paragrafo("Le stanze funzionano dalla versione web del gioco, aperta nel browser.", 900, 22))
		v.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
		return
	var ec := LineEdit.new()
	ec.placeholder_text = "Codice di 4 lettere"
	ec.text = codice
	ec.max_length = 4
	ec.custom_minimum_size = Vector2(420, 60)
	ec.add_theme_font_size_override("font_size", 30)
	v.add_child(ec)
	var en := LineEdit.new()
	en.placeholder_text = "Il tuo nome"
	en.text = rete.carica("tgr_nome")
	en.max_length = 16
	en.custom_minimum_size = Vector2(420, 60)
	en.add_theme_font_size_override("font_size", 30)
	v.add_child(en)
	v.add_child(_riga_scelta("Fazione", _voci_fazioni(), scelte["fazione"], func(x): scelte["fazione"] = x; _finestra_entra(ec.text)))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
	h.add_child(UI.bottone("Entra", func():
		var c := ec.text.strip_edges().to_upper()
		var n := en.text.strip_edges()
		if c.length() == 4 and n != "":
			rete.salva("tgr_nome", n)
			ospite = true
			online = true
			rete.entra(c, n), 260))
	v.add_child(h)

func _evento_rete(e: Dictionary) -> void:
	match e.get("e", ""):
		"stanza":
			codice_stanza = e.get("codice", "")
			url_stanza = e.get("url", "")
			qr_dati = rete.qr(url_stanza)
			if m == null:
				_lobby()
			else:
				_pubblica()
		"dentro":
			mio_uid = e.get("uid", "")
			rete.azione("fazione", {"id": scelte["fazione"]})
			var v := _pagina_menu("Sei nella stanza %s" % rete.codice, "La partita comincia quando chi ospita preme Comincia")
			v.add_child(UI.bottone("Esci dalla stanza", func(): rete.chiudi(); _menu(), 300, 24, UI.SABBIA))
		"stato":
			if ospite:
				_stato_ospite(str(e.get("j", "")))
		"errore":
			var v := _pagina_menu("Stanza", "Non riesco a collegarmi: %s" % str(e.get("msg", "")))
			v.add_child(UI.bottone("Indietro", _menu, 220, 26, UI.SABBIA))
		"entra":
			if m == null and not ospite:
				if not lobby.has(e["uid"]):
					lobby[e["uid"]] = {"nome": e.get("nome", "Giocatore"), "fazione": ""}
				else:
					lobby[e["uid"]]["nome"] = e.get("nome", "Giocatore")
				_lobby()
		"esce":
			if m == null and lobby.has(e["uid"]):
				lobby.erase(e["uid"])
				_lobby()
		"azione":
			_azione_remota(e)
		"salvataggio":
			if m == null and str(e.get("j", "")) != "" and rete.carica(CHIAVE) == "":
				rete.salva(CHIAVE, str(e["j"]))
				_menu()

func _azione_remota(e: Dictionary) -> void:
	var p = JSON.parse_string(str(e.get("p", "")))
	if not (p is Dictionary):
		return
	var uid: String = e.get("uid", "")
	if e.get("k", "") == "fazione":
		if m == null and lobby.has(uid) and Dati.FAZIONI.has(p.get("id", "")):
			lobby[uid]["fazione"] = p["id"]
			_lobby()
		return
	if m == null or m.S["attesa"] == null or ospite:
		return
	var at: Dictionary = m.S["attesa"]
	if int(p.get("n", -1)) != int(m.S["n"]) or at["tipo"] == "fine":
		return
	if remoti.get(int(at["g"]), "") != uid:
		return
	if m.fai(int(p.get("i", -1))):
		_dopo_mossa()

func _stato_ospite(j: String) -> void:
	var d = JSON.parse_string(j)
	if not (d is Dictionary) or not d.has("S"):
		return
	m = Motore.new()
	m.S = Motore._interi(d["S"])
	mio_posto = -1
	for k in d.get("posti", {}):
		if k == mio_uid:
			mio_posto = int(d["posti"][k])
	if not strato_gioco.visible:
		vista = max(mio_posto, 0)
		_entra_in_gioco()
	_ridisegna()

func _pubblica() -> void:
	## Manda lo stato ai telefoni e agli ospiti online.
	if not (tv or online) or ospite or m == null or codice_stanza == "":
		return
	var S: Dictionary = m.S
	var at = S["attesa"]
	var gioc := []
	for g in S["G"].size():
		var G: Dictionary = S["G"][g]
		gioc.append({"nome": G["nome"], "fazione": Dati.FAZIONI[G["fazione"]]["n"], "pv": m.punteggio(g)["Totale"], "oro": Dati.oro(G["arg"]), "mat": G["mat"], "cibo": G["cibo"],
			"gemme": G["gemme"], "pop": G["pop"], "det": G["det"], "forti": G["forti"], "unita": m.unita(g)})
	var mani := {}
	for g in remoti:
		var G: Dictionary = S["G"][g]
		var carte := []
		for c in G["mano"] + G["entro"]:
			carte.append({"nome": m._nome_carta(c), "img": Dati.img_carta(c)})
		var previsti := []
		for r in G["visti"]:
			if S["eventi"][r - 1]["coperto"]:
				previsti.append({"anno": r, "nome": Dati.ev(S["eventi"][r - 1]["id"])["n"], "img": Dati.ev(S["eventi"][r - 1]["id"])["img"]})
		var prov := []
		for p in Dati.PROV:
			prov.append("%s %s" % [Dati.NOME_PROV[p], Dati.ROMANI[G["prov"][p]]])
		mani[remoti[g]] = {"posto": g, "carte": carte, "previsti": previsti, "prov": prov, "minaccia": m.minaccia(g), "difesa": m.difesa_fissa(g)}
	var d := {"n": S["n"], "round": S["round"], "ultimo": S["ultimo"], "fase": NOMI_FASE.get(S["fase"], ""), "G": gioc, "mani": mani, "log": S["log"].slice(max(0, S["log"].size() - 6)), "att": null}
	if at != null:
		if at["tipo"] == "fine":
			d["att"] = {"tipo": "fine", "classifica": at["classifica"]}
		elif remoti.has(int(at["g"])):
			var op := []
			for o in at["op"]:
				op.append({"t": o["t"], "img": o.get("img", "")})
			d["att"] = {"tipo": "scelta", "uid": remoti[int(at["g"])], "chi": m.nome(at["g"]), "titolo": at["titolo"], "op": op}
		else:
			d["att"] = {"tipo": "aspetta", "chi": m.nome(at["g"])}
	if online:
		var copia: Dictionary = S.duplicate()
		copia["log"] = S["log"].slice(max(0, S["log"].size() - 30))
		d["S"] = copia
		var posti := {}
		for g in remoti:
			posti[remoti[g]] = g
		d["posti"] = posti
	rete.stato(d)

# ================================================================== partita

func _avvia(cfg: Dictionary) -> void:
	if not cfg.has("seme"):
		cfg["seme"] = randi() % 1000000
	m = Motore.nuova(cfg)
	if cfg.get("tutorial", false):
		m.S["tut"] = 0
		m.S["tut_visti"] = []
		m.S["tut_congedo"] = false
		guida_aperta = true
	remoti = {}
	vista = 0
	_entra_in_gioco()
	_dopo_mossa()

func _riprendi() -> void:
	var d = JSON.parse_string(rete.carica(CHIAVE))
	if not (d is Dictionary):
		rete.salva(CHIAVE, "")
		_menu()
		return
	m = Motore.new()
	m.S = Motore._interi(d)
	remoti = {}
	vista = 0
	_entra_in_gioco()
	_dopo_mossa()

func _entra_in_gioco() -> void:
	tavolo.azzera_tiri()
	strato_menu.visible = false
	UI.svuota(strato_menu)
	strato_gioco.visible = true
	tavolo.vista_piatta(tv)
	tavolo.inquadra(-1 if tv else vista, m.S["G"].size())
	pagina = 0

func _locale(g: int) -> bool:
	## Vero se la decisione del posto g si prende su questo schermo.
	if m == null or g < 0:
		return false
	if ospite:
		return g == mio_posto
	return not m.S["G"][g]["ia"] and not remoti.has(g)

func _fai(i: int) -> void:
	if m == null or m.S["attesa"] == null:
		return
	if ospite:
		rete.azione("mossa", {"n": m.S["n"], "i": i})
		UI.svuota(col_scelte)
		col_scelte.add_child(UI.paragrafo("Scelta inviata...", 500, 22))
		return
	var tipo: String = m.S["attesa"]["tipo"]
	var guidata := _tutorial() and tut_guidato and i == tut_rec
	if m.fai(i):
		if _tutorial():
			if guidata:
				m.S["tut"] = int(m.S.get("tut", 0)) + 1
			elif int(m.S.get("tut", 0)) >= Tutorial.COPIONE.size():
				m.S["tut_congedo"] = true
				if not m.S["tut_visti"].has(tipo):
					m.S["tut_visti"].append(tipo)
		_dopo_mossa()

func _dopo_mossa() -> void:
	pagina = 0
	anteprima.visible = false
	if not ospite:
		if m.finita():
			rete.salva(CHIAVE, "")
			rete.salva_remoto("")
		else:
			var j := m.in_json()
			rete.salva(CHIAVE, j)
		_pubblica()
	var at = m.S["attesa"]
	if at != null and at["tipo"] != "fine" and _locale(at["g"]) and not tv and vista != at["g"]:
		vista = at["g"]
		tavolo.inquadra(vista, m.S["G"].size())
	_ridisegna()
	if at != null and at["tipo"] != "fine" and not ospite and m.S["G"][at["g"]]["ia"] and not ia_in_corso:
		ia_in_corso = true
		get_tree().create_timer(0.45).timeout.connect(_turno_ia)

func _turno_ia() -> void:
	ia_in_corso = false
	if m == null or m.S["attesa"] == null or m.finita() or ospite:
		return
	var at: Dictionary = m.S["attesa"]
	if not m.S["G"][at["g"]]["ia"]:
		return
	# le scelte di routine dell'IA scorrono in blocco, per non far aspettare
	var k := 0
	while k < 12 and not m.finita() and m.S["G"][m.S["attesa"]["g"]]["ia"]:
		var tipo: String = m.S["attesa"]["tipo"]
		m.fai(IA.scegli(m))
		k += 1
		if tipo in ["postura", "tiro", "campagne", "difesa"]:
			break
	_dopo_mossa()

# ================================================================== disegno

func _ridisegna() -> void:
	if m == null:
		return
	var S: Dictionary = m.S
	vista = clamp(vista, 0, S["G"].size() - 1)
	# barra in alto
	UI.svuota(barra)
	barra.add_child(UI.testo("The Gilded Realms", 30, UI.ORO, true))
	barra.add_child(UI.testo("Anno %d di %d - Era %s" % [max(S["round"], 1), S["ultimo"], "I" if S["round"] <= 6 else "II"], 24))
	for f in ["costruzione", "azione", "eventi", "raccolto"]:
		var attiva: bool = S["fase"] == f
		var pf := UI.pannello(UI.ORO if attiva else Color(0.22, 0.2, 0.18), Color(0, 0, 0, 0), 6)
		pf.add_child(UI.testo(NOMI_FASE[f], 20, UI.SCURO if attiva else UI.GRIGIO))
		barra.add_child(pf)
	var note := []
	for x in S["minacce"]:
		note.append("%s (%d)" % [Dati.ev(x["id"])["n"].replace("Minaccia Incombente: ", ""), Dati.ev(x["id"])["min"]])
	var avviso := ("Minacce: " + ", ".join(note)) if not note.is_empty() else ""
	if S["solo"]:
		avviso = "Fronte %d di 12, traguardo %d PV. %s" % [S["fronte"]["pos"], S["fronte"]["pv"], avviso]
	var la := UI.testo(avviso, 20, UI.ROSSO)
	la.clip_text = true
	la.custom_minimum_size.x = 80
	la.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	barra.add_child(la)
	if codice_stanza != "" and (tv or online):
		barra.add_child(UI.testo("Stanza %s" % codice_stanza, 22, UI.ORO))
	barra.add_child(UI.bottone("Tavolo", func(): tavolo.inquadra(-1, m.S["G"].size()), 110, 18, UI.SABBIA))
	barra.add_child(UI.bottone("Regno", func(): _finestra_regno(vista), 110, 18, UI.SABBIA))
	barra.add_child(UI.bottone("Eventi", _finestra_eventi, 110, 18, UI.SABBIA))
	if _tutorial():
		barra.add_child(UI.bottone("Guida", func(): guida_aperta = not guida_aperta; _disegna_scelte(), 110, 18, UI.ORO))
	if not tv:
		barra.add_child(UI.bottone("Pulsanti" if ui_tavolo else "Sul tavolo", func(): _cambia_ui(); _ridisegna(), 130, 18, UI.SABBIA))
	barra.add_child(UI.bottone("Diario", _finestra_diario, 110, 18, UI.SABBIA))
	barra.add_child(UI.bottone("Schermo", func(): rete.schermo_intero(), 110, 18, UI.SABBIA))
	barra.add_child(UI.bottone("Menu", _chiedi_menu, 110, 18, UI.SABBIA))
	# giocatori
	UI.svuota(col_giocatori)
	var at = S["attesa"]
	for g in S["G"].size():
		col_giocatori.add_child(_scheda_giocatore(g, at != null and at["g"] == g))
	var mostra: bool = S["fase"] in ["eventi", "raccolto", "fine"]
	tavolo.aggiorna(m, vista if (_locale(vista) and not tv) else -1, mostra)
	_disegna_scelte()
	_disegna_diario()

func _scheda_giocatore(g: int, di_turno: bool) -> Control:
	var G: Dictionary = m.S["G"][g]
	var col: Color = Dati.FAZIONI[G["fazione"]]["col"]
	var p := UI.pannello(col.darkened(0.62) if g == vista else Color(0.11, 0.1, 0.095), UI.ORO if di_turno else col.darkened(0.2), 8)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 1)
	p.add_child(v)
	var h := HBoxContainer.new()
	var n := UI.testo(G["nome"], 22, UI.ORO if di_turno else UI.SABBIA)
	n.clip_text = true
	n.custom_minimum_size.x = 190
	n.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(n)
	h.add_child(UI.testo("%d PV" % m.punteggio(g)["Totale"], 22, UI.ORO))
	v.add_child(h)
	v.add_child(UI.testo("%s - %s" % [Dati.FAZIONI[G["fazione"]]["n"], Dati.RANGHI[G["prov"]["inf"]]], 17, col.lightened(0.5)))
	v.add_child(UI.testo("%s   Materiali %d   Provviste %d" % [Dati.oro(G["arg"]), G["mat"], G["cibo"]], 17))
	v.add_child(UI.testo("Gemme %d   Popolazione %d di 6   Unità %d" % [G["gemme"], G["pop"], m.unita(g)], 17))
	var extra := "Fortificazioni %d   Determinazione %d" % [G["forti"], G["det"]]
	if G["fazione"] == "ender":
		extra += "   Autorità %d" % G["aut"]
	if G["fazione"] == "lorian":
		extra += "   Fortuna %d" % G["fortuna"]
	v.add_child(UI.testo(extra, 17))
	var liv := []
	for pr in Dati.PROV:
		liv.append("%s %s" % [Dati.NOME_PROV[pr].substr(0, 3), Dati.ROMANI[G["prov"][pr]]])
	v.add_child(UI.testo("  ".join(liv), 17, UI.GRIGIO))
	p.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT:
			if vista == g:
				_finestra_regno(g)
			else:
				vista = g
				if not tv:
					tavolo.inquadra(g, m.S["G"].size())
				_ridisegna())
	return p

func _disegna_scelte() -> void:
	UI.svuota(col_scelte)
	UI.svuota(strato_tavolo)
	tavolo.imposta_zone([])
	tavolo.imposta_sorgenti([])
	pannello_destro.visible = not ui_tavolo or tv
	if ui_tavolo and not tv:
		_disegna_tavolo_ui()
		return
	var at = m.S["attesa"]
	tut_rec = -1
	tut_guidato = false
	tut_contenuto = {}
	if guida != null:
		guida.visible = false
	if at == null:
		return
	if at["tipo"] == "fine":
		_fine()
		return
	var g: int = at["g"]
	var tit := UI.paragrafo(at["titolo"], 520, 24, UI.ORO)
	col_scelte.add_child(tit)
	if not _locale(g):
		var come := "sta decidendo" if m.S["G"][g]["ia"] else "decide dal suo dispositivo"
		col_scelte.add_child(UI.paragrafo("%s %s." % [m.nome(g), come], 520, 22))
		return
	var G: Dictionary = m.S["G"][g]
	if _tutorial():
		_prepara_guida(at)
	if at["tipo"] in ["difesa", "postura", "danni"]:
		var voci := m.minaccia_fissa(g)
		var parti := []
		for k in voci:
			parti.append("%s %d" % [k, voci[k]])
		col_scelte.add_child(UI.paragrafo("Minaccia nota: %d (%s). Difesa di base: %d." % [m.minaccia(g), ", ".join(parti), m.difesa_fissa(g)], 520, 18, UI.GRIGIO))
		var noto := m.evento_visibile(g, m.S["round"])
		if noto != "" and m.S["eventi"][m.S["round"] - 1]["coperto"]:
			col_scelte.add_child(UI.paragrafo("Hai Previsto l'Evento di quest'anno: %s." % Dati.ev(noto)["n"], 520, 18, UI.ORO))
	var op: Array = at["op"]
	var per_pagina := 14
	var pagine: int = int(ceil(op.size() / float(per_pagina)))
	if tut_rec >= 0 and pag_chiave != int(m.S["n"]):
		pag_chiave = int(m.S["n"])
		pagina = tut_rec / per_pagina
	pagina = clamp(pagina, 0, max(pagine - 1, 0))
	var da := pagina * per_pagina
	var a: int = min(op.size(), da + per_pagina)
	var due_colonne: bool = a - da > 7
	var griglia := GridContainer.new()
	griglia.columns = 2 if due_colonne else 1
	griglia.add_theme_constant_override("h_separation", 6)
	griglia.add_theme_constant_override("v_separation", 6)
	col_scelte.add_child(griglia)
	for i in range(da, a):
		var b := _bottone_scelta(op[i], i, 264.0 if due_colonne else 534.0)
		if i == tut_rec:
			var oro := Color(1.0, 0.83, 0.38)
			b.add_theme_stylebox_override("normal", UI.riquadro(oro, Color(1, 0.97, 0.88), 4, 10, 12))
			b.add_theme_stylebox_override("hover", UI.riquadro(oro.lightened(0.15), Color(1, 1, 1), 4, 10, 12))
		elif tut_guidato:
			b.disabled = true
		griglia.add_child(b)
	if tut_rec >= 0 and not tut_guidato:
		col_scelte.add_child(UI.paragrafo("In oro la scelta che farebbe l'IA: puoi fare diversamente.", 520, 17, UI.GRIGIO))
	if pagine > 1:
		var h := HBoxContainer.new()
		h.alignment = BoxContainer.ALIGNMENT_CENTER
		h.add_theme_constant_override("separation", 10)
		h.add_child(UI.bottone("Precedenti", func(): pagina -= 1; _disegna_scelte(), 170, 18, UI.SABBIA))
		h.add_child(UI.testo("%d di %d" % [pagina + 1, pagine], 20))
		h.add_child(UI.bottone("Altre scelte", func(): pagina += 1; _disegna_scelte(), 170, 18, UI.SABBIA))
		col_scelte.add_child(h)
	if not (G["mano"].is_empty() and G["entro"].is_empty()) and at["tipo"] in ["costruisci", "azioni", "postura"]:
		col_scelte.add_child(UI.testo("Le tue Imprese (mano ed Entroterra)", 18, UI.GRIGIO))
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 4)
		var tutte: Array = G["mano"] + G["entro"]
		var alt: float = min(150.0, 520.0 / max(tutte.size(), 1) / 0.66)
		for c in tutte:
			var cc := UI.carta(Dati.img(Dati.img_carta(c)), alt)
			cc.mouse_entered.connect(func(): _mostra_anteprima(Dati.img_carta(c)))
			cc.mouse_exited.connect(func(): anteprima.visible = false)
			cc.pressed.connect(func(): _carta_grande(Dati.img_carta(c)))
			fila.add_child(cc)
		col_scelte.add_child(fila)

# ================================================================== gioco sul tavolo

func _cambia_ui() -> void:
	ui_tavolo = not ui_tavolo
	rete.salva(CHIAVE_UI, "tavolo" if ui_tavolo else "pulsanti")

func _disegna_tavolo_ui() -> void:
	tut_rec = -1
	tut_guidato = false
	tut_contenuto = {}
	guida.visible = false
	tav_mappa = {}
	var at = m.S["attesa"]
	if at == null:
		return
	if at["tipo"] == "fine":
		_fine()
		return
	var rt := tavolo.get_global_rect()
	if rt.size.x < 10:
		return
	# l'invito in alto: di chi è il turno e cosa si fa
	var locale := _locale(at["g"])
	var pt := UI.pannello(Color(0.1, 0.09, 0.08, 0.88), UI.ORO.darkened(0.3), 10)
	var vt := VBoxContainer.new()
	pt.add_child(vt)
	vt.add_child(UI.testo(at["titolo"], 24, UI.ORO))
	var aiuto: String = Interazione.SUGGERIMENTI.get(at["tipo"], "") if locale else "%s %s." % [m.nome(at["g"]), "sta decidendo" if m.S["G"][at["g"]]["ia"] else "decide dal suo dispositivo"]
	if aiuto != "":
		vt.add_child(UI.paragrafo(aiuto, 620, 18, UI.SABBIA))
	if locale and at["tipo"] in ["difesa", "postura", "danni"]:
		var g: int = at["g"]
		vt.add_child(UI.paragrafo("Minaccia nota: %d. Difesa di base: %d." % [m.minaccia(g), m.difesa_fissa(g)], 620, 17, UI.GRIGIO))
	strato_tavolo.add_child(pt)
	pt.position = Vector2(rt.position.x + rt.size.x - 680, rt.position.y + 10)
	pt.custom_minimum_size.x = 660
	if not locale:
		return
	if _tutorial():
		_prepara_guida(at)
	var mp := Interazione.mappa(m, at)
	if tut_guidato:
		mp = Interazione.filtra(mp, tut_rec)
	# ciò che sul tavolo non ha un posto visibile resta come pulsante
	for k in mp["zone"].keys():
		if not tavolo.ancore.has(k):
			for i in mp["zone"][k]:
				if not mp["pulsanti"].has(i):
					mp["pulsanti"].append(i)
			mp["zone"].erase(k)
	mp["pulsanti"].sort()
	tav_mappa = mp
	# zone del tavolo: da toccare, o dove rilasciare ciò che si trascina
	var zone := {}
	for k in mp["zone"]:
		zone[k] = {"k": k, "drop": [], "forte": mp["zone"][k].has(tut_rec)}
	for x in mp["mano"] + mp["sorgenti"].map(func(q): return q["dati"]):
		for b in x["bersagli"]:
			if not zone.has(b):
				zone[b] = {"k": b, "drop": [], "forte": false, "solo_drop": true}
			zone[b]["drop"].append(x["drop"])
	tavolo.imposta_zone(zone.values())
	tavolo.imposta_sorgenti(mp["sorgenti"])
	# la mano in basso: carte e segnalini da trascinare o toccare
	if not mp["mano"].is_empty():
		var fila := HBoxContainer.new()
		fila.add_theme_constant_override("separation", 8)
		fila.alignment = BoxContainer.ALIGNMENT_CENTER
		var n: int = mp["mano"].size()
		var alt: float = clamp((rt.size.x - 360.0) / max(n, 1) / 0.72, 110.0, 200.0)
		for x in mp["mano"]:
			var c := Trascinabile.new()
			c.texture = UI.img(Dati.img(x["img"]))
			if x.get("gettone", false):
				c.custom_minimum_size = Vector2(alt * 0.6, alt * 0.6)
				c.stretch_mode = TextureRect.STRETCH_SCALE
				c.tondo()
			elif x.get("tessera", false):
				c.custom_minimum_size = Vector2(alt * 0.85, alt * 0.52)
			else:
				c.custom_minimum_size = Vector2(alt * 0.66, alt)
			c.tooltip_text = x["titolo"]
			if x.get("ferma", false) or x["ops"].is_empty():
				c.self_modulate = Color(0.55, 0.55, 0.55)
			else:
				c.dati = {"drop": x["drop"], "bersagli": x["bersagli"], "ops": x["ops"]}
				var ops: Array = x["ops"]
				c.toccato.connect(func(): _scegli_fra(ops, get_viewport().get_mouse_position()))
			var im: String = x["img"]
			if not x.get("gettone", false):
				c.mouse_entered.connect(func(): _mostra_anteprima(im))
				c.mouse_exited.connect(func(): anteprima.visible = false)
			fila.add_child(c)
		strato_tavolo.add_child(fila)
		fila.reset_size()
		var largo: float = rt.size.x - (330.0 if not mp["pulsanti"].is_empty() else 0.0)
		fila.position = Vector2(rt.position.x + max(8.0, (largo - fila.size.x) * 0.5), rt.end.y - fila.size.y - 8)
	# pulsanti rimasti (Fine, Tira, Basta così e le mosse speciali), in basso a destra
	if not mp["pulsanti"].is_empty():
		var vb := VBoxContainer.new()
		vb.add_theme_constant_override("separation", 6)
		for i in mp["pulsanti"]:
			var o: Dictionary = at["op"][i]
			var fine: bool = o["a"].get("k", "") == "fine"
			var b := UI.bottone(o["t"], func(): _fai(i), 300, 17, UI.ORO if fine or i == tut_rec else UI.SABBIA)
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size = Vector2(300, 46)
			vb.add_child(b)
		strato_tavolo.add_child(vb)
		vb.reset_size()
		vb.position = Vector2(rt.end.x - vb.size.x - 10, rt.end.y - vb.size.y - 10)
	# scelte senza un posto sul tavolo: carte da scegliere al centro
	if not mp["scelta"].is_empty():
		_scelta_carte(at, mp["scelta"], rt)
	if tut_guidato and guida.visible:
		guida.position = Vector2(rt.position.x + 10, rt.position.y + 10)
	suggerimento = UI.testo("", 18, UI.SABBIA)
	suggerimento.visible = false
	var sp := UI.pannello(Color(0.08, 0.07, 0.06, 0.92), UI.ORO.darkened(0.2), 6)
	sp.add_child(suggerimento)
	sp.visible = false
	sp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sp.name = "suggerimento"
	strato_tavolo.add_child(sp)

func _scelta_carte(at: Dictionary, ops: Array, rt: Rect2) -> void:
	var p := UI.pannello(Color(0.1, 0.09, 0.08, 0.93), UI.ORO.darkened(0.2), 18)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var flusso := HFlowContainer.new()
	flusso.add_theme_constant_override("h_separation", 12)
	flusso.add_theme_constant_override("v_separation", 12)
	v.add_child(flusso)
	var con_img := 0
	for i in ops:
		if at["op"][i].has("img"):
			con_img += 1
	var alt: float = 250.0 if con_img <= 5 else (200.0 if con_img <= 8 else 150.0)
	var largo := 0.0
	for i in ops:
		largo += (alt * 0.72 if at["op"][i].has("img") else 300.0) + 12.0
	flusso.custom_minimum_size.x = min(rt.size.x - 60, max(largo, 320.0))
	for i in ops:
		var o: Dictionary = at["op"][i]
		var bloccata: bool = tut_guidato and i != tut_rec
		if o.has("img"):
			var cv := VBoxContainer.new()
			var img: String = o["img"]
			var c := UI.carta(Dati.img(img), alt, func(): _fai(i))
			c.disabled = bloccata
			if bloccata:
				c.modulate = Color(0.5, 0.5, 0.5)
			c.mouse_entered.connect(func(): _mostra_anteprima(img))
			c.mouse_exited.connect(func(): anteprima.visible = false)
			cv.add_child(c)
			var l := UI.paragrafo(o["t"], c.custom_minimum_size.x, 15, UI.ORO if i == tut_rec else UI.SABBIA)
			l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			cv.add_child(l)
			flusso.add_child(cv)
		else:
			var b := UI.bottone(o["t"], func(): _fai(i), 300, 17, UI.ORO if i == tut_rec else UI.SABBIA)
			b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
			b.custom_minimum_size = Vector2(300, 50)
			b.disabled = bloccata
			flusso.add_child(b)
	strato_tavolo.add_child(p)
	p.reset_size()
	p.position = Vector2(rt.position.x + (rt.size.x - p.size.x) * 0.5, rt.position.y + max(120.0, (rt.size.y - p.size.y) * 0.5))

func _scegli_fra(ops: Array, pos: Vector2) -> void:
	## Una sola mossa: la fa. Più mosse sullo stesso elemento: un piccolo menu accanto al punto toccato.
	if ops.is_empty():
		return
	if ops.size() == 1:
		_fai(ops[0])
		return
	var at: Dictionary = m.S["attesa"]
	var velo := Control.new()
	velo.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	velo.mouse_filter = Control.MOUSE_FILTER_STOP
	strato_tavolo.add_child(velo)
	velo.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			velo.queue_free())
	var p := UI.pannello(Color(0.1, 0.09, 0.08, 0.96), UI.ORO, 10)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	for i in ops:
		var b := UI.bottone(at["op"][i]["t"], func(): velo.queue_free(); _fai(i), 360, 17, UI.ORO if i == tut_rec else UI.SABBIA)
		b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		b.custom_minimum_size = Vector2(360, 46)
		v.add_child(b)
	velo.add_child(p)
	p.reset_size()
	var vs := get_viewport_rect().size
	p.position = Vector2(clamp(pos.x + 12, 0, vs.x - p.size.x - 8), clamp(pos.y - p.size.y * 0.5, 60, vs.y - p.size.y - 8))

func _zona_premuta(i: int, pos: Vector2) -> void:
	if tav_mappa.is_empty() or i < 0 or i >= tavolo.zone.size():
		return
	var k: String = tavolo.zone[i]["k"]
	var ops: Array = tav_mappa["zone"].get(k, [])
	if ops.is_empty():
		return
	_scegli_fra(ops, pos + tavolo.get_global_rect().position)

func _zona_sopra(i: int, pos: Vector2) -> void:
	var sp: Node = strato_tavolo.get_node_or_null("suggerimento")
	if sp == null:
		return
	if i < 0 or tav_mappa.is_empty() or i >= tavolo.zone.size():
		sp.visible = false
		return
	var k: String = tavolo.zone[i]["k"]
	var testi := []
	for o in tav_mappa["zone"].get(k, []):
		testi.append(m.S["attesa"]["op"][o]["t"])
	if testi.is_empty():
		testi.append("Rilascia qui ciò che trascini")
	suggerimento.text = "\n".join(testi)
	suggerimento.visible = true
	sp.visible = true
	sp.reset_size()
	sp.position = pos + tavolo.get_global_rect().position + Vector2(18, 18)

func _rilascio(dati: Dictionary, i: int, pos: Vector2) -> void:
	if i < 0 or i >= tavolo.zone.size():
		return
	var k: String = tavolo.zone[i]["k"]
	_scegli_fra(dati["bersagli"].get(k, []), pos + tavolo.get_global_rect().position)

# ================================================================== partita guidata

func _tutorial() -> bool:
	return m != null and m.S["cfg"].get("tutorial", false) and not ospite and not online and not tv

func _prepara_guida(at: Dictionary) -> void:
	## Decide cosa dice la Guida per la decisione corrente e quale scelta evidenziare.
	var n := int(m.S.get("tut", 0))
	var p := Tutorial.passo(n)
	var i := Tutorial.indice(p, m)
	if i >= 0:
		tut_rec = i
		tut_guidato = true
		tut_contenuto = p
	else:
		var seme = m.S["seme"]
		tut_rec = IA.scegli(m)
		m.S["seme"] = seme
		if n >= Tutorial.COPIONE.size() and not m.S.get("tut_congedo", false):
			tut_contenuto = Tutorial.CONGEDO
		elif Tutorial.AIUTI.has(at["tipo"]) and not m.S.get("tut_visti", []).has(at["tipo"]):
			tut_contenuto = {"titolo": at["titolo"], "testo": Tutorial.AIUTI[at["tipo"]]}
	var chiave := "%d-%d" % [int(m.S["n"]), n]
	if chiave != guida_chiave.get_slice("|", 0):
		guida_pag = 0
		guida_chiave = chiave + "|"
	_disegna_guida()

func _disegna_guida() -> void:
	UI.svuota(guida)
	if tut_contenuto.is_empty() or not guida_aperta:
		guida.visible = false
		return
	guida.visible = true
	guida.size = Vector2(660, 0)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	guida.add_child(v)
	var pagine: Array = tut_contenuto["testo"]
	guida_pag = clamp(guida_pag, 0, pagine.size() - 1)
	var h0 := HBoxContainer.new()
	var t := UI.testo(tut_contenuto["titolo"], 30, UI.ORO, true)
	t.clip_text = true
	t.custom_minimum_size.x = 200
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h0.add_child(t)
	if pagine.size() > 1:
		h0.add_child(UI.testo("%d di %d" % [guida_pag + 1, pagine.size()], 18, UI.GRIGIO))
	v.add_child(h0)
	v.add_child(UI.paragrafo(pagine[guida_pag], 620, 21))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	if guida_pag > 0:
		h.add_child(UI.bottone("Indietro", func(): guida_pag -= 1; _disegna_guida(), 140, 18, UI.SABBIA))
	if guida_pag < pagine.size() - 1:
		h.add_child(UI.bottone("Avanti", func(): guida_pag += 1; _disegna_guida(), 140, 18, UI.ORO))
	h.add_child(UI.bottone("Nascondi", func(): guida_aperta = false; _disegna_guida(), 140, 18, UI.SABBIA))
	if tut_guidato:
		h.add_child(UI.bottone("Gioca liberamente", _gioca_liberamente, 200, 18, UI.SABBIA))
	v.add_child(h)
	if tut_guidato and guida_pag == pagine.size() - 1:
		v.add_child(UI.paragrafo("Quando sei pronto, premi la scelta in oro a destra.", 620, 17, UI.GRIGIO))

func _gioca_liberamente() -> void:
	m.S["tut"] = Tutorial.COPIONE.size()
	m.S["tut_congedo"] = true
	guida_aperta = false
	_ridisegna()

func _tutorial_intro(n: int) -> void:
	var P: Dictionary = Tutorial.INTRO[n]
	var v := _pagina_menu(P["titolo"], "Partita guidata - pagina %d di %d" % [n + 1, Tutorial.INTRO.size()])
	var fila := HBoxContainer.new()
	fila.alignment = BoxContainer.ALIGNMENT_CENTER
	fila.add_theme_constant_override("separation", 14)
	for im in P["img"]:
		var tex := UI.img(Dati.img(im))
		var alt := 250.0
		if tex != null and float(tex.get_width()) / tex.get_height() > 2.0:
			alt = 1180.0 / max(1, P["img"].size()) * tex.get_height() / tex.get_width()
			alt = min(alt, 250.0)
		fila.add_child(UI.carta(Dati.img(im), alt, func(): _carta_grande(im)))
	v.add_child(fila)
	for r in P["testo"]:
		v.add_child(UI.paragrafo(r, 1180, 21))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(UI.bottone("Indietro", (func(): _tutorial_intro(n - 1)) if n > 0 else _menu, 220, 24, UI.SABBIA))
	if n < Tutorial.INTRO.size() - 1:
		h.add_child(UI.bottone("Avanti", func(): _tutorial_intro(n + 1), 220, 24))
		h.add_child(UI.bottone("Salta e gioca", func(): _avvia(Tutorial.cfg()), 240, 24, UI.SABBIA))
	else:
		h.add_child(UI.bottone("Inizia la partita guidata", func(): _avvia(Tutorial.cfg()), 380, 24))
	v.add_child(h)

func _bottone_scelta(o: Dictionary, i: int, larg: float) -> Button:
	var fine: bool = o["a"].get("k", "") == "fine"
	var b := UI.bottone(o["t"], func(): _fai(i), larg, 17, UI.SABBIA if not fine else UI.ORO)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.custom_minimum_size = Vector2(larg, 52)
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	if o.has("img"):
		b.mouse_entered.connect(func(): _mostra_anteprima(o["img"]))
		b.mouse_exited.connect(func(): anteprima.visible = false)
	return b

func _mostra_anteprima(percorso: String) -> void:
	var t := UI.img(Dati.img(percorso))
	if t == null:
		return
	anteprima.texture = t
	var alt: float = 560.0
	var larg: float = alt * t.get_width() / float(t.get_height())
	if larg > 640.0:
		larg = 640.0
		alt = larg * t.get_height() / float(t.get_width())
	anteprima.size = Vector2(larg, alt)
	anteprima.position = Vector2(size.x - 580 - larg, 80)
	anteprima.visible = true

func _disegna_diario() -> void:
	UI.svuota(riga_diario)
	var S: Dictionary = m.S
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.add_theme_constant_override("separation", 0)
	var righe: Array = S["log"].slice(max(0, S["log"].size() - 3))
	for i in righe.size():
		var l := UI.testo(righe[i], 19, UI.SABBIA if i == righe.size() - 1 else UI.GRIGIO)
		l.clip_text = true
		l.custom_minimum_size.x = 600
		l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		v.add_child(l)
	riga_diario.add_child(v)
	if not S["tiri"].is_empty():
		var t: Dictionary = S["tiri"][S["tiri"].size() - 1]
		var h := HBoxContainer.new()
		h.add_theme_constant_override("separation", 6)
		var chi := UI.testo(t["chi"], 19, UI.ORO)
		h.add_child(chi)
		for f in t["facce"]:
			var d := UI.pannello(Dati.COL_DADO[f["d"]], Color(0, 0, 0, 0.5), 4)
			d.custom_minimum_size = Vector2(46, 46)
			var n := UI.testo(str(f["v"]), 26, Color.WHITE if f["d"] != "grigio" else UI.SCURO)
			n.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			d.add_child(n)
			h.add_child(d)
		h.add_child(UI.testo("= %d Marchi" % t["tot"], 22))
		riga_diario.add_child(h)

# ================================================================== finestre

func _velo() -> Control:
	UI.svuota(strato_dialogo)
	var c := ColorRect.new()
	c.color = Color(0, 0, 0, 0.72)
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	strato_dialogo.add_child(c)
	var cc := CenterContainer.new()
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.add_child(cc)
	return cc

func _chiudi_finestra() -> void:
	UI.svuota(strato_dialogo)

func _finestra(titolo: String, righe: Array, bottoni: Array) -> void:
	var cc := _velo()
	var p := UI.pannello(Color(0.11, 0.1, 0.095), UI.ORO.darkened(0.3), 26)
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	v.add_child(UI.testo(titolo, 40, UI.ORO, true))
	for r in righe:
		v.add_child(UI.paragrafo(r, 980, 21))
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 14)
	h.alignment = BoxContainer.ALIGNMENT_CENTER
	for b in bottoni:
		h.add_child(UI.bottone(b[0], b[1], 280, 22, UI.SABBIA))
	v.add_child(h)

func _carta_grande(percorso: String) -> void:
	var cc := _velo()
	var b := UI.carta(Dati.img(percorso), 900, _chiudi_finestra)
	cc.add_child(b)

func _finestra_diario() -> void:
	var righe: Array = m.S["log"].slice(max(0, m.S["log"].size() - 24))
	_finestra("Diario", ["\n".join(righe)], [["Chiudi", _chiudi_finestra]])

func _finestra_eventi() -> void:
	var cc := _velo()
	var p := UI.pannello(Color(0.11, 0.1, 0.095), UI.ORO.darkened(0.3), 20)
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 8)
	p.add_child(v)
	v.add_child(UI.testo("Eventi dell'Anno", 36, UI.ORO, true))
	var chi: int = vista if _locale(vista) and not tv else -1
	var gr := GridContainer.new()
	gr.columns = 6
	gr.add_theme_constant_override("h_separation", 8)
	gr.add_theme_constant_override("v_separation", 6)
	v.add_child(gr)
	for r in range(1, m.S["ultimo"] + 1):
		var e: Dictionary = m.S["eventi"][r - 1]
		var id := m.evento_visibile(chi, r)
		var col := VBoxContainer.new()
		var et := "Anno %d - Minaccia %d" % [r, r]
		if e["coperto"] and id != "":
			et += " (Previsto)"
		col.add_child(UI.testo(et, 17, UI.ORO if r == m.S["round"] else UI.SABBIA))
		var c := UI.carta(Dati.img(Dati.ev(id)["img"] if id != "" else "c/retro_evento"), 300 if m.S["ultimo"] <= 9 else 250)
		if id != "":
			c.pressed.connect(func(): _carta_grande(Dati.ev(id)["img"]))
		col.add_child(c)
		gr.add_child(col)
	v.add_child(UI.paragrafo("Anno 3: Avanzamento del Regno (un Consigliere). Anno 6: Fine dell'Era (Missioni e un altro Consigliere).", 1100, 19, UI.GRIGIO))
	v.add_child(UI.bottone("Chiudi", _chiudi_finestra, 240, 22, UI.SABBIA))

func _fila_carte(titolo: String, percorsi: Array, alt: float, larg_max := 1500.0) -> Control:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 2)
	v.add_child(UI.testo(titolo, 19, UI.ORO))
	var h := HBoxContainer.new()
	var passo: float = alt * 0.66 + 6
	if percorsi.size() * passo > larg_max:
		h.add_theme_constant_override("separation", int((larg_max - percorsi.size() * alt * 0.66) / max(percorsi.size() - 1, 1)))
	else:
		h.add_theme_constant_override("separation", 6)
	for voce in percorsi:
		var pp: String = voce[0] if voce is Array else voce
		var c := UI.carta(Dati.img(pp), alt, func(): _carta_grande(pp), voce is Array and voce[1])
		h.add_child(c)
	if percorsi.is_empty():
		h.add_child(UI.testo("nessuna", 18, UI.GRIGIO))
	v.add_child(h)
	return v

func _finestra_regno(g: int) -> void:
	## Il Regno di un giocatore con tutte le carte leggibili: tocca una carta per ingrandirla.
	var G: Dictionary = m.S["G"][g]
	var cc := _velo()
	var p := UI.pannello(Color(0.11, 0.1, 0.095), Dati.FAZIONI[G["fazione"]]["col"], 18)
	cc.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 6)
	p.add_child(v)
	var testa := HBoxContainer.new()
	testa.add_theme_constant_override("separation", 20)
	testa.add_child(UI.testo("%s - %s" % [G["nome"], Dati.FAZIONI[G["fazione"]]["n"]], 34, UI.ORO, true))
	var pt := m.punteggio(g)
	var voci := []
	for k in pt:
		if k != "Totale":
			voci.append("%s %d" % [k, pt[k]])
	testa.add_child(UI.testo("%d PV (%s)" % [pt["Totale"], ", ".join(voci)], 20))
	var sp := Control.new()
	sp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	testa.add_child(sp)
	testa.add_child(UI.bottone("Chiudi", _chiudi_finestra, 200, 20, UI.SABBIA))
	v.add_child(testa)
	var r1 := HBoxContainer.new()
	r1.add_theme_constant_override("separation", 24)
	var prov := []
	for pr in Dati.PROV:
		prov.append("prov/%s_%d" % [pr, G["prov"][pr]])
	r1.add_child(_fila_carte("Province", prov, 250))
	var cons := []
	for c in G["cons"]:
		cons.append(Dati.CONSIGLIERI[c]["img"])
	r1.add_child(_fila_carte("Consiglieri", cons, 250, 620))
	v.add_child(r1)
	var con := []
	for c in G["con"]:
		con.append("t/t%02d" % Dati.CONOSCENZE[c]["t"])
	var r2 := HBoxContainer.new()
	r2.add_theme_constant_override("separation", 24)
	r2.add_child(_fila_carte("Conoscenze", con, 62, 900))
	if G["missione"] >= 0 and m.S["round"] <= 6:
		var M: Dictionary = Dati.MISSIONI[G["missione"]]
		r2.add_child(UI.paragrafo("Missione: %s. %s Premio a fine Era I." % [M["n"], M["d"]], 560, 19, UI.SABBIA))
	v.add_child(r2)
	var r3 := HBoxContainer.new()
	r3.add_theme_constant_override("separation", 24)
	for pos in range(1, 5):
		var cod := []
		for x in G["coda"]:
			if min(x["pos"], 4) == pos:
				cod.append([Dati.img_lato(x["l"]), Dati.capovolta(x["c"], x["l"])])
		r3.add_child(_fila_carte("Coda %d" % pos, cod, 132, 330))
	v.add_child(r3)
	var r4 := HBoxContainer.new()
	r4.add_theme_constant_override("separation", 24)
	var terr := []
	for x in G["terr"]:
		terr.append([Dati.img_lato(x["l"]), Dati.capovolta(x["c"], x["l"])])
	r4.add_child(_fila_carte("Territorio", terr, 132, 800))
	var es := []
	for x in G["eser"]:
		es.append([Dati.img_lato(x["l"]), Dati.capovolta(x["c"], x["l"])])
	r4.add_child(_fila_carte("Esercito", es, 132, 620))
	v.add_child(r4)
	if _locale(g) and not tv:
		var mie := []
		for c in G["mano"] + G["entro"]:
			mie.append(Dati.img_carta(c))
		v.add_child(_fila_carte("Mano ed Entroterra (%d posti)" % m.posti_entroterra(g), mie, 132, 1400))

func _chiedi_menu() -> void:
	_finestra("Tornare al menu?", ["La partita resta salvata: puoi riprenderla dal menu."], [["Torna al menu", func(): rete.chiudi(); _menu()], ["Continua a giocare", _chiudi_finestra]])

func _fine() -> void:
	var at: Dictionary = m.S["attesa"]
	var righe := []
	if m.S["solo"]:
		if m.S["sconfitta"]:
			righe.append("Il Regno è caduto nell'Ultima Resistenza.")
		else:
			righe.append("Hai %s: %d Punti Vittoria, ne servivano %d." % ["vinto" if at["vinta"] else "perso", at["classifica"][0]["pv"], m.S["fronte"]["pv"]])
		if at.has("saga"):
			var sg: Dictionary = at["saga"]
			if int(sg["n"]) > 3:
				righe.append("La Saga è conclusa.")
				rete.salva(CHIAVE_SAGA, "")
			else:
				righe.append("Saga: guadagni %d Punti Prosperità per la partita %d." % [int(sg["pp"]), int(sg["n"])])
				rete.salva(CHIAVE_SAGA, JSON.stringify(sg))
	if at.has("esito"):
		var es: Dictionary = at["esito"]
		righe.append("%s - %s" % [es["n"], es["e"]])
		if es.has("d"):
			righe.append(es["d"])
		var pf: Dictionary = at.get("fortezza", {})
		righe.append("Totale dell'Alleanza: %d Punti Vittoria (Mura %d, Rocche %d, Aggiunte %d)." % [int(at.get("totale", 0)), int(pf.get("Muri", 0)), int(pf.get("Rocche", 0)), int(pf.get("Aggiunte", 0))])
	for i in at["classifica"].size():
		var c: Dictionary = at["classifica"][i]
		var voci := []
		for k in c["voci"]:
			if k != "Totale":
				voci.append("%s %d" % [k, c["voci"][k]])
		righe.append("%d. %s - %d Punti Vittoria (%s)" % [i + 1, c["nome"], c["pv"], ", ".join(voci)])
	col_scelte.add_child(UI.paragrafo("La partita è finita.", 520, 24, UI.ORO))
	col_scelte.add_child(UI.bottone("Classifica", func(): _finestra("Cerimonia dei Serpens", righe, [["Guarda il tavolo", _chiudi_finestra], ["Torna al menu", func(): rete.chiudi(); _menu()]]), 300, 22))
	_finestra("Cerimonia dei Serpens", righe, [["Guarda il tavolo", _chiudi_finestra], ["Torna al menu", func(): rete.chiudi(); _menu()]])

## Il QR code della stanza, disegnato a quadretti.
class QR:
	extends Control
	var dati := ""

	func _draw() -> void:
		var n := int(sqrt(dati.length()))
		if n <= 0:
			return
		var lato: float = min(size.x, size.y)
		var q := lato / (n + 4)
		draw_rect(Rect2(0, 0, lato, lato), Color.WHITE)
		for y in n:
			for x in n:
				if dati[y * n + x] == "1":
					draw_rect(Rect2((x + 2) * q, (y + 2) * q, q + 0.5, q + 0.5), Color.BLACK)
