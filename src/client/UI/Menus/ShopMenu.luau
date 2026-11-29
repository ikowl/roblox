--!strict
-- Boutique de Hector : cannes (achat, équipement) et appâts (lots).
-- Le serveur vérifie tout (ShopService) ; ici on affiche et on demande.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rods = require(Shared.Data.Rods)
local Baits = require(Shared.Data.Baits)
local ShopConfig = require(Shared.Data.ShopConfig)
local Remotes = require(Shared.Net.Remotes)

local Hud = require(script.Parent.Parent.Hud)
local DataController = require(script.Parent.Parent.Parent.Controllers.DataController)
local Kit = require(script.Parent.Parent.Kit)
local Icons = require(script.Parent.Parent.Icons)

local c = Kit.colors

local ShopMenu = {}

local tabButtons: { [string]: TextButton } = {}
local pages: { [string]: ScrollingFrame } = {}
local currentTab = "Rods"
local lastData: any
local coinsLabel: TextLabel
local busy = false

local function request(kind: string, id: string, amount: number?)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, success, message = pcall(function()
			return Remotes.func("ShopBuy"):InvokeServer(kind, id, amount)
		end)
		busy = false
		if ok then
			Hud.toast(message, if success then "good" else "bad")
		else
			Hud.toast("Boutique indisponible, réessaie.", "bad")
		end
	end)
end

local function equip(rodId: string)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, success, message = pcall(function()
			return Remotes.func("EquipRod"):InvokeServer(rodId)
		end)
		busy = false
		if ok then
			Hud.toast(message, if success then "good" else "bad")
		end
	end)
end

local function statRow(parent: Instance, y: number, label: string, value: number, color: Color3)
	Kit.text(parent, { Position = UDim2.fromOffset(0, y), Size = UDim2.fromOffset(70, 14), Text = label, TextSize = 12, Font = Kit.fonts.bold, TextColor3 = c.muted, TextWrapped = false })
	local track, set = Kit.bar(parent, { Position = UDim2.fromOffset(72, y + 3), Size = UDim2.new(1, -72, 0, 8) }, color)
	track.BackgroundColor3 = c.night
	set(math.clamp((value - 0.8) / 0.6, 0.05, 1)) -- 0,8 à 1,4 sur la barre
end

local function clear(page: ScrollingFrame)
	for _, child in page:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

local function renderRods(data: any)
	local page = pages.Rods
	clear(page)
	for i, rod in Rods do
		local owned = data.ownedRods[rod.id] == true
		local equipped = data.equippedRodId == rod.id
		local card = Kit.frame(page, { Size = UDim2.new(1, -8, 0, 96), LayoutOrder = i })
		Kit.corner(card, 14)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		Kit.stroke(card, if equipped then c.good else c.sea, 3, 0.15)

		local icon = Kit.frame(card, { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(76, 76), BackgroundColor3 = c.night })
		Kit.corner(icon, 10)
		Icons.create(icon, "rod", 58).Position = UDim2.fromOffset(9, 9)

		Kit.text(card, { Position = UDim2.fromOffset(100, 8), Size = UDim2.new(1, -330, 0, 24), Text = rod.name, TextSize = 21, Font = Kit.fonts.title, TextWrapped = false })
		local stats = Kit.frame(card, { Position = UDim2.fromOffset(100, 38), Size = UDim2.new(1, -330, 0, 50), BackgroundTransparency = 1 })
		statRow(stats, 0, "Chance", rod.luck, c.gold)
		statRow(stats, 17, "Vitesse", rod.lureSpeed, c.foam)
		statRow(stats, 34, "Contrôle", rod.control, c.good)

		local action: TextButton
		if equipped then
			action = Kit.button(card, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(190, 44), Text = "Équipée" })
			Kit.setEnabled(action, false, c.good)
			action.BackgroundColor3 = c.good
			action.TextTransparency = 0
		elseif owned then
			action = Kit.button(card, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(190, 44), Text = "Équiper", BackgroundColor3 = c.foam }, function()
				equip(rod.id)
			end)
		else
			local canBuy = data.coins >= rod.price
			action = Kit.button(card, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(190, 44), Text = `{Kit.number(rod.price)} pièces`, BackgroundColor3 = c.gold, TextColor3 = Color3.fromRGB(60, 40, 0) }, function()
				request("Rod", rod.id, nil)
			end)
			if not canBuy then
				Kit.setEnabled(action, false)
			end
		end
	end
