--!strict
-- Point d'entrée serveur : crée les remotes puis démarre chaque service dans l'ordre.
-- Pour ajouter un service : créer Services/MonService.luau avec une fonction start(), puis l'ajouter ici.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Remotes = require(ReplicatedStorage:WaitForChild("Shared").Net.Remotes)
Remotes.setup()

-- Valide les tables de données dès le démarrage.
require(ReplicatedStorage.Shared.Data.Lookup)

-- Décors des mondes (avant les services, qui s'abonnent aux points de pêche).
require(script.Worlds.StarterBay).start()
require(script.Worlds.Restaurant).start()
require(script.Worlds.Island).start()
require(script.Worlds.ArtGallery).start()
-- La sirène (Worlds/Siren) est construite et montrée par SirenService.

local Services = script.Services

local ORDER = {
	"DataService",
	"FishingService",
	"BossService",
	"LeaderboardService",
	"ShopService",
	"CrateService",
	"ProductService",
	"DailyService",
	"TutorialService",
	"CookingService",
	"AbilityService",
	"CompanionService",
	"RestaurantService",
	"SirenService",
	"PlotService",
}

for _, name in ORDER do
	local service = require(Services:WaitForChild(name)) :: any
	service.start()
end

print("[Abysses] serveur prêt")
