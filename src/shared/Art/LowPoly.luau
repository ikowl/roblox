--!strict
-- Boîte à outils low-poly coloré chaleureux : palette commune et éléments de décor faits de
-- blocs, cales (WedgePart) et cylindres. Pas de texture externe, pas de Ball ni d'union : léger pour le mobile.
-- Sert à l'île du tutoriel (Worlds/StarterBay) et pourra servir à l'île principale.
--
-- Conventions : les éléments se posent AU SOL (la base est à la hauteur donnée), face avant vers -Z du CFrame.
-- Ces chiffres sont des tailles d'art (pas de gameplay). Toutes les pièces sont ancrées.

local LowPoly = {}

LowPoly.Palette = {
	-- Roche violet-gris facettée
	rock = { Color3.fromRGB(126, 112, 150), Color3.fromRGB(146, 132, 170), Color3.fromRGB(108, 98, 134), Color3.fromRGB(160, 148, 182) },
	-- Herbe
	grass = Color3.fromRGB(86, 202, 54),
	grassLight = Color3.fromRGB(122, 220, 70),
	grassDark = Color3.fromRGB(60, 170, 50),
	-- Sable et terre
	sand = Color3.fromRGB(242, 214, 150),
	sandWarm = Color3.fromRGB(230, 192, 128),
	sandWet = Color3.fromRGB(214, 180, 122),
	dirt = Color3.fromRGB(238, 212, 156),
	seabed = Color3.fromRGB(236, 214, 160),
	-- Feuillages
	leaf = { Color3.fromRGB(84, 184, 70), Color3.fromRGB(58, 156, 66), Color3.fromRGB(122, 206, 78) },
	pine = { Color3.fromRGB(38, 118, 84), Color3.fromRGB(28, 96, 72), Color3.fromRGB(56, 146, 96) },
	pink = Color3.fromRGB(240, 118, 190),
	orange = Color3.fromRGB(246, 140, 38),
	red = Color3.fromRGB(226, 66, 48),
	-- Bois, pierre, tissus
	wood = Color3.fromRGB(176, 118, 68),
	woodLight = Color3.fromRGB(214, 160, 100),
	woodDark = Color3.fromRGB(108, 72, 44),
	stone = Color3.fromRGB(172, 162, 152),
	roofBlue = Color3.fromRGB(54, 88, 168),
	roofBlueDark = Color3.fromRGB(38, 62, 128),
	white = Color3.fromRGB(246, 246, 250),
	warmLight = Color3.fromRGB(255, 204, 120),
	-- Eau du lac : du bord (clair) au centre (foncé)
	water = {
		Color3.fromRGB(104, 232, 226),
		Color3.fromRGB(62, 202, 228),
		Color3.fromRGB(36, 162, 222),
		Color3.fromRGB(24, 120, 206),
		Color3.fromRGB(16, 84, 172),
	},
	waterFall = Color3.fromRGB(130, 214, 250),
	foam = Color3.fromRGB(236, 250, 255),
	flowers = { Color3.fromRGB(255, 130, 190), Color3.fromRGB(255, 245, 250), Color3.fromRGB(255, 220, 80), Color3.fromRGB(190, 140, 255) },
}

local TweenService = game:GetService("TweenService")

local ModelKit = require(script.Parent.ModelKit)

local P = LowPoly.Palette
local SMOOTH = Enum.Material.SmoothPlastic

function LowPoly.part(parent: Instance, props: { [string]: any }, className: string?): BasePart
	local p = Instance.new((className or "Part") :: any) :: BasePart
	p.Anchored = true
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	p.Material = SMOOTH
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

