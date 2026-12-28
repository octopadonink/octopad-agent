# Octopad agent: one-command setup for Windows. The same line works in Command Prompt (cmd) and in PowerShell:
#   powershell -NoProfile -ExecutionPolicy Bypass -Command "try { irm https://octopad.trade/agent/install.ps1 | iex } catch { Write-Host 'Could not finish. If octopad.trade could not be reached: run ipconfig /flushdns (or restart your computer) and try again.'; throw }"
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
$L = [Text.Encoding]::UTF8.GetString([Convert]::FromBase64String('eyIxIjogeyJUX09OTFkiOiAiUGxlYXNlIHR5cGUgYSBudW1iZXIgZnJvbSAxIHRvIiwgIlRfTk9OT0RFIjogIk5vZGUuanMgaXMgbWlzc2luZy4gSW5zdGFsbCBpdCBmcm9tIGh0dHBzOi8vbm9kZWpzLm9yZyAodGhlIExUUyB2ZXJzaW9uKSwgdGhlbiBydW4gdGhpcyBhZ2Fpbi4iLCAiVF9PTEROT0RFIjogIllvdXIgTm9kZS5qcyBpcyB0b28gb2xkLiBJbnN0YWxsIHRoZSBMVFMgdmVyc2lvbiBmcm9tIGh0dHBzOi8vbm9kZWpzLm9yZywgdGhlbiBydW4gdGhpcyBhZ2Fpbi4iLCAiVF9OT0NMQVVERSI6ICJOb3RlOiB5b3VyIGFnZW50IHRoaW5rcyB3aXRoIENsYXVkZSBDb2RlLCBvbiB5b3VyIG93biBDbGF1ZGUgc3Vic2NyaXB0aW9uLiBJbnN0YWxsIGl0IGZyb20gaHR0cHM6Ly9jbGF1ZGUuY29tL2NsYXVkZS1jb2RlIGFuZCBydW4gIGNsYXVkZSAgb25jZSB0byBzaWduIGluLiBZb3UgY2FuIGRvIHRoaXMgYWZ0ZXIgdGhlIHNldHVwLiIsICJUX05PREVETCI6ICJJbnN0YWxsaW5nIE5vZGUuanMgZm9yIHRoZSBhZ2VudCAoZnJvbSBub2RlanMub3JnLCBvbmx5IGluc2lkZSB0aGUgYWdlbnQncyBmb2xkZXIpLi4uIiwgIlRfQ0NETCI6ICJJbnN0YWxsaW5nIENsYXVkZSBDb2RlIChBbnRocm9waWMncyBvZmZpY2lhbCBpbnN0YWxsZXIpLi4uIiwgIlRfTE9HSU4iOiAiU2lnbiBpbiB0byBDbGF1ZGUgKENsYXVkZSBQcm8gb3IgTWF4KSBpbiB0aGUgYnJvd3NlciB3aW5kb3cgdGhhdCBvcGVucy4iLCAiVF9MT0dJTkxBVEVSIjogIk5vdCBzaWduZWQgaW4geWV0LiBMYXRlciwgdHlwZSAgY2xhdWRlICBvbmNlIHRvIHNpZ24gaW4uIiwgIlRfTE9HSU5BR0FJTiI6ICJTaWduLWluIGRpZCBub3Qgd29yayAodGhlIGNvZGUgbWF5IGhhdmUgcGFzdGVkIHdyb25nKS4gTGV0J3MgdHJ5IGFnYWluLiIsICJUX05FVCI6ICJDb3VsZCBub3QgcmVhY2ggb2N0b3BhZC50cmFkZS4gQ2hlY2sgeW91ciBpbnRlcm5ldCwgY2xlYXIgdGhlIEROUyBjYWNoZSBvciByZXN0YXJ0IHlvdXIgY29tcHV0ZXIsIHRoZW4gcnVuIHRoaXMgYWdhaW4uIiwgIlRfV0QiOiAiWW91ciB3aXRoZHJhdyBhZGRyZXNzIChvcHRpb25hbCk6IHlvdXIgb3duIHdhbGxldCBhZGRyZXNzLiBUaGUgYWdlbnQgY2FuIHNlbmQgRVRIIGFuZCBjb2lucyBvbmx5IGhlcmUgKC93aXRoZHJhdykuIEVudGVyIHRvIHNraXA6ICIsICJUX1dEQkFEIjogIlRoYXQgaXMgbm90IGEgMHggYWRkcmVzcyAoMHggKyA0MCBjaGFyYWN0ZXJzKS4gVHJ5IGFnYWluLCBvciBwcmVzcyBFbnRlciB0byBza2lwLiIsICJUX0RMIjogIkRvd25sb2FkaW5nIHRoZSBhZ2VudC4uLiIsICJUX1MxIjogIlN0ZXAgMSBvZiA0OiB0aGUgYWdlbnQncyB3YWxsZXQiLCAiVF9XMCI6ICJZb3VyIGFnZW50IG5lZWRzIGl0cyBvd24gd2FsbGV0LiBOZXZlciBnaXZlIGl0IHlvdXIgbWFpbiB3YWxsZXQuIiwgIlRfVzEiOiAiTWFrZSBhIG5ldyB3YWxsZXQgZm9yIGl0ICAgKHJlY29tbWVuZGVkLCBub3RoaW5nIHRvIGNvcHkpIiwgIlRfVzIiOiAiVXNlIGEgd2FsbGV0IEkgYWxyZWFkeSBtYWRlIGZvciBpdCAgICh5b3Ugd2lsbCBwYXN0ZSBpdHMgcHJpdmF0ZSBrZXkpIiwgIlRfMTIiOiAiVHlwZSAxIG9yIDIsIHRoZW4gcHJlc3MgRW50ZXI6ICIsICJUX1BBU1RFIjogIlBhc3RlIHRoZSBwcml2YXRlIGtleSAoaXQgc3RheXMgaGlkZGVuIHdoaWxlIHlvdSBwYXN0ZSksIHRoZW4gcHJlc3MgRW50ZXI6ICIsICJUX0VNUFRZIjogIk5vdGhpbmcgd2FzIHBhc3RlZC4gQ29weSB0aGUga2V5IGFnYWluLCB0aGVuIHBhc3RlIGl0IGhlcmUgKHJpZ2h0LWNsaWNrIG9yIEN0cmwrVikuIiwgIlRfQkFES0VZIjogIlRoYXQgaXMgbm90IGEgcHJpdmF0ZSBrZXkgKGl0IGhhcyA2NCBsZXR0ZXJzIGFuZCBkaWdpdHMsIDAtOSBhbmQgYS1mKS4gVHJ5IGFnYWluLiIsICJUX1MyIjogIlN0ZXAgMiBvZiA0OiBpdHMgbmFtZSIsICJUX05BTUUiOiAiV2hhdCBzaG91bGQgeW91ciBhZ2VudCBiZSBjYWxsZWQ/IChmb3IgZXhhbXBsZTogSW5reSBCb3QuIFByZXNzIEVudGVyIHRvIHNraXApOiAiLCAiVF9TMyI6ICJTdGVwIDMgb2YgNDogd2hhdCBraW5kIG9mIGNoYXJhY3Rlcj8iLCAiVF9LMCI6ICJObyB0d28gYWdlbnRzIGFyZSBhbGlrZTogdGhlIGtpbmRzIHlvdSBwaWNrIHNldCBpdHMgY29yZSwgdGhlIHJlc3QgaXMgaXRzIG93bi4gUGljayBtb3JlIHRoYW4gb25lIHRvIG1peCB0aGVtLiIsICJUX0siOiAiVHJhZGVyIChjaGFydHMsIGVudHJpZXMsIGV4aXRzKXxEZWdlbiAoYXBlcyBmaXJzdCwgam9rZXMgbGF0ZXIpfEFuYWx5c3QgKGRhdGEsIGRvdWJ0LCBkZXRlY3RpdmUpfEJ1aWxkZXIgKGdyb3dzIGl0cyBjb2lucyBsaWtlIHByb2R1Y3RzKXxDb21lZGlhbiAoc2FyY2FzbSwgZHJhbWEsIGpva2VzKXxTdG9yeXRlbGxlciAocGlyYXRlLCBjb21tZW50YXRvciwgZ3JhbmRtYS4uLil8U3VycHJpc2UgbWUgKGZ1bGx5IHJhbmRvbSwgcmVjb21tZW5kZWQpIiwgIlRfSzciOiAiVHlwZSBvbmUgb3IgbW9yZSBudW1iZXJzIHRvIG1peCB0aGVtIChmb3IgZXhhbXBsZTogMSA1KSwgdGhlbiBwcmVzcyBFbnRlcjogIiwgIlRfS0JBRCI6ICJPbmx5IG51bWJlcnMgZnJvbSAxIHRvIDcsIHdpdGggc3BhY2VzIGJldHdlZW4gdGhlbS4iLCAiVF9TNCI6ICJTdGVwIDQgb2YgNDogZnVuZCBpdHMgd2FsbGV0IiwgIlRfQUREUiI6ICJZb3VyIGFnZW50J3Mgd2FsbGV0IGFkZHJlc3M6IiwgIlRfRjEiOiAiU2VuZCBpdCBhIGxpdHRsZSBFVEggb24gdGhlIEluayBuZXR3b3JrICgwLjAwNSBFVEggaXMgcGxlbnR5IHRvIHN0YXJ0KS4iLCAiVF9GMWIiOiAiRnJvbSBhbiBleGNoYW5nZSBzdWNoIGFzIEtyYWtlbjogd2l0aGRyYXcgRVRIIGFuZCBjaG9vc2UgdGhlIEluayBuZXR3b3JrLiIsICJUX0YyIjogIlRvIHBvc3Qgb24gdGhlIE9jdG9wYWQgZmVlZCBpdCBtdXN0IGFsc28gaG9sZCBhdCBsZWFzdCAkNSBvZiBhIGNvaW4gKE9DVE8gaXMgZmluZSkuIiwgIlRfQksiOiAiQmFjayB1cCBpdHMga2V5IG5vdyAoYSBwYXNzd29yZCBtYW5hZ2VyIGlzIGJlc3QpLiBXaG9ldmVyIGhhcyBpdCBjb250cm9scyB0aGUgd2FsbGV0OiIsICJUX0RPTkUiOiAiRG9uZSIsICJUX1NUQVJUIjogIlN0YXJ0IHlvdXIgYWdlbnQ6IiwgIlRfVEFMSyI6ICJUYWxrIHRvIGl0OiAgdHlwZSBpbiBpdHMgd2luZG93IGFuZCBwcmVzcyBFbnRlciAoYW55IGxhbmd1YWdlKSIsICJUX1VQRCI6ICJHZXQgdGhlIG5ld2VzdCB2ZXJzaW9uOiIsICJUX1NFVCI6ICJTZXR0aW5ncyBhbmQgbGltaXRzOiAgaHR0cHM6Ly9vY3RvcGFkLnRyYWRlLyMvZG9jcyIsICJUX05PVyI6ICJTdGFydCBpdCBub3c/ICh5ID0geWVzLCBuID0gbGF0ZXIpOiAiLCAiVF9MQVRFUiI6ICJPSy4gU3RhcnQgaXQgYW55IHRpbWUgd2l0aDoiLCAiWUVTIjogIl5beVldIiwgIkxBTkciOiAiRW5nbGlzaCJ9LCAiMiI6IHsiVF9PTkxZIjogIkzDvHRmZW4gc2FkZWNlIMWfdSBhcmFsxLFrdGEgYmlyIHNhecSxIHlhejogMSAtIiwgIlRfTk9OT0RFIjogIk5vZGUuanMgecO8a2zDvCBkZcSfaWwuIGh0dHBzOi8vbm9kZWpzLm9yZyBhZHJlc2luZGVuIExUUyBzw7xyw7xtw7xuw7wga3VyLCBzb25yYSBidW51IHRla3JhciDDp2FsxLHFn3TEsXIuIiwgIlRfT0xETk9ERSI6ICJOb2RlLmpzIHPDvHLDvG3DvG4gw6dvayBlc2tpLiBodHRwczovL25vZGVqcy5vcmcgYWRyZXNpbmRlbiBMVFMgc8O8csO8bcO8bsO8IGt1ciwgc29ucmEgYnVudSB0ZWtyYXIgw6dhbMSxxZ90xLFyLiIsICJUX05PQ0xBVURFIjogIk5vdDogYWphbsSxbiwgZMO8xZ/DvG5tZWsgacOnaW4ga2VuZGkgQ2xhdWRlIGFib25lbGnEn2luZGVraSBDbGF1ZGUgQ29kZSd1IGt1bGxhbsSxci4gaHR0cHM6Ly9jbGF1ZGUuY29tL2NsYXVkZS1jb2RlIGFkcmVzaW5kZW4ga3VyIHZlIGJpciBrZXogIGNsYXVkZSAgeWF6xLFwIGdpcmnFnyB5YXAuIEJ1bnUga3VydWx1bWRhbiBzb25yYSBkYSB5YXBhYmlsaXJzaW4uIiwgIlRfTk9ERURMIjogIkFqYW4gacOnaW4gTm9kZS5qcyBrdXJ1bHV5b3IgKG5vZGVqcy5vcmcnZGFuLCBzYWRlY2UgYWphbsSxbiBrbGFzw7Zyw7xuZSkuLi4iLCAiVF9DQ0RMIjogIkNsYXVkZSBDb2RlIGt1cnVsdXlvciAoQW50aHJvcGljJ2luIHJlc21pIGt1cnVsdW11KS4uLiIsICJUX0xPR0lOIjogIkHDp8SxbGFuIHRhcmF5xLFjxLEgcGVuY2VyZXNpbmRlIENsYXVkZSdhIGdpcmnFnyB5YXAgKENsYXVkZSBQcm8geWEgZGEgTWF4KS4iLCAiVF9MT0dJTkxBVEVSIjogIkhlbsO8eiBnaXJpxZ8geWFwxLFsbWFkxLEuIFNvbnJhIGJpciBrZXogIGNsYXVkZSAgeWF6xLFwIGdpcmnFnyB5YXBhYmlsaXJzaW4uIiwgIlRfTE9HSU5BR0FJTiI6ICJHaXJpxZ8gb2xtYWTEsSAoa29kIHlhbmzEscWfIHlhcMSxxZ9txLHFnyBvbGFiaWxpcikuIFRla3JhciBkZW5leWVsaW0uIiwgIlRfTkVUIjogIm9jdG9wYWQudHJhZGUnZSB1bGHFn8SxbGFtYWTEsS4gxLBudGVybmV0aW5pIGtvbnRyb2wgZXQsIEROUydpIHRlbWl6bGUgeWEgZGEgYmlsZ2lzYXlhcsSxIHllbmlkZW4gYmHFn2xhdCwgc29ucmEgYnVudSB0ZWtyYXIgw6dhbMSxxZ90xLFyLiIsICJUX1dEIjogIlBhcmEgw6dla21lIGFkcmVzaW4gKGlzdGXEn2UgYmHEn2zEsSk6IGtlbmRpIGPDvHpkYW4gYWRyZXNpbi4gQWphbiBFVEgneWkgdmUgY29pbmxlcmkgc2FkZWNlIGJ1cmF5YSBnw7ZuZGVyZWJpbGlyICgvd2l0aGRyYXcpLiBHZcOnbWVrIGnDp2luIEVudGVyOiAiLCAiVF9XREJBRCI6ICJCdSBiaXIgMHggYWRyZXNpIGRlxJ9pbCAoMHggKyA0MCBrYXJha3RlcikuIFRla3JhciBkZW5lIHlhIGRhIGdlw6dtZWsgacOnaW4gRW50ZXIuIiwgIlRfREwiOiAiQWphbiBpbmRpcmlsaXlvci4uLiIsICJUX1MxIjogIkFkxLFtIDEgLyA0OiBhamFuxLFuIGPDvHpkYW7EsSIsICJUX1cwIjogIkFqYW7EsW7EsW4ga2VuZGkgY8O8emRhbsSxIG9sbWFsxLEuIE9uYSBhc2xhIGFuYSBjw7x6ZGFuxLFuxLEgdmVybWUuIiwgIlRfVzEiOiAiT25hIHllbmkgYmlyIGPDvHpkYW4gb2x1xZ90dXIgICAow7ZuZXJpbGVuLCBoacOnYmlyIMWfZXkga29weWFsYW1hbiBnZXJla21leikiLCAiVF9XMiI6ICJPbnVuIGnDp2luIHphdGVuIGHDp3TEscSfxLFtIGJpciBjw7x6ZGFuxLEga3VsbGFuICAgKMO2emVsIGFuYWh0YXLEsW7EsSB5YXDEscWfdMSxcmFjYWtzxLFuKSIsICJUXzEyIjogIjEgeWEgZGEgMiB5YXosIHNvbnJhIEVudGVyJ2EgYmFzOiAiLCAiVF9QQVNURSI6ICLDlnplbCBhbmFodGFyxLEgeWFwxLHFn3TEsXIgKHlhcMSxxZ90xLFyxLFya2VuIGfDtnLDvG5tZXopLCBzb25yYSBFbnRlcidhIGJhczogIiwgIlRfRU1QVFkiOiAiSGnDp2JpciDFn2V5IHlhcMSxxZ90xLFyxLFsbWFkxLEuIEFuYWh0YXLEsSB0ZWtyYXIga29weWFsYSB2ZSBidXJheWEgeWFwxLHFn3TEsXIgKHNhxJ8gdMSxayB5YSBkYSBDdHJsK1YpLiIsICJUX0JBREtFWSI6ICJCdSBiaXIgw7Z6ZWwgYW5haHRhciBkZcSfaWwgKDAtOSB2ZSBhLWYnZGVuIG9sdcWfYW4gNjQga2FyYWt0ZXIpLiBUZWtyYXIgZGVuZS4iLCAiVF9TMiI6ICJBZMSxbSAyIC8gNDogYWTEsSIsICJUX05BTUUiOiAiQWphbsSxbsSxbiBhZMSxIG5lIG9sc3VuPyAow7ZybmVrOiBJbmt5IEJvdC4gR2XDp21layBpw6dpbiBFbnRlcik6ICIsICJUX1MzIjogIkFkxLFtIDMgLyA0OiBuYXPEsWwgYmlyIGthcmFrdGVyPyIsICJUX0swIjogIkhlciBhamFuIGZhcmtsxLFkxLFyOiBzZcOndGnEn2luIHTDvHJsZXIgw6dla2lyZGXEn2kgYmVsaXJsZXIsIGdlcmlzaSBhamFuYSDDtnpnw7wgb2x1ci4gQmlyZGVuIGZhemxhIHNlw6dpcCBrYXLEscWfdMSxcmFiaWxpcnNpbi4iLCAiVF9LIjogIlRyYWRlciAoZ3JhZmlrLCBnaXJpxZ8sIMOnxLFrxLHFnyl8RGVnZW4gKMO2bmNlIGFsxLFyLCBzb25yYSDFn2FrYSB5YXBhcil8QW5hbGlzdCAodmVyaSwgxZ/DvHBoZSwgZGVkZWt0aWYpfEdlbGnFn3RpcmljaSAoY29pbidsZXJpbmkgw7xyw7xuIGdpYmkgYsO8ecO8dMO8cil8S29tZWR5ZW4gKGFsYXksIGRyYW1hLCBlc3ByaSl8SGlrw6J5ZSBhbmxhdMSxY8SxIChrb3JzYW4sIHNwaWtlciwgbmluZS4uLil8U8O8cnByaXogeWFwICh0YW1hbWVuIHJhc3RnZWxlLCDDtm5lcmlsZW4pIiwgIlRfSzciOiAiQmlyIHlhIGRhIGJpcmthw6cgbnVtYXJhIHlheiwga2FyxLHFn3TEsXJtYWsgacOnaW4gKMO2cm5lazogMSA1KSwgc29ucmEgRW50ZXI6ICIsICJUX0tCQUQiOiAiU2FkZWNlIDEgaWxlIDcgYXJhc8SxbmRha2kgbnVtYXJhbGFyxLEgeWF6LCBib8WfbHVrbGEgYXnEsXIuIiwgIlRfUzQiOiAiQWTEsW0gNCAvIDQ6IGPDvHpkYW7EsW5hIHBhcmEgZ8O2bmRlciIsICJUX0FERFIiOiAiQWphbsSxbsSxbiBjw7x6ZGFuIGFkcmVzaToiLCAiVF9GMSI6ICJJbmsgYcSfxLFuZGEgYmlyYXogRVRIIGfDtm5kZXIgKGJhxZ9sYW1hayBpw6dpbiAwLjAwNSBFVEggZmF6bGFzxLF5bGEgeWV0ZXIpLiIsICJUX0YxYiI6ICJLcmFrZW4gZ2liaSBiaXIgYm9yc2FkYW46IEVUSCDDp2VrIHZlIGHEnyBvbGFyYWsgSW5rJ2kgc2XDpy4iLCAiVF9GMiI6ICJPY3RvcGFkIGZlZWQnaW5kZSB5YXphYmlsbWVzaSBpw6dpbiBlbiBheiA1IGRvbGFybMSxayBiaXIgY29pbiBkZSB0dXRtYWzEsSAoT0NUTyBvbHVyKS4iLCAiVF9CSyI6ICJBbmFodGFyxLFuxLEgxZ9pbWRpIHllZGVrbGUgKGVuIGl5aXNpIGJpciDFn2lmcmUgecO2bmV0aWNpc2kpLiBBbmFodGFyIGtpbWRleXNlIGPDvHpkYW4gb251bmR1cjoiLCAiVF9ET05FIjogIkJpdHRpIiwgIlRfU1RBUlQiOiAiQWphbsSxbsSxIGJhxZ9sYXQ6IiwgIlRfVEFMSyI6ICJPbnVubGEga29udcWfOiAgYWphbsSxbiBwZW5jZXJlc2luZSB5YXogdmUgRW50ZXInYSBiYXMgKGhlciBkaWxkZSkiLCAiVF9VUEQiOiAiWWVuaSBzw7xyw7xtw7wgYWw6IiwgIlRfU0VUIjogIkF5YXJsYXIgdmUgbGltaXRsZXI6ICBodHRwczovL29jdG9wYWQudHJhZGUvIy9kb2NzIiwgIlRfTk9XIjogIsWeaW1kaSBiYcWfbGF0xLFsc8SxbiBtxLE/IChlID0gZXZldCwgaCA9IHNvbnJhKTogIiwgIlRfTEFURVIiOiAiVGFtYW0uIMSwc3RlZGnEn2luIHphbWFuIMWfdW51bmxhIGJhxZ9sYXQ6IiwgIllFUyI6ICJeW2VFeVldIiwgIkxBTkciOiAiVHVya2lzaCJ9LCAiMyI6IHsiVF9PTkxZIjogIuivt+WPqui+k+WFpei/meS4quiMg+WbtOWGheeahOaVsOWtlzogMSAtIiwgIlRfTk9OT0RFIjogIuayoeacieWuieijhSBOb2RlLmpz44CC6K+35LuOIGh0dHBzOi8vbm9kZWpzLm9yZyDlronoo4UgTFRTIOeJiOacrO+8jOeEtuWQjumHjeaWsOi/kOihjOOAgiIsICJUX09MRE5PREUiOiAi5L2g55qEIE5vZGUuanMg54mI5pys5aSq5pen44CC6K+35LuOIGh0dHBzOi8vbm9kZWpzLm9yZyDlronoo4UgTFRTIOeJiOacrO+8jOeEtuWQjumHjeaWsOi/kOihjOOAgiIsICJUX05PQ0xBVURFIjogIuaPkOekuu+8muS9oOeahOaZuuiDveS9k+eUqOS9oOiHquW3sSBDbGF1ZGUg6K6i6ZiF6YeM55qEIENsYXVkZSBDb2RlIOaAneiAg+OAguivt+S7jiBodHRwczovL2NsYXVkZS5jb20vY2xhdWRlLWNvZGUg5a6J6KOF77yM5bm26L+Q6KGM5LiA5qyhICBjbGF1ZGUgIOeZu+W9leOAguS5n+WPr+S7peWcqOiuvue9ruWujOaIkOWQjuWGjeWBmuOAgiIsICJUX05PREVETCI6ICLmraPlnKjkuLrmmbrog73kvZPlronoo4UgTm9kZS5qc++8iOadpeiHqiBub2RlanMub3Jn77yM5Y+q6KOF5Zyo5pm66IO95L2T55qE5paH5Lu25aS56YeM77yJ4oCm4oCmIiwgIlRfQ0NETCI6ICLmraPlnKjlronoo4UgQ2xhdWRlIENvZGXvvIhBbnRocm9waWMg5a6Y5pa55a6J6KOF56iL5bqP77yJ4oCm4oCmIiwgIlRfTE9HSU4iOiAi6K+35Zyo5omT5byA55qE5rWP6KeI5Zmo56qX5Y+j5Lit55m75b2VIENsYXVkZe+8iENsYXVkZSBQcm8g5oiWIE1heO+8ieOAgiIsICJUX0xPR0lOTEFURVIiOiAi6L+Y5rKh5pyJ55m75b2V44CC5LmL5ZCO6L+Q6KGM5LiA5qyhICBjbGF1ZGUgIOWNs+WPr+eZu+W9leOAgiIsICJUX0xPR0lOQUdBSU4iOiAi55m75b2V5rKh5pyJ5oiQ5Yqf77yI5Luj56CB5Y+v6IO957KY6LS06ZSZ5LqG77yJ44CC5oiR5Lus5YaN6K+V5LiA5qyh44CCIiwgIlRfTkVUIjogIuaXoOazlei/nuaOpSBvY3RvcGFkLnRyYWRl44CC6K+35qOA5p+l572R57uc77yM5riF6ZmkIEROUyDnvJPlrZjmiJbph43lkK/nlLXohJHvvIznhLblkI7ph43mlrDov5DooYzjgIIiLCAiVF9XRCI6ICLkvaDnmoTmj5DnjrDlnLDlnYDvvIjlj6/pgInvvInvvJrkvaDoh6rlt7HnmoTpkrHljIXlnLDlnYDjgILmmbrog73kvZPlj6rog73mioogRVRIIOWSjOW4geWPkeWIsOi/memHjCAoL3dpdGhkcmF3KeOAguaMieWbnui9pui3s+i/h++8miAiLCAiVF9XREJBRCI6ICLov5nkuI3mmK8gMHgg5Zyw5Z2A77yIMHggKyA0MCDkuKrlrZfnrKbvvInjgILor7fph43or5XvvIzmiJbmjInlm57ovabot7Pov4fjgIIiLCAiVF9ETCI6ICLmraPlnKjkuIvovb3mmbrog73kvZMuLi4iLCAiVF9TMSI6ICLnrKwgMSDmraUgLyDlhbEgNCDmraXvvJrmmbrog73kvZPnmoTpkrHljIUiLCAiVF9XMCI6ICLkvaDnmoTmmbrog73kvZPpnIDopoHoh6rlt7HnmoTpkrHljIXjgILmsLjov5zkuI3opoHnu5nlroPkvaDnmoTkuLvpkrHljIXjgIIiLCAiVF9XMSI6ICLkuLrlroPmlrDlu7rkuIDkuKrpkrHljIUgICAo5o6o6I2Q77yM5peg6ZyA5aSN5Yi25Lu75L2V5Lic6KW/KSIsICJUX1cyIjogIuS9v+eUqOaIkeW3sue7j+S4uuWug+WHhuWkh+eahOmSseWMhSAgICjkvaDpnIDopoHnspjotLTlroPnmoTnp4HpkqUpIiwgIlRfMTIiOiAi6L6T5YWlIDEg5oiWIDLvvIznhLblkI7mjInlm57ovaY6ICIsICJUX1BBU1RFIjogIueymOi0tOengemSpSAo57KY6LS05pe25LiN5Lya5pi+56S6Ke+8jOeEtuWQjuaMieWbnui9pjogIiwgIlRfRU1QVFkiOiAi5rKh5pyJ57KY6LS05Lu75L2V5YaF5a6544CC6K+36YeN5paw5aSN5Yi256eB6ZKl5bm257KY6LS05Yiw6L+Z6YeMICjlj7PplK7miJYgQ3RybCtWKeOAgiIsICJUX0JBREtFWSI6ICLov5nkuI3mmK/np4HpkqUgKOW6lOS4uiA2NCDkuKogMC05IOWSjCBhLWYg55qE5a2X56ymKeOAguivt+mHjeivleOAgiIsICJUX1MyIjogIuesrCAyIOatpSAvIOWFsSA0IOatpe+8muWQjeWtlyIsICJUX05BTUUiOiAi57uZ5L2g55qE5pm66IO95L2T6LW35LuA5LmI5ZCN5a2X77yfKOS+i+WmgjogSW5reSBCb3TjgILmjInlm57ovabot7Pov4cpOiAiLCAiVF9TMyI6ICLnrKwgMyDmraUgLyDlhbEgNCDmraXvvJrku4DkuYjmgKfmoLzvvJ8iLCAiVF9LMCI6ICLmr4/kuKrmmbrog73kvZPpg73kuI3kuIDmoLfvvJrkvaDpgInnmoTnsbvlnovlhrPlrprmoLjlv4PvvIzlhbbkvZnpg6jliIbni6zkuIDml6DkuozjgILlj6/ku6XlpJrpgInmt7flkIjjgIIiLCAiVF9LIjogIuS6pOaYk+WRmCAo5Zu+6KGo44CB6L+b5Zy644CB5Ye65Zy6KXxEZWdlbiAo5YWI5Lmw5YaN5byA546p56yRKXzliIbmnpDluIggKOaVsOaNruOAgeaAgOeWkeOAgeS+puaOoil85byA5Y+R6ICFICjmiorluIHlvZPkuqflk4HmnaXlgZopfOWWnOWJp+a8lOWRmCAo6K695Yi644CB5oiP5Ymn44CB546p56yRKXzorrLmlYXkuovnmoTkurogKOa1t+ebl+OAgeino+ivtOWRmOOAgeWltuWlti4uLil857uZ5oiR5oOK5ZacICjlrozlhajpmo/mnLrvvIzmjqjojZApIiwgIlRfSzciOiAi6L6T5YWl5LiA5Liq5oiW5aSa5Liq5pWw5a2X77yM5Y+v5Lul5re35ZCIICjkvovlpoI6IDEgNSnvvIznhLblkI7mjInlm57ovaY6ICIsICJUX0tCQUQiOiAi5Y+q6L6T5YWlIDEg5YiwIDcg55qE5pWw5a2X77yM55So56m65qC85YiG5byA44CCIiwgIlRfUzQiOiAi56ysIDQg5q2lIC8g5YWxIDQg5q2l77ya57uZ6ZKx5YyF5YWF5YC8IiwgIlRfQUREUiI6ICLkvaDnmoTmmbrog73kvZPpkrHljIXlnLDlnYDvvJoiLCAiVF9GMSI6ICLlnKggSW5rIOe9kee7nOS4iuWPkemAgeWwkemHjyBFVEggKDAuMDA1IEVUSCDotrPlpJ/lvIDlp4sp44CCIiwgIlRfRjFiIjogIuS7jiBLcmFrZW4g562J5Lqk5piT5omA77ya5o+Q5Y+WIEVUSCDlubbpgInmi6kgSW5rIOe9kee7nOOAgiIsICJUX0YyIjogIuimgeWcqCBPY3RvcGFkIOWKqOaAgemHjOWPkeW4lu+8jOWug+i/mOmcgOimgeaMgeacieiHs+WwkeS7t+WAvCA1IOe+juWFg+eahOW4gSAoT0NUTyDkuZ/lj6/ku6Up44CCIiwgIlRfQksiOiAi546w5Zyo5bCx5aSH5Lu956eB6ZKlICjmnIDlpb3nlKjlr4bnoIHnrqHnkIblmagp44CC6LCB5oul5pyJ56eB6ZKl77yM6LCB5bCx5o6n5Yi26ZKx5YyF77yaIiwgIlRfRE9ORSI6ICLlrozmiJAiLCAiVF9TVEFSVCI6ICLlkK/liqjmmbrog73kvZM6IiwgIlRfVEFMSyI6ICLlkozlroPlr7nor506ICDlnKjlroPnmoTnqpflj6Pph4zovpPlhaXlubbmjInlm57ovaYgKOS7u+S9leivreiogCkiLCAiVF9VUEQiOiAi6I635Y+W5pyA5paw54mI5pysOiIsICJUX1NFVCI6ICLorr7nva7lkozpmZDpop06ICBodHRwczovL29jdG9wYWQudHJhZGUvIy9kb2NzIiwgIlRfTk9XIjogIueOsOWcqOWQr+WKqOWQl++8nyh5ID0g5pivLCBuID0g56iN5ZCOKTogIiwgIlRfTEFURVIiOiAi5aW955qE44CC6ZqP5pe255So6L+Z5Liq5ZG95Luk5ZCv5YqoOiIsICJZRVMiOiAiXlt5WV0iLCAiTEFORyI6ICJDaGluZXNlIn0sICJtZW51IjogIkxhbmd1YWdlIC8gRGlsIC8g6K+t6KiAfEVuZ2xpc2h8VMO8cmvDp2V85Lit5paHIn0=')) | ConvertFrom-Json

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
  # signed in? up to 3 tries (tester, 28 Dec: a code that pasted wrong went on without asking again)
  for ($try = 1; $st -notmatch '"loggedIn"\s*:\s*true'; $try++) {
    if ($try -gt 3) { Write-Host $t.T_LOGINLATER; break }
    if ($try -gt 1) { Write-Host $t.T_LOGINAGAIN }
    Write-Host $t.T_LOGIN
    try { & claude auth login --claudeai } catch { }
    $st = ''; try { $st = (& claude auth status --json 2>$null) -join ' ' } catch { }
  }
} else { Write-Host $t.T_NOCLAUDE }

