--!strict
-- Service du soir, côté serveur. Chaque joueur fait son propre service : le serveur gère les
-- clients (arrivées, commandes, patience, paiement, réputation) ; le client ne fait que les afficher
-- et demander « servir ce client ». Le serveur choisit le plat, calcule le prix et paye.
--
-- Déroulé : prompt « Ouvrir le restaurant » (tag RestaurantSign) -> ToggleService
--   -> Started, puis des Arrive / Leave pendant RestaurantConfig.serviceSeconds, puis Ended.
--   Fermer avant la fin avec le même prompt termine le service tout de suite.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Config = require(Shared.Data.RestaurantConfig)
local Lookup = require(Shared.Data.Lookup)
local Customers = require(Shared.Data.Customers)
local Recipes = require(Shared.Data.Recipes)
local WeightedRandom = require(Shared.Util.WeightedRandom)
local Reputation = require(Shared.Util.Reputation)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)
local FishingService = require(script.Parent.FishingService)
local SirenService = require(script.Parent.SirenService)

local RestaurantService = {}

type Customer = {
	id: number,
	typeId: string,
	recipeId: string,
	seat: number,
	readyClock: number, -- os.clock() où le client est assis et commence à attendre
	patience: number, -- secondes d'attente
}

type Stats = { served: number, lost: number, revenue: number, tips: number, reputation: number }

type Session = {
	endsClock: number,
	nextSpawnClock: number,
	nextId: number,
	customers: { [number]: Customer },
	seats: { [number]: boolean },
	stats: Stats,
}

local sessions: { [Player]: Session } = {}
local rng = Random.new()

local function event(player: Player, kind: string, payload: any?)
	Remotes.event("ServiceEvent"):FireClient(player, kind, payload)
end

local function message(player: Player, text: string)
	Remotes.event("FishingState"):FireClient(player, "Message", text)
end

local function count(t: { [any]: any }): number
	local n = 0
	for _ in t do
		n += 1
	end
	return n
end

local function addReputation(player: Player, amount: number, stats: Stats)
	local data = DataService.get(player)
	if not data then
		return
	end
	local old = data.reputation -- `data` est la table vivante : la lire avant la mise à jour
	local before = Reputation.levelOf(old)
	local points = math.max(0, old + amount)
	DataService.update(player, "reputation", function()
		return points
	end)
	stats.reputation += points - old
	local after = Reputation.levelOf(points)
	if after > before then
		message(player, `Ton restaurant passe au niveau {after} de réputation !`)
	end
end

