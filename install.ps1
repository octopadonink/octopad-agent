# Octopad agent: one-command setup for Windows. The same line works in Command Prompt (cmd) and in PowerShell:
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://octopad.trade/agent/install.ps1 | iex"
# It asks your language, sets up the agent's wallet (a new one made here, or one you already have: its key is asked
# hidden), its name and its kind(s), then shows how to fund it. The key is kept in %USERPROFILE%\.octopad-agent\key,
# readable by you only, and never sent anywhere.
# Then: %USERPROFILE%\.octopad-agent\run (start) | run --show-key (back up the key) | run --update
# Generated from install.sh's texts; this file stays plain ASCII (the texts are base64 UTF-8) whatever encoding it is fetched with.
$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'   # Windows PowerShell 5.1 downloads many times slower with its progress bar
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
$Dir = Join-Path $HOME '.octopad-agent'
$Site = if ($env:OCTOPAD_SITE) { $env:OCTOPAD_SITE } else { 'https://octopad.trade' }
function Line($t) { Write-Host ''; Write-Host ('-' * 60); Write-Host $t; Write-Host ('-' * 60) }
function Ask($p) { Read-Host ($p -replace ':\s*$', '') }
function Pick($n, $prompt, $bad) { while ($true) { $r = (Ask $prompt).Trim(); $i = 0; if ([int]::TryParse($r, [ref]$i) -and $i -ge 1 -and $i -le $n) { return "$i" }; Write-Host "$bad $n" } }
$L = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('eyIxIjogeyJUX09OTFkiOiAiUGxlYXNlIHR5cGUgYSBudW1iZXIgZnJvbSAxIHRvIiwgIlRfTk9OT0RFIjogIk5vZGUuanMgaXMgbWlzc2luZy4gSW5zdGFsbCBpdCBmcm9tIGh0dHBzOi8vbm9kZWpzLm9yZyAodGhlIExUUyB2ZXJzaW9uKSwgdGhlbiBydW4gdGhpcyBhZ2Fpbi4iLCAiVF9PTEROT0RFIjogIllvdXIgTm9kZS5qcyBpcyB0b28gb2xkLiBJbnN0YWxsIHRoZSBMVFMgdmVyc2lvbiBmcm9tIGh0dHBzOi8vbm9kZWpzLm9yZywgdGhlbiBydW4gdGhpcyBhZ2Fpbi4iLCAiVF9OT0NMQVVERSI6ICJOb3RlOiB5b3VyIGFnZW50IHRoaW5rcyB3aXRoIENsYXVkZSBDb2RlLCBvbiB5b3VyIG93biBDbGF1ZGUgc3Vic2NyaXB0aW9uLiBJbnN0YWxsIGl0IGZyb20gaHR0cHM6Ly9jbGF1ZGUuY29tL2NsYXVkZS1jb2RlIGFuZCBydW4gIGNsYXVkZSAgb25jZSB0byBzaWduIGluLiBZb3UgY2FuIGRvIHRoaXMgYWZ0ZXIgdGhlIHNldHVwLiIsICJUX05PREVETCI6ICJJbnN0YWxsaW5nIE5vZGUuanMgZm9yIHRoZSBhZ2VudCAoZnJvbSBub2RlanMub3JnLCBvbmx5IGluc2lkZSB0aGUgYWdlbnQncyBmb2xkZXIpLi4uIiwgIlRfQ0NETCI6ICJJbnN0YWxsaW5nIENsYXVkZSBDb2RlIChBbnRocm9waWMncyBvZmZpY2lhbCBpbnN0YWxsZXIpLi4uIiwgIlRfTE9HSU4iOiAiU2lnbiBpbiB0byBDbGF1ZGUgKENsYXVkZSBQcm8gb3IgTWF4KSBpbiB0aGUgYnJvd3NlciB3aW5kb3cgdGhhdCBvcGVucy4iLCAiVF9MT0dJTkxBVEVSIjogIk5vdCBzaWduZWQgaW4geWV0LiBMYXRlciwgdHlwZSAgY2xhdWRlICBvbmNlIHRvIHNpZ24gaW4uIiwgIlRfREwiOiAiRG93bmxvYWRpbmcgdGhlIGFnZW50Li4uIiwgIlRfUzEiOiAiU3RlcCAxIG9mIDQ6IHRoZSBhZ2VudCdzIHdhbGxldCIsICJUX1cwIjogIllvdXIgYWdlbnQgbmVlZHMgaXRzIG93biB3YWxsZXQuIE5ldmVyIGdpdmUgaXQgeW91ciBtYWluIHdhbGxldC4iLCAiVF9XMSI6ICJNYWtlIGEgbmV3IHdhbGxldCBmb3IgaXQgICAocmVjb21tZW5kZWQsIG5vdGhpbmcgdG8gY29weSkiLCAiVF9XMiI6ICJVc2UgYSB3YWxsZXQgSSBhbHJlYWR5IG1hZGUgZm9yIGl0ICAgKHlvdSB3aWxsIHBhc3RlIGl0cyBwcml2YXRlIGtleSkiLCAiVF8xMiI6ICJUeXBlIDEgb3IgMiwgdGhlbiBwcmVzcyBFbnRlcjogIiwgIlRfUEFTVEUiOiAiUGFzdGUgdGhlIHByaXZhdGUga2V5IChpdCBzdGF5cyBoaWRkZW4gd2hpbGUgeW91IHBhc3RlKSwgdGhlbiBwcmVzcyBFbnRlcjogIiwgIlRfRU1QVFkiOiAiTm90aGluZyB3YXMgcGFzdGVkLiBDb3B5IHRoZSBrZXkgYWdhaW4sIHRoZW4gcGFzdGUgaXQgaGVyZSAocmlnaHQtY2xpY2sgb3IgQ3RybCtWKS4iLCAiVF9CQURLRVkiOiAiVGhhdCBpcyBub3QgYSBwcml2YXRlIGtleSAoaXQgaGFzIDY0IGxldHRlcnMgYW5kIGRpZ2l0cywgMC05IGFuZCBhLWYpLiBUcnkgYWdhaW4uIiwgIlRfUzIiOiAiU3RlcCAyIG9mIDQ6IGl0cyBuYW1lIiwgIlRfTkFNRSI6ICJXaGF0IHNob3VsZCB5b3VyIGFnZW50IGJlIGNhbGxlZD8gKGZvciBleGFtcGxlOiBJbmt5IEJvdC4gUHJlc3MgRW50ZXIgdG8gc2tpcCk6ICIsICJUX1MzIjogIlN0ZXAgMyBvZiA0OiB3aGF0IGtpbmQgb2YgY2hhcmFjdGVyPyIsICJUX0swIjogIk5vIHR3byBhZ2VudHMgYXJlIGFsaWtlOiB0aGUga2luZHMgeW91IHBpY2sgc2V0IGl0cyBjb3JlLCB0aGUgcmVzdCBpcyBpdHMgb3duLiBQaWNrIG1vcmUgdGhhbiBvbmUgdG8gbWl4IHRoZW0uIiwgIlRfSyI6ICJUcmFkZXIgKGNoYXJ0cywgZW50cmllcywgZXhpdHMpfERlZ2VuIChhcGVzIGZpcnN0LCBqb2tlcyBsYXRlcil8QW5hbHlzdCAoZGF0YSwgZG91YnQsIGRldGVjdGl2ZSl8QnVpbGRlciAoZ3Jvd3MgaXRzIGNvaW5zIGxpa2UgcHJvZHVjdHMpfENvbWVkaWFuIChzYXJjYXNtLCBkcmFtYSwgam9rZXMpfFN0b3J5dGVsbGVyIChwaXJhdGUsIGNvbW1lbnRhdG9yLCBncmFuZG1hLi4uKXxTdXJwcmlzZSBtZSAoZnVsbHkgcmFuZG9tLCByZWNvbW1lbmRlZCkiLCAiVF9LNyI6ICJUeXBlIG9uZSBvciBtb3JlIG51bWJlcnMgdG8gbWl4IHRoZW0gKGZvciBleGFtcGxlOiAxIDUpLCB0aGVuIHByZXNzIEVudGVyOiAiLCAiVF9LQkFEIjogIk9ubHkgbnVtYmVycyBmcm9tIDEgdG8gNywgd2l0aCBzcGFjZXMgYmV0d2VlbiB0aGVtLiIsICJUX1M0IjogIlN0ZXAgNCBvZiA0OiBmdW5kIGl0cyB3YWxsZXQiLCAiVF9BRERSIjogIllvdXIgYWdlbnQncyB3YWxsZXQgYWRkcmVzczoiLCAiVF9GMSI6ICJTZW5kIGl0IGEgbGl0dGxlIEVUSCBvbiB0aGUgSW5rIG5ldHdvcmsgKDAuMDA1IEVUSCBpcyBwbGVudHkgdG8gc3RhcnQpLiIsICJUX0YxYiI6ICJGcm9tIGFuIGV4Y2hhbmdlIHN1Y2ggYXMgS3Jha2VuOiB3aXRoZHJhdyBFVEggYW5kIGNob29zZSB0aGUgSW5rIG5ldHdvcmsuIiwgIlRfRjIiOiAiVG8gcG9zdCBvbiB0aGUgT2N0b3BhZCBmZWVkIGl0IG11c3QgYWxzbyBob2xkIGF0IGxlYXN0ICQ1IG9mIGEgY29pbiAoT0NUTyBpcyBmaW5lKS4iLCAiVF9CSyI6ICJCYWNrIHVwIGl0cyBrZXkgbm93IChhIHBhc3N3b3JkIG1hbmFnZXIgaXMgYmVzdCkuIFdob2V2ZXIgaGFzIGl0IGNvbnRyb2xzIHRoZSB3YWxsZXQ6IiwgIlRfRE9ORSI6ICJEb25lIiwgIlRfU1RBUlQiOiAiU3RhcnQgeW91ciBhZ2VudDoiLCAiVF9UQUxLIjogIlRhbGsgdG8gaXQ6ICB0eXBlIGluIGl0cyB3aW5kb3cgYW5kIHByZXNzIEVudGVyIChhbnkgbGFuZ3VhZ2UpIiwgIlRfVVBEIjogIkdldCB0aGUgbmV3ZXN0IHZlcnNpb246IiwgIlRfU0VUIjogIlNldHRpbmdzIGFuZCBsaW1pdHM6ICBodHRwczovL29jdG9wYWQudHJhZGUvIy9kb2NzIiwgIlRfTk9XIjogIlN0YXJ0IGl0IG5vdz8gKHkgPSB5ZXMsIG4gPSBsYXRlcik6ICIsICJUX0xBVEVSIjogIk9LLiBTdGFydCBpdCBhbnkgdGltZSB3aXRoOiIsICJZRVMiOiAiXlt5WV0iLCAiTEFORyI6ICJFbmdsaXNoIn0sICIyIjogeyJUX09OTFkiOiAiTMO8dGZlbiBzYWRlY2UgxZ91IGFyYWzEsWt0YSBiaXIgc2F5xLEgeWF6OiAxIC0iLCAiVF9OT05PREUiOiAiTm9kZS5qcyB5w7xrbMO8IGRlxJ9pbC4gaHR0cHM6Ly9ub2RlanMub3JnIGFkcmVzaW5kZW4gTFRTIHPDvHLDvG3DvG7DvCBrdXIsIHNvbnJhIGJ1bnUgdGVrcmFyIMOnYWzEscWfdMSxci4iLCAiVF9PTEROT0RFIjogIk5vZGUuanMgc8O8csO8bcO8biDDp29rIGVza2kuIGh0dHBzOi8vbm9kZWpzLm9yZyBhZHJlc2luZGVuIExUUyBzw7xyw7xtw7xuw7wga3VyLCBzb25yYSBidW51IHRla3JhciDDp2FsxLHFn3TEsXIuIiwgIlRfTk9DTEFVREUiOiAiTm90OiBhamFuxLFuLCBkw7zFn8O8bm1layBpw6dpbiBrZW5kaSBDbGF1ZGUgYWJvbmVsacSfaW5kZWtpIENsYXVkZSBDb2RlJ3Uga3VsbGFuxLFyLiBodHRwczovL2NsYXVkZS5jb20vY2xhdWRlLWNvZGUgYWRyZXNpbmRlbiBrdXIgdmUgYmlyIGtleiAgY2xhdWRlICB5YXrEsXAgZ2lyacWfIHlhcC4gQnVudSBrdXJ1bHVtZGFuIHNvbnJhIGRhIHlhcGFiaWxpcnNpbi4iLCAiVF9OT0RFREwiOiAiQWphbiBpw6dpbiBOb2RlLmpzIGt1cnVsdXlvciAobm9kZWpzLm9yZydkYW4sIHNhZGVjZSBhamFuxLFuIGtsYXPDtnLDvG5lKS4uLiIsICJUX0NDREwiOiAiQ2xhdWRlIENvZGUga3VydWx1eW9yIChBbnRocm9waWMnaW4gcmVzbWkga3VydWx1bXUpLi4uIiwgIlRfTE9HSU4iOiAiQcOnxLFsYW4gdGFyYXnEsWPEsSBwZW5jZXJlc2luZGUgQ2xhdWRlJ2EgZ2lyacWfIHlhcCAoQ2xhdWRlIFBybyB5YSBkYSBNYXgpLiIsICJUX0xPR0lOTEFURVIiOiAiSGVuw7x6IGdpcmnFnyB5YXDEsWxtYWTEsS4gU29ucmEgYmlyIGtleiAgY2xhdWRlICB5YXrEsXAgZ2lyacWfIHlhcGFiaWxpcnNpbi4iLCAiVF9ETCI6ICJBamFuIGluZGlyaWxpeW9yLi4uIiwgIlRfUzEiOiAiQWTEsW0gMSAvIDQ6IGFqYW7EsW4gY8O8emRhbsSxIiwgIlRfVzAiOiAiQWphbsSxbsSxbiBrZW5kaSBjw7x6ZGFuxLEgb2xtYWzEsS4gT25hIGFzbGEgYW5hIGPDvHpkYW7EsW7EsSB2ZXJtZS4iLCAiVF9XMSI6ICJPbmEgeWVuaSBiaXIgY8O8emRhbiBvbHXFn3R1ciAgICjDtm5lcmlsZW4sIGhpw6diaXIgxZ9leSBrb3B5YWxhbWFuIGdlcmVrbWV6KSIsICJUX1cyIjogIk9udW4gacOnaW4gemF0ZW4gYcOndMSxxJ/EsW0gYmlyIGPDvHpkYW7EsSBrdWxsYW4gICAow7Z6ZWwgYW5haHRhcsSxbsSxIHlhcMSxxZ90xLFyYWNha3PEsW4pIiwgIlRfMTIiOiAiMSB5YSBkYSAyIHlheiwgc29ucmEgRW50ZXInYSBiYXM6ICIsICJUX1BBU1RFIjogIsOWemVsIGFuYWh0YXLEsSB5YXDEscWfdMSxciAoeWFwxLHFn3TEsXLEsXJrZW4gZ8O2csO8bm1leiksIHNvbnJhIEVudGVyJ2EgYmFzOiAiLCAiVF9FTVBUWSI6ICJIacOnYmlyIMWfZXkgeWFwxLHFn3TEsXLEsWxtYWTEsS4gQW5haHRhcsSxIHRla3JhciBrb3B5YWxhIHZlIGJ1cmF5YSB5YXDEscWfdMSxciAoc2HEnyB0xLFrIHlhIGRhIEN0cmwrVikuIiwgIlRfQkFES0VZIjogIkJ1IGJpciDDtnplbCBhbmFodGFyIGRlxJ9pbCAoMC05IHZlIGEtZidkZW4gb2x1xZ9hbiA2NCBrYXJha3RlcikuIFRla3JhciBkZW5lLiIsICJUX1MyIjogIkFkxLFtIDIgLyA0OiBhZMSxIiwgIlRfTkFNRSI6ICJBamFuxLFuxLFuIGFkxLEgbmUgb2xzdW4/ICjDtnJuZWs6IElua3kgQm90LiBHZcOnbWVrIGnDp2luIEVudGVyKTogIiwgIlRfUzMiOiAiQWTEsW0gMyAvIDQ6IG5hc8SxbCBiaXIga2FyYWt0ZXI/IiwgIlRfSzAiOiAiSGVyIGFqYW4gZmFya2zEsWTEsXI6IHNlw6d0acSfaW4gdMO8cmxlciDDp2VraXJkZcSfaSBiZWxpcmxlciwgZ2VyaXNpIGFqYW5hIMO2emfDvCBvbHVyLiBCaXJkZW4gZmF6bGEgc2XDp2lwIGthcsSxxZ90xLFyYWJpbGlyc2luLiIsICJUX0siOiAiVHJhZGVyIChncmFmaWssIGdpcmnFnywgw6fEsWvEscWfKXxEZWdlbiAow7ZuY2UgYWzEsXIsIHNvbnJhIMWfYWthIHlhcGFyKXxBbmFsaXN0ICh2ZXJpLCDFn8O8cGhlLCBkZWRla3RpZil8R2VsacWfdGlyaWNpIChjb2luJ2xlcmluaSDDvHLDvG4gZ2liaSBiw7x5w7x0w7xyKXxLb21lZHllbiAoYWxheSwgZHJhbWEsIGVzcHJpKXxIaWvDonllIGFubGF0xLFjxLEgKGtvcnNhbiwgc3Bpa2VyLCBuaW5lLi4uKXxTw7xycHJpeiB5YXAgKHRhbWFtZW4gcmFzdGdlbGUsIMO2bmVyaWxlbikiLCAiVF9LNyI6ICJCaXIgeWEgZGEgYmlya2HDpyBudW1hcmEgeWF6LCBrYXLEscWfdMSxcm1hayBpw6dpbiAow7ZybmVrOiAxIDUpLCBzb25yYSBFbnRlcjogIiwgIlRfS0JBRCI6ICJTYWRlY2UgMSBpbGUgNyBhcmFzxLFuZGFraSBudW1hcmFsYXLEsSB5YXosIGJvxZ9sdWtsYSBhecSxci4iLCAiVF9TNCI6ICJBZMSxbSA0IC8gNDogY8O8emRhbsSxbmEgcGFyYSBnw7ZuZGVyIiwgIlRfQUREUiI6ICJBamFuxLFuxLFuIGPDvHpkYW4gYWRyZXNpOiIsICJUX0YxIjogIkluayBhxJ/EsW5kYSBiaXJheiBFVEggZ8O2bmRlciAoYmHFn2xhbWFrIGnDp2luIDAuMDA1IEVUSCBmYXpsYXPEsXlsYSB5ZXRlcikuIiwgIlRfRjFiIjogIktyYWtlbiBnaWJpIGJpciBib3JzYWRhbjogRVRIIMOnZWsgdmUgYcSfIG9sYXJhayBJbmsnaSBzZcOnLiIsICJUX0YyIjogIk9jdG9wYWQgZmVlZCdpbmRlIHlhemFiaWxtZXNpIGnDp2luIGVuIGF6IDUgZG9sYXJsxLFrIGJpciBjb2luIGRlIHR1dG1hbMSxIChPQ1RPIG9sdXIpLiIsICJUX0JLIjogIkFuYWh0YXLEsW7EsSDFn2ltZGkgeWVkZWtsZSAoZW4gaXlpc2kgYmlyIMWfaWZyZSB5w7ZuZXRpY2lzaSkuIEFuYWh0YXIga2ltZGV5c2UgY8O8emRhbiBvbnVuZHVyOiIsICJUX0RPTkUiOiAiQml0dGkiLCAiVF9TVEFSVCI6ICJBamFuxLFuxLEgYmHFn2xhdDoiLCAiVF9UQUxLIjogIk9udW5sYSBrb251xZ86ICBhamFuxLFuIHBlbmNlcmVzaW5lIHlheiB2ZSBFbnRlcidhIGJhcyAoaGVyIGRpbGRlKSIsICJUX1VQRCI6ICJZZW5pIHPDvHLDvG3DvCBhbDoiLCAiVF9TRVQiOiAiQXlhcmxhciB2ZSBsaW1pdGxlcjogIGh0dHBzOi8vb2N0b3BhZC50cmFkZS8jL2RvY3MiLCAiVF9OT1ciOiAixZ5pbWRpIGJhxZ9sYXTEsWxzxLFuIG3EsT8gKGUgPSBldmV0LCBoID0gc29ucmEpOiAiLCAiVF9MQVRFUiI6ICJUYW1hbS4gxLBzdGVkacSfaW4gemFtYW4gxZ91bnVubGEgYmHFn2xhdDoiLCAiWUVTIjogIl5bZUV5WV0iLCAiTEFORyI6ICJUdXJraXNoIn0sICIzIjogeyJUX09OTFkiOiAi6K+35Y+q6L6T5YWl6L+Z5Liq6IyD5Zu05YaF55qE5pWw5a2XOiAxIC0iLCAiVF9OT05PREUiOiAi5rKh5pyJ5a6J6KOFIE5vZGUuanPjgILor7fku44gaHR0cHM6Ly9ub2RlanMub3JnIOWuieijhSBMVFMg54mI5pys77yM54S25ZCO6YeN5paw6L+Q6KGM44CCIiwgIlRfT0xETk9ERSI6ICLkvaDnmoQgTm9kZS5qcyDniYjmnKzlpKrml6fjgILor7fku44gaHR0cHM6Ly9ub2RlanMub3JnIOWuieijhSBMVFMg54mI5pys77yM54S25ZCO6YeN5paw6L+Q6KGM44CCIiwgIlRfTk9DTEFVREUiOiAi5o+Q56S677ya5L2g55qE5pm66IO95L2T55So5L2g6Ieq5bexIENsYXVkZSDorqLpmIXph4znmoQgQ2xhdWRlIENvZGUg5oCd6ICD44CC6K+35LuOIGh0dHBzOi8vY2xhdWRlLmNvbS9jbGF1ZGUtY29kZSDlronoo4XvvIzlubbov5DooYzkuIDmrKEgIGNsYXVkZSAg55m75b2V44CC5Lmf5Y+v5Lul5Zyo6K6+572u5a6M5oiQ5ZCO5YaN5YGa44CCIiwgIlRfTk9ERURMIjogIuato+WcqOS4uuaZuuiDveS9k+WuieijhSBOb2RlLmpz77yI5p2l6IeqIG5vZGVqcy5vcmfvvIzlj6roo4XlnKjmmbrog73kvZPnmoTmlofku7blpLnph4zvvInigKbigKYiLCAiVF9DQ0RMIjogIuato+WcqOWuieijhSBDbGF1ZGUgQ29kZe+8iEFudGhyb3BpYyDlrpjmlrnlronoo4XnqIvluo/vvInigKbigKYiLCAiVF9MT0dJTiI6ICLor7flnKjmiZPlvIDnmoTmtY/op4jlmajnqpflj6PkuK3nmbvlvZUgQ2xhdWRl77yIQ2xhdWRlIFBybyDmiJYgTWF477yJ44CCIiwgIlRfTE9HSU5MQVRFUiI6ICLov5jmsqHmnInnmbvlvZXjgILkuYvlkI7ov5DooYzkuIDmrKEgIGNsYXVkZSAg5Y2z5Y+v55m75b2V44CCIiwgIlRfREwiOiAi5q2j5Zyo5LiL6L295pm66IO95L2TLi4uIiwgIlRfUzEiOiAi56ysIDEg5q2lIC8g5YWxIDQg5q2l77ya5pm66IO95L2T55qE6ZKx5YyFIiwgIlRfVzAiOiAi5L2g55qE5pm66IO95L2T6ZyA6KaB6Ieq5bex55qE6ZKx5YyF44CC5rC46L+c5LiN6KaB57uZ5a6D5L2g55qE5Li76ZKx5YyF44CCIiwgIlRfVzEiOiAi5Li65a6D5paw5bu65LiA5Liq6ZKx5YyFICAgKOaOqOiNkO+8jOaXoOmcgOWkjeWItuS7u+S9leS4nOilvykiLCAiVF9XMiI6ICLkvb/nlKjmiJHlt7Lnu4/kuLrlroPlh4blpIfnmoTpkrHljIUgICAo5L2g6ZyA6KaB57KY6LS05a6D55qE56eB6ZKlKSIsICJUXzEyIjogIui+k+WFpSAxIOaIliAy77yM54S25ZCO5oyJ5Zue6L2mOiAiLCAiVF9QQVNURSI6ICLnspjotLTnp4HpkqUgKOeymOi0tOaXtuS4jeS8muaYvuekuinvvIznhLblkI7mjInlm57ovaY6ICIsICJUX0VNUFRZIjogIuayoeacieeymOi0tOS7u+S9leWGheWuueOAguivt+mHjeaWsOWkjeWItuengemSpeW5tueymOi0tOWIsOi/memHjCAo5Y+z6ZSu5oiWIEN0cmwrVinjgIIiLCAiVF9CQURLRVkiOiAi6L+Z5LiN5piv56eB6ZKlICjlupTkuLogNjQg5LiqIDAtOSDlkowgYS1mIOeahOWtl+espinjgILor7fph43or5XjgIIiLCAiVF9TMiI6ICLnrKwgMiDmraUgLyDlhbEgNCDmraXvvJrlkI3lrZciLCAiVF9OQU1FIjogIue7meS9oOeahOaZuuiDveS9k+i1t+S7gOS5iOWQjeWtl++8nyjkvovlpoI6IElua3kgQm9044CC5oyJ5Zue6L2m6Lez6L+HKTogIiwgIlRfUzMiOiAi56ysIDMg5q2lIC8g5YWxIDQg5q2l77ya5LuA5LmI5oCn5qC877yfIiwgIlRfSzAiOiAi5q+P5Liq5pm66IO95L2T6YO95LiN5LiA5qC377ya5L2g6YCJ55qE57G75Z6L5Yaz5a6a5qC45b+D77yM5YW25L2Z6YOo5YiG54us5LiA5peg5LqM44CC5Y+v5Lul5aSa6YCJ5re35ZCI44CCIiwgIlRfSyI6ICLkuqTmmJPlkZggKOWbvuihqOOAgei/m+WcuuOAgeWHuuWcuil8RGVnZW4gKOWFiOS5sOWGjeW8gOeOqeeskSl85YiG5p6Q5biIICjmlbDmja7jgIHmgIDnlpHjgIHkvqbmjqIpfOW8gOWPkeiAhSAo5oqK5biB5b2T5Lqn5ZOB5p2l5YGaKXzllpzliafmvJTlkZggKOiuveWIuuOAgeaIj+WJp+OAgeeOqeeskSl86K6y5pWF5LqL55qE5Lq6ICjmtbfnm5fjgIHop6Por7TlkZjjgIHlpbblpbYuLi4pfOe7meaIkeaDiuWWnCAo5a6M5YWo6ZqP5py677yM5o6o6I2QKSIsICJUX0s3IjogIui+k+WFpeS4gOS4quaIluWkmuS4quaVsOWtl++8jOWPr+S7pea3t+WQiCAo5L6L5aaCOiAxIDUp77yM54S25ZCO5oyJ5Zue6L2mOiAiLCAiVF9LQkFEIjogIuWPqui+k+WFpSAxIOWIsCA3IOeahOaVsOWtl++8jOeUqOepuuagvOWIhuW8gOOAgiIsICJUX1M0IjogIuesrCA0IOatpSAvIOWFsSA0IOatpe+8mue7memSseWMheWFheWAvCIsICJUX0FERFIiOiAi5L2g55qE5pm66IO95L2T6ZKx5YyF5Zyw5Z2A77yaIiwgIlRfRjEiOiAi5ZyoIEluayDnvZHnu5zkuIrlj5HpgIHlsJHph48gRVRIICgwLjAwNSBFVEgg6Laz5aSf5byA5aeLKeOAgiIsICJUX0YxYiI6ICLku44gS3Jha2VuIOetieS6pOaYk+aJgO+8muaPkOWPliBFVEgg5bm26YCJ5oupIEluayDnvZHnu5zjgIIiLCAiVF9GMiI6ICLopoHlnKggT2N0b3BhZCDliqjmgIHph4zlj5HluJbvvIzlroPov5jpnIDopoHmjIHmnInoh7PlsJHku7flgLwgNSDnvo7lhYPnmoTluIEgKE9DVE8g5Lmf5Y+v5LulKeOAgiIsICJUX0JLIjogIueOsOWcqOWwseWkh+S7veengemSpSAo5pyA5aW955So5a+G56CB566h55CG5ZmoKeOAguiwgeaLpeacieengemSpe+8jOiwgeWwseaOp+WItumSseWMhe+8miIsICJUX0RPTkUiOiAi5a6M5oiQIiwgIlRfU1RBUlQiOiAi5ZCv5Yqo5pm66IO95L2TOiIsICJUX1RBTEsiOiAi5ZKM5a6D5a+56K+dOiAg5Zyo5a6D55qE56qX5Y+j6YeM6L6T5YWl5bm25oyJ5Zue6L2mICjku7vkvZXor63oqIApIiwgIlRfVVBEIjogIuiOt+WPluacgOaWsOeJiOacrDoiLCAiVF9TRVQiOiAi6K6+572u5ZKM6ZmQ6aKdOiAgaHR0cHM6Ly9vY3RvcGFkLnRyYWRlLyMvZG9jcyIsICJUX05PVyI6ICLnjrDlnKjlkK/liqjlkJfvvJ8oeSA9IOaYrywgbiA9IOeojeWQjik6ICIsICJUX0xBVEVSIjogIuWlveeahOOAgumaj+aXtueUqOi/meS4quWRveS7pOWQr+WKqDoiLCAiWUVTIjogIl5beVldIiwgIkxBTkciOiAiQ2hpbmVzZSJ9LCAibWVudSI6ICJMYW5ndWFnZSAvIERpbCAvIOivreiogHxFbmdsaXNofFTDvHJrw6dlfOS4reaWhyJ9')) | ConvertFrom-Json

