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
const DADI := {"grigio": [1, 1, 2, 0, 1, 3], "verde": [1, -2, 2, -1, 1, 3], "blu": [1, 2, 2, -1, 1, 4], "rosso": [2, 2, 3, 1, 2, 4]}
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
	"montanari": {"n": "Montanari", "t": 3, "k": "un", "dif": 1, "dado": "verde", "d": "Prima del tiro puoi esaurire 1 Popolazione per tirare un dado rosso; se vinci la recuperi."},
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
	"cacciatore": {"n": "Cacciatore di Tesori", "t": 3, "k": "ed", "pro": true, "img": "co/d24_00", "d": "Quando entra nel Territorio: 1 Oro per ogni Impresa nel tuo Entroterra (2 se è Prosperità o Chiave di Volta)."},
	"pionieri": {"n": "Gilda dei Pionieri", "t": 3, "k": "ed", "pro": true, "d": "Un posto in più nell'Entroterra. Quando entra: premi di 2 tue Rotte Commerciali."},
	"biblioteca": {"n": "Biblioteca", "t": 4, "k": "ed", "pro": true, "img": "co/d27_00", "d": "Quando entra nel Territorio: una Conoscenza di livello I o II a scelta, gratis, senza requisiti."},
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
	# Imprese dell'espansione Allied Stronghold (in tutti i modi di gioco)
	"portabandiera": {"n": "Portabandiera", "t": 3, "k": "un", "dif": 1, "dado": "blu", "img": "co/d08_00", "d": "+1 Marchio alle tue Campagne con degli Spadaccini."},
	"caserma_f": {"n": "Caserma Fortificata", "t": 4, "k": "ed", "ic": "caserma", "img": "co/d08_01", "d": "Se la usi per migliorare l'Esercito puoi esaurire 1 Popolazione per 1 Fortificazione e 2 Determinazione."},
	"citta_f": {"n": "Città Fortificata", "t": 4, "k": "ed", "ic": "citta", "img": "co/d08_02", "d": "Se la usi per migliorare il Borgo ottieni 2 Fortificazioni."},
	"scudi": {"n": "Scudi di Ferro", "t": 3, "k": "un", "dif": 2, "dado": "verde", "img": "co/d08_03", "d": "+1 Marchio in difesa se con loro difendono dei Picchieri."},
	"cav_leggera": {"n": "Cavalleria Leggera", "t": 2, "k": "un", "dif": 1, "dado": "blu", "img": "co/d08_04", "d": "Con Cavalleria Avanzata, dopo una Campagna torna in posizione 2 invece di 3."},
	"signore_merc": {"n": "Signore dei Mercenari", "t": 4, "k": "ed", "pro": true, "img": "co/d08_05", "d": "In un'Invasione puoi scartare Unità dalla mano o dall'Entroterra e ottenere la loro Difesa."},
	"frutteti": {"n": "Frutteti", "t": 4, "k": "ed", "pro": true, "img": "co/d08_06", "d": "Fase Azioni: scarta Campi di Grano dalla mano o dall'Entroterra, 1 Provvista ciascuno."},
	"esattore": {"n": "Esattore Reale", "t": 4, "k": "ed", "pro": true, "img": "co/d08_07", "d": "Fase Azioni: scarta Città dalla mano o dall'Entroterra, 1 Oro ciascuna."},
	"convoglio": {"n": "Convoglio Mercantile", "t": 4, "k": "ed", "pro": true, "img": "co/d08_08", "d": "Fase Azioni: scartalo per una Carovana con 2 Materiali e 2 Provviste della Banca."},
	"vigneti": {"n": "Vigneti", "t": 4, "k": "ed", "ic": "campo", "img": "co/d08_09", "d": "Se lo usi per migliorare l'Agricoltura metti 2 Provviste su questa carta, solo per le Carovane."},
	"spezie": {"n": "Mercato delle Spezie", "t": 3, "k": "ed", "pro": true, "img": "co/d10_00", "d": "Una volta per partita, nella fase Azioni: Carovana con 2 Materiali e 2 Provviste della Banca."},
	"carta_trattato": {"n": "Trattato Carovaniero", "t": 1, "k": "ed", "ic": "trattato", "d": "Vale un requisito per un miglioramento."},
	"minaccia_vinta": {"n": "Minaccia sconfitta", "t": 1, "k": "ed", "d": "+2 Difesa nelle Invasioni."},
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
	"berserker_al": {"n": "Berserker dei Boschi", "t": 3, "k": "un", "dif": 1, "dado": "verde", "img": "c/d29_10", "com": true, "d": "Se usi Determinazione tira un dado rosso."},
	"balista_al": {"n": "Balista da Guerra", "t": 3, "k": "un", "dif": 1, "dado": "blu", "img": "c/d50_00", "com": true, "d": "Nei tiri con la Balista puoi ritirare qualsiasi dado."},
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
	["portabandiera", "citta", 1, false, -100], ["caserma_f", "campo", 1, false, -101], ["citta_f", "campo", 1, false, -102],
	["scudi", "citta", 1, false, -103], ["cav_leggera", "citta", 1, false, -104], ["signore_merc", "citta", 1, false, -105],
	["frutteti", "citta", 1, false, -106], ["esattore", "citta", 1, false, -107], ["convoglio", "citta", 1, false, -108],
	["vigneti", "citta", 1, false, -109], ["spezie", "citta", 1, false, -110],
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
	if CARTE[c][4] < 0:
		return LATI[CARTE[c][0]]["img"]
	return "c/d05_%02d" % CARTE[c][4]

