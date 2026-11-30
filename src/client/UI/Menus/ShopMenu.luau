--!strict
-- Boutique de Hector : cannes (achat, équipement) et appâts (lots).
-- Le serveur vérifie tout (ShopService) ; ici on affiche et on demande.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Rods = require(Shared.Data.Rods)
local Baits = require(Shared.Data.Baits)
local ShopConfig = require(Shared.Data.ShopConfig)
local Remotes = require(Shared.Net.Remotes)

local Hud = require(script.Parent.Parent.Hud)
local DataController = require(script.Parent.Parent.Parent.Controllers.DataController)
local Kit = require(script.Parent.Parent.Kit)
local Icons = require(script.Parent.Parent.Icons)
local ItemIcon = require(script.Parent.Parent.ItemIcon)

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

-- Bouton de prix : pièce dessinée à gauche, montant centré.
local function priceButton(parent: Instance, price: number, size: UDim2, position: UDim2, label: string?, onClick: () -> ()): TextButton
	local b = Kit.button(parent, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = position,
		Size = size,
		Text = label or Kit.number(price),
		BackgroundColor3 = c.gold,
		TextColor3 = Color3.fromRGB(60, 40, 0),
	}, onClick)
	Kit.padding(b, 6, 8).PaddingLeft = UDim.new(0, 36)
	local coin = Kit.frame(b, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, -30, 0.5, 0), Size = UDim2.fromOffset(26, 26), BackgroundTransparency = 1 })
	Icons.create(coin, "coin", 26)
	return b
end

-- Plaque de l'objet : fond teinté, illustration qui se soulève au survol de la carte.
local function itemPlate(card: Frame, itemType: string, itemId: string, size: number, tint: Color3): Frame
	local plate = Kit.frame(card, { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(size, size), BackgroundColor3 = tint:Lerp(c.night, 0.7) })
	Kit.corner(plate, 12)
	Kit.gradient(plate, tint:Lerp(Color3.new(1, 1, 1), 0.2), c.night)
	Kit.stroke(plate, tint, 2, 0.35)
	local art = ItemIcon.create(plate, itemType, itemId, size - 16)
	art.AnchorPoint = Vector2.new(0.5, 0.5)
	art.Position = UDim2.fromScale(0.5, 0.5)
	card.MouseEnter:Connect(function()
		TweenService:Create(art, TweenInfo.new(0.2, Enum.EasingStyle.Back), { Rotation = -8, Position = UDim2.fromScale(0.5, 0.45) }):Play()
	end)
	card.MouseLeave:Connect(function()
		TweenService:Create(art, TweenInfo.new(0.2), { Rotation = 0, Position = UDim2.fromScale(0.5, 0.5) }):Play()
	end)
	return plate
end

local TIERS = { "Débutant", "Pêcheur", "Expert", "Maître" }
local TIER_COLORS = { Color3.fromRGB(190, 130, 70), Color3.fromRGB(60, 210, 195), Color3.fromRGB(170, 110, 255), Color3.fromRGB(255, 190, 60) }

