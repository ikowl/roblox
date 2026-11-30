---
date: 2026-11-30
agent: mondes, art et sons / systèmes
pr: claude/project-thread-ukljv8 (phase 2, lot 1)
---

# Phase 2, lot 1 : grande île et gabarit de terrain

## Fait

- `Data/Plots` : île de rayon 215, 14 terrains en arc (rayon 160, pas de 22°), disposition d'un terrain.
- `Worlds/Island` : terrain, place centrale (fontaine provisoire), palmiers, arbres, prompt « Embarquer » depuis la Baie.
- `Worlds/Plot` : ponton, coquille de restaurant, aquarium vitré, jardin, panneau du propriétaire.
- `PlotService` : un terrain par joueur.

## Décisions

- La grande île est à l'écart (x = 1200) pour ne pas casser le tutoriel et les spots de la Baie. Le spawn bascule avec `Plots.spawnOnNewIsland`.
- Les bâtiments sont en formes simples : ils sont le gabarit, les vrais modèles 3D viennent avec le pipeline (docs du plan de refonte).

## Reste à faire

- Test dans Studio (rien n'a pu être exécuté dans le cloud).
- Restaurant jouable par terrain (cuisine, comptoir, sièges, clients) : aujourd'hui un seul restaurant fixe dans la Baie.
- Remplacer les formes par des modèles, éclairage et eau.
