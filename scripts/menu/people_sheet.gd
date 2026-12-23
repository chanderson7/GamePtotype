## The sheet for a paid people, opened from its card on Home or New campaign. From the top:
## their capital, with their own music playing over it; a battle to try them in, free;
## a line about them; how their own troops fight; what beginning as them gives; and,
## pinned at the foot while the rest scrolls, the buttons to buy them (alone, or both
## peoples while neither is owned) or restore an earlier purchase. Once the people is
## owned the sheet closes and `on_owned` runs, so the card behind can light up.
## Problems are one quiet line under the buttons, never a box to dismiss.
##
## The trial battle is a sandbox battle (scripts/menu/sandbox.gd) set up from
## Products.TRIAL: nothing of a campaign is touched. When it's over the page it was tried
## from is built again with this sheet open on it (`reopen`).
extends Node

const Style = preload("res://scripts/ui/style.gd")
const Widgets = preload("res://scripts/ui/widgets.gd")
const Page = preload("res://scripts/ui/menu_page.gd")
const Cultures = preload("res://scripts/data/cultures.gd")
const Products = preload("res://scripts/data/products.gd")
const Units = preload("res://scripts/data/units.gd")
const WorldData = preload("res://scripts/world/world_data.gd")
const SettlementVista = preload("res://scripts/ui/settlement_vista.gd")
const Heraldry = preload("res://scripts/ui/heraldry.gd")
const UnitArt = preload("res://scripts/art/unit_art.gd")
## Loaded when a trial is set up, not with Home: it brings the whole battle with it.
const SANDBOX := "res://scripts/menu/sandbox.gd"
const SHEET := "PeopleSheet"
## How tall the capital stands at the top of the sheet: its lower part, the city and its
## gate, with the sky above cut short so the troops still fit on the first screen.
const CAPITAL_HEIGHT := 264.0
## A troop's portrait in How they fight, and the small one in What you get.
const PORTRAIT := 72.0
const PORTRAIT_SMALL := 44.0
## The ground under a portrait is drawn at the battlefield's own pixel size.
const GROUND_PIXEL := 3.0
## The trial: the hour it's fought at, and the field.
const TRIAL_HOUR := 12.0
const TRIAL_SITE := "open"

## The people whose trial battle was just fought: the page it was tried from opens their
## sheet again as it's built (reopen_on).
static var reopen := ""

var culture := ""
var _product := ""
var _on_owned: Callable
var _buy: Button
var _both: Button
var _restore: Button
var _note: Label
var _closed := false
## The music that was playing when the sheet opened, put back when it closes; and whether
## it's closing for the trial battle (which has music of its own).
var _music_before := ""
var _trying := false


## Open the sheet for `culture` over `host` (once: a second tap while it's up does nothing).
static func open(host: Control, culture_id: String, on_owned: Callable = Callable()) -> Node:
	if host.get_node_or_null(SHEET) != null:
		return null
	var info := Cultures.info(culture_id)
	var me: Node = load("res://scripts/menu/people_sheet.gd").new()
	me.name = "PeopleSheetLogic"
	var col := Widgets.sheet(host, "The %s" % info["people"], SHEET, func(): me.call("_on_sheet_closed"))
	col.add_child(me)
	me.call("_build", col, culture_id, on_owned)
	return me


## The page being built after a trial battle: the sheet of the people just tried, open
## again on `host`, unless they've been bought since (or it isn't one to buy).
static func reopen_on(host: Control, on_owned: Callable = Callable()) -> Node:
	var c := reopen
	reopen = ""
	if c == "" or not Products.is_paid(c) or Store.owned_people(c):
		return null
	return open(host, c, on_owned)


# ---------------------------------------------------------------- the trial battle

## The battle the trial of `culture` is, as the battle screen reads it: a sandbox battle
## with the trial's troops, on the people's own ground, and `back` the page to return to.
static func trial_pending(culture_id: String, back: String) -> Dictionary:
	var t: Dictionary = Products.TRIAL[culture_id]
	var sandbox: GDScript = load(SANDBOX)
	var s: Dictionary = sandbox.call("default_setup")
	s["site"] = TRIAL_SITE
	s["land"] = culture_id
	s["seed"] = int(t.get("seed", 1))
	s["temper"] = String(t.get("temper", ""))
	var out: Dictionary = sandbox.call("pending", s)
	out["army"] = _trial_roster(t["mine"], 9000)
	out["enemy"] = _trial_roster(t["enemy"], 9100)
	out["culture"] = Units.culture(String((t["enemy"] as Array)[0]))
	# A realm's army, under its banner, not a band of brigands.
	out["is_lord"] = true
	out["enemy_faction"] = Heraldry.realm_of_culture(String(out["culture"]))
	out["hour"] = TRIAL_HOUR
	out["trial"] = culture_id
	out["trial_back"] = back
	out["music"] = culture_id
	# The same field every time, but not the same fight: the battle's own dice are the clock's.
	out["seed"] = 0
	# Fought at a campaign battle's pace, not the sandbox's.
	out.erase("places")
	out.erase("pace")
	return out


