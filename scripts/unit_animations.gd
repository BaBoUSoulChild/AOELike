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
const ATTACK: StringName = &"attack"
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

	func duration() -> float:
		return float(frames) / fps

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
	var f: int = int(time * clip.fps)
	return f % clip.frames if clip.loop else mini(f, clip.frames - 1)
