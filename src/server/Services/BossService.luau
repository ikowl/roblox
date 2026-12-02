--!strict
-- Duel de boss de palier (Data/Bosses, Data/BossConfig). Le serveur décide de tout :
-- phase en cours, barre de vie, échecs, récompense, déblocage du palier suivant.
-- Le client joue le combat « zone verte » de chaque phase (ReelMinigame) et le coup spécial, et dit s'il a réussi ;
-- un résultat trop rapide ou trop tardif est refusé (comme pour la pêche).
--
-- Déroulé : StartBoss -> pour chaque phase : BossState "Phase" (annonce + réglages) -> client : BossAction "Reel"
-- -> (si coup spécial) BossState "Special" -> BossAction "Special" -> "PhaseDone" -> ... -> "Victory".
-- Un échec renvoie "Failed" puis relance la même phase après une courte pause. Les phases gagnées sont gardées
-- (en mémoire du serveur) si on quitte ; après quelques échecs, le boss ralentit (BossConfig.ease*).

local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Shared = ReplicatedStorage:WaitForChild("Shared")
local Data = Shared.Data
local BossConfig = require(Data.BossConfig)
local FishingConfig = require(Data.FishingConfig)
local Lookup = require(Data.Lookup)
local Worlds = require(Data.Worlds)
local Remotes = require(Shared.Net.Remotes)

local DataService = require(script.Parent.DataService)
local FishingService = require(script.Parent.FishingService)
local AbilityService = require(script.Parent.AbilityService)

local BossService = {}

type Duel = {
	boss: any,
	spot: BasePart,
	phase: number,
	state: "Announce" | "Reel" | "Special" | "Retry",
	token: number, -- change à chaque étape : les délais d'une étape passée sont ignorés
	startedAt: number, -- os.clock() du début de l'étape en cours (après l'annonce pour "Reel")
}

local duels: { [Player]: Duel } = {}
-- Phase à reprendre et nombre d'échecs, par joueur et par boss (mémoire du serveur).
local progress: { [Player]: { [string]: { phase: number, fails: number } } } = {}

local function send(player: Player, state: string, payload: any?)
	Remotes.event("BossState"):FireClient(player, state, payload)
end

local function progressOf(player: Player, bossId: string): { phase: number, fails: number }
	local all = progress[player]
	if not all then
		all = {}
		progress[player] = all
	end
	local entry = all[bossId]
	if not entry then
		entry = { phase = 1, fails = 0 }
		all[bossId] = entry
	end
	return entry
end

-- Nombre de crans d'aide selon les échecs (0 = aucun).
local function easeOf(fails: number): number
	if fails < BossConfig.easeAfterFails then
		return 0
	end
	return math.min(BossConfig.maxEase, fails - BossConfig.easeAfterFails + 1)
end

local function hpBefore(boss: any, phaseIndex: number): number
	local hp = 100
	for i = 1, phaseIndex - 1 do
		hp -= boss.phases[i].hp
	end
	return hp
end

local function endDuel(player: Player, message: string?)
	local duel = duels[player]
	if not duel then
		return
	end
	duel.token += 1
	duels[player] = nil
	FishingService.setBusy(player, false)
	send(player, "Ended", message)
end

local beginPhase: (Player, Duel) -> ()
local beginSpecial: (Player, Duel) -> ()

local function fail(player: Player, duel: Duel, kind: string)
	local entry = progressOf(player, duel.boss.id)
	entry.fails += 1
	duel.state = "Retry"
	duel.token += 1
	local token = duel.token
	send(player, "Failed", { phase = duel.phase, fails = entry.fails, kind = kind, ease = easeOf(entry.fails), retryIn = BossConfig.retryDelay })
	task.delay(BossConfig.retryDelay, function()
		if duels[player] ~= duel or duel.token ~= token then
			return
		end
		if kind == "Special" then
			beginSpecial(player, duel)
		else
			beginPhase(player, duel)
		end
	end)
end

