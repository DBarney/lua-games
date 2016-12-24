return function(self, dt)
	local need = math.min(dt, 1 - self.energy)
	local recharge = math.min(self.target.current.energy, need)
	self.energy = self.energy + recharge
	self.target.current.energy = self.target.current.energy - recharge
end
