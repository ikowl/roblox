"""Définition des modèles du kit low-poly. Chaque modèle = dict slot -> triangles (N,3,3).
Origine = centre du pied (au sol), +Y vers le haut, face avant vers -Z."""
import math
import random
import numpy as np
import geom as g

# Palette (identique à LowPoly.Palette côté Luau) : RGB 0-255.
C = {
    "woodDark": (108, 72, 44), "wood": (176, 118, 68), "woodLight": (214, 160, 100),
    "leaf1": (84, 184, 70), "leaf2": (58, 156, 66), "leaf3": (122, 206, 78),
    "pine1": (38, 118, 84), "pine2": (28, 96, 72), "pine3": (56, 146, 96),
    "rock1": (126, 112, 150), "rock2": (146, 132, 170), "rock3": (108, 98, 134), "rock4": (160, 148, 182),
    "stone": (172, 162, 152), "roof": (54, 88, 168), "roofDark": (38, 62, 128),
    "warm": (255, 204, 120), "paper": (255, 168, 80), "pink": (255, 130, 190), "yellow": (255, 220, 80),
    "white": (255, 245, 250), "violet": (190, 140, 255), "crystal": (90, 200, 250), "crystal2": (160, 120, 255),
    "coral1": (255, 112, 130), "coral2": (255, 168, 70), "weed": (36, 150, 88), "pad": (70, 180, 100),
    "wall": (214, 160, 100), "foundation": (172, 162, 152), "roofRed": (176, 62, 52), "roofRedDark": (120, 40, 40),
    "dark": (96, 90, 94),
}
# tint : le slot suit la couleur de feuillage choisie (arbres roses, orange...) ; light/dark = éclaircie/assombrie.
TINT = {"canopy": 0, "canopyLight": 1, "canopyDark": -1}

MODELS = {}  # nom -> { slot: (tris, couleurRGB, matériau, tint) }
DOC = {}


def reg(name, doc, **slots):
    MODELS[name] = slots
    DOC[name] = doc


def rng_of(name, i=0):
    return np.random.default_rng(abs(hash(name)) % (2 ** 32) if False else sum(ord(c) * (k + 1) for k, c in enumerate(name)) + i)


# --- Arbres -----------------------------------------------------------------
def tree_round(variant=0):
    r = rng_of("TreeRound", variant)
    trunk = g.loft([((0, 0, 0), 1.45), ((0, 0.9, 0), 0.82), ((0, 3.0, 0), 0.6), ((0.1, 4.6, 0), 0.45)], sides=6, rng=r, jitter=0.05)
    dark = g.blob(r, 3.0, (1.15, 0.8, 1.15), 0.14, 1, (0, 5.3, 0))
    mid = g.blob(r, 2.3, (1, 0.85, 1), 0.14, 1, (2.2, 5.8, 0.9))
    mid2 = g.blob(r, 2.2, (1, 0.85, 1), 0.14, 1, (-2.0, 5.7, -1.0))
    light = g.blob(r, 2.1, (1, 0.85, 1), 0.14, 1, (0.2, 7.8, 0.2))
    return {
        "trunk": (trunk, C["woodDark"], "Wood", None),
        "canopyDark": (np.concatenate([dark, mid2]), C["leaf2"], "SmoothPlastic", "dark"),
        "canopy": (mid, C["leaf1"], "SmoothPlastic", "base"),
        "canopyLight": (light, C["leaf3"], "SmoothPlastic", "light"),
    }


def tree_pine():
    r = rng_of("TreePine")
    trunk = g.loft([((0, 0, 0), 0.9), ((0, 2.6, 0), 0.5)], sides=6)
    tiers = []
    spec = [(2.2, 4.0, 3.6, C["pine1"]), (4.0, 3.4, 2.9, C["pine2"]), (5.9, 2.8, 2.2, C["pine3"])]
    out = {"trunk": (trunk, C["woodDark"], "Wood", None)}
    for i, (y, h, rad, col) in enumerate(spec):
        t = g.loft([((0, y, 0), rad), ((0, y + h * 0.45, 0), rad * 0.62), ((0, y + h, 0), 0.0)], sides=7, rng=r, jitter=0.07, twist=0.4)
        out[f"tier{i + 1}"] = (t, col, "SmoothPlastic", None)
    return out