local function victory(player: Player, duel: Duel)
	local boss = duel.boss
	local data = DataService.get(player)
	if not data then
		endDuel(player)
		return
	end
	local world = Lookup.Worlds[boss.worldId]
	local nextWorld: any = nil
	for _, w in Worlds do
		if w.depth == world.depth + 1 then
			nextWorld = w
		end
	end
	DataService.update(player, "defeatedBosses", function(defeated)
		defeated[boss.id] = true
		return defeated
	end)
	if nextWorld then
		DataService.update(player, "unlockedWorlds", function(unlocked)
			unlocked[nextWorld.id] = true
			return unlocked
		end)
	end
	DataService.update(player, "coins", function(coins)
		return coins + boss.rewardCoins
	end)
	FishingService.addXp(player, boss.rewardXp)
	if progress[player] then
		progress[player][boss.id] = nil
	end
	send(player, "Victory", {
		name = boss.name,
		coins = boss.rewardCoins,
		xp = boss.rewardXp,
		nextWorld = if nextWorld then nextWorld.name else nil,
		nextWorldEnabled = if nextWorld then nextWorld.enabled else false,
		nextRodTier = if nextWorld then nextWorld.requiredRodTier else nil,
	})
	Remotes.event("Announce"):FireAllClients(`{player.DisplayName} a vaincu {boss.name} !`, Color3.fromRGB(255, 205, 80))
	endDuel(player)
end

beginSpecial = function(player: Player, duel: Duel)
	local entry = progressOf(player, duel.boss.id)
	local ease = easeOf(entry.fails)
	local window = BossConfig.specialWindow * (1 + BossConfig.easeTime * ease)
	duel.state = "Special"
	duel.token += 1
	duel.startedAt = os.clock()
	local token = duel.token
	local phase = duel.boss.phases[duel.phase]
	local from = hpBefore(duel.boss, duel.phase) - (phase.hp - phase.specialHp)
	send(player, "Special", { phase = duel.phase, window = window, hpFrom = from, hpTo = from - phase.specialHp })
	task.delay(window + BossConfig.specialGrace + 0.2, function()
		if duels[player] == duel and duel.token == token then
			fail(player, duel, "Special")
		end
	end)
end

local function completePhase(player: Player, duel: Duel)
	local boss = duel.boss
	local entry = progressOf(player, boss.id)
	local done = duel.phase
	local hp = hpBefore(boss, done) - boss.phases[done].hp
	entry.phase = done + 1
	duel.token += 1
	local token = duel.token
	if done >= #boss.phases then
		send(player, "PhaseDone", { phase = done, hp = 0, last = true })
		task.delay(0.8, function()
			if duels[player] == duel and duel.token == token then
				victory(player, duel)
			end
		end)
		return
	end
	send(player, "PhaseDone", { phase = done, hp = hp, last = false })
	duel.phase = done + 1
	task.delay(1.2, function()
		if duels[player] == duel and duel.token == token then
			beginPhase(player, duel)
		end
	end)
end

beginPhase = function(player: Player, duel: Duel)
	local boss = duel.boss
	local phase = boss.phases[duel.phase]
	local entry = progressOf(player, boss.id)
	local ease = easeOf(entry.fails)
	local data = DataService.get(player)
	local rod = (data and Lookup.Rods[data.equippedRodId]) or Lookup.Rods.Starter
	local cfg = FishingConfig.fight
	local control = rod.control * AbilityService.multiplier(player, "skillWidth")
	local announce = BossConfig.announceSeconds * (1 + BossConfig.easeTime * ease)

	duel.state = "Reel"
	duel.token += 1
	duel.startedAt = os.clock() + announce
	local token = duel.token
	local hpFrom = hpBefore(boss, duel.phase)
	send(player, "Phase", {
		boss = boss.name,
		phase = duel.phase,
		count = #boss.phases,
		attack = phase.attack,
		announce = announce,
		hpFrom = hpFrom,
		hpTo = hpFrom - (phase.hp - phase.specialHp),
		fails = entry.fails,
		ease = ease,
		reel = {
			duration = BossConfig.reelTimeout,
			biteWindow = BossConfig.biteWindow,
			assisted = false,
			zoneSize = cfg.zoneSize * math.clamp(control, 0.5, 3) * phase.zoneFactor * (1 + BossConfig.easeZone * ease),
			zoneSpeed = cfg.zoneSpeed * phase.speedFactor * (1 - BossConfig.easeSpeed * ease),
			pauseMin = cfg.pauseMin,
			pauseMax = cfg.pauseMax,
			cursorRise = cfg.cursorRise,
			cursorFall = cfg.cursorFall,
			fillRate = cfg.fillRate,
			drainRate = cfg.drainRate * phase.drainFactor * (1 - BossConfig.easeDrain * ease),
			startProgress = cfg.startProgress,
			assistZoneFactor = cfg.assistZoneFactor,
			assistDrainFactor = cfg.assistDrainFactor,
			assistedZoneFactor = cfg.assistedZoneFactor,
		},
	})
	task.delay(announce + BossConfig.biteWindow + BossConfig.reelTimeout + 3, function()
		if duels[player] == duel and duel.token == token then
			fail(player, duel, "Reel")
		end
	end)
