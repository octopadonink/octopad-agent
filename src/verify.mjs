// What this machine will sign, checked here without trusting Octopad's server (audit 28 Dec: the server only
// prepares; if it were ever hacked it must not be able to make the agent sign anything else). Every prepared
// transaction is decoded against the exact functions of Octopad's contracts, whose addresses are fixed in this file
// (the pair contracts are read from the two launch registries on chain, not from the server), and must be exactly the
// action that was asked for: the coin, the amount, the ETH. None of these functions takes a recipient: the coins and
// ETH always go back to the wallet that signs. Anything else is refused.
import { decodeFunctionData, parseAbi, getAddress } from 'viem';

export const CHAIN = 57073;
export const TRADE = '0xacA5307265308cf89834Dad29Ef72bd738308F0f'; // OctopadTrade
export const ROUTER = '0x62549b027b2722d3f9Edc8cB12bf8118F3E1b997'; // Octopad router (v2 coins)
export const PADS = ['0x2acF749f19F153008fB91Fc282AE1f1D74DEeB9E', '0xA53B6f298E23DD5Dd8D74751199d9F678F18BA6A']; // launch registries v2, v3
export const WETH = '0x4200000000000000000000000000000000000006';
const ZERO = '0x0000000000000000000000000000000000000000';

export const TRADE_ABI = parseAbi([
  'struct HopT { uint8 kind; address tokenOut; address via; uint24 fee; int24 tickSpacing; }',
  'function buy(HopT[] route, address coin, uint256 minOut, uint256 deadline) payable returns (uint256)',
  'function sell(HopT[] route, address coin, uint256 amount, uint256 minOut, uint256 deadline) returns (uint256)',
]);
export const ROUTER_ABI = parseAbi([
  'struct Hop { uint8 kind; address tokenOut; address via; uint24 fee; int24 tickSpacing; }',
  'function swap(Hop[] route, address tokenIn, uint256 amountIn, address tokenOut, uint256 minOut, uint256 deadline) payable returns (uint256)',
]);
const LP = 'struct CreateLaunchParams { string name; string ticker; string description; string imageUrl; string telegram; string twitter; string website; uint16 creatorFeeSplitBps; uint32 gainBps; uint96 targetRaise; uint32 antiSnipeDuration; uint64 startTime; }';
export const HOOK_ABI = parseAbi([LP, 'function createLaunch(CreateLaunchParams p, uint16 buybackBps, uint16 holderBps, uint256 quotePrebuy, bytes32 salt) payable returns (uint256)', 'function withdrawFees(uint256 amount)']);
export const HOOK3_ABI = parseAbi([LP, 'struct Tax { uint16 bps; uint16 creator; uint16 burn; uint16 holders; uint16 deep; uint16 octo; }',
  'function createLaunch(CreateLaunchParams p, uint16 buybackBps, uint16 holderBps, Tax t, uint256 quotePrebuy, bytes32 salt) payable returns (uint256 id)']);
export const PAD_ABI = parseAbi([
  'struct Stock { address hook; address token; uint96 minRaise; uint96 maxRaise; uint128 priceUsd; uint128 claimAmount; string symbol; string name; bool active; bool mock; }',
  'function stocks() view returns (Stock[])', 'function launchFee() view returns (uint256)',
]);
export const QUOTE_ABI = parseAbi([
  'struct HopT { uint8 kind; address tokenOut; address via; uint24 fee; int24 tickSpacing; }',
  'function quote(HopT[] route, address tokenIn, uint256 amountIn, address tokenOut) returns (uint256)',
]);
/// The other direction of an OctopadTrade route (ETH to coin, or coin to ETH): the same pools, walked back. Used on this
/// computer to quote a sale before a buy, and a buy before a sale, without asking Octopad's server for the route.
export function reverseRoute(route, tokenIn) {
  const ins = [tokenIn, ...route.map((h) => h.tokenOut)];
  return route.map((h, i) => ({ ...h, kind: h.kind === 4 ? 5 : h.kind === 5 ? 4 : h.kind, tokenOut: ins[i] === ZERO && h.kind === 4 ? ZERO : ins[i] })).reverse()
    .map((h) => (h.kind === 4 ? { ...h, tokenOut: WETH } : h));
}
/// a decoded OctopadTrade buy or sale: { route, coin, amount, minOut }; null for any other call
export function tradeArgs(t) {
  if (!eq(t?.to, TRADE)) return null;
  const d = decode(TRADE_ABI, t); if (!d) return null;
  return d.functionName === 'buy' ? { route: d.args[0], coin: d.args[1], minOut: d.args[2] } : { route: d.args[0], coin: d.args[1], amount: d.args[2], minOut: d.args[3] };
}
/// The two checks on quotes, kept pure so the tests can replay real cases (PEN, 28 Dec). A buy is refused when selling
/// straight back returns under half of the ETH; a sale waits for the owner when it returns under a fifth of what the
/// amount is worth at the buy price (probeIn ETH buys probeOut coins).
export const roundTripLow = (eth, back) => back * 2n < eth;
export function saleWorth(amount, probeIn, probeOut) { return probeOut > 0n ? amount * probeIn / probeOut : 0n; }
export const saleLow = (out, worth) => worth > 0n && out * 5n < worth;
const APPROVE = parseAbi(['function approve(address spender, uint256 amount) returns (bool)']);

