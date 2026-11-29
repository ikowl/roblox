--!strict
-- Codex : toutes les prises du jeu par monde ; les prises non découvertes sont des silhouettes « ??? ».

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Catches = require(Shared.Data.Catches)
local Worlds = require(Shared.Data.Worlds)
local Rarities = require(Shared.Data.Rarities)

local Kit = require(script.Parent.Parent.Kit)
local Thumb = require(script.Parent.Parent.Thumb)

local c = Kit.colors

local CodexMenu = {}

local grid: ScrollingFrame
local progressLabel: TextLabel
local setProgress: (number) -> ()
local tabs: Frame
local currentWorld = "StarterBay"
local lastData: any

local KIND_LABELS: { [string]: string } = { Fish = "Poisson", Junk = "Déchet", Treasure = "Trésor", Creature = "Créature", Event = "Événement" }

local function render(data: any)
	lastData = data
	-- Onglets des mondes.
	for _, child in tabs:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local soon = 0
	for i, world in Worlds do
		if not world.enabled then
			soon += 1
			continue
		end
		Kit.button(tabs, {
			Size = UDim2.fromOffset(150, 32),
			Text = world.name,
			LayoutOrder = i,
			BackgroundColor3 = if world.id == currentWorld then c.foam else c.sea,
		}, function()
			currentWorld = world.id
			render(lastData)
		end)
	end
	if soon > 0 then
		Kit.text(tabs, { Size = UDim2.fromOffset(200, 32), Text = `+ {soon} mondes bientôt`, TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.muted, TextYAlignment = Enum.TextYAlignment.Center, LayoutOrder = 99 })
	end

	for _, child in grid:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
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
	progressLabel.Text = `{found} / {total} découvertes`
	setProgress(if total > 0 then found / total else 0)

	for i, catch in list do
		local discovered = data.codex[catch.id] == true
		local rarity = Rarities[catch.rarity]
		local card = Kit.frame(grid, { LayoutOrder = i, BackgroundColor3 = c.deep })
		Kit.corner(card, 12)
		Kit.stroke(card, if discovered then rarity.color else c.locked, 2, 0.3)

		local thumb = Thumb.create(card, catch.id, discovered)
		thumb.Position = UDim2.fromOffset(8, 8)
		thumb.Size = UDim2.new(1, -16, 0, 78)

		Kit.text(card, { Position = UDim2.fromOffset(8, 90), Size = UDim2.new(1, -16, 0, 18), Text = if discovered then catch.name else "???", TextSize = 15, Font = Kit.fonts.bold, TextWrapped = false })
		Kit.text(card, {
			Position = UDim2.fromOffset(8, 108),
			Size = UDim2.new(1, -16, 0, 14),
			Text = if discovered then `{rarity.name} • {KIND_LABELS[catch.kind] or ""}` else "Pas encore pêché",
			TextSize = 12,
			Font = Kit.fonts.bold,
			TextColor3 = if discovered then rarity.color else c.muted,
			TextWrapped = false,
		})
		local record = data.records[catch.id]
		Kit.text(card, {
			Position = UDim2.fromOffset(8, 124),
			Size = UDim2.new(1, -16, 0, 14),
			Text = if discovered and record then `Record : {record} kg` else "",
			TextSize = 12,
			TextColor3 = c.gold,
			TextWrapped = false,
		})
	end
end

local function build(body: Frame)
	tabs = Kit.frame(body, { Size = UDim2.new(1, -240, 0, 34), BackgroundTransparency = 1 })
	Kit.list(tabs, Enum.FillDirection.Horizontal, 8)

	progressLabel = Kit.text(body, {
		AnchorPoint = Vector2.new(1, 0),
		Position = UDim2.new(1, 0, 0, 0),
		Size = UDim2.fromOffset(230, 20),
		TextSize = 17,
		Font = Kit.fonts.title,
		TextXAlignment = Enum.TextXAlignment.Right,
		TextWrapped = false,
	})
	local track, set = Kit.bar(body, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 24), Size = UDim2.fromOffset(230, 8) }, c.good)
	track.Name = "Progress"
	setProgress = set

	grid = Kit.new("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 44),
		Size = UDim2.new(1, 0, 1, -44),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = body,
	}) :: ScrollingFrame
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(132, 146),
		CellPadding = UDim2.fromOffset(10, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	Kit.padding(grid, 4)
end

CodexMenu.menu = {
	id = "Codex",
	title = "Codex des prises",
	icon = "📖",
	accent = c.good,
	build = build,
	refresh = function(data: any)
		if data then
			render(data)
		end
	end,
}

return CodexMenu
