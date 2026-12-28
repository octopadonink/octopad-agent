// what the agent refuses to sign, even if Octopad's server were hacked (mcp/local/verify.mjs, audit 28 Dec)
import test from 'node:test'; import assert from 'node:assert/strict';
import { encodeFunctionData, parseAbi, parseEther, maxUint256 } from 'viem';
import * as V from '../src/verify.mjs';

const COIN = '0x1111111111111111111111111111111111111111', OTHER = '0x2222222222222222222222222222222222222222', EVIL = '0x6666666666666666666666666666666666666666';
const ZERO = '0x0000000000000000000000000000000000000000', HOOK = '0x3333333333333333333333333333333333333333', HOOK_OCTO = '0x4444444444444444444444444444444444444444';
const route = [{ kind: 1, tokenOut: COIN, via: OTHER, fee: 0, tickSpacing: 0 }];
const tx = (to, data, value = 0n) => ({ chainId: 57073, to, data, value: String(value) });
const ERC = parseAbi(['function approve(address,uint256) returns (bool)', 'function transfer(address,uint256) returns (bool)', 'function setApprovalForAll(address,bool)']);
const buyT = (coin = COIN, min = 5n) => encodeFunctionData({ abi: V.TRADE_ABI, functionName: 'buy', args: [route, coin, min, 9n] });
const sellT = (coin = COIN, amt = 100n) => encodeFunctionData({ abi: V.TRADE_ABI, functionName: 'sell', args: [route, coin, amt, 5n, 9n] });
const E = parseEther('0.001');
const refused = (f) => assert.throws(f, /refused/);

test('a genuine buy and sale pass', () => {
  assert.equal(V.checkBuy([tx(V.TRADE, buyT(), E)], { coin: COIN, eth: E }), E);
  assert.equal(V.checkBuy([tx(V.ROUTER, encodeFunctionData({ abi: V.ROUTER_ABI, functionName: 'swap', args: [route, ZERO, E, COIN, 5n, 9n] }), E)], { coin: COIN, eth: E }), E);
  assert.equal(V.checkSell([tx(COIN, encodeFunctionData({ abi: ERC, functionName: 'approve', args: [V.TRADE, 100n] })), tx(V.TRADE, sellT())], { coin: COIN }), 100n);
});

test('a hacked server cannot get more ETH, another target, or a second transaction signed', () => {
  refused(() => V.checkBuy([tx(V.TRADE, buyT(), E * 2n)], { coin: COIN, eth: E }));
  refused(() => V.checkBuy([tx(EVIL, buyT(), E)], { coin: COIN, eth: E }));
  refused(() => V.checkBuy([tx(V.TRADE, buyT(OTHER), E)], { coin: COIN, eth: E }));
  refused(() => V.checkBuy([tx(V.TRADE, buyT(COIN, 0n), E)], { coin: COIN, eth: E }));
  refused(() => V.checkBuy([tx(V.TRADE, buyT(), E), tx(V.TRADE, buyT(), E)], { coin: COIN, eth: E }));
  refused(() => V.checkBuy([{ ...tx(V.TRADE, buyT(), E), chainId: 1 }], { coin: COIN, eth: E }));
  refused(() => V.checkBuy([tx(V.TRADE, sellT(), E)], { coin: COIN, eth: E }));
});

