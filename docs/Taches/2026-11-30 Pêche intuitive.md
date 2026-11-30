---
date: 2026-11-30
agent: gameplay pêche
pr: claude/project-thread-1xr07m
---

# Pêche en un seul bouton

## Fait

- Boucle : lancer (prompt ou gros bouton « Lancer » près d'un spot) -> attente -> touche (« ! », « RAMENER ! », 3 s) -> combat -> récupération.
- Combat : maintenir = ramener (distance), relâcher quand le poisson tire (la tension monte sinon, la ligne casse). Réglages dans `FishingConfig.fight`.
- Première prise (codex vide) : touche à 2 s, le poisson ne tire pas (`FishingConfig.assist`) : premier poisson en une douzaine de secondes.
- Canne tenue en main (serveur, visible de tous) ; poses du bras en local : lancer, attente, touche, combat, récupération (`RodPose`).
- Sons provisoires (Hook, ReelClick, PullWarn, Snap, Retrieve) à remplacer par des sons SFXMint.
- Nouveau remote `CastRequest` (validé côté serveur).

## Décisions

- Combat maintenir / relâcher plutôt que zone qui suit le doigt : une seule main sur mobile.
- Les poses du bras ne sont pas vues par les autres joueurs (pas d'animations téléversées).

## Reste à faire

- Test dans Studio et réglage (durées, position de la canne en main, boutons mobiles vs boutons de menu).
- Vrais sons ; vraies animations de canne (Animation Editor) pour que tous les voient.
- Le tutoriel doit enseigner : lancer, « ! », maintenir, relâcher quand ça tire.
