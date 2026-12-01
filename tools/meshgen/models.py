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
    "rope": (196, 160, 98), "metal": (70, 66, 78), "glow": (255, 196, 90), "moss": (110, 170, 60), "rockGrey": (150, 156, 170),
    "rockGreyD": (120, 126, 142), "plaster": (238, 224, 196), "timber": (206, 94, 44), "tile": (120, 92, 80), "tileD": (84, 62, 56),
    "crate": (170, 112, 66), "barrel": (140, 90, 52), "net": (196, 176, 130), "flag1": (255, 110, 150), "flag2": (255, 190, 70),
    "flag3": (90, 190, 220), "stoneD": (132, 124, 120), "petalRed": (236, 60, 80), "petalOrange": (255, 150, 40),
    "lant1": (190, 90, 255), "lant2": (60, 170, 255), "lant3": (255, 210, 60), "lant4": (90, 220, 110), "lant5": (255, 90, 70),
    "coral3": (70, 170, 255), "coral4": (255, 120, 190), "buoy": (255, 80, 70), "ring": (250, 250, 250),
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


# --- Arbres ---------------------------------------------------------------
def clouds(r, centers, radius, color_slots, jitter=0.1):
    """Touffes de feuillage rondes et irrégulières (effet nuage) : centers = [(x,y,z,rayon,slot)]"""
    out = {}
    for (x, y, z, rad, slot) in centers:
        out.setdefault(slot, []).append(g.blob(r, rad, (1.1, 0.82, 1.1), jitter, 1, (x, y, z)))
    return {k: np.concatenate(v) for k, v in out.items()}


def tree_round(variant=0):
    r = rng_of("TreeRound", variant)
    # tronc évasé qui se divise en deux branches
    trunk = g.loft([((0, 0, 0), 1.6), ((0, 0.8, 0), 0.95), ((0, 2.6, 0), 0.7), ((0.1, 3.6, 0), 0.6)], sides=6, rng=r, jitter=0.05)
    b1 = g.loft([((0.1, 3.4, 0), 0.5), ((1.2, 4.9, 0.3), 0.32), ((1.9, 5.8, 0.4), 0.2)], sides=5)
    b2 = g.loft([((0.1, 3.4, 0), 0.5), ((-1.1, 4.7, -0.5), 0.3), ((-1.8, 5.5, -0.6), 0.2)], sides=5)
    cl = [
        (0.0, 5.0, 0.0, 2.5, "dark"), (2.4, 5.2, 0.8, 1.9, "dark"), (-2.4, 5.0, -0.7, 1.9, "dark"), (0.3, 5.0, -2.2, 1.7, "dark"),
        (0.2, 6.6, 0.4, 2.3, "base"), (2.0, 7.0, -0.4, 1.7, "base"), (-1.9, 6.7, 0.5, 1.7, "base"), (-0.2, 5.8, 2.1, 1.6, "base"),
        (0.0, 8.3, 0.0, 1.8, "light"), (1.4, 7.9, 0.9, 1.3, "light"), (-1.3, 8.0, -0.7, 1.3, "light"),
    ]
    cs = clouds(r, cl, 1, None, 0.09)
    return {
        "trunk": (np.concatenate([trunk, b1, b2]), C["woodDark"], "Wood", None),
        "canopyDark": (cs["dark"], C["leaf2"], "SmoothPlastic", "dark"),
        "canopy": (cs["base"], C["leaf1"], "SmoothPlastic", "base"),
        "canopyLight": (cs["light"], C["leaf3"], "SmoothPlastic", "light"),
    }


def tree_pine():
    r = rng_of("TreePine")
    trunk = g.loft([((0, 0, 0), 1.0), ((0, 3.0, 0), 0.5)], sides=6)
    out = {"trunk": (trunk, C["woodDark"], "Wood", None)}
    groups = {"tierA": [], "tierB": [], "tierC": []}
    spec = [(1.6, 3.2, 3.9, "tierA"), (3.2, 3.0, 3.3, "tierB"), (4.8, 2.8, 2.7, "tierC"), (6.4, 2.6, 2.1, "tierB"), (7.9, 2.4, 1.5, "tierA")]
    for i, (y, h, rad, key) in enumerate(spec):
        n = 8
        # anneau bas en dents de scie (feuilles qui retombent)
        ring_pts = []
        low = []
        for k in range(n):
            a = 2 * math.pi * k / n + 0.3 * i
            low.append((a, rad * (1.0 if k % 2 == 0 else 0.78), -0.45 if k % 2 == 0 else 0.0))
        tip = np.array([0, y + h, 0.0])
        mid = [np.array([math.cos(a) * rr * 0.55, y + h * 0.55, math.sin(a) * rr * 0.55]) for a, rr, _ in low]
        base = [np.array([math.cos(a) * rr, y + dy, math.sin(a) * rr]) for a, rr, dy in low]
        tris = []
        for k in range(n):
            k2 = (k + 1) % n
            tris += [[base[k], mid[k], base[k2]], [base[k2], mid[k], mid[k2]], [mid[k], tip, mid[k2]]]
            tris.append([np.array([0, y, 0.0]), base[k2], base[k]])
        groups[key].append(g.orient_out(np.array(tris), np.array([0, y + h * 0.3, 0.0])))
    cols = {"tierA": C["pine1"], "tierB": C["pine2"], "tierC": C["pine3"]}
    for k, v in groups.items():
        out[k] = (np.concatenate(v), cols[k], "SmoothPlastic", None)
    return out


def tree_palm():
    r = rng_of("TreePalm")
    pts = []
    n = 7
    for i in range(n + 1):
        u = i / n
        pts.append(((2.3 * u * u, 9.5 * u, 0), 0.7 - 0.28 * u))
    trunk = g.loft([(p, rad) for p, rad in pts], sides=6, rng=r, jitter=0.04)
    rings = np.concatenate([g.loft([((p[0], p[1], 0), rad * 1.13), ((p[0], p[1] + 0.22, 0), rad * 1.13)], sides=6) for p, rad in pts[1:-1]])
    top = np.array(pts[-1][0])
    a_, b_ = [], []
    for i in range(9):
        yaw = i * 2 * math.pi / 9 + r.uniform(-0.12, 0.12)
        bl = g.strip_blade(5.8 + r.uniform(-0.4, 0.5), 2.7, 2.6 + r.uniform(-0.4, 0.7), 5, top + np.array([0, 0.25, 0]), yaw)
        (a_ if i % 2 == 0 else b_).append(bl)
    crown = g.blob(r, 0.95, (1, 0.8, 1), 0.1, 0, tuple(top + np.array([0, 0.3, 0])))
    coco = np.concatenate([g.blob(r, 0.4, (1, 1, 1), 0.05, 0, tuple(top + np.array([0.55, -0.3, 0.3]))),
                           g.blob(r, 0.4, (1, 1, 1), 0.05, 0, tuple(top + np.array([-0.4, -0.35, 0.45]))),
                           g.blob(r, 0.4, (1, 1, 1), 0.05, 0, tuple(top + np.array([0.0, -0.4, -0.55])))])
    return {
        "trunk": (trunk, C["woodLight"], "Wood", None),
        "trunkRings": (rings, C["wood"], "Wood", None),
        "fronds": (np.concatenate(a_), C["leaf3"], "SmoothPlastic", "light"),
        "fronds2": (np.concatenate(b_), C["leaf1"], "SmoothPlastic", "base"),
        "crown": (crown, C["leaf2"], "SmoothPlastic", "dark"),
        "coconuts": (coco, C["woodDark"], "SmoothPlastic", None),
    }


