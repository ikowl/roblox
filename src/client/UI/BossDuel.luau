--!strict
-- Écran du duel de boss : barre de vie, annonce d'attaque, coup spécial, bouton « Fuir », écran de victoire.
-- Simple affichage : tout est décidé par le serveur (Services/BossService).
--
-- BossDuel.create(gui, onQuit) -> {
--   show(bossName, phase, count), setHp(hp 0..100, instant?), announce(text, seconds?), setNote(text),
--   special(window, onTap), hideSpecial(), victory(info), destroy() }

local TweenService = game:GetService("TweenService")

local Kit = require(script.Parent.Kit)
local c = Kit.colors

local BossDuel = {}

function BossDuel.create(gui: ScreenGui, onQuit: () -> ())
	local root = Kit.frame(gui, {
		Name = "BossDuel",
		AnchorPoint = Vector2.new(0.5, 0),
		Position = UDim2.new(0.5, 0, 0, 70),
		Size = UDim2.fromOffset(460, 96),
		BackgroundTransparency = 1,
		ZIndex = 30,
	})
	local title = Kit.text(root, {
		Size = UDim2.new(1, 0, 0, 34),
		Font = Kit.fonts.title,
		TextSize = 26,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = c.sand,
		TextStrokeTransparency = 0.2,
		TextWrapped = false,
		ZIndex = 31,
	})
	local track = Kit.frame(root, {
		Position = UDim2.fromOffset(0, 38),
		Size = UDim2.new(1, 0, 0, 26),
		BackgroundColor3 = Color3.fromRGB(30, 20, 20),
		ZIndex = 31,
	})
	Kit.corner(track, 13)
	Kit.stroke(track, Color3.fromRGB(8, 14, 28), 4, 0)
	track.ClipsDescendants = true
	local fill = Kit.frame(track, {
		Size = UDim2.fromScale(1, 1),
		BackgroundColor3 = c.bad,
		BorderSizePixel = 0,
		ZIndex = 32,
	})
	Kit.gradient(fill, Color3.fromRGB(255, 120, 100), Color3.fromRGB(190, 40, 40))
	local note = Kit.text(root, {
		Position = UDim2.fromOffset(0, 68),
		Size = UDim2.new(1, 0, 0, 26),
		TextSize = 18,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = c.muted,
		TextStrokeTransparency = 0.4,
		ZIndex = 31,
	})

	-- Grande annonce au centre (attaque annoncée).
	local banner = Kit.text(gui, {
		Name = "BossBanner",
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.32),
		Size = UDim2.fromOffset(640, 70),
		Font = Kit.fonts.title,
		TextSize = 38,
		TextXAlignment = Enum.TextXAlignment.Center,
		TextColor3 = c.gold,
		TextStrokeTransparency = 0,
		TextStrokeColor3 = Color3.fromRGB(110, 30, 20),
		Text = "",
		ZIndex = 40,
	})

	local quit = Kit.button(gui, {
		Name = "BossQuit",
		AnchorPoint = Vector2.new(1, 1),
		Position = UDim2.new(1, -16, 1, -16),
		Size = UDim2.fromOffset(110, 38),
		BackgroundColor3 = c.woodDark,
		Text = "Fuir",
		TextSize = 18,
		ZIndex = 30,
	}, onQuit)

	local specialButton: TextButton? = nil
	local bannerToken = 0
	local self = {}

	function self.show(bossName: string, phase: number, count: number)
		title.Text = `{bossName}  ·  Phase {phase}/{count}`
	end

	function self.setHp(hp: number, instant: boolean?)
		local size = UDim2.fromScale(math.clamp(hp / 100, 0, 1), 1)
		if instant then
			fill.Size = size
		else
			TweenService:Create(fill, TweenInfo.new(0.25), { Size = size }):Play()
		end
	end

	function self.announce(text: string, seconds: number?)
		bannerToken += 1
		local token = bannerToken
		banner.Text = text
		if seconds then
			task.delay(seconds, function()
				if bannerToken == token then
					banner.Text = ""
				end
			end)
		end
	end

	function self.setNote(text: string)
		note.Text = text
	end

	-- Coup spécial : un gros bouton « FRAPPE ! » pendant `window` secondes.
	function self.special(window: number, onTap: () -> ())
		self.hideSpecial()
		self.announce("Il saute ! Frappe maintenant !", window)
		local button = Kit.button(gui, {
			Name = "BossSpecial",
			AnchorPoint = Vector2.new(0.5, 1),
			Position = UDim2.new(0.5, 0, 1, -16),
			Size = UDim2.fromOffset(150, 150),
			BackgroundColor3 = c.gold,
			TextColor3 = Color3.fromRGB(70, 30, 10),
			Text = "FRAPPE !",
			TextSize = 28,
			TextWrapped = false,
			ZIndex = 60,
		}, nil)
		local gloss = button:FindFirstChild("Gloss")
		if gloss then
			gloss:Destroy()
		end
		local corner = button:FindFirstChildOfClass("UICorner")
		if corner then
			corner.CornerRadius = UDim.new(0.5, 0)
		end
		TweenService:Create(button, TweenInfo.new(0.25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Size = UDim2.fromOffset(166, 166) }):Play()
		button.Activated:Connect(function()
			self.hideSpecial()
			onTap()
		end)
		specialButton = button
	end

	function self.hideSpecial()
		if specialButton then
			specialButton:Destroy()
			specialButton = nil
		end
	end

	function self.victory(info: { [string]: any })
		self.hideSpecial()
		local lines = { `{info.name} est vaincu !`, `+{info.coins} pièces · +{info.xp} XP` }
		if info.nextWorld then
			local extra = `Palier suivant ouvert : {info.nextWorld}`
			if not info.nextWorldEnabled then
				extra ..= " (bientôt)"
			elseif info.nextRodTier then
				extra ..= ` · canne tier {info.nextRodTier} requise`
			end
			table.insert(lines, extra)
		end
		self.announce(table.concat(lines, "\n"), 7)
		banner.Size = UDim2.fromOffset(700, 140)
		task.delay(7, function()
			banner.Size = UDim2.fromOffset(640, 70)
		end)
	end

	function self.destroy()
		self.hideSpecial()
		root:Destroy()
		quit:Destroy()
		-- La bannière reste un instant pour lire le message final.
		task.delay(7.5, function()
			banner:Destroy()
		end)
	end

	return self
end

return BossDuel
