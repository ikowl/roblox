--!strict
-- Apparence voxel de chaque prise : sa forme de base (Archetypes) et ses couleurs.
-- Ajouter une prise = ajouter une ligne ici (sinon elle prend l'apparence par défaut de son type).
-- Les prises qui ont un modèle sur mesure (Art/Fish/<Id>.luau) ou un mesh Blender n'ont pas besoin de ligne.

local Archetypes = require(script.Parent.Archetypes)
type Look = Archetypes.Look

local function rgb(r: number, g: number, b: number): Color3
	return Color3.fromRGB(r, g, b)
end

local Looks: { [string]: Look } = {
	-- Baie des débuts
	Sardine = { shape = "Fusiform", back = rgb(60, 100, 150), side = rgb(190, 205, 215), belly = rgb(240, 242, 245), fin = rgb(150, 170, 190), pattern = "Line", accent = rgb(120, 150, 190) },
	Perch = { shape = "Fusiform", back = rgb(70, 100, 40), side = rgb(170, 175, 70), belly = rgb(230, 220, 170), fin = rgb(230, 100, 50), pattern = "Stripes", accent = rgb(50, 70, 30) },
	Mackerel = { shape = "Fusiform", back = rgb(30, 110, 120), side = rgb(170, 200, 205), belly = rgb(240, 240, 235), fin = rgb(90, 120, 130), pattern = "Stripes", accent = rgb(20, 50, 70) },
	SeaBass = { shape = "Fusiform", back = rgb(80, 95, 110), side = rgb(175, 185, 195), belly = rgb(235, 238, 240), fin = rgb(120, 130, 140), pattern = "Line", accent = rgb(110, 120, 130) },
	Crab = { shape = "Crab", back = rgb(150, 50, 30), side = rgb(210, 80, 50), belly = rgb(240, 200, 170), fin = rgb(200, 90, 60) },
	Octopus = { shape = "Octopus", back = rgb(160, 55, 100), side = rgb(190, 70, 120), belly = rgb(230, 160, 190), fin = rgb(175, 65, 110), pattern = "Spots", accent = rgb(240, 170, 200) },
	OldBoot = { shape = "Boot", back = rgb(40, 30, 25), side = rgb(90, 60, 40), belly = rgb(90, 60, 40), fin = rgb(60, 140, 60) },
	BottleMessage = { shape = "Bottle", back = rgb(170, 120, 70), side = rgb(120, 200, 150), belly = rgb(240, 225, 180), fin = rgb(120, 200, 150) },
	RustyChest = { shape = "Chest", back = rgb(150, 85, 45), side = rgb(110, 70, 40), belly = rgb(110, 70, 40), fin = rgb(110, 70, 40), accent = rgb(255, 200, 60) },
}

-- Apparence par défaut selon le type de prise.
Looks.default = {
	Fish = { shape = "Fusiform", back = rgb(80, 95, 110), side = rgb(175, 185, 195), belly = rgb(235, 238, 240), fin = rgb(120, 130, 140) },
	Creature = { shape = "Crab", back = rgb(150, 50, 30), side = rgb(210, 80, 50), belly = rgb(240, 200, 170), fin = rgb(200, 90, 60) },
	Junk = { shape = "Boot", back = rgb(40, 30, 25), side = rgb(90, 60, 40), belly = rgb(90, 60, 40), fin = rgb(60, 140, 60) },
	Treasure = { shape = "Chest", back = rgb(150, 85, 45), side = rgb(110, 70, 40), belly = rgb(110, 70, 40), fin = rgb(110, 70, 40) },
	Event = { shape = "Shell", back = rgb(200, 180, 220), side = rgb(170, 150, 200), belly = rgb(250, 230, 240), fin = rgb(170, 150, 200), glow = true },
} :: any

return Looks
