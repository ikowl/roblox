--!strict
-- Fenêtre de la sirène : trois bénédictions au choix.
--   SirenPanel.create(gui, onChoose) ; SirenPanel.show(blessingIds) ; SirenPanel.hide() ; SirenPanel.isOpen()
-- onChoose = (blessingId) -> ()

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Lookup = require(ReplicatedStorage:WaitForChild("Shared").Data.Lookup)

local SirenPanel = {}

local panel: Frame
local list: Frame
local onChoose: (string) -> ()

local function corner(parent: Instance, radius: number)
	local c = Instance.new("UICorner")
	c.CornerRadius = UDim.new(0, radius)
	c.Parent = parent
end

local function label(parent: Instance, props: { [string]: any }): TextLabel
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Font = Enum.Font.Gotham
	l.TextColor3 = Color3.new(1, 1, 1)
	l.TextScaled = false
	l.TextWrapped = true
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextYAlignment = Enum.TextYAlignment.Top
	for key, value in props do
		(l :: any)[key] = value
	end
	l.Parent = parent
	return l
end

function SirenPanel.create(gui: ScreenGui, callback: (string) -> ())
	onChoose = callback
	panel = Instance.new("Frame")
	panel.Name = "Siren"
	panel.AnchorPoint = Vector2.new(0.5, 0.5)
	panel.Position = UDim2.new(0.5, 0, 0.5, 0)
	panel.Size = UDim2.new(0, 460, 0, 330)
	panel.BackgroundColor3 = Color3.fromRGB(14, 40, 58)
	panel.BackgroundTransparency = 0.05
	panel.Visible = false
	panel.Parent = gui
	corner(panel, 14)
	local stroke = Instance.new("UIStroke")
	stroke.Color = Color3.fromRGB(120, 235, 230)
	stroke.Thickness = 2
	stroke.Parent = panel

	label(panel, { Position = UDim2.new(0, 14, 0, 10), Size = UDim2.new(1, -28, 0, 30), Font = Enum.Font.GothamBold, TextSize = 22, Text = "La sirène accepte ton offrande" })
	label(panel, { Position = UDim2.new(0, 14, 0, 44), Size = UDim2.new(1, -28, 0, 20), TextSize = 15, TextColor3 = Color3.fromRGB(190, 230, 235), Text = "Choisis ta bénédiction (le plat est offert)." })

	list = Instance.new("Frame")
	list.BackgroundTransparency = 1
	list.Position = UDim2.new(0, 14, 0, 74)
	list.Size = UDim2.new(1, -28, 1, -88)
	list.Parent = panel
	local layout = Instance.new("UIListLayout")
	layout.Padding = UDim.new(0, 8)
	layout.SortOrder = Enum.SortOrder.LayoutOrder
	layout.Parent = list
end

function SirenPanel.show(ids: { string })
	for _, child in list:GetChildren() do
		if child:IsA("TextButton") then
			child:Destroy()
		end
	end
	for i, id in ids do
		local blessing = Lookup.Blessings[id]
		if blessing then
			local b = Instance.new("TextButton")
			b.LayoutOrder = i
			b.Size = UDim2.new(1, 0, 0, 68)
			b.BackgroundColor3 = Color3.fromRGB(30, 110, 130)
			b.Text = ""
			b.Parent = list
			corner(b, 10)
			label(b, { Position = UDim2.new(0, 12, 0, 6), Size = UDim2.new(1, -24, 0, 22), Font = Enum.Font.GothamBold, TextSize = 18, Text = blessing.name })
			label(b, { Position = UDim2.new(0, 12, 0, 34), Size = UDim2.new(1, -24, 0, 28), TextSize = 14, TextColor3 = Color3.fromRGB(205, 240, 240), Text = blessing.description })
			b.Activated:Connect(function()
				onChoose(id)
			end)
		end
	end
	panel.Visible = true
end

function SirenPanel.hide()
	panel.Visible = false
end

function SirenPanel.isOpen(): boolean
	return panel ~= nil and panel.Visible
end

return SirenPanel
