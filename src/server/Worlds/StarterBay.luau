--!strict
-- Île du tutoriel (Baie des débuts), reconstruite en low-poly coloré (palette et éléments : Art/LowPoly).
-- Au nord, des falaises violet-gris et une cascade ; au centre, un lac en anneaux de bleus avec des nénuphars ;
-- un ponton en planches qui avance dans le lac depuis la plage au sud ; chemin de terre en anneau autour du lac.
-- Le sol est fait de disques (pas de Terrain, sauf la mer et ses hauts-fonds) : hauteur du sol exacte, GROUND = 2.
--
-- Contrat avec FishingService :
--   - tag CollectionService « FishingSpot » + attribut World (id de monde) + ProximityPrompt « Pêcher »
--   - attribut BobberPosition (Vector3) : où tombe le bouchon
--   - tag « Merchant » + ProximityPrompt « Vendre » (sur le comptoir du stand)
-- Autres contrats : modèle Workspace.StarterBay, ponton nommé « Dock », dossier FishingSpots/Spot{i},
-- SpawnLocation (point d'ancrage « Spawn » des PNJ de Guides), Workspace.Baseplate retiré.
-- Place laissée libre pour Restaurant.luau (x 12 à 27, z -12 à 9), la sirène (38, -15) et le point
-- « Embarquer » de Island.luau (24, 24).

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Ambience = require(script.Parent.Ambience)
local Props = require(script.Parent.Props)
local LowPoly = require(ReplicatedStorage:WaitForChild("Shared").Art.LowPoly)

local StarterBay = {}

local P = LowPoly.Palette
local WORLD_ID = "StarterBay"
local SEA_Y = -1 -- surface de la mer
local GROUND = 2 -- dessus de l'herbe
local LAKE_X, LAKE_Z, LAKE_R = -9, 8, 15 -- lac central (laisse libre l'est pour le restaurant)
local LAKE_TOP = 2.22 -- surface du lac (le plus haut anneau)
local FALL_X = -9 -- la cascade tombe dans l'axe du lac
local CYAN = Color3.fromRGB(70, 230, 255)

local function part(parent: Instance, props: { [string]: any }): Part
	return LowPoly.part(parent, props) :: Part
end

local function folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function prompt(parent: Instance, action: string, object: string, distance: number?): ProximityPrompt
	local pp = Instance.new("ProximityPrompt")
	pp.ActionText = action
	pp.ObjectText = object
	pp.HoldDuration = 0
	pp.MaxActivationDistance = distance or 10
	pp.RequiresLineOfSight = false
	pp.Parent = parent
	return pp
end

-- Mer profonde et hauts-fonds de sable (turquoise sous l'eau claire). Tout le reste est fait de parts.
local function buildSea()
	local terrain = Workspace.Terrain
	terrain:Clear() -- repart de zéro : un ancien relief sauvegardé dans le place ne doit pas rester
	terrain:SetMaterialColor(Enum.Material.Sand, P.seabed)
	terrain:FillBlock(CFrame.new(0, SEA_Y - 10, 0), Vector3.new(512, 20, 512), Enum.Material.Water)
	terrain:FillBlock(CFrame.new(0, -24, 0), Vector3.new(512, 8, 512), Enum.Material.Sand)
	terrain:FillCylinder(CFrame.new(0, -13, 0), 12, 74, Enum.Material.Sand) -- dessus à -7
	terrain:FillCylinder(CFrame.new(0, -9.5, 0), 12, 64, Enum.Material.Sand) -- dessus à -3,5
	terrain:FillCylinder(CFrame.new(0, -8, 0), 12, 57, Enum.Material.Sand) -- dessus à -2
end

-- Couche de sol ronde, avec quelques lobes qui dépassent pour une côte irrégulière.
local function landLayer(parent: Instance, name: string, radius: number, top: number, color: Color3, material: Enum.Material, lobes: number, seed: number)
	local thickness = top + 5
	LowPoly.disc(parent, name, 0, 0, radius, top, thickness, color, material, true)
	local rng = Random.new(seed)
	for k = 1, lobes do
		local a = (k + rng:NextNumber(-0.3, 0.3)) / lobes * math.pi * 2
		local d = radius * rng:NextNumber(0.92, 1)
		LowPoly.disc(parent, name .. "Lobe", math.cos(a) * d, math.sin(a) * d, radius * rng:NextNumber(0.1, 0.12), top + k * 0.01, thickness, color, material, true)
	end
end

local function buildGround(model: Model)
	local ground = folder(model, "Ground")
	-- Mer claire autour de l'île : deux voiles turquoise posées juste au-dessus de la surface.
	LowPoly.disc(ground, "ShallowGlow", 0, 0, 66, SEA_Y + 0.2, 0.1, Color3.fromRGB(110, 235, 230), nil, false).Transparency = 0.62
	LowPoly.disc(ground, "ShallowFoam", 0, 0, 57, SEA_Y + 0.25, 0.1, P.foam, nil, false).Transparency = 0.8
	-- Plage en gradins doux, puis l'herbe.
	landLayer(ground, "SandOuter", 53, -0.45, P.sandWet, Enum.Material.Sand, 10, 3)
	landLayer(ground, "SandMid", 49.5, 0.4, P.sandWarm, Enum.Material.Sand, 10, 4)
	landLayer(ground, "SandInner", 46, 1.2, P.sand, Enum.Material.Sand, 8, 5)
	LowPoly.disc(ground, "Grass", 0, 0, 41, GROUND, 7, P.grass, Enum.Material.Grass, true)
	-- Chemin de terre sinueux autour du lac, berge d'herbe puis sable de rive.
	-- Chemin de terre en anneau qui serpente (largeur et rayon variables, joints arrondis par des disques).
	local ringRng = Random.new(8)
	local previous: Vector3? = nil
	local steps = 24
	for i = 0, steps do
		local a = i / steps * math.pi * 2
		local r = 20 + 1.3 * math.sin(3 * a + 0.7) + 0.7 * math.sin(5 * a + 1.9)
		local width = 4.4 * ringRng:NextNumber(0.85, 1.2)
		local point = Vector3.new(LAKE_X + math.cos(a) * r, 0, LAKE_Z + math.sin(a) * r)
		if i < steps then
			LowPoly.disc(ground, "DirtJoint", point.X, point.Z, width / 2 + 0.1, GROUND + 0.05, 1, P.dirt, Enum.Material.Ground, true)
		end
		if previous then
			LowPoly.strip(ground, "DirtRing", previous, point, width, GROUND + 0.05, P.dirt, Enum.Material.Ground, true)
		end
		previous = point
	end
	LowPoly.disc(ground, "Bank", LAKE_X, LAKE_Z, 17.5, GROUND + 0.07, 1, P.grassLight, Enum.Material.Grass, true)
	LowPoly.disc(ground, "Shore", LAKE_X, LAKE_Z, 16.4, GROUND + 0.09, 1, P.sand, Enum.Material.Sand, true)
	-- Plage sud, d'où part le ponton.
	LowPoly.disc(ground, "SouthBeach", LAKE_X, 33, 13, GROUND + 0.11, 1, P.sand, Enum.Material.Sand, true)
	-- Chemin vers le stand (au nord-est) et son aire de terre battue.
	LowPoly.strip(ground, "StallPath", Vector3.new(5.2, 0, -8.1), Vector3.new(17, 0, -19), 3.5, GROUND + 0.06, P.dirt, Enum.Material.Ground, true)
	LowPoly.disc(ground, "StallApron", 20, -21, 5.2, GROUND + 0.06, 1, P.dirt, Enum.Material.Ground, true)
end

-- Lac : anneaux de bleus du bord (clair) au centre (foncé), nénuphars, pierres de berge.
local function buildLake(model: Model)
	local lake = folder(model, "Lake")
	local radii = { LAKE_R + 0.2, 13.2, 10.8, 8.2, 5.6 }
	local rings: { BasePart } = {}
	for i, r in radii do
		local top = GROUND + 0.13 + (i - 1) * 0.02
		table.insert(rings, LowPoly.disc(lake, `Water{i}`, LAKE_X, LAKE_Z, r, top, 0.2, P.water[i], nil, false))
	end
	-- Rive irrégulière : petits lobes clairs sur le premier anneau.
	local rng = Random.new(21)
	for k = 1, 8 do
		local a = (k + rng:NextNumber(-0.3, 0.3)) / 8 * math.pi * 2
		LowPoly.disc(lake, "WaterLobe", LAKE_X + math.cos(a) * (LAKE_R - 0.2), LAKE_Z + math.sin(a) * (LAKE_R - 0.2), rng:NextNumber(1.8, 2.6), GROUND + 0.13 + k * 0.001, 0.2, P.water[1], nil, false)
	end
	-- Les anneaux 2 et 4 respirent doucement (deux tweens seulement).
	for _, i in { 2, 4 } do
		rings[i].Transparency = 0
		TweenService:Create(rings[i], TweenInfo.new(2.6 + i * 0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.22 }):Play()
	end
	-- Pierres de berge (pas dans l'axe du ponton au sud, ni du ruisseau au nord).
	for k = 0, 17 do
		local deg = k * 20 + 5
		if not (deg > 70 and deg < 110) and not (deg > 258 and deg < 282) then
			local a = math.rad(deg)
			local pos = Vector3.new(LAKE_X + math.cos(a) * (LAKE_R + 1), GROUND + 0.1, LAKE_Z + math.sin(a) * (LAKE_R + 1))
			LowPoly.rock(lake, pos, 0.9 + (k % 3) * 0.4, 100 + k, false)
		end
	end
	-- Nénuphars : certains flottent (montent et tournent un peu), jamais sous le ponton.
	local pads = { { 200, 9 }, { 235, 11 }, { 300, 8.5 }, { 330, 11.5 }, { 20, 10 }, { 150, 12 }, { 270, 5 }, { 60, 11.5 } }
	for i, def in pads do
		local a = math.rad(def[1])
		local x, z = LAKE_X + math.cos(a) * def[2], LAKE_Z + math.sin(a) * def[2]
		if not (x > -14.5 and x < -3.5 and z > 8) then
			local pad = LowPoly.lilyPad(lake, x, LAKE_TOP + 0.04, z, 1.2 + (i % 3) * 0.25, i % 2 == 0)
			if i % 2 == 1 then
				local at = Vector3.new(x, 0, z)
				local turn = CFrame.new(at) * CFrame.Angles(0, 0.2, 0) * CFrame.new(-at)
				TweenService:Create(pad, TweenInfo.new(2.4 + i * 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { CFrame = CFrame.new(0, 0.06, 0) * turn * pad.CFrame }):Play()
			end
		end
	end
end

-- Montagnes du nord : deux rangées de masses en paliers (LowPoly.cliff : étages qui reculent, replats d'herbe, pentes),
-- flancs et mur de la gorge de la cascade, pins sur les sommets et sur les replats.
local function buildCliffs(model: Model)
	local cliffs = folder(model, "Cliffs")
	local rng = Random.new(11)
	for row = 1, 2 do
		local r = if row == 1 then 36 else 44
		local count = if row == 1 then 11 else 9
		for i = 0, count - 1 do
			local deg = 218 + i * (104 / (count - 1))
			local a = math.rad(deg)
			local x = math.cos(a) * r + rng:NextNumber(-1.5, 1.5)
			local z = math.sin(a) * r + rng:NextNumber(-1.5, 1.5)
			if math.abs(x - FALL_X) > 9.5 then
				local north = math.cos(math.rad(deg - 270))
				local height = (if row == 1 then 9 else 13) + north * 5 + rng:NextNumber(-1.8, 1.8)
				local cf = CFrame.lookAt(Vector3.new(x, 0, z), Vector3.zero) * CFrame.Angles(0, rng:NextNumber(-0.4, 0.4), 0)
				local top, ledge, ledge2 = LowPoly.cliff(cliffs, cf, 13 * rng:NextNumber(0.85, 1.15), height, 11, 200 + row * 20 + i)
				-- Pin au sommet, pin sur le premier replat, un petit sur le second pour la rangée du fond.
				LowPoly.tree(cliffs, (top * CFrame.new(rng:NextNumber(-1.5, 1.5), 0, rng:NextNumber(-0.5, 0.5))).Position, "Pine", 0.7 + rng:NextNumber(0, 0.2))
				if i % 3 ~= 2 then
					LowPoly.tree(cliffs, (ledge * CFrame.new(rng:NextNumber(-3, 3), 0, 0)).Position, "Pine", 0.6 + rng:NextNumber(0, 0.2))
				end
				if row == 2 and i % 2 == 0 then
					LowPoly.tree(cliffs, (ledge2 * CFrame.new(rng:NextNumber(-2, 2), 0, 0)).Position, "Pine", 0.5 + rng:NextNumber(0, 0.15))
				end
			end
		end
	end
	-- Gorge de la cascade : mur plat du fond (la cascade s'y adosse) et deux flancs en paliers.
	LowPoly.cliffWall(cliffs, CFrame.new(FALL_X, 0, -40.7), 16, 17, 6, 320)
	for _, dx in { -9.5, 9.5 } do
		LowPoly.cliff(cliffs, CFrame.new(FALL_X + dx, 0, -39) * CFrame.Angles(0, math.pi + dx * 0.02, 0), 8, 17, 8, 300 + dx)
	end
end

-- Cascade : trois chutes décalées avec écume, bassin et brume (LowPoly.waterfall), ruisseau vers le lac, petit pont.
local function buildWaterfall(model: Model)
	local fall = folder(model, "Waterfall")
	local foot = CFrame.new(FALL_X, GROUND, -37.7) * CFrame.Angles(0, math.pi, 0)
	LowPoly.waterfall(fall, foot, 11, 15.2, 8, 5.5)
	-- Ruisseau jusqu'au lac, et passerelle de planches là où il croise le chemin.
	LowPoly.strip(fall, "Stream", Vector3.new(FALL_X, 0, -26.5), Vector3.new(FALL_X, 0, LAKE_Z - LAKE_R + 0.5), 3, GROUND + 0.12, P.water[2], nil, false)
	part(fall, { Name = "Bridge", Size = Vector3.new(4.6, 0.3, 5), Position = Vector3.new(FALL_X, GROUND + 0.5, -11.7), Color = P.woodLight, Material = Enum.Material.WoodPlanks })
	for _, dx in { -2.1, 2.1 } do
		part(fall, { Name = "BridgeRail", Size = Vector3.new(0.3, 1, 5), Position = Vector3.new(FALL_X + dx, GROUND + 1.1, -11.7), Color = P.woodDark, Material = Enum.Material.Wood, CanCollide = false })
	end
end

-- Ponton en planches qui avance dans le lac depuis la plage (les points de pêche sont posés par buildSpots).
local function buildDock(model: Model)
	-- Pont principal (nom « Dock » imposé) et tête élargie dans le lac. Dessus à y = 2,6.
	part(model, { Name = "Dock", Size = Vector3.new(8, 0.6, 24), Position = Vector3.new(LAKE_X, 2.3, 21.5), Color = P.woodDark, Material = Enum.Material.WoodPlanks })
	part(model, { Name = "DockHead", Size = Vector3.new(18, 0.6, 5), Position = Vector3.new(LAKE_X, 2.3, 12), Color = P.woodDark, Material = Enum.Material.WoodPlanks })
	-- Planches claires posées dessus : l'écart laisse voir le bois sombre.
	local boards = folder(model, "DockBoards")
	for k = 0, 8 do
		part(boards, { Name = "Board", Size = Vector3.new(7.8, 0.06, 1.6), Position = Vector3.new(LAKE_X, 2.63, 32.2 - k * 2), Color = if k % 2 == 0 then P.woodLight else P.woodLight:Lerp(P.wood, 0.5), Material = Enum.Material.WoodPlanks, CanCollide = false, CastShadow = false })
	end
	for k = 0, 3 do
		part(boards, { Name = "HeadBoard", Size = Vector3.new(4.2, 0.06, 4.8), Position = Vector3.new(LAKE_X - 6.6 + k * 4.4, 2.63, 12), Color = if k % 2 == 0 then P.woodLight else P.woodLight:Lerp(P.wood, 0.5), Material = Enum.Material.WoodPlanks, CanCollide = false, CastShadow = false })
	end
	-- Pilotis sous le pont.
	for _, z in { 32, 26, 20 } do
		for _, dx in { -3.6, 3.6 } do
			part(model, { Name = "Pile", Size = Vector3.new(0.8, 5.6, 0.8), Position = Vector3.new(LAKE_X + dx, -0.2, z), Color = P.woodDark, Material = Enum.Material.Wood, CanCollide = false })
		end
	end
	for _, dx in { -8.6, 8.6 } do
		part(model, { Name = "Pile", Size = Vector3.new(0.8, 5.6, 0.8), Position = Vector3.new(LAKE_X + dx, -0.2, 10), Color = P.woodDark, Material = Enum.Material.Wood, CanCollide = false })
	end
	-- Quatre lanternes : deux sur la tête, deux au départ.
	for _, def in { { -8.4, 10.1 }, { 8.4, 10.1 }, { -3.6, 32.4 }, { 3.6, 32.4 } } do
		LowPoly.lantern(model, Vector3.new(LAKE_X + def[1], 2.6, def[2]))
	end
end

-- Points de pêche : 3 sur la tête du ponton (dans le lac), 2 sur la plage (vers la mer).
-- Les spots sont à 7 studs les uns des autres (portée du prompt : 4,5).
local function buildSpots(model: Model)
	local spots = folder(model, "FishingSpots")
	local count = 0
	local function addSpot(pos: Vector3, bobber: Vector3, label: string)
		count += 1
		local i = count
		local spot = part(spots, {
			Name = `Spot{i}`,
			Size = Vector3.new(2, 0.2, 2),
			Position = pos,
			Color = Color3.fromRGB(80, 200, 255),
			Material = Enum.Material.Neon,
			Transparency = 0.8,
			CanCollide = false,
		})
		spot:SetAttribute("World", WORLD_ID)
		spot:SetAttribute("BobberPosition", bobber)
		-- Portée courte : un seul prompt « Pêcher » à la fois, celui du spot sous les pieds du joueur.
		prompt(spot, "Pêcher", "Point de pêche", 4.5)
		local sign = Instance.new("BillboardGui")
		sign.Size = UDim2.fromOffset(110, 26)
		-- Hauteur différente pour chaque point (trois quais côte à côte, plage plus haut) : les étiquettes ne se chevauchent jamais.
		sign.StudsOffset = Vector3.new(0, ({ 3.2, 5.6, 8, 2.2, 2.2 })[i] or 3.5, 0)
		sign.AlwaysOnTop = false
		sign.MaxDistance = if label == "Plage" then 18 else 28
		sign.Parent = spot
		local text = Instance.new("TextLabel")
		text.Size = UDim2.fromScale(1, 1)
		text.BackgroundColor3 = Color3.fromRGB(20, 40, 60)
		text.BackgroundTransparency = 0.25
		text.TextColor3 = CYAN
		text.Font = Enum.Font.GothamBold
		text.TextScaled = true
		text.Text = `{label} {i}`
		text.Parent = sign
		local corner = Instance.new("UICorner")
		corner.CornerRadius = UDim.new(0, 8)
		corner.Parent = text
		CollectionService:AddTag(spot, "FishingSpot")
	end
	-- Ponton : le bouchon tombe dans le lac, au nord de chaque spot. (Le bouchon est à la surface du lac, y = LAKE_TOP.)
	for _, dx in { -7, 0, 7 } do
		addSpot(Vector3.new(LAKE_X + dx, 2.7, 12), Vector3.new(LAKE_X + dx * 0.8, LAKE_TOP, 3), "Quai")
	end
	-- Plage : deux spots au sud-ouest et au sud-est, bouchon en mer.
	for _, def in { Vector3.new(-30, 0, 32), Vector3.new(30, 0, 32) } do
		local out = def.Unit
		addSpot(Vector3.new(def.X, 1.6, def.Z), Vector3.new(def.X + out.X * 15, SEA_Y, def.Z + out.Z * 15), "Plage")
	end
end

-- Stand rayé bleu et blanc au nord-est ; le comptoir porte le tag Merchant (clients au sud, marchand derrière).
local function buildMerchant(model: Model)
	local stall = Instance.new("Model")
	stall.Name = "Merchant"
	stall.Parent = model
	local cf = CFrame.new(20, GROUND, -23) * CFrame.Angles(0, math.pi, 0) -- face -Z du stand tournée vers le sud (il laisse la cascade dégagée)
	local counter = LowPoly.stall(stall, cf, "SUSHI")
	Props.crate(stall, (cf * CFrame.new(-6.3, 0, 1.5)).Position, 2, 0.3)
	Props.crate(stall, (cf * CFrame.new(-6.3, 2, 1.5)).Position, 1.5, 0.9)
	Props.barrel(stall, (cf * CFrame.new(6.3, 0, 2)).Position)
	prompt(counter, "Vendre tout", "Marchand")
	CollectionService:AddTag(counter, "Merchant")
end

-- Reste du décor : maison, panneau, bancs, parasol, barrières, statue, buissons, rochers, arbres.
local function buildDecor(model: Model)
	local decor = folder(model, "Decor")
	local lake = Vector3.new(LAKE_X, GROUND, LAKE_Z)

	-- Maison au nord-ouest, porte vers le lac.
	LowPoly.house(decor, CFrame.lookAt(Vector3.new(-35, GROUND, -7), Vector3.new(lake.X, GROUND, lake.Z)))
	LowPoly.noticeBoard(decor, CFrame.lookAt(Vector3.new(-28, GROUND, -1), Vector3.new(lake.X, GROUND, lake.Z)))
	for _, def in { { -30, 12 }, { 12, 19 }, { -24, 34 } } do
		LowPoly.bench(decor, CFrame.lookAt(Vector3.new(def[1], GROUND, def[2]), Vector3.new(lake.X, GROUND, lake.Z)))
	end
	LowPoly.parasol(decor, Vector3.new(3, GROUND, 34))

	-- Barrières le long de l'anneau (ouest et sud-est).
	local function arcFence(fromDeg: number, toDeg: number)
		local previous: Vector3? = nil
		for deg = fromDeg, toDeg, 10 do
			local a = math.rad(deg)
			local point = Vector3.new(LAKE_X + math.cos(a) * 23.5, GROUND, LAKE_Z + math.sin(a) * 23.5)
			if previous then
				LowPoly.fence(decor, previous, point)
			end
			previous = point
		end
	end
	arcFence(165, 195)
	arcFence(35, 65)

	-- La statue du Vieux Brochet, au nord, face au village.
	Props.trophy(
		decor,
		CFrame.lookAt(Vector3.new(-25, GROUND, -18), Vector3.new(-9, GROUND, 4)),
		"OldPike",
		13,
		"Le Vieux Brochet",
		"Il hante la baie depuis que le phare s'est éteint. Personne ne l'a jamais remonté deux fois."
	)

	-- Zones à laisser libres pour les arbres et buissons : cercles (x, z, rayon) et rectangles (x0, z0, x1, z1).
	local circles = {
		{ LAKE_X, LAKE_Z, 25.5 }, { -35, -7, 11 }, { 20, -22, 10 }, { -27, 20, 8 }, { 24, 24, 8 },
		{ 38, -15, 8 }, { 3, 34, 6 }, { -25, -18, 9 }, { -30, 12, 4 }, { 12, 19, 4 }, { -24, 34, 4 }, { -28, -1, 5 },
	}
	local rects = {
		{ 8, -16, 31, 13 }, -- restaurant
		{ -14, 8, -4, 36 }, -- ponton
		{ -13, -37, -5, -7 }, -- ruisseau
	}
	local function blocked(x: number, z: number, margin: number): boolean
		for _, c in circles do
			if (x - c[1]) ^ 2 + (z - c[2]) ^ 2 < (c[3] + margin) ^ 2 then
				return true
			end
		end
		for _, r in rects do
			if x > r[1] - margin and x < r[3] + margin and z > r[2] - margin and z < r[4] + margin then
				return true
			end
		end
		return false
	end

	-- Arbres repères (rose, orange, rouge, grand feuillu), puis arbres tirés au hasard : variété de formes et de couleurs.
	local placed: { Vector3 } = {}
	local function plant(x: number, z: number, kind: string, scale: number, color: Color3?)
		table.insert(placed, Vector3.new(x, 0, z))
		LowPoly.tree(decor, Vector3.new(x, GROUND, z), kind, scale, color)
	end
	-- (rangés en bordure de l'île et plus petits : ils ne cachent ni le restaurant, ni la maison, ni les abords du ponton)
	plant(-40, 4, "Round", 0.85, P.pink)
	plant(36, 16, "Round", 0.85, P.pink)
	plant(-38, 10, "Round", 0.8, P.orange)
	plant(38, -10, "Round", 0.8, P.orange)
	plant(35, -16, "Round", 0.85, nil)
	local rng = Random.new(42)
	local recipes: { { kind: string, color: Color3? } } = {
		{ kind = "Round" }, { kind = "Pine" }, { kind = "Round", color = P.leaf[3] }, { kind = "Pine" },
		{ kind = "Round", color = P.orange }, { kind = "Pine" }, { kind = "Round", color = P.pink }, { kind = "Round", color = P.red },
	}
	local tries, count = 0, 0
	while count < 18 and tries < 400 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(24, 39)
		local x, z = math.cos(a) * r, math.sin(a) * r
		local ok = z > -26 and not blocked(x, z, 3)
		for _, other in placed do
			if ok and (Vector3.new(x, 0, z) - other).Magnitude < 7 then
				ok = false
			end
		end
		if ok then
			count += 1
			local recipe = recipes[count % #recipes + 1]
			plant(x, z, recipe.kind, 0.85 + rng:NextNumber(0, 0.35), recipe.color)
		end
	end

	-- Buissons fleuris, plus près des chemins.
	local bushes = 0
	tries = 0
	while bushes < 22 and tries < 400 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(23, 40)
		local x, z = math.cos(a) * r, math.sin(a) * r
		local ok = z > -27 and not blocked(x, z, 0) and (Vector2.new(x - LAKE_X, z - LAKE_Z)).Magnitude > 23
		for _, other in placed do
			if ok and (Vector3.new(x, 0, z) - other).Magnitude < 3.5 then
				ok = false
			end
		end
		if ok then
			bushes += 1
			table.insert(placed, Vector3.new(x, 0, z))
			LowPoly.bush(decor, Vector3.new(x, GROUND, z), 0.9 + rng:NextNumber(0, 0.5), 500 + bushes)
		end
	end

	-- Petits détails : fleurs dans l'herbe, pierres au bord du chemin et de la plage.
	local flowers = 0
	tries = 0
	while flowers < 16 and tries < 500 do
		tries += 1
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(23, 40)
		local x, z = math.cos(a) * r, math.sin(a) * r
		local ok = z > -27 and not blocked(x, z, 0) and (Vector2.new(x - LAKE_X, z - LAKE_Z)).Magnitude > 24
		for _, other in placed do
			if ok and (Vector3.new(x, 0, z) - other).Magnitude < 3 then
				ok = false
			end
		end
		if ok then
			flowers += 1
			table.insert(placed, Vector3.new(x, 0, z))
			LowPoly.flowers(decor, Vector3.new(x, GROUND, z), 300 + flowers)
		end
	end
	for k = 0, 11 do
		local a = rng:NextNumber(0, math.pi * 2)
		local r = rng:NextNumber(18.5, 24)
		local x, z = LAKE_X + math.cos(a) * r, LAKE_Z + math.sin(a) * r
		local clear = not (x > 7 and x < 32 and z > -17 and z < 14) -- restaurant
			and not (x > -14 and x < -4 and z > 8 and z < 36) -- ponton
			and (Vector2.new(x + 35, z + 7)).Magnitude > 12 -- maison
			and (Vector2.new(x + 25, z + 18)).Magnitude > 9 -- statue
			and (Vector2.new(x - 20, z + 22)).Magnitude > 10 -- stand
			and (Vector2.new(x + 9, z + 13)).Magnitude > 4 -- pont du ruisseau
			and Vector2.new(x, z).Magnitude < 40
		if clear then
			LowPoly.pebbles(decor, Vector3.new(x, GROUND + 0.06, z), 400 + k)
		end
	end

	-- Rochers du rivage : tout autour, sauf la falaise nord, le ponton, le point « Embarquer » et la sirène.
	local shore = folder(decor, "ShoreRocks")
	for k = 0, 29 do
		local deg = k * 12 + rng:NextNumber(-3, 3)
		local skip = (deg > 200 and deg < 340) or (deg > 90 and deg < 115) or (deg > 35 and deg < 55) or (deg > 125 and deg < 142)
		if not skip then
			local a = math.rad(deg)
			local r = rng:NextNumber(44, 51)
			local size = rng:NextNumber(2.5, 5)
			LowPoly.rock(shore, Vector3.new(math.cos(a) * r, 0.4 - (r - 44) * 0.15, math.sin(a) * r), size, 700 + k, true)
		end
	end
end

local function buildModel(): Model
	local model = Instance.new("Model")
	model.Name = "StarterBay"

	buildGround(model)
	buildLake(model)
	buildCliffs(model)
	buildWaterfall(model)
	buildDock(model)
	buildSpots(model)
	buildMerchant(model)

	-- Apparition des joueurs : sur l'anneau de terre au sud-ouest, près de la plage (les PNJ de Guides s'y ancrent).
	local spawn = Instance.new("SpawnLocation")
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 0.4, 6)
	spawn.Position = Vector3.new(-27, GROUND + 0.25, 20)
	spawn.Color = P.sandWarm
	spawn.Material = Enum.Material.Sand
	spawn.Parent = model

	buildDecor(model)

	local pieces = 0
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			pieces += 1
		end
	end
	print(`[StarterBay] {pieces} pièces`)
	if pieces > 1300 then
		warn(`[StarterBay] {pieces} pièces : au-delà du budget (1300), alléger arbres, buissons, fleurs ou rochers`)
	end

	model.Parent = Workspace
	return model
end

function StarterBay.start()
	Ambience.apply(WORLD_ID)
	-- Reconstruction depuis zéro : on retire tout décor hérité d'une sauvegarde du place (anciens modèles, plaque grise).
	-- « Island » (grande île) est reconstruite juste après par Island.start().
	for _, name in { "StarterBay", "Island", "Baseplate" } do
		local old = Workspace:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end
	buildSea()
	buildModel()
end

return StarterBay
