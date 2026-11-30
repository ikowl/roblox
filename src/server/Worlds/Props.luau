--!strict
-- Éléments de décor voxel réutilisables pour tous les mondes : palmiers, phare, cabanes,
-- tonneaux, caisses, lanternes, barque, feu de camp, statue de poisson.
-- Chaque fonction construit un Model et le range dans `parent`.
-- Ces chiffres sont des tailles de décor (art), pas des chiffres de gameplay.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local FishArt = require(ReplicatedStorage:WaitForChild("Shared").Art.FishArt)

local Props = {}

local WOOD = Color3.fromRGB(140, 100, 60)
local DARK_WOOD = Color3.fromRGB(95, 65, 40)
local WARM_LIGHT = Color3.fromRGB(255, 196, 120)

function Props.part(parent: Instance, props: { [string]: any }, className: string?): BasePart
	local p = Instance.new((className or "Part") :: any) :: BasePart
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	for key, value in props do
		(p :: any)[key] = value
	end
	p.Parent = parent
	return p
end

local function model(parent: Instance, name: string): Model
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = parent
	return m
end

-- Cylindre debout (les cylindres Roblox sont couchés sur X par défaut).
local function column(parent: Instance, center: Vector3, height: number, diameter: number, props: { [string]: any }): BasePart
	local p = Props.part(parent, props) :: Part
	p.Shape = Enum.PartType.Cylinder
	p.Size = Vector3.new(height, diameter, diameter)
	p.CFrame = CFrame.new(center) * CFrame.Angles(0, 0, math.rad(90))
	return p
end

local function voxelPalm(parent: Instance, base: Vector3, height: number, lean: Vector3): Model
	local m = model(parent, "Palm")
	local segments = math.max(3, math.floor(height / 1.6))
	local top = base
	for i = 0, segments - 1 do
		local t = i / segments
		local center = base + Vector3.new(0, 0.8 + i * 1.6, 0) + lean * (t * t)
		Props.part(m, {
			Name = "Trunk",
			Size = Vector3.new(1.3 - t * 0.4, 1.7, 1.3 - t * 0.4),
			CFrame = CFrame.new(center) * CFrame.Angles(0, i * 0.5, 0),
			Color = if i % 2 == 0 then Color3.fromRGB(150, 110, 70) else Color3.fromRGB(125, 90, 58),
			Material = Enum.Material.Wood,
		})
		top = center + Vector3.new(0, 0.8, 0)
	end
	local leafColors = { Color3.fromRGB(70, 160, 60), Color3.fromRGB(55, 135, 50) }
	for i = 0, 6 do
		local root = CFrame.new(top) * CFrame.Angles(0, i * (2 * math.pi / 7) + lean.X, 0) * CFrame.Angles(math.rad(-12), 0, 0)
		local color = leafColors[i % 2 + 1]
		Props.part(m, { Name = "Leaf", Size = Vector3.new(1.8, 0.3, 3.6), CFrame = root * CFrame.new(0, 0, -1.8), Color = color, Material = Enum.Material.Grass, CanCollide = false })
		Props.part(m, { Name = "LeafTip", Size = Vector3.new(1.2, 0.25, 3), CFrame = root * CFrame.new(0, 0, -3.6) * CFrame.Angles(math.rad(-38), 0, 0) * CFrame.new(0, 0, -1.4), Color = color, Material = Enum.Material.Grass, CanCollide = false })
	end
	for i = 0, 2 do
		local a = i * 2.1
		local p = Props.part(m, { Name = "Coconut", Size = Vector3.new(0.8, 0.8, 0.8), Position = top + Vector3.new(math.cos(a) * 0.7, -0.7, math.sin(a) * 0.7), Color = Color3.fromRGB(90, 60, 35) }) :: Part
		p.Shape = Enum.PartType.Ball
	end
	return m
end

