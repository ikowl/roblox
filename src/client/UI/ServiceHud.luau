--!strict
-- Interface du service du soir : barre du service en haut, bulles de commande au-dessus des
-- clients et bilan de fin de service. Style chaud (bois sombre et orange), arrondi.
--
--   ServiceHud.create(gui)
--   ServiceHud.showBar(duration) / ServiceHud.updateBar(timeLeft, served, earned, reputation) / ServiceHud.hideBar()
--   ServiceHud.makeBubble(head, customerName, recipeName) -> Bubble
--   ServiceHud.showSummary(summary)

local TweenService = game:GetService("TweenService")

local ServiceHud = {}

-- La barre du service est en bas de l'écran, au-dessus des messages : le haut est pris par le
-- HUD principal (pièces, niveau, annonces). Un seul endroit à changer si le Hud est réorganisé.
local BAR_POSITION = UDim2.new(0.5, 0, 1, -220)
local BAR_HIDDEN_POSITION = UDim2.new(0.5, 0, 1, 100)

local WOOD = Color3.fromRGB(38, 28, 22)
local ORANGE = Color3.fromRGB(255, 160, 70)
local CREAM = Color3.fromRGB(255, 240, 215)
local GREEN = Color3.fromRGB(110, 210, 120)
local RED = Color3.fromRGB(235, 90, 70)

export type Bubble = {
	setReady: (ready: boolean) -> (),
	update: (patienceLeft: number, hasDish: boolean) -> (),
	destroy: () -> (),
}

local gui: ScreenGui
local bar: Frame
local timerLabel: TextLabel
local statsLabel: TextLabel
local repLabel: TextLabel
local fill: Frame
local summary: Frame?
local barDuration = 1

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function stroke(parent: Instance, color: Color3, thickness: number): UIStroke
	local s = Instance.new("UIStroke")
	s.Color = color
	s.Thickness = thickness
	s.Parent = parent
	return s
end

local function label(parent: Instance, props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextColor3 = CREAM
	l.TextScaled = true
	for key, value in props do
		(l :: any)[key] = value
	end
	l.Parent = parent
	return l
end

local function panel(parent: Instance, props: { [string]: any }): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = WOOD
	f.BackgroundTransparency = 0.08
	f.BorderSizePixel = 0
	for key, value in props do
		(f :: any)[key] = value
	end
	f.Parent = parent
	corner(f, 12)
	stroke(f, ORANGE, 2)
	return f
end

function ServiceHud.create(parentGui: ScreenGui)
	gui = parentGui

	bar = panel(gui, {
		Name = "ServiceBar",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = BAR_POSITION,
		Size = UDim2.new(0, 400, 0, 70),
		Visible = false,
	})
	label(bar, { Name = "Title", Position = UDim2.new(0, 14, 0, 6), Size = UDim2.new(0.5, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = ORANGE, Text = "SERVICE DU SOIR" })
	timerLabel = label(bar, { Name = "Timer", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 6), Size = UDim2.new(0.3, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Right, Text = "2:00" })
	statsLabel = label(bar, { Name = "Stats", Position = UDim2.new(0, 14, 0, 30), Size = UDim2.new(0.62, 0, 0, 18), Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Text = "" })
	repLabel = label(bar, { Name = "Rep", AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -14, 0, 30), Size = UDim2.new(0.36, 0, 0, 18), Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = Color3.fromRGB(255, 215, 130), Text = "" })
	local track = Instance.new("Frame")
	track.Name = "Track"
	track.Position = UDim2.new(0, 14, 1, -14)
	track.Size = UDim2.new(1, -28, 0, 6)
	track.BackgroundColor3 = Color3.fromRGB(70, 55, 45)
	track.BorderSizePixel = 0
	track.Parent = bar
	corner(track, 3)
	fill = Instance.new("Frame")
	fill.Name = "Fill"
	fill.Size = UDim2.new(1, 0, 1, 0)
	fill.BackgroundColor3 = ORANGE
	fill.BorderSizePixel = 0
	fill.Parent = track
	corner(fill, 3)
end

function ServiceHud.showBar(duration: number)
	barDuration = duration
	bar.Visible = true
	bar.Position = BAR_HIDDEN_POSITION
	TweenService:Create(bar, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Position = BAR_POSITION }):Play()
end

