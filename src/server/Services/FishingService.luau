--!strict
-- Pêche, côté serveur. Le serveur décide de tout : touche, prise, poids, mutation, prix.
-- Le client ne joue que le mini-jeu et dit s'il l'a réussi ; une réussite trop rapide
-- ou trop tardive est refusée.
--
-- Déroulé : prompt « Pêcher » (ou bouton « Lancer » : remote CastRequest) -> Waiting -> (délai) Bite
-- -> le client ramène (maintenir / relâcher) -> ReelResult -> Result ou Escaped.
-- Le marchand (prompt « Vendre tout ») vend tout le sac.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local MessagingService = game:GetService("MessagingService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = Shared.Data
local Rarities = require(Data.Rarities)
local Mutations = require(Data.Mutations)
local Catches = require(Data.Catches)
local FishingConfig = require(Data.FishingConfig)
local Lookup = require(Data.Lookup)
local WeightedRandom = require(Shared.Util.WeightedRandom)
local Pricing = require(Shared.Util.Pricing)
local Aquarium = require(Shared.Util.Aquarium)
local Odds = require(Shared.Util.Odds)
local Streak = require(Shared.Util.Streak)
local CastGauge = require(Shared.Util.CastGauge)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)
local ProductService = require(script.Parent.ProductService)
local AbilityService = require(script.Parent.AbilityService)
local CompanionService = require(script.Parent.CompanionService)
local SirenService = require(script.Parent.SirenService)
local LeaderboardService = require(script.Parent.LeaderboardService)

local FishingService = {}

local GLOBAL_TOPIC = "AbyssesRareCatch"

-- Série de prises réussies par joueur (en mémoire seulement).
local streaks: { [Player]: number } = {}

local function setStreak(player: Player, count: number, broke: boolean)
	streaks[player] = count
	Remotes.event("StreakChanged"):FireClient(player, count, Streak.multiplier(count), broke)
end

function FishingService.streak(player: Player): number
	return streaks[player] or 0
end

-- 1000000 -> "1 000 000"
local function groupDigits(n: number): string
	local text = tostring(math.floor(n))
	local grouped = text:reverse():gsub("(%d%d%d)", "%1 "):reverse()
	return (grouped:gsub("^ ", ""))
end

type Session = {
	id: number,
	state: "Waiting" | "Bite",
	spot: BasePart,
	worldId: string,
	luck: number,
	biteAt: number,
	assisted: boolean,
	reelParams: { [string]: any }?,
	bobber: BasePart,
	rod: Model?,
}

local sessions: { [Player]: Session } = {}
-- Début du maintien du lancer en jauge (heure serveur) : le serveur calcule lui-même la zone au relâché.
local charging: { [Player]: { spot: BasePart, at: number } } = {}
local lastCast: { [Player]: number } = {}
-- Joueur occupé ailleurs (duel de boss) : pas de lancer.
local busy: { [Player]: boolean } = {}
local nextSessionId = 0
local rng = Random.new()

-- Duel de boss en cours : le joueur ne peut pas lancer.
function FishingService.setBusy(player: Player, value: boolean)
	busy[player] = if value then true else nil
end

-- Vrai si le joueur a une ligne à l'eau.
function FishingService.isFishing(player: Player): boolean
	return sessions[player] ~= nil
end

local function send(player: Player, state: string, payload: any?)
	Remotes.event("FishingState"):FireClient(player, state, payload)
end

local function classOf(data: any): any
	return Lookup.Classes[data.classId] or Lookup.Classes.Angler
end

