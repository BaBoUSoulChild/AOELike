extends "res://tests/base_test.gd"

## Les formes tracées par le jeu sont en pixel art (25/12) : des cases entières,
## sans demi-teinte ; plus aucun cercle ni trait lisse dans le monde.

## Ce qui a le droit de rester lisse, et pourquoi.
const ALLOWED: Dictionary = {
	"boar_pack.gd": "les zones du débogage",
	"building.gd": "un bâtiment sans dessin",
	"boat.gd": "un bateau sans dessin",
	"cracks.gd": "la faille, pendant la seconde où elle s'ouvre",
	"speech_bubble.gd": "la charte de l'interface : coins ronds",
}

func run() -> void:
	game._narrator_box.close()
	_check_steps()
	_check_discs()
	_check_spans()
	_check_no_smooth_shape()

func _check_steps() -> void:
	var right: Array[Rect2i] = Pixels.steps(Vector2i(0, 0), Vector2i(9, 4), 1)
	var cells: int = 0
	for r: Rect2i in right:
		cells += r.get_area()
	check(cells == 10 and right.size() == 5, "un trait de 10 cases sur 5 marches (%d, %d)" % [cells, right.size()])
	var back: Array[Rect2i] = Pixels.steps(Vector2i(9, 4), Vector2i(0, 0), 1)
	check(back.any(func(r: Rect2i) -> bool: return r.has_point(Vector2i.ZERO)) and back.any(func(r: Rect2i) -> bool: return r.has_point(Vector2i(9, 4))),
		"dans l'autre sens, il va aussi d'un bout à l'autre")
	check(Pixels.steps(Vector2i.ZERO, Vector2i.ZERO, 1).size() == 1, "un trait sans longueur est une case")

func _check_discs() -> void:
	var good: bool = true
	for d in range(1, 41):
		var im: Image = Pixels.disc_texture(d, d).get_image()
		for y in d:
			for x in d:
				var a: float = im.get_pixel(x, y).a
				good = good and (a == 0.0 or a == 1.0) and a == im.get_pixel(d - 1 - x, y).a and a == im.get_pixel(x, d - 1 - y).a
		good = good and im.get_pixel(d / 2, 0).a == 1.0 and im.get_pixel(0, d / 2).a == 1.0
	check(good, "des disques de 1 à 40 cases : symétriques, pleins ou vides, jusqu'au bord")
	var hollow: Image = Pixels.disc_texture(20, 10, 1).get_image()
	check(hollow.get_pixel(10, 5).a == 0.0 and hollow.get_pixel(10, 0).a == 1.0, "un anneau est creux")

func _check_spans() -> void:
	var a := PackedVector2Array([Vector2(0, 0), Vector2(10, 0), Vector2(10, 10), Vector2(0, 10)])
	var b := PackedVector2Array([Vector2(6, 0), Vector2(20, 0), Vector2(20, 10), Vector2(6, 10)])
	var rows: Dictionary = Pixels.spans([a, b] as Array[PackedVector2Array], Vector2.ZERO, 2)
	check(rows.size() == 5 and rows[0] == [Vector2i(0, 10)], "deux formes qui se couvrent ne font qu'une rangée")
	var cut: Dictionary = Pixels.clipped(rows, {4: [Vector2i(2, 5)]}, 1)
	check(cut.size() == 1 and cut[4] == [Vector2i(2, 5)], "décalées, elles restent dans le trou")

## Un nouveau dessin qui tracerait un cercle ou un trait lisse se voit ici.
func _check_no_smooth_shape() -> void:
	var smooth := RegEx.create_from_string("\\bdraw_(circle|arc|line|dashed_line|polyline|polyline_colors|multiline|colored_polygon|polygon)\\(|Line2D\\.new")
	var found: PackedStringArray = []
	for dir: String in ["res://scenes", "res://scripts"]:
		_search(dir, smooth, found)
	check(found.is_empty(), "aucune forme lisse hors des exceptions %s" % str(found))

func _search(dir: String, smooth: RegEx, found: PackedStringArray) -> void:
	for sub: String in DirAccess.get_directories_at(dir):
		_search(dir + "/" + sub, smooth, found)
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd") and not ALLOWED.has(f) and smooth.search(FileAccess.get_file_as_string(dir + "/" + f)) != null:
			found.append(f)
