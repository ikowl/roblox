--!strict
-- PNJ de la Baie des débuts. Leur modèle est construit par Worlds/Guides.luau.
--
-- anchor : où poser le PNJ. "Spawn" = premier SpawnLocation, sinon le tag CollectionService indiqué
-- (par exemple "Merchant"). offset est en studs, dans le repère de l'ancre ; le PNJ regarde vers lookAt
-- (même repère). Le PNJ est posé au sol par un rayon vers le bas.
-- action : menu ouvert par le bouton du dialogue ("Shop", "Crates", "Classes", "Codex", "Inventory").

export type Npc = {
	id: string,
	name: string,
	title: string,
	anchor: string,
	offset: Vector3,
	lookAt: Vector3,
	skin: Color3,
	shirt: Color3,
	pants: Color3,
	lines: { string }, -- répliques hors tutoriel, une au hasard
	action: string?,
	actionLabel: string?,
}

local Npcs: { Npc } = {
	{
		id = "Captain",
		name = "Capitaine Mérou",
		title = "Guide de la baie",
		anchor = "Spawn",
		offset = Vector3.new(7, 0, 5),
		lookAt = Vector3.new(0, 0, 0),
		skin = Color3.fromRGB(234, 184, 146),
		shirt = Color3.fromRGB(35, 60, 110),
		pants = Color3.fromRGB(60, 50, 40),
		lines = {
			"La mer récompense les patients. Et ceux qui ont un bon appât.",
			"Chaque classe pêche à sa façon. Viens me voir pour en changer.",
			"On dit que le Vieux Brochet ne mord qu'aux lancers parfaits...",
		},
		action = "Classes",
		actionLabel = "Voir les classes",
	},
	{
		id = "Margot",
		name = "Margot",
		title = "Marchande de poisson",
		anchor = "Merchant",
		offset = Vector3.new(0, 0, 2.5),
		lookAt = Vector3.new(0, 0, -5),
		skin = Color3.fromRGB(196, 140, 100),
		shirt = Color3.fromRGB(200, 70, 70),
		pants = Color3.fromRGB(240, 230, 210),
		lines = {
			"Plus le poisson est lourd, plus je paie !",
			"Une prise dorée ? Je te l'achète cinq fois plus cher.",
			"Utilise le comptoir pour me vendre tout ton poisson cru d'un coup. Cuisiné, il vaut plus !",
		},
		action = "Inventory",
		actionLabel = "Voir l'aquarium",
	},
	{
		id = "Hector",
		name = "Hector",
		title = "Boutique du port",
		anchor = "Spawn",
		offset = Vector3.new(30, 0, 13),
		lookAt = Vector3.new(0, 0, 0),
		skin = Color3.fromRGB(150, 100, 70),
		shirt = Color3.fromRGB(230, 170, 50),
		pants = Color3.fromRGB(50, 70, 60),
		lines = {
			"Cannes, appâts, crates : tout ce qu'il faut pour pêcher plus gros !",
			"La crevette attire les poissons rares. Le ver, lui, mord vite.",
			"Les taux de chaque crate sont affichés, pas de surprise.",
		},
		action = "Shop",
		actionLabel = "Ouvrir la boutique",
	},
}

return Npcs