def tree_palm():
    r = rng_of("TreePalm")
    pts = []
    n = 6
    for i in range(n + 1):
        u = i / n
        pts.append(((1.4 * u * u * 1.6, 9 * u, 0), 0.62 - 0.22 * u))
    trunk = g.loft([(p, rad) for p, rad in pts], sides=6, rng=r, jitter=0.04)
    top = np.array(pts[-1][0])
    blades_a, blades_b = [], []
    for i in range(7):
        yaw = i * 2 * math.pi / 7 + r.uniform(-0.15, 0.15)
        b = g.strip_blade(5.6 + r.uniform(-0.4, 0.5), 2.5, 2.8 + r.uniform(-0.4, 0.6), 4, top + np.array([0, 0.2, 0]), yaw)
        (blades_a if i % 2 == 0 else blades_b).append(b)
    crown = g.blob(r, 0.9, (1, 0.8, 1), 0.1, 0, tuple(top + np.array([0, 0.3, 0])))
    coco = np.concatenate([g.blob(r, 0.38, (1, 1, 1), 0.05, 0, tuple(top + np.array([0.5, -0.25, 0.3]))),
                           g.blob(r, 0.38, (1, 1, 1), 0.05, 0, tuple(top + np.array([-0.4, -0.3, 0.4])))])
    return {
        "trunk": (trunk, C["woodLight"], "Wood", None),
        "fronds": (np.concatenate(blades_a), C["leaf3"], "SmoothPlastic", "light"),
        "fronds2": (np.concatenate(blades_b), C["leaf1"], "SmoothPlastic", "base"),
        "crown": (np.concatenate([crown, coco]), C["leaf2"], "SmoothPlastic", "dark"),
    }


# --- Rochers, buissons, fleurs -------------------------------------------------
def rock(variant):
    r = rng_of("Rock", variant)
    sc = [(1.35, 0.95, 1.15), (1.1, 1.25, 1.0), (1.5, 0.7, 1.3)][variant]
    main = g.blob(r, 1.0, sc, 0.2, 1, (0, 0.45, 0), flat_bottom=0.0)
    side = g.blob(r, 0.6, (1, 0.8, 1), 0.2, 0, (0.95, 0.25, 0.4), flat_bottom=0.0)
    small = g.blob(r, 0.45, (1, 0.8, 1), 0.2, 0, (-0.85, 0.2, -0.5), flat_bottom=0.0)
    top = g.blob(r, 0.55, (1.1, 0.7, 1.1), 0.18, 0, (-0.1, 1.1 * sc[1] * 0.75, 0.0))
    return {
        "rock": (np.concatenate([main, small]), C["rock1"], "Rock", None),
        "rockSide": (side, C["rock3"], "Rock", None),
        "rockTop": (top, C["rock4"], "Rock", None),
    }


def bush():
    r = rng_of("Bush")
    a = g.blob(r, 1.1, (1.2, 0.85, 1.2), 0.16, 1, (0, 0.8, 0), flat_bottom=0.0)
    b = g.blob(r, 0.8, (1, 0.8, 1), 0.16, 0, (0.9, 0.6, 0.5), flat_bottom=0.0)
    flowers = np.concatenate([g.blob(r, 0.22, (1, 1, 1), 0.1, 0, (0.2, 1.65, 0.25)),
                              g.blob(r, 0.2, (1, 1, 1), 0.1, 0, (-0.5, 1.35, -0.3)),
                              g.blob(r, 0.2, (1, 1, 1), 0.1, 0, (1.0, 1.15, 0.6))])
    return {
        "leaves": (a, C["leaf1"], "SmoothPlastic", "base"),
        "leaves2": (b, C["leaf2"], "SmoothPlastic", "dark"),
        "flowers": (flowers, C["pink"], "SmoothPlastic", None),
    }


