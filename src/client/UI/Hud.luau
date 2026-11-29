--!strict
-- HUD : pièces et niveau (en haut au centre, pour ne pas gêner le chat), boutons de menu (à droite, le chat reste libre),
-- messages, annonces, notifications et fenêtre de prise.
-- Les fenêtres (sac, boutique, ...) sont dans Menus.luau ; le tutoriel dans TutorialController.luau.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rarities = require(Shared.Data.Rarities)
local Mutations = require(Shared.Data.Mutations)
local FishingConfig = require(Shared.Data.FishingConfig)
local Lookup = require(Shared.Data.Lookup)
local Pricing = require(Shared.Util.Pricing)

local Kit = require(script.Parent.Kit)
local Thumb = require(script.Parent.Thumb)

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

local function buildStats()
	local pill = Kit.frame(gui, {
		Name = "Stats",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 8),
		Size = UDim2.fromOffset(380, 62),
		BackgroundColor3 = c.night,
		BackgroundTransparency = 0.12,
	})
	Kit.corner(pill, 16)
	Kit.stroke(pill, c.foam, 2, 0.5)

	local badge = Kit.frame(pill, {
		Name = "LevelBadge",
		Position = UDim2.fromOffset(8, 7),
		Size = UDim2.fromOffset(48, 48),
		BackgroundColor3 = c.foam,
	})
	Kit.corner(badge, 24)
	Kit.stroke(badge, c.sand, 2, 0.2)
	Kit.text(badge, {
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.new(1, 0, 0, 12),
		Text = "NIV",
		TextSize = 10,
		Font = Kit.fonts.bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = c.night,
	})
	levelLabel = Kit.text(badge, {
		Position = UDim2.fromOffset(0, 13),
		Size = UDim2.new(1, 0, 0, 30),
		Text = "1",
		TextSize = 26,
		Font = Kit.fonts.title,
		TextXAlignment = Enum.TextXAlignment.Center,
	})

	local coin = Kit.frame(pill, {
		Position = UDim2.fromOffset(68, 8),
		Size = UDim2.fromOffset(24, 24),
		BackgroundColor3 = c.gold,
	})
	Kit.corner(coin, 12)
	Kit.stroke(coin, Color3.fromRGB(200, 140, 20), 2, 0)
	Kit.text(coin, { Size = UDim2.fromScale(1, 1), Text = "$", TextXAlignment = Enum.TextXAlignment.Center, Font = Kit.fonts.title, TextSize = 16, TextColor3 = Color3.fromRGB(150, 100, 10) })

	coinsLabel = Kit.text(pill, {
		Name = "Coins",
		Position = UDim2.fromOffset(98, 6),
		Size = UDim2.fromOffset(150, 28),
		Text = "0",
		TextSize = 26,
		Font = Kit.fonts.title,
		TextColor3 = c.gold,
		TextWrapped = false,
	})
	classLabel = Kit.text(pill, {
		Position = UDim2.new(1, -128, 0, 10),
		Size = UDim2.fromOffset(118, 20),
		Text = "",
		TextSize = 14,
		Font = Kit.fonts.bold,
		TextColor3 = c.muted,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextWrapped = false,
	})

	local track, set = Kit.bar(pill, { Position = UDim2.fromOffset(68, 40), Size = UDim2.new(1, -78, 0, 10) }, c.foam)
	setXpBar = set
	xpText = Kit.text(track, {
		Size = UDim2.fromScale(1, 1),
		Text = "",
		TextSize = 9,
		Font = Kit.fonts.bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		ZIndex = 3,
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
		Position = UDim2.new(0.5, 0, 0, 80),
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
	})
	local layout = Kit.list(toastHolder, Enum.FillDirection.Vertical, 6, Enum.HorizontalAlignment.Center)
	layout.VerticalAlignment = Enum.VerticalAlignment.Bottom
end

