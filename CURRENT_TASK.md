# Tâche en cours

Mettre à jour au début et à la fin de chaque tâche (agent `archiviste`). Une seule tâche active à la fois ici ; l'historique va dans `CHANGELOG.md` et `docs/Taches/`.

## En cours

| Chantier | Branche / PR | État |
| --- | --- | --- |
| Optimisation du contexte et de la doc de dev (ce fichier, `GAME_DOCUMENTATION.md`, `CHANGELOG.md`, `CLAUDE.md`) | `claude/project-thread-f85gw2` | PR ouverte, non fusionnée |
| Refonte des îles en low-poly coloré (nouvelle direction artistique, grande île avec 8 pontons, île tuto) | autre fil, PR à venir | en cours : ne pas toucher à `src/server/Worlds` ni `src/shared/Art` depuis une autre tâche |
| Modèles 3D low-poly des îles (kit généré par `tools/meshgen`, `Art/ModelKit`) | `claude/project-thread-mlt3x8` | PR ouverte ; import Studio du kit à faire |
| Maquettes d'interface sur Figma : https://www.figma.com/design/amjOHpw5y0MpGIcsRyKzFX | à plat | en cours, simple inspiration pour l'UI, pas encore codée |

## Décisions à garder

- DA officielle : low-poly 3D coloré et chaleureux (voir `docs/DirectionArtistique.md` quand la PR des îles sera fusionnée).
- Rien n'est fusionné sans l'accord d'Arthur.
- Un seul test Studio à la fois.

## Reste à faire connu

- Créer les ids Robux sur le Creator Hub puis les coller dans `Data/Products.luau`.
- Valeur du Dompteur (3 pièces/min par prise) jugée trop faible : à revoir par le fil game design.
- Tutoriel : 3 défauts restants signalés.
- Poissons : environ 30 créatures sur ~100 visées (liste de 140 d'Arthur), chacune avec une animation propre.

## Reprise dans une nouvelle conversation

1. Lire ce fichier, puis le dernier résumé de `docs/Taches/`.
2. Ne lire `GAME_DOCUMENTATION.md` que pour trouver où se trouve un système.
3. Pour un gros fichier ou une recherche : agent `explorateur`.

Coffre Obsidian « Rob » (Start, Suivi, Abysses) : mémoire personnelle d'Arthur, hors dépôt.
