--!strict
-- Grande île d'Abysses, reconstruite en low-poly 3D coloré (palette et éléments : Art/LowPoly et Art/IslandArt ;
-- méthode « disques » : docs/Savoir-faire/Ile-low-poly-en-disques.md). Île ovale vue du dessus :
--   - au centre, un grand lac rond en anneaux de bleus (clair au bord, foncé au centre), des nénuphars, un fond en gradins
--     (plateaux de sable puis de pierre, de plus en plus sombres) avec épaves, coffres, algues, coraux et cristaux ;
--   - 8 pontons en planches qui avancent dans le lac (S, SE, E, NE, N, NO, O, SO), un terrain de joueur par ponton
--     (Worlds/Plot : restaurant en bois chaleureux, jardin, ferme à poissons) ;
--   - au nord, des montagnes rocheuses facettées, une cascade qui tombe dans un ruisseau jusqu'au lac, et le grand hall
--     de bois (futur lieu commun et boutiques) au pied ; à l'est du hall, les trois classements ;
--   - au sud, des plages de sable avec palmiers, parasols et bancs ; partout, une plaine d'herbe vive, des chemins de terre
--     courbes, des arbres variés (feuillus verts, roses, orange, rouges, sapins), des buissons fleuris et des rochers.
-- Le sol n'est PAS du Terrain : des disques empilés à des hauteurs exactes (herbe 2,0). Le Terrain ne sert qu'à la mer
-- (autour de l'île) et à ses hauts-fonds. Le lac est un trou rond dans le sol : un fond en gradins en parts, de l'eau faite de
-- disques transparents, et un sol invisible à 1 stud sous la surface pour qu'on y patauge sans se noyer.
-- Coût : environ 2500 pièces (affichées au démarrage ; budget 2600), 10 lumières sans ombres, 2 émetteurs de particules, 13 tweens.
--
-- Contrats (voir docs/Interfaces.md) :
--   Workspace.Island (modèle) > Plots > Plot{N} (PlotService) ; Leaderboards (tag LeaderboardBoard) ; ReservedLots (tags
--   ShopLot et NpcLot) ; IslandSpawn (SpawnLocation, actif si Plots.spawnOnNewIsland) ; Workspace.BoardingPoint (prompt « Embarquer »
--   posé sur la plage de la Baie des débuts, avec le tag BoardingPoint).
-- Island.start() détruit d'abord tout Workspace.Island et Workspace.BoardingPoint hérités du place, puis reconstruit.

local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Plots = require(Shared.Data.Plots)
local LowPoly = require(Shared.Art.LowPoly)
local IslandArt = require(Shared.Art.IslandArt)
local Ambience = require(script.Parent.Ambience)
local Leaderboards = require(script.Parent.Leaderboards)
local Plot = require(script.Parent.Plot)

local Island = {}

local P = LowPoly.Palette
local CENTER = Plots.island.center
local GROUND = Plots.island.groundY
local SEA_Y = Plots.island.waterLevel
local EL = Plots.island.ellipse
local LAKE_R = Plots.lake.radius
local LAKE_Y = Plots.lake.surfaceY
local PATH_R = Plots.ring.pathRadius
local HALL = Plots.hall
local PLAZA = Plots.forecourt
local FALL = Plots.waterfall
local TAU = math.pi * 2

-- ---------------------------------------------------------------------------------------------------------------------
-- Outils

-- Point de l'île (repère de l'île : origine au centre du lac) converti en position du monde.
local function V(x: number, y: number, z: number): Vector3
	return CENTER + Vector3.new(x, y, z)
end

local function folder(parent: Instance, name: string): Folder
	local f = Instance.new("Folder")
	f.Name = name
	f.Parent = parent
	return f
end

local function part(parent: Instance, props: { [string]: any }): Part
	return LowPoly.part(parent, props) :: Part
end