# --- Rochers, buissons, fleurs ------------------------------------------------
def boulder(r, center, size, sq=(1, 1, 1)):
    # 20 facettes franches (icosaèdre déformé) posé sur le sol
    cx, cy, cz = center
    return g.blob(r, size, sq, 0.22, 0, (cx, cy + size * 0.55 * sq[1], cz), flat_bottom=cy)


def rock(variant):
    r = rng_of("Rock", variant)
    if variant == 0:
        big = [boulder(r, (0, 0, 0), 1.25, (1.0, 1.2, 0.9)), boulder(r, (1.7, 0, 0.4), 0.8, (1, 0.9, 1)), boulder(r, (-1.3, 0, 0.9), 0.65, (1, 0.8, 1))]
        small = [boulder(r, (0.6, 0, -1.6), 0.55), boulder(r, (-0.2, 0, 1.9), 0.4), boulder(r, (2.4, 0, -0.9), 0.35)]
        moss = np.zeros((0, 3, 3))
    elif variant == 1:
        big = [boulder(r, (0, 0, 0), 1.6, (1.25, 0.75, 1.1))]
        small = [boulder(r, (1.9, 0, 0.8), 0.45)]
        moss = np.zeros((0, 3, 3))
    else:
        big = [boulder(r, (0, 0, 0), 1.6, (1.0, 1.15, 1.0)), boulder(r, (1.9, 0, 0.5), 1.0, (1, 0.9, 1)), boulder(r, (-1.6, 0, 0.6), 0.9)]
        small = [boulder(r, (0.3, 0, -1.9), 0.5)]
        moss = np.concatenate([g.blob(r, 0.95, (1.2, 0.3, 1.2), 0.18, 0, (0.0, 2.3, 0.0)), g.blob(r, 0.6, (1.2, 0.3, 1.2), 0.18, 0, (1.9, 1.5, 0.5))])
    out = {
        "rock": (np.concatenate(big), C["rockGrey"], "Rock", None),
        "rockSmall": (np.concatenate(small), C["rockGreyD"], "Rock", None),
    }
    if len(moss):
        out["moss"] = (moss, C["moss"], "Grass", None)
    return out


def bush():
    r = rng_of("Bush")
    cs = {"a": [], "b": []}
    for (x, y, z, rad, k) in [(0, 0.9, 0, 1.2, "a"), (1.5, 0.75, 0.3, 0.95, "b"), (-1.4, 0.7, 0.4, 0.9, "b"), (0.3, 0.7, 1.3, 0.8, "a"), (0.2, 1.5, -0.2, 0.85, "a")]:
        cs[k].append(g.blob(r, rad, (1.15, 0.85, 1.15), 0.14, 1, (x, y, z), flat_bottom=0.0))
    return {
        "leaves": (np.concatenate(cs["a"]), C["leaf1"], "SmoothPlastic", "base"),
        "leaves2": (np.concatenate(cs["b"]), C["leaf2"], "SmoothPlastic", "dark"),
    }


def hibiscus(r, cx, cz, h, rad):
    petals = []
    for k in range(5):
        a = k * 2 * math.pi / 5
        p = g.blob(r, rad * 0.55, (1.0, 0.25, 0.7), 0.08, 0, (cx + math.cos(a) * rad * 0.5, h, cz + math.sin(a) * rad * 0.5))
        petals.append(g.rotate(p, g.rot_y(-a), (cx, h, cz)))
    center = g.loft([((cx, h, cz), 0.08), ((cx, h + 0.5, cz), 0.06)], sides=4)
    return np.concatenate(petals), center


def flowers():
    r = rng_of("Flowers")
    leaves = []
    for k in range(7):
        a = k * 2 * math.pi / 7
        leaves.append(g.strip_blade(1.3, 0.9, 0.2, 2, (0, 0.2, 0), a))
    pa, ce = [], []
    for (x, z, h, rad) in [(0, 0, 1.0, 0.85), (0.9, 0.4, 0.75, 0.65), (-0.8, 0.5, 0.65, 0.6), (0.2, -0.9, 0.7, 0.6)]:
        p, c = hibiscus(r, x, z, h, rad)
        pa.append(p)
        ce.append(c)
    stems = np.concatenate([g.loft([((x, 0.1, z), 0.06), ((x, h, z), 0.05)], sides=3) for (x, z, h) in [(0, 0, 1.0), (0.9, 0.4, 0.75), (-0.8, 0.5, 0.65), (0.2, -0.9, 0.7)]])
    return {
        "leaves": (np.concatenate(leaves + [stems]), C["leaf2"], "SmoothPlastic", None),
        "petals": (np.concatenate(pa), C["petalRed"], "SmoothPlastic", None),
        "centers": (np.concatenate(ce), C["yellow"], "SmoothPlastic", None),
    }


# --- Lampadaire, guirlande, cristaux, coraux -----------------------------------
def lantern_box(cx, cy, cz, s):
    cap = g.loft([((cx, cy + s * 1.0, cz), s * 0.75), ((cx, cy + s * 1.35, cz), 0.0)], sides=4, twist=0.8)
    base = g.box((cx, cy - s * 0.1, cz), (s * 1.1, s * 0.2, s * 1.1))
    pillars = np.concatenate([g.box((cx + dx * s * 0.45, cy + s * 0.45, cz + dz * s * 0.45), (s * 0.12, s * 1.0, s * 0.12)) for dx in (-1, 1) for dz in (-1, 1)])
    top = g.box((cx, cy + s * 0.98, cz), (s * 1.1, s * 0.12, s * 1.1))
    glow = g.box((cx, cy + s * 0.45, cz), (s * 0.7, s * 0.8, s * 0.7))
    ring = g.loft([((cx, cy + s * 1.35, cz), s * 0.22), ((cx, cy + s * 1.5, cz), s * 0.22)], sides=5)
    return np.concatenate([base, pillars, top, ring]), cap, glow


def lantern():
    r = rng_of("Lantern")
    post = g.loft([((0, 0, 0), 0.5), ((0.05, 2.5, 0), 0.38), ((0.0, 5.0, 0), 0.34), ((0.1, 6.0, 0), 0.34)], sides=5, rng=r, jitter=0.06)
    arm = g.loft([((0.0, 5.3, 0), 0.26), ((1.1, 5.9, 0), 0.24), ((2.1, 6.0, 0), 0.22)], sides=5)
    brace = g.loft([((0.0, 4.2, 0), 0.2), ((1.1, 5.4, 0), 0.18)], sides=4)
    rope = np.concatenate([g.loft([((1.9, 5.85 + 0.12 * i, 0), 0.3), ((1.9, 5.95 + 0.12 * i, 0), 0.3)], sides=6) for i in range(2)])
    frame, cap, glow = lantern_box(2.1, 4.55, 0, 1.1)
    return {
        "post": (np.concatenate([post, arm, brace]), C["woodDark"], "Wood", None),
        "rope": (rope, C["rope"], "Fabric", None),
        "metal": (np.concatenate([frame, cap]), C["metal"], "Metal", None),
        "glow": (glow, C["glow"], "Neon", None),
    }


