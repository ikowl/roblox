--!strict
-- Aquarium, cuisine et vente des sushis, côté serveur.
--
-- Déroulé de la cuisine :
--   prompt « Cuisiner » (tag Kitchen) -> OpenKitchen au client
--   client StartCooking(recipeId) -> le serveur réserve le meilleur poisson et renvoie les gestes
--   client FinishCooking(scores) -> le serveur vérifie, retire poisson et ingrédients, crée le plat
-- Le comptoir (tag SushiCounter) vend tous les plats prêts.
-- L'aquarium (tag AquariumTank) s'agrandit contre des pièces.

local CollectionService = game:GetService("CollectionService")
local HttpService = game:GetService("HttpService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local CookingConfig = require(Shared.Data.CookingConfig)
local Lookup = require(Shared.Data.Lookup)
local Pricing = require(Shared.Util.Pricing)
local Aquarium = require(Shared.Util.Aquarium)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)
local ProductService = require(script.Parent.ProductService)
local AbilityService = require(script.Parent.AbilityService)
local CompanionService = require(script.Parent.CompanionService)
local FishingService = require(script.Parent.FishingService)
local SirenService = require(script.Parent.SirenService)

local CookingService = {}

type CookSession = { recipeId: string, fishUid: string, startedAt: number }

local sessions: { [Player]: CookSession } = {}

local function message(player: Player, text: string)
	Remotes.event("FishingState"):FireClient(player, "Message", text)
end

local function classOf(data: any): any
	return Lookup.Classes[data.classId] or Lookup.Classes.Angler
end

local function findFish(data: any, uid: string): (number?, any)
	for i, item in data.inventory do
		if item.uid == uid then
			return i, item
		end
	end
	return nil, nil
end

-- Le meilleur poisson de l'aquarium pour cette recette (le plus cher).
local function bestFishFor(data: any, recipe: any): any
	local best, bestValue = nil, -1
	for _, item in data.inventory do
		if item.catchId == recipe.fish then
			local value = Pricing.catchValue(item)
			if value > bestValue then
				best, bestValue = item, value
			end
		end
	end
	return best
end

local function missingIngredient(data: any, recipe: any): string?
	for ingredientId, amount in recipe.ingredients do
		if (data.ingredients[ingredientId] or 0) < amount then
			return Lookup.Ingredients[ingredientId].name
		end
	end
	return nil
end

local function buyIngredient(player: Player, ingredientId: unknown): (boolean, string)
	local data = DataService.get(player)
	local ingredient = type(ingredientId) == "string" and Lookup.Ingredients[ingredientId]
	if not data or not ingredient then
		return false, "Ingrédient inconnu."
	end
	local price = math.max(1, math.floor(ingredient.price * (classOf(data).passive.ingredientDiscount or 1) + 0.5))
	if data.coins < price then
		return false, `Il faut {price} pièces.`
	end
	DataService.update(player, "coins", function(coins)
		return coins - price
	end)
	DataService.update(player, "ingredients", function(ingredients)
		ingredients[ingredient.id] = (ingredients[ingredient.id] or 0) + ingredient.buyAmount
		return ingredients
	end)
	return true, `+{ingredient.buyAmount} {ingredient.name}`
end

local function startCooking(player: Player, recipeId: unknown): (any, string?)
	local data = DataService.get(player)
	local recipe = type(recipeId) == "string" and Lookup.Recipes[recipeId]
	if not data or not recipe then
		return nil, "Recette inconnue."
	end
	if #data.dishes >= CookingConfig.maxDishes then
		return nil, "Trop de plats en attente : va les vendre au comptoir."
	end
	local fish = bestFishFor(data, recipe)
	if not fish then
		return nil, `Il te faut : {Lookup.Catches[recipe.fish].name}.`
	end
	local missing = missingIngredient(data, recipe)
	if missing then
		return nil, `Il te manque : {missing}.`
	end
	sessions[player] = { recipeId = recipe.id, fishUid = fish.uid, startedAt = os.clock() }
	-- Bénédiction « Main sûre » : cibles plus larges (copie, la config reste intacte).
	local gesture = table.clone(CookingConfig.gesture)
	gesture.targetWidth = math.min(gesture.targetWidth * SirenService.multiplier(player, "skillWidth"), 0.6)
	return {
		recipeId = recipe.id,
		recipeName = recipe.name,
		gestures = recipe.gestures,
		gesture = gesture,
		fish = fish,
	}, nil
end

