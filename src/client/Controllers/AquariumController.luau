--!strict
-- Affiche les poissons du joueur dans la cuve de l'aquarium (partie taguée « AquariumTank »).
-- Purement visuel et local : chaque joueur voit ses propres poissons. Style voxel provisoire,
-- en attendant les modèles 3D.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rarities = require(Shared.Data.Rarities)
local Lookup = require(Shared.Data.Lookup)
local DataController = require(script.Parent.DataController)

local AquariumController = {}

local MAX_SHOWN = 24

type Swimmer = { model: Model, root: BasePart, speed: number, phase: number, depth: number, lane: number }

local folder: Folder
local swimmers: { Swimmer } = {}

-- Couleur stable par espèce, tirée de son id.
local function speciesColor(catchId: string): Color3
	local hash = 0
	for i = 1, #catchId do
		hash = (hash * 31 + string.byte(catchId, i)) % 360
	end
	return Color3.fromHSV(hash / 360, 0.55, 0.95)
end

local function makeFish(item: any): (Model?, BasePart?)
	local catch = Lookup.Catches[item.catchId]
	if not catch or catch.kind == "Junk" or catch.kind == "Treasure" then
		return nil, nil
	end
	local rarity = Rarities[catch.rarity]
	local range = catch.weightKg.max - catch.weightKg.min
	local t = if range > 0 then (item.weightKg - catch.weightKg.min) / range else 0.5
	local size = 0.5 + 0.25 * rarity.order + 0.3 * t

	local model = Instance.new("Model")
	local body = Instance.new("Part")
	body.Name = "Body"
	body.Anchored = true
	body.CanCollide = false
	body.CanQuery = false
	body.Size = Vector3.new(size, size * 0.6, size * 0.35)
	body.Color = speciesColor(item.catchId)
	body.Material = Enum.Material.SmoothPlastic
	body.Parent = model
	local tail = Instance.new("Part")
	tail.Name = "Tail"
	tail.Anchored = true
	tail.CanCollide = false
	tail.CanQuery = false
	tail.Size = Vector3.new(size * 0.35, size * 0.5, size * 0.1)
	tail.Color = if rarity.order >= 3 then rarity.color else body.Color:Lerp(Color3.new(0, 0, 0), 0.25)
	tail.Material = if rarity.order >= 3 then Enum.Material.Neon else Enum.Material.SmoothPlastic
	tail.Parent = model
	model.PrimaryPart = body
	model.Parent = folder
	return model, body
end

local function rebuild()
	for _, s in swimmers do
		s.model:Destroy()
	end
	swimmers = {}
	local data = DataController.get()
	if not data then
		return
	end
	local rng = Random.new(#data.inventory)
	local shown = 0
	for i = #data.inventory, 1, -1 do
		if shown >= MAX_SHOWN then
			break
		end
		local model, root = makeFish(data.inventory[i])
		if model and root then
			shown += 1
			table.insert(swimmers, {
				model = model,
				root = root,
				speed = rng:NextNumber(0.25, 0.6),
				phase = rng:NextNumber(0, math.pi * 2),
				depth = rng:NextNumber(-0.35, 0.35),
				lane = rng:NextNumber(-0.3, 0.3),
			})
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
		for _, s in swimmers do
			-- Va-et-vient dans la longueur de la cuve, avec une petite ondulation.
			local a = clock * s.speed + s.phase
			local x = math.sin(a) * (half.X - 0.8)
			local dir = if math.cos(a) >= 0 then 1 else -1
			local y = s.depth * half.Y + math.sin(a * 3) * 0.15
			local z = s.lane * half.Z
			local cf = tank.CFrame * CFrame.new(x, y, z) * CFrame.Angles(0, if dir > 0 then 0 else math.pi, 0)
			s.root.CFrame = cf
			local tail = s.model:FindFirstChild("Tail") :: BasePart
			tail.CFrame = cf * CFrame.new(-s.root.Size.X * 0.6, 0, 0) * CFrame.Angles(0, math.sin(clock * 8) * 0.4, 0)
		end
	end)
end

return AquariumController
