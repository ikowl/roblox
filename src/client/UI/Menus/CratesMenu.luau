--!strict
-- Crates : liste, taux affichés (obligatoire pour les objets aléatoires payants), ouverture animée.
-- Le tirage est fait par le serveur (CrateService) ; l'animation s'arrête sur le résultat reçu.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local Crates = require(Shared.Data.Crates)
local Remotes = require(Shared.Net.Remotes)

local Hud = require(script.Parent.Parent.Hud)
local Kit = require(script.Parent.Parent.Kit)
local Icons = require(script.Parent.Parent.Icons)
local ItemIcon = require(script.Parent.Parent.ItemIcon)
local Fx = require(script.Parent.Parent.Fx)
local Menus = require(script.Parent)

local c = Kit.colors

local CratesMenu = {}

type Reward = Crates.CrateReward

local selected = "Wooden"
local lastData: any
local busy = false

local listFrame: ScrollingFrame
local heroHolder: Frame
local detail: Frame
local oddsFrame: ScrollingFrame
local openButton: TextButton
local titleLabel: TextLabel
local priceLabel: TextLabel
local pityLabel: TextLabel
local stage: Frame
local strip: Frame
local resultLabel: TextLabel
local showOdds: (boolean) -> ()

local TILE = 96
local TILE_GAP = 8

-- Couleur d'un lot selon sa rareté (part du tirage).
local function rewardColor(crate: Crates.Crate, reward: Reward): Color3
	local total = 0
	for _, r in crate.rewards do
		total += r.weight
	end
	local p = reward.weight / total
	if p < 0.03 then
		return Color3.fromRGB(255, 180, 40)
	elseif p < 0.08 then
		return Color3.fromRGB(170, 80, 240)
	elseif p < 0.2 then
		return Color3.fromRGB(70, 140, 255)
	elseif p < 0.4 then
		return Color3.fromRGB(90, 200, 110)
	end
	return Color3.fromRGB(200, 200, 200)
end

local function rewardName(reward: { itemType: string, itemId: string, amount: number }): (string, string)
	if reward.itemType == "Bait" then
		local bait = Lookup.Baits[reward.itemId]
		return `{reward.amount} x {bait and bait.name or reward.itemId}`, if reward.itemId == "Shrimp" then "shrimp" else "worm"
	elseif reward.itemType == "Rod" then
		local rod = Lookup.Rods[reward.itemId]
		return rod and rod.name or reward.itemId, "rod"
	elseif reward.itemType == "Coins" then
		return `{Kit.number(reward.amount)} pièces`, "coin"
	elseif reward.itemType == "Companion" then
		local companion = Lookup.Companions[reward.itemId]
		return `Compagnon : {if companion then companion.name else reward.itemId}`, "star"
	elseif reward.itemType == "Cosmetic" then
		local cosmetic = Lookup.Cosmetics[reward.itemId]
		return cosmetic and cosmetic.name or reward.itemId, "gift"
	end
	return reward.itemId, "gift"
end

local function makeTile(parent: Instance, crate: Crates.Crate, reward: Reward, order: number): Frame
	local color = rewardColor(crate, reward)
	local name = (rewardName(reward))
	local tile = Kit.frame(parent, { Size = UDim2.fromOffset(TILE, TILE), BackgroundColor3 = color:Lerp(c.deep, 0.8), LayoutOrder = order })
	Kit.corner(tile, 12)
	Kit.gradient(tile, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
	Kit.stroke(tile, color, 3, 0)
	local art = ItemIcon.create(tile, reward.itemType, reward.itemId, 42)
	art.Position = UDim2.new(0.5, -21, 0, 6)
	Kit.hover(tile, 1.06)
	Kit.text(tile, { Position = UDim2.fromOffset(4, 52), Size = UDim2.new(1, -8, 0, 40), Text = name, TextSize = 13, Font = Kit.fonts.bold, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = color })
	return tile
end

local function renderOdds(crate: Crates.Crate)
	for _, child in oddsFrame:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local total = 0
	for _, r in crate.rewards do
		total += r.weight
	end
	local sorted = table.clone(crate.rewards)
	table.sort(sorted, function(a, b)
		return a.weight > b.weight
	end)
	for i, reward in sorted do
		local name = rewardName(reward)
		if reward.top and crate.pity then
			name ..= "  ★"
		end
		local row = Kit.frame(oddsFrame, { Size = UDim2.new(1, -6, 0, 26), BackgroundTransparency = 1, LayoutOrder = i })
		local color = rewardColor(crate, reward)
		Kit.text(row, { Size = UDim2.new(1, -70, 1, 0), Text = name, TextSize = 15, Font = Kit.fonts.bold, TextColor3 = color, TextWrapped = false })
		Kit.text(row, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(66, 26), Text = Kit.percent(reward.weight / total), TextSize = 15, TextXAlignment = Enum.TextXAlignment.Right, TextWrapped = false })
	end
