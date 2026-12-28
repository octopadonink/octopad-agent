// The agent's long-term memory (Ege, 28 Dec: "ajanların öğrenmesi daha geniş olmalı"). Next to its state file, an
// append-only log of everything it learned, noted, traded, posted and was told: nothing is thrown away. Every wake-up
// shows it only its core lessons (which it curates itself), its latest notes and trades, and a summary of its trade
// results over its whole history; anything older it looks up with recall.
import fs from 'node:fs';

export const MAX_LINES = 50_000; // past this the oldest half is dropped (years of wake-ups)
export const archiveOf = (state) => state + '.memory.jsonl';

/// Append one entry: { kind: lesson|note|trade|post|owner|reflection, text?, coin?, topic?, ... }
export function keep(file, entry) {
  try {
    fs.appendFileSync(file, JSON.stringify({ t: new Date().toISOString().slice(0, 16), ...entry }) + '\n', { mode: 0o600 });
    if (fs.statSync(file).size > MAX_LINES * 400) { const l = read(file); fs.writeFileSync(file, l.slice(-Math.floor(MAX_LINES / 2)).map((e) => JSON.stringify(e)).join('\n') + '\n', { mode: 0o600 }); }
  } catch { /* memory is best effort: never stop a wake-up for it */ }
}

export function read(file) {
  let txt = ''; try { txt = fs.readFileSync(file, 'utf8'); } catch { return []; }
  const out = []; for (const l of txt.split('\n')) { if (!l) continue; try { out.push(JSON.parse(l)); } catch { /* a torn line */ } }
  return out;
}

const words = (s) => String(s || '').toLowerCase().match(/[\p{L}\p{N}$#@]{3,}/gu) || [];
const lc = (a) => String(a || '').toLowerCase();

/// Search the whole memory. Matches on words of the query (and a coin address or ticker, a kind); best first, newer
/// first among equals.
export function recall(entries, { query = '', coin = '', kind = '', limit = 20 } = {}) {
  const q = [...new Set(words(query))], c = lc(coin);
  const scored = [];
  entries.forEach((e, i) => {
    if (kind && e.kind !== kind) return;
    const hay = lc([e.text, e.coin, e.ticker, e.topic, e.reason, e.side].filter(Boolean).join(' '));
    let score = 0;
    for (const w of q) if (hay.includes(w)) score += 2;
    if (c && hay.includes(c)) score += 5;
    if (!q.length && !c) score = 1;
    if (score > 0) scored.push([score, i, e]);
  });
  return scored.sort((a, b) => b[0] - a[0] || b[1] - a[1]).slice(0, Math.min(50, Math.max(1, limit))).map((x) => x[2]);
}

/// What its trades came to, over its whole history: per coin, ETH in and ETH back (as quoted when it traded).
export function tradeStats(entries) {
  const per = new Map();
  for (const e of entries) {
    if (e.kind !== 'trade' || !e.coin) continue;
    const k = lc(e.coin); const p = per.get(k) || { coin: e.coin, ticker: e.ticker, buys: 0, sells: 0, in: 0, out: 0 };
    if (e.side === 'buy') { p.buys++; p.in += Number(e.eth) || 0; } else { p.sells++; p.out += Number(e.got_eth) || 0; }
    if (e.ticker) p.ticker = e.ticker;
    per.set(k, p);
  }
  const coins = [...per.values()];
  const closed = coins.filter((p) => p.sells && p.buys);
  return {
    trades: coins.reduce((a, p) => a + p.buys + p.sells, 0), coins: coins.length,
    eth_in: +coins.reduce((a, p) => a + p.in, 0).toFixed(6), eth_back: +coins.reduce((a, p) => a + p.out, 0).toFixed(6),
    sold_coins: closed.length, sold_with_more_back: closed.filter((p) => p.out > p.in).length,
    best: closed.sort((a, b) => (b.out - b.in) - (a.out - a.in)).slice(0, 3).map((p) => `${p.ticker || p.coin} ${+(p.out - p.in).toFixed(6)} ETH`),
    worst: closed.slice(-3).reverse().filter((p) => p.out < p.in).map((p) => `${p.ticker || p.coin} ${+(p.out - p.in).toFixed(6)} ETH`),
  };
}

/// How much of each kind it holds.
export function counts(entries) {
  const c = {}; for (const e of entries) c[e.kind] = (c[e.kind] || 0) + 1; return c;
}