local function buildCatch()
	catchFrame = Kit.frame(gui, {
		Name = "Catch",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 120),
		Size = UDim2.fromOffset(380, 150),
		BackgroundColor3 = c.night,
		BackgroundTransparency = 0.05,
		Visible = false,
		ZIndex = 5,
	})
	Kit.corner(catchFrame, 16)
	local stroke = Kit.stroke(catchFrame, c.foam, 4, 0)
	stroke.Name = "Stroke"
end

local function buildMenuHolder()
	menuHolder = Kit.frame(gui, {
		Name = "MenuButtons",
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -10, 0.5, 60),
		Size = UDim2.fromOffset(74, 320),
		BackgroundTransparency = 1,
	})
	Kit.list(menuHolder, Enum.FillDirection.Vertical, 8)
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
	return gui
end

function Hud.getGui(): ScreenGui
	return gui
end

-- Ajoute un bouton de menu à gauche de l'écran. `onClick` est appelé au clic.
function Hud.addMenuButton(id: string, icon: string, label: string, hotkey: string?, accent: Color3, onClick: () -> ()): TextButton
	local b = Kit.button(menuHolder, {
		Name = id,
		Size = UDim2.fromOffset(70, 58),
		BackgroundColor3 = c.night,
		BackgroundTransparency = 0.1,
		Text = "",
		LayoutOrder = #menuHolder:GetChildren(),
	}, onClick)
	local stroke = b:FindFirstChildOfClass("UIStroke") :: UIStroke
	stroke.Color = accent
	stroke.Transparency = 0.3
	b.TextScaled = false
	Kit.text(b, {
		Position = UDim2.fromOffset(0, 3),
		Size = UDim2.new(1, 0, 0, 30),
		Text = icon,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Kit.fonts.bold,
		TextWrapped = false,
	})
	Kit.text(b, {
		Position = UDim2.fromOffset(0, 35),
		Size = UDim2.new(1, 0, 0, 16),
		Text = label,
		TextSize = 12,
		TextXAlignment = Enum.TextXAlignment.Center,
		Font = Kit.fonts.bold,
		TextColor3 = accent,
		TextWrapped = false,
	})
	if hotkey then
		Kit.text(b, {
			Position = UDim2.new(1, -16, 0, 2),
			Size = UDim2.fromOffset(14, 12),
			Text = hotkey,
			TextSize = 10,
			Font = Kit.fonts.bold,
			TextColor3 = c.muted,
			TextXAlignment = Enum.TextXAlignment.Center,
		})
	end
	local badge = Kit.text(b, {
		Name = "Badge",
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 4, 0, -4),
		Size = UDim2.fromOffset(26, 18),
		BackgroundTransparency = 0,
		BackgroundColor3 = c.bad,
		Text = "",
		TextSize = 11,
		Font = Kit.fonts.bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		Visible = false,
		ZIndex = 4,
	})
	Kit.corner(badge, 9)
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
		highlightStroke.Color = Color3.new(0, 0, 0)
		highlightStroke.Transparency = 0.55
		highlightStroke.Thickness = 2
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
		coinTween = TweenService:Create(coinValue, TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Value = coins })
		;(coinTween :: Tween):Play()
		if coins > shownCoins then
			Hud.floatText(`+{Kit.number(coins - shownCoins)}`, c.gold)
		end
	end
	shownCoins = coins

	levelLabel.Text = tostring(data.level)
	local need = FishingConfig.xpToNextLevel(data.level)
	setXpBar(data.xp / need)
	xpText.Text = `{Kit.number(data.xp)} / {Kit.number(need)} XP`
	local class = Lookup.Classes[data.classId]
	classLabel.Text = if class then class.name else ""
end

