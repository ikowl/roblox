--!strict
-- Restaurant provisoire sur l'île de la Baie des débuts : plan de travail, comptoir de vente
-- et aquarium. Séparé de StarterBay pour que le décor de l'île puisse évoluer à part.
-- Si un modèle « Restaurant » existe déjà dans Workspace, on ne construit rien.
--
-- Contrat avec CookingService (tags CollectionService + ProximityPrompt) :
--   Kitchen (« Cuisiner »), SushiCounter (« Vendre les sushis »), AquariumTank (« Agrandir »)

local CollectionService = game:GetService("CollectionService")
local Workspace = game:GetService("Workspace")

local Restaurant = {}

-- Emplacement libre sur l'île, à l'est du village : entre le séchoir (12, 11), la lanterne
-- (26, -6) et le début du ponton (x = 30). Ne pas le déplacer sans vérifier le décor de StarterBay.
local ORIGIN = Vector3.new(19.5, 0, 2.5)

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

local function station(p: BasePart, tag: string, action: string, object: string)
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = action
	pp.ObjectText = object
	pp.HoldDuration = 0
	pp.MaxActivationDistance = 10
	pp.RequiresLineOfSight = false
	pp.Parent = p
	CollectionService:AddTag(p, tag)
end

function Restaurant.start()
	if Workspace:FindFirstChild("Restaurant") then
		return
	end
	local model = Instance.new("Model")
	model.Name = "Restaurant"

	local wood = Color3.fromRGB(150, 110, 70)
	part(model, { Name = "Floor", Size = Vector3.new(15, 1, 13), Position = ORIGIN + Vector3.new(0, 0.5, 0), Color = wood, Material = Enum.Material.WoodPlanks })

	local kitchen = part(model, { Name = "Kitchen", Size = Vector3.new(6, 3, 3), Position = ORIGIN + Vector3.new(-3.5, 2.5, -1), Color = Color3.fromRGB(220, 220, 215), Material = Enum.Material.Marble })
	part(model, { Name = "CuttingBoard", Size = Vector3.new(2.5, 0.2, 1.6), Position = ORIGIN + Vector3.new(-3.5, 4.1, -1), Color = Color3.fromRGB(190, 150, 100), Material = Enum.Material.Wood })
	station(kitchen, "Kitchen", "Cuisiner", "Plan de travail")

	local counter = part(model, { Name = "SushiCounter", Size = Vector3.new(6, 3, 2), Position = ORIGIN + Vector3.new(4, 2.5, -3.5), Color = Color3.fromRGB(170, 40, 40), Material = Enum.Material.Wood })
	part(model, { Name = "Noren", Size = Vector3.new(6, 2, 0.2), Position = ORIGIN + Vector3.new(4, 7, -5), Color = Color3.fromRGB(30, 40, 90), Material = Enum.Material.Fabric })
	for _, dx in { 1, 7 } do
		part(model, { Name = "Pole", Size = Vector3.new(0.4, 7, 0.4), Position = ORIGIN + Vector3.new(dx, 4.5, -5), Color = Color3.fromRGB(60, 40, 25) })
	end
	station(counter, "SushiCounter", "Vendre les sushis", "Comptoir")

	-- Aquarium : une cuve de verre ; les poissons du joueur y sont affichés côté client.
	part(model, { Name = "TankBase", Size = Vector3.new(9, 1.5, 2), Position = ORIGIN + Vector3.new(0, 1.75, 5), Color = Color3.fromRGB(60, 45, 30), Material = Enum.Material.Wood })
	local tank = part(model, {
		Name = "AquariumTank",
		Size = Vector3.new(9, 5, 2),
		Position = ORIGIN + Vector3.new(0, 5, 5),
		Color = Color3.fromRGB(120, 200, 255),
		Material = Enum.Material.Glass,
		Transparency = 0.65,
		CanCollide = true,
	})
	station(tank, "AquariumTank", "Agrandir", "Aquarium")

	model.Parent = Workspace
end

return Restaurant
