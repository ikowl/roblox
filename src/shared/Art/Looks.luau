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
	-- Prises extrêmes (chacune sa forme et sa palette ; un vrai modèle sur mesure viendra du fil art)
	CelestialBream = { shape = "Tall", back = rgb(120, 150, 255), side = rgb(235, 225, 255), belly = rgb(255, 250, 235), fin = rgb(255, 215, 120), pattern = "Spots", accent = rgb(255, 235, 150), glow = true },
	NebulaJelly = { shape = "Jelly", back = rgb(110, 60, 200), side = rgb(190, 90, 230), belly = rgb(90, 220, 255), fin = rgb(255, 120, 220), pattern = "Spots", accent = rgb(120, 240, 255), glow = true },
	PhantomRay = { shape = "Ray", back = rgb(60, 70, 110), side = rgb(110, 125, 175), belly = rgb(200, 210, 235), fin = rgb(90, 105, 150), pattern = "Spots", accent = rgb(170, 255, 240), glow = true },
	FirstFish = { shape = "Fusiform", back = rgb(150, 110, 40), side = rgb(235, 190, 70), belly = rgb(255, 235, 170), fin = rgb(190, 140, 50), pattern = "Stripes", accent = rgb(255, 245, 200), glow = true },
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
