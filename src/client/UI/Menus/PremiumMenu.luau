--!strict
-- Boutique Premium (Robux) : passes de jeu, lots de pièces, lots de crates ; et la collection de cosmétiques.
-- L'achat passe par les fenêtres d'achat officielles de Roblox ; c'est ProductService (serveur) qui donne ce qui est acheté.
-- Tant qu'un id vaut 0 dans Data/Products.luau, le bouton affiche « Bientôt ».

local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Products = require(Shared.Data.Products)
local Cosmetics = require(Shared.Data.Cosmetics)
local Lookup = require(Shared.Data.Lookup)
local Rarities = require(Shared.Data.Rarities)
local Remotes = require(Shared.Net.Remotes)

local Hud = require(script.Parent.Parent.Hud)
local Kit = require(script.Parent.Parent.Kit)
local Icons = require(script.Parent.Parent.Icons)
local Menus = require(script.Parent)

local c = Kit.colors
local player = Players.LocalPlayer

local PremiumMenu = {}

local TABS = {
	{ id = "Passes", label = "Passes" },
	{ id = "Coins", label = "Pièces" },
	{ id = "Crates", label = "Crates" },
	{ id = "Collection", label = "Collection" },
}

local tabButtons: { [string]: TextButton } = {}
local pages: { [string]: ScrollingFrame } = {}
local currentTab = "Passes"
local lastData: any
local busy = false

