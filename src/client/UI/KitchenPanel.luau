--!strict
-- Panneau du plan de travail : ingrédients (avec achat) et recettes (avec bouton Cuisiner).
--   KitchenPanel.create(gui, callbacks) ; KitchenPanel.show(data) ; KitchenPanel.hide() ; KitchenPanel.refresh(data)
-- callbacks = { onBuy = (ingredientId) -> (), onCook = (recipeId) -> () }

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Recipes = require(Shared.Data.Recipes)
local Ingredients = require(Shared.Data.Ingredients)
local Lookup = require(Shared.Data.Lookup)
local Kit = require(script.Parent.Kit)

local KitchenPanel = {}

local panel: Frame
local list: ScrollingFrame
local callbacks: any

local function corner(parent: Instance, radius: number?)
	Kit.corner(parent, radius or 12)
end

local function text(parent: Instance, props: { [string]: any }): TextLabel
	local p = table.clone(props)
	local bold = p.Font == Enum.Font.GothamBold
	p.Font = if bold then Kit.fonts.title else Kit.fonts.bold
	p.TextSize = p.TextSize or (if bold then 22 else 15)
	p.TextWrapped = false
	return Kit.text(parent, p)
end

local function button(parent: Instance, props: { [string]: any }, onClick: () -> ()): TextButton
	return Kit.button(parent, props, onClick)
end

local function row(order: number, height: number): Frame
	local f = Kit.frame(list, { BackgroundColor3 = Kit.colors.deep, Size = UDim2.new(1, -6, 0, height), LayoutOrder = order })
	Kit.corner(f, 14)
	Kit.gradient(f, Color3.new(1, 1, 1), Color3.fromRGB(150, 155, 175))
	Kit.stroke(f, Kit.colors.sea, 3, 0.15)
	return f
end

function KitchenPanel.create(gui: ScreenGui, cbs: any)
	callbacks = cbs
	panel = Kit.frame(gui, {
		Name = "Kitchen",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(0.5, 0, 0.5, 0),
		Size = UDim2.new(0, 500, 0.74, 0),
		BackgroundColor3 = Kit.colors.night,
		Visible = false,
		ZIndex = 35,
	})
	Kit.corner(panel, 22)
	Kit.gradient(panel, Color3.new(1, 1, 1), Color3.fromRGB(150, 160, 190))
	Kit.stroke(panel, Kit.colors.coral, 4, 0.05)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(math.huge, 540)
	limit.Parent = panel

	text(panel, { Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -80, 0, 40), Font = Enum.Font.GothamBold, TextSize = 30, Text = "Plan de travail" })
	button(panel, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 10), Size = UDim2.fromOffset(40, 40), Text = "X", BackgroundColor3 = Kit.colors.bad }, function()
		KitchenPanel.hide()
	end)

	list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.Position = UDim2.new(0, 14, 0, 58)
	list.Size = UDim2.new(1, -28, 1, -70)
	list.AutomaticCanvasSize = Enum.AutomaticSize.Y
	list.CanvasSize = UDim2.new()
	list.ScrollBarThickness = 6
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 6)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
end

local function countFish(data: any, catchId: string): number
	local n = 0
	for _, item in data.inventory do
		if item.catchId == catchId then
			n += 1
		end
	end
	return n
end

function KitchenPanel.refresh(data: any)
	if not panel or not data then
		return
	end
	for _, child in list:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end

	-- Ingrédients.
	-- Même formule que CookingService.buyIngredient (remise de classe, ex. Alchimiste -30 %).
	local class = Lookup.Classes[data.classId]
	local discount = if class then class.passive.ingredientDiscount or 1 else 1
	for i, ingredient in Ingredients do
		local r = row(i, 40)
		local price = math.max(1, math.floor(ingredient.price * discount + 0.5))
		local label = `{ingredient.name} : {data.ingredients[ingredient.id] or 0}`
		if price < ingredient.price then
			label ..= `  (-{math.floor((1 - discount) * 100 + 0.5)} %)`
		end
		text(r, { Position = UDim2.new(0, 10, 0, 8), Size = UDim2.new(0.55, 0, 0, 24), Text = label })
		local priceText = if price < ingredient.price then `{price} p (au lieu de {ingredient.price})` else `{price} p`
		button(r, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.new(0.4, 0, 0, 28), Text = `+{ingredient.buyAmount} ({priceText})`, TextScaled = price < ingredient.price, BackgroundColor3 = Kit.colors.good }, function()
			callbacks.onBuy(ingredient.id)
		end)
	end

	-- Recettes.
	for i, recipe in Recipes do
		local fish = Lookup.Catches[recipe.fish]
		local have = countFish(data, recipe.fish)
		local needs = { `{fish.name} ({have})` }
		for ingredientId, amount in recipe.ingredients do
			table.insert(needs, `{Lookup.Ingredients[ingredientId].name} x{amount}`)
		end
		local r = row(100 + i, 64)
		text(r, { Position = UDim2.new(0, 10, 0, 6), Size = UDim2.new(0.62, 0, 0, 26), Font = Enum.Font.GothamBold, Text = recipe.name })
		text(r, { Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(0.62, 0, 0, 20), TextColor3 = Kit.colors.muted, Text = table.concat(needs, " + ") })
		local b = button(r, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.32, 0, 0, 36), Text = "Cuisiner" }, function()
			callbacks.onCook(recipe.id)
		end)
		if have == 0 then
			Kit.setEnabled(b, false)
		end
	end
end

function KitchenPanel.show(data: any)
	KitchenPanel.refresh(data)
	panel.Visible = true
end

function KitchenPanel.hide()
	panel.Visible = false
end

function KitchenPanel.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

return KitchenPanel
