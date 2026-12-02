--!strict
-- Gabarit d'un terrain personnel, en low-poly coloré (Art/LowPoly, Art/IslandArt) : pelouse, ponton de planches qui avance
-- dans le lac avec 3 points de pêche, restaurant en bois chaleureux (toit sombre, lanternes), aquarium vitré,
-- jardin (zone de décor du joueur) et petite ferme à poissons flottante. Toutes les tailles viennent de Data/Plots.
-- Coût : environ 95 pièces et 1 lumière par terrain.
--
-- Le modèle porte : attribut Slot (1 à Plots.slotCount), attribut OwnerUserId (0 = libre), un BillboardGui « NameGui »
-- (TextLabel « Label ») sur la partie « NamePlate », une partie « CustomizeZone » (attribut Zone = "Garden") et, dans
-- « FishFarm », une partie « FarmZone » (attribut Zone = "FishFarm"). Les points de pêche sont dans « FishingSpots »
-- (Spot1 à Spot3), taggés « FishingSpot » comme ceux de la Baie des débuts.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Plots = require(Shared.Data.Plots)
local LowPoly = require(Shared.Art.LowPoly)
local IslandArt = require(Shared.Art.IslandArt)

local Plot = {}

local P = LowPoly.Palette
local WORLD_ID = "StarterBay" -- les prises du terrain viennent du seul monde actuel
local CYAN = Color3.fromRGB(70, 230, 255)

-- Une couleur d'accent par terrain (rideau d'entrée et tabourets du restaurant) : on reconnaît son terrain de loin.
local ACCENTS = {
	Color3.fromRGB(214, 66, 56), -- rouge
	Color3.fromRGB(58, 110, 204), -- bleu
	Color3.fromRGB(40, 176, 160), -- turquoise
	Color3.fromRGB(150, 94, 204), -- violet
	Color3.fromRGB(240, 140, 40), -- orange
	Color3.fromRGB(236, 110, 170), -- rose
	Color3.fromRGB(84, 176, 70), -- vert
	Color3.fromRGB(240, 196, 60), -- or
}

-- Pièce posée dans le repère local du terrain (`at` = centre de la pièce). Sans collision par défaut.
local function box(parent: Instance, origin: CFrame, name: string, at: Vector3, size: Vector3, props: { [string]: any }?): BasePart
	local p = LowPoly.part(parent, {
		Name = name,
		CFrame = origin * CFrame.new(at),
		Size = size,
		Color = P.wood,
		Material = Enum.Material.WoodPlanks,
		CanCollide = false,
	})
	if props then
		for key, value in props do
			(p :: any)[key] = value
		end
	end
	return p
end

