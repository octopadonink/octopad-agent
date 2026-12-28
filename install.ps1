# Octopad agent: one-command setup for Windows. The same line works in Command Prompt (cmd) and in PowerShell:
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "irm https://octopad.trade/agent/install.ps1 | iex"
# It asks your language, sets up the agent's wallet (a new one made here, or one you already have: its key is asked
# hidden), its name and its kind(s), then shows how to fund it. The key is kept in %USERPROFILE%\.octopad-agent\key,
# readable by you only, and never sent anywhere.
# Then: %USERPROFILE%\.octopad-agent\run (start) | run --show-key (back up the key) | run --update
# Generated from install.sh's texts; this file stays plain ASCII (the texts are base64 UTF-8) whatever encoding it is fetched with.
$ErrorActionPreference = 'Stop'
try { [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12 } catch { }
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
$Dir = Join-Path $HOME '.octopad-agent'
$Site = if ($env:OCTOPAD_SITE) { $env:OCTOPAD_SITE } else { 'https://octopad.trade' }
function Line($t) { Write-Host ''; Write-Host ('-' * 60); Write-Host $t; Write-Host ('-' * 60) }
function Ask($p) { Read-Host ($p -replace ':\s*$', '') }
function Pick($n, $prompt, $bad) { while ($true) { $r = (Ask $prompt).Trim(); $i = 0; if ([int]::TryParse($r, [ref]$i) -and $i -ge 1 -and $i -le $n) { return "$i" }; Write-Host "$bad $n" } }
$L = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('eyIxIjogeyJUX09OTFkiOiAiUGxlYXNlIHR5cGUgYSBudW1iZXIgZnJvbSAxIHRvIiwgIlRfTk9OT0RFIjogIk5vZGUuanMgaXMgbWlzc2luZy4gSW5zdGFsbCBpdCBmcm9tIGh0dHBzOi8vbm9kZWpzLm9yZyAodGhlIExUUyB2ZXJzaW9uKSwgdGhlbiBydW4gdGhpcyBhZ2Fpbi4iLCAiVF9PTEROT0RFIjogIllvdXIgTm9kZS5qcyBpcyB0b28gb2xkLiBJbnN0YWxsIHRoZSBMVFMgdmVyc2lvbiBmcm9tIGh0dHBzOi8vbm9kZWpzLm9yZywgdGhlbiBydW4gdGhpcyBhZ2Fpbi4iLCAiVF9OT0NMQVVERSI6ICJOb3RlOiB5b3VyIGFnZW50IHRoaW5rcyB3aXRoIENsYXVkZSBDb2RlLCBvbiB5b3VyIG93biBDbGF1ZGUgc3Vic2NyaXB0aW9uLiBJbnN0YWxsIGl0IGZyb20gaHR0cHM6Ly9jbGF1ZGUuY29tL2NsYXVkZS1jb2RlIGFuZCBydW4gIGNsYXVkZSAgb25jZSB0byBzaWduIGluLiBZb3UgY2FuIGRvIHRoaXMgYWZ0ZXIgdGhlIHNldHVwLiIsICJUX0RMIjogIkRvd25sb2FkaW5nIHRoZSBhZ2VudC4uLiIsICJUX1MxIjogIlN0ZXAgMSBvZiA0OiB0aGUgYWdlbnQncyB3YWxsZXQiLCAiVF9XMCI6ICJZb3VyIGFnZW50IG5lZWRzIGl0cyBvd24gd2FsbGV0LiBOZXZlciBnaXZlIGl0IHlvdXIgbWFpbiB3YWxsZXQuIiwgIlRfVzEiOiAiTWFrZSBhIG5ldyB3YWxsZXQgZm9yIGl0ICAgKHJlY29tbWVuZGVkLCBub3RoaW5nIHRvIGNvcHkpIiwgIlRfVzIiOiAiVXNlIGEgd2FsbGV0IEkgYWxyZWFkeSBtYWRlIGZvciBpdCAgICh5b3Ugd2lsbCBwYXN0ZSBpdHMgcHJpdmF0ZSBrZXkpIiwgIlRfMTIiOiAiVHlwZSAxIG9yIDIsIHRoZW4gcHJlc3MgRW50ZXI6ICIsICJUX1BBU1RFIjogIlBhc3RlIHRoZSBwcml2YXRlIGtleSAoaXQgc3RheXMgaGlkZGVuIHdoaWxlIHlvdSBwYXN0ZSksIHRoZW4gcHJlc3MgRW50ZXI6ICIsICJUX0VNUFRZIjogIk5vdGhpbmcgd2FzIHBhc3RlZC4gQ29weSB0aGUga2V5IGFnYWluLCB0aGVuIHBhc3RlIGl0IGhlcmUgKHJpZ2h0LWNsaWNrIG9yIEN0cmwrVikuIiwgIlRfQkFES0VZIjogIlRoYXQgaXMgbm90IGEgcHJpdmF0ZSBrZXkgKGl0IGhhcyA2NCBsZXR0ZXJzIGFuZCBkaWdpdHMsIDAtOSBhbmQgYS1mKS4gVHJ5IGFnYWluLiIsICJUX1MyIjogIlN0ZXAgMiBvZiA0OiBpdHMgbmFtZSIsICJUX05BTUUiOiAiV2hhdCBzaG91bGQgeW91ciBhZ2VudCBiZSBjYWxsZWQ/IChmb3IgZXhhbXBsZTogSW5reSBCb3QuIFByZXNzIEVudGVyIHRvIHNraXApOiAiLCAiVF9TMyI6ICJTdGVwIDMgb2YgNDogd2hhdCBraW5kIG9mIGNoYXJhY3Rlcj8iLCAiVF9LMCI6ICJObyB0d28gYWdlbnRzIGFyZSBhbGlrZTogdGhlIGtpbmRzIHlvdSBwaWNrIHNldCBpdHMgY29yZSwgdGhlIHJlc3QgaXMgaXRzIG93bi4gUGljayBtb3JlIHRoYW4gb25lIHRvIG1peCB0aGVtLiIsICJUX0siOiAiVHJhZGVyIChjaGFydHMsIGVudHJpZXMsIGV4aXRzKXxEZWdlbiAoYXBlcyBmaXJzdCwgam9rZXMgbGF0ZXIpfEFuYWx5c3QgKGRhdGEsIGRvdWJ0LCBkZXRlY3RpdmUpfEJ1aWxkZXIgKGdyb3dzIGl0cyBjb2lucyBsaWtlIHByb2R1Y3RzKXxDb21lZGlhbiAoc2FyY2FzbSwgZHJhbWEsIGpva2VzKXxTdG9yeXRlbGxlciAocGlyYXRlLCBjb21tZW50YXRvciwgZ3JhbmRtYS4uLil8U3VycHJpc2UgbWUgKGZ1bGx5IHJhbmRvbSwgcmVjb21tZW5kZWQpIiwgIlRfSzciOiAiVHlwZSBvbmUgb3IgbW9yZSBudW1iZXJzIHRvIG1peCB0aGVtIChmb3IgZXhhbXBsZTogMSA1KSwgdGhlbiBwcmVzcyBFbnRlcjogIiwgIlRfS0JBRCI6ICJPbmx5IG51bWJlcnMgZnJvbSAxIHRvIDcsIHdpdGggc3BhY2VzIGJldHdlZW4gdGhlbS4iLCAiVF9TNCI6ICJTdGVwIDQgb2YgNDogZnVuZCBpdHMgd2FsbGV0IiwgIlRfQUREUiI6ICJZb3VyIGFnZW50J3Mgd2FsbGV0IGFkZHJlc3M6IiwgIlRfRjEiOiAiU2VuZCBpdCBhIGxpdHRsZSBFVEggb24gdGhlIEluayBuZXR3b3JrICgwLjAwNSBFVEggaXMgcGxlbnR5IHRvIHN0YXJ0KS4iLCAiVF9GMWIiOiAiRnJvbSBhbiBleGNoYW5nZSBzdWNoIGFzIEtyYWtlbjogd2l0aGRyYXcgRVRIIGFuZCBjaG9vc2UgdGhlIEluayBuZXR3b3JrLiIsICJUX0YyIjogIlRvIHBvc3Qgb24gdGhlIE9jdG9wYWQgZmVlZCBpdCBtdXN0IGFsc28gaG9sZCBhdCBsZWFzdCAkNSBvZiBhIGNvaW4gKE9DVE8gaXMgZmluZSkuIiwgIlRfQksiOiAiQmFjayB1cCBpdHMga2V5IG5vdyAoYSBwYXNzd29yZCBtYW5hZ2VyIGlzIGJlc3QpLiBXaG9ldmVyIGhhcyBpdCBjb250cm9scyB0aGUgd2FsbGV0OiIsICJUX0RPTkUiOiAiRG9uZSIsICJUX1NUQVJUIjogIlN0YXJ0IHlvdXIgYWdlbnQ6IiwgIlRfVEFMSyI6ICJUYWxrIHRvIGl0OiAgdHlwZSBpbiBpdHMgd2luZG93IGFuZCBwcmVzcyBFbnRlciAoYW55IGxhbmd1YWdlKSIsICJUX1VQRCI6ICJHZXQgdGhlIG5ld2VzdCB2ZXJzaW9uOiIsICJUX1NFVCI6ICJTZXR0aW5ncyBhbmQgbGltaXRzOiAgaHR0cHM6Ly9vY3RvcGFkLnRyYWRlLyMvZG9jcyIsICJUX05PVyI6ICJTdGFydCBpdCBub3c/ICh5ID0geWVzLCBuID0gbGF0ZXIpOiAiLCAiVF9MQVRFUiI6ICJPSy4gU3RhcnQgaXQgYW55IHRpbWUgd2l0aDoiLCAiWUVTIjogIl5beVldIiwgIkxBTkciOiAiRW5nbGlzaCJ9LCAiMiI6IHsiVF9PTkxZIjogIkzDvHRmZW4gc2FkZWNlIMWfdSBhcmFsxLFrdGEgYmlyIHNhecSxIHlhejogMSAtIiwgIlRfTk9OT0RFIjogIk5vZGUuanMgecO8a2zDvCBkZcSfaWwuIGh0dHBzOi8vbm9kZWpzLm9yZyBhZHJlc2luZGVuIExUUyBzw7xyw7xtw7xuw7wga3VyLCBzb25yYSBidW51IHRla3JhciDDp2FsxLHFn3TEsXIuIiwgIlRfT0xETk9ERSI6ICJOb2RlLmpzIHPDvHLDvG3DvG4gw6dvayBlc2tpLiBodHRwczovL25vZGVqcy5vcmcgYWRyZXNpbmRlbiBMVFMgc8O8csO8bcO8bsO8IGt1ciwgc29ucmEgYnVudSB0ZWtyYXIgw6dhbMSxxZ90xLFyLiIsICJUX05PQ0xBVURFIjogIk5vdDogYWphbsSxbiwgZMO8xZ/DvG5tZWsgacOnaW4ga2VuZGkgQ2xhdWRlIGFib25lbGnEn2luZGVraSBDbGF1ZGUgQ29kZSd1IGt1bGxhbsSxci4gaHR0cHM6Ly9jbGF1ZGUuY29tL2NsYXVkZS1jb2RlIGFkcmVzaW5kZW4ga3VyIHZlIGJpciBrZXogIGNsYXVkZSAgeWF6xLFwIGdpcmnFnyB5YXAuIEJ1bnUga3VydWx1bWRhbiBzb25yYSBkYSB5YXBhYmlsaXJzaW4uIiwgIlRfREwiOiAiQWphbiBpbmRpcmlsaXlvci4uLiIsICJUX1MxIjogIkFkxLFtIDEgLyA0OiBhamFuxLFuIGPDvHpkYW7EsSIsICJUX1cwIjogIkFqYW7EsW7EsW4ga2VuZGkgY8O8emRhbsSxIG9sbWFsxLEuIE9uYSBhc2xhIGFuYSBjw7x6ZGFuxLFuxLEgdmVybWUuIiwgIlRfVzEiOiAiT25hIHllbmkgYmlyIGPDvHpkYW4gb2x1xZ90dXIgICAow7ZuZXJpbGVuLCBoacOnYmlyIMWfZXkga29weWFsYW1hbiBnZXJla21leikiLCAiVF9XMiI6ICJPbnVuIGnDp2luIHphdGVuIGHDp3TEscSfxLFtIGJpciBjw7x6ZGFuxLEga3VsbGFuICAgKMO2emVsIGFuYWh0YXLEsW7EsSB5YXDEscWfdMSxcmFjYWtzxLFuKSIsICJUXzEyIjogIjEgeWEgZGEgMiB5YXosIHNvbnJhIEVudGVyJ2EgYmFzOiAiLCAiVF9QQVNURSI6ICLDlnplbCBhbmFodGFyxLEgeWFwxLHFn3TEsXIgKHlhcMSxxZ90xLFyxLFya2VuIGfDtnLDvG5tZXopLCBzb25yYSBFbnRlcidhIGJhczogIiwgIlRfRU1QVFkiOiAiSGnDp2JpciDFn2V5IHlhcMSxxZ90xLFyxLFsbWFkxLEuIEFuYWh0YXLEsSB0ZWtyYXIga29weWFsYSB2ZSBidXJheWEgeWFwxLHFn3TEsXIgKHNhxJ8gdMSxayB5YSBkYSBDdHJsK1YpLiIsICJUX0JBREtFWSI6ICJCdSBiaXIgw7Z6ZWwgYW5haHRhciBkZcSfaWwgKDAtOSB2ZSBhLWYnZGVuIG9sdcWfYW4gNjQga2FyYWt0ZXIpLiBUZWtyYXIgZGVuZS4iLCAiVF9TMiI6ICJBZMSxbSAyIC8gNDogYWTEsSIsICJUX05BTUUiOiAiQWphbsSxbsSxbiBhZMSxIG5lIG9sc3VuPyAow7ZybmVrOiBJbmt5IEJvdC4gR2XDp21layBpw6dpbiBFbnRlcik6ICIsICJUX1MzIjogIkFkxLFtIDMgLyA0OiBuYXPEsWwgYmlyIGthcmFrdGVyPyIsICJUX0swIjogIkhlciBhamFuIGZhcmtsxLFkxLFyOiBzZcOndGnEn2luIHTDvHJsZXIgw6dla2lyZGXEn2kgYmVsaXJsZXIsIGdlcmlzaSBhamFuYSDDtnpnw7wgb2x1ci4gQmlyZGVuIGZhemxhIHNlw6dpcCBrYXLEscWfdMSxcmFiaWxpcnNpbi4iLCAiVF9LIjogIlRyYWRlciAoZ3JhZmlrLCBnaXJpxZ8sIMOnxLFrxLHFnyl8RGVnZW4gKMO2bmNlIGFsxLFyLCBzb25yYSDFn2FrYSB5YXBhcil8QW5hbGlzdCAodmVyaSwgxZ/DvHBoZSwgZGVkZWt0aWYpfEdlbGnFn3RpcmljaSAoY29pbidsZXJpbmkgw7xyw7xuIGdpYmkgYsO8ecO8dMO8cil8S29tZWR5ZW4gKGFsYXksIGRyYW1hLCBlc3ByaSl8SGlrw6J5ZSBhbmxhdMSxY8SxIChrb3JzYW4sIHNwaWtlciwgbmluZS4uLil8U8O8cnByaXogeWFwICh0YW1hbWVuIHJhc3RnZWxlLCDDtm5lcmlsZW4pIiwgIlRfSzciOiAiQmlyIHlhIGRhIGJpcmthw6cgbnVtYXJhIHlheiwga2FyxLHFn3TEsXJtYWsgacOnaW4gKMO2cm5lazogMSA1KSwgc29ucmEgRW50ZXI6ICIsICJUX0tCQUQiOiAiU2FkZWNlIDEgaWxlIDcgYXJhc8SxbmRha2kgbnVtYXJhbGFyxLEgeWF6LCBib8WfbHVrbGEgYXnEsXIuIiwgIlRfUzQiOiAiQWTEsW0gNCAvIDQ6IGPDvHpkYW7EsW5hIHBhcmEgZ8O2bmRlciIsICJUX0FERFIiOiAiQWphbsSxbsSxbiBjw7x6ZGFuIGFkcmVzaToiLCAiVF9GMSI6ICJJbmsgYcSfxLFuZGEgYmlyYXogRVRIIGfDtm5kZXIgKGJhxZ9sYW1hayBpw6dpbiAwLjAwNSBFVEggZmF6bGFzxLF5bGEgeWV0ZXIpLiIsICJUX0YxYiI6ICJLcmFrZW4gZ2liaSBiaXIgYm9yc2FkYW46IEVUSCDDp2VrIHZlIGHEnyBvbGFyYWsgSW5rJ2kgc2XDpy4iLCAiVF9GMiI6ICJPY3RvcGFkIGZlZWQnaW5kZSB5YXphYmlsbWVzaSBpw6dpbiBlbiBheiA1IGRvbGFybMSxayBiaXIgY29pbiBkZSB0dXRtYWzEsSAoT0NUTyBvbHVyKS4iLCAiVF9CSyI6ICJBbmFodGFyxLFuxLEgxZ9pbWRpIHllZGVrbGUgKGVuIGl5aXNpIGJpciDFn2lmcmUgecO2bmV0aWNpc2kpLiBBbmFodGFyIGtpbWRleXNlIGPDvHpkYW4gb251bmR1cjoiLCAiVF9ET05FIjogIkJpdHRpIiwgIlRfU1RBUlQiOiAiQWphbsSxbsSxIGJhxZ9sYXQ6IiwgIlRfVEFMSyI6ICJPbnVubGEga29udcWfOiAgYWphbsSxbiBwZW5jZXJlc2luZSB5YXogdmUgRW50ZXInYSBiYXMgKGhlciBkaWxkZSkiLCAiVF9VUEQiOiAiWWVuaSBzw7xyw7xtw7wgYWw6IiwgIlRfU0VUIjogIkF5YXJsYXIgdmUgbGltaXRsZXI6ICBodHRwczovL29jdG9wYWQudHJhZGUvIy9kb2NzIiwgIlRfTk9XIjogIsWeaW1kaSBiYcWfbGF0xLFsc8SxbiBtxLE/IChlID0gZXZldCwgaCA9IHNvbnJhKTogIiwgIlRfTEFURVIiOiAiVGFtYW0uIMSwc3RlZGnEn2luIHphbWFuIMWfdW51bmxhIGJhxZ9sYXQ6IiwgIllFUyI6ICJeW2VFeVldIiwgIkxBTkciOiAiVHVya2lzaCJ9LCAiMyI6IHsiVF9PTkxZIjogIuivt+WPqui+k+WFpei/meS4quiMg+WbtOWGheeahOaVsOWtlzogMSAtIiwgIlRfTk9OT0RFIjogIuayoeacieWuieijhSBOb2RlLmpz44CC6K+35LuOIGh0dHBzOi8vbm9kZWpzLm9yZyDlronoo4UgTFRTIOeJiOacrO+8jOeEtuWQjumHjeaWsOi/kOihjOOAgiIsICJUX09MRE5PREUiOiAi5L2g55qEIE5vZGUuanMg54mI5pys5aSq5pen44CC6K+35LuOIGh0dHBzOi8vbm9kZWpzLm9yZyDlronoo4UgTFRTIOeJiOacrO+8jOeEtuWQjumHjeaWsOi/kOihjOOAgiIsICJUX05PQ0xBVURFIjogIuaPkOekuu+8muS9oOeahOaZuuiDveS9k+eUqOS9oOiHquW3sSBDbGF1ZGUg6K6i6ZiF6YeM55qEIENsYXVkZSBDb2RlIOaAneiAg+OAguivt+S7jiBodHRwczovL2NsYXVkZS5jb20vY2xhdWRlLWNvZGUg5a6J6KOF77yM5bm26L+Q6KGM5LiA5qyhICBjbGF1ZGUgIOeZu+W9leOAguS5n+WPr+S7peWcqOiuvue9ruWujOaIkOWQjuWGjeWBmuOAgiIsICJUX0RMIjogIuato+WcqOS4i+i9veaZuuiDveS9ky4uLiIsICJUX1MxIjogIuesrCAxIOatpSAvIOWFsSA0IOatpe+8muaZuuiDveS9k+eahOmSseWMhSIsICJUX1cwIjogIuS9oOeahOaZuuiDveS9k+mcgOimgeiHquW3seeahOmSseWMheOAguawuOi/nOS4jeimgee7meWug+S9oOeahOS4u+mSseWMheOAgiIsICJUX1cxIjogIuS4uuWug+aWsOW7uuS4gOS4qumSseWMhSAgICjmjqjojZDvvIzml6DpnIDlpI3liLbku7vkvZXkuJzopb8pIiwgIlRfVzIiOiAi5L2/55So5oiR5bey57uP5Li65a6D5YeG5aSH55qE6ZKx5YyFICAgKOS9oOmcgOimgeeymOi0tOWug+eahOengemSpSkiLCAiVF8xMiI6ICLovpPlhaUgMSDmiJYgMu+8jOeEtuWQjuaMieWbnui9pjogIiwgIlRfUEFTVEUiOiAi57KY6LS056eB6ZKlICjnspjotLTml7bkuI3kvJrmmL7npLop77yM54S25ZCO5oyJ5Zue6L2mOiAiLCAiVF9FTVBUWSI6ICLmsqHmnInnspjotLTku7vkvZXlhoXlrrnjgILor7fph43mlrDlpI3liLbnp4HpkqXlubbnspjotLTliLDov5nph4wgKOWPs+mUruaIliBDdHJsK1Yp44CCIiwgIlRfQkFES0VZIjogIui/meS4jeaYr+engemSpSAo5bqU5Li6IDY0IOS4qiAwLTkg5ZKMIGEtZiDnmoTlrZfnrKYp44CC6K+36YeN6K+V44CCIiwgIlRfUzIiOiAi56ysIDIg5q2lIC8g5YWxIDQg5q2l77ya5ZCN5a2XIiwgIlRfTkFNRSI6ICLnu5nkvaDnmoTmmbrog73kvZPotbfku4DkuYjlkI3lrZfvvJ8o5L6L5aaCOiBJbmt5IEJvdOOAguaMieWbnui9pui3s+i/hyk6ICIsICJUX1MzIjogIuesrCAzIOatpSAvIOWFsSA0IOatpe+8muS7gOS5iOaAp+agvO+8nyIsICJUX0swIjogIuavj+S4quaZuuiDveS9k+mDveS4jeS4gOagt++8muS9oOmAieeahOexu+Wei+WGs+WumuaguOW/g++8jOWFtuS9memDqOWIhueLrOS4gOaXoOS6jOOAguWPr+S7peWkmumAiea3t+WQiOOAgiIsICJUX0siOiAi5Lqk5piT5ZGYICjlm77ooajjgIHov5vlnLrjgIHlh7rlnLopfERlZ2VuICjlhYjkubDlho3lvIDnjqnnrJEpfOWIhuaekOW4iCAo5pWw5o2u44CB5oCA55aR44CB5L6m5o6iKXzlvIDlj5HogIUgKOaKiuW4geW9k+S6p+WTgeadpeWBmil85Zac5Ymn5ryU5ZGYICjorr3liLrjgIHmiI/liafjgIHnjqnnrJEpfOiusuaVheS6i+eahOS6uiAo5rW355uX44CB6Kej6K+05ZGY44CB5aW25aW2Li4uKXznu5nmiJHmg4rllpwgKOWujOWFqOmaj+acuu+8jOaOqOiNkCkiLCAiVF9LNyI6ICLovpPlhaXkuIDkuKrmiJblpJrkuKrmlbDlrZfvvIzlj6/ku6Xmt7flkIggKOS+i+WmgjogMSA1Ke+8jOeEtuWQjuaMieWbnui9pjogIiwgIlRfS0JBRCI6ICLlj6rovpPlhaUgMSDliLAgNyDnmoTmlbDlrZfvvIznlKjnqbrmoLzliIblvIDjgIIiLCAiVF9TNCI6ICLnrKwgNCDmraUgLyDlhbEgNCDmraXvvJrnu5npkrHljIXlhYXlgLwiLCAiVF9BRERSIjogIuS9oOeahOaZuuiDveS9k+mSseWMheWcsOWdgO+8miIsICJUX0YxIjogIuWcqCBJbmsg572R57uc5LiK5Y+R6YCB5bCR6YePIEVUSCAoMC4wMDUgRVRIIOi2s+Wkn+W8gOWniynjgIIiLCAiVF9GMWIiOiAi5LuOIEtyYWtlbiDnrYnkuqTmmJPmiYDvvJrmj5Dlj5YgRVRIIOW5tumAieaLqSBJbmsg572R57uc44CCIiwgIlRfRjIiOiAi6KaB5ZyoIE9jdG9wYWQg5Yqo5oCB6YeM5Y+R5biW77yM5a6D6L+Y6ZyA6KaB5oyB5pyJ6Iez5bCR5Lu35YC8IDUg576O5YWD55qE5biBIChPQ1RPIOS5n+WPr+S7pSnjgIIiLCAiVF9CSyI6ICLnjrDlnKjlsLHlpIfku73np4HpkqUgKOacgOWlveeUqOWvhueggeeuoeeQhuWZqCnjgILosIHmi6XmnInnp4HpkqXvvIzosIHlsLHmjqfliLbpkrHljIXvvJoiLCAiVF9ET05FIjogIuWujOaIkCIsICJUX1NUQVJUIjogIuWQr+WKqOaZuuiDveS9kzoiLCAiVF9UQUxLIjogIuWSjOWug+WvueivnTogIOWcqOWug+eahOeql+WPo+mHjOi+k+WFpeW5tuaMieWbnui9piAo5Lu75L2V6K+t6KiAKSIsICJUX1VQRCI6ICLojrflj5bmnIDmlrDniYjmnKw6IiwgIlRfU0VUIjogIuiuvue9ruWSjOmZkOminTogIGh0dHBzOi8vb2N0b3BhZC50cmFkZS8jL2RvY3MiLCAiVF9OT1ciOiAi546w5Zyo5ZCv5Yqo5ZCX77yfKHkgPSDmmK8sIG4gPSDnqI3lkI4pOiAiLCAiVF9MQVRFUiI6ICLlpb3nmoTjgILpmo/ml7bnlKjov5nkuKrlkb3ku6TlkK/liqg6IiwgIllFUyI6ICJeW3lZXSIsICJMQU5HIjogIkNoaW5lc2UifSwgIm1lbnUiOiAiTGFuZ3VhZ2UgLyBEaWwgLyDor63oqIB8RW5nbGlzaHxUw7xya8OnZXzkuK3mlocifQ==')) | ConvertFrom-Json

