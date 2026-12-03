class_name Tutorial
## Partita guidata: pagine introduttive, configurazione fissa (stesso mazzo, stessi dadi) e copione
## dei primi tre Anni. Ogni passo del copione indica la decisione attesa, la scelta consigliata
## (inizio del testo dell'opzione, ed eventualmente la carta da cui viene) e le pagine di spiegazione.

const SEME := 61

static func cfg(seme := SEME) -> Dictionary:
	return {"modo": "solitario", "variante": "base", "giocatori": [{"nome": "Tu", "fazione": "apex", "ia": false}], "epica": false, "difficolta": "normale", "seme": seme, "tutorial": true}

## Pagine introduttive, prima di cominciare.
const INTRO := [
	{"titolo": "Benvenuto in The Gilded Realms", "img": ["prov/cit_5", "prov/agr_5", "prov/inf_5"],
		"testo": ["Sei il sovrano di un piccolo regno ai piedi delle Montagne Incontaminate, sotto la protezione dell'Impero dei Serpens. In 9 Anni devi farlo crescere: costruire Edifici, reclutare Unità, migliorare le cinque Province e respingere le Invasioni dei Sarrukar.",
		"In questa partita guidata giochi il Solitario: vinci se alla fine hai almeno 28 Punti Vittoria (PV) e se intanto non lasci sfondare il Fronte di Guerra.",
		"Queste pagine spiegano i concetti. Poi, sul tavolo, la Guida ti accompagna mossa per mossa nei primi tre Anni, dicendoti cosa fare e perché."]},
	{"titolo": "Le cinque Province", "img": ["prov/agr_1", "prov/cit_1", "prov/inf_1", "prov/ris_1", "prov/mil_1"],
		"testo": ["Il cuore del Regno sono cinque Province: Agricoltura, Borgo, Influenza, Risorse ed Esercito. Ognuna parte dal livello 0 e sale fino al III (fino al V nella partita Epica). Ogni livello vale PV (Agricoltura e Borgo 3, 6, 9; le altre 2, 4, 6) e aumenta la rendita che la Provincia dà a ogni Raccolto, segnata in alto sulla carta.",
		"Per salire di livello scarti dal tuo Territorio gli Edifici richiesti: il Borgo vuole 3 Città, l'Agricoltura 4 Campi di Grano, le Risorse 2 Cave, l'Influenza 2 Manieri, l'Esercito 1 Caserma più 2 Unità (4 per il livello II, 6 per il III). Per il livello III servono anche 2 Conoscenze di quella Provincia."]},
	{"titolo": "Le Imprese", "img": ["c/d05_23", "c/d05_14", "c/d05_18", "c/d05_34"],
		"testo": ["Le carte che peschi sono le Imprese. Quasi tutte hanno due metà, una dritta e una capovolta: quando costruisci scegli quale usare e l'altra è persa.",
		"Ogni metà è un Edificio (Città, Campo di Grano, Cava, Maniero, Caserma o uno speciale con un effetto scritto) oppure un'Unità (Spadaccini, Picchieri, Cavalleria...). Il numero accanto al nome è la posizione in cui entra nella Coda di Costruzione. Le Unità mostrano anche lo scudo con la Difesa e il colore del dado che tirano in combattimento."]},
	{"titolo": "Dalla mano al Territorio", "img": ["plance/regno_striscia", "plance/regno"],
		"testo": ["Ogni Anno peschi 3 Imprese e ne costruisci 2 gratis; con la Costruzione Extra ne fai altre pagando 1 Popolazione e 2 Materiali. L'Impresa costruita entra nella Coda (le linguette 4, 3, 2, 1 sul bordo destro della plancia del Regno) alla sua posizione.",
		"Dopo la Costruzione c'è il Progresso: tutta la Coda scende di 1. Quando un'Impresa arriva a 0 esce: gli Edifici vanno nel Territorio, le Unità nell'Esercito. Puoi Accelerare: 1 Materiale dà 2 Avanzamenti agli Edifici, 1 Provvista 2 Avanzamenti alle Unità.",
		"Le Imprese che non costruisci restano nell'Entroterra, i tre spazi del paesaggio sulla striscia in alto: se alla fine delle Azioni ne hai più di 3, scarti le eccedenti."]},
	{"titolo": "Risorse e Popolazione", "img": ["plance/regno", "prov/ris_1", "prov/agr_1"],
		"testo": ["Oro: la moneta (1 Oro = 2 Argento). Materiali e Provviste: si spendono per costruire, accelerare, fortificare, sfamare. Gemme: a fine partita ogni 2 valgono 1 PV (anche 5 Oro contano come 1 Gemma). Fortificazioni: +2 Difesa ciascuna in un'Invasione, poi si consumano; il massimo dipende dall'Esercito. Determinazione: +1 Marchio a un tuo tiro di dado.",
		"La Popolazione sono 6 persone. Quando ne esaurisci una (per una Costruzione Extra, per pagare Danni...) nasce uno Stento: ogni Stento costa 1 PV e alza la Minaccia delle Invasioni. Sfamare costa 2 Provviste e recupera 1 Popolazione."]},
	{"titolo": "Un Anno, passo per passo", "img": ["t/t66", "t/t64", "t/t65", "c/d03_03"],
		"testo": ["1. Costruzione: peschi 3 Imprese, ne costruisci 2 gratis, poi il Progresso fa scendere la Coda.",
		"2. Azioni: in qualsiasi ordine e quante volte vuoi, finché hai le risorse: migliorare Province, comprare Conoscenze, fortificare, sfamare, accelerare la Coda, inviare la Carovana, comprare Materiali o Provviste.",
		"3. Postura, segreta: Lavoro su una Provincia (rendita in più), Difesa (+5 nelle Invasioni) o Attacco (Campagne, con almeno 2 Unità).",
		"4. Eventi: si scopre l'Evento dell'Anno. 5. Raccolto: ogni Provincia dà la sua rendita. Dopo l'Anno 9 viene la Cerimonia dei Serpens: tutta la Coda arriva, un ultimo giro di Azioni, poi si contano i punti."]},
	{"titolo": "Eventi e Invasioni", "img": ["c/d03_03", "c/d03_01", "c/d03_00", "c/d03_08"],
		"testo": ["Ogni Anno ha la sua carta Evento, coperta fino alla fase Eventi. L'Anno Produttivo premia la Postura; il Decreto Civile fa scegliere un vantaggio; la Minaccia Incombente resta sul tavolo e rende più pericolose tutte le Invasioni seguenti, finché non la sconfiggi in Campagna.",
		"Nell'Invasione la Minaccia è il numero dell'Anno più i dadi rossi della carta, gli Stenti, le Minacce Incombenti e le Rotte. La Difesa viene dal livello dell'Esercito e dalla Postura; poi aggiungi Fortificazioni o mandi Unità a difendere (dopo tornano in Coda). Ogni punto che manca è un Danno: 1 Oro, 1 Materiale o 1 Provvista ne coprono 1, una Popolazione 3, una Gemma 4, un'Impresa 5."]},
	{"titolo": "Il Fronte di Guerra", "img": ["plance/fronte"],
		"testo": ["Nel Solitario a ogni Anno si gira una carta del Fronte: i Sarrukar avanzano o arretrano sul tracciato numerato. Alcune carte portano un Assalto Diretto: 2 dadi rossi contro due tue Unità, e se perdi il Fronte avanza ancora.",
		"Se il Fronte supera 12 scatta l'Ultima Resistenza: se la perdi, perdi la partita. A fine partita un Fronte basso dà PV: 5 a 0, 3 fino a 3, 2 fino a 5, 1 a 6.",
		"Lo fai arretrare con i Mercenari (3 Oro), la Coscrizione (1 Popolazione) e le Campagne vinte sul Fronte. Sulla sua mensola c'è l'Entroterra del Fronte: tre Imprese che in Costruzione puoi comprare per 1 Oro."]},
	{"titolo": "Missione, Conoscenze e Consiglieri", "img": ["c/d74_03", "t/t28", "t/t26", "c/d47_00"],
		"testo": ["La Missione è il tuo obiettivo per l'Era I: alla fine dell'Anno 6, se l'hai compiuta, scegli un premio (5 Oro, oppure 2 Provviste e 2 Materiali, oppure 2 Popolazione). Sta nella terza nicchia della striscia.",
		"Le Conoscenze si comprano nelle Azioni con l'Oro: danno abilità permanenti e servono per il livello III delle Province. Puoi comprare solo quelle del livello che la Provincia ha già raggiunto.",
		"I Consiglieri arrivano nell'Anno 3 e alla fine dell'Era; il Consigliere della tua fazione migliora salendo con l'Influenza."]},
	{"titolo": "La tua partita", "img": ["c/d47_00", "c/d74_03", "c/d04_00"],
		"testo": ["Giochi Apex Pyre, guerrieri di tradizione. La tua Missione è Città Operosa: portare il Borgo al livello III. Parti con il Borgo già al livello I (3 PV), 3 Oro, 4 Materiali, 6 Popolazione e l'Artigiano dei Serpens in Coda: un jolly che vale come qualsiasi Edificio richiesto.",
		"Difficoltà Normale, 9 Anni, traguardo 28 PV. La partita è sempre la stessa: le carte e i dadi escono nello stesso ordine, così la Guida può spiegarti ogni mossa.",
		"Nei primi tre Anni la scelta consigliata è evidenziata in oro e le altre sono bloccate. Con Gioca liberamente puoi sciogliere la Guida quando vuoi; il bottone Guida in alto la nasconde e la riapre."]},
]

