--!strict
-- Illustration propre à chaque objet du jeu (canne, appât, crate, compagnon, bouchon, pièces, prise),
-- dessinée en code avec les couleurs de l'objet. Un vrai fichier image pourra la remplacer plus tard.
--
--   ItemIcon.create(parent, itemType, itemId, size?) -> GuiObject
--   itemType : "Rod" | "Bait" | "Crate" | "Companion" | "Cosmetic" | "Coins" | "Catch"
-- Pour une prise, le modèle 3D de l'espèce est utilisé (Thumb).

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Data = ReplicatedStorage:WaitForChild("Shared").Data
local Lookup = require(Data.Lookup)
local Rods = require(Data.Rods)
local Kit = require(script.Parent.Kit)
local Icons = require(script.Parent.Icons)
local Thumb = require(script.Parent.Thumb)

local ItemIcon = {}

local OUTLINE = Color3.fromRGB(14, 22, 38)

local function shape(parent: Instance, props: { [string]: any }, round: number?, outline: number?): Frame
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

local function lighten(c: Color3, amount: number): Color3
	return c:Lerp(Color3.new(1, 1, 1), amount)
end

local function darken(c: Color3, amount: number): Color3
	return c:Lerp(Color3.new(0, 0, 0), amount)
end

-- Cannes : une couleur par échelon (l'ordre de Data/Rods.luau).
local ROD_STYLES: { { body: Color3, reel: Color3 } } = {
	{ body = Color3.fromRGB(205, 140, 75), reel = Color3.fromRGB(200, 205, 215) },
	{ body = Color3.fromRGB(70, 210, 195), reel = Color3.fromRGB(255, 205, 80) },
	{ body = Color3.fromRGB(95, 105, 150), reel = Color3.fromRGB(255, 100, 90) },
}

local function drawRod(root: Frame, id: string)
	local index = 1
	for i, entry in Rods do
		if entry.id == id then
			index = i
		end
	end
	local style = ROD_STYLES[math.min(index, #ROD_STYLES)]
	local rod = shape(root, { Position = at(0.5, 0.5), Size = at(0.09, 1.02), Rotation = 40, BackgroundColor3 = style.body }, 0.5, 2)
	grad(rod, lighten(style.body, 0.35), darken(style.body, 0.3), 0)
	shape(root, { Position = at(0.33, 0.7), Size = at(0.28, 0.28), BackgroundColor3 = style.reel }, 0.5, 2)
	shape(root, { Position = at(0.33, 0.7), Size = at(0.1, 0.1), BackgroundColor3 = darken(style.reel, 0.5) }, 0.5)
	shape(root, { Position = at(0.84, 0.74), Size = at(0.02, 0.44), BackgroundColor3 = Color3.fromRGB(240, 240, 240) })
	local hook = shape(root, { Position = at(0.84, 0.94), Size = at(0.14, 0.14), BackgroundTransparency = 1 }, 0.5)
	Kit.new("UIStroke", { Color = Color3.fromRGB(235, 235, 245), Thickness = 2, Parent = hook })
	-- Les cannes haut de gamme brillent.
	if index >= 3 then
		shape(root, { Position = at(0.74, 0.22), Size = at(0.1, 0.1), Rotation = 45, BackgroundColor3 = Color3.fromRGB(255, 245, 190) }, 0.15)
	end
end

local function drawHook(root: Frame)
	local ring = shape(root, { Position = at(0.5, 0.58), Size = at(0.56, 0.56), BackgroundTransparency = 1 }, 0.5)
	Kit.new("UIStroke", { Color = Color3.fromRGB(225, 232, 245), Thickness = 4, Parent = ring })
	shape(root, { Position = at(0.5, 0.2), Size = at(0.09, 0.32), BackgroundColor3 = Color3.fromRGB(225, 232, 245) }, 0.5, 1)
	shape(root, { Position = at(0.5, 0.12), Size = at(0.2, 0.12), BackgroundColor3 = Color3.fromRGB(255, 120, 100) }, 0.5, 1)
end

-- Crates : une palette par crate (corps, bandes, pierre précieuse).
local CRATE_STYLES: { [string]: { body: Color3, band: Color3, gem: Color3 } } = {
	Wooden = { body = Color3.fromRGB(190, 125, 65), band = Color3.fromRGB(255, 205, 80), gem = Color3.fromRGB(255, 240, 190) },
	Captain = { body = Color3.fromRGB(45, 95, 160), band = Color3.fromRGB(255, 205, 80), gem = Color3.fromRGB(255, 245, 190) },
	Tide = { body = Color3.fromRGB(35, 170, 170), band = Color3.fromRGB(215, 250, 245), gem = Color3.fromRGB(255, 255, 255) },
	SirenChest = { body = Color3.fromRGB(235, 120, 170), band = Color3.fromRGB(255, 240, 200), gem = Color3.fromRGB(150, 255, 245) },
	KrakenWreck = { body = Color3.fromRGB(70, 60, 120), band = Color3.fromRGB(120, 235, 160), gem = Color3.fromRGB(200, 150, 255) },
	Abyssal = { body = Color3.fromRGB(95, 45, 160), band = Color3.fromRGB(0, 255, 220), gem = Color3.fromRGB(0, 255, 220) },
	Starlit = { body = Color3.fromRGB(30, 50, 120), band = Color3.fromRGB(255, 225, 120), gem = Color3.fromRGB(255, 120, 220) },
}

local function drawCrate(root: Frame, id: string)
	local style = CRATE_STYLES[id] or CRATE_STYLES.Wooden
	local box = shape(root, { Position = at(0.5, 0.58), Size = at(0.82, 0.64), BackgroundColor3 = style.body }, 0.1, 2)
	grad(box, lighten(style.body, 0.3), darken(style.body, 0.3))
	shape(box, { Position = at(0.18, 0.5), Size = at(0.1, 1), BackgroundColor3 = style.band })
	shape(box, { Position = at(0.82, 0.5), Size = at(0.1, 1), BackgroundColor3 = style.band })
	local lid = shape(root, { Position = at(0.5, 0.26), Size = at(0.9, 0.26), BackgroundColor3 = lighten(style.body, 0.1) }, 0.3, 2)
	grad(lid, lighten(style.body, 0.45), style.body)
	shape(lid, { Position = at(0.5, 0.5), Size = at(0.96, 0.2), BackgroundColor3 = style.band, BackgroundTransparency = 0.1 }, 0.5)
	local gem = shape(root, { Position = at(0.5, 0.58), Size = at(0.2, 0.2), Rotation = 45, BackgroundColor3 = style.gem }, 0.12, 2)
	grad(gem, Color3.new(1, 1, 1), style.gem)
end

-- Compagnons : une petite bête ronde de la couleur du compagnon, avec yeux et joues.
local function drawCompanion(root: Frame, id: string)
	local companion = Lookup.Companions[id]
	local color = if companion then companion.color else Color3.fromRGB(240, 240, 245)
	local body = shape(root, { Position = at(0.5, 0.56), Size = at(0.8, 0.74), BackgroundColor3 = color }, 0.5, 2)
	grad(body, lighten(color, 0.4), darken(color, 0.2))
	shape(root, { Position = at(0.28, 0.24), Size = at(0.2, 0.2), BackgroundColor3 = color }, 0.5, 2)
	shape(root, { Position = at(0.72, 0.24), Size = at(0.2, 0.2), BackgroundColor3 = color }, 0.5, 2)
	for _, x in { 0.36, 0.64 } do
		local eye = shape(root, { Position = at(x, 0.52), Size = at(0.16, 0.2), BackgroundColor3 = Color3.new(1, 1, 1) }, 0.5, 1)
		shape(eye, { Position = at(0.55, 0.55), Size = at(0.55, 0.55), BackgroundColor3 = OUTLINE }, 0.5)
	end
	shape(root, { Position = at(0.25, 0.68), Size = at(0.12, 0.08), BackgroundColor3 = Color3.fromRGB(255, 140, 140), BackgroundTransparency = 0.35 }, 0.5)
	shape(root, { Position = at(0.75, 0.68), Size = at(0.12, 0.08), BackgroundColor3 = Color3.fromRGB(255, 140, 140), BackgroundTransparency = 0.35 }, 0.5)
	shape(root, { Position = at(0.5, 0.7), Size = at(0.1, 0.07), BackgroundColor3 = OUTLINE }, 0.5)
end

-- Bouchons de ligne : flotteur à deux couleurs avec une antenne.
local function drawBobber(root: Frame, id: string)
	local cosmetic = Lookup.Cosmetics[id]
	local color = if cosmetic then cosmetic.color else Color3.fromRGB(255, 110, 95)
	shape(root, { Position = at(0.5, 0.12), Size = at(0.07, 0.24), BackgroundColor3 = Color3.fromRGB(235, 235, 245) }, 0.5, 1)
	local top = shape(root, { Position = at(0.5, 0.42), Size = at(0.62, 0.34), BackgroundColor3 = color }, 0.5, 2)
	grad(top, lighten(color, 0.4), color)
	local bottom = shape(root, { Position = at(0.5, 0.68), Size = at(0.62, 0.34), BackgroundColor3 = Color3.fromRGB(250, 250, 255) }, 0.5, 2)
	grad(bottom, Color3.new(1, 1, 1), Color3.fromRGB(200, 205, 220))
	shape(root, { Position = at(0.5, 0.55), Size = at(0.62, 0.07), BackgroundColor3 = OUTLINE })
	if cosmetic and cosmetic.neon then
		Kit.new("UIStroke", { Color = color, Thickness = 3, Transparency = 0.2, Parent = top })
	end
end

local function drawBaitGeneric(root: Frame)
	drawHook(root)
end

-- Crée l'illustration dans `parent`. Renvoie le conteneur carré de `size` pixels.
function ItemIcon.create(parent: Instance, itemType: string, itemId: string, size: number?): GuiObject
	local px = size or 48
	if itemType == "Catch" then
		local thumb = Thumb.create(parent, itemId, true)
		thumb.Size = UDim2.fromOffset(px, px)
		return thumb
	end
	if itemType == "Coins" then
		return Icons.create(parent, "coin", px)
	end
	if itemType == "Bait" and (itemId == "Worm" or itemId == "Shrimp") then
		return Icons.create(parent, if itemId == "Worm" then "worm" else "shrimp", px)
	end
	local root = Kit.new("Frame", {
		Name = `Item_{itemType}_{itemId}`,
		BackgroundTransparency = 1,
		Size = UDim2.fromOffset(px, px),
		Parent = parent,
	}) :: Frame
	if itemType == "Rod" then
		drawRod(root, itemId)
	elseif itemType == "Crate" then
		drawCrate(root, itemId)
	elseif itemType == "Companion" then
		drawCompanion(root, itemId)
	elseif itemType == "Cosmetic" then
		drawBobber(root, itemId)
	elseif itemType == "Bait" then
		drawBaitGeneric(root)
	else
		Icons.create(root, "star", px)
	end
	return root
end

return ItemIcon