local function page(body: Frame, id: string): ScrollingFrame
	local p = Kit.new("ScrollingFrame", {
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
	pages[id] = p
	return p
end

local function clear(p: ScrollingFrame)
	for _, child in p:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Bouton de prix en Robux (icône + montant). Désactivé tant que l'id n'existe pas.
local function robuxButton(parent: Instance, robux: number, id: number, onClick: () -> ()): TextButton
	local b = Kit.button(parent, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(170, 48),
		Text = if id == 0 then "Bientôt" else `      {robux}`,
		BackgroundColor3 = Color3.fromRGB(60, 190, 110),
	}, onClick)
	if id == 0 then
		Kit.setEnabled(b, false)
	else
		Icons.create(b, "robux", 30).Position = UDim2.fromOffset(34, 9)
	end
	return b
end

local function card(p: ScrollingFrame, height: number, order: number, accent: Color3?): Frame
	local f = Kit.frame(p, { Size = UDim2.new(1, -8, 0, height), LayoutOrder = order, BackgroundColor3 = c.deep })
	Kit.corner(f, 14)
	Kit.gradient(f, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
	Kit.stroke(f, accent or c.sea, 3, 0.15)
	return f
end

local function owned(passKey: string): boolean
	return player:GetAttribute(`Pass_{passKey}`) == true
end

local function renderPasses()
	local p = pages.Passes
	clear(p)
	for i, pass in Products.passes do
		local has = owned(pass.id)
		local f = card(p, 92, i, if has then c.good else c.gold)
		local tile = Kit.frame(f, { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(68, 68), BackgroundColor3 = c.night })
		Kit.corner(tile, 12)
		Icons.create(tile, pass.icon, 48).Position = UDim2.fromOffset(10, 10)
		Kit.text(f, { Position = UDim2.fromOffset(94, 10), Size = UDim2.new(1, -300, 0, 28), Text = pass.name, TextSize = 24, Font = Kit.fonts.title, TextWrapped = false })
		Kit.text(f, { Position = UDim2.fromOffset(94, 40), Size = UDim2.new(1, -300, 0, 44), Text = pass.description, TextSize = 14, TextColor3 = c.muted })
		if has then
			local tag = Kit.button(f, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(170, 48), Text = "Possédé", BackgroundColor3 = c.good })
			Kit.setEnabled(tag, false, c.good)
			tag.BackgroundColor3 = c.good
		else
			robuxButton(f, pass.robux, pass.passId, function()
				MarketplaceService:PromptGamePassPurchase(player, pass.passId)
			end)
		end
		if pass.id == "Vip" then
			Kit.shine(f, Color3.new(1, 1, 1), 3)
		end
	end
end

local function renderCoins()
	local p = pages.Coins
	clear(p)
	for i, pack in Products.coinPacks do
		local f = card(p, 84, i, c.gold)
		local tile = Kit.frame(f, { Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(64, 64), BackgroundColor3 = c.night })
		Kit.corner(tile, 12)
		Icons.create(tile, "coin", 46).Position = UDim2.fromOffset(9, 9)
		Kit.text(f, { Position = UDim2.fromOffset(90, 10), Size = UDim2.new(1, -300, 0, 28), Text = pack.name, TextSize = 22, Font = Kit.fonts.title, TextWrapped = false })
		Kit.text(f, { Position = UDim2.fromOffset(90, 42), Size = UDim2.new(1, -300, 0, 28), Text = `{Kit.number(pack.coins)} pièces`, TextSize = 20, Font = Kit.fonts.title, TextColor3 = c.gold, TextWrapped = false })
		robuxButton(f, pack.robux, pack.productId, function()
			MarketplaceService:PromptProductPurchase(player, pack.productId)
		end)
	end
end

local function renderCrates(data: any)
	local p = pages.Crates
	clear(p)
	local order = 0
	for _, pack in Products.cratePacks do
		order += 1
		local f = card(p, 92, order, c.coral)
		local tile = Kit.frame(f, { Position = UDim2.fromOffset(12, 12), Size = UDim2.fromOffset(68, 68), BackgroundColor3 = c.night })
		Kit.corner(tile, 12)
		Icons.create(tile, "crate", 48).Position = UDim2.fromOffset(10, 10)
		Kit.text(f, { Position = UDim2.fromOffset(94, 10), Size = UDim2.new(1, -300, 0, 28), Text = pack.name, TextSize = 22, Font = Kit.fonts.title, TextWrapped = false })
		Kit.text(f, { Position = UDim2.fromOffset(94, 40), Size = UDim2.new(1, -300, 0, 20), Text = "Cosmétiques seulement. Taux affichés.", TextSize = 14, TextColor3 = c.muted, TextWrapped = false })
		for crateId in pack.crates do
			local link = Kit.button(f, { Position = UDim2.fromOffset(94, 62), Size = UDim2.fromOffset(120, 22), Text = "Voir les taux", BackgroundColor3 = c.sea }, function()
				Menus.open("Crates")
				local crates = require(script.Parent.CratesMenu)
				crates.select(crateId)
			end)
			link.TextSize = 13
		end
		robuxButton(f, pack.robux, pack.productId, function()
			MarketplaceService:PromptProductPurchase(player, pack.productId)
		end)
	end
	local have = {}
	for crateId, n in data.crates or {} do
		local crate = Lookup.Crates[crateId]
		if crate and crate.currency == "Robux" then
			table.insert(have, `{n} x {crate.name}`)
		end
	end
	local note = if #have > 0 then `Dans ton inventaire : {table.concat(have, ", ")}. Ouvre-les dans la fenêtre Crates.` else "Tes crates achetées arrivent dans ton inventaire : ouvre-les dans la fenêtre Crates."
	local f = Kit.frame(p, { Size = UDim2.new(1, -8, 0, 40), LayoutOrder = 99, BackgroundTransparency = 1 })
	Kit.text(f, { Size = UDim2.fromScale(1, 1), Text = note, TextSize = 14, TextColor3 = c.muted })
end

local function equip(id: string)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, success, message = pcall(function()
			return Remotes.func("EquipCosmetic"):InvokeServer(id)
		end)
		busy = false
		if ok then
			Hud.toast(message, if success then "good" else "bad")
		end
	end)
end