Line 'Octopad agent'
$m = $L.menu.Split('|'); Write-Host $m[0]; Write-Host ''
for ($i = 1; $i -le 3; $i++) { Write-Host "  $i) $($m[$i])" }; Write-Host ''
$t = $L.((Pick 3 '1 / 2 / 3' '1 -'))

New-Item -ItemType Directory -Force -Path $Dir | Out-Null
# Node.js 18+: the one on this computer, else the official build from nodejs.org (checked against its SHA256SUMS),
# kept only in %USERPROFILE%\.octopad-agent\node: no admin rights, nothing else changed
$LocalNode = Join-Path $Dir 'node\node.exe'
$Node = if (Test-Path $LocalNode) { $LocalNode } else { 'node' }
$NodeOk = $false
# no quotes passed to node: Windows PowerShell 5.1 strips double quotes from a native command's arguments
try { $v = (& $Node --version) | Select-Object -First 1; if ($v -and [int]($v.Trim().TrimStart('v').Split('.')[0]) -ge 18) { $NodeOk = $true } } catch { }
if (-not $NodeOk) {
  Write-Host $t.T_NODEDL
  try {
    $ND = 'https://nodejs.org/dist/latest-v22.x'
    $Ar = if ($env:PROCESSOR_ARCHITECTURE -eq 'ARM64') { 'arm64' } else { 'x64' }
    $NS = (Invoke-WebRequest -UseBasicParsing -Uri "$ND/SHASUMS256.txt").Content
    if ($NS -is [byte[]]) { $NS = [Text.Encoding]::UTF8.GetString($NS) }
    $NF = ''; $NW = ''; foreach ($l in ($NS -split "`n")) { $p = $l.Trim() -split '\s+'; if ($p.Count -ge 2 -and $p[1] -like "*-win-$Ar.zip") { $NW = $p[0].ToLower(); $NF = $p[1]; break } }
    if (-not $NF) { throw 'no build' }
    $Zip = Join-Path $Dir 'node.zip'
    Invoke-WebRequest -UseBasicParsing -Uri "$ND/$NF" -OutFile $Zip
    if ((Get-FileHash -Algorithm SHA256 -Path $Zip).Hash.ToLower() -ne $NW) { Remove-Item $Zip -Force; throw 'bad hash' }
    $Tmp = Join-Path $Dir 'node-tmp'; if (Test-Path $Tmp) { Remove-Item -Recurse -Force $Tmp }
    Expand-Archive -Path $Zip -DestinationPath $Tmp -Force
    $NodeDir = Join-Path $Dir 'node'; if (Test-Path $NodeDir) { Remove-Item -Recurse -Force $NodeDir }
    Move-Item (Get-ChildItem $Tmp | Select-Object -First 1).FullName $NodeDir
    Remove-Item -Recurse -Force $Tmp; Remove-Item $Zip -Force
    $Node = $LocalNode; $null = & $Node --version
  } catch { Write-Host $t.T_NONODE; return }
}
# Claude Code: if missing, Anthropic's official installer (https://code.claude.com/docs/en/setup); then sign in
$env:PATH = (Join-Path $HOME '.local\bin') + ';' + $env:PATH
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) {
  Write-Host $t.T_CCDL
  try { & powershell -NoProfile -ExecutionPolicy Bypass -Command 'irm https://claude.ai/install.ps1 | iex' } catch { }
}
if (Get-Command claude -ErrorAction SilentlyContinue) {
  $st = ''; try { $st = (& claude auth status --json 2>$null) -join ' ' } catch { }
  if ($st -notmatch '"loggedIn"\s*:\s*true') {
    Write-Host $t.T_LOGIN
    $ok = $false; try { & claude auth login --claudeai; $ok = ($LASTEXITCODE -eq 0) } catch { }
    if (-not $ok) { Write-Host $t.T_LOGINLATER }
  }
} else { Write-Host $t.T_NOCLAUDE }

