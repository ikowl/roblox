--!strict
-- Paliers de profondeur du lac, du plus clair au plus foncé (GDD : « Le lac en paliers de profondeur »).
-- L'ordre de la liste est l'ordre de descente. Noms provisoires, à valider par Arthur.
-- Pour descendre au palier N+1 : battre le boss du palier N (voir Bosses.luau) ET avoir une canne
-- de tier >= requiredRodTier (Rods.luau). L'id du palier 1 reste « StarterBay » (prises et sauvegardes existantes).
-- Les paliers `enabled = false` n'ont pas encore de prises ni de décor.

export type World = {
	id: string,
	name: string,
	depth: number, -- 1 = surface, 10 = fond connu
	requiredRodTier: number, -- tier minimal de la canne pour pêcher ici (Rods.luau)
	bossId: string?, -- gardien du palier (Bosses.luau) ; nil = pas encore conçu
	ambiance: string,
	enabled: boolean,
}

local Worlds: { World } = {
	{ id = "StarterBay", name = "Les Hauts-Fonds", depth = 1, requiredRodTier = 1, bossId = "OldPike", ambiance = "eau claire, sable, nénuphars", enabled = true },
	{ id = "Seagrass", name = "L'Herbier", depth = 2, requiredRodTier = 2, bossId = nil, ambiance = "prairies d'algues, petits poissons", enabled = false },
	{ id = "Reef", name = "Le Récif", depth = 3, requiredRodTier = 3, bossId = nil, ambiance = "coraux colorés", enabled = false },
	{ id = "KelpForest", name = "La Forêt de varech", depth = 4, requiredRodTier = 4, bossId = nil, ambiance = "grandes algues, lumière filtrée", enabled = false },
	{ id = "BlueCaves", name = "Les Grottes bleues", depth = 5, requiredRodTier = 5, bossId = nil, ambiance = "cavernes, reflets", enabled = false },
	{ id = "SunkenRuins", name = "Les Ruines englouties", depth = 6, requiredRodTier = 6, bossId = nil, ambiance = "épaves, coffres, statues", enabled = false },
	{ id = "CrystalGarden", name = "Le Jardin de cristal", depth = 7, requiredRodTier = 7, bossId = nil, ambiance = "cristaux lumineux", enabled = false },
	{ id = "LavaVents", name = "Les Cheminées de lave", depth = 8, requiredRodTier = 8, bossId = nil, ambiance = "roche volcanique, chaleur", enabled = false },
	{ id = "MidnightZone", name = "La Zone de minuit", depth = 9, requiredRodTier = 9, bossId = nil, ambiance = "noir, créatures lumineuses", enabled = false },
	{ id = "Trench", name = "La Fosse", depth = 10, requiredRodTier = 10, bossId = nil, ambiance = "fond connu, gardien final (pour l'instant)", enabled = false },
}

return Worlds
