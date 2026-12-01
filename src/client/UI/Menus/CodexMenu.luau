--!strict
-- Index des captures (codex) : grille par monde, silhouettes « ??? » pour les prises non découvertes,
-- progression et fiche détail (rareté, bonus, record) de la prise choisie. Cadre de bois dans Menus/init.luau.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catches = require(Shared.Data.Catches)
local Worlds = require(Shared.Data.Worlds)
local Rarities = require(Shared.Data.Rarities)

local Kit = require(script.Parent.Parent.Kit)
local Thumb = require(script.Parent.Parent.Thumb)
local Icons = require(script.Parent.Parent.Icons)

local c = Kit.colors

local CodexMenu = {}

local grid: ScrollingFrame
local tabs: Frame
local setProgress: (number) -> ()
local progressLabel: TextLabel
local detail: Frame
local currentWorld = "StarterBay"
local selectedId: string? = nil
local lastData: any
local currentList: { Catches.Catch } = {}

local KIND_LABELS: { [string]: string } = { Fish = "Poisson", Junk = "Déchet", Treasure = "Trésor", Creature = "Créature", Event = "Événement" }

local function clear(parent: Instance)
	for _, child in parent:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
end

-- Fiche détail à droite : vignette, nom, rareté, bonus de valeur, record.
local function renderDetail()
	clear(detail)
	local data = lastData
	local catch: Catches.Catch? = nil
	for _, entry in currentList do
		if entry.id == selectedId then
			catch = entry
		end
	end
	if not catch or not data then
		return
	end
	local discovered = data.codex[catch.id] == true
	local rarity = Rarities[catch.rarity]

	local top = Kit.frame(detail, { Size = UDim2.new(1, 0, 0, 262), BackgroundColor3 = if discovered then rarity.color:Lerp(c.night, 0.55) else Color3.fromRGB(40, 48, 66) })
	Kit.corner(top, 12)
	Kit.gradient(top, Color3.new(1, 1, 1), Color3.fromRGB(120, 125, 150))
	Kit.stroke(top, Color3.fromRGB(12, 30, 60), 3, 0)
	local thumb = Thumb.create(top, catch.id, discovered)
	thumb.Position = UDim2.fromOffset(12, 10)
	thumb.Size = UDim2.new(1, -24, 0, 130)
	if discovered then
		Thumb.spinOnHover(thumb, top)
	end
	Kit.text(top, {
		Position = UDim2.fromOffset(8, 146),
		Size = UDim2.new(1, -16, 0, 26),
		Text = if discovered then catch.name else "???",
		TextSize = 22,
		Font = Kit.fonts.bold,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		TextStrokeColor3 = Color3.fromRGB(10, 20, 40),
		TextStrokeTransparency = 0.2,
	})
	Kit.text(top, {
		Position = UDim2.fromOffset(8, 174),
		Size = UDim2.new(1, -16, 0, 24),
		Text = if discovered then Kit.upper(rarity.name) else "INCONNU",
		TextSize = 19,
		Font = Kit.fonts.title,
		TextColor3 = if discovered then rarity.color else c.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
		TextStrokeColor3 = Color3.fromRGB(10, 20, 40),
		TextStrokeTransparency = 0.2,
	})
	Kit.text(top, {
		Position = UDim2.fromOffset(8, 200),
		Size = UDim2.new(1, -16, 0, 20),
		Text = if discovered then `Valeur : x{Kit.number(rarity.priceMultiplier)}` else "Pas encore pêché",
		TextSize = 15,
		Font = Kit.fonts.bold,
		TextColor3 = c.good,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
	})
	Kit.text(top, {
		Position = UDim2.fromOffset(8, 224),
		Size = UDim2.new(1, -16, 0, 18),
		Text = if discovered then KIND_LABELS[catch.kind] or "" else "",
		TextSize = 13,
		Font = Kit.fonts.bold,
		TextColor3 = c.muted,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextWrapped = false,
	})

	-- Encadré du bas : prix et record, sur fond bleu sombre.
	local box = Kit.frame(detail, { Position = UDim2.fromOffset(0, 270), Size = UDim2.new(1, 0, 1, -270), BackgroundColor3 = Color3.fromRGB(16, 60, 90) })
	Kit.corner(box, 12)
	Kit.stroke(box, Color3.fromRGB(12, 30, 60), 3, 0)
	Kit.text(box, { Position = UDim2.fromOffset(10, 6), Size = UDim2.new(1, -20, 0, 20), Text = "Récompenses :", TextSize = 15, Font = Kit.fonts.bold, TextWrapped = false })
	local coin = Icons.create(box, "coin", 34)
	coin.Position = UDim2.fromOffset(12, 34)
	Kit.text(box, { Position = UDim2.fromOffset(52, 34), Size = UDim2.new(1, -62, 0, 34), Text = if discovered then `{Kit.number(catch.basePrice)} de base` else "???", TextSize = 18, Font = Kit.fonts.title, TextColor3 = c.gold, TextWrapped = false, TextYAlignment = Enum.TextYAlignment.Center })
	local record = data.records[catch.id]
	Kit.text(box, { Position = UDim2.fromOffset(10, 76), Size = UDim2.new(1, -20, 0, 18), Text = if discovered and record then `Record : {record} kg` else "", TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.sand, TextWrapped = false })
