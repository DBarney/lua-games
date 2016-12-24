return function(self, dt)
	local from = self.target.cargo
	local to = self.cargo
	if self.targetInfo == "-all" then
		to, from = from, to
	end

	local count = 0
	for _ in pairs(from) do
		count = count + 1
	end
	if count == 0 then
		return
	end
	dt = dt / count
	for name, value in pairs(from) do
		local amount = math.min(dt, value)
		to[name] = (to[name] or 0) + amount
		from[name] = from[name] - amount
	end
end