end

local function renderList(data: any)
	for _, child in listFrame:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	for i, crate in Crates do
		local isSelected = crate.id == selected
		-- Les crates d'événement n'apparaissent que quand le joueur en a une.
		if crate.currency == "Event" and ((data.crates or {})[crate.id] or 0) == 0 and not isSelected then
			continue
		end
		local b = Kit.button(listFrame, {
			Size = UDim2.new(1, -8, 0, 64),
			BackgroundColor3 = if isSelected then c.foam else c.deep,
			Text = "",
			LayoutOrder = i,
		}, function()
			if not busy then
				selected = crate.id
				stage.Visible = false
				showOdds(true)
				resultLabel.Text = ""
				resultLabel.BackgroundTransparency = 1
				if lastData then
					CratesMenu.menu.refresh(lastData)
				end
			end
		end)
		ItemIcon.create(b, "Crate", crate.id, 42).Position = UDim2.fromOffset(6, 11)
		Kit.text(b, { Position = UDim2.fromOffset(52, 6), Size = UDim2.new(1, -60, 0, 26), Text = crate.name, TextSize = 17, Font = Kit.fonts.title, TextWrapped = false })
		local have = (data.crates or {})[crate.id] or 0
		local affordable = have > 0 or (crate.currency == "Coins" and data.coins >= crate.price)
		Kit.text(b, {
			Position = UDim2.fromOffset(52, 36),
			Size = UDim2.new(1, -60, 0, 20),
			Text = if have > 0 then `Tu en as {have} !` elseif crate.currency == "Coins" then `{Kit.number(crate.price)} pièces` elseif crate.currency == "Robux" then "Premium" elseif crate.currency == "Event" then "Événement" else "Bientôt",
			TextSize = 14,
			Font = Kit.fonts.bold,
			TextColor3 = if affordable then c.gold else c.muted,
			TextWrapped = false,
		})
	end
end

local function renderDetail(data: any)
	local crate = Lookup.Crates[selected]
	if not crate then
		return
	end
	titleLabel.Text = crate.name
	if heroHolder:GetAttribute("CrateId") ~= crate.id then
		heroHolder:SetAttribute("CrateId", crate.id)
		heroHolder:ClearAllChildren()
		local hero = ItemIcon.create(heroHolder, "Crate", crate.id, 64)
		hero.AnchorPoint = Vector2.new(0.5, 0.5)
		hero.Position = UDim2.fromScale(0.5, 0.5)
		-- La crate se balance doucement.
		hero.Rotation = -6
		TweenService:Create(hero, TweenInfo.new(1.1, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Rotation = 6 }):Play()
	end
	local isCoins = crate.currency == "Coins"
	local have = (data.crates or {})[crate.id] or 0
	priceLabel.Text = if have > 0 then `Tu en as {have} : ouverture gratuite !` elseif isCoins then `{Kit.number(crate.price)} pièces` elseif crate.currency == "Robux" then "Boutique Premium (Robux)" elseif crate.currency == "Event" then "Gagnée pendant les événements" else "Pas encore disponible"
	renderOdds(crate)
	if crate.pity then
		local left = math.max(crate.pity - ((data.crateMisses or {})[crate.id] or 0), 0)
		pityLabel.Text = `★ Pitié : une grosse récompense garantie dans {left} ouverture{if left > 1 then "s" else ""} au plus (tous les {crate.pity} max).`
	else
		pityLabel.Text = ""
	end
	if busy then
		return
	end
	if have > 0 then
		openButton.Text = "Ouvrir"
		Kit.setEnabled(openButton, true, c.gold)
		openButton.TextColor3 = Color3.fromRGB(60, 40, 0)
	elseif crate.currency == "Robux" then
		openButton.Text = "Acheter"
		Kit.setEnabled(openButton, true, c.good)
	else
		openButton.Text = "Ouvrir"
		local canOpen = isCoins and data.coins >= crate.price
		Kit.setEnabled(openButton, canOpen, c.gold)
		if canOpen then
			openButton.TextColor3 = Color3.fromRGB(60, 40, 0)
		end
		if isCoins and data.coins < crate.price then
			openButton.Text = `Il te manque {Kit.number(crate.price - data.coins)}`
		end
	end
