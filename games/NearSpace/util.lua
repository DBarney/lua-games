local util = {}

function util.any(list)
	return list[love.math.random(#list)]
end

return util
