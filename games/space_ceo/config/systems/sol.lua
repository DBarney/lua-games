colors = require("config/colors")
return {
	config = {
		asteriod_belt = {206700000000,8.036*math.pow(10,11), 1000}
	},
	templates = {
	sol = {
		position = {0,0},
		radius = 69639200000,
		speed = 0,
		weight = 1.9885*math.pow(10,30),
		rotation = 1,
		seed = 65.6,
		freqencies = {1.5,3,5},
		color_scheme = colors.SUN_YELLOW 
	},
	mercury = {
		position = {6.96*math.pow(10,10),0},
		radius = 2439700,
		speed = 171000000,
		weight = 3.3011*math.pow(10,23),
		rotation = 1407.51,
		seed = 72.7,
		freqencies = {1.5,3,5},
		color_scheme = colors.ROCKY_HOT 
	},
	venus = {
		position = {107477000000,0},
		radius = 3389500,
		speed = 126072000,
		weight = 4.8675*math.pow(10,24),
		rotation = 5832.43,
		seed = 22.6,
		freqencies = {1.5,3,5},
		color_scheme = colors.POISIONOUS_HOT
	},
	earth = {
		position = {147095000000,0},
		radius = 6378100,
		speed = 107200000,
		weight = 5.97237*math.pow(10,24),
		rotation = 23.934472,
		seed = 86.3,
		freqencies = {1.5,3,5},
		color_scheme = colors.LUSH 
	},
	moon = {
		orbits = "earth",
		position = {396033000,0},
		radius = 1737400,
		speed = 3660000,
		weight = 7.3459*math.pow(10,22),
		rotation = 655.73,
		seed = 37.8,
		freqencies = {1.5,3,5},
		color_scheme = colors.ROCKY_HOT
	},
	mars = {
		position = {206700000000,0},
		radius = 3389500,
		speed = 86430000,
		weight = 6.4171*math.pow(10,23),
		rotation = 24.6229622,
		seed = 37.8,
		freqencies = {1.5,3,5},
		color_scheme = colors.DRY_COLD 
	},
	jupiter = {
		position = {8.036*math.pow(10,11),0},
		radius = 69911000,
		speed = 47000000,
		weight = 1.89813*math.pow(10,27),
		rotation = 9.925,
		seed = 37.8,
		freqencies = {1.5,3,5},
		color_scheme = colors.DRY_COLD 
	},
	saturn = {
		position = {1.505*math.pow(10,12),0},
		radius = 58232000,
		speed = 34700000,
		weight = 5.68319*math.pow(10,26),
		rotation = 10.656,
		seed = 37.8,
		freqencies = {1.5,3,5},
		color_scheme = colors.DRY_COLD 
	},
	uranus = {
		position = {2.973*math.pow(10,12),0},
		radius = 25362000,
		speed = 24500000,
		weight = 8.68103*math.pow(10,25),
		rotation = 17.24,
		seed = 37.8,
		freqencies = {1.5,3,5},
		color_scheme = colors.DRY_COLD 
	},
	neptune = {
		position = {4.479*math.pow(10,12),0},
		radius = 24622000,
		speed = 19600000,
		weight = 1.0241*math.pow(10,26),
		rotation = 16.11,
		seed = 37.8,
		freqencies = {1.5,3,5},
		color_scheme = colors.DRY_COLD 
	},
	pluto = {
		position = {5.036*math.pow(10,12),0},
		radius = 1189900,
		speed = 19899000,
		weight = 1.309*math.pow(10,22),
		rotation = 153.2935,
		seed = 37.8,
		freqencies = {1.5,3,5},
		color_scheme = colors.DRY_COLD 
	}}
}