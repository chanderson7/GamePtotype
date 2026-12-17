## A release build where nothing is sold (a computer build, say): every people is open,
## and there's nothing to buy or restore.
extends RefCounted


func name() -> String:
	return "open"


func available() -> bool:
	return false


func owns_everything() -> bool:
	return true


func setup(_store: Node) -> void:
	pass


func refresh() -> void:
	pass


func buy(_product: String) -> void:
	pass


func restore() -> void:
	pass
