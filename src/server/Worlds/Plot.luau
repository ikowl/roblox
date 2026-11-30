--!strict
-- Gabarit d'un terrain personnel : ponton avec 3 points de pêche, restaurant (coque), aquarium
-- vitré et espace de personnalisation. Toutes les tailles viennent de Data/Plots.
-- Ce lot construit la forme et l'ambiance ; le restaurant jouable par terrain vient au lot suivant.
--
-- Le modèle porte : attribut Slot (1 à 14), attribut OwnerUserId (0 = libre), un BillboardGui « NameGui »
-- (TextLabel « Label ») sur la partie « NamePlate », et une partie « CustomizeZone » (zone de décor).
-- Les points de pêche sont taggés « FishingSpot » comme ceux de la Baie des débuts.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")

local Plots = require(ReplicatedStorage:WaitForChild("Shared").Data.Plots)
local Props = require(script.Parent.Props)

local Plot = {}

local WORLD_ID = "StarterBay" -- les prises du terrain viennent du seul monde actuel
local WALL = Color3.fromRGB(150, 104, 70)
local ROOF = Color3.fromRGB(88, 62, 54)
local WARM = Color3.fromRGB(255, 200, 125)
local WOOD = Color3.fromRGB(150, 108, 66)
local DARK_WOOD = Color3.fromRGB(98, 68, 42)
local STONE = Color3.fromRGB(214, 208, 194)
local CYAN = Color3.fromRGB(70, 230, 255)

local function localBox(parent: Instance, origin: CFrame, name: string, at: Vector3, size: Vector3, props: { [string]: any }?): BasePart
	local p = Props.part(parent, {
		Name = name,
		Size = size,
		CFrame = origin * CFrame.new(at),
		Color = WALL,
		Material = Enum.Material.WoodPlanks,
	})
	if props then
		for key, value in props do
			(p :: any)[key] = value
		end
	end
	return p
end

local function buildPier(model: Model, origin: CFrame)
	local pier = Plots.layout.pier
	local top = Plots.pierDeckTop
	local folder = Instance.new("Model")
	folder.Name = "Pier"
	folder.Parent = model

	-- Plancher en lames de bois, légèrement alternées.
	local boards = math.floor(pier.length / 2)
	for i = 0, boards - 1 do
		local z = pier.startZ - 1 - i * 2
		local shade = if i % 2 == 0 then WOOD else Color3.fromRGB(140, 99, 60)
		localBox(folder, origin, "Deck", Vector3.new(pier.x, top - 0.2, z), Vector3.new(pier.width, 0.4, 1.9), { Color = shade, Material = Enum.Material.WoodPlanks })
	end
	-- Pilotis et rambardes.
	for i = 0, boards, 3 do
		local z = pier.startZ - 1 - i * 2
		for _, side in { -1, 1 } do
			local x = pier.x + side * (pier.width / 2 - 0.3)
			localBox(folder, origin, "Pile", Vector3.new(x, top - 5, z), Vector3.new(0.7, 10, 0.7), { Color = DARK_WOOD, Material = Enum.Material.Wood })
			localBox(folder, origin, "Post", Vector3.new(x, top + 1.2, z), Vector3.new(0.4, 2.4, 0.4), { Color = DARK_WOOD, Material = Enum.Material.Wood })
		end
	end
	for _, side in { -1, 1 } do
		localBox(folder, origin, "Rail", Vector3.new(pier.x + side * (pier.width / 2 - 0.3), top + 2.2, pier.startZ - pier.length / 2), Vector3.new(0.3, 0.3, pier.length - 14), { Color = DARK_WOOD, Material = Enum.Material.Wood })
	end

	-- Lanterne au bout, côté droit.
	local endZ = pier.startZ - pier.length
	local lanternAt = (origin * CFrame.new(pier.x + pier.width / 2 - 0.8, top, endZ + 1)).Position
	Props.lantern(folder, lanternAt)

	-- Trois points de pêche en quinconce, à plus de 7 studs les uns des autres (portée du prompt : 4,5).
	local spots = Instance.new("Folder")
	spots.Name = "FishingSpots"
	spots.Parent = model
	local spotOffsets = { Vector3.new(-2.2, 0, endZ + 16), Vector3.new(2.2, 0, endZ + 8), Vector3.new(0, 0, endZ + 1.5) }
	for i, offset in spotOffsets do
		local at = Vector3.new(pier.x + offset.X, top + 0.1, offset.Z)
		local spot = localBox(spots, origin, `Spot{i}`, at, Vector3.new(2, 0.2, 2), {
			Color = Color3.fromRGB(80, 200, 255),
			Material = Enum.Material.Neon,
			Transparency = 0.4,
			CanCollide = false,
		})
		local bobberWorld = (origin * CFrame.new(Vector3.new(at.X, 0, at.Z - 14))).Position
		spot:SetAttribute("World", WORLD_ID)
		spot:SetAttribute("BobberPosition", Vector3.new(bobberWorld.X, Plots.island.waterLevel, bobberWorld.Z))
		local prompt = Instance.new("ProximityPrompt")
		prompt.ActionText = "Pêcher"
		prompt.ObjectText = "Ponton"
		prompt.HoldDuration = 0
		prompt.MaxActivationDistance = 4.5
		prompt.RequiresLineOfSight = false
		prompt.Parent = spot
		CollectionService:AddTag(spot, "FishingSpot")
	end
