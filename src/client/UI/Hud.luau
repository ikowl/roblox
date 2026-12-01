--!strict
-- HUD : pièces et prises (en haut à gauche), niveau (planche en haut au centre), boutons de menu (colonne à gauche ; à droite sur téléphone),
-- messages, annonces, notifications et fenêtre de prise.
-- Les fenêtres (sac, boutique, ...) sont dans Menus.luau ; le tutoriel dans TutorialController.luau.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rarities = require(Shared.Data.Rarities)
local Mutations = require(Shared.Data.Mutations)
local FishingConfig = require(Shared.Data.FishingConfig)
local Lookup = require(Shared.Data.Lookup)
local Pricing = require(Shared.Util.Pricing)

local Kit = require(script.Parent.Kit)
local Thumb = require(script.Parent.Thumb)
local Icons = require(script.Parent.Icons)
local Fx = require(script.Parent.Fx)

local TOUCH_ONLY = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled

local Hud = {}

local c = Kit.colors

local gui: ScreenGui
local coinsLabel: TextLabel
local levelLabel: TextLabel
local classLabel: TextLabel
local xpText: TextLabel
local setXpBar: (number) -> ()
local statusLabel: TextLabel
local announceLabel: TextLabel
local toastHolder: Frame
local menuHolder: Frame
local catchFrame: Frame
local menuButtons: { [string]: TextButton } = {}
local badges: { [string]: TextLabel } = {}
local highlightStroke: UIStroke?

local statusToken = 0
local announceToken = 0
local catchToken = 0
local shownCoins = -1
local coinTween: Tween?
local coinValue: NumberValue
local coinIcon: Frame
local shownLevel = 0
local pill: Frame
local fishLabel: TextLabel
local COIN_SIZE = 36
local BUTTON_STROKE = Color3.fromRGB(16, 22, 44) -- contour sombre fin des boutons de menu (le blanc est autour des icônes)
local BUTTON_STROKE_SIZE = 2.5

local rareRevealToken = 0

local function mutationName(id: string?): string?
	if not id then
		return nil
	end
	for _, m in Mutations do
		if m.id == id then
			return m.name
		end
	end
	return id
end

-- Compteurs en haut à gauche (cadre bleu : pièces et prises en aquarium) et planche du niveau en haut au centre.
local function buildStats()
	pill = Kit.frame(gui, {
		Name = "Stats",
		Position = UDim2.fromOffset(12, 8),
		Size = UDim2.fromOffset(256, 104),
		BackgroundColor3 = c.bluePanel,
	})
	Kit.corner(pill, 18)
	Kit.gradient(pill, Color3.fromRGB(150, 190, 255), Color3.fromRGB(70, 110, 200))
	Kit.stroke(pill, Color3.fromRGB(8, 22, 60), 4, 0)
	local inner = Kit.frame(pill, { Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10), BackgroundTransparency = 1 })
	Kit.corner(inner, 14)
	Kit.stroke(inner, Color3.fromRGB(110, 160, 255), 1.5, 0.45)

	coinIcon = Icons.create(pill, "coin", COIN_SIZE)
	coinIcon.Position = UDim2.fromOffset(16, 12)
	coinsLabel = Kit.text(pill, {
		Name = "Coins",
		Position = UDim2.fromOffset(60, 10),
		Size = UDim2.fromOffset(186, 40),
		Text = "0",
		TextSize = 34,
		Font = Kit.fonts.title,
		TextColor3 = c.gold,
		TextWrapped = false,
		TextStrokeColor3 = Color3.fromRGB(70, 40, 0),
		TextStrokeTransparency = 0,
	})
	local fishIcon = Icons.create(pill, "fish", COIN_SIZE)
	fishIcon.Position = UDim2.fromOffset(16, 56)
	fishLabel = Kit.text(pill, {
		Name = "Fish",
		Position = UDim2.fromOffset(60, 54),
		Size = UDim2.fromOffset(186, 40),
		Text = "0",
		TextSize = 34,
		Font = Kit.fonts.title,
		TextColor3 = c.text,
		TextWrapped = false,
		TextStrokeColor3 = Color3.fromRGB(8, 22, 60),
		TextStrokeTransparency = 0,
	})

	-- Planche du niveau : poisson, titre, classe, barre d'expérience verte dessous.
	local sign = Kit.wood(gui, {
		Name = "LevelSign",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(340, 88),
	})
	local fish = Icons.create(sign, "fish", 62)
	fish.Position = UDim2.fromOffset(18, 12)
	fish.Rotation = -12
	levelLabel = Kit.text(sign, {
		Position = UDim2.fromOffset(92, 6),
		Size = UDim2.new(1, -110, 0, 44),
		Text = "Niveau 1",
		TextSize = 36,
		Font = Kit.fonts.title,
		TextWrapped = false,
		TextStrokeColor3 = Color3.fromRGB(50, 28, 12),
		TextStrokeTransparency = 0,
	})
	local tag = Kit.frame(sign, {
		Position = UDim2.fromOffset(92, 52),
		Size = UDim2.new(1, -110, 0, 26),
		BackgroundColor3 = Color3.fromRGB(70, 44, 24),
		BackgroundTransparency = 0.15,
	})
	Kit.corner(tag, 8)
	local hourglass = Icons.create(tag, "hourglass", 18)
	hourglass.Position = UDim2.fromOffset(6, 4)
	classLabel = Kit.text(tag, {
		Position = UDim2.fromOffset(30, 0),
		Size = UDim2.new(1, -36, 1, 0),
		Text = "",
		TextSize = 16,
		Font = Kit.fonts.bold,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
	})

	local track, set = Kit.bar(sign, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 1, 6), Size = UDim2.new(1, -4, 0, 18) }, c.green)
	setXpBar = set
	local fill = track:FindFirstChild("Fill") :: Frame
	Kit.gradient(fill, Color3.fromRGB(150, 245, 90), Color3.fromRGB(40, 150, 40))
	Kit.stroke(track, Color3.fromRGB(10, 40, 20), 2.5, 0)
	xpText = Kit.text(track, {
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 13,
		Font = Kit.fonts.bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
		ZIndex = 3,
		TextStrokeTransparency = 0.2,
	})
