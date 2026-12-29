class_name CjkLocQALiteTableIO
extends RefCounted
## Translation-table loading (CSV / JSON) and CSV report writing.
## Pure string logic except load_file()/save_text(); testable headlessly.
##
## Supported inputs (same shapes as the HTML5 checker):
##   CSV : header row = key column + one column per language
##         (e.g. "keys,en,zh,ja,ko" -- Godot translation CSV layout).
##         RFC-4180: quoted fields, "" escapes, commas / newlines inside
##         quotes, CRLF or LF line endings, optional UTF-8 BOM.
##         Cells may store line breaks as the two characters \n; with
##         unescape=true (default) \n, \t and \\ become real characters.
##   JSON: {key: {lang: text}}  (key-first, the default)
##         {lang: {key: text}}  (language-first; detected when every
##                               top-level key looks like a locale code
##                               and values are objects of strings)
##
## Parse result Dictionary:
##   ok: bool, error: String, format: "csv"/"json",
##   langs: Array[String] (column / first-seen order), keys: Array,
##   rows: Array of {key, lang, text} (empty cells are NOT emitted),
##   empty_cells: int, warnings: Array[String]

const REPORT_HEADER := ["key", "lang", "type", "detail", "source", "target"]


static func _result() -> Dictionary:
	return {"ok": false, "error": "", "format": "", "langs": [], "keys": [],
			"rows": [], "empty_cells": 0, "warnings": []}


## Low-level RFC-4180 tokenizer. Returns {records: Array[Array[String]], error}.
static func parse_csv_records(text: String, delimiter: String = ",") -> Dictionary:
	if text.begins_with("\uFEFF"):
		text = text.substr(1)
	var records: Array = []
	var record: Array = []
	var field := ""
	var in_quotes := false
	var field_started := false  # anything (incl. quotes) seen in this field
	var i := 0
	var n := text.length()
	while i < n:
		var ch := text[i]
		if in_quotes:
			if ch == "\"":
				if i + 1 < n and text[i + 1] == "\"":
					field += "\""
					i += 1
				else:
					in_quotes = false
			elif ch == "\r" and i + 1 < n and text[i + 1] == "\n":
				field += "\n"  # normalise CRLF inside quoted cells
				i += 1
			else:
				field += ch
		else:
			if ch == "\"" and not field_started:
				in_quotes = true
				field_started = true
			elif ch == delimiter:
				record.append(field)
				field = ""
				field_started = false
			elif ch == "\r" or ch == "\n":
				if ch == "\r" and i + 1 < n and text[i + 1] == "\n":
					i += 1
				record.append(field)
				records.append(record)
				record = []
				field = ""
				field_started = false
			else:
				field += ch
				field_started = true
		i += 1
	if in_quotes:
		return {"records": records, "error": "Unterminated quoted field at end of file"}
	if field_started or not record.is_empty():
		record.append(field)
		records.append(record)
	return {"records": records, "error": ""}


## Convert literal escape sequences \n \t \\ to real characters.
static func unescape_cell(s: String) -> String:
	if not s.contains("\\"):
		return s
	var out := ""
	var i := 0
	while i < s.length():
		var ch := s[i]
		if ch == "\\" and i + 1 < s.length():
			var nx := s[i + 1]
			if nx == "n":
				out += "\n"
				i += 2
				continue
			if nx == "t":
				out += "\t"
				i += 2
				continue
			if nx == "\\":
				out += "\\"
				i += 2
				continue
		out += ch
		i += 1
	return out


static func parse_csv(text: String, unescape: bool = true) -> Dictionary:
	var res := _result()
	res["format"] = "csv"
	var tok := parse_csv_records(text)
	if tok["error"] != "":
		res["error"] = tok["error"]
		return res
	var records: Array = []
	for rec in tok["records"]:
		var blank := true
		for cell in rec:
			if String(cell).strip_edges() != "":
				blank = false
				break
		if not blank:
			records.append(rec)
	if records.is_empty():
		res["error"] = "CSV is empty"
		return res
	var header: Array = records[0]
	var lang_cols: Array = []  # [column index, lang]
	for c in range(1, header.size()):
		var lang := String(header[c]).strip_edges()
		if lang != "":
			lang_cols.append([c, lang])
			res["langs"].append(lang)
	if lang_cols.is_empty():
		res["error"] = "CSV header needs a key column and at least one language column"
		return res
	var seen: Dictionary = {}
	for r in range(1, records.size()):
		var rec: Array = records[r]
		var key := String(rec[0]).strip_edges()
		if key == "":
			res["warnings"].append("Row %d has an empty key; skipped" % (r + 1))
			continue
		if seen.has(key):
			res["warnings"].append("Duplicate key '%s' (row %d)" % [key, r + 1])
		else:
			seen[key] = true
			res["keys"].append(key)
		for lc in lang_cols:
			var cell: String = rec[lc[0]] if lc[0] < rec.size() else ""
			if unescape:
				cell = unescape_cell(cell)
			if cell.strip_edges() == "":
				res["empty_cells"] += 1
				continue
			res["rows"].append({"key": key, "lang": lc[1], "text": cell})
	res["ok"] = true
	return res


