local module = {}

local Map = require('./@CHL>Map')

type map<I,V> = Map.simple<I,V>

function module.pick_array_element<V>(array: {V}, random: Random?): V
	local n = #array
	random = random or module.default_random
	
	return array[random:NextInteger(1, n)]
end

-- returns a random element from the circle within the perimeter
function module.next_unit_vector2(random: Random?): Vector2
	random = random or module.default_random
	
	local theta = random:NextNumber(0, math.tau)
	
	local x = math.cos(theta)
	local y = math.sin(theta)
	
	return Vector2.new(x, y)
end

module.default_lib = Random
module.default_random = Random.new()

return module
