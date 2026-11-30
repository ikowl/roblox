--!strict
-- Aquarium : les prises crues du joueur, en cartes, avec tri, capacité et sushis prêts.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Lookup = require(Shared.Data.Lookup)
local Rarities = require(Shared.Data.Rarities)
local Mutations = require(Shared.Data.Mutations)
local Aquarium = require(Shared.Util.Aquarium)
local Pricing = require(Shared.Util.Pricing)

local Kit = require(script.Parent.Parent.Kit)
local Thumb = require(script.Parent.Parent.Thumb)
local Icons = require(script.Parent.Parent.Icons)

local c = Kit.colors

local InventoryMenu = {}

local grid: ScrollingFrame
local summary: TextLabel
local emptyLabel: TextLabel
local capacityBar: (number) -> ()
local sortButtons: { [string]: TextButton } = {}
local sortMode = "recent"
local lastData: any

local SORTS = {
	{ id = "recent", label = "Récent" },
	{ id = "value", label = "Valeur" },
	{ id = "rarity", label = "Rareté" },
	{ id = "weight", label = "Poids" },
}

local function mutationInfo(id: string?): any?
	if not id then
		return nil
	end
	for _, m in Mutations do
		if m.id == id then
			return m
		end
	end
	return nil
end

local function render(data: any)
	lastData = data
	for _, child in grid:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local items: { any } = table.clone(data.inventory)
	local total = 0
	local entries = {}
	for i, item in items do
		local catch = Lookup.Catches[item.catchId]
		local value = Pricing.catchValue(item)
		total += value
		table.insert(entries, {
			item = item,
			catch = catch,
			value = value,
			order = i,
			rarity = if catch then Rarities[catch.rarity].order else 0,
		})
	end
	table.sort(entries, function(a, b)
		if sortMode == "value" and a.value ~= b.value then
			return a.value > b.value
		elseif sortMode == "rarity" and a.rarity ~= b.rarity then
			return a.rarity > b.rarity
		elseif sortMode == "weight" and a.item.weightKg ~= b.item.weightKg then
			return a.item.weightKg > b.item.weightKg
		end
		return a.order > b.order -- récent d'abord
	end)

	local max = Aquarium.capacity(data.aquariumLevel or 1)
	local dishes = data.dishes or {}
	local dishText = if #dishes > 0 then `   •   {#dishes} sushis prêts` else ""
	summary.Text = `{#items} / {max} prises   •   valeur : {Kit.number(total)} pièces{dishText}`
	capacityBar(#items / max)
	for id, b in sortButtons do
		b.BackgroundColor3 = if id == sortMode then c.foam else c.sea
	end

	emptyLabel.Visible = #entries == 0
	if #entries == 0 then
		return
	end

	local cards: { GuiObject } = {}
	for i, entry in entries do
		local catch = entry.catch
		local item = entry.item
		local rarity = if catch then Rarities[catch.rarity] else nil
		local color = if rarity then rarity.color else c.text
		local mutation = mutationInfo(item.mutation)

		local card = Kit.frame(grid, { BackgroundColor3 = color:Lerp(c.deep, 0.78), LayoutOrder = i })
		Kit.corner(card, 14)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		Kit.stroke(card, color, 3, 0.15)
		Kit.hover(card)
		table.insert(cards, card)
		if rarity and rarity.order >= 4 then
			Kit.shine(card, Color3.new(1, 1, 1), 3)
		end

		-- Bandeau de rareté en haut de la carte.
		local ribbon = Kit.frame(card, { Size = UDim2.new(1, 0, 0, 20), BackgroundColor3 = color:Lerp(c.night, 0.25), ZIndex = 3 })
		Kit.corner(ribbon, 12)
		Kit.frame(ribbon, { Position = UDim2.new(0, 0, 1, -10), Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = color:Lerp(c.night, 0.25), ZIndex = 3 })
		Kit.text(ribbon, {
			Size = UDim2.fromScale(1, 1),
			Text = Kit.upper(if mutation then `{rarity and rarity.name or ""} · {mutation.name}` else (rarity and rarity.name or "")),
			TextSize = 11,
			Font = Kit.fonts.title,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = false,
			TextStrokeTransparency = 0.5,
			ZIndex = 4,
		})

		-- Scène du poisson : disque lumineux de la couleur de rareté, le modèle tourne au survol.
		local thumb = Thumb.create(card, item.catchId, true)
		thumb.Position = UDim2.fromOffset(8, 26)
		thumb.Size = UDim2.new(1, -16, 0, 72)
		Thumb.spinOnHover(thumb, card)

		Kit.text(card, {
			Position = UDim2.fromOffset(8, 102),
			Size = UDim2.new(1, -16, 0, 18),
			Text = if catch then catch.name else item.catchId,
			TextSize = 15,
			Font = Kit.fonts.title,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextWrapped = false,
		})
		-- Poids à gauche, valeur avec pièce à droite.
		Kit.text(card, {
			Position = UDim2.fromOffset(8, 124),
			Size = UDim2.new(0.5, -8, 0, 16),
			Text = `{item.weightKg} kg`,
			TextSize = 13,
			Font = Kit.fonts.bold,
			TextColor3 = c.muted,
			TextWrapped = false,
		})
		local valueRow = Kit.frame(card, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 124), Size = UDim2.new(0.5, 0, 0, 16), BackgroundTransparency = 1 })
		Icons.create(valueRow, "coin", 14).Position = UDim2.fromOffset(0, 1)
		Kit.text(valueRow, {
			Position = UDim2.fromOffset(18, 0),
			Size = UDim2.new(1, -18, 1, 0),
			Text = Kit.number(entry.value),
			TextSize = 13,
			Font = Kit.fonts.bold,
			TextColor3 = c.gold,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = false,
		})
	end
	Kit.appear(cards)
