"""Primitives low-poly pour le kit de modèles (numpy seulement). Unités = studs, Y vers le haut, face avant vers -Z."""
import math
import numpy as np


def rot_y(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, 0, s], [0, 1, 0], [-s, 0, c]])


def rot_x(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def rot_z(a):
    c, s = math.cos(a), math.sin(a)
    return np.array([[c, -s, 0], [s, c, 0], [0, 0, 1]])


def _ico():
    t = (1 + 5 ** 0.5) / 2
    v = [(-1, t, 0), (1, t, 0), (-1, -t, 0), (1, -t, 0), (0, -1, t), (0, 1, t), (0, -1, -t), (0, 1, -t),
         (t, 0, -1), (t, 0, 1), (-t, 0, -1), (-t, 0, 1)]
    v = [np.array(p, float) / np.linalg.norm(p) for p in v]
    f = [(0, 11, 5), (0, 5, 1), (0, 1, 7), (0, 7, 10), (0, 10, 11), (1, 5, 9), (5, 11, 4), (11, 10, 2), (10, 7, 6), (7, 1, 8),
         (3, 9, 4), (3, 4, 2), (3, 2, 6), (3, 6, 8), (3, 8, 9), (4, 9, 5), (2, 4, 11), (6, 2, 10), (8, 6, 7), (9, 8, 1)]
    return v, f


def blob(rng, radius=1.0, scale=(1, 1, 1), jitter=0.18, sub=0, center=(0, 0, 0), flat_bottom=None):
    """Sphère facettée irrégulière (icosaèdre jitterisé). Renvoie un tableau (N,3,3) de triangles."""
    v, f = _ico()
    if sub:
        cache = {}
        def mid(a, b):
            k = (min(a, b), max(a, b))
            if k not in cache:
                m = (v[a] + v[b]) / 2
                v.append(m / np.linalg.norm(m))
                cache[k] = len(v) - 1
            return cache[k]
        for _ in range(sub):
            nf = []
            for a, b, c in f:
                ab, bc, ca = mid(a, b), mid(b, c), mid(c, a)
                nf += [(a, ab, ca), (b, bc, ab), (c, ca, bc), (ab, bc, ca)]
            f = nf
    verts = []
    for p in v:
        r = radius * (1 + rng.uniform(-jitter, jitter))
        q = p * r * np.array(scale)
        if flat_bottom is not None and q[1] < flat_bottom:
            q[1] = flat_bottom
        verts.append(q + np.array(center))
    tris = np.array([[verts[a], verts[b], verts[c]] for a, b, c in f])
    return orient_out(tris, np.array(center, float))


def orient_out(tris, center):
    out = []
    for t in tris:
        n = np.cross(t[1] - t[0], t[2] - t[0])
        if np.dot(n, t.mean(axis=0) - center) < 0:
            t = t[[0, 2, 1]]
        out.append(t)
    return np.array(out)


def loft(rings, sides=6, cap_bottom=True, cap_top=True, twist=0.0, rng=None, jitter=0.0):
    """Tube/cône par anneaux : rings = [(centre(3), rayon, (rx_scale, rz_scale))...] du bas vers le haut."""
    tris = []
    pts = []
    for i, ring in enumerate(rings):
        c, r = np.array(ring[0], float), ring[1]
        sx, sz = ring[2] if len(ring) > 2 else (1, 1)
        row = []
        for k in range(sides):
            a = twist * i + 2 * math.pi * k / sides
            rr = r * (1 + (rng.uniform(-jitter, jitter) if rng else 0))
            row.append(c + np.array([math.cos(a) * rr * sx, 0, math.sin(a) * rr * sz]))
        pts.append(row)
    for i in range(len(pts) - 1):
        for k in range(sides):
            k2 = (k + 1) % sides
            a, b, c2, d = pts[i][k], pts[i][k2], pts[i + 1][k2], pts[i + 1][k]
            tris += [[a, c2, b], [a, d, c2]]
    bc = np.array(rings[0][0], float)
    tc = np.array(rings[-1][0], float)
    if cap_bottom and rings[0][1] > 0:
        for k in range(sides):
            tris.append([bc, pts[0][k], pts[0][(k + 1) % sides]])
    if cap_top and rings[-1][1] > 0:
        for k in range(sides):
            tris.append([tc, pts[-1][(k + 1) % sides], pts[-1][k]])
    tris = np.array(tris)
    mid = np.mean([np.array(r[0], float) for r in rings], axis=0)
    # orientation : normales vers l'extérieur de l'axe local
    res = []
    for t in tris:
        n = np.cross(t[1] - t[0], t[2] - t[0])
        cen = t.mean(axis=0)
        # direction extérieure : radiale par rapport à l'axe le plus proche
        axis_pt = min((np.array(r[0], float) for r in rings), key=lambda p: abs(p[1] - cen[1]))
        out = cen - axis_pt
        if np.linalg.norm(out) < 1e-6 or abs(n[1]) > 0.9 * np.linalg.norm(n):
            out = np.array([0, cen[1] - mid[1], 0]) if abs(n[1]) > 0.9 * np.linalg.norm(n) else out
        if np.dot(n, out) < 0:
            t = t[[0, 2, 1]]
        res.append(t)
    return np.array(res)


def box(center, size, rot=None):
    cx, cy, cz = center
    sx, sy, sz = (s / 2 for s in size)
    v = np.array([[x, y, z] for x in (-sx, sx) for y in (-sy, sy) for z in (-sz, sz)], float)
    if rot is not None:
        v = v @ rot.T
    v = v + np.array([cx, cy, cz])
    quads = [(0, 1, 3, 2), (4, 6, 7, 5), (0, 4, 5, 1), (2, 3, 7, 6), (0, 2, 6, 4), (1, 5, 7, 3)]
    tris = []
    for a, b, c, d in quads:
        tris += [[v[a], v[b], v[c]], [v[a], v[c], v[d]]]
    return orient_out(np.array(tris), np.array([cx, cy, cz], float))


def prism_roof(width, depth, rise, y0, overhang_x=0.0, overhang_z=0.0, thickness=0.0):
    """Toit à deux pentes (faîte le long de X). Plein, facettes extérieures."""
    w, d = width / 2 + overhang_x, depth / 2 + overhang_z
    a = [(-w, y0, -d), (w, y0, -d), (w, y0, d), (-w, y0, d)]
    r = [(-w, y0 + rise, 0), (w, y0 + rise, 0)]
    tris = [
        [a[0], r[0], r[1]], [a[0], r[1], a[1]],
        [a[3], a[2], r[1]], [a[3], r[1], r[0]],
        [a[0], a[3], r[0]], [a[1], r[1], a[2]],
        [a[0], a[1], a[2]], [a[0], a[2], a[3]],
    ]
    tris = np.array(tris, float)
    return orient_out(tris, np.array([0, y0 + rise * 0.35, 0]))


def translate(t, v):
    return t + np.array(v, float)


def rotate(t, rot, about=(0, 0, 0)):
    about = np.array(about, float)
    return (t - about) @ rot.T + about


def scale(t, s):
    return t * np.array(s, float)


def strip_blade(length, width, droop, segs, root, yaw):
    """Palme : lame effilée qui part de `root`, s'éloigne vers `yaw` et retombe de `droop`."""
    pts_l, pts_r = [], []
    for i in range(segs + 1):
        u = i / segs
        w = width * (math.sin(math.pi * min(1, u * 1.15)) ** 0.7) * (1 - 0.2 * u) / 2
        x = length * u
        y = 0.9 * length * u * (1 - u * 1.1) - droop * u * u
        pts_l.append(np.array([x, y + 0.02, -w]))
        pts_r.append(np.array([x, y + 0.02, w]))
    R = rot_y(-yaw)
    tris = []
    for i in range(segs):
        a, b, c, d = pts_l[i], pts_r[i], pts_r[i + 1], pts_l[i + 1]
        tris += [[a, b, c], [a, c, d]]
        # face inférieure
        tris += [[a, c, b], [a, d, c]]
    tris = np.array(tris)
    return rotate(tris, R) + np.array(root, float)


def torus(center, R, r, nu=12, nv=6, rot=None, phase=(0, 1)):
    """Anneau (bouée, corde enroulée) autour de l'axe Y. phase = (début, fin) de 0 à 1 pour n'en tracer qu'une partie."""
    cx, cy, cz = center
    u0, u1 = phase
    pts = {}
    def P(i, j):
        u = 2 * math.pi * (u0 + (u1 - u0) * i / nu)
        v = 2 * math.pi * j / nv
        x = (R + r * math.cos(v)) * math.cos(u)
        z = (R + r * math.cos(v)) * math.sin(u)
        y = r * math.sin(v)
        return np.array([x, y, z])
    tris = []
    for i in range(nu):
        for j in range(nv):
            a, b, c, d = P(i, j), P(i + 1, j), P(i + 1, j + 1), P(i, j + 1)
            tris += [[a, c, b], [a, d, c]]
    tris = np.array(tris)
    if rot is not None:
        tris = tris @ rot.T
    tris = tris + np.array([cx, cy, cz])
    # orientation vers l'extérieur du tube
    res = []
    for t in tris:
        n = np.cross(t[1] - t[0], t[2] - t[0])
        cen = t.mean(axis=0) - np.array(center)
        ring = np.array([cen[0], 0, cen[2]])
        ring = ring / (np.linalg.norm(ring) + 1e-9) * R
        out = cen - ring
        if np.dot(n, out) < 0:
            t = t[[0, 2, 1]]
        res.append(t)
    return np.array(res)