## Il copione dei primi tre Anni.
const COPIONE := [
	{"tipo": "unita", "scelta": "Arcieri", "titolo": "Il tuo primo soldato", "testo": [
		"Prima ancora dell'Anno 1 il tuo Capitano, Leon Pyre (la carta nella prima nicchia della striscia), porta un'Unità nell'Esercito. Le Unità difendono il Regno nelle Invasioni e, in Postura di Attacco, conducono Campagne. Contano per il livello dell'Esercito e a fine partita ogni 2 Unità valgono 1 PV.",
		"Arcieri: in un'Invasione danno 1 Difesa più un dado verde (+1 per ogni Marchio). Saccheggiatori: quando vanno in Campagna danno 1 Materiale in più al Raccolto. Nei primi Anni penserai a difenderti: scegli gli Arcieri. Passa il mouse sulle scelte per vedere le carte."]},
	{"tipo": "bozza_solo", "scelta": "Montanari / Spadaccini", "titolo": "Scelta iniziale: 6 Imprese", "testo": [
		"Nel Solitario il primo Anno peschi 6 Imprese invece di 3, ma ne tieni solo 3. Le altre vanno, una alla volta, nell'Entroterra del Fronte: restano scoperte sulla plancia del Fronte e in Costruzione puoi ricomprarle per 1 Oro l'una. Il titolo dice quante ne devi ancora lasciare.",
		"Ogni carta ha due metà: Città / Picchieri vuol dire che la costruirai come Città oppure come Picchieri. Guarda la Missione: Città Operosa, Borgo al livello III. Il Borgo sale scartando 3 Città dal Territorio: le carte con una Città sono le più preziose.",
		"Lascia al Fronte Montanari / Spadaccini: è una carta di sole Unità e per ora ne basta una."]},
	{"tipo": "bozza_solo", "scelta": "Campo di Grano / Picchieri", "titolo": "Ancora 2 da lasciare", "testo": [
		"Lascia anche Campo di Grano / Picchieri. Il Campo di Grano serve all'Agricoltura, che ne vuole 4 per salire: è un progetto lungo, conviene concentrarsi prima sul Borgo."]},
	{"tipo": "bozza_solo", "scelta": "Cava / Maniero", "titolo": "L'ultima", "testo": [
		"Hai due Cava / Maniero uguali: lasciane una. Terrai Città / Picchieri e Campo di Grano / Città, cioè due Città, più una Cava / Maniero di riserva per le Risorse o l'Influenza.",
		"L'Entroterra del Fronte ora contiene 3 carte: tra le scelte di Costruzione le vedrai come Dal Fronte: compra."]},
	{"tipo": "costruisci", "scelta": "Costruisci: Città", "carta": "Città / Picchieri", "titolo": "Anno 1 - Costruzione", "testo": [
		"Ogni Anno costruisci 2 Imprese gratis (il titolo lo ricorda: gratis 2). Costruire significa mettere la carta in Coda, sotto le linguette del bordo destro della plancia del Regno, alla posizione scritta accanto al nome: la Città entra in posizione 3.",
		"A ogni Progresso scende di una casella; quando arriva a 0 entra nel Territorio, davanti alle Province, dove la potrai scartare per migliorare il Borgo.",
		"Costruisci la Città di Città / Picchieri. La metà Picchieri è persa: una carta si costruisce sempre da un lato solo."]},
	{"tipo": "costruisci", "scelta": "Costruisci: Città", "carta": "Campo di Grano / Città", "titolo": "La seconda Città", "testo": [
		"Ora costruisci la Città di Campo di Grano / Città. Con due Città in Coda sei a due terzi del Borgo II: la terza Città sarà l'Artigiano dei Serpens, il jolly che hai in Coda dall'inizio."]},
	{"tipo": "costruisci", "scelta": "Fine della Costruzione", "titolo": "Basta costruire", "testo": [
		"Le costruzioni gratis sono finite. Una Costruzione Extra costerebbe 1 Popolazione e 2 Materiali: la Popolazione esaurita crea Stenti, che costano PV e alzano la Minaccia. Non conviene per una Cava.",
		"Le altre scelte: Compra 1 Materiale o 1 Provvista per 2 Oro; Dal Fronte compra un'Impresa per 1 Oro; gli Esploratori, una volta per Anno, cambiano una carta dell'Entroterra del Fronte.",
		"Scegli Fine della Costruzione. Subito dopo c'è il Progresso: l'Artigiano scende da 4 a 3, le due Città da 3 a 2."]},
	{"tipo": "azioni", "scelta": "Fortifica", "titolo": "Anno 1 - Azioni", "testo": [
		"Nella fase Azioni fai quello che vuoi, quante volte vuoi, finché hai le risorse; poi premi Fine delle Azioni. Il Progresso ha portato le Città in posizione 2 e l'Artigiano in 3.",
		"Il prossimo Anno potrebbe arrivare un'Invasione e il tuo Esercito è al livello 0: Difesa 0. La difesa più semplice è la Fortificazione: 1 Materiale diventa 1 Fortificazione, che in un'Invasione vale +2 Difesa. Con l'Esercito a 0 puoi averne al massimo 2 (le vedi come cubetti sulla carta Esercito). Fortifica una volta."]},
	{"tipo": "azioni", "scelta": "Accelera gli Edifici", "titolo": "Accelerare la Coda", "testo": [
		"Hai ancora 3 Materiali. Accelera gli Edifici: con 1 Materiale ottieni 2 Avanzamenti da dare agli Edifici in Coda. Usandoli tutti su una Città la porti da 2 a 0: entra nel Territorio già quest'Anno invece di aspettare due Progressi."]},
	{"tipo": "accelera", "scelta": "Città: da posizione 2", "titolo": "Primo Avanzamento", "testo": [
		"Scegli la Città: da posizione 2 a 1."]},
	{"tipo": "accelera", "scelta": "Città: da posizione 1", "titolo": "Nel Territorio", "testo": [
		"E ancora la stessa Città, da 1 a 0: esce dalla Coda ed entra nel Territorio, davanti alle Province."]},
	{"tipo": "azioni", "scelta": "Accelera gli Edifici", "titolo": "Ancora una volta", "testo": [
		"Ripeti con l'altra Città: Accelera gli Edifici. Ti resterà 1 Materiale."]},
	{"tipo": "accelera", "scelta": "Città: da posizione 2", "titolo": "Seconda Città", "testo": [
		"Città: da posizione 2 a 1."]},
	{"tipo": "accelera", "scelta": "Città: da posizione 1", "titolo": "Due Città pronte", "testo": [
		"Città: da posizione 1 a 0. Ora hai 2 Città nel Territorio: quando arriverà l'Artigiano potrai migliorare il Borgo."]},
	{"tipo": "azioni", "scelta": "Fine delle Azioni", "titolo": "Fine delle Azioni", "testo": [
		"Le altre scelte, per sapere che ci sono. Le Conoscenze (Comprare Merci, Parata della Vittoria) costano Oro: le comprerai più avanti. Mercenari (3 Oro) e Coscrizione (1 Popolazione) fanno arretrare il Fronte: tienili per quando sarà vicino a 12.",
		"La Carovana manda in viaggio 4 fra Provviste e Materiali: torna l'Anno dopo, rende Argento con un tiro di dadi e ti fa scegliere una Rotta Commerciale, che dà un premio a ogni Carovana completata.",
		"Termina le Azioni. La Cava / Maniero che non hai costruito passa dalla mano all'Entroterra (3 posti), il paesaggio sulla striscia: potrai costruirla un altro Anno."]},
	{"tipo": "postura", "scelta": "Lavoro su Risorse", "titolo": "La Postura", "testo": [
		"Ultima decisione dell'Anno, segreta: la Postura. Lavoro su una Provincia aggiunge una rendita al Raccolto: Agricoltura 1 Provvista, Borgo 1 Oro e un'Impresa pescata, Risorse 1 Materiale e 1 Argento. Difesa vale +5 nelle Invasioni. Attacco apre le Campagne, ma serve avere almeno 2 Unità.",
		"L'Evento di quest'Anno è ancora coperto. A te servono Materiali per accelerare e fortificare: scegli Lavoro su Risorse.",
		"Poi seguiranno da soli l'Evento, la carta del Fronte e il Raccolto: puoi leggerli nel diario in basso, o tutti con il bottone Diario."]},
	{"tipo": "costruisci", "scelta": "Costruisci: Spadaccini", "titolo": "Anno 2 - Cosa è successo", "testo": [
		"L'Evento era un Anno Produttivo: in Postura di Lavoro hai ricevuto 1 Gemma e 2 Oro (in Difesa avresti Previsto l'Evento seguente). La carta del Fronte, I Sarrukar Avanzano!, lo ha spinto da 1 a 2; il suo Assalto Diretto è ignorato nei primi due Anni a difficoltà Normale. Al Raccolto il Borgo I ha reso 1 Oro e il Lavoro su Risorse 1 Materiale e 1 Argento.",
		"Ora hai 6 Oro e 1 Argento, 2 Materiali, 1 Gemma, 1 Fortificazione. Hai pescato Spadaccini / Campo di Grano, Cava / Caserma e Accademia di Guerra / Campo di Grano; nell'Entroterra c'è Cava / Maniero. Nessuna Città: non importa, la terza sarà l'Artigiano.",
		"Pensa all'Esercito. Il livello I chiede 1 Caserma nel Territorio e almeno 2 Unità, e dà 3 Difesa fissa, 2 PV, 1 Argento a ogni Raccolto e un massimo di 3 Fortificazioni. Hai gli Arcieri: costruisci gli Spadaccini (Unità, posizione 3, Difesa 1, dado blu)."]},
	{"tipo": "costruisci", "scelta": "Costruisci: Caserma", "titolo": "La Caserma", "testo": [
		"Ora la Caserma di Cava / Caserma, in posizione 4. Quando Spadaccini e Caserma saranno arrivati potrai migliorare l'Esercito."]},
	{"tipo": "costruisci", "scelta": "Fine della Costruzione", "titolo": "Progresso", "testo": [
		"Fine della Costruzione. Col Progresso l'Artigiano scende in posizione 2, gli Spadaccini in 2, la Caserma in 3."]},
	{"tipo": "azioni", "scelta": "Accelera gli Edifici", "titolo": "Anno 2 - Azioni", "testo": [
		"Porta l'Artigiano dei Serpens nel Territorio: Accelera gli Edifici (1 Materiale) e dai entrambi gli Avanzamenti all'Artigiano. Gli Spadaccini sono un'Unità: per loro servirebbe una Provvista."]},
	{"tipo": "accelera", "scelta": "Artigiano dei Serpens", "titolo": "L'Artigiano", "testo": [
		"Artigiano dei Serpens: da posizione 2 a 1."]},
	{"tipo": "accelera", "scelta": "Artigiano dei Serpens", "titolo": "Il jolly è arrivato", "testo": [
		"Artigiano dei Serpens: da posizione 1 a 0. Ora nel Territorio ci sono 2 Città e l'Artigiano."]},
	{"tipo": "azioni", "scelta": "Migliora Borgo", "titolo": "Borgo al livello II", "testo": [
		"È comparsa la scelta Migliora Borgo al livello II: scarti 2 Città e l'Artigiano, che vale come terza Città. Il Borgo II vale 6 PV invece di 3 e al Raccolto rende 1 Oro e 1 Materiale.",
		"Gli Edifici scartati se ne vanno: è il prezzo del miglioramento. Si può migliorare una Provincia anche durante la Costruzione, appena hai gli Edifici richiesti nel Territorio."]},
	{"tipo": "azioni", "scelta": "Fortifica", "titolo": "La seconda Fortificazione", "testo": [
		"Con l'ultimo Materiale Fortifica: avrai 2 Fortificazioni, il massimo con l'Esercito a 0."]},
	{"tipo": "azioni", "scelta": "Conoscenza: Comprare Merci", "titolo": "La prima Conoscenza", "testo": [
		"Le Conoscenze sono tessere a forma di libro: il colore indica la Provincia, il numero romano il livello. Puoi comprare solo quelle di un livello che la Provincia ha già raggiunto. Per il Borgo III, oltre a 3 Città, servono 2 Conoscenze del Borgo.",
		"Comprare Merci (2 Oro) è una Conoscenza del Borgo di livello I: da ora 1 Materiale o 1 Provvista costano 1 Oro e 1 Argento invece di 2 Oro. Comprala: la tessera va davanti alla carta del Borgo."]},
	{"tipo": "azioni", "scelta": "Fine delle Azioni", "titolo": "Basta per quest'Anno", "testo": [
		"Fine delle Azioni. Accademia di Guerra / Campo di Grano va nell'Entroterra accanto a Cava / Maniero: 2 posti occupati su 3."]},
	{"tipo": "postura", "scelta": "Lavoro su Borgo", "titolo": "Postura dell'Anno 2", "testo": [
		"Hai 2 Fortificazioni (+4 Difesa) e gli Arcieri: all'inizio della partita un'Invasione si regge anche senza Postura di Difesa.",
		"Scegli Lavoro su Borgo: al Raccolto 1 Oro in più e un'Impresa pescata, che può portarti le Città per il Borgo III."]},
	{"tipo": "difesa", "scelta": "Usa 1 Fortificazione", "titolo": "Invasione Minore", "testo": [
		"L'Evento è un'Invasione Minore: nessun dado rosso, quindi la Minaccia è il numero dell'Anno, 2, più Stenti, Minacce Incombenti e Rotte, che tu non hai. La tua Difesa è 0: Esercito al livello 0 e Postura di Lavoro.",
		"Ogni punto che manca sarebbe un Danno. Puoi aggiungere Fortificazioni (+2 ciascuna, poi consumate) o mandare a difendere un'Unità: gli Arcieri darebbero +1 e un dado verde, ma poi tornerebbero in Coda in posizione 2.",
		"Usa 1 Fortificazione: 2 contro 2, nessun Danno."]},
	{"tipo": "costruisci", "scelta": "Costruisci: Città", "carta": "Campo di Grano / Città", "titolo": "Anno 3 - Cosa è successo", "testo": [
		"Invasione respinta senza Danni. La carta del Fronte, di nuovo I Sarrukar Avanzano!, lo ha portato a 3. Al Raccolto il Borgo II e il Lavoro su Borgo hanno reso 2 Oro e 1 Materiale, più un'Impresa pescata.",
		"Hai 6 Oro e 1 Argento, 1 Materiale, 1 Fortificazione. In mano: Cavalleria / Città, Spadaccini / Picchieri, Signore dei Mercenari / Città e Campo di Grano / Città. Tre carte con una Città! Il Borgo III chiede 3 Città nel Territorio e 2 Conoscenze del Borgo: ne hai una.",
		"Costruisci la Città di Campo di Grano / Città."]},
	{"tipo": "costruisci", "scelta": "Costruisci: Città", "carta": "Signore dei Mercenari / Città", "titolo": "Un'altra Città", "testo": [
		"Poi la Città di Signore dei Mercenari / Città. La terza, da Cavalleria / Città, la costruirai il prossimo Anno: l'Entroterra la conserva."]},
	{"tipo": "costruisci", "scelta": "Fine della Costruzione", "titolo": "Progresso", "testo": [
		"Fine della Costruzione. Col Progresso gli Spadaccini scendono in posizione 1, la Caserma in 2, le due Città in 2."]},
	{"tipo": "azioni", "scelta": "Fortifica", "titolo": "Anno 3 - Azioni", "testo": [
		"Ricostituisci le difese: Fortifica con l'unico Materiale e torni a 2 Fortificazioni."]},
	{"tipo": "azioni", "scelta": "Conoscenza: Parata della Vittoria", "titolo": "Seconda Conoscenza del Borgo", "testo": [
		"Parata della Vittoria (3 Oro): dopo un'Invasione respinta senza Danni recuperi 1 Popolazione. È la seconda Conoscenza del Borgo che ti serve per il livello III."]},
	{"tipo": "azioni", "scelta": "Compra 1 Provvista", "titolo": "Una Provvista", "testo": [
		"Gli Spadaccini sono in posizione 1. Le Unità si accelerano con le Provviste e tu non ne hai: comprane una. Grazie a Comprare Merci costa 1 Oro e 1 Argento."]},
	{"tipo": "azioni", "scelta": "Accelera le Unità", "titolo": "Spadaccini nell'Esercito", "testo": [
		"Accelera le Unità: 1 Provvista, 2 Avanzamenti. Gli Spadaccini passano da 1 a 0 ed entrano subito nell'Esercito, nella colonna della plancia del Regno; il secondo Avanzamento va perso perché non ci sono altre Unità in Coda. Ora le Unità sono 2."]},
	{"tipo": "azioni", "scelta": "Fine delle Azioni", "titolo": "Fine delle Azioni", "testo": [
		"Fine delle Azioni. Tieni i 2 Oro che restano: valgono anche a fine partita, perché ogni 5 Oro contano come una Gemma."]},
	{"tipo": "entroterra", "scelta": "Scarta Spadaccini / Picchieri", "titolo": "Entroterra pieno", "testo": [
		"Le due carte che non hai costruito, Cavalleria / Città e Spadaccini / Picchieri, passano nell'Entroterra: ora sono 4, ma i posti sono 3 e devi scartarne una.",
		"Tieni Cavalleria / Città (la tua terza Città), Cava / Maniero e Accademia di Guerra / Campo di Grano. Scarta Spadaccini / Picchieri."]},
	{"tipo": "postura", "scelta": "Difesa", "titolo": "Prudenza", "testo": [
		"Fra gli Eventi dell'Era I ci sono Invasioni con 2 dadi rossi: nell'Anno 3 la Minaccia può arrivare a 11. Tu hai Difesa 0 e 2 Fortificazioni (+4). In Postura di Difesa avresti +5 e un'Invasione normale sarebbe quasi certamente respinta.",
		"Scegli Difesa: per un Anno rinunci alla rendita del Lavoro per stare tranquillo. Ora che hai 2 Unità compare anche Attacco: le Campagne colpiscono le Minacce Incombenti o il Fronte."]},
	{"tipo": "consigliere", "scelta": "Hadrian", "titolo": "Avanzamento del Regno", "testo": [
		"Nella fase Eventi dell'Anno 3 il Regno avanza: scegli un Consigliere della tua fazione. Hadrian dà subito 5 Fortificazioni, anche oltre il massimo; Abigail fa Prevedere gli Eventi; Ceria aiuta Popolazione e Unità; Reiner trasforma 2 Unità in 4 Campi di Grano per un miglioramento; Velor Ulric è il Comandante.",
		"Prendi Hadrian: con 7 Fortificazioni affronterai le prossime Invasioni con calma. Andrà nella seconda nicchia della striscia."]},
	{"tipo": "consigliere", "scelta": "Kaelarian", "titolo": "L'Alleato", "testo": [
		"Nel Solitario scegli anche un Alleato fra le altre fazioni dell'Impero; gli Alleati stanno nelle nicchie con il calice della plancia del Fronte.",
		"Kaelarian: 2 Fortificazioni subito e, dopo ogni Invasione respinta senza Danni, il Fronte arretra di 2. Con tante Fortificazioni è l'abbinamento perfetto."]},
	{"tipo": "difesa", "scelta": "Usa 1 Fortificazione", "titolo": "Invasione", "testo": [
		"L'Evento è un'Invasione: i Sarrukar hanno tirato 2 dadi rossi, 6 Marchi (li vedi in basso a destra). Minaccia: 3 (l'Anno) più 6, cioè 9. Difesa: 5, tutta dalla Postura di Difesa, perché l'Esercito è ancora a 0.",
		"Mancano 4 punti: usa una Fortificazione (+2)..."]},
	{"tipo": "difesa", "scelta": "Usa 1 Fortificazione", "titolo": "Respinta", "testo": [
		"...e un'altra: 9 contro 9, il pareggio basta. Invasione respinta senza Danni: Kaelarian farà arretrare il Fronte di 2, e la Parata della Vittoria ti farebbe recuperare una Popolazione se ne avessi esaurite."]},
]

