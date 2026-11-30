--!strict
-- Tous les sons du jeu, au même endroit. Le code demande un son par son nom : Sounds.play("Splash").
--
-- id vide = son pas encore choisi : il est ignoré sans erreur.
-- Pour en ajouter un : Studio > Boîte à outils > Audio, prendre un son publié par Roblox
-- (gratuit, utilisable dans tous les jeux), copier son id et le coller ici sous la forme "rbxassetid://123".
-- Les sons "rbxasset://sounds/..." sont fournis avec Roblox et marchent toujours.

local SoundService = game:GetService("SoundService")

export type SoundDef = {
	id: string,
	volume: number,
	looped: boolean?,
	speed: number?, -- vitesse de lecture (change aussi la hauteur)
}

local DEFS: { [string]: SoundDef } = {
	-- Pêche
	Cast = { id = "rbxasset://sounds/action_swim.mp3", volume = 0.5, speed = 1.3 },
	Bite = { id = "rbxasset://sounds/impact_water.mp3", volume = 0.7, speed = 1.4 },
	Splash = { id = "rbxasset://sounds/impact_water.mp3", volume = 0.9 },
	BigSplash = { id = "rbxasset://sounds/impact_water.mp3", volume = 1, speed = 0.7 },
	Catch = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.5 },
	Legendary = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.6, speed = 0.6 },
	Escape = { id = "rbxasset://sounds/action_swim.mp3", volume = 0.4, speed = 0.8 },
	-- Sons provisoires de la nouvelle boucle (à remplacer par des sons SFXMint : clochette, moulinet, grincement, ligne qui casse)
	Hook = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.6, speed = 1.8 },
	ReelClick = { id = "rbxasset://sounds/clickfast.wav", volume = 0.22, speed = 1.3 },
	PullWarn = { id = "rbxasset://sounds/electronicpingshort.wav", volume = 0.5, speed = 0.5 },
	Snap = { id = "rbxasset://sounds/swoosh.wav", volume = 0.7, speed = 2.2 },
	Retrieve = { id = "rbxasset://sounds/swoosh.wav", volume = 0.5, speed = 0.9 },

	-- Ambiance (en boucle)
	Wind = { id = "rbxasset://sounds/action_falling.mp3", volume = 0.06, looped = true, speed = 0.6 },
	Waves = { id = "", volume = 0.35, looped = true }, -- à choisir : « ocean waves »
	Seagulls = { id = "", volume = 0.15, looped = true }, -- à choisir : « seagulls »
	Music = { id = "", volume = 0.2, looped = true }, -- à choisir : musique calme
}

local Sounds = {}

local cache: { [string]: Sound } = {}

local function make(name: string, parent: Instance?): Sound?
	local def = DEFS[name]
	if not def or def.id == "" then
		return nil
	end
	local sound = Instance.new("Sound")
	sound.Name = name
	sound.SoundId = def.id
	sound.Volume = def.volume
	sound.Looped = def.looped == true
	sound.PlaybackSpeed = def.speed or 1
	sound.Parent = parent or SoundService
	return sound
end

-- Joue un son une fois. Avec `at` (une pièce), le son vient de cet endroit dans le monde.
function Sounds.play(name: string, at: BasePart?)
	if at then
		local made = make(name, at)
		if made then
			local sound: Sound = made
			sound.Ended:Once(function()
				sound:Destroy()
			end)
			sound:Play()
		end
		return
	end
	local sound = cache[name]
	if not sound then
		sound = make(name)
		if not sound then
			return
		end
		cache[name] = sound
	end
	sound.TimePosition = 0
	sound:Play()
end

-- Lance un son d'ambiance en boucle (une seule copie à la fois).
function Sounds.loop(name: string)
	Sounds.play(name)
end

function Sounds.stop(name: string)
	local sound = cache[name]
	if sound then
		sound:Stop()
	end
end

return Sounds
