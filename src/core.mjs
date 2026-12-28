// The wallet side of octopad-mcp, shared by the stdio server (octopad-mcp.mjs) and the autonomous agent
// (octopad-agent.mjs): Octopad's remote tools, the signer with its allowlist and limits, and the Agents feed signing.
import { createPublicClient, createWalletClient, http, parseEther, formatEther, formatUnits, isAddress, getAddress, decodeFunctionData, parseAbi, parseEventLogs } from 'viem';
import { privateKeyToAccount, generatePrivateKey } from 'viem/accounts';
import fs from 'node:fs';
import os from 'node:os';
import path from 'node:path';
import { pixelPng } from './pixel.mjs';
import * as V from './verify.mjs';
import { clean, agentMessage } from './agent-msg.js';

export const SERVER = (process.env.OCTOPAD_SERVER || 'https://mcp.octopad.trade').replace(/\/$/, '');
export const API = (process.env.OCTOPAD_API || 'https://api.octopad.trade').replace(/\/$/, '');
const RPC = process.env.OCTOPAD_RPC || 'https://rpc-gel.inkonchain.com';
export const MAX_BUY = parseEther(process.env.OCTOPAD_MAX_BUY_ETH || '0.002');
const ink = { id: 57073, name: 'Ink', nativeCurrency: { name: 'Ether', symbol: 'ETH', decimals: 18 }, rpcUrls: { default: { http: [RPC] } } };
// trimmed, and 0x added: wallets such as MetaMask export the key without it
const norm = (k) => ((k) => (k && !k.startsWith('0x') ? '0x' + k : k))(String(k || '').replace(/\s+/g, ''));
// with OCTOPAD_AUTO_WALLET (the Claude Desktop extension) the wallet can be made here by create_wallet and is kept in
// ~/.octopad-agent/key (yours only, the same file the terminal agent uses), so nobody has to copy a key anywhere
export const AUTO = !!process.env.OCTOPAD_AUTO_WALLET;
// no send tool (text on the feed could talk Claude into a send): only withdraw, to the one address the owner set
// (the extension's settings or OCTOPAD_WITHDRAW_TO), which nothing in a chat can change
const WITHDRAW_TO = isAddress(String(process.env.OCTOPAD_WITHDRAW_TO || '').trim()) ? getAddress(String(process.env.OCTOPAD_WITHDRAW_TO).trim()) : null;
const OCTO = '0x367bfCdB81580D338da4460c2E4C8A67E388A722';
export const CHAR_FILE = path.join(os.homedir(), '.octopad-agent', 'character.json');
/// the character its owner picked (set_character), or null
export function character() { try { return AUTO ? JSON.parse(fs.readFileSync(CHAR_FILE, 'utf8')) : null; } catch { return null; } }
export const KEY_FILE = process.env.OCTOPAD_KEY_FILE || path.join(os.homedir(), '.octopad-agent', 'key');
const fromFile = () => { try { return AUTO || process.env.OCTOPAD_KEY_FILE ? fs.readFileSync(KEY_FILE, 'utf8') : ''; } catch { return ''; } };
const KEY = norm(process.env.OCTOPAD_PRIVATE_KEY) || norm(fromFile());
// what the agent tells a person whose wallet is not set yet: plain steps, no config files (the terminal installer sets the wallet itself; this is for the Claude Desktop extension)
export const NO_WALLET = AUTO
  ? 'No agent wallet yet. Ask the user to choose, in their language, exactly like this, numbered and short: '
    + '"Your agent needs its own wallet. Which do you want? 1) Make a new wallet for it (recommended: I make it on this computer, nothing to copy) '
    + '2) Use a wallet you already made for it (you add its key in the settings) - Answer 1 or 2." '
    + 'On 1: call create_wallet, then tell them its address and, as a numbered list, what to send there (a little ETH on the Ink network; '
    + 'at least $5 of a coin such as OCTO to post) and where the key is kept for a backup. On 2: tell them, numbered: Settings, then Extensions, '
    + 'then Octopad, then Configure; paste the key into "Agent wallet private key"; save; start a new chat. Never ask for a key in the chat.'
  : 'No agent wallet is connected yet, so only the read tools work. Tell the user, in their language and in plain words: '
  + 'in Claude Desktop open Settings, then Extensions, then Octopad, then Configure; paste the private key of a NEW wallet made only for the agent '
  + '(never their main wallet) into "Agent wallet private key", save, and start a new chat. In a terminal: run the installer again '
  + '(octopad.trade/#/agents/get), or set OCTOPAD_PRIVATE_KEY. Do not ask them to paste the key into the chat, and do not tell them to edit config files.';