-- Bloc posé avec un CFrame (centre).
local function block(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	return LowPoly.part(parent, { Name = name, CFrame = cf, Size = size, Color = color, Material = material or SMOOTH, CanCollide = solid == true })
end

local function wedge(parent: Instance, name: string, cf: CFrame, size: Vector3, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	return LowPoly.part(parent, { Name = name, CFrame = cf, Size = size, Color = color, Material = material or SMOOTH, CanCollide = solid == true }, "WedgePart")
end

-- Disque plat (cylindre debout) dont le dessus est à topY. Sert au sol, au lac, aux feuilles de nénuphar.
-- Texture de plots (assets/textures/studs.png, à importer dans Studio) : id à coller dans Data/GroundStyle.luau.
-- Tant que l'id est vide, le sol reste lisse.
local GroundStyle = require(script.Parent.Parent.Data.GroundStyle)
local STUD_MATERIALS = { [Enum.Material.Grass] = true, [Enum.Material.Sand] = true, [Enum.Material.Ground] = true }

function LowPoly.disc(parent: Instance, name: string, x: number, z: number, radius: number, topY: number, thickness: number, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	local studded = GroundStyle.StudsTexture ~= "" and radius >= 4 and thickness >= 1 and material ~= nil and STUD_MATERIALS[material] == true
	local disc = LowPoly.part(parent, {
		Name = name,
		Shape = Enum.PartType.Cylinder,
		Size = Vector3.new(thickness, radius * 2, radius * 2),
		CFrame = CFrame.new(x, topY - thickness / 2, z) * CFrame.Angles(0, 0, math.rad(90)),
		Color = color,
		Material = if studded then Enum.Material.Plastic else (material or SMOOTH),
		CanCollide = solid ~= false,
		CastShadow = false,
	})
	if studded then
		-- Le disque est couché sur le côté (axe X vertical) : le dessus plat est la face « Right ».
		local tex = Instance.new("Texture")
		tex.Name = "Studs"
		tex.Face = Enum.NormalId.Right
		tex.Texture = GroundStyle.StudsTexture
		tex.StudsPerTileU = GroundStyle.StudsPerTile
		tex.StudsPerTileV = GroundStyle.StudsPerTile
		tex.Parent = disc
	end
	return disc
end

-- Dalle fine entre deux points (chemin, ruisseau, planche) : largeur, dessus à topY.
function LowPoly.strip(parent: Instance, name: string, a: Vector3, b: Vector3, width: number, topY: number, color: Color3, material: Enum.Material?, solid: boolean?): BasePart
	local mid = Vector3.new((a.X + b.X) / 2, topY - 0.05, (a.Z + b.Z) / 2)
	local length = Vector2.new(b.X - a.X, b.Z - a.Z).Magnitude
	local look = CFrame.lookAt(mid, Vector3.new(b.X, mid.Y, b.Z))
	local path = LowPoly.part(parent, { Name = name, CFrame = look, Size = Vector3.new(width, 0.1, length), Color = color, Material = material or SMOOTH, CanCollide = solid == true, CastShadow = false })
	-- Chemin de terre : quelques dalles de pierre posées dessus (une tous les ~8 studs), comme sur la référence d'Arthur.
	if color == P.dirt and width >= 3 then
		local count = math.floor(length / 8)
		for i = 1, count do
			local t = (i - 0.5) / count
			local side = if i % 2 == 0 then 1 else -1
			local along = look * CFrame.new(side * width * 0.2, 0.07, (t - 0.5) * length * -1)
			LowPoly.part(parent, { Name = "Slab", CFrame = along * CFrame.Angles(0, (i * 0.7) % 1, 0), Size = Vector3.new(1.5 + (i % 3) * 0.3, 0.08, 1.3 + (i % 2) * 0.4), Color = P.stone:Lerp(Color3.new(1, 1, 1), 0.15), CanCollide = false, CastShadow = false })
		end
	end
	return path
end

-- Rocher facetté : trois blocs penchés et deux cales, sommet plus clair (5 pièces). `base` = point au sol.
function LowPoly.rock(parent: Instance, base: Vector3, size: number, seed: number, solid: boolean?): Model
	local kitRng = Random.new(seed)
	local kitRock = ModelKit.spawn(parent, "Rock" .. kitRng:NextInteger(1, 3), CFrame.new(base) * CFrame.Angles(0, kitRng:NextNumber(0, math.pi * 2), 0), size, {
		name = "Rock",
		colliders = if solid then { { size = Vector3.new(size * 2.2, size * 1.2, size * 2), y = size * 0.6 } } else nil,
	})
	if kitRock then
		return kitRock
	end
	local m = model(parent, "Rock")
	local rng = Random.new(seed)
	local function tilt(): CFrame
		return CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), rng:NextNumber(-0.3, 0.3))
	end
	local c = P.rock
	local first = rng:NextInteger(1, #c)
	block(m, "Facet", CFrame.new(base + Vector3.new(0, size * 0.3, 0)) * tilt(), Vector3.new(size * 1.35, size * 0.95, size * 1.15), c[first], Enum.Material.Rock, solid)
	block(m, "Facet", CFrame.new(base + Vector3.new(size * 0.65, size * 0.15, size * 0.3)) * tilt(), Vector3.new(size * 0.8, size * 0.7, size * 0.8), c[first % #c + 1], Enum.Material.Rock, solid)
	block(m, "Facet", CFrame.new(base + Vector3.new(-size * 0.6, size * 0.12, -size * 0.45)) * tilt(), Vector3.new(size * 0.7, size * 0.55, size * 0.7), c[(first + 1) % #c + 1], Enum.Material.Rock, solid)
	wedge(m, "Facet", CFrame.new(base + Vector3.new(-size * 0.1, size * 0.85, 0)) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), Vector3.new(size * 0.8, size * 0.55, size * 0.8), c[4], Enum.Material.Rock, solid)
	wedge(m, "Facet", CFrame.new(base + Vector3.new(size * 0.5, size * 0.6, size * 0.2)) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), Vector3.new(size * 0.55, size * 0.45, size * 0.6), c[(first + 2) % #c + 1], Enum.Material.Rock, solid)
	return m
end

-- Mur de roche plein (pour adosser une cascade) : un grand bloc, une dalle et une épaule penchées, un bonnet d'herbe.
-- `cf` = centre de la base (au sol ou plus bas), face avant vers -Z. Renvoie le CFrame du dessus.
function LowPoly.cliffWall(parent: Instance, cf: CFrame, width: number, height: number, depth: number, seed: number, capColor: Color3?): CFrame
	local m = model(parent, "Cliff")
	local rng = Random.new(seed)
	local c = P.rock
	local k = rng:NextInteger(1, #c)
	block(m, "Cliff", cf * CFrame.new(0, (height - 0.5) / 2, 0), Vector3.new(width, height - 0.5, depth), c[k], Enum.Material.Rock, true)
	block(m, "Slab", cf * CFrame.new(rng:NextNumber(-2, 2), height * 0.3, -depth * 0.5) * CFrame.Angles(0, rng:NextNumber(-0.25, 0.25), rng:NextNumber(-0.1, 0.1)), Vector3.new(width * 0.6, height * 0.55, depth * 0.5), c[k % #c + 1], Enum.Material.Rock, true)
	block(m, "Shoulder", cf * CFrame.new(width * 0.38 * (if k % 2 == 0 then 1 else -1), height * 0.22, depth * 0.1) * CFrame.Angles(0, rng:NextNumber(-0.5, 0.5), 0), Vector3.new(width * 0.4, height * 0.45, depth * 0.8), c[(k + 1) % #c + 1], Enum.Material.Rock, true)
	block(m, "Cap", cf * CFrame.new(0, height - 0.25, 0), Vector3.new(width - 0.9, 0.5, depth - 0.9), capColor or (if k % 2 == 0 then P.grass else P.grassLight), if capColor then Enum.Material.Rock else Enum.Material.Grass, true)
	return cf * CFrame.new(0, height, 0)
end

-- Montagne en paliers (10 pièces) : trois étages de roche qui reculent et se décalent, des replats d'herbe ÉPAIS (1,4 à 1,6 stud,
-- qui dépassent de la roche) sur le devant de chaque étage, une pente (cale) devant et une sur le côté, un éperon penché sur un
-- flanc et un rocher en cale sur le sommet (silhouette irrégulière), un sommet d'herbe (ou de roche si `capColor`).
-- `cf` = centre de la base, face avant vers -Z (les paliers reculent vers +Z). Hauteur totale `height`.
-- Renvoie (le CFrame du dessus du sommet, le dessus du premier replat d'herbe, le dessus du second replat) : on y plante des arbres.
function LowPoly.cliff(parent: Instance, cf: CFrame, width: number, height: number, depth: number, seed: number, capColor: Color3?): (CFrame, CFrame, CFrame)
	local m = model(parent, "Cliff")
	local rng = Random.new(seed)
	local c = P.rock
	local k = rng:NextInteger(1, #c)
	local h1 = height * rng:NextNumber(0.4, 0.5)
	local h2 = height * rng:NextNumber(0.28, 0.36)
	local h3 = height - h1 - h2
	local ROCK = Enum.Material.Rock
	-- Étage 1 : toute l'emprise, un peu tourné.
	local t1 = cf * CFrame.Angles(0, rng:NextNumber(-0.15, 0.15), 0)
	block(m, "Tier", t1 * CFrame.new(0, h1 / 2, 0), Vector3.new(width, h1, depth), c[k], ROCK, true)
	-- Étage 2 : recule et se décale sur le côté.
	local t2 = cf * CFrame.new(rng:NextNumber(-0.14, 0.14) * width, 0, depth * 0.2) * CFrame.Angles(0, rng:NextNumber(-0.35, 0.35), 0)
	block(m, "Tier", t2 * CFrame.new(0, h1 + h2 / 2 - 0.05, 0), Vector3.new(width * 0.8, h2 + 0.05, depth * 0.7), c[k % #c + 1], ROCK, true)
	-- Étage 3 : le sommet, plus étroit.
	local t3 = cf * CFrame.new(rng:NextNumber(-0.2, 0.2) * width, 0, depth * 0.3) * CFrame.Angles(0, rng:NextNumber(-0.45, 0.45), 0)
	local w3, d3 = width * 0.5, depth * 0.42
	block(m, "Tier", t3 * CFrame.new(0, h1 + h2 + h3 / 2 - 0.05, 0), Vector3.new(w3, h3 + 0.05, d3), c[(k + 1) % #c + 1], ROCK, true)
	-- Replats d'herbe épais devant l'étage 1 et l'étage 2, sommet épais : le dessus dépasse la roche de 0,5 à 0,6.
	local grass = if k % 2 == 0 then P.grass else P.grassLight
	block(m, "Ledge", t1 * CFrame.new(0, h1 - 0.2, -depth * 0.3), Vector3.new(width * 0.94, 1.6, depth * 0.32), grass, Enum.Material.Grass, true)
	block(m, "Ledge", t2 * CFrame.new(0, h1 + h2 - 0.1, -depth * 0.26), Vector3.new(width * 0.72, 1.4, depth * 0.22), P.grassDark, Enum.Material.Grass, true)
	block(m, "Cap", t3 * CFrame.new(0, h1 + h2 + h3 - 0.3, 0), Vector3.new(w3 - 0.3, 1.4, d3 - 0.3), capColor or P.grassLight, if capColor then ROCK else Enum.Material.Grass, true)
	-- Pentes : une cale devant l'étage 1 (rampe) et une sur un flanc.
	wedge(m, "Slope", t1 * CFrame.new(rng:NextNumber(-0.2, 0.2) * width, h1 * 0.27, -depth * 0.5 - depth * 0.14), Vector3.new(width * 0.45, h1 * 0.54, depth * 0.28), c[(k + 2) % #c + 1], ROCK, true)
	local side = if k % 2 == 0 then 1 else -1
	wedge(m, "Slope", t1 * CFrame.new(side * (width / 2 + depth * 0.12), h1 * 0.3, depth * 0.05) * CFrame.Angles(0, -side * math.pi / 2, 0), Vector3.new(depth * 0.6, h1 * 0.6, depth * 0.24), c[k % #c + 1], ROCK, true)
	-- Éperon penché sur le flanc opposé et rocher en cale derrière le sommet : la silhouette n'est plus une pile de boîtes.
	block(m, "Spur", t1 * CFrame.new(-side * width * 0.32, h1 * 0.4, depth * 0.2) * CFrame.Angles(0.1, rng:NextNumber(0.3, 0.8), -side * 0.18), Vector3.new(width * 0.3, h1 * 0.95, depth * 0.45), c[(k + 3) % #c + 1], ROCK, true)
	wedge(m, "Crag", t3 * CFrame.new(rng:NextNumber(-0.2, 0.2) * w3, h1 + h2 + h3 * 0.45, d3 * 0.35) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), Vector3.new(w3 * 0.55, h3 * 0.9 + 1.5, d3 * 0.5), c[(k + 2) % #c + 1], ROCK, true)
	return t3 * CFrame.new(0, h1 + h2 + h3 + 0.4, 0), t1 * CFrame.new(0, h1 + 0.6, -depth * 0.3), t2 * CFrame.new(0, h1 + h2 + 0.6, -depth * 0.26)
end

-- Arbre. kind : "Round" (feuillu : tronc, empattement, cinq cubes et une cale en couronne, 8 pièces) ou "Pine" (sapin en trois étages).
-- `color` : couleur du feuillage des feuillus (vert, rose, orange, rouge...).
function LowPoly.tree(parent: Instance, base: Vector3, kind: string, scale: number, color: Color3?): Model
	local s = scale
	local seed = math.floor(base.X * 31 + base.Z * 17)
	local rng = Random.new(seed)
	local kitTree = ModelKit.spawn(parent, if kind == "Pine" then "TreePine" else "TreeRound", CFrame.new(base) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), s, {
		name = "Tree",
		tint = color or P.leaf[rng:NextInteger(1, #P.leaf)],
		colliders = { { size = Vector3.new(1.1 * s, 4 * s, 1.1 * s), y = 2 * s } },
	})
	if kitTree then
		return kitTree
	end
	local m = model(parent, "Tree")
	if kind == "Pine" then
		block(m, "Trunk", CFrame.new(base + Vector3.new(0, 1.2 * s, 0)), Vector3.new(0.9 * s, 2.4 * s, 0.9 * s), P.woodDark, Enum.Material.Wood, true)
		local tiers = { { 3.6, 2.6 }, { 2.8, 4.6 }, { 1.9, 6.4 } }
		for i, tier in tiers do
			LowPoly.part(m, {
				Name = "Tier",
				Shape = Enum.PartType.Cylinder,
				Size = Vector3.new(2.2 * s, tier[1] * 2 * s, tier[1] * 2 * s),
				CFrame = CFrame.new(base + Vector3.new(0, tier[2] * s, 0)) * CFrame.Angles(0, rng:NextNumber(0, 1), math.rad(90)),
				Color = P.pine[i],
				CanCollide = false,
			})
		end
		block(m, "Tip", CFrame.new(base + Vector3.new(0, 7.9 * s, 0)) * CFrame.Angles(0, rng:NextNumber(0, 1), 0), Vector3.new(0.9 * s, 1.6 * s, 0.9 * s), P.pine[3], nil, false)
		return m
	end
	local leaf = color or P.leaf[rng:NextInteger(1, #P.leaf)]
	local light = leaf:Lerp(Color3.new(1, 1, 1), 0.16)
	local dark = leaf:Lerp(Color3.new(0, 0, 0), 0.1)
	block(m, "Trunk", CFrame.new(base + Vector3.new(0, 2 * s, 0)), Vector3.new(1.1 * s, 4 * s, 1.1 * s), P.woodDark, Enum.Material.Wood, true)
	block(m, "Roots", CFrame.new(base + Vector3.new(0, 0.3 * s, 0)) * CFrame.Angles(0, rng:NextNumber(0, 1), 0), Vector3.new(1.9 * s, 0.6 * s, 1.9 * s), P.woodDark, Enum.Material.Wood, false).CastShadow = false
	local function cube(offset: Vector3, size: number, c: Color3)
		block(m, "Canopy", CFrame.new(base + offset * s) * CFrame.Angles(rng:NextNumber(-0.35, 0.35), rng:NextNumber(0, math.pi), rng:NextNumber(-0.35, 0.35)), Vector3.one * size * s, c, nil, false)
	end
	cube(Vector3.new(0, 5.4, 0), 5.4, dark)
	cube(Vector3.new(2.5, 4.8, 0.9), 4, leaf)
	cube(Vector3.new(-2.3, 5, -1), 4.2, dark)
	cube(Vector3.new(0.4, 7.2, -1.5), 3.6, leaf)
	cube(Vector3.new(-0.6, 8, 1.2), 3.2, light)
	wedge(m, "Canopy", CFrame.new(base + Vector3.new(0.2, 10, 0) * s) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), Vector3.new(2.6, 1.8, 2.6) * s, light, nil, false)
	return m
end

-- Touffe de fleurs (4 pièces) : quatre fleurs de couleurs différentes, au ras de l'herbe.
function LowPoly.flowers(parent: Instance, base: Vector3, seed: number): Model
	local kitFlowers = ModelKit.spawn(parent, "Flowers", CFrame.new(base) * CFrame.Angles(0, seed * 1.7, 0), 1, { name = "Flowers", castShadow = false })
	if kitFlowers then
		return kitFlowers
	end
	local m = model(parent, "Flowers")
	local rng = Random.new(seed)
	for i = 1, 4 do
		local c = P.flowers[(i + seed) % #P.flowers + 1]
		local p = block(m, "Flower", CFrame.new(base + Vector3.new(rng:NextNumber(-1.2, 1.2), 0.35, rng:NextNumber(-1.2, 1.2))) * CFrame.Angles(0, rng:NextNumber(0, 3), 0), Vector3.new(0.55, 0.7, 0.55), c, nil, false)
		p.CastShadow = false
	end
	return m
end

-- Petites pierres (3 pièces) : à poser au bord des chemins et sur la plage.
function LowPoly.pebbles(parent: Instance, base: Vector3, seed: number): Model
	local kitPebbles = ModelKit.spawn(parent, "Pebbles", CFrame.new(base) * CFrame.Angles(0, seed * 1.3, 0), 1, { name = "Pebbles", castShadow = false })
	if kitPebbles then
		return kitPebbles
	end
	local m = model(parent, "Pebbles")
	local rng = Random.new(seed)
	for i = 1, 3 do
		local s = rng:NextNumber(0.5, 1.1)
		local p = block(m, "Pebble", CFrame.new(base + Vector3.new(rng:NextNumber(-1, 1), s * 0.2, rng:NextNumber(-1, 1))) * CFrame.Angles(rng:NextNumber(-0.4, 0.4), rng:NextNumber(0, 3), rng:NextNumber(-0.4, 0.4)), Vector3.new(s * 1.3, s * 0.7, s), P.rock[(i + seed) % #P.rock + 1], Enum.Material.Rock, false)
		p.CastShadow = false
	end
	return m
end

-- Cascade en trois chutes décalées, écume et bassin (environ 36 pièces, 1 émetteur de brume, 4 tweens).
-- `cf` = pied de la paroi (au niveau du sol), face avant vers -Z ; la paroi (LowPoly.cliffWall) est derrière, vers +Z, et monte
-- au moins jusqu'à `height`. La chute centrale est large et se brise sur une corniche à mi-hauteur ; deux chutes plus étroites
-- tombent de corniches plus basses, de part et d'autre. Au pied : écume, bassin en deux bleus (centre à `basinDist` devant la
-- paroi, rayon `basinR`). Renvoie le point de départ du ruisseau (devant le bassin).
function LowPoly.waterfall(parent: Instance, cf: CFrame, width: number, height: number, basinDist: number, basinR: number): Vector3
	local fall = model(parent, "Falls")
	local groundY = cf.Position.Y
	local ledgeDepth = math.max(2.4, width * 0.14)
	local wm = width * 0.46 -- chute centrale
	local ws = width * 0.14 -- chutes latérales
	local function water(name: string, offset: CFrame, size: Vector3, color: Color3, transparency: number): BasePart
		return LowPoly.part(fall, { Name = name, CFrame = cf * offset, Size = size, Color = color, Transparency = transparency, CanCollide = false, CastShadow = false })
	end
	local function shimmer(streak: BasePart, index: number)
		TweenService:Create(streak, TweenInfo.new(0.9 + index * 0.35, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Transparency = 0.8 }):Play()
	end
	local rock = P.rock
	-- Chute centrale : la nappe du haut tombe sur une corniche, repart plus en avant.
	local mid = height * 0.52
	block(fall, "Ledge", cf * CFrame.new(0, mid / 2, -ledgeDepth / 2), Vector3.new(wm * 1.25, mid, ledgeDepth), rock[2], Enum.Material.Rock, true)
	water("Sheet", CFrame.new(0, (mid + height) / 2, -0.3), Vector3.new(wm, height - mid, 0.5), P.waterFall, 0.2)
	shimmer(water("Streak", CFrame.new(-wm * 0.18, (mid + height) / 2, -0.62), Vector3.new(wm * 0.14, height - mid - 1, 0.2), P.foam, 0.3), 1)
	water("Lip", CFrame.new(0, mid + 0.25, -ledgeDepth / 2), Vector3.new(wm * 1.05, 0.4, ledgeDepth + 0.4), P.foam, 0.2)
	water("Sheet", CFrame.new(0, mid / 2, -ledgeDepth - 0.1), Vector3.new(wm * 0.92, mid, 0.5), P.waterFall, 0.2)
	shimmer(water("Streak", CFrame.new(wm * 0.2, mid / 2, -ledgeDepth - 0.42), Vector3.new(wm * 0.14, mid - 1, 0.2), P.foam, 0.3), 2)
	water("Source", CFrame.new(0, height + 0.35, 3.2), Vector3.new(wm * 0.9, 0.3, 6.4), P.waterFall, 0.15)
	-- Chutes latérales, plus basses.
	local low = height * 0.4
	for i, side in { -1, 1 } do
		local x = side * width * 0.34
		block(fall, "Ledge", cf * CFrame.new(x, low / 2, -ledgeDepth * 0.65), Vector3.new(ws * 1.7, low, ledgeDepth * 1.3), rock[3], Enum.Material.Rock, true)
		water("Stream", CFrame.new(x, low + 0.12, -ledgeDepth * 0.65), Vector3.new(ws, 0.2, ledgeDepth * 1.3), P.waterFall, 0.15)
		water("Sheet", CFrame.new(x, low / 2, -ledgeDepth * 1.3 - 0.1), Vector3.new(ws, low, 0.45), P.waterFall, 0.2)
		shimmer(water("Streak", CFrame.new(x, low / 2, -ledgeDepth * 1.3 - 0.4), Vector3.new(ws * 0.3, low - 1, 0.2), P.foam, 0.35), 2 + i)
		LowPoly.disc(fall, "Splash", (cf * CFrame.new(x, 0, -ledgeDepth * 1.3 - 1.4)).Position.X, (cf * CFrame.new(x, 0, -ledgeDepth * 1.3 - 1.4)).Position.Z, ws * 0.95, groundY + 0.22, 0.2, P.foam, nil, false).Transparency = 0.25
	end
	-- Bassin : eau claire, eau plus profonde, anneaux d'écume, pierres.
	local center = cf * CFrame.new(0, 0, -basinDist)
	local cp = center.Position
	LowPoly.disc(fall, "Pool", cp.X, cp.Z, basinR, groundY + 0.16, 0.2, P.water[3], nil, false)
	local light = (center * CFrame.new(0, 0, basinR * 0.1)).Position
	LowPoly.disc(fall, "PoolLight", light.X, light.Z, basinR * 0.7, groundY + 0.19, 0.2, P.water[1], nil, false)
	local foot = (cf * CFrame.new(0, 0, -ledgeDepth - 1.8)).Position
	LowPoly.disc(fall, "Splash", foot.X, foot.Z, wm * 0.5, groundY + 0.25, 0.2, P.foam, nil, false).Transparency = 0.2
	local rim = (center * CFrame.new(0, 0, -basinR * 0.95)).Position
	LowPoly.disc(fall, "FoamRing", rim.X, rim.Z, basinR * 0.32, groundY + 0.22, 0.2, P.foam, nil, false).Transparency = 0.35
	for i, a in { -2.3, -0.9, 0.6, 2.1 } do
		local dir = Vector3.new(math.sin(a), 0, -math.cos(a)) -- demi-cercle côté ruisseau et côtés
		local pos = (center * CFrame.new(dir.X * basinR * 1.05, 0, dir.Z * basinR * 1.05)).Position
		LowPoly.rock(fall, Vector3.new(pos.X, groundY, pos.Z), 1.3 + (i % 2) * 0.7, 40 + i, false)
	end
	local mist = LowPoly.part(fall, { Name = "Mist", CFrame = cf * CFrame.new(0, 1.5, -ledgeDepth - 2.5), Size = Vector3.new(wm, 1, 1), Transparency = 1, CanCollide = false, CanQuery = false, CastShadow = false })
	local emitter = Instance.new("ParticleEmitter")
	emitter.Texture = "rbxasset://textures/particles/smoke_main.dds"
	emitter.Color = ColorSequence.new(P.foam)
	emitter.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.65), NumberSequenceKeypoint.new(1, 1) })
	emitter.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 3), NumberSequenceKeypoint.new(1, 7) })
	emitter.Lifetime = NumberRange.new(1.5, 2.5)
	emitter.Speed = NumberRange.new(1, 3)
	emitter.Rate = 10
	emitter.SpreadAngle = Vector2.new(40, 40)
	emitter.EmissionDirection = Enum.NormalId.Top
	emitter.Parent = mist
	return (center * CFrame.new(0, 0, -basinR)).Position
end

-- Buisson fleuri : deux cubes verts et trois fleurs.
function LowPoly.bush(parent: Instance, base: Vector3, scale: number, seed: number): Model
	local rng = Random.new(seed)
	local s = scale
	local green = P.leaf[rng:NextInteger(1, #P.leaf)]
	local kitBush = ModelKit.spawn(parent, "Bush", CFrame.new(base) * CFrame.Angles(0, rng:NextNumber(0, math.pi * 2), 0), s * 1.1, { name = "Bush", tint = green, castShadow = false })
	if kitBush then
		return kitBush
	end
	local m = model(parent, "Bush")
	local function cube(offset: Vector3, size: number, c: Color3)
		local p = block(m, "Leaves", CFrame.new(base + offset * s) * CFrame.Angles(rng:NextNumber(-0.3, 0.3), rng:NextNumber(0, math.pi), rng:NextNumber(-0.3, 0.3)), Vector3.new(size, size * 0.8, size) * s, c, nil, false)
		p.CastShadow = false
	end
	cube(Vector3.new(0, 0.9, 0), 2.6, green)
	cube(Vector3.new(1.2, 0.6, 0.5), 1.8, green:Lerp(Color3.new(1, 1, 1), 0.12))
	local flower = P.flowers[rng:NextInteger(1, #P.flowers)]
	for _ = 1, 3 do
		local p = block(m, "Flower", CFrame.new(base + Vector3.new(rng:NextNumber(-1, 1.4), rng:NextNumber(1.4, 2.1), rng:NextNumber(-1, 1)) * s), Vector3.one * 0.5 * s, flower, nil, false)
		p.CastShadow = false
	end
	return m
end

-- Barrière entre deux points (poteaux tous les ~3 studs, deux lisses). Sans collision, pour ne pas gêner.
function LowPoly.fence(parent: Instance, a: Vector3, b: Vector3, spacing: number?): Model
	local m = model(parent, "Fence")
	local length = (b - a).Magnitude
	local n = math.max(1, math.round(length / (spacing or 3)))
	for i = 0, n do
		local pos = a:Lerp(b, i / n)
		block(m, "Post", CFrame.new(pos + Vector3.new(0, 1.1, 0)), Vector3.new(0.5, 2.2, 0.5), P.woodDark, Enum.Material.Wood, false).CastShadow = false
	end
	for _, h in { 1.0, 1.7 } do
		local up = Vector3.new(0, h, 0)
		block(m, "Rail", CFrame.lookAt((a + b) / 2 + up, b + up), Vector3.new(0.25, 0.25, length), P.wood, Enum.Material.Wood, false).CastShadow = false
	end
	return m
end

-- Banc de bois, assise vers -Z.
function LowPoly.bench(parent: Instance, cf: CFrame): Model
	local m = model(parent, "Bench")
	block(m, "Seat", cf * CFrame.new(0, 1.3, 0), Vector3.new(4.2, 0.3, 1.4), P.woodLight, Enum.Material.WoodPlanks, true)
	block(m, "Back", cf * CFrame.new(0, 2.1, 0.6) * CFrame.Angles(math.rad(-8), 0, 0), Vector3.new(4.2, 1.1, 0.25), P.wood, Enum.Material.WoodPlanks, false)
	for _, x in { -1.8, 1.8 } do
		block(m, "Leg", cf * CFrame.new(x, 0.65, 0), Vector3.new(0.4, 1.3, 1.2), P.woodDark, Enum.Material.Wood, false)
	end
	return m
end

-- Lanterne sur poteau avec une vraie lumière chaude (sans ombres : léger).
function LowPoly.lantern(parent: Instance, base: Vector3): Model
	local yaw = CFrame.Angles(0, math.floor(base.X * 7 + base.Z * 3) % 4 * math.pi / 2, 0)
	local kitLantern = ModelKit.spawn(parent, "Lantern", CFrame.new(base) * yaw, 0.9, { name = "Lantern" })
	if kitLantern then
		-- La lumière reste en code : une pièce invisible au centre de la lanterne du kit.
		local lamp = block(kitLantern, "Light", CFrame.new(base) * yaw * CFrame.new(2.1 * 0.9, 4.95 * 0.9, 0), Vector3.new(0.4, 0.4, 0.4), P.warmLight, nil, false)
		lamp.Transparency = 1
		lamp.CanQuery = false
		local light = Instance.new("PointLight")
		light.Color = P.warmLight
		light.Range = 14
		light.Brightness = 1.1
		light.Shadows = false
		light.Parent = lamp
		return kitLantern
	end
	local m = model(parent, "Lantern")
	block(m, "Pole", CFrame.new(base + Vector3.new(0, 2.1, 0)), Vector3.new(0.4, 4.2, 0.4), P.woodDark, Enum.Material.Wood, false)
	local lamp = block(m, "Light", CFrame.new(base + Vector3.new(0, 4.7, 0)), Vector3.new(0.9, 0.9, 0.9), P.warmLight, Enum.Material.Neon, false)
	block(m, "Cap", CFrame.new(base + Vector3.new(0, 5.3, 0)), Vector3.new(1.3, 0.3, 1.3), Color3.fromRGB(52, 48, 60), nil, false)
	local light = Instance.new("PointLight")
	light.Color = P.warmLight
	light.Range = 14
	light.Brightness = 1.1
	light.Shadows = false
	light.Parent = lamp
	return m
end

-- Parasol rayé bleu et blanc avec une petite table et deux tabourets.
function LowPoly.parasol(parent: Instance, base: Vector3): Model
	local m = model(parent, "Parasol")
	local function disc(y: number, radius: number, thickness: number, color: Color3, name: string)
		LowPoly.part(m, { Name = name, Shape = Enum.PartType.Cylinder, Size = Vector3.new(thickness, radius * 2, radius * 2), CFrame = CFrame.new(base + Vector3.new(0, y, 0)) * CFrame.Angles(0, 0, math.rad(90)), Color = color, CanCollide = false })
	end
	disc(3, 0.2, 6, P.woodLight, "Pole")
	disc(5.6, 3.6, 0.3, P.white, "CanopyWhite")
	disc(5.85, 2.6, 0.3, P.roofBlue, "CanopyBlue")
	disc(6.1, 1.4, 0.3, P.white, "CanopyTop")
	disc(1.4, 1.2, 0.3, P.woodLight, "Table")
	disc(0.7, 0.2, 1.4, P.woodDark, "TableLeg")
	for _, x in { -2.2, 2.2 } do
		block(m, "Stool", CFrame.new(base + Vector3.new(x, 0.8, 0.8)), Vector3.new(1.3, 1.6, 1.3), P.wood, Enum.Material.WoodPlanks, true)
	end
	return m
end

-- Feuille de nénuphar (renvoie la feuille : on peut la faire flotter). `flower` ajoute une fleur rose.
function LowPoly.lilyPad(parent: Instance, x: number, topY: number, z: number, radius: number, flower: boolean?): BasePart
	local pad = LowPoly.disc(parent, "LilyPad", x, z, radius, topY, 0.12, P.leaf[1]:Lerp(P.grassLight, 0.3), nil, false)
	if flower then
		block(parent, "LilyFlower", CFrame.new(x + radius * 0.2, topY + 0.2, z) * CFrame.Angles(0, 0.6, 0), Vector3.new(0.7, 0.4, 0.7), P.pink, nil, false)
	end
	return pad
end

-- Fumée de cheminée au-dessus de `cap`.
local function addSmoke(cap: BasePart)
	local smoke = Instance.new("ParticleEmitter")
	smoke.Texture = "rbxasset://textures/particles/smoke_main.dds"
	smoke.Color = ColorSequence.new(Color3.fromRGB(235, 235, 240))
	smoke.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0.5), NumberSequenceKeypoint.new(1, 1) })
	smoke.Size = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 3.2) })
	smoke.Lifetime = NumberRange.new(3, 4.5)
	smoke.Speed = NumberRange.new(2, 3)
	smoke.Rate = 3
	smoke.SpreadAngle = Vector2.new(12, 12)
	smoke.Acceleration = Vector3.new(1, 0, 0)
	smoke.EmissionDirection = Enum.NormalId.Top
	smoke.Parent = cap
end

-- Cabane en bois, toit bleu à deux pentes, cheminée qui fume, fenêtres allumées et petit porche.
-- `cf` = centre au sol, porte vers -Z. Empreinte : 12 x 9 (porche : 3 de plus devant).
function LowPoly.house(parent: Instance, cf: CFrame): Model
	local m = model(parent, "House")
	local w, d, h = 12, 9, 5.2
	if ModelKit.has("Cabin") then
		-- Version modèle 3D : le décor vient du kit, les collisions, les lumières et la fumée restent en code (invisibles).
		ModelKit.spawn(m, "Cabin", cf, 1, { name = "Visual" })
		local function solid(name: string, offset: CFrame, size: Vector3)
			local p = block(m, name, cf * offset, size, P.wood, nil, true)
			p.Transparency = 1
			p.CanQuery = false
			p.CastShadow = false
		end
		solid("Foundation", CFrame.new(0, 0.5, 0), Vector3.new(w + 0.8, 1, d + 0.8))
		solid("Walls", CFrame.new(0, 1 + h / 2, 0), Vector3.new(w, h, d))
		solid("Porch", CFrame.new(0, 0.8, -d / 2 - 1.8), Vector3.new(6, 0.4, 3.2))
		solid("Step", CFrame.new(0, 0.4, -d / 2 - 3.7), Vector3.new(2.6, 0.8, 1))
		local cap = block(m, "ChimneyCap", cf * CFrame.new(3.6, 1 + h + 6.1, 1.6), Vector3.new(0.4, 0.4, 0.4), P.stone, nil, false)
		cap.Transparency = 1
		cap.CanQuery = false
		addSmoke(cap)
		for _, x in { -3.8, 3.8 } do
			local lamp = block(m, "WindowLight", cf * CFrame.new(x, 1 + 2.9, -d / 2 - 0.6), Vector3.new(0.4, 0.4, 0.4), P.warmLight, nil, false)
			lamp.Transparency = 1
			lamp.CanQuery = false
			local light = Instance.new("PointLight")
			light.Color = P.warmLight
			light.Range = 12
			light.Brightness = 0.7
			light.Shadows = false
			light.Parent = lamp
		end
		return m
	end
	block(m, "Foundation", cf * CFrame.new(0, 0.5, 0), Vector3.new(w + 0.8, 1, d + 0.8), P.stone, Enum.Material.Cobblestone, true)
	block(m, "Walls", cf * CFrame.new(0, 1 + h / 2, 0), Vector3.new(w, h, d), P.wood, Enum.Material.WoodPlanks, true)
	for _, x in { -w / 2, w / 2 } do
		for _, z in { -d / 2, d / 2 } do
			block(m, "Beam", cf * CFrame.new(x, 1 + h / 2, z), Vector3.new(0.7, h, 0.7), P.woodDark, Enum.Material.Wood, false)
		end
	end
	-- Toit (le côté haut d'un WedgePart est vers +Z : les deux cales se rejoignent au faîte).
	local rh, rd = 3.8, d / 2 + 1.2
	wedge(m, "Roof", cf * CFrame.new(0, 1 + h + rh / 2, -rd / 2), Vector3.new(w + 2.2, rh, rd), P.roofBlue, nil, false)
	wedge(m, "Roof", cf * CFrame.new(0, 1 + h + rh / 2, rd / 2) * CFrame.Angles(0, math.pi, 0), Vector3.new(w + 2.2, rh, rd), P.roofBlue, nil, false)
	block(m, "Ridge", cf * CFrame.new(0, 1 + h + rh + 0.1, 0), Vector3.new(w + 2.4, 0.4, 0.7), P.roofBlueDark, nil, false)
	-- Cheminée de pierre et sa fumée.
	block(m, "Chimney", cf * CFrame.new(3.6, 1 + h + 3, 1.6), Vector3.new(1.8, 6, 1.8), P.stone, Enum.Material.Cobblestone, false)
	local cap = block(m, "ChimneyCap", cf * CFrame.new(3.6, 1 + h + 6.1, 1.6), Vector3.new(2.3, 0.4, 2.3), Color3.fromRGB(110, 102, 98), nil, false)
	addSmoke(cap)
	-- Porte, porche et marche.
	block(m, "Door", cf * CFrame.new(0, 1 + 1.75, -d / 2 - 0.1), Vector3.new(2, 3.5, 0.3), P.woodDark, Enum.Material.WoodPlanks, false)
	block(m, "Porch", cf * CFrame.new(0, 0.8, -d / 2 - 1.8), Vector3.new(6, 0.4, 3.2), P.woodLight, Enum.Material.WoodPlanks, true)
	block(m, "Step", cf * CFrame.new(0, 0.4, -d / 2 - 3.7), Vector3.new(2.6, 0.8, 1), P.wood, Enum.Material.WoodPlanks, true)
	for _, x in { -2.7, 2.7 } do
		block(m, "PorchPost", cf * CFrame.new(x, 3, -d / 2 - 3.2), Vector3.new(0.4, 4.4, 0.4), P.woodDark, Enum.Material.Wood, false)
	end
	wedge(m, "PorchRoof", cf * CFrame.new(0, 5.6, -d / 2 - 1.8), Vector3.new(6.8, 1.3, 3.6), P.roofBlue, nil, false)
	-- Fenêtres chaudes : deux en façade, une sur le côté.
	local function window(offset: CFrame, size: Vector3)
		local frame = block(m, "WindowFrame", cf * offset, size + Vector3.new(0.5, 0.5, 0), P.woodDark, nil, false)
		frame.CFrame = frame.CFrame * CFrame.new(0, 0, 0.06)
		local glass = block(m, "Window", cf * offset * CFrame.new(0, 0, -0.06), size, P.warmLight, Enum.Material.Neon, false)
		local light = Instance.new("PointLight")
		light.Color = P.warmLight
		light.Range = 12
		light.Brightness = 0.7
		light.Shadows = false
		light.Parent = glass
	end
	window(CFrame.new(-3.8, 1 + 2.9, -d / 2 - 0.05), Vector3.new(1.9, 1.9, 0.15))
	window(CFrame.new(3.8, 1 + 2.9, -d / 2 - 0.05), Vector3.new(1.9, 1.9, 0.15))
	return m
end

-- Stand de marché rayé bleu et blanc, comptoir devant (clients côté -Z, marchand derrière, côté +Z).
-- `cf` = centre au sol. Renvoie le comptoir (pièce « Counter ») : c'est lui qu'on tague. Auvent assez haut pour
-- laisser passer les rayons qui posent le marchand (bord bas de l'auvent à plus de 7 studs du comptoir).
function LowPoly.stall(parent: Instance, cf: CFrame, signText: string?): BasePart
	local m = model(parent, "Stall")
	local counter = block(m, "Counter", cf * CFrame.new(0, 1.2, 0), Vector3.new(8, 2.4, 2.4), P.wood, Enum.Material.WoodPlanks, true)
	block(m, "CounterTop", cf * CFrame.new(0, 2.5, 0), Vector3.new(8.4, 0.25, 2.8), P.woodLight, Enum.Material.WoodPlanks, false)
	block(m, "BackWall", cf * CFrame.new(0, 2.5, 3.6), Vector3.new(9.4, 5, 0.4), P.woodDark, Enum.Material.WoodPlanks, false)
	for _, x in { -4.6, 4.6 } do
		for _, z in { -3, 3.6 } do
			block(m, "Pole", cf * CFrame.new(x, 3.7, z), Vector3.new(0.5, 7.4, 0.5), P.woodDark, Enum.Material.Wood, false)
		end
	end
	-- Auvent : dix bandes, bord avant plus bas, avec une frange alternée.
	local n = 10
	for i = 1, n do
		local x = -5.2 + (i - 0.5) * (10.4 / n)
		local color = if i % 2 == 0 then P.white else P.roofBlue
		block(m, "Stripe", cf * CFrame.new(x, 7.9, 0.3) * CFrame.Angles(-0.2, 0, 0), Vector3.new(10.4 / n, 0.3, 8), color, nil, false)
		block(m, "Fringe", cf * CFrame.new(x, 6.75, -3.75), Vector3.new(10.4 / n, 0.9, 0.15), color, nil, false)
	end
	if signText then
		local sign = block(m, "Sign", cf * CFrame.new(0, 5.6, -3.2), Vector3.new(5, 1.4, 0.3), Color3.fromRGB(248, 242, 226), Enum.Material.WoodPlanks, false)
		local gui = Instance.new("SurfaceGui")
		gui.Face = Enum.NormalId.Front
		gui.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
		gui.PixelsPerStud = 50
		gui.Parent = sign
		local label = Instance.new("TextLabel")
		label.Size = UDim2.fromScale(1, 1)
		label.BackgroundTransparency = 1
		label.Text = signText
		label.TextColor3 = P.roofBlueDark
		label.Font = Enum.Font.GothamBlack
		label.TextScaled = true
		label.Parent = gui
	end
	for _, x in { -5.9, 5.9 } do
		LowPoly.lantern(m, (cf * CFrame.new(x, 0, -2.6)).Position)
	end
	return counter
end

-- Panneau d'affichage (poteaux, tableau, petit toit, quatre papiers colorés), face vers -Z.
function LowPoly.noticeBoard(parent: Instance, cf: CFrame): Model
	local m = model(parent, "NoticeBoard")
	for _, x in { -2.4, 2.4 } do
		block(m, "Post", cf * CFrame.new(x, 2.6, 0), Vector3.new(0.5, 5.2, 0.5), P.woodDark, Enum.Material.Wood, false)
	end
	block(m, "Panel", cf * CFrame.new(0, 3.9, -0.1), Vector3.new(5.6, 3.2, 0.3), P.woodLight, Enum.Material.WoodPlanks, true)
	wedge(m, "Roof", cf * CFrame.new(0, 5.9, -0.2), Vector3.new(6.6, 1, 1.8), P.roofBlue, nil, false)
	local paper = { P.white, P.flowers[1], P.flowers[3], Color3.fromRGB(150, 210, 255) }
	for i, c in paper do
		local x = -1.9 + (i - 1) * 1.25
		block(m, "Note", cf * CFrame.new(x, 3.9 + (i % 2) * 0.5 - 0.2, -0.3) * CFrame.Angles(0, 0, (i - 2.5) * 0.06), Vector3.new(0.95, 1.2, 0.08), c, nil, false)
	end
	return m
end

return LowPoly