-- Disque dont le dessus est à topY, centré en (x, z) dans le repère de l'île.
local function disc(parent: Instance, name: string, x: number, z: number, radius: number, topY: number, thickness: number, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	return LowPoly.disc(parent, name, CENTER.X + x, CENTER.Z + z, radius, topY, thickness, color, material, solid)
end

-- Point de l'ovale de l'île à l'angle `angle` (radians), à l'échelle `k` (1 = le bord de l'île).
local function ellipsePoint(angle: number, k: number): (number, number)
	return EL.x + math.cos(angle) * EL.rx * k, EL.z + math.sin(angle) * EL.rz * k
end

-- Échelle de l'ovale où se trouve le point (0 = centre de l'ovale, 1 = bord de l'île).
local function ellipseK(x: number, z: number): number
	local dx, dz = (x - EL.x) / EL.rx, (z - EL.z) / EL.rz
	return math.sqrt(dx * dx + dz * dz)
end

local function polar(angleDeg: number, dist: number): (number, number)
	local a = math.rad(angleDeg)
	return math.cos(a) * dist, math.sin(a) * dist
end

local function distToSegment(p: Vector2, a: Vector2, b: Vector2): number
	local ab = b - a
	local t = math.clamp((p - a):Dot(ab) / math.max(ab:Dot(ab), 1e-6), 0, 1)
	return (p - (a + ab * t)).Magnitude
end

-- Emprise des terrains (pelouse, couloir du ponton, ferme) dans le repère local d'un terrain, avec une marge.
local origins: { CFrame } = {}
for slot = 1, Plots.slotCount do
	origins[slot] = Plots.slotCFrame(slot)
end

local function inPlots(x: number, z: number, margin: number): boolean
	local layout = Plots.layout
	local padX = Plots.size.width / 2 + 2 + margin
	local padZ0 = layout.pad.z - layout.pad.depth / 2 - 1 - margin
	local padZ1 = layout.pad.z + layout.pad.depth / 2 + 1 + margin
	local pierX = layout.pier.width / 2 + 2 + margin
	local pierZ = layout.pier.startZ - layout.pier.length - 4 - margin
	local f = layout.fishFarm
	local world = V(x, GROUND, z)
	for _, origin in origins do
		local p = origin:PointToObjectSpace(world)
		if math.abs(p.X) <= padX and p.Z >= padZ0 and p.Z <= padZ1 then
			return true
		end
		if math.abs(p.X) <= pierX and p.Z >= pierZ and p.Z < padZ0 then
			return true
		end
		if math.abs(p.X - f.x) <= f.width / 2 + 2 + margin and p.Z >= f.startZ - f.length - 2 - margin and p.Z <= f.startZ + 2 + margin then
			return true
		end
	end
	return false
end

-- Rectangles réservés (centre x, z, demi-largeur, demi-profondeur) : hall et son porche, boutiques, classements.
local reservedRects: { { number } } = {
	{ HALL.x, HALL.z + 4, HALL.width / 2 + 4, HALL.depth / 2 + 10 },
}
for _, lot in Plots.reserved.shops do
	table.insert(reservedRects, { lot.x, lot.z, (lot.width or 24) / 2, (lot.depth or 20) / 2 })
end
for _, board in Plots.boards do
	table.insert(reservedRects, { board.x, board.z, 8.5, 3 })
end

-- Segments de chemins posés (pour garder les arbres à distance) : remplis par buildPaths.
local pathSegments: { { Vector2 } } = {}

local function nearPaths(x: number, z: number, dist: number): boolean
	local p = Vector2.new(x, z)
	for _, seg in pathSegments do
		if distToSegment(p, seg[1], seg[2]) < dist then
			return true
		end
	end
	local pts = Plots.stream
	for i = 1, #pts - 1 do
		if distToSegment(p, Vector2.new(pts[i][1], pts[i][2]), Vector2.new(pts[i + 1][1], pts[i + 1][2])) < dist + 3 then
			return true
		end
	end
	return false
end

-- Vrai si (x, z) est un endroit à garder libre d'arbres et de buissons.
local function blocked(x: number, z: number, margin: number): boolean
	if Vector2.new(x, z).Magnitude < LAKE_R + 16 + margin then
		return true
	end
	local k = ellipseK(x, z)
	if k > 0.9 or (k > 0.7 and z < -100) then
		return true
	end
	if inPlots(x, z, 8 + margin) then
		return true
	end
	for _, r in reservedRects do
		if math.abs(x - r[1]) < r[3] + 4 + margin and math.abs(z - r[2]) < r[4] + 4 + margin then
			return true
		end
	end
	if Vector2.new(x - PLAZA.x, z - PLAZA.z).Magnitude < PLAZA.radius + 4 then
		return true
	end
	return nearPaths(x, z, 5 + margin)
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Mer et hauts-fonds (Terrain)

local function buildSea()
	local terrain = Workspace.Terrain
	local size = Plots.island.seaSize
	-- On repart d'une zone vide : un ancien relief de l'île (collines, fosses de ferme) ne doit pas rester.
	terrain:FillBlock(CFrame.new(V(0, 20, 0)), Vector3.new(size, 120, size), Enum.Material.Air)
	terrain:SetMaterialColor(Enum.Material.Sand, P.seabed)
	terrain:FillBlock(CFrame.new(V(0, SEA_Y - 10, 0)), Vector3.new(size, 20, size), Enum.Material.Water)
	terrain:FillBlock(CFrame.new(V(0, -24, 0)), Vector3.new(size, 8, size), Enum.Material.Sand)
	-- Hauts-fonds de sable en trois marches autour de l'île (dessus à -2, -3,5 puis -7) : turquoise sous l'eau claire.
	-- (Le Terrain aligne ses surfaces sur des voxels de 4 studs : on garde des cylindres de 12 studs d'épaisseur.)
	local n = 36
	for i = 0, n - 1 do
		local a = i / n * TAU
		local x1, z1 = ellipsePoint(a, 1.0)
		local x2, z2 = ellipsePoint(a, 1.1)
		local x3, z3 = ellipsePoint(a, 1.2)
		terrain:FillCylinder(CFrame.new(V(x3, -13, z3)), 12, 40, Enum.Material.Sand)
		terrain:FillCylinder(CFrame.new(V(x2, -9.5, z2)), 12, 46, Enum.Material.Sand)
		terrain:FillCylinder(CFrame.new(V(x1, -8, z1)), 12, 52, Enum.Material.Sand)
	end
	-- Le lac est un trou : pas d'eau de mer dedans (son eau et son fond sont faits de parts).
	terrain:FillCylinder(CFrame.new(V(0, -7, 0)), 28, LAKE_R + 4, Enum.Material.Air)
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Sol : disques de herbe, de sable, anneaux autour du lac

local function buildGround(model: Model)
	local g = folder(model, "Ground")
	local count = 0
	-- Sol plein : léger décalage de hauteur d'un disque à l'autre (0,004) pour éviter le scintillement des dessus qui se chevauchent.
	local function land(name: string, x: number, z: number, radius: number, top: number, color: Color3, material: Enum.Material)
		count += 1
		disc(g, name, x, z, radius, top + (count % 5) * 0.004, top + 6, color, material, true)
	end
	-- Anneau de disques le long de l'ovale (côte irrégulière : rayons et distances au bord tirés au hasard, graine fixe).
	-- Les disques se recouvrent largement (écart < rayon) : aucun trou bleu entre deux disques, côte peu festonnée. Au nord,
	-- derrière les montagnes, un disque sur deux est omis et les autres sont plus gros (même couverture, moins de pièces).
	-- `northColor` : couleur des disques du nord (le sable du nord ne doit jamais apparaître à travers l'herbe).
	local function coast(name: string, k: number, n: number, radius: number, top: number, color: Color3, material: Enum.Material, seed: number, northColor: Color3?)
		local rng = Random.new(seed)
		for i = 0, n - 1 do
			local a = (i + rng:NextNumber(-0.12, 0.12)) / n * TAU
			local north = math.sin(a) < -0.4
			if not north or i % 2 == 0 then
				local x, z = ellipsePoint(a, k + rng:NextNumber(-0.015, 0.015))
				land(name, x, z, radius * rng:NextNumber(0.92, 1.08) * (if north then 1.5 else 1), top, if north and northColor then northColor else color, material)
			end
		end
	end
	-- Anneau de disques autour du lac.
	local function ring(name: string, dist: number, radius: number, spacing: number, top: number, color: Color3, material: Enum.Material)
		local n = math.ceil(TAU * dist / spacing)
		for i = 0, n - 1 do
			local a = i / n * TAU
			land(name, math.cos(a) * dist, math.sin(a) * dist, radius, top, color, material)
		end
	end

	-- Plage en gradins autour de l'île, puis la côte d'herbe.
	coast("SandOuter", 1.04, 56, 26, 0.2, P.sandWet, Enum.Material.Sand, 3)
	coast("SandInner", 0.975, 56, 25, 1.2, P.sand, Enum.Material.Sand, 4, P.grassDark)
	coast("GrassCoast", 0.92, 54, 24, GROUND, P.grass, Enum.Material.Grass, 5)
	-- Grande plaine : grosses disques sur une grille (hors du lac), puis deux anneaux qui rejoignent le lac.
	for gx = -4, 4 do
		for gz = -4, 4 do
			local x, z = gx * 52, EL.z + gz * 52
			if ellipseK(x, z) <= 0.9 and Vector2.new(x, z).Magnitude >= LAKE_R + 42 then
				land("Grass", x, z, 38, GROUND, P.grass, Enum.Material.Grass)
			end
		end
	end
	ring("RimB", 110, 16, 22, GROUND, P.grass, Enum.Material.Grass)
	ring("RimA", 91, 12, 16, GROUND, P.grass, Enum.Material.Grass)
	-- Sable de rive tout autour du lac (la rive ne mord pas dans le lac : le disque touche le bord à l'intérieur).
	ring("Shore", LAKE_R + 9, 9, 12, 2.07, P.sand, Enum.Material.Sand)
	-- Plages plus larges dans les creux entre les terrains du sud (SE-S et S-SO), d'où partent des chemins.
	for _, gap in { 67.5, 112.5 } do
		for _, da in { -6, 0, 6 } do
			local x, z = polar(gap + da, LAKE_R + 22)
			land("BeachGap", x, z, 11, 2.12, P.sand, Enum.Material.Sand)
		end
	end
	-- Plage du sud, sur la côte : de grandes plaques de sable doré par-dessus l'herbe. Elles dépassent l'herbe de 0,1 stud (plus
	-- près, le sable et l'herbe scintillent l'un dans l'autre : éclats verts) et se recouvrent beaucoup (pas de festons).
	for deg = 48, 132, 7 do
		local x, z = ellipsePoint(math.rad(deg), 0.9)
		land("SouthBeach", x, z, 26, 2.1, P.sandWarm, Enum.Material.Sand)
	end
	-- Taches de herbe plus claire ou plus sombre (sans collision) : la plaine n'est pas plate à l'oeil.
	local rng = Random.new(17)
	local patches = 0
	for _ = 1, 200 do
		if patches >= 14 then
			break
		end
		local a = rng:NextNumber(0, TAU)
		local x, z = ellipsePoint(a, rng:NextNumber(0.35, 0.75))
		if not blocked(x, z, 4) then
			patches += 1
			disc(g, "Patch", x, z, rng:NextNumber(9, 18), GROUND + 0.02 + patches * 0.001, 0.1, if patches % 2 == 0 then P.grassLight else P.grassDark, Enum.Material.Grass, false)
		end
	end
	-- Parvis dallé devant le hall : c'est là qu'on arrive.
	disc(g, "Forecourt", PLAZA.x, PLAZA.z, PLAZA.radius + 1.2, GROUND + 0.06, 0.2, P.stone:Lerp(P.sandWarm, 0.5), Enum.Material.Cobblestone, false)
	disc(g, "Forecourt", PLAZA.x, PLAZA.z, PLAZA.radius, GROUND + 0.08, 0.2, P.stone, Enum.Material.Cobblestone, false)
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Lac : fond en gradins, eau en anneaux de bleus, nénuphars, décor du fond

local function buildLake(model: Model)
	local lake = folder(model, "Lake")
	local layers = Plots.lake.layers

	-- Fond en gradins : du bord (sable clair, peu profond) au centre (pierre sombre). Les plateaux extérieurs sont des
	-- couronnes (14 blocs alignés autour du lac, qui se recouvrent un peu), le plateau du centre est un disque.
	-- Plateaux bien contrastés : sable pâle, sable ocre, pierre bleu-vert, pierre bleu nuit.
	local bedColors = { Color3.fromRGB(246, 230, 176), Color3.fromRGB(214, 168, 108), Color3.fromRGB(84, 150, 166), Color3.fromRGB(44, 58, 124) }
	local bedMaterials = { Enum.Material.Sand, Enum.Material.Sand, Enum.Material.Slate, Enum.Material.Slate }
	local SIDES = 14
	for i, layer in layers do
		local inner = if layers[i + 1] then layers[i + 1].r else 0
		if inner == 0 then
			disc(lake, `Bed{i}`, 0, 0, layer.r, layer.top, 6, bedColors[i], bedMaterials[i], false)
		else
			local mid = (layer.r + inner) / 2
			local depth = layer.r - inner + 1
			local chord = 2 * layer.r * math.sin(math.pi / SIDES) * 1.14
			for s = 0, SIDES - 1 do
				local a = s / SIDES * TAU
				local x, z = math.cos(a) * mid, math.sin(a) * mid
				part(lake, {
					Name = `Bed{i}`,
					Size = Vector3.new(chord, 6, depth),
					CFrame = CFrame.lookAt(V(x, layer.top - 3, z), V(0, layer.top - 3, 0)),
					Color = bedColors[i],
					Material = bedMaterials[i],
					CanCollide = false,
					CastShadow = false,
				})
			end
		end
	end

	-- Eau : quatre disques transparents empilés, du bord (turquoise) au centre (bleu nuit) : plus on va vers le centre, plus
	-- il y a de couches par-dessus le fond, donc plus c'est sombre. Les deuxième et quatrième « respirent » (deux tweens).
	local waterIndex = { 1, 2, 4, 5 }
	local waters: { BasePart } = {}
	for i, layer in layers do
		local radius = if i == 1 then LAKE_R + 2 else layer.r
		local w = disc(lake, `Water{i}`, 0, 0, radius, LAKE_Y + (i - 1) * 0.01, 0.2, P.water[waterIndex[i]], nil, false)
		w.Transparency = 0.86
		table.insert(waters, w)
	end
	for _, i in { 2, 4 } do
		TweenService:Create(waters[i], TweenInfo.new(2.6 + i * 0.4, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.72 }):Play()
	end
	-- Sol invisible à 1 stud : sans lui on tomberait au fond du lac (et on n'en sortirait pas). On y patauge.
	local floor = disc(lake, "LakeFloor", 0, 0, LAKE_R + 2, Plots.lake.walkY, 0.4, Color3.new(0, 0, 0), nil, true)
	floor.Transparency = 1
	floor.CanQuery = false

	-- Décor du fond, loin des pontons (dans les creux entre eux) : (distance, angle en degrés).
	local function at(dist: number, deg: number): Vector3
		local x, z = polar(deg, dist)
		return V(x, Plots.lakeBedTop(dist), z)
	end
	local deco = folder(lake, "Seabed")
	-- Décor agrandi, opaque, saturé et plus sombre que le sable : on le reconnaît depuis un ponton.
	IslandArt.wreck(deco, CFrame.lookAt(at(48, 22.5), at(48, 22.5) + Vector3.new(0.6, 0, 1)), 2.6)
	IslandArt.wreck(deco, CFrame.lookAt(at(32, 202.5), at(32, 202.5) + Vector3.new(1, 0, -0.4)), 2.2)
	IslandArt.ruins(deco, at(33, 67.5), 0.5, 2.7)
	IslandArt.chest(deco, at(64, 112.5), 0.4, 3.5)
	IslandArt.chest(deco, at(47, -67.5), 2.1, 3.5)
	IslandArt.chest(deco, at(30, 157.5), 4.0, 3.5)
	IslandArt.chest(deco, at(8, 0), 1.0, 3.5)
	IslandArt.crystal(deco, at(10, 40), 3.2)
	IslandArt.crystal(deco, at(14, 200), 2.7)
	local corals = {
		{ 66, 22.5, Color3.fromRGB(190, 20, 90) }, { 62, 112.5, Color3.fromRGB(200, 80, 0) }, { 68, -22.5, Color3.fromRGB(110, 40, 190) }, { 64, 157.5, Color3.fromRGB(190, 20, 90) },
		{ 50, 112.5, Color3.fromRGB(200, 150, 0) }, { 46, -112.5, Color3.fromRGB(0, 150, 130) }, { 36, 22.5, Color3.fromRGB(110, 40, 190) }, { 52, 202.5, Color3.fromRGB(200, 80, 0) },
	}
	for i, c in corals do
		IslandArt.coral(deco, at(c[1] :: number, c[2] :: number), c[3] :: Color3, 60 + i, 3.3)
	end
	for i, c in { { 60, 67.5 }, { 66, -112.5 }, { 50, -67.5 }, { 52, 157.5 }, { 44, 112.5 }, { 38, -22.5 } } do
		IslandArt.seaweed(deco, at(c[1], c[2]), 9 + (i % 3) * 1.4, 80 + i)
	end

	-- Pierres de rive dans les creux (le lac est bordé de sable ; on laisse les axes des pontons dégagés).
	for k = 0, 15 do
		local deg = k * 22.5 + 11
		local x, z = polar(deg, LAKE_R + 3)
		if not inPlots(x, z, 3) then
			LowPoly.rock(lake, V(x, 2.0, z), 0.9 + (k % 3) * 0.4, 100 + k, false)
		end
	end

	-- Nénuphars : jamais près d'un ponton ni d'une ferme ; un sur deux flotte (monte et tourne un peu), un sur deux a une fleur.
	local pads = { { 20, 45 }, { 75, 52 }, { 110, 38 }, { 150, 58 }, { 190, 30 }, { 235, 50 }, { 265, 35 }, { 300, 57 }, { 330, 42 }, { 355, 60 }, { 45, 25 }, { 130, 20 } }
	local padTop = LAKE_Y + 0.1
	for i, def in pads do
		local x, z = polar(def[1], def[2])
		if not inPlots(x, z, 3) then
			local pad = LowPoly.lilyPad(lake, CENTER.X + x, padTop, CENTER.Z + z, 1.3 + (i % 3) * 0.3, i % 2 == 0)
			if i % 2 == 1 then
				local pivot = Vector3.new(CENTER.X + x, 0, CENTER.Z + z)
				local turn = CFrame.new(pivot) * CFrame.Angles(0, 0.2, 0) * CFrame.new(-pivot)
				TweenService:Create(pad, TweenInfo.new(2.4 + i * 0.3, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { CFrame = CFrame.new(0, 0.06, 0) * turn * pad.CFrame }):Play()
			end
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Chemins de terre courbes

-- Chemin fait de tronçons dont la largeur varie un peu (jamais une bande régulière) ; `points` en repère de l'île.
local function pathLine(parent: Instance, points: { Vector2 }, width: number, seed: number)
	local rng = Random.new(seed)
	for i = 1, #points - 1 do
		local a, b = points[i], points[i + 1]
		table.insert(pathSegments, { a, b })
		local dir = (b - a).Unit
		local a2, b2 = a - dir * 0.8, b + dir * 0.8 -- les tronçons se recouvrent un peu : pas de trou dans les virages
		LowPoly.strip(parent, "Path", V(a2.X, 0, a2.Y), V(b2.X, 0, b2.Y), width * rng:NextNumber(0.8, 1.2), GROUND + 0.06 + (i % 3) * 0.004, P.dirt, Enum.Material.Ground, false)
	end
end

local function buildPaths(model: Model)
	local paths = folder(model, "Paths")
	-- Grand chemin en anneau derrière les terrains (il serpente nettement, jamais vers l'intérieur) : passe devant le hall.
	local function ringRadius(a: number): number
		return PATH_R + 3 + 2.4 * math.sin(3 * a + 0.7) + 1.2 * math.sin(7 * a + 2)
	end
	local ring: { Vector2 } = {}
	local n = 48
	for i = 0, n do
		local a = i / n * TAU - math.pi / 2
		local r = ringRadius(a)
		table.insert(ring, Vector2.new(math.cos(a) * r, math.sin(a) * r))
	end
	pathLine(paths, ring, 5, 1)
	-- Sentiers de l'anneau vers la rive, dans les creux entre les terrains (sauf celui du ruisseau, au nord-ouest).
	for k = 0, 7 do
		local gap = k * 45 + 22.5
		if (gap + 112.5) % 360 > 1 then
			local points: { Vector2 } = {}
			for step = 0, 4 do
				local t = step / 4
				local dist = PATH_R - t * (PATH_R - LAKE_R - 8)
				local sway = math.sin(t * math.pi * 1.6 + gap) * 5 * math.sin(t * math.pi)
				local x, z = polar(gap + sway / dist * 57.3, dist)
				table.insert(points, Vector2.new(x, z))
			end
			pathLine(paths, points, 4, 10 + k)
		end
	end
	-- Barrières de bois au-delà du chemin, à l'est et à l'ouest du sud (les arbres restent à distance : ce sont des tronçons de chemin).
	local fences = folder(paths, "Fences")
	for _, range in { { 8, 38 }, { 142, 172 } } do
		local previous: Vector3? = nil
		for deg = range[1], range[2], 6 do
			local a = math.rad(deg)
			local r = ringRadius(a) + 5.2
			local x, z = math.cos(a) * r, math.sin(a) * r
			local point = V(x, GROUND, z)
			if previous then
				LowPoly.fence(fences, previous, point, 6)
				table.insert(pathSegments, { Vector2.new(previous.X - CENTER.X, previous.Z - CENTER.Z), Vector2.new(x, z) })
			end
			previous = point
		end
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Montagnes, cascade, ruisseau, hall

local function buildMountains(model: Model)
	local m = folder(model, "Mountains")
	local rng = Random.new(11)
	-- Trois rangées de blocs facettés qui suivent l'ovale au nord, de plus en plus hautes. Un couloir est laissé pour la cascade.
	local rows = {
		{ k = 0.79, count = 10, width = 36, depth = 22, hMin = 15, hMax = 23, cap = nil :: Color3?, corridor = 28 },
		{ k = 0.88, count = 9, width = 46, depth = 24, hMin = 25, hMax = 35, cap = P.rock[2] :: Color3?, corridor = 28 },
		{ k = 0.95, count = 8, width = 58, depth = 20, hMin = 35, hMax = 47, cap = P.rock[4] :: Color3?, corridor = 34 },
	}
	for rowIndex, row in rows do
		for i = 0, row.count - 1 do
			local deg = -155 + i * (130 / (row.count - 1))
			local x, z = ellipsePoint(math.rad(deg), row.k)
			x += rng:NextNumber(-2, 2)
			z += rng:NextNumber(-2, 2)
			if math.abs(x - FALL.x) > row.corridor then
				local north = math.clamp(-math.sin(math.rad(deg)), 0, 1)
				local height = row.hMin + (row.hMax - row.hMin) * north ^ 1.4 + rng:NextNumber(-3, 3)
				local cf = CFrame.lookAt(V(x, -1, z), V(EL.x, -1, EL.z)) * CFrame.Angles(0, rng:NextNumber(-0.35, 0.35), 0)
				local top, ledge, ledge2 = LowPoly.cliff(m, cf, row.width * rng:NextNumber(0.85, 1.15), height, row.depth, 200 + rowIndex * 20 + i, row.cap)
				-- Des pins partout : sur le sommet, sur le premier replat (presque partout) et sur le second (un sur deux).
				IslandArt.tree(m, (top * CFrame.new(rng:NextNumber(-3, 3), 0, rng:NextNumber(-1, 1))).Position, "PineLite", 1 + rng:NextNumber(0, 0.35))
				if i % 4 ~= 3 then
					IslandArt.tree(m, (ledge * CFrame.new(rng:NextNumber(-7, 7), 0, 0)).Position, "PineLite", 0.95 + rng:NextNumber(0, 0.35))
				end
				if i % 2 == rowIndex % 2 then
					IslandArt.tree(m, (ledge2 * CFrame.new(rng:NextNumber(-5, 5), 0, 0)).Position, "PineLite", 0.8 + rng:NextNumber(0, 0.25))
				end
			end
		end
	end
	-- Gorge de la cascade : mur du fond et deux flancs.
	LowPoly.cliffWall(m, CFrame.new(V(FALL.x, -1, FALL.wallZ - 6)), 30, FALL.height + 5, 12, 330)
	for _, dx in { -19, 19 } do
		LowPoly.cliff(m, CFrame.new(V(FALL.x + dx, -1, FALL.wallZ - 3)) * CFrame.Angles(0, math.pi + dx * 0.012, 0), 14, FALL.height + 2, 14, 340 + dx, P.rock[3])
	end
end

local function buildWaterfall(model: Model)
	local fall = folder(model, "Waterfall")
	-- Trois chutes décalées, écume, bassin et brume (LowPoly.waterfall). La paroi est derrière, vers le nord.
	local foot = CFrame.new(V(FALL.x, GROUND, FALL.wallZ + 0.3)) * CFrame.Angles(0, math.pi, 0)
	LowPoly.waterfall(fall, foot, 28, FALL.height + 1.8, 12, 9)
	-- Ruisseau de la mare jusqu'au lac, et petit pont de planches là où il croise le grand chemin.
	local pts = Plots.stream
	for i = 1, #pts - 1 do
		local a, b = Vector2.new(pts[i][1], pts[i][2]), Vector2.new(pts[i + 1][1], pts[i + 1][2])
		local dir = (b - a).Unit
		local a2, b2 = a - dir * 0.8, b + dir * 0.8
		LowPoly.strip(fall, "Stream", V(a2.X, 0, a2.Y), V(b2.X, 0, b2.Y), 4.5 + (i % 2) * 0.8, GROUND + 0.12, P.water[2], nil, false)
	end
	local bridgeX, bridgeZ = -34.3, -(PATH_R + 3)
	part(fall, { Name = "Bridge", Size = Vector3.new(8, 0.3, 5.6), Position = V(bridgeX, GROUND + 0.55, bridgeZ), Color = P.woodLight, Material = Enum.Material.WoodPlanks })
	for _, dz in { -2.6, 2.6 } do
		part(fall, { Name = "BridgeRail", Size = Vector3.new(8, 0.9, 0.25), Position = V(bridgeX, GROUND + 1.2, bridgeZ + dz), Color = P.woodDark, Material = Enum.Material.Wood, CanCollide = false })
	end
end

local function buildHall(model: Model)
	local decor = folder(model, "Hall")
	local position = V(HALL.x, GROUND, HALL.z)
	-- Porte vers le sud (+Z), face au lac.
	IslandArt.hall(decor, CFrame.lookAt(position, position + Vector3.new(0, 0, 1)), "LE HALL")
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Végétation, rochers, plages

local function buildNature(model: Model)
	local nature = folder(model, "Nature")
	local rng = Random.new(42)
	local placed: { Vector2 } = {}
	local function free(x: number, z: number, dist: number): boolean
		local p = Vector2.new(x, z)
		for _, other in placed do
			if (p - other).Magnitude < dist then
				return false
			end
		end
		return true
	end

	-- Arbres : feuillus verts, roses, orange, rouges et sapins. Les « Round » et « Pine » complets (5 pièces) sont rares,
	-- le gros de la forêt est en version légère (3 pièces).
	local recipes: { { kind: string, color: Color3? } } = {
		{ kind = "Round", color = P.pink }, { kind = "RoundLite" }, { kind = "PineLite" }, { kind = "RoundLite", color = P.orange },
		{ kind = "RoundLite" }, { kind = "PineLite" }, { kind = "Round" }, { kind = "RoundLite", color = P.pink },
		{ kind = "PineLite" }, { kind = "RoundLite", color = P.red }, { kind = "RoundLite", color = P.leaf[3] }, { kind = "Pine" },
	}
	local trees, tries = 0, 0
	while trees < 46 and tries < 3000 do
		tries += 1
		local x, z = ellipsePoint(rng:NextNumber(0, TAU), rng:NextNumber(0.3, 0.88))
		if not blocked(x, z, 2) and free(x, z, 11) then
			trees += 1
			table.insert(placed, Vector2.new(x, z))
			local recipe = recipes[trees % #recipes + 1]
			IslandArt.tree(nature, V(x, GROUND, z), recipe.kind, 0.9 + rng:NextNumber(0, 0.4), recipe.color)
		end
	end

	-- Buissons fleuris, plus près des chemins.
	local bushes = 0
	tries = 0
	while bushes < 18 and tries < 1500 do
		tries += 1
		local x, z = ellipsePoint(rng:NextNumber(0, TAU), rng:NextNumber(0.3, 0.88))
		if not blocked(x, z, -2) and free(x, z, 6) then
			bushes += 1
			table.insert(placed, Vector2.new(x, z))
			IslandArt.bush(nature, V(x, GROUND, z), 0.9 + rng:NextNumber(0, 0.5), 500 + bushes)
		end
	end

	-- Rochers : dans la plaine, et au bord de l'eau (sauf sous les montagnes du nord).
	local rocks = 0
	tries = 0
	while rocks < 7 and tries < 800 do
		tries += 1
		local x, z = ellipsePoint(rng:NextNumber(0, TAU), rng:NextNumber(0.35, 0.85))
		if not blocked(x, z, 0) and free(x, z, 9) then
			rocks += 1
			table.insert(placed, Vector2.new(x, z))
			LowPoly.rock(nature, V(x, GROUND - 0.3, z), rng:NextNumber(2.5, 5), 700 + rocks, true)
		end
	end
	for k = 0, 9 do
		local deg = k * 36 + rng:NextNumber(-8, 8)
		if deg % 360 < 205 or deg % 360 > 335 then
			local x, z = ellipsePoint(math.rad(deg), 1.0)
			LowPoly.rock(nature, V(x, 0.9, z), rng:NextNumber(3, 5.5), 800 + k, true)
		end
	end

	-- Petits détails : touffes de fleurs dans l'herbe, pierres au bord des chemins.
	local flowers = 0
	tries = 0
	while flowers < 6 and tries < 1500 do
		tries += 1
		local x, z = ellipsePoint(rng:NextNumber(0, TAU), rng:NextNumber(0.3, 0.88))
		if not blocked(x, z, -3) and free(x, z, 5) then
			flowers += 1
			table.insert(placed, Vector2.new(x, z))
			LowPoly.flowers(nature, V(x, GROUND, z), 300 + flowers)
		end
	end
	local pebbles = 0
	tries = 0
	while pebbles < 4 and tries < 1500 do
		tries += 1
		local x, z = ellipsePoint(rng:NextNumber(0, TAU), rng:NextNumber(0.3, 0.88))
		if not blocked(x, z, -3) and free(x, z, 4) and nearPaths(x, z, 11) then
			pebbles += 1
			table.insert(placed, Vector2.new(x, z))
			LowPoly.pebbles(nature, V(x, GROUND, z), 400 + pebbles)
		end
	end

	-- Plages : palmiers, parasols et bancs dans les creux entre les terrains, et sur la côte sud.
	local beach = folder(nature, "Beach")
	local palms = 0
	local function palm(x: number, z: number)
		palms += 1
		local toLake = math.atan2(-z, -x) -- le tronc penche vers le lac
		IslandArt.palm(beach, V(x, GROUND - 0.2, z), rng:NextNumber(10, 14), toLake + rng:NextNumber(-0.5, 0.5), 900 + palms)
	end
	for k = 0, 7 do
		local gap = k * 45 + 22.5
		local south = gap == 67.5 or gap == 112.5
		-- Aux creux du sud : deux palmiers de part et d'autre, loin du parasol posé au milieu du creux.
		for i, spec in { { 82, -10 }, { 96, 11 } } do
			if south or i == 1 then
				local x, z = polar(gap + spec[2], spec[1])
				if not inPlots(x, z, 1) then
					palm(x, z)
				end
			end
		end
	end
	for deg = 55, 125, 14 do
		local x, z = ellipsePoint(math.rad(deg), 0.86 + (deg % 3) * 0.015)
		palm(x, z)
	end
	-- Parasols : au milieu des creux du sud (sable à 2,12) et sur la côte (sable à 2,1).
	for _, gap in { 67.5, 112.5 } do
		local x, z = polar(gap, 88)
		LowPoly.parasol(beach, V(x, 2.12, z))
	end
	do
		local x, z = ellipsePoint(math.rad(90), 0.84)
		LowPoly.parasol(beach, V(x, 2.1, z))
	end
	local lakeCenter = V(0, GROUND, 0)
	for _, spec in { { 77, 80, 2.13 }, { 103, 80, 2.13 }, { 25.5, 85, 2.07 }, { 154.5, 85, 2.07 } } do
		local x, z = polar(spec[1], spec[2])
		LowPoly.bench(beach, CFrame.lookAt(V(x, spec[3], z), Vector3.new(lakeCenter.X, spec[3], lakeCenter.Z)))
	end
end

-- ---------------------------------------------------------------------------------------------------------------------
-- Emplacements gardés libres, classements, arrivée

-- Repères invisibles hors Studio : boutiques (ShopLot) et PNJ (NpcLot), pour la suite.
local function buildReserved(model: Model)
	local reserved = folder(model, "ReservedLots")
	local function marker(id: string, kind: string, x: number, z: number, width: number, depth: number)
		local p = part(reserved, {
			Name = id,
			Size = Vector3.new(width, 0.4, depth),
			Position = V(x, GROUND + 0.3, z),
			Color = if kind == "Shop" then Color3.fromRGB(255, 190, 70) else Color3.fromRGB(90, 220, 140),
			Material = Enum.Material.Neon,
			Transparency = 1, -- repère invisible : jamais d'aplat jaune ou vert
			CanCollide = false,
			CanQuery = false,
			CastShadow = false,
		})
		p:SetAttribute("Kind", kind)
		CollectionService:AddTag(p, if kind == "Shop" then "ShopLot" else "NpcLot")
	end
	for _, lot in Plots.reserved.shops do
		marker(lot.id, "Shop", lot.x, lot.z, lot.width or 24, lot.depth or 20)
	end
	for _, lot in Plots.reserved.npcs do
		marker(lot.id, "Npc", lot.x, lot.z, lot.width or 4, lot.depth or 4)
	end
end

local function buildSpawn(model: Model)
	local spawn = Instance.new("SpawnLocation")
	spawn.Name = "IslandSpawn"
	spawn.Anchored = true
	spawn.Size = Vector3.new(6, 0.2, 6)
	spawn.Position = V(PLAZA.x, GROUND + 0.18, PLAZA.z)
	spawn.Color = P.stone
	spawn.Material = Enum.Material.Cobblestone
	spawn.Transparency = 1 -- le parvis dallé suffit : le SpawnLocation reste invisible
	spawn.TopSurface = Enum.SurfaceType.Smooth
	spawn.Enabled = Plots.spawnOnNewIsland
	spawn.Parent = model
end

-- Prompt « Embarquer » sur la plage de la Baie des débuts : transporte vers le parvis du hall de la grande île.
local function buildTravelPoint()
	-- Le repère (la partie taguée) est invisible : on voit à la place un petit embarcadère, un poteau, une pancarte et un fanion.
	local anchor = part(Workspace, {
		Name = "BoardingPoint",
		Size = Vector3.new(6, 1, 6),
		Position = Vector3.new(24, 2.6, 24), -- sur la plage sud-est de la Baie, dans l'ouverture de la couronne d'arbres
		Transparency = 1,
		CanCollide = false,
		CanQuery = false,
	})
	local base = Vector3.new(24, 2, 24)
	part(anchor, { Name = "Landing", Shape = Enum.PartType.Cylinder, Size = Vector3.new(0.3, 7, 7), CFrame = CFrame.new(base + Vector3.new(0, 0.12, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = P.woodLight, Material = Enum.Material.WoodPlanks, CanCollide = false, CastShadow = false })
	-- Petit ponton de planches vers le sud (4 planches), une barque amarrée sur le côté (3 pièces) et deux bouées.
	for k = 0, 3 do
		part(anchor, { Name = "PierPlank", Size = Vector3.new(3.6, 0.3, 1.9), Position = base + Vector3.new(0, 0.15, 4.2 + k * 2.1), Color = if k % 2 == 0 then P.woodLight else P.wood, Material = Enum.Material.WoodPlanks, CanCollide = false, CastShadow = false })
	end
	local boat = base + Vector3.new(4.2, 0.1, 9)
	part(anchor, { Name = "BoatHull", Size = Vector3.new(2.6, 0.9, 5), Position = boat + Vector3.new(0, 0.3, 0), Color = P.roofBlue, Material = Enum.Material.WoodPlanks, CanCollide = false })
	part(anchor, { Name = "BoatRim", Size = Vector3.new(2.9, 0.2, 5.3), Position = boat + Vector3.new(0, 0.8, 0), Color = P.woodLight, Material = Enum.Material.Wood, CanCollide = false, CastShadow = false })
	part(anchor, { Name = "BoatSeat", Size = Vector3.new(2.2, 0.2, 0.7), Position = boat + Vector3.new(0, 0.7, 0.4), Color = P.woodDark, Material = Enum.Material.Wood, CanCollide = false, CastShadow = false })
	for _, def in { { -2.8, 11.5 }, { 8, 13.5 } } do
		part(anchor, { Name = "Buoy", Size = Vector3.new(0.9, 1.1, 0.9), Position = base + Vector3.new(def[1], 0.3, def[2]), Color = Color3.fromRGB(235, 60, 50), Material = Enum.Material.SmoothPlastic, CanCollide = false, CastShadow = false })
	end
	part(anchor, { Name = "Post", Size = Vector3.new(0.5, 6.4, 0.5), Position = base + Vector3.new(0, 3.3, 0), Color = P.woodDark, Material = Enum.Material.Wood, CanCollide = false })
	part(anchor, { Name = "Sign", Size = Vector3.new(4.4, 1.4, 0.3), Position = base + Vector3.new(0, 4.4, 0), Color = P.roofBlue, Material = Enum.Material.WoodPlanks, CanCollide = false })
	part(anchor, { Name = "Flag", Size = Vector3.new(1.4, 0.9, 0.15), Position = base + Vector3.new(1, 6.2, 0), Color = Color3.fromRGB(80, 220, 255), Material = Enum.Material.Neon, CanCollide = false, CastShadow = false })
	local sign = Instance.new("BillboardGui")
	sign.Size = UDim2.fromOffset(150, 28)
	sign.StudsOffset = Vector3.new(0, 6.6, 0)
	sign.MaxDistance = 26
	sign.Adornee = anchor
	sign.Parent = anchor
	local text = Instance.new("TextLabel")
	text.Size = UDim2.fromScale(1, 1)
	text.BackgroundColor3 = Color3.fromRGB(20, 40, 60)
	text.BackgroundTransparency = 0.25
	text.TextColor3 = Color3.fromRGB(70, 230, 255)
	text.Font = Enum.Font.GothamBold
	text.TextScaled = true
	text.Text = "Vers la Grande île"
	text.Parent = sign
	local corner = Instance.new("UICorner")
	corner.CornerRadius = UDim.new(0, 8)
	corner.Parent = text

	local prompt = Instance.new("ProximityPrompt")
	prompt.ActionText = "Embarquer"
	prompt.ObjectText = "Grande île"
	prompt.HoldDuration = 0.5
	prompt.MaxActivationDistance = 8
	prompt.Parent = anchor
	-- Arrivée à 23 studs devant la façade du hall (z -151), au bord sud du parvis, face au lac : la caméra par défaut
	-- (derrière et au-dessus) reste à > 10 studs de la façade, donc loin de tout toit ou auvent.
	local destination = V(PLAZA.x, GROUND + 4, PLAZA.z + 12)
	prompt.Triggered:Connect(function(player)
		local character = player.Character
		if character then
			character:PivotTo(CFrame.lookAt(destination, destination + Vector3.new(0, 0, 1)))
		end
	end)
	CollectionService:AddTag(anchor, "BoardingPoint")
end

function Island.start()
	-- Ambiance lumineuse : celle de la Baie reste tant que le tutoriel y est (la lumière est la même pour tout le monde).
	if Plots.spawnOnNewIsland then
		Ambience.apply("Island")
	end
	-- Reconstruction depuis zéro : on retire tout décor hérité d'une sauvegarde du place.
	for _, name in { "Island", "BoardingPoint" } do
		local old = Workspace:FindFirstChild(name)
		if old then
			old:Destroy()
		end
	end

	buildSea()
	local model = Instance.new("Model")
	model.Name = "Island"
	buildGround(model)
	buildLake(model)
	buildPaths(model)
	buildMountains(model)
	buildWaterfall(model)
	buildHall(model)
	buildNature(model)
	buildReserved(model)
	buildSpawn(model)

	-- Trois classements en bois à l'est du hall, face au sud.
	local boardPlacements: { { id: string, cframe: CFrame } } = {}
	for _, board in Plots.boards do
		local position = V(board.x, GROUND + 9.5, board.z)
		table.insert(boardPlacements, { id = board.id, cframe = CFrame.lookAt(position, position + Vector3.new(0, 0, 1)) })
	end
	Leaderboards.build(model, boardPlacements)

	-- Un terrain par joueur, autour du lac.
	local plots = Instance.new("Folder")
	plots.Name = "Plots"
	plots.Parent = model
	for slot = 1, Plots.slotCount do
		Plot.build(plots, slot)
	end

	-- Peu de lumières, jamais d'ombres (coût sur mobile).
	local pieces, lights, emitters = 0, 0, 0
	for _, descendant in model:GetDescendants() do
		if descendant:IsA("BasePart") then
			pieces += 1
		elseif descendant:IsA("PointLight") then
			descendant.Shadows = false
			lights += 1
		elseif descendant:IsA("ParticleEmitter") then
			emitters += 1
		end
	end
	model.Parent = Workspace
	buildTravelPoint()
	print(`[Island] {pieces} pièces, {lights} lumières, {emitters} émetteurs, {Plots.slotCount} terrains`)
	if pieces > 2600 then
		warn(`[Island] {pieces} pièces : au-delà du budget (2600), alléger arbres, buissons, fleurs ou chemins`)
	end
end

return Island
