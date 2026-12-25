"""Les humains au nouveau style (Pop'n TwinBee pour les décors, Chrono
Trigger pour les personnages) : villageois, artisan, soldat, archer et sorcière
(LOOKS : couleurs, outil, accessoires ; le villageois est la base) : repos, marche et coup de hache dans les
8 directions, les six charges (bois, or, pierre, métal céleste, viande, baies) et la chute.

    python3 -B tools/pixel-art/make_humans_v2.py [villager artisan scholar soldier archer witch ewen] [--sheet APERCU.png]
    python3 -B tools/pixel-art/make_humans_v2.py --coups    # seulement les coups d'outil (_attack_, _mine_, _build_, _reap_, _gather_)
    python3 -B tools/pixel-art/make_humans_v2.py --wave     # seulement le coucou (<qui>_wave.png)
    python3 -B tools/pixel-art/make_humans_v2.py --metal    # seulement le métal céleste porté (<qui>_carry_metal.png)
    python3 -B tools/pixel-art/make_humans_v2.py --charges  # seulement les démarches, à vide et chargé, et l'entraînement (make_gaits.py)

Le dessin est écrit pixel par pixel, sous forme de grilles de lettres (une
lettre par couleur, voir PAL) : cinq vues dessinées (s, se, e, ne, n), les
trois autres (sw, w, nw) en miroir, comme le jeu. La marche, la course, la
charge et l'entraînement sont dans make_gaits.py ; celle de `frame` (4 images)
ne sert plus qu'au repos et aux figurants de l'histoire (make_herons.py).

Le personnage est dessiné en grand (environ 66 pixels de haut), puis ramené
à sa taille d'affichage (× 0,7) avant de tracer le contour : le jeu l'affiche
ensuite à l'échelle 1 (Villager.SPRITE_SCALE), si bien que chaque pixel du
dessin tombe sur un nombre entier de pixels de l'écran. Contour coloré :
la teinte sombre de la partie voisine, plus claire côté lumière (haut et
gauche) ; pas de noir.

Écrit dans assets/ (rangement : resources/dessins.cfg), pour chaque personnage <qui> :
<qui>.png (repos, de face),
<qui>_attack_<direction>.png, <qui>_mine_<direction>.png, la pioche, et
<qui>_build_<direction>.png, le marteau (l'artisan l'a déjà en main) ; <qui>_reap_<direction>.png, la
faucille, et <qui>_gather_<direction>.png, la cueillette des baies
(bandes de 6 images 96 × 92 : élan, outil levé qui brille, coup lancé avec sa
traînée, impact, rebond, garde ; la sorcière garde 4 images de 64 × 92),
<qui>_carry_<charge>.png (de face, la charge devant lui ou sur l'épaule)
<qui>_wave.png (le coucou de la main, de face, 4 images)
et <qui>_death.png (de profil, il tombe en arrière ; la dernière image,
couché, reste au sol). Et dans assets/ (idem)  : portrait_<qui>.png. Relancer ce
script écrase les retouches faites dans l'atelier.
"""

import art_paths
import pathlib
import sys

from PIL import Image, ImageDraw

ROOT = pathlib.Path(__file__).resolve().parents[2]
OUT = art_paths.UNITS
## Facteur entre le dessin en grand et la taille d'affichage.
K = 0.7
FRAME_W, FRAME_H = 64, 92
## Ligne des pieds dans l'image (le sol), comme les anciens dessins.
FEET_Y = 89
## Décalage de la grille dans l'image en grand, et demi-largeur de l'ombre
## portée (le chevalier, plus large, change ces valeurs).
OX = 12
SHADOW_HALF = 11

PAL={'H':'#5a2f3a','h':'#8a4a36','j':'#b8703f','k':'#dc9a58',
'S':'#b0645a','v':'#5a2f3a','s':'#dc9a7a','t':'#f6c8a0','r':'#ec9a8a','x':'#9a4a4a',
'e':'#2a2240','w':'#ffffff','G':'#2f5f55','g':'#4f9a6a','f':'#7cc382',
'B':'#4a2f30','b':'#7a4a38','y':'#e8c060','P':'#4a3f5f','p':'#7a6a8a','Q':'#3a3050','q':'#5f5275',
'D':'#3f2a30','d':'#7a4a3f','E':'#2f2028','F':'#5f3a35','L':'#5a3a30','l':'#8a5a3f','M':'#4a5a7a','m':'#9aaac4','n':'#dce6f2',
'W':'#5a3a30','o':'#9a6a45','O':'#c8955f','i':'#e8c08a','Y':'#fff0a0','R':'#7a2a3a','u':'#c04a4a','U':'#e88a7a','c':'#3f6a4a'}
hx=lambda s: tuple(int(s[i:i+2],16) for i in (1,3,5))+(255,)
class G(dict):
    """Grille de lettres : une ligne de 40 cases par y ; ce qui déborde à
    gauche ou à droite (la hache levée, le corps couché) va dans `extra`."""
    def __init__(self):
        super().__init__()
        self.extra = {}
    def R(self,y,*segs):
        line=self.setdefault(y,['.']*40)
        for x,s in segs:
            for i,c in enumerate(s):
                if c!='_':
                    if 0<=x+i<40: line[x+i]=c
                    else: self.extra[(x+i,y)]=c
    def get(self,x,y):
        if 0<=x<40: return self[y][x] if y in self else '.'
        return self.extra.get((x,y),'.')
    def put(self,x,y,c):
        if 0<=x<40: self.setdefault(y,['.']*40)[x]=c
        elif c=='.': self.extra.pop((x,y),None)
        else: self.extra[(x,y)]=c
    def cells(self):
        for y,l in self.items():
            for x,c in enumerate(l):
                if c!='.': yield x,y,c
        for (x,y),c in self.extra.items(): yield x,y,c
    def over(self,o,dy=0):
        for x,y,c in o.cells(): self.put(x,y+dy,c)

# ---------- haut du corps, vue de face (s) : reprise de la v2 ----------
def hair_dome(g):
    g.R(-2,(19,"hj")); g.R(-1,(17,"hjjhH"))
    g.R(0,(14,"hjjjjhhhhhhH")); g.R(1,(12,"hjjkkjjjhhhhhhHH")); g.R(2,(11,"hjjkkkjjjhhhhhhhHH"))
    g.R(3,(10,"hjjjkkjjjjhhhhhhhhHH")); g.R(4,(9,"hjjjjjjjjhhhhhhhhhhhHH")); g.R(5,(9,"hjjjjjjhhhhhhhhhhhhhHH"))
    g.R(6,(8,"hjjjjjhhhhhhhhhhhhhhhhHH")); g.R(7,(8,"hjjjhhhhhhhhhhhhhhhhhhHH"))
    g.R(8,(8,"hjjhhhjhHhhjhhhHhhhhhhHH")); g.R(9,(8,"hjhhhhjHhhhhjhHhhhhhhhHH"))
    g.R(6,(6,"hh")); g.R(7,(5,"hjh")); g.R(8,(5,"hjh")); g.R(9,(6,"hh")); g.R(10,(7,"h"))
    g.R(7,(32,"HH")); g.R(8,(32,"hHH")); g.R(9,(32,"hHH")); g.R(10,(32,"H"))
def face_front(g,shift=0):
    rows={10:(8,"hhhhhhhHttHhhhhHtHhhhhHH"),11:(8,"hhhhhhHttttHhhHtttHhhhHH"),
    12:(8,"hhhhhHtttttttHtttttsHhHH"),13:(8,"hhhHtttttttttttttttssHHH"),
    14:(8,"hHtttvvvttttttttvvvtssHH"),15:(8,"hHtttteetttttttteettssHH"),
    16:(8,"hHttttwettttttttwettssHH"),17:(8,"hHtttteetttttttteettsShH"),
    18:(8,"Hsttttee"+"tttttttt"+"eetttsSH"),19:(8,"Hs"+"trrt"+"tt"+"tttttttt"+"rrtsSS"),
    20:(9,"H"+"ttttttttttttttttssS"+"H"),21:(10,"H"+"tttttttt"+"xx"+"ttttssS"+"H"),
    22:(11,"H"+"ttttttttttttsSS"+"H"),23:(13,"H"+"ttttttttsSSS"+"H")}
    for y,(x,s) in rows.items(): g.R(y,(x,s))
    if shift:   # trois-quarts : traits du visage décalés vers la droite
        for y in range(10,24):
            line=g[y]; inner=[i for i in range(9,31) if line[i] in 'ewrxH' and y>=14 or (y<14 and line[i] in 'tsH' and 10<=y)]
            feats={i:line[i] for i in range(10,30) if line[i] in 'ewrxv'}
            for i in feats: line[i]='t' if i<22 else 's'
            for i,c in feats.items():
                j=i+shift
                if j<30: line[j]=c
        for y in range(13,21): g.R(y,(8,"hh"))   # cheveux plus présents à gauche
        for y in range(14,20): g.R(y,(29,"S"))
    g.R(24,(16,"HSssssSH")); g.R(25,(16,"HSSsssSH"))
def head_back(g):
    W={10:24,11:24,12:24,13:24,14:24,15:24,16:24,17:24,18:23,19:22,20:20,21:18}
    for y in range(10,22):
        w=W[y]; x0=8+(24-w)//2; row=[]
        for i in range(w):
            x=x0+i
            if i>=w-2: c='H'
            elif i<3 and y<17: c='j'
            elif x in (16,23) and 17<=y<=20: c='H'
            elif x in (13,19) and 11<=y<=15: c='j'
            else: c='h'
            row.append(c)
        g.R(y,(x0,''.join(row)))
    g.R(22,(14,"HhhhhhhhhhhH")); g.R(23,(15,"HSssssssSH"))
    g.R(24,(16,"HSssssSH")); g.R(25,(16,"HSSsssSH"))
def axe_front(g):
    for y in range(18,58): g.R(y,(32,"lL"))
    g.R(18,(32,"MM")); g.R(19,(32,"MM"))
    for y,(x,s) in {20:(34,"MM"),21:(34,"mmM"),22:(34,"nmmM"),23:(34,"nnmmM"),24:(34,"nnmmM"),25:(34,"nnmmM"),
        26:(34,"nnmmM"),27:(34,"nnmmM"),28:(34,"nmmmM"),29:(34,"mmmM"),30:(34,"MM")}.items(): g.R(y,(x,s))
def torso_front(g,back=False,shift=0):
    col="GffffffffSsgggggggGG" if not back else "GffffffffggggggggGGG"
    g.R(26,(10,col)); g.R(27,(8,"GGfffffffffGGgggggggggGG" if not back else "GGfffffffffggggggggggGGG"))
    g.R(28,(7,"Gffffg"+"fffffgggggggggG"+"ggggGG"))
    for y in range(29,36): g.R(y,(7,"ffffg"+"G"+"fffggggggggggG"+"G"+"gggG"))
    for y in range(36,39): g.R(y,(8,"fffg"+"G"+"fffggggggggggG"+"G"+"ggG"))
    g.R(39,(8,"Gggg"+"G"+"fffggggggggggG"+"G"+"GGG"))
    buck="yy" if not back else "bb"
    g.R(40,(7,"ttttS"+"Bbbbbb"+buck+"bbbbbB"+"."),(29,"ttlLs")); g.R(41,(7,"tttsS"+"bbbbbb"+buck+"bbbbbB"+"."),(29,"tslLS"))
    g.R(42,(7,"sssS"+"."+"BBBBBBBBBBBBBB"),(29,"sSlLS"))
    if shift:
        for y in (40,41):
            l=g[y]; l[19]=l[20]='b'; l[19+shift]=l[20+shift]='y'
        for y in (26,27):
            l=g[y]
            seg=l[18:22]; l[18:22]=['f','f','g','g']; l[18+shift:22+shift]=seg
    g.R(43,(12,"fffggggggggggggG"))
    for y in range(44,48): g.R(y,(11,"fffgggggggggggggGG"))
    g.R(48,(11,"GGGGGGGGGGGGGGGGGG"))