end

-- Vrai modèle 3D du restaurant (fait dans Blender, importé dans le place) : ReplicatedStorage.Assets.Models.Restaurant,
-- pivot au centre du sol, façade vers -Z, attributs Width et Depth. S'il manque (rojo build local), on garde la coquille.
local function buildRestaurantModel(model: Model, origin: CFrame): boolean
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = assets and assets:FindFirstChild("Models")
	local template = models and models:FindFirstChild("Restaurant")
	if not template then
		return false
	end
	local r = Plots.layout.restaurant
	local clone = template:Clone()
	clone.Name = "Restaurant"
	if clone:IsA("Model") then
		clone:PivotTo(origin * CFrame.new(r.x, 0, r.z))
	end
	clone.Parent = model
	-- Lumière chaude à l'intérieur.
	local lamp = localBox(model, origin, "InteriorLight", Vector3.new(r.x, 4.5, r.z), Vector3.new(1, 1, 1), { Transparency = 1, CanCollide = false, CanQuery = false })
	local glow = Instance.new("PointLight")
	glow.Color = WARM
	glow.Range = 26
	glow.Brightness = 1.6
	glow.Shadows = false
	glow.Parent = lamp
	return true
end

local function buildRestaurantShell(model: Model, origin: CFrame)
	if buildRestaurantModel(model, origin) then
		return
	end
	local r = Plots.layout.restaurant
	local folder = Instance.new("Model")
	folder.Name = "RestaurantShell"
	folder.Parent = model
	local height = 6
	localBox(folder, origin, "Floor", Vector3.new(r.x, 0.5, r.z), Vector3.new(r.width, 1, r.depth), { Color = Color3.fromRGB(190, 150, 100), Material = Enum.Material.WoodPlanks })
	-- Murs : fond, deux côtés, façade avec une porte de 8 studs au milieu.
	local wallY = 1 + height / 2
	localBox(folder, origin, "WallBack", Vector3.new(r.x, wallY, r.z + r.depth / 2 - 0.5), Vector3.new(r.width, height, 1))
	for _, side in { -1, 1 } do
		localBox(folder, origin, "WallSide", Vector3.new(r.x + side * (r.width / 2 - 0.5), wallY, r.z), Vector3.new(1, height, r.depth))
	end
	local frontZ = r.z - r.depth / 2 + 0.5
	local halfSide = (r.width - 8) / 2
	for _, side in { -1, 1 } do
		localBox(folder, origin, "WallFront", Vector3.new(r.x + side * (4 + halfSide / 2), wallY, frontZ), Vector3.new(halfSide, height, 1))
	end
	localBox(folder, origin, "DoorBeam", Vector3.new(r.x, 1 + height - 1, frontZ), Vector3.new(8, 2, 1))
	-- Grandes baies vitrées sur la façade.
	for _, side in { -1, 1 } do
		localBox(folder, origin, "Window", Vector3.new(r.x + side * (4 + halfSide / 2), wallY, frontZ - 0.7), Vector3.new(halfSide - 3, 3, 0.4), { Color = WARM, Material = Enum.Material.Neon, Transparency = 0.25 })
	end
	-- Toit à deux pans, débord vers la mer et enseigne.
	local roofCf = origin * CFrame.new(r.x, 1 + height + 1, r.z)
	for _, side in { -1, 1 } do
		local p = Props.part(folder, {
			Name = "Roof",
			Size = Vector3.new(r.width + 3, 0.8, r.depth / 2 + 3),
			CFrame = roofCf * CFrame.new(0, 0, side * (r.depth / 4)) * CFrame.Angles(side * math.rad(18), 0, 0),
			Color = ROOF,
			Material = Enum.Material.SmoothPlastic,
		})
		p.Name = "Roof"
	end
	local sign = localBox(folder, origin, "Sign", Vector3.new(r.x, 1 + height - 0.2, frontZ - 1.4), Vector3.new(10, 2, 0.5), { Color = Color3.fromRGB(34, 60, 74), Material = Enum.Material.SmoothPlastic })
	local face = Instance.new("SurfaceGui")
	face.Face = Enum.NormalId.Front
	face.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	face.PixelsPerStud = 40
	face.Parent = sign
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundTransparency = 1
	text.Text = "SUSHI"
	text.TextColor3 = Color3.fromRGB(255, 240, 220)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.Parent = face
	-- Auvent rayé au-dessus de la terrasse et lumière chaude à l'intérieur.
	Props.awning(folder, origin * CFrame.new(r.x, 5.5, frontZ - 2.5), r.width - 8, 4, Color3.fromRGB(250, 250, 245), Color3.fromRGB(190, 70, 60))
	local lamp = localBox(folder, origin, "InteriorLight", Vector3.new(r.x, 4.5, r.z), Vector3.new(1, 1, 1), { Transparency = 1, CanCollide = false, CanQuery = false })
	local glow = Instance.new("PointLight")
	glow.Color = WARM
	glow.Range = 26
	glow.Brightness = 1.6
	glow.Shadows = false
	glow.Parent = lamp
	-- Terrasse devant la porte.
	localBox(folder, origin, "Terrace", Vector3.new(r.x, 0.45, frontZ - 5), Vector3.new(r.width - 6, 0.9, 9), { Color = STONE, Material = Enum.Material.Cobblestone })
