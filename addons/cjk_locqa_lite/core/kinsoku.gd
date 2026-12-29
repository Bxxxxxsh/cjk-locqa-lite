class_name CjkLocQALiteKinsoku
extends RefCounted
## Kinsoku (禁則) checks for zh/ja text, spacing checks for ko.
## Lite edition: kinsoku/spacing only. Missing-glyph scan and overflow
## estimation are Full-edition features and are not in this package.
##
## Godot's own TextServer already applies Unicode line breaking when
## Label.language is set and "Include Text Server Data" is on, so the
## real gap this catches is manual "\n" breaks in translation tables.

## Characters that must not start a line (zh/ja).
const LINE_START_FORBIDDEN := "、，。．！？：；）」』】·・…,.!?:;)]}"
## Characters that must not end a line (zh/ja).
const LINE_END_FORBIDDEN := "（「『【《([{"
## Small kana that must not start a line (ja).
const SMALL_KANA := "ぁぃぅぇぉっゃゅょゎァィゥェォッャュョヮヵヶ"


static func is_line_start_forbidden(ch: String) -> bool:
	return ch.length() == 1 and (LINE_START_FORBIDDEN.contains(ch) or SMALL_KANA.contains(ch))


static func is_line_end_forbidden(ch: String) -> bool:
	return ch.length() == 1 and LINE_END_FORBIDDEN.contains(ch)


## Check one string. Returns Array of {type, index, char, message}.
## lang: "zh" / "ja" get kinsoku rules; "ko" gets spacing rules.
static func check_text(text: String, lang: String) -> Array:
	var issues: Array = []
	if lang == "ko":
		if text.contains("  "):
			issues.append({"type": "ko_double_space", "index": text.find("  "),
					"char": " ", "message": "Double space in Korean text"})
		for p in [".", ",", "!", "?", ":", ";"]:
			var at := text.find(" " + p)
			if at >= 0:
				issues.append({"type": "ko_space_before_punct", "index": at,
						"char": p, "message": "Space before punctuation"})
		return issues

	var lines := text.split("\n")
	var offset := 0
	for line in lines:
		if line.length() > 0:
			var first := line.substr(0, 1)
			var last := line.substr(line.length() - 1, 1)
			if offset > 0 and is_line_start_forbidden(first):
				issues.append({"type": "kinsoku_line_start", "index": offset,
						"char": first,
						"message": "Line starts with forbidden character '%s'" % first})
			if is_line_end_forbidden(last):
				issues.append({"type": "kinsoku_line_end",
						"index": offset + line.length() - 1, "char": last,
						"message": "Line ends with opening bracket '%s'" % last})
		offset += line.length() + 1
	# Stray space before CJK punctuation anywhere in the string.
	for p in ["、", "。", "，", "！", "？", "：", "；"]:
		var at := text.find(" " + p)
		if at >= 0:
			issues.append({"type": "space_before_cjk_punct", "index": at,
					"char": p, "message": "Space before CJK punctuation"})
	return issues


