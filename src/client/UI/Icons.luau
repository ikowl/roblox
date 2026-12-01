--!strict
-- Icônes dessinées en code (formes arrondies, dégradés, contours), à la place des emojis qui
-- s'affichent en carrés sur certains appareils. Chaque icône remplit son conteneur.
--
--   Icons.create(parent, name, size?) -> Frame   name : coin, fish, rod, shop, crate, book, shield, crown, robux, flame, check,
--                                                      worm, shrimp, star, lock, chef, gift
-- Un vrai fichier image pourra remplacer une icône plus tard : il suffira de changer cette fonction.

local Kit = require(script.Parent.Kit)

local Icons = {}

-- Icônes illustrées (PNG dans assets/ui-icons/avec-contour/ : contour blanc, fine bordure sombre et ombre intégrés). Importer chaque PNG dans Studio (« Importer »),
-- puis coller ici son id « rbxassetid://... ». Tant qu'un id est vide, l'icône dessinée en code sert de secours.
local IMAGE_IDS: { [string]: string } = {
	coin = "rbxassetid://81019925951928",
	fish = "rbxassetid://93449782417571",
	rod = "rbxassetid://103706704649646",
	shop = "rbxassetid://127297521873175",
	book = "rbxassetid://75037744652024",
	captain = "rbxassetid://74115994964689",
	gift = "rbxassetid://86733366748232",
	crate = "rbxassetid://89439351721034",
	crown = "rbxassetid://80136800781207",
	star = "rbxassetid://71672243922541",
}

local OUTLINE = Color3.fromRGB(14, 22, 38)

type Props = { [string]: any }

local function shape(parent: Instance, props: Props, round: number?, outline: number?): Frame
	local f = Kit.new("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(1, 1, 1),
		Parent = parent,
	}) :: Frame
	for key, value in props do
		(f :: any)[key] = value
	end
	if round then
		Kit.new("UICorner", { CornerRadius = UDim.new(round, 0), Parent = f })
	end
	if outline then
		Kit.new("UIStroke", { Color = OUTLINE, Thickness = outline, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = f })
	end
	return f
end

local function grad(parent: Instance, top: Color3, bottom: Color3, rotation: number?)
	Kit.new("UIGradient", { Color = ColorSequence.new(top, bottom), Rotation = rotation or 90, Parent = parent })
end

local function at(x: number, y: number): UDim2
	return UDim2.fromScale(x, y)
end

local builders: { [string]: (Frame) -> () } = {}

builders.coin = function(root)
	local outer = shape(root, { Position = at(0.5, 0.5), Size = at(0.92, 0.92), BackgroundColor3 = Color3.fromRGB(255, 205, 70) }, 0.5, 2)
	grad(outer, Color3.fromRGB(255, 232, 130), Color3.fromRGB(240, 160, 30))
	local inner = shape(outer, { Position = at(0.5, 0.5), Size = at(0.66, 0.66), BackgroundColor3 = Color3.fromRGB(255, 190, 50) }, 0.5)
	grad(inner, Color3.fromRGB(240, 160, 30), Color3.fromRGB(255, 225, 120))
	Kit.new("UIStroke", { Color = Color3.fromRGB(190, 120, 15), Thickness = 1.5, Parent = inner })
	shape(outer, { Position = at(0.3, 0.26), Size = at(0.16, 0.1), BackgroundTransparency = 0.25, Rotation = -35 }, 0.5)
end

builders.fish = function(root)
	local body = shape(root, { Position = at(0.56, 0.5), Size = at(0.7, 0.5), BackgroundColor3 = Color3.fromRGB(70, 170, 245) }, 0.5, 2)
	grad(body, Color3.fromRGB(130, 215, 255), Color3.fromRGB(40, 120, 220))
	shape(root, { Position = at(0.17, 0.5), Size = at(0.26, 0.26), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 160, 60) }, 0.12, 2)
	shape(root, { Position = at(0.55, 0.3), Size = at(0.2, 0.14), Rotation = -20, BackgroundColor3 = Color3.fromRGB(255, 160, 60) }, 0.4)
	shape(body, { Position = at(0.5, 0.78), Size = at(0.7, 0.2), BackgroundColor3 = Color3.fromRGB(235, 250, 255), BackgroundTransparency = 0.2 }, 0.5)
	local eye = shape(body, { Position = at(0.78, 0.36), Size = at(0.2, 0.28), BackgroundColor3 = Color3.new(1, 1, 1) }, 0.5, 1)
	shape(eye, { Position = at(0.6, 0.5), Size = at(0.5, 0.5), BackgroundColor3 = OUTLINE }, 0.5)