test('a hacked server cannot get tokens approved or sent to someone else', () => {
  const ap = (spender, amt, token = COIN) => tx(token, encodeFunctionData({ abi: ERC, functionName: 'approve', args: [spender, amt] }));
  refused(() => V.checkSell([ap(EVIL, 100n), tx(V.TRADE, sellT())], { coin: COIN }));
  refused(() => V.checkSell([ap(V.TRADE, maxUint256), tx(V.TRADE, sellT())], { coin: COIN }));
  refused(() => V.checkSell([ap(V.TRADE, 100n, OTHER), tx(V.TRADE, sellT())], { coin: COIN }));
  refused(() => V.checkSell([ap(V.ROUTER, 100n), tx(V.TRADE, sellT())], { coin: COIN }));
  refused(() => V.checkSell([tx(COIN, encodeFunctionData({ abi: ERC, functionName: 'transfer', args: [EVIL, 100n] }))], { coin: COIN }));
  refused(() => V.checkSell([tx(COIN, encodeFunctionData({ abi: ERC, functionName: 'setApprovalForAll', args: [EVIL, true] })), tx(V.TRADE, sellT())], { coin: COIN }));
  refused(() => V.checkSell([ap(V.TRADE, 100n)], { coin: COIN }));
  refused(() => V.checkSell([tx(V.TRADE, sellT(OTHER))], { coin: COIN }));
  refused(() => V.checkSell([tx(V.TRADE, sellT(), 1n)], { coin: COIN }));
  refused(() => V.checkSell([tx(V.ROUTER, encodeFunctionData({ abi: V.ROUTER_ABI, functionName: 'swap', args: [route, COIN, 100n, OTHER, 5n, 9n] }))], { coin: COIN }));
  refused(() => V.checkSell([ap(V.TRADE, 100n), ap(V.TRADE, 100n), tx(V.TRADE, sellT())], { coin: COIN }));
});

test('launches and claims: only Octopad pair contracts, the exact fee plus first buy', () => {
  const WETH = V.WETH, hooks3 = new Map([[HOOK, WETH], [HOOK_OCTO, OTHER]]), hooks = new Map([...hooks3]);
  const p = { name: 'Huh', ticker: 'HUH', description: '', imageUrl: '', telegram: '', twitter: '', website: '', creatorFeeSplitBps: 10000, gainBps: 50000, targetRaise: 10n ** 18n, antiSnipeDuration: 0, startTime: 0n };
  const tax = { bps: 0, creator: 0, burn: 0, holders: 0, deep: 0, octo: 0 };
  const launch = (pre) => encodeFunctionData({ abi: V.HOOK3_ABI, functionName: 'createLaunch', args: [p, 0, 0, tax, pre, '0x' + '00'.repeat(32)] });
  const fee = parseEther('0.0005'), max = parseEther('0.002');
  assert.equal(V.checkLaunch([tx(HOOK, launch(E), fee + E)], { hooks3, fee, maxFirst: max, ticker: 'HUH' }).pre, E);
  refused(() => V.checkLaunch([tx(HOOK, launch(E), fee + E + 1n)], { hooks3, fee, maxFirst: max }));
  refused(() => V.checkLaunch([tx(HOOK, launch(max + 1n), fee + max + 1n)], { hooks3, fee, maxFirst: max }));
  refused(() => V.checkLaunch([tx(EVIL, launch(E), fee + E)], { hooks3, fee, maxFirst: max }));
  refused(() => V.checkLaunch([tx(HOOK_OCTO, launch(E), fee + E)], { hooks3, fee, maxFirst: max }));
  refused(() => V.checkLaunch([tx(HOOK, launch(E), fee + E)], { hooks3, fee, maxFirst: max, ticker: 'OTHER' }));
  const claim = encodeFunctionData({ abi: V.HOOK_ABI, functionName: 'withdrawFees', args: [5n] });
  V.checkClaim([tx(HOOK, claim)], { hooks });
  refused(() => V.checkClaim([tx(EVIL, claim)], { hooks }));
  refused(() => V.checkClaim([tx(HOOK, claim, 1n)], { hooks }));
  refused(() => V.checkClaim([tx(HOOK, launch(0n))], { hooks }));
});

