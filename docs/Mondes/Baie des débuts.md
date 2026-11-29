---
id: StarterBay
niveau: 1
---

# Baie des débuts

- **Ambiance** : Village de pêcheurs, eau claire
- **Prises signature** : Sardine, perche, crabe
- **Boss** : Le Vieux Brochet

Prises et prix : `src/shared/Data/Catches.luau` (filtre `world = "StarterBay"`).

## Décor (généré dans `src/server/Worlds/StarterBay.luau`)

- Île ronde avec plage en pente, haut-fond turquoise, colline, rochers sur le rivage.
- Phare rayé rouge et blanc **éteint** sur la pointe rocheuse (attribut `Lit = false` sur la lampe : future quête).
- Village : deux cabanes, feu de camp, séchoir à poissons, tonneaux, caisses, lanternes, barque amarrée.
- Statue du Vieux Brochet ; son ombre rôde sous l'eau.
- Lumière de fin d'après-midi dorée (`Worlds/Ambience.luau`). Dans Studio : Lighting > Technology = Future.