local function finishCooking(player: Player, scores: unknown): (any, string?)
	local session = sessions[player]
	sessions[player] = nil
	local data = DataService.get(player)
	if not session or not data then
		return nil, "Aucune préparation en cours."
	end
	local recipe = Lookup.Recipes[session.recipeId]

	-- Vérifie le résultat envoyé par le client : un score par geste, entre 0 et 1, en un temps plausible.
	if type(scores) ~= "table" or #(scores :: any) ~= #recipe.gestures then
		return nil, "Préparation invalide."
	end
	local elapsed = os.clock() - session.startedAt
	if elapsed < CookingConfig.minSecondsPerGesture * #recipe.gestures then
		return nil, "Préparation trop rapide."
	end
	local total = 0
	for _, score in scores :: { any } do
		if type(score) ~= "number" or score ~= score then
			return nil, "Préparation invalide."
		end
		total += math.clamp(score, 0, 1)
	end
	local rating = total / #recipe.gestures

	-- Le poisson et les ingrédients doivent toujours être là (ils ont pu être vendus entre-temps).
	local index, fish = findFish(data, session.fishUid)
	if not index then
		return nil, "Le poisson n'est plus dans l'aquarium."
	end
	local missing = missingIngredient(data, recipe)
	if missing then
		return nil, `Il te manque : {missing}.`
	end

	local class = classOf(data)
	local quality = CookingConfig.minQuality + (CookingConfig.maxQuality - CookingConfig.minQuality) * rating
	quality = math.min(quality * (class.passive.cookQuality or 1) * AbilityService.multiplier(player, "cookQuality"), CookingConfig.maxQuality)
	AbilityService.consumeUnit(player, "Cook")
	quality = math.floor(quality * 100 + 0.5) / 100
	local dish = {
		uid = HttpService:GenerateGUID(false),
		recipeId = recipe.id,
		quality = quality,
		price = math.floor(Pricing.catchValue(fish) * recipe.valueMultiplier * quality + 0.5),
	}

	DataService.update(player, "inventory", function(inventory)
		table.remove(inventory, index)
		return inventory
	end)
	DataService.update(player, "ingredients", function(ingredients)
		for ingredientId, amount in recipe.ingredients do
			ingredients[ingredientId] -= amount
		end
		return ingredients
	end)
	DataService.update(player, "dishes", function(dishes)
		table.insert(dishes, dish)
		return dishes
	end)
	FishingService.addXp(player, recipe.xp)
	return dish, nil
end

-- Vend tous les plats prêts. Renvoie le total gagné.
function CookingService.sellDishes(player: Player): number
	local data = DataService.get(player)
	if not data or #data.dishes == 0 then
		return 0
	end
	local total = 0
	for _, dish in data.dishes do
		total += dish.price
	end
	total = math.floor(total * (classOf(data).passive.sellMultiplier or 1) * ProductService.multiplier(player, "sell") * AbilityService.multiplier(player, "sellMultiplier") * CompanionService.multiplier(player, "sellMultiplier"))
	AbilityService.consumeUnit(player, "Sale")
	DataService.update(player, "dishes", function()
		return {}
	end)
	DataService.update(player, "coins", function(coins)
		return coins + total
	end)
	return total
end

function CookingService.upgradeAquarium(player: Player): (boolean, string)
	local data = DataService.get(player)
	if not data then
		return false, ""
	end
	local price = Aquarium.upgradePrice(data.aquariumLevel)
	if not price then
		return false, "Ton aquarium est déjà au maximum."
	end
	if data.coins < price then
		return false, `Agrandir l'aquarium coûte {price} pièces.`
	end
	DataService.update(player, "coins", function(coins)
		return coins - price
	end)
	DataService.update(player, "aquariumLevel", function(level)
		return level + 1
	end)
	return true, `Aquarium agrandi : {Aquarium.capacity(data.aquariumLevel)} places.`
end

local function bindPrompt(tag: string, handler: (Player) -> ())
	local function bind(instance: Instance)
		local pp = instance:FindFirstChildWhichIsA("ProximityPrompt")
		if pp then
			pp.Triggered:Connect(handler)
		end
	end
	for _, instance in CollectionService:GetTagged(tag) do
		bind(instance)
	end
	CollectionService:GetInstanceAddedSignal(tag):Connect(bind)
end

function CookingService.start()
	Remotes.func("BuyIngredient").OnServerInvoke = buyIngredient
	Remotes.func("StartCooking").OnServerInvoke = startCooking
	Remotes.func("FinishCooking").OnServerInvoke = finishCooking

	bindPrompt("Kitchen", function(player)
		Remotes.event("OpenKitchen"):FireClient(player)
	end)
	bindPrompt("SushiCounter", function(player)
		local total = CookingService.sellDishes(player)
		message(player, if total > 0 then `Sushis vendus pour {total} pièces !` else "Aucun sushi prêt à vendre.")
	end)
	bindPrompt("AquariumTank", function(player)
		local _, text = CookingService.upgradeAquarium(player)
		message(player, text)
	end)

	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil
	end)
end

return CookingService