-- Un spot n'accueille qu'un pêcheur à la fois (attribut Occupant = UserId). Sur un serveur à 10 joueurs,
-- chacun a ainsi sa place ; le prompt est grisé « Occupé » pour les autres.
local function setOccupant(spot: BasePart, player: Player?)
	spot:SetAttribute("Occupant", if player then player.UserId else nil)
	local pp = spot:FindFirstChildWhichIsA("ProximityPrompt")
	if pp then
		if player then
			pp:SetAttribute("FreeText", pp:GetAttribute("FreeText") or pp.ActionText)
			pp.ActionText = "Occupé"
			pp.Enabled = false
		else
			pp.ActionText = (pp:GetAttribute("FreeText") :: string?) or pp.ActionText
			pp.Enabled = true
		end
	end
end

local function endSession(player: Player)
	local session = sessions[player]
	sessions[player] = nil
	if session then
		if session.spot.Parent then
			setOccupant(session.spot, nil)
		end
		if session.bobber then
			session.bobber:Destroy()
		end
		if session.rod then
			session.rod:Destroy()
		end
	end
end

-- Canne tenue en main pendant la session (en plus de la ligne). Renvoie le modèle et l'attachement du bout.
local function makeRod(player: Player): (Model?, Attachment?)
	local character = player.Character
	local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	if not hand or not hand:IsA("BasePart") then
		return nil, nil
	end
	local model = Instance.new("Model")
	model.Name = "HeldRod"
	local handle = Instance.new("Part")
	handle.Name = "Handle"
	handle.Size = Vector3.new(0.18, 0.18, 4.2)
	handle.Color = Color3.fromRGB(150, 105, 60)
	handle.Material = Enum.Material.Wood
	handle.CanCollide = false
	handle.Massless = true
	handle.Parent = model
	local grip = Instance.new("Part")
	grip.Name = "Grip"
	grip.Size = Vector3.new(0.26, 0.26, 1)
	grip.Color = Color3.fromRGB(60, 45, 40)
	grip.CanCollide = false
	grip.Massless = true
	grip.CFrame = handle.CFrame * CFrame.new(0, 0, 1.6)
	grip.Parent = model
	local gripWeld = Instance.new("WeldConstraint")
	gripWeld.Part0 = handle
	gripWeld.Part1 = grip
	gripWeld.Parent = grip
	local tip = Instance.new("Attachment")
	tip.Name = "Tip"
	tip.Position = Vector3.new(0, 0, -2.1)
	tip.Parent = handle
	model.PrimaryPart = handle
	-- Le manche dans la paume, la canne qui pointe devant le joueur.
	model:PivotTo(hand.CFrame * CFrame.new(0, -0.3, -1.5))
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = hand
	weld.Part1 = handle
	weld.Parent = handle
	model.Parent = player.Character
	return model, tip
end

local function makeBobber(player: Player, position: Vector3, tip: Attachment?): BasePart
	local bobber = Instance.new("Part")
	bobber.Name = `Bobber_{player.Name}`
	bobber.Shape = Enum.PartType.Ball
	bobber.Size = Vector3.new(0.8, 0.8, 0.8)
	bobber.Color = Color3.fromRGB(230, 50, 50)
	-- Cosmétique de bouchon équipé (aucun effet sur le gameplay).
	local data = DataService.get(player)
	local cosmetic = data and Lookup.Cosmetics[data.equippedBobber]
	if cosmetic then
		bobber.Color = cosmetic.color
		if cosmetic.neon then
			bobber.Material = Enum.Material.Neon
		end
	end
	bobber.Anchored = true
	bobber.CanCollide = false
	bobber.Position = position + Vector3.new(0, 0.3, 0)
	bobber.Parent = workspace

	-- Ligne entre la main du joueur et le bouchon.
	local character = player.Character
	local hand = character and (character:FindFirstChild("RightHand") or character:FindFirstChild("Right Arm"))
	if tip or hand then
		local a0 = tip or Instance.new("Attachment")
		if not tip and hand then
			a0.Parent = hand
		end
		local a1 = Instance.new("Attachment")
		a1.Parent = bobber
		local beam = Instance.new("Beam")
		beam.Attachment0 = a0
		beam.Attachment1 = a1
		beam.Width0 = 0.05
		beam.Width1 = 0.05
		beam.Color = ColorSequence.new(Color3.fromRGB(240, 240, 240))
		beam.FaceCamera = true
		beam.Parent = bobber
		bobber.Destroying:Connect(function()
			if not tip then
				a0:Destroy()
			end
		end)
	end
	return bobber