def flowers():
    r = rng_of("Flowers")
    stems, heads_a, heads_b = [], [], []
    for i in range(5):
        x, z = r.uniform(-1, 1), r.uniform(-1, 1)
        h = r.uniform(0.7, 1.2)
        stems.append(g.loft([((x, 0, z), 0.07), ((x, h, z), 0.05)], sides=3))
        head = g.blob(r, 0.26, (1, 0.6, 1), 0.12, 0, (x, h + 0.1, z))
        (heads_a if i % 2 else heads_b).append(head)
    return {
        "stems": (np.concatenate(stems), C["leaf2"], "SmoothPlastic", None),
        "headsA": (np.concatenate(heads_a), C["pink"], "SmoothPlastic", None),
        "headsB": (np.concatenate(heads_b), C["yellow"], "SmoothPlastic", None),
    }


# --- Lanterne, cristal, corail, algue, nénuphar --------------------------------
def lantern():
    post = g.loft([((0, 0, 0), 0.28), ((0, 4.2, 0), 0.2)], sides=5)
    arm = g.box((0.6, 4.1, 0), (1.4, 0.18, 0.18))
    cap = g.loft([((0.95, 3.35, 0), 0.5), ((0.95, 3.7, 0), 0.0)], sides=6)
    paper = g.loft([((1.2, 2.5, 0), 0.0), ((1.2, 2.7, 0), 0.5), ((1.2, 3.25, 0), 0.5), ((1.2, 3.35, 0), 0.0)], sides=6)
    paper = g.translate(paper, (-0.25, 0, 0))
    cap = g.translate(cap, (-0.25, 0, 0))
    return {
        "post": (np.concatenate([post, arm]), C["woodDark"], "Wood", None),
        "cap": (cap, C["roofDark"], "SmoothPlastic", None),
        "paper": (paper, C["paper"], "Neon", None),
    }


def crystal():
    r = rng_of("Crystal")
    shards, small = [], []
    for i in range(5):
        a = i * 2 * math.pi / 5 + r.uniform(-0.3, 0.3)
        d = r.uniform(0.5, 1.2) if i else 0.0
        h = r.uniform(2.2, 3.4) if i else 4.2
        rad = r.uniform(0.45, 0.7)
        cx, cz = math.cos(a) * d, math.sin(a) * d
        tilt = g.rot_z(r.uniform(-0.25, 0.25)) @ g.rot_x(r.uniform(-0.25, 0.25))
        body = g.loft([((0, 0, 0), rad), ((0, h * 0.75, 0), rad * 0.9), ((0, h, 0), 0.0)], sides=5, twist=0.2)
        body = g.translate(g.rotate(body, tilt), (cx, 0, cz))
        (shards if i % 2 == 0 else small).append(body)
    return {
        "crystal": (np.concatenate(shards), C["crystal"], "Neon", None),
        "crystal2": (np.concatenate(small), C["crystal2"], "Neon", None),
    }


def coral(variant):
    r = rng_of("Coral", variant)
    arms = []
    n = 5 if variant == 0 else 4
    for i in range(n):
        a = i * 2 * math.pi / n + r.uniform(-0.3, 0.3)
        lean = r.uniform(0.2, 0.55)
        h = r.uniform(1.6, 2.6)
        pts = [((math.cos(a) * lean * u * h * 0.8, h * u, math.sin(a) * lean * u * h * 0.8), 0.34 * (1 - 0.65 * u)) for u in (0, 0.5, 1)]
        arms.append(g.loft(pts, sides=5))
        tip = pts[-1][0]
        arms.append(g.blob(r, 0.3, (1, 1, 1), 0.1, 0, tip))
    base = g.blob(r, 0.7, (1.3, 0.4, 1.3), 0.1, 0, (0, 0.1, 0))
    col = C["coral1"] if variant == 0 else C["coral2"]
    return {"coral": (np.concatenate(arms), col, "SmoothPlastic", None), "base": (base, C["rock1"], "Rock", None)}


