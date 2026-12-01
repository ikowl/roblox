"""Aperçus des modèles (rendu facetté, éclairage simple) : python3 tools/meshgen/preview.py <dossier de sortie>"""
import os
import sys
import numpy as np
import matplotlib
matplotlib.use("Agg")
import matplotlib.pyplot as plt
from mpl_toolkits.mplot3d.art3d import Poly3DCollection

sys.path.insert(0, os.path.dirname(__file__))
import models as M  # noqa: E402

LIGHT = np.array([-0.4, 0.8, -0.5])
LIGHT = LIGHT / np.linalg.norm(LIGHT)


def draw(ax, slots, tint=None):
    allv = []
    for slot, (tris, color, material, t) in slots.items():
        tris = np.asarray(tris, float)
        base = np.array(color) / 255.0
        if tint is not None and t:
            base = np.array(tint) / 255.0
            base = base * (0.84 if t == "dark" else 1.0) + (0.16 if t == "light" else 0)
        faces, cols = [], []
        for tri in tris:
            n = np.cross(tri[1] - tri[0], tri[2] - tri[0])
            L = np.linalg.norm(n)
            if L < 1e-9:
                continue
            n /= L
            shade = 0.55 + 0.45 * max(0, float(np.dot(n, LIGHT)))
            faces.append(tri[:, [0, 2, 1]])  # matplotlib : z vertical
            cols.append(np.clip(base * shade, 0, 1))
        pc = Poly3DCollection(faces, facecolors=cols, edgecolors=(0, 0, 0, 0.12), linewidths=0.25)
        ax.add_collection3d(pc)
        allv.append(tris.reshape(-1, 3))
    v = np.concatenate(allv)
    lo, hi = v.min(axis=0), v.max(axis=0)
    c = (lo + hi) / 2
    r = (hi - lo).max() / 2
    ax.set_xlim(c[0] - r, c[0] + r)
    ax.set_ylim(c[2] - r, c[2] + r)
    ax.set_zlim(c[1] - r, c[1] + r)
    ax.set_axis_off()
    ax.view_init(elev=22, azim=-58)


def main(out):
    os.makedirs(out, exist_ok=True)
    models = M.build_all()
    names = list(models)
    tints = {"TreeRound": [None, (240, 118, 190), (246, 140, 38)]}
    groups = [names[i:i + 8] for i in range(0, len(names), 8)]
    sheets = []
    for gi, grp in enumerate(groups):
        fig = plt.figure(figsize=(16, 8.4), dpi=110, facecolor="#cfe8f5")
        for i, n in enumerate(grp):
            ax = fig.add_subplot(2, 4, i + 1, projection="3d")
            draw(ax, models[n])
            ax.set_title(n, fontsize=11)
        p = os.path.join(out, f"kit_planche_{gi + 1}.jpg")
        fig.savefig(p, facecolor=fig.get_facecolor(), bbox_inches="tight")
        plt.close(fig)
        sheets.append(p)
    # arbres teintés
    fig = plt.figure(figsize=(12, 4.4), dpi=110, facecolor="#cfe8f5")
    for i, t in enumerate([(84, 184, 70), (240, 118, 190), (246, 140, 38)]):
        ax = fig.add_subplot(1, 3, i + 1, projection="3d")
        draw(ax, models["TreeRound"], tint=t)
    p = os.path.join(out, "kit_arbres_teintes.jpg")
    fig.savefig(p, facecolor=fig.get_facecolor(), bbox_inches="tight")
    sheets.append(p)
    print("\n".join(sheets))


if __name__ == "__main__":
    main(sys.argv[1] if len(sys.argv) > 1 else "/tmp/preview")