end

local function buildMessages()
	statusLabel = Kit.text(gui, {
		Name = "Status",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -170),
		Size = UDim2.new(0.8, 0, 0, 30),
		Text = "",
		TextSize = 22,
		Font = Kit.fonts.title,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.35,
	})
	announceLabel = Kit.text(gui, {
		Name = "Announce",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 90),
		Size = UDim2.new(0.7, 0, 0, 34),
		Text = "",
		TextSize = 26,
		Font = Kit.fonts.title,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextStrokeTransparency = 0.2,
	})
	toastHolder = Kit.frame(gui, {
		Name = "Toasts",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -215),
		Size = UDim2.fromOffset(360, 200),
		BackgroundTransparency = 1,
		ZIndex = 50, -- au-dessus des fenêtres (ZIndex 20 et plus)
	})
	local layout = Kit.list(toastHolder, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center)
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
end

local function buildCatch()
	catchFrame = Kit.frame(gui, {
		Name = "Catch",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 100),
		Size = UDim2.fromOffset(460, 176),
		BackgroundColor3 = c.night,
		BackgroundTransparency = 0,
		Visible = false,
		ZIndex = 5,
	})
	Kit.corner(catchFrame, 18)
	local stroke = Kit.stroke(catchFrame, c.foam, 4, 0)
	stroke.Name = "Stroke"
end

local function buildMenuHolder()
	menuHolder = Kit.frame(gui, {
		Name = "MenuButtons",
		AnchorPoint = if TOUCH_ONLY then Vector2.new(1, 0) else Vector2.new(0, 0),
		-- Sur téléphone, on décale la colonne vers la gauche : le bouton de saut de Roblox occupe le coin bas droit.
		Position = if TOUCH_ONLY then UDim2.new(1, -175, 0, 250) else UDim2.fromOffset(12, 130),
		Size = UDim2.fromOffset(190, 500),
		BackgroundTransparency = 1,
	})
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(80, 106),
		CellPadding = UDim2.fromOffset(22, 10),
		FillDirectionMaxCells = 2,
		HorizontalAlignment = if TOUCH_ONLY then Enum.HorizontalAlignment.Right else Enum.HorizontalAlignment.Left,
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = menuHolder,
	})
end

function Hud.create(): ScreenGui
	gui = Kit.new("ScreenGui", {
		Name = "AbyssesHud",
		ResetOnSpawn = false,
		IgnoreGuiInset = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = Players.LocalPlayer:WaitForChild("PlayerGui"),
	}) :: ScreenGui
	Kit.autoScale(gui)

	coinValue = Kit.new("NumberValue", { Value = 0, Parent = gui })
	coinValue.Changed:Connect(function(v)
		coinsLabel.Text = Kit.number(v)
	end)

	buildStats()
	buildMessages()
	buildCatch()
	buildMenuHolder()
	Fx.init(gui)
	return gui