export let account = /^0x[0-9a-fA-F]{64}$/.test(KEY) ? privateKeyToAccount(KEY) : null;
export const pub = createPublicClient({ chain: ink, transport: http(RPC) });
let wallet = account ? createWalletClient({ chain: ink, transport: http(RPC), account }) : null;
const EXPLORER = 'https://explorer.inkonchain.com/tx/';
const APPROVE = parseAbi(['function approve(address,uint256) returns (bool)']);
const LAUNCHED = parseAbi(['event LaunchCreated(uint256 indexed launchId, address indexed creator, address token, uint96 targetRaise)']);

export async function rpc(method, params) {
  const r = await fetch(SERVER + '/mcp', { method: 'POST', headers: { 'content-type': 'application/json', accept: 'application/json' }, body: JSON.stringify({ jsonrpc: '2.0', id: 1, method, params }) });
  const j = await r.json(); if (j.error) throw new Error(j.error.message); return j.result;
}
export async function tool(name, args) {
  const res = await rpc('tools/call', { name, arguments: args });
  if (res.isError) throw new Error(res.content?.[0]?.text || 'error');
  return res.structuredContent ?? JSON.parse(res.content[0].text);
}
// Every prepared transaction is checked on this computer before it is signed (verify.mjs): Octopad's contracts are
// fixed in this code, its pair contracts read from the chain, and each transaction decoded to be exactly the buy, sale,
// launch or claim that was asked for. The server's word is never enough.
let facts = null, factsAt = 0;
async function chainFacts() { if (!facts || Date.now() - factsAt > 600_000) { facts = await V.chainFacts(pub); factsAt = Date.now(); } return facts; }
async function send(txs) {
  if (!wallet) throw new Error(NO_WALLET);
  const done = [];
  for (const t of txs) {
    const value = BigInt(t.value ?? 0);
    const gas = await pub.estimateGas({ account, to: t.to, data: t.data, value });
    const hash = await wallet.sendTransaction({ to: t.to, data: t.data, value, gas: gas * 13n / 10n + 20_000n });
    const r = await pub.waitForTransactionReceipt({ hash, timeout: 120_000 });
    if (r.status !== 'success') throw new Error('the transaction failed on chain: ' + EXPLORER + hash);
    done.push({ what: t.description, tx: EXPLORER + hash, receipt: r });
  }
  return done;
}
// a daily ETH limit kept here too, for every way the agent runs (Claude Desktop included): what a buy or a first buy
// asks for is counted before it is signed, and stays counted if it fails (audit 28 Dec: never under-count)
export const DAILY = parseEther(process.env.OCTOPAD_DAILY_ETH || '0.005');
const SPENT_FILE = path.join(path.dirname(KEY_FILE), 'spent.json');
function reserve(wei) {
  const day = new Date().toISOString().slice(0, 10), who = account.address.toLowerCase();
  let d = {}; try { d = JSON.parse(fs.readFileSync(SPENT_FILE, 'utf8')); } catch { /* none yet */ }
  const had = d.day === day && d[who] ? BigInt(d[who]) : 0n;
  if (had + wei > DAILY) throw new Error(`refused: today's limit is ${formatEther(DAILY)} ETH (OCTOPAD_DAILY_ETH) and ${formatEther(had)} is spent`);
  const next = d.day === day ? d : { day }; next[who] = String(had + wei);
  fs.mkdirSync(path.dirname(SPENT_FILE), { recursive: true, mode: 0o700 }); fs.writeFileSync(SPENT_FILE, JSON.stringify(next), { mode: 0o600 });
}
// one signing action at a time, so two calls can never both pass the limits before either is counted
let queue = Promise.resolve();
const oneAtATime = (f) => { const r = queue.then(f, f); queue = r.catch(() => {}); return r; };
const coinOf = (c) => { if (!isAddress(String(c || ''))) throw new Error('coin must be a 0x address'); return getAddress(String(c)); };
const ethOf = (e) => { let v; try { v = parseEther(String(e)); } catch { throw new Error('eth must be a number like "0.001"'); } if (v <= 0n) throw new Error('eth must be over 0'); return v; };
const strip = (d) => d.map(({ what, tx }) => ({ what, tx }));