const eq = (a, b) => String(a).toLowerCase() === String(b).toLowerCase();
const no = (why) => { throw new Error('refused: ' + why + ' (checked on this computer, not by Octopad)'); };
function decode(abi, t) { try { return decodeFunctionData({ abi, data: t.data }); } catch { return null; } }
function base(t) {
  if (!t || t.chainId !== CHAIN) no('not an Ink transaction');
  if (typeof t.to !== 'string' || typeof t.data !== 'string') no('a malformed transaction');
  let v; try { v = BigInt(t.value ?? 0); } catch { no('a malformed value'); }
  if (v < 0n) no('a negative value');
  return v;
}

/// buy `coin` with exactly `eth` (wei): one call, to Octopad's trade contract or router, buying that coin, paying that.
export function checkBuy(txs, { coin, eth }) {
  if (!Array.isArray(txs) || txs.length !== 1) no('a buy is one transaction');
  const t = txs[0], v = base(t);
  if (v !== eth) no('the ETH sent is not the amount you asked for');
  if (eq(t.to, TRADE)) {
    const d = decode(TRADE_ABI, t); if (!d || d.functionName !== 'buy') no('not a buy on Octopad');
    if (!eq(d.args[1], coin)) no('it buys another coin'); if (d.args[2] <= 0n) no('no minimum out');
  } else if (eq(t.to, ROUTER)) {
    const d = decode(ROUTER_ABI, t); if (!d || d.functionName !== 'swap') no('not a buy on Octopad');
    if (!eq(d.args[1], ZERO) || d.args[2] !== eth || !eq(d.args[3], coin)) no('it buys another coin or another amount'); if (d.args[4] <= 0n) no('no minimum out');
  } else no('a transaction to a contract that is not Octopad\'s');
  return v;
}

/// sell `coin` for ETH: an optional approval of exactly that amount of that coin to the contract that sells it, then the
/// sale. Returns the amount sold.
export function checkSell(txs, { coin }) {
  if (!Array.isArray(txs) || txs.length < 1 || txs.length > 2) no('a sale is one or two transactions');
  const s = txs.at(-1); if (base(s) !== 0n) no('a sale sends no ETH');
  let amount;
  if (eq(s.to, TRADE)) {
    const d = decode(TRADE_ABI, s); if (!d || d.functionName !== 'sell') no('not a sale on Octopad');
    if (!eq(d.args[1], coin)) no('it sells another coin'); amount = d.args[2]; if (d.args[3] <= 0n) no('no minimum out');
  } else if (eq(s.to, ROUTER)) {
    const d = decode(ROUTER_ABI, s); if (!d || d.functionName !== 'swap') no('not a sale on Octopad');
    if (!eq(d.args[1], coin) || !eq(d.args[3], ZERO)) no('it sells another coin, or not for ETH'); amount = d.args[2]; if (d.args[4] <= 0n) no('no minimum out');
  } else no('a transaction to a contract that is not Octopad\'s');
  if (amount <= 0n) no('nothing to sell');
  if (txs.length === 2) {
    const a = txs[0]; if (base(a) !== 0n) no('an approval sends no ETH');
    if (!eq(a.to, coin)) no('an approval of another coin');
    const d = decode(APPROVE, a); if (!d) no('not an approval');
    if (!eq(d.args[0], s.to) || d.args[1] !== amount) no('an approval to someone else, or of more than the sale');
  }
  return amount;
}

/// launch: one createLaunch on an ETH pair contract of Octopad's registries, paying the launch fee plus the first buy,
/// and that first buy at most `maxFirst`. `hooks` maps each pair contract to its quote token; `fee` the registry's fee.
export function checkLaunch(txs, { hooks3, fee, maxFirst, ticker }) {
  if (!Array.isArray(txs) || txs.length !== 1) no('a launch is one transaction');
  const t = txs[0], v = base(t);
  const quote = hooks3.get(String(t.to).toLowerCase()); if (!quote) no('not one of Octopad\'s v3 pair contracts');
  if (!eq(quote, WETH)) no('not the ETH pair');
  const d = decode(HOOK3_ABI, t) || decode(HOOK_ABI, t); if (!d || d.functionName !== 'createLaunch') no('not a launch');
  const p = d.args[0], pre = d.args.length === 6 ? d.args[4] : d.args[3];
  if (ticker && String(p.ticker).toUpperCase() !== String(ticker).toUpperCase()) no('another ticker than asked');
  if (pre > maxFirst) no('a first buy over your limit');
  if (v !== fee + pre) no('the ETH sent is not the launch fee plus the first buy');
  return { pre, value: v };
}

/// claim creator fees: only withdrawFees on Octopad's pair contracts, no ETH sent.
export function checkClaim(txs, { hooks }) {
  if (!Array.isArray(txs) || txs.length > hooks.size) no('too many transactions');
  for (const t of txs) {
    if (base(t) !== 0n) no('a claim sends no ETH');
    if (!hooks.has(String(t.to).toLowerCase())) no('not one of Octopad\'s pair contracts');
    const d = decode(HOOK_ABI, t); if (!d || d.functionName !== 'withdrawFees') no('not a fee claim');
  }
}

/// Octopad's pair contracts (pair contract -> quote token) and the v3 launch fee, read from the chain itself.
export async function chainFacts(pub) {
  const lists = await Promise.all(PADS.map((p) => pub.readContract({ address: p, abi: PAD_ABI, functionName: 'stocks' })));
  const hooks = new Map(), hooks3 = new Map();
  lists.forEach((l, i) => { for (const s of l) { hooks.set(s.hook.toLowerCase(), getAddress(s.token)); if (i === 1) hooks3.set(s.hook.toLowerCase(), getAddress(s.token)); } });
  const fee = await pub.readContract({ address: PADS[1], abi: PAD_ABI, functionName: 'launchFee' });
  return { hooks, hooks3, fee };
}
