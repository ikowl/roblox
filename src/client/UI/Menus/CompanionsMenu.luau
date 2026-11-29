--!strict
-- Compagnons : une carte par compagnon (bonus, rareté, possédé ou non) et bouton pour l'équiper. Un seul à la fois.
-- Le serveur décide (CompanionService) ; ici on affiche les données et on demande.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Companions = require(Shared.Data.Companions)
local Rarities = require(Shared.Data.Rarities)
local Remotes = require(Shared.Net.Remotes)

local Hud = require(script.Parent.Parent.Hud)
local Kit = require(script.Parent.Parent.Kit)
local Icons = require(script.Parent.Parent.Icons)

local c = Kit.colors

local CompanionsMenu = {}

local grid: ScrollingFrame
local busy = false

local function equip(companionId: string)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, success, message = pcall(function()
			return Remotes.func("EquipCompanion"):InvokeServer(companionId)
		end)
		busy = false
		if ok then
			Hud.toast(message, if success then "good" else "bad")
		end
	end)
end

local function render(data: any)
	for _, child in grid:GetChildren() do
		if child:IsA("GuiObject") then
			child:Destroy()
		end
	end
	local owned = data.companions or {}
	local equipped = data.equippedCompanion or ""
	for i, companion in Companions do
		local has = owned[companion.id] == true
		local current = equipped == companion.id
		local rarity = Rarities[companion.rarity]
		local rarityColor = Kit.rarityColor(companion.rarity)

		local card = Kit.frame(grid, { LayoutOrder = i, BackgroundColor3 = c.deep })
		Kit.corner(card, 16)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		Kit.hover(card)
		Kit.stroke(card, if current then c.good elseif has then rarityColor else c.locked, if current then 3 else 2, 0.15)

		-- Pastille de la couleur du compagnon (son modèle 3D viendra plus tard).
		local dot = Kit.frame(card, { Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = if has then companion.color else c.locked })
		Kit.corner(dot, 22)
		Kit.stroke(dot, Color3.new(1, 1, 1), 2, 0.4)
		if not has then
			Icons.create(dot, "lock", 26).Position = UDim2.fromOffset(9, 9)
		end
		Kit.text(card, { Position = UDim2.fromOffset(64, 8), Size = UDim2.new(1, -72, 0, 24), Text = companion.name, TextSize = 17, Font = Kit.fonts.title, TextWrapped = false, TextTransparency = if has then 0 else 0.4 })
		Kit.text(card, {
			Position = UDim2.fromOffset(64, 34),
			Size = UDim2.new(1, -72, 0, 16),
			Text = if current then "Équipé" elseif has then "Possédé" else "Pas encore trouvé",
			TextSize = 12,
			Font = Kit.fonts.bold,
			TextColor3 = if current then c.good elseif has then rarityColor else c.muted,
			TextWrapped = false,
		})
		Kit.text(card, { Position = UDim2.fromOffset(12, 62), Size = UDim2.new(1, -24, 0, 36), Text = `{companion.description}  ({if rarity then rarity.name else companion.rarity})`, TextSize = 14, Font = Kit.fonts.bold, TextColor3 = c.gold })

		local b = Kit.button(card, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -10),
			Size = UDim2.new(1, -24, 0, 32),
			Text = if current then "Retirer" elseif has then "Équiper" else "Dans les crates",
		}, function()
			if current then
				equip("")
			elseif has then
				equip(companion.id)
			end
		end)
		if current then
			b.BackgroundColor3 = c.good
		elseif not has then
			Kit.setEnabled(b, false)
		end
	end
end

local function build(body: Frame)
	Kit.text(body, {
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Un compagnon à la fois, avec un petit bonus. Ils se gagnent dans les crates (Captain, marées) et les événements.",
		TextSize = 15,
		TextColor3 = c.muted,
		TextWrapped = false,
	})
	grid = Kit.new("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 30),
		Size = UDim2.new(1, 0, 1, -30),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollBarThickness = 6,
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		CanvasSize = UDim2.new(),
		Parent = body,
	}) :: ScrollingFrame
	Kit.new("UIGridLayout", {
		CellSize = UDim2.fromOffset(262, 150),
		CellPadding = UDim2.fromOffset(10, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	Kit.padding(grid, 4)
end

CompanionsMenu.menu = {
	id = "Companions",
	title = "Compagnons",
	icon = "star",
	accent = Color3.fromRGB(255, 150, 90),
	build = build,
	refresh = function(data: any)
		if data then
			render(data)
		end
	end,
}

return CompanionsMenu
