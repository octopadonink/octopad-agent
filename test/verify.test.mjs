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
