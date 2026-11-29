# Crates

Source de vérité : `src/shared/Data/Crates.luau`. Les taux sont **toujours affichés** aux joueurs.

| Crate | Obtention | Contenu |
| --- | --- | --- |
| Crate en bois | Pièces | Appâts, petits bonus |
| Crate de capitaine | Pièces | Cannes, moulinets, appâts rares |
| Crate de monde | Clé pêchée dans un monde | Équipement du monde |
| Crate cosmétique | Robux ou événement | Skins, bateaux, effets de lancer |
| Crate d'événement | Événement limité | Objets exclusifs |

## Règles techniques

- Le tirage se fait **côté serveur** avec `Util/WeightedRandom`.
- Le paiement et l'ajout de la récompense se font dans la même mise à jour de données (`DataService.update`), jamais en deux temps.
- ProfileStore verrouille la session du joueur : un même compte ne peut pas être chargé sur deux serveurs, ce qui empêche la duplication.
