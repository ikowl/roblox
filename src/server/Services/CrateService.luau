--!strict
-- Ouverture des crates. Le tirage se fait ici, avec Util/WeightedRandom ; le client ne fait que l'animer.
-- Seules les crates payées en pièces s'ouvrent pour l'instant (clés, Robux et événements : plus tard).
--
-- Remote : OpenCrate(crateId) -> (reward | nil, message)
--   reward = { itemType, itemId, amount, refund?, pityLeft? } ; refund = pièces rendues pour un doublon ;
--   pityLeft = ouvertures avant la récompense garantie (crates avec compteur de pitié).

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local ShopConfig = require(Shared.Data.ShopConfig)
local WeightedRandom = require(Shared.Util.WeightedRandom)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)

local CrateService = {}

local rng = Random.new()
local lastOpen: { [Player]: number } = {}

local function grant(player: Player, reward: any): number?
	if reward.itemType == "Bait" then
		DataService.update(player, "baits", function(baits)
			baits[reward.itemId] = math.min((baits[reward.itemId] or 0) + reward.amount, ShopConfig.maxBaitStack)
			return baits
		end)
	elseif reward.itemType == "Coins" then
		DataService.update(player, "coins", function(coins)
			return coins + reward.amount
		end)
	elseif reward.itemType == "Rod" then
		local data = DataService.get(player) :: any
		if data.ownedRods[reward.itemId] then
			local refund = math.floor(Lookup.Rods[reward.itemId].price * ShopConfig.duplicateRodRefund)
			DataService.update(player, "coins", function(coins)
				return coins + refund
			end)
			return refund
		end
		DataService.update(player, "ownedRods", function(owned)
			owned[reward.itemId] = true
			return owned
		end)
	elseif reward.itemType == "Companion" then
		local data = DataService.get(player) :: any
		if data.companions[reward.itemId] then
			local companion = Lookup.Companions[reward.itemId]
			local refund = ShopConfig.duplicateCompanionCoins[if companion then companion.rarity else "Common"] or 0
			DataService.update(player, "coins", function(coins)
				return coins + refund
			end)
			return refund
		end
		DataService.update(player, "companions", function(companions)
			companions[reward.itemId] = true
			return companions
		end)
	elseif reward.itemType == "Cosmetic" then
		local data = DataService.get(player) :: any
		if data.cosmetics[reward.itemId] then
			-- Doublon : quelques pièces plutôt que rien.
			local cosmetic = Lookup.Cosmetics[reward.itemId]
			local refund = ShopConfig.duplicateCosmeticCoins[if cosmetic then cosmetic.rarity else "Common"] or 0
			DataService.update(player, "coins", function(coins)
				return coins + refund
			end)
			return refund
		end
		DataService.update(player, "cosmetics", function(cosmetics)
			cosmetics[reward.itemId] = true
			return cosmetics
		end)
	end
	return nil
end

-- Ajoute des crates fermées à l'inventaire du joueur (récompense journalière, achat Robux...).
function CrateService.give(player: Player, crateId: string, amount: number)
	if not Lookup.Crates[crateId] or amount <= 0 then
		return
	end
	DataService.update(player, "crates", function(crates)
		crates[crateId] = (crates[crateId] or 0) + amount
		return crates
	end)
end

-- Ouvre une crate : d'abord une de l'inventaire, sinon on la paie en pièces (crates en pièces seulement).
function CrateService.open(player: Player, crateId: unknown): (any?, string)
	local data = DataService.get(player)
	if not data or typeof(crateId) ~= "string" then
		return nil, "Crate inconnue."
	end
	local crate = Lookup.Crates[crateId :: string]
	if not crate then
		return nil, "Crate inconnue."
	end
	local inInventory = (data.crates[crate.id] or 0) > 0
	if not inInventory and crate.currency ~= "Coins" then
		return nil, if crate.currency == "Robux" then "Achète cette crate dans la boutique Premium." else "Bientôt disponible."
	end
	if os.clock() - (lastOpen[player] or -math.huge) < ShopConfig.crateCooldown then
		return nil, "Doucement, une crate à la fois !"
	end
	if not inInventory and data.coins < crate.price then
		return nil, `Il te manque {crate.price - data.coins} pièces.`
	end
	lastOpen[player] = os.clock()

	-- Compteur de pitié : après `pity` ouvertures sans grosse récompense, la suivante en donne une.
	local pool = crate.rewards
	local misses = data.crateMisses[crate.id] or 0
	if crate.pity and misses >= crate.pity - 1 then
		local tops = {}
		for _, r in crate.rewards do
			if r.top then
				table.insert(tops, r)
			end
		end
		if #tops > 0 then
			pool = tops
		end
	end
	local reward = WeightedRandom.pick(pool, function(r)
		return r.weight
	end, rng)
	if not reward then
		return nil, "Crate vide."
	end
	-- Payer (crate de l'inventaire ou pièces) puis donner, dans la même étape serveur.
	if inInventory then
		DataService.update(player, "crates", function(crates)
			crates[crate.id] -= 1
			if crates[crate.id] <= 0 then
				crates[crate.id] = nil
			end
			return crates
		end)
	else
		DataService.update(player, "coins", function(coins)
			return coins - crate.price
		end)
	end
	local refund = grant(player, reward)
	local pityLeft: number? = nil
	if crate.pity then
		DataService.update(player, "crateMisses", function(allMisses)
			allMisses[crate.id] = if reward.top then 0 else (allMisses[crate.id] or 0) + 1
			return allMisses
		end)
		pityLeft = math.max(crate.pity - (data.crateMisses[crate.id] or 0), 0)
	end
	return { itemType = reward.itemType, itemId = reward.itemId, amount = reward.amount, refund = refund, pityLeft = pityLeft }, "ok"
end

function CrateService.start()
	Remotes.func("OpenCrate").OnServerInvoke = function(player: Player, crateId: unknown)
		return CrateService.open(player, crateId)
	end
	Players.PlayerRemoving:Connect(function(player)
		lastOpen[player] = nil
	end)
end

return CrateService