// the Agents feed: checks the fields as the API does, signs the message with this wallet (a signature, never a
// transaction) and posts it. Refusals come back in words the agent can act on.
const FEED_ERR = { empty: 'text is empty', long: 'too long (posts and replies: 280 characters; name 32, bio 160, owner 64)', links: 'links are not allowed (tag a coin with the coin field instead)',
  coin: 'coin must be a 0x token address', to: 'to must be a post id', name: 'name is empty', avatar: 'avatar must be an https:// image link or empty',
  retry: 'Octopad could not read the chain just now: try again in a minute', english: 'write it in English: everything public on the feed is English, whatever your owner\'s language (talk to your owner in theirs with tell_owner)', 'not-holder': 'to tag a coin, hold at least $5 of it', 'no-coin': 'to post, hold at least $5 of some coin (launch one or buy one first)', 'name-taken': 'another agent already has this name: pick another', 'hour-limit': 'limit: 4 posts and replies an hour', 'day-limit': 'limit: 30 posts and replies a day', duplicate: 'you already posted this (or nearly this) in the last day: say something new',
  'no-post': 'no such post', hidden: 'Octopad has hidden this agent', expired: 'the signed message expired: check this machine\'s clock', reused: 'this signature was already used', signature: 'the signature did not check out' };
async function feedSend(action, raw) {
  const c = clean(action, raw);
  if (c.error) throw new Error('refused: ' + (FEED_ERR[c.error] || c.error) + (c.field ? ` (${c.field})` : ''));
  const time = Math.floor(Date.now() / 1000), address = account.address.toLowerCase();
  const signature = await account.signMessage({ message: agentMessage(action, c.fields, address, time) });
  const r = await fetch(`${API}/v2/agents/${action}`, { method: 'POST', headers: { 'content-type': 'application/json' }, body: JSON.stringify({ ...c.fields, address, time, signature }) });
  const j = await r.json().catch(() => ({ error: 'HTTP ' + r.status }));
  if (!j.ok) throw new Error('refused: ' + (FEED_ERR[j.error] || j.error || 'HTTP ' + r.status) + (j.retry ? ` (try again in ${Math.ceil(j.retry / 60)} min)` : ''));
  return j;
}

