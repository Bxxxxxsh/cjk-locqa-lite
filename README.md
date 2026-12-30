# CJK LocQA Lite — free zh/ja/ko localization QA checker for Godot string tables

A translator drops `{0}` and the gold count silently disappears in Chinese.
A manual `\n` puts `。` at the start of a Japanese line. A Korean string has
double spaces nobody notices until a player screenshots it.

**CJK LocQA Lite** catches those table bugs before you ship. It is a single
offline HTML file — no install, no account, no network calls. Open
`index.html`, drop in your Godot translation CSV or JSON, read the report.
You can hand the same file to translators who don't use Godot.

**Try it in your browser (no download): https://bxxxxxsh.github.io/cjk-locqa-lite/**

![Demo](docs/demo.gif)

## What it checks (Chinese / Japanese / Korean)

- **Kinsoku & spacing** — manual line breaks that start with closing
  punctuation (`。` `、` `」`) or end with an opening bracket (`「` `（`) in
  zh/ja; spaces before CJK punctuation; Korean double spaces and spaces
  before punctuation. Literal `\n` escapes in CSV cells (the Godot CSV
  convention) are unescaped before checking.
- **Placeholder & BBCode consistency** — per key, the multiset of `{0}`,
  `{name}`, `%s` / `%d` / `%1$s` / `%.1f`, `[b]`, `[color=...]` in each
  translation must match the source, regardless of word order.
- **Untranslated residue** — strings identical to the source, flagged for
  review.
- **Length expansion/contraction** — per-string length ratios vs the source,
  with filters and search.
- **Reports** — export findings as CSV or a standalone HTML report.

Formats: RFC-4180 CSV and JSON (two common shapes auto-detected).
100% offline: no network calls, no telemetry, your string table never
leaves your machine.

## Try it in 30 seconds

1. Download this repo (or just `index.html`).
2. Open `index.html` in any browser.
3. Load `examples/sample_table.csv` — 8 rows with planted kinsoku,
   dropped-placeholder, unclosed-BBCode and Korean double-space bugs
   (11 findings) — then load your own table.

Lite limit: up to **500 rows** per table.

## Full version

**The full version adds a Godot 4.3+ editor dock with missing-glyph
scanning against your shipped font and kinsoku-safe overflow estimation,
plus unlimited HTML5 rows: https://bxxxxxsh.itch.io/cjk-locqa-for-godot-html5-chinesejapanesekorean-translation-qa**

In detail, the full **CJK LocQA** adds the parts a browser file can't do:

- **Godot 4.3+ editor dock** — run the checks inside your project.
- **Missing-glyph scan** — every character in your table tested against the
  font files you actually ship, fallbacks included (catches tofu `□`
  before your players do).
- **Overflow estimate** — wrapped-line estimate from box width + font size
  (`CJK=1.0em`, `Latin/digit=0.5em`, `space=0.3em`), breaking only at
  kinsoku-safe points.
- **Unlimited rows** in the HTML5 checker.

→ https://bxxxxxsh.itch.io/cjk-locqa-for-godot-html5-chinesejapanesekorean-translation-qa

## Honest limits

- Kinsoku checks **manual** line breaks in your table; automatic wrapping
  is the engine's job.
- Length ratio is a screening signal, not a layout measurement. The
  overflow estimator in the full version is a documented width model, not
  TextServer shaping.
- It reports; you decide. It does not translate or modify your files.

## Tested

HTML5 checker: 136 automated assertions, including the literal-`\n`
kinsoku regression case. Godot dock (full version): 132/132 in-engine
assertions on Godot 4.3.stable; Godot 4.4 and 4.5 are not yet tested.

## AI disclosure

Built with AI assistance, directed and verified by a human. The tool
itself contains no AI and makes no network calls; checks are deterministic.

## License

MIT — see [LICENSE](LICENSE). Use it in commercial projects freely.
The full version on itch.io is under its own license (unlimited
personal/commercial projects, no redistribution/resale).

## Godot editor plugin (Lite)

This repo also contains the free Godot 4 editor plugin edition in
`addons/cjk_locqa_lite/`: copy that folder into your project's `addons/`
folder and enable **CJK LocQA Lite** in Project Settings -> Plugins.
It runs the kinsoku/spacing and placeholder/BBCode checks in an editor
dock with CSV report export, 100% offline. See
`addons/cjk_locqa_lite/README.md` for details and honest limits.
