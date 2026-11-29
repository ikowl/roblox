--!strict
-- Classes : une carte par classe (bonus, talent actif, niveau requis) et bouton pour la choisir.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Classes = require(Shared.Data.Classes)
local ShopConfig = require(Shared.Data.ShopConfig)
local Remotes = require(Shared.Net.Remotes)

local Hud = require(script.Parent.Parent.Hud)
local Kit = require(script.Parent.Parent.Kit)
local Icons = require(script.Parent.Parent.Icons)

local c = Kit.colors

local ClassesMenu = {}

local grid: ScrollingFrame
local busy = false

local ICONS: { [string]: string } = { Angler = "rod", DeepHunter = "fish", Merchant = "coin", TreasureSeeker = "crate", Chef = "chef", Alchemist = "gift", Pirate = "crate", Lunar = "star", Tamer = "fish", Explorer = "star" }

-- Lignes lisibles pour chaque bonus passif de la classe.
local function bonusLines(passive: { [string]: number }): { string }
	local lines = {}
	local function add(key: string, format: (number) -> string)
		local v = passive[key]
		if v then
			table.insert(lines, format(v))
		end
	end
	add("xpMultiplier", function(v)
		return `{Kit.bonus(v)} d'XP`
	end)
	add("luckMultiplier", function(v)
		return `{Kit.bonus(v)} de chance (raretés hautes)`
	end)
	add("sellMultiplier", function(v)
		return `{Kit.bonus(v)} de prix de vente`
	end)
	add("treasureMultiplier", function(v)
		return `{Kit.bonus(v)} de trésors`
	end)
	add("cookQuality", function(v)
		return `{Kit.bonus(v)} de qualité des sushis`
	end)
	add("baitDurability", function(v)
		return `Appâts x{v} plus durables`
	end)
	add("hookDifficulty", function(v)
		return `Ferrage {Kit.bonus(v)} plus dur`
	end)
	add("aquariumIncome", function(v)
		return `Aquarium : {v} pièces/min par prise`
	end)
	add("ingredientDiscount", function(v)
		return `Ingrédients {math.floor((1 - v) * 100 + 0.5)} % moins chers`
	end)
	return lines
end

local function choose(classId: string)
	if busy then
		return
	end
	busy = true
	task.spawn(function()
		local ok, success, message = pcall(function()
			return Remotes.func("ChooseClass"):InvokeServer(classId)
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
	for i, class in Classes do
		local required = ShopConfig.classRequiredLevel[class.id] or 1
		local locked = data.level < required
		local current = data.classId == class.id

		local card = Kit.frame(grid, { LayoutOrder = i, BackgroundColor3 = c.deep })
		Kit.corner(card, 16)
		Kit.gradient(card, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
		Kit.hover(card)
		Kit.stroke(card, if current then c.good elseif locked then c.locked else c.foam, if current then 3 else 2, 0.15)

		local ico = Icons.create(card, if locked then "lock" else (ICONS[class.id] or "star"), 44)
		ico.Position = UDim2.fromOffset(12, 8)
		Kit.text(card, { Position = UDim2.fromOffset(62, 8), Size = UDim2.new(1, -72, 0, 26), Text = class.name, TextSize = 20, Font = Kit.fonts.title, TextWrapped = false, TextTransparency = if locked then 0.4 else 0 })
		Kit.text(card, { Position = UDim2.fromOffset(62, 34), Size = UDim2.new(1, -72, 0, 16), Text = if current then "Ta classe actuelle" elseif locked then `Niveau {required} requis` else "Disponible", TextSize = 12, Font = Kit.fonts.bold, TextColor3 = if current then c.good elseif locked then c.bad else c.muted, TextWrapped = false })

		Kit.text(card, { Position = UDim2.fromOffset(12, 58), Size = UDim2.new(1, -24, 0, 34), Text = class.description, TextSize = 14, TextColor3 = c.sand })
		local lines = bonusLines(class.passive :: any)
		table.insert(lines, `Talent (R) : {class.activeAbility.name}`)
		Kit.text(card, { Position = UDim2.fromOffset(12, 96), Size = UDim2.new(1, -24, 0, 56), Text = "• " .. table.concat(lines, "\n• "), TextSize = 13, Font = Kit.fonts.bold, TextColor3 = c.gold })

		local b = Kit.button(card, {
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -10),
			Size = UDim2.new(1, -24, 0, 34),
			Text = if current then "Équipée" elseif locked then `Niveau {required}` else "Choisir",
		}, function()
			if not current and not locked then
				choose(class.id)
			end
		end)
		if current then
			b.BackgroundColor3 = c.good
		elseif locked then
			Kit.setEnabled(b, false)
		end
	end
end

local function build(body: Frame)
	Kit.text(body, {
		Size = UDim2.new(1, 0, 0, 22),
		Text = "Ta classe change ta façon de pêcher. Tu peux en changer à tout moment, sans perdre ta progression.",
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
		CellSize = UDim2.fromOffset(262, 196),
		CellPadding = UDim2.fromOffset(10, 10),
		SortOrder = Enum.SortOrder.LayoutOrder,
		Parent = grid,
	})
	Kit.padding(grid, 4)
end

ClassesMenu.menu = {
	id = "Classes",
	title = "Classes",
	icon = "shield",
	accent = Color3.fromRGB(170, 110, 255),
	build = build,
	refresh = function(data: any)
		if data then
			render(data)
		end
	end,
}

return ClassesMenu