end

local function build(body: Frame)
	local bagIcon = Kit.frame(body, { Position = UDim2.fromOffset(0, 0), Size = UDim2.fromOffset(30, 30), BackgroundTransparency = 1 })
	Icons.create(bagIcon, "bag", 30)
	summary = Kit.text(body, {
		Position = UDim2.fromOffset(38, 0),
		Size = UDim2.new(1, -368, 0, 22),
		TextSize = 18,
		Font = Kit.fonts.bold,
		TextWrapped = false,
	})
	local track, setBar = Kit.bar(body, { Position = UDim2.fromOffset(38, 28), Size = UDim2.new(1, -368, 0, 8) }, c.foam)
	track.Name = "Capacity"
	capacityBar = setBar

	local sorts = Kit.frame(body, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(320, 34),
		BackgroundTransparency = 1,
	})
	Kit.list(sorts, Enum.FillDirection.Horizontal, 6)
	for i, s in SORTS do
		local b = Kit.button(sorts, { Size = UDim2.fromOffset(74, 32), Text = s.label, LayoutOrder = i, BackgroundColor3 = c.sea }, function()
			sortMode = s.id
			if lastData then
				render(lastData)
			end
		end)
		sortButtons[s.id] = b
	end

	grid = Kit.new("ScrollingFrame", {
		Name = "Grid",
		Position = UDim2.fromOffset(0, 48),
		Size = UDim2.new(1, 0, 1, -48),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = body,
	}) :: ScrollingFrame
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(136, 150),
		CellPadding = UDim2.fromOffset(10, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	Kit.padding(grid, 4)

	emptyLabel = Kit.text(body, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.8, 0, 0, 80),
		Text = "Ton aquarium est vide.\nPêche au bout du ponton, puis cuisine tes prises ou vends-les à Margot !",
		TextSize = 20,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = c.muted,
		Visible = false,
	})
end

InventoryMenu.menu = {
	id = "Inventory",
	title = "Mon aquarium",
	icon = "fish",
	accent = c.foam,
	build = build,
	refresh = function(data: any)
		if data then
			render(data)
		end
	end,
}

return InventoryMenu