static func ev(id: String) -> Dictionary:
	## Un Evento dell'Anno o un'Opportunità, di qualsiasi variante.
	if EVENTI.has(id):
		return EVENTI[id]
	if EG.has(id):
		return EG[id]
	return COOP.get(id, {"n": id, "tipo": "", "img": "c/retro_evento"})

static func img_pezzo(c: int, l: String) -> String:
	## L'immagine di un'Impresa costruita: la carta stessa se c'è.
	if c >= 0 and c < CARTE.size() and not LATI[l].has("img"):
		return img_carta(c)
	if c == JOLLY:
		return img_carta(c)
	return img_lato(l)

static func img_lato(l: String) -> String:
	if LATI[l].has("img"):
		return LATI[l]["img"]
	if l == "artigiano" or l == "cav_serpens":
		return "c/d04_00"
	for c in CARTE:
		if (c[0] == l or c[1] == l) and c[4] >= 0:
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
	"pr": {"n": "1 Punto Regno all'Alleanza", "min": 0, "t": 18, "coop": true},
}

## Missioni: dote iniziale e requisito di fine Era.
const MISSIONI := [
	{"n": "Regno Agrario", "prov": ["agr"], "dote": {"arg": 8, "mat": 2}, "req": {"prov": {"agr": 3}, "con": ["contadini"]}, "d": "Agricoltura almeno III e la Conoscenza Contadini."},
	{"n": "Regno degli Architetti", "prov": ["cit"], "dote": {"arg": 4, "mat": 4}, "req": {"prov": {"ris": 1}, "con": ["muratura"]}, "d": "Risorse almeno I e la Conoscenza Arte Muraria."},
	{"n": "Regno Temprato", "prov": ["mil"], "dote": {"arg": 8, "mat": 2, "cibo": 2, "det": 2, "forti": 1}, "req": {"con": ["tiro_att"], "campagne": 2}, "d": "La Conoscenza Tiro d'Attacco e 2 Campagne in un Round."},
	{"n": "Città Operosa", "prov": ["cit"], "dote": {"arg": 6, "mat": 4}, "req": {"prov": {"cit": 3}}, "d": "Borgo almeno III."},
	{"n": "Regno Indomito", "prov": ["mil"], "dote": {"gemme": 1, "det": 1, "arg": 6, "cibo": 2, "mat": 4}, "req": {"prov": {"ris": 1}, "con": ["parata"], "forti": 3}, "d": "Risorse almeno I, Parata della Vittoria e 3 Fortificazioni."},
	{"n": "Colonia Fortificata", "prov": ["ris"], "dote": {"arg": 8, "mat": 2, "det": 1}, "req": {"con": ["torri", "forti"], "forti": 5}, "d": "Torri di Guardia, Forti Rinforzati e 5 Fortificazioni."},
	{"n": "Machiavellico", "prov": ["inf"], "dote": {"arg": 10, "mat": 2}, "req": {"con": ["recluta"]}, "d": "La Conoscenza Reclutare un Consigliere."},
	{"n": "Forza dei Contadini", "prov": ["agr"], "dote": {"arg": 4, "mat": 2, "cibo": 2}, "req": {"prov": {"mil": 1}, "con": ["milizia"]}, "d": "Esercito almeno I e la Conoscenza Milizia."},
	{"n": "Impero Virtuoso", "prov": ["inf", "mil"], "dote": {"arg": 4}, "cavaliere": true, "req": {"campagne": 3}, "d": "3 Campagne in un Round. Parti con una Cavalleria dei Serpens invece dell'Artigiano."},
	{"n": "Bosco del Veggente", "prov": ["agr"], "dote": {"arg": 8, "mat": 3, "cibo": 1}, "req": {"con": ["prevedere", "coltivazione"]}, "d": "Le Conoscenze Prevedere il Futuro e Coltivazione."},
	{"n": "Società in Espansione", "prov": ["ris"], "dote": {"arg": 8, "mat": 3}, "req": {"con": ["gru"], "extra": 3}, "d": "La Conoscenza Gru e 3 Costruzioni Extra in un Round."},
	{"n": "Società dei Tagliapietre", "prov": ["ris"], "dote": {"arg": 8, "mat": 2}, "req": {"con": ["case", "entroterra"]}, "d": "Le Conoscenze Case a Schiera ed Entroterra Esteso."},
	{"n": "Colonia Commerciale", "prov": ["ris"], "dote": {"arg": 6, "mat": 3}, "req": {"prov": {"ris": 2, "cit": 1}, "rotte": 2}, "d": "Risorse almeno II, Borgo almeno I e 2 gettoni Rotta."},
	{"n": "Colonia Facoltosa", "prov": ["cit"], "dote": {"arg": 16}, "req": {"prov": {"agr": 2}, "con": ["merci"]}, "d": "Agricoltura almeno II e la Conoscenza Comprare Merci."},
	{"n": "Regno di Frontiera", "prov": ["ris"], "dote": {"mat": 4, "carte": 3, "con": "entroterra"}, "req": {"prov": {"agr": 1}, "prospere": 3}, "d": "Agricoltura almeno I e 3 carte Prosperità nel Territorio."},
	{"n": "Colonia dei Cavalieri", "prov": ["agr"], "dote": {"arg": 2, "mat": 2, "gemme": 1, "stenti": 1}, "cav_coda": true, "req": {"prov": {"agr": 2}, "con": ["cavalleria"], "cavalli": 3}, "d": "3 Cavallerie nell'Esercito, Agricoltura almeno II e Cavalleria Avanzata."},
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
	"berserker_al": {"n": "Berserker dei Boschi (Alleato)", "img": "c/d29_10", "com": true, "d": "Unità: se usi Determinazione tira un dado rosso."},
	"balista_al": {"n": "Balista da Guerra (Alleata)", "img": "c/d50_00", "com": true, "d": "Unità: nei suoi tiri puoi ritirare qualsiasi dado."},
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
	"incubo": {"n": "Incubo", "pp": 4, "fronte": 5, "pv": [32, 46]},
}
## PV del Fronte a fine partita, per posizione 0..6.
const PV_FRONTE := [5, 3, 3, 3, 2, 2, 1]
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


