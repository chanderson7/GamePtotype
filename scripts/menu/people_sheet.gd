## The sheet for a paid people, opened from its card on Home or New campaign: their
## capital, what beginning as them gives, and the buttons to buy them (alone, or both
## peoples while neither is owned) or restore an earlier purchase. Once the people is
## owned the sheet closes and `on_owned` runs, so the card behind can light up.
## Problems are one quiet line under the buttons, never a box to dismiss.
extends Node

const Style = preload("res://scripts/ui/style.gd")
const Widgets = preload("res://scripts/ui/widgets.gd")
const Page = preload("res://scripts/ui/menu_page.gd")
const Cultures = preload("res://scripts/data/cultures.gd")
const Products = preload("res://scripts/data/products.gd")
const WorldData = preload("res://scripts/world/world_data.gd")
const SettlementVista = preload("res://scripts/ui/settlement_vista.gd")
const SHEET := "PeopleSheet"

var culture := ""
var _product := ""
var _on_owned: Callable
var _buy: Button
var _both: Button
var _restore: Button
var _note: Label
var _closed := false


## Open the sheet for `culture` over `host` (once: a second tap while it's up does nothing).
static func open(host: Control, culture_id: String, on_owned: Callable = Callable()) -> Node:
	if host.get_node_or_null(SHEET) != null:
		return null
	var info := Cultures.info(culture_id)
	var col := Widgets.sheet(host, "The %s" % info["people"], SHEET)
	var me: Node = load("res://scripts/menu/people_sheet.gd").new()
	me.name = "PeopleSheetLogic"
	col.add_child(me)
	me.call("_build", col, culture_id, on_owned)
	return me


func _build(col: VBoxContainer, culture_id: String, on_owned: Callable) -> void:
	culture = culture_id
	_product = Products.for_people(culture)
	_on_owned = on_owned
	var info := Cultures.info(culture)
	var pitch: Dictionary = Products.PITCH.get(culture, {})
	var realm := Style.label(String(info["realm"]), Style.SMALL, Style.BRASS)
	col.add_child(realm)
	if Style.illustrations_on():
		var scene := SettlementVista.make(String(WorldData.capital_of_culture(culture)), null, 200.0)
		scene.name = "SheetCapital"
		col.add_child(scene)
	col.add_child(Page.note(String(pitch.get("line", info["blurb"])), Style.BODY, Style.TEXT))
	var gets := VBoxContainer.new()
	gets.name = "WhatYouGet"
	gets.add_theme_constant_override("separation", 8)
	col.add_child(gets)
	gets.add_child(Widgets.section("What you get"))
	for line in pitch.get("gets", []):
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 12)
		var mark := Style.label("◆", Style.SMALL, Style.BRASS)
		mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		row.add_child(mark)
		row.add_child(Page.note(String(line), Style.SMALL, Style.TEXT))
		gets.add_child(row)
	col.add_child(Page.note(Products.ALREADY_YOURS, Style.SMALL))
	_buy = Page.button("", func(): _start(_product), true)
	_buy.name = "BuyPeople"
	col.add_child(_buy)
	_both = Page.button("", func(): _start(Products.BOTH))
	_both.name = "BuyBoth"
	col.add_child(_both)
	_restore = Page.button("Restore purchases", _start_restore)
	_restore.name = "RestorePurchases"
	_restore.flat = true
	_restore.add_theme_font_size_override("font_size", Style.text_size(Style.SMALL))
	_restore.add_theme_color_override("font_color", Style.MUTED)
	col.add_child(_restore)
	_note = Page.note("", Style.SMALL)
	_note.name = "StoreNote"
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_note)
	Store.changed.connect(_on_changed)
	Store.prices_changed.connect(_show)
	Store.purchase_finished.connect(_on_purchase_finished)
	Store.restore_finished.connect(_on_restore_finished)
	_show()
	if not Store.available():
		_say("The App Store isn't available right now.")
	_buy.grab_focus.call_deferred()


## The buttons as the store stands: prices when known, "…" while it's busy.
func _show() -> void:
	var waiting := Store.busy != ""
	_buy.text = "…" if Store.busy == _product else Store.price_label("Buy", _product)
	_both.text = "…" if Store.busy == Products.BOTH else Store.price_label("Both peoples", Products.BOTH)
	_both.visible = Store.offers_both()
	_restore.text = "…" if Store.busy == "restore" else "Restore purchases"
	for b in [_buy, _both, _restore]:
		b.disabled = waiting or not Store.available()


func _say(text: String, color: Color = Style.MUTED) -> void:
	_note.text = text
	_note.add_theme_color_override("font_color", color)
	_note.visible = text != ""


func _start(product: String) -> void:
	_say("")
	Store.buy(product)
	_show()


func _start_restore() -> void:
	_say("")
	Store.restore()
	_show()


func _on_changed() -> void:
	if Store.owned_people(culture):
		_close()
	else:
		_show()


func _on_purchase_finished(_product_id: String, ok: bool, message: String) -> void:
	_show()
	if not ok:
		_say(message, Style.ENEMY_LIGHT if message != "" else Style.MUTED)
	elif Store.owned_people(culture):
		_close()


func _on_restore_finished(ok: bool, message: String) -> void:
	_show()
	if not ok:
		_say(message, Style.ENEMY_LIGHT if message != "" else Style.MUTED)
	elif Store.owned_people(culture):
		_close()
	else:
		_say("Nothing to restore: this Apple account hasn't bought the %s." % Cultures.info(culture)["people"])


func _close() -> void:
	if _closed:
		return
	_closed = true
	Widgets.close_sheet(self)
	if _on_owned.is_valid():
		_on_owned.call()
