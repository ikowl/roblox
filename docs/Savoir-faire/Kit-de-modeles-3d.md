---
date: 2026-12-01
valide-par: aperçus générés hors Studio ; import et test Studio à faire
fichiers: tools/meshgen/, assets/models/, src/shared/Art/ModelKit.luau, src/shared/Data/ModelKit.luau
---

# Kit de vrais modèles 3D low-poly (générés en Python, importés une fois)

## Décision d'Arthur (01/12)

Sol et nature : nouveau style (kit 3D, herbe vert vif, chemins beige avec dalles de pierre). Bâtiments, pontons et caisses : on garde l'ancien style en blocs. Les modèles de bâtiments existent dans `models.py` mais sont archivés (`ARCHIVED`, non exportés ; `MESHGEN_ALL=1` pour les réexporter). Le kit exporté compte donc 29 modèles de nature et d'éclairage (10 087 triangles) : arbres, rochers, falaises, fontaine, coraux, cristaux, galets, herbes, fougère, champignons, souche, roseaux, étoile de mer, coquillage, lampadaire, guirlande.

## Résultat attendu

24 modèles d'après les images de référence d'Arthur du 01/12 (ponton à cordes, restaurant japonais, cabane de pêcheur, arbres en nuages) : arbres (feuillu teinté vert/rose/orange, sapin, palmier), 3 rochers dont un moussu, buisson, hibiscus, lampadaire, guirlande de lanternes, cristaux (bleus, violets, mixtes), 2 coraux, algues, nénuphar, tronçon et bout de ponton, panneau de classement, caisses/tonneaux, cabane de pêcheur, cabane du tuto, restaurant japonais (12 000 triangles en tout), à la place des empilements de blocs. Sans le kit importé, le jeu retombe sur les blocs (rien ne casse).

## Comment c'est fait

- `tools/meshgen/` (Python + numpy, pas besoin de Blender) : `geom.py` (primitives : blobs facettés, tubes, boîtes, toits), `models.py` (les modèles, une pièce par couleur), `export.py` (OBJ + manifeste Luau), `preview.py` (aperçus).
- `python3 tools/meshgen/export.py` écrit `assets/models/AbyssesKit.obj` (tout le kit, objets nommés `Modele__piece`, modèles espacés de 40 studs) + un OBJ par modèle + `src/shared/Data/ModelKit.luau` (centre, taille, couleur, matériau de chaque pièce). Ne pas modifier ce manifeste à la main.
- Une pièce par couleur : la couleur et le matériau sont posés en Luau (palette commune, teinte du feuillage au choix), pas de texture.
- `Art/ModelKit.spawn(parent, modele, cf, echelle, options)` clone les MeshParts du kit (`ReplicatedStorage.ModelKit`), les place d'après le manifeste (la position et l'échelle d'import n'ont pas d'importance), ajoute des collisions invisibles. Renvoie nil si le kit manque.
- Branchés dans le code : arbres, rochers, buissons, fleurs, lampadaires, palmier, algues, coraux, cristaux, cabane du tuto, restaurant. Pas encore posés dans les îles (prêts à l'emploi, à placer à la main ou lors d'un prochain lot) : `Fountain` (la place d'arrivée de la grande île sert de point d'apparition, à décaler), `Cliff1/2`, `GrassTuft`, `Fern`, `Mushrooms`, `LogStump`, `Reeds`, `Starfish`, `Shell`, `TreeRoundTall`, `PaperLanterns`, `CrystalPurple`, `CrystalBlue`, `LilyPad`.
- `LowPoly` et `IslandArt` essaient le kit d'abord, sinon utilisent leurs blocs. Les gabarits de gameplay (comptoir, terrasse, enseigne, lumières, fumée, FishingSpot) restent en code.

## Import dans Studio (une fois)

1. Fenêtre > Gestionnaire des contenus > Importer (ou Home > Import 3D) : choisir `assets/models/AbyssesKit.obj`. Garder « Importer comme modèle ».
2. Un modèle apparaît dans le Workspace. Barre de commandes : `local m = workspace:FindFirstChildWhichIsA("Model") m.Name = "ModelKit" m.Parent = game.ReplicatedStorage`, puis enregistrer le lieu.
3. Vérifier que les MeshParts s'appellent `TreeRound__trunk`, `Cabin__walls`... Si l'import fusionne tout en un seul mesh, prévenir : on passera à un import par modèle (les OBJ individuels sont fournis).

## À ne pas faire

- Ne pas renommer une pièce sans relancer `export.py` (le nom est le lien avec le manifeste).
- Pas de collision sur les meshes (CanCollide faux) : les blocs invisibles `Collider` s'en chargent.
- `default.project.json` : `ReplicatedStorage` a `$ignoreUnknownInstances` pour que Rojo ne supprime pas `ModelKit`.
