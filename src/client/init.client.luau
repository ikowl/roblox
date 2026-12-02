--!strict
-- Point d'entrée client : démarre chaque contrôleur dans l'ordre.

local Controllers = script.Controllers

local ORDER = {
	"DataController",
	"FishingController",
	"BossController",
	"KitchenController",
	"AquariumController",
	"RestaurantController",
	"SirenController",
	"EffectsController",
	"AbilityController",
}

for _, name in ORDER do
	local controller = require(Controllers:WaitForChild(name)) :: any
	controller.start()
end

-- Interface (HUD, menus, tutoriel) : après FishingController, qui crée le HUD.
require(script.UI.UiController).start()

print("[Abysses] client prêt")
