return function(self, dt)
	self.energy = self.energy - dt / 20
	local to = self.target.cargo
	for name, value in pairs(self.cargo) do
		if self.info.targets[self.target].give == "all" then
			self.cargo[name] = self.cargo[name] - dt
			to[name] = to[name] + dt
		end
	end
end
