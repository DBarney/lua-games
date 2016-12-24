return function(self, dt)
	self.energy = self.energy - dt / 20
	local from = self.target.cargo
	for name, value in pairs(from) do
		if self.info.targets[self.target].get == "all" then
			self.cargo[name] = (self.cargo[name] or 0) + dt
			from[name] = from[name] - dt
		end
	end
end
