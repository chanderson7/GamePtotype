extends SceneTree
## Renders the app icons from icon.svg (written by tools/icon.py):
##   assets/icon_1024.png, icon_512, icon_192, icon_180   opaque, the corners in the splash colour
##   assets/icon.ico                                      16 to 256, the corners clear
##   assets/icon_android_foreground.png, _background.png  Android's adaptive layers, 432 x 432
## Re-run after changing the icon:
##   python3 tools/icon.py && godot --headless --path . -s tools/render_icons.gd

const SVG := "res://icon.svg"
## The boot splash's colour (project.godot), which the icon's night fades to at its edges.
const NIGHT := Color(0.0549, 0.0745, 0.1333)
## The size icon.svg declares; renders are scaled from it.
const DECLARED := 128.0


func _init() -> void:
	var text := FileAccess.get_file_as_string(SVG)
	if text.is_empty():
		push_error("No %s: run python3 tools/icon.py first" % SVG)
		quit(1)
		return
	var full := _render(text, 1024)
	var opaque := _opaque(full)
	opaque.save_png("res://assets/icon_1024.png")
	for size: int in [512, 192, 180]:
		_sized(opaque, size).save_png("res://assets/icon_%d.png" % size)
	_save_ico(full, [16, 24, 32, 48, 64, 128, 256], "res://assets/icon.ico")
	# Android draws its own mask over two layers: the night, and the arms kept inside the
	# middle 66 of 108 units, which no mask cuts.
	var night := _opaque(_render(_without(text, "<!-- arms -->", "<!-- /arms -->"), 1024))
	_sized(night, 432).save_png("res://assets/icon_android_background.png")
	var arms := _render(_without(text, "<!-- night -->", "<!-- /night -->"), 1024)
	var used := arms.get_used_rect()
	var fit := 236.0 / maxf(used.size.x, used.size.y)
	var small := _sized(arms, roundi(1024 * fit))
	var layer := Image.create_empty(432, 432, false, Image.FORMAT_RGBA8)
	var centre := Vector2(used.get_center()) * fit
	layer.blend_rect(small, Rect2i(Vector2i.ZERO, small.get_size()), Vector2i(roundi(216 - centre.x), roundi(216 - centre.y)))
	layer.save_png("res://assets/icon_android_foreground.png")
	print("Wrote the icons from %s" % SVG)
	quit()


func _render(svg: String, size: int) -> Image:
	var img := Image.new()
	var err := img.load_svg_from_string(svg, size / DECLARED)
	if err != OK:
		push_error("Could not render the icon (%d)" % err)
	img.convert(Image.FORMAT_RGBA8)
	return img


## `img` laid on the splash colour, with no alpha left (the App Store refuses an icon with any).
func _opaque(img: Image) -> Image:
	var out := Image.create_empty(img.get_width(), img.get_height(), false, Image.FORMAT_RGBA8)
	out.fill(NIGHT)
	out.blend_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i.ZERO)
	out.convert(Image.FORMAT_RGB8)
	return out


func _sized(img: Image, size: int) -> Image:
	var out := img.duplicate() as Image
	out.resize(size, size, Image.INTERPOLATE_LANCZOS)
	return out


## The SVG with the part between two markers taken out.
func _without(svg: String, start: String, end: String) -> String:
	var a := svg.find(start)
	var b := svg.find(end)
	if a < 0 or b < a:
		push_error("icon.svg has lost its %s marker" % start)
		return svg
	return svg.substr(0, a) + svg.substr(b + end.length())


## An .ico holding each size as a PNG (Windows Vista and later read them).
func _save_ico(img: Image, sizes: Array[int], path: String) -> void:
	var pngs: Array[PackedByteArray] = []
	for size: int in sizes:
		pngs.append(_sized(img, size).save_png_to_buffer())
	var out := PackedByteArray()
	out.resize(6 + 16 * sizes.size())
	out.encode_u16(0, 0)
	out.encode_u16(2, 1)
	out.encode_u16(4, sizes.size())
	var offset := out.size()
	for i in sizes.size():
		var entry := 6 + 16 * i
		out.encode_u8(entry, sizes[i] % 256)  # 256 is written as 0
		out.encode_u8(entry + 1, sizes[i] % 256)
		out.encode_u8(entry + 2, 0)
		out.encode_u8(entry + 3, 0)
		out.encode_u16(entry + 4, 1)
		out.encode_u16(entry + 6, 32)
		out.encode_u32(entry + 8, pngs[i].size())
		out.encode_u32(entry + 12, offset)
		offset += pngs[i].size()
	for png in pngs:
		out.append_array(png)
	var file := FileAccess.open(path, FileAccess.WRITE)
	file.store_buffer(out)
