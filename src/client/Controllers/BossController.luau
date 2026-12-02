--!strict
-- Duel de boss, côté client : bouton « Défier » près d'un point de pêche gardé par un boss,
-- puis affichage des phases envoyées par le serveur (BossService) et combat « zone verte » de chaque phase.
-- Le serveur décide de tout ; ici on joue et on affiche.

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Remotes = require(Shared.Net.Remotes)
local BossConfig = require(Shared.Data.BossConfig)
local Lookup = require(Shared.Data.Lookup)
local Sounds = require(Shared.Art.Sounds)

local Client = script.Parent.Parent
local BossDuel = require(Client.UI.BossDuel)
local Dialog = require(Client.UI.Dialog)
local Hud = require(Client.UI.Hud)
local Kit = require(Client.UI.Kit)
local Menus = require(Client.UI.Menus)
local ReelMinigame = require(Client.UI.ReelMinigame)
local DataController = require(script.Parent.DataController)

local BossController = {}

local player = Players.LocalPlayer

-- Boss gardant le point de pêche, s'il n'est pas encore vaincu.
local function bossOf(spot: BasePart): any?
	local world = Lookup.Worlds[spot:GetAttribute("World") :: string]
	local boss = world and world.bossId and Lookup.Bosses[world.bossId]
	local data = DataController.get()
	if boss and data and not data.defeatedBosses[boss.id] then
		return boss
	end
	return nil
end

function BossController.start()
	local gui = Kit.new("ScreenGui", {
		Name = "AbyssesBoss",
		ResetOnSpawn = false,
		ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
		Parent = player:WaitForChild("PlayerGui"),
	}) :: ScreenGui
	Kit.autoScale(gui)

	local ui: any = nil -- écran du duel, créé à la première phase
	local inDuel = false
	local runId = 0 -- invalide le combat en cours quand le duel s'arrête

	local function setDuel(value: boolean)
		inDuel = value
		player:SetAttribute("InBossDuel", if value then true else nil)
	end

	local function closeUi()
		if ui then
			ui.destroy()
			ui = nil
		end
		setDuel(false)
	end

	local function ensureUi()
		if not ui then
			setDuel(true)
			ui = BossDuel.create(gui, function()
				Remotes.event("BossAction"):FireServer("Quit")
			end)
		end
		return ui
	end

	-- Bouton « Défier » (près d'un spot gardé).
	local challenge = Kit.button(gui, {
		Name = "BossChallenge",
		AnchorPoint = Vector2.new(0.5, 1),
		Position = UDim2.new(0.5, -120, 1, -16),
		Size = UDim2.fromOffset(150, 64),
		BackgroundColor3 = Kit.colors.coral,
		Text = "",
		TextSize = 18,
		TextWrapped = true,
		Visible = false,
	}, nil)
	local nearestSpot: BasePart? = nil
	challenge.Activated:Connect(function()
		local spot = nearestSpot
		if not spot or inDuel then
			return
		end
		local ok, message, info = Remotes.func("StartBoss"):InvokeServer(spot)
		if not ok then
			Hud.setStatus(if type(message) == "string" then message else "Impossible de défier le boss.", 3)
			return
		end
		ensureUi()
		if info and info.rodTier < info.recommendedRodTier then
			ui.setNote(`Canne conseillée : tier {info.recommendedRodTier}`)
		else
			ui.setNote("Garde le curseur dans le vert !")
		end
	end)

	task.spawn(function()
		while true do
			task.wait(0.3)
			nearestSpot = nil
			local character = player.Character
			local root = character and character:FindFirstChild("HumanoidRootPart")
			if root and root:IsA("BasePart") and not inDuel then
				local best = BossConfig.startDistance
				for _, spot in CollectionService:GetTagged("FishingSpot") do
					if spot:IsA("BasePart") and (spot.Position - root.Position).Magnitude < best and bossOf(spot) then
						best = (spot.Position - root.Position).Magnitude
						nearestSpot = spot
					end
				end
			end
			local boss = nearestSpot and bossOf(nearestSpot)
			if boss and not Dialog.isOpen() and Menus.current() == nil then
				challenge.Text = `Défier\n{boss.name}`
				challenge.Visible = true
			else
				challenge.Visible = false
			end
		end
	end)

	Remotes.event("BossState").OnClientEvent:Connect(function(state: string, payload: any)
		if state == "Phase" then
			local screen = ensureUi()
			runId += 1
			local myRun = runId
			screen.hideSpecial()
			screen.show(payload.boss, payload.phase, payload.count)
			screen.setHp(payload.hpFrom, true)
			screen.announce(payload.attack, payload.announce)
			if payload.ease and payload.ease > 0 then
				screen.setNote("Le boss ralentit : courage !")
			end
			task.spawn(function()
				task.wait(payload.announce)
				if myRun ~= runId then
					return
				end
				local reel = payload.reel
				reel.assistOn = player:GetAttribute("FishingAssist") == true
				local span = payload.hpFrom - payload.hpTo
				local start = reel.startProgress
				local success = ReelMinigame.run(gui, reel, {
					onHook = function()
						Sounds.play("Hook")
					end,
					onFrame = function(progress: number, _inZone: boolean)
						if myRun == runId and ui then
							local dealt = math.clamp((progress - start) / (1 - start), 0, 1)
							ui.setHp(payload.hpFrom - span * dealt, true)
						end
					end,
				})
				if myRun == runId then
					Remotes.event("BossAction"):FireServer("Reel", success)
				end
			end)
		elseif state == "Special" then
			local screen = ensureUi()
			runId += 1
			local myRun = runId
			screen.setHp(payload.hpFrom, true)
			screen.special(payload.window, function()
				if myRun == runId then
					Sounds.play("Retrieve")
					screen.setHp(payload.hpTo)
					Remotes.event("BossAction"):FireServer("Special")
				end
			end)
		elseif state == "PhaseDone" then
			runId += 1
			if ui then
				ui.hideSpecial()
				ui.setHp(payload.hp)
				ui.announce(if payload.last then "Dernier coup !" else "Phase gagnée !", 1.2)
			end
		elseif state == "Failed" then
			runId += 1
			if ui then
				ui.hideSpecial()
				local help = if payload.ease > 0 then " Le boss ralentit." else ""
				ui.announce(if payload.kind == "Special" then "Raté ! Il va resauter..." else "Il t'a échappé ! On réessaie...", payload.retryIn)
				ui.setNote(`Échecs : {payload.fails}.{help} Tes phases gagnées sont gardées.`)
			end
		elseif state == "Victory" then
			runId += 1
			if ui then
				ui.setHp(0)
				ui.victory(payload)
			end
		elseif state == "Ended" then
			runId += 1
			if type(payload) == "string" then
				Hud.setStatus(payload, 3.5)
			end
			closeUi()
		end
	end)
end

return BossController
