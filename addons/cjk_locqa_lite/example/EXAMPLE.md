# Example table

`sample_table.csv` has 10 keys (en/zh/ja/ko, one empty ja cell).
Load it in the CJK LocQA Lite dock with source language `en` and run
checks: **7 findings** (4 kinsoku/spacing, 3 placeholder/BBCode):

- `ui.continue` ja: manual break before `、`
- `msg.item` zh: manual break after `「`; ko: space before `.`
- `msg.level` ko: double space, extra `{bonus}`
- `msg.heal` zh: dropped `{0}`
- `ui.damage` ko: `%2$d` became `%d`

Rows Lite deliberately does not flag: `quest.desc` ja (long string —
overflow estimation is a Full-edition check) and `ui.equip` zh
(emoji glyph coverage — missing-glyph scan is Full-edition).