def paper_lanterns():
    r = rng_of("PaperLanterns")
    poles = np.concatenate([g.loft([((x, 0, 0), 0.32), ((x, 5.2, 0), 0.26)], sides=5, rng=r, jitter=0.05) for x in (-4.5, 4.5)])
    # corde en festons
    rope = []
    pts = []
    n = 16
    for i in range(n + 1):
        u = i / n
        pts.append(((-4.5 + 9 * u, 5.0 - 1.1 * math.sin(math.pi * u), 0), 0.07))
    rope = g.loft(pts, sides=3)
    out = {"poles": (poles, C["woodDark"], "Wood", None), "rope": (rope, C["rope"], "Fabric", None)}
    cols = ["lant1", "lant2", "lant3", "lant4", "lant5"]
    for i, ck in enumerate(cols):
        u = (i + 1) / 6
        x = -4.5 + 9 * u
        y = 5.0 - 1.1 * math.sin(math.pi * u) - 0.9
        body = g.blob(r, 0.62, (1, 1.15, 1), 0.04, 1, (x, y, 0))
        out[f"lamp{i + 1}"] = (body, C[ck], "Neon", None)
    return out


def crystal_cluster(name, main, second, seed, count=5):
    r = rng_of(name, seed)
    shards, small = [], []
    for i in range(count):
        a = i * 2 * math.pi / count + r.uniform(-0.3, 0.3)
        d = r.uniform(0.6, 1.4) if i else 0.0
        h = r.uniform(2.0, 3.4) if i else 4.4
        rad = r.uniform(0.5, 0.75) if i else 0.85
        cx, cz = math.cos(a) * d, math.sin(a) * d
        tilt = g.rot_z(r.uniform(-0.3, 0.3)) @ g.rot_x(r.uniform(-0.3, 0.3))
        body = g.loft([((0, 0.2, 0), rad), ((0, h * 0.72, 0), rad * 0.95), ((0, h, 0), 0.0)], sides=6, twist=0.15)
        body = g.translate(g.rotate(body, tilt), (cx, 0.2, cz))
        (shards if i % 2 == 0 else small).append(body)
    base = np.concatenate([g.blob(r, 1.3, (1.3, 0.45, 1.2), 0.18, 0, (0, 0.2, 0), flat_bottom=0.0), g.blob(r, 0.55, (1, 0.7, 1), 0.2, 0, (1.7, 0.2, 0.5), flat_bottom=0.0)])
    return {
        "crystal": (np.concatenate(shards), main, "Neon", None),
        "crystal2": (np.concatenate(small), second, "Neon", None),
        "base": (base, C["rockGreyD"], "Rock", None),
    }


def crystal():
    return crystal_cluster("Crystal", C["crystal"], C["crystal2"], 0)