## Full squads of `units`, numbered from `base`; tier 2 units come trained.
static func _trial_roster(units: Array, base: int) -> Array:
	var out := []
	for i in units.size():
		var id := String(units[i])
		var trained := Units.tier(id) >= 2
		out.append({"id": base + i, "type": Units.role(id), "unit": id, "men": Units.full_size(id),
			"culture": Units.culture(id), "xp": 20 if trained else 0, "level": 2 if trained else 1})
	return out


## Fight the trial of `culture` now; afterwards, `back` with the sheet open again.
static func try_battle(culture_id: String, back: String) -> void:
	GameState.pending_battle = trial_pending(culture_id, back)
	Scenes.go("res://scenes/battle.tscn")


# ---------------------------------------------------------------- the sheet

func _build(col: VBoxContainer, culture_id: String, on_owned: Callable) -> void:
	culture = culture_id
	_product = Products.for_people(culture)
	_on_owned = on_owned
	var info := Cultures.info(culture)
	var pitch: Dictionary = Products.PITCH.get(culture, {})
	col.add_theme_constant_override("separation", 14)
	col.add_child(Style.label(String(info["realm"]), Style.SMALL, Style.BRASS))
	# Their capital, with their theme playing over it.
	var music: Array = pitch.get("music", [])
	if not music.is_empty():
		_music_before = Sound.current_music()
		Sound.play_music(String(music[0]))
	var stage := Control.new()
	stage.name = "SheetCapital"
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage.clip_contents = true
	if Style.illustrations_on():
		stage.custom_minimum_size = Vector2(0, CAPITAL_HEIGHT)
		# The scene keeps its own shape (as tall as its width calls for), standing on the
		# box's foot: what doesn't fit is sky.
		var scene := SettlementVista.make(String(WorldData.capital_of_culture(culture)), null, CAPITAL_HEIGHT)
		scene.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
		scene.grow_vertical = Control.GROW_DIRECTION_BEGIN
		stage.add_child(scene)
		var rim := Panel.new()
		rim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		rim.mouse_filter = Control.MOUSE_FILTER_IGNORE
		rim.add_theme_stylebox_override("panel", Style.box(Color(0, 0, 0, 0), Style.RULE, 2, 6))
		stage.add_child(rim)
	if not music.is_empty():
		var playing := _playing_chip(String(music[1]))
		if Style.illustrations_on():
			playing.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT)
			playing.grow_vertical = Control.GROW_DIRECTION_BEGIN
			playing.offset_left = 12
			playing.offset_bottom = -12
			stage.add_child(playing)
		else:
			stage.custom_minimum_size = Vector2(0, 0)
			col.add_child(playing)
	if Style.illustrations_on():
		col.add_child(stage)
	# A battle to try them in.
	if Products.TRIAL.has(culture):
		var try_box := VBoxContainer.new()
		try_box.add_theme_constant_override("separation", 6)
		col.add_child(try_box)
		var try_it := Page.button("Try a battle as the %s" % info["people"], _try, true)
		try_it.name = "TryBattle"
		try_it.icon = Widgets.icon("fight")
		try_box.add_child(try_it)
		var cap := Page.note(Products.TRIAL_WORDS % Products.TRIAL[culture]["line"], Style.SMALL)
		cap.name = "TryCaption"
		cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		try_box.add_child(cap)
	col.add_child(Page.note(String(pitch.get("line", info["blurb"])), Style.BODY, Style.TEXT))
	# How their own troops fight.
	var fight := VBoxContainer.new()
	fight.name = "HowTheyFight"
	fight.add_theme_constant_override("separation", 10)
	col.add_child(fight)
	fight.add_child(Widgets.section("How they fight"))
	for t in pitch.get("troops", []):
		fight.add_child(_troop_row(String(t[0]), String(t[1])))
	# What beginning as them gives.
	var gets := VBoxContainer.new()
	gets.name = "WhatYouGet"
	gets.add_theme_constant_override("separation", 10)
	col.add_child(gets)
	gets.add_child(Widgets.section("What you get"))
	if pitch.has("city"):
		gets.add_child(_get_row(Widgets.icon_rect("keep", PORTRAIT_SMALL), String(pitch["city"])))
	var sig := String(Units.SIGNATURE.get(culture, ""))
	if sig != "":
		gets.add_child(_get_row(portrait(sig, culture, PORTRAIT_SMALL),
			"%s in your company from the first day" % Units.display_name(sig)))
	if pitch.has("captains"):
		gets.add_child(_get_row(_banner(Heraldry.realm_of_culture(culture)), String(pitch["captains"])))
	col.add_child(Page.note(Products.ALREADY_YOURS, Style.SMALL))
	# The price, pinned under it all.
	var foot := Widgets.sheet_footer(col)
	var pair := HBoxContainer.new()
	pair.name = "BuyButtons"
	pair.add_theme_constant_override("separation", 12)
	foot.add_child(pair)
	_buy = Page.button("", func(): _start(_product), true)
	_buy.name = "BuyPeople"
	_buy.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pair.add_child(_buy)
	_both = Page.button("", func(): _start(Products.BOTH))
	_both.name = "BuyBoth"
	_both.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	pair.add_child(_both)
	_restore = Page.button("Restore purchases", _start_restore)
	_restore.name = "RestorePurchases"
	_restore.flat = true
	_restore.custom_minimum_size.y = 56
	_restore.add_theme_font_size_override("font_size", Style.text_size(Style.SMALL))
	_restore.add_theme_color_override("font_color", Style.MUTED)
	foot.add_child(_restore)
	_note = Page.note("", Style.SMALL)
	_note.name = "StoreNote"
	_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	foot.add_child(_note)
	Store.changed.connect(_on_changed)
	Store.prices_changed.connect(_show)
	Store.purchase_finished.connect(_on_purchase_finished)
	Store.restore_finished.connect(_on_restore_finished)
	_show()
	if not Store.available():
		_say("The App Store isn't available right now.")
	_buy.grab_focus.call_deferred()