local function renderCollection(data: any)
	local p = pages.Collection
	clear(p)
	local cards: { GuiObject } = {}
	-- Cosmétiques en achat direct (sans hasard), puis la collection du joueur.
	for i, pack in Products.cosmeticPacks do
		local all = true
		for _, id in pack.cosmetics do
			all = all and data.cosmetics[id] == true
		end
		local first = Lookup.Cosmetics[pack.cosmetics[1]]
		local f = card(p, 76, i, c.gold)
		table.insert(cards, f)
		local ball = Kit.frame(f, { Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = if first then first.color else c.night })
		Kit.corner(ball, 24)
		Kit.stroke(ball, Color3.fromRGB(8, 14, 28), 3, 0.1)
		Kit.text(f, { Position = UDim2.fromOffset(76, 10), Size = UDim2.new(1, -260, 0, 26), Text = pack.name, TextSize = 20, Font = Kit.fonts.title, TextWrapped = false })
		Kit.text(f, { Position = UDim2.fromOffset(76, 40), Size = UDim2.new(1, -260, 0, 20), Text = "Achat direct, sans hasard · style seulement", TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.gold, TextWrapped = false })
		if all then
			local tag = Kit.button(f, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -12, 0.5, 0), Size = UDim2.fromOffset(170, 48), Text = "Possédé", BackgroundColor3 = c.good })
			Kit.setEnabled(tag, false, c.good)
			tag.BackgroundColor3 = c.good
		else
			robuxButton(f, pack.robux, pack.productId, function()
				MarketplaceService:PromptProductPurchase(player, pack.productId)
			end)
		end
	end
	for i, cosmetic in Cosmetics do
		local has = data.cosmetics[cosmetic.id] == true
		local equipped = data.equippedBobber == cosmetic.id
		local rarity = Rarities[cosmetic.rarity]
		local f = card(p, 76, 100 + i, if equipped then c.good elseif has then rarity.color else c.locked)
		table.insert(cards, f)
		local ball = Kit.frame(f, { Position = UDim2.fromOffset(14, 14), Size = UDim2.fromOffset(48, 48), BackgroundColor3 = if has then cosmetic.color else c.night })
		Kit.corner(ball, 24)
		Kit.stroke(ball, Color3.fromRGB(8, 14, 28), 3, 0.1)
		Kit.new("UIGradient", { Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(140, 140, 150)), Rotation = 90, Parent = ball })
		Kit.text(f, { Position = UDim2.fromOffset(76, 10), Size = UDim2.new(1, -260, 0, 26), Text = if has then cosmetic.name else "???", TextSize = 20, Font = Kit.fonts.title, TextWrapped = false })
		Kit.text(f, { Position = UDim2.fromOffset(76, 40), Size = UDim2.new(1, -260, 0, 20), Text = if has then rarity.name else "Pas encore trouvé dans une crate", TextSize = 14, Font = Kit.fonts.bold, TextColor3 = if has then rarity.color else c.muted, TextWrapped = false })
		if has then
			local b = Kit.button(f, {
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, -12, 0.5, 0),
				Size = UDim2.fromOffset(150, 40),
				Text = if equipped then "Équipé" else "Équiper",
				BackgroundColor3 = if equipped then c.good else c.foam,
			}, function()
				equip(if equipped then "" else cosmetic.id)
			end)
			b.TextSize = 18
		end
	end
	Kit.appear(cards)
end

local function render(data: any)
	lastData = data
	for id, pg in pages do
		pg.Visible = id == currentTab
	end
	for id, b in tabButtons do
		b.BackgroundColor3 = if id == currentTab then c.gold else c.sea
	end
	-- Seul l'onglet visible est reconstruit (évite de rejouer les animations des autres).
	if currentTab == "Passes" then
		renderPasses()
	elseif currentTab == "Coins" then
		renderCoins()
	elseif currentTab == "Crates" then
		renderCrates(data)
	else
		renderCollection(data)
	end
end

local function build(body: Frame)
	local tabs = Kit.frame(body, { Size = UDim2.new(1, 0, 0, 36), BackgroundTransparency = 1 })
	Kit.list(tabs, Enum.FillDirection.Horizontal, 8)
	for i, tab in TABS do
		tabButtons[tab.id] = Kit.button(tabs, { Size = UDim2.fromOffset(140, 34), Text = tab.label, LayoutOrder = i }, function()
			currentTab = tab.id
			if lastData then
				render(lastData)
			end
		end)
		page(body, tab.id)
		Kit.list(pages[tab.id], Enum.FillDirection.Vertical, 8)
	end
	-- Une passe achetée met à jour la fenêtre tout de suite.
	player.AttributeChanged:Connect(function(name: string)
		if string.sub(name, 1, 5) == "Pass_" and lastData and Menus.current() == "Premium" then
			render(lastData)
		end
	end)
end

PremiumMenu.menu = {
	id = "Premium",
	title = "Boutique Premium",
	icon = "crown",
	accent = Color3.fromRGB(70, 200, 120),
	build = build,
	refresh = function(data: any)
		if data then
			render(data)
		end
	end,
}

return PremiumMenu