def coral(variant):
    r = rng_of("Coral", variant)
    tubes, brain, branch = [], [], []
    base = g.blob(r, 1.1, (1.5, 0.3, 1.3), 0.1, 0, (0, 0.1, 0), flat_bottom=0.0)
    # tubes creux (anneau en haut)
    for i in range(5):
        a = i * 2 * math.pi / 5 + variant
        x, z = math.cos(a) * 0.55 * (i > 0), math.sin(a) * 0.55 * (i > 0)
        h = r.uniform(1.3, 2.6)
        rad = r.uniform(0.28, 0.4)
        t = g.loft([((x, 0.1, z), rad), ((x, h, z), rad * 0.9)], sides=7, cap_top=False)
        rim = g.loft([((x, h, z), rad * 0.9), ((x, h - 0.05, z), rad * 0.4)], sides=7, cap_top=True, cap_bottom=False)
        tubes += [t, rim]
    for (x, z, rad) in [(1.6, 0.4, 0.8), (1.0, -0.9, 0.55)]:
        brain.append(g.blob(r, rad, (1, 0.7, 1), 0.07, 1, (x * (1 if variant == 0 else -1), 0.45, z), flat_bottom=0.0))
    for i in range(4):
        a = i * 2 * math.pi / 4 + variant * 0.8
        lean = r.uniform(0.4, 0.7)
        h = r.uniform(1.8, 2.8)
        pts = [((-1.2 + math.cos(a) * lean * u * 1.2, h * u, -1.0 + math.sin(a) * lean * u * 1.2), 0.2 * (1 - 0.7 * u)) for u in (0, 0.5, 1)]
        branch.append(g.loft(pts, sides=4))
    c1, c2, c3 = (C["coral4"], C["coral3"], C["coral2"]) if variant == 0 else (C["coral2"], C["coral4"], C["coral3"])
    return {
        "tubes": (np.concatenate(tubes), c1, "SmoothPlastic", None),
        "brain": (np.concatenate(brain), c2, "SmoothPlastic", None),
        "branch": (np.concatenate(branch), c3, "SmoothPlastic", None),
        "base": (base, C["rock1"], "Rock", None),
    }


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
    """Restaurant japonais de terrain : 24 x 18, base de pierre, murs plâtre + ossature orange, toit de tuiles brun aux avant-toits relevés,
    lucarne en façade, fenêtres chaudes, rideau d'entrée teinté (`accent`), rambarde, jardinières, tonneau.
    Terrasse, marche, lanternes de papier, enseigne, table et lumière restent en code."""
    w, d, h = 24.0, 18.0, 5.6
    y0 = 0.8
    r = rng_of("Restaurant")
    # base de pierre : dalle + gros moellons en bordure
    found = [g.box((0, 0.4, 0), (w + 1, 0.8, d + 1))]
    for k in range(10):
        x = -w / 2 - 0.2 + k * (w + 0.4) / 9
        found.append(g.box((x, 0.55, -d / 2 - 0.55), (2.1, 1.0, 0.6)))
        found.append(g.box((x, 0.55, d / 2 + 0.55), (2.1, 1.0, 0.6)))
    walls = g.box((0, y0 + h / 2, 0), (w, h, d))
    # ossature orange : poteaux, lisses haute et basse sur les quatre faces
    tim = []
    for x in np.linspace(-w / 2, w / 2, 7):
        tim.append(g.box((x, y0 + h / 2, -d / 2 - 0.12), (0.55, h, 0.3)))
        tim.append(g.box((x, y0 + h / 2, d / 2 + 0.12), (0.55, h, 0.3)))
    for z in np.linspace(-d / 2, d / 2, 5):
        tim.append(g.box((-w / 2 - 0.12, y0 + h / 2, z), (0.3, h, 0.55)))
        tim.append(g.box((w / 2 + 0.12, y0 + h / 2, z), (0.3, h, 0.55)))
    for yy in (y0 + 0.3, y0 + h - 0.35, y0 + h * 0.62):
        tim.append(g.box((0, yy, -d / 2 - 0.14), (w + 0.6, 0.5, 0.34)))
        tim.append(g.box((0, yy, d / 2 + 0.14), (w + 0.6, 0.5, 0.34)))
        tim.append(g.box((-w / 2 - 0.14, yy, 0), (0.34, 0.5, d + 0.6)))
        tim.append(g.box((w / 2 + 0.14, yy, 0), (0.34, 0.5, d + 0.6)))
    # fenêtres (shoji) : cadre, carreaux lumineux
    wf, wg = [], []
    for x in (-8.5, -4.2, 4.2, 8.5):
        wf.append(g.box((x, y0 + 3.0, -d / 2 - 0.2), (3.0, 2.6, 0.18)))
        wg.append(g.box((x, y0 + 3.0, -d / 2 - 0.32), (2.5, 2.1, 0.1)))
        for q in (-0.42, 0.42):
            wf.append(g.box((x + q * 1.5, y0 + 3.0, -d / 2 - 0.36), (0.12, 2.1, 0.08)))
        wf.append(g.box((x, y0 + 3.0, -d / 2 - 0.36), (2.5, 0.12, 0.08)))
    for sx in (-1, 1):
        for z in (-4.5, 0, 4.5):
            wf.append(g.box((sx * (w / 2 + 0.2), y0 + 3.0, z), (0.18, 2.6, 3.0)))
            wg.append(g.box((sx * (w / 2 + 0.32), y0 + 3.0, z), (0.1, 2.1, 2.5)))
    # toit principal (faîte le long de X) + rangées de tuiles
    rise = 4.2
    y_eave = y0 + h
    roof = g.prism_roof(w, d, rise, y_eave, 1.9, 2.2)
    sh = shingles(w, d, y_eave, rise, 7, 1.9, 2.2, None)
    ridge = g.box((0, y_eave + rise + 0.15, 0), (w + 4.0, 0.55, 1.0))
    # bouts de faîte relevés + avant-toits relevés aux angles
    curl = []
    for sx in (-1, 1):
        curl.append(g.box((sx * (w / 2 + 2.3), y_eave + rise + 0.55, 0), (1.6, 0.5, 1.0), g.rot_z(sx * 0.55)))
    fascia = []
    for zz in (-1, 1):
        fascia.append(g.box((0, y_eave - 0.05, zz * (d / 2 + 2.2)), (w + 4.2, 0.45, 0.35)))
        for sx in (-1, 1):
            fascia.append(g.box((sx * (w / 2 + 2.0), y_eave + 0.25, zz * (d / 2 + 2.3)), (1.4, 0.4, 0.4), g.rot_z(sx * -0.0 + 0.0)))
    # lucarne en façade : pignon plâtré + petit toit croisé
    dz = -d / 2 - 0.2
    gable_wall = g.box((0, y_eave + 1.6, dz - 0.9), (7.0, 3.2, 0.4))
    dormer = g.translate(g.rotate(g.prism_roof(5.2, 8.0, 2.4, 0, 0.8, 0.9), g.rot_y(math.pi / 2)), (0, y_eave + 3.2, dz - 0.9 + 1.4))
    dormer_sh = g.translate(g.rotate(shingles(5.2, 8.0, 0, 2.4, 4, 0.8, 0.9, None), g.rot_y(math.pi / 2)), (0, y_eave + 3.2, dz - 0.9 + 1.4))
    dwin_f = g.box((0, y_eave + 1.6, dz - 1.15), (3.4, 2.0, 0.15))
    dwin_g = g.box((0, y_eave + 1.6, dz - 1.25), (2.9, 1.6, 0.1))
    # cheminée
    chim = g.box((w / 4, y_eave + 3.8, d / 4), (1.8, 5.6, 1.8))
    chim_cap = g.box((w / 4, y_eave + 6.7, d / 4), (2.3, 0.4, 2.3))
    # porte, rideau (noren), auvent de porche
    door_frame = g.box((0, y0 + 2.1, -d / 2 - 0.1), (3.6, 4.2, 0.22))
    door = g.box((0, y0 + 1.8, -d / 2 - 0.25), (2.6, 3.6, 0.18))
    noren = g.box((0, y0 + 3.5, -d / 2 - 0.45), (3.0, 1.3, 0.12))
    posts = [g.loft([((x, 0.5, -d / 2 - 3.4), 0.28), ((x, 4.6, -d / 2 - 3.4), 0.24)], sides=5) for x in (-5.5, 5.5)]
    porch_roof = g.translate(g.prism_roof(13, 5.0, 1.5, 4.6, 0.5, 0.2), (0, 0, -d / 2 - 2.4))
    porch_sh = g.translate(shingles(13, 5.0, 4.6, 1.5, 3, 0.5, 0.2, None), (0, 0, -d / 2 - 2.4))
    # rambarde sur la terrasse (côtés + devant avec ouverture pour la marche)
    rail = []
    for sx in (-1, 1):
        for z in np.linspace(-d / 2 - 1.0, -d / 2 - 8.2, 5):
            rail.append(g.box((sx * 7.9, 1.2, z), (0.3, 1.5, 0.3)))
        rail.append(g.box((sx * 7.9, 1.75, -d / 2 - 4.6), (0.22, 0.25, 7.4)))
        rail.append(g.box((sx * 7.9, 1.25, -d / 2 - 4.6), (0.18, 0.2, 7.4)))
    for sx in (-1, 1):
        for x in np.linspace(2.4, 7.9, 4):
            rail.append(g.box((sx * x, 1.2, -d / 2 - 8.2), (0.3, 1.5, 0.3)))
        rail.append(g.box((sx * 5.2, 1.75, -d / 2 - 8.2), (5.7, 0.25, 0.22)))
    # jardinières, plantes, tonneau
    planter = [g.box((x, 1.0, -d / 2 - 1.0), (3.0, 0.9, 1.0)) for x in (-10.3, 10.3)]
    plants = [g.blob(r, 0.8, (1.4, 0.9, 0.9), 0.15, 0, (x, 1.7, -d / 2 - 1.0)) for x in (-10.3, 10.3)]
    barrel = g.loft([((w / 2 + 1.3, 0.8, -d / 2 + 2.5), 0.55), ((w / 2 + 1.3, 1.4, -d / 2 + 2.5), 0.72), ((w / 2 + 1.3, 2.1, -d / 2 + 2.5), 0.55)], sides=8)
    return {
        "foundation": (np.concatenate(found), C["stoneD"], "Cobblestone", None),
        "walls": (walls, C["plaster"], "SmoothPlastic", None),
        "timber": (np.concatenate(tim + posts + [door_frame]), C["timber"], "Wood", None),
        "windowFrames": (np.concatenate(wf + [dwin_f]), C["woodDark"], "Wood", None),
        "windowGlass": (np.concatenate(wg + [dwin_g]), C["warm"], "Neon", None),
        "roof": (np.concatenate([roof, dormer, porch_roof]), C["tile"], "SmoothPlastic", None),
        "shingles": (np.concatenate([sh, dormer_sh, porch_sh]), C["tileD"], "SmoothPlastic", None),
        "ridge": (np.concatenate([ridge] + curl + fascia + [gable_wall]), C["timber"], "Wood", None),
        "chimney": (chim, C["stone"], "Cobblestone", None),
        "chimneyCap": (chim_cap, C["dark"], "SmoothPlastic", None),
        "doorLeaf": (door, C["wood"], "WoodPlanks", None),
        "noren": (noren, C["white"], "Fabric", "base"),
        "rail": (np.concatenate(rail), C["timber"], "Wood", None),
        "planters": (np.concatenate(planter), C["woodDark"], "Wood", None),
        "plants": (np.concatenate(plants), C["leaf1"], "SmoothPlastic", None),
        "barrel": (barrel, C["barrel"], "Wood", None),
    }


def crate(cx, cy, cz, s, rot=None):
    return np.concatenate([g.box((cx, cy + s / 2, cz), (s, s, s), rot)] + [
        g.box((cx + dx * s * 0.5, cy + s / 2, cz), (s * 0.12, s * 1.02, s * 1.02), rot) for dx in (-0.8, 0.8)])


