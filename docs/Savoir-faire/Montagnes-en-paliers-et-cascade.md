# Montagnes en paliers, cascade décalée, arbres à couronne

Technique : `LowPoly.cliff`, `LowPoly.waterfall`, `LowPoly.tree` (voir `src/shared/Art/LowPoly.luau`).

- **Montagne** (8 pièces) : trois étages de roche qui reculent vers +Z (la face avant regarde -Z, vers le centre de l'île),
  chacun légèrement tourné ; un replat d'herbe sur le devant de chaque étage ; une cale (WedgePart) en rampe devant, une sur le flanc.
  Elle renvoie le CFrame du sommet et celui du premier replat : on y plante des pins. Un seul gros bloc droit se lit comme un mur,
  trois étages décalés se lisent comme du relief, pour 4 pièces de plus.
- **Mur plein** (`cliffWall`) : sert à adosser la cascade (elle a besoin d'une face plate). À tourner de `math.pi` pour que
  sa face avant regarde le centre.
- **Cascade** : chute centrale en deux nappes (corniche à mi-hauteur, la nappe du bas est plus en avant), deux chutes latérales
  plus basses sur leurs propres corniches, écume sur chaque lèvre et au pied, bassin en deux bleus, pierres, brume.
  Les reflets sont des filets d'écume dont la transparence oscille (4 tweens en tout).
- **Arbre feuillu** (8 pièces) : couronne de cinq cubes penchés dont un plus sombre en bas et un plus clair en haut, plus une cale
  au sommet ; la couleur (vert, rose, orange, rouge) est un simple paramètre.
- **Lac lisible du dessus** : eau à 0,86 de transparence par couche (quatre couches empilées donnent un centre foncé mais
  un fond visible), plateaux de sable ocre, pierre bleu-vert puis bleu nuit, décor du fond en couleurs claires et gros (échelle 1,4 à 1,9).
- Repères invisibles (ShopLot, NpcLot) : Transparency 1 en toutes circonstances, on garde les parts et les attributs.
