return {
	initialState = "recharge battery",
	initialTarget = "Base",
	stateMapping = {
		["recharge battery"] = "recharge",
		["go to mine"] = "go",
		["mine"] = "transfer",
		["return to base"] = "go",
		["unload cargo"] = "transfer"
	},
	states = {
		["recharge battery"] = {
			["go to mine"] = function(self)
				return self.energy == self.max_energy, "Asteroid"
			end
		},
		["go to mine"] = {
			["mine"] = function(self)
				local dx = self.x - self.target.x
				local dy = self.y - self.target.y
				return math.abs(dx) < 20 and math.abs(dy) < 20
			end
		},
		["mine"] = {
			["return to base"] = function(self)
				local count = 0
				for _, value in pairs(self.cargo) do
					count = count + value
				end
				return count > 10, "Base"
			end
		},
		["return to base"] = {
			["unload cargo"] = function(self)
				local dx = self.x - self.target.x
				local dy = self.y - self.target.y
				return math.abs(dx) < 20 and math.abs(dy) < 20
			end
		},
		["unload cargo"] = {
			["recharge battery"] = function(self)
				local count = 0
				for _, value in pairs(self.cargo) do
					count = count + value
				end
				return count == 0
			end
		}
	},
	targets = {
		Asteroid = "all",
		Base = "-all"
	},
	once = false
}
