--!strict
-- Réglages de la sirène. Elle apparaît à heure fixe du serveur (pas de cycle jour/nuit pour l'instant :
-- « le soir » est une fenêtre de temps) et bénit chaque joueur une seule fois par visite.

return {
	cycleSeconds = 1200, -- une visite toutes les 20 minutes
	presentSeconds = 300, -- elle reste 5 minutes
	choices = 3, -- bénédictions proposées
	minDishQuality = 0.8, -- qualité minimale du plat offert
	offerTimeoutSeconds = 30, -- temps pour choisir
}
