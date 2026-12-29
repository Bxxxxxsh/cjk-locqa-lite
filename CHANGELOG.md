# Changelog

## 0.1.1 — 2026-12-29
- HTML5 checker: CSV/JSON cells now unescape literal `\n`, `\t` and `\\`
  (the Godot CSV convention) before checking, matching the Godot dock.
  Before this fix, a manual break written as `\n` in a Godot table was
  invisible to the kinsoku check in the HTML5 surface.
- Verified: HTML5 suite 136 assertions including the literal-`\n`
  kinsoku regression case.

## 0.1.0 — 2026-12-28
First packaged release of the full product (this repo ships the free HTML5 Lite surface).
- Godot 4.3+ editor plugin: kinsoku/spacing, placeholder & BBCode
  consistency, missing-glyph scan against your shipped font (fallbacks
  included), UI overflow estimation. CSV/JSON tables, CSV report export.
- HTML5 checker (single offline file, shared kinsoku/placeholder rules, same report columns; missing-glyph and overflow are dock-only):
  adds untranslated-residue and length expansion/contraction checks,
  interactive filters/search, CSV + standalone HTML report export.
  Lite build checks up to 500 rows; bundle build is unlimited.
- Verified: Godot in-engine suite 132/132 assertions; HTML5 suite
  114 assertions incl. 10,000-row CSV checked in ~0.3s.