-- Recette commandée : souvent un plat que le joueur a en stock, sinon au hasard.
local function pickRecipe(data: any): string
	local stocked: { string } = {}
	local seen: { [string]: boolean } = {}
	for _, dish in data.dishes do
		if not seen[dish.recipeId] then
			seen[dish.recipeId] = true
			table.insert(stocked, dish.recipeId)
		end
	end
	if #stocked > 0 and rng:NextNumber() < Config.stockedOrderChance then
		return stocked[rng:NextInteger(1, #stocked)]
	end
	return Recipes[rng:NextInteger(1, #Recipes)].id
end

local function spawnCustomer(player: Player, session: Session, level: number, data: any)
	local free: { number } = {}
	for seat = 1, Config.maxSeats do
		if not session.seats[seat] then
			table.insert(free, seat)
		end
	end
	if #free == 0 then
		return
	end
	local candidates = {}
	for _, customerType in Customers do
		if customerType.minLevel <= level then
			table.insert(candidates, customerType)
		end
	end
	local customerType = WeightedRandom.pick(candidates, function(c)
		return c.weight
	end, rng)
	if not customerType then
		return
	end

	session.nextId += 1
	local customer: Customer = {
		id = session.nextId,
		typeId = customerType.id,
		recipeId = pickRecipe(data),
		seat = free[rng:NextInteger(1, #free)],
		readyClock = os.clock() + Config.walkSeconds,
		patience = Config.patienceSeconds * customerType.patienceMultiplier,
	}
	session.customers[customer.id] = customer
	session.seats[customer.seat] = true
	event(player, "Arrive", {
		id = customer.id,
		typeId = customer.typeId,
		recipeId = customer.recipeId,
		seat = customer.seat,
		-- Heures en temps serveur : le client calcule la patience restante avec GetServerTimeNow().
		readyAt = Workspace:GetServerTimeNow() + Config.walkSeconds,
		patience = customer.patience,
	})
end

local function removeCustomer(player: Player, session: Session, customer: Customer, reason: string)
	session.customers[customer.id] = nil
	session.seats[customer.seat] = nil
	event(player, "Leave", { id = customer.id, reason = reason })
end

local function endService(player: Player, session: Session)
	if sessions[player] ~= session then
		return
	end
	sessions[player] = nil
	for _, customer in table.clone(session.customers) do
		removeCustomer(player, session, customer, "closing")
	end
	SirenService.consumeUnit(player, "Service") -- la Sérénade dure un service du soir
	local data = DataService.get(player)
	local points = if data then data.reputation else 0
	local level, from, to = Reputation.levelOf(points)
	event(player, "Ended", {
		served = session.stats.served,
		lost = session.stats.lost,
		revenue = session.stats.revenue,
		tips = session.stats.tips,
		reputationGained = session.stats.reputation,
		reputation = points,
		level = level,
		levelFrom = from,
		levelTo = to,
	})
end

local function runSession(player: Player, session: Session)
	while sessions[player] == session do
		local now = os.clock()
		if now >= session.endsClock then
			break
		end
		local data = DataService.get(player)
		if not data then
			break
		end
		local level = Reputation.levelOf(data.reputation)

		-- Clients qui ont trop attendu.
		for _, customer in table.clone(session.customers) do
			if now > customer.readyClock + customer.patience then
				local customerType = Lookup.Customers[customer.typeId]
				session.stats.lost += 1
				addReputation(player, Config.reputation.angry * customerType.reputationMultiplier, session.stats)
				removeCustomer(player, session, customer, "angry")
			end
		end

		-- Nouvelle arrivée.
		local timeLeft = session.endsClock - now
		if now >= session.nextSpawnClock and timeLeft > Config.noSpawnLastSeconds and count(session.customers) < Reputation.seatLimit(level) then
			spawnCustomer(player, session, level, data)
			local interval = rng:NextNumber(Config.spawnInterval.min, Config.spawnInterval.max) / (1 + 0.15 * (level - 1))
			session.nextSpawnClock = now + interval
		end
		task.wait(0.5)
	end
	endService(player, session)
end

local function toggleService(player: Player): (string, string)
	local existing = sessions[player]
	if existing then
		endService(player, existing)
		return "ended", "Restaurant fermé."
	end
	local data = DataService.get(player)
	if not data then
		return "none", ""
	end
	if #data.dishes == 0 then
		return "none", "Tu n'as aucun plat prêt : cuisine d'abord au plan de travail."
	end
	local now = os.clock()
	local session: Session = {
		endsClock = now + Config.serviceSeconds,
		nextSpawnClock = now + 2,
		nextId = 0,
		customers = {},
		seats = {},
		stats = { served = 0, lost = 0, revenue = 0, tips = 0, reputation = 0 },
	}
	sessions[player] = session
	local level = Reputation.levelOf(data.reputation)
	event(player, "Started", {
		endsAt = Workspace:GetServerTimeNow() + Config.serviceSeconds,
		duration = Config.serviceSeconds,
		level = level,
	})
	task.spawn(runSession, player, session)
	return "started", "Le restaurant est ouvert !"
end

local function serveCustomer(player: Player, customerId: unknown): (boolean, string, any?)
	local session = sessions[player]
	local data = DataService.get(player)
	local customer: Customer? = nil
	if session and type(customerId) == "number" then
		customer = session.customers[customerId]
	end
	if not session or not data or not customer then
		return false, "Ce client est déjà parti."
	end
	if os.clock() < customer.readyClock then
		return false, "Laisse-le s'installer."
	end

	-- Le meilleur plat de la bonne recette.
	local bestIndex: number? = nil
	for i, dish in data.dishes do
		if dish.recipeId == customer.recipeId then
			if not bestIndex or dish.quality > data.dishes[bestIndex].quality then
				bestIndex = i
			end
		end
	end
	local recipe = Lookup.Recipes[customer.recipeId]
	if not bestIndex then
		return false, `Il veut : {recipe.name}. Tu n'en as pas de prêt.`
	end
	local dish = data.dishes[bestIndex]
	local customerType = Lookup.Customers[customer.typeId]
	local class = Lookup.Classes[data.classId] or Lookup.Classes.Angler

	local base = dish.price * Config.serviceMultiplier * customerType.payMultiplier * (class.passive.sellMultiplier or 1)
	local waited = os.clock() - customer.readyClock
	local patienceLeft = math.clamp(1 - waited / customer.patience, 0, 1)
	local tip = math.floor(base * Config.maxTipRate * patienceLeft * SirenService.multiplier(player, "tipMultiplier"))
	local tip = math.floor(base * Config.maxTipRate * patienceLeft)
	local pay = math.floor(base)

	-- Retire le plat et paye dans la même étape serveur.
	DataService.update(player, "dishes", function(dishes)
		table.remove(dishes, bestIndex)
		return dishes
	end)
	DataService.update(player, "coins", function(coins)
		return coins + pay + tip
	end)
	session.stats.served += 1
	session.stats.revenue += pay
	session.stats.tips += tip
	local reputation = Config.reputation.served + (if dish.quality >= Config.reputation.qualityThreshold then Config.reputation.qualityBonus else 0)
	addReputation(player, reputation * customerType.reputationMultiplier, session.stats)
	FishingService.addXp(player, Config.xpPerServed)
	removeCustomer(player, session, customer, "served")
	return true, `{recipe.name} servi : +{pay} pièces` .. (if tip > 0 then `, +{tip} de pourboire` else ""), { pay = pay, tip = tip }
end

function RestaurantService.start()
	Remotes.func("ToggleService").OnServerInvoke = toggleService
	Remotes.func("ServeCustomer").OnServerInvoke = serveCustomer

	local function bind(instance: Instance)
		local pp = instance:FindFirstChildWhichIsA("ProximityPrompt")
		if pp then
			pp.Triggered:Connect(function(player)
				local _, text = toggleService(player)
				if text ~= "" then
					message(player, text)
				end
			end)
		end
	end
	for _, sign in CollectionService:GetTagged("RestaurantSign") do
		bind(sign)
	end
	CollectionService:GetInstanceAddedSignal("RestaurantSign"):Connect(bind)

	Players.PlayerRemoving:Connect(function(player)
		sessions[player] = nil -- la boucle du service s'arrête toute seule
	end)
end

return RestaurantService
