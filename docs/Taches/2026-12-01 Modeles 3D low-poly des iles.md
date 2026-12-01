---
date: 2026-12-01
agent: session principale (monde)
pr: claude/project-thread-mlt3x8 (suite de la PR 22)
---

# Modèles 3D low-poly des îles

## Fait

- Kit de 16 modèles générés en Python (`tools/meshgen`) : feuillu teinté, sapin, palmier, 3 rochers, buisson, fleurs, lampadaire, cristaux, 2 coraux, algues, nénuphar, cabane du tuto, coque du restaurant. 3 919 triangles au total.
- `Art/ModelKit` + manifeste `Data/ModelKit` ; `LowPoly` et `IslandArt` utilisent le kit en priorité, repli sur les blocs.
- Collisions, lumières, fumée, comptoir, enseigne, terrasse : inchangés (contrats gameplay conservés).
- Aperçus : `captures-ile/kit_*.jpg`.

## Reste à faire

- Importer `assets/models/AbyssesKit.obj` dans Studio puis le déplacer dans `ReplicatedStorage.ModelKit` (voir `docs/Savoir-faire/Kit-de-modeles-3d.md`), puis un test Studio (un seul à la fois, après le fil UI).
- Non couverts par le kit : falaises, cascade, lac, pontons, hall, barque, lampadaire (le code garde la version en blocs).
- `30e2bb2` (PR 22) toujours à valider en jeu.
- Luau non exécuté dans le cloud : relire les erreurs de script au premier test.