end

builders.rod = function(root)
	local rod = shape(root, { Position = at(0.48, 0.5), Size = at(0.1, 1.0), Rotation = 40, BackgroundColor3 = Color3.fromRGB(190, 120, 60) }, 0.5, 2)
	grad(rod, Color3.fromRGB(225, 160, 90), Color3.fromRGB(140, 85, 40), 0)
	shape(root, { Position = at(0.34, 0.72), Size = at(0.26, 0.26), BackgroundColor3 = Color3.fromRGB(200, 205, 215) }, 0.5, 2)
	shape(root, { Position = at(0.82, 0.78), Size = at(0.02, 0.4), BackgroundColor3 = Color3.fromRGB(240, 240, 240) })
	local hook = shape(root, { Position = at(0.82, 0.93), Size = at(0.14, 0.14), BackgroundTransparency = 1 }, 0.5)
	Kit.new("UIStroke", { Color = Color3.fromRGB(235, 235, 245), Thickness = 2, Parent = hook })
end

builders.shop = function(root)
	local handle = shape(root, { Position = at(0.5, 0.3), Size = at(0.4, 0.4), BackgroundTransparency = 1 }, 0.5)
	Kit.new("UIStroke", { Color = Color3.fromRGB(120, 70, 30), Thickness = 3, Parent = handle })
	local bag = shape(root, { Position = at(0.5, 0.6), Size = at(0.78, 0.66), BackgroundColor3 = Color3.fromRGB(235, 160, 60) }, 0.18, 2)
	grad(bag, Color3.fromRGB(255, 205, 100), Color3.fromRGB(220, 120, 40))
	local star = shape(bag, { Position = at(0.5, 0.5), Size = at(0.34, 0.34), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 245, 190) }, 0.15)
	shape(bag, { Position = at(0.5, 0.5), Size = at(0.34, 0.34), BackgroundColor3 = Color3.fromRGB(255, 245, 190) }, 0.15)
	star.Rotation = 45
end

builders.crate = function(root)
	local box = shape(root, { Position = at(0.5, 0.55), Size = at(0.8, 0.7), BackgroundColor3 = Color3.fromRGB(190, 125, 65) }, 0.1, 2)
	grad(box, Color3.fromRGB(225, 160, 90), Color3.fromRGB(150, 90, 45))
	shape(box, { Position = at(0.5, 0.5), Size = at(0.16, 1), BackgroundColor3 = Color3.fromRGB(255, 205, 80) })
	shape(box, { Position = at(0.5, 0.5), Size = at(1, 0.16), BackgroundColor3 = Color3.fromRGB(255, 205, 80) })
	shape(root, { Position = at(0.5, 0.2), Size = at(0.88, 0.2), BackgroundColor3 = Color3.fromRGB(215, 145, 75) }, 0.25, 2)
end

builders.book = function(root)
	local cover = shape(root, { Position = at(0.5, 0.5), Size = at(0.78, 0.9), BackgroundColor3 = Color3.fromRGB(60, 160, 120) }, 0.1, 2)
	grad(cover, Color3.fromRGB(95, 205, 150), Color3.fromRGB(35, 115, 90))
	shape(cover, { Position = at(0.1, 0.5), Size = at(0.12, 1), BackgroundColor3 = Color3.fromRGB(30, 95, 75) })
	local page = shape(cover, { Position = at(0.56, 0.5), Size = at(0.62, 0.78), BackgroundColor3 = Color3.fromRGB(255, 244, 215) }, 0.08)
	for i = 1, 3 do
		shape(page, { Position = at(0.5, 0.2 + i * 0.2), Size = at(0.7, 0.07), BackgroundColor3 = Color3.fromRGB(190, 170, 130) }, 0.5)
	end
