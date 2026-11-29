--!strict
-- HUD provisoire : pièces, niveau, aquarium, messages, fenêtre de prise et liste de l'aquarium.
-- Construit en code pour le prototype ; sera remplacé par les maquettes Figma.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rarities = require(Shared.Data.Rarities)
local Mutations = require(Shared.Data.Mutations)
local FishingConfig = require(Shared.Data.FishingConfig)
local Lookup = require(Shared.Data.Lookup)
local Pricing = require(Shared.Util.Pricing)
local Aquarium = require(Shared.Util.Aquarium)

local Hud = {}

local gui: ScreenGui
local statsLabel: TextLabel
local statusLabel: TextLabel
local announceLabel: TextLabel
local catchFrame: Frame
local bagButton: TextButton
local bagFrame: ScrollingFrame
local statusToken = 0
local announceToken = 0
local catchToken = 0

local function corner(parent: Instance, radius: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = parent
end

local function label(parent: Instance, props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.GothamBold
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextStrokeTransparency = 0.6
	l.TextScaled = true
	for key, value in props do
		(l :: any)[key] = value
	end
	l.Parent = parent
	return l
end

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

function Hud.create(): ScreenGui
	gui = Instance.new("ScreenGui")
	gui.Name = "AbyssesHud"
	gui.ResetOnSpawn = false
	gui.IgnoreGuiInset = false
	gui.Parent = Players.LocalPlayer:WaitForChild("PlayerGui")

	statsLabel = label(gui, {
		Name = "Stats",
		AnchorPoint = Vector2.new(0, 0),
		Position = UDim2.new(0, 12, 0, 12),
		Size = UDim2.new(0, 480, 0, 28),
		TextXAlignment = Enum.TextXAlignment.Left,
		Text = "",
	})

	statusLabel = label(gui, {
		Name = "Status",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, 0, 1, -170),
		Size = UDim2.new(0.8, 0, 0, 30),
		Text = "",
	})

	announceLabel = label(gui, {
		Name = "Announce",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 56),
		Size = UDim2.new(0.8, 0, 0, 32),
		Text = "",
	})

	-- Fenêtre « prise ».
	catchFrame = Instance.new("Frame")
	catchFrame.Name = "Catch"
	catchFrame.AnchorPoint = Vector2.new(0.5, 0.5)
	catchFrame.Position = UDim2.new(0.5, 0, 0.35, 0)
	catchFrame.Size = UDim2.new(0, 320, 0, 130)
	catchFrame.BackgroundColor3 = Color3.fromRGB(20, 30, 45)
	catchFrame.BackgroundTransparency = 0.15
	catchFrame.Visible = false
	catchFrame.Parent = gui
	corner(catchFrame, 12)
	local stroke = Instance.new("UIStroke")
	stroke.Thickness = 3
	stroke.Parent = catchFrame
	label(catchFrame, { Name = "Title", Position = UDim2.new(0, 10, 0, 8), Size = UDim2.new(1, -20, 0, 34) })
	label(catchFrame, { Name = "Rarity", Position = UDim2.new(0, 10, 0, 44), Size = UDim2.new(1, -20, 0, 24), Font = Enum.Font.Gotham })
	label(catchFrame, { Name = "Details", Position = UDim2.new(0, 10, 0, 72), Size = UDim2.new(1, -20, 0, 22), Font = Enum.Font.Gotham })
	label(catchFrame, { Name = "Extra", Position = UDim2.new(0, 10, 0, 98), Size = UDim2.new(1, -20, 0, 20), Font = Enum.Font.Gotham, TextColor3 = Color3.fromRGB(255, 220, 120) })

	-- Bouton et liste du sac.
	bagButton = Instance.new("TextButton")
	bagButton.Name = "BagButton"
	bagButton.AnchorPoint = Vector2.new(1, 0)
	bagButton.Position = UDim2.new(1, -12, 0, 12)
	bagButton.Size = UDim2.new(0, 180, 0, 40)
	bagButton.BackgroundColor3 = Color3.fromRGB(40, 90, 140)
	bagButton.Font = Enum.Font.GothamBold
	bagButton.TextColor3 = Color3.new(1, 1, 1)
	bagButton.TextScaled = true
	bagButton.Text = "Aquarium"
	bagButton.Parent = gui
	corner(bagButton)

	bagFrame = Instance.new("ScrollingFrame")
	bagFrame.Name = "Bag"
	bagFrame.AnchorPoint = Vector2.new(1, 0)
	bagFrame.Position = UDim2.new(1, -12, 0, 60)
	bagFrame.Size = UDim2.new(0, 300, 0.6, 0)
	bagFrame.BackgroundColor3 = Color3.fromRGB(20, 30, 45)
	bagFrame.BackgroundTransparency = 0.15
	bagFrame.ScrollBarThickness = 6
	bagFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
	bagFrame.CanvasSize = UDim2.new()
	bagFrame.Visible = false
	bagFrame.Parent = gui
	corner(bagFrame, 10)
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 4)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = bagFrame
	local padding = Instance.new("UIPadding")
	padding.PaddingTop = UDim.new(0, 6)
	padding.PaddingLeft = UDim.new(0, 6)
	padding.PaddingRight = UDim.new(0, 10)
	padding.Parent = bagFrame

	bagButton.Activated:Connect(function()
		bagFrame.Visible = not bagFrame.Visible
	end)

	return gui