end

local function buildAquarium(model: Model, origin: CFrame)
	local a = Plots.layout.aquarium
	local folder = Instance.new("Model")
	folder.Name = "AquariumShell"
	folder.Parent = model
	localBox(folder, origin, "Base", Vector3.new(a.x, 1.2, a.z), Vector3.new(a.width + 1, 2.4, a.depth + 1), { Color = DARK_WOOD, Material = Enum.Material.Wood })
	localBox(folder, origin, "Glass", Vector3.new(a.x, 2.4 + 3.2, a.z), Vector3.new(a.width, 6.4, a.depth), { Color = Color3.fromRGB(160, 225, 240), Material = Enum.Material.Glass, Transparency = 0.65 })
	localBox(folder, origin, "Water", Vector3.new(a.x, 2.4 + 2.8, a.z), Vector3.new(a.width - 0.6, 5.4, a.depth - 0.6), { Color = Color3.fromRGB(50, 190, 235), Material = Enum.Material.SmoothPlastic, Transparency = 0.3, CanCollide = false })
	localBox(folder, origin, "Sand", Vector3.new(a.x, 2.7, a.z), Vector3.new(a.width - 0.6, 0.6, a.depth - 0.6), { Color = Color3.fromRGB(235, 215, 160), Material = Enum.Material.Sand, CanCollide = false })
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(120, 220, 255)
	light.Range = 18
	light.Brightness = 1.5
	light.Parent = folder:FindFirstChild("Water") :: Instance
end