end

-- Fait défiler la bande de lots, puis s'arrête sur le lot gagné (placé à une position fixe).
local function animate(crate: Crates.Crate, won: any)
	local count = 36
	local winIndex = 30
	for _, child in strip:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	-- Remplissage visuel déterministe (pas un tirage) : on parcourt les lots en tournant.
	local n = #crate.rewards
	for i = 1, count do
		local reward: Reward? = crate.rewards[((i * 5) % n) + 1]
		if i == winIndex then
			reward = nil
			for _, r in crate.rewards do
				if r.itemType == won.itemType and r.itemId == won.itemId and r.amount == won.amount then
					reward = r
					break
				end
			end
		end
		if reward then
			makeTile(strip, crate, reward, i)
		end
	end
	stage.Visible = true
	showOdds(false)
	resultLabel.Text = ""
	local viewWidth = stage.AbsoluteSize.X
	local target = -((winIndex - 1) * (TILE + TILE_GAP) + TILE / 2) + viewWidth / 2
	local start = 0
	local duration = 4.2
	strip.Position = UDim2.fromOffset(start, 12)
	local t0 = os.clock()
	local lastTile = -1
	while true do
		local t = (os.clock() - t0) / duration
		if t >= 1 or not stage.Visible then
			break
		end
		local eased = 1 - (1 - t) ^ 3
		local x = start + (target - start) * eased
		strip.Position = UDim2.fromOffset(x, 12)
		local tileUnderMarker = math.floor((-x + viewWidth / 2) / (TILE + TILE_GAP))
		if tileUnderMarker ~= lastTile then
			lastTile = tileUnderMarker
			Kit.sound("click")
		end
		RunService.RenderStepped:Wait()
	end
	strip.Position = UDim2.fromOffset(target, 12)
end

local function open()
	local crate = Lookup.Crates[selected]
	if not crate or busy then
		return
	end
	if crate.currency == "Robux" and ((lastData and lastData.crates or {})[crate.id] or 0) == 0 then
		Menus.open("Premium")
		return
	end
	busy = true
	Kit.setEnabled(openButton, false)
	openButton.Text = "Ouverture..."
	task.spawn(function()
		local ok, reward, message = pcall(function()
			return Remotes.func("OpenCrate"):InvokeServer(crate.id)
		end)
		if ok and reward then
			animate(crate, reward)
			Fx.confetti(Fx.centerOf(stage), { c.gold, Color3.new(1, 1, 1), c.foam, c.coral }, 30)
			local name = rewardName(reward)
			local text = `{name} !`
			if reward.refund then
				text = `{name} (déjà possédé) : {Kit.number(reward.refund)} pièces rendues`
			end
			resultLabel.Text = text
			resultLabel.BackgroundTransparency = 0
			Kit.pop(resultLabel)
			Kit.sound("success")
			Hud.toast(text, "good")
		else
			Hud.toast(if ok then message else "Crate indisponible, réessaie.", "bad")
		end
		busy = false
		if lastData then
			CratesMenu.menu.refresh(lastData)
		end
		task.delay(3.5, function()
			if not busy and stage.Visible then
				stage.Visible = false
				showOdds(true)
				resultLabel.Text = ""
				resultLabel.BackgroundTransparency = 1
			end
		end)
	end)
end