## "Playing The Red Waste", on a dark chip over the capital: a note drawn, then the words.
static func _playing_chip(title: String) -> PanelContainer:
	var chip := PanelContainer.new()
	chip.name = "Playing"
	chip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sb := Style.box(Color(0.07, 0.06, 0.05, 0.82), Color(Style.BRASS, 0.35), 1, 40)
	sb.content_margin_left = 12
	sb.content_margin_right = 16
	sb.content_margin_top = 5
	sb.content_margin_bottom = 5
	chip.add_theme_stylebox_override("panel", sb)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	chip.add_child(row)
	var note := Control.new()
	note.custom_minimum_size = Vector2(16, 24)
	note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	note.draw.connect(func():
		var s := note.size
		var head := Vector2(s.x * 0.36, s.y * 0.74)
		note.draw_circle(head, s.x * 0.26, Style.TEXT)
		var top := Vector2(head.x + s.x * 0.22, s.y * 0.12)
		note.draw_line(Vector2(top.x, head.y), top, Style.TEXT, 2.0)
		note.draw_line(top, Vector2(top.x + s.x * 0.36, s.y * 0.36), Style.TEXT, 2.0))
	row.add_child(note)
	row.add_child(Style.label("Playing", Style.SMALL, Style.TEXT))
	var name_label := Style.label(title, Style.SMALL, Style.BRASS)
	name_label.name = "MusicTitle"
	row.add_child(name_label)
	return chip


## A troop of theirs on their own ground, standing as in battle: for rows and cards.
static func portrait(unit_id: String, land: String, size: float) -> Control:
	var c := Control.new()
	c.name = "Portrait"
	c.custom_minimum_size = Vector2(size, size)
	c.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.clip_contents = true
	c.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	var ground := UnitArt.ground(land)
	var troop := UnitArt.icon(unit_id, 0, Units.culture(unit_id))
	c.draw.connect(func():
		var r := Rect2(Vector2.ZERO, c.size)
		c.draw_texture_rect_region(ground, r, Rect2(Vector2.ZERO, c.size / GROUND_PIXEL))
		# The portrait is 22 pixels drawn twice over; here as large as whole pixels allow.
		var k := maxf(1.0, floorf(c.size.x / float(UnitArt.ICON_SIZE)))
		var side := float(UnitArt.ICON_SIZE) * k
		c.draw_texture_rect(troop, Rect2((c.size - Vector2(side, side)) * 0.5, Vector2(side, side)), false)
		c.draw_rect(r, Color(Style.RULE, 0.9), false, 2.0))
	return c


func _troop_row(unit_id: String, line: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.name = "Troop_%s" % unit_id
	row.add_theme_constant_override("separation", 16)
	row.add_child(portrait(unit_id, culture, PORTRAIT))
	var words := VBoxContainer.new()
	words.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	words.add_theme_constant_override("separation", 2)
	words.add_child(Style.label(Units.display_name(unit_id), Style.BODY, Style.TEXT))
	words.add_child(Page.note(line, Style.SMALL))
	row.add_child(words)
	return row


func _get_row(mark: Control, text: String) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 14)
	mark.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	row.add_child(mark)
	var words := Page.note(text, Style.SMALL, Style.TEXT)
	words.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	row.add_child(words)
	return row


## Their realm's banner, small, for the captains who serve under it.
static func _banner(realm: String) -> Control:
	var c := Control.new()
	c.custom_minimum_size = Vector2(PORTRAIT_SMALL, PORTRAIT_SMALL)
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	c.draw.connect(func():
		Heraldry.realm_banner(c, realm, Rect2(Vector2(6, 2), c.size - Vector2(10, 4))))
	return c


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


## Off to the trial battle; the page it's tried from has this sheet back afterwards.
func _try() -> void:
	if _trying or Store.busy != "":
		return
	_trying = true
	var here := get_tree().current_scene
	try_battle(culture, here.scene_file_path if here != null else "res://scenes/title.tscn")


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


## However the sheet goes (closed, tapped off, or bought), the page's own music comes back;
## not for the trial, which brings its own.
func _on_sheet_closed() -> void:
	_closed = true
	if not _trying and _music_before != "":
		Sound.play_music(_music_before)
