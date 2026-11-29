--!strict
-- Réglages de l'aquarium et de la cuisine.

return {
	-- Capacité de l'aquarium par niveau, et prix pour passer au niveau suivant.
	aquariumCapacity = { 20, 35, 50, 75, 100 },
	aquariumUpgradePrice = { 300, 1200, 4000, 12000 },

	-- Mini-jeu : un curseur va et vient, on appuie quand il est dans la cible.
	gesture = {
		cursorSpeed = 1.1, -- allers-retours par seconde (x1,15 à chaque geste)
		targetWidth = 0.18, -- fraction de la barre
		timeoutSeconds = 4, -- par geste ; au-delà, le geste vaut 0
	},
	-- En dessous de ce temps par geste, le résultat est refusé (anti-triche).
	minSecondsPerGesture = 0.35,
	-- Qualité du plat selon la note (0 à 1) : de minQuality à maxQuality.
	minQuality = 0.5,
	maxQuality = 1.5,
	-- Nombre max de plats prêts en attente de vente.
	maxDishes = 30,
}