-- Ferme à poissons : enclos marin en filets, à droite du ponton, pour les gros poissons (géants compris).
-- Passerelle flottante avec poteaux et flotteurs, filets dans l'eau. La partie invisible « FarmZone »
-- (attribut Zone = "FishFarm") est le volume d'eau où le système d'aquarium fera nager les poissons.
local function buildFishFarm(model: Model, origin: CFrame)
	local f = Plots.layout.fishFarm
	local folder = Instance.new("Model")
	folder.Name = "FishFarm"
	folder.Parent = model
	local waterLocal = Plots.island.waterLevel - Plots.island.groundY -- niveau de la mer dans le repère du terrain
	local deckTop = waterLocal + 1
	local centerZ = f.startZ - f.length / 2
	local halfW, halfL = f.width / 2, f.length / 2
	-- Creuse le fond sous l'enclos : de l'eau jusqu'à la profondeur des filets (le fond côté plage est trop haut).
	local pitH = f.depth + 4
	local pitSize = Vector3.new(f.width + 4, pitH, f.length + 4)
	-- 1) vider (sable et roches) jusqu'à 14 studs au-dessus de la mer, 2) remettre l'eau pile au niveau de la mer.
	local terrain = Workspace.Terrain
	terrain:FillBlock(origin * CFrame.new(f.x, waterLocal + (14 - pitH) / 2, centerZ), Vector3.new(pitSize.X, pitH + 14, pitSize.Z), Enum.Material.Air)
	terrain:FillBlock(origin * CFrame.new(f.x, waterLocal - pitH / 2, centerZ), pitSize, Enum.Material.Water)
	-- Passerelle : quatre bandes de planches autour de l'enclos.
	local plank = { Color = WOOD, Material = Enum.Material.WoodPlanks }
	for _, side in { -1, 1 } do
		localBox(folder, origin, "Walkway", Vector3.new(f.x + side * halfW, deckTop - 0.2, centerZ), Vector3.new(1.8, 0.4, f.length + 1.8), plank)
		localBox(folder, origin, "Walkway", Vector3.new(f.x, deckTop - 0.2, centerZ + side * halfL), Vector3.new(f.width + 1.8, 0.4, 1.8), plank)
	end
	-- Poteaux et flotteurs.
	local function post(x: number, z: number)
		localBox(folder, origin, "Post", Vector3.new(x, deckTop + 1.1, z), Vector3.new(0.5, 2.2, 0.5), { Color = DARK_WOOD, Material = Enum.Material.Wood, CanCollide = false })
	end
	local function buoy(x: number, z: number, color: Color3)
		local ball = localBox(folder, origin, "Buoy", Vector3.new(x, waterLocal + 0.1, z), Vector3.one * 1.5, { Color = color, Material = Enum.Material.SmoothPlastic, CanCollide = false })
		ball.Shape = Enum.PartType.Ball
	end
	for i = 0, math.floor(f.length / 4) do
		local z = centerZ - halfL + i * 4
		for _, side in { -1, 1 } do
			if i % 2 == 0 then
				post(f.x + side * halfW, z)
			end
			buoy(f.x + side * (halfW + 1.4), z, if i % 2 == 0 then Color3.fromRGB(255, 140, 50) else Color3.fromRGB(250, 250, 245))
		end
	end
	for i = 0, math.floor(f.width / 4) do
		local x = f.x - halfW + i * 4
		for _, side in { -1, 1 } do
			if i % 2 == 0 then
				post(x, centerZ + side * halfL)
			end
			buoy(x, centerZ + side * (halfL + 1.4), if i % 2 == 0 then Color3.fromRGB(255, 140, 50) else Color3.fromRGB(250, 250, 245))
		end
	end
	-- Rambarde de corde entre les poteaux.
	for _, side in { -1, 1 } do
		localBox(folder, origin, "Rope", Vector3.new(f.x + side * halfW, deckTop + 1.9, centerZ), Vector3.new(0.15, 0.15, f.length), { Color = Color3.fromRGB(215, 190, 140), Material = Enum.Material.Fabric, CanCollide = false })
		localBox(folder, origin, "Rope", Vector3.new(f.x, deckTop + 1.9, centerZ + side * halfL), Vector3.new(f.width, 0.15, 0.15), { Color = Color3.fromRGB(215, 190, 140), Material = Enum.Material.Fabric, CanCollide = false })
	end
	-- Filets dans l'eau : quatre rideaux translucides qui descendent sous la surface.
	local net = { Color = Color3.fromRGB(225, 235, 225), Material = Enum.Material.SmoothPlastic, Transparency = 0.6, CanCollide = false }
	local netCenter = deckTop - (f.depth + 1) / 2
	for _, side in { -1, 1 } do
		localBox(folder, origin, "Net", Vector3.new(f.x + side * halfW, netCenter, centerZ), Vector3.new(0.2, f.depth + 1, f.length), net)
		localBox(folder, origin, "Net", Vector3.new(f.x, netCenter, centerZ + side * halfL), Vector3.new(f.width, f.depth + 1, 0.2), net)
	end
	-- Passerelle d'accès depuis le bout du ponton : une rampe vers la ferme.
	local pier = Plots.layout.pier
	local from = Vector3.new(pier.x + pier.width / 2 - 0.2, Plots.pierDeckTop, f.startZ - 3)
	local to = Vector3.new(f.x - halfW - 0.9, deckTop, f.startZ - 3)
	local ramp = Props.part(folder, {
		Name = "Ramp",
		Size = Vector3.new(3, 0.4, (to - from).Magnitude + 0.4),
		CFrame = origin * CFrame.lookAt((from + to) / 2, to),
		Color = WOOD,
		Material = Enum.Material.WoodPlanks,
	})
	ramp.Name = "Ramp"
	-- Volume d'eau où nageront les gros poissons.
	local zone = localBox(folder, origin, "FarmZone", Vector3.new(f.x, waterLocal - (f.depth - 1) / 2, centerZ), Vector3.new(f.width - 2, f.depth - 1, f.length - 2), { Transparency = 1, CanCollide = false, CanQuery = false })
	zone:SetAttribute("Zone", "FishFarm")
