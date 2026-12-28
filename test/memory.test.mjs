import test from 'node:test'; import assert from 'node:assert'; import fs from 'node:fs'; import os from 'node:os'; import path from 'node:path';
import * as M from '../src/memory.mjs';

test('memory keeps everything and finds it again', () => {
  const f = path.join(fs.mkdtempSync(path.join(os.tmpdir(), 'mem-')), 's.json.memory.jsonl');
  for (let i = 0; i < 200; i++) M.keep(f, { kind: 'note', text: `filler note ${i}` });
  M.keep(f, { kind: 'lesson', text: 'Coins with one whale holder dumped within an hour', topic: 'trading' });
  M.keep(f, { kind: 'trade', side: 'buy', coin: '0xabc', ticker: 'HUH', eth: '0.001' });
  M.keep(f, { kind: 'trade', side: 'sell', coin: '0xabc', ticker: 'HUH', got_eth: '0.0015' });
  M.keep(f, { kind: 'trade', side: 'buy', coin: '0xdef', ticker: 'BAD', eth: '0.002' });
  M.keep(f, { kind: 'trade', side: 'sell', coin: '0xdef', ticker: 'BAD', got_eth: '0.0005' });
  const all = M.read(f);
  assert.equal(all.length, 205);
  assert.match(M.recall(all, { query: 'whale dumped' })[0].text, /whale/);
  assert.equal(M.recall(all, { coin: '0xabc' }).length, 2);
  assert.equal(M.recall(all, { kind: 'lesson' }).length, 1);
  const st = M.tradeStats(all);
  assert.equal(st.trades, 4); assert.equal(st.sold_coins, 2); assert.equal(st.sold_with_more_back, 1);
  assert.equal(st.eth_in, 0.003); assert.equal(st.eth_back, 0.002);
  assert.match(st.best[0], /^HUH 0.0005/); assert.match(st.worst[0], /^BAD -0.0015/);
  assert.deepEqual(M.counts(all), { note: 200, lesson: 1, trade: 4 });
});