end

-- Centre du compteur de pièces (pixels d'écran), cible des pluies de pièces.
function Hud.getCoinPosition(): Vector2
	return Fx.centerOf(coinIcon)
end

function Hud.getGui(): ScreenGui
	return gui
end

-- Ajoute un bouton de menu à droite de l'écran. `icon` est un nom d'Icons.luau.
function Hud.addMenuButton(id: string, icon: string, label: string, hotkey: string?, accent: Color3, onClick: () -> ()): TextButton
	local base = accent:Lerp(Color3.new(1, 1, 1), 0.1)
	-- Chaque bouton est dans une case de la grille : cases espacées, bouton un peu plus petit.
	local cell = Kit.frame(menuHolder, { Name = `{id}Cell`, BackgroundTransparency = 1, LayoutOrder = #menuHolder:GetChildren() })
	local b = Kit.button(cell, {
		Name = id,
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.fromScale(0.5, 0),
		Size = UDim2.fromOffset(80, 80),
		BackgroundColor3 = base,
		Text = "",
	}, onClick)
	local stroke = b:FindFirstChildOfClass("UIStroke") :: UIStroke
	-- Cadre : contour de la couleur contrastée du bouton (orange -> bleu, vert -> violet, rouge -> turquoise...).
	local hue, sat, val = accent:ToHSV()
	stroke.Color = Color3.fromHSV((hue + 0.5) % 1, math.clamp(sat, 0.55, 0.85), 0.8)
	stroke.Transparency = 0
	stroke.Thickness = BUTTON_STROKE_SIZE + 0.5
	b.TextScaled = false
	-- Liseré intérieur : version claire de la couleur du bouton.
	local lighter = Color3.fromHSV(hue, math.clamp(sat * 0.55, 0, 1), math.min(val + 0.12, 1))
	local rim = Kit.frame(b, { Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 1, -8), BackgroundTransparency = 1 })
	Kit.corner(rim, 8)
	Kit.stroke(rim, lighter, 2.5, 0.2)
	local ico = Icons.create(b, icon, 70, true)
	ico.Position = UDim2.new(0.5, -35, 0, 3)
	-- Au survol, l'icône se soulève et pivote.
	b.MouseEnter:Connect(function()
		TweenService:Create(ico, TweenInfo.new(0.15, Enum.EasingStyle.Back), { Position = UDim2.new(0.5, -35, 0, -1), Rotation = -6 }):Play()
	end)
	b.MouseLeave:Connect(function()
		TweenService:Create(ico, TweenInfo.new(0.15), { Position = UDim2.new(0.5, -35, 0, 3), Rotation = 0 }):Play()
	end)
	-- Libellé sous le bouton, sur une petite planche de bois.
	local plank = Kit.wood(b, {
		Name = "LabelPlank",
		Position = UDim2.fromOffset(-4, 84),
		Size = UDim2.new(1, 8, 0, 20),
	}, true)
	Kit.corner(plank, 6)
	local plankStroke = plank:FindFirstChildOfClass("UIStroke") :: UIStroke
	plankStroke.Thickness = 2.5
	for _, grain in plank:GetChildren() do
		if grain.Name == "Grain" then
			grain:Destroy()
		end
	end
	Kit.nail(plank, Vector2.new(0, 0.5), UDim2.new(0, 3, 0.5, 0), 4)
	Kit.nail(plank, Vector2.new(1, 0.5), UDim2.new(1, -3, 0.5, 0), 4)
	Kit.text(plank, {
		Size = UDim2.fromScale(1, 1),
		Text = label,
		TextSize = 14,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		Font = Kit.fonts.title,
		TextColor3 = c.text,
		TextWrapped = false,
		TextStrokeColor3 = Color3.fromRGB(50, 28, 12),
		TextStrokeTransparency = 0,
		ZIndex = 5,
	})
	if hotkey then
		local chip = Kit.frame(b, {
			Position = UDim2.new(0, 3, 0, 3),
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = c.night,
			BackgroundTransparency = 0.2,
		})
		Kit.corner(chip, 5)
		Kit.text(chip, {
			Size = UDim2.fromScale(1, 1),
			Text = hotkey,
			TextSize = 11,
			Font = Kit.fonts.bold,
			TextColor3 = c.sand,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = false,
		})
	end
	local badge = Kit.text(b, {
		Name = "Badge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 6, 0, -6),
		Size = UDim2.fromOffset(30, 20),
		BackgroundTransparency = 0,
		BackgroundColor3 = Color3.fromRGB(235, 80, 60),
		Text = "",
		TextSize = 13,
		Font = Kit.fonts.title,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		Visible = false,
		ZIndex = 4,
	})
	Kit.corner(badge, 10)
	Kit.stroke(badge, c.ink, 2.5, 0)
	menuButtons[id] = b
	badges[id] = badge
	return b
end

-- Petite pastille sur un bouton de menu (ex. sac plein). Texte vide ou nil : cachée.
function Hud.setBadge(id: string, text: string?, color: Color3?)
	local badge = badges[id]
	if not badge then
		return
	end
	badge.Visible = text ~= nil and text ~= ""
	badge.Text = text or ""
	badge.BackgroundColor3 = color or c.bad
end

-- Fait clignoter le contour d'un bouton de menu (tutoriel). nil : arrête.
function Hud.setHighlight(id: string?)
	if highlightStroke then
		highlightStroke.Color = BUTTON_STROKE
		highlightStroke.Transparency = 0
		highlightStroke.Thickness = BUTTON_STROKE_SIZE
		highlightStroke = nil
	end
	local b = id and menuButtons[id]
	if not b then
		return
	end
	local stroke = b:FindFirstChildOfClass("UIStroke") :: UIStroke
	highlightStroke = stroke
	stroke.Color = c.gold
	stroke.Thickness = 4
	stroke.Transparency = 0
	local token = stroke
	task.spawn(function()
		while highlightStroke == token and token.Parent do
			TweenService:Create(token, TweenInfo.new(0.5), { Transparency = 0.6 }):Play()
			task.wait(0.5)
			if highlightStroke ~= token then
				break
			end
			TweenService:Create(token, TweenInfo.new(0.5), { Transparency = 0 }):Play()
			task.wait(0.5)
		end
	end)
end

function Hud.getMenuButton(id: string): TextButton?
	return menuButtons[id]
end

function Hud.setStats(data: any)
	if not data then
		return
	end
	local coins: number = data.coins
	if shownCoins < 0 then
		coinValue.Value = coins
		coinsLabel.Text = Kit.number(coins)
	else
		if coinTween then
			coinTween:Cancel()
		end
		coinTween = TweenService:Create(coinValue, TweenInfo.new(0.7, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = coins })
		;(coinTween :: Tween):Play()
		if coins > shownCoins then
			local gained = coins - shownCoins
			Hud.floatText(`+{Kit.number(gained)}`, c.gold)
			-- Pluie de pièces du centre de l'écran vers le compteur.
			local screen = gui.AbsoluteSize
			Fx.coinBurst(gui.AbsolutePosition + Vector2.new(screen.X / 2, screen.Y * 0.62), Fx.centerOf(coinIcon), math.clamp(math.floor(gained / 15) + 3, 3, 12), function()
				TweenService:Create(coinIcon, TweenInfo.new(0.08), { Size = UDim2.fromOffset(COIN_SIZE + 6, COIN_SIZE + 6) }):Play()
				task.delay(0.08, function()
					TweenService:Create(coinIcon, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Size = UDim2.fromOffset(COIN_SIZE, COIN_SIZE) }):Play()
				end)
			end)
		end
	end
	shownCoins = coins

	if shownLevel > 0 and data.level > shownLevel then
		Hud.levelUp(data.level)
	end
	shownLevel = data.level

	levelLabel.Text = `Niveau {data.level}`
	fishLabel.Text = Kit.number(#data.inventory)
	local need = FishingConfig.xpToNextLevel(data.level)
	setXpBar(data.xp / need)
	xpText.Text = `{Kit.number(data.xp)} / {Kit.number(need)} XP`
	local class = Lookup.Classes[data.classId]
	classLabel.Text = if class then class.name else ""
end

-- Bandeau « NIVEAU N » avec rayons et confettis.
function Hud.levelUp(level: number)
	local banner = Kit.frame(gui, {
		Name = "LevelUp",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.32),
		Size = UDim2.fromOffset(360, 110),
		BackgroundTransparency = 1,
		ZIndex = 45,
	})
	Fx.rays(banner, c.gold, 420)
	local plate = Kit.panel(banner, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(320, 90), BackgroundColor3 = c.deep }, c.gold)
	Kit.corner(plate, 22)
	Kit.text(plate, { Position = UDim2.fromOffset(40, 8), Size = UDim2.new(1, -40, 0, 20), Text = "NIVEAU SUPÉRIEUR !", TextSize = 16, Font = Kit.fonts.bold, TextColor3 = c.teal, TextXAlignment = Enum.TextXAlignment.Center })
	Kit.text(plate, { Position = UDim2.fromOffset(40, 26), Size = UDim2.new(1, -40, 0, 56), Text = `Niveau {level}`, TextSize = 46, Font = Kit.fonts.title, TextColor3 = c.gold, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextStrokeColor3 = Color3.fromRGB(70, 40, 0), TextStrokeTransparency = 0.1 })
	local badge = Kit.frame(plate, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 14, 0.5, 0), Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1 })
	Icons.create(badge, "levelup", 64)
	badge.Rotation = -40
	local badgeScale = Kit.new("UIScale", { Scale = 0, Parent = badge }) :: UIScale
	TweenService:Create(badgeScale, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	TweenService:Create(badge, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = 0 }):Play()
	Kit.pop(plate)
	Kit.sound("success")
	Fx.confetti(banner.AbsolutePosition + banner.AbsoluteSize / 2, { c.gold, c.foam, c.coral, c.good }, 30)
	task.delay(3, function()
		TweenService:Create(plate, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
		banner:Destroy()
	end)
end

-- Texte qui monte et s'efface sous le compteur de pièces (gain, perte...).
function Hud.floatText(text: string, color: Color3)
	local label = Kit.text(gui, {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0.5, 160, 0, 78),
		Size = UDim2.fromOffset(140, 26),
		Text = text,
		TextSize = 22,
		Font = Kit.fonts.title,
		TextColor3 = color,
		TextWrapped = false,
		TextStrokeTransparency = 0.3,
		ZIndex = 8,
	})
	TweenService:Create(label, TweenInfo.new(1.1, Enum.EasingStyle.Quad), {
		Position = UDim2.new(0.5, 160, 0, 54),
		TextTransparency = 1,
		TextStrokeTransparency = 1,
	}):Play()
	task.delay(1.2, function()
		label:Destroy()
	end)
