class_name Dati
extends RefCounted
## Tutti i dati di The Gilded Realms: Imprese, Province, Conoscenze, Eventi, fazioni, solitario.
## I testi sono in italiano; le immagini sono i ritagli del modulo (assets/img).

const PROV := ["inf", "agr", "cit", "ris", "mil"]
const NOME_PROV := {"inf": "Influenza", "agr": "Agricoltura", "cit": "Borgo", "ris": "Risorse", "mil": "Esercito"}
const COL_PROV := {"inf": Color(0.48, 0.3, 0.62), "agr": Color(0.3, 0.52, 0.33), "cit": Color(0.2, 0.36, 0.6), "ris": Color(0.42, 0.42, 0.42), "mil": Color(0.62, 0.16, 0.16)}
const ROMANI := ["0", "I", "II", "III", "IV", "V"]
const RANGHI := ["Contadino", "Scudiero", "Marchese", "Duca", "Signore del Dominio", "Re e Regina"]

## Punti Vittoria per livello.
const PV_PROV := {"inf": [0, 2, 4, 6, 9, 14], "mil": [0, 2, 4, 6, 9, 14], "ris": [0, 2, 4, 6, 9, 14], "cit": [0, 3, 6, 9, 12, 17], "agr": [0, 3, 6, 9, 12, 17]}
## Rendita del Raccolto per livello. arg = Argento (2 Argento = 1 Oro).
const RENDITA := {
	"inf": [{}, {}, {}, {"arg": 2}, {"arg": 4}, {"arg": 6}],
	"mil": [{}, {"arg": 1}, {"arg": 2}, {"arg": 3}, {"arg": 4}, {"arg": 4}],
	"ris": [{}, {"mat": 1}, {"mat": 2}, {"mat": 2, "arg": 1}, {"mat": 2, "arg": 1}, {"mat": 3, "arg": 2}],
	"cit": [{}, {"arg": 2}, {"arg": 2, "mat": 1}, {"arg": 2, "mat": 1, "cibo": 1}, {"arg": 2, "mat": 1, "cibo": 1}, {"arg": 2, "mat": 2, "cibo": 1}],
	"agr": [{}, {"cibo": 1}, {"cibo": 1, "arg": 2}, {"cibo": 2, "arg": 2}, {"cibo": 2, "arg": 2}, {"cibo": 2, "arg": 4}],
}
const DIFESA_MIL := [0, 3, 5, 7, 7, 15]
const FORTI_MAX := [2, 3, 4, 5, 6, 7]
## Requisiti per salire DAL livello indicato al successivo.
## scarta: icone da scartare dal Territorio; con: Conoscenze del tipo; unita: Unità nell'Esercito; forti_o_gemma; epica.
const REQUISITI := {
	"inf": [{"scarta": {"maniero": 2}}, {"scarta": {"maniero": 2}, "forti_o_gemma": true}, {"scarta": {"maniero": 2}, "con": 2},
		{"scarta": {"fond": 2, "maniero": 1}, "epica": true}, {"scarta": {"nucleo": 2, "chiave_inf": 1}, "epica": true}],
	"mil": [{"scarta": {"caserma": 1}, "unita": 2}, {"scarta": {"caserma": 1}, "unita": 4}, {"scarta": {"caserma": 1}, "unita": 6, "con": 2},
		{"scarta": {"fond": 2, "caserma": 1}, "epica": true}, {"scarta": {"nucleo": 2, "chiave_mil": 1}, "epica": true}],
	"ris": [{"scarta": {"cava": 2}}, {"scarta": {"cava": 2}}, {"scarta": {"cava": 2}, "con": 2},
		{"scarta": {"fond": 2, "cava": 1}, "epica": true}, {"scarta": {"nucleo": 2, "chiave_ris": 1}, "epica": true}],
	"cit": [{"scarta": {"citta": 3}}, {"scarta": {"citta": 3}}, {"scarta": {"citta": 3}, "con": 2},
		{"scarta": {"fond": 2, "citta": 1}, "epica": true}, {"scarta": {"nucleo": 2, "chiave_cit": 1}, "epica": true}],
	"agr": [{"scarta": {"campo": 4}}, {"scarta": {"campo": 4}}, {"scarta": {"campo": 5}, "con": 2},
		{"scarta": {"fond": 2, "campo": 2}, "epica": true}, {"scarta": {"nucleo": 2, "chiave_agr": 1}, "epica": true}],
}
const NOME_ICONA := {"campo": "Campo di Grano", "citta": "Città", "cava": "Cava", "maniero": "Maniero", "caserma": "Caserma", "fond": "Fondamenta", "nucleo": "Nucleo",
	"chiave_inf": "Chiave di Volta (Influenza)", "chiave_mil": "Chiave di Volta (Esercito)", "chiave_ris": "Chiave di Volta (Risorse)", "chiave_cit": "Chiave di Volta (Borgo)", "chiave_agr": "Chiave di Volta (Agricoltura)"}

## Dadi: Marchi per faccia. -1 = Ritira; -2 = Ritira oppure 1 Marchio.
const DADI := {"grigio": [1, 1, 2, 0, 1, 3], "verde": [1, -2, 2, -1, 1, 3], "blu": [1, 2, 2, -1, 1, 3], "rosso": [2, 2, 3, 1, 2, 4]}
const NOME_DADO := {"grigio": "grigio", "verde": "verde", "blu": "blu", "rosso": "rosso"}
const COL_DADO := {"grigio": Color(0.78, 0.78, 0.78), "verde": Color(0.24, 0.54, 0.31), "blu": Color(0.25, 0.38, 0.55), "rosso": Color(0.78, 0.24, 0.22)}