## ------------------------------------------------------------------ Emerald Glades
## Eventi dell'Anno (ye1, ye2), Eventi Opportunità (op1, op2) e Finali (fin). ep = solo partita Epica.
const EG := {
	"eg_dec_a": {"n": "Decreto Civile", "tipo": "decreto", "op": ["esplora", "tassa", "scruta"], "m": "ye1", "img": "c/d62_00"},
	"eg_dec_b": {"n": "Decreto Civile", "tipo": "decreto", "op": ["raccogli", "tassa", "scruta"], "m": "ye1", "img": "c/d62_01"},
	"eg_dec_c": {"n": "Decreto Civile", "tipo": "decreto", "op": ["cultura", "economia"], "m": "ye1", "img": "c/d62_02"},
	"eg_inv1": {"n": "Invasione", "tipo": "inv", "dadi": 2, "m": "ye1", "img": "c/d62_03"},
	"eg_min_a": {"n": "Invasione Minore", "tipo": "inv", "dadi": 0, "m": "ye1", "img": "c/d62_04"},
	"eg_min_b": {"n": "Invasione Minore", "tipo": "inv", "dadi": 0, "m": "ye1", "img": "c/d62_05"},
	"eg_prod_a": {"n": "Anno Produttivo", "tipo": "prod", "m": "ye1", "img": "c/d62_06"},
	"eg_ignote": {"n": "Terre Inesplorate", "tipo": "ignote", "m": "ye1", "img": "c/d62_07"},
	"eg_prod_b": {"n": "Anno Produttivo", "tipo": "prod", "m": "ye1", "img": "c/d62_08"},
	"eg_ignote2": {"n": "Terre Inesplorate", "tipo": "ignote", "m": "ye2", "ep": true, "img": "c/d73_00"},
	"eg_massiccia": {"n": "Invasione Massiccia", "tipo": "inv", "dadi": 4, "m": "ye2", "ep": true, "img": "c/d73_01"},
	"eg_prod_c": {"n": "Anno Produttivo", "tipo": "prod", "m": "ye2", "ep": true, "img": "c/d73_02"},
	"eg_dec_d": {"n": "Decreto Civile", "tipo": "decreto", "op": ["difesa1", "difesa2", "difesa3"], "m": "ye2", "img": "c/d73_03"},
	"eg_gemme_ye": {"n": "Mercato delle Gemme", "tipo": "opp", "opp": "gemme", "m": "ye2", "img": "c/d73_04"},
	"eg_pesante": {"n": "Invasione Pesante", "tipo": "inv", "dadi": 3, "m": "ye2", "img": "c/d73_05"},
	"eg_tributo": {"n": "Tributo Imperiale", "tipo": "tributo", "m": "ye2", "img": "c/d73_06"},
	"eg_inv2": {"n": "Invasione", "tipo": "inv", "dadi": 2, "m": "ye2", "img": "c/d73_07"},
	"eg_fin_inv": {"n": "Finale: Invasione Massiccia", "tipo": "inv", "dadi": 4, "fin_inv": true, "m": "fin", "img": "c/d77_00"},
	"eg_fin_trib": {"n": "Finale: Tributo Imperiale", "tipo": "tributo_f", "m": "fin", "img": "c/d78_00"},
	"eg_fin_terremoto": {"n": "Finale: Terremoto", "tipo": "terremoto", "m": "fin", "img": "c/d79_00"},
	# Opportunità
	"eg_esa_inn": {"n": "Esaltati: Innovazione", "tipo": "opp", "opp": "esa_inn", "m": "op1", "img": "c/d64_00"},
	"eg_esa_con": {"n": "Esaltati: Conoscenza", "tipo": "opp", "opp": "esa_con", "m": "op1", "img": "c/d64_01"},
	"eg_esa_pro": {"n": "Esaltati: Prosperità", "tipo": "opp", "opp": "esa_pro", "m": "op1", "img": "c/d64_02"},
	"eg_campo": {"n": "Minaccia Incombente: Accampamento", "tipo": "minaccia", "min": 3, "doppia": false, "ok": 7, "v": 4, "p": 3, "rv": {"gemme": 1}, "rp": {"mat": 2}, "rs": {"det": 1, "arg": 2}, "m": "op1", "img": "c/d64_03"},
	"eg_avamposto": {"n": "Minaccia Incombente: Avamposto", "tipo": "minaccia", "min": 4, "doppia": false, "ok": 8, "v": 5, "p": 4, "rv": {"gemme": 1}, "rp": {"cibo": 2}, "rs": {"det": 1, "arg": 2}, "m": "op1", "img": "c/d64_04"},
	"eg_forza": {"n": "Prova di Forza", "tipo": "opp", "opp": "forza", "m": "op1", "img": "c/d64_05"},
	"eg_domanda": {"n": "Domanda di Provviste", "tipo": "opp", "opp": "domanda", "m": "op1", "img": "c/d64_06"},
	"eg_trattato2": {"n": "Trattato Carovaniero", "tipo": "opp", "opp": "trattato", "ic": ["cava", "caserma"], "m": "op1", "img": "c/d64_07"},
	"eg_trattato1": {"n": "Trattato Carovaniero", "tipo": "opp", "opp": "trattato", "ic": ["citta", "maniero"], "m": "op1", "img": "c/d64_08"},
	"eg_fortezza": {"n": "Minaccia Incombente: Fortezza", "tipo": "minaccia", "min": 4, "doppia": true, "ok": 11, "v": 8, "p": 6, "rv": {"gemme": 2}, "rp": {"mat": 3, "cibo": 2}, "rs": {"det": 2, "arg": 4}, "m": "op2", "img": "c/d65_00"},
	"eg_roccaforte": {"n": "Minaccia Incombente: Roccaforte", "tipo": "minaccia", "min": 5, "doppia": true, "ok": 12, "v": 9, "p": 7, "rv": {"gemme": 2}, "rp": {"mat": 2, "cibo": 3}, "rs": {"det": 2, "arg": 4}, "m": "op2", "img": "c/d65_01"},
	"eg_signore": {"n": "Minaccia Incombente: Signore della Guerra", "tipo": "minaccia", "min": 6, "doppia": true, "ok": 13, "v": 10, "p": 8, "rv": {"gemme": 2}, "rp": {"arg": 10}, "rs": {"det": 2, "arg": 4}, "m": "op2", "ep": true, "img": "c/d65_02"},
	"eg_gemme": {"n": "Mercato delle Gemme", "tipo": "opp", "opp": "gemme", "m": "op2", "img": "c/d65_03"},
	"eg_trattato3": {"n": "Trattato Carovaniero", "tipo": "opp", "opp": "trattato", "ic": ["campo"], "m": "op2", "img": "c/d65_04"},
	"eg_espansione": {"n": "Espansione del Regno", "tipo": "opp", "opp": "espansione", "m": "op2", "ep": true, "img": "c/d65_05"},
	"eg_opulenza": {"n": "Costruzione Opulenta", "tipo": "opp", "opp": "opulenza", "m": "op2", "ep": true, "img": "c/d65_06"},
	"eg_carestia": {"n": "Carestia", "tipo": "opp", "opp": "carestia", "m": "op2", "img": "c/d65_07"},
}
const DIFFICOLTA_EG := {
	"normale": {"n": "Normale", "pp": 0, "fronte": 1, "pv": [30, 46]},
	"difficile": {"n": "Difficile", "pp": 3, "fronte": 3, "pv": [32, 48]},
	"incubo": {"n": "Incubo", "pp": 4, "fronte": 5, "pv": [34, 49]},
}
const IMG_SPARSE := "c/d71_00"

