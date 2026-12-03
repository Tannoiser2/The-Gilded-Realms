// Il telefono del giocatore: entra nella stanza con il QR code, vede le sue Imprese e decide da qui.
// Il tavolo resta sullo schermo grande (TV, iPad o computer).
import { creaRete, RADICE, unisci } from './rete.js';

const q = new URLSearchParams(location.search);
const app = document.getElementById('app');
const FAZIONI = [['apex', 'Apex Pyre'], ['emberfall', 'Emberfall'], ['gnorvic', 'Clan Gnorvic'], ['kihleed', 'Gilda Kihleed'], ['ender', 'Clan Ender'], ['lorian', 'Casa Lorian']];

let rete = null;
let uid = '';
let codice = (q.get('s') || '').toUpperCase().slice(0, 4);
let nome = '';
try { nome = localStorage.getItem('tgr_nome') || ''; } catch (e) { /* ok */ }
let stato = null;      // ultimo stato arrivato dal tavolo
let dentro = false;
let fazione = '';
let inviata = -1;      // numero dello stato a cui ho già risposto
let errore = '';
let grande = '';

function el(tag, attr, figli) {
  const e = document.createElement(tag);
  for (const [k, v] of Object.entries(attr || {})) {
    if (k === 'testo') e.textContent = v;
    else if (k === 'tocca') e.addEventListener('click', v);
    else if (k === 'classe') e.className = v;
    else e.setAttribute(k, v);
  }
  for (const f of figli || []) if (f) e.appendChild(f);
  return e;
}

const percorso = (p) => 'img/' + p + '.webp';

async function entra() {
  errore = '';
  try {
    if (!rete) { rete = creaRete(); uid = await rete.init(); }
    const h = await rete.get(`${RADICE}/${codice}/host`);
    if (!h) { errore = 'La stanza ' + codice + ' non esiste. Controlla il codice sulla TV.'; disegna(); return; }
    try { localStorage.setItem('tgr_nome', nome); } catch (e) { /* ok */ }
    await rete.set(`${RADICE}/${codice}/seats/${uid}`, { uid, name: nome.slice(0, 16) || 'Giocatore' });
    dentro = true;
    rete.on(`${RADICE}/${codice}/game`, (v) => {
      const j = unisci(v);
      if (!j) return;
      try { stato = JSON.parse(j); } catch (e) { return; }
      disegna();
    });
  } catch (e) {
    errore = 'Non riesco a collegarmi: ' + (e?.message || e);
  }
  disegna();
}

function manda(k, v) {
  return rete.push(`${RADICE}/${codice}/acts`, { s: uid, k, v: JSON.stringify(v) });
}

function decidi(i) {
  if (!stato || inviata === stato.n) return;
  inviata = stato.n;
  manda('a', { n: stato.n, i });
  disegna();
}

function immagine(p, classe, tocca) {
  return el('img', { src: percorso(p), classe: classe || '', loading: 'lazy', tocca: tocca || (() => { grande = p; disegna(); }) });
}

function disegna() {
  app.innerHTML = '';
  if (grande) {
    app.appendChild(el('div', { id: 'grande', tocca: () => { grande = ''; disegna(); } }, [el('img', { src: percorso(grande) })]));
  }
  app.appendChild(el('h1', { testo: 'The Gilded Realms' }));
  if (!dentro) { paginaIngresso(); return; }
  if (!stato) { paginaAttesa(); return; }
  paginaGioco();
}

function paginaIngresso() {
  app.appendChild(el('div', { classe: 'sotto', testo: 'Il tuo Regno sul telefono' }));
  const box = el('div', { classe: 'box' });
  box.appendChild(el('div', { classe: 'titolo', testo: 'Entra nella stanza' }));
  const ic = el('input', { placeholder: 'Codice di 4 lettere', maxlength: '4', value: codice, autocapitalize: 'characters' });
  ic.addEventListener('input', () => { codice = ic.value.toUpperCase(); });
  const inn = el('input', { placeholder: 'Il tuo nome', maxlength: '16', value: nome });
  inn.addEventListener('input', () => { nome = inn.value; });
  box.appendChild(ic);
  box.appendChild(inn);
  box.appendChild(el('button', { testo: 'Entra', tocca: () => { if (codice.length === 4 && nome.trim()) entra(); else { errore = 'Scrivi il codice della stanza e il tuo nome.'; disegna(); } } }));
  if (errore) box.appendChild(el('div', { classe: 'errore', testo: errore }));
  app.appendChild(box);
}