def barrel_mesh(cx, cy, cz, rad, h):
    return g.loft([((cx, cy, cz), rad * 0.78), ((cx, cy + h * 0.5, cz), rad), ((cx, cy + h, cz), rad * 0.78)], sides=8)


def fish_shack():
    """Cabane de pêcheur : toit de planches rapiécées, caisses, tonneaux, filet, cannes, bouées, fanions. 8 x 7, porte vers -Z."""
    r = rng_of("FishShack")
    w, d, h = 6.0, 5.0, 4.2
    plat = g.box((0, 0.35, 0), (w + 2.4, 0.5, d + 3.4))
    walls = g.box((0, 0.6 + h / 2, 0.3), (w, h, d))
    # planches verticales en relief
    pl = np.concatenate([g.box((x, 0.6 + h / 2, 0.3 - d / 2 - 0.08), (0.7, h, 0.14)) for x in np.linspace(-w / 2 + 0.4, w / 2 - 0.4, 8)])
    # toit à une pente, planches rapiécées de trois teintes
    slope = 0.38
    roof_a, roof_b, roof_c = [], [], []
    for i in range(7):
        x = -w / 2 - 0.6 + i * (w + 1.2) / 6
        ln = d + 2.6 + r.uniform(-0.3, 0.3)
        rot = g.rot_x(slope) @ g.rot_z(r.uniform(-0.04, 0.04))
        b = g.box((x, 0.6 + h + 0.75 + r.uniform(-0.05, 0.1), 0.3 - 0.4), (1.1, 0.22, ln), rot)
        [roof_a, roof_b, roof_c][i % 3].append(b)
    porch_posts = np.concatenate([g.loft([((x, 0.5, -d / 2 - 1.6), 0.25), ((x, 4.0, -d / 2 - 1.6), 0.22)], sides=5) for x in (-3.3, 3.3)])
    door = g.box((0, 0.6 + 1.6, 0.3 - d / 2 - 0.12), (1.8, 3.2, 0.18))
    door_frame = g.box((0, 0.6 + 1.7, 0.3 - d / 2 - 0.06), (2.2, 3.5, 0.14))
    steps = np.concatenate([g.box((0, 0.2 + 0.28 * i, -d / 2 - 2.7 - 0.0 - 0.7 * i + 0.0), (2.2, 0.3, 0.7)) for i in range(2)])
    crates = np.concatenate([crate(-3.7, 0.6, -1.0, 1.4), crate(-3.9, 0.6, 0.6, 1.3, g.rot_y(0.3)), crate(-3.8, 2.0, -0.2, 1.1, g.rot_y(-0.2))])
    barrels = np.concatenate([barrel_mesh(3.8, 0.6, -1.2, 0.65, 1.5), barrel_mesh(3.9, 0.6, 0.2, 0.6, 1.4), barrel_mesh(4.9, 0.4, -2.0, 0.55, 1.3)])
    # filet : grille fine sous l'auvent, côté droit
    net = []
    for i in range(7):
        net.append(g.box((2.0 + i * 0.28, 2.6 - 0.1 * i, -d / 2 - 1.55), (0.06, 2.4 - 0.1 * i, 0.06)))
    for j in range(6):
        net.append(g.box((2.9, 1.5 + j * 0.4, -d / 2 - 1.55), (1.9, 0.06, 0.06)))
    rods = np.concatenate([g.loft([((-4.4 + 0.25 * k, 0.5, -d / 2 - 0.4), 0.06), ((-5.2 + 0.25 * k, 5.2, -d / 2 - 0.9 + 0.3 * k), 0.03)], sides=3) for k in range(3)])
    buoys = np.concatenate([g.blob(r, 0.35, (1, 1.2, 1), 0.04, 0, (0.0 + 1.3 * i, 3.6, -d / 2 - 0.25)) for i in range(2)] +
                           [g.blob(r, 0.4, (1, 1.2, 1), 0.04, 0, (3.4, 0.75, 1.6))])
    flags = []
    for i in range(6):
        x = -3.0 + i * 1.2
        flags.append((g.loft([((x, 3.9 - 0.15 * (i % 2), -d / 2 - 1.62), 0.0), ((x + 0.45, 3.9 - 0.15 * (i % 2), -d / 2 - 1.62), 0.0)], sides=3) if False else
                      np.array([[[x, 4.2, -d / 2 - 1.62], [x + 0.7, 4.2, -d / 2 - 1.62], [x + 0.35, 3.45, -d / 2 - 1.62]],
                                [[x, 4.2, -d / 2 - 1.62], [x + 0.35, 3.45, -d / 2 - 1.62], [x + 0.7, 4.2, -d / 2 - 1.62]]], float)))
    lamp_f, lamp_cap, lamp_glow = lantern_box(-1.8, 3.1, -d / 2 - 1.5, 0.5)
    return {
        "platform": (np.concatenate([plat, steps]), C["woodLight"], "WoodPlanks", None),
        "walls": (walls, C["woodDark"], "WoodPlanks", None),
        "boards": (pl, C["wood"], "WoodPlanks", None),
        "roofA": (np.concatenate(roof_a), C["wood"], "WoodPlanks", None),
        "roofB": (np.concatenate(roof_b), C["woodLight"], "WoodPlanks", None),
        "roofC": (np.concatenate(roof_c), C["woodDark"], "WoodPlanks", None),
        "posts": (np.concatenate([porch_posts, door_frame]), C["woodDark"], "Wood", None),
        "door": (door, C["wood"], "WoodPlanks", None),
        "crates": (crates, C["crate"], "Wood", None),
        "barrels": (barrels, C["barrel"], "Wood", None),
        "net": (np.concatenate(net), C["net"], "Fabric", None),
        "rods": (rods, C["woodLight"], "Wood", None),
        "buoys": (buoys, C["buoy"], "SmoothPlastic", None),
        "flag1": (np.concatenate(flags[0::3]), C["flag1"], "Fabric", None),
        "flag2": (np.concatenate(flags[1::3]), C["flag2"], "Fabric", None),
        "flag3": (np.concatenate(flags[2::3]), C["flag3"], "Fabric", None),
        "lampFrame": (np.concatenate([lamp_f, lamp_cap]), C["metal"], "Metal", None),
        "lampGlow": (lamp_glow, C["glow"], "Neon", None),
    }


def dock_section():
    """Tronçon de ponton : 6 de large, 12 de long (axe Z), dessus à y = 0, pilotis à cordes. À mettre bout à bout."""
    r = rng_of("Dock")
    pa, pb, joist, posts, rope, caps = [], [], [], [], [], []
    n = 13
    for i in range(n):
        z = -6 + 0.46 + i * (12 - 0.2) / n
        (pa if i % 2 == 0 else pb).append(g.box((0, -0.15 + r.uniform(-0.01, 0.01), z), (6.0 + r.uniform(-0.05, 0.05), 0.3, 0.84)))
    for x in (-2.2, 0, 2.2):
        joist.append(g.box((x, -0.5, 0), (0.45, 0.5, 12.0)))
    for z in (-5.5, -1.8, 1.8, 5.5):
        joist.append(g.box((0, -0.85, z), (6.2, 0.4, 0.5)))
    for x in (-3.15, 3.15):
        for z in (-5.2, 0.0, 5.2):
            top = 1.4 if z != 0.0 else 1.1
            posts.append(g.loft([((x, -2.6, z), 0.52), ((x, top, z), 0.46)], sides=7, rng=r, jitter=0.05))
            caps.append(g.loft([((x, top, z), 0.5), ((x, top + 0.16, z), 0.38)], sides=7))
            for k in range(3):
                rope.append(g.loft([((x, top - 0.25 - 0.16 * k, z), 0.58), ((x, top - 0.12 - 0.16 * k, z), 0.58)], sides=7))
    return {
        "planksA": (np.concatenate(pa), C["wood"], "WoodPlanks", None),
        "planksB": (np.concatenate(pb), C["woodLight"], "WoodPlanks", None),
        "frame": (np.concatenate(joist), C["woodDark"], "Wood", None),
        "posts": (np.concatenate(posts), C["woodDark"], "Wood", None),
        "caps": (np.concatenate(caps), C["wood"], "Wood", None),
        "rope": (np.concatenate(rope), C["rope"], "Fabric", None),
    }


