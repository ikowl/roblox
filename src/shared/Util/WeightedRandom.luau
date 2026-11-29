--!strict
-- Tirage pondéré. Utilisé côté serveur pour les prises et les crates.

local WeightedRandom = {}

-- Renvoie un élément de `items` selon `weightOf(item)`. `rng` permet des tests reproductibles.
function WeightedRandom.pick<T>(items: { T }, weightOf: (T) -> number, rng: Random?): T?
	local total = 0
	for _, item in items do
		total += math.max(weightOf(item), 0)
	end
	if total <= 0 then
		return nil
	end
	local roll = (rng or Random.new()):NextNumber(0, total)
	for _, item in items do
		roll -= math.max(weightOf(item), 0)
		if roll <= 0 then
			return item
		end
	end
	return items[#items]
end

return WeightedRandom
