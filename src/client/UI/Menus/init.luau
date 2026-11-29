--!strict
-- Gestionnaire des fenêtres (sac, boutique, classes, crates, codex). Une seule est ouverte à la fois.
--
--   Menus.init(gui)
--   Menus.register({ id, title, icon, accent, build = function(body, api), refresh = function(data) })
--   Menus.open(id) / Menus.close() / Menus.toggle(id) / Menus.current() -> string?
--   Menus.opened : signal (id) quand une fenêtre s'ouvre
--   Menus.refresh(data) : met à jour la fenêtre ouverte (les autres se mettent à jour à l'ouverture)

local Lighting = game:GetService("Lighting")
local TweenService = game:GetService("TweenService")

local Kit = require(script.Parent.Kit)
local Icons = require(script.Parent.Icons)

local c = Kit.colors

export type Menu = {
	id: string,
	title: string,
	icon: string, -- nom d'une icône d'Icons.luau
	accent: Color3,
	build: (body: Frame) -> (),
	refresh: (data: any) -> (),
	onOpen: (() -> ())?,
}

local Menus = {}

local openedEvent = Instance.new("BindableEvent")
Menus.opened = openedEvent.Event

local menus: { [string]: Menu } = {}
local built: { [string]: Frame } = {}
local dataSource: () -> any = function()
	return nil
end

local overlay: Frame
local window: Frame
local titleLabel: TextLabel
local titleStroke: UIStroke
local headerIcon: Frame
local blur: BlurEffect
local bodyHolder: Frame
local openId: string?

function Menus.init(gui: ScreenGui, getData: () -> any)
	dataSource = getData

	overlay = Kit.new("TextButton", {
		Name = "MenuOverlay",
		AutoButtonColor = false,
		Text = "",
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 0.5,
		Size = UDim2.fromScale(1, 1),
		Visible = false,
		ZIndex = 20,
		Parent = gui,
	})
	overlay.Activated:Connect(function()
		Menus.close()
	end)

	blur = Kit.new("BlurEffect", { Name = "MenuBlur", Size = 0, Parent = Lighting }) :: BlurEffect

	window = Kit.frame(overlay, {
		Name = "Window",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.new(0.82, 0, 0.84, 0),
		BackgroundColor3 = c.night,
		ZIndex = 21,
		Active = true, -- un clic dans la fenêtre ne la ferme pas
	})
	Kit.new("UISizeConstraint", { MaxSize = Vector2.new(900, 560), MinSize = Vector2.new(560, 360), Parent = window })
	Kit.corner(window, 22)
	Kit.gradient(window, Color3.new(1, 1, 1), Color3.fromRGB(150, 160, 190))
	titleStroke = Kit.stroke(window, c.foam, 4, 0.05)

	local header = Kit.frame(window, { Name = "Header", Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = c.deep, ZIndex = 22 })
	Kit.corner(header, 18)
	-- Cache les coins arrondis du bas de l'en-tête.
	Kit.frame(header, { Position = UDim2.new(0, 0, 1, -18), Size = UDim2.new(1, 0, 0, 18), BackgroundColor3 = c.deep, ZIndex = 22 })
	headerIcon = Kit.frame(header, { Position = UDim2.fromOffset(16, 9), Size = UDim2.fromOffset(38, 38), BackgroundTransparency = 1 })
	titleLabel = Kit.text(header, {
		Position = UDim2.fromOffset(64, 0),
		Size = UDim2.new(1, -130, 1, 0),
		TextSize = 30,
		Font = Kit.fonts.title,
		TextWrapped = false,
		ZIndex = 23,
		TextStrokeColor3 = Color3.fromRGB(8, 14, 28),
		TextStrokeTransparency = 0.2,
	})
	local close = Kit.button(header, {
		AnchorPoint = Vector2.new(1, 0.5),
		Position = UDim2.new(1, -12, 0.5, 0),
		Size = UDim2.fromOffset(40, 40),
		BackgroundColor3 = c.bad,
		Text = "X",
		ZIndex = 24,
	}, function()
		Menus.close()
	end)
	close.ZIndex = 24

	bodyHolder = Kit.frame(window, {
		Name = "Body",
		Position = UDim2.fromOffset(0, 54),
		Size = UDim2.new(1, 0, 1, -54),
		BackgroundTransparency = 1,
		ZIndex = 22,
	})
	Kit.padding(bodyHolder, 14)
end

function Menus.register(menu: Menu)
	menus[menu.id] = menu
end

function Menus.current(): string?
	return openId
end

function Menus.refresh(data: any)
	local id = openId
	if id and menus[id] then
		menus[id].refresh(data)
	end
end

function Menus.close()
	if not openId then
		return
	end
	openId = nil
	overlay.Visible = false
	TweenService:Create(blur, TweenInfo.new(0.2), { Size = 0 }):Play()
end

function Menus.open(id: string)
	local menu = menus[id]
	if not menu then
		return
	end
	if not built[id] then
		local body = Kit.frame(bodyHolder, { Name = id, Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, ZIndex = 22 })
		built[id] = body
		menu.build(body)
	end
	for otherId, body in built do
		body.Visible = otherId == id
	end
	titleLabel.Text = menu.title
	headerIcon:ClearAllChildren()
	Icons.create(headerIcon, menu.icon, 38)
	TweenService:Create(blur, TweenInfo.new(0.25), { Size = 14 }):Play()
	titleStroke.Color = menu.accent
	overlay.Visible = true
	openId = id
	Kit.sound("open")
	-- Apparition en douceur.
	window.Size = UDim2.new(0.74, 0, 0.76, 0)
	TweenService:Create(window, TweenInfo.new(0.25, Enum.EasingStyle.Back), { Size = UDim2.new(0.82, 0, 0.84, 0) }):Play()
	if menu.onOpen then
		menu.onOpen()
	end
	menu.refresh(dataSource())
	openedEvent:Fire(id)
end

function Menus.toggle(id: string)
	if openId == id then
		Menus.close()
	else
		Menus.open(id)
	end
end

return Menus
