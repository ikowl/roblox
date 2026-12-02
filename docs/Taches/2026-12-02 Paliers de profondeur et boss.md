---
date: 2026-12-02
agent: gameplay
pr: claude/project-thread-vjpmjb
---

# Paliers de profondeur et boss Vieux Brochet

## Fait

- `Data/Worlds` : 10 paliers (noms provisoires du GDD). Palier 1 garde l'id `StarterBay`. Seul le palier 1 est `enabled` (pas encore de prises ni de décor pour les autres).
- Accès : `unlockedWorlds[palier]` (ajouté en battant le boss du palier au-dessus) ET `Rods.tier >= requiredRodTier`. Tiers actuels : bambou 1, fibre 2, carbone 3 ; les paliers 4 à 10 exigent des cannes qui n'existent pas encore.
- Duel du Vieux Brochet (`Data/Bosses`, `Data/BossConfig`, `Services/BossService`, `Controllers/BossController`, `UI/BossDuel`) : 3 phases, chacune = annonce d'attaque puis combat « zone verte » (même geste que la pêche, rien ne casse) ; barre de vie qui baisse avec la prise ; coup spécial à la phase 3 (un appui pendant que le boss saute). Phases gagnées gardées en mémoire du serveur ; après 2 échecs, aide croissante (zone plus grande, boss plus lent, délais plus longs). Bouton « Fuir ». Récompense : pièces, XP, palier 2 ouvert.
- Bouton « Défier » près d'un point de pêche du palier : aucun changement dans `Worlds/` (le décor est dans un autre fil).

## Reste à faire

- Test Studio complet (rien n'a pu être lancé dans le cloud) : équilibrage des 3 phases, bouton « Défier » sur mobile, enchaînement des états du serveur.
- Pas encore : trophée pour l'aquarium, cosmétique unique, amis qui retirent de la vie, combat de revanche, boss des paliers 2 à 10, phases acquises sauvegardées entre deux parties.
- Prises, décor et cannes des paliers 2 à 10.