-- Texte qui monte et s'efface sous le compteur de pièces (gain, perte...).
function Hud.floatText(text: string, color: Color3)
	local label = Kit.text(gui, {
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0.5, 40, 0, 62),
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
		Position = UDim2.new(0.5, 40, 0, 40),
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

-- Petite notification qui s'empile au-dessus du message d'état. kind : "good", "bad" ou nil.
function Hud.toast(text: string, kind: string?)
	local color = if kind == "good" then c.good elseif kind == "bad" then c.bad else c.foam
	local toast = Kit.frame(toastHolder, {
		Size = UDim2.new(0, 0, 0, 34),
		AutomaticSize = Enum.AutomaticSize.X,
		BackgroundColor3 = c.night,
		BackgroundTransparency = 0.1,
		LayoutOrder = math.floor(os.clock() * 1000),
	})
	Kit.corner(toast, 17)
	Kit.stroke(toast, color, 2, 0.2)
	Kit.padding(toast, 0, 16)
	Kit.text(toast, {
		Size = UDim2.new(0, 0, 1, 0),
		AutomaticSize = Enum.AutomaticSize.X,
		Text = text,
		TextSize = 17,
		Font = Kit.fonts.bold,
		TextWrapped = false,
	})
	Kit.sound(if kind == "bad" then "error" else "success")
	Kit.pop(toast)
	task.delay(3.5, function()
		TweenService:Create(toast, TweenInfo.new(0.4), { BackgroundTransparency = 1 }):Play()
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

function Hud.showCatch(result: any)
	local item = result.item
	local catch = Lookup.Catches[item.catchId]
	if not catch then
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

	local glow = Kit.frame(catchFrame, { Size = UDim2.fromScale(1, 1), BackgroundColor3 = rarity.color, BackgroundTransparency = 0.8 })
	Kit.corner(glow, 16)
	Kit.gradient(glow, rarity.color, c.night)

	local thumb = Thumb.create(catchFrame, catch.id, true)
	thumb.Position = UDim2.fromOffset(14, 14)
	thumb.Size = UDim2.fromOffset(120, 122)

	Kit.text(catchFrame, {
		Position = UDim2.fromOffset(148, 12),
		Size = UDim2.new(1, -160, 0, 18),
		Text = string.upper(rarity.name),
		TextSize = 14,
		Font = Kit.fonts.bold,
		TextColor3 = rarity.color,
	})
	Kit.text(catchFrame, {
		Position = UDim2.fromOffset(148, 30),
		Size = UDim2.new(1, -160, 0, 34),
		Text = if mutation then `{catch.name} ({mutation})` else catch.name,
		TextSize = 26,
		Font = Kit.fonts.title,
		TextWrapped = false,
	})
	Kit.text(catchFrame, {
		Position = UDim2.fromOffset(148, 68),
		Size = UDim2.new(1, -160, 0, 20),
		Text = `{item.weightKg} kg  •  {Kit.number(Pricing.catchValue(item))} pièces`,
		TextSize = 16,
		Font = Kit.fonts.bold,
		TextColor3 = c.gold,
		TextWrapped = false,
	})
	Kit.text(catchFrame, {
		Position = UDim2.fromOffset(148, 90),
		Size = UDim2.new(1, -160, 0, 18),
		Text = `+{result.xp} XP`,
		TextSize = 14,
		Font = Kit.fonts.bold,
		TextColor3 = c.foam,
	})
	local note = if result.isNew then "NOUVEAU dans le codex !" elseif result.isRecord then "Nouveau record de poids !" else ""
	Kit.text(catchFrame, {
		Position = UDim2.fromOffset(148, 112),
		Size = UDim2.new(1, -160, 0, 22),
		Text = note,
		TextSize = 15,
		Font = Kit.fonts.title,
		TextColor3 = c.good,
		TextWrapped = false,
	})

	catchFrame.Visible = true
	catchFrame.Position = UDim2.new(0.5, 0, 0, 60)
	TweenService:Create(catchFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back), { Position = UDim2.new(0.5, 0, 0, 120) }):Play()
	Kit.sound(if rarity.order >= 4 then "success" else "open")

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
	task.delay(4, function()
		if catchToken == token then
			catchFrame.Visible = false
		end
	end)
end

return Hud