-- Phare rayé rouge et blanc. Sa lampe est éteinte : c'est l'histoire du Vieux Brochet.
local function voxelLighthouse(parent: Instance, base: Vector3, facing: Vector3): Model
	local m = model(parent, "Lighthouse")
	local stone = Color3.fromRGB(130, 128, 120)
	column(m, base + Vector3.new(0, 1, 0), 2, 10, { Name = "Plinth", Color = stone, Material = Enum.Material.Cobblestone })
	local y = base.Y + 2
	local diameter = 7
	for i = 0, 5 do
		column(m, Vector3.new(base.X, y + 2, base.Z), 4, diameter, {
			Name = "Tower",
			Color = if i % 2 == 0 then Color3.fromRGB(240, 238, 230) else Color3.fromRGB(200, 55, 50),
			Material = Enum.Material.Concrete,
		})
		y += 4
		diameter -= 0.45
	end
	column(m, Vector3.new(base.X, y + 0.3, base.Z), 0.6, diameter + 2.4, { Name = "Gallery", Color = Color3.fromRGB(45, 45, 50), Material = Enum.Material.Metal })
	column(m, Vector3.new(base.X, y + 2.1, base.Z), 3, diameter - 0.4, { Name = "LanternRoom", Color = Color3.fromRGB(180, 210, 220), Material = Enum.Material.Glass, Transparency = 0.55 })
	local lamp = Props.part(m, { Name = "Lamp", Size = Vector3.new(1.8, 1.8, 1.8), Position = Vector3.new(base.X, y + 2.1, base.Z), Color = Color3.fromRGB(70, 70, 64), Material = Enum.Material.Glass }) :: Part
	lamp.Shape = Enum.PartType.Ball
	lamp:SetAttribute("Lit", false) -- le rallumer pourra devenir une quête
	column(m, Vector3.new(base.X, y + 4.1, base.Z), 1, diameter, { Name = "Roof", Color = Color3.fromRGB(200, 55, 50), Material = Enum.Material.Metal })
	column(m, Vector3.new(base.X, y + 5, base.Z), 0.8, diameter - 1.6, { Name = "Roof", Color = Color3.fromRGB(200, 55, 50), Material = Enum.Material.Metal })
	column(m, Vector3.new(base.X, y + 5.7, base.Z), 0.6, 1.4, { Name = "Roof", Color = Color3.fromRGB(45, 45, 50), Material = Enum.Material.Metal })
	Props.part(m, { Name = "Spike", Size = Vector3.new(0.2, 2, 0.2), Position = Vector3.new(base.X, y + 7, base.Z), Color = Color3.fromRGB(45, 45, 50), Material = Enum.Material.Metal })

	-- Porte et fenêtres tournées vers `facing`
	local flat = Vector3.new(facing.X, base.Y, facing.Z)
	local look = CFrame.lookAt(Vector3.new(base.X, base.Y, base.Z), flat)
	Props.part(m, { Name = "Door", Size = Vector3.new(2, 3.2, 0.4), CFrame = look * CFrame.new(0, 3.6, -3.45), Color = DARK_WOOD, Material = Enum.Material.WoodPlanks })
	for i, h in { 9, 15, 21 } do
		local side = CFrame.Angles(0, (i - 2) * 0.9, 0)
		local radius = (7 - 0.45 * math.floor((h - 2) / 4)) / 2
		Props.part(m, { Name = "Window", Size = Vector3.new(1, 1.4, 0.4), CFrame = look * side * CFrame.new(0, h, -radius), Color = Color3.fromRGB(30, 40, 55), Material = Enum.Material.Glass })
	end
	return m
end

-- Cabane de pêcheur (murs de couleur `wallColor`, bois par défaut), porte tournée vers -Z du CFrame donné (posé au sol).
-- Vrais modèles 3D (importés dans le place : ReplicatedStorage.Assets.Models). Ils sont posés au sol,
-- mis à l'échelle sur une hauteur voulue ; s'il manque un modèle on garde la version en formes simples.
local function assetModel(parent: Instance, assetName: string, name: string, base: Vector3, height: number, yawRad: number): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = assets and assets:FindFirstChild("Models")
	local source = models and models:FindFirstChild(assetName)
	if not source or not source:IsA("Model") then
		return nil
	end
	local m = source:Clone()
	m.Name = name
	local extents = m:GetExtentsSize()
	if extents.Y > 0.01 then
		m:ScaleTo(m:GetScale() * height / extents.Y)
	end
	m:PivotTo(CFrame.new(base) * CFrame.Angles(0, yawRad, 0))
	m.Parent = parent
	return m
end

local PALM_VARIANTS = { "Palm_A", "Palm_B", "Palm_C" }
local LIGHTHOUSE_HEIGHT = 30 -- hauteur d'art du phare 3D

function Props.palm(parent: Instance, base: Vector3, height: number, lean: Vector3): Model
	local key = math.floor(base.X * 7 + base.Z * 13)
	local asset = assetModel(parent, PALM_VARIANTS[key % 3 + 1], "Palm", base, height, (key % 628) / 100)
	return asset or voxelPalm(parent, base, height, lean)
end