def dock_end():
    """Bout de ponton 6 x 6 : pilotis, lampadaire, bouée de sauvetage, bollard avec corde enroulée. Dessus à y = 0, bout vers -Z."""
    r = rng_of("DockEnd")
    pa, pb = [], []
    for i in range(7):
        (pa if i % 2 == 0 else pb).append(g.box((0, -0.15, -3 + 0.43 + i * 0.85), (6.0, 0.3, 0.8)))
    frame = np.concatenate([g.box((x, -0.5, 0), (0.45, 0.5, 6.0)) for x in (-2.2, 0, 2.2)] + [g.box((0, -0.85, z), (6.2, 0.4, 0.5)) for z in (-2.6, 2.6)])
    posts, rope, caps = [], [], []
    for x in (-3.15, 3.15):
        for z in (-2.9, 2.9):
            posts.append(g.loft([((x, -2.6, z), 0.52), ((x, 1.4, z), 0.46)], sides=7, rng=r, jitter=0.05))
            caps.append(g.loft([((x, 1.4, z), 0.5), ((x, 1.56, z), 0.38)], sides=7))
            for k in range(3):
                rope.append(g.loft([((x, 1.15 - 0.16 * k, z), 0.58), ((x, 1.28 - 0.16 * k, z), 0.58)], sides=7))
    lpost = g.loft([((-2.7, 0, 2.2), 0.3), ((-2.7, 6.0, 2.2), 0.24)], sides=5)
    larm = g.loft([((-2.7, 5.5, 2.2), 0.2), ((-1.5, 6.0, 2.2), 0.2), ((-0.8, 6.0, 2.2), 0.18)], sides=5)
    fr, cap, glow = lantern_box(-0.8, 4.6, 2.2, 1.0)
    boll = np.concatenate([g.loft([((1.4, 0, 1.4), 0.5), ((1.4, 0.5, 1.4), 0.42), ((1.4, 0.8, 1.4), 0.6)], sides=8)])
    coil = np.concatenate([g.torus((1.4, 0.12, 1.4), 1.0, 0.16, 14, 5), g.torus((1.4, 0.3, 1.4), 0.78, 0.15, 14, 5)])
    ring_w = g.torus((2.95, 1.6, -1.2), 0.55, 0.17, 14, 5, g.rot_z(math.pi / 2))
    ring_r = np.concatenate([g.torus((2.95, 1.6, -1.2), 0.55, 0.175, 4, 5, g.rot_z(math.pi / 2), (k / 4, k / 4 + 0.125)) for k in (0, 1, 2, 3)])
    return {
        "planksA": (np.concatenate(pa), C["wood"], "WoodPlanks", None),
        "planksB": (np.concatenate(pb), C["woodLight"], "WoodPlanks", None),
        "frame": (frame, C["woodDark"], "Wood", None),
        "posts": (np.concatenate(posts + [lpost, larm, boll]), C["woodDark"], "Wood", None),
        "caps": (np.concatenate(caps), C["wood"], "Wood", None),
        "rope": (np.concatenate(rope + [coil]), C["rope"], "Fabric", None),
        "metal": (np.concatenate([fr, cap]), C["metal"], "Metal", None),
        "glow": (glow, C["glow"], "Neon", None),
        "ringWhite": (ring_w, C["ring"], "SmoothPlastic", None),
        "ringRed": (ring_r, C["buoy"], "SmoothPlastic", None),
    }


def sign_board(rows=3):
    """Panneau de classement en planches clouées, suspendu par une corde : 8 x 5."""
    r = rng_of("SignBoard")
    boards = [g.box((0, 0.5 + k * 1.45, 0), (8.0 + r.uniform(-0.2, 0.2), 1.35, 0.35), g.rot_z(r.uniform(-0.02, 0.02))) for k in range(rows + 1)]
    nails = [g.blob(r, 0.2, (1, 1, 0.5), 0.0, 0, (sx * 3.7, 0.5 + k * 1.45, -0.2)) for sx in (-1, 1) for k in range(rows + 1)]
    ropes = [g.loft([((x, 0.5 + rows * 1.45 + 0.6, 0), 0.07), ((0, 0.5 + rows * 1.45 + 1.8, 0), 0.07)], sides=3) for x in (-3.7, 3.7)]
    bars = []
    cols = ["flag2", "rock2", "coral2"]
    out = {
        "boards": (np.concatenate(boards), C["woodDark"], "Wood", None),
        "nails": (np.concatenate(nails), C["metal"], "Metal", None),
        "rope": (np.concatenate(ropes), C["rope"], "Fabric", None),
    }
    for k in range(rows):
        out[f"row{k + 1}"] = (g.box((0.6, 0.5 + (rows - k) * 1.45 - 0.05, -0.2), (4.2, 0.55, 0.12)), C[cols[k]], "SmoothPlastic", None)
    return out


def crates_props():
    r = rng_of("Crates")
    cr = np.concatenate([crate(0, 0, 0, 1.6), crate(1.8, 0, 0.3, 1.4, g.rot_y(0.3)), crate(0.2, 1.6, 0.1, 1.3, g.rot_y(-0.25))])
    ba = np.concatenate([barrel_mesh(-1.9, 0, 0.2, 0.7, 1.6), barrel_mesh(-1.5, 0, -1.4, 0.65, 1.5)])
    return {"crates": (cr, C["crate"], "Wood", None), "barrels": (ba, C["barrel"], "Wood", None)}


