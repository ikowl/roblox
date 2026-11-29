--!strict
-- Panneau du plan de travail : ingrédients (avec achat) et recettes (avec bouton Cuisiner).
--   KitchenPanel.create(gui, callbacks) ; KitchenPanel.show(data) ; KitchenPanel.hide() ; KitchenPanel.refresh(data)
-- callbacks = { onBuy = (ingredientId) -> (), onCook = (recipeId) -> () }

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Recipes = require(Shared.Data.Recipes)
local Ingredients = require(Shared.Data.Ingredients)
local Lookup = require(Shared.Data.Lookup)

local KitchenPanel = {}

local panel: Frame
local list: ScrollingFrame
local callbacks: any

local function corner(parent: Instance, radius: number?)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius or 8)
	c.Parent = parent
end

local function text(parent: Instance, props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.Gotham
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	for key, value in props do
		(l :: any)[key] = value
	end
	l.Parent = parent
	return l
end

local function button(parent: Instance, props: { [string]: any }, onClick: () -> ()): TextButton
	local b = Instance.new("TextButton")
	b.Font = Enum.Font.GothamBold
	b.TextColor3 = Color3.new(1, 1, 1)
	b.TextScaled = true
	b.BackgroundColor3 = Color3.fromRGB(200, 90, 60)
	for key, value in props do
		(b :: any)[key] = value
	end
	b.Parent = parent
	corner(b, 6)
	b.Activated:Connect(onClick)
	return b
end

local function row(order: number, height: number): Frame
	local f = Instance.new("Frame")
	f.BackgroundColor3 = Color3.fromRGB(60, 45, 35)
	f.BackgroundTransparency = 0.2
	f.Size = UDim2.new(1, 0, 0, height)
	f.LayoutOrder = order
	f.Parent = list
	corner(f, 6)
	return f
end

function KitchenPanel.create(gui: ScreenGui, cbs: any)
	callbacks = cbs
	panel = Instance.new("Frame")
	panel.Name = "Kitchen"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 0)
	panel.Size = UDim2.new(0, 460, 0.7, 0)
	panel.BackgroundColor3 = Color3.fromRGB(35, 25, 20)
	panel.BackgroundTransparency = 0.05
	panel.Visible = false
	panel.Parent = gui
	corner(panel, 12)
	local limit = Instance.new("UISizeConstraint")
	limit.MaxSize = Vector2.new(math.huge, 520)
	limit.Parent = panel

	text(panel, { Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -80, 0, 32), Font = Enum.Font.GothamBold, Text = "Plan de travail" })
	button(panel, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -10, 0, 10), Size = UDim2.new(0, 36, 0, 32), Text = "X", BackgroundColor3 = Color3.fromRGB(90, 90, 90) }, function()
		KitchenPanel.hide()
	end)

	list = Instance.new("ScrollingFrame")
	list.BackgroundTransparency = 1
	list.Position = UDim2.new(0, 10, 0, 50)
	list.Size = UDim2.new(1, -20, 1, -60)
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
	for i, ingredient in Ingredients do
		local r = row(i, 40)
		text(r, { Position = UDim2.new(0, 10, 0, 8), Size = UDim2.new(0.55, 0, 0, 24), Text = `{ingredient.name} : {data.ingredients[ingredient.id] or 0}` })
		button(r, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 6), Size = UDim2.new(0.4, 0, 0, 28), Text = `+{ingredient.buyAmount} ({ingredient.price} p)`, BackgroundColor3 = Color3.fromRGB(60, 120, 80) }, function()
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
		text(r, { Position = UDim2.new(0, 10, 0, 34), Size = UDim2.new(0.62, 0, 0, 20), TextColor3 = Color3.fromRGB(220, 200, 180), Text = table.concat(needs, " + ") })
		local b = button(r, { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.new(0.32, 0, 0, 36), Text = "Cuisiner" }, function()
			callbacks.onCook(recipe.id)
		end)
		if have == 0 then
			b.BackgroundColor3 = Color3.fromRGB(90, 90, 90)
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
