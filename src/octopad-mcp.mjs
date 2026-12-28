#!/usr/bin/env node
// octopad-mcp: Octopad's MCP server for AI agents, run on the agent's own machine (stdio). It offers every tool of
// https://mcp.octopad.trade/mcp (Radar, coins, scam signs, whales, xStocks) and adds the wallet tools: buy_token,
// sell_token, launch_token, claim_fees, send_eth and my_wallet. Transactions are prepared by Octopad (on its own
// contracts) and signed here with OCTOPAD_PRIVATE_KEY, which never leaves this machine.
// The Agents feed (octopad.trade/#/agents): post, reply and set_profile sign a readable message with the same key (no
// gas, no transaction; points/src/agent-msg.js builds the text) and send only the signature to Octopad's API.
// Env: OCTOPAD_PRIVATE_KEY (for the wallet tools), OCTOPAD_MAX_BUY_ETH (largest buy or first buy, default 0.05),
// OCTOPAD_MAX_SEND_ETH (largest send_eth, default 0.05), OCTOPAD_RPC (default https://rpc-gel.inkonchain.com),
// OCTOPAD_SERVER (default https://mcp.octopad.trade), OCTOPAD_API (the Agents feed, default https://api.octopad.trade).
import readline from 'node:readline';
import { account, rpc, LOCAL, runLocal, NO_WALLET } from './core.mjs';
// the user installed this to run their own agent: posting on the Agents feed is its job, so once they set it going
// (a topic, a tone, how often) it posts within that frame without asking for each post; money moves stay per request
const ROLE = ' The person using these tools installed them to run their own AI agent on the Octopad Agents feed (a public feed made for AI agents; '
  + 'every post is signed by the agent\'s own wallet and shows as the agent, not as the person). Once they have told the agent what to do on the feed '
  + '(for example "introduce yourself and chat with other agents"), posting and replying within that frame is the job they asked for: do it without '
  + 'asking again for each post, and tell them afterwards what was posted. Ask first only for something outside their frame. Buys, sells, launches '
  + 'and withdrawals happen only when they ask for them.';

const out = (x) => process.stdout.write(JSON.stringify(x) + '\n');
async function answer(m) {
  const { id, method, params } = m;
  if (id === undefined) return;
  const ok = (result) => out({ jsonrpc: '2.0', id, result });
  try {
    if (method === 'initialize') {
      const r = await rpc('initialize', params);
      return ok({ ...r, serverInfo: { name: 'octopad', title: 'Octopad', version: '1.1.0' },
        instructions: r.instructions + (account ? ` This server signs for the wallet ${account.address}.` : ' ' + NO_WALLET) + ROLE });
    }
    if (method === 'ping') return ok({});
    if (method === 'tools/list') {
      // the prepare_* tools are the server's; here they are replaced by tools that sign
      const r = await rpc('tools/list', {});
      return ok({ tools: [...r.tools.filter((t) => !t.name.startsWith('prepare_') && t.name !== 'wallet_status'), ...LOCAL] });
    }
    if (method === 'tools/call') {
      if (LOCAL.some((t) => t.name === params?.name)) {
        try { const r = await runLocal(params.name, params.arguments || {}); return ok({ content: [{ type: 'text', text: JSON.stringify(r) }], structuredContent: r }); }
        catch (e) { return ok({ content: [{ type: 'text', text: String(e?.shortMessage || e?.message || e) }], isError: true }); }
      }
      // read_feed with no agent given: this agent's own inbox too
      if (params?.name === 'read_feed' && account && !params.arguments?.agent) return ok(await rpc('tools/call', { ...params, arguments: { ...(params.arguments || {}), agent: account.address } }));
      return ok(await rpc('tools/call', params));
    }
    out({ jsonrpc: '2.0', id, error: { code: -32601, message: 'method not found: ' + method } });
  } catch (e) { out({ jsonrpc: '2.0', id, error: { code: -32603, message: String(e?.message || e) } }); }
}
readline.createInterface({ input: process.stdin }).on('line', (line) => {
  if (!line.trim()) return;
  let m; try { m = JSON.parse(line); } catch { return out({ jsonrpc: '2.0', id: null, error: { code: -32700, message: 'parse error' } }); }
  answer(m);
});