# --- Compléments : fontaine, falaises, petits éléments de sol ------------------
def fountain():
    r = rng_of("Fountain")
    stone, water, spray = [], [], []
    # grand bassin : mur annulaire (anneau extérieur + intérieur) et dalle d'eau
    ring_o = g.loft([((0, 0, 0), 7.0), ((0, 1.6, 0), 6.8)], sides=16, cap_bottom=True, cap_top=False)
    ring_top = g.loft([((0, 1.6, 0), 6.8), ((0, 1.6, 0), 5.7)], sides=16, cap_bottom=False, cap_top=False)
    stone += [ring_o, ring_top]
    # moellons sur le bord
    for k in range(16):
        a = 2 * math.pi * (k + 0.5) / 16
        stone.append(g.box((math.cos(a) * 6.3, 1.75, math.sin(a) * 6.3), (1.6, 0.35, 1.05), g.rot_y(-a)))
    water.append(g.loft([((0, 1.25, 0), 5.8), ((0, 1.25, 0), 0.0)], sides=16, cap_bottom=False, cap_top=False))
    # piliers et vasques
    stone.append(g.loft([((0, 1.2, 0), 1.6), ((0, 2.4, 0), 0.9), ((0, 3.4, 0), 1.0)], sides=8))
    stone.append(g.loft([((0, 3.4, 0), 1.0), ((0, 3.6, 0), 3.4), ((0, 4.3, 0), 3.7)], sides=14, cap_top=False))
    water.append(g.loft([((0, 4.15, 0), 3.3), ((0, 4.15, 0), 0.0)], sides=14, cap_bottom=False, cap_top=False))
    stone.append(g.loft([((0, 4.1, 0), 0.8), ((0, 5.4, 0), 0.5), ((0, 6.2, 0), 0.6)], sides=8))
    stone.append(g.loft([((0, 6.2, 0), 0.6), ((0, 6.35, 0), 1.9), ((0, 6.9, 0), 2.1)], sides=12, cap_top=False))
    water.append(g.loft([((0, 6.75, 0), 1.8), ((0, 6.75, 0), 0.0)], sides=12, cap_bottom=False, cap_top=False))
    gold = g.loft([((0, 6.8, 0), 0.5), ((0, 7.6, 0), 0.35), ((0, 8.0, 0), 0.5)], sides=6)
    top = g.loft([((0, 8.0, 0), 0.45), ((0, 9.3, 0), 0.0)], sides=5, twist=0.3)
    # jets en arc
    def jets(n, y0, rad, h, spread):
        for k in range(n):
            a = 2 * math.pi * k / n
            pts = []
            for u in (0, 0.25, 0.5, 0.75, 1.0):
                rr = rad + spread * u
                pts.append(((math.cos(a) * rr, y0 + h * 4 * u * (1 - u) - 0.7 * u * u, math.sin(a) * rr), 0.11))
            spray.append(g.loft(pts, sides=3))
    jets(10, 6.8, 0.7, 1.8, 3.2)
    jets(12, 4.2, 1.8, 1.3, 4.5)
    return {
        "stone": (np.concatenate(stone), C["rockGrey"], "Rock", None),
        "water": (np.concatenate(water), (80, 190, 240), "SmoothPlastic", None),
        "spray": (np.concatenate(spray + [top]), (190, 235, 255), "SmoothPlastic", None),
        "gold": (gold, (255, 170, 40), "SmoothPlastic", None),
    }


def cliff(variant):
    r = rng_of("Cliff", variant)
    big, mid, cap = [], [], []
    if variant == 0:
        spec = [(0, 0, 0, 3.6, (1.3, 1.5, 1.1)), (3.8, 0, 0.4, 3.0, (1.1, 1.4, 1.0)), (-3.6, 0, 0.2, 2.8, (1.2, 1.2, 1.0)), (0.6, 0, 2.6, 2.4, (1, 1.1, 1))]
    else:
        spec = [(0, 0, 0, 3.4, (1.1, 2.0, 1.1)), (2.8, 0, 1.0, 2.6, (1, 1.6, 1)), (-2.6, 0, -0.6, 2.4, (1, 1.3, 1)), (0.4, 0, -2.6, 2.2, (1.1, 1.0, 1))]
    for (x, y, z, rad, sq) in spec:
        b = g.blob(r, rad, sq, 0.16, 1, (x, rad * sq[1] * 0.5, z), flat_bottom=0.0)
        big.append(b)
        top_y = rad * sq[1] * 0.5 + rad * sq[1] * 0.85
        cap.append(g.blob(r, rad * 0.8, (1.1, 0.28, 1.1), 0.14, 1, (x, top_y, z)))
        mid.append(g.blob(r, rad * 0.45, (1, 0.7, 1), 0.2, 0, (x + rad * 0.7, rad * 0.35, z - rad * 0.55), flat_bottom=0.0))
    return {
        "rock": (np.concatenate(big), C["rock1"], "Rock", None),
        "rockLight": (np.concatenate(mid), C["rock2"], "Rock", None),
        "grassCap": (np.concatenate(cap), C["leaf1"], "Grass", "base"),
    }


def pebbles():
    r = rng_of("Pebbles")
    a = [g.blob(r, rr, (1.2, 0.6, 1), 0.2, 0, (x, rr * 0.3, z), flat_bottom=0.0) for (x, z, rr) in [(0, 0, 0.55), (0.9, 0.4, 0.38), (-0.8, 0.5, 0.42), (0.3, -0.9, 0.3), (-0.4, -0.7, 0.26)]]
    return {"pebbles": (np.concatenate(a), C["rockGrey"], "Rock", None)}


def grass_tuft():
    r = rng_of("GrassTuft")
    a, b = [], []
    for k in range(11):
        ang = r.uniform(0, 2 * math.pi)
        d = r.uniform(0, 0.4)
        h = r.uniform(0.9, 1.7)
        x, z = math.cos(ang) * d, math.sin(ang) * d
        lean = r.uniform(0.15, 0.5)
        tri = np.array([[[x - 0.1, 0, z], [x + 0.1, 0, z], [x + math.cos(ang) * lean, h, z + math.sin(ang) * lean]],
                        [[x + 0.1, 0, z], [x - 0.1, 0, z], [x + math.cos(ang) * lean, h, z + math.sin(ang) * lean]]], float)
        (a if k % 2 else b).append(tri)
    return {"blades": (np.concatenate(a), C["leaf3"], "SmoothPlastic", None), "blades2": (np.concatenate(b), C["leaf1"], "SmoothPlastic", None)}


def fern():
    r = rng_of("Fern")
    fr = [g.strip_blade(2.8 + r.uniform(-0.3, 0.4), 0.9, 1.4 + r.uniform(0, 0.5), 4, (0, 0.15, 0), 2 * math.pi * k / 8 + r.uniform(-0.2, 0.2)) for k in range(8)]
    return {"fronds": (np.concatenate(fr), C["leaf2"], "SmoothPlastic", None)}


def mushrooms():
    r = rng_of("Mushrooms")
    stems, caps, spots = [], [], []
    for (x, z, h, rad) in [(0, 0, 1.3, 0.9), (1.1, 0.5, 0.8, 0.55), (-0.9, 0.7, 0.6, 0.45)]:
        stems.append(g.loft([((x, 0, z), 0.22 * rad / 0.5), ((x, h, z), 0.17 * rad / 0.5)], sides=6))
        caps.append(g.blob(r, rad, (1, 0.55, 1), 0.05, 1, (x, h + rad * 0.1, z), flat_bottom=h))
        for k in range(3):
            a = k * 2.1
            spots.append(g.blob(r, rad * 0.14, (1, 0.5, 1), 0.0, 0, (x + math.cos(a) * rad * 0.45, h + rad * 0.5, z + math.sin(a) * rad * 0.45)))
    return {"stems": (np.concatenate(stems), (240, 226, 200), "SmoothPlastic", None),
            "caps": (np.concatenate(caps), (230, 70, 60), "SmoothPlastic", None),
            "spots": (np.concatenate(spots), C["white"], "SmoothPlastic", None)}


