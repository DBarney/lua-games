local Empire = {
	resources = {}
}

function Empire:add(resources)
	for _, v in pairs(resources) do
		local k = v[1]
		local current = self.resources[k]
		if current == nil then
			current = 0
		end
		local op = v[2]
		print(k, v[2], v[3])
		delta = v[3]
		print(delta)
		local expired_ratio
		if op == "+" then
			self.resources[k] = current + delta:number()
		elseif op == "-" then
			self.resources[k] = current - delta:number()
		end
		print(k, v)
	end
end

return Empire