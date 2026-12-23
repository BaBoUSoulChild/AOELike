class_name Disc

## Des disques déjà dessinés (22/12). draw_circle() envoie un polygone à la
## carte graphique à chaque dessin : quarante pastilles redessinées à chaque
## image coûtaient cher au navigateur. Une image de disque, elle, se dessine
## comme n'importe quelle icône. Grande, à bords nets et lue au plus proche :
## réduite à quelques pixels, elle a le même contour que le polygone.

const SIDE: int = 128

static var _white: ImageTexture = null

## Un disque blanc plein, à teinter.
static func white() -> ImageTexture:
	if _white == null:
		_white = ringed(1.0, Color.WHITE, Color.WHITE)
	return _white

## Un disque de cette couleur, bordé : le disque intérieur fait `inner` fois le
## rayon. Sa couleur se pose sur celle du bord, comme deux disques dessinés
## l'un sur l'autre.
static func ringed(inner: float, fill: Color, border: Color) -> ImageTexture:
	var img := Image.create(SIDE, SIDE, false, Image.FORMAT_RGBA8)
	var middle: Color = border.blend(fill)
	var half: float = SIDE * 0.5
	for y in SIDE:
		for x in SIDE:
			var r: float = Vector2(x + 0.5 - half, y + 0.5 - half).length() / half
			if r <= 1.0:
				img.set_pixel(x, y, middle if r <= inner else border)
			else:
				img.set_pixel(x, y, Color(border, 0.0))
	return ImageTexture.create_from_image(img)
