---
date: 2026-11-29
agent: Gameplay pêche
pr: Clients du restaurant posés sur le plancher
---

# Clients du restaurant posés sur le plancher

## Fait

- Le chemin des clients part maintenant du dessus de la pièce `Floor` du restaurant (et plus de la porte, restée trop basse).
- Le pivot du modèle d'un client n'est pas à ses pieds : l'écart est mesuré une fois (`GetBoundingBox`) et ajouté à chaque position, donc les pieds touchent le chemin.

## Décisions prises

- Pas de valeur de hauteur écrite en dur : tout suit le plancher et le modèle.
- Assis : les jambes restent 1 stud sous le plancher, comme avant.

## Reste à faire / pour la tâche suivante

- Test Studio : clients visibles en entier à l'arrivée, assis et au départ.