## Dopo il copione: la Guida lascia le mani libere.
const CONGEDO := {"titolo": "Ora tocca a te", "testo": [
	"Com'è finito l'Anno 3: Kaelarian ha fatto arretrare il Fronte da 3 a 1, poi una nuova carta lo ha riportato a 2. Al Raccolto hai ottenuto 1 Oro e 1 Materiale. Hai 10 PV, 7 Fortificazioni, 3 Oro e 1 Gemma.",
	"Da qui la Guida non blocca più nulla: la scelta che farebbe l'IA resta evidenziata in oro, ma decidi tu. La prima volta che incontri un tipo di decisione nuovo compare una spiegazione; il bottone Guida in alto la riapre.",
	"Per l'Anno 4: costruisci una Città (da Campo di Grano / Città o da Cavalleria / Città) e accelera le Città in Coda con i Materiali. Con 3 Città nel Territorio e le 2 Conoscenze del Borgo sali al Borgo III e compi la Missione prima della fine dell'Era. Poi l'Esercito: le Unità ci sono, manca la Caserma che è in Coda."]}

## Spiegazioni per tipo di decisione, quando si gioca liberamente.
const AIUTI := {
	"costruisci": ["Costruzione: 2 Imprese gratis dalla mano o dall'Entroterra, poi Costruzioni Extra a 1 Popolazione e 2 Materiali. Guarda la posizione: più è bassa, prima arriva. Prima di costruire chiediti quale Provincia vuoi migliorare e quali Edifici le servono."],
	"azioni": ["Azioni: migliora le Province quando hai gli Edifici, compra le Conoscenze che servono al livello III, tieni qualche Fortificazione, sfama la Popolazione esaurita, accelera la Coda. Nel Solitario Mercenari e Coscrizione fanno arretrare il Fronte."],
	"postura": ["Postura: Lavoro se vuoi crescere, Difesa se temi un'Invasione (guarda la Minaccia nota indicata qui sopra), Attacco se hai almeno 2 Unità e vuoi colpire una Minaccia Incombente o il Fronte."],
	"difesa": ["Invasione: aggiungi Difesa finché pareggi la Minaccia. Le Fortificazioni si consumano; le Unità tornano in Coda in posizione 2 e mancheranno all'Esercito per un po'. A volte conviene accettare 1 o 2 Danni e pagarli con risorse."],
	"danni": ["Danni: 1 Oro, 1 Materiale o 1 Provvista coprono 1 Danno; una Popolazione 3 (ma crea uno Stento); una Gemma 4; un'Impresa dal Territorio, dalla Coda o dall'Esercito 5. Paga con ciò che ti serve meno."],
	"campagne": ["Campagne: scegli un bersaglio e poi le 2 Unità che tirano i dadi. La Minaccia Incombente si attacca con la Conoscenza Armi d'Assedio: Vittoria la toglie e dà il premio. Sul Fronte serve 5 o più per farlo arretrare."],
	"scegli_unita": ["Scegli le Unità che tirano: ognuna tira il suo dado (blu, verde, rosso...). Le migliori sceglie in automatico i dadi più forti."],
	"tiro": ["Prima di tirare puoi spendere Determinazione: ogni punto aggiunge 1 Marchio al risultato."],
	"consigliere": ["Consiglieri e Alleati danno effetti permanenti o un aiuto immediato: leggi la carta (passa il mouse sulla scelta) e prendi quello che serve al tuo piano."],
	"premio": ["Premio della Missione: scegli ciò che ti manca di più. Recuperare Popolazione elimina Stenti, che valgono -1 PV ciascuno."],
	"entroterra": ["Entroterra pieno: scarta l'Impresa che ti serve meno, tenendo quelle con gli Edifici per la prossima Provincia da migliorare."],
	"accelera": ["Distribuisci gli Avanzamenti: portare un'Impresa fino a 0 la fa arrivare subito. Conviene concentrarli su ciò che ti serve per un miglioramento."],
	"decreto": ["Decreto Civile: scegli una delle due opzioni, ognuna costa 1 Popolazione. Pensa a cosa ti manca: Oro, Materiali o carte."],
	"carovana": ["La Carovana è tornata: tira i dadi per l'Argento, poi scegli una Rotta Commerciale."],
	"rotta": ["Rotta Commerciale: ogni Carovana completata ti darà il suo premio, ma alcune Rotte alzano la Minaccia delle Invasioni. Prevedi e Fortificazione non hanno Minaccia."],
	"pirro": ["Vittoria di Pirro: puoi togliere una Minaccia Incombente dal tavolo, senza premio. Di solito conviene, perché abbassa la Minaccia di ogni Invasione futura."],
	"bottino": ["Bottino: scegli la ricompensa della Campagna vinta."],
	"scarta_carte": ["Scegli le Imprese da scartare: tieni quelle con gli Edifici che ti servono."],
	"conoscenza_gratis": ["Una Conoscenza gratis: prendi quella che serve per il livello III della Provincia che stai costruendo, o una che ti dà un'abilità utile subito."],
	"festa": ["Festa dei Serpens: ogni Popolazione esaurita vale 1 Gemma e 1 Oro, ma ricorda che ogni Stento costa 1 PV e alza la Minaccia."],
	"unita": ["Scegli l'Unità che entra subito nell'Esercito."],
	"therosid": ["Therosid: nell'Assalto puoi tirare 2 dadi blu invece di usare le tue Unità."],
}

static func passo(n: int) -> Dictionary:
	return COPIONE[n] if n >= 0 and n < COPIONE.size() else {}

static func indice(p: Dictionary, m) -> int:
	## L'opzione della decisione corrente che corrisponde al passo, oppure -1.
	var at = m.S["attesa"]
	if at == null or p.is_empty() or at["tipo"] != p["tipo"]:
		return -1
	var s: String = p.get("scelta", "")
	for i in at["op"].size():
		var o: Dictionary = at["op"][i]
		if not str(o["t"]).begins_with(s):
			continue
		if p.has("carta"):
			var a: Dictionary = o["a"]
			if not a.has("da") or m._nome_carta(m.S["G"][at["g"]][a["da"]][a["i"]]) != p["carta"]:
				continue
		return i
	return -1

static func passo_copione(n: int, m) -> Dictionary:
	## Usato dal giro di prova: il passo con l'indice dell'opzione da scegliere.
	var p := passo(n).duplicate()
	if p.is_empty():
		return {}
	p["indice"] = indice(p, m)
	return p
