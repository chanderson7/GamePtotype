## The map's camera: it opens close on your army and keeps it in view as it rides, stepping
## out so a long road shows whole; a sheet holds what it's about in the open map above it;
## a drag lets go, and the Find button, the arrow at the edge or a double-tap bring it back.
## Your army is drawn bigger than the lords around it, with a marker over it.
extends SceneTree

const Data = preload("res://scripts/world/world_data.gd")

var failures := 0
var map
var gs
var w


func check(ok: bool, message: String) -> void:
	print(("  ok    " if ok else "  FAIL  ") + message)
	if not ok:
		failures += 1


## Lets the camera settle, as frames would, without waiting on the clock.
func settle(frames := 240) -> void:
	for i in frames:
		map._update_camera(1.0 / 60.0)


func middle_of(open: Rect2) -> Rect2:
	return open.grow_individual(-open.size.x * 0.2, -open.size.y * 0.2, -open.size.x * 0.2, -open.size.y * 0.2)


## A road with nothing on it to stop for: encounters, letters and the rest are set aside.
func clear_road() -> void:
	w.encounter = -1
	w.events.clear()
	gs.map_notice = ""
	gs.desertion_warning = ""


func click(at: Vector2, pressed: bool, double := false) -> void:
	var e := InputEventMouseButton.new()
	e.button_index = MOUSE_BUTTON_LEFT
	e.pressed = pressed
	e.double_click = double
	e.position = at
	map._unhandled_input(e)


func drag_to(at: Vector2) -> void:
	var e := InputEventMouseMotion.new()
	e.button_mask = MOUSE_BUTTON_MASK_LEFT
	e.position = at
	map._unhandled_input(e)