def legs_front(g,lift_l,lift_r):
    for (x,lift,pal) in ((14,lift_l,"ppppP"),(21,lift_r,"pppPP")):
        bot=58-lift
        for y in range(46,bot+1): g.R(y,(x,pal))
        b=bot+1
        g.R(b,(x,"ddddD")); g.R(b+1,(x-1,"dddddD")); g.R(b+2,(x-2,"ddddddD")); g.R(b+3,(x-2,"dddddDD")); g.R(b+4,(x-1,"DDDDDD"))
# ---------- profil (e) ----------
def head_profile(g):
    hair_dome(g)
    for y in range(6,11): g.R(y,(32,"..."))  # pas de mèche côté visage
    edge={10:28,11:29,12:29,13:29,14:29,15:29,16:29,17:29,18:30,19:30,20:29,21:28,22:28,23:27}
    hairend={10:22,11:21,12:20,13:19,14:17,15:16,16:16,17:16,18:16,19:16,20:17,21:18,22:19,23:21}
    hl={10:8,11:8,12:8,13:8,14:8,15:8,16:9,17:9,18:10,19:11,20:12,21:13,22:15,23:17}
    for y in range(10,24):
        for x in range(hl[y],edge[y]+1):
            if x<hairend[y]: c='j' if (x-hl[y]<2 and y<17) else ('H' if x==hairend[y]-1 else 'h')
            else: c='t' if x<edge[y]-1 else 's'
            g.put(x,y,c)
        for x in range(edge[y]+1,33): g.put(x,y,'.')
    for y in range(15,19): g.R(y,(16,"Ss"))                          # oreille
    g.R(14,(24,"vvv")); 
    for y in range(15,19): g.R(y,(25,"ee"))
    g.put(25,16,'w'); g.R(19,(23,"rr")); g.put(28,21,'x')
    g.R(24,(18,"HSssSH")); g.R(25,(18,"HSssSH"))
def torso_profile(g):
    g.R(26,(14,"GffffggggGG")); g.R(27,(13,"GfffffgggggG"))
    for y in range(28,40): g.R(y,(13,"Gfffffggggggg"))
    g.R(40,(13,"Bbbbbbbbbbbyb")); g.R(41,(13,"Bbbbbbbbbbbyb")); g.R(42,(13,"BBBBBBBBBBBBB"))
    g.R(43,(12,"fffggggggggggG"))
    for y in range(44,48): g.R(y,(11,"fffgggggggggggGG"))
    g.R(48,(11,"GGGGGGGGGGGGGGGG"))
def arm_profile(g,swing):
    # bras proche, tient la hache ; swing décale la main d'un pixel
    for y in range(28,39): g.R(y,(16,"GffgG"))
    g.R(39,(16,"GgggG"))
    hx_=17+swing
    g.R(40,(hx_,"ttts")); g.R(41,(hx_,"tssS")); g.R(42,(hx_,"SSS"))
    tool_profile(g, hx_)
def leg_side(g,hip_x,foot_x,lift,far):
    pal="qqqQ" if far else "pppP"
    top,bot=46,58-lift
    for y in range(top,bot+1):
        t=(y-top)/max(1,bot-top); x=round(hip_x+(foot_x-hip_x)*t)
        g.R(y,(x,pal))
    b=bot+1; d,D=('F','E') if far else ('d','D')
    g.R(b,(foot_x,d*4+D)); g.R(b+1,(foot_x,d*5+D)); g.R(b+2,(foot_x-1,d*7+D)); g.R(b+3,(foot_x-1,d*7+D)); g.R(b+4,(foot_x,D*7))
def legs_profile(g,frame):
    if frame==0:   leg_side(g,16,13,0,True);  leg_side(g,18,21,0,False)
    elif frame==2: leg_side(g,18,21,0,True);  leg_side(g,16,13,0,False)
    elif frame==1: leg_side(g,17,18,2,True);  leg_side(g,17,16,0,False)
    else:          leg_side(g,17,16,0,True);  leg_side(g,17,18,2,False)

def frame(view,f):
    bob=-1 if f in (1,3) else 0
    low=G(); up=G()
    if view in('s','se','n','ne'):
        lifts={0:(0,2),1:(0,0),2:(2,0),3:(0,0)}[f]
        legs_front(low,*lifts)
        tool_front(up) if view in('s','se') else None
        torso_front(up,back=view in('n','ne'),shift=2 if view=='se' else 0)
        hair_dome(up)
        if view in('s','se'): face_front(up,shift=2 if view=='se' else 0)
        else:
            head_back(up)
            if view=='ne':
                for y,(x,st) in {13:(28,"HtsH"),14:(27,"HttsH"),15:(26,"HSttsH"),16:(26,"HSttsH"),17:(26,"HSttsH"),
                                 18:(27,"Httsh"),19:(27,"HtsS"),20:(26,"HtsSH"),21:(25,"HSSH")}.items(): up.R(y,(x,st))
        if view in('n','ne'): tool_front(up)  # l'outil reste visible derrière l'épaule
        extras(up, 'back' if view in ('n','ne') else 'front', view)
    else:  # e
        legs_profile(low,f)
        torso_profile(up); head_profile(up); extras(up,'profile','e'); arm_profile(up,{0:1,1:0,2:-1,3:0}[f])
    return low, up, bob


# ---------- gestes : bras, hache, charges, chute ----------
import math as _m

def _thick(g, a, b, r, c, only_empty=False):
    """Trait épais de a à b (rayon r)."""
    n = max(1, int(max(abs(b[0] - a[0]), abs(b[1] - a[1])) * 2))
    for k in range(n + 1):
        t = k / n
        x, y = a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t
        for dy in range(-r, r + 1):
            for dx in range(-r, r + 1):
                if dx * dx + dy * dy <= r * r + r:
                    xx, yy = round(x + dx), round(y + dy)
                    if not only_empty or g.get(xx, yy) == '.':
                        g.put(xx, yy, c)

def arm(g, shoulder, hand):
    """Un bras en manche de tunique, liseré sombre, et la main."""
    _thick(g, shoulder, hand, 2, 'G')
    _thick(g, shoulder, hand, 1, 'g')
    _thick(g, (shoulder[0] - 0.6, shoulder[1] - 0.6), (hand[0] - 0.6, hand[1] - 0.6), 0, 'f')
    hx_, hy = hand
    for dy in range(-1, 2):
        for dx in range(-1, 2):
            g.put(round(hx_ + dx), round(hy + dy), 't' if dx + dy < 1 else 's')

def axe(g, hand, angle, back=3, length=17, flip=False):
    """La hache tenue à `hand`, le manche orienté selon `angle` (degrés,
    0 = vers la droite, 90 = vers le bas) ; le fer au bout, d'un côté."""
    ux, uy = _m.cos(_m.radians(angle)), _m.sin(_m.radians(angle))
    a = (hand[0] - ux * back, hand[1] - uy * back)
    b = (hand[0] + ux * length, hand[1] + uy * length)
    _thick(g, a, b, 0, 'l')
    _thick(g, (a[0] + 0.7, a[1] + 0.7), (b[0] + 0.7, b[1] + 0.7), 0, 'L')
    px_, py_ = (-uy, ux) if not flip else (uy, -ux)
    widths = [5, 6, 7, 7, 6, 5, 3, 2]   # le fer : 8 pixels le long du manche, en éventail
    for i, w in enumerate(widths):
        for j in range(1, w + 1):
            for d in (0.0, 0.5):          # deux passes pour ne pas laisser de trous en biais
                x = b[0] + ux * 1.5 - ux * i + px_ * (j - d)
                y = b[1] + uy * 1.5 - uy * i + py_ * (j - d)
                c = 'n' if (j <= 2 and i < 5) else ('M' if (j == w or i == len(widths) - 1) else 'm')
                g.put(round(x), round(y), c)

def _clear(g, x0, x1, y0, y1):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            g.put(x, y, '.')

def _body(view, bob_up=0):
    """Jambes au repos et buste de la vue, sans hache ni bras droit."""
    low, up = G(), G()
    if view == 'e':
        legs_profile(low, 1 if False else 0)
        low = G(); leg_side(low, 17, 16, 0, True); leg_side(low, 17, 19, 0, False)
        torso_profile(up); head_profile(up); extras(up, 'profile', 'e')
        return low, up
    legs_front(low, 0, 0)
    torso_front(up, back=view in ('n', 'ne'), shift=2 if view == 'se' else 0)
    hair_dome(up)
    if view in ('s', 'se'):
        face_front(up, shift=2 if view == 'se' else 0)
    else:
        head_back(up)
        if view == 'ne':
            for y, (x, st) in {13: (28, "HtsH"), 14: (27, "HttsH"), 15: (26, "HSttsH"), 16: (26, "HSttsH"),
                               17: (26, "HSttsH"), 18: (27, "Httsh"), 19: (27, "HtsS"), 20: (26, "HtsSH"),
                               21: (25, "HSSH")}.items():
                up.R(y, (x, st))
    _clear(up, 28, 39, 28, 42)          # le bras droit et la main : redessinés par le geste
    for y in range(28, 40):
        up.put(27, y, 'G')
    extras(up, 'back' if view in ('n', 'ne') else 'front', view)
    return low, up

## Coup de hache : (main, angle du manche, côté du fer) par image et par vue.
ATTACK = {
    'front': [((31, 12), -100, False), ((24, 30), 110, True), ((19, 41), 120, True), None],
    'e': [((13, 14), -130, True), ((29, 27), 20, False), ((27, 40), 70, False), None],
}

def attack_frame(view, f):
    global HOLDING
    HOLDING = False
    low, up = _body(view)
    HOLDING = True
    pose = ATTACK['e' if view == 'e' else 'front'][f]
    if view == 'e':
        if pose is None:
            arm_profile(up, 0)
            return low, up, 0
        hand, ang, flip = pose
        arm(up, (18, 30), hand)
        tool_swing(up, hand, ang, flip)
        return low, up, 0
    if pose is None:
        torso_front(up, back=view in ('n', 'ne'), shift=2 if view == 'se' else 0)
        tool_front(up)
        if view in ('s', 'se'):
            face_front(up, shift=2 if view == 'se' else 0)
        else:
            head_back(up)
        hair_dome(up)
        extras(up, 'back' if view in ('n', 'ne') else 'front', view)
        return low, up, 0
    hand, ang, flip = pose
    if view in ('n', 'ne'):                 # de dos : l'outil passe derrière la tête au début
        tool_swing(up, hand, ang, flip)
        arm(up, (29, 30), hand)
    else:
        arm(up, (29, 30), hand)
        tool_swing(up, hand, ang, flip)
    return low, up, (-1 if f == 0 else 0)

