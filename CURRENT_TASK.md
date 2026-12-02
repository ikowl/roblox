# Tâche en cours

Mettre à jour au début et à la fin de chaque tâche (agent `archiviste`). Une seule tâche active à la fois ici ; l'historique va dans `CHANGELOG.md` et `docs/Taches/`.

## En cours

| Chantier | Branche / PR | État |
| --- | --- | --- |
| Optimisation du contexte et de la doc de dev (ce fichier, `GAME_DOCUMENTATION.md`, `CHANGELOG.md`, `CLAUDE.md`) | `claude/project-thread-f85gw2` | PR ouverte, non fusionnée |
| Refonte des îles en low-poly coloré (nouvelle direction artistique, grande île avec 8 pontons, île tuto) | autre fil, PR à venir | en cours : ne pas toucher à `src/server/Worlds` ni `src/shared/Art` depuis une autre tâche |
| Interface en planches de bois (maquette d'Arthur) : HUD, fenêtres, Index, dialogue | `claude/project-thread-lnafuo` | PR ouverte, non testée dans Studio |
| Pêche simplifiée + lancer en jauge + tutoriel léger | `claude/project-thread-cgs3nd` | PR ouverte, non testée dans Studio |
| Paliers de profondeur et boss Vieux Brochet | `claude/project-thread-vjpmjb` | PR ouverte, non testée dans Studio |
| GDD v2 (`docs/GDD.md`, à valider par Arthur) | `claude/project-thread-ps7yxd` | PR ouverte, non fusionnée |

**Feuille de route du GDD v2** : poissons (fil en pause), puis quêtes et classements, boss de serveur, restaurant, décors des paliers.

## Décisions à garder

- GDD v2 (02/12) remplace la v1 : lire `docs/GDD.md` avant toute décision de conception.
- DA officielle : low-poly 3D coloré et chaleureux (voir `docs/DirectionArtistique.md` quand la PR des îles sera fusionnée).
- Rien n'est fusionné sans l'accord d'Arthur.
- Un seul test Studio à la fois.

## Reste à faire connu

- Créer les ids Robux sur le Creator Hub puis les coller dans `Data/Products.luau`.
- Valeur du Dompteur (3 pièces/min par prise) jugée trop faible : à revoir par le fil game design.
- Tutoriel allégé codé mais à tester dans Studio ; les « 3 défauts connus » n'étaient listés nulle part : Arthur doit dire s'il en reste.
- Distance du lancer (classement « plus long lancer ») : la position de la jauge est calculée, mais pas encore la distance du bouchon.
- Poissons : environ 30 créatures sur ~100 visées (liste de 140 d'Arthur), chacune avec une animation propre.

## Reprise dans une nouvelle conversation

1. Lire ce fichier, puis le dernier résumé de `docs/Taches/`.
2. Ne lire `GAME_DOCUMENTATION.md` que pour trouver où se trouve un système.
3. Pour un gros fichier ou une recherche : agent `explorateur`.

Coffre Obsidian « Rob » (Start, Suivi, Abysses) : mémoire personnelle d'Arthur, hors dépôt.
