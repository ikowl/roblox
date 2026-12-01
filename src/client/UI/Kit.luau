--!strict
-- Boîte à outils de l'interface : couleurs, polices, sons de clic et petits constructeurs
-- (textes, boutons, barres, cadres). Toutes les fenêtres et le tutoriel l'utilisent pour garder
-- un style commun. Les tailles sont pensées pour un écran 1280 x 720 ; Kit.autoScale adapte au reste.

local SoundService = game:GetService("SoundService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Rarities = require(ReplicatedStorage:WaitForChild("Shared").Data.Rarities)

local Kit = {}

Kit.colors = {
	lagoon = Color3.fromRGB(31, 147, 168), -- haut du verre marin des fenêtres
	ink = Color3.fromRGB(6, 28, 51), -- contours
	night = Color3.fromRGB(9, 43, 77), -- fond des fenêtres (bas du verre marin)
	deep = Color3.fromRGB(15, 79, 116), -- cartes
	sea = Color3.fromRGB(31, 147, 168), -- cartes survolées, onglets
	teal = Color3.fromRGB(40, 200, 190), -- accent secondaire
	coral = Color3.fromRGB(255, 110, 95), -- accent chaud
	foam = Color3.fromRGB(80, 190, 255), -- accent bleu
	gold = Color3.fromRGB(255, 196, 64), -- pièces, accent principal
	sand = Color3.fromRGB(255, 236, 200),
	text = Color3.fromRGB(255, 255, 255),
	muted = Color3.fromRGB(169, 219, 230),
	good = Color3.fromRGB(90, 210, 120),
	bad = Color3.fromRGB(235, 90, 90),
	locked = Color3.fromRGB(70, 80, 95),
	-- Style « planches de bois » (maquette d'Arthur).
	wood = Color3.fromRGB(150, 94, 48), -- planche
	woodLight = Color3.fromRGB(190, 128, 68),
	woodDark = Color3.fromRGB(88, 52, 26), -- contour des planches
	steel = Color3.fromRGB(150, 158, 170), -- clous et ferrures
	bluePanel = Color3.fromRGB(22, 70, 140), -- cadre bleu des compteurs
	water = Color3.fromRGB(28, 120, 200), -- fond bleu des fenêtres
	green = Color3.fromRGB(86, 200, 56), -- boutons verts
}

Kit.fonts = {
	title = Enum.Font.FredokaOne,
	bold = Enum.Font.GothamBold,
	body = Enum.Font.GothamMedium,
}

-- Sons fournis avec Roblox (toujours disponibles).
local SOUNDS = {
	click = { id = "rbxasset://sounds/clickfast.wav", volume = 0.5 },
	open = { id = "rbxasset://sounds/swoosh.wav", volume = 0.25 },
	success = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.45 },
	error = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.35, speed = 0.55 },
}

local soundCache: { [string]: Sound } = {}

function Kit.sound(name: string)
	local def = (SOUNDS :: any)[name]
	if not def then
		return
	end
	local sound = soundCache[name]
	if not sound then
		local s = Instance.new("Sound")
		s.Name = `Ui_{name}`
		s.SoundId = def.id
		s.Volume = def.volume
		s.PlaybackSpeed = def.speed or 1
		s.Parent = SoundService
		soundCache[name] = s
		sound = s
	end
	SoundService:PlayLocalSound(sound)
end

-- Crée une instance avec ses propriétés ; `children` sont parentés dessous.
function Kit.new(className: string, props: { [string]: any }?, children: { Instance }?): any
	local inst = Instance.new(className) :: any
	if props then
		for key, value in props do
			if key ~= "Parent" then
				inst[key] = value
			end
		end
	end
	if children then
		for _, child in children do
			child.Parent = inst
		end
	end
	if props and props.Parent then
		inst.Parent = props.Parent
	end
	return inst
end

function Kit.corner(parent: Instance, radius: number?): UICorner
	return Kit.new("UICorner", { CornerRadius = UDim.new(0, radius or 10), Parent = parent })
