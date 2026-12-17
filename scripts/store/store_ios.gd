## The App Store, through StoreKit 2: GodotApplePlugins' StoreKitManager
## (addons/GodotApplePluginsStoreKit, which tools/testflight.sh downloads before an iPhone
## export). The only file that knows the plugin. Everything is reached by name, so the game
## still runs where the plugin isn't loaded: then nothing can be bought, and the Store says
## the App Store isn't available.
##
## Only verified transactions count. A purchase is delivered (the Store grants it) and
## then finished; StoreKit sends anything unfinished, or bought elsewhere (another phone,
## Ask to Buy approved later, a refund), again on the next launch.
extends RefCounted

const Products = preload("res://scripts/data/products.gd")

## StoreKitManager's status codes (its StoreKitStatus enum).
const OK := 0
const USER_CANCELLED := 4
const PURCHASE_PENDING := 5

var _store: Node
var _kit: Object
## The store's own products, by id, once they've loaded: purchase() takes one of these.
var _products := {}
## A restore the player asked for is waiting on the entitlements it fetched.
var _restoring := false


func name() -> String:
	return "ios"


func available() -> bool:
	return _kit != null


func owns_everything() -> bool:
	return false


func setup(store: Node) -> void:
	_store = store
	if not ClassDB.class_exists("StoreKitManager"):
		push_warning("Store: StoreKitManager isn't loaded; nothing can be bought on this build.")
		return
	_kit = ClassDB.instantiate("StoreKitManager")
	_kit.connect("products_request_completed", _on_products)
	_kit.connect("purchase_completed", _on_purchase)
	_kit.connect("transaction_updated", _on_transaction)
	_kit.connect("unverified_transaction_updated", _on_unverified)
	_kit.connect("current_entitlements_fetch_completed", _on_entitlements)
	_kit.connect("restore_completed", _on_restore)
	# Listens for transactions from now on, and sends any left unfinished.
	_kit.call("start")


func refresh() -> void:
	if _kit == null:
		return
	_kit.call("request_products", PackedStringArray(Products.ORDER))
	_kit.call("fetch_current_entitlements")


func buy(product: String) -> void:
	if not _products.has(product):
		# The prices haven't come yet (no network at launch, say): ask again, and say so.
		refresh()
		_store.finish_purchase(product, false, "The App Store hasn't answered yet. Check your connection and try again.")
		return
	_kit.call("purchase", _products[product])


func restore() -> void:
	_kit.call("restore_purchases")


func _on_products(products: Array, status: int) -> void:
	if status != OK:
		return
	for p in products:
		if p == null:
			continue
		var id := String(p.get("product_id"))
		if Products.has(id):
			_products[id] = p
			_store.set_price(id, String(p.get("display_price")))


func _on_purchase(transaction: Object, status: int, _message: String) -> void:
	var product := String(_store.busy)
	if status == OK and transaction != null:
		_deliver(transaction)
		_store.finish_purchase(String(transaction.get("product_id")), true, "")
	elif status == USER_CANCELLED:
		_store.finish_purchase(product, false, "")
	elif status == PURCHASE_PENDING:
		_store.finish_purchase(product, false, "Waiting for approval. The people opens as soon as it's approved.")
	else:
		_store.finish_purchase(product, false, "The purchase didn't go through. You haven't been charged.")


## A verified transaction from anywhere: this launch's leftovers, another device, a refund.
func _on_transaction(transaction: Object) -> void:
	if transaction != null:
		_deliver(transaction)


func _on_unverified(transaction: Object, _error: int) -> void:
	# Never grant on a transaction StoreKit couldn't verify; leave it unfinished.
	if transaction != null:
		push_warning("Store: unverified transaction for %s" % String(transaction.get("product_id")))


func _deliver(transaction: Object) -> void:
	var id := String(transaction.get("product_id"))
	if float(transaction.get("revocation_date")) > 0.0:
		_store.revoke(id)
	else:
		_store.grant(id)
	transaction.call("finish")


func _on_restore(status: int, _message: String) -> void:
	if status == OK:
		# The App Store is in step again: what it now lists is what this account owns.
		_restoring = true
		_kit.call("fetch_current_entitlements")
	elif status == USER_CANCELLED:
		_store.finish_restore(false, "")
	else:
		_store.finish_restore(false, "Couldn't reach the App Store. Check your connection and try again.")


func _on_entitlements(entitlements: Array) -> void:
	if not _restoring:
		# At launch: each one already came through transaction_updated and was granted.
		return
	_restoring = false
	var ids := []
	for t in entitlements:
		if t != null and float(t.get("revocation_date")) <= 0.0:
			ids.append(String(t.get("product_id")))
	_store.reconcile(ids)
	_store.finish_restore(true, "")
