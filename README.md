# The Gilded Realms

Versione digitale non ufficiale di *The Gilded Realms* (Sandtime), in Godot 4.7, costruita dal materiale dei moduli Tabletop Simulator.

- **Solitario** con il Fronte di Guerra, tre difficoltà, partita normale (9 Anni) o Epica (12).
- **Stesso schermo** per 2-4 Regni, con giocatori umani e IA che giocano come persone (stesse scelte, stesse informazioni).
- **Tavolo sulla TV con i telefoni**: la TV mostra il tavolo dall'alto, ogni giocatore entra con il QR code e decide dal telefono (niente mappa, solo le sue carte e le scelte).
- **Partita online**: chi ospita apre la stanza, gli altri entrano con il codice di 4 lettere. Lo stato passa da Firebase (`gildedrealms/rooms`).
- Tavolo **3D** con pedine estruse dalle sagome originali, monete, materiali, provviste e gemme; pan, zoom e rotazione anche con le dita.
- Salvataggio automatico nel browser.

## Cartelle

- `scripts/dati.gd`: Imprese, Province, Conoscenze, Eventi dell'Anno, fazioni, Missioni, solitario.
- `scripts/motore.gd`: le regole. Lo stato è un dizionario che si salva in JSON; ogni decisione è una lista di opzioni.
- `scripts/ia.gd`: il giocatore artificiale.
- `scripts/main.gd`, `scripts/tavolo.gd`, `scripts/ui.gd`: interfaccia e tavolo 3D.
- `web/`: pagina di avvio, ponte con Firebase e pagina dei telefoni.
- `tests/sim.gd`: partite automatiche; `tests/foto.gd`: fotografie dell'interfaccia.
- `tools/estrai_asset.py`, `tools/sagome.py`: ritaglio delle immagini e dei contorni dal modulo; `tools/controlla_glifi.py`: caratteri dei font.

## Pubblicazione

Non parte a ogni modifica: Actions, *Pubblica*, *Run workflow*, oppure un commit con `[pubblica]` nel messaggio.

## Semplificazioni di questa prima versione

- Le fasi che al tavolo sono simultanee si giocano a turno, in ordine di Rango.
- Le Unità di una Campagna sono scelte in automatico (quelle con i dadi migliori); chi difende non spende Determinazione.
- La Negoziazione fra giocatori non c'è.
- Solitario: i Punti Prosperità diventano Oro (le Ricompense dei Serpens, la Saga e gli Alleati di fazione non ci sono ancora).
- Non ancora attivi: Reiner (Apex Pyre), l'effetto dei Montanari, la scelta fra due carte di Kassim Hassan.

## Da verificare sul materiale

- La dote iniziale di alcune Missioni (le monete sono state contate dalle icone del modulo).
- La faccia con il simbolo dell'editore sui dadi blu e rosso (contata 3 e 4 Marchi).
- I Punti Vittoria del Fronte di Guerra per posizione.

## Da fare

- Carte e tessere con il testo italiano dentro la grafica originale (ora le immagini sono inglesi; nomi, scelte e spiegazioni sono in italiano).
- Cooperativo *Allied Stronghold* e variante *Emerald Glades* (il materiale è negli altri due moduli).
- Miniature rifinite in Blender, tutorial guidato, replay finale.
