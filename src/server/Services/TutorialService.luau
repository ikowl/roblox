--!strict
-- Tutoriel de début de partie (étapes : Data/Tutorial.luau) et dialogues des PNJ.
--
-- Le serveur garde l'étape en cours dans PlayerData.tutorialStep et vérifie lui-même les étapes
-- qui ont de la valeur (prise, vente, achat). Seules les étapes « talk » (après un dialogue avec le
-- bon PNJ) et « ui » (ouvrir un menu) sont validées à la demande du client.
-- La récompense de fin n'est donnée qu'une fois, au passage à l'étape finale.

local Players = game:GetService("Players")
local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Tutorial = require(Shared.Data.Tutorial)
local Npcs = require(Shared.Data.Npcs)
local Lookup = require(Shared.Data.Lookup)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)
local Guides = require(script.Parent.Parent.Worlds.Guides)

local TutorialService = {}

-- Combien de temps un dialogue reste valable pour valider une étape « talk ».
local TALK_WINDOW = 120

type Baseline = { coins: number, baits: number, inventory: number }

local baselines: { [Player]: Baseline } = {}
local lastTalk: { [Player]: { npc: string, at: number } } = {}

local stepIndex: { [string]: number } = {}
for i, step in Tutorial.steps do
	stepIndex[step.id] = i
end

local function countBaits(baits: { [string]: number }): number
	local total = 0
	for _, n in baits do
		total += n
	end
	return total
end

local function snapshot(data: any): Baseline
	return { coins = data.coins, baits = countBaits(data.baits), inventory = #data.inventory }
end

local function currentStep(data: any): Tutorial.Step?
	local i = stepIndex[data.tutorialStep]
	return if i then Tutorial.steps[i] else nil
end

local function giveReward(player: Player)
	local reward = Tutorial.reward
	DataService.update(player, "coins", function(coins)
		return coins + reward.coins
	end)
	DataService.update(player, "baits", function(baits)
		for baitId, n in reward.baits do
			baits[baitId] = (baits[baitId] or 0) + n
		end
		return baits
	end)
end

-- Passe à l'étape suivante (ou termine), puis vérifie tout de suite la nouvelle étape.
local function advance(player: Player, fromId: string)
	local data = DataService.get(player)
	if not data or data.tutorialStep ~= fromId then
		return
	end
	local i = stepIndex[fromId]
	local nextStep = Tutorial.steps[i + 1]
	local bonus = Tutorial.steps[i].bonusCoins
	if nextStep then
		DataService.update(player, "tutorialStep", function()
			return nextStep.id
		end)
		baselines[player] = snapshot(data)
		-- Bonus versé APRÈS le changement d'étape et la nouvelle base : sinon la vente se revalide en boucle.
		if bonus then
			DataService.update(player, "coins", function(coins)
				return coins + bonus
			end)
			baselines[player] = snapshot(data)
		end
	else
		DataService.update(player, "tutorialStep", function()
			return Tutorial.doneId
		end)
		giveReward(player)
		baselines[player] = nil
	end
end

-- Vérifie les étapes que le serveur valide seul.
local function check(player: Player)
	local data = DataService.get(player)
	local base = baselines[player]
	if not data or not base then
		return
	end
	local step = currentStep(data)
	if not step then
		return
	end
	-- Les appâts utilisés en pêchant ne comptent pas contre le joueur : on suit le stock minimal.
	local baitCount = countBaits(data.baits)
	if baitCount < base.baits then
		base.baits = baitCount
	end
	local done = (step.complete == "catch" and #data.inventory > base.inventory)
		or (step.complete == "sell" and data.coins > base.coins)
		or (step.complete == "buyBait" and countBaits(data.baits) > base.baits)
	if done then
		advance(player, step.id)
	end
end

local function onTalk(player: Player, npcId: string)
	lastTalk[player] = { npc = npcId, at = os.clock() }
	Remotes.event("NpcTalk"):FireClient(player, npcId)
end

local function onAdvance(player: Player, stepId: unknown): boolean
	local data = DataService.get(player)
	if not data or typeof(stepId) ~= "string" or data.tutorialStep ~= stepId then
		return false
	end
	local step = currentStep(data)
	if not step then
		return false
	end
	if step.complete == "ui" then
		advance(player, step.id)
		return true
	elseif step.complete == "talk" then
		local talk = lastTalk[player]
		if talk and talk.npc == step.npc and os.clock() - talk.at < TALK_WINDOW then
			advance(player, step.id)
			return true
		end
	end
	return false
end

local function onSkip(player: Player): boolean
	local data = DataService.get(player)
	if not data or data.tutorialStep == Tutorial.doneId then
		return false
	end
	DataService.update(player, "tutorialStep", function()
		return Tutorial.doneId
	end)
	baselines[player] = nil
	return true
end

local function bindNpc(model: Instance)
	local npcId = model:GetAttribute("NpcId")
	local pp = model:FindFirstChild("TalkPrompt", true)
	if typeof(npcId) == "string" and pp and pp:IsA("ProximityPrompt") then
		pp.Triggered:Connect(function(player)
			onTalk(player, npcId)
		end)
	end
end

function TutorialService.start()
	-- Vérifie les données du tutoriel au démarrage (une faute de frappe plante tout de suite dans Studio).
	local npcIds = {}
	for _, npc in Npcs do
		npcIds[npc.id] = true
	end
	for _, step in Tutorial.steps do
		assert(npcIds[step.npc], `tutoriel {step.id} : PNJ inconnu {step.npc}`)
		assert(step.complete ~= "ui" or step.menu, `tutoriel {step.id} : menu manquant`)
	end
	for baitId in Tutorial.reward.baits do
		assert(Lookup.Baits[baitId], `tutoriel : appât inconnu {baitId}`)
	end

	Guides.start()
	for _, model in CollectionService:GetTagged("Npc") do
		bindNpc(model)
	end
	CollectionService:GetInstanceAddedSignal("Npc"):Connect(bindNpc)

	local function onReady(player: Player, data: any)
		-- Étape inconnue (étape retirée dans une mise à jour) : on reprend au début.
		if data.tutorialStep ~= Tutorial.doneId and not stepIndex[data.tutorialStep] then
			DataService.update(player, "tutorialStep", function()
				return Tutorial.steps[1].id
			end)
		end
		baselines[player] = snapshot(data)
	end
	DataService.playerReady:Connect(onReady)
	for _, player in Players:GetPlayers() do
		local data = DataService.get(player)
		if data and not baselines[player] then
			onReady(player, data)
		end
	end
	DataService.changed:Connect(function(player: Player, key: string)
		if key == "inventory" or key == "coins" or key == "baits" then
			check(player)
		end
	end)

	Remotes.func("TutorialAdvance").OnServerInvoke = onAdvance
	Remotes.func("TutorialSkip").OnServerInvoke = onSkip

	Players.PlayerRemoving:Connect(function(player)
		baselines[player] = nil
		lastTalk[player] = nil
	end)
end

return TutorialService