end

builders.shield = function(root)
	local s = shape(root, { Position = at(0.5, 0.5), Size = at(0.74, 0.88), BackgroundColor3 = Color3.fromRGB(150, 100, 255) }, 0.3, 2)
	grad(s, Color3.fromRGB(190, 150, 255), Color3.fromRGB(100, 60, 200))
	local gem = shape(s, { Position = at(0.5, 0.45), Size = at(0.3, 0.3), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 225, 120) }, 0.1, 1)
	grad(gem, Color3.fromRGB(255, 245, 190), Color3.fromRGB(240, 175, 50))
end

builders.worm = function(root)
	local colors = { Color3.fromRGB(235, 130, 150), Color3.fromRGB(220, 110, 135), Color3.fromRGB(235, 130, 150), Color3.fromRGB(220, 110, 135) }
	local pos = { { 0.22, 0.68 }, { 0.42, 0.42 }, { 0.62, 0.62 }, { 0.8, 0.36 } }
	for i, p in pos do
		shape(root, { Position = at(p[1], p[2]), Size = at(0.3, 0.3), BackgroundColor3 = colors[i] }, 0.5, 2)
	end
end

builders.shrimp = function(root)
	local pos = { { 0.25, 0.7 }, { 0.38, 0.45 }, { 0.58, 0.32 }, { 0.78, 0.4 } }
	for i, p in pos do
		shape(root, { Position = at(p[1], p[2]), Size = at(0.3 - i * 0.02, 0.3 - i * 0.02), BackgroundColor3 = Color3.fromRGB(255, 150 + i * 12, 100) }, 0.5, 2)
	end
	shape(root, { Position = at(0.9, 0.5), Size = at(0.12, 0.12), BackgroundColor3 = OUTLINE }, 0.5)
end

builders.star = function(root)
	local a = shape(root, { Position = at(0.5, 0.5), Size = at(0.62, 0.62), BackgroundColor3 = Color3.fromRGB(255, 215, 80) }, 0.1, 2)
	local b = shape(root, { Position = at(0.5, 0.5), Size = at(0.62, 0.62), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 215, 80) }, 0.1, 2)
	grad(a, Color3.fromRGB(255, 240, 150), Color3.fromRGB(245, 175, 40))
	grad(b, Color3.fromRGB(255, 240, 150), Color3.fromRGB(245, 175, 40))
end

builders.lock = function(root)
	local arc = shape(root, { Position = at(0.5, 0.3), Size = at(0.46, 0.5), BackgroundTransparency = 1 }, 0.5)
	Kit.new("UIStroke", { Color = Color3.fromRGB(190, 195, 210), Thickness = 3, Parent = arc })
	local body = shape(root, { Position = at(0.5, 0.64), Size = at(0.7, 0.5), BackgroundColor3 = Color3.fromRGB(150, 160, 180) }, 0.15, 2)
	shape(body, { Position = at(0.5, 0.45), Size = at(0.16, 0.3), BackgroundColor3 = OUTLINE }, 0.5)
end

builders.chef = function(root)
	local hat = shape(root, { Position = at(0.5, 0.36), Size = at(0.7, 0.5), BackgroundColor3 = Color3.new(1, 1, 1) }, 0.5, 2)
	grad(hat, Color3.new(1, 1, 1), Color3.fromRGB(215, 225, 240))
	shape(root, { Position = at(0.5, 0.74), Size = at(0.5, 0.3), BackgroundColor3 = Color3.fromRGB(240, 245, 255) }, 0.15, 2)
end

builders.gift = function(root)
	local box = shape(root, { Position = at(0.5, 0.6), Size = at(0.76, 0.56), BackgroundColor3 = Color3.fromRGB(235, 80, 100) }, 0.1, 2)
	grad(box, Color3.fromRGB(255, 130, 145), Color3.fromRGB(205, 50, 75))
	shape(box, { Position = at(0.5, 0.5), Size = at(0.16, 1), BackgroundColor3 = Color3.fromRGB(255, 225, 120) })
	shape(root, { Position = at(0.5, 0.28), Size = at(0.84, 0.2), BackgroundColor3 = Color3.fromRGB(245, 95, 115) }, 0.25, 2)