## ------------------------------------------------------------------ Allied Stronghold (cooperativo)
## sar: evento Sarrukar in fondo alla carta. cat = corsie dove si assemblano Catapulte (1-4);
## ass = Assalto alla Fortezza: dadi per corsia ("" = solo il numero dell'anno, "r" rosso, "g" grigio), sete = Sete di Sangue,
## bers = corsia bersaglio delle Catapulte, bers2 = bersaglio di riserva.
const COOP := {
	"co_dec_a": {"n": "Decreto Civile", "tipo": "decreto", "op": ["tassa", "raccogli"], "m": "ye1", "img": "co/d80_00", "sar": {"ass": ["r", "", "", "g"], "sete": [1], "bers": 4, "bers2": 3}},
	"co_dec_b": {"n": "Decreto Civile", "tipo": "decreto", "op": ["esplora", "raccogli"], "m": "ye1", "img": "co/d80_01", "sar": {"ass": ["", "g", "g", ""], "sete": [], "bers": 1, "bers2": 2}},
	"co_inv1": {"n": "Invasione", "tipo": "inv", "dadi": 2, "m": "ye1", "img": "co/d80_02", "sar": {"cat": [4]}},
	"co_inv_a": {"n": "Invasione", "tipo": "inv", "dadi": 0, "m": "ye1", "img": "co/d80_03", "sar": {"cat": [1, 2]}},
	"co_inv_b": {"n": "Invasione", "tipo": "inv", "dadi": 0, "m": "ye1", "img": "co/d80_04", "sar": {"cat": [3]}},
	"co_avamposto_l": {"n": "Minaccia Incombente: Avamposto Leggero", "tipo": "minaccia", "min": 3, "doppia": false, "ok": 7, "v": 4, "p": 3, "rv": {"gemme": 1, "pr": 1}, "rp": {"mat": 2}, "rs": {"det": 1, "arg": 2}, "m": "ye1", "img": "co/d80_05", "sar": {"ass": ["g", "", "r", ""], "sete": [], "bers": 3, "bers2": 0}},
	"co_avamposto_g": {"n": "Minaccia Incombente: Avamposto di Guerra", "tipo": "minaccia", "min": 4, "doppia": false, "ok": 8, "v": 5, "p": 4, "rv": {"gemme": 1, "pr": 1}, "rp": {"cibo": 2}, "rs": {"det": 1, "arg": 2}, "m": "ye1", "img": "co/d80_06", "sar": {"ass": ["", "", "r", "r"], "sete": [3], "bers": 4, "bers2": 2}},
	"co_prod_a": {"n": "Anno Produttivo", "tipo": "prod", "m": "ye1", "img": "co/d80_07", "sar": {"ass": ["", "r", "", "r"], "sete": [4], "bers": 2, "bers2": 0}},
	"co_prod_b": {"n": "Anno Produttivo", "tipo": "prod", "m": "ye1", "img": "co/d80_08", "sar": {"ass": ["r", "r", "", ""], "sete": [2], "bers": 1, "bers2": 3}},
	"co_inv2": {"n": "Invasione", "tipo": "inv", "dadi": 2, "m": "ye2", "img": "co/d81_00", "sar": {"cat": [1, 3]}},
	"co_pesante": {"n": "Invasione", "tipo": "inv", "dadi": 3, "m": "ye2", "img": "co/d81_01", "sar": {"cat": [2, 4]}},
	"co_prod_c": {"n": "Anno Produttivo", "tipo": "prod", "m": "ye2", "img": "co/d81_03", "sar": {"ass": ["", "r", "r", "g"], "sete": [3], "bers": 2, "bers2": 0}},
	"co_prod_d": {"n": "Anno Produttivo", "tipo": "prod", "m": "ye2", "img": "co/d81_04", "sar": {"ass": ["g", "r", "r", ""], "sete": [2], "bers": 3, "bers2": 0}},
	"co_forte_s": {"n": "Minaccia Incombente: Forte Sarrukar", "tipo": "minaccia", "min": 4, "doppia": true, "ok": 11, "v": 8, "p": 6, "rv": {"gemme": 2, "pr": 2}, "rp": {"cibo": 2, "arg": 4}, "rs": {"det": 2, "arg": 4}, "m": "ye2", "img": "co/d81_05", "sar": {"ass": ["r", "g", "", "r"], "sete": [4], "bers": 1, "bers2": 2}},
	"co_forte_p": {"n": "Minaccia Incombente: Forte di Pietra", "tipo": "minaccia", "min": 5, "doppia": true, "ok": 12, "v": 9, "p": 7, "rv": {"gemme": 2, "pr": 2}, "rp": {"mat": 3, "arg": 4}, "rs": {"det": 2, "arg": 4}, "m": "ye2", "img": "co/d81_06", "sar": {"ass": ["r", "", "r", ""], "sete": [], "bers": 3, "bers2": 0}},
	"co_fortezza": {"n": "Minaccia Incombente: Fortezza Pesante", "tipo": "minaccia", "min": 6, "doppia": true, "ok": 13, "v": 10, "p": 8, "rv": {"gemme": 2, "pr": 2}, "rp": {"mat": 3, "cibo": 2}, "rs": {"det": 2, "arg": 4}, "m": "ye2", "img": "co/d81_07", "sar": {"ass": ["", "r", "", "r"], "sete": [], "bers": 2, "bers2": 0}},
	"co_integrita": {"n": "Integrità delle Mura", "tipo": "integrita", "m": "ye2", "img": "co/d81_08", "sar": {"ass": ["r", "", "g", "r"], "sete": [1], "bers": 4, "bers2": 3}},
	"co_fin_inv": {"n": "Finale: Invasione", "tipo": "inv", "dadi": 4, "fin_inv": true, "m": "fin", "img": "co/d82_00"},
	"co_fin_ass_a": {"n": "Finale: Assalto alla Fortezza", "tipo": "assalto", "m": "fin", "img": "co/d83_00", "sar": {"ass": ["r", "r", "", ""], "sete": [1, 2], "bers": 3, "bers2": 0}},
	"co_fin_ass_b": {"n": "Finale: Assalto alla Fortezza", "tipo": "assalto", "m": "fin", "img": "co/d84_00", "sar": {"ass": ["", "", "r", "r"], "sete": [3, 4], "bers": 2, "bers2": 0}},
}
const DIFF_COOP := {
	"normale": {"n": "Normale", "pr": 2, "cat": 1, "sete": false, "bes": false},
	"difficile": {"n": "Difficile", "pr": 1, "cat": 2, "sete": true, "bes": false},
	"assediante": {"n": "Assediante", "pr": 0, "cat": 2, "sete": true, "bes": true},
}
## Muri e Rocche per Grado 1-6: Forza, PV, dadi (Muri) e costo di Respingi e Ricostruisci (Rocche).
const MURO := {"forza": [0, 1, 3, 5, 7, 9, 12], "pv": [0, 0, 1, 2, 3, 5, 7], "dado": ["", "grigio", "verde", "blu", "blu", "rosso", "rosso"]}
const ROCCA := {"forza": [0, 2, 4, 6, 8, 10, 13], "pv": [0, 0, 0, 1, 2, 4, 6], "costo": [0, 8, 7, 6, 5, 4, 3]}
const BES := {
	"cinghiali": {"n": "Cinghiali da Guerra", "img": "co/bes_cinghiali", "d": "Se la difesa è Danneggiata o Distrutta: -1 PR e chi ha risorse nella Carovana ne scarta 2."},
	"torre": {"n": "Torre d'Assedio", "img": "co/bes_torre", "d": "In questa corsia serve sempre il tiro per Difendere la Fortezza."},
	"orda": {"n": "Orda", "img": "co/bes_orda", "d": "Se difendi con le Unità e il risultato è Danneggiato o Distrutto, quelle Unità tornano in posizione 3 della Coda."},
}
const BES_SACCHETTO := ["cinghiali", "cinghiali", "torre", "torre", "torre", "orda", "orda", "orda"]
const ADDON := {
	"balista": {"n": "Balista", "pv": 1, "img": "co/add_balista", "d": "In ogni Assalto tira un dado rosso: con 3 o più distrugge una Catapulta o rende Guerriero un Assediante."},
	"armi": {"n": "Fabbro d'Armi", "pv": 1, "img": "co/add_armi", "d": "+1 Marchio alle Campagne sul Fronte in questa corsia."},
	"armature": {"n": "Armaiolo", "pv": 1, "img": "co/add_armature", "d": "+1 Marchio ai tiri per Difendere la Fortezza in questa corsia."},
	"camera": {"n": "Camera Reale", "pv": 3, "img": "co/add_camera", "d": "3 PV a fine partita."},
}
## Requisizioni di guerra: costo in PR e effetto.
const REQUISIZIONI := [
	{"n": "Armaiolo", "c": 4, "x": "addon", "a": "armature", "img": "co/d87_00"},
	{"n": "Torre della Balista", "c": 8, "x": "rocca_addon", "a": "balista", "img": "co/d87_01"},
	{"n": "Grande Ingegneria", "c": 8, "x": "rocche", "n2": 2, "img": "co/d87_02"},
	{"n": "Torre Reale", "c": 8, "x": "rocca_addon", "a": "camera", "img": "co/d87_03"},
	{"n": "Progresso Strutturale", "c": 4, "x": "rocca", "n2": 1, "img": "co/d87_04"},
	{"n": "Rocca Svettante", "c": 8, "x": "rocca", "n2": 2, "img": "co/d87_05"},
	{"n": "Rocca del Tesoro", "c": 5, "x": "rocca_oro", "img": "co/d87_06"},
	{"n": "Fabbro d'Armi", "c": 4, "x": "addon", "a": "armi", "img": "co/d87_07"},
	{"n": "Frecce Infuocate", "c": 4, "x": "respingi", "img": "co/d88_00"},
	{"n": "Tiro Caricato", "c": 2, "x": "caricato", "img": "co/d86_00"},
	{"n": "Calderoni d'Olio", "c": 3, "x": "respingi_muro", "img": "co/d85_00"},
	{"n": "Perimetro Rinforzato", "c": 7, "x": "muri", "n2": 2, "img": "co/d87_11"},
	{"n": "Patronato Imperiale", "c": 0, "x": "patronato", "img": "co/d87_12"},
	{"n": "Doppio Avanzamento", "c": 7, "x": "muro", "n2": 2, "img": "co/d87_13"},
	{"n": "Grande Costruzione", "c": 9, "x": "muro3", "img": "co/d87_14"},
	{"n": "Arte della Fortificazione", "c": 5, "x": "muro_forti", "img": "co/d87_15"},
	{"n": "Avanzamento delle Mura", "c": 4, "x": "muro", "n2": 1, "img": "co/d87_16"},
]
## Esito finale del cooperativo: soglie per 2, 3 e 4 giocatori (normale / epica).
const ESITI_COOP := [
	{"n": "Un'Era da Ricordare", "e": "Vittoria leggendaria", "s": {2: [74, 98], 3: [110, 147], 4: [148, 196]}, "d": "L'Alleanza ha annientato le armate Sarrukar: comincia una nuova età dell'oro."},
	{"n": "La Vittoria dell'Alleanza", "e": "Vittoria", "s": {2: [70, 94], 3: [105, 141], 4: [140, 188]}, "d": "Gli stendardi uniti reggono: i Sarrukar sono ricacciati oltre i confini."},
	{"n": "I Regni Spezzati", "e": "Stallo costoso", "s": {2: [66, 90], 3: [99, 135], 4: [132, 180]}, "d": "L'avanzata è fermata, ma a un prezzo terribile."},
	{"n": "Un Impero in Cenere", "e": "Sconfitta", "s": {2: [62, 86], 3: [93, 129], 4: [124, 172]}, "d": "Restano solo sacche di resistenza fra le maree Sarrukar."},
	{"n": "Schiacciati dall'Orda", "e": "Sconfitta schiacciante", "s": {2: [0, 0], 3: [0, 0], 4: [0, 0]}, "d": "La Fortezza regge, ma i Sarrukar dilagano senza freno."},
]
## Le Province del cooperativo con il gettone Punti Regno.
const PROV_PR := ["inf", "agr", "cit", "ris"]

