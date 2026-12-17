## The Store and its gate, on the dev backend: what's free, what's locked, what a purchase,
## a refund and a restore do, and how Home, New campaign and Settings show it.
## godot --headless --path . --script res://tests/store_tests.gd
extends SceneTree
const Cultures = preload("res://scripts/data/cultures.gd")
const Products = preload("res://scripts/data/products.gd")
const SaveSlots = preload("res://scripts/save_slots.gd")
var failures := 0
var gs
var store
var file := ""


func _init() -> void:
	_run.call_deferred()


func check(ok: bool, description: String) -> void:
	print("%s %s" % ["ok" if ok else "FAIL", description])
	if not ok:
		failures += 1


func _run() -> void:
	gs = root.get_node("GameState")
	store = root.get_node("Store")
	gs.persist = false
	var scratch := OS.get_environment("TMPDIR")
	if scratch == "":
		scratch = "/tmp"
	root.get_node("Sound").settings_path = scratch.path_join("vaskaria-store-test-%d.cfg" % OS.get_process_id())
	SaveSlots.dir = "user://store_test_saves_%d" % OS.get_process_id()
	file = scratch.path_join("vaskaria-entitlements-%d.json" % OS.get_process_id())
	DirAccess.remove_absolute(file)
	store.use_file(file)

	# What's sold.
	check(Products.for_people("vardish") == "" and not Products.is_paid("vardish"), "the Vardish are free")
	check(Products.for_people("kharzani") == Products.KHARZANI and Products.for_people("ryumon") == Products.RYUMON,
		"each paid people has its own product")
	check(Products.list_price(Products.KHARZANI) == "$3.99" and Products.list_price(Products.RYUMON) == "$3.99"
		and Products.list_price(Products.BOTH) == "$5.99", "the prices: $3.99 each, $5.99 for both")
	for p in Products.ORDER:
		check(RegEx.create_from_string("^[A-Za-z0-9_.]+$").search(p) != null, "%s is a valid App Store product ID" % p)
	for c in Products.PITCH:
		check(not (Products.PITCH[c]["gets"] as Array).is_empty(), "the %s's sheet says what buying them gives" % c)

	# Nothing owned.
	check(store.backend_name() == "dev", "tests run on the dev store")
	check(store.owned_people("vardish") and bool(store.can_begin_as("vardish")["ok"]), "a Vardish campaign can always begin")
	var gate: Dictionary = store.can_begin_as("kharzani")
	check(not bool(gate["ok"]) and gate["product"] == Products.KHARZANI and String(gate["reason"]) != "",
		"a Kharzani campaign can't, and the gate names the product")
	check(not store.owned_people("ryumon") and store.offers_both(), "nor a Ryumon one; both peoples are offered together")
	check(store.price(Products.KHARZANI) == "$3.99" and store.price_label("Buy", Products.BOTH) == "Buy · $5.99",
		"the dev store gives its prices")

	# A single.
	store.buy(Products.KHARZANI)
	check(store.busy == Products.KHARZANI, "buying marks the store busy")
	await process_frame
	await process_frame
	check(store.busy == "" and store.owned_people("kharzani") and not store.owned_people("ryumon"),
		"buying the Kharzani opens the Kharzani alone")
	check(not store.offers_both(), "with one owned, the bundle isn't offered (it would charge for it twice)")
	check(not store.owned(Products.BOTH), "owning a single isn't owning the bundle")
	var saved = JSON.parse_string(FileAccess.get_file_as_string(file))
	check(saved is Dictionary and (saved["owned"] as Array).has(Products.KHARZANI), "the purchase is kept on the phone")

	# The file survives a restart.
	store.use_file(file)
	check(store.owned_people("kharzani"), "and is still owned after a restart")

	# A refund takes it back.
	store.revoke(Products.KHARZANI)
	check(not store.owned_people("kharzani"), "a refund locks the people again")

	# The bundle opens both.
	store.grant(Products.BOTH)
	check(store.owned_people("kharzani") and store.owned_people("ryumon") and store.owned(Products.KHARZANI)
		and store.owned(Products.RYUMON), "the bundle owns both peoples and both singles")
	check(store.owned_peoples() == ["kharzani", "ryumon"], "owned_peoples lists them in the game's order")

	# A restore the player asked for sets exactly what the store lists.
	store.reconcile([Products.RYUMON])
	check(store.owned_people("ryumon") and not store.owned_people("kharzani"), "a restore keeps only what the account owns")
	store.reconcile([])

	# Saves are never locked: a Kharzani campaign plays with nothing owned.
	gs.new_campaign("kharzani")
	check(gs.has_campaign() and gs.culture == "kharzani", "GameState begins any people (the gate is in the screens)")
	gs.world = null

	# Home: locks on the paid peoples, and the big button opens the sheet.
	gs.load_problem = ""
	await open("title")
	var card_k = current_scene.find_child("People_kharzani", true, false).get_parent()
	var card_v = current_scene.find_child("People_vardish", true, false).get_parent()
	check(card_k.find_child("LockChip", true, false) != null and card_v.find_child("LockChip", true, false) == null,
		"Home: a lock on the Kharzani card, none on the Vardish")
	check(_has_text(card_k.find_child("LockChip", true, false), "$3.99"), "the lock shows the price")
	current_scene.find_child("People_kharzani", true, false).pressed.emit()
	var begin: Button = current_scene.find_child("BeginButton", true, false)
	check(begin.text == "Unlock the Kharzani · $3.99", "picking the Kharzani offers to unlock them")
	begin.pressed.emit()
	await process_frame
	var sheet = current_scene.get_node_or_null("PeopleSheet")
	check(sheet != null and current_scene.scene_file_path.ends_with("title.tscn"), "and opens their sheet, not a campaign")
	var buy: Button = sheet.find_child("BuyPeople", true, false)
	var both: Button = sheet.find_child("BuyBoth", true, false)
	check(buy.text == "Buy · $3.99" and both.visible and both.text == "Both peoples · $5.99"
		and sheet.find_child("RestorePurchases", true, false) != null, "the sheet: Buy, Both peoples and Restore, with prices")
	check(sheet.find_child("WhatYouGet", true, false) != null and _has_text(sheet, "Khalun"), "and what beginning as them gives")
	buy.pressed.emit()
	check(buy.disabled and buy.text == "…", "Buy waits while the store answers")
	await process_frame
	await process_frame
	await process_frame
	check(current_scene.get_node_or_null("PeopleSheet") == null, "bought: the sheet closes")
	check(card_k.find_child("LockChip", true, false) == null and begin.text == "Begin as the Kharzani",
		"and Home lights the Kharzani to begin")
	current_scene.find_child("People_ryumon", true, false).pressed.emit()
	begin.pressed.emit()
	await process_frame
	sheet = current_scene.get_node_or_null("PeopleSheet")
	check(sheet != null and not sheet.find_child("BuyBoth", true, false).visible, "with the Kharzani owned, the Ryumon sheet offers no bundle")
	store.reconcile([])

	# New campaign: Unlock on the paid peoples, Lead on the Vardish; a locked one opens the sheet.
	await open("new_campaign")
	var lead_v: Button = current_scene.find_child("Lead_vardish", true, false)
	var lead_r: Button = current_scene.find_child("Lead_ryumon", true, false)
	check(lead_v.text == "Lead the Vardish" and lead_r.text == "Unlock the Ryumon · $3.99", "New campaign: Lead and Unlock")
	lead_r.pressed.emit()
	await process_frame
	check(current_scene.get_node_or_null("PeopleSheet") != null and not gs.has_campaign(), "a locked people opens its sheet and begins nothing")
	store.grant(Products.RYUMON)
	await process_frame
	check(lead_r.text == "Lead the Ryumon" and current_scene.get_node_or_null("PeopleSheet") == null,
		"a purchase that lands while it's open unlocks the card")
	store.reconcile([])

	# Settings: what you can begin as, and Restore.
	await open("settings")
	check(_has_text(current_scene.find_child("OwnedPeoples", true, false), "You can begin as the Vardish."),
		"Settings: the peoples you can begin as")
	var restore: Button = current_scene.find_child("RestorePurchases", true, false)
	check(restore != null and not restore.disabled, "and a Restore purchases button")
	restore.pressed.emit()
	await process_frame
	await process_frame
	check(_has_text(current_scene, "Nothing to restore"), "a restore with nothing bought says so")

	DirAccess.remove_absolute(file)
	print("store tests: %d failure(s)" % failures)
	quit(1 if failures > 0 else 0)


func open(scene: String) -> void:
	change_scene_to_file("res://scenes/%s.tscn" % scene)
	await process_frame
	await process_frame


func _has_text(node: Node, text: String) -> bool:
	if node == null:
		return false
	if (node is Label or node is Button) and String(node.text).contains(text):
		return true
	for c in node.get_children():
		if _has_text(c, text):
			return true
	return false