end

builders.crown = function(root)
	local base = shape(root, { Position = at(0.5, 0.68), Size = at(0.8, 0.26), BackgroundColor3 = Color3.fromRGB(255, 200, 60) }, 0.2, 2)
	grad(base, Color3.fromRGB(255, 232, 130), Color3.fromRGB(235, 150, 30))
	for i, x in { 0.2, 0.5, 0.8 } do
		local spike = shape(root, { Position = at(x, if i == 2 then 0.34 else 0.42), Size = at(0.22, 0.22), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 215, 80) }, 0.12, 2)
		grad(spike, Color3.fromRGB(255, 240, 150), Color3.fromRGB(240, 165, 40))
		shape(root, { Position = at(x, if i == 2 then 0.2 else 0.28), Size = at(0.12, 0.12), BackgroundColor3 = Color3.fromRGB(255, 90, 110) }, 0.5, 1)
	end
end

-- Robux : hexagone doré stylisé (deux carrés superposés).
builders.robux = function(root)
	local a = shape(root, { Position = at(0.5, 0.5), Size = at(0.64, 0.64), BackgroundColor3 = Color3.fromRGB(70, 200, 120) }, 0.12, 2)
	local b = shape(root, { Position = at(0.5, 0.5), Size = at(0.64, 0.64), Rotation = 45, BackgroundColor3 = Color3.fromRGB(70, 200, 120) }, 0.12, 2)
	grad(a, Color3.fromRGB(150, 245, 170), Color3.fromRGB(30, 150, 80))
	grad(b, Color3.fromRGB(150, 245, 170), Color3.fromRGB(30, 150, 80))
	shape(root, { Position = at(0.5, 0.5), Size = at(0.26, 0.26), BackgroundColor3 = Color3.fromRGB(20, 80, 45) }, 0.2)
end

builders.flame = function(root)
	local outer = shape(root, { Position = at(0.5, 0.58), Size = at(0.6, 0.78), BackgroundColor3 = Color3.fromRGB(255, 110, 50) }, 0.5, 2)
	grad(outer, Color3.fromRGB(255, 190, 60), Color3.fromRGB(235, 60, 40))
	shape(root, { Position = at(0.5, 0.72), Size = at(0.32, 0.4), BackgroundColor3 = Color3.fromRGB(255, 240, 150) }, 0.5)
	shape(root, { Position = at(0.5, 0.2), Size = at(0.2, 0.3), Rotation = 12, BackgroundColor3 = Color3.fromRGB(255, 150, 50) }, 0.5)
end

builders.check = function(root)
	shape(root, { Position = at(0.4, 0.62), Size = at(0.2, 0.46), Rotation = -45, BackgroundColor3 = Color3.fromRGB(255, 255, 255) }, 0.4, 2)
	shape(root, { Position = at(0.62, 0.5), Size = at(0.2, 0.74), Rotation = 40, BackgroundColor3 = Color3.fromRGB(255, 255, 255) }, 0.4, 2)
end

-- Niveau supérieur : médaillon turquoise avec une flèche vers le haut.
builders.levelup = function(root)
	local ring = shape(root, { Position = at(0.5, 0.5), Size = at(0.94, 0.94), BackgroundColor3 = Color3.fromRGB(255, 205, 70) }, 0.5, 2)
	grad(ring, Color3.fromRGB(255, 235, 140), Color3.fromRGB(235, 150, 30))
	local disc = shape(ring, { Position = at(0.5, 0.5), Size = at(0.78, 0.78), BackgroundColor3 = Color3.fromRGB(40, 190, 180) }, 0.5, 1)
	grad(disc, Color3.fromRGB(110, 235, 220), Color3.fromRGB(20, 130, 140))
	shape(disc, { Position = at(0.5, 0.58), Size = at(0.2, 0.42), BackgroundColor3 = Color3.new(1, 1, 1) }, 0.2)
	shape(disc, { Position = at(0.5, 0.3), Size = at(0.36, 0.36), Rotation = 45, BackgroundColor3 = Color3.new(1, 1, 1) }, 0.12)
