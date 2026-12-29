class_name CjkLocQALitePlaceholderCheck
extends RefCounted
## Cross-language placeholder / BBCode consistency.
## Compares the token multiset of source vs target per key:
## {0}, {name}, printf tokens (%s %d %1$s %02d %.1f), BBCode tags
## ([b] [/b] [color=red] [/color] [icon=...]).

const _PATTERNS: Array[String] = [
	"\\{[^{}]+\\}",                       # {0} {name}
	"%\\d+\\$[-+ 0#]*\\d*(\\.\\d+)?[a-zA-Z%]",  # %1$s
	"%[-+ 0#]*\\d*(\\.\\d+)?[a-zA-Z%]",   # %s %02d %.1f %%
	"\\[/?[a-zA-Z][^\\]]*\\]",            # [b] [/color] [color=red]
]


static func extract_tokens(text: String) -> Array:
	var found: Array = []  # {token, index}
	var claimed: Array = []  # [start, end) spans already matched
	for pattern in _PATTERNS:
		var re := RegEx.new()
		re.compile(pattern)
		for m in re.search_all(text):
			var overlaps := false
			for span in claimed:
				if m.get_start() < span[1] and span[0] < m.get_end():
					overlaps = true
					break
			if not overlaps:
				claimed.append([m.get_start(), m.get_end()])
				found.append({"token": m.get_string(), "index": m.get_start()})
	found.sort_custom(func(a, b): return a["index"] < b["index"])
	var tokens: Array = []
	for f in found:
		tokens.append(f["token"])
	return tokens


## Returns {} when consistent, else {missing: [...], extra: [...]}.
static func compare(source: String, target: String) -> Dictionary:
	var src := extract_tokens(source)
	var tgt := extract_tokens(target)
	var missing: Array = []
	var extra: Array = []
	var tgt_pool := tgt.duplicate()
	for t in src:
		if tgt_pool.has(t):
			tgt_pool.erase(t)
		else:
			missing.append(t)
	extra = tgt_pool
	if missing.is_empty() and extra.is_empty():
		return {}
	return {"missing": missing, "extra": extra}


## rows: Array of {key, lang, text}; source_lang rows are the reference.
## Returns Array of {key, lang, missing, extra}.
static func check_rows(rows: Array, source_lang: String) -> Array:
	var reference: Dictionary = {}
	for row in rows:
		if row["lang"] == source_lang:
			reference[row["key"]] = row["text"]
	var issues: Array = []
	for row in rows:
		if row["lang"] == source_lang or not reference.has(row["key"]):
			continue
		var diff := compare(reference[row["key"]], row["text"])
		if not diff.is_empty():
			issues.append({"key": row["key"], "lang": row["lang"],
					"missing": diff["missing"], "extra": diff["extra"]})
	return issues
