return function(list)
	if #list == 0 then
		local keyset = {}
		for key in pairs(list) do
			keyset[#keyset + 1] = key
		end
		return list[keyset[love.math.random(#keyset)]]
	else
		return list[love.math.random(#list)]
	end
end