end

-- Attention (sac plein, erreur) : triangle d'avertissement rouge-orangé.
builders.warning = function(root)
	local tri = shape(root, { Position = at(0.5, 0.56), Size = at(0.7, 0.7), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 110, 80) }, 0.14, 2)
	grad(tri, Color3.fromRGB(255, 170, 110), Color3.fromRGB(225, 60, 50), 45)
	shape(root, { Position = at(0.5, 0.52), Size = at(0.1, 0.3), BackgroundColor3 = Color3.new(1, 1, 1) }, 0.4)
	shape(root, { Position = at(0.5, 0.76), Size = at(0.1, 0.1), BackgroundColor3 = Color3.new(1, 1, 1) }, 0.5)
end

-- Information : bulle turquoise avec un « i ».
builders.info = function(root)
	local bubble = shape(root, { Position = at(0.5, 0.5), Size = at(0.88, 0.88), BackgroundColor3 = Color3.fromRGB(60, 170, 240) }, 0.5, 2)
	grad(bubble, Color3.fromRGB(130, 215, 255), Color3.fromRGB(30, 110, 210))
	shape(bubble, { Position = at(0.5, 0.3), Size = at(0.14, 0.14), BackgroundColor3 = Color3.new(1, 1, 1) }, 0.5)
	shape(bubble, { Position = at(0.5, 0.62), Size = at(0.14, 0.4), BackgroundColor3 = Color3.new(1, 1, 1) }, 0.3)
end

-- Aquarium / sac : bocal d'eau avec un petit poisson.
builders.bag = function(root)
	local jar = shape(root, { Position = at(0.5, 0.56), Size = at(0.8, 0.8), BackgroundColor3 = Color3.fromRGB(90, 200, 240) }, 0.3, 2)
	grad(jar, Color3.fromRGB(190, 240, 255), Color3.fromRGB(40, 150, 220))
	shape(root, { Position = at(0.5, 0.14), Size = at(0.58, 0.14), BackgroundColor3 = Color3.fromRGB(190, 120, 65) }, 0.4, 2)
	local fish = shape(jar, { Position = at(0.5, 0.58), Size = at(0.46, 0.26), BackgroundColor3 = Color3.fromRGB(255, 160, 60) }, 0.5, 1)
	shape(jar, { Position = at(0.22, 0.58), Size = at(0.16, 0.2), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 120, 60) }, 0.12)
	shape(fish, { Position = at(0.76, 0.4), Size = at(0.16, 0.3), BackgroundColor3 = OUTLINE }, 0.5)
	shape(jar, { Position = at(0.28, 0.24), Size = at(0.1, 0.1), BackgroundColor3 = Color3.new(1, 1, 1), BackgroundTransparency = 0.4 }, 0.5)
end

-- Sushi : riz et tranche de poisson.
builders.sushi = function(root)
	local rice = shape(root, { Position = at(0.5, 0.64), Size = at(0.8, 0.4), BackgroundColor3 = Color3.fromRGB(250, 250, 245) }, 0.4, 2)
	grad(rice, Color3.new(1, 1, 1), Color3.fromRGB(215, 220, 230))
	local slice = shape(root, { Position = at(0.5, 0.4), Size = at(0.86, 0.3), BackgroundColor3 = Color3.fromRGB(255, 120, 90) }, 0.4, 2)
	grad(slice, Color3.fromRGB(255, 170, 140), Color3.fromRGB(235, 80, 70))
	shape(slice, { Position = at(0.3, 0.5), Size = at(0.14, 0.5), BackgroundColor3 = Color3.fromRGB(255, 225, 210), Rotation = 20 }, 0.4)
	shape(slice, { Position = at(0.62, 0.5), Size = at(0.14, 0.5), BackgroundColor3 = Color3.fromRGB(255, 225, 210), Rotation = 20 }, 0.4)
end