## ------------------------------------------------------------------ Solitario: Ricompense dei Serpens e Alleati di fazione
const PREMI := {
	"visione": {"n": "Visione Profetica", "c": 2, "img": "c/d24_00", "d": "A inizio partita Prevedi il 6° e l'ultimo Evento dell'Anno."},
	"abbondanza": {"n": "Anno d'Abbondanza", "c": 2, "img": "c/d24_01", "d": "Negli Anni Produttivi ottieni entrambi i bonus in Postura di Lavoro o di Difesa."},
	"fertili": {"n": "Terre Fertili", "c": 6, "img": "c/d24_02", "d": "I primi tre livelli dell'Agricoltura richiedono solo 3 Campi di Grano."},
	"editto": {"n": "Editto Imperiale", "c": 1, "img": "c/d24_03", "d": "Nei Decreti Civili puoi scegliere entrambe le opzioni."},
	"rinforzi": {"n": "Rinforzi", "c": 4, "img": "c/d24_04", "d": "Parti con una Cavalleria dei Serpens in più in posizione 3."},
	"volume1": {"n": "Conoscenza: Volume I", "c": 3, "img": "c/d24_05", "d": "Parti con una Conoscenza di livello I a scelta."},
	"volume2": {"n": "Conoscenza: Volume II", "c": 4, "img": "c/d24_06", "d": "Parti con una Conoscenza di livello II a scelta."},
	"volume3": {"n": "Conoscenza: Volume III", "c": 5, "img": "c/d24_07", "d": "Parti con una Conoscenza di livello III a scelta."},
	"decreto": {"n": "Decreto del Sovrano", "c": 3, "img": "c/d24_08", "d": "A inizio partita Prevedi i primi 3 Eventi e riordinali come vuoi."},
	"tattiche": {"n": "Tattiche Militari", "c": 3, "img": "c/d24_09", "d": "Nei tiri di combattimento i simboli Ritira valgono 2 Marchi."},
	"tesoro": {"n": "Bonus del Tesoro", "c": 1, "img": "c/d24_10", "d": "Parti con 2 Oro in più."},
	"acciaio": {"n": "Acciaio Affilato", "c": 3, "img": "c/d24_11", "d": "Gli Spadaccini tirano un dado rosso invece che blu."},
	"materiali": {"n": "Materiali Superiori", "c": 3, "img": "c/d24_12", "d": "Carovana: +1 Marchio per ogni Materiale venduto."},
	"provviste": {"n": "Provviste Superiori", "c": 2, "img": "c/d24_13", "d": "Carovana: +1 Marchio per ogni Provvista venduta."},
	"avamposti": {"n": "Avamposti Avanzati", "c": 1, "img": "c/d24_14", "d": "Parti con 2 Fortificazioni in più, anche oltre il massimo."},
	"alleati": {"n": "Convocare Alleati", "c": 5, "img": "c/d24_15", "d": "Quando ottieni un Alleato ne ottieni un altro da qualsiasi fazione."},
	"scorte": {"n": "Scorte in Eccesso", "c": 2, "img": "c/d24_16", "d": "Parti con 1 Oro, 1 Provvista e 1 Materiale in più."},
	"campi": {"n": "Campi d'Addestramento", "c": 1, "img": "c/d24_17", "d": "Parti con 3 Determinazione in più."},
}
## Alleati di fazione (Saga): disponibili dalle fazioni già giocate.
const ALLEATI_FAZIONE := {"emberfall": ["calantha", "mallor"], "gnorvic": ["scarbrik", "polrie"], "ender": ["garrick", "berserker_al"],
	"kihleed": ["tahirah", "idris"], "lorian": ["serafina", "benedict"], "apex": ["hadrian", "balista_al"]}
## Traguardi della Saga: tre partite, la terza Epica.
const SAGA_PV := {"normale": [26, 28, 46], "difficile": [28, 30, 48], "incubo": [30, 32, 50]}
const SAGA_PV_EG := {"normale": [28, 30, 49], "difficile": [30, 32, 51], "incubo": [32, 34, 53]}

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