end

-- Tire une prise du monde. Chaque prise pèse le poids de sa rareté, partagé entre les prises
-- de cette rareté ; la chance favorise les raretés hautes (Odds.boost, plafonné).
local function rollCatch(worldId: string, luck: number, treasureMultiplier: number): any
	local pool = {}
	local perRarity: { [string]: number } = {}
	for _, catch in Catches do
		if catch.world == worldId then
			table.insert(pool, catch)
			perRarity[catch.rarity] = (perRarity[catch.rarity] or 0) + 1
		end
	end
	return WeightedRandom.pick(pool, function(catch)
		local rarity = Rarities[catch.rarity]
		local w = rarity.weight * Odds.boost(rarity.order, luck) / perRarity[catch.rarity]
		if catch.kind == "Treasure" then
			w *= treasureMultiplier
		end
		return w
	end, rng)
end

-- goldenMultiplier : bénédiction « Écailles dorées » (x chance de la mutation Dorée).
local function rollMutation(goldenMultiplier: number): string?
	for _, mutation in Mutations do
		local chance = if mutation.id == "Golden" then mutation.chance * goldenMultiplier else mutation.chance
		if rng:NextNumber() < chance then
			return mutation.id
		end
	end
	return nil
end

local function onCast(player: Player, spot: BasePart, held: number?)
	local data = DataService.get(player)
	if not data or sessions[player] or busy[player] then
		return
	end
	if os.clock() - (lastCast[player] or 0) < FishingConfig.castCooldown then
		return
	end
	if #data.inventory >= Aquarium.capacity(data.aquariumLevel) then
		send(player, "Message", "Ton aquarium est plein : cuisine ou vends tes prises, ou agrandis-le.")
		return
	end
	local occupant = spot:GetAttribute("Occupant") :: number?
	if occupant and occupant ~= player.UserId then
		send(player, "Message", "Ce spot est occupé : essaie un autre coin de l'île.")
		return
	end
	local worldId = spot:GetAttribute("World") :: string?
	if not worldId or not data.unlockedWorlds[worldId] then
		send(player, "Message", "Tu n'as pas encore débloqué ce palier : bats le boss du palier précédent.")
		return
	end
	local depth = Lookup.Worlds[worldId]
	local equipped = Lookup.Rods[data.equippedRodId] or Lookup.Rods.Starter
	if depth and equipped.tier < depth.requiredRodTier then
		send(player, "Message", "Ta canne est trop faible pour ce palier : améliore-la.")
		return
	end
	lastCast[player] = os.clock()

	local rod = Lookup.Rods[data.equippedRodId] or Lookup.Rods.Starter
	local class = classOf(data)
	local luck = rod.luck * (class.passive.luckMultiplier or 1) * ProductService.multiplier(player, "luck") * AbilityService.multiplier(player, "luckMultiplier") * CompanionService.multiplier(player, "luckMultiplier") * SirenService.multiplier(player, "luckMultiplier")
	local lureSpeed = rod.lureSpeed

	-- Lancer en jauge : zone atteinte au relâché (sans jauge, ex. prompt : zone « correct », ×1).
	local zone = "correct"
	if held then
		zone = CastGauge.zone(CastGauge.position(math.min(held, FishingConfig.cast.maxHold), rod), rod)
	end
	-- Première prise : jamais d'échec, au moins « bien ».
	if next(data.codex) == nil and zone == "correct" then
		zone = "good"
	end
	luck *= CastGauge.multiplier(zone, rod)

	-- Utilise un appât s'il en reste (le premier disponible dans l'ordre de la table).
	for baitId, count in data.baits do
		if count > 0 then
			local bait = Lookup.Baits[baitId]
			if bait then
				luck *= bait.luck
				lureSpeed *= bait.lureSpeed
				DataService.update(player, "baits", function(baits)
					baits[baitId] -= 1
					return baits
				end)
				break
			end
		end
	end

	-- Première prise : touche rapide et poisson docile.
	local assisted = next(data.codex) == nil
	local delayRange = FishingConfig.biteDelay
	local delay = if assisted then FishingConfig.assist.biteDelay else rng:NextNumber(delayRange.min, delayRange.max) / lureSpeed
	nextSessionId += 1
	local rodModel, rodTip = makeRod(player)
	local bobber = makeBobber(player, (spot:GetAttribute("BobberPosition") :: Vector3?) or spot.Position, rodTip)
	local session: Session = {
		id = nextSessionId,
		state = "Waiting",
		spot = spot,
		worldId = worldId,
		luck = luck,
		biteAt = os.clock() + delay,
		assisted = assisted,
		reelParams = nil,
		bobber = bobber,
		rod = rodModel,
	}
	sessions[player] = session
	setOccupant(spot, player)
	send(player, "Waiting", { zone = zone })

	task.delay(delay, function()
		if sessions[player] ~= session then
			return
		end
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
		if not root or (root.Position - spot.Position).Magnitude > FishingConfig.maxDistanceFromSpot then
			endSession(player)
			send(player, "Message", "Tu t'es trop éloigné : la ligne est rentrée.")
			return
		end

		local cfg = FishingConfig.fight
		local hookDifficulty = class.passive.hookDifficulty or 1
		-- Plus de contrôle (canne, classe, talents) = la tension monte moins vite.
		local control = rod.control / hookDifficulty * AbilityService.multiplier(player, "skillWidth") * SirenService.multiplier(player, "skillWidth")
		local difficulty = 1 + 0.15 * (luck - 1)
		session.state = "Bite"
		session.biteAt = os.clock()
		session.reelParams = {
			duration = FishingConfig.reelTimeout,
			biteWindow = FishingConfig.biteWindow,
			assisted = assisted,
			-- Plus de contrôle (canne, classe, talents) = zone verte plus grande.
			zoneSize = cfg.zoneSize * math.clamp(control, 0.5, 3),
			zoneSpeed = cfg.zoneSpeed * difficulty,
			pauseMin = cfg.pauseMin,
			pauseMax = cfg.pauseMax,
			cursorRise = cfg.cursorRise,
			cursorFall = cfg.cursorFall,
			fillRate = cfg.fillRate,
			drainRate = cfg.drainRate,
			startProgress = cfg.startProgress,
			assistZoneFactor = cfg.assistZoneFactor,
			assistDrainFactor = cfg.assistDrainFactor,
			assistedZoneFactor = cfg.assistedZoneFactor,
		}
		session.bobber.Position -= Vector3.new(0, 0.4, 0)
		send(player, "Bite", session.reelParams)

		task.delay(FishingConfig.biteWindow + FishingConfig.reelTimeout + 3, function()
			if sessions[player] == session then
				endSession(player)
				send(player, "Escaped")
			end
		end)
	end)
