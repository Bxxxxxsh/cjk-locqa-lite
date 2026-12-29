@tool
extends VBoxContainer
## CJK LocQA Lite editor dock: pick a translation table, choose the
## source language, run kinsoku/spacing + placeholder/BBCode checks,
## list findings, export a CSV report. UI is built in code (no .tscn).
## Public methods load_table / set_source_language / run_checks /
## export_csv are also driven headlessly by tests/run_lite_tests.gd.

const TableIO := preload("res://addons/cjk_locqa_lite/core/table_io.gd")
const Runner := preload("res://addons/cjk_locqa_lite/core/runner.gd")

var table: Dictionary = {}
var table_path := ""
var findings: Array = []

var _table_label: Label
var _source: OptionButton
var _run_btn: Button
var _export_btn: Button
var _status: Label
var _list: ItemList
var _dialog: EditorFileDialog
var _dialog_purpose := ""


func _init() -> void:
	name = "CJK LocQA Lite"
	custom_minimum_size = Vector2(220, 300)
	_build_ui()


func _build_ui() -> void:
	var row := HBoxContainer.new()
	add_child(row)
	var table_btn := Button.new()
	table_btn.text = "Table..."
	table_btn.tooltip_text = "Pick a CSV (key + language columns) or JSON {key:{lang:text}} table"
	table_btn.pressed.connect(_open_dialog.bind("table"))
	row.add_child(table_btn)
	_table_label = _path_label("(no table)")
	row.add_child(_table_label)


	var grid := GridContainer.new()
	grid.columns = 2
	add_child(grid)
	grid.add_child(_label("Source language"))
	_source = OptionButton.new()
	_source.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(_source)

	row = HBoxContainer.new()
	add_child(row)
	_run_btn = Button.new()
	_run_btn.text = "Run checks"
	_run_btn.disabled = true
	_run_btn.pressed.connect(run_checks)
	row.add_child(_run_btn)
	_export_btn = Button.new()
	_export_btn.text = "Export CSV..."
	_export_btn.disabled = true
	_export_btn.pressed.connect(_open_dialog.bind("export"))
	row.add_child(_export_btn)

	_status = Label.new()
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.text = "Load a translation table to start."
	add_child(_status)

	_list = ItemList.new()
	_list.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_list.custom_minimum_size = Vector2(0, 200)
	add_child(_list)


func _label(text: String) -> Label:
	var l := Label.new()
	l.text = text
	return l


func _path_label(text: String) -> Label:
	var l := _label(text)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	l.clip_text = true
	return l




# ------------------------------------------------------------ public API

func load_table(path: String) -> bool:
	table = TableIO.load_file(path)
	findings.clear()
	_list.clear()
	_export_btn.disabled = true
	if not table.get("ok", false):
		table_path = ""
		_table_label.text = "(no table)"
		_run_btn.disabled = true
		_status.text = "Could not load table: %s" % table.get("error", "?")
		return false
	table_path = path
	_table_label.text = path.get_file()
	_table_label.tooltip_text = path
	_source.clear()
	var langs: Array = table["langs"]
	var pick := 0
	for i in langs.size():
		_source.add_item(langs[i])
		if Runner.lang_base(langs[i]) == "en":
			pick = i
	_source.select(pick)
	_run_btn.disabled = false
	_status.text = "Loaded %d keys, %d languages (%s), %d text cells, %d empty cells.%s" % [
			table["keys"].size(), langs.size(), ", ".join(PackedStringArray(langs)),
			table["rows"].size(), table["empty_cells"],
			"" if table["warnings"].is_empty() else " Warnings: " + "; ".join(PackedStringArray(table["warnings"]))]
	return true




func set_source_language(lang: String) -> void:
	for i in _source.item_count:
		if _source.get_item_text(i) == lang:
			_source.select(i)




func run_checks() -> Array:
	findings.clear()
	_list.clear()
	if not table.get("ok", false):
		_status.text = "Load a translation table first."
		return findings
	var source := _source.get_item_text(_source.selected) if _source.selected >= 0 else ""
	findings = Runner.run_all(table["rows"], {"source_lang": source})
	for f in findings:
		var idx := _list.add_item("[%s] %s (%s): %s" % [f["type"], f["key"], f["lang"], f["detail"]])
		_list.set_item_tooltip(idx, "source: %s\ntarget: %s" % [f["source"], f["target"]])
	var counts := Runner.count_by_check(findings)
	_status.text = "%d findings - kinsoku/spacing %d, placeholder %d." % [
			findings.size(), counts["kinsoku"], counts["placeholder"]]
	_export_btn.disabled = findings.is_empty()
	return findings


func export_csv(path: String) -> Error:
	var err := TableIO.save_text(path, TableIO.report_to_csv(findings))
	_status.text = ("Report written: %s" % path) if err == OK else ("Export failed (error %d): %s" % [err, path])
	return err


# --------------------------------------------------------------- dialogs

func _open_dialog(purpose: String) -> void:
	if _dialog == null:
		_dialog = EditorFileDialog.new()
		_dialog.access = EditorFileDialog.ACCESS_FILESYSTEM
		_dialog.file_selected.connect(_on_file_selected)
		add_child(_dialog)
	_dialog_purpose = purpose
	_dialog.clear_filters()
	match purpose:
		"table":
			_dialog.file_mode = EditorFileDialog.FILE_MODE_OPEN_FILE
			_dialog.title = "Open translation table"
			_dialog.add_filter("*.csv, *.json", "Translation table")
		"export":
			_dialog.file_mode = EditorFileDialog.FILE_MODE_SAVE_FILE
			_dialog.title = "Export CSV report"
			_dialog.add_filter("*.csv", "CSV report")
			_dialog.current_file = "cjk-locqa-lite-issues.csv"
	_dialog.popup_centered_ratio(0.6)


func _on_file_selected(path: String) -> void:
	match _dialog_purpose:
		"table":
			load_table(path)
		"export":
			export_csv(path)
