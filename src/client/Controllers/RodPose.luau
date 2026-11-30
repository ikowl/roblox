--!strict
-- Pose du bras droit pendant la pêche (côté client, pour soi seul : les autres joueurs voient la canne
-- tenue en main mais pas ces mouvements, faute d'animations téléversées).
-- Cinq poses : lancer, attente, touche, combat, récupération. Le bras est piloté par Motor6D.Transform
-- (R15 seulement, Motor6D ou AnimationConstraint ; en R6 on ne fait rien).
--
-- RodPose.cast() / .wait() / .bite() / .fight(tension) / .retrieve() / .stop()

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local RodPose = {}

local mode = "none"
local modeStart = 0
local tension = 0
local angle = 0 -- angle courant du bras (radians, 0 = le long du corps, pi/2 = à l'horizontale)

-- Motor6D (anciens avatars) ou AnimationConstraint (avatars récents) : les deux ont `Transform`.
local function shoulder(): any?
	local character = Players.LocalPlayer.Character
	local arm = character and character:FindFirstChild("RightUpperArm")
	local joint = arm and arm:FindFirstChild("RightShoulder")
	if joint and (joint:IsA("Motor6D") or joint:IsA("AnimationConstraint")) then
		return joint
	end
	return nil
end

local function set(newMode: string)
	mode = newMode
	modeStart = os.clock()
end

function RodPose.cast()
	set("cast")
end

function RodPose.wait()
	set("wait")
end

function RodPose.bite()
	set("bite")
end

function RodPose.fight(newTension: number)
	tension = newTension
	if mode ~= "fight" then
		set("fight")
	end
end

function RodPose.retrieve()
	set("retrieve")
end

function RodPose.stop()
	set("none")
end

-- PreSimulation : plus tard, l'animation du personnage écrase la pose.
RunService.PreSimulation:Connect(function(dt)
	if mode == "none" then
		return
	end
	local motor = shoulder()
	if not motor then
		return
	end
	local t = os.clock() - modeStart
	local target = math.rad(60)
	local roll = 0
	local rate = 10
	if mode == "cast" then
		-- Le bras part en arrière puis fouette vers l'avant.
		if t < 0.25 then
			target = math.rad(165)
			rate = 14
		else
			target = math.rad(55)
			rate = 22
		end
		if t > 0.7 then
			mode = "wait"
			modeStart = os.clock()
		end
	elseif mode == "wait" then
		target = math.rad(52) + math.sin(t * 1.6) * math.rad(2.5)
		rate = 6
	elseif mode == "bite" then
		target = math.rad(70) + math.sin(t * 38) * math.rad(7)
		rate = 30
	elseif mode == "fight" then
		-- Plus la tension monte, plus le bras se lève et tremble.
		target = math.rad(68 + tension * 28) + math.sin(t * 30) * math.rad(2 + tension * 7)
		roll = math.sin(t * 22) * math.rad(tension * 6)
		rate = 18
	elseif mode == "retrieve" then
		target = math.rad(135)
		rate = 16
		if t > 0.6 then
			mode = "none"
			return
		end
	end
	angle += (target - angle) * math.min(1, dt * rate)
	motor.Transform = CFrame.Angles(angle, 0, roll)
end)

return RodPose