def seaweed():
    r = rng_of("Seaweed")
    out = []
    for i in range(4):
        x, z = r.uniform(-0.6, 0.6), r.uniform(-0.6, 0.6)
        h = r.uniform(3.2, 5.0)
        pts = []
        for k in range(5):
            u = k / 4
            pts.append(((x + math.sin(u * 4 + i) * 0.35 * u, h * u, z + math.cos(u * 3 + i) * 0.3 * u), 0.26 * (1 - 0.75 * u), (1.6, 0.5)))
        out.append(g.loft(pts, sides=4))
    return {"weed": (np.concatenate(out), C["weed"], "SmoothPlastic", None)}


def lily_pad():
    r = rng_of("LilyPad")
    n = 9
    c = np.array([0, 0.1, 0.0])
    ring = [np.array([math.cos(2 * math.pi * k / n) * 1.0, 0.1, math.sin(2 * math.pi * k / n) * 1.0]) for k in range(n)]
    tris = []
    for k in range(1, n - 1):  # encoche : on saute un secteur
        tris.append([c, ring[k + 1], ring[k]])
    tris = np.array(tris)
    flower = g.loft([((0.2, 0.1, 0.1), 0.0), ((0.2, 0.25, 0.1), 0.35), ((0.2, 0.55, 0.1), 0.12)], sides=6)
    return {"pad": (tris, C["pad"], "SmoothPlastic", None), "flower": (flower, C["pink"], "SmoothPlastic", None)}


# --- Bâtiments -----------------------------------------------------------------
def planks(w, d, y0, h, rows, protrude=0.12, front_gap=None):
    """Bandes horizontales en relief sur les quatre murs (effet planches empilées)."""
    out = []
    ph = h / rows
    for i in range(rows):
        y = y0 + ph * (i + 0.5)
        out.append(g.box((0, y, d / 2 + protrude / 2 - 0.02), (w + 0.2, ph * 0.78, protrude)))
        out.append(g.box((0, y, -d / 2 - protrude / 2 + 0.02), (w + 0.2, ph * 0.78, protrude)))
        out.append(g.box((w / 2 + protrude / 2 - 0.02, y, 0), (protrude, ph * 0.78, d + 0.2)))
        out.append(g.box((-w / 2 - protrude / 2 + 0.02, y, 0), (protrude, ph * 0.78, d + 0.2)))
    return np.concatenate(out)


def shingles(w, d, y0, rise, rows, ox, oz, color_a):
    """Rangées de bardeaux : fines dalles en escalier sur les deux pentes d'un toit à faîte le long de X."""
    out = []
    half = d / 2 + oz
    slope = math.atan2(rise, half)
    for side in (-1, 1):
        for i in range(rows):
            u = (i + 0.5) / rows
            zc = side * half * (1 - u)
            yc = y0 + rise * u + 0.12
            length = math.hypot(half, rise) / rows * 1.25
            rot = g.rot_x(slope) if side > 0 else g.rot_x(-slope)
            out.append(g.box((0, yc, zc), (w + 2 * ox + 0.4, 0.22, length), rot))
    return np.concatenate(out)


