--!strict
-- Service du soir au restaurant : durée, arrivée des clients, paiement et réputation.
-- Tous les chiffres sont des valeurs de départ, à régler par l'agent d'équilibrage.

return {
	serviceSeconds = 120,
	-- Plus aucun client ne arrive pendant les dernières secondes du service.
	noSpawnLastSeconds = 25,
	-- Temps de marche entre la porte et la chaise (le client n'est servable qu'une fois assis).
	walkSeconds = 3,
	-- Patience d'un client une fois assis, en secondes (multipliée par le type de client).
	patienceSeconds = 40,

	-- Nombre de clients en même temps : baseSeats + (niveau - 1), au plus maxSeats.
	-- Doit rester inférieur ou égal au nombre de chaises du décor (Worlds/Restaurant.luau).
	baseSeats = 2,
	maxSeats = 6,
	-- Délai entre deux arrivées ; divisé par (1 + 0,15 x (niveau - 1)).
	spawnInterval = { min = 7, max = 12 },

	-- Un client paye le prix du plat x serviceMultiplier (le restaurant paye mieux que le comptoir),
	-- plus un pourboire jusqu'à maxTipRate du prix s'il est servi tout de suite.
-- Garder ces deux nombres bas : les recettes (Recipes.luau) donnent déjà un gros bonus de cuisine.
	serviceMultiplier = 1.25,
	maxTipRate = 0.3,
	-- Chance qu'un client commande un plat que le joueur a en stock (sinon, une recette au hasard).
	stockedOrderChance = 0.75,

	-- Réputation : points à atteindre pour chaque niveau (niveau 1 = 0 point).
	reputationLevels = { 0, 100, 300, 700, 1500 },
	reputation = {
		served = 10,
		qualityBonus = 5, -- en plus si la qualité du plat atteint qualityThreshold
		qualityThreshold = 1.2,
		angry = -8, -- un client parti sans être servi
	},
	xpPerServed = 6,
}