function ServiceHud.updateBar(timeLeft: number, served: number, earned: number, repText: string)
	local t = math.max(0, math.ceil(timeLeft))
	timerLabel.Text = string.format("%d:%02d", t // 60, t % 60)
	timerLabel.TextColor3 = if t <= 15 then RED else CREAM
	statsLabel.Text = `Servis : {served}   Gains : {earned} pièces`
	repLabel.Text = repText
	fill.Size = UDim2.new(math.clamp(timeLeft / barDuration, 0, 1), 0, 1, 0)
end

function ServiceHud.hideBar()
	bar.Visible = false
end

-- Bulle de commande au-dessus de la tête d'un client.
function ServiceHud.makeBubble(head: BasePart, customerName: string, recipeName: string): Bubble
	local billboard = Instance.new("BillboardGui")
	billboard.Name = "OrderBubble"
	billboard.Adornee = head
	billboard.Size = UDim2.new(0, 190, 0, 62)
	billboard.StudsOffset = Vector3.new(0, 2.6, 0)
	billboard.AlwaysOnTop = true
	billboard.MaxDistance = 70
	billboard.Parent = head

	local frame = Instance.new("Frame")
	frame.Size = UDim2.fromScale(1, 1)
	frame.BackgroundColor3 = CREAM
	frame.BackgroundTransparency = 0.04
	frame.BorderSizePixel = 0
	frame.Parent = billboard
	corner(frame, 14)
	local outline = stroke(frame, ORANGE, 3)

	local recipeLabel = label(frame, { Position = UDim2.new(0, 10, 0, 6), Size = UDim2.new(1, -20, 0, 24), TextColor3 = WOOD, Text = recipeName })
	local who = label(frame, { Position = UDim2.new(0, 10, 0, 31), Size = UDim2.new(1, -20, 0, 14), Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(110, 85, 65), Text = `{customerName} arrive...` })
	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 10, 1, -13)
	track.Size = UDim2.new(1, -20, 0, 6)
	track.BackgroundColor3 = Color3.fromRGB(215, 200, 180)
	track.BorderSizePixel = 0
	track.Parent = frame
	corner(track, 3)
	local patience = Instance.new("Frame")
	patience.Size = UDim2.fromScale(1, 1)
	patience.BackgroundColor3 = GREEN
	patience.BorderSizePixel = 0
	patience.Parent = track
	corner(patience, 3)

	local seated = false
	local function setReady(ready: boolean)
		seated = ready
	end
	local function update(patienceLeft: number, hasDish: boolean)
		if not seated then
			return
		end
		patienceLeft = math.clamp(patienceLeft, 0, 1)
		patience.Size = UDim2.fromScale(patienceLeft, 1)
		patience.BackgroundColor3 = GREEN:Lerp(RED, 1 - patienceLeft)
		outline.Color = if hasDish then GREEN else ORANGE
		who.Text = if hasDish then `{customerName} : appuie sur E pour servir` else `{customerName} : tu n'en as pas de prêt`
		who.TextColor3 = if hasDish then Color3.fromRGB(50, 140, 70) else Color3.fromRGB(190, 90, 60)
		recipeLabel.TextColor3 = if patienceLeft < 0.25 then RED else WOOD
	end
	local function destroy()
		billboard:Destroy()
	end
	return { setReady = setReady, update = update, destroy = destroy }
end

function ServiceHud.showSummary(data: any)
	if summary then
		summary:Destroy()
	end
	local card = panel(gui, {
		Name = "ServiceSummary",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.45, 0),
		Size = UDim2.new(0, 380, 0, 300),
	})
	summary = card
	local scale = Instance.new("UIScale")
	scale.Scale = 0.6
	scale.Parent = card
	TweenService:Create(scale, TweenInfo.new(0.35, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 }):Play()

	label(card, { Position = UDim2.new(0, 16, 0, 12), Size = UDim2.new(1, -32, 0, 34), TextColor3 = ORANGE, Text = "Service terminé !" })
	local rows = {
		{ "Clients servis", tostring(data.served), CREAM },
		{ "Partis sans être servis", tostring(data.lost), if data.lost > 0 then RED else CREAM },
		{ "Recettes", `{data.revenue} pièces`, CREAM },
		{ "Pourboires", `{data.tips} pièces`, Color3.fromRGB(255, 215, 130) },
		{ "Réputation", `{if data.reputationGained >= 0 then "+" else ""}{data.reputationGained}`, if data.reputationGained >= 0 then GREEN else RED },
	}
	for i, row in rows do
		local y = 54 + (i - 1) * 28
		label(card, { Position = UDim2.new(0, 20, 0, y), Size = UDim2.new(0.6, 0, 0, 22), Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Text = row[1] })
		label(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -20, 0, y), Size = UDim2.new(0.36, 0, 0, 22), TextXAlignment = Enum.TextXAlignment.Right, TextColor3 = row[3], Text = row[2] })
	end

	-- Progression vers le niveau suivant de réputation.
	local levelText = `Niveau {data.level}`
	local frac = 1
	if data.levelTo then
		frac = (data.reputation - data.levelFrom) / (data.levelTo - data.levelFrom)
		levelText ..= `   {data.reputation} / {data.levelTo}`
	else
		levelText ..= "   (maximum)"
	end
	label(card, { Position = UDim2.new(0, 20, 0, 200), Size = UDim2.new(1, -40, 0, 20), TextXAlignment = Enum.TextXAlignment.Left, TextColor3 = Color3.fromRGB(255, 215, 130), Text = levelText })
	local track = Instance.new("Frame")
	track.Position = UDim2.new(0, 20, 0, 226)
	track.Size = UDim2.new(1, -40, 0, 10)
	track.BackgroundColor3 = Color3.fromRGB(70, 55, 45)
	track.BorderSizePixel = 0
	track.Parent = card
	corner(track, 5)
	local f = Instance.new("Frame")
	f.Size = UDim2.new(math.clamp(frac, 0, 1), 0, 1, 0)
	f.BackgroundColor3 = Color3.fromRGB(255, 200, 90)
	f.BorderSizePixel = 0
	f.Parent = track
	corner(f, 5)

	local button = Instance.new("TextButton")
	button.AnchorPoint = Vector2.new(0.5, 1)
	button.Position = UDim2.new(0.5, 0, 1, -14)
	button.Size = UDim2.new(0, 160, 0, 36)
	button.BackgroundColor3 = ORANGE
	button.Font = Enum.Font.GothamBold
	button.TextColor3 = WOOD
	button.TextScaled = true
	button.Text = "Continuer"
	button.Parent = card
	corner(button, 10)
	button.Activated:Connect(function()
		card:Destroy()
		if summary == card then
			summary = nil
		end
	end)
end

return ServiceHud