def cabin():
    """Cabane en bois de l'île du tutoriel : 12 x 9, toit bleu. Porte vers -Z."""
    w, d, h = 12.0, 9.0, 5.2
    y0 = 1.0
    found = g.box((0, 0.5, 0), (w + 0.8, 1.0, d + 0.8))
    walls = g.box((0, y0 + h / 2, 0), (w, h, d))
    pl = planks(w, d, y0 + 0.2, h - 0.4, 6)
    beams = np.concatenate([g.box((sx * w / 2, y0 + h / 2, sz * d / 2), (0.8, h + 0.2, 0.8)) for sx in (-1, 1) for sz in (-1, 1)])
    roof = g.prism_roof(w, d, 3.8, y0 + h, 1.1, 1.2)
    sh = shingles(w, d, y0 + h, 3.8, 5, 1.1, 1.2, None)
    ridge = g.box((0, y0 + h + 3.9, 0), (w + 2.5, 0.4, 0.8))
    chim = g.box((3.6, y0 + h + 3.0, 1.6), (1.8, 6.0, 1.8))
    chim_cap = g.box((3.6, y0 + h + 6.1, 1.6), (2.3, 0.4, 2.3))
    door = g.box((0, y0 + 1.75, -d / 2 - 0.1), (2.0, 3.5, 0.3))
    porch = g.box((0, 0.8, -d / 2 - 1.8), (6, 0.4, 3.2))
    step = g.box((0, 0.4, -d / 2 - 3.7), (2.6, 0.8, 1.0))
    posts = np.concatenate([g.box((x, 3.0, -d / 2 - 3.2), (0.4, 4.4, 0.4)) for x in (-2.7, 2.7)])
    porch_roof = g.prism_roof(6.8, 3.6, 1.3, 5.2, 0, 0)
    porch_roof = g.translate(g.rotate(porch_roof, g.rot_y(0)), (0, 0, -d / 2 - 1.8))
    frames = np.concatenate([g.box((x, y0 + 2.9, -d / 2 - 0.15), (2.4, 2.4, 0.2)) for x in (-3.8, 3.8)])
    glass = np.concatenate([g.box((x, y0 + 2.9, -d / 2 - 0.3), (1.9, 1.9, 0.12)) for x in (-3.8, 3.8)])
    return {
        "foundation": (found, C["stone"], "Cobblestone", None),
        "walls": (walls, C["wood"], "WoodPlanks", None),
        "planks": (pl, C["woodLight"], "WoodPlanks", None),
        "beams": (beams, C["woodDark"], "Wood", None),
        "roof": (np.concatenate([roof, porch_roof]), C["roof"], "SmoothPlastic", None),
        "shingles": (sh, C["roofDark"], "SmoothPlastic", None),
        "ridge": (ridge, C["roofDark"], "SmoothPlastic", None),
        "chimney": (chim, C["stone"], "Cobblestone", None),
        "chimneyCap": (chim_cap, C["dark"], "SmoothPlastic", None),
        "door": (np.concatenate([door, posts, step]), C["woodDark"], "WoodPlanks", None),
        "porch": (porch, C["woodLight"], "WoodPlanks", None),
        "frames": (frames, C["woodDark"], "Wood", None),
        "glass": (glass, C["warm"], "Neon", None),
    }


