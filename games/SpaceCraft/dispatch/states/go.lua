return function(self, dt)
	self.energy = self.energy - dt / 100
	local dx = self.x - self.target.x
	local dy = self.y - self.target.y
	local angle = math.atan2(dy, dx)
	dy = math.sin(angle) * dt * 40
	dx = math.cos(angle) * dt * 40
	self.x = self.x - dx
	self.y = self.y - dy
end