# ---------- les coups d'outil (21/12) : élan, traînée, impact ----------
## Un coup d'outil : une bande de 6 images de 96 × 92 (l'outil et sa traînée
## débordent du corps) : prise d'élan, outil levé qui brille, coup lancé avec
## sa traînée, impact, rebond, garde. Le jeu montre les deux premières juste
## avant le coup, et l'éclat de l'impact à l'image 3 (scripts/hit_spark.gd).
SWING_FRAMES = 6
SWING_W = 96
## Par vue : l'épaule qui porte l'outil, puis la main (distance à l'épaule et
## angle) et l'angle de l'outil, au départ et à l'impact. Degrés : 0 = vers
## la droite, 90 = vers le bas, le geste tourne dans le sens horaire.
SWINGS = {
    'e':  {'shoulder': (19, 29), 'from': (19, -128, -165), 'to': (15, 12, 28)},
    'se': {'shoulder': (28, 30), 'from': (20, -105, -140), 'to': (14, 40, 48)},
    's':  {'shoulder': (28, 30), 'from': (20, -100, -125), 'to': (9, 62, 58)},
    'ne': {'shoulder': (28, 30), 'from': (18, -112, -175), 'to': (17, -30, -28)},
    'n':  {'shoulder': (28, 30), 'from': (18, -115, -190), 'to': (19, -62, -62)},
}
## Où en est le geste (0 = outil levé, 1 = impact), par image ; puis le buste :
## penché en avant (pixels à la tête, négatif = en arrière) et abaissé.
SWING_AT = [0.10, 0.0, 0.72, 1.0, 0.84, 0.42]
SWING_LEAN = [-2, -4, 3, 6, 4, 1]
SWING_DROP = [0, -1, 1, 2, 1, 0]
## La traînée : de quel moment à quel moment du geste, et son épaisseur.
SWING_TRAIL = {2: (0.02, 0.72, 1.0), 3: (0.45, 0.98, 0.8)}
## La faucille : levée devant lui, elle coupe bas en revenant vers lui.
REAP = {
    'e':  {'shoulder': (19, 29), 'from': (16, -55, -95), 'to': (16, 48, 62)},
    'se': {'shoulder': (28, 30), 'from': (16, -70, -85), 'to': (14, 50, 68)},
    's':  {'shoulder': (28, 30), 'from': (16, -60, -65), 'to': (11, 85, 105)},
    'ne': {'shoulder': (28, 30), 'from': (15, -95, -130), 'to': (17, -2, 12)},
    'n':  {'shoulder': (28, 30), 'from': (15, -100, -140), 'to': (18, -28, -18)},
}
## La cueillette : la main va du panier (0) au buisson (1), et revient.
GATHER = {
    'e':  {'shoulder': (19, 29), 'from': (12, 62, 0), 'to': (23, 8, 0)},
    'se': {'shoulder': (28, 30), 'from': (12, 138, 0), 'to': (22, 30, 0)},
    's':  {'shoulder': (28, 30), 'from': (12, 138, 0), 'to': (19, 62, 0)},
    'ne': {'shoulder': (28, 30), 'from': (12, 100, 0), 'to': (22, -12, 0)},
    'n':  {'shoulder': (28, 30), 'from': (12, 100, 0), 'to': (22, -45, 0)},
}
## La découpe de la viande : penché sur la carcasse, les genoux pliés, il tranche au couteau.
BUTCHER = {
    'e':  {'shoulder': (19, 29), 'from': (17, 12, 0), 'to': (20, 34, 32)},
    'se': {'shoulder': (28, 30), 'from': (15, 25, 10), 'to': (17, 48, 44)},
    's':  {'shoulder': (28, 30), 'from': (13, 45, 45), 'to': (14, 85, 92)},
    'ne': {'shoulder': (28, 30), 'from': (15, -45, -45), 'to': (16, 8, 12)},
    'n':  {'shoulder': (28, 30), 'from': (15, -55, -65), 'to': (15, -12, -22)},
}
## La pêche à la ligne : la canne tendue vers l'eau (0), puis relevée d'un
## coup quand ça mord (1). Le fil et le bouchon sont dessinés par le jeu.
FISHING = {
    'e':  {'shoulder': (19, 29), 'from': (16, 32, -22), 'to': (17, -30, -98)},
    'se': {'shoulder': (28, 30), 'from': (12, 48, 2), 'to': (15, -40, -92)},
    's':  {'shoulder': (28, 30), 'from': (10, 55, 30), 'to': (13, -35, -76)},
    'ne': {'shoulder': (28, 30), 'from': (13, 5, -42), 'to': (16, -70, -112)},
    'n':  {'shoulder': (28, 30), 'from': (12, -20, -62), 'to': (16, -80, -108)},
}
## Les gestes qui ont leur propre allure : poses, avancée, buste penché, abaissé.
GESTURES = {
    'sickle': (REAP, SWING_AT, [1, 0, 6, 9, 7, 3], [1, 0, 3, 4, 3, 2]),
    # le corps ne fait que trembler, d'un pixel à la tête (demande du PO, 22/12)
    'berry': (GATHER, [0.45, 0.85, 1.0, 0.8, 0.3, 0.0], [3, 3, 4.5, 4.5, 3, 3], [1, 1, 1, 1, 1, 1]),
    'rod': (FISHING, [0.12, -0.12, 0.7, 1.0, 0.5, 0.0], [0, 2, -3, -5, -2, 0], [0, 1, 0, 0, 0, 0]),
    'knife': (BUTCHER, SWING_AT, [9, 9, 10.5, 10.5, 9, 9], [7, 7, 7, 7, 7, 7]),
}
## Le geste en cours de dessin (use_gesture).
GESTURE = (SWINGS, SWING_AT, SWING_LEAN, SWING_DROP)

def use_gesture(tool):
    global GESTURE
    GESTURE = GESTURES.get(tool, (SWINGS, SWING_AT, SWING_LEAN, SWING_DROP))

## Longueur de l'outil en action, un peu exagérée (façon BD).
SWING_LENGTH = {'bow': 0, 'dagger': 15, 'axe': 20, 'hammer': 18, 'sword': 27, 'pick': 19, 'sickle': 20, 'berry': 0, 'knife': 13, 'rod': 37}
## Teintes de la traînée, bord puis cœur : assez colorées pour ne pas prendre
## la couleur du camp (team_color.gdshader ne teinte que les gris).
TRAIL = {'axe': ('#ffd98a', '#fff3c4'), 'pick': ('#ffd98a', '#fff3c4'),
         'hammer': ('#ffc27a', '#ffeab8'), 'sword': ('#8fd4ff', '#ccefff'),
         'sickle': ('#e6cf5a', '#fbf2a8'), 'dagger': ('#8fd4ff', '#ccefff')}

def swing_pose(view, at, tool):
    """La main, l'angle de l'outil et son bout, au moment `at` du geste."""
    s = GESTURE[0][view]
    r, a, t = (p + (q - p) * at for p, q in zip(s['from'], s['to']))
    hand = (s['shoulder'][0] + r * _m.cos(_m.radians(a)), s['shoulder'][1] + r * _m.sin(_m.radians(a)))
    n = SWING_LENGTH[tool]
    return hand, t, (hand[0] + n * _m.cos(_m.radians(t)), hand[1] + n * _m.sin(_m.radians(t)))

def _lean(view, f, x, y):
    """Le buste penché : (x, y) de la grille, déplacé selon sa hauteur."""
    k = max(0.0, (46 - y) / 46)
    side = {'e': 1.0, 'se': 0.7, 's': 0.0, 'ne': 0.6, 'n': 0.0}[view]
    # de face ou de dos, il se penche vers nous ou vers le fond : la tête
    # descend ou monte au lieu de se décaler
    dip = {'e': 0.0, 'se': 0.35, 's': 0.6, 'ne': -0.2, 'n': -0.35}[view]
    lean = GESTURE[2][f]
    return x + lean * side * k, y + GESTURE[3][f] + lean * dip * k

def _leaned(g, view, f):
    out = G()
    for y in sorted({y for _, y, _ in g.cells()}):
        for x in range(-40, 80):
            c = g.get(x, y)
            if c != '.':
                xx, yy = _lean(view, f, x, y)
                out.put(round(xx), round(yy), c)
                if g.get(x, y + 1) != '.':      # pas de ligne vide entre deux rangées
                    if out.get(round(xx), round(yy) + 1) == '.':
                        out.put(round(xx), round(yy) + 1, c)
    return out

def swing_layers(view, f, tool):
    """Les couches d'une image du geste : jambes, buste, et l'outil avec le
    bras (derrière le corps quand il frappe vers le fond)."""
    global HOLDING
    HOLDING = False
    low, up = _body(view)
    HOLDING = True
    if view == 'e':                              # bien campé, un pied en avant
        low = G()
        step = 2 if f in (2, 3, 4) else 0
        leg_side(low, 16, 13, 0, True); leg_side(low, 18, 21 + step, 0, False)
    if tool == 'berry':
        _berry_basket(up, view)
    at = GESTURE[1][f]
    hand, ang, _tip = swing_pose(view, at, tool)
    act = G()
    shoulder = GESTURE[0][view]['shoulder']
    arm(act, shoulder, hand)
    if tool in ('axe', 'pick'):                  # à deux mains
        ux, uy = _m.cos(_m.radians(ang)), _m.sin(_m.radians(ang))
        other = (hand[0] - ux * 4, hand[1] - uy * 4)
        if view == 'e' or (f in (3, 4) and view in ('s', 'se')):
            arm(act, (12 if view != 'e' else 21, 30), other)
    if tool == 'berry':
        if f in (3, 4):                          # la baie cueillie, au bout des doigts
            for y, row in enumerate(("cc..", "UuR.", "UuuR", "uuuR", ".RR.")):
                for x, c in enumerate(row):
                    if c != '.':
                        act.put(round(hand[0]) + x, round(hand[1]) + y - 6, c)
    else:
        tool_swing(act, hand, ang, False, big=True, tool=tool)
    for dy in range(-1, 2):                      # la main par-dessus le manche
        for dx in range(-1, 2):
            act.put(round(hand[0] + dx), round(hand[1] + dy), 't' if dx + dy < 1 else 's')
    behind = view in ('n', 'ne') and at > 0.3
    return low, _leaned(up, view, f), _leaned(act, view, f), behind