end

local function render(data: any)
	lastData = data
	-- Onglets des mondes.
	clear(tabs)
	local soon = 0
	for i, world in Worlds do
		if not world.enabled then
			soon += 1
			continue
		end
		local selected = world.id == currentWorld
		Kit.button(tabs, {
			Size = UDim2.fromOffset(160, 34),
			Text = world.name,
			LayoutOrder = i,
			BackgroundColor3 = if selected then Color3.fromRGB(60, 140, 235) else Color3.fromRGB(30, 80, 150),
			TextSize = 17,
		}, function()
			currentWorld = world.id
			selectedId = nil
			render(lastData)
		end)
	end
	if soon > 0 then
		Kit.text(tabs, { Size = UDim2.fromOffset(200, 34), Text = `+ {soon} mondes bientôt`, TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.muted, TextYAlignment = Enum.TextYAlignment.Center, LayoutOrder = 99 })
	end

	clear(grid)
	local list = {}
	local found, total = 0, 0
	for _, catch in Catches do
		if catch.world == currentWorld then
			table.insert(list, catch)
			total += 1
			if data.codex[catch.id] then
				found += 1
			end
		end
	end
	table.sort(list, function(a, b)
		local ra, rb = Rarities[a.rarity].order, Rarities[b.rarity].order
		if ra ~= rb then
			return ra < rb
		end
		return a.name < b.name
	end)
	currentList = list
	progressLabel.Text = `Débloqués : {found} / {total}`
	setProgress(if total > 0 then found / total else 0)
	if not selectedId and list[1] then
		selectedId = list[1].id
		for _, catch in list do
			if data.codex[catch.id] then
				selectedId = catch.id
				break
			end
		end
	end

	local cards: { GuiObject } = {}
	local selectionStrokes: { [string]: UIStroke } = {}
	for i, catch in list do
		local discovered = data.codex[catch.id] == true
		local rarity = Rarities[catch.rarity]
		local card = Kit.frame(grid, { LayoutOrder = i, BackgroundColor3 = if discovered then rarity.color:Lerp(Color3.new(0, 0, 0), 0.2) else Color3.fromRGB(40, 48, 66) })
		Kit.corner(card, 10)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		local stroke = Kit.stroke(card, Color3.fromRGB(12, 30, 60), 3, 0)
		selectionStrokes[catch.id] = stroke
		Kit.hover(card)
		table.insert(cards, card)
		if discovered and rarity.order >= 4 then
			Kit.shine(card, Color3.new(1, 1, 1), 3)
		end

		local thumb = Thumb.create(card, catch.id, discovered)
		thumb.Position = UDim2.fromOffset(8, 6)
		thumb.Size = UDim2.new(1, -16, 1, -34)
		if discovered then
			Thumb.spinOnHover(thumb, card)
		else
			Kit.text(card, { Position = UDim2.fromOffset(0, 6), Size = UDim2.new(1, 0, 1, -34), Text = "?", TextSize = 40, Font = Kit.fonts.title, TextXAlignment = Enum.TextXAlignment.Center, TextYAlignment = Enum.TextYAlignment.Center, TextWrapped = false, ZIndex = 6 })
		end
		Kit.text(card, {
			Position = UDim2.new(0, 6, 1, -26),
			Size = UDim2.new(1, -12, 0, 22),
			Text = if discovered then catch.name else "???",
			TextSize = 15,
			Font = Kit.fonts.bold,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			TextWrapped = false,
			TextStrokeColor3 = Color3.fromRGB(10, 20, 40),
			TextStrokeTransparency = 0.3,
			ZIndex = 6,
		})
		-- Clic : affiche la fiche de cette prise.
		local hit = Kit.new("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 8, Parent = card }) :: TextButton
		hit.Activated:Connect(function()
			Kit.sound("click")
			selectedId = catch.id
			for id, st in selectionStrokes do
				st.Color = if id == catch.id then c.gold else Color3.fromRGB(12, 30, 60)
				st.Thickness = if id == catch.id then 4 else 3
			end
			renderDetail()
		end)
		if catch.id == selectedId then
			stroke.Color = c.gold
			stroke.Thickness = 4
		end
	end
	Kit.appear(cards)
	renderDetail()
end

local function build(body: Frame)
	tabs = Kit.frame(body, { Size = UDim2.new(1, -250, 0, 36), BackgroundTransparency = 1 })
	Kit.list(tabs, Enum.FillDirection.Horizontal, 8)

	-- Grille sur fond sombre.
	local gridPanel = Kit.frame(body, {
		Position = UDim2.fromOffset(0, 40),
		Size = UDim2.new(1, -250, 1, -92),
		BackgroundColor3 = Color3.fromRGB(14, 26, 46),
	})
	Kit.corner(gridPanel, 10)
	Kit.stroke(gridPanel, Color3.fromRGB(12, 30, 60), 3, 0)
	grid = Kit.new("ScrollingFrame", {
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = gridPanel,
	}) :: ScrollingFrame
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(168, 128),
		CellPadding = UDim2.fromOffset(8, 8),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	Kit.padding(grid, 8)

	-- Barre « Débloqués : x / y » en bas.
	local track, set = Kit.bar(body, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, -250, 0, 40) }, c.green)
	track.Name = "Progress"
	setProgress = set
	Kit.stroke(track, Color3.fromRGB(12, 30, 60), 3, 0)
	Kit.gradient(track:FindFirstChild("Fill") :: Frame, Color3.fromRGB(150, 245, 90), Color3.fromRGB(40, 150, 40))
	progressLabel = Kit.text(track, {
		Size = UDim2.fromScale(1, 1),
		TextSize = 22,
		Font = Kit.fonts.title,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextYAlignment = Enum.TextYAlignment.Center,
		TextWrapped = false,
		ZIndex = 3,
		TextStrokeColor3 = Color3.fromRGB(10, 40, 20),
		TextStrokeTransparency = 0.2,
	})

	detail = Kit.frame(body, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.new(0, 238, 1, 0), BackgroundTransparency = 1 })
end

CodexMenu.menu = {
	id = "Codex",
	title = "Index des captures",
	icon = "book",
	accent = c.good,
	build = build,
	refresh = function(data: any)
		if data then
			render(data)
		end
	end,
}

return CodexMenu
