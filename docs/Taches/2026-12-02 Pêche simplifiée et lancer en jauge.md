---
date: 2026-12-02
agent: gameplay
pr: claude/project-thread-cgs3nd
---

# Pêche simplifiée, lancer en jauge, tutoriel léger

## Fait

- Lancer en jauge : maintenir le bouton « Lancer » fait osciller la jauge, relâcher lance. Le serveur mesure le temps de maintien (`CastCharge` puis `CastRequest`) et calcule la zone (`Util/CastGauge`) : Parfait x1,5, Bien x1,2, Correct x1, jamais d'échec. Jauge verticale (rouge en bas, vert en haut) : la zone parfaite est tout en haut. Largeur de zone, vitesse et bonus par canne (`Rods`). Le prompt « Pêcher » (E) lance sans jauge (x1).
- Combat sans casse brutale : tension pleine = glissade (distance perdue, tension à 0,5) ; la ligne ne cède qu'après 4 glissades. Signal 0,5 s avant le tir (déjà là) + vibration. Chiffres : `FishingConfig.fight`.
- Bouton « Aide » (client) : zone verte plus large, la prise se vide moins.
- Tutoriel : 8 étapes -> 5 (plus de menu ouvert d'office), consignes à jour avec la jauge, rappel de l'objectif au retour en cours de route, joueurs sur une étape retirée replacés (`Tutorial.movedSteps`).

## Reste à faire

- Test Studio complet (rien n'a pu être lancé dans le cloud) : jauge au doigt sur mobile, équilibrage des largeurs, combat.
- Distance du lancer (classement), réglage « Aide » sauvegardé, sons de jauge.