function paginaAttesa() {
  app.appendChild(el('div', { classe: 'sotto', testo: 'Stanza ' + codice + ' - ' + nome }));
  const box = el('div', { classe: 'box' });
  box.appendChild(el('div', { classe: 'titolo', testo: 'Scegli la tua fazione' }));
  box.appendChild(el('div', { classe: 'piccolo', testo: 'Se non scegli, ne riceverai una libera. La partita comincia dalla TV.' }));
  for (const [id, n] of FAZIONI) {
    box.appendChild(el('button', { classe: fazione === id ? '' : 'chiaro', testo: n, tocca: () => { fazione = id; manda('fazione', { id }); disegna(); } }));
  }
  app.appendChild(box);
}

function risorsa(n, v) {
  return el('div', { classe: 'ris' }, [el('b', { testo: String(v) }), document.createTextNode(n)]);
}

function paginaGioco() {
  const d = stato;
  const mia = d.mani ? d.mani[uid] : null;
  if (!mia) {
    app.appendChild(el('div', { classe: 'box', testo: 'La partita è già cominciata senza questo telefono. Guarda la TV.' }));
    return;
  }
  const io = d.G[mia.posto];
  app.appendChild(el('div', { classe: 'sotto', testo: `${io.nome} - ${io.fazione} - Anno ${d.round} di ${d.ultimo} - ${d.fase}` }));
  const r = el('div', { classe: 'riga' }, [risorsa('PV', io.pv), risorsa('Materiali', io.mat), risorsa('Provviste', io.cibo), risorsa('Gemme', io.gemme),
    risorsa('Popolazione', io.pop), risorsa('Unità', io.unita), risorsa('Forti', io.forti), risorsa('Determ.', io.det)]);
  app.appendChild(el('div', { classe: 'box' }, [el('div', { classe: 'titolo', testo: io.oro }), r,
    el('div', { classe: 'piccolo', testo: mia.prov.join('   ') }),
    el('div', { classe: 'piccolo', testo: `Minaccia nota ${mia.minaccia} - Difesa di base ${mia.difesa}` })]));
  // la decisione
  const att = d.att;
  const box = el('div', { classe: 'box' });
  if (!att) {
    box.appendChild(el('div', { testo: 'Un momento...' }));
  } else if (att.tipo === 'fine') {
    box.appendChild(el('div', { classe: 'titolo', testo: 'Fine della partita' }));
    att.classifica.forEach((c, i) => box.appendChild(el('div', { testo: `${i + 1}. ${c.nome} - ${c.pv} Punti Vittoria` })));
  } else if (att.tipo === 'aspetta' || att.uid !== uid) {
    box.appendChild(el('div', { testo: 'Tocca a ' + (att.chi || 'un altro giocatore') + '. Guarda il tavolo.' }));
  } else if (inviata === d.n) {
    box.appendChild(el('div', { testo: 'Scelta inviata...' }));
  } else {
    box.className = 'box mio';
    box.appendChild(el('div', { classe: 'titolo', testo: att.titolo }));
    att.op.forEach((o, i) => {
      const b = el('button', { testo: o.t, tocca: () => decidi(i) });
      box.appendChild(o.img ? el('div', { classe: 'op' }, [immagine(o.img), b]) : b);
    });
  }
  app.appendChild(box);
  if (mia.carte.length) {
    app.appendChild(el('h2', { testo: 'Le tue Imprese' }));
    const f = el('div', { classe: 'carte' });
    mia.carte.forEach((c) => f.appendChild(immagine(c.img)));
    app.appendChild(f);
  }
  if (mia.previsti.length) {
    app.appendChild(el('h2', { testo: 'Eventi che hai Previsto' }));
    const f = el('div', { classe: 'carte' });
    mia.previsti.forEach((c) => f.appendChild(el('div', {}, [immagine(c.img), el('div', { classe: 'piccolo', testo: 'Anno ' + c.anno })])));
    app.appendChild(f);
  }
  app.appendChild(el('h2', { testo: 'Regni' }));
  d.G.forEach((g) => app.appendChild(el('div', { classe: 'piccolo', testo: `${g.nome}: ${g.pv} PV, ${g.oro}, Unità ${g.unita}, Popolazione ${g.pop}` })));
  app.appendChild(el('h2', { testo: 'Diario' }));
  (d.log || []).forEach((t) => app.appendChild(el('div', { classe: 'piccolo', testo: t })));
}

disegna();
if (codice.length === 4 && nome) entra();
