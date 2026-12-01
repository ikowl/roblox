--!strict
-- Boîte de dialogue des PNJ : portrait, nom, texte qui s'écrit, bouton Suivant et bouton d'action facultatif.
--
--   Dialog.init(gui)
--   Dialog.say(npc, lines, options?)   options = { actionLabel: string?, onAction: (() -> ())?, onDone: (() -> ())? }
--   Dialog.isOpen() -> boolean
--   Dialog.close()
-- Un clic sur le texte affiche la réplique en entier, un second passe à la suivante.

local TweenService = game:GetService("TweenService")

local UserInputService = game:GetService("UserInputService")
local TOUCH_ONLY = UserInputService.TouchEnabled and not UserInputService.KeyboardEnabled
local Kit = require(script.Parent.Kit)

local c = Kit.colors

export type Options = {
	actionLabel: string?,
	onAction: (() -> ())?,
	onDone: (() -> ())?,
}

local Dialog = {}

local TYPE_SPEED = 0.025 -- secondes par lettre

local box: Frame
local portrait: Frame
local initialLabel: TextLabel
local nameLabel: TextLabel
local titleLabel: TextLabel
local textLabel: TextLabel
local nextButton: TextButton
local actionButton: TextButton
local hint: TextLabel

local token = 0
local typing = false
local current: { lines: { string }, index: number, options: Options }?

local function finishTyping()
	typing = false
	textLabel.MaxVisibleGraphemes = -1
	nextButton.Text = if current and current.index >= #current.lines then "Terminer" else "Suivant ▶"
end

local function showLine()
	local state = current
	if not state then
		return
	end
	token += 1
	local myToken = token
	textLabel.Text = state.lines[state.index]
	textLabel.MaxVisibleGraphemes = 0
	typing = true
	nextButton.Text = "..."
	local length = utf8.len(state.lines[state.index]) or #state.lines[state.index]
	task.spawn(function()
		for i = 1, length do
			if token ~= myToken or not typing then
				return
			end
			textLabel.MaxVisibleGraphemes = i
			task.wait(TYPE_SPEED)
		end
		if token == myToken then
			finishTyping()
		end
	end)
end

function Dialog.isOpen(): boolean
	return current ~= nil
end

function Dialog.close()
	token += 1
	typing = false
	current = nil
	box.Visible = false
end

local function advance()
	local state = current
	if not state then
		return
	end
	if typing then
		finishTyping()
		return
	end
	if state.index < #state.lines then
		state.index += 1
		showLine()
	else
		local options = state.options
		Dialog.close()
		if options.onDone then
			options.onDone()
		end
	end
end

function Dialog.init(gui: ScreenGui)
	-- Planche de bois cloutée (maquette d'Arthur) ; boutons verts.
	box = Kit.wood(gui, {
		Name = "Dialog",
		-- Sur téléphone, le dialogue se colle à gauche et laisse libre la colonne de menus à droite.
		AnchorPoint = if TOUCH_ONLY then Vector2.new(0, 1) else Vector2.new(0.5, 1),
		Position = if TOUCH_ONLY then UDim2.new(0, 12, 1, -24) else UDim2.new(0.5, 0, 1, -24),
		Size = if TOUCH_ONLY then UDim2.new(1, -360, 0, 150) else UDim2.new(0.7, 0, 0, 150),
		Visible = false,
		ZIndex = 30,
	})
	Kit.new("UISizeConstraint", { MaxSize = Vector2.new(760, 150), MinSize = Vector2.new(420, 150), Parent = box })

	portrait = Kit.frame(box, { Position = UDim2.fromOffset(24, 14), Size = UDim2.fromOffset(84, 84), BackgroundColor3 = c.sea })
	Kit.corner(portrait, 42)
	Kit.gradient(portrait, Color3.new(1, 1, 1), Color3.fromRGB(120, 125, 150))
	Kit.stroke(portrait, c.sand, 3, 0.2)
	initialLabel = Kit.text(portrait, { Size = UDim2.fromScale(1, 1), TextSize = 44, Font = Kit.fonts.title, TextXAlignment = Enum.TextXAlignment.Center, TextColor3 = c.night, TextWrapped = false })

	nameLabel = Kit.text(box, { Position = UDim2.fromOffset(122, 10), Size = UDim2.new(1, -150, 0, 26), TextSize = 22, Font = Kit.fonts.title, TextColor3 = c.gold, TextWrapped = false, TextStrokeColor3 = Color3.fromRGB(50, 28, 12), TextStrokeTransparency = 0 })
	titleLabel = Kit.text(box, { Position = UDim2.fromOffset(122, 34), Size = UDim2.new(1, -150, 0, 16), TextSize = 13, Font = Kit.fonts.bold, TextColor3 = c.sand, TextWrapped = false })

	-- Zone de texte cliquable (affiche la réplique en entier).
	local textButton = Kit.new("TextButton", {
		AutoButtonColor = false,
		Text = "",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(122, 54),
		Size = UDim2.new(1, -150, 0, 60),
		Parent = box,
	})
	textLabel = Kit.text(textButton, { Size = UDim2.fromScale(1, 1), TextSize = 19, TextYAlignment = Enum.TextYAlignment.Top, TextStrokeColor3 = Color3.fromRGB(50, 28, 12), TextStrokeTransparency = 0.3 })
	textButton.Activated:Connect(advance)

	nextButton = Kit.button(box, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -24, 1, -12),
		Size = UDim2.fromOffset(130, 36),
		Text = "Suivant ▶",
		BackgroundColor3 = c.green,
		TextColor3 = c.text,
	}, advance)
	actionButton = Kit.button(box, {
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -164, 1, -12),
		Size = UDim2.fromOffset(190, 36),
		Text = "",
		BackgroundColor3 = c.green,
		Visible = false,
	}, function()
		local state = current
		local action = state and state.options.onAction
		Dialog.close()
		if action then
			action()
		end
	end)
	hint = Kit.text(box, { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 122, 1, -16), Size = UDim2.fromOffset(200, 16), Text = "Clique sur le texte pour accélérer", TextSize = 11, TextColor3 = c.sand, TextWrapped = false })
end

function Dialog.say(npc: any, lines: { string }, options: Options?)
	local opts = options or {}
	token += 1
	current = { lines = lines, index = 1, options = opts }
	nameLabel.Text = npc.name
	titleLabel.Text = npc.title
	portrait.BackgroundColor3 = npc.shirt
	initialLabel.Text = string.match(npc.name, "(%S)%S*$") or "?"
	initialLabel.TextColor3 = npc.skin
	actionButton.Visible = opts.actionLabel ~= nil
	actionButton.Text = opts.actionLabel or ""
	hint.Visible = #lines > 0
	box.Visible = true
	local x = if TOUCH_ONLY then UDim2.new(0, 12, 0, 0) else UDim2.new(0.5, 0, 0, 0)
	box.Position = UDim2.new(x.X.Scale, x.X.Offset, 1, 60)
	TweenService:Create(box, TweenInfo.new(0.3, Enum.EasingStyle.Back), { Position = UDim2.new(x.X.Scale, x.X.Offset, 1, -24) }):Play()
	Kit.sound("open")
	showLine()
end

return Dialog
