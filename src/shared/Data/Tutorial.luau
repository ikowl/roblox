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
			objective = "Parle au Capitaine Mérou",
			complete = "talk",
			target = "npc:Captain",
			lines = {
				"Ahoy, matelot ! Bienvenue dans la Baie des débuts.",
				"Ici, on pêche, on remplit son aquarium, et on vend sa pêche pour s'équiper.",
				"Je vais te montrer. Tu pourras passer le tutoriel quand tu veux.",
			},
		},
		{
			id = "Catch",
			npc = "Captain",
			objective = "Pêche ta première prise au bout du ponton",
			complete = "catch",
			target = "tag:FishingSpot",
			lines = {
				"Va au bout du ponton et approche-toi d'un cercle bleu : c'est un point de pêche.",
				"Appuie sur la touche affichée pour lancer, puis attends que ça morde.",
				"Quand ça mord, maintiens le clic (ou l'écran) pour garder le poisson dans la zone verte !",
			},
		},
		{
			id = "Bag",
			npc = "Captain",
			objective = "Ouvre ton aquarium",
			complete = "ui",
			menu = "Inventory",
			target = "menu:Inventory",
			lines = {
				"Belle prise ! Tout ce que tu pêches va dans ton aquarium.",
				"Ouvre-le avec le bouton Aquarium, à droite de l'écran.",
			},
		},
		{
			id = "Sell",
			npc = "Margot",
			objective = "Vends ta pêche au comptoir de Margot",
			complete = "sell",
			target = "tag:Merchant",
			lines = {
				"Le Capitaine m'envoie un client ? Viens à mon comptoir, sur la plage.",
				"Je t'achète tout ton poisson d'un coup. Les gros et les rares valent plus cher !",
			},
		},
		{
			id = "Shop",
			npc = "Hector",
			objective = "Achète des appâts dans la boutique",
			complete = "buyBait",
			target = "menu:Shop",
			lines = {
				"Des pièces en poche ? Les appâts font mordre plus vite et attirent les poissons rares.",
				"Ouvre la Boutique et prends quelques vers. Un appât est utilisé à chaque lancer.",
			},
		},
		{
			id = "Codex",
			npc = "Captain",
			objective = "Ouvre le codex",
			complete = "ui",
			menu = "Codex",
			target = "menu:Codex",
			lines = {
				"Chaque nouvelle espèce s'inscrit dans ton codex, avec ton record de poids.",
				"Ouvre-le pour voir ce qui se cache encore dans la baie...",
			},
		},
		{
			id = "Classes",
			npc = "Captain",
			objective = "Découvre les classes",
			complete = "ui",
			menu = "Classes",
			target = "menu:Classes",
			lines = {
				"Dernière chose : ta classe. Elle change ta façon de pêcher.",
				"Tu commences Pêcheur. D'autres classes s'ouvrent quand tu montes de niveau.",
			},
		},
		{
			id = "Reward",
			npc = "Captain",
			objective = "Retourne voir le Capitaine Mérou",
			complete = "talk",
			target = "npc:Captain",
			lines = {
				"Tu as tout compris, matelot ! Voici de quoi bien démarrer.",
				"Au restaurant, à l'est du village, tu peux cuisiner tes prises en sushis : ils valent bien plus cher !",
				"Quand tu seras prêt, vise les crates d'Hector... et le Vieux Brochet. Bonne pêche !",
			},
		},
	} :: { Step },
}

return Tutorial