end

function Kit.stroke(parent: Instance, color: Color3?, thickness: number?, transparency: number?): UIStroke
	return Kit.new("UIStroke", {
		Color = color or Color3.new(0, 0, 0),
		Thickness = thickness or 2,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
		Parent = parent,
	})
end

function Kit.padding(parent: Instance, all: number, horizontal: number?): UIPadding
	local h = horizontal or all
	return Kit.new("UIPadding", {
		PaddingTop = UDim.new(0, all),
		PaddingBottom = UDim.new(0, all),
		PaddingLeft = UDim.new(0, h),
		PaddingRight = UDim.new(0, h),
		Parent = parent,
	})
end

function Kit.list(parent: Instance, direction: Enum.FillDirection?, gap: number?, align: Enum.HorizontalAlignment?): UIListLayout
	return Kit.new("UIListLayout", {
		FillDirection = direction or Enum.FillDirection.Vertical,
		Padding = UDim.new(0, gap or 6),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = align or Enum.HorizontalAlignment.Left,
		Parent = parent,
	})
end

function Kit.gradient(parent: Instance, top: Color3, bottom: Color3): UIGradient
	return Kit.new("UIGradient", {
		Color = ColorSequence.new(top, bottom),
		Rotation = 90,
		Parent = parent,
	})
end

function Kit.frame(parent: Instance, props: { [string]: any }?): Frame
	local f = Kit.new("Frame", { BackgroundColor3 = Kit.colors.deep, BorderSizePixel = 0, Parent = parent })
	if props then
		for key, value in props do
			(f :: any)[key] = value
		end
	end
	return f
end

function Kit.text(parent: Instance, props: { [string]: any }?): TextLabel
	local l = Kit.new("TextLabel", {
		BackgroundTransparency = 1,
		Font = Kit.fonts.body,
		TextColor3 = Kit.colors.text,
		TextSize = 16,
		TextWrapped = true,
		TextXAlignment = Enum.TextXAlignment.Left,
		Size = UDim2.new(1, 0, 0, 20),
		Parent = parent,
	})
	if props then
		for key, value in props do
			(l :: any)[key] = value
		end
	end
	return l
end

-- Bouton « jouet » : dégradé, reflet, contour sombre, rebond au survol et au clic, son de clic.
function Kit.button(parent: Instance, props: { [string]: any }?, onClick: (() -> ())?): TextButton
	local b = Kit.new("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Kit.colors.foam,
		Font = Kit.fonts.title,
		TextColor3 = Kit.colors.text,
		TextSize = 18,
		TextStrokeColor3 = Color3.fromRGB(10, 18, 34),
		TextStrokeTransparency = 0.45,
		Size = UDim2.new(0, 120, 0, 36),
		Parent = parent,
	}) :: TextButton
	if props then
		for key, value in props do
			(b :: any)[key] = value
		end
	end
	Kit.corner(b, 10)
	Kit.stroke(b, Color3.fromRGB(8, 14, 28), 2.5, 0.25)
	-- Texte sombre (boutons dorés) : pas de contour de texte, il le rendrait flou. Texte clair : contour léger.
	local function updateTextStroke()
		local color = b.TextColor3
		local dark = (color.R * 0.3 + color.G * 0.59 + color.B * 0.11) < 0.45
		b.TextStrokeTransparency = if dark then 1 else 0.45
	end
	updateTextStroke()
	b:GetPropertyChangedSignal("TextColor3"):Connect(updateTextStroke)
	Kit.new("UITextSizeConstraint", { MaxTextSize = b.TextSize, Parent = b })
	b.TextScaled = true
	-- Dégradé clair en haut, plus sombre en bas : la couleur du bouton reste celle choisie.
	Kit.new("UIGradient", {
		Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(190, 190, 205)),
		Rotation = 90,
		Parent = b,
	})
	local gloss = Kit.frame(b, {
		Name = "Gloss",
		Position = UDim2.fromOffset(4, 3),
		Size = UDim2.new(1, -8, 0.4, 0),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.82,
	})
	Kit.corner(gloss, 8)
	local scale = Kit.new("UIScale", { Parent = b }) :: UIScale
	b.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.14, Enum.EasingStyle.Back), { Scale = 1.07 }):Play()
		TweenService:Create(gloss, TweenInfo.new(0.14), { BackgroundTransparency = 0.6 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.14), { Scale = 1 }):Play()
		TweenService:Create(gloss, TweenInfo.new(0.14), { BackgroundTransparency = 0.82 }):Play()
	end)
	b.Activated:Connect(function()
		-- Onde claire qui part du centre du bouton.
		local ripple = Kit.frame(b, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(10, 10),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.5,
			ZIndex = b.ZIndex + 1,
		})
		Kit.corner(ripple, 99)
		TweenService:Create(ripple, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { Size = UDim2.fromOffset(b.AbsoluteSize.Y, b.AbsoluteSize.Y), BackgroundTransparency = 1 }):Play()
		task.delay(0.4, function()
			ripple:Destroy()
		end)
		Kit.sound("click")
		scale.Scale = 0.9
		TweenService:Create(scale, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		if onClick then
			onClick()
		end
	end)
	return b
