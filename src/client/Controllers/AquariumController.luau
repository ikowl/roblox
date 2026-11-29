--!strict
-- Affiche les poissons du joueur dans la cuve de l'aquarium (partie taguée « AquariumTank »).
-- Purement visuel et local : chaque joueur voit ses propres poissons, avec les modèles et les
-- effets de rareté et de mutation de src/shared/Art.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rarities = require(Shared.Data.Rarities)
local Lookup = require(Shared.Data.Lookup)
local FishArt = require(Shared.Art.FishArt)
local RarityFx = require(Shared.Art.RarityFx)
local DataController = require(script.Parent.DataController)

local AquariumController = {}

local MAX_SHOWN = 20
local MAX_LENGTH = 3.4 -- studs : la cuve est petite, les gros poissons sont réduits
local FX_FROM_ORDER = 3 -- contour et aura à partir de Rare (économise le rendu)

type Swimmer = { model: Model, stop: () -> (), speed: number, phase: number, depth: number, lane: number }

local folder: Folder
local swimmers: { Swimmer } = {}

local function makeSwimmer(item: any, rng: Random): Swimmer?
	local catch = Lookup.Catches[item.catchId]
	if not catch or catch.kind == "Junk" or catch.kind == "Treasure" then
		return nil
	end
	local rarity = Rarities[catch.rarity]
	local range = catch.weightKg.max - catch.weightKg.min
	local t = if range > 0 then math.clamp((item.weightKg - catch.weightKg.min) / range, 0, 1) else 0.5
	local length = math.min((1.1 + 0.9 * t) * RarityFx.sizeMultiplier(catch.rarity, item.mutation), MAX_LENGTH)

	local model = FishArt.build(catch.id, length)
	model.Parent = folder
	local stop = function() end
	if rarity.order >= FX_FROM_ORDER or item.mutation then
		stop = RarityFx.apply(model, catch.rarity, item.mutation)
	end
	return {
		model = model,
		stop = stop,
		speed = rng:NextNumber(0.25, 0.6),
		phase = rng:NextNumber(0, math.pi * 2),
		depth = rng:NextNumber(-0.3, 0.3),
		lane = rng:NextNumber(-0.25, 0.25),
	}
end

local function rebuild()
	for _, swimmer in swimmers do
		swimmer.stop()
		swimmer.model:Destroy()
	end
	swimmers = {}
	local data = DataController.get()
	if not data then
		return
	end
	local rng = Random.new(#data.inventory)
	-- Les prises les plus récentes d'abord.
	for i = #data.inventory, 1, -1 do
		if #swimmers >= MAX_SHOWN then
			break
		end
		local swimmer = makeSwimmer(data.inventory[i], rng)
		if swimmer then
			table.insert(swimmers, swimmer)
		end
	end
end

function AquariumController.start()
	folder = Instance.new("Folder")
	folder.Name = "LocalAquarium"
	folder.Parent = Workspace

	DataController.changed:Connect(function(key)
		if key == "inventory" then
			rebuild()
		end
	end)
	rebuild()

	local clock = 0
	RunService.RenderStepped:Connect(function(dt)
		clock += dt
		local tank = CollectionService:GetTagged("AquariumTank")[1] :: BasePart?
		if not tank then
			return
		end
		local half = tank.Size / 2
		for _, swimmer in swimmers do
			-- Va-et-vient dans la longueur de la cuve, avec une petite ondulation.
			-- Les modèles ont la tête vers -Z : on les tourne pour qu'elle suive le sens de nage.
			local a = clock * swimmer.speed + swimmer.phase
			local x = math.sin(a) * (half.X - 1.2)
			local y = swimmer.depth * half.Y + math.sin(a * 3) * 0.15
			local z = swimmer.lane * half.Z
			local yaw = if math.cos(a) >= 0 then -math.pi / 2 else math.pi / 2
			swimmer.model:PivotTo(tank.CFrame * CFrame.new(x, y, z) * CFrame.Angles(0, yaw + math.sin(clock * 6 + swimmer.phase) * 0.12, 0))
		end
	end)
end

return AquariumController