end

-- Compatibilité : le sac vit maintenant dans le menu « Sac » (voir Menus/InventoryMenu.luau).
function Hud.setInventory(_items: { any }) end

-- Message en bas de l'écran. Sans durée, il reste jusqu'au message suivant.
function Hud.setStatus(text: string, duration: number?)
	statusToken += 1
	local token = statusToken
	statusLabel.Text = text
	if duration then
		task.delay(duration, function()
			if statusToken == token then
				statusLabel.Text = ""
			end
		end)
	end
end

-- Notification illustrée qui s'empile au-dessus du message d'état.
-- kind : "good", "bad" ou nil. icon : nom d'une icône d'Icons.luau ; sans icône, on la déduit du texte et du ton
-- (pièces, niveau, succès, alerte, info).
function Hud.toast(text: string, kind: string?, icon: string?)
	local color = if kind == "good" then c.good elseif kind == "bad" then c.bad else c.foam
	local iconName = icon
	if not iconName then
		local lower = string.lower(text)
		if string.find(lower, "niveau", 1, true) then
			iconName = "levelup"
		elseif string.find(lower, "pièce", 1, true) or string.find(lower, "piece", 1, true) then
			iconName = "coin"
		elseif kind == "bad" then
			iconName = "warning"
		elseif kind == "good" then
			iconName = "check"
		else
			iconName = "info"
		end
	end
	local toast = Kit.new("CanvasGroup", {
		Size = UDim2.new(0, 0, 0, 46),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = c.night,
		BackgroundTransparency = 0.05,
		GroupTransparency = 1,
		LayoutOrder = math.floor(os.clock() * 1000),
		Parent = toastHolder,
	}) :: CanvasGroup
	Kit.corner(toast, 23)
	Kit.gradient(toast, Color3.new(1, 1, 1), Color3.fromRGB(150, 160, 190))
	Kit.stroke(toast, color, 3, 0.1)
	Kit.padding(toast, 0, 12)
	Kit.list(toast, Enum.FillDirection.Horizontal, 10).VerticalAlignment = Enum.VerticalAlignment.Center
	local iconHolder = Kit.frame(toast, { Size = UDim2.fromOffset(32, 32), BackgroundTransparency = 1 })
	Icons.create(iconHolder, iconName :: string, 32)
	local iconScale = Kit.new("UIScale", { Scale = 0, Parent = iconHolder }) :: UIScale
	Kit.text(toast, {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = text,
		TextSize = 17,
		Font = Kit.fonts.bold,
		TextWrapped = false,
		TextYAlignment = Enum.TextYAlignment.Center,
	})
	Kit.sound(if kind == "bad" then "error" else "success")
	local scale = Kit.new("UIScale", { Scale = 0.7, Parent = toast }) :: UIScale
	TweenService:Create(toast, TweenInfo.new(0.2), { GroupTransparency = 0 }):Play()
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	task.delay(0.12, function()
		TweenService:Create(iconScale, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	end)
	task.delay(3.5, function()
		TweenService:Create(toast, TweenInfo.new(0.35), { GroupTransparency = 1 }):Play()
		TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Quad), { Scale = 0.85 }):Play()
		task.wait(0.4)
		toast:Destroy()
	end)