def _berry_basket(g, view):
    """Le petit panier de la cueillette, au bras gauche, à demi plein."""
    x0, y0 = {'e': (21, 39), 'n': (-3, 38), 'ne': (-3, 38)}.get(view, (4, 38))
    g.R(y0 - 3, (x0 + 4, "RuUuR"))
    g.R(y0 - 2, (x0 + 2, "RuUuRuUuR"))
    g.R(y0 - 1, (x0 + 1, "RuUuuRuUuuR"))
    g.R(y0, (x0, "WiOOOOOOOOOOW"))
    for k in range(1, 7):
        g.R(y0 + k, (x0 + 1, ''.join('o' if (i // 2 + k // 2) % 2 else 'O' for i in range(11))))
    g.R(y0 + 7, (x0 + 1, "WWWWWWWWWWW"))
    g.R(y0 + 1, (x0 + 3 if view != 'e' else x0 + 9, "tts")); g.R(y0 + 2, (x0 + 3 if view != 'e' else x0 + 9, "tss"))

def _to_px(x, y):
    """Un point de la grille en grand, dans l'image finale."""
    cx = FRAME_W / 2
    return cx + (x + OX + 0.5 - cx) * K, FEET_Y + (y + FEET_Y - 63 + 0.5 - FEET_Y) * K

def swing_trail(im, view, f, tool, move=lambda x, y: (x, y)):
    """La traînée de l'outil : un croissant en deux teintes, effilé à
    l'arrière, au pixel près et sans contour."""
    if f not in SWING_TRAIL or tool not in TRAIL:
        return
    t0, t1, size = SWING_TRAIL[f]
    px = im.load()
    edge, core = (hx(c) for c in TRAIL[tool])
    n = 90
    for k in range(n + 1):
        u = k / n
        hand, ang, tip = swing_pose(view, t0 + (t1 - t0) * u, tool)
        ux, uy = _m.cos(_m.radians(ang)), _m.sin(_m.radians(ang))
        width = 13.0 * size * u ** 1.4 + 1.0
        for j in range(int(width * 2) + 1):
            d = j / 2
            x, y = _to_px(*move(*_lean(view, f, tip[0] + ux * (1.5 - d), tip[1] + uy * (1.5 - d))))
            x, y = int(x), int(y)
            if 0 <= x < im.width and 0 <= y < im.height:
                c = core if width * 0.12 < d < width * 0.6 and u > 0.25 else edge
                if px[x, y] != core:
                    px[x, y] = c[:3] + (235 if u > 0.45 else 170,)

def glint(im, x, y, r=3):
    """Une petite étoile à quatre branches : l'outil levé qui brille."""
    px = im.load()
    x, y = int(x), int(y)
    for d in range(-r, r + 1):
        c = hx('#fffbe0') if abs(d) < r else hx('#ffe08a')
        for a, b in ((x + d, y), (x, y + d)):
            if 0 <= a < im.width and 0 <= b < im.height:
                px[a, b] = c
    for a, b in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
        if 0 <= x + a < im.width and 0 <= y + b < im.height:
            px[x + a, y + b] = hx('#ffe08a')

def swing_image(view, f, tool):
    low, up, act, behind = swing_layers(view, f, tool)
    im = Image.new('RGBA', (FRAME_W, FRAME_H))
    body = render((low, up, 0))
    arms = render((G(), act, 0), shadow=False)
    trail = Image.new('RGBA', im.size)
    swing_trail(trail, view, f, tool)
    for layer in ((trail, arms, body) if behind else (body, trail, arms)):
        im.alpha_composite(layer)
    if f == 1 and tool not in ('berry', 'rod'):
        tip = swing_pose(view, GESTURE[1][f], tool)[2]
        glint(im, *_to_px(*_lean(view, f, *tip)))
    return im

## Le tir à l'arc (#248), par vue : la visée (degrés, un peu vers le ciel : la
## flèche part en cloche), l'épaule et la longueur du bras qui tient l'arc,
## l'épaule de celui qui tire la corde. De face et de dos, tout est raccourci.
SHOOT = {
    'e':  {'aim': -22, 'hold': (23, 32), 'reach': 21, 'draw': (18, 31), 'pull': 17},
    'se': {'aim': 6, 'hold': (28, 31), 'reach': 14, 'draw': (12, 32), 'pull': 15},
    's':  {'aim': 52, 'hold': (28, 30), 'reach': 10, 'draw': (12, 32), 'pull': 9},
    'ne': {'aim': -36, 'hold': (28, 30), 'reach': 17, 'draw': (13, 31), 'pull': 14},
    'n':  {'aim': -58, 'hold': (28, 30), 'reach': 18, 'draw': (13, 31), 'pull': 11},
}
## Par image : la corde tirée (part), la flèche encochée, l'arc abaissé
## (degrés), le corps (pixels à la tête : il ne bouge que d'un pixel).
SHOOT_PULL = [0.35, 1.0, 0.0, 0.0, 0.0, 0.0]
SHOOT_ARROW = [True, True, False, False, False, False]
SHOOT_DROP = [8, 0, 0, 2, 8, 16]
SHOOT_LEAN = [0, -1.5, 1.5, 1.5, 0, 0]

def shoot_pose(view, f):
    s = SHOOT[view]
    aim = s['aim'] + SHOOT_DROP[f] * (0.4 if view in ('s', 'n') else 1.0)
    ux, uy = _m.cos(_m.radians(aim)), _m.sin(_m.radians(aim))
    return (s['hold'][0] + ux * s['reach'], s['hold'][1] + uy * s['reach']), aim

def shoot_image(view, f):
    """Une image du tir : il encoche, il bande l'arc (la pointe brille), la
    flèche part (la corde claque), puis il se remet en garde."""
    global HOLDING, GESTURE
    HOLDING = False
    low, up = _body(view)
    HOLDING = True
    if view == 'e':
        low = G()
        leg_side(low, 16, 13, 0, True); leg_side(low, 18, 21, 0, False)
    else:
        _clear(up, -2, 11, 32, 42)           # le bras gauche : redessiné sur la corde
        for y in range(32, 40):
            up.put(12, y, 'G')
    s = SHOOT[view]
    hand, aim = shoot_pose(view, f)
    act, front = G(), G()
    behind = view in ('n', 'ne')
    arm(act, s['hold'], hand)
    nock = bow(act, hand, aim, s['pull'] * SHOOT_PULL[f], arrow=SHOOT_ARROW[f])
    for dy in range(-1, 2):
        for dx in range(-1, 2):
            act.put(round(hand[0] + dx), round(hand[1] + dy), 't' if dx + dy < 1 else 's')
    if not SHOOT_ARROW[f]:                   # la main vient de lâcher, près de la joue
        back = {2: 1.0, 3: 1.05, 4: 0.7, 5: 0.35}[f] * s['pull'] + 6
        ux, uy = _m.cos(_m.radians(aim)), _m.sin(_m.radians(aim))
        nock = (hand[0] - ux * back, hand[1] - uy * back + (5 if f == 5 else 0))
    arm(act if behind else front, s['draw'], nock)
    GESTURE = (SWINGS, SWING_AT, SHOOT_LEAN, [0] * 6)
    act.over(front)
    im = Image.new('RGBA', (FRAME_W, FRAME_H))
    body = render((low, _leaned(up, view, f), 0))
    arms = render((G(), _leaned(act, view, f), 0), shadow=False)
    for layer in ((arms, body) if behind else (body, arms)):
        im.alpha_composite(layer)
    ux, uy = _m.cos(_m.radians(aim)), _m.sin(_m.radians(aim))
    if f == 1:
        glint(im, *_to_px(hand[0] + ux * 9, hand[1] + uy * 9))
    if f in (2, 3):                          # la corde claque : trois traits de vitesse
        px = im.load()
        a, n = ((8, 9), (15, 5))[f - 2]
        for k, long in ((-7, n - 3), (0, n), (7, n - 3)):
            for d in range(long * 2):
                x, y = _to_px(hand[0] + ux * (a + d / 1.4) - uy * k, hand[1] + uy * (a + d / 1.4) + ux * k)
                if 0 <= int(x) < im.width and 0 <= int(y) < im.height:
                    px[int(x), int(y)] = hx('#fff3c4' if d > 3 else '#ffd98a')
    use_gesture(LOOK['tool'])
    return im

def shot_points():
    """D'où part la flèche, par vue, en pixels depuis le pied (Archer.SHOT_POINTS)."""
    out = {}
    for v in SHOOT:
        x, y = _to_px(*shoot_pose(v, 2)[0])
        out[v] = (round(x - FRAME_W / 2), round(y - FEET_Y) + 2)
    return out

def swing_strip(view, tool):
    global FRAME_W, OX
    use_gesture(tool)
    old = FRAME_W, OX
    FRAME_W, OX = SWING_W, OX + (SWING_W - FRAME_W) // 2
    out = Image.new('RGBA', (FRAME_W * SWING_FRAMES, FRAME_H))
    for f in range(SWING_FRAMES):
        im = shoot_image(view, f) if tool == 'bow' else swing_image(view, f, tool)
        out.alpha_composite(im, (FRAME_W * f, 0))
    FRAME_W, OX = old
    use_gesture(LOOK['tool'])
    return out

def make_swings(who):
    """Les coups d'outil : <qui>_attack_<direction>.png, son outil à lui, dans
    les 8 directions ; <qui>_mine_<direction>.png, la pioche, et
    <qui>_build_<direction>.png, le marteau des chantiers,
    <qui>_reap_<direction>.png, la faucille,
    <qui>_gather_<direction>.png, la cueillette, et
    <qui>_butcher_<direction>.png, le couteau, et
    <qui>_fish_<direction>.png, la canne à pêche, dans 5 directions
    (le jeu retourne les 3 autres)."""
    use(who)
    flipped = {'se': 'sw', 'e': 'w', 'ne': 'nw'}
    for v in SWINGS:
        st = swing_strip(v, LOOK.get('swing', LOOK['tool']))
        st.save(OUT / f"{who}_attack_{v}.png")
        if v in flipped:
            mirror(st, SWING_FRAMES).save(OUT / f"{who}_attack_{flipped[v]}.png")
        swing_strip(v, 'pick').save(OUT / f"{who}_mine_{v}.png")
        swing_strip(v, 'sickle').save(OUT / f"{who}_reap_{v}.png")
        swing_strip(v, 'berry').save(OUT / f"{who}_gather_{v}.png")
        swing_strip(v, 'knife').save(OUT / f"{who}_butcher_{v}.png")
        swing_strip(v, 'rod').save(OUT / f"{who}_fish_{v}.png")
        if LOOK['tool'] == 'bow':                # au contact : le couteau
            swing_strip(v, 'dagger').save(OUT / f"{who}_knife_{v}.png")
        if LOOK['tool'] not in ('hammer', 'book'):   # l'intellectuel ne bâtit pas
            swing_strip(v, 'hammer').save(OUT / f"{who}_build_{v}.png")

def rod_tips():
    """Le bout de la canne à chaque image, par vue, en pixels depuis le milieu
    des pieds : le fil en part (Villager.ROD_TIPS)."""
    use_gesture('rod')
    out = {}
    for v in SWINGS:
        pts = []
        for f in range(SWING_FRAMES):
            x, y = _to_px(*_lean(v, f, *swing_pose(v, GESTURE[1][f], 'rod')[2]))
            pts.append((round(x - FRAME_W / 2), round(y - FEET_Y)))
        out[v] = pts
    use_gesture(LOOK['tool'])
    return out

def impact_points(tool):
    """Où tombe le coup, en pixels depuis le milieu des pieds, par vue : à
    recopier dans le jeu (Villager.IMPACT_POINTS)."""
    out = {}
    use_gesture(tool)
    for v in SWINGS:
        x, y = _to_px(*_lean(v, 3, *swing_pose(v, 1.0, tool)[2]))
        out[v] = (round(x - FRAME_W / 2), round(y - FEET_Y))
    use_gesture(LOOK['tool'])
    return out

# ---------- le coucou (de face) ----------
## Coucou de la main (demande du PO, 21/12) : le bras levé au-dessus de
## l'épaule, la main qui va et vient ; une image par position de la main.
WAVE_HANDS = [(39, 11), (43, 14), (39, 11), (37, 8)]

def wave_frame(view, f):
    global HOLDING
    HOLDING = False
    low, up = _body('s')
    up_hand = WAVE_HANDS[f]
    arm(up, (29, 30), up_hand)
    HOLDING = True
    return low, up, (-1 if f in (1, 3) else 0)

def make_wave(who):
    """Seulement le coucou : <qui>_wave.png, une bande de 4 images de face."""
    use(who)
    strip('s', wave_frame).save(OUT / f"{who}_wave.png")

# ---------- les charges (de face) ----------
def _basket(g, top):
    """Un panier d'osier tenu devant soi, bord à la ligne `top`."""
    g.R(top, (11, "BOOOOOOOOOOOOOOOOB"))
    for k, y in enumerate(range(top + 1, top + 8)):
        g.R(y, (12, ''.join('b' if (i + k) % 3 else 'B' for i in range(16))))
    g.R(top + 8, (13, "BBBBBBBBBBBBBB"))
    g.R(top + 1, (9, "tts"), (28, "stt")); g.R(top + 2, (9, "sss"), (28, "sss"))

def _pile(g, top, letters, seed):
    """Un tas arrondi de petits éléments (pépites, pierres, baies) au-dessus du panier."""
    import random
    rnd = random.Random(seed)
    for row in range(4):
        y = top - 1 - row
        half = 7 - row * 2
        for x in range(20 - half, 20 + half):
            g.put(x, y, letters[1])
    for _ in range(22):
        x, y = rnd.randint(13, 26), rnd.randint(top - 4, top - 1)
        if g.get(x, y) != '.':
            g.put(x, y, letters[0]); g.put(x + 1, y, letters[0])
            g.put(x, y - 1, letters[2]) if g.get(x, y - 1) != '.' else None

## Le métal céleste, bleu glacier comme son gisement (make_celestial_metal.py) :
## des blocs taillés à facettes, bien plus gros que les pépites d'or.
METAL_CHUNKS = [
    (12, -5, ("..34..", ".3443.", "234421", "233221", "122211")),
    (22, -5, ("..43..", ".4432.", "344321", "233211", "122111")),
    (16, -9, ("...44...", "..4433..", ".444332.", "34443321", "33433211", "23332211", "12222111", ".111111.")),
]

def _metal_pile(g, top):
    """Trois blocs de métal céleste qui dépassent du panier."""
    for x0, dy, rows in METAL_CHUNKS:
        for k, row in enumerate(rows):       # un liseré sombre : on compte les blocs
            for i, c in enumerate(row):
                if c != '.':
                    for a, b in ((-1, 0), (1, 0), (0, -1)):
                        g.put(x0 + i + a, top + dy + k + b, '0')
        for k, row in enumerate(rows):
            for i, c in enumerate(row):
                if c != '.':
                    g.put(x0 + i, top + dy + k, c)

def carry_image(kind):
    """L'image d'une charge ; le métal céleste luit d'une petite
    étoile (bleutée : un blanc pur prendrait la couleur du camp)."""
    im = render(carry_frame(kind))
    if kind == 'metal':
        x, y = (int(v) for v in _to_px(23, 28))
        px = im.load()
        for d in (-2, -1, 1, 2):
            for a, b in ((x + d, y), (x, y + d)):
                px[a, b] = hx('#d6f4ff' if abs(d) == 1 else '#b8e4f8')
        px[x, y] = hx('#d6f4ff')
    return im

CARRIES = ('wood', 'gold', 'stone', 'metal', 'meat', 'berries', 'fish')

def carry_frame(kind):
    global HOLDING
    HOLDING = False
    low, up = _body('s')
    HOLDING = True
    _clear(up, 7, 11, 36, 42)
    for y in range(36, 40):
        up.R(y, (8, "fffg"))
    face_front(up)
    if kind == 'wood':          # deux bûches sur l'épaule droite, tenues d'une main
        for y, row in {22: (24, "WWWWWWWWWWWWWW"), 23: (23, "WiOOooooooooooW"), 24: (23, "WOiOoooooooooooW"),
                       25: (23, "WiOOooooooooooW"), 26: (24, "WWWWWWWWWWWWWW"), 27: (22, "WiOOoooooooooooW"),
                       28: (22, "WOiOooooooooooooW"), 29: (22, "WiOOoooooooooooW"), 30: (23, "WWWWWWWWWWWWWW")}.items():
            up.R(y, row)
        arm(up, (29, 31), (30, 30))
        return low, up, 0
    if kind == 'meat':          # un jambon tenu à deux mains
        for y, row in {33: (15, "RRRRRR"), 34: (13, "RuUUuuuuR"), 35: (12, "RuUUUuuuuuRnn"), 36: (12, "RuUuuuuuuuRnnn"),
                       37: (12, "RuuuuuuuuuRnn"), 38: (13, "RuuuuuuuRR"), 39: (14, "RRRRRRR")}.items():
            up.R(y, row)
        arm(up, (29, 30), (25, 37)); up.R(36, (9, "tts")); up.R(37, (9, "sss"))
        return low, up, 0
    if kind == 'fish':          # un beau poisson d'argent dans les bras (#224)
        arm(up, (29, 30), (24, 38))
        for y, row in {31: (15, "MMMMMM"), 32: (12, "MMMnnnnnMMM.....MM"), 33: (10, "MMnnnnnnnnnnMM..MmM"),
                       34: (9, "MneennnnnnnnnnMMmmM"), 35: (8, "MnneennnnnnnnnnmmmM"), 36: (8, "Mnnnnmmmmmmmmmmmmm"),
                       37: (9, "MmmmmmmmmmmmmMMmmmM"), 38: (10, "MMmmmmmmmmMM..MmmM"), 39: (12, "MMMMMMMM......MMM")}.items():
            for k, c in enumerate(row[1]):
                if c != '.':
                    up.put(row[0] + k, y, c)
        up.R(37, (12, "tts")); up.R(38, (12, "sss"))
        return low, up, 0
    top = 36
    _basket(up, top)
    _clear(up, 28, 39, 28, 42)
    for y in range(28, 40):
        up.R(y, (27, "Gggg" if y < 36 else "G"))
    up.R(top + 1, (28, "stt")); up.R(top + 2, (28, "sss"))
    if kind == 'gold':
        _pile(up, top, "yOY", 3)
    elif kind == 'stone':
        _pile(up, top, "mMn", 5)
    elif kind == 'metal':
        _metal_pile(up, top)
    elif kind == 'berries':
        _pile(up, top, "Ruc", 7)
    return low, up, 0

# ---------- la marche avec une charge (#48) ----------
def _wood_log(g, x, y, n):
    """Une bûche couchée, longue de n cases, la coupe à gauche."""
    g.R(y, (x + 1, "W" * n)); g.R(y + 1, (x, "WiOO" + "o" * (n - 3) + "W"))
    g.R(y + 2, (x, "WOiO" + "o" * (n - 3) + "W")); g.R(y + 3, (x, "WiOO" + "o" * (n - 3) + "W"))
    g.R(y + 4, (x + 1, "W" * n))

def _ham(g, x, y):
    """Le jambon, coin haut gauche en (x, y)."""
    for k, (dx, st) in enumerate(((3, "RRRRRR"), (1, "RuUUuuuuR"), (0, "RuUUUuuuuuRnn"), (0, "RuUuuuuuuuRnnn"),
                                  (0, "RuuuuuuuuuRnn"), (1, "RuuuuuuuRR"), (2, "RRRRRRR"))):
        g.R(y + k, (x + dx, st))

def _fish(g, x, y, flip=False):
    """Le poisson d'argent dans les bras, tête à gauche (ou à droite)."""
    rows = ((7, "MMMMMM"), (4, "MMMnnnnnMMM.....MM"), (2, "MMnnnnnnnnnnMM..MmM"), (1, "MneennnnnnnnnnMMmmM"),
            (0, "MnneennnnnnnnnnmmmM"), (0, "Mnnnnmmmmmmmmmmmmm"), (1, "MmmmmmmmmmmmmMMmmmM"),
            (2, "MMmmmmmmmmMM..MmmM"), (4, "MMMMMMMM......MMM"))
    for k, (dx, st) in enumerate(rows):
        for i, c in enumerate(st):
            if c != '.':
                g.put(x + 20 - dx - i if flip else x + dx + i, y + k, c)

def _heap(g, kind, x, top):
    """Le panier et son tas, le bord en (x, top), 12 cases de large : vu de
    côté ou à demi caché par le corps."""
    for k, y in enumerate(range(top + 1, top + 8)):
        g.R(y, (x + 1, "".join('b' if (i + k) % 3 else 'B' for i in range(10))))
    g.R(top + 8, (x + 2, "B" * 8))
    lit, base, hi = {'gold': "yOY", 'stone': "mMn", 'metal': "314", 'berries': "Ruc"}[kind]
    for row, (dx, w) in enumerate(((1, 10), (2, 8), (3, 6), (5, 3))):
        for i in range(w):
            c = (lit, base, hi, lit, base)[(i * 2 + row * 3) % 5]
            g.put(x + dx + i, top - 1 - row, c)
    g.R(top, (x, "B" + "O" * 10 + "B"))

def carry_walk_frame(kind):
    """L'image f de la marche avec cette charge : les jambes de la marche, le
    buste qui tient la charge. De face et de trois quarts, la charge est
    devant lui ; de profil aussi ; de dos, elle dépasse de chaque côté."""
    def at(view, f):
        global HOLDING
        low, _up, bob = frame(view, f)
        if view == 's':
            return low, carry_frame(kind)[1], bob
        HOLDING = False
        _low, up = _body(view)
        HOLDING = True
        if view == 'se':
            up = _carry_three_quarter(up, kind)
        elif view == 'e':
            _carry_profile(up, kind, f)
        else:
            up = _carry_back(up, kind, view)
        return low, up, bob
    return at

def _carry_three_quarter(up, kind):
    """De trois quarts : les bras et la charge de la vue de face, un peu
    décalés vers l'avant, sous le visage tourné."""
    face = _body('s')[1]
    loaded = carry_frame(kind)[1]
    # la charge et les bras : ce qui change entre le buste nu et le buste chargé
    for y in range(14, 47):
        for x in range(-4, 46):
            c = loaded.get(x, y)
            if c != face.get(x, y) and not (y < 24 and 8 <= x <= 31):
                up.put(x + (2 if 11 <= x <= 28 else 1 if x > 28 else 0), y, c if c != '.' else up.get(x, y))
    _clear(up, 7, 10, 40, 42)
    return up

def _carry_profile(up, kind, f):
    """De profil : la charge portée devant la poitrine, le bras proche tendu ;
    le bois sur l'épaule."""
    if kind == 'wood':
        _wood_log(up, 5, 24, 25); _wood_log(up, 3, 28, 27)
        arm(up, (18, 35), (18, 40)); arm(up, (19, 40), (26, 33))
        return
    if kind == 'meat':
        _ham(up, 23, 33)
        arm(up, (18, 31), (19, 38)); arm(up, (19, 38), (27, 39))
        return
    if kind == 'fish':
        _fish(up, 18, 31, True)
        arm(up, (18, 31), (19, 38)); arm(up, (19, 38), (27, 39))
        return
    _heap(up, kind, 24, 35)
    arm(up, (18, 31), (19, 38)); arm(up, (19, 38), (27, 40))

def _carry_back(up, kind, view):
    """De dos : la charge derrière le corps, qui la cache en partie ; les
    coudes pliés vers l'avant."""
    side = 1 if view == 'ne' else 0
    _clear(up, 7, 11, 38, 42)
    if kind == 'wood':
        _wood_log(up, 22, 22, 13); _wood_log(up, 21, 26, 15)
        for y in range(31, 38):                      # le bras replié sur l'épaule
            up.R(y, (28, "ggG"))
        up.R(30, (28, "tts"))
        return up
    for y in range(28, 38):
        up.R(y, (28, "gggG" if y < 36 else "GGG"))
    behind = G()
    if kind == 'meat':
        _ham(behind, 25 + side, 31 - side)
    elif kind == 'fish':
        _fish(behind, 18 + side, 30 - side)
    else:
        _heap(behind, kind, 25 + side * 2, 34 - side)
        if not side:
            _heap(behind, kind, 3, 34)
    behind.over(up)
    return behind

## Les vues dessinées, de haut en bas dans la planche (le jeu retourne les
## trois autres) : l'ordre de UnitAnimations.MIRROR_5.
CARRY_VIEWS = ('e', 'se', 's', 'ne', 'n')

# ---------- la chute (de profil, tombe en arrière) ----------
def death_frame(f):
    low, up = G(), G()
    leg_side(low, 17, 16, 0, True); leg_side(low, 17, 19, 0, False)
    torso_profile(up); head_profile(up); extras(up, 'profile', 'e'); arm_profile(up, 0)
    g = G(); g.over(low); g.over(up)
    ang = [12, 40, 70, 90][f]
    lift = [0, 0, 0, 0][f]
    pivot = (16, 63)
    out = G()
    rad = _m.radians(ang)
    for y in range(-6, 70):
        for x in range(-70, 70):
            # point source : rotation inverse autour des pieds (tombe vers l'arrière, à gauche)
            dx, dy = x - pivot[0], y - pivot[1]
            sx = pivot[0] + dx * _m.cos(rad) - dy * _m.sin(rad)
            sy = pivot[1] + dx * _m.sin(rad) + dy * _m.cos(rad)
            c = g.get(round(sx), round(sy))
            if c != '.':
                out.put(x + [0, 12, 26, 33][f], y + lift, c)
    return G(), out, 0


# ---------- les personnages : couleurs, outil et accessoires ----------
BASE_PAL = dict(PAL)
## Chaque personnage : ses couleurs (lettres de PAL changées), son outil et
## ses accessoires. Le villageois est la base.
LOOKS = {
    'villager': {'pal': {}, 'tool': 'axe'},
    # chemise bleue, tablier de cuir, marteau (#54)
    'artisan': {'pal': {'G': '#2f4a6a', 'g': '#4a72a8', 'f': '#7aa0d0'}, 'tool': 'hammer', 'apron': True},
    # l'intellectuel (25/12) : cheveux châtain clair, lunettes rondes et fines,
    # longue robe bordeaux, col et ourlet crème, un livre sous la main. `swing` :
    # l'outil de son geste de récolte, puisqu'on ne coupe pas de bois avec un livre
    'scholar': {'pal': {'G': '#5f2f48', 'g': '#93506a', 'f': '#c07f90',
                        'H': '#7a5038', 'h': '#b07c4c', 'j': '#d0a066', 'k': '#eac68c'},
                'tool': 'book', 'swing': 'axe', 'robe': True, 'scholar': True},
    # cotte claire et peu colorée (elle prend la couleur du camp), camail de
    # mailles à la place des cheveux, épée (#46)
    'soldier': {'pal': {'G': '#6a6a78', 'g': '#c4c4cc', 'f': '#ececf0',
                        'H': '#3f4a5a', 'h': '#7a8494', 'j': '#a8b0bc', 'k': '#d0d6de'},
                'tool': 'sword', 'helmet': True},
    # le même tissu clair, aux couleurs du camp, sous un capuchon vert à plume ;
    # un arc, un carquois dans le dos (#248)
    'archer': {'pal': {'G': '#6a6a78', 'g': '#c4c4cc', 'f': '#ececf0',
                       'H': '#2f4f45', 'h': '#4a8060', 'j': '#6fa678', 'k': '#9ac890'},
               'tool': 'bow', 'hood': True},
    # robe violette, grand chapeau, cheveux longs, bâton à la pierre verte (#78)
    'witch': {'pal': {'G': '#3a2a5a', 'g': '#5f4590', 'f': '#8a6ac0',
                      'H': '#3a2a30', 'h': '#5a4038', 'j': '#7a5a48', 'k': '#9a7a5a'},
              'tool': 'staff', 'hat': True, 'robe': True},
    # Ewen, le héros du mode Histoire (22/12) : tête nue et brune, cape
    # écarlate, tunique blanche ; on le reconnaît au milieu de l'armée
    'ewen': {'pal': {'G': '#7a6f96', 'g': '#d8d2ea', 'f': '#fbf8ff',
                     'H': '#2e1c22', 'h': '#4f3229', 'j': '#74503a', 'k': '#9a7250'},
             'tool': 'sword', 'cape': True},
}
LOOK = LOOKS['villager']
## Faux pendant un geste ou une charge : le bâton n'est pas redessiné au repos.
HOLDING = True

def use(who):
    """Choisit le personnage dessiné ensuite."""
    global LOOK
    LOOK = LOOKS[who]
    PAL.clear(); PAL.update(BASE_PAL); PAL.update(LOOK['pal'])

PAL.update({'K': '#2a1f40', 'Z': '#4a3570', 'X': '#6a50a0', 'C': '#a8f0b0', 'c': '#3f9a5a', 'A': '#1f5a3a'})
# le métal céleste, de l'ombre au reflet (assez bleu pour ne pas prendre la
# couleur du camp)
PAL.update({'0': '#34588e', '1': '#4a78b4', '2': '#74aee0', '3': '#a4d8f4', '4': '#d4f2ff'})
# la cape du héros, de l'ombre à la lumière
PAL.update({'5': '#8a2f42', '6': '#cf4552', '7': '#ee8076'})
# les lunettes de l'intellectuel, son livre et l'ourlet crème de sa robe
PAL.update({'&': '#fff8ec', '8': '#6e3a34', '9': '#f4e2bc', 'V': '#2f5f7a', 'N': '#4f8fa8'})
BASE_PAL.update(PAL)

def book(g, x, y):
    """Le livre relié de bleu, la tranche crème, coin haut gauche en (x, y)."""
    g.R(y, (x, "VVVVVVVVV"))
    for k in range(1, 10):
        g.R(y + k, (x, "VNNNNNNV9" if k not in (3, 6) else "VNyyyyNV9"))
    g.R(y + 10, (x, "V99999999")); g.R(y + 11, (x, "VVVVVVVVV"))

def tool_front(g):
    """L'outil tenu droit, main droite (vue de face ou de dos)."""
    t = LOOK['tool']
    if callable(t):
        t(g, 32); return
    if t == 'axe':
        axe_front(g); return
    if t == 'book':
        book(g, 29, 37)
        g.R(43, (28, "tts")); g.R(44, (28, "tsS"))
        return
    if t == 'hammer':
        for y in range(24, 58): g.R(y, (32, "lL"))
        for y, (x, st) in {18: (27, "MMMMMMMMMMM"), 19: (27, "MnnnnmmmmmM"), 20: (27, "MnnmmmmmmmM"),
                           21: (27, "MnmmmmmmmMM"), 22: (27, "MmmmmmmmMMM"), 23: (27, "MMMMMMMMMMM")}.items():
            g.R(y, (x, st))
        return
    if t == 'sword':
        for y in range(16, 38): g.R(y, (32, "nm"))
        g.R(14, (32, "n")); g.R(15, (32, "nm"))
        g.R(38, (29, "yyyyyyyy")); g.R(39, (30, "YyyyyY"[:6]))
        for y in range(40, 45): g.R(y, (32, "LW"))
        g.R(45, (32, "yy"))
        return
    if t == 'bow':
        bow(g, (35, 37), 0, 0)
        return
    if t == 'staff':
        for y in range(10, 60): g.R(y, (32, "lL"))
        for y, (x, st) in {3: (31, "AAA"), 4: (30, "AcCcA"), 5: (29, "AcCCccA"), 6: (29, "AcCcccA"),
                           7: (29, "AcccccA"), 8: (30, "AcccA"), 9: (31, "AAA")}.items(): g.R(y, (x, st))
        return

def tool_profile(g, hx_):
    """L'outil dans la main du bras proche, de profil."""
    t = LOOK['tool']
    if callable(t):
        t(g, hx_ + 3); return
    if t == 'axe':
        for y in range(36, 56): g.R(y, (hx_ + 3, "lL"))
        for y, (x, st) in {53: (5, "MM"), 54: (5, "mmM"), 55: (5, "nmmM"), 56: (4, "lnnmM"), 57: (5, "nnmM"),
                           58: (5, "mmM"), 59: (5, "MM")}.items():
            g.R(y, (hx_ + x - 2, st))
    elif t == 'book':
        book(g, hx_ + 1, 36)
        g.R(41, (hx_, "tts")); g.R(42, (hx_, "tsS"))
    elif t == 'hammer':
        for y in range(36, 54): g.R(y, (hx_ + 3, "lL"))
        for y in range(53, 58): g.R(y, (hx_ + 1, "nmmmmM"))
    elif t == 'sword':
        g.R(38, (hx_ + 1, "yyyyyy"))
        for y in range(39, 58): g.R(y, (hx_ + 3, "nm"))
        g.R(58, (hx_ + 3, "n"))
    elif t == 'bow':
        bow(g, (hx_ + 5, 40), 0, 0)
        g.R(40, (hx_, "ttts")); g.R(41, (hx_, "tssS"))
    elif t == 'staff':
        for y in range(10, 62): g.R(y, (hx_ + 3, "lL"))
        for y, (x, st) in {4: (2, "AAA"), 5: (1, "AcCcA"), 6: (0, "AcCCccA"), 7: (0, "AcCcccA"),
                           8: (0, "AcccccA"), 9: (1, "AcccA"), 10: (2, "AAA")}.items():
            g.R(y, (hx_ + x, st))

def _big_head(g, tip, ux, uy, t):
    """Le fer de la hache, la masse du marteau ou les pointes de la pioche,
    agrandis pour les coups (le bout du manche en `tip`)."""
    px_, py_ = -uy, ux
    def cell(u, v):
        """La teinte à u le long du manche (0 = le bout), v en travers."""
        if t == 'axe':                       # le fer en éventail, tranchant devant
            half = 3.0 + max(0.0, v) * 0.55
            if -2 <= v <= 9.5 and abs(u + 4) <= half:
                return 'n' if v > 7 else ('M' if abs(u + 4) > half - 1.2 or v < -0.8 else 'm')
        elif t == 'hammer':                  # une masse carrée
            if -7 <= v <= 7 and -8 <= u <= 0.5:
                return 'n' if v > 4.5 or u > -1 else ('M' if u < -6.5 or v < -5.5 else 'm')
        elif t == 'pick':                    # deux pointes courbes
            curve = -3.0 - v * v * 0.055
            half = 2.3 - abs(v) * 0.12
            if abs(v) <= 12 and abs(u - curve) <= max(0.7, half):
                return 'n' if v > 8 else ('m' if u > curve - 0.6 else 'M')
        return None
    for y in range(round(tip[1]) - 18, round(tip[1]) + 19):
        for x in range(round(tip[0]) - 18, round(tip[0]) + 19):
            dx, dy = x - tip[0], y - tip[1]
            c = cell(dx * ux + dy * uy, dx * px_ + dy * py_)
            if c:
                g.put(x, y, c)

def tool_swing(g, hand, ang, flip, big=False, tool=None):
    """L'outil au cours du geste : la main en `hand`, le manche selon `ang` ;
    `big` : agrandi, pour les coups (SWING_LENGTH)."""
    t = tool or LOOK['tool']
    ux, uy = _m.cos(_m.radians(ang)), _m.sin(_m.radians(ang))
    if big:
        n = SWING_LENGTH[t]
        a = (hand[0] - ux * 5, hand[1] - uy * 5)
        b = (hand[0] + ux * n, hand[1] + uy * n)
        if t == 'sickle':                    # manche court, lame en croissant
            neck = (hand[0] + ux * 5, hand[1] + uy * 5)
            _thick(g, (hand[0] - ux * 3, hand[1] - uy * 3), neck, 1, 'l')
            cx_, cy_ = hand[0] + ux * 13, hand[1] + uy * 13
            for k in range(56):              # l'ouverture du côté où elle coupe
                ph = _m.radians(k * 4)
                for r, c in ((9, 'M'), (8.2, 'm'), (7.4, 'n')):
                    if c == 'M' and k > 46:
                        continue
                    x = cx_ - r * _m.cos(ph) * ux + r * _m.sin(ph) * uy
                    y = cy_ - r * _m.cos(ph) * uy - r * _m.sin(ph) * ux
                    g.put(round(x), round(y), c)
            return
        if t == 'rod':                       # une longue canne qui s'affine
            for k in range(4 * (n + 5)):
                x, y = a[0] + ux * k / 4, a[1] + uy * k / 4
                for q in (0, 0.5, 1):        # assez large pour ne pas se rompre à la réduction
                    g.put(round(x - uy * q), round(y + ux * q), 'L' if k < 44 else 'o' if k < 110 else 'O')
            return
        if t in ('knife', 'dagger'):                     # une lame large et courte
            _thick(g, (hand[0] - ux * 3, hand[1] - uy * 3), hand, 1, 'L')
            for k in range(2 * n - 3):
                d = 2 + k / 2
                for j in range(-2, 2 if d < n - 3 else 1 if d < n - 1 else 0):
                    g.put(round(hand[0] + ux * d + uy * j), round(hand[1] + uy * d - ux * j),
                          'n' if j < 0 else 'm')
            return
        if t == 'sword':
            _thick(g, a, hand, 1, 'L')
            _thick(g, hand, b, 1, 'm')
            _thick(g, hand, (b[0] + ux, b[1] + uy), 0, 'n')
            _thick(g, (hand[0] + ux * 2 - uy * 4, hand[1] + uy * 2 + ux * 4),
                   (hand[0] + ux * 2 + uy * 4, hand[1] + uy * 2 - ux * 4), 1, 'y')
            return
        _thick(g, a, b, 1, 'L')
        _thick(g, a, b, 0, 'l')
        _big_head(g, b, ux, uy, t)
        return
    if t == 'axe':
        axe(g, hand, ang, flip=flip); return
    if t == 'sword':
        a = (hand[0] - ux * 4, hand[1] - uy * 4)
        _thick(g, a, hand, 0, 'L')
        b = (hand[0] + ux * 22, hand[1] + uy * 22)
        _thick(g, (hand[0] + ux * 2, hand[1] + uy * 2), b, 0, 'n')
        _thick(g, (hand[0] + ux * 2 + 0.7, hand[1] + uy * 2 + 0.7), (b[0] + 0.7, b[1] + 0.7), 0, 'm')
        _thick(g, (hand[0] + ux * 1.5 - uy * 3, hand[1] + uy * 1.5 + ux * 3),
               (hand[0] + ux * 1.5 + uy * 3, hand[1] + uy * 1.5 - ux * 3), 0, 'y')
        return
    length = 17 if t == 'hammer' else 24
    a = (hand[0] - ux * 3, hand[1] - uy * 3)
    b = (hand[0] + ux * length, hand[1] + uy * length)
    _thick(g, a, b, 0, 'l')
    _thick(g, (a[0] + 0.7, a[1] + 0.7), (b[0] + 0.7, b[1] + 0.7), 0, 'L')
    if t == 'hammer':
        px_, py_ = -uy, ux
        for i in range(5):
            for j in range(-3, 4):
                c = 'n' if j < -1 and i < 3 else ('M' if i == 4 or abs(j) == 3 else 'm')
                g.put(round(b[0] - ux * i + px_ * j), round(b[1] - uy * i + py_ * j), c)
    else:   # bâton : la pierre verte au bout
        for dy in range(-3, 4):
            for dx in range(-3, 4):
                d2 = dx * dx + dy * dy
                if d2 <= 10:
                    c = 'A' if d2 > 6 else ('C' if dx + dy < -1 else 'c')
                    g.put(round(b[0] + dx), round(b[1] + dy), c)

def bow(g, hand, aim, pull, half=19, depth=6, arrow=False):
    """L'arc (#248), la poignée en `hand`, tourné vers `aim` (degrés) ; la
    corde tirée de `pull` ; `arrow` : une flèche encochée. Rend l'encoche."""
    ux, uy = _m.cos(_m.radians(aim)), _m.sin(_m.radians(aim))
    bend = depth + pull * 0.28               # tendu, il se courbe et se resserre
    half = half - pull * 0.16
    def at(s):
        back = bend * abs(s) ** 1.7
        return (hand[0] - uy * half * s - ux * back, hand[1] + ux * half * s - uy * back)
    nock = (hand[0] - ux * (bend + pull), hand[1] - uy * (bend + pull))
    for tip in (at(-1), at(1)):              # la corde, claire et un peu dorée
        _thick(g, tip, nock, 0, 'i')
        _thick(g, (tip[0] + 0.5, tip[1] + 0.5), (nock[0] + 0.5, nock[1] + 0.5), 0, 'i')
    pts = [at(-1 + k / 12) for k in range(25)]
    for a, b in zip(pts, pts[1:]):
        _thick(g, a, b, 1, 'L')
    for a, b in zip(pts[1:], pts[2:-1]):
        _thick(g, (a[0] - 0.4, a[1] - 0.4), (b[0] - 0.4, b[1] - 0.4), 0, 'o')
    if arrow:
        end = (hand[0] + ux * 6, hand[1] + uy * 6)
        _thick(g, nock, end, 0, 'O')
        _thick(g, (nock[0] + 0.6, nock[1] + 0.6), (end[0] + 0.6, end[1] + 0.6), 0, 'W')
        _thick(g, end, (end[0] + ux * 3, end[1] + uy * 3), 1, 'n')
        for d in (0, 2):                     # l'empennage
            for k in (-2, 2):
                g.put(round(nock[0] + ux * d - uy * k), round(nock[1] + uy * d + ux * k), 'u')
    return nock

def _hood(g, side, view):
    """Le capuchon et sa plume, et le carquois dans le dos."""
    sh = 2 if view == 'se' else 0
    if side == 'front':
        # la pèlerine, sur les épaules
        g.R(25, (13, "Hhhh"), (24, "hhhH"))
        g.R(26, (10, "Hjjhhhhh"), (23, "hhhhhhH"))
        g.R(27, (8, "Hjjjhhhhhhhh"), (20, "hhhhhhhhhhH"))
        g.R(28, (7, "Hjjhhhhhhhhhh"), (20, "hhhhhhhhhhhH"))
        g.R(29, (7, "Hhhhhhhhhhhhh"), (20, "hhhhhhhhhhhH"))
        g.R(30, (8, "HHHHhhhhhhhhh"), (21, "hhhhhhHHHH"))
        g.R(31, (12, "HHHHhhhhhhhHHHH"))
        # les empennages dépassent de l'épaule
        for y, st in {16: "uu.nn", 17: "Uu.nn", 18: "UuUnn", 19: "uuUuu", 20: "WWUuu", 21: ".WoWW", 22: ".WooW", 23: "..WoW"}.items():
            for i, c in enumerate(st):
                if c != '.' and HOLDING is not None and g.get(3 + i, y) == '.':
                    g.put(3 + i, y, c)
    elif side == 'back':
        for y, (x, st) in {25: (12, "HhhhhhhhhhhhhhhH"), 26: (10, "HjhhhhhhhhhhhhhhhhhH"), 27: (8, "HjjhhhhhhhhhhhhhhhhhhhhH"),
                           28: (7, "HjjhhhhhhhhhhhhhhhhhhhhhhH"), 29: (7, "HHhhhhhhhhhhhhhhhhhhhhhhHH"), 30: (9, "HHHHhhhhhhhhhhhhhhHHHH"),
                           31: (13, "HHHHHHHHHHHHHH")}.items():
            g.R(y, (x, st))
        for k in range(18):                  # le carquois de cuir, en travers
            x = 10 + k * 10 // 18
            g.R(26 + k, (x, "WoooOW" if k not in (3, 13) else "WyyyyW"))
        g.R(44, (20, "WWWWW"))
        for y, st in {20: "uu.nn", 21: "Uu.nnuu", 22: "UuUnnUu", 23: "uuUuuUu", 24: ".UuuUuu", 25: ".uuUuu"}.items():
            for i, c in enumerate(st):
                if c != '.':
                    g.put(7 + i, y, c)
    else:
        for k in range(17):                  # derrière l'épaule, de profil
            x = 7 + k * 5 // 17
            g.R(26 + k, (x, "WoooW" if k not in (3, 12) else "WyyyW"))
        g.R(43, (12, "WWWW"))
        for y, st in {20: "uu.nn", 21: "Uu.nn", 22: "UuUnn", 23: "uuUuu", 24: "UuUuu", 25: "uuUuu"}.items():
            g.R(y, (4, st))
        for y, (x, st) in {25: (16, "HhhhhhhH"), 26: (14, "HjhhhhhhhH"), 27: (13, "HjjhhhhhhhhH"), 28: (12, "HjjhhhhhhhhhH"),
                           29: (12, "HhhhhhhhhhhhH"), 30: (13, "HHHhhhhhHHH"), 31: (16, "HHHHH")}.items():
            g.R(y, (x, st))
    # la plume, piquée sur le côté du capuchon et couchée vers l'arrière
    x0 = {'front': 25 + sh, 'back': 12, 'profile': 20}[side]
    d = 1 if side == 'front' else -1
    for k, w in enumerate((2, 3, 3, 3, 3, 2, 2, 1)):
        for i in range(w):
            g.put(x0 + d * (k + i), 5 - k, 'U' if i == 0 else 'u')
    g.put(x0, 6, 'y'); g.put(x0 + d, 6, 'y')

def _cape(g, side, view):
    """Le héros : le col noué et la cape."""
    sh = 2 if view == 'se' else 0
    if side == 'profile':
        g.R(25, (14, "7766665")); g.R(26, (12, "77666666665")); g.R(27, (11, "7766666655"))
        for y in range(28, 50):
            k = (y - 28) // 5
            g.R(y, (11 - k, "76" + "6" * (3 + k // 2) + "5"))
        g.R(50, (7, "5" * 7))
        return
    if side == 'front':
        g.R(25, (13 + sh, "7766666666665")); g.R(26, (10, "777666666666666666 5".replace(' ', '5')))
        g.R(27, (9, "7766666655566666666655"))
        g.R(28, (16 + sh, "7yy65")); g.R(29, (17 + sh, "yy5"))
        for y in range(30, 50):          # les pans de la cape, derrière les bras
            g.R(y, (5 - (y - 30) // 9, "76"), (33 + (y - 30) // 9, "65"))
    else:
        g.R(25, (13, "77666666666655"))
        for y in range(26, 51):
            w = 20 + (y - 26) // 5
            x0 = 20 - w // 2
            row = ''.join('7' if i < 2 or (i == w // 3 and y > 30) else ('5' if i >= w - 2 or (i == 2 * w // 3 and y > 32) else '6')
                          for i in range(w))
            g.R(y, (x0, row))
        g.R(51, (8, "5" * 24))


def _scholar(g, side, view):
    """Le col crème de l'intellectuel, la sacoche en travers et l'ourlet."""
    sh = 2 if view == 'se' else 0
    if side == 'profile':
        g.R(26, (16, "999999")); g.R(27, (18, "9999"))
        g.R(59, (9, "9" * 19))
        return
    g.R(59, (9, "9" * 21))
    if side == 'back':
        g.R(26, (13, "99999999999999"))
        for k in range(13):                      # la sangle, d'une épaule à l'autre hanche
            g.R(27 + k, (25 - k, "Wo"))
        return
    g.R(26, (13 + sh, "99999S99999")); g.R(27, (14 + sh, "9999.9999".replace('.', 'S')))
    g.R(28, (15 + sh, "99")); g.R(28, (21 + sh, "99"))
    for k in range(12):
        g.R(28 + k, (12 + k + sh // 2, "Wo"))

def _glasses(small, eyes):
    """Les lunettes rondes et fines : un cercle d'un pixel autour d'un verre
    clair de 3 × 3, où l'œil se lit ; posé après la réduction pour rester net.
    `eyes` : le coin haut gauche des yeux."""
    ring = [(x, y) for x in (0, 1, 2) for y in (-1, 3)] + [(x, y) for x in (-1, 3) for y in (0, 1, 2)]
    for ex, ey in eyes:
        for dx in range(3):
            for dy in range(3):
                small[(ex + dx, ey + dy)] = 'e' if dy and dx < 2 else '&'
        for dx, dy in ring:
            if (ex + dx, ey + dy) in small:
                small[(ex + dx, ey + dy)] = '8'
    if len(eyes) == 2:                           # le pont, sur le nez, et les deux branches
        (ax, ay), (bx, by) = sorted(eyes)
        for x in [*range(ax + 4, bx - 1), ax - 2, bx + 4]:
            if (x, ay) in small:
                small[(x, ay)] = '8'
    if len(eyes) == 1:                           # de profil : la branche, vers l'oreille
        ex, ey = eyes[0]
        for x in range(ex - 5, ex - 1):
            small[(x, ey)] = '8'

def extras(g, side, view):
    """Accessoires du personnage par-dessus le corps : tablier, robe, chapeau."""
    if LOOK.get('hood'):
        _hood(g, side, view)
    if LOOK.get('cape'):
        _cape(g, side, view)
    if LOOK.get('extra'):                    # les gens de l'histoire : make_herons.py
        LOOK['extra'](g, side, view)
    if LOOK.get('apron'):
        if side == 'front':
            sh = 2 if view == 'se' else 0
            for y in range(31, 49):
                w = 12 if y < 40 else 14
                x0 = 20 - w // 2 + sh
                g.R(y, (x0, 'W' + 'o' * (w - 3) + 'oW' if y > 31 else 'W' * w))
                if y >= 36 and y % 4 == 0:
                    g.put(x0 + 3, y, 'O')
            g.R(48, (13 + sh, 'W' * 14))
            for y in range(27, 31):                    # les cordons au cou
                g.put(15 + sh + (30 - y) // 2, y, 'W'); g.put(24 + sh - (30 - y) // 2, y, 'W')
        elif side == 'profile':
            for y in range(31, 49):
                g.R(y, (23, 'Woo' + ('W' if y < 40 else 'oW')))
        else:
            g.R(40, (12, 'W' * 16))
    if LOOK.get('robe'):
        rows = {'front': (11, 18), 'back': (11, 18), 'profile': (11, 16)}[side]
        for y in range(48, 60):
            w = rows[1] + (y - 48) // 3
            x0 = rows[0] - (y - 48) // 6
            body = ''.join('f' if i < 3 else ('G' if i >= w - 2 else 'g') for i in range(w))
            g.R(y, (x0, body))
        g.R(60, (rows[0] - 2, 'G' * (rows[1] + 4)))
    if LOOK.get('scholar'):
        _scholar(g, side, view)
    if LOOK.get('hat'):
        dx = {'front': 0, 'back': 0, 'profile': -1}[side] + (2 if view == 'se' else 0)
        # cheveux longs, sur les épaules
        if side in ('front', 'back'):
            for y in range(12, 30):
                g.R(y, (6 + dx, "hjh" if y < 26 else "hh"), (32 + dx, "hhH" if y < 26 else "hH"))
            if side == 'back':
                for y in range(20, 31):
                    g.R(y, (12, "hjhhhhhjhhhhhhhH"))
        else:
            for y in range(12, 31):
                g.R(y, (6, "hjhhhH" if y < 26 else "hhH"))
        _clear(g, -10, 50, -3, 3)
        # le bord du chapeau et le cône, la pointe penchée vers l'arrière
        g.R(4, (3 + dx, "K" + "Z" * 32 + "K")); g.R(5, (2 + dx, "K" + "X" * 4 + "Z" * 26 + "ZZZ" + "K" * 2))
        g.R(6, (4 + dx, "K" * 32))
        for k, y in enumerate(range(3, -17, -1)):
            half = max(1, 9 - k * 9 // 19)
            cx = 20 + dx - (k * k) // 40
            row = ''.join('X' if i < 2 else ('K' if i >= 2 * half - 1 else 'Z') for i in range(2 * half))
            g.R(y, (cx - half, row))
        g.R(2, (12 + dx, "y" * 16))
    if LOOK['tool'] == 'staff' and side != 'profile' and HOLDING:
        tool_front(g)             # le bâton passe devant le bord du chapeau
        g.R(40, (31, "tts")); g.R(41, (31, "sSs"))
    if LOOK.get('helmet'):
        if side == 'profile':
            g.R(9, (7, "M" * 19)); g.R(10, (8, "MnmmmmmmmmM"[:11]))
        else:
            g.R(9, (8, "MMMMMMMMMMMMMMMMMMMMMMMM")); g.R(10, (8, "MnnmmmmmmmmmmmmmmmmmmmmM"))
            for y in range(-1, 9):
                g.put(20 + (2 if view == 'se' else 0), y, 'n' if y < 4 else 'm')



def _letters(g):
    """La grille en grand (64 × 92, une lettre par pixel, pieds en FEET_Y)."""
    big = {}
    ox, oy = OX, FEET_Y - 63
    for x, y, c in g.cells():
        big[(ox + x, oy + y)] = c
    return big

## Lettres des détails à garder à la réduction (yeux, reflet, bouche, joues, boucle).
DETAILS = "exryw"

def _shrink(big):
    """Ramène la grille à la taille d'affichage, pieds et axe vertical fixes."""
    small = {}
    cx = FRAME_W / 2
    for y in range(FRAME_H):
        for x in range(FRAME_W):
            sx = round(cx + (x + 0.5 - cx) / K - 0.5)
            sy = round(FEET_Y + (y - FEET_Y) / K)
            c = big.get((sx, sy))
            if c:
                small[(x, y)] = c
    # les petits détails (yeux, reflets, bouche, joues, boucle) ne doivent pas
    # disparaître à la réduction : chacun de leurs pixels est reporté
    for key in [k for k, c in small.items() if c in "ewx"]:
        small[key] = 't'   # repris ci-dessous, au pixel près
    def to_small(x, y):
        return int(cx + (x + 0.5 - cx) * K), int(FEET_Y + (y + 0.5 - FEET_Y) * K)
    mouth = [p for p, c in big.items() if c == 'x']
    if mouth:
        small[to_small(min(x for x, _ in mouth), mouth[0][1])] = 'x'
    for (x, y), c in big.items():
        if c in "ry":
            small[to_small(x, y)] = c
    # chaque œil : un tampon de 2 × 3 pixels, reflet en haut à gauche
    eyes = sorted((x, y) for (x, y), c in big.items() if c in "ew")
    groups = []
    for p in eyes:
        for gr in groups:
            if abs(gr[0][0] - p[0]) <= 2:
                gr.append(p)
                break
        else:
            groups.append([p])
    for gr in groups:
        ex, ey = to_small(min(x for x, _ in gr), min(y for _, y in gr))
        for dx, dy, c in ((0, 0, 'w'), (1, 0, 'e'), (0, 1, 'e'), (1, 1, 'e'), (0, 2, 'e'), (1, 2, 'e')):
            small[(ex + dx, ey + dy)] = c
    if LOOK.get('scholar'):
        _glasses(small, [to_small(min(x for x, _ in gr), min(y for _, y in gr)) for gr in groups])
    return small

def render(layers, shadow=True):
    """Une image : jambes et buste réduits séparément, puis le buste remonté
    d'un pixel aux passages (le rebond se fait à la taille d'affichage, pour
    que le visage reste identique d'une image à l'autre)."""
    low, up, bob = layers
    small = _shrink(_letters(low))
    small.update({(x, y + bob): c for (x, y), c in _shrink(_letters(up)).items()})
    im = Image.new('RGBA', (FRAME_W, FRAME_H))
    px = im.load()
    for (x, y), c in small.items():
        if 0 <= x < FRAME_W and 0 <= y < FRAME_H:
            px[x, y] = hx(PAL[c])
    src = im.copy()
    s = src.load()
    def at(x, y):
        return s[x, y] if 0 <= x < FRAME_W and 0 <= y < FRAME_H else (0, 0, 0, 0)
    for y in range(FRAME_H):
        for x in range(FRAME_W):
            if s[x, y][3]:
                continue
            n = [at(x + a, y + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1)) if at(x + a, y + b)[3]]
            if not n:
                continue
            c = min(n, key=lambda c: sum(c[:3]))
            lit = (at(x + 1, y)[3] or at(x, y + 1)[3]) and not (at(x - 1, y)[3] or at(x, y - 1)[3])
            f = 0.62 if lit else 0.45
            px[x, y] = (int(c[0] * f + 10), int(c[1] * f * 0.85), int(c[2] * f + 22), 255)
    if not shadow:
        return im
    # ombre portée douce, couleur prune et non noire
    shadow = Image.new('RGBA', (FRAME_W, FRAME_H))
    ImageDraw.Draw(shadow).ellipse([FRAME_W // 2 - SHADOW_HALF, FEET_Y - 3, FRAME_W // 2 + SHADOW_HALF, FEET_Y + 2],
                                   fill=(70, 40, 70, 70))
    shadow.alpha_composite(im)
    return shadow

def portrait():
    """Le portrait de la fiche (64 × 64) : tête et épaules du dessin en grand,
    sans réduction, sur un fond sable clair dans un cadre de bois."""
    global HOLDING
    HOLDING = False
    low, up = _body('s')
    if LOOK.get('hood'):
        _clear(up, 0, 7, 14, 24)
    HOLDING = True
    face_front(up)
    torso_front(up)
    hair_dome(up)
    face_front(up)
    HOLDING = None                       # le carquois, coupé par le cadre, ne se lirait pas
    extras(up, 'front', 's')
    HOLDING = True
    if LOOK.get('scholar'):                      # les lunettes, en grand
        for cx in (14.5, 23.5):
            for a in range(0, 360, 6):
                up.put(round(cx + 3.6 * _m.cos(_m.radians(a))), round(16.5 + 3.6 * _m.sin(_m.radians(a))), '8')
        up.R(16, (18, "88"))
    im = Image.new('RGBA', (64, 64))
    px = im.load()
    for y in range(64):          # fond : sable clair en dégradé doux
        for x in range(64):
            px[x, y] = hx(['#fbecc6', '#f6dcaa', '#ecc795'][min(2, y // 22)])
    ox, oy = 12, 14
    for x, y, c in up.cells():
        if 0 <= ox + x - 4 < 64 and 3 <= oy + y < 61 and y < 40:
            px[ox + x - 4, oy + y] = hx(PAL[c])
    # contour coloré autour de la silhouette (sur le fond)
    src = im.copy().load()
    inside = {(ox + x - 4, oy + y) for x, y, c in up.cells() if y < 40 and 3 <= oy + y < 61}
    for y in range(64):
        for x in range(64):
            if (x, y) in inside:
                continue
            n = [src[x + a, y + b] for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))
                 if (x + a, y + b) in inside]
            if n:
                c = min(n, key=lambda c: sum(c[:3]))
                px[x, y] = (int(c[0] * 0.45 + 10), int(c[1] * 0.38), int(c[2] * 0.45 + 22), 255)
    for i in range(3):           # cadre de bois
        col = hx(['#5f3a38', '#a8744f', '#7a4a3f'][i])
        for k in range(i, 64 - i):
            px[k, i] = px[k, 63 - i] = px[i, k] = px[63 - i, k] = col
    return im

def strip(view, make=None):
    make = make or frame
    out = Image.new('RGBA', (FRAME_W * 4, FRAME_H))
    for f in range(4):
        out.alpha_composite(render(make(view, f)), (FRAME_W * f, 0))
    return out

def mirror(st, frames=4):
    out = Image.new('RGBA', st.size)
    w = st.width // frames
    for f in range(frames):
        box = (w * f, 0, w * (f + 1), FRAME_H)
        out.paste(st.crop(box).transpose(Image.FLIP_LEFT_RIGHT), box[:2])
    return out

def make_gaits(who):
    """Les démarches (à vide ou chargé) et l'entraînement : make_gaits.py."""
    import make_gaits as gaits
    gaits.make(who)

def make(who, sheet=None):
    """Tous les dessins d'un personnage, au nom du jeu (villager_walk_e.png…)."""
    use(who)
    strips = {v: strip(v) for v in ('s', 'se', 'e', 'ne', 'n')}
    swings = LOOK.get('swing', LOOK['tool']) in SWING_LENGTH        # le bâton garde l'ancien geste
    attacks = {} if swings else {v: strip(v, attack_frame) for v in ('s', 'se', 'e', 'ne', 'n')}
    for st in ((strips,) if swings else (strips, attacks)):
        st['sw'] = mirror(st['se'])
        st['w'] = mirror(st['e'])
        st['nw'] = mirror(st['ne'])
    for d in strips:
        if not swings:
            attacks[d].save(OUT / f"{who}_attack_{d}.png")
    if swings:
        make_swings(who)
    render(frame('s', 0)).save(OUT / f"{who}.png")
    for kind in CARRIES:
        carry_image(kind).save(OUT / f"{who}_carry_{kind}.png")
    make_gaits(who)
    death = Image.new('RGBA', (FRAME_W * 4, FRAME_H))
    for f in range(4):
        death.alpha_composite(render(death_frame(f)), (FRAME_W * f, 0))
    death.save(OUT / f"{who}_death.png")
    portrait().save(art_paths.UI / f"portrait_{who}.png")
    if sheet:
        order = ['s', 'se', 'e', 'ne', 'n', 'nw', 'w', 'sw']
        out = Image.new('RGBA', (FRAME_W * 7, FRAME_H * 18), (246, 220, 170, 255))
        for i, d in enumerate(order):
            out.alpha_composite(strips[d], (0, FRAME_H * i))
            if not swings:
                out.alpha_composite(attacks[d], (0, FRAME_H * (8 + i)))
        out.alpha_composite(death, (0, FRAME_H * 16))
        for i, kind in enumerate(CARRIES):
            out.alpha_composite(carry_image(kind), (FRAME_W * i, FRAME_H * 17))
        out.alpha_composite(portrait(), (FRAME_W * 4, FRAME_H * 16 + 14))
        out.resize((out.width * 3, out.height * 3), Image.NEAREST).save(sheet)

def main():
    who = [a for a in sys.argv[1:] if a in LOOKS] or list(LOOKS)
    sheet = sys.argv[sys.argv.index("--sheet") + 1] if "--sheet" in sys.argv else None
    for w in who:
        if "--coups" in sys.argv:
            use(w)
            if LOOK.get('swing', LOOK['tool']) in SWING_LENGTH:
                make_swings(w)
                if LOOK['tool'] == 'bow':
                    print(w, 'départ de la flèche', shot_points())
                for t in ('dagger' if LOOK['tool'] == 'bow' else LOOK.get('swing', LOOK['tool']), 'sickle', 'berry', 'knife', 'rod'):
                    print(w, t, impact_points(t))
                print(w, 'bout de la canne', rod_tips())
            continue
        if "--wave" in sys.argv:
            make_wave(w)
            continue
        if "--charges" in sys.argv:
            make_gaits(w)
            continue
        if "--metal" in sys.argv:
            use(w)
            carry_image('metal').save(OUT / f"{w}_carry_metal.png")
            continue
        make(w, sheet.replace(".png", f"_{w}.png") if sheet else None)

if __name__ == "__main__":
    main()