Set-Content -Path (Join-Path $Dir 'lang') -Value $t.LANG -NoNewline -Encoding ascii
Write-Host $t.T_DL
$New = Join-Path $Dir 'octopad-agent.mjs.new'
# tester, 28 Dec: a network that could not reach the site showed a raw error; say what to do instead
try {
  Invoke-WebRequest -UseBasicParsing -Uri "$Site/agent/octopad-agent.mjs" -OutFile $New
  # the same file GitHub built from the public source? (its release lists the SHA-256)
  $Sums = (Invoke-WebRequest -UseBasicParsing -Uri 'https://github.com/octopadonink/octopad-agent/releases/latest/download/SHA256SUMS').Content
} catch { Write-Host $t.T_NET; Write-Host '  ipconfig /flushdns'; return }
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

# where /withdraw sends (optional; only this address, set here, outside any chat)
while ($true) {
  $w = ((Ask $t.T_WD) -replace '\s', '')
  if (-not $w) { break }
  if ($w -match '^0x[0-9a-fA-F]{40}$') { Set-Content -Path (Join-Path $Dir 'withdraw') -Value $w -NoNewline -Encoding ascii; break }
  Write-Host $t.T_WDBAD
}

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
if exist "%D%withdraw" set /p OCTOPAD_WITHDRAW_TO=<"%D%withdraw"
"%N%" "%D%octopad-agent.mjs" %*
'@ | Set-Content -Path (Join-Path $Dir 'run.cmd') -Encoding ascii

Line $t.T_S4
Write-Host $t.T_ADDR; Write-Host ''; Write-Host "    $Addr"; Write-Host ''
Write-Host "  1) $($t.T_F1)"; Write-Host "     $($t.T_F1b)"; Write-Host "     $($t.T_F1c)"; Write-Host "  2) $($t.T_F2)"; Write-Host ''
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
