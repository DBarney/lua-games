local Jobs = {
	["1"] = {
		duration = 1,
		description = "ex nihlo",
		requirements = {},
		produces = {
			earth = 1,
			sky = 1,
			water = 1,
			moon = 1,
			dust = 2,
			sun = 1
		}
	},
	["2"] = {
		duration = 2,
		description = "create man",
		requirements = {
			dust = 2,
		},
		produces = {
			man = 2
		}
	}
}

return Jobs
