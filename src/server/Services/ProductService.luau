--!strict
-- Achats Robux : passes de jeu (bonus permanents), lots de pièces et de crates (produits).
-- Données : Data/Products.luau. Tant qu'un id vaut 0, l'achat correspondant est désactivé.
--
--   ProductService.multiplier(player, "sell" | "luck" | "xp") -> number   bonus des passes possédés
--   ProductService.hasPass(player, passId) -> boolean
--   ProductService.hasVip(player) -> boolean
-- Chaque passe possédé met aussi l'attribut Pass_<id> sur le joueur (lu par l'interface).
--
-- Reçus : MarketplaceService.ProcessReceipt est le seul endroit qui donne les achats de produits. Le reçu est
-- noté dans PlayerData.receipts AVANT d'être confirmé, pour qu'un même achat ne soit jamais donné deux fois.

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Products = require(Shared.Data.Products)

local DataService = require(script.Parent.DataService)
local CrateService = require(script.Parent.CrateService)

local ProductService = {}

local Lookup = require(Shared.Data.Lookup)

local owned: { [Player]: { [string]: boolean } } = {}

-- Donne des cosmétiques (sans doublon : on ne fait qu'ajouter ce qui manque).
local function giveCosmetics(player: Player, ids: { string })
	DataService.update(player, "cosmetics", function(cosmetics)
		for _, id in ids do
			cosmetics[id] = true
		end
		return cosmetics
	end)
end

local function setOwned(player: Player, passKey: string)
	local set = owned[player]
	if not set then
		set = {}
		owned[player] = set
	end
	set[passKey] = true
	player:SetAttribute(`Pass_{passKey}`, true)
	for _, pass in Products.passes do
		if pass.id == passKey and pass.cosmetics then
			giveCosmetics(player, pass.cosmetics)
		end
	end
end

local function loadPasses(player: Player)
	for _, pass in Products.passes do
		if pass.passId ~= 0 then
			local ok, result = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(player.UserId, pass.passId)
			end)
			if ok and result then
				setOwned(player, pass.id)
			end
		end
	end
end

function ProductService.hasPass(player: Player, passKey: string): boolean
	local set = owned[player]
	return set ~= nil and set[passKey] == true
end

function ProductService.hasVip(player: Player): boolean
	return ProductService.hasPass(player, "Vip")
end

function ProductService.multiplier(player: Player, kind: string): number
	local total = 1
	for _, pass in Products.passes do
		if ProductService.hasPass(player, pass.id) then
			local perk = if kind == "sell" then pass.perks.sellMultiplier elseif kind == "luck" then pass.perks.luckMultiplier else pass.perks.xpMultiplier
			total *= perk or 1
		end
	end
	return total
end

local function grant(player: Player, productId: number): boolean
	for _, pack in Products.coinPacks do
		if pack.productId == productId then
			DataService.update(player, "coins", function(coins)
				return coins + pack.coins
			end)
			return true
		end
	end
	for _, pack in Products.cosmeticPacks do
		if pack.productId == productId then
			giveCosmetics(player, pack.cosmetics)
			return true
		end
	end
	for _, pack in Products.cratePacks do
		if pack.productId == productId then
			for crateId, amount in pack.crates do
				CrateService.give(player, crateId, amount)
			end
			return true
		end
	end
	return false
end

local function processReceipt(info: any): Enum.ProductPurchaseDecision
	local player = Players:GetPlayerByUserId(info.PlayerId)
	if not player then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local data = DataService.get(player)
	if not data then
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	local key = tostring(info.PurchaseId)
	if data.receipts[key] then
		return Enum.ProductPurchaseDecision.PurchaseGranted
	end
	if not grant(player, info.ProductId) then
		warn(`[ProductService] produit inconnu : {info.ProductId}`)
		return Enum.ProductPurchaseDecision.NotProcessedYet
	end
	DataService.update(player, "receipts", function(receipts)
		receipts[key] = true
		return receipts
	end)
	return Enum.ProductPurchaseDecision.PurchaseGranted
end

function ProductService.start()
	for _, pack in Products.coinPacks do
		assert(pack.productId == 0 or pack.coins > 0, `pack {pack.id} invalide`)
	end

	for _, pack in Products.cosmeticPacks do
		for _, id in pack.cosmetics do
			assert(Lookup.Cosmetics[id], `pack {pack.id} : cosmétique inconnu {id}`)
		end
	end
	for _, pass in Products.passes do
		for _, id in pass.cosmetics or {} do
			assert(Lookup.Cosmetics[id], `passe {pass.id} : cosmétique inconnu {id}`)
		end
	end

	MarketplaceService.ProcessReceipt = processReceipt

	MarketplaceService.PromptGamePassPurchaseFinished:Connect(function(player: Player, passId: number, wasPurchased: boolean)
		if not wasPurchased then
			return
		end
		for _, pass in Products.passes do
			if pass.passId == passId then
				setOwned(player, pass.id)
			end
		end
	end)

	Players.PlayerAdded:Connect(function(player)
		task.spawn(loadPasses, player)
	end)
	for _, player in Players:GetPlayers() do
		task.spawn(loadPasses, player)
	end
	Players.PlayerRemoving:Connect(function(player)
		owned[player] = nil
	end)
end

return ProductService