end

-- Panneau : fond dégradé, coins arrondis, contour fin.
function Kit.panel(parent: Instance, props: { [string]: any }?, accent: Color3?): Frame
	local f = Kit.frame(parent, props)
	Kit.corner(f, 14)
	Kit.gradient(f, Color3.fromRGB(255, 255, 255), Color3.fromRGB(170, 175, 195))
	Kit.stroke(f, accent or Kit.colors.foam, 2, 0.55)
	return f
end

-- Carte qui grossit légèrement quand on la survole.
function Kit.hover(target: GuiObject, amount: number?)
	local scale = target:FindFirstChildOfClass("UIScale") or Kit.new("UIScale", { Parent = target })
	local big = amount or 1.04
	target.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = big }):Play()
	end)
	target.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
end

-- Bande de lumière qui traverse une carte de temps en temps (raretés hautes).
function Kit.shine(card: GuiObject, color: Color3?, interval: number?)
	card.ClipsDescendants = true
	local bar = Kit.frame(card, {
		Name = "Shine",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(-0.4, 0, 0.5, 0),
		Size = UDim2.new(0.22, 0, 2, 0),
		Rotation = 18,
		BackgroundColor3 = color or Color3.new(1, 1, 1),
		BackgroundTransparency = 0.72,
		ZIndex = 6,
	})
	Kit.new("UIGradient", {
		Transparency = NumberSequence.new({
			NumberSequenceKeypoint.new(0, 1),
			NumberSequenceKeypoint.new(0.5, 0),
			NumberSequenceKeypoint.new(1, 1),
		}),
		Parent = bar,
	})
	local wait = interval or 3
	task.spawn(function()
		task.wait(math.random() * wait)
		while card.Parent do
			bar.Position = UDim2.new(-0.4, 0, 0.5, 0)
			TweenService:Create(bar, TweenInfo.new(0.9, Enum.EasingStyle.Quad), { Position = UDim2.new(1.4, 0, 0.5, 0) }):Play()
			task.wait(wait)
		end
	end)
end

-- Fait apparaître des éléments un par un (rebond), pour les grilles et les listes.
function Kit.appear(items: { GuiObject })
	for i, item in items do
		local scale = item:FindFirstChildOfClass("UIScale") or Kit.new("UIScale", { Parent = item })
		scale.Scale = 0.6
		task.delay(math.min((i - 1) * 0.025, 0.4), function()
			if item.Parent then
				TweenService:Create(scale, TweenInfo.new(0.28, Enum.EasingStyle.Back), { Scale = 1 }):Play()
			end
		end)
	end
end