end

local function onReelResult(player: Player, success: unknown)
	local session = sessions[player]
	if not session or session.state ~= "Bite" then
		return
	end
	local elapsed = os.clock() - session.biteAt
	endSession(player)
	if success ~= true or elapsed < FishingConfig.minReelSeconds or elapsed > FishingConfig.biteWindow + FishingConfig.reelTimeout + 2 then
		if (streaks[player] or 0) > 0 then
			setStreak(player, 0, true)
		end
		send(player, "Escaped")
		return
	end

	local data = DataService.get(player)
	if not data then
		return
	end
	local class = classOf(data)
	local treasure = (class.passive.treasureMultiplier or 1) * AbilityService.multiplier(player, "treasureMultiplier") * CompanionService.multiplier(player, "treasureMultiplier")
	local catch = rollCatch(session.worldId, session.luck, treasure)
	if not catch then
		send(player, "Escaped")
		return
	end

	local item = {
		uid = HttpService:GenerateGUID(false),
		catchId = catch.id,
		weightKg = math.floor(rng:NextNumber(catch.weightKg.min, catch.weightKg.max) * 100 + 0.5) / 100,
		mutation = rollMutation(SirenService.multiplier(player, "goldenChanceMultiplier")),
		caughtAt = os.time(),
	}
	setStreak(player, (streaks[player] or 0) + 1, false)
	LeaderboardService.recordCatch(player, item.weightKg)
	local isNew = not data.codex[catch.id]
	local isRecord = item.weightKg > (data.records[catch.id] or 0)

	DataService.update(player, "inventory", function(inventory)
		table.insert(inventory, item)
		return inventory
	end)
	if isNew then
		DataService.update(player, "codex", function(codex)
			codex[catch.id] = true
			return codex
		end)
	end
	if isRecord then
		DataService.update(player, "records", function(records)
			records[catch.id] = item.weightKg
			return records
		end)
	end
	local xp = math.floor((FishingConfig.xpByRarity[catch.rarity] or 0) * (class.passive.xpMultiplier or 1) * ProductService.multiplier(player, "xp") * AbilityService.multiplier(player, "xpMultiplier") * CompanionService.multiplier(player, "xpMultiplier"))
	AbilityService.consumeUnit(player, "Catches")
	SirenService.consumeUnit(player, "Catches")
	FishingService.addXp(player, xp)

	-- « 1 chance sur N » de cette prise (mutation comprise), affichée au joueur et à tout le serveur.
	local oneIn = Odds.oneIn(catch.id, item.mutation, session.luck, treasure)
	send(player, "Result", { item = item, isNew = isNew, isRecord = isRecord, xp = xp, oneIn = oneIn })

	local rarity = Rarities[catch.rarity]
	if rarity.announce or oneIn >= FishingConfig.reveal.big then
		local mutationName = ""
		for _, m in Mutations do
			if m.id == item.mutation then
				mutationName = ` {m.name}`
			end
		end
		local mutation = mutationName
		local odds = if oneIn >= FishingConfig.reveal.badge then ` (1 chance sur {groupDigits(oneIn)}) ` else ""
		local text = `{player.DisplayName} a pêché : {catch.name}{mutation} ({rarity.name}){odds}!`
		Remotes.event("Announce"):FireAllClients(text, rarity.color)

		-- Les prises les plus rares sont annoncées dans tous les serveurs.
		if oneIn >= FishingConfig.reveal.global then
			local ok, err = pcall(function()
				MessagingService:PublishAsync(GLOBAL_TOPIC, { text = text, color = { rarity.color.R, rarity.color.G, rarity.color.B }, jobId = game.JobId })
			end)
			if not ok then
				warn("[FishingService] annonce globale impossible : " .. tostring(err))
			end
		end
	end
