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
	night = Color3.fromRGB(14, 24, 40), -- fond des fenêtres
	deep = Color3.fromRGB(22, 38, 62), -- cartes
	sea = Color3.fromRGB(34, 62, 98), -- cartes survolées, pistes de barres
	foam = Color3.fromRGB(80, 190, 255), -- accent bleu
	gold = Color3.fromRGB(255, 196, 64), -- pièces, accent principal
	sand = Color3.fromRGB(255, 236, 200),
	text = Color3.fromRGB(255, 255, 255),
	muted = Color3.fromRGB(160, 185, 210),
	good = Color3.fromRGB(90, 210, 120),
	bad = Color3.fromRGB(235, 90, 90),
	locked = Color3.fromRGB(70, 80, 95),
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

-- Bouton avec ombre, effet de survol et son de clic.
function Kit.button(parent: Instance, props: { [string]: any }?, onClick: (() -> ())?): TextButton
	local b = Kit.new("TextButton", {
		AutoButtonColor = false,
		BackgroundColor3 = Kit.colors.foam,
		Font = Kit.fonts.title,
		TextColor3 = Kit.colors.text,
		TextSize = 18,
		Size = UDim2.new(0, 120, 0, 36),
		Parent = parent,
	}) :: TextButton
	if props then
		for key, value in props do
			(b :: any)[key] = value
		end
	end
	Kit.corner(b, 8)
	Kit.stroke(b, Color3.new(0, 0, 0), 2, 0.55)
	Kit.new("UITextSizeConstraint", { MaxTextSize = b.TextSize, Parent = b })
	b.TextScaled = true
	local scale = Kit.new("UIScale", { Parent = b }) :: UIScale
	b.MouseEnter:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1.05 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(scale, TweenInfo.new(0.12), { Scale = 1 }):Play()
	end)
	b.Activated:Connect(function()
		Kit.sound("click")
		scale.Scale = 0.92
		TweenService:Create(scale, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		if onClick then
			onClick()
		end
	end)
	return b
end

-- Active ou grise un bouton.
function Kit.setEnabled(b: TextButton, enabled: boolean, color: Color3?)
	b.Active = enabled
	b.AutoButtonColor = false
	b.BackgroundColor3 = if enabled then (color or Kit.colors.foam) else Kit.colors.locked
	b.TextTransparency = if enabled then 0 else 0.35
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

return Kit