def log_stump():
    r = rng_of("LogStump")
    stump = g.loft([((0, 0, 0), 1.0), ((0, 0.3, 0), 0.75), ((0, 1.2, 0), 0.7), ((0, 1.3, 0), 0.0)], sides=8, rng=r, jitter=0.05)
    rings = g.loft([((0, 1.28, 0), 0.52), ((0, 1.31, 0), 0.0)], sides=8)
    log = g.rotate(g.loft([((0, -1.6, 0), 0.0), ((0, -1.55, 0), 0.62), ((0, 1.55, 0), 0.62), ((0, 1.6, 0), 0.0)], sides=8, rng=r, jitter=0.04), g.rot_z(math.pi / 2))
    log = g.translate(log, (3.0, 0.62, 0.6))
    log_end = g.rotate(g.loft([((0, 1.54, 0), 0.5), ((0, 1.58, 0), 0.0)], sides=8), g.rot_z(math.pi / 2))
    log_end = g.translate(log_end, (3.0, 0.62, 0.6))
    return {"wood": (np.concatenate([stump, log]), C["woodDark"], "Wood", None),
            "cut": (np.concatenate([rings, log_end]), C["woodLight"], "Wood", None)}


def reeds():
    r = rng_of("Reeds")
    bl, heads = [], []
    for k in range(9):
        x, z = r.uniform(-0.8, 0.8), r.uniform(-0.8, 0.8)
        h = r.uniform(2.6, 4.2)
        lean = r.uniform(-0.4, 0.4)
        bl.append(g.loft([((x, 0, z), 0.08), ((x + lean * 0.5, h * 0.6, z), 0.06), ((x + lean, h, z), 0.04)], sides=3))
        if k % 3 == 0:
            heads.append(g.loft([((x + lean, h - 0.2, z), 0.17), ((x + lean, h + 0.5, z), 0.17), ((x + lean, h + 0.7, z), 0.0)], sides=5))
    return {"reeds": (np.concatenate(bl), C["leaf2"], "SmoothPlastic", None), "heads": (np.concatenate(heads), C["woodDark"], "SmoothPlastic", None)}


def starfish():
    pts = []
    for k in range(10):
        a = math.pi / 2 + k * math.pi / 5
        rr = 0.9 if k % 2 == 0 else 0.38
        pts.append(np.array([math.cos(a) * rr, 0.0, math.sin(a) * rr]))
    top, tris = np.array([0, 0.18, 0.0]), []
    for k in range(10):
        a, b = pts[k], pts[(k + 1) % 10]
        tris += [[top, b, a], [np.array([0, 0.0, 0]), a, b]]
    return {"star": (np.array(tris), (255, 130, 150), "SmoothPlastic", None)}


def shell():
    r = rng_of("Shell")
    rings = [((0, 0.05, 0), 0.0), ((0, 0.2, 0), 0.45), ((0, 0.4, 0), 0.5), ((0, 0.55, 0), 0.25), ((0, 0.62, 0), 0.0)]
    body = g.loft([(p, rad) for p, rad in rings], sides=8, twist=0.35, cap_bottom=False, cap_top=False)
    return {"shell": (body, (255, 220, 200), "SmoothPlastic", None)}


def tree_round_tall():
    r = rng_of("TreeRoundTall")
    trunk = g.loft([((0, 0, 0), 1.2), ((0, 0.7, 0), 0.7), ((0, 5.0, 0), 0.5), ((0.15, 7.2, 0), 0.4)], sides=6, rng=r, jitter=0.05)
    cl = [(0.0, 7.2, 0.0, 2.2, "dark"), (1.7, 6.6, 0.5, 1.6, "dark"), (-1.6, 6.8, -0.4, 1.6, "dark"), (0.2, 9.0, 0.2, 2.0, "base"), (1.2, 8.2, -0.9, 1.4, "base"),
          (-1.1, 8.4, 0.9, 1.4, "base"), (0.0, 10.6, 0.0, 1.5, "light"), (0.9, 9.9, 0.7, 1.0, "light")]
    cs = clouds(r, cl, 1, None, 0.09)
    return {"trunk": (trunk, C["woodDark"], "Wood", None), "canopyDark": (cs["dark"], C["leaf2"], "SmoothPlastic", "dark"),
            "canopy": (cs["base"], C["leaf1"], "SmoothPlastic", "base"), "canopyLight": (cs["light"], C["leaf3"], "SmoothPlastic", "light")}


# Modèles gardés en archive (non exportés) : décision d'Arthur du 01/12, bâtiments et pontons restent en blocs (ancien style).
# Mettre MESHGEN_ALL=1 pour les exporter quand même.
ARCHIVED = {"Cabin", "RestaurantShell", "DockSection", "DockEnd", "FishShack", "SignBoard", "Crates"}


def build_all():
    MODELS.clear()
    reg("TreeRound", "Feuillu : tronc, 4 touffes de feuillage (teinte au choix)", **tree_round())
    reg("TreePine", "Sapin en trois étages", **tree_pine())
    reg("TreePalm", "Palmier penché, 7 palmes, cocos", **tree_palm())
    for i in range(3):
        reg(f"Rock{i + 1}", "Rocher facetté", **rock(i))
    reg("Bush", "Buisson fleuri", **bush())
    reg("Flowers", "Touffe de fleurs", **flowers())
    reg("Crystal", "Amas de cristaux lumineux", **crystal())
    reg("Coral1", "Corail branchu rose", **coral(0))
    reg("Coral2", "Corail branchu orange", **coral(1))
    reg("Seaweed", "Algues ondulées", **seaweed())
    reg("LilyPad", "Nénuphar et sa fleur", **lily_pad())
    reg("Fountain", "Fontaine à trois vasques", **fountain())
    reg("Cliff1", "Falaise en gros blocs, bonnet d'herbe", **cliff(0))
    reg("Cliff2", "Falaise haute en piliers", **cliff(1))
    reg("Pebbles", "Galets", **pebbles())
    reg("GrassTuft", "Touffe d'herbe", **grass_tuft())
    reg("Fern", "Fougère", **fern())
    reg("Mushrooms", "Champignons", **mushrooms())
    reg("LogStump", "Souche et tronc couché", **log_stump())
    reg("Reeds", "Roseaux", **reeds())
    reg("Starfish", "Étoile de mer", **starfish())
    reg("Shell", "Coquillage", **shell())
    reg("TreeRoundTall", "Feuillu haut et fin", **tree_round_tall())
    reg("Lantern", "Lampadaire en bois tordu, lanterne de métal", **lantern())
    reg("PaperLanterns", "Guirlande de lanternes de papier colorées", **paper_lanterns())
    reg("CrystalPurple", "Cristaux violets sur roche", **crystal_cluster("CrystalPurple", (160, 90, 255), (120, 70, 220), 1))
    reg("CrystalBlue", "Cristaux bleus sur roche", **crystal_cluster("CrystalBlue", (80, 200, 255), (60, 150, 235), 2))
    reg("DockSection", "Tronçon de ponton à cordes (6 x 12)", **dock_section())
    reg("DockEnd", "Bout de ponton : lampadaire, bouée, bollard", **dock_end())
    reg("SignBoard", "Panneau de classement en planches", **sign_board())
    reg("Crates", "Caisses et tonneaux", **crates_props())
    reg("FishShack", "Cabane de pêcheur rapiécée", **fish_shack())
    reg("Cabin", "Cabane en bois de l'île du tutoriel", **cabin())
    reg("RestaurantShell", "Coque du restaurant de terrain (24 x 18)", **restaurant_shell())
    import os
    if not os.environ.get("MESHGEN_ALL"):
        for k in list(MODELS):
            if k in ARCHIVED:
                del MODELS[k]
    return MODELS