end

function FishingService.addXp(player: Player, amount: number)
	local data = DataService.get(player)
	if not data or amount <= 0 then
		return
	end
	local xp = data.xp + amount
	local level = data.level
	while xp >= FishingConfig.xpToNextLevel(level) do
		xp -= FishingConfig.xpToNextLevel(level)
		level += 1
	end
	DataService.update(player, "xp", function()
		return xp
	end)
	if level ~= data.level then
		DataService.update(player, "level", function()
			return level
		end)
		send(player, "Message", `Niveau {level} !`)
	end
end

-- Vend tout le poisson cru de l'aquarium. Renvoie le total gagné.
function FishingService.sellAll(player: Player): number
	local data = DataService.get(player)
	if not data or #data.inventory == 0 then
		return 0
	end
	local class = classOf(data)
	local total = 0
	for _, item in data.inventory do
		total += Pricing.catchValue(item)
	end
	total = math.floor(total * Streak.multiplier(streaks[player] or 0) * FishingConfig.rawSellMultiplier * (class.passive.sellMultiplier or 1) * ProductService.multiplier(player, "sell") * AbilityService.multiplier(player, "sellMultiplier") * CompanionService.multiplier(player, "sellMultiplier"))
	-- Vider le sac et créditer dans la même étape serveur, sans attente entre les deux.
	DataService.update(player, "inventory", function()
		return {}
	end)
	DataService.update(player, "coins", function(coins)
		return coins + total
	end)
	AbilityService.consumeUnit(player, "Sale")
	return total