// PEN, 28 Dec 2026: an agent bought 11,331 PEN for 0.0003 ETH and sold them for ~0.00000006 ETH: the pool's hook kept
// 99.99% of every sale, and the sale's minimum came from a quote that already said ~0. These are the real transactions.
const PEN = '0x9d0b47e055b9d4d66997e62ffc4338493e2825ff';
const PEN_BUY = { chainId: 57073, to: V.TRADE, value: '300000000000000', data: '0x214a508b00000000000000000000000000000000000000000000000000000000000000800000000000000000000000009d0b47e055b9d4d66997e62ffc4338493e2825ff0000000000000000000000000000000000000000000002298ed292bc11638f9b000000000000000000000000000000000000000000000000000000006b326572000000000000000000000000000000000000000000000000000000000000000100000000000000000000000000000000000000000000000000000000000000000000000000000000000000009d0b47e055b9d4d66997e62ffc4338493e2825ff0000000000000000000000001a927024eb1499af13959f98682a132de71b014400000000000000000000000000000000000000000000000000000000000000640000000000000000000000000000000000000000000000000000000000000001' };
const PEN_SELL = { chainId: 57073, to: V.TRADE, value: '0', data: '0x38e9b87a00000000000000000000000000000000000000000000000000000000000000a00000000000000000000000009d0b47e055b9d4d66997e62ffc4338493e2825ff000000000000000000000000000000000000000000000266499ec97d1d055cc60000000000000000000000000000000000000000000000000000000b8bf25c59000000000000000000000000000000000000000000000000000000006b326cf60000000000000000000000000000000000000000000000000000000000000001000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000001a927024eb1499af13959f98682a132de71b014400000000000000000000000000000000000000000000000000000000000000640000000000000000000000000000000000000000000000000000000000000001' };
const strip = (r) => r.map((h) => ({ kind: Number(h.kind), tokenOut: h.tokenOut.toLowerCase(), via: h.via.toLowerCase(), fee: Number(h.fee), tickSpacing: Number(h.tickSpacing) }));

test('PEN: the real buy and sale decode, and each route is the other one walked back', () => {
  const b = V.tradeArgs(PEN_BUY), s = V.tradeArgs(PEN_SELL);
  assert.equal(b.coin.toLowerCase(), PEN); assert.equal(s.coin.toLowerCase(), PEN);
  assert.equal(s.amount, 11331605760207948700870n);
  assert.ok(s.minOut < parseEther('0.000001')); // the old check passed it: only "over 0"
  assert.equal(V.checkSell([PEN_SELL], { coin: PEN }), s.amount);
  assert.deepEqual(strip(V.reverseRoute(b.route, ZERO)), strip(s.route));
  assert.deepEqual(strip(V.reverseRoute(s.route, PEN)), strip(b.route));
});

test('PEN: the quote checks stop the buy and hold the sale', () => {
  const paid = parseEther('0.0003'), got = 11331605760207948700870n, back = 62302206826n - 311511034n; // what the sale paid, fee off
  assert.equal(V.roundTripLow(paid, back), true); // selling straight back: 0.00002% of the ETH
  const worth = V.saleWorth(got, paid, got); // at the buy price, all of it is worth what was paid
  assert.equal(worth, paid);
  assert.equal(V.saleLow(back, worth), true);
  // a normal coin: 92% back, a sale at 80% of its worth: neither is stopped
  assert.equal(V.roundTripLow(paid, paid * 92n / 100n), false);
  assert.equal(V.saleLow(worth * 80n / 100n, worth), false);
  assert.equal(V.saleLow(1n, 0n), false); // no price to compare: not held
});

test('routes through WETH and USDC walk back the same pools', () => {
  const USDC = '0x5555555555555555555555555555555555555555', POOL = '0x7777777777777777777777777777777777777777';
  const buy = [{ kind: 4, tokenOut: V.WETH, via: ZERO, fee: 0, tickSpacing: 0 }, { kind: 0, tokenOut: USDC, via: POOL, fee: 8388608, tickSpacing: 1 }, { kind: 1, tokenOut: COIN, via: HOOK, fee: 0, tickSpacing: 60 }];
  const sell = V.reverseRoute(buy, ZERO);
  assert.deepEqual(sell.map((h) => [h.kind, h.tokenOut]), [[1, USDC], [0, V.WETH], [5, ZERO]]);
  assert.deepEqual(strip(V.reverseRoute(sell, COIN)), strip(buy));
});
