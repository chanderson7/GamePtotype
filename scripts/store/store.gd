## The Store: what this phone owns of what the game sells, and the one gate on it, which
## is beginning a new campaign as a paid people. The Vardish are always open, and a save
## always loads, whoever it was begun as. GameState.new_campaign doesn't ask: the screens
## that begin a campaign do (Home and New campaign), so tests and saves are never blocked.
##
## The owned set is kept on the phone (user://entitlements.json), so the game knows what
## it owns before the App Store answers, and offline. A purchase is added when the store
## confirms it, and taken away only by a refund, or by a restore the player asked for that
## comes back without it: a flaky network never locks a people someone paid for.
##
## One backend does the talking: StoreKit 2 on an iPhone (store_ios.gd), the dev store in
## the editor, tests and debug builds (store_dev.gd: buying is free and instant), and on any
## other release build, where nothing is sold, everything is open (store_open.gd).
extends Node

const Products = preload("res://scripts/data/products.gd")
const Cultures = preload("res://scripts/data/cultures.gd")
const StoreDev = preload("res://scripts/store/store_dev.gd")
const StoreIOS = preload("res://scripts/store/store_ios.gd")
const StoreOpen = preload("res://scripts/store/store_open.gd")

const PATH := "user://entitlements.json"

## The owned set changed: a purchase, a restore, a refund.
signal changed
## The store's prices arrived (or changed).
signal prices_changed
## A purchase ended. `message` says why it didn't go through; it is "" when the player
## cancelled, which needs no words.
signal purchase_finished(product: String, ok: bool, message: String)
## A restore ended, the same way.
signal restore_finished(ok: bool, message: String)

## Where the owned set is kept; tests point it elsewhere with use_file().
var path := PATH
## What the store is busy with: the product being bought, "restore", or "".
var busy := ""
var _owned := {}
var _prices := {}
var _backend: RefCounted


func _ready() -> void:
	_load()
	_backend = _pick_backend()
	_backend.setup(self)
	_backend.refresh()


func _pick_backend() -> RefCounted:
	if OS.get_name() == "iOS":
		return StoreIOS.new()
	if OS.is_debug_build():
		return StoreDev.new()
	return StoreOpen.new()


## Which backend is talking: "ios", "dev" or "open".
func backend_name() -> String:
	return String(_backend.call("name")) if _backend != null else ""


## Whether purchases can be made now (false on an iPhone whose StoreKit didn't load).
func available() -> bool:
	return _backend != null and bool(_backend.call("available"))


# ------------------------------------------------------------------------------ asking

## Whether `product` is owned, on its own or inside one that holds it (the bundle holds
## both singles).
func owned(product: String) -> bool:
	if _owned.has(product):
		return true
	var want := Products.peoples(product)
	if want.is_empty():
		return false
	for p in want:
		if not owned_people(String(p)):
			return false
	return true


## Whether a campaign can begin as `culture`: a free people, or one owned.
func owned_people(culture: String) -> bool:
	if not Products.is_paid(culture):
		return true
	if _backend != null and bool(_backend.call("owns_everything")):
		return true
	for p in _owned:
		if Products.peoples(String(p)).has(culture):
			return true
	return false


## The gate: {ok} for an open people; else {ok: false, product, reason}.
func can_begin_as(culture: String) -> Dictionary:
	if owned_people(culture):
		return {"ok": true}
	var product := Products.for_people(culture)
	return {"ok": false, "product": product,
		"reason": "The %s are a people to buy, once, on this Apple account." % Cultures.info(culture)["people"]}


## The paid peoples owned, in the game's order.
func owned_peoples() -> Array:
	var out := []
	for c in Cultures.ORDER:
		if Products.is_paid(c) and owned_people(c):
			out.append(c)
	return out


## Whether the bundle is worth offering: neither people is owned yet (with one owned, it
## would charge for that one twice).
func offers_both() -> bool:
	return owned_peoples().is_empty()


## The price to show for `product`, in the player's own currency, or "" until the store
## has answered (never a guess: a price shown is the price charged).
func price(product: String) -> String:
	return String(_prices.get(product, ""))


## "Buy · $3.99", or "Buy" until the price is known.
func price_label(word: String, product: String) -> String:
	var p := price(product)
	return word if p == "" else "%s · %s" % [word, p]


# ------------------------------------------------------------------------------ acting

## Buy `product`. purchase_finished follows (and changed, when it went through).
func buy(product: String) -> void:
	if busy != "" or not Products.has(product):
		return
	if owned(product):
		purchase_finished.emit(product, true, "")
		return
	if not available():
		purchase_finished.emit(product, false, "The App Store isn't available right now.")
		return
	busy = product
	_backend.call("buy", product)


## Ask the store again for everything this account has bought. Only on a player's tap:
## the App Store may ask them to sign in.
func restore() -> void:
	if busy != "":
		return
	if not available():
		restore_finished.emit(false, "The App Store isn't available right now.")
		return
	busy = "restore"
	_backend.call("restore")


## Ask the store for its prices and what this account owns (at launch; again after a
## failed answer).
func refresh() -> void:
	if _backend != null:
		_backend.call("refresh")


# ------------------------------------------------------------------------------ the backend's answers

## The store confirms `product` is owned.
func grant(product: String) -> void:
	if not Products.has(product) or _owned.has(product):
		return
	_owned[product] = true
	_save()
	changed.emit()


## The store says `product` was refunded (or its family sharing ended).
func revoke(product: String) -> void:
	if not _owned.erase(product):
		return
	_save()
	changed.emit()


## After a restore the player asked for: exactly these are owned.
func reconcile(products: Array) -> void:
	var now := {}
	for p in products:
		if Products.has(String(p)):
			now[String(p)] = true
	if now == _owned:
		return
	_owned = now
	_save()
	changed.emit()


func set_price(product: String, text: String) -> void:
	if not Products.has(product) or text == "" or _prices.get(product, "") == text:
		return
	_prices[product] = text
	prices_changed.emit()


func finish_purchase(product: String, ok: bool, message: String = "") -> void:
	if busy == product:
		busy = ""
	purchase_finished.emit(product, ok, message)


func finish_restore(ok: bool, message: String = "") -> void:
	if busy == "restore":
		busy = ""
	restore_finished.emit(ok, message)


# ------------------------------------------------------------------------------ the file

## For tests: keep the owned set in `file` instead (empty, if it doesn't exist), on the
## dev backend.
func use_file(file: String) -> void:
	path = file
	busy = ""
	_owned = {}
	_load()
	_backend = StoreDev.new()
	_backend.setup(self)
	_backend.refresh()
	changed.emit()


func _load() -> void:
	if not FileAccess.file_exists(path):
		return
	var data = JSON.parse_string(FileAccess.get_file_as_string(path))
	if data is Dictionary and data.get("owned") is Array:
		for p in data["owned"]:
			if Products.has(String(p)):
				_owned[String(p)] = true


func _save() -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		push_warning("Store: couldn't write %s" % path)
		return
	f.store_string(JSON.stringify({"version": 1, "owned": _owned.keys()}, "\t"))