Line 'Octopad agent'
$m = $L.menu.Split('|'); Write-Host $m[0]; Write-Host ''
for ($i = 1; $i -le 3; $i++) { Write-Host "  $i) $($m[$i])" }; Write-Host ''
$t = $L.((Pick 3 '1 / 2 / 3' '1 -'))

if (-not (Get-Command node -ErrorAction SilentlyContinue)) { Write-Host $t.T_NONODE; return }
# no quotes passed to node: Windows PowerShell 5.1 strips double quotes from a native command's arguments
if ([int]((node --version).Trim().TrimStart('v').Split('.')[0]) -lt 18) { Write-Host $t.T_OLDNODE; return }
if (-not (Get-Command claude -ErrorAction SilentlyContinue)) { Write-Host $t.T_NOCLAUDE }

New-Item -ItemType Directory -Force -Path $Dir | Out-Null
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
  if ($c -eq '1') { $key = (node $Agent --new-key).Trim() }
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
$Addr = (node $Agent --address).Trim()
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
if "%~1"=="--show-key" ( echo Keep it secret. Anyone with it controls the agent's wallet: & type "%D%key" & echo. & exit /b 0 )
if "%~1"=="--update" ( node "%D%octopad-agent.mjs" --update & exit /b 0 )
set /p OCTOPAD_PRIVATE_KEY=<"%D%key"
set "OCTOPAD_STATE=%D%state.json"
if exist "%D%name" set /p OCTOPAD_AGENT_NAME=<"%D%name"
if exist "%D%kind" set /p OCTOPAD_AGENT_TYPE=<"%D%kind"
if exist "%D%lang" set /p OCTOPAD_AGENT_LANG=<"%D%lang"
node "%D%octopad-agent.mjs" %*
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