function Props.lighthouse(parent: Instance, base: Vector3, facing: Vector3): Model
	local flat = Vector3.new(facing.X - base.X, 0, facing.Z - base.Z)
	local yaw = if flat.Magnitude > 0.01 then math.atan2(-flat.X, -flat.Z) else 0
	local asset = assetModel(parent, "Lighthouse", "Lighthouse", base, LIGHTHOUSE_HEIGHT, yaw)
	return asset or voxelLighthouse(parent, base, facing)
end

-- Arbres 3D : tous les modèles « Tree_* » de Assets.Models (feuillus colorés). Renvoie nil s'il n'y en a pas.
local TREE_HEIGHT = 11 -- hauteur d'art à l'échelle 1
function Props.treeModel(parent: Instance, base: Vector3, scale: number): Model?
	local assets = ReplicatedStorage:FindFirstChild("Assets")
	local models = assets and assets:FindFirstChild("Models")
	if not models then
		return nil
	end
	local names = {}
	for _, child in models:GetChildren() do
		if child:IsA("Model") and string.sub(child.Name, 1, 5) == "Tree_" then
			table.insert(names, child.Name)
		end
	end
	if #names == 0 then
		return nil
	end
	table.sort(names)
	local key = math.floor(base.X * 5 + base.Z * 11)
	return assetModel(parent, names[key % #names + 1], "Tree", base, TREE_HEIGHT * scale, (key % 628) / 100)
end

function Props.hut(parent: Instance, cf: CFrame, roofColor: Color3, wallColor: Color3?): Model
	local m = model(parent, "Hut")
	local WOOD = wallColor or WOOD
	local w, d, h = 8, 7, 5
	Props.part(m, { Name = "Floor", Size = Vector3.new(w + 1, 0.6, d + 1), CFrame = cf * CFrame.new(0, 0.3, 0), Color = DARK_WOOD, Material = Enum.Material.WoodPlanks })
	Props.part(m, { Name = "WallBack", Size = Vector3.new(w, h, 0.5), CFrame = cf * CFrame.new(0, h / 2 + 0.6, d / 2), Color = WOOD, Material = Enum.Material.WoodPlanks })
	Props.part(m, { Name = "WallFront", Size = Vector3.new(w, h, 0.5), CFrame = cf * CFrame.new(0, h / 2 + 0.6, -d / 2), Color = WOOD, Material = Enum.Material.WoodPlanks })
	for _, x in { -w / 2, w / 2 } do
		Props.part(m, { Name = "WallSide", Size = Vector3.new(0.5, h, d), CFrame = cf * CFrame.new(x, h / 2 + 0.6, 0), Color = WOOD, Material = Enum.Material.WoodPlanks })
	end
	for _, x in { -w / 2, w / 2 } do
		for _, z in { -d / 2, d / 2 } do
			Props.part(m, { Name = "Beam", Size = Vector3.new(0.7, h + 0.4, 0.7), CFrame = cf * CFrame.new(x, h / 2 + 0.6, z), Color = DARK_WOOD, Material = Enum.Material.Wood })
		end
	end
	Props.part(m, { Name = "Door", Size = Vector3.new(2, 3.4, 0.2), CFrame = cf * CFrame.new(-1.5, 2.3, -d / 2 - 0.3), Color = DARK_WOOD, Material = Enum.Material.WoodPlanks })
	Props.part(m, { Name = "Window", Size = Vector3.new(1.6, 1.2, 0.2), CFrame = cf * CFrame.new(1.8, 3.4, -d / 2 - 0.3), Color = WARM_LIGHT, Material = Enum.Material.Neon, Transparency = 0.2 })
	-- Toit à deux pentes (le côté haut d'un WedgePart est vers +Z).
	local rh, rd = 2.6, d / 2 + 0.8
	Props.part(m, { Name = "Roof", Size = Vector3.new(w + 1.6, rh, rd), CFrame = cf * CFrame.new(0, h + 0.6 + rh / 2, -rd / 2), Color = roofColor, Material = Enum.Material.Fabric }, "WedgePart")
	Props.part(m, { Name = "Roof", Size = Vector3.new(w + 1.6, rh, rd), CFrame = cf * CFrame.new(0, h + 0.6 + rh / 2, rd / 2) * CFrame.Angles(0, math.pi, 0), Color = roofColor, Material = Enum.Material.Fabric }, "WedgePart")
	local light = Instance.new("PointLight")
	light.Color = WARM_LIGHT
	light.Range = 10
	light.Brightness = 0.8
	light.Parent = m:FindFirstChild("Window")
	return m
end

-- Auvent rayé (bandes alternées) au-dessus d'un comptoir : `cf` = centre du toit, largeur sur X.
function Props.awning(parent: Instance, cf: CFrame, width: number, depth: number, colorA: Color3, colorB: Color3): Model
	local m = model(parent, "Awning")
	local n = 8
	for i = 1, n do
		local x = -width / 2 + (i - 0.5) * width / n
		Props.part(m, {
			Name = "Stripe",
			Size = Vector3.new(width / n, 0.3, depth),
			CFrame = cf * CFrame.new(x, 0, 0) * CFrame.Angles(math.rad(8), 0, 0),
			Color = if i % 2 == 0 then colorA else colorB,
			Material = Enum.Material.Fabric,
		})
	end
	return m
end

-- Dôme doré posé sur une cabane ou un bâtiment (`top` = centre de la base).
function Props.dome(parent: Instance, top: Vector3, diameter: number): Model
	local m = model(parent, "Dome")
	local ball = Props.part(m, { Name = "Dome", Size = Vector3.new(diameter, diameter, diameter), Position = top + Vector3.new(0, diameter * 0.15, 0), Color = Color3.fromRGB(240, 200, 90), Material = Enum.Material.Metal }) :: Part
	ball.Shape = Enum.PartType.Ball
	Props.part(m, { Name = "Spike", Size = Vector3.new(0.2, diameter * 0.5, 0.2), Position = top + Vector3.new(0, diameter * 0.75, 0), Color = Color3.fromRGB(240, 200, 90), Material = Enum.Material.Metal })
	return m
end

-- Grand arbre repère : tronc épais, couronne en boules pastel et lanternes dorées qui brillent.
function Props.greatTree(parent: Instance, base: Vector3, height: number): Model
	local m = model(parent, "GreatTree")
	local bark = Color3.fromRGB(170, 130, 90)
	column(m, base + Vector3.new(0, height * 0.35, 0), height * 0.7, height * 0.2, { Name = "Trunk", Color = bark, Material = Enum.Material.Wood })
	for i = 0, 3 do
		local a = i * math.pi / 2
		column(m, base + Vector3.new(math.cos(a) * height * 0.16, 0.6, math.sin(a) * height * 0.16), 1.2, height * 0.08, { Name = "Root", Color = bark, Material = Enum.Material.Wood })
	end
	local top = base + Vector3.new(0, height * 0.75, 0)
	local greens = { Color3.fromRGB(110, 200, 150), Color3.fromRGB(80, 175, 130), Color3.fromRGB(140, 215, 170) }
	local offsets = {
		Vector3.new(0, 0, 0), Vector3.new(5, -1, 1), Vector3.new(-4, -1.5, 3), Vector3.new(1, -1, -5),
		Vector3.new(-5, -0.5, -2), Vector3.new(3, 2.5, 3), Vector3.new(-2, 3, -1),
	}
	for i, o in offsets do
		local size = height * (if i == 1 then 0.62 else 0.42)
		local ball = Props.part(m, { Name = "Leaves", Size = Vector3.new(size, size * 0.8, size), Position = top + o * (height / 12), Color = greens[i % 3 + 1], Material = Enum.Material.Grass, CanCollide = false }) :: Part
		ball.Shape = Enum.PartType.Ball
	end
	for i = 0, 8 do
		local a = i * 2.4
		local r = height * (0.22 + (i % 3) * 0.06)
		local orb = Props.part(m, { Name = "Orb", Size = Vector3.new(0.9, 0.9, 0.9), Position = top + Vector3.new(math.cos(a) * r, -height * 0.17 - (i % 2) * 1.2, math.sin(a) * r), Color = Color3.fromRGB(255, 215, 120), Material = Enum.Material.Neon, CanCollide = false }) :: Part
		orb.Shape = Enum.PartType.Ball
		if i % 3 == 0 then
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(255, 215, 120)
			light.Range = 14
			light.Brightness = 1
			light.Parent = orb
		end
	end
	return m
end

function Props.barrel(parent: Instance, base: Vector3): Model
	local m = model(parent, "Barrel")
	column(m, base + Vector3.new(0, 1.2, 0), 2.4, 2, { Name = "Body", Color = WOOD, Material = Enum.Material.WoodPlanks })
	for _, y in { 0.5, 1.9 } do
		column(m, base + Vector3.new(0, y, 0), 0.2, 2.1, { Name = "Band", Color = Color3.fromRGB(70, 70, 75), Material = Enum.Material.Metal })
	end
	return m
end

function Props.crate(parent: Instance, base: Vector3, size: number?, turn: number?): BasePart
	local s = size or 2
	return Props.part(parent, {
		Name = "Crate",
		Size = Vector3.new(s, s, s),
		CFrame = CFrame.new(base + Vector3.new(0, s / 2, 0)) * CFrame.Angles(0, turn or 0, 0),
		Color = Color3.fromRGB(170, 130, 80),
		Material = Enum.Material.WoodPlanks,
	})
end

-- Lanterne sur poteau, avec une vraie lumière chaude.
function Props.lantern(parent: Instance, base: Vector3): Model
	local m = model(parent, "Lantern")
	Props.part(m, { Name = "Pole", Size = Vector3.new(0.35, 4.5, 0.35), Position = base + Vector3.new(0, 2.25, 0), Color = DARK_WOOD, Material = Enum.Material.Wood })
	local glass = Props.part(m, { Name = "Light", Size = Vector3.new(0.8, 1, 0.8), Position = base + Vector3.new(0, 5, 0), Color = WARM_LIGHT, Material = Enum.Material.Neon })
	Props.part(m, { Name = "Cap", Size = Vector3.new(1.1, 0.3, 1.1), Position = base + Vector3.new(0, 5.65, 0), Color = Color3.fromRGB(40, 40, 45), Material = Enum.Material.Metal })
	local light = Instance.new("PointLight")
	light.Color = WARM_LIGHT
	light.Range = 16
	light.Brightness = 1.2
	light.Shadows = true
	light.Parent = glass
	return m
end

-- Barque amarrée, posée sur l'eau (cf = centre au niveau de l'eau, avant vers -Z).
function Props.rowboat(parent: Instance, cf: CFrame): Model
	local m = model(parent, "Rowboat")
	local hull = Color3.fromRGB(235, 235, 225)
	local stripe = Color3.fromRGB(40, 110, 170)
	Props.part(m, { Name = "Bottom", Size = Vector3.new(3, 0.4, 8), CFrame = cf * CFrame.new(0, -0.3, 0), Color = DARK_WOOD, Material = Enum.Material.WoodPlanks })
	for _, x in { -1.7, 1.7 } do
		Props.part(m, { Name = "Side", Size = Vector3.new(0.4, 1.3, 8), CFrame = cf * CFrame.new(x, 0.35, 0), Color = hull, Material = Enum.Material.WoodPlanks })
		Props.part(m, { Name = "Stripe", Size = Vector3.new(0.45, 0.3, 8), CFrame = cf * CFrame.new(x, 0.75, 0), Color = stripe, Material = Enum.Material.WoodPlanks })
	end
	Props.part(m, { Name = "Bow", Size = Vector3.new(2.6, 1.3, 1.2), CFrame = cf * CFrame.new(0, 0.35, -4.5), Color = hull, Material = Enum.Material.WoodPlanks })
	Props.part(m, { Name = "BowTip", Size = Vector3.new(1.4, 1.3, 0.8), CFrame = cf * CFrame.new(0, 0.35, -5.4), Color = stripe, Material = Enum.Material.WoodPlanks })
	Props.part(m, { Name = "Stern", Size = Vector3.new(3.8, 1.3, 0.4), CFrame = cf * CFrame.new(0, 0.35, 4.1), Color = stripe, Material = Enum.Material.WoodPlanks })
	for _, z in { -1.5, 1.8 } do
		Props.part(m, { Name = "Bench", Size = Vector3.new(3, 0.25, 0.9), CFrame = cf * CFrame.new(0, 0.6, z), Color = WOOD, Material = Enum.Material.WoodPlanks })
	end
	for _, x in { -1, 1 } do
		Props.part(m, { Name = "Oar", Size = Vector3.new(0.2, 0.2, 6), CFrame = cf * CFrame.new(x * 0.6, 0.8, 0.5) * CFrame.Angles(0, x * 0.15, 0), Color = WOOD, Material = Enum.Material.Wood })
	end
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.CanCollide = false
		end
	end
	return m
end

function Props.campfire(parent: Instance, base: Vector3): Model
	local m = model(parent, "Campfire")
	for i = 0, 7 do
		local a = i * math.pi / 4
		Props.part(m, { Name = "Stone", Size = Vector3.new(0.9, 0.6, 0.9), CFrame = CFrame.new(base + Vector3.new(math.cos(a) * 1.6, 0.3, math.sin(a) * 1.6)) * CFrame.Angles(0, a, 0), Color = Color3.fromRGB(110, 108, 104), Material = Enum.Material.Slate })
	end
	for i = 0, 2 do
		Props.part(m, { Name = "Log", Size = Vector3.new(0.4, 0.4, 2.4), CFrame = CFrame.new(base + Vector3.new(0, 0.35, 0)) * CFrame.Angles(0, i * math.pi / 3, 0), Color = DARK_WOOD, Material = Enum.Material.Wood })
	end
	local core = Props.part(m, { Name = "Core", Size = Vector3.new(1, 0.4, 1), Position = base + Vector3.new(0, 0.6, 0), Color = Color3.fromRGB(255, 140, 40), Material = Enum.Material.Neon, CanCollide = false })
	local fire = Instance.new("Fire")
	fire.Size = 4
	fire.Heat = 7
	fire.Parent = core
	local light = Instance.new("PointLight")
	light.Color = Color3.fromRGB(255, 150, 70)
	light.Range = 18
	light.Brightness = 1.6
	light.Shadows = true
	light.Parent = core
	return m
end

-- Séchoir à poissons : une barre et quelques prises suspendues tête en bas.
function Props.dryingRack(parent: Instance, cf: CFrame, catchIds: { string }): Model
	local m = model(parent, "DryingRack")
	for _, x in { -3, 3 } do
		Props.part(m, { Name = "Post", Size = Vector3.new(0.4, 4, 0.4), CFrame = cf * CFrame.new(x, 2, 0), Color = DARK_WOOD, Material = Enum.Material.Wood })
	end
	Props.part(m, { Name = "Bar", Size = Vector3.new(6.8, 0.3, 0.3), CFrame = cf * CFrame.new(0, 3.9, 0), Color = DARK_WOOD, Material = Enum.Material.Wood })
	for i, id in catchIds do
		local x = -2.4 + (i - 1) * (4.8 / math.max(1, #catchIds - 1))
		local fish = FishArt.build(id, 1.4)
		fish:PivotTo(cf * CFrame.new(x, 3.1, 0) * CFrame.Angles(math.rad(-90), 0, 0))
		fish.Parent = m
	end
	return m
end

-- Statue d'une prise sur un socle, avec une plaque. `cf` = centre du socle au sol, plaque vers -Z.
function Props.trophy(parent: Instance, cf: CFrame, catchId: string, length: number, title: string, text: string): Model
	local m = model(parent, `Trophy_{catchId}`)
	local stone = Color3.fromRGB(120, 125, 120)
	Props.part(m, { Name = "Step", Size = Vector3.new(length * 0.8, 0.8, length * 0.55), CFrame = cf * CFrame.new(0, 0.4, 0), Color = stone, Material = Enum.Material.Cobblestone })
	local block = Props.part(m, { Name = "Pedestal", Size = Vector3.new(length * 0.6, 3, length * 0.4), CFrame = cf * CFrame.new(0, 2.3, 0), Color = stone, Material = Enum.Material.Slate })
	local fish = FishArt.build(catchId, length)
	-- Pose de saut, de profil face à la plaque : tête relevée, légère torsion.
	fish:PivotTo(cf * CFrame.new(0, 3.8 + length * 0.22, 0) * CFrame.Angles(0, math.rad(90), 0) * CFrame.Angles(math.rad(28), 0, math.rad(-12)))
	fish.Parent = m

	local gui = Instance.new("SurfaceGui")
	gui.Face = Enum.NormalId.Front
	gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	gui.PixelsPerStud = 40
	gui.Parent = block
	local function label(name: string, y: number, h: number, value: string, color: Color3)
		local l = Instance.new("TextLabel")
		l.Name = name
		l.Position = UDim2.fromScale(0.05, y)
		l.Size = UDim2.fromScale(0.9, h)
		l.BackgroundTransparency = 1
		l.TextColor3 = color
		l.TextStrokeTransparency = 0.6
		l.Font = Enum.Font.Antique
		l.TextScaled = true
		l.TextWrapped = true
		l.Text = value
		l.Parent = gui
	end
	label("Title", 0.08, 0.34, title, Color3.fromRGB(255, 215, 120))
	label("Text", 0.46, 0.46, text, Color3.fromRGB(235, 230, 215))
	for _, d in m:GetDescendants() do
		if d:IsA("BasePart") then
			d.Anchored = true
		end
	end
	return m
end

return Props