def restaurant_shell():
    """Coque visuelle du restaurant de terrain : 24 x 18, toit sombre, rideau d'entrée de couleur `accent` (slot teinté).
    La terrasse, la porte logique, l'enseigne, la table et la lumière restent faites en code (gameplay)."""
    w, d, h = 24.0, 18.0, 6.2
    y0 = 0.8
    found = g.box((0, 0.4, 0), (w + 1, 0.8, d + 1))
    walls = g.box((0, y0 + h / 2, 0), (w, h, d))
    pl = planks(w, d, y0 + 0.25, h - 0.5, 7)
    beams = np.concatenate([g.box((sx * w / 2, y0 + h / 2, sz * d / 2), (0.9, h + 0.2, 0.9)) for sx in (-1, 1) for sz in (-1, 1)]
                           + [g.box((x, y0 + h - 0.3, -d / 2 - 0.1), (0.7, 0.7, 0.2)) for x in (-8, -4, 4, 8)])
    rise = 4.5
    roof = g.prism_roof(w, d, rise, y0 + h, 1.5, 1.6)
    sh = shingles(w, d, y0 + h, rise, 6, 1.5, 1.6, None)
    ridge = g.box((0, y0 + h + rise + 0.1, 0), (w + 3.4, 0.45, 0.9))
    chim = g.box((w / 4, y0 + h + 3.2, d / 4), (1.8, 4.5, 1.8))
    chim_cap = g.box((w / 4, y0 + h + 5.6, d / 4), (2.3, 0.4, 2.3))
    doorframe = g.box((0, y0 + 2.1, -d / 2 - 0.05), (3.4, 4.2, 0.2))
    door = g.box((0, y0 + 1.8, -d / 2 - 0.2), (2.4, 3.6, 0.2))
    noren = g.box((0, y0 + 3.5, -d / 2 - 0.4), (3.0, 1.3, 0.12))
    wf = np.concatenate([g.box((x, y0 + 3.2, -d / 2 - 0.1), (3.6, 2.8, 0.1)) for x in (-7, 7)])
    wg = np.concatenate([g.box((x, y0 + 3.2, -d / 2 - 0.2), (3.0, 2.2, 0.1)) for x in (-7, 7)]
                        + [g.box((s * (w / 2 + 0.1), y0 + 3.2, 0), (0.12, 2.2, 3.0)) for s in (-1, 1)])
    posts = np.concatenate([g.box((x, 0.5 + 2.1, -d / 2 - 3.4), (0.4, 4.2, 0.4)) for x in (-5.5, 5.5)])
    porch_roof = g.translate(g.prism_roof(13, 4.6, 1.3, 4.4, 0, 0), (0, 0, -d / 2 - 2.2))
    planter = np.concatenate([g.box((x, 0.5, -d / 2 - 0.9), (4.6, 0.8, 1.1)) for x in (-7.5, 7.5)])
    shrub = np.concatenate([g.blob(np.random.default_rng(i), 0.9, (1.4, 0.7, 0.8), 0.15, 0, (x, 1.2, -d / 2 - 0.9)) for i, x in enumerate((-8.5, -6.5, 6.5, 8.5))])
    return {
        "foundation": (found, C["stone"], "Cobblestone", None),
        "walls": (walls, C["wall"], "WoodPlanks", None),
        "planks": (pl, C["wood"], "WoodPlanks", None),
        "beams": (beams, C["woodDark"], "Wood", None),
        "roof": (np.concatenate([roof, porch_roof]), C["roofRedDark"], "SmoothPlastic", None),
        "shingles": (sh, C["roofRed"], "SmoothPlastic", None),
        "ridge": (ridge, C["roofRedDark"], "SmoothPlastic", None),
        "chimney": (chim, C["stone"], "Cobblestone", None),
        "chimneyCap": (chim_cap, C["dark"], "SmoothPlastic", None),
        "door": (np.concatenate([doorframe, posts, planter]), C["woodDark"], "Wood", None),
        "doorLeaf": (door, C["wood"], "WoodPlanks", None),
        "noren": (noren, C["roof"], "Fabric", "base"),
        "windowFrames": (wf, C["woodDark"], "Wood", None),
        "windowGlass": (wg, C["warm"], "Neon", None),
        "shrubs": (shrub, C["leaf1"], "SmoothPlastic", None),
    }


def build_all():
    MODELS.clear()
    reg("TreeRound", "Feuillu : tronc, 4 touffes de feuillage (teinte au choix)", **tree_round())
    reg("TreePine", "Sapin en trois étages", **tree_pine())
    reg("TreePalm", "Palmier penché, 7 palmes, cocos", **tree_palm())
    for i in range(3):
        reg(f"Rock{i + 1}", "Rocher facetté", **rock(i))
    reg("Bush", "Buisson fleuri", **bush())
    reg("Flowers", "Touffe de fleurs", **flowers())
    reg("Lantern", "Lampadaire japonais à papier chaud", **lantern())
    reg("Crystal", "Amas de cristaux lumineux", **crystal())
    reg("Coral1", "Corail branchu rose", **coral(0))
    reg("Coral2", "Corail branchu orange", **coral(1))
    reg("Seaweed", "Algues ondulées", **seaweed())
    reg("LilyPad", "Nénuphar et sa fleur", **lily_pad())
    reg("Cabin", "Cabane en bois de l'île du tutoriel", **cabin())
    reg("RestaurantShell", "Coque du restaurant de terrain (24 x 18)", **restaurant_shell())
    return MODELS
