extends Resource

class_name UnitAnimations

## Jeu d'animations d'une classe de personnages (#37) : pour chaque activité
## (repos, marche, attaque, coup reçu, mort), une bande d'images par direction.
##
## Une activité absente est remplacée par une animation générique, calculée
## par le code (voir Unit) : le jeu n'attend pas les dessins. Une classe sans
## aucun dessin s'affiche comme un rectangle de sa couleur.

const IDLE: StringName = &"idle"
const WALK: StringName = &"walk"
## La course et la charge (#300) ; sans ces dessins, la marche.
const RUN: StringName = &"run"
const CHARGE: StringName = &"charge"
## L'entraînement (#299) : pas de côté, sauts en étoile, marche sur place,
## genoux hauts ; dans l'ordre de la planche <qui>_train.png.
const TRAINING: Array[StringName] = [&"train_step", &"train_jack", &"train_march", &"train_knees"]
const TRAINING_FPS: Array[float] = [6.0, 10.0, 8.0, 12.0]
const ATTACK: StringName = &"attack"
## La pioche, pour la pierre et le métal ; sans ce dessin, celui d'attaque.
const MINE: StringName = &"mine"
## Le marteau, pour bâtir et réparer ; sans ce dessin, celui d'attaque.
const BUILD: StringName = &"build"
## La faucille, au champ, la cueillette des baies et le couteau, à la carcasse ;
## sans ces dessins, il récolte sans geste.
const REAP: StringName = &"reap"
const GATHER: StringName = &"gather"
const BUTCHER: StringName = &"butcher"
## La canne à pêche (#224) : tenue au-dessus de l'eau, relevée à chaque prise.
const FISH: StringName = &"fish"
## Le couteau de l'archer, quand un ennemi est au contact (#248).
const KNIFE: StringName = &"knife"
const HURT: StringName = &"hurt"
const DEATH: StringName = &"death"
## Coucou de la main, de face (demande du PO, 21/12).
const WAVE: StringName = &"wave"

## Directions dessinées, dans l'ordre des secteurs de 45° comptés depuis l'est
## dans le sens horaire de l'écran : e, se, s, so, o, no, n, ne.
const DIRECTIONS_8: Array[String] = ["e", "se", "s", "sw", "w", "nw", "n", "ne"]
## Avec 5 directions dessinées (e, se, s, ne, n), les 3 autres sont obtenues
## par effet miroir : pour chaque secteur, [indice de la texture, miroir].
const MIRROR_5: Array = [[0, false], [1, false], [2, false], [1, true], [0, true], [3, true], [4, false], [3, false]]

## Une activité : 1 texture (toutes directions, regardant à droite), 5
## (+ miroir) ou 8 textures ; chaque texture est une bande de `frames` images.
class Clip:
	var textures: Array[Texture2D] = []
	var frames: int = 1
	var fps: float = 8.0
	var loop: bool = true
	## Durée de chaque image, en secondes ; vide : toutes à `fps`.
	var times: Array[float] = []
	## Coup d'outil : nombre d'images d'élan, montrées juste avant le coup, et
	## image de l'impact (-1 : pas d'éclat).
	var lead: int = 0
	var impact: int = -1

	## Le moment où commence une image.
	func start_of(frame: int) -> float:
		if times.is_empty():
			return float(frame) / fps
		var t: float = 0.0
		for i: int in frame:
			t += times[i]
		return t

	func duration() -> float:
		return start_of(frames)

	func lead_time() -> float:
		return start_of(lead)

	## Du coup porté à la garde (la dernière image).
	func strike_time() -> float:
		return start_of(frames - 1) - lead_time()

## La marche en portant cette charge (#48) : le nom de son activité.
static func walk_with(look: Variant) -> StringName:
	return StringName("walk_with_%s" % look)

var _clips: Dictionary = {}

func add_clip(clip_name: StringName, textures: Array[Texture2D], frames: int = 1,
		fps: float = 8.0, loop: bool = true) -> UnitAnimations:
	assert(textures.size() in [1, 5, 8], "1, 5 ou 8 textures par activité")
	var clip := Clip.new()
	clip.textures = textures
	clip.frames = frames
	clip.fps = fps
	clip.loop = loop
	_clips[clip_name] = clip
	return self

## Une planche découpée en `rows` bandes, de haut en bas.
static func rows_of(sheet: Texture2D, rows: int) -> Array[Texture2D]:
	var size: Vector2 = Vector2(sheet.get_width(), sheet.get_height() / float(rows))
	var out: Array[Texture2D] = []
	for i: int in rows:
		var row := AtlasTexture.new()
		row.atlas = sheet
		row.region = Rect2(Vector2(0.0, size.y * i), size)
		out.append(row)
	return out

## Les démarches (#300) : <qui>_run.png et <qui>_charge.png, 5 vues de haut en
## bas (e, se, s, ne, n) de 8 images.
const GAIT_FRAMES: int = 8
func add_gaits(who: String, run_fps: float = 15.0, charge_fps: float = 18.0) -> UnitAnimations:
	add_clip(RUN, rows_of(Art.texture("units", who + "_run"), 5), GAIT_FRAMES, run_fps)
	add_clip(CHARGE, rows_of(Art.texture("units", who + "_charge"), 5), GAIT_FRAMES, charge_fps)
	return self

## L'entraînement (#299) : <qui>_train.png, un exercice de 8 images par ligne.
func add_training(who: String) -> UnitAnimations:
	var rows: Array[Texture2D] = rows_of(Art.texture("units", who + "_train"), TRAINING.size())
	for i: int in TRAINING.size():
		add_clip(TRAINING[i], [rows[i]], GAIT_FRAMES, TRAINING_FPS[i])
	return self

## Un coup d'outil : une bande par direction, avec élan et impact.
func add_swing(clip_name: StringName, textures: Array[Texture2D], times: Array[float],
		lead: int, impact: int) -> UnitAnimations:
	add_clip(clip_name, textures, times.size(), 1.0, false)
	var clip: Clip = _clips[clip_name]
	clip.times = times
	clip.lead = lead
	clip.impact = impact
	return self

func has_clip(clip_name: StringName) -> bool:
	return _clips.has(clip_name)

func get_clip(clip_name: StringName) -> Clip:
	return _clips.get(clip_name) as Clip

## Texture à afficher pour un secteur de direction (0 = est, sens horaire),
## et s'il faut la retourner. Une texture unique regarde à droite : on la
## retourne quand le personnage regarde vers la gauche.
static func pick(clip: Clip, sector: int, facing_left: bool) -> Array:
	match clip.textures.size():
		8:
			return [clip.textures[sector], false]
		5:
			var m: Array = MIRROR_5[sector]
			return [clip.textures[m[0]], m[1]]
		_:
			return [clip.textures[0], facing_left]

## Image de la bande à un instant donné (la dernière reste affichée à la fin
## d'une activité qui ne boucle pas).
static func frame_at(clip: Clip, time: float) -> int:
	if not clip.times.is_empty():
		var i: int = 0
		while i < clip.frames - 1 and time >= clip.start_of(i + 1) - 0.0001:
			i += 1
		return i
	var f: int = int(time * clip.fps)
	return f % clip.frames if clip.loop else mini(f, clip.frames - 1)
