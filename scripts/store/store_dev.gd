## The dev store, for the editor, the tests and debug builds: every product costs its US
## price, and buying or restoring answers at once. What it owns is the Store's own file.
## For screenshots, `-- --own=all` opens every people for the run and `-- --own=none`
## locks them (neither touches the file).
extends RefCounted

const Products = preload("res://scripts/data/products.gd")

var _store: Node
var _all := false


func name() -> String:
	return "dev"


func available() -> bool:
	return true


func owns_everything() -> bool:
	return _all


func setup(store: Node) -> void:
	_store = store
	for arg in OS.get_cmdline_user_args():
		if arg == "--own=all":
			_all = true
		elif arg == "--own=none":
			store._owned = {}


func refresh() -> void:
	for p in Products.ORDER:
		_store.set_price(p, Products.list_price(p))


func buy(product: String) -> void:
	_answer.call_deferred(product)


func _answer(product: String) -> void:
	_store.grant(product)
	_store.finish_purchase(product, true, "")


func restore() -> void:
	_store.finish_restore.call_deferred(true, "")
