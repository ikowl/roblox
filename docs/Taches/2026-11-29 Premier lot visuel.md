---
date: 2026-11-29
agent: mondes, art et sons
pr: claude/project-thread-sach98
---

# Premier lot visuel : Vieux Brochet, île de départ, sons

## Fait

- `src/shared/Art` : constructeur de modèles voxel (`VoxelModel`), modèles des 10 prises de la baie (`FishArt`, avec un modèle détaillé pour le Vieux Brochet dans `Art/Fish/OldPike.luau`), table des sons (`Sounds`).
- Baie des débuts embellie : île ronde, plage, haut-fond, colline, rochers, phare éteint, deux cabanes, feu de camp, séchoir à poissons, lanternes, barque, statue du Vieux Brochet. Mise en page des points de pêche, du marchand et du point d'apparition inchangée.
- `Worlds/Ambience.luau` : lumière dorée, atmosphère, bloom, nuages, eau turquoise transparente.
- `EffectsController` (client) : éclaboussures au lancer et à la touche, la prise jaillit de l'eau et tourne devant le joueur avant de replonger, ombre du Vieux Brochet qui tourne autour de l'île, sons d'ambiance.

## Décisions prises

- Modèles en blocs construits par le code : style voxel du jeu, aucun fichier binaire dans le dépôt, réutilisables pour l'aquarium et la plongée.
- Un vrai mesh (Blender) posé dans `ReplicatedStorage.Assets.Catches.<Id>` remplace automatiquement le modèle voxel.
- Sons : seulement des sons fournis avec Roblox (`rbxasset://sounds/...`) pour l'instant ; vagues, mouettes et musique ont un id vide à remplir depuis la Boîte à outils (sons publiés par Roblox).
- Le décor utilise un tirage fixe (`Random.new(7)`) pour les rochers : ce n'est pas un tirage de gameplay.

## Reste à faire / pour la tâche suivante

- Tester dans Studio (le code n'a pas pu être exécuté dans le cloud).
- Choisir les ids des sons d'ambiance (vagues, mouettes, musique).
- Version Blender détaillée du Vieux Brochet, puis les autres boss.
- Régler Lighting > Technology = Future dans Studio.
