---
date: 2026-11-29
agent: mondes, art et sons
pr: claude/project-thread-sach98 (lot 5)
---

# Lot 5 : animations de nage et de prise

## Fait

- `Art/FishAnim.luau` : animation par le code. Les pièces sont reconnues par leur nom (queue, nageoires, tentacules, mâchoire) ; la queue ondule avec un retard qui augmente vers le bout, les nageoires battent, les tentacules se tordent, la mâchoire s'ouvre en mode `struggle`. Le corps ondule et se penche.
- Prise : le poisson se débat pendant le saut et le vol stationnaire, nage en replongeant.
- Ombre du Vieux Brochet : elle nage lentement.
- 14 poissons nagent en bancs sous l'eau autour de l'île (client uniquement).

## Décisions prises

- Animation côté client seulement : aucun coût réseau ni serveur.
- Un mesh Blender d'une seule pièce reçoit seulement l'ondulation du corps ; pour animer queue et mâchoire d'un boss : os (Rigify) puis AnimationTrack, à faire quand les premiers boss existent.
- Les bancs restent à plus de 78 studs du centre pour ne pas traverser les pontons.

## Reste à faire

- Tester dans Studio : fluidité (14 poissons), pièces qui plient au bon endroit pour chaque forme, bancs visibles.
- Boss animés avec os pour le lot des boss (idle, attaque, rugissement).