end

function Hud.setStats(data: any)
	if not data then
		return
	end
	statsLabel.Text = `{data.coins} pièces   Niv. {data.level} ({data.xp}/{FishingConfig.xpToNextLevel(data.level)} XP)`
	bagButton.Text = `Aquarium {#data.inventory}/{Aquarium.capacity(data.aquariumLevel)}`
	if #data.dishes > 0 then
		statsLabel.Text ..= `   Sushis prêts : {#data.dishes}`
	end
end

function Hud.setInventory(items: { any })
	for _, child in bagFrame:GetChildren() do
		if child:IsA("TextLabel") then
			child:Destroy()
		end
	end
	if #items == 0 then
		label(bagFrame, { Size = UDim2.new(1, 0, 0, 24), Font = Enum.Font.Gotham, Text = "Aquarium vide" })
		return
	end
	-- Plus récentes en haut.
	for i = #items, 1, -1 do
		local item = items[i]
		local catch = Lookup.Catches[item.catchId]
		local rarity = catch and Rarities[catch.rarity]
		local mutation = mutationName(item.mutation)
		local name = if catch then catch.name else item.catchId
		if mutation then
			name = `{name} ({mutation})`
		end
		label(bagFrame, {
			Size = UDim2.new(1, 0, 0, 24),
			LayoutOrder = #items - i,
			Font = Enum.Font.Gotham,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextColor3 = if rarity then rarity.color else Color3.new(1, 1, 1),
			Text = `{name}  {item.weightKg} kg  {Pricing.catchValue(item)} p`,
		})
	end
end

-- Affiche un message en bas de l'écran. Sans durée, il reste jusqu'au message suivant.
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

function Hud.announce(text: string, color: Color3?)
	announceToken += 1
	local token = announceToken
	announceLabel.Text = text
	announceLabel.TextColor3 = color or Color3.new(1, 1, 1)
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
	local title = catchFrame:FindFirstChild("Title") :: TextLabel
	local rarityLabel = catchFrame:FindFirstChild("Rarity") :: TextLabel
	local details = catchFrame:FindFirstChild("Details") :: TextLabel
	local extra = catchFrame:FindFirstChild("Extra") :: TextLabel
	local stroke = catchFrame:FindFirstChildWhichIsA("UIStroke") :: UIStroke

	title.Text = if mutation then `{catch.name} ({mutation})` else catch.name
	rarityLabel.Text = rarity.name
	rarityLabel.TextColor3 = rarity.color
	stroke.Color = rarity.color
	details.Text = `{item.weightKg} kg   {Pricing.catchValue(item)} pièces   +{result.xp} XP`
	local notes = {}
	if result.isNew then
		table.insert(notes, "Nouvelle prise dans le codex !")
	end
	if result.isRecord and not result.isNew then
		table.insert(notes, "Nouveau record de poids !")
	end
	extra.Text = table.concat(notes, "  ")

	catchFrame.Visible = true
	catchFrame.Size = UDim2.new(0, 260, 0, 100)
	TweenService:Create(catchFrame, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.new(0, 320, 0, 130) }):Play()
	task.delay(3.5, function()
		if catchToken == token then
			catchFrame.Visible = false
		end
	end)
end

return Hud
