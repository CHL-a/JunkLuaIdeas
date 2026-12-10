local module = {}

function module.random(random: Random, num_range: NumberRange)
	return math.lerp(
		num_range.Min,
		num_range.Max,
		random:NextNumber()
	)
end

return module