local function folderModel(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

-- Distance horizontale d'un point du monde au centre du lac.
local function lakeDistance(position: Vector3): number
	local c = Plots.island.center
	return Vector2.new(position.X - c.X, position.Z - c.Z).Magnitude
end

local function buildPad(model: Model, origin: CFrame)
	local w, pad = Plots.size.width, Plots.layout.pad
	-- Bordure de terre battue et pelouse plus claire : le terrain se distingue de la grande plaine.
	box(model, origin, "PadEdge", Vector3.new(0, 0.025, pad.z), Vector3.new(w + 2, 0.05, pad.depth + 2), { Color = P.dirt, Material = Enum.Material.Ground, CastShadow = false })
	box(model, origin, "Pad", Vector3.new(0, 0.045, pad.z), Vector3.new(w, 0.09, pad.depth), { Color = P.grassLight, Material = Enum.Material.Grass, CastShadow = false })
end

local function buildPier(model: Model, origin: CFrame)
	local pier = Plots.layout.pier
	local top = Plots.pierDeckTop
	local folder = folderModel(model, "Pier")
	local midZ = pier.startZ - pier.length / 2
	local endZ = pier.startZ - pier.length
	local halfW = pier.width / 2

	-- Plancher de bois sombre et planches claires posées dessus (l'écart laisse voir le bois sombre).
	box(folder, origin, "Deck", Vector3.new(pier.x, top - 0.25, midZ), Vector3.new(pier.width, 0.5, pier.length), { Color = P.woodDark, CanCollide = true })
	for i = 0, 5 do
		local shade = if i % 2 == 0 then P.woodLight else P.woodLight:Lerp(P.wood, 0.5)
		box(folder, origin, "Board", Vector3.new(pier.x, top + 0.04, pier.startZ - 3 - i * 7), Vector3.new(pier.width - 0.4, 0.08, 5.2), { Color = shade, CastShadow = false })
	end

	-- Pilotis qui descendent jusqu'au fond du lac (longueur adaptée au plateau sous chaque pilier), poteaux et rambardes.
	local deckWorldY = origin.Position.Y + top - 0.3
	for _, z in { pier.startZ - 3, pier.startZ - 19, endZ + 4 } do
		for _, side in { -1, 1 } do
			local x = pier.x + side * (halfW - 0.5)
			local world = origin:PointToWorldSpace(Vector3.new(x, 0, z))
			local bottom = Plots.lakeBedTop(lakeDistance(world)) - 0.3
			local length = math.max(1, deckWorldY - bottom)
			LowPoly.part(folder, {
				Name = "Pile",
				Size = Vector3.new(0.8, length, 0.8),
				CFrame = CFrame.new(world.X, bottom + length / 2, world.Z),
				Color = P.woodDark,
				Material = Enum.Material.Wood,
				CanCollide = false,
			})
			box(folder, origin, "Post", Vector3.new(x, top + 1.1, z), Vector3.new(0.4, 2.2, 0.4), { Color = P.woodDark, Material = Enum.Material.Wood, CastShadow = false })
		end
	end
	for _, side in { -1, 1 } do
		box(folder, origin, "Rail", Vector3.new(pier.x + side * (halfW - 0.5), top + 2, midZ), Vector3.new(0.25, 0.25, pier.length - 8), { Color = P.wood, Material = Enum.Material.Wood, CastShadow = false })
	end

	-- Lanternes (sans lumière) au bout du ponton et à son départ.
	IslandArt.lantern(folder, origin:PointToWorldSpace(Vector3.new(pier.x + halfW - 0.5, top, endZ + 1)))
	IslandArt.lantern(folder, origin:PointToWorldSpace(Vector3.new(pier.x - halfW + 0.5, top, pier.startZ - 1.5)))

	-- Trois points de pêche en quinconce sur la partie dans le lac, à plus de 7 studs les uns des autres (portée du prompt : 4,5).
	local spots = Instance.new("Folder")
	spots.Name = "FishingSpots"
	spots.Parent = model
	local spotOffsets = { Vector3.new(-2.2, 0, endZ + 16), Vector3.new(2.2, 0, endZ + 8), Vector3.new(0, 0, endZ + 1.5) }
	for i, offset in spotOffsets do
		local at = Vector3.new(pier.x + offset.X, top + 0.1, offset.Z)
		local spot = box(spots, origin, `Spot{i}`, at, Vector3.new(2, 0.2, 2), {
			Color = Color3.fromRGB(80, 200, 255),
			Material = Enum.Material.Neon,
			Transparency = 0.4,
			CastShadow = false,
		})
		-- Le bouchon tombe 14 studs plus loin vers le lac, à la surface de l'eau du lac (pas au niveau de la mer).
		local bobberWorld = origin:PointToWorldSpace(Vector3.new(at.X, 0, at.Z - 14))
		spot:SetAttribute("World", WORLD_ID)
		spot:SetAttribute("BobberPosition", Vector3.new(bobberWorld.X, Plots.lake.surfaceY + 0.05, bobberWorld.Z))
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

local function buildRestaurant(model: Model, origin: CFrame, slot: number)
	local r = Plots.layout.restaurant
	IslandArt.restaurant(model, origin * CFrame.new(r.x, 0, r.z), r.width, r.depth, ACCENTS[(slot - 1) % #ACCENTS + 1])
end

local function buildAquarium(model: Model, origin: CFrame)
	local a = Plots.layout.aquarium
	local folder = folderModel(model, "AquariumShell")
	local seaBlue = Color3.fromRGB(50, 190, 235)
	box(folder, origin, "Base", Vector3.new(a.x, 1.2, a.z), Vector3.new(a.width + 1, 2.4, a.depth + 1), { Color = P.woodDark, Material = Enum.Material.Wood, CanCollide = true })
	box(folder, origin, "Glass", Vector3.new(a.x, 2.4 + 3.2, a.z), Vector3.new(a.width, 6.4, a.depth), { Color = Color3.fromRGB(160, 225, 240), Material = Enum.Material.Glass, Transparency = 0.65, CanCollide = true, CastShadow = false })
	box(folder, origin, "Water", Vector3.new(a.x, 2.4 + 2.8, a.z), Vector3.new(a.width - 0.6, 5.4, a.depth - 0.6), { Color = seaBlue, Material = Enum.Material.SmoothPlastic, Transparency = 0.3, CastShadow = false })
	box(folder, origin, "Sand", Vector3.new(a.x, 2.7, a.z), Vector3.new(a.width - 0.6, 0.6, a.depth - 0.6), { Color = P.sand, Material = Enum.Material.Sand, CastShadow = false })
end

-- Ferme à poissons : petit enclos flottant dans le lac, à droite du ponton, pour les gros poissons.
-- Passerelle avec poteaux et bouées, filets translucides qui descendent presque jusqu'au fond. La partie invisible « FarmZone »
-- (attribut Zone = "FishFarm") est le volume d'eau où le système d'aquarium fera nager les poissons.
local function buildFishFarm(model: Model, origin: CFrame)
	local f = Plots.layout.fishFarm
	local folder = folderModel(model, "FishFarm")
	local surfaceLocal = Plots.lake.surfaceY - Plots.island.groundY -- surface du lac dans le repère du terrain
	local deckTop = Plots.pierDeckTop - 0.1
	local cx, cz = f.x, f.startZ - f.length / 2
	local halfW, halfL = f.width / 2, f.length / 2
	local plank = { Color = P.woodLight, CanCollide = true }
	-- Passerelle : quatre bandes de planches autour de l'enclos.
	for _, side in { -1, 1 } do
		box(folder, origin, "Walkway", Vector3.new(cx + side * halfW, deckTop - 0.2, cz), Vector3.new(1.6, 0.4, f.length + 1.6), plank)
		box(folder, origin, "Walkway", Vector3.new(cx, deckTop - 0.2, cz + side * halfL), Vector3.new(f.width + 1.6, 0.4, 1.6), plank)
	end
	-- Poteaux aux quatre coins, bouées au milieu de chaque côté (cubes à 45 degrés : pas de Ball).
	for _, sx in { -1, 1 } do
		for _, sz in { -1, 1 } do
			box(folder, origin, "Post", Vector3.new(cx + sx * halfW, deckTop + 1.1, cz + sz * halfL), Vector3.new(0.5, 2.2, 0.5), { Color = P.woodDark, Material = Enum.Material.Wood, CastShadow = false })
		end
	end
	local buoys = {
		Vector3.new(cx - halfW - 1.4, surfaceLocal + 0.1, cz),
		Vector3.new(cx + halfW + 1.4, surfaceLocal + 0.1, cz),
		Vector3.new(cx, surfaceLocal + 0.1, cz - halfL - 1.4),
		Vector3.new(cx, surfaceLocal + 0.1, cz + halfL + 1.4),
	}
	for i, at in buoys do
		local b = box(folder, origin, "Buoy", at, Vector3.one * 1.2, { Color = if i % 2 == 0 then P.white else P.orange, Material = Enum.Material.SmoothPlastic, CastShadow = false })
		b.CFrame = b.CFrame * CFrame.Angles(0, math.rad(45), 0)
	end
	-- Filets dans l'eau : quatre rideaux translucides.
	local net = { Color = Color3.fromRGB(225, 235, 225), Material = Enum.Material.SmoothPlastic, Transparency = 0.6, CastShadow = false }
	local netY = surfaceLocal - f.depth / 2
	for _, side in { -1, 1 } do
		box(folder, origin, "Net", Vector3.new(cx + side * halfW, netY, cz), Vector3.new(0.2, f.depth, f.length), net)
		box(folder, origin, "Net", Vector3.new(cx, netY, cz + side * halfL), Vector3.new(f.width, f.depth, 0.2), net)
	end
	-- Passerelle d'accès : du bord du ponton à la ferme.
	local pier = Plots.layout.pier
	local from = origin:PointToWorldSpace(Vector3.new(pier.x + pier.width / 2 - 0.2, 0, cz))
	local to = origin:PointToWorldSpace(Vector3.new(cx - halfW - 0.8, 0, cz))
	LowPoly.strip(folder, "Ramp", from, to, 2.6, origin.Position.Y + deckTop, P.woodLight, Enum.Material.WoodPlanks, true)
	-- Volume d'eau où nageront les gros poissons.
	local zone = box(folder, origin, "FarmZone", Vector3.new(cx, surfaceLocal - (f.depth - 1) / 2, cz), Vector3.new(f.width - 2, f.depth - 1, f.length - 2), { Transparency = 1, CanQuery = false, CastShadow = false })
	zone:SetAttribute("Zone", "FishFarm")
end

local function buildGarden(model: Model, origin: CFrame)
	local g = Plots.layout.garden
	local folder = folderModel(model, "Garden")
	box(folder, origin, "Lawn", Vector3.new(g.x, 0.055, g.z), Vector3.new(g.width, 0.1, g.depth), { Color = P.grass, Material = Enum.Material.Grass, CastShadow = false })
	-- Zone de décor : sera remplie par les objets placés par le joueur.
	local zone = box(folder, origin, "CustomizeZone", Vector3.new(g.x, 1.5, g.z), Vector3.new(g.width, 3, g.depth), { Transparency = 1, CanQuery = false, CastShadow = false })
	zone:SetAttribute("Zone", "Garden")
	-- Massifs de fleurs aux coins et deux buissons.
	for i, x in { -g.width / 2 + 2, g.width / 2 - 2, 0 } do
		box(folder, origin, "Flowers", Vector3.new(x, 0.5, g.z + g.depth / 2 - 1.2), Vector3.new(3, 0.9, 1.6), { Color = P.flowers[i], Material = Enum.Material.Grass, CastShadow = false })
	end
	for i, x in { -g.width / 2 + 1.5, g.width / 2 - 1.5 } do
		IslandArt.bush(folder, origin:PointToWorldSpace(Vector3.new(x, 0.1, g.z - g.depth / 2 + 1.5)), 0.9, 40 + i)
	end
	-- Allée de pavés de la marche du restaurant au début du ponton.
	local r, pier = Plots.layout.restaurant, Plots.layout.pier
	local from = origin:PointToWorldSpace(Vector3.new(r.x, 0, r.z - r.depth / 2 - 10.4))
	local to = origin:PointToWorldSpace(Vector3.new(pier.x, 0, pier.startZ))
	LowPoly.strip(folder, "Path", from, to, 3.6, origin.Position.Y + 0.12, P.stone, Enum.Material.Cobblestone, false)
end

local function buildNamePlate(model: Model, origin: CFrame)
	local s = Plots.layout.sign
	local post = box(model, origin, "NamePlate", Vector3.new(s.x, 3.5, s.z), Vector3.new(0.8, 7, 0.8), { Color = P.woodDark, Material = Enum.Material.Wood, CanCollide = true })
	box(model, origin, "NamePlateCap", Vector3.new(s.x, 7.2, s.z), Vector3.new(1.6, 0.4, 1.6), { Color = Color3.fromRGB(72, 52, 60), Material = Enum.Material.SmoothPlastic, CastShadow = false })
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

-- Construit le terrain `slot` (1 à Plots.slotCount) dans `parent` et renvoie son modèle.
function Plot.build(parent: Instance, slot: number): Model
	local origin = Plots.slotCFrame(slot)
	local model = Instance.new("Model")
	model.Name = `Plot{slot}`
	model:SetAttribute("Slot", slot)
	model:SetAttribute("OwnerUserId", 0)
	buildPad(model, origin)
	buildPier(model, origin)
	buildRestaurant(model, origin, slot)
	buildAquarium(model, origin)
	buildFishFarm(model, origin)
	buildGarden(model, origin)
	buildNamePlate(model, origin)
	model.Parent = parent
	return model
end

return Plot