static func _looks_like_locale(s: String) -> bool:
	var re := RegEx.new()
	re.compile("^[a-zA-Z]{2,3}([_-][a-zA-Z0-9]{2,8})*$")
	return re.search(s) != null


static func parse_json(text: String) -> Dictionary:
	var res := _result()
	res["format"] = "json"
	if text.begins_with("\uFEFF"):
		text = text.substr(1)
	var json := JSON.new()
	var err := json.parse(text)
	if err != OK:
		res["error"] = "JSON parse error at line %d: %s" % [json.get_error_line(), json.get_error_message()]
		return res
	var data = json.get_data()
	if typeof(data) != TYPE_DICTIONARY:
		res["error"] = "JSON root must be an object: {key: {lang: text}}"
		return res
	# Language-first layout detection: all top-level keys are locale codes.
	var lang_first: bool = not data.is_empty()
	for top in data.keys():
		if typeof(data[top]) != TYPE_DICTIONARY or not _looks_like_locale(String(top)):
			lang_first = false
			break
	var seen_lang: Dictionary = {}
	var seen_key: Dictionary = {}
	for top in data.keys():
		var inner = data[top]
		if typeof(inner) != TYPE_DICTIONARY:
			res["warnings"].append("Entry '%s' is not an object; skipped" % top)
			continue
		for sub in inner.keys():
			var key := String(sub) if lang_first else String(top)
			var lang := String(top) if lang_first else String(sub)
			var value = inner[sub]
			if not seen_lang.has(lang):
				seen_lang[lang] = true
				res["langs"].append(lang)
			if not seen_key.has(key):
				seen_key[key] = true
				res["keys"].append(key)
			if typeof(value) != TYPE_STRING:
				res["warnings"].append("%s/%s is not a string; skipped" % [key, lang])
				continue
			if String(value).strip_edges() == "":
				res["empty_cells"] += 1
				continue
			res["rows"].append({"key": key, "lang": lang, "text": value})
	if res["langs"].is_empty():
		res["error"] = "JSON contains no translations"
		return res
	res["ok"] = true
	return res


## Load by extension (.json -> JSON, anything else -> CSV).
static func load_file(path: String, unescape: bool = true) -> Dictionary:
	if not FileAccess.file_exists(path):
		var res := _result()
		res["error"] = "File not found: %s" % path
		return res
	var text := FileAccess.get_file_as_string(path)
	if text.is_empty() and FileAccess.get_open_error() != OK:
		var res2 := _result()
		res2["error"] = "Cannot read %s (error %d)" % [path, FileAccess.get_open_error()]
		return res2
	if path.get_extension().to_lower() == "json":
		return parse_json(text)
	return parse_csv(text, unescape)


static func csv_escape(value) -> String:
	var s := str(value) if value != null else ""
	if s.contains("\"") or s.contains(",") or s.contains("\n") or s.contains("\r"):
		return "\"" + s.replace("\"", "\"\"") + "\""
	return s


## Findings -> CSV report, same columns/encoding as the HTML5 checker:
## key,lang,type,detail,source,target ; UTF-8 BOM ; CRLF line endings.
static func report_to_csv(findings: Array) -> String:
	var lines: Array[String] = [",".join(REPORT_HEADER)]
	for f in findings:
		var cells: Array[String] = []
		for col in REPORT_HEADER:
			cells.append(csv_escape(f.get(col, "")))
		lines.append(",".join(cells))
	return "\uFEFF" + "\r\n".join(lines) + "\r\n"


static func save_text(path: String, text: String) -> Error:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return FileAccess.get_open_error()
	f.store_string(text)
	f.close()
	return OK