## Lati delle Imprese. t = posizione nella Coda; k = ed (Edificio) / un (Unità); ic = icona per i miglioramenti;
## pro = carta Prosperità (vale una Gemma a fine partita); dif/dado per le Unità; min = Minaccia; bonus = seconda icona pagando.
const LATI := {
	"campo": {"n": "Campo di Grano", "t": 2, "k": "ed", "ic": "campo"},
	"citta": {"n": "Città", "t": 3, "k": "ed", "ic": "citta"},
	"cava": {"n": "Cava", "t": 4, "k": "ed", "ic": "cava"},
	"maniero": {"n": "Maniero", "t": 4, "k": "ed", "ic": "maniero"},
	"caserma": {"n": "Caserma", "t": 4, "k": "ed", "ic": "caserma"},
	"mulino": {"n": "Mulino ad Acqua", "t": 2, "k": "ed", "ic": "campo", "bonus": {"mat": 2}, "d": "Vale un secondo Campo di Grano se scarti 2 Materiali."},
	"spadaccini": {"n": "Spadaccini", "t": 3, "k": "un", "dif": 1, "dado": "blu"},
	"picchieri": {"n": "Picchieri", "t": 3, "k": "un", "dif": 2, "dado": "verde"},
	"montanari": {"n": "Montanari", "t": 3, "k": "un", "dif": 1, "dado": "verde"},
	"cavalleria": {"n": "Cavalleria", "t": 3, "k": "un", "dif": 3, "dado": "blu"},
	"rotta_a": {"n": "Rotta: Commercio d'Armi", "t": 4, "k": "ed", "pro": true, "d": "Dopo ogni Carovana completata: 1 Fortificazione e 1 Determinazione."},
	"rotta_v": {"n": "Rotta: Voci Lontane", "t": 4, "k": "ed", "pro": true, "d": "Dopo ogni Carovana completata: Prevedi un Evento dell'Anno."},
	"rotta_e": {"n": "Rotta: Emporio", "t": 4, "k": "ed", "pro": true, "min": 2, "d": "Dopo ogni Carovana completata: 2 Oro. Minaccia +2."},
	"rotta_u": {"n": "Rotta: Reami Uniti", "t": 4, "k": "ed", "pro": true, "min": 3, "d": "Dopo ogni Carovana completata: recupera 1 Popolazione. Minaccia +3."},
	"min_oro": {"n": "Miniera d'Oro", "t": 4, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: 4 Oro."},
	"min_gemme": {"n": "Miniera di Gemme", "t": 4, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: 2 Oro e 1 Gemma."},
	"costruttori": {"n": "Gilda dei Costruttori", "t": 1, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: sposta fino a 3 Edifici dalla Coda al Territorio."},
	"razzia": {"n": "Avamposto di Razzia", "t": 1, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: sposta fino a 3 Unità dalla Coda all'Esercito."},
	"deposito": {"n": "Deposito di Materiali", "t": 3, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: 3 Materiali."},
	"profeta": {"n": "Profeta", "t": 3, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: Prevedi 2 Eventi dell'Anno."},
	"accademia": {"n": "Accademia di Guerra", "t": 2, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: 2 Determinazione e 1 Fortificazione."},
	"cacciatore": {"n": "Cacciatore di Tesori", "t": 4, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: 1 Determinazione, 1 Impresa, 1 Oro e 1 Gemma."},
	"pionieri": {"n": "Gilda dei Pionieri", "t": 3, "k": "ed", "pro": true, "d": "Un posto in più nell'Entroterra. Quando entra: premi di 2 tue Rotte Commerciali."},
	"biblioteca": {"n": "Biblioteca", "t": 4, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: una Conoscenza di livello I o II a scelta, gratis."},
	"tempio": {"n": "Tempio dei Serpens", "t": 4, "k": "ed", "pro": true, "d": "Quando entra nel Territorio: recupera 1 Popolazione e 1 Oro."},
	"fond": {"n": "Fondamenta", "t": 3, "k": "ed", "ic": "fond"},
	"nucleo": {"n": "Nucleo", "t": 4, "k": "ed", "ic": "nucleo"},
	"chateau": {"n": "Castello", "t": 4, "k": "ed", "ic": "maniero", "bonus": {"arg": 6}, "d": "Vale un secondo Maniero se scarti 3 Oro."},
	"metropoli": {"n": "Metropoli", "t": 3, "k": "ed", "ic": "citta", "bonus": {"mat": 2}, "d": "Vale una seconda Città se scarti 2 Materiali."},
	"gilda": {"n": "Sala della Gilda", "t": 4, "k": "ed", "ic": "citta", "d": "Usata per migliorare il Borgo: recupera 1 Popolazione."},
	"nucleo_r": {"n": "Nucleo Rinforzato", "t": 4, "k": "ed", "ic": "nucleo", "bonus": {"mat": 2}, "d": "Vale un secondo Nucleo se scarti 2 Materiali."},
	"fond_r": {"n": "Fondamenta Rinforzate", "t": 3, "k": "ed", "ic": "fond", "bonus": {"mat": 2}, "d": "Vale una seconda Fondamenta se scarti 2 Materiali."},
	"chiave_inf": {"n": "Chiave di Volta: Influenza", "t": 4, "k": "ed", "ic": "chiave_inf", "chiave": true},
	"chiave_agr": {"n": "Chiave di Volta: Agricoltura", "t": 4, "k": "ed", "ic": "chiave_agr", "chiave": true},
	"chiave_cit": {"n": "Chiave di Volta: Borgo", "t": 4, "k": "ed", "ic": "chiave_cit", "chiave": true},
	"chiave_ris": {"n": "Chiave di Volta: Risorse", "t": 4, "k": "ed", "ic": "chiave_ris", "chiave": true},
	"chiave_mil": {"n": "Chiave di Volta: Esercito", "t": 4, "k": "ed", "ic": "chiave_mil", "chiave": true},
	"artigiano": {"n": "Artigiano dei Serpens", "t": 4, "k": "ed", "ic": "jolly", "d": "Vale un requisito qualsiasi; come Chiave di Volta costa 1 Gemma."},
	"cav_serpens": {"n": "Cavalleria dei Serpens", "t": 3, "k": "un", "dif": 3, "dado": "blu"},
	# Unità e carte delle fazioni
	"arcieri": {"n": "Arcieri", "t": 3, "k": "un", "dif": 1, "dado": "verde", "img": "c/d55_00", "d": "Se difendono in un'Invasione: tira un dado verde, +1 Difesa per Marchio."},
	"saccheggiatori": {"n": "Saccheggiatori", "t": 3, "k": "un", "dif": 1, "dado": "blu", "img": "c/d54_00", "d": "Se vanno in Campagna: +1 Materiale al Raccolto."},
	"arcieri2": {"n": "Arcieri Esperti", "t": 3, "k": "un", "dif": 2, "dado": "verde", "img": "c/d53_00", "d": "Se difendono in un'Invasione: tira un dado verde, +1 Difesa per Marchio."},
	"inquisitori": {"n": "Inquisitori", "t": 3, "k": "un", "dif": 1, "dado": "blu", "img": "c/d52_00", "d": "Vittoria su una Minaccia Incombente: una Conoscenza di livello I gratis."},
	"arcieri3": {"n": "Arcieri Scelti", "t": 3, "k": "un", "dif": 3, "dado": "verde", "img": "c/d51_00", "d": "Se difendono in un'Invasione: tira un dado verde, +1 Difesa per Marchio."},
	"balista": {"n": "Balista da Guerra", "t": 3, "k": "un", "dif": 1, "dado": "blu", "img": "c/d50_00", "d": "Nei tiri con la Balista puoi ritirare qualsiasi dado."},
	"velor": {"n": "Velor Ulric", "t": 3, "k": "un", "dif": 1, "dado": "rosso", "img": "c/d60_00", "com": true, "d": "-1 a tutti i suoi tiri. Raddoppia i premi delle Minacce Incombenti (non le Gemme)."},
	"spettro": {"n": "Spettro", "t": 3, "k": "un", "dif": 0, "dado": "blu", "img": "c/d42_03", "com": true, "d": "+2 Marchi in attacco se c'è un Velo sull'Evento di quest'anno."},
	"cultisti": {"n": "Cultisti", "t": 3, "k": "un", "dif": 0, "dado": "verde", "img": "c/d42_11", "d": "In Invasione difendono quanto i tuoi Stenti e vanno in posizione 3."},
	"horam": {"n": "Horam lo Sconsiderato", "t": 3, "k": "un", "dif": 1, "dado": "rosso", "img": "c/d39_03", "com": true, "d": "Prima di un tiro puoi esaurire 1 Popolazione per +2 Marchi."},
	"cinghiali": {"n": "Cinghiali", "t": 3, "k": "un", "dif": 1, "dado": "verde", "img": "c/d39_08", "d": "+1 Marchio se tirano con altri Cinghiali o con Horam."},
	"idris": {"n": "Idris Kassab", "t": 3, "k": "un", "dif": 2, "dado": "verde", "img": "c/d25_03", "com": true, "d": "Quando difende da una Campagna tira un dado rosso."},
	"garrick": {"n": "Garrick Blackthorn", "t": 3, "k": "un", "dif": 1, "dado": "blu", "img": "c/d29_03", "com": true, "d": "Le Imprese conquistate e costruite vanno subito nel Territorio."},
	"berserker": {"n": "Berserker dei Boschi", "t": 3, "k": "un", "dif": 1, "dado": "verde", "img": "c/d29_10", "d": "Se usi Determinazione tirano un dado rosso."},
	"picchieri_b": {"n": "Picchieri dei Boschi", "t": 3, "k": "un", "dif": 2, "dado": "verde", "img": "c/d29_10", "d": "Come i Picchieri."},
	"gideon": {"n": "Gideon Reinhart", "t": 3, "k": "un", "dif": 2, "dado": "verde", "img": "c/d34_03", "com": true, "d": "In difesa da una Campagna: +1 Marchio ogni 2 Fortuna del Caveau."},
	"cav_dorato": {"n": "Cavaliere Dorato", "t": 3, "k": "un", "dif": 3, "dado": "blu", "img": "c/d34_10", "d": "Migliora di un grado un altro dado del tiro."},
	"progetto": {"n": "Grande Progetto", "t": 4, "k": "ed", "ic": "jolly2", "img": "c/d34_09", "d": "Vale due requisiti qualsiasi (non Chiavi di Volta) per un miglioramento."},
	"avamposto_c": {"n": "Avamposto Catturato", "t": 1, "k": "ed", "ic": "jolly_cc", "pro": true, "img": "c/d29_04", "d": "Vale una Città o una Caserma. Se resta nel Territorio vale 1 Gemma."},
	"drayth": {"n": "Drayth", "t": 3, "k": "un", "dif": 1, "dado": "blu", "img": "c/d61_04", "com": true, "d": "Una Vittoria sul Fronte con Drayth lo fa arretrare di 1 in più."},
	"aiuto": {"n": "Aiuto dei Serpens", "t": 3, "k": "un", "fronte": -2, "img": "c/d23_01", "d": "Quando arriva nel Territorio: il Fronte arretra di 2."},
	"predoni": {"n": "Predoni", "t": 4, "k": "ed", "fronte": 2, "img": "c/d23_06", "d": "Quando arrivano nel Territorio: il Fronte avanza di 2. Una Campagna con 4+ li scaccia."},
}

## Carte Impresa: lato a (in alto) / lato b (in basso), copie, epica, cella del foglio.
const CARTE := [
	["campo", "citta", 21, false, 14], ["mulino", "citta", 3, false, 38],
	["rotta_v", "caserma", 1, false, 7], ["rotta_a", "caserma", 1, false, 8], ["rotta_e", "caserma", 1, false, 13], ["rotta_u", "caserma", 1, false, 25],
	["spadaccini", "picchieri", 6, false, 34], ["montanari", "spadaccini", 2, false, 15], ["spadaccini", "citta", 2, false, 35],
	["citta", "picchieri", 2, false, 23], ["campo", "picchieri", 2, false, 22], ["spadaccini", "campo", 2, false, 33],
	["cavalleria", "citta", 3, false, 3], ["cava", "caserma", 10, false, 27], ["cava", "maniero", 9, false, 18], ["maniero", "citta", 3, false, 19],
	["min_oro", "campo", 1, false, 12], ["min_gemme", "campo", 1, false, 11], ["costruttori", "campo", 1, false, 2], ["razzia", "campo", 1, false, 28],
	["deposito", "campo", 1, false, 20], ["profeta", "campo", 1, false, 26], ["accademia", "campo", 1, false, 0], ["cacciatore", "campo", 1, false, 37],
	["pionieri", "campo", 1, false, 24], ["biblioteca", "campo", 1, false, 17], ["tempio", "maniero", 1, false, 32],
	["chateau", "citta", 1, true, 4], ["fond", "citta", 10, true, 10], ["fond_r", "citta", 1, true, 30], ["fond", "metropoli", 2, true, 9],
	["nucleo", "campo", 3, true, 5], ["nucleo", "gilda", 5, true, 6], ["nucleo_r", "citta", 1, true, 29],
	["chiave_agr", "", 2, true, 1], ["chiave_inf", "", 2, true, 16], ["chiave_mil", "", 2, true, 21], ["chiave_ris", "", 2, true, 31], ["chiave_cit", "", 2, true, 36],
]
const JOLLY := 100  # indice di carta speciale: Jolly dei Serpens (artigiano / cav_serpens)

static func lati_carta(c: int) -> Array:
	if c == JOLLY:
		return ["artigiano", "cav_serpens"]
	return [CARTE[c][0], CARTE[c][1]]

static func capovolta(c: int, l: String) -> bool:
	## Vero se il lato costruito è quello stampato a testa in giù sulla carta.
	if c == JOLLY:
		return l == "cav_serpens"
	if c < 0 or c >= CARTE.size():
		return false
	return CARTE[c][1] == l and CARTE[c][0] != l

static func img_carta(c: int) -> String:
	if c == JOLLY:
		return "c/d04_00"
	return "c/d05_%02d" % CARTE[c][4]

static func img_lato(l: String) -> String:
	if LATI[l].has("img"):
		return LATI[l]["img"]
	if l == "artigiano" or l == "cav_serpens":
		return "c/d04_00"
	for c in CARTE:
		if c[0] == l or c[1] == l:
			return "c/d05_%02d" % c[4]
	return "c/d04_00"

## Conoscenze: tipo, livello, costo in Oro, tessera.
const CONOSCENZE := {
	"universita": {"n": "Università", "p": "inf", "l": 1, "c": 4, "t": 42, "d": "Da livello II a III basta 1 Conoscenza del tipo invece di 2."},
	"prevedere": {"n": "Prevedere il Futuro", "p": "inf", "l": 1, "c": 4, "t": 41, "d": "Prevedi subito 3 Eventi dell'Anno."},
	"recluta": {"n": "Reclutare un Consigliere", "p": "inf", "l": 2, "c": 4, "t": 39, "d": "Ottieni un Consigliere del Consiglio o il Comandante."},
	"jolly": {"n": "Costruire un Jolly", "p": "inf", "l": 2, "c": 5, "t": 37, "d": "Prendi un Jolly dei Serpens e costruiscilo subito."},
	"diplomazia": {"n": "Diplomazia", "p": "inf", "l": 3, "c": 5, "t": 47, "d": "Nelle Invasioni ogni Oro scartato risolve 4 Danni. Vale 1 Gemma."},
	"entroterra": {"n": "Entroterra Esteso", "p": "agr", "l": 1, "c": 2, "t": 30, "d": "Un posto in più nell'Entroterra."},
	"contadini": {"n": "Contadini", "p": "agr", "l": 1, "c": 4, "t": 29, "d": "Esaurisci 1 Popolazione: un Campo di Grano vale doppio in un miglioramento."},
	"coltivazione": {"n": "Coltivazione", "p": "agr", "l": 2, "c": 3, "t": 34, "d": "Fase Azioni: 3 Provviste per recuperare 2 Popolazione."},
	"milizia": {"n": "Milizia", "p": "agr", "l": 2, "c": 4, "t": 36, "d": "Ogni Popolazione dà 1 Difesa nelle Invasioni."},
	"birrificio": {"n": "Birrificio", "p": "agr", "l": 3, "c": 5, "t": 43, "d": "Prima di un tiro: 1 Provvista per +2 Marchi. Vale 1 Gemma."},
	"merci": {"n": "Comprare Merci", "p": "cit", "l": 1, "c": 2, "t": 28, "d": "Comprare Merci costa 1 Oro e 1 Argento invece di 2 Oro."},
	"parata": {"n": "Parata della Vittoria", "p": "cit", "l": 1, "c": 3, "t": 26, "d": "Dopo un'Invasione senza Danni recuperi 1 Popolazione."},
	"picchieri": {"n": "Picchieri Avanzati", "p": "cit", "l": 2, "c": 4, "t": 35, "d": "I Picchieri difendono 4 invece di 2 nelle Invasioni."},
	"muratura": {"n": "Arte Muraria", "p": "cit", "l": 2, "c": 4, "t": 33, "d": "Accelerando gli Edifici ottieni un Avanzamento in più."},
	"gemme": {"n": "Commercio di Gemme", "p": "cit", "l": 3, "c": 5, "t": 44, "d": "Ogni Carovana completata: 1 Oro e 1 Gemma in più. Vale 1 Gemma."},
	"torri": {"n": "Torri di Guardia", "p": "ris", "l": 1, "c": 3, "t": 24, "d": "2 Fortificazioni subito e 2 posti in più."},
	"gru": {"n": "Gru", "p": "ris", "l": 1, "c": 5, "t": 27, "d": "Postura Lavoro sulle Risorse: 1 Materiale in più."},
	"case": {"n": "Case a Schiera", "p": "ris", "l": 2, "c": 4, "t": 31, "d": "Fase Azioni: 1 Provvista e 1 Materiale per recuperare 1 Popolazione."},
	"forti": {"n": "Forti Rinforzati", "p": "ris", "l": 2, "c": 3, "t": 40, "d": "Ogni Fortificazione scartata dà 3 Difesa invece di 2."},
	"caverne": {"n": "Caverne", "p": "ris", "l": 3, "c": 5, "t": 45, "d": "Postura Lavoro sulle Caverne: 1 Gemma e 1 Oro. Vale 1 Gemma."},
	"assedio": {"n": "Armi d'Assedio", "p": "mil", "l": 1, "c": 2, "t": 23, "d": "2 Determinazione subito. Le Campagne possono colpire le Minacce Incombenti."},
	"tiro_dif": {"n": "Tiro di Difesa", "p": "mil", "l": 1, "c": 3, "t": 25, "d": "+1 Marchio a ogni tiro di difesa."},
	"cavalleria": {"n": "Cavalleria Avanzata", "p": "mil", "l": 2, "c": 3, "t": 38, "d": "La Cavalleria tira un dado rosso invece che blu."},
	"tiro_att": {"n": "Tiro d'Attacco", "p": "mil", "l": 2, "c": 4, "t": 32, "d": "+1 Marchio a ogni tiro d'attacco."},
	"conquistatore": {"n": "Conquistatore", "p": "mil", "l": 3, "c": 5, "t": 46, "d": "Costruire un'Impresa conquistata non richiede Popolazione. Vale 1 Gemma."},
}

## Eventi dell'Anno. tipo: inv (Invasione, dadi rossi), prod, decreto (opzioni), festa, minaccia.
const EVENTI := {
	"inv1": {"n": "Invasione", "tipo": "inv", "dadi": 2, "eta": 1, "img": "c/d03_00"},
	"inv_min_a": {"n": "Invasione Minore", "tipo": "inv", "dadi": 0, "eta": 1, "img": "c/d03_01"},
	"inv_min_b": {"n": "Invasione Minore", "tipo": "inv", "dadi": 0, "eta": 1, "img": "c/d03_02"},
	"prod_a": {"n": "Anno Produttivo", "tipo": "prod", "eta": 1, "img": "c/d03_03"},
	"prod_b": {"n": "Anno Produttivo", "tipo": "prod", "eta": 1, "img": "c/d03_04"},
	"decreto_a": {"n": "Decreto Civile", "tipo": "decreto", "op": ["esplora", "raccogli"], "eta": 1, "img": "c/d03_05"},
	"decreto_b": {"n": "Decreto Civile", "tipo": "decreto", "op": ["raccogli", "tassa"], "eta": 1, "img": "c/d03_06"},
	"avamposto": {"n": "Minaccia Incombente: Avamposto", "tipo": "minaccia", "min": 4, "doppia": false, "v": 4, "p": 3, "rv": {"gemme": 1}, "rp": {"arg": 4, "mat": 1}, "rs": {"det": 1, "arg": 2}, "eta": 1, "img": "c/d03_07"},
	"campo_guerra": {"n": "Minaccia Incombente: Campo di Guerra", "tipo": "minaccia", "min": 5, "doppia": false, "v": 5, "p": 3, "rv": {"gemme": 1}, "rp": {"arg": 4, "cibo": 1}, "rs": {"det": 1, "arg": 2}, "eta": 1, "img": "c/d03_08"},
	"prod_c": {"n": "Anno Produttivo", "tipo": "prod", "eta": 2, "ep": true, "img": "c/d18_00"},
	"prod_d": {"n": "Anno Produttivo", "tipo": "prod", "eta": 2, "img": "c/d18_01"},
	"festa": {"n": "Festa dei Serpens", "tipo": "festa", "eta": 2, "ep": true, "img": "c/d18_02"},
	"inv_massiccia": {"n": "Invasione Massiccia", "tipo": "inv", "dadi": 4, "eta": 2, "ep": true, "img": "c/d18_03"},
	"inv_pesante": {"n": "Invasione Pesante", "tipo": "inv", "dadi": 3, "eta": 2, "img": "c/d18_04"},
	"inv2": {"n": "Invasione", "tipo": "inv", "dadi": 2, "eta": 2, "img": "c/d18_05"},
	"fortezza": {"n": "Minaccia Incombente: Fortezza", "tipo": "minaccia", "min": 6, "doppia": true, "v": 8, "p": 6, "rv": {"gemme": 2}, "rp": {"arg": 4, "mat": 2, "cibo": 1}, "rs": {"det": 2, "arg": 4}, "eta": 2, "img": "c/d18_06"},
	"roccaforte": {"n": "Minaccia Incombente: Roccaforte", "tipo": "minaccia", "min": 7, "doppia": true, "v": 9, "p": 7, "rv": {"gemme": 2}, "rp": {"mat": 3, "cibo": 2}, "rs": {"det": 2, "arg": 4}, "eta": 2, "img": "c/d18_07"},
	"signore": {"n": "Minaccia Incombente: Signore della Guerra", "tipo": "minaccia", "min": 8, "doppia": true, "v": 10, "p": 8, "rv": {"gemme": 2}, "rp": {"arg": 10}, "rs": {"det": 2, "arg": 4}, "eta": 2, "ep": true, "img": "c/d18_08"},
}
const DECRETI := {
	"esplora": {"n": "Esplora: pesca 2 Imprese e ottieni 1 Provvista", "pop": 0},
	"raccogli": {"n": "Raccogli: esaurisci 1 Popolazione, ottieni 3 Materiali", "pop": 1},
	"tassa": {"n": "Tassa: esaurisci 1 Popolazione, ottieni 3 Oro", "pop": 1},
}
const IMG_AVANZAMENTO := "c/d02_00"
const IMG_FINE_ERA := "c/d01_00"
const IMG_CERIMONIA := "c/d00_00"

## Gettoni Rotta Commerciale (2 per tipo).
const ROTTE := {
	"vista": {"n": "Prevedi il prossimo Evento", "min": 0, "t": 18},
	"forte": {"n": "1 Fortificazione e 1 Determinazione", "min": 0, "t": 22},
	"oro": {"n": "2 Oro (Minaccia +2)", "min": 2, "t": 19},
	"pop": {"n": "Recupera 1 Popolazione (Minaccia +3)", "min": 3, "t": 20},
	"gemma": {"n": "1 Gemma (Minaccia +4)", "min": 4, "t": 21},
}

## Missioni: dote iniziale e requisito di fine Era.
const MISSIONI := [
	{"n": "Regno Agrario", "prov": ["agr"], "dote": {"arg": 8, "mat": 2}, "req": {"prov": {"agr": 3}, "con": ["contadini"]}, "d": "Agricoltura almeno III e la Conoscenza Contadini."},
	{"n": "Regno degli Architetti", "prov": ["cit"], "dote": {"arg": 4, "mat": 4}, "req": {"prov": {"ris": 1}, "con": ["muratura"]}, "d": "Risorse almeno I e la Conoscenza Arte Muraria."},
	{"n": "Regno Temprato", "prov": ["mil"], "dote": {"arg": 8, "mat": 2, "cibo": 2, "det": 2, "forti": 1}, "req": {"con": ["tiro_att"], "campagne": 2}, "d": "La Conoscenza Tiro d'Attacco e 2 Campagne in un Round."},
	{"n": "Città Operosa", "prov": ["cit"], "dote": {"arg": 6, "mat": 4}, "req": {"prov": {"cit": 3}}, "d": "Borgo almeno III."},
	{"n": "Regno Indomito", "prov": ["mil"], "dote": {"gemme": 1, "det": 1, "arg": 6, "cibo": 2, "mat": 3}, "req": {"prov": {"ris": 1}, "con": ["parata"], "forti": 3}, "d": "Risorse almeno I, Parata della Vittoria e 3 Fortificazioni."},
	{"n": "Colonia Fortificata", "prov": ["ris"], "dote": {"arg": 8, "mat": 2, "det": 1}, "req": {"con": ["torri", "forti"], "forti": 5}, "d": "Torri di Guardia, Forti Rinforzati e 5 Fortificazioni."},
	{"n": "Machiavellico", "prov": ["inf"], "dote": {"arg": 10, "mat": 2}, "req": {"con": ["recluta"]}, "d": "La Conoscenza Reclutare un Consigliere."},
	{"n": "Forza dei Contadini", "prov": ["agr"], "dote": {"arg": 4, "mat": 2, "cibo": 2}, "req": {"prov": {"mil": 1}, "con": ["milizia"]}, "d": "Esercito almeno I e la Conoscenza Milizia."},
	{"n": "Impero Virtuoso", "prov": ["inf", "mil"], "dote": {"arg": 4}, "cavaliere": true, "req": {"campagne": 3}, "d": "3 Campagne in un Round. Parti con una Cavalleria dei Serpens invece dell'Artigiano."},
	{"n": "Bosco del Veggente", "prov": ["agr"], "dote": {"arg": 8, "mat": 3, "cibo": 1}, "req": {"con": ["prevedere", "coltivazione"]}, "d": "Le Conoscenze Prevedere il Futuro e Coltivazione."},
	{"n": "Società in Espansione", "prov": ["ris"], "dote": {"arg": 8, "mat": 3}, "req": {"con": ["gru"], "extra": 3}, "d": "La Conoscenza Gru e 3 Costruzioni Extra in un Round."},
	{"n": "Società dei Tagliapietre", "prov": ["ris"], "dote": {"arg": 8, "mat": 2}, "req": {"con": ["case", "entroterra"]}, "d": "Le Conoscenze Case a Schiera ed Entroterra Esteso."},
	{"n": "Colonia Commerciale", "prov": ["ris"], "dote": {"arg": 8, "mat": 3}, "req": {"prov": {"ris": 2, "cit": 1}, "rotte": 2}, "d": "Risorse almeno II, Borgo almeno I e 2 gettoni Rotta."},
	{"n": "Colonia Facoltosa", "prov": ["cit"], "dote": {"arg": 16}, "req": {"prov": {"agr": 2}, "con": ["merci"]}, "d": "Agricoltura almeno II e la Conoscenza Comprare Merci."},
	{"n": "Regno di Frontiera", "prov": ["ris"], "dote": {"mat": 4, "carte": 3, "con": "entroterra"}, "req": {"prov": {"agr": 1}, "prospere": 3}, "d": "Agricoltura almeno I e 3 carte Prosperità nel Territorio."},
	{"n": "Colonia dei Cavalieri", "prov": ["agr"], "dote": {"arg": 4, "mat": 2, "gemme": 1, "stenti": 2}, "cav_coda": true, "req": {"prov": {"agr": 2}, "con": ["cavalleria"], "cavalli": 3}, "d": "3 Cavallerie nell'Esercito, Agricoltura almeno II e Cavalleria Avanzata."},
	{"n": "Maestro di Cava", "prov": ["ris", "mil"], "dote": {"arg": 8, "mat": 4, "stenti": 2}, "req": {"con": ["caverne"]}, "d": "La Conoscenza Caverne."},
	{"n": "Corte Imperiale", "prov": ["inf"], "dote": {"arg": 8, "mat": 4, "gemme": 1}, "req": {"prov": {"cit": 1}, "con": ["diplomazia"]}, "d": "Borgo almeno I e la Conoscenza Diplomazia."},
	{"n": "Regno dei Commerci Fortificati", "prov": ["mil"], "dote": {"mat": 4, "cibo": 4, "rotta": true}, "req": {"prov": {"agr": 1, "ris": 1}}, "d": "Agricoltura e Risorse almeno I."},
]
const MISSIONE_NOVIZI := {"gnorvic": 0, "kihleed": 3, "apex": 1, "emberfall": 10}

## Fazioni. rep = Reputazione (spareggio del Rango). pop/car = tessere di Popolazione e Carovana.
const FAZIONI := {
	"apex": {"n": "Apex Pyre", "rep": 9, "col": Color(0.2, 0.55, 0.3), "pop": 57, "car": 85, "d": "Guerrieri di tradizione: unità speciali a ogni grado del Consigliere.",
		"base": ["apex_s", "apex_1", "apex_2"], "consiglio": ["hadrian", "abigail", "ceria", "reiner"], "com": "velor"},
	"emberfall": {"n": "Emberfall", "rep": 1, "col": Color(0.62, 0.18, 0.2), "pop": 55, "car": 83, "d": "Signori dell'ombra: Veli sugli Eventi dell'Anno per prevederli e sfruttarli.",
		"base": ["ember_s", "ember_1", "ember_2"], "consiglio": ["silvana", "calantha", "malveren", "mallor"], "com": "spettro"},
	"gnorvic": {"n": "Clan Gnorvic", "rep": 2, "col": Color(0.5, 0.42, 0.3), "pop": 56, "car": 84, "d": "Minatori spietati: esauriscono la Popolazione per Materiali e Oro.",
		"base": ["gnor_s", "gnor_1", "gnor_2"], "consiglio": ["dhaidos", "skariff", "scarbrik", "polrie"], "com": "horam"},
	"kihleed": {"n": "Gilda Kihleed", "rep": 7, "col": Color(0.2, 0.42, 0.75), "pop": 54, "car": 82, "d": "Mercanti: una carta Mercato a ogni Raccolto.",
		"base": ["kih_s", "kih_1", "kih_2"], "consiglio": ["kassim", "valoria", "tahirah", "madred"], "com": "idris"},
	"ender": {"n": "Clan Ender", "rep": 3, "col": Color(0.85, 0.7, 0.2), "pop": 53, "car": 80, "d": "Clan dei boschi: l'Autorità paga banchetti, reclute e legname.",
		"base": ["ender_s", "ender_1", "ender_2"], "consiglio": ["roderick", "eadwulf", "grendil", "thora"], "com": "garrick"},
	"lorian": {"n": "Casa Lorian", "rep": 10, "col": Color(0.25, 0.4, 0.7), "pop": 52, "car": 77, "d": "Custodi del Caveau: depositano Oro per accumulare Fortuna.",
		"base": ["lor_s", "lor_1", "lor_2"], "consiglio": ["benedict", "serafina", "larkspur", "maximilian"], "com": "gideon"},
}
const CONSIGLIERI := {
	"apex_s": {"n": "Leon Pyre", "img": "c/d47_00", "d": "A inizio partita: Arcieri o Saccheggiatori nell'Esercito."},
	"apex_1": {"n": "Avelina Pyre", "img": "c/d48_00", "d": "Quando la ottieni: Arcieri Esperti o Inquisitori nell'Esercito."},
	"apex_2": {"n": "Marcus Pyre", "img": "c/d49_00", "d": "Quando lo ottieni: Arcieri Scelti o Balista da Guerra nell'Esercito."},
	"hadrian": {"n": "Hadrian", "img": "c/d56_00", "d": "5 Fortificazioni subito, oltre il massimo."},
	"abigail": {"n": "Abigail", "img": "c/d58_00", "d": "Fino a 3 volte: Prevedi l'Evento di quest'anno. Entroterra +2."},
	"ceria": {"n": "Ceria", "img": "c/d59_00", "d": "Recupera 1 Popolazione; 4 Provviste solo per accelerare le Unità."},
	"reiner": {"n": "Reiner", "img": "c/d57_00", "d": "Una volta: scarta 2 Unità per 4 Campi di Grano in un miglioramento."},
	"velor": {"n": "Velor Ulric (Comandante)", "img": "c/d60_00", "com": true, "d": "Unità: -1 ai suoi tiri, raddoppia i premi delle Minacce Incombenti."},
	"ember_s": {"n": "Sarieth", "img": "c/d42_00", "d": "Prevedi 2 Eventi e mettici un Velo d'Oscurità; uno diventa Potenziato."},
	"ember_1": {"n": "Lilith Mortem", "img": "c/d42_01", "d": "Prevedi 2 Eventi con Veli del Caos (1 Determinazione quando cadono); potenziane uno."},
	"ember_2": {"n": "Sidius Duskborn", "img": "c/d42_02", "d": "Prevedi 2 Eventi con Veli dell'Enigma; potenziane uno."},
	"silvana": {"n": "Silvana Sangrey", "img": "c/d42_07", "d": "A ogni Raccolto accumula 1 Provvista e 1 Materiale; li prendi una volta sola."},
	"calantha": {"n": "Calantha", "img": "c/d42_05", "d": "Aggiunge i Cultisti all'Esercito."},
	"malveren": {"n": "Malveren", "img": "c/d42_06", "d": "Il tuo Rango è il più alto. Una volta: 3 Oro per una Conoscenza di livello III."},
	"mallor": {"n": "Mirage Mallor", "img": "c/d42_04", "d": "Una volta: prendi il premio di Pareggio di una Minaccia Incombente e ignorane la Minaccia."},
	"spettro": {"n": "Spettro (Comandante)", "img": "c/d42_03", "com": true, "d": "Unità: +2 Marchi in attacco se c'è un Velo sull'Evento dell'anno."},
	"gnor_s": {"n": "Kelu Thralkut", "img": "c/d39_00", "d": "Una volta per Round: esaurisci 1 Popolazione per 2 Materiali e 1 Oro."},
	"gnor_1": {"n": "Marrak Horn", "img": "c/d39_01", "d": "Una volta per Round: esaurisci 1 Popolazione per 3 Materiali e 1 Oro."},
	"gnor_2": {"n": "Signore Reyghar", "img": "c/d39_02", "d": "Una volta per Round: esaurisci 1 Popolazione per 3 Materiali, 1 Oro e 1 Gemma."},
	"dhaidos": {"n": "Dhaidos", "img": "c/d39_04", "d": "Lavoro sull'Agricoltura: 1 Provvista in più. Entroterra +2."},
	"skariff": {"n": "Capo Skariff", "img": "c/d39_06", "d": "Una volta: Carovana con 4 Provviste della Banca; al ritorno le tieni e recuperi 2 Popolazione."},
	"scarbrik": {"n": "Scarbrik", "img": "c/d39_07", "d": "Una volta, in Costruzione: 2 Provviste per due Cinghiali nell'Esercito."},
	"polrie": {"n": "Polrie Arbeit", "img": "c/d39_05", "d": "Al Raccolto: un dado verde per ogni Stento; con 3 Marchi recuperi 1 Popolazione."},
	"horam": {"n": "Horam lo Sconsiderato (Comandante)", "img": "c/d39_03", "com": true, "d": "Unità: esaurisci 1 Popolazione prima di un tiro per +2 Marchi."},
	"kih_s": {"n": "Khalida", "img": "c/d25_00", "d": "Carte Mercato: effetto di livello S oppure 1 Argento."},
	"kih_1": {"n": "Mariuss Manis", "img": "c/d25_01", "d": "Carte Mercato: effetti fino al livello I."},
	"kih_2": {"n": "Labrencis Kihleed", "img": "c/d25_02", "d": "Carte Mercato: effetti fino al livello II."},
	"kassim": {"n": "Kassim Hassan", "img": "c/d25_04", "d": "A ogni Raccolto peschi una carta Mercato in più."},
	"valoria": {"n": "Valoria", "img": "c/d25_05", "d": "1 Gemma e 1 Oro subito. Ogni Carovana completata: 1 Argento per Gemma."},
	"tahirah": {"n": "Tahirah", "img": "c/d25_07", "d": "Subito 2 Oro, 2 Provviste, 2 Materiali e 1 Gemma. -1 PV."},
	"madred": {"n": "Madred Faridon", "img": "c/d25_06", "d": "Una volta, in Costruzione: pesca 3 Imprese e costruiscine una. Entroterra +3."},
	"idris": {"n": "Idris Kassab (Comandante)", "img": "c/d25_03", "com": true, "d": "Unità: in difesa da una Campagna tira un dado rosso."},
	"ender_s": {"n": "Valrik Ender", "img": "c/d29_00", "d": "A inizio partita: 2 Autorità, oppure 2 Oro e 1 Autorità."},
	"ender_1": {"n": "Lyria Ender", "img": "c/d29_01", "d": "Quando la ottieni: 2 Autorità, oppure 3 Oro e 1 Gemma."},
	"ender_2": {"n": "Branoc Ender", "img": "c/d29_02", "d": "Quando lo ottieni: 3 Autorità, oppure 3 Oro, 1 Gemma e 1 Autorità."},
	"roderick": {"n": "Roderick", "img": "c/d29_05", "d": "Postura Lavoro su Roderick: 1 Autorità e 1 Argento. Un Banchetto gratis per partita."},
	"eadwulf": {"n": "Eadwulf", "img": "c/d29_07", "d": "2 Materiali subito. Ogni Carovana completata: 1 Autorità. Entroterra +2."},
	"grendil": {"n": "Grendil Willowshade", "img": "c/d29_06", "d": "Una volta: 1 Autorità per Prevedere 2 Eventi. Una volta: 2 Autorità per una Conoscenza I o II."},
	"thora": {"n": "Thora Ashenblade", "img": "c/d29_04", "d": "La Silvicoltura dà anche 1 Determinazione. Dopo una Vittoria su una Minaccia: Avamposto Catturato."},
	"garrick": {"n": "Garrick Blackthorn (Comandante)", "img": "c/d29_03", "com": true, "d": "Unità: le Imprese conquistate e costruite vanno subito nel Territorio."},
	"lor_s": {"n": "Elara Lorian", "img": "c/d34_00", "d": "Parti con 1 Fortuna del Caveau. Atto S: -2 Fortuna per costruire un'Impresa."},
	"lor_1": {"n": "Aelius Lorian", "img": "c/d34_01", "d": "5 Oro subito. Atto I: -2 Fortuna per il Cavaliere Dorato."},
	"lor_2": {"n": "Lirelle Lorian", "img": "c/d34_02", "d": "5 Oro subito. Atto II: -4 Fortuna per il Grande Progetto."},
	"benedict": {"n": "Benedict Grandfield", "img": "c/d34_05", "d": "3 Oro subito. Lavoro sul Borgo: 1 Oro in più."},
	"serafina": {"n": "Serafina", "img": "c/d34_04", "d": "2 Provviste subito. Carovana: dado rosso +1 Marchio per ogni Provvista."},
	"larkspur": {"n": "Larkspur", "img": "c/d34_06", "d": "Il Deposito costa 4 Oro invece di 5."},
	"maximilian": {"n": "Maximilian", "img": "c/d34_07", "d": "Una volta: -1 Fortuna per 5 Materiali. Entroterra +2."},
	"gideon": {"n": "Gideon Reinhart (Comandante)", "img": "c/d34_03", "com": true, "d": "Unità: in difesa da una Campagna +1 Marchio ogni 2 Fortuna."},
	# Alleati dei Serpens (solitario)
	"myrrha": {"n": "Myrrha", "img": "c/d61_00", "alleato": true, "d": "Alla 2ª, 4ª, 6ª, 8ª e 10ª Conoscenza il Fronte arretra di 1."},
	"kaelarian": {"n": "Kaelarian", "img": "c/d61_01", "alleato": true, "d": "2 Fortificazioni subito. Dopo un'Invasione senza Danni il Fronte arretra di 2."},
	"rydian": {"n": "Rydian", "img": "c/d61_02", "alleato": true, "d": "1 Provvista e 1 Materiale subito. Ogni Carovana completata: 1 Oro e il Fronte arretra di 1."},
	"therosid": {"n": "Therosid", "img": "c/d61_03", "alleato": true, "d": "2 Determinazione subito e il Fronte arretra di 1. Negli Assalti Diretti puoi tirare 2 dadi blu."},
	"drayth": {"n": "Drayth", "img": "c/d61_04", "alleato": true, "com": true, "d": "Unità: una Vittoria sul Fronte con Drayth lo fa arretrare di 1 in più."},
}
const ALLEATI := ["myrrha", "kaelarian", "rydian", "therosid", "drayth"]
## Caveau di Casa Lorian per Fortuna 0-5: rendita, PV, Minaccia.
const CAVEAU := [{"r": {"arg": 1}, "pv": -1, "min": 0}, {"r": {"arg": 2}, "pv": 0, "min": 1}, {"r": {"arg": 3}, "pv": 0, "min": 2},
	{"r": {"arg": 4}, "pv": 1, "min": 3}, {"r": {"arg": 5}, "pv": 1, "min": 4}, {"r": {"arg": 6}, "pv": 2, "min": 5}]

## Carte Mercato della Gilda Kihleed: effetti per livello (S, I, II). costo e premio in risorse; speciali con "x".
const MERCATO := {
	"scommesse": {"n": "Giro di Scommesse", "img": "c/d25_09", "liv": [{"c": {"arg": 2}, "x": "scommessa", "dado": "verde"}, {"c": {"arg": 2}, "x": "scommessa", "dado": "blu"}, {"c": {"arg": 2}, "x": "scommessa", "dado": "rosso"}]},
	"ordine_mat": {"n": "Ordine all'Ingrosso (Materiali)", "img": "c/d25_10", "liv": [{"c": {"arg": 3}, "p": {"mat": 2}}, {"c": {"arg": 4}, "p": {"mat": 3}}, {"c": {"arg": 5}, "p": {"mat": 4}}]},
	"ordine_cibo": {"n": "Ordine all'Ingrosso (Provviste)", "img": "c/d25_11", "liv": [{"c": {"arg": 3}, "p": {"cibo": 2}}, {"c": {"arg": 4}, "p": {"cibo": 3}}, {"c": {"arg": 5}, "p": {"cibo": 4}}]},
	"commissione": {"n": "Commissione", "img": "c/d25_12", "liv": [{"c": {"arg": 6}, "x": "costruzione"}, {"c": {"arg": 4}, "x": "costruzione"}, {"c": {"arg": 2}, "x": "costruzione"}]},
	"idee": {"n": "Scambio di Idee", "img": "c/d25_13", "liv": [{"x": "conoscenza", "l": 1}, {"x": "conoscenza", "l": 2}, {"x": "conoscenza", "l": 3}]},
	"tagliatori": {"n": "Tagliatori di Gemme", "img": "c/d25_14", "liv": [{"c": {"arg": 2}, "p": {"gemme": 1}}, {"p": {"gemme": 1}}, {"p": {"gemme": 1, "arg": 2}}]},
	"manodopera": {"n": "Assumere Manodopera", "img": "c/d25_15", "liv": [{"c": {"arg": 3}, "p": {"pop": 1}}, {"c": {"arg": 1}, "p": {"pop": 1}}, {"p": {"pop": 1}}]},
	"mercenari": {"n": "Assoldare Mercenari", "img": "c/d25_16", "liv": [{"c": {"arg": 3}, "p": {"det": 2}}, {"c": {"arg": 1}, "p": {"det": 2}}, {"p": {"det": 2}}]},
	"mercato": {"n": "Mercato Aperto", "img": "c/d25_17", "liv": [{"p": {"carte": 1}}, {"p": {"carte": 2}}, {"p": {"carte": 3}}]},
	"voci": {"n": "Voci", "img": "c/d25_18", "liv": [{"p": {"vista": 1}}, {"p": {"vista": 2}}, {"p": {"vista": 3}}]},
	"occasione_cibo": {"n": "Occasione (da Materiali)", "img": "c/d25_19", "liv": [{"c": {"mat": 1}, "p": {"arg": 2, "cibo": 1}}, {"c": {"mat": 2}, "p": {"arg": 4, "cibo": 2}}, {"c": {"mat": 3}, "p": {"arg": 6, "cibo": 2, "gemme": 1}}]},
	"occasione_mat": {"n": "Occasione (da Provviste)", "img": "c/d25_20", "liv": [{"c": {"cibo": 1}, "p": {"arg": 2, "mat": 1}}, {"c": {"cibo": 2}, "p": {"arg": 4, "mat": 2}}, {"c": {"cibo": 3}, "p": {"arg": 6, "mat": 3, "gemme": 1}}]},
}

## Solitario: difficoltà (Punti Prosperità, Fronte iniziale, PV per vincere: normale / epica).
const DIFFICOLTA := {
	"normale": {"n": "Normale", "pp": 0, "fronte": 1, "pv": [28, 43]},
	"difficile": {"n": "Difficile", "pp": 3, "fronte": 3, "pv": [30, 45]},
	"incubo": {"n": "Incubo", "pp": 4, "fronte": 3, "pv": [32, 46]},
}
## PV del Fronte a fine partita, per posizione 0..6.
const PV_FRONTE := [6, 5, 4, 3, 2, 1, 0]
## Carte del Fronte di Guerra. mov = spostamento; x = effetto speciale; ass = Assalto Diretto (avanzata se perdi).
const FRONTE := [
	{"n": "I Sarrukar Avanzano!", "mov": 1, "x": "pirro", "img": "c/d23_00", "d": "Fronte +1. Vittoria di Pirro: puoi rimuovere una Minaccia Incombente (senza premio)."},
	{"n": "Aiuto dei Serpens", "mov": 0, "x": "aiuto", "img": "c/d23_01", "d": "Va in posizione 3 della Coda; quando arriva nel Territorio il Fronte arretra di 2."},
	{"n": "Vittoria dei Serpens!", "mov": -1, "img": "c/d23_02", "d": "Il Fronte arretra di 1."},
	{"n": "Minaccia Inflessibile", "mov": 2, "x": "sfida", "img": "c/d23_03", "d": "Fronte +2. Sfida: +2 Marchi se questa carta provoca l'Ultima Resistenza."},
	{"n": "Stallo sul Fronte", "mov": 0, "img": "c/d23_04", "d": "Nessun effetto."},
	{"n": "I Sarrukar Avanzano!", "mov": 1, "x": "sfida", "img": "c/d23_05", "d": "Fronte +1. Sfida: +2 Marchi se questa carta provoca l'Ultima Resistenza."},
	{"n": "Predoni", "mov": 1, "x": "predoni", "img": "c/d23_06", "d": "Fronte +1. I Predoni vanno in posizione 4 della Coda: nel Territorio fanno avanzare il Fronte di 2."},
	{"n": "Assalto Spietato!", "mov": 2, "ass": 2, "x": "sfida", "img": "c/d23_07", "d": "Fronte +2. Assalto Diretto: 2 dadi rossi; se perdi Fronte +2."},
	{"n": "I Sarrukar Avanzano!", "mov": 1, "ass": 2, "img": "c/d23_08", "d": "Fronte +1. Assalto Diretto: 2 dadi rossi; se perdi Fronte +2."},
	{"n": "I Sarrukar Avanzano!", "mov": 1, "ass": 2, "img": "c/d23_09", "d": "Fronte +1. Assalto Diretto: 2 dadi rossi; se perdi Fronte +2."},
	{"n": "Minaccia Inflessibile", "mov": 2, "ass": 1, "img": "c/d23_10", "d": "Fronte +2. Assalto Diretto: 2 dadi rossi; se perdi Fronte +1."},
	{"n": "Minaccia Inflessibile", "mov": 2, "ass": 1, "img": "c/d23_11", "d": "Fronte +2. Assalto Diretto: 2 dadi rossi; se perdi Fronte +1."},
]

static func img(percorso: String) -> String:
	return "res://assets/img/%s.webp" % percorso

static func oro(arg: int) -> String:
	## Scrive una somma in Argento come Oro e Argento.
	var o := arg / 2
	if arg % 2 == 0:
		return "%d Oro" % o
	return ("%d Oro e 1 Argento" % o) if o > 0 else "1 Argento"

static func risorse(d: Dictionary) -> String:
	var p := []
	for k in d:
		var v: int = d[k]
		match k:
			"arg": p.append(oro(v))
			"mat": p.append("%d %s" % [v, "Materiale" if v == 1 else "Materiali"])
			"cibo": p.append("%d %s" % [v, "Provvista" if v == 1 else "Provviste"])
			"gemme": p.append("%d %s" % [v, "Gemma" if v == 1 else "Gemme"])
			"det": p.append("%d Determinazione" % v)
			"forti": p.append("%d %s" % [v, "Fortificazione" if v == 1 else "Fortificazioni"])
			"pop": p.append("recuperi %d Popolazione" % v)
			"carte": p.append("%d %s" % [v, "Impresa" if v == 1 else "Imprese"])
			"vista": p.append("Prevedi %d %s" % [v, "Evento" if v == 1 else "Eventi"])
	return ", ".join(p)
