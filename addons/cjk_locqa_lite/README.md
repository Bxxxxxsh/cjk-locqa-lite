# CJK LocQA Lite — free zh/ja/ko localization QA dock for Godot 4

A translator drops `{0}` and the gold count silently disappears in Chinese.
A manual `\n` puts `。` at the start of a Japanese line. A Korean string has
double spaces nobody notices until a player screenshots it.

**CJK LocQA Lite** catches those table bugs inside the Godot editor. Load
your translation CSV or JSON in the dock, pick the source language, run
checks, export a CSV report. 100% offline: no network calls, no telemetry.

## What Lite checks (Chinese / Japanese / Korean)

- **Kinsoku & spacing** — manual line breaks that start with closing
  punctuation (`。` `、` `」`) or end with an opening bracket (`「` `（`) in
  zh/ja; spaces before CJK punctuation; Korean double spaces and spaces
  before punctuation. Literal `\n` escapes in CSV cells (the Godot CSV
  convention) are unescaped before checking.
- **Placeholder & BBCode consistency** — per key, the multiset of `{0}`,
  `{name}`, `%s` / `%d` / `%1$s` / `%.1f`, `[b]`, `[color=...]` in each
  translation must match the source, regardless of word order.
- **Formats** — RFC-4180 CSV (`keys,en,zh,ja,ko`) and JSON (key-first or
  language-first, auto-detected). Findings export as a CSV report.

## Install

Copy `addons/cjk_locqa_lite/` into your project's `addons/` folder, then
enable **CJK LocQA Lite** in Project Settings → Plugins. The dock appears
on the right side of the editor. Try it on
`addons/cjk_locqa_lite/example/sample_table.csv`
(7 planted findings, documented in `addons/cjk_locqa_lite/example/EXAMPLE.md`).

## Full version

**The full version adds missing-glyph scanning against the font you
actually ship (fallbacks included), kinsoku-safe UI overflow estimation,
and an unlimited standalone HTML5 checker you can hand to translators:
https://bxxxxxsh.itch.io/cjk-locqa-for-godot-html5-chinesejapanesekorean-translation-qa**

If you upgrade, disable and remove `addons/cjk_locqa_lite/` first; the
full version installs as `addons/cjk_locqa/`.

## Honest limits

- Kinsoku checks **manual** line breaks in your table; automatic wrapping
  is the engine's job.
- It reports; you decide. It does not translate or modify your files.

## Tested

Headless in-engine suite (`tests/run_lite_tests.gd`): 89/89 assertions on
Godot 4.3.stable, 4.4.stable and 4.5.stable, including the dock driven
end-to-end (load → run → export). Godot 4.6/4.7 not yet tested.

## AI disclosure

Built with AI assistance (Anthropic Claude and Google Gemini), directed
and verified by a human with an automated headless test suite. The plugin
itself contains no AI and makes no network calls; checks are deterministic.

## License

MIT — see [LICENSE](LICENSE). Use it in commercial projects freely.
The full version on itch.io is under its own license (unlimited
personal/commercial projects, no redistribution/resale).