end

local function onAction(player: Player, kind: unknown, value: unknown)
	local duel = duels[player]
	if not duel then
		return
	end
	if kind == "Quit" then
		endDuel(player, "Tu reviendras plus fort ! Tes phases gagnées sont gardées.")
		return
	end
	local elapsed = os.clock() - duel.startedAt
	if kind == "Reel" and duel.state == "Reel" then
		if value ~= true or elapsed < BossConfig.minReelSeconds or elapsed > BossConfig.biteWindow + BossConfig.reelTimeout + 2 then
			fail(player, duel, "Reel")
		elseif duel.boss.phases[duel.phase].specialHp > 0 then
			beginSpecial(player, duel)
		else
			completePhase(player, duel)
		end
	elseif kind == "Special" and duel.state == "Special" then
		local entry = progressOf(player, duel.boss.id)
		local window = BossConfig.specialWindow * (1 + BossConfig.easeTime * easeOf(entry.fails))
		if elapsed <= window + BossConfig.specialGrace then
			completePhase(player, duel)
		else
			fail(player, duel, "Special")
		end
	end
end

local function onStart(player: Player, spot: unknown): (boolean, string, any?)
	local data = DataService.get(player)
	if not data then
		return false, "Données pas prêtes."
	end
	if duels[player] then
		return false, "Tu es déjà en plein duel."
	end
	if typeof(spot) ~= "Instance" or not spot:IsA("BasePart") or not CollectionService:HasTag(spot, "FishingSpot") then
		return false, "Place-toi à un point de pêche."
	end
	local character = player.Character
	local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not root or (root.Position - spot.Position).Magnitude > BossConfig.startDistance then
		return false, "Rapproche-toi du point de pêche."
	end
	if FishingService.isFishing(player) then
		return false, "Rentre d'abord ta ligne."
	end
	local world = Lookup.Worlds[spot:GetAttribute("World") :: string]
	local boss = world and world.bossId and Lookup.Bosses[world.bossId]
	if not boss then
		return false, "Pas de boss ici."
	end
	if data.defeatedBosses[boss.id] then
		return false, `{boss.name} est déjà vaincu.`
	end
	local rod = Lookup.Rods[data.equippedRodId] or Lookup.Rods.Starter
	if rod.tier < world.requiredRodTier then
		return false, "Ta canne est trop faible pour ce palier."
	end

	local entry = progressOf(player, boss.id)
	local duel: Duel = { boss = boss, spot = spot, phase = math.clamp(entry.phase, 1, #boss.phases), state = "Announce", token = 0, startedAt = os.clock() }
	duels[player] = duel
	FishingService.setBusy(player, true)
	-- Laisse au client le temps d'ouvrir l'écran du duel avant la première phase.
	local token = duel.token
	task.delay(0.6, function()
		if duels[player] == duel and duel.token == token then
			beginPhase(player, duel)
		end
	end)
	return true, boss.name, {
		name = boss.name,
		recommendedRodTier = boss.recommendedRodTier,
		rodTier = rod.tier,
		resumePhase = duel.phase,
		phases = #boss.phases,
	}
end

function BossService.isActive(player: Player): boolean
	return duels[player] ~= nil
end

function BossService.start()
	Remotes.func("StartBoss").OnServerInvoke = onStart
	Remotes.event("BossAction").OnServerEvent:Connect(onAction)

	-- Trop loin du point de pêche : duel abandonné (les phases gagnées restent acquises).
	task.spawn(function()
		while true do
			task.wait(1)
			for player, duel in duels do
				local character = player.Character
				local root = character and character:FindFirstChild("HumanoidRootPart") :: BasePart?
				if not root or (root.Position - duel.spot.Position).Magnitude > BossConfig.maxDistanceFromSpot then
					endDuel(player, "Tu t'es trop éloigné : le duel est interrompu.")
				end
			end
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		local duel = duels[player]
		if duel then
			duel.token += 1
			duels[player] = nil
		end
		progress[player] = nil
	end)
end

return BossService
