"""Génère le kit de modèles : OBJ (un fichier pour tout le kit + un par modèle), manifeste Luau, et aperçus.
Usage : python3 tools/meshgen/export.py   (depuis la racine du dépôt)"""
import os
import sys
import numpy as np

sys.path.insert(0, os.path.dirname(__file__))
import models as M  # noqa: E402

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
OUT = os.path.join(ROOT, "assets", "models")
SPACING = 40.0


def write_obj(path, items):
    """items = [(nom d'objet, triangles (N,3,3))] -> normales par face (rendu facetté)."""
    lines = ["# Kit Abysses low-poly (généré par tools/meshgen)"]
    vi = 1
    ni = 1
    for name, tris in items:
        lines.append(f"o {name}")
        for t in tris:
            n = np.cross(t[1] - t[0], t[2] - t[0])
            L = np.linalg.norm(n)
            if L < 1e-9:
                continue
            n = n / L
            for p in t:
                lines.append(f"v {p[0]:.4f} {p[1]:.4f} {p[2]:.4f}")
            lines.append(f"vn {n[0]:.4f} {n[1]:.4f} {n[2]:.4f}")
            lines.append(f"f {vi}//{ni} {vi + 1}//{ni} {vi + 2}//{ni}")
            vi += 3
            ni += 1
    with open(path, "w") as f:
        f.write("\n".join(lines) + "\n")


def lua_color(c):
    return f"Color3.fromRGB({c[0]}, {c[1]}, {c[2]})"


def main():
    os.makedirs(OUT, exist_ok=True)
    models = M.build_all()
    kit_items = []
    manifest = []
    total = 0
    for idx, (name, slots) in enumerate(models.items()):
        offset = np.array([idx * SPACING, 0, 0])
        items = []
        slot_rows = []
        for slot, (tris, color, material, tint) in slots.items():
            tris = np.asarray(tris, float)
            total += len(tris)
            lo, hi = tris.reshape(-1, 3).min(axis=0), tris.reshape(-1, 3).max(axis=0)
            center, size = (lo + hi) / 2, np.maximum(hi - lo, 0.01)
            items.append((f"{name}__{slot}", tris))
            kit_items.append((f"{name}__{slot}", tris + offset))
            slot_rows.append((slot, center, size, color, material, tint, len(tris)))
        write_obj(os.path.join(OUT, f"{name}.obj"), items)
        manifest.append((name, slot_rows))
    write_obj(os.path.join(OUT, "AbyssesKit.obj"), kit_items)

    # Manifeste Luau : centre et taille de chaque pièce (relatifs à l'origine du modèle), couleur et matériau par défaut.
    out = ["--!strict", "-- GÉNÉRÉ par tools/meshgen/export.py : ne pas modifier à la main.",
           "-- Pour chaque modèle du kit : ses pièces (une par couleur), leur centre/taille dans le repère du modèle (origine = pied, +Y haut, face -Z),",
           "-- couleur et matériau par défaut, et `tint` (\"base\", \"light\", \"dark\" : la pièce suit la couleur choisie pour le feuillage, le rideau...).",
           "export type Slot = { name: string, center: Vector3, size: Vector3, color: Color3, material: Enum.Material, tint: string?, triangles: number }",
           "local Manifest: { [string]: { Slot } } = {"]
    for name, rows in manifest:
        out.append(f"\t{name} = {{")
        for slot, c, s, color, material, tint, n in rows:
            t = f'"{tint}"' if tint else "nil"
            out.append(f'\t\t{{ name = "{slot}", center = Vector3.new({c[0]:.3f}, {c[1]:.3f}, {c[2]:.3f}), size = Vector3.new({s[0]:.3f}, {s[1]:.3f}, {s[2]:.3f}), '
                       f'color = {lua_color(color)}, material = Enum.Material.{material}, tint = {t}, triangles = {n} }},')
        out.append("\t},")
    out.append("}")
    out.append("")
    out.append("return Manifest")
    path = os.path.join(ROOT, "src", "shared", "Data", "ModelKit.luau")
    with open(path, "w") as f:
        f.write("\n".join(out) + "\n")
    print(f"{len(models)} modèles, {sum(len(r) for _, r in manifest)} pièces, {total} triangles -> {OUT}")
    for name, rows in manifest:
        print(f"  {name}: {sum(r[6] for r in rows)} triangles, {len(rows)} pièces")


if __name__ == "__main__":
    main()