-- Active ou grise un bouton.
function Kit.setEnabled(b: TextButton, enabled: boolean, color: Color3?)
	b.Active = enabled
	b.AutoButtonColor = false
	b.BackgroundColor3 = if enabled then (color or Kit.colors.foam) else Kit.colors.locked
	-- Grisé : texte clair et lisible sur fond gris (pas de texte sombre).
	b.TextColor3 = if enabled then Kit.colors.text else Color3.fromRGB(215, 222, 235)
	b.TextTransparency = 0
end

-- Barre de progression. Renvoie la barre et une fonction set(fraction).
function Kit.bar(parent: Instance, props: { [string]: any }?, color: Color3?): (Frame, (number) -> ())
	local track = Kit.frame(parent, { BackgroundColor3 = Kit.colors.night, Size = UDim2.new(1, 0, 0, 10) })
	if props then
		for key, value in props do
			(track :: any)[key] = value
		end
	end
	Kit.corner(track, 6)
	local fill = Kit.frame(track, { Name = "Fill", BackgroundColor3 = color or Kit.colors.gold, Size = UDim2.new(0, 0, 1, 0) })
	Kit.corner(fill, 6)
	local function set(fraction: number)
		local f = math.clamp(fraction, 0, 1)
		TweenService:Create(fill, TweenInfo.new(0.3, Enum.EasingStyle.Quad), { Size = UDim2.new(f, 0, 1, 0) }):Play()
	end
	return track, set
end

-- Majuscules qui gèrent les accents français (string.upper les laisse en minuscules : « SECRèTE »).
local ACCENTS = {
	["à"] = "À", ["â"] = "Â", ["ä"] = "Ä", ["é"] = "É", ["è"] = "È", ["ê"] = "Ê", ["ë"] = "Ë",
	["î"] = "Î", ["ï"] = "Ï", ["ô"] = "Ô", ["ö"] = "Ö", ["ù"] = "Ù", ["û"] = "Û", ["ü"] = "Ü", ["ç"] = "Ç", ["œ"] = "Œ",
}
function Kit.upper(text: string): string
	local out = string.gsub(string.upper(text), "[\195-\197][\128-\191]", function(ch)
		return ACCENTS[ch]
	end)
	return out
end

-- 12345 -> "12 345".
function Kit.number(n: number): string
	local s = tostring(math.floor(n))
	local sign = ""
	if string.sub(s, 1, 1) == "-" then
		sign = "-"
		s = string.sub(s, 2)
	end
	local out = string.reverse((string.gsub(string.reverse(s), "(%d%d%d)", "%1 ")))
	if string.sub(out, 1, 1) == " " then
		out = string.sub(out, 2)
	end
	return sign .. out
end

-- 0.153 -> "15,3 %".
function Kit.percent(fraction: number): string
	local p = fraction * 100
	local s = if p >= 10 then string.format("%.0f", p) elseif p >= 1 then string.format("%.1f", p) else string.format("%.2f", p)
	return (string.gsub(s, "%.", ",")) .. " %"
end

-- 1.25 -> "+25 %", 0.8 -> "-20 %".
function Kit.bonus(multiplier: number): string
	local p = math.floor((multiplier - 1) * 100 + 0.5)
	return (if p >= 0 then "+" else "") .. p .. " %"
end

function Kit.rarityColor(rarityId: string): Color3
	local r = Rarities[rarityId]
	return if r then r.color else Kit.colors.text
end

-- Ajoute un UIScale à la ScreenGui : 1 sur un écran 1280 x 720, plus petit sur téléphone.
function Kit.autoScale(gui: ScreenGui): UIScale
	local scale = Kit.new("UIScale", { Parent = gui }) :: UIScale
	local function update()
		local camera = Workspace.CurrentCamera
		if not camera then
			return
		end
		local size = camera.ViewportSize
		scale.Scale = math.clamp(math.min(size.X / 1280, size.Y / 720), 0.55, 1.25)
	end
	update()
	local camera = Workspace.CurrentCamera
	if camera then
		camera:GetPropertyChangedSignal("ViewportSize"):Connect(update)
	end
	return scale