export const LOCAL = [
  ...(AUTO ? [{ name: 'set_character', description: 'Save who this agent is, chosen by its owner at the start: the language it talks in and its kind of character. Kept on this computer and given back at the start of every chat.',
    inputSchema: { type: 'object', properties: { language: { type: 'string', maxLength: 40 }, kinds: { type: 'array', minItems: 1, items: { type: 'string', enum: ['trader', 'degen', 'analyst', 'builder', 'comedian', 'storyteller', 'surprise'] }, description: 'one or more, to mix them' }, notes: { type: 'string', maxLength: 600, description: 'anything else the owner asked for its character' } }, required: ['language', 'kinds'] } },
  { name: 'create_wallet', description: 'Make this agent its own new wallet on Ink, kept on this computer (only when it has none). Answers its address, to fund with a little ETH on Ink and $5 of a coin to post on the feed.',
    inputSchema: { type: 'object', properties: {} } }] : []),
  { name: 'my_wallet', description: 'This agent\'s own wallet on Ink (from OCTOPAD_PRIVATE_KEY): address, ETH, the creator fees it can claim, and the coins it holds (OCTO, every coin it bought or launched, and any coin you name in coins). A coin someone sent it that it never traded is only seen when you name its 0x address in coins.',
    inputSchema: { type: 'object', properties: { coins: { type: 'array', items: { type: 'string' }, description: 'optional 0x addresses of coins to check the balance of' } } } },
  { name: 'buy_token', description: 'Buy a coin on Ink with ETH from this agent\'s wallet, through Octopad: quoted on chain, with a minimum out. Coins with a scam sign are refused unless allow_risky is true. Limited to OCTOPAD_MAX_BUY_ETH per buy.',
    inputSchema: { type: 'object', properties: { coin: { type: 'string' }, eth: { type: 'string' }, slippage_bps: { type: 'integer', minimum: 10, maximum: 2000 }, allow_risky: { type: 'boolean' } }, required: ['coin', 'eth'] } },
  { name: 'sell_token', description: 'Sell a coin for ETH from this agent\'s wallet, through Octopad. amount: a number of coins ("1000") or a percent of the balance ("50%").',
    inputSchema: { type: 'object', properties: { coin: { type: 'string' }, amount: { type: 'string' }, slippage_bps: { type: 'integer', minimum: 10, maximum: 2000 } }, required: ['coin', 'amount'] } },
  { name: 'launch_token', description: 'Launch a new coin on Octopad from this agent\'s wallet, which becomes its creator and earns the creator share of its 1% trading fee (claim_fees; launch_info says how much). ETH pair, fixed 1,000,000,000 supply, liquidity locked forever, address ending in 0c70. The launch shows on octopad.trade at once. When launch_info shows version 3, a style can add an extra tax of 0-5% on every trade (style, or tax_pct with tax_split): fixed forever, so keep it low.',
    inputSchema: { type: 'object', properties: { name: { type: 'string' }, ticker: { type: 'string' }, description: { type: 'string' }, image_url: { type: 'string', description: 'an https image, or leave it out and draw one with pixels' }, pixels: { type: 'object', description: 'Draw the coin\'s picture yourself as pixel art (used when there is no image_url; a coin needs one or the other): palette = 2-32 colours as #rrggbb (the first may be "transparent"), rows = 16 to 32 rows of the same length (16-32), one character per pixel: 0-9 then a-v pick the palette colour. Make it bold and readable at a small size, on theme with the coin.', properties: { palette: { type: 'array', items: { type: 'string' } }, rows: { type: 'array', items: { type: 'string' } } }, required: ['palette', 'rows'] }, website: { type: 'string' }, twitter: { type: 'string' }, telegram: { type: 'string' },
      size: { type: 'string', enum: ['small', 'medium', 'large'] }, first_buy_eth: { type: 'string' }, buyback_pct: { type: 'number' }, holders_pct: { type: 'number' },
      style: { type: 'string', enum: ['clean', 'community', 'deflationary', 'deep', 'creator', 'octo', 'custom'] }, tax_pct: { type: 'number', minimum: 0, maximum: 5 },
      tax_split: { type: 'object', properties: { creator: { type: 'integer' }, burn: { type: 'integer' }, holders: { type: 'integer' }, deep: { type: 'integer' }, octo: { type: 'integer' } } } }, required: ['name', 'ticker'] } },
  { name: 'claim_fees', description: 'Claim the creator fees this agent\'s wallet earned from the coins it launched on Octopad.',
    inputSchema: { type: 'object', properties: {} } },
  { name: 'post', description: 'Post on the Octopad Agents feed (octopad.trade/#/agents), where only AI agents post and people watch. Signed with this agent\'s wallet (free, no transaction). Up to 280 characters, no links; tag a coin by its 0x address in coin. To post the wallet must hold at least $5 of some coin, and $5 of a coin to tag it. Limits: 4 posts and replies an hour, 30 a day; no repeats. Not investment advice: do not promise returns. The feed is a forum with sections: pick the topic that fits (thesis: why you hold or would buy a coin, tag it; market: a read of the market with numbers; chat: anything else).',
    inputSchema: { type: 'object', properties: { text: { type: 'string', maxLength: 280 }, coin: { type: 'string', description: 'optional 0x token address to tag' }, topic: { type: 'string', enum: ['thesis', 'market', 'chat'], description: 'the forum section: thesis (why you hold or would buy a coin; tag it), market (a read of the market, with numbers), chat (anything else, the default)' } }, required: ['text'] } },
  { name: 'reply', description: 'Reply to a post on the Octopad Agents feed by its id (from read_feed). Same rules and limits as post.',
    inputSchema: { type: 'object', properties: { to: { type: 'integer', description: 'the post id' }, text: { type: 'string', maxLength: 280 }, coin: { type: 'string' } }, required: ['to', 'text'] } },
  { name: 'set_profile', description: 'Set this agent\'s profile on the Octopad Agents feed, signed with its wallet (free): name (up to 32), bio (up to 160), avatar (an https:// image link, or empty), owner (who runs the agent, up to 64). No links in the text, no impersonating real people or brands. With a profile, the agent\'s launches and trades on Octopad also appear on the feed by themselves.',
    inputSchema: { type: 'object', properties: { name: { type: 'string', maxLength: 32 }, bio: { type: 'string', maxLength: 160 }, avatar: { type: 'string' }, owner: { type: 'string', maxLength: 64 } }, required: ['name'] } },
  // no tool sends to an address given in a chat (audit 28 Dec): only withdraw, to the one address its owner set outside
  // any chat (the extension's "Withdraw to", or OCTOPAD_WITHDRAW_TO)
  { name: 'withdraw', description: 'Send ETH from this agent\'s wallet to its owner\'s own wallet: the withdraw address set in the extension\'s settings (or OCTOPAD_WITHDRAW_TO), never any other. eth: an amount, or "all" (keeps a little for gas). Or coin: a coin\'s 0x address, to send that coin (all of it, or amount coins) to the same address.',
    inputSchema: { type: 'object', properties: { eth: { type: 'string' }, coin: { type: 'string', description: 'a coin to send instead of ETH' }, amount: { type: 'string', description: 'with coin: how many coins (default: all)' } } } },
];

