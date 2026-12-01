---
date: 2026-12-01
agent: session principale (monde)
pr: claude/project-thread-mlt3x8 (suite de la PR 22)
---

# Modèles 3D low-poly des îles

## Fait

- Kit de 24 modèles générés en Python (`tools/meshgen`), refait d'après les images de référence d'Arthur : arbres, rochers, buisson, hibiscus, lampadaire, guirlande, cristaux, coraux, algues, ponton (tronçon + bout), panneau, caisses, cabane de pêcheur, cabane du tuto, restaurant japonais. ~12 000 triangles.
- `Art/ModelKit` + manifeste `Data/ModelKit` ; `LowPoly` et `IslandArt` utilisent le kit en priorité, repli sur les blocs.
- Collisions, lumières, fumée, comptoir, enseigne, terrasse : inchangés (contrats gameplay conservés).
- Aperçus : `captures-ile/kit_*.jpg`.

- Décision d'Arthur : sol et nature en nouveau style, bâtiments et pontons en ancien style : modèles de bâtiments archivés (non exportés), herbe plus vive, chemins beige avec dalles de pierre.

## Reste à faire

- Importer `assets/models/AbyssesKit.obj` dans Studio puis le déplacer dans `ReplicatedStorage.ModelKit` (voir `docs/Savoir-faire/Kit-de-modeles-3d.md`), puis un test Studio (un seul à la fois, après le fil UI).
- Non couverts par le kit : falaises, cascade, lac, pontons, hall, barque, lampadaire (le code garde la version en blocs).
- `30e2bb2` (PR 22) toujours à valider en jeu.
- Luau non exécuté dans le cloud : relire les erreurs de script au premier test.
