--!strict
-- Point d'entrée client : démarre chaque contrôleur dans l'ordre.

local Controllers = script.Controllers

local ORDER = {
	"DataController",
	"FishingController",
	"KitchenController",
	"AquariumController",
	"RestaurantController",
	"SirenController",
	"EffectsController",
}

for _, name in ORDER do
	local controller = require(Controllers:WaitForChild(name)) :: any
	controller.start()
end

print("[Abysses] client prêt")