end

function Hud.announce(text: string, color: Color3?)
	announceToken += 1
	local token = announceToken
	announceLabel.Text = text
	announceLabel.TextColor3 = color or c.text
	task.delay(6, function()
		if announceToken == token then
			announceLabel.Text = ""
		end
	end)
end

-- Révélation plein écran d'une prise très rare : « 1 chance sur N ».
function Hud.rareReveal(result: any)
	local item = result.item
	local catch = Lookup.Catches[item.catchId]
	if not catch then
		return
	end
	local rarity = Rarities[catch.rarity]
	local mutation = mutationName(item.mutation)
	local oneIn: number = result.oneIn
	local huge = oneIn >= FishingConfig.reveal.huge
	local accent = if huge then Color3.fromRGB(255, 90, 210) else rarity.color
	rareRevealToken += 1
	local token = rareRevealToken

	local overlay = Kit.new("TextButton", {
		Name = "RareReveal",
		AutoButtonColor = false,
		Text = "",
		BackgroundColor3 = Color3.fromRGB(4, 8, 20),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 50,
		Parent = gui,
	}) :: TextButton
	TweenService:Create(overlay, TweenInfo.new(0.4), { BackgroundTransparency = 0.25 }):Play()

	local stage = Kit.frame(overlay, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.46), Size = UDim2.fromOffset(520, 420), BackgroundTransparency = 1 })
	Fx.rays(stage, accent, if huge then 900 else 700).Position = UDim2.fromOffset(260, 150)

	local disc = Kit.frame(stage, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(260, 150), Size = UDim2.fromOffset(240, 240), BackgroundColor3 = accent })
	Kit.corner(disc, 120)
	Kit.gradient(disc, accent:Lerp(Color3.new(1, 1, 1), 0.55), accent:Lerp(c.night, 0.55))
	Kit.stroke(disc, Color3.new(1, 1, 1), 5, 0.1)
	local thumb = Thumb.create(stage, catch.id, true)
	thumb.AnchorPoint = Vector2.new(0.5, 0.5)
	thumb.Position = UDim2.fromOffset(260, 150)
	thumb.Size = UDim2.fromOffset(210, 210)
	thumb.BackgroundTransparency = 1
	for _, d in thumb:GetChildren() do
		if d:IsA("Frame") then
			d:Destroy()
		end
	end

	local ribbon = Kit.frame(stage, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromOffset(260, 282), Size = UDim2.fromOffset(240, 34), BackgroundColor3 = accent })
	Kit.corner(ribbon, 17)
	Kit.gradient(ribbon, Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 165))
	Kit.stroke(ribbon, Color3.fromRGB(8, 14, 28), 3, 0.1)
	Kit.text(ribbon, { Size = UDim2.fromScale(1, 1), Text = Kit.upper(if huge then "Prise secrète" else rarity.name), TextSize = 20, Font = Kit.fonts.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextStrokeTransparency = 0.2 })

	Kit.text(stage, { Position = UDim2.fromOffset(0, 322), Size = UDim2.new(1, 0, 0, 44), Text = if mutation then `{catch.name} ({mutation})` else catch.name, TextSize = 38, Font = Kit.fonts.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextStrokeColor3 = Color3.fromRGB(8, 14, 28), TextStrokeTransparency = 0 })
	local odds = Kit.text(stage, { Position = UDim2.fromOffset(0, 368), Size = UDim2.new(1, 0, 0, 52), Text = `1 chance sur {Kit.number(oneIn)}`, TextSize = if huge then 46 else 40, Font = Kit.fonts.title, TextColor3 = c.gold, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextStrokeColor3 = Color3.fromRGB(70, 40, 0), TextStrokeTransparency = 0 })
	local hint = Kit.text(overlay, { AnchorPoint = Vector2.new(0.5, 1), Position = UDim2.new(0.5, 0, 1, -16), Size = UDim2.fromOffset(300, 20), Text = "Clique pour continuer", TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.muted, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
	hint.TextTransparency = 0.3

	-- Entrée en scène : la vignette tombe, le « 1 sur N » claque.
	Kit.pop(stage)
	local oddsScale = Kit.new("UIScale", { Scale = 3, Parent = odds }) :: UIScale
	odds.TextTransparency = 1
	task.delay(0.6, function()
		TweenService:Create(odds, TweenInfo.new(0.3), { TextTransparency = 0 }):Play()
		TweenService:Create(oddsScale, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		Kit.sound("success")
		Fx.flash(accent, if huge then 0.7 else 0.5)
	end)
	local origin = gui.AbsolutePosition + gui.AbsoluteSize * Vector2.new(0.5, 0.4)
	local waves = if huge then 3 else 2
	for i = 1, waves do
		task.delay(0.5 + (i - 1) * 0.9, function()
			if rareRevealToken == token then
				Fx.confetti(origin, { accent, c.gold, Color3.new(1, 1, 1), c.coral }, 45)
			end
		end)
	end

	local function close()
		if overlay.Parent then
			TweenService:Create(overlay, TweenInfo.new(0.3), { BackgroundTransparency = 1 }):Play()
			task.delay(0.3, function()
				overlay:Destroy()
			end)
		end
	end
	overlay.Activated:Connect(close)
	task.delay(if huge then 9 else 6, function()
		if rareRevealToken == token then
			close()
		end
	end)
end

function Hud.showCatch(result: any)
	local item = result.item
	local catch = Lookup.Catches[item.catchId]
	if not catch then
		return
	end
	if (result.oneIn or 0) >= FishingConfig.reveal.big then
		Hud.rareReveal(result)
		return
	end
	local rarity = Rarities[catch.rarity]
	local mutation = mutationName(item.mutation)

	catchToken += 1
	local token = catchToken
	for _, child in catchFrame:GetChildren() do
		if not child:IsA("UICorner") and not child:IsA("UIStroke") then
			child:Destroy()
		end
	end
	local stroke = catchFrame:FindFirstChild("Stroke") :: UIStroke
	stroke.Color = rarity.color
	catchFrame.ClipsDescendants = false

	-- Fond teinté par la rareté.
	local bg = Kit.frame(catchFrame, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rarity.color:Lerp(c.night, 0.6), ClipsDescendants = true })
	Kit.corner(bg, 18)
	Kit.gradient(bg, Color3.new(1, 1, 1), Color3.fromRGB(120, 125, 150))
	if rarity.order >= 3 then
		Fx.rays(bg, rarity.color, 260).Position = UDim2.fromOffset(86, 85)
		Kit.shine(bg, Color3.new(1, 1, 1), 2.2)
	end

	-- Vignette sur un disque lumineux.
	local disc = Kit.frame(catchFrame, { Position = UDim2.fromOffset(12, 14), Size = UDim2.fromOffset(148, 148), BackgroundColor3 = rarity.color })
	Kit.corner(disc, 74)
	Kit.gradient(disc, rarity.color:Lerp(Color3.new(1, 1, 1), 0.5), rarity.color:Lerp(c.night, 0.5))
	Kit.stroke(disc, Color3.new(1, 1, 1), 3, 0.2)
	local thumb = Thumb.create(catchFrame, catch.id, true)
	thumb.BackgroundTransparency = 1
	thumb.Position = UDim2.fromOffset(22, 24)
	thumb.Size = UDim2.fromOffset(128, 128)
	for _, d in thumb:GetChildren() do
		if d:IsA("Frame") then
			d:Destroy()
		end
	end

	-- Ruban de rareté.
	local ribbon = Kit.frame(catchFrame, { Position = UDim2.fromOffset(176, 14), Size = UDim2.fromOffset(150, 24), BackgroundColor3 = rarity.color })
	Kit.corner(ribbon, 12)
	Kit.gradient(ribbon, Color3.new(1, 1, 1), Color3.fromRGB(150, 150, 165))
	Kit.stroke(ribbon, Color3.fromRGB(8, 14, 28), 2, 0.2)
	Kit.text(ribbon, { Size = UDim2.fromScale(1, 1), Text = Kit.upper(rarity.name), TextSize = 14, Font = Kit.fonts.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextStrokeTransparency = 0.2 })

	if (result.oneIn or 0) >= FishingConfig.reveal.badge then
		local chip = Kit.frame(catchFrame, { Position = UDim2.fromOffset(334, 14), Size = UDim2.fromOffset(112, 24), BackgroundColor3 = c.night })
		Kit.corner(chip, 12)
		Kit.stroke(chip, c.gold, 2, 0.1)
		Kit.text(chip, { Size = UDim2.fromScale(1, 1), Text = `1 / {Kit.number(result.oneIn)}`, TextSize = 14, Font = Kit.fonts.title, TextColor3 = c.gold, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
	end
	Kit.text(catchFrame, {
		Position = UDim2.fromOffset(176, 42),
		Size = UDim2.new(1, -190, 0, 42),
		Text = if mutation then `{catch.name} ({mutation})` else catch.name,
		TextSize = 30,
		Font = Kit.fonts.title,
		TextWrapped = false,
		TextStrokeColor3 = Color3.fromRGB(8, 14, 28),
		TextStrokeTransparency = 0.1,
	})
	local priceIcon = Icons.create(catchFrame, "coin", 22)
	priceIcon.Position = UDim2.fromOffset(176, 92)
	Kit.text(catchFrame, {
		Position = UDim2.fromOffset(204, 90),
		Size = UDim2.new(1, -218, 0, 26),
		Text = `{Kit.number(Pricing.catchValue(item))}   •   {item.weightKg} kg`,
		TextSize = 20,
		Font = Kit.fonts.title,
		TextColor3 = c.gold,
		TextWrapped = false,
		TextStrokeTransparency = 0.2,
	})
	Kit.text(catchFrame, {
		Position = UDim2.fromOffset(176, 122),
		Size = UDim2.new(1, -190, 0, 20),
		Text = `+{result.xp} XP`,
		TextSize = 16,
		Font = Kit.fonts.bold,
		TextColor3 = c.teal,
	})

	-- Tampon « NOUVEAU » ou « RECORD » qui tombe de biais.
	local stamp = if result.isNew then "NOUVEAU !" elseif result.isRecord then "RECORD !" else nil
	if stamp then
		local tag = Kit.frame(catchFrame, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.new(1, -62, 0, 148),
			Size = UDim2.fromOffset(110, 32),
			BackgroundColor3 = c.good,
			Rotation = -10,
			ZIndex = 6,
		})
		Kit.corner(tag, 10)
		Kit.gradient(tag, Color3.new(1, 1, 1), Color3.fromRGB(150, 190, 150))
		Kit.stroke(tag, Color3.new(1, 1, 1), 2, 0)
		Kit.text(tag, { Size = UDim2.fromScale(1, 1), Text = stamp, TextSize = 18, Font = Kit.fonts.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, TextStrokeTransparency = 0.2 })
		local sc = Kit.new("UIScale", { Scale = 2.2, Parent = tag }) :: UIScale
		task.delay(0.35, function()
			TweenService:Create(sc, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Scale = 1 }):Play()
		end)
	end

	catchFrame.Visible = true
	catchFrame.Position = UDim2.new(0.5, 0, 0, -200)
	TweenService:Create(catchFrame, TweenInfo.new(0.45, Enum.EasingStyle.Back), { Position = UDim2.new(0.5, 0, 0, 100) }):Play()
	Kit.sound(if rarity.order >= 4 then "success" else "open")

	-- Fête pour les raretés hautes.
	if rarity.order >= 4 then
		task.delay(0.35, function()
			if catchToken == token then
				Fx.confetti(catchFrame.AbsolutePosition + Vector2.new(86, 85), { rarity.color, c.gold, Color3.new(1, 1, 1) }, if rarity.order >= 5 then 40 else 22)
			end
		end)
	end
	if rarity.order >= 5 then
		Fx.flash(rarity.color, 0.45)
	end

	task.spawn(function()
		-- Contour qui pulse pour les raretés hautes.
		local pulses = if rarity.order >= 4 then 6 else 0
		for _ = 1, pulses do
			if catchToken ~= token then
				return
			end
			TweenService:Create(stroke, TweenInfo.new(0.3), { Thickness = 8 }):Play()
			task.wait(0.3)
			TweenService:Create(stroke, TweenInfo.new(0.3), { Thickness = 3 }):Play()
			task.wait(0.3)
		end
	end)
	task.delay(4.2, function()
		if catchToken == token then
			TweenService:Create(catchFrame, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.In), { Position = UDim2.new(0.5, 0, 0, -200) }):Play()
			task.wait(0.4)
			if catchToken == token then
				catchFrame.Visible = false
			end
		end
	end)
end

return Hud
