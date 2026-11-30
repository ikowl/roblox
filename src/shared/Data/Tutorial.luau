--!strict
-- Tutoriel de début de partie : une suite d'étapes guidées par les PNJ (voir Npcs.luau).
--
-- complete : condition vérifiée par le serveur (TutorialService).
--   "talk"     parler au PNJ `npc` (les répliques `lines` s'affichent à ce moment-là)
--   "catch"    une prise de plus dans le sac
--   "sell"     des pièces en plus (vente au marchand)
--   "buyBait"  des appâts en plus (achat en boutique)
--   "ui"       ouvrir le menu `menu` (seule étape validée par le client : elle ne rapporte rien)
-- Pour les autres étapes, `lines` s'affichent quand l'étape commence.
-- target : ce que la flèche montre dans le monde ("npc:<id>" ou "tag:<tag>") ou dans l'interface ("menu:<nom>").

export type Step = {
	id: string,
	npc: string, -- qui parle
	objective: string, -- texte court du suivi d'objectif
	complete: "talk" | "catch" | "sell" | "buyBait" | "ui",
	menu: string?,
	target: string,
	lines: { string },
}

local Tutorial = {
	-- Valeur de PlayerData.tutorialStep une fois le tutoriel fini ou passé.
	doneId = "Done",
	-- Récompense de fin (pas donnée si le joueur passe le tutoriel).
	reward = { coins = 150, baits = { Shrimp = 5 } :: { [string]: number } },

	steps = {
		{
			id = "Meet",
			npc = "Captain",
			objective = "Prends la canne du Capitaine",
			complete = "talk",
			target = "npc:Captain",
			lines = {
				"Eh, la relève ! Ça mord ce matin.",
				"Tiens, prends cette canne. Le premier poisson, c'est le plus beau.",
			},
		},
		{
			id = "Catch",
			npc = "Captain",
			objective = "Pêche ton premier poisson",
			complete = "catch",
			target = "tag:FishingSpot",
			lines = {
				"Approche du cercle lumineux et lance ta ligne !",
				"Quand le « ! » apparaît, appuie vite. Puis maintiens pour ramener, et relâche quand le poisson tire.",
			},
		},
		{
			id = "Sell",
			npc = "Margot",
			objective = "Vends ta prise à Margot",
			complete = "sell",
			target = "tag:Merchant",
			lines = {
				"Oh, un beau client ! Pose ça sur mon comptoir.",
				"Plus c'est gros et rare, mieux je paie.",
			},
		},
		{
			id = "Shop",
			npc = "Hector",
			objective = "Choisis ton premier appât chez Hector",
			complete = "buyBait",
			target = "npc:Hector",
			lines = {
				"Des pièces ? Alors un bon appât, ça change tout.",
				"Prends quelques vers. Tu sentiras la différence au prochain lancer.",
			},
		},
		{
			id = "Reward",
			npc = "Captain",
			objective = "Retourne voir le Capitaine Mérou",
			complete = "talk",
			target = "npc:Captain",
			lines = {
				"Pas mal du tout, matelot. Voilà de quoi voir venir.",
				"Le bateau t'attend : la grande île et ses pêcheurs, c'est pour toi.",
			},
		},
	} :: { Step },
}

return Tutorial