end

local function buildGarden(model: Model, origin: CFrame)
	local g = Plots.layout.garden
	local folder = Instance.new("Model")
	folder.Name = "Garden"
	folder.Parent = model
	localBox(folder, origin, "Lawn", Vector3.new(g.x, 0.1, g.z), Vector3.new(g.width, 0.2, g.depth), { Color = Color3.fromRGB(110, 190, 90), Material = Enum.Material.Grass })
	-- Zone de décor : sera remplie par les objets placés par le joueur.
	local zone = localBox(folder, origin, "CustomizeZone", Vector3.new(g.x, 1.5, g.z), Vector3.new(g.width, 3, g.depth), { Transparency = 1, CanCollide = false, CanQuery = false })
	zone:SetAttribute("Zone", "Garden")
	-- Quelques massifs provisoires (remplacés par de vrais modèles 3D).
	local colors = { Color3.fromRGB(255, 120, 150), Color3.fromRGB(255, 210, 90), Color3.fromRGB(190, 140, 255) }
	for i, color in colors do
		localBox(folder, origin, "Flowers", Vector3.new(g.x - 6 + i * 5, 0.6, g.z + g.depth / 2 - 2), Vector3.new(3.4, 1, 3.4), { Color = color, Material = Enum.Material.Grass })
	end
	-- Allée de pavés de la porte au ponton.
	local pier, door = Plots.layout.pier, Plots.layout.restaurant
	local startZ = door.z - door.depth / 2 - 10
	for z = startZ, pier.startZ, -4 do
		local t = (startZ - z) / math.max(1, startZ - pier.startZ)
		localBox(folder, origin, "Path", Vector3.new(door.x + (pier.x - door.x) * t, 0.15, z), Vector3.new(5, 0.3, 3.4), { Color = STONE, Material = Enum.Material.Cobblestone })
	end
end

local function buildNamePlate(model: Model, origin: CFrame)
	local s = Plots.layout.sign
	local post = localBox(model, origin, "NamePlate", Vector3.new(s.x, 3.5, s.z), Vector3.new(0.8, 7, 0.8), { Color = DARK_WOOD, Material = Enum.Material.Wood })
	local gui = Instance.new("BillboardGui")
	gui.Name = "NameGui"
	gui.Size = UDim2.fromOffset(220, 46)
	gui.StudsOffset = Vector3.new(0, 5.5, 0)
	gui.MaxDistance = 140
	gui.Parent = post
	local label = Instance.new("TextLabel")
	label.Name = "Label"
	label.Size = UDim2.fromScale(1, 1)
	label.BackgroundColor3 = Color3.fromRGB(20, 40, 60)
	label.BackgroundTransparency = 0.2
	label.TextColor3 = CYAN
	label.Font = Enum.Font.GothamBold
	label.TextScaled = true
	label.Text = "Terrain libre"
	label.Parent = gui
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 10)
	corner.Parent = label
end

-- Construit le terrain `slot` dans `parent` et renvoie son modèle.
function Plot.build(parent: Instance, slot: number): Model
	local origin = Plots.slotCFrame(slot)
	local model = Instance.new("Model")
	model.Name = `Plot{slot}`
	model:SetAttribute("Slot", slot)
	model:SetAttribute("OwnerUserId", 0)
	-- Socle du terrain (dalle pavée sous les bâtiments, bords adoucis par la pelouse alentour).
	localBox(model, origin, "Pad", Vector3.new(0, 0.05, 0), Vector3.new(Plots.size.width, 0.1, Plots.size.depth), { Color = Color3.fromRGB(120, 190, 95), Material = Enum.Material.Grass })
	buildPier(model, origin)
	buildRestaurantShell(model, origin)
	buildAquarium(model, origin)
	buildFishFarm(model, origin)
	buildGarden(model, origin)
	buildNamePlate(model, origin)
	model.Parent = parent
	return model
end

return Plot
