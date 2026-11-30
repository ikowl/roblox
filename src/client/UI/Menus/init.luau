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
local header: Frame
local headerFill: { Frame } = {}
local windowScale: UIScale
local transitionToken = 0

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
		BackgroundColor3 = Color3.new(1, 1, 1),
		ZIndex = 21,
		Active = true, -- un clic dans la fenêtre ne la ferme pas
	})
	Kit.new("UISizeConstraint", { MaxSize = Vector2.new(900, 560), MinSize = Vector2.new(560, 360), Parent = window })
	Kit.corner(window, 22)
	windowScale = Kit.new("UIScale", { Parent = window }) :: UIScale
	Kit.gradient(window, c.lagoon, c.night)
	titleStroke = Kit.stroke(window, c.gold, 4, 0)
	-- Liseré intérieur fin : le cadre doré du hublot.
	local inner = Kit.frame(window, { Position = UDim2.fromOffset(5, 5), Size = UDim2.new(1, -10, 1, -10), BackgroundTransparency = 1, ZIndex = 21 })
	Kit.corner(inner, 18)
	Kit.stroke(inner, c.gold, 1.5, 0.55)

	header = Kit.frame(window, { Name = "Header", Size = UDim2.new(1, 0, 0, 54), BackgroundColor3 = c.deep, ZIndex = 22 })
	Kit.corner(header, 18)
	-- Cache les coins arrondis du bas de l'en-tête.
	local cover = Kit.frame(header, { Position = UDim2.new(0, 0, 1, -18), Size = UDim2.new(1, 0, 0, 18), BackgroundColor3 = c.deep, ZIndex = 22 })
	headerFill = { header, cover }
	-- Liseré doré sous l'en-tête et petites bulles : le décor commun à toutes les fenêtres.
	Kit.frame(header, { Position = UDim2.new(0, 0, 1, -3), Size = UDim2.new(1, 0, 0, 3), BackgroundColor3 = c.gold, ZIndex = 23 })
	for i, spec in { { 0.46, 0.3, 16 }, { 0.55, 0.62, 10 }, { 0.68, 0.28, 8 }, { 0.8, 0.55, 14 } } do
		local bubble = Kit.frame(header, {
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(spec[1], spec[2]),
			Size = UDim2.fromOffset(spec[3], spec[3]),
			BackgroundColor3 = Color3.new(1, 1, 1),
			BackgroundTransparency = 0.85,
			ZIndex = 22,
		})
		Kit.corner(bubble, 99)
		Kit.stroke(bubble, Color3.new(1, 1, 1), 1, 0.6)
		bubble.Name = `Bubble{i}`
	end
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
	transitionToken += 1
	local token = transitionToken
	Kit.sound("click")
	TweenService:Create(blur, TweenInfo.new(0.2), { Size = 0 }):Play()
	TweenService:Create(overlay, TweenInfo.new(0.18), { BackgroundTransparency = 1 }):Play()
	TweenService:Create(windowScale, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.In), { Scale = 0.88 }):Play()
	TweenService:Create(window, TweenInfo.new(0.18), { Position = UDim2.fromScale(0.5, 0.54) }):Play()
	task.delay(0.2, function()
		if transitionToken == token then
			overlay.Visible = false
		end
	end)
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
	local tint = menu.accent:Lerp(c.night, 0.6)
	for _, part in headerFill do
		part.BackgroundColor3 = tint
	end
	transitionToken += 1
	overlay.BackgroundTransparency = 1
	overlay.Visible = true
	openId = id
	Kit.sound("open")
	-- Apparition fluide : fond qui se fonce, fenêtre qui monte en grossissant avec un petit rebond.
	windowScale.Scale = 0.86
	window.Position = UDim2.fromScale(0.5, 0.56)
	TweenService:Create(overlay, TweenInfo.new(0.2), { BackgroundTransparency = 0.5 }):Play()
	TweenService:Create(windowScale, TweenInfo.new(0.32, Enum.EasingStyle.Back), { Scale = 1 }):Play()
	TweenService:Create(window, TweenInfo.new(0.28, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Position = UDim2.fromScale(0.5, 0.5) }):Play()
	headerIcon.Rotation = -25
	TweenService:Create(headerIcon, TweenInfo.new(0.5, Enum.EasingStyle.Back), { Rotation = 0 }):Play()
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
