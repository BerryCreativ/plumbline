# Demo

The recorded demo is [`demo/plumbline-demo.mp4`](demo/plumbline-demo.mp4). It is a screen recording, about 2 minutes 42 seconds long, with captions in the file.

Realm: https://onyx.testnets.gno.land/r/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline/v1

## Shot list (as recorded)

| # | Time | Screen | Caption |
|---|---|---|---|
| 1 | 0:00 | Title card | Plumbline. Find the quiet mistakes in a realm's Render output. Berry Creative LLC. |
| 2 | 0:05 | A realm page on a local dev node: one unclosed code fence swallows the rest of the page | "A realm page on a local dev node: one unclosed code fence swallows the rest of the page. Nothing fails." |
| 3 | 0:14 | Terminal: the same markdown with line numbers | "The markdown: the fence opened on line 5 is never closed, so the next heading is shown as code." |
| 4 | 0:24 | Plumbline realm home page on the Onyx testnet (v1) | "Plumbline is a package plus a public realm, live on the Gno.land Onyx testnet (v1)." |
| 5 | 0:41 | Rules page (`:rules`) | "Rules page: sixteen rules taken from how gnoweb renders pages." |
| 6 | 0:51 | Demo page (`:demo`) with planted mistakes and the report | "Demo page: a page with planted mistakes, and the report with line, severity and rule." |
| 7 | 1:06 | Terminal: read-only `Lint` query on the public Onyx RPC, with findings | "Read-only Lint query on the public Onyx RPC: no transaction and no fee." |
| 8 | 1:19 | Terminal: lookup of the recorded `Check` transaction on the public RPC (hash, block, result, gas) | "A Check transaction keeps a shareable result on the page. This is the one that recorded entry 1." |
| 9 | 1:28 | Entry 1 on the realm (`:entry/1`) | "Entry 1 on the realm: each finding with its line and rule." |
| 10 | 1:40 | Home page listing the check (block 1719936) | "The home page lists the check: block 1719936, 1 error, 1 warning." |
| 11 | 1:49 | Terminal: a realm test using `pl.AssertClean(t, Render(""))` | "In your own realm tests, the same check runs with `gno test`." |
| 12 | 2:04 | Terminal: `gno test` fails and names the line and the rule | "The test fails and names the line and the rule." |
| 13 | 2:12 | Terminal: the fence is closed and `gno test` passes | "Close the fence, run the test again." |
| 14 | 2:24 | Self-check page (`:selfcheck`) | "Self-check: the realm lints its own pages every time this page loads." |
| 15 | 2:36 | End card | Plumbline. Source and README in the repository. MIT licensed. Berry Creative LLC. |

## Commands to have ready

```
gnokey query vm/qeval -remote https://rpc.onyx.testnets.gno.land:443 \
  -data 'gno.land/r/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline/v1.Lint("# a\n### b\n[x]()")'

gnokey maketx call -pkgpath gno.land/r/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline/v1 -func Check \
  -args $'# Shop\n\n### Prices\n\n| a | b |\n|---|---|---|\n' \
  -gas-fee 150000ugnot -gas-wanted 100000000 -broadcast \
  -chainid onyx-1 -remote https://rpc.onyx.testnets.gno.land:443 <key name>
```
