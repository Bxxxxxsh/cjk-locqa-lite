class_name CjkLocQALiteRunner
extends RefCounted
## Runs the two Lite checks over parsed table rows and returns flat findings
## in the HTML5 checker's report shape:
##   {check, key, lang, type, detail, source, target}
## check: "kinsoku" | "placeholder"

const _Kinsoku := preload("res://addons/cjk_locqa_lite/core/kinsoku.gd")
const _Placeholder := preload("res://addons/cjk_locqa_lite/core/placeholder_check.gd")

const CHECKS := ["kinsoku", "placeholder"]


## "zh_CN" / "zh-Hant" / "JA" -> "zh" / "zh" / "ja"
static func lang_base(lang: String) -> String:
	return lang.to_lower().replace("-", "_").get_slice("_", 0)


static func default_options() -> Dictionary:
	return {"source_lang": "en"}


## options: source_lang
static func run_all(rows: Array, options: Dictionary) -> Array:
	var opts := default_options()
	opts.merge(options, true)
	var source_lang: String = opts["source_lang"]
	var source_text: Dictionary = {}
	for row in rows:
		if row["lang"] == source_lang:
			source_text[row["key"]] = row["text"]
	var findings: Array = []

	# 1. Kinsoku (zh/ja) + Korean spacing, on CJK-language rows only.
	for row in rows:
		var base := lang_base(row["lang"])
		if base != "zh" and base != "ja" and base != "ko":
			continue
		for issue in _Kinsoku.check_text(row["text"], base):
			findings.append(_finding("kinsoku", row, issue["type"],
					"%s (at %d)" % [issue["message"], issue["index"]], source_text))

	# 2. Placeholder / BBCode consistency vs the source language.
	for issue in _Placeholder.check_rows(rows, source_lang):
		var parts: Array[String] = []
		if not issue["missing"].is_empty():
			parts.append("missing " + " ".join(PackedStringArray(issue["missing"])))
		if not issue["extra"].is_empty():
			parts.append("extra " + " ".join(PackedStringArray(issue["extra"])))
		findings.append(_finding("placeholder", issue, "placeholder_mismatch",
				"; ".join(parts), source_text, _text_of(rows, issue["key"], issue["lang"])))

	return findings


static func count_by_check(findings: Array) -> Dictionary:
	var counts: Dictionary = {}
	for c in CHECKS:
		counts[c] = 0
	for f in findings:
		counts[f["check"]] = int(counts.get(f["check"], 0)) + 1
	return counts


static func _text_of(rows: Array, key: String, lang: String) -> String:
	for row in rows:
		if row["key"] == key and row["lang"] == lang:
			return row["text"]
	return ""


static func _finding(check: String, row: Dictionary, type: String, detail: String,
		source_text: Dictionary, target: Variant = null) -> Dictionary:
	return {"check": check, "key": row["key"], "lang": row["lang"], "type": type,
			"detail": detail, "source": source_text.get(row["key"], ""),
			"target": row["text"] if target == null and row.has("text") else (target if target != null else "")}