func _init() -> void:
	await process_frame
	gs = root.get_node("GameState")
	var sound = root.get_node("Sound")
	var motion_was: bool = sound.reduced_motion
	sound.reduced_motion = false
	gs.persist = false
	gs.new_campaign("vardish")
	w = gs.world
	w.hour = 10.0
	gs.map_notice = ""
	change_scene_to_file("res://scenes/world_map.tscn")
	await process_frame
	await process_frame
	map = current_scene
	map.paused = true

	# Opening: close on your army, which stands beside its town and above the sheet.
	var across: float = map._view.size.x / map.cam_scale
	check(absf(across - map.START_VIEW) < 2.0, "the map opens about %d map units across (%d)" % [int(map.START_VIEW), int(across)])
	check(map._army_px() > map._sprite_px(), "your army is drawn bigger than everyone else (%.1f to %.1f)" % [map._army_px(), map._sprite_px()])
	check(map._army_height() > 0.0, "and its marker knows how tall it stands")
	var here: String = w.here()
	var spot: Vector2 = map._army_spot()
	check(here != "" and spot.x > map._to_screen(Data.pos(here)).x, "in a town your army stands beside the walls, not inside them")
	settle()
	if map._sheet_open():
		check(map._open_rect().has_point(map._to_screen(Data.pos(here))), "the town whose sheet is open shows above it")
	map._close_sheet()
	settle()
	var open: Rect2 = map._open_rect()
	check(middle_of(open).has_point(map._army_spot()), "with the sheet closed your army sits in the middle of the map")
	check(not map.find_button.visible, "and the Find button stays away while the camera is on it")
	check(not map.keeps_full_pace(), "a camera at rest doesn't hold the map at full frames")

	# A place tapped low down on the map comes up into the open map above its sheet.
	var far := ""
	var low := -INF
	for id in Data.SETTLEMENTS:
		var at: Vector2 = map._to_screen(Data.pos(id))
		if map._view.has_point(at) and at.y > low and id != here:
			low = at.y
			far = id
	check(far != "", "there's a place low on the screen to tap (%s)" % far)
	map._open_preview(far)
	map._update_camera(1.0 / 60.0)
	check(map.keeps_full_pace(), "the camera keeps full frames while it glides")
	settle()
	var place_at: Vector2 = map._to_screen(Data.pos(far))
	check(map._sheet_open(), "tapping it opens its sheet")
	check(place_at.y < map._sheet_top() - 20.0 and map._open_rect().has_point(place_at),
		"and it sits in the open map above the sheet (%d, sheet at %d)" % [int(place_at.y), int(map._sheet_top())])
	map._close_sheet()
	settle()
	check(middle_of(map._open_rect()).has_point(map._army_spot()), "closing the sheet comes back to your army")

	# A drag lets go; the arrow at the edge, the Find button and a double-tap bring it back.
	var start: Vector2 = map._view.get_center()
	click(start, true)
	drag_to(start + Vector2(0, -60))
	drag_to(start + Vector2(0, -700))
	click(start + Vector2(0, -700), false)
	settle(30)
	check(not map._follow, "a drag lets go of your army")
	check(map.find_button.visible, "and the Find button comes up")
	var dragged_to: Vector2 = map.cam_center
	settle(120)
	check(map.cam_center.distance_to(dragged_to) < 1.0, "nothing pulls the view back on its own")
	check(not map._open_rect().grow(-18.0).has_point(map._army_spot()), "your army is out of sight")
	await process_frame
	await process_frame
	check(map._pointer_at.is_finite(), "so an arrow at the edge points the way")
	if map._pointer_at.is_finite():
		check(not map.find_button.get_global_rect().grow(8.0).has_point(map._pointer_at), "and keeps clear of the Find button")
		map._tap(map._pointer_at)
		check(map._follow, "tapping the arrow goes back to your army")
		settle()
		check(middle_of(map._open_rect()).has_point(map._army_spot()), "which is in the middle again")

	map._release_camera()
	map.cam_center += Vector2(300, 300)
	map._clamp_camera()
	map.find_button.pressed.emit()
	check(map._follow, "the Find button does too")
	settle()
	check(middle_of(map._open_rect()).has_point(map._army_spot()), "and brings your army into view")

	map._release_camera()
	click(start, true, true)
	check(map._follow, "so does a double-tap")

	# Reduced motion: the camera jumps rather than glides.
	sound.reduced_motion = true
	map._release_camera()
	map.cam_center += Vector2(-250, 200)
	map._clamp_camera()
	map._find_army()
	map._update_camera(1.0 / 60.0)
	check(middle_of(map._open_rect()).has_point(map._army_spot()), "under Reduced motion it's back in one frame")
	sound.reduced_motion = false

	# A long ride: the camera steps out so the road shows, keeps to your army on the way,
	# and steps back in on arriving.
	clear_road()
	var dest := ""
	var longest := 0.0
	for id in Data.SETTLEMENTS:
		var d: float = Data.pos(id).distance_to(Data.pos(here))
		if d > longest and d < 1400.0:
			longest = d
			dest = id
	var scale_before: float = map.cam_scale
	map._on_travel(dest)
	check(w.player().moving(), "you set out for %s" % dest)
	settle()
	check(map.cam_scale < scale_before, "a long road zooms out so it shows (%.2f from %.2f)" % [map.cam_scale, scale_before])
	var kept := true
	var rode := 0
	var set_out: Vector2 = w.party_pos(w.player())
	for i in 200:
		if not w.player().moving():
			clear_road()
			map._close_sheet()
			if w.here() == dest:
				break
			w.travel(dest)
			map._follow = true
		gs.advance(0.06)
		clear_road()
		map._update_camera(1.0 / 60.0)
		rode += 1
		if not map._open_rect().has_point(map._army_spot()):
			kept = false
	var covered: float = w.party_pos(w.player()).distance_to(set_out)
	check(rode > 50 and covered > 150.0 and kept, "your army stays in view the whole way (%d steps, %d map units)" % [rode, int(covered)])
	w.events.append({"type": "arrived"})
	map._process(0.0)
	w.events.clear()
	settle()
	check(absf(map.cam_scale - scale_before) < 0.01, "arriving steps back in to the zoom from before (%.2f)" % map.cam_scale)

	sound.reduced_motion = motion_was
	print("FAILURES: %d" % failures)
	quit(1 if failures > 0 else 0)
