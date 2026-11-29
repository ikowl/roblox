---
date: 2026-11-29
agent: Gameplay pêche
pr: Spots réservés (base : PR 12 raretés)
---

# Spots de pêche réservés (serveur à 10 joueurs)

## Fait

- Un spot (partie taguée `FishingSpot`) est réservé par le serveur au lancer et libéré à la fin de la prise, à la fuite du poisson, à l'éloignement ou au départ du joueur.
- Attribut `Occupant` (UserId) sur le spot, prompt grisé « Occupé » pour les autres, message clair si on essaie quand même (le serveur refuse).
- Aucun changement au décor : la grande île et ses 14 spots viennent de la PR 9 (fil visuels), le contrat de tags est inchangé.

## Décisions prises

- Logique dans FishingService, sans nouveau service : c'est la même session de pêche.
- Le nombre de joueurs (10) se règle dans Studio : Game Settings > Players > Max Players = 10. Rojo ne le pose pas.

## Reste à faire / pour la tâche suivante

- Test à plusieurs (Studio : Test > Clients and Servers, 2 joueurs sur le même spot).
- Idée : afficher « libre / occupé » au-dessus des spots (fil UI) et téléporter un joueur sur un spot libre.