local function build(body: Frame)
	listFrame = Kit.new("ScrollingFrame", {
		Size = UDim2.new(0, 230, 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 5,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = body,
	}) :: ScrollingFrame
	Kit.list(listFrame, Enum.FillDirection.Vertical, 8)

	detail = Kit.frame(body, { Position = UDim2.fromOffset(244, 0), Size = UDim2.new(1, -244, 1, 0), BackgroundColor3 = c.deep })
	Kit.corner(detail, 14)
	Kit.padding(detail, 12)

	heroHolder = Kit.frame(detail, { Size = UDim2.fromOffset(64, 64), BackgroundTransparency = 1 })
	titleLabel = Kit.text(detail, { Position = UDim2.fromOffset(72, 0), Size = UDim2.new(0.6, -72, 0, 30), TextSize = 26, Font = Kit.fonts.title, TextWrapped = false })
	priceLabel = Kit.text(detail, { Position = UDim2.fromOffset(72, 32), Size = UDim2.new(0.6, -72, 0, 22), TextSize = 18, Font = Kit.fonts.bold, TextColor3 = c.gold, TextWrapped = false })

	openButton = Kit.button(detail, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(220, 54),
		Text = "Ouvrir",
		BackgroundColor3 = c.gold,
	}, open)

	pityLabel = Kit.text(detail, { Position = UDim2.fromOffset(0, 66), Size = UDim2.new(1, 0, 0, 18), TextSize = 13, Font = Kit.fonts.bold, TextColor3 = c.teal, TextWrapped = false })
	Kit.text(detail, { Position = UDim2.fromOffset(0, 88), Size = UDim2.new(1, 0, 0, 18), Text = "Chances de gain", TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.muted, TextWrapped = false })
	oddsFrame = Kit.new("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 110),
		Size = UDim2.new(1, 0, 1, -110),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = detail,
	}) :: ScrollingFrame
	Kit.list(oddsFrame, Enum.FillDirection.Vertical, 2)
	showOdds = function(visible: boolean)
		oddsFrame.Visible = visible
	end

	-- Scène d'ouverture : bande de lots qui défile derrière un repère doré.
	stage = Kit.frame(detail, {
		Name = "Stage",
		Position = UDim2.fromOffset(0, 80),
		Size = UDim2.new(1, 0, 0, TILE + 24),
		BackgroundColor3 = c.night,
		ClipsDescendants = true,
		Visible = false,
		ZIndex = 5,
	})
	Kit.corner(stage, 12)
	strip = Kit.frame(stage, { Size = UDim2.fromOffset(0, TILE), BackgroundTransparency = 1, ZIndex = 5 })
	strip.AutomaticSize = Enum.AutomaticSize.X
	Kit.list(strip, Enum.FillDirection.Horizontal, TILE_GAP)
	Kit.frame(stage, { AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.fromScale(0.5, 0), Size = UDim2.new(0, 4, 1, 0), BackgroundColor3 = c.gold, ZIndex = 8 })
	resultLabel = Kit.text(detail, {
		Position = UDim2.fromOffset(0, 80 + TILE + 30),
		Size = UDim2.new(1, 0, 0, 34),
		TextSize = 24,
		Font = Kit.fonts.title,
		TextColor3 = c.gold,
		TextXAlignment = Enum.TextXAlignment.Center,
		ZIndex = 6,
	})
	-- Fond opaque derrière le résultat pour qu'il reste lisible au-dessus de la liste des taux.
	resultLabel.BackgroundTransparency = 1
	resultLabel.BackgroundColor3 = c.deep
end

-- Sélectionne une crate depuis l'extérieur (ex. « Voir les taux » de la boutique Premium).
function CratesMenu.select(crateId: string)
	selected = crateId
	if lastData and listFrame then
		CratesMenu.menu.refresh(lastData)
	end
end

CratesMenu.menu = {
	id = "Crates",
	title = "Crates",
	icon = "crate",
	accent = c.gold,
	build = build,
	refresh = function(data: any)
		if not data then
			return
		end
		lastData = data
		renderList(data)
		renderDetail(data)
	end,
	onOpen = function()
		if not busy and stage then
			stage.Visible = false
			showOdds(true)
			resultLabel.Text = ""
			resultLabel.BackgroundTransparency = 1
		end
	end,
}

return CratesMenu
