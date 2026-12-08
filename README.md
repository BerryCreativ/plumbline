# Plumbline

Plumbline checks the markdown that a Gno realm returns from `Render`.

A realm's `Render` function is its public page, and mistakes in it fail quietly. A table whose delimiter row is one cell too wide is shown as plain text. A link to `/r/Team/App` goes nowhere because package paths are lowercase. One unclosed code fence turns the rest of the page into code. The old `|||` column separator no longer splits anything. Nothing panics and no test fails, so these slip through.

Plumbline reads a page the way gnoweb does, reports what will not render as written, and gives you test helpers so the check runs with your other tests.

Built by Berry Creative LLC. MIT licensed.

## What is in this repository

| Path | What it is |
|---|---|
| `p/plumbline` | The package: `Lint`, the 16 rules, and test helpers (`AssertClean`, `AssertNoErrors`, `AssertGolden`, `Diff`). |
| `r/plumbline` | A realm with a public page. Anyone can lint a page with a read-only call or record a result on the page. The page lints itself. |
| `scripts/deploy.sh` | Deploys both with `gnokey`. |
| `DEMO.md` | The demo video shot list. |
| `demo/plumbline-demo.mp4` | Screen-recorded demo, about 2 minutes 42 seconds, with captions. |

Testnet deployment (Onyx, `onyx-1`), version 1:

- Realm page: https://onyx.testnets.gno.land/r/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline/v1
- Package: `gno.land/p/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline/v1`
- Deploy transactions: package `Q1oMnAJR+YDtSs+cCezzMR7JtOlT2RHx3tKA97PAl14=` (block 1719859); realm `KWQn2dpSLUpVTU3/tQB0mbPiO9FWpm6lb2L52wPd+/E=` (block 1719862)

Version 0 is superseded by version 1 and is left on chain unchanged: package `gno.land/p/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline/v0` (tx `2IsciSblbOoEMxGTv0bgG8W0XLkWq6Ln6fNpDQYSp8I=`, block 1718681) and realm `gno.land/r/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline` (tx `sCYkAJArFTil4HSLC/Ud1dGh+rEtpnDKqlp+i+Z+mk8=`, block 1718687).

## Use it in your own realm tests

```go
import pl "gno.land/p/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline/v1"

func TestRenderIsSound(t *testing.T) {
	pl.AssertClean(t, Render(""))              // no errors, no warnings
	pl.AssertNoErrors(t, Render("admin"))      // warnings allowed
	pl.AssertGolden(t, Render("about"), want)  // exact text, with a readable diff
}
```

`AssertGolden` ignores line endings and trailing blanks and names the first line that differs.

To work with the report directly:

```go
r := pl.Lint(Render(""), pl.DefaultOptions())
println(r.Summary())   // "1 error, 2 warnings, 0 info"
println(r.String())    // one line per finding
md := r.Markdown()     // a table that is safe to show on a realm page
```

Options: `MaxBytes` (size budget, 64 KiB by default), `Disabled` (rule IDs to skip) and `MinSeverity`.

## Try it without sending a transaction

```
gnokey query vm/qeval \
  -remote https://rpc.onyx.testnets.gno.land:443 \
  -data 'gno.land/r/g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2/plumbline/v1.Lint("# a\n### b\n[x]()")'
```

Output:

```
("1 error, 1 warning, 0 info\nline 2: warning PL002: heading jumps from level 1 to level 3\nline 3: error PL004: link has an empty destination" string)
```

`Check` does the same and keeps a summary on the realm page (the 25 most recent checks, documents up to 660 bytes). `Lint` accepts documents up to 4096 bytes. The caps keep each call well inside 100,000,000 gas. Measured by dry run, a `Check` costs about 60,000 to 70,000 gas per byte for ordinary text and for text full of links and brackets, and about 96,000 gas per byte for the worst input found (short lines of unknown alert markers such as `>[!Q]`), plus about 8,000,000 gas of fixed cost. At 660 bytes that worst case used 71.0 million gas, 29% under 100,000,000. Use `-gas-wanted 100000000` and `-gas-fee 150000ugnot` for `Check` on Onyx. A larger document is rejected with a message that gives its size and the limit; use `Lint` for documents up to 4096 bytes.

## Rules

| ID | Highest severity | What it catches |
|---|---|---|
| PL001 | error | Code fence that is never closed |
| PL002 | warning | Heading level skips (`#` then `###`) |
| PL003 | info | More than one level-1 heading |
| PL004 | error | Link or image with an empty destination; link with no visible text |
| PL005 | error | `javascript:`, `vbscript:` and `data:` link schemes, including mixed case and embedded blanks |
| PL006 | error | `data:` images other than svg (gnoweb rejects them); images with no alt text |
| PL007 | warning | Realm links with uppercase letters, spaces, empty elements, or more than 256 bytes |
| PL008 | error | Table header and delimiter row of different width (error); rows of the wrong width (warning) |
| PL009 | error | Raw HTML. Script-like tags and event handlers are errors; other tags are left out by gnoweb unless its operator turns on unsafe HTML |
| PL010 | error | `<gno-columns>` that is unbalanced or not alone on its line (errors for an unmatched tag); the removed `\|\|\|` separator (warning) |
| PL011 | warning | gno-* blocks nested more than four deep |
| PL012 | error | Bidirectional override characters and NUL (error); zero-width characters (warning) |
| PL013 | warning | Page larger than the size budget |
| PL014 | warning | Empty page |
| PL015 | info | Plain http links |
| PL016 | warning | Alert types gnoweb does not know (it draws them as info) |

The rules follow gnoweb's own behaviour: the alert types, the `gno-*` tags, the four-level nesting cap, the `data:` image policy, and package path rules come from gnoweb's source and the Gno package documentation.

## What it does not do

Plumbline is a line scanner, not a full markdown parser. It aims for few false alarms rather than total coverage. It does not follow reference-style links, does not read HTML across several lines, and does not fetch URLs. Indented code blocks are only partly recognised: table lines inside them are skipped, but the fence, empty-link, link-scheme and raw-HTML rules (PL001, PL004, PL005, PL009) can still report lines inside them. A clean report means none of these rules matched, not that the page is perfect.

## Run the tests

You need the `gno` tool from https://github.com/gnolang/gno.

```
gno test ./p/plumbline ./r/plumbline
gno lint ./p/plumbline ./r/plumbline
```

The package tests cover every rule with passing and failing pages, option handling, report formatting, the test helpers (including their failure paths with a recording stand-in for `*testing.T`), and a set of malformed inputs that must never panic. The realm tests cover state, the ring of recent checks, size limits and hostile input.

## Deploy your own copy

```
KEY=<key name> KEYHOME=<gnokey home> PASSFILE=<file with the key password> sh scripts/deploy.sh
```

The script deploys `p/plumbline` and then `r/plumbline` under your address namespace. If you deploy under a different address, replace `g1c0p4dvudxzymk6txumejg5g06zzyj3wu29nky2` in the sources and in this file with yours first.

## License

MIT. See LICENSE.