end

local function bindSpot(spot: Instance)
	if not spot:IsA("BasePart") then
		return
	end
	local pp = spot:FindFirstChildWhichIsA("ProximityPrompt")
	if pp then
		pp.Triggered:Connect(function(player)
			onCast(player, spot)
		end)
	end
end

local function bindMerchant(counter: Instance)
	local pp = counter:FindFirstChildWhichIsA("ProximityPrompt")
	if pp then
		pp.Triggered:Connect(function(player)
			local total = FishingService.sellAll(player)
			if total > 0 then
				send(player, "Message", `Vendu pour {total} pièces.`)
			else
				send(player, "Message", "Ton aquarium est vide.")
			end
		end)
	end
end

-- Lancer depuis le bouton « Lancer » du client : le serveur vérifie le spot et la distance.
local function onCastCharge(player: Player, spot: unknown)
	if typeof(spot) == "Instance" and spot:IsA("BasePart") and CollectionService:HasTag(spot, "FishingSpot") then
		charging[player] = { spot = spot, at = os.clock() }
	end
end

local function onCastRequest(player: Player, spot: unknown)
	if typeof(spot) ~= "Instance" or not spot:IsA("BasePart") or not CollectionService:HasTag(spot, "FishingSpot") then
		return
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or (root.Position - spot.Position).Magnitude > FishingConfig.castButtonDistance + 4 then
		return
	end
	-- Temps de maintien mesuré par le serveur (nil si pas de maintien : zone « correct »).
	local charge = charging[player]
	charging[player] = nil
	local held = if charge and charge.spot == spot then os.clock() - charge.at else nil
	onCast(player, spot, held)
end

function FishingService.start()
	-- Annonces venues des autres serveurs (le serveur d'origine a déjà annoncé en local).
	task.spawn(function()
		local ok, err = pcall(function()
			MessagingService:SubscribeAsync(GLOBAL_TOPIC, function(message)
				local data = message.Data :: any
				if type(data) ~= "table" or data.jobId == game.JobId or type(data.text) ~= "string" then
					return
				end
				local c = data.color
				local color = if type(c) == "table" then Color3.new(c[1], c[2], c[3]) else nil
				Remotes.event("Announce"):FireAllClients(data.text, color)
			end)
		end)
		if not ok then
			warn("[FishingService] MessagingService indisponible : " .. tostring(err))
		end
	end)

	for _, spot in CollectionService:GetTagged("FishingSpot") do
		bindSpot(spot)
	end
	CollectionService:GetInstanceAddedSignal("FishingSpot"):Connect(bindSpot)
	for _, counter in CollectionService:GetTagged("Merchant") do
		bindMerchant(counter)
	end
	CollectionService:GetInstanceAddedSignal("Merchant"):Connect(bindMerchant)

	Remotes.event("ReelResult").OnServerEvent:Connect(onReelResult)
	Remotes.event("CastCharge").OnServerEvent:Connect(onCastCharge)
	Remotes.event("CastRequest").OnServerEvent:Connect(onCastRequest)

	Players.PlayerRemoving:Connect(function(player)
		endSession(player)
		charging[player] = nil
		lastCast[player] = nil
		busy[player] = nil
		streaks[player] = nil
	end)
end

return FishingService
