## The marching column in the website's hero, from the map's own sprites: each people's
## lord on horseback (two walking frames side by side), his men on foot, and the realm
## banner a lord rides under, drawn by the game's heraldry at 8 screen pixels per art pixel
## (the map draws it in code, not as pixels, so it is kept sharp rather than scaled).
##
##   xvfb-run -a godot --path . -s res://tools/website/march_sprites.gd -- ../GamePrototypeWebsite/img/march
##
## The banner needs a renderer (xvfb-run, or a desktop), the sprites don't.
extends SceneTree

const MapArt = preload("res://scripts/art/map_art.gd")
const Cultures = preload("res://scripts/data/cultures.gd")
const Heraldry = preload("res://scripts/ui/heraldry.gd")

const PEOPLES := {"vardish": ["vard", "vardmark"], "kharzani": ["khar", "kharzan"], "ryumon": ["ryu", ""]}
const K := 8

var _realm := ""


func _init() -> void:
	_run.call_deferred()


func _sheet(name: String, color: Color) -> Image:
	var a: Image = MapArt._image(name, 0, color)
	var b: Image = MapArt._image(name, 1, color)
	var img := Image.create_empty(a.get_width() * 2, a.get_height(), false, Image.FORMAT_RGBA8)
	img.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO)
	img.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(a.get_width(), 0))
	return img


func _run() -> void:
	var args := OS.get_cmdline_user_args()
	var out := (args[0] if not args.is_empty() else "user://march").trim_suffix("/") + "/"
	DirAccess.make_dir_recursive_absolute(out)
	# Banners: in the box the map gives a lord's (8 x 13 art pixels, its top 3 pixels above
	# the horse's ears and 5 right of where he stands), with half a pixel round it for the
	# finial and crossbar: 9 x 14 art pixels.
	var vp := SubViewport.new()
	vp.transparent_bg = true
	vp.size = Vector2i(9 * K, 14 * K)
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var node := Node2D.new()
	node.draw.connect(func():
		if _realm != "":
			Heraldry.realm_banner(node, _realm, Rect2(Vector2(0.5, 0.5) * K, Vector2(8, 13) * K)))
	vp.add_child(node)
	for culture in PEOPLES:
		var short: String = PEOPLES[culture][0]
		var color: Color = Cultures.color(culture)
		_sheet("mounted/" + culture, color).save_png(out + "lord_%s.png" % short)
		_sheet("follower/" + culture, color).save_png(out + "foot_%s.png" % short)
		# A Ryumon lord's flag is the one on his back, in the sprite.
		_realm = PEOPLES[culture][1]
		if _realm == "":
			continue
		node.queue_redraw()
		for i in 4:
			await process_frame
		vp.get_texture().get_image().save_png(out + "banner_%s.png" % short)
	print("march sprites written to ", out)
	quit()