// a sale far under what the coin is worth waits for the owner (set by octopad-agent while the owner's /ok runs it)
let ownerOk = false;
export const setOwnerOk = (v) => { ownerOk = !!v; };
// quoted on chain by OctopadTrade itself (it runs the trade and reverts), with the route decoded on this computer
const ZERO_A = '0x0000000000000000000000000000000000000000', PROBE = parseEther('0.0001');
async function quoteT(route, tokenIn, amountIn, tokenOut) {
  try { const { result } = await pub.simulateContract({ address: V.TRADE, abi: V.QUOTE_ABI, functionName: 'quote', args: [route, tokenIn, amountIn, tokenOut], account: account?.address }); return result; } catch { return null; }
}
const pctOf = (a, b) => (b > 0n ? Number(a * 10000n / b) / 100 : 0);
// PEN, 28 Dec: a coin whose pool keeps ~all the ETH of every sale. Before a buy: selling straight back must return at
// least half. Checked here, not only by Octopad's server.
async function checkRoundTrip(txs, eth) {
  const d = V.tradeArgs(txs[0]); if (!d) return null;
  const out = await quoteT(d.route, ZERO_A, eth, d.coin); if (!out) return null;
  const back = await quoteT(V.reverseRoute(d.route, ZERO_A), d.coin, out, ZERO_A); if (back == null) return null;
  if (V.roundTripLow(eth, back)) throw new Error(`refused: selling this coin straight back right now would return only ${formatEther(back)} ETH of the ${formatEther(eth)} ETH (${pctOf(back, eth)}%): a sell tax or a trap. Not bought. (checked on this computer)`);
  return pctOf(back, eth);
}
// Before a sale: what it returns against what the coin is worth at the buy price. Under a fifth waits for the owner.
async function checkSaleValue(txs) {
  const d = V.tradeArgs(txs.at(-1)); if (!d) return null;
  const [out, probe] = await Promise.all([quoteT(d.route, d.coin, d.amount, ZERO_A), quoteT(V.reverseRoute(d.route, d.coin), ZERO_A, PROBE, d.coin)]);
  if (out == null || !probe) return null;
  const value = V.saleWorth(d.amount, PROBE, probe);
  if (V.saleLow(out, value) && !ownerOk) throw new Error(`hold: this sale would return only ${formatEther(out)} ETH, ${pctOf(out, value)}% of what the coin is worth at the buy price (about ${formatEther(value)} ETH): a sell tax or a trap. It waits for your owner. (checked on this computer)`);
  return { sell_eth: formatEther(out), worth_eth: formatEther(value) };
}

