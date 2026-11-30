---
date: 2026-11-30
agent: gameplay peche / interface
pr: claude/project-thread-taklz1
---

# Tutoriel refait (lot 1)

## Fait
- `Data/Tutorial.luau` : 8 étapes « ouvre tel menu » remplacées par 5 étapes d'action (canne, premier poisson, vente, appât, départ), répliques de 2 lignes max, ton propre à chaque PNJ. Plus d'étape « ouvre un menu » (aquarium, codex, classes découverts plus tard).
- La canne et l'accueil du Capitaine sont intégrés à l'étape « Catch » (plus de dialogue à passer avant de pêcher) ; `tutorialStep` démarre à `Catch`.

## Décisions
- Premier poisson visé en moins de 20 s ; classes et cuisine repoussées à la grande île.

## Suite (lots suivants, non faits)
- Séquence d'arrivée (travelling, titre), bulles au-dessus des PNJ, traînée lumineuse au sol, première prise garantie.
- PNJ refaits dans un style cohérent (voir fil décor de l'île).
- « Embarquer » refusé par le serveur tant que le tutoriel n'est pas fini (fait dans Island.luau). Retour visuel (prompt grisé) à ajouter.
- Aquarium et codex qui s'illuminent seuls. Test Studio non fait.
