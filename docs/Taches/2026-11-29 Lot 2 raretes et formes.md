---
date: 2026-11-29
agent: mondes, art et sons
pr: claude/project-thread-sach98 (lot 2)
---

# Lot 2 : raretés visibles et formes de base

## Fait

- `Art/Archetypes.luau` : 15 formes de base voxel (poisson en fuseau, haut et fin, plat, anguille, globe, requin, raie, méduse, crabe, pieuvre, calmar, coquillage, botte, bouteille, coffre), avec motifs (rayures, taches, ligne) et option lumineuse pour les profondeurs.
- `Art/Looks.luau` : apparence de chaque prise (forme + couleurs). `FishArt` s'en sert ; un mesh dans `ReplicatedStorage.Assets.Catches` (Model ou MeshPart) reste prioritaire.
- `Art/RarityFx.luau` : rareté lisible (taille, reflet, contour, aura, pulsation, yeux lumineux, lumière, arc-en-ciel) et mutations visibles (dorée, albinos, géante, spectrale).
- La prise qui jaillit utilise ces effets ; la caméra tremble pour une mythique.
- `Worlds/ArtGallery.luau` : vitrine au large (x = 220), dans Studio seulement.

## Décisions prises

- Une espèce = une forme + une apparence : ajouter un poisson courant = une ligne dans `Looks.luau`.
- Contour (Highlight) seulement à partir de Rare : Roblox limite le nombre de Highlights affichés (31), à surveiller pour l'aquarium.

## Reste à faire / pour la tâche suivante

- Importer le Brochet Blender (`roblox-assets/OldPike.fbx`) et le versionner en `.rbxm` dans le dépôt.
- Tester la vitrine dans Studio et ajuster les formes.
- PNJ : le fil interface crée Capitaine Mérou, Margot, Hector (`Worlds/Guides.luau`) ; un Model `ReplicatedStorage.Assets.Npcs.<NpcId>` remplace leur modèle.