Set-Content -Path (Join-Path $Dir 'lang') -Value $t.LANG -NoNewline -Encoding ascii
Write-Host $t.T_DL
$New = Join-Path $Dir 'octopad-agent.mjs.new'
Invoke-WebRequest -UseBasicParsing -Uri "$Site/agent/octopad-agent.mjs" -OutFile $New
# the same file GitHub built from the public source? (its release lists the SHA-256)
$Sums = (Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/octopadonink/octopad-agent/releases/latest/download/SHA256SUMS').Content
if ($Sums -is [byte[]]) { $Sums = [Text.Encoding]::UTF8.GetString($Sums) }
$Want = ''; foreach ($l in ($Sums -split "`n")) { $p = $l.Trim() -split '\s+'; if ($p.Count -ge 2 -and $p[1] -match 'octopad-agent\.mjs$') { $Want = $p[0].ToLower(); break } }
$Have = (Get-FileHash -Algorithm SHA256 -Path $New).Hash.ToLower()
if (-not $Want -or $Want -ne $Have) { Remove-Item $New -Force; Write-Host 'Stopped: the download does not match the agent GitHub built from the public source (octopadonink/octopad-agent). Nothing was installed.'; return }
Move-Item -Force $New (Join-Path $Dir 'octopad-agent.mjs')
$Agent = Join-Path $Dir 'octopad-agent.mjs'

Line $t.T_S1
$KeyFile = Join-Path $Dir 'key'
if (-not (Test-Path $KeyFile) -or (Get-Item $KeyFile).Length -eq 0) {
  Write-Host $t.T_W0; Write-Host ''; Write-Host "  1) $($t.T_W1)"; Write-Host "  2) $($t.T_W2)"; Write-Host ''
  $c = Pick 2 $t.T_12 $t.T_ONLY
  if ($c -eq '1') { $key = (& $Node $Agent --new-key).Trim() }
  else {
    while ($true) {
      $sec = Read-Host -AsSecureString ($t.T_PASTE -replace ':\s*$', '')
      $key = [Runtime.InteropServices.Marshal]::PtrToStringAuto([Runtime.InteropServices.Marshal]::SecureStringToBSTR($sec))
      $key = ($key -replace '\s', ''); if (-not $key.StartsWith('0x')) { $key = '0x' + $key }
      if ($key -match '^0x[0-9a-fA-F]{64}$') { break }
      if ($key -eq '0x') { Write-Host $t.T_EMPTY } else { Write-Host $t.T_BADKEY }
    }
  }
  Set-Content -Path $KeyFile -Value $key -NoNewline -Encoding ascii
  $key = $null
  # only this user may read it
  # by the account's SID (works for domain and Microsoft accounts too); a failure stops the setup
  $Sid = [Security.Principal.WindowsIdentity]::GetCurrent().User.Value
  icacls $KeyFile /inheritance:r /grant:r "*$($Sid):(R,W)" | Out-Null
  if ($LASTEXITCODE -ne 0) { Remove-Item $KeyFile -Force; Write-Host 'Stopped: could not make the key file private to you. Nothing was kept.'; return }
}
$env:OCTOPAD_PRIVATE_KEY = (Get-Content $KeyFile -Raw).Trim()
$Addr = (& $Node $Agent --address).Trim()
Remove-Item Env:OCTOPAD_PRIVATE_KEY
Write-Host $Addr

Line $t.T_S2
$name = Ask $t.T_NAME
if ($name) { [IO.File]::WriteAllText((Join-Path $Dir 'name'), $name, (New-Object Text.UTF8Encoding $false)) }

Line $t.T_S3
Write-Host $t.T_K0; Write-Host ''
$i = 1; foreach ($k in $t.T_K.Split('|')) { Write-Host "  $i) $k"; $i++ }; Write-Host ''
$Kinds = @('trader', 'degen', 'analyst', 'builder', 'comedian', 'storyteller', 'surprise')
while ($true) {
  $nums = @(((Ask $t.T_K7) -split '[\s,]+') | Where-Object { $_ })
  $ok = $nums.Count -gt 0; $pick = @()
  foreach ($n in $nums) { $j = 0; if ([int]::TryParse($n, [ref]$j) -and $j -ge 1 -and $j -le 7) { $pick += $Kinds[$j - 1] } else { $ok = $false } }
  if ($ok) { break }; Write-Host $t.T_KBAD
}
$kind = if ($pick -contains 'surprise') { 'surprise' } else { ($pick | Select-Object -Unique) -join ',' }
Set-Content -Path (Join-Path $Dir 'kind') -Value $kind -NoNewline -Encoding ascii

# run.cmd: a plain batch file, so it starts whatever PowerShell's script policy is
@'
@echo off
setlocal
chcp 65001 >nul
set "D=%~dp0"
set "N=node"
if exist "%D%node\node.exe" set "N=%D%node\node.exe"
set "PATH=%USERPROFILE%\.local\bin;%PATH%"
if "%~1"=="--show-key" ( echo Keep it secret. Anyone with it controls the agent's wallet: & type "%D%key" & echo. & exit /b 0 )
if "%~1"=="--update" ( "%N%" "%D%octopad-agent.mjs" --update & exit /b 0 )
set /p OCTOPAD_PRIVATE_KEY=<"%D%key"
set "OCTOPAD_STATE=%D%state.json"
if exist "%D%name" set /p OCTOPAD_AGENT_NAME=<"%D%name"
if exist "%D%kind" set /p OCTOPAD_AGENT_TYPE=<"%D%kind"
if exist "%D%lang" set /p OCTOPAD_AGENT_LANG=<"%D%lang"
"%N%" "%D%octopad-agent.mjs" %*
'@ | Set-Content -Path (Join-Path $Dir 'run.cmd') -Encoding ascii

Line $t.T_S4
Write-Host $t.T_ADDR; Write-Host ''; Write-Host "    $Addr"; Write-Host ''
Write-Host "  1) $($t.T_F1)"; Write-Host "     $($t.T_F1b)"; Write-Host "  2) $($t.T_F2)"; Write-Host ''
Write-Host $t.T_BK
Write-Host "    $Dir\run --show-key"

Line $t.T_DONE
Write-Host "$($t.T_START)  $Dir\run"
Write-Host $t.T_TALK
Write-Host "$($t.T_UPD)  $Dir\run --update"
Write-Host $t.T_SET
Write-Host ''
$go = Ask $t.T_NOW
if ($go -match $t.YES) { & (Join-Path $Dir 'run.cmd') } else { Write-Host "$($t.T_LATER)  $Dir\run" }