-- Crée l'icône dans `parent`. `size` est en pixels (par défaut 32). Un nom inconnu donne une étoile.
builders.captain = function(root)
	local face = shape(root, { Position = at(0.5, 0.52), Size = at(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(235, 175, 130) }, 0.5, 2)
	local shirt = shape(root, { Position = at(0.5, 0.92), Size = at(0.9, 0.34), BackgroundColor3 = Color3.fromRGB(245, 245, 250) }, 0.3, 2)
	for _, x in { 0.25, 0.5, 0.75 } do
		shape(shirt, { Position = at(x, 0.5), Size = at(0.1, 0.9), BackgroundColor3 = Color3.fromRGB(40, 70, 140) })
	end
	local hat = shape(root, { Position = at(0.5, 0.24), Size = at(0.6, 0.26), BackgroundColor3 = Color3.fromRGB(250, 250, 255) }, 0.3, 2)
	shape(root, { Position = at(0.5, 0.36), Size = at(0.72, 0.1), BackgroundColor3 = Color3.fromRGB(30, 40, 80) }, 0.4, 1.5)
	shape(hat, { Position = at(0.5, 0.5), Size = at(0.2, 0.4), BackgroundColor3 = Color3.fromRGB(255, 200, 60) }, 0.5)
	for _, x in { 0.4, 0.6 } do
		shape(face, { Position = at(x, 0.42), Size = at(0.1, 0.12), BackgroundColor3 = OUTLINE }, 0.5)
	end
	shape(face, { Position = at(0.5, 0.68), Size = at(0.62, 0.14), BackgroundColor3 = Color3.fromRGB(60, 40, 30) }, 0.5)
end

builders.hourglass = function(root)
	local top = shape(root, { Position = at(0.5, 0.3), Size = at(0.56, 0.4), BackgroundColor3 = Color3.fromRGB(245, 225, 160) }, 0.3, 1.5)
	shape(root, { Position = at(0.5, 0.7), Size = at(0.56, 0.4), BackgroundColor3 = Color3.fromRGB(235, 190, 90) }, 0.3, 1.5)
	shape(root, { Position = at(0.5, 0.06), Size = at(0.8, 0.12), BackgroundColor3 = Color3.fromRGB(150, 94, 48) }, 0.4, 1.5)
	shape(root, { Position = at(0.5, 0.94), Size = at(0.8, 0.12), BackgroundColor3 = Color3.fromRGB(150, 94, 48) }, 0.4, 1.5)
	shape(top, { Position = at(0.5, 0.85), Size = at(0.1, 0.3), BackgroundColor3 = Color3.fromRGB(235, 190, 90) })
end

-- sticker = true : contour sombre épais autour de l'illustration (effet autocollant des boutons de menu).
function Icons.create(parent: Instance, name: string, size: number?, sticker: boolean?): Frame
	local px = size or 32
	local root = Kit.new("Frame", {
		Name = `Icon_{name}`,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(px, px),
		Parent = parent,
	}) :: Frame
	local imageId = IMAGE_IDS[name]
	if imageId and imageId ~= "" then
		local function layer(offset: Vector2, color: Color3?, z: number)
			local img = Kit.new("ImageLabel", {
				BackgroundTransparency = 1,
				Image = imageId,
				ImageColor3 = color or Color3.new(1, 1, 1),
				ScaleType = Enum.ScaleType.Fit,
				AnchorPoint = Vector2.new(0.5, 0.5),
				Position = UDim2.new(0.5, offset.X, 0.5, offset.Y),
				Size = UDim2.new(1, if sticker then -8 else 0, 1, if sticker then -8 else 0),
				ZIndex = z,
				Parent = root,
			})
			return img
		end
		if sticker then
			-- Ombre portée, puis contour : copies sombres décalées dans 8 directions.
			local dark = Color3.fromRGB(16, 22, 44)
			layer(Vector2.new(0, 4), Color3.new(0, 0, 0), 1).ImageTransparency = 0.6
			for i = 0, 7 do
				local a = i * math.pi / 4
				layer(Vector2.new(math.cos(a) * 3, math.sin(a) * 3), dark, 2)
			end
		end
		layer(Vector2.zero, nil, 3)
		return root
	end
	local build = builders[name] or builders.star
	build(root)
	return root
end

return Icons