local function renderRods(data: any)
	local page = pages.Rods
	clear(page)
	local cards: { GuiObject } = {}
	for i, rod in Rods do
		local owned = data.ownedRods[rod.id] == true
		local equipped = data.equippedRodId == rod.id
		local tint = TIER_COLORS[math.min(i, #TIER_COLORS)]
		local card = Kit.frame(page, { Size = UDim2.new(1, -8, 0, 102), LayoutOrder = i })
		Kit.corner(card, 14)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		Kit.stroke(card, if equipped then c.good else tint, 3, if equipped then 0 else 0.3)
		Kit.hover(card, 1.015)
		table.insert(cards, card)

		itemPlate(card, "Rod", rod.id, 82, tint)

		Kit.text(card, { Position = UDim2.fromOffset(104, 8), Size = UDim2.new(1, -340, 0, 24), Text = rod.name, TextSize = 21, Font = Kit.fonts.title, TextWrapped = false })
		-- Échelon : étoiles pleines selon le rang de la canne.
		local tier = Kit.frame(card, { Position = UDim2.fromOffset(104, 34), Size = UDim2.new(1, -340, 0, 16), BackgroundTransparency = 1 })
		Kit.list(tier, Enum.FillDirection.Horizontal, 3)
		for n = 1, math.min(#Rods, 4) do
			local star = Kit.frame(tier, { Size = UDim2.fromOffset(14, 14), BackgroundTransparency = 1, LayoutOrder = n })
			local icon = Icons.create(star, "star", 14)
			if n > i then
				for _, d in icon:GetDescendants() do
					if d:IsA("Frame") then
						d.BackgroundTransparency = 0.8
					end
				end
			end
		end
		Kit.text(tier, { Size = UDim2.fromOffset(90, 14), Text = TIERS[math.min(i, #TIERS)], TextSize = 12, Font = Kit.fonts.bold, TextColor3 = tint, TextWrapped = false, LayoutOrder = 9 })
		local stats = Kit.frame(card, { Position = UDim2.fromOffset(104, 56), Size = UDim2.new(1, -340, 0, 44), BackgroundTransparency = 1 })
		statRow(stats, 0, "Chance", rod.luck, c.gold)
		statRow(stats, 15, "Vitesse", rod.lureSpeed, c.foam)
		statRow(stats, 30, "Contrôle", rod.control, c.good)

		local size = UDim2.fromOffset(200, 46)
		local position = UDim2.new(1, -12, 0.5, 0)
		if equipped then
			local tag = Kit.button(card, { AnchorPoint = Vector2.new(1, 0.5), Position = position, Size = size, Text = "Équipée" })
			Kit.setEnabled(tag, false, c.good)
			tag.BackgroundColor3 = c.good
			tag.TextTransparency = 0
			local check = Kit.frame(tag, { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 10, 0.5, 0), Size = UDim2.fromOffset(24, 24), BackgroundTransparency = 1 })
			Icons.create(check, "check", 24)
		elseif owned then
			Kit.button(card, { AnchorPoint = Vector2.new(1, 0.5), Position = position, Size = size, Text = "Équiper", BackgroundColor3 = c.foam }, function()
				equip(rod.id)
			end)
		else
			local canBuy = data.coins >= rod.price
			local b = priceButton(card, rod.price, size, position, nil, function()
				request("Rod", rod.id, nil)
			end)
			if not canBuy then
				Kit.setEnabled(b, false)
				Kit.text(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0.5, 28), Size = UDim2.fromOffset(200, 14), Text = `Il te manque {Kit.number(rod.price - data.coins)}`, TextSize = 12, Font = Kit.fonts.bold, TextColor3 = c.muted, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false })
			end
		end
	end
	Kit.appear(cards)
end

local function renderBaits(data: any)
	local page = pages.Baits
	clear(page)
	local cards: { GuiObject } = {}
	for i, bait in Baits do
		local owned = data.baits[bait.id] or 0
		local tint = if bait.id == "Worm" then Color3.fromRGB(235, 130, 150) else Color3.fromRGB(255, 150, 90)
		local card = Kit.frame(page, { Size = UDim2.new(1, -8, 0, 90), LayoutOrder = i })
		Kit.corner(card, 14)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		Kit.stroke(card, tint, 3, 0.3)
		Kit.hover(card, 1.015)
		table.insert(cards, card)
		local plate = itemPlate(card, "Bait", bait.id, 70, tint)
		-- Stock en pastille sur l'illustration.
		local stock = Kit.frame(plate, { AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 4, 1, 4), Size = UDim2.fromOffset(30, 20), BackgroundColor3 = if owned > 0 then c.teal else c.locked, ZIndex = 5 })
		Kit.corner(stock, 10)
		Kit.stroke(stock, c.night, 2, 0.2)
		Kit.text(stock, { Size = UDim2.fromScale(1, 1), Text = `x{owned}`, TextSize = 13, Font = Kit.fonts.title, TextXAlignment = Enum.TextXAlignment.Center, TextWrapped = false, ZIndex = 6 })

		Kit.text(card, { Position = UDim2.fromOffset(92, 10), Size = UDim2.new(1, -440, 0, 24), Text = bait.name, TextSize = 21, Font = Kit.fonts.title, TextWrapped = false })
		Kit.text(card, {
			Position = UDim2.fromOffset(92, 38),
			Size = UDim2.new(1, -440, 0, 36),
			Text = `Chance {Kit.bonus(bait.luck)}  •  Touche {Kit.bonus(bait.lureSpeed)}`,
			TextSize = 14,
			TextColor3 = c.muted,
		})
		local x = -12
		for j = #ShopConfig.baitPacks, 1, -1 do
			local amount = ShopConfig.baitPacks[j]
			local price = bait.price * amount
			local b = priceButton(card, price, UDim2.fromOffset(160, 54), UDim2.new(1, x, 0.5, 0), `x{amount}   {Kit.number(price)}`, function()
				request("Bait", bait.id, amount)
			end)
			if data.coins < price then
				Kit.setEnabled(b, false)
			end
			x -= 170
		end
	end
	Kit.appear(cards)
end

local function render(data: any)
	lastData = data
	coinsLabel.Text = Kit.number(data.coins)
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
	local coinIcon = Kit.frame(body, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 2), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1 })
	Icons.create(coinIcon, "coin", 30)
	coinsLabel = Kit.text(body, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, -36, 0, 4),
		Size = UDim2.fromOffset(260, 28),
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