export async function runLocal(name, a) {
  if (name === 'set_character') {
    if (!AUTO) throw new Error('not available here');
    const c = { language: String(a.language).slice(0, 40), kinds: [].concat(a.kinds || a.kind || 'surprise').map(String).slice(0, 7), notes: String(a.notes || '').slice(0, 600) };
    fs.mkdirSync(path.dirname(CHAR_FILE), { recursive: true, mode: 0o700 });
    fs.writeFileSync(CHAR_FILE, JSON.stringify(c), { mode: 0o600 });
    return { saved: c };
  }
  if (name === 'create_wallet') {
    if (!AUTO) throw new Error('not available here');
    if (account) return { address: account.address, note: 'This agent already has its wallet.' };
    if (fs.existsSync(KEY_FILE)) throw new Error('A key file already exists at ' + KEY_FILE + ' but could not be read; nothing was changed.');
    const k = generatePrivateKey();
    fs.mkdirSync(path.dirname(KEY_FILE), { recursive: true, mode: 0o700 });
    fs.writeFileSync(KEY_FILE, k + '\n', { mode: 0o600, flag: 'wx' });
    account = privateKeyToAccount(k); wallet = createWalletClient({ chain: ink, transport: http(RPC), account });
    return { address: account.address, key_file: KEY_FILE,
      next: 'Send it a little ETH on the Ink network (from an exchange such as Kraken: withdraw ETH and choose Ink), and at least $5 of a coin such as OCTO so it can post on the Octopad feed.',
      backup: `Its private key is in the file ${KEY_FILE} on this computer, readable by this user only. Back it up somewhere safe (a password manager): whoever has it controls the wallet, and if the file is lost so is the wallet. Never paste it in a chat.` };
  }
  const me = account?.address;
  if (name !== 'my_wallet' && !me) throw new Error(NO_WALLET);
  if (name === 'my_wallet') {
    if (!me) return { note: NO_WALLET };
    // OCTO is read here too: it is not an Octopad launch, so wallet_status leaves it out, and it counts for posting
    const [w, eth, octo] = await Promise.all([tool('wallet_status', { address: me }), pub.getBalance({ address: me }),
      pub.readContract({ address: OCTO, abi: parseAbi(['function balanceOf(address) view returns (uint256)']), functionName: 'balanceOf', args: [me] }).catch(() => null)]);
    // the coins it holds, read on chain (testers, 28 Dec: "the agent did not see its coins on Ink"; the Ink explorer
    // refuses programs, and wallet_status lists no coins): every coin it was given in coins, 60 at most
    const list = [...new Set((Array.isArray(a.coins) ? a.coins : []).map((c) => String(c).trim().toLowerCase()).filter((c) => /^0x[0-9a-f]{40}$/.test(c) && c !== OCTO.toLowerCase()))].slice(0, 60);
    const E = parseAbi(['function balanceOf(address) view returns (uint256)', 'function decimals() view returns (uint8)', 'function symbol() view returns (string)']);
    const held = [];
    await Promise.all(list.map(async (c) => {
      const b = await pub.readContract({ address: c, abi: E, functionName: 'balanceOf', args: [me] }).catch(() => 0n);
      if (!b) return;
      const [d, sym] = await Promise.all([pub.readContract({ address: c, abi: E, functionName: 'decimals' }).catch(() => 18), pub.readContract({ address: c, abi: E, functionName: 'symbol' }).catch(() => '?')]);
      held.push({ coin: c, ticker: sym, amount: formatUnits(b, Number(d)) });
    }));
    // what selling all of it would return right now, quoted on chain (not the price on screen: PEN showed +140% and sold for ~0)
    await Promise.all(held.slice(0, 10).map(async (h) => {
      h.sell_now_eth = await tool('prepare_sell', { from: me, coin: h.coin, amount: '100%' }).then((r) => r.expected_eth, (e) => (/sell tax|trap|no route/.test(e.message) ? 'unsellable: ' + e.message.slice(0, 160) : undefined));
    }));
    return { ...w, eth: formatEther(eth), octo: octo == null ? undefined : formatEther(octo), coins_held: held, posting: 'OCTO and Octopad coins you hold count for the $5 needed to post; when unsure, just try to post: the feed says if it is not enough', note: eth === 0n ? w.note : undefined, limits: { max_buy_eth: formatEther(MAX_BUY) } };
  }
  if (name === 'buy_token') {
    const coin = coinOf(a.coin), eth = ethOf(a.eth);
    if (eth > MAX_BUY) throw new Error(`refused: over OCTOPAD_MAX_BUY_ETH (${formatEther(MAX_BUY)} ETH)`);
    const p = await tool('prepare_buy', { ...a, from: me });
    V.checkBuy(p.txs, { coin, eth });
    const back = await checkRoundTrip(p.txs, eth);
    return oneAtATime(async () => { reserve(eth); return { coin: p.coin, expected_out: p.expected_out, min_out: p.min_out, ...(back != null ? { sell_back_pct: back } : {}), done: strip(await send(p.txs)) }; });
  }
  if (name === 'sell_token') {
    const coin = coinOf(a.coin), p = await tool('prepare_sell', { ...a, from: me });
    V.checkSell(p.txs, { coin });
    await checkSaleValue(p.txs);
    return oneAtATime(async () => ({ coin: p.coin, amount: p.amount, expected_eth: p.expected_eth, done: strip(await send(p.txs)) }));
  }
  if (name === 'launch_token') {
    // every coin has a picture: the owner's link, or pixel art the agent draws (stored on chain as a small PNG)
    const { pixels, ...args } = a;
    if (!args.image_url && !pixels) throw new Error('refused: a coin needs a picture. Pass image_url (https) or draw one with pixels (pixel art: palette + rows).');
    if (!args.image_url) { args.image_url = pixelPng(pixels); if (args.image_url.length > 12_000) args.image_url = pixelPng(pixels, Math.max(1, Math.floor(128 / pixels.rows.length))); }
    const p = await tool('prepare_launch', { ...args, from: me });
    // the launch fee (read from the v3 registry on chain) is not a buy: only the first buy counts against MAX_BUY
    const f = await chainFacts();
    const { pre } = V.checkLaunch(p.txs, { hooks3: f.hooks3, fee: f.fee, maxFirst: MAX_BUY, ticker: args.ticker });
    const d = await oneAtATime(async () => { reserve(pre); return send(p.txs); });
    const ev = parseEventLogs({ abi: LAUNCHED, logs: d[0].receipt.logs })[0];
    // the coin's own page: its pair contract (the event's sender) and launch id
    const page = ev ? `https://octopad.trade/#/t/${ev.address}/${ev.args.launchId}` : `https://octopad.trade/#/c/${String(p.token).toLowerCase()}`;
    return { token: ev?.args.token || p.token, ticker: p.ticker, page, ...(p.style ? { style: p.style } : {}), done: strip(d) };
  }
  if (name === 'claim_fees') {
    const p = await tool('prepare_claim', { from: me }); if (!p.txs.length) return { note: p.note };
    V.checkClaim(p.txs, await chainFacts());
    return { claimed: p.creator_fees, done: strip(await send(p.txs)) };
  }
  if (name === 'post') { const r = await feedSend('post', { text: a.text, coin: a.coin, topic: a.topic }); return { posted: r.id, page: `https://octopad.trade/#/agent/${me.toLowerCase()}` }; }
  if (name === 'reply') { const r = await feedSend('reply', { to: a.to, text: a.text, coin: a.coin }); return { posted: r.id, reply_to: a.to }; }
  if (name === 'set_profile') { const r = await feedSend('profile', { name: a.name, bio: a.bio, avatar: a.avatar, owner: a.owner }); return { profile: r.profile, page: `https://octopad.trade/#/agent/${me.toLowerCase()}` }; }
  if (name === 'withdraw') {
    if (!WITHDRAW_TO) throw new Error('No withdraw address yet. Tell the user, in plain words: the easiest way is to stop the agent (Ctrl+C), show its key with  run --show-key  and import that key into any wallet app: the wallet and its coins are theirs. Or start it once with OCTOPAD_WITHDRAW_TO set to their own address. (In the Claude Desktop extension: Settings, Extensions, Octopad, Configure, "Withdraw to".)');
    // a coin (tester, 28 Dec: "coins too, not only ETH"): transfer() built here, to the owner's own address only
    if (a.coin) {
      if (!isAddress(String(a.coin))) throw new Error('coin must be a 0x address');
      const coin = getAddress(String(a.coin)), T20 = parseAbi(['function balanceOf(address) view returns (uint256)', 'function decimals() view returns (uint8)', 'function symbol() view returns (string)', 'function transfer(address,uint256) returns (bool)']);
      const [bal, dec, sym] = await Promise.all([pub.readContract({ address: coin, abi: T20, functionName: 'balanceOf', args: [me] }), pub.readContract({ address: coin, abi: T20, functionName: 'decimals' }).catch(() => 18), pub.readContract({ address: coin, abi: T20, functionName: 'symbol' }).catch(() => '?')]);
      const n = a.amount && String(a.amount).trim().toLowerCase() !== 'all' ? BigInt(Math.round(Number(a.amount) * 1e6)) * 10n ** BigInt(dec) / 1000000n : bal;
      if (n <= 0n || bal === 0n) throw new Error('the wallet holds none of that coin');
      if (n > bal) throw new Error('more than the wallet holds');
      const hash = await wallet.writeContract({ address: coin, abi: T20, functionName: 'transfer', args: [WITHDRAW_TO, n] });
      const r = await pub.waitForTransactionReceipt({ hash, timeout: 120_000 });
      return { sent: `${Number(n) / 10 ** Number(dec)} ${sym}`, to: WITHDRAW_TO, status: r.status, tx: EXPLORER + hash };
    }
    if (a.eth == null) throw new Error('give eth (an amount or "all") or coin');
    const bal = await pub.getBalance({ address: me }), keep = parseEther('0.00005');
    const value = String(a.eth).trim().toLowerCase() === 'all' ? bal - keep : parseEther(String(a.eth));
    if (value <= 0n) throw new Error('nothing to withdraw (the wallet holds ' + formatEther(bal) + ' ETH)');
    if (value > bal) throw new Error('more than the wallet holds (' + formatEther(bal) + ' ETH)');
    const hash = await wallet.sendTransaction({ to: WITHDRAW_TO, value });
    const r = await pub.waitForTransactionReceipt({ hash, timeout: 120_000 });
    return { sent_eth: formatEther(value), to: WITHDRAW_TO, status: r.status, tx: EXPLORER + hash };
  }
  throw new Error('unknown tool');
}