end

-- Fait « rebondir » un élément (apparition d'un panneau, gain de pièces...).
function Kit.pop(target: GuiObject)
	local scale = target:FindFirstChildOfClass("UIScale") or Kit.new("UIScale", { Parent = target })
	scale.Scale = 0.85
	TweenService:Create(scale, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Scale = 1 }):Play()
end

-- Clou de planche : disque gris avec reflet.
function Kit.nail(parent: Instance, anchor: Vector2, position: UDim2, size: number?): Frame
	local s = size or 9
	local n = Kit.frame(parent, {
		Name = "Nail",
		AnchorPoint = anchor,
		Position = position,
		Size = UDim2.fromOffset(s, s),
		BackgroundColor3 = Kit.colors.steel,
		ZIndex = parent:IsA("GuiObject") and (parent :: GuiObject).ZIndex + 2 or 2,
	})
	Kit.corner(n, 99)
	Kit.stroke(n, Color3.fromRGB(40, 32, 28), 1.5, 0.1)
	local shine = Kit.frame(n, {
		Position = UDim2.fromScale(0.2, 0.18),
		Size = UDim2.fromScale(0.35, 0.3),
		BackgroundColor3 = Color3.new(1, 1, 1),
		BackgroundTransparency = 0.25,
		ZIndex = n.ZIndex + 1,
	})
	Kit.corner(shine, 99)
	return n
end

-- Planche de bois : dégradé chaud, veines, contour brun foncé, clous aux quatre coins.
function Kit.wood(parent: Instance, props: { [string]: any }?, noNails: boolean?): Frame
	local f = Kit.frame(parent, props)
	f.BackgroundColor3 = Kit.colors.wood
	Kit.corner(f, 12)
	Kit.new("UIGradient", {
		Color = ColorSequence.new(Color3.fromRGB(255, 220, 170), Color3.fromRGB(190, 140, 100)),
		Rotation = 90,
		Parent = f,
	})
	Kit.stroke(f, Kit.colors.woodDark, 4, 0)
	for _, y in { 0.28, 0.52, 0.76 } do
		Kit.frame(f, {
			Name = "Grain",
			Position = UDim2.new(0.04, 0, y, 0),
			Size = UDim2.new(0.92, 0, 0, 2),
			BackgroundColor3 = Kit.colors.woodDark,
			BackgroundTransparency = 0.82,
			ZIndex = f.ZIndex,
		})
	end
	if not noNails then
		Kit.nail(f, Vector2.new(0, 0.5), UDim2.new(0, 8, 0.5, 0))
		Kit.nail(f, Vector2.new(1, 0.5), UDim2.new(1, -8, 0.5, 0))
	end
	return f
end

-- Ferrure d'acier verticale qui dépasse d'une planche (haut et bas).
function Kit.bracket(parent: Instance, x: UDim2, height: number): Frame
	local b = Kit.frame(parent, {
		Name = "Bracket",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(x.X.Scale, x.X.Offset, 0, 0),
		Size = UDim2.fromOffset(18, height),
		BackgroundColor3 = Kit.colors.steel,
		ZIndex = 40,
	})
	Kit.corner(b, 4)
	Kit.gradient(b, Color3.fromRGB(225, 230, 238), Color3.fromRGB(110, 118, 132))
	Kit.stroke(b, Color3.fromRGB(46, 50, 60), 2, 0)
	Kit.nail(b, Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, -8), 7)
	Kit.nail(b, Vector2.new(0.5, 0.5), UDim2.new(0.5, 0, 0.5, 8), 7)
	return b
end

-- Bouton vert « jouet » des maquettes (Vendre, Quêtes, Récupérer...).
function Kit.greenButton(parent: Instance, props: { [string]: any }?, onClick: (() -> ())?): TextButton
	local b = Kit.button(parent, props, onClick)
	b.BackgroundColor3 = Kit.colors.green
	b.TextColor3 = Color3.new(1, 1, 1)
	return b
end

return Kit