end

local function renderBaits(data: any)
	local page = pages.Baits
	clear(page)
	for i, bait in Baits do
		local owned = data.baits[bait.id] or 0
		local card = Kit.frame(page, { Size = UDim2.new(1, -8, 0, 84), LayoutOrder = i })
		Kit.corner(card, 14)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		Kit.stroke(card, c.sea, 3, 0.15)
		local icon = Kit.frame(card, { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = c.night })
		Kit.corner(icon, 10)
		Icons.create(icon, if bait.id == "Worm" then "worm" else "shrimp", 48).Position = UDim2.fromOffset(8, 8)

		Kit.text(card, { Position = UDim2.fromOffset(88, 8), Size = UDim2.new(1, -420, 0, 24), Text = bait.name, TextSize = 21, Font = Kit.fonts.title, TextWrapped = false })
		Kit.text(card, {
			Position = UDim2.fromOffset(88, 34),
			Size = UDim2.new(1, -420, 0, 36),
			Text = `Chance {Kit.bonus(bait.luck)}  •  Touche {Kit.bonus(bait.lureSpeed)}\nTu en as : {owned}`,
			TextSize = 14,
			TextColor3 = c.muted,
		})
		local x = -12
		for j = #ShopConfig.baitPacks, 1, -1 do
			local amount = ShopConfig.baitPacks[j]
			local price = bait.price * amount
			local b = Kit.button(card, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, x, 0.5, 0),
				Size = UDim2.fromOffset(150, 52),
				Text = `x{amount}  •  {Kit.number(price)} p`,
				BackgroundColor3 = c.gold,
				TextColor3 = Color3.fromRGB(60, 40, 0),
			}, function()
				request("Bait", bait.id, amount)
			end)
			if data.coins < price then
				Kit.setEnabled(b, false)
			end
			x -= 160
		end
	end
end

local function render(data: any)
	lastData = data
	coinsLabel.Text = `Tes pièces : {Kit.number(data.coins)}`
	for id, page in pages do
		page.Visible = id == currentTab
	end
	for id, b in tabButtons do
		b.BackgroundColor3 = if id == currentTab then c.foam else c.sea
	end
	renderRods(data)
	renderBaits(data)
end

local function build(body: Frame)
	local tabs = Kit.frame(body, { Size = UDim2.new(0, 330, 0, 36), BackgroundTransparency = 1 })
	Kit.list(tabs, Enum.FillDirection.Horizontal, 8)
	for i, tab in { { "Rods", "Cannes" }, { "Baits", "Appâts" } } do
		local b = Kit.button(tabs, { Size = UDim2.fromOffset(120, 34), Text = tab[2], LayoutOrder = i }, function()
			currentTab = tab[1]
			if lastData then
				render(lastData)
			end
		end)
		tabButtons[tab[1]] = b
	end
	coinsLabel = Kit.text(body, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 4),
		Size = UDim2.fromOffset(300, 28),
		TextSize = 20,
		Font = Kit.fonts.title,
		TextColor3 = c.gold,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextWrapped = false,
	})
	for _, id in { "Rods", "Baits" } do
		local page = Kit.new("ScrollingFrame", {
			Name = id,
			Position = UDim2.fromOffset(0, 46),
			Size = UDim2.new(1, 0, 1, -46),
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ScrollBarThickness = 6,
			AutomaticCanvasSize = Enum.AutomaticSize.Y,
			CanvasSize = UDim2.new(),
			Parent = body,
		}) :: ScrollingFrame
		Kit.list(page, Enum.FillDirection.Vertical, 8)
		pages[id] = page
	end
end

ShopMenu.menu = {
	id = "Shop",
	title = "Boutique d'Hector",
	icon = "shop",
	accent = c.gold,
	build = build,
	onOpen = function()
		-- Pendant l'étape « achète des appâts » du tutoriel, on ouvre directement l'onglet Appâts.
		local data = DataController.get()
		if data and data.tutorialStep == "Shop" then
			currentTab = "Baits"
		end
	end,
	refresh = function(data: any)
		if data then
			render(data)
		end
	end,
}

return ShopMenu
