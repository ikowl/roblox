--!strict
-- Décor provisoire de la Baie des débuts, construit au lancement du serveur.
-- Si un modèle « StarterBay » existe déjà dans Workspace (décor fait à la main dans Studio),
-- on ne construit rien et on utilise ses points de pêche (parties taguées « FishingSpot »).
--
-- Contrat avec FishingService :
--   - tag CollectionService « FishingSpot » + attribut World (id de monde) + ProximityPrompt « Pêcher »
--   - attribut BobberPosition (Vector3) : où tombe le bouchon
--   - tag « Merchant » + ProximityPrompt « Vendre »

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local StarterBay = {}

local WORLD_ID = "StarterBay"
local WATER_LEVEL = -1

local function part(parent: Instance, props: { [string]: any }): Part
	local p = Instance.new("Part")
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = parent
	return p
end

local function prompt(parent: Instance, action: string, object: string): ProximityPrompt
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = action
	pp.ObjectText = object
	pp.HoldDuration = 0
	pp.MaxActivationDistance = 10
	pp.RequiresLineOfSight = false
	pp.Parent = parent
	return pp
end

local function buildTerrain()
	local terrain = Workspace.Terrain
	-- Mer autour de l'île, puis l'île de sable par-dessus.
	terrain:FillBlock(CFrame.new(0, WATER_LEVEL - 10, 0), Vector3.new(512, 20, 512), Enum.Material.Water)
	terrain:FillBlock(CFrame.new(0, -24, 0), Vector3.new(512, 8, 512), Enum.Material.Sand)
	terrain:FillBlock(CFrame.new(0, -6, 0), Vector3.new(64, 12, 64), Enum.Material.Sand)
	terrain:FillBlock(CFrame.new(-8, 1, -8), Vector3.new(24, 2, 24), Enum.Material.Grass)
end

local function buildModel(): Model
	local model = Instance.new("Model")
	model.Name = "StarterBay"

	local wood = Color3.fromRGB(140, 100, 60)
	local darkWood = Color3.fromRGB(95, 65, 40)

	-- Ponton qui part de l'île vers l'est.
	part(model, { Name = "Dock", Size = Vector3.new(28, 1, 8), Position = Vector3.new(44, 0.5, 0), Color = wood, Material = Enum.Material.WoodPlanks })
	for _, x in { 34, 44, 56 } do
		for _, z in { -3.5, 3.5 } do
			part(model, { Name = "Post", Size = Vector3.new(1, 8, 1), Position = Vector3.new(x, -3, z), Color = darkWood, Material = Enum.Material.Wood })
		end
	end

	-- Trois points de pêche au bout du ponton.
	local spots = Instance.new("Folder")
	spots.Name = "FishingSpots"
	spots.Parent = model
	local spotDefs = {
		{ pos = Vector3.new(56, 1.1, -3), bobber = Vector3.new(56, WATER_LEVEL, -14) },
		{ pos = Vector3.new(56, 1.1, 3), bobber = Vector3.new(56, WATER_LEVEL, 14) },
		{ pos = Vector3.new(57.5, 1.1, 0), bobber = Vector3.new(70, WATER_LEVEL, 0) },
	}
	for i, def in spotDefs do
		local spot = part(spots, {
			Name = `Spot{i}`,
			Size = Vector3.new(2, 0.2, 2),
			Position = def.pos,
			Color = Color3.fromRGB(80, 200, 255),
			Material = Enum.Material.Neon,
			Transparency = 0.4,
			CanCollide = false,
		})
		spot:SetAttribute("World", WORLD_ID)
		spot:SetAttribute("BobberPosition", def.bobber)
		prompt(spot, "Pêcher", "Point de pêche")
		CollectionService:AddTag(spot, "FishingSpot")
	end

	-- Stand du marchand sur l'île.
	local stall = Instance.new("Model")
	stall.Name = "Merchant"
	stall.Parent = model
	local counter = part(stall, { Name = "Counter", Size = Vector3.new(8, 3, 3), Position = Vector3.new(-12, 1.5, 14), Color = wood, Material = Enum.Material.WoodPlanks })
	part(stall, { Name = "Roof", Size = Vector3.new(10, 0.5, 6), Position = Vector3.new(-12, 7, 15), Color = Color3.fromRGB(200, 60, 60), Material = Enum.Material.Fabric })
	for _, x in { -16.5, -7.5 } do
		part(stall, { Name = "Pole", Size = Vector3.new(0.5, 7, 0.5), Position = Vector3.new(x, 3.5, 17.5), Color = darkWood })
	end
	prompt(counter, "Vendre tout", "Marchand")
	CollectionService:AddTag(counter, "Merchant")

	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 1, 6)
	spawn.Position = Vector3.new(-8, 2.5, -8)
	spawn.Color = Color3.fromRGB(230, 210, 160)
	spawn.Material = Enum.Material.Sand
	spawn.Parent = model

	model.Parent = Workspace
	return model
end

function StarterBay.start()
	if Workspace:FindFirstChild("StarterBay") then
		return
	end
	-- La plaque grise du modèle « Baseplate » de Studio cacherait l'eau : on la retire en jeu seulement.
	local baseplate = Workspace:FindFirstChild("Baseplate")
	if baseplate then
		baseplate:Destroy()
	end
	buildTerrain()
	buildModel()
end

return StarterBay
